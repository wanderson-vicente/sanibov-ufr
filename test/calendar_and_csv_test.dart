import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanibov/core/date_utils.dart';
import 'package:sanibov/core/file_safety_utils.dart';
import 'package:sanibov/core/hash_utils.dart';
import 'package:sanibov/data/db/app_database.dart';
import 'package:sanibov/data/exporters/csv_exporter.dart';
import 'package:sanibov/data/exporters/html_report_builder.dart';
import 'package:sanibov/data/exporters/pdf_report_builder.dart';
import 'package:sanibov/data/repositories/sanibov_repository.dart';
import 'package:sanibov/domain/models/animal.dart';
import 'package:sanibov/domain/models/campanha_sanitaria.dart';
import 'package:sanibov/domain/models/evento_sanitario.dart';
import 'package:sanibov/domain/models/lote.dart';
import 'package:sanibov/domain/models/produtor_rural.dart';
import 'package:sanibov/domain/models/propriedade.dart';
import 'package:sanibov/domain/rules/calendar_validator.dart';
import 'package:sanibov/services/calendar_import_service.dart';
import 'package:sanibov/services/local_notification_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();
  const uuid = Uuid();

  test('Calendar import: valid updates version & alerts, invalid preserves previous', () async {
    final rawDb = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final appDb = await AppDatabase.fromDatabase(rawDb);
    final repo = SaniBovRepository(appDb);
    final calService = CalendarImportService(
      repository: repo,
      notificationService: NoopNotificationService(),
    );

    final saved = await repo.saveOnboarding(
      nomeProdutor: 'Produtor Cal',
      municipio: 'Rondonópolis',
      uf: 'MT',
      nomePropriedade: 'Sítio Cal',
    );

    const validJsonV1 = '''
{
  "versao": "1.0.0-teste",
  "uf": "MT",
  "apenas_exemplo": true,
  "campanhas": [
    {
      "codigo_oficial": "VAC-1",
      "nome": "Vacinação V1",
      "tipo": "vacinacao",
      "data_inicio": "2027-05-01",
      "data_fim": "2027-05-31",
      "antecedencia_padrao_dias": 15
    }
  ]
}
''';
    final res1 = await calService.importFromJsonString(
      validJsonV1,
      produtorId: saved.produtor.id,
    );
    expect(res1.success, isTrue);
    expect(res1.versao, '1.0.0-teste');
    var campaigns = await repo.listActiveCampaigns();
    expect(campaigns.first.versaoCalendario, '1.0.0-teste');
    expect((await repo.listAlerts(includeDone: false)).length, 1);

    // Invalid JSON must NOT overwrite v1
    final resInvalid = await calService.importFromJsonString(
      '{"versao": "2.0.0", "campanhas": []}',
      produtorId: saved.produtor.id,
    );
    expect(resInvalid.success, isFalse);
    campaigns = await repo.listActiveCampaigns();
    expect(campaigns.first.versaoCalendario, '1.0.0-teste');

    await appDb.close();
  });

  test('CSV exporter preserves UTF-8, escapes commas/quotes, neutralizes formula injection and logs SHA-256', () async {
    final rawDb = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    final appDb = await AppDatabase.fromDatabase(rawDb);
    final repo = SaniBovRepository(appDb);
    final tmpDir = await Directory.systemTemp.createTemp('sanibov_csv_test');

    final lote = Lote(
      id: 1,
      uuid: uuid.v4(),
      propriedadeId: 1,
      nome: 'Pasto "São José", Área 1',
      updatedAt: AppDateUtils.nowUtcIso(),
    );
    final animals = [
      Animal(
        id: 1,
        uuid: uuid.v4(),
        propriedadeId: 1,
        loteId: 1,
        identificacao: '=SUM(A1:A2)',
        raca: '+Malicious',
        sexo: 'F',
        pesoKg: 420.5,
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
      Animal(
        id: 2,
        uuid: uuid.v4(),
        propriedadeId: 1,
        loteId: 1,
        identificacao: '-Neg',
        raca: '@Formula',
        sexo: 'M',
        updatedAt: AppDateUtils.nowUtcIso(),
      ),
    ];

    final result = await CsvExporter.exportAnimalsToFile(
      repository: repo,
      animals: animals,
      lotesById: {1: lote},
      targetDir: tmpDir,
    );

    expect(result.csvContent, contains("'=SUM(A1:A2)"));
    expect(result.csvContent, contains("'+Malicious"));
    expect(result.csvContent, contains("'-Neg"));
    expect(result.csvContent, contains("'@Formula"));
    expect(result.csvContent, contains('São José'));

    final bytes = await File(result.filePath).readAsBytes();
    expect(HashUtils.sha256OfBytes(bytes), result.hashSha256);

    final backups = await repo.listBackups();
    expect(backups.length, 1);
    expect(backups.first.hashSha256, result.hashSha256);
    expect(backups.first.criptografado, isFalse);

    await tmpDir.delete(recursive: true);
    await appDb.close();
  });

  test('CSV sanitizer handles leading whitespace, FileSafetyUtils blocks path traversal, and CalendarValidator enforces 2MB/string limits', () {
    expect(CsvExporter.sanitizeCell('  =SUM(A1)'), "'  =SUM(A1)");
    expect(CsvExporter.sanitizeCell('\t+cmd'), "'\t+cmd");
    expect(CsvExporter.sanitizeCell('Nelore'), 'Nelore');

    final safe = FileSafetyUtils.sanitizeFileName('../../etc/passwd\x00.csv');
    expect(safe.contains('/'), isFalse);
    expect(safe.contains('\\'), isFalse);
    expect(safe.contains('..'), isFalse);

    final oversized = List.filled(2 * 1024 * 1024 + 10, 'a').join();
    final resBig = CalendarValidator.validateAndParse(oversized);
    expect(resBig.isValid, isFalse);
    expect(resBig.error, contains('2 MB'));

    final longName = List.filled(150, 'X').join();
    final resLong = CalendarValidator.validateAndParse('''
{"versao":"1","uf":"MT","apenas_exemplo":true,"campanhas":[{"nome":"$longName","tipo":"vacinacao","data_inicio":"2027-05-01","data_fim":"2027-05-31"}]}
''');
    expect(resLong.isValid, isFalse);
  });

  test('HTML report escapes user-supplied markup and PDF builds offline with bundled TTF accents', () async {
    final produtor = ProdutorRural(
      id: 1,
      uuid: uuid.v4(),
      nome: 'João <script>alert(1)</script> Gonçalves',
      municipio: 'Rondonópolis',
      updatedAt: AppDateUtils.nowUtcIso(),
    );
    final prop = Propriedade(
      id: 1,
      uuid: uuid.v4(),
      produtorId: 1,
      nome: 'Estância 1ª São João',
      municipio: 'Rondonópolis',
      updatedAt: AppDateUtils.nowUtcIso(),
    );
    final animal = Animal(
      id: 1,
      uuid: uuid.v4(),
      propriedadeId: 1,
      identificacao: 'MT-001',
      sexo: 'F',
      updatedAt: AppDateUtils.nowUtcIso(),
    );
    final ev = EventoSanitario(
      id: 1,
      uuid: uuid.v4(),
      animalId: 1,
      tipoEvento: 'vacinacao',
      dataEvento: '2026-05-10',
      descricao: 'Atenção: aplicação <b>ok</b>',
      updatedAt: AppDateUtils.nowUtcIso(),
      vacinacao: const Vacinacao(tipoVacina: 'Vacinação Clostridiose'),
    );
    final camp = CampanhaSanitaria(
      id: 1,
      uuid: uuid.v4(),
      nome: 'Campanha Exemplo',
      tipo: 'vacinacao',
      dataInicio: '2027-05-01',
      dataFim: '2027-05-31',
      versaoCalendario: '0.0.0-exemplo',
      apenasExemplo: true,
      updatedAt: AppDateUtils.nowUtcIso(),
    );

    final html = HtmlReportBuilder.buildHtmlString(
      produtor: produtor,
      propriedade: prop,
      grouping: 'geral',
      periodStartIso: '2026-01-01',
      periodEndIso: '2026-12-31',
      animals: [animal],
      lotes: const [],
      events: [ev],
      pendingAlerts: const [],
      activeCampaigns: [camp],
    );
    expect(html, isNot(contains('<script>')));
    expect(html, contains('&lt;script&gt;'));
    expect(html, contains('apenas_exemplo: true'));

    final regFont = await File('assets/fonts/LiberationSans-Regular.ttf').readAsBytes();
    final boldFont = await File('assets/fonts/LiberationSans-Bold.ttf').readAsBytes();
    final pdfBytes = await PdfReportBuilder.buildBytes(
      produtor: produtor,
      propriedade: prop,
      grouping: 'geral',
      periodStartIso: '2026-01-01',
      periodEndIso: '2026-12-31',
      animals: [animal],
      lotes: const [],
      events: [ev],
      pendingAlerts: const [],
      activeCampaigns: [camp],
      regularFontBytes: regFont,
      boldFontBytes: boldFont,
    );
    expect(pdfBytes.length, greaterThan(1000));
    // Starts with PDF magic header %PDF
    expect(utf8.decode(pdfBytes.sublist(0, 4)), '%PDF');
  });
}
