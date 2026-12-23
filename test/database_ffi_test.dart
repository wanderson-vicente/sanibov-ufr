import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanibov/core/date_utils.dart';
import 'package:sanibov/data/db/app_database.dart';
import 'package:sanibov/data/repositories/sanibov_repository.dart';
import 'package:sanibov/domain/models/animal.dart';
import 'package:sanibov/domain/models/backup_exportacao.dart';
import 'package:sanibov/domain/models/evento_sanitario.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();
  const uuid = Uuid();

  late Database rawDb;
  late AppDatabase appDb;
  late SaniBovRepository repo;

  setUp(() async {
    rawDb = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
    appDb = await AppDatabase.fromDatabase(rawDb);
    repo = SaniBovRepository(appDb);
  });

  tearDown(() async {
    await appDb.close();
  });

  test('migration 001 applies and enforces foreign keys', () async {
    final migrations = await rawDb.query('schema_migrations');
    expect(migrations.length, 1);
    expect(migrations.first['version'], 1);

    final fk = await rawDb.rawQuery('PRAGMA foreign_keys;');
    expect(fk.first.values.first, 1);

    // Invalid foreign key must fail
    await expectLater(
      () => rawDb.insert('propriedades', {
        'uuid': uuid.v4(),
        'produtor_id': 99999,
        'nome': 'Invalida',
        'municipio': 'Rondonópolis',
        'uf': 'MT',
        'updated_at': AppDateUtils.nowUtcIso(),
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('partial unique index blocks duplicate active tag and allows reuse after inactivation or delete', () async {
    final saved = await repo.saveOnboarding(
      nomeProdutor: 'Produtor Teste',
      municipio: 'Rondonópolis',
      uf: 'MT',
      nomePropriedade: 'Fazenda Teste',
    );
    final propId = saved.propriedade.id!;

    final a1 = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: propId,
      identificacao: 'BR-100',
      raca: 'Nelore',
      sexo: 'F',
      updatedAt: AppDateUtils.nowUtcIso(),
    ));

    // Duplicate active tag must throw DuplicateTagException
    await expectLater(
      () => repo.insertAnimal(Animal(
        uuid: uuid.v4(),
        propriedadeId: propId,
        identificacao: 'BR-100',
        raca: 'Angus',
        sexo: 'M',
        updatedAt: AppDateUtils.nowUtcIso(),
      )),
      throwsA(isA<DuplicateTagException>()),
    );

    // Inactivate via obito event -> allows reuse of BR-100
    await repo.registrarEvento(
      produtorId: saved.produtor.id!,
      evento: EventoSanitario(
        uuid: uuid.v4(),
        animalId: a1.id!,
        tipoEvento: 'obito',
        dataEvento: '2026-06-01',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
    );

    final a2 = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: propId,
      identificacao: 'BR-100',
      raca: 'Nelore',
      sexo: 'F',
      updatedAt: AppDateUtils.nowUtcIso(),
    ));
    expect(a2.id, isNot(a1.id));

    // Soft-delete -> allows reuse again
    await repo.softDeleteAnimal(a2.id!);
    final a3 = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: propId,
      identificacao: 'BR-100',
      raca: 'Nelore',
      sexo: 'F',
      updatedAt: AppDateUtils.nowUtcIso(),
    ));
    expect(a3.id, isNotNull);
  });

  test('automatic event effects: venda, abate, transferencia_interna, pesagem', () async {
    final saved = await repo.saveOnboarding(
      nomeProdutor: 'Produtor Teste',
      municipio: 'Rondonópolis',
      uf: 'MT',
      nomePropriedade: 'Fazenda Efeitos',
    );
    final pId = saved.produtor.id!;
    final propId = saved.propriedade.id!;
    final loteA = await repo.saveLote(propriedadeId: propId, nome: 'Lote A');
    final loteB = await repo.saveLote(propriedadeId: propId, nome: 'Lote B');

    final a1 = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: propId,
      loteId: loteA.id,
      identificacao: 'EF-01',
      sexo: 'M',
      pesoKg: 300,
      updatedAt: AppDateUtils.nowUtcIso(),
    ));

    // Pesagem
    await repo.registrarEvento(
      produtorId: pId,
      evento: EventoSanitario(
        uuid: uuid.v4(),
        animalId: a1.id!,
        tipoEvento: 'pesagem',
        dataEvento: '2026-06-01',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
      novoPesoKg: 345.5,
    );
    var loaded = (await repo.listAnimals(propId, includeInactive: true))
        .firstWhere((x) => x.id == a1.id);
    expect(loaded.pesoKg, 345.5);

    // Transferencia interna
    await repo.registrarEvento(
      produtorId: pId,
      evento: EventoSanitario(
        uuid: uuid.v4(),
        animalId: a1.id!,
        tipoEvento: 'movimentacao',
        dataEvento: '2026-06-02',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
      movimentacao: Movimentacao(
        tipoMovimentacao: 'transferencia_interna',
        loteOrigemId: loteA.id,
        loteDestinoId: loteB.id,
      ),
    );
    loaded = (await repo.listAnimals(propId, includeInactive: true))
        .firstWhere((x) => x.id == a1.id);
    expect(loaded.loteId, loteB.id);

    // Venda -> ativo = 0
    await repo.registrarEvento(
      produtorId: pId,
      evento: EventoSanitario(
        uuid: uuid.v4(),
        animalId: a1.id!,
        tipoEvento: 'movimentacao',
        dataEvento: '2026-06-03',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
      movimentacao: const Movimentacao(tipoMovimentacao: 'venda'),
    );
    loaded = (await repo.listAnimals(propId, includeInactive: true))
        .firstWhere((x) => x.id == a1.id);
    expect(loaded.ativo, isFalse);

    // Abate -> ativo = 0
    final a2 = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: propId,
      identificacao: 'EF-02',
      sexo: 'M',
      updatedAt: AppDateUtils.nowUtcIso(),
    ));
    await repo.registrarEvento(
      produtorId: pId,
      evento: EventoSanitario(
        uuid: uuid.v4(),
        animalId: a2.id!,
        tipoEvento: 'movimentacao',
        dataEvento: '2026-06-04',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
      movimentacao: const Movimentacao(tipoMovimentacao: 'abate'),
    );
    final loaded2 = (await repo.listAnimals(propId, includeInactive: true))
        .firstWhere((x) => x.id == a2.id);
    expect(loaded2.ativo, isFalse);
  });

  test('atomic transaction rollback leaves no orphan eventos_sanitarios', () async {
    final saved = await repo.saveOnboarding(
      nomeProdutor: 'Produtor Teste',
      municipio: 'Rondonópolis',
      uf: 'MT',
      nomePropriedade: 'Fazenda Rollback',
    );
    final animal = await repo.insertAnimal(Animal(
      uuid: uuid.v4(),
      propriedadeId: saved.propriedade.id!,
      identificacao: 'RB-01',
      sexo: 'F',
      updatedAt: AppDateUtils.nowUtcIso(),
    ));

    await expectLater(
      () => repo.registrarEvento(
        produtorId: saved.produtor.id!,
        evento: EventoSanitario(
          uuid: uuid.v4(),
          animalId: animal.id!,
          tipoEvento: 'vacinacao',
          dataEvento: '2026-06-01',
          updatedAt: AppDateUtils.nowUtcIso(),
        ),
        vacinacao: const Vacinacao(
          tipoVacina: 'Vacina Rollback',
          dataProxDose: '2026-12-01',
        ),
        beforeCommitHookForTest: () {
          throw StateError('Simulated failure mid-transaction');
        },
      ),
      throwsA(isA<StateError>()),
    );

    final events = await repo.listAllEvents();
    final vacs = await rawDb.query('vacinacoes');
    final alerts = await repo.listAlerts();
    expect(events, isEmpty);
    expect(vacs, isEmpty);
    expect(alerts, isEmpty);
  });

  test('clearAllLocalData deletes all rows including sync_queue, removes managed files, and runs VACUUM', () async {
    final tmpDir = await Directory.systemTemp.createTemp('sanibov_clear_test');
    final exportedFile = File('${tmpDir.path}/sanibov_animais_test.csv');
    await exportedFile.writeAsString('brinco\nMT-01');

    await repo.saveOnboarding(
      nomeProdutor: 'Produtor Wipe',
      municipio: 'Rondonópolis',
      uf: 'MT',
      nomePropriedade: 'Fazenda Wipe',
    );
    await repo.insertBackupRecord(BackupExportacao(
      tipo: 'csv',
      caminhoArquivo: exportedFile.path,
      qtdRegistros: 1,
      hashSha256: 'abc',
      criadoEm: AppDateUtils.nowUtcIso(),
    ));

    expect(await repo.syncQueueCount(), greaterThan(0));
    expect(await exportedFile.exists(), isTrue);

    await repo.clearAllLocalData();

    expect(await repo.getActiveProducer(), isNull);
    expect(await repo.syncQueueCount(), 0);
    expect(await repo.listBackups(), isEmpty);
    expect(await repo.listReports(), isEmpty);
    expect(await exportedFile.exists(), isFalse);

    await tmpDir.delete(recursive: true);
  });
}
