import 'dart:convert';
import 'dart:io';

import 'package:sqflite_sqlcipher/sqflite.dart' show DatabaseExecutor, DatabaseException;
import 'package:uuid/uuid.dart';

import '../../core/date_utils.dart';
import '../../domain/models/alerta.dart';
import '../../domain/models/animal.dart';
import '../../domain/models/backup_exportacao.dart';
import '../../domain/models/campanha_sanitaria.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../domain/models/lote.dart';
import '../../domain/models/produtor_rural.dart';
import '../../domain/models/propriedade.dart';
import '../../domain/models/relatorio_sanitario.dart';
import '../../domain/ports/sync_port.dart';
import '../../domain/rules/alert_rule_engine.dart';
import '../../domain/rules/vaccine_status_calculator.dart';
import '../db/app_database.dart';

class DuplicateTagException implements Exception {
  const DuplicateTagException(this.tag);
  final String tag;

  @override
  String toString() =>
      'Já existe um animal ativo com o brinco "$tag" nesta propriedade.';
}

class SaniBovRepository {
  SaniBovRepository(
    this._appDb, {
    SyncPort syncPort = const NoopSyncPort(),
  }) : _syncPort = syncPort;

  final AppDatabase _appDb;
  final SyncPort _syncPort;
  final Uuid _uuid = const Uuid();

  AppDatabase get appDatabase => _appDb;
  SyncPort get syncPort => _syncPort;

  Future<void> _enqueue(
    DatabaseExecutor txn, {
    required String tabela,
    required String registroUuid,
    required String operacao,
    required Map<String, Object?> payload,
  }) async {
    await txn.insert('sync_queue', {
      'tabela': tabela,
      'registro_uuid': registroUuid,
      'operacao': operacao,
      'payload_json': jsonEncode(payload),
      'tentativas': 0,
      'ultimo_erro': null,
      'status': 'pendente',
      'criado_em': AppDateUtils.nowUtcIso(),
    });
  }

  // ---------------------------------------------------------------------------
  // Produtor & Propriedade
  // ---------------------------------------------------------------------------

  Future<ProdutorRural?> getActiveProducer() async {
    final rows = await _appDb.raw.query(
      'produtores_rurais',
      where: 'deleted_at IS NULL',
      orderBy: 'id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProdutorRural.fromMap(rows.first);
  }

  Future<Propriedade?> getActiveProperty(int produtorId) async {
    final rows = await _appDb.raw.query(
      'propriedades',
      where: 'produtor_id = ? AND deleted_at IS NULL',
      whereArgs: [produtorId],
      orderBy: 'id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Propriedade.fromMap(rows.first);
  }

  Future<({ProdutorRural produtor, Propriedade propriedade})> saveOnboarding({
    required String nomeProdutor,
    required String municipio,
    required String uf,
    required String nomePropriedade,
    String? codigoOficial,
    double? areaHa,
  }) async {
    final now = AppDateUtils.nowUtcIso();
    return _appDb.raw.transaction((txn) async {
      final produtor = ProdutorRural(
        uuid: _uuid.v4(),
        nome: nomeProdutor.trim(),
        municipio: municipio.trim(),
        uf: uf.trim().toUpperCase(),
        assinaturaTexto: '${nomeProdutor.trim()} — Produtor Rural',
        updatedAt: now,
      );
      final pId = await txn.insert('produtores_rurais', produtor.toMap());
      final savedProdutor = produtor.copyWith(id: pId);
      await _enqueue(
        txn,
        tabela: 'produtores_rurais',
        registroUuid: savedProdutor.uuid,
        operacao: 'insert',
        payload: savedProdutor.toMap(),
      );

      final propriedade = Propriedade(
        uuid: _uuid.v4(),
        produtorId: pId,
        nome: nomePropriedade.trim(),
        municipio: municipio.trim(),
        uf: uf.trim().toUpperCase(),
        codigoOficial:
            codigoOficial?.trim().isEmpty == true ? null : codigoOficial?.trim(),
        areaHa: areaHa,
        updatedAt: now,
      );
      final propId = await txn.insert('propriedades', propriedade.toMap());
      final savedProp = propriedade.copyWith(id: propId);
      await _enqueue(
        txn,
        tabela: 'propriedades',
        registroUuid: savedProp.uuid,
        operacao: 'insert',
        payload: savedProp.toMap(),
      );

      return (produtor: savedProdutor, propriedade: savedProp);
    });
  }

  Future<void> updateProducerAndProperty({
    required ProdutorRural produtor,
    required Propriedade propriedade,
  }) async {
    final now = AppDateUtils.nowUtcIso();
    await _appDb.raw.transaction((txn) async {
      final p = produtor.copyWith(
        updatedAt: now,
        syncStatus: 'pending',
        assinaturaTexto: '${produtor.nome.trim()} — Produtor Rural',
      );
      await txn.update(
        'produtores_rurais',
        p.toMap(),
        where: 'id = ?',
        whereArgs: [p.id],
      );
      await _enqueue(
        txn,
        tabela: 'produtores_rurais',
        registroUuid: p.uuid,
        operacao: 'update',
        payload: p.toMap(),
      );

      final prop = propriedade.copyWith(
        updatedAt: now,
        syncStatus: 'pending',
      );
      await txn.update(
        'propriedades',
        prop.toMap(),
        where: 'id = ?',
        whereArgs: [prop.id],
      );
      await _enqueue(
        txn,
        tabela: 'propriedades',
        registroUuid: prop.uuid,
        operacao: 'update',
        payload: prop.toMap(),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Lotes
  // ---------------------------------------------------------------------------

  Future<List<Lote>> listLotes(int propriedadeId) async {
    final rows = await _appDb.raw.query(
      'lotes',
      where: 'propriedade_id = ? AND deleted_at IS NULL',
      whereArgs: [propriedadeId],
      orderBy: 'nome COLLATE NOCASE ASC',
    );
    return rows.map(Lote.fromMap).toList();
  }

  Future<Lote> saveLote({
    int? id,
    required int propriedadeId,
    required String nome,
    String? descricao,
  }) async {
    final now = AppDateUtils.nowUtcIso();
    return _appDb.raw.transaction((txn) async {
      if (id == null) {
        final lote = Lote(
          uuid: _uuid.v4(),
          propriedadeId: propriedadeId,
          nome: nome.trim(),
          descricao: descricao?.trim().isEmpty == true ? null : descricao?.trim(),
          updatedAt: now,
        );
        final newId = await txn.insert('lotes', lote.toMap());
        final saved = lote.copyWith(id: newId);
        await _enqueue(
          txn,
          tabela: 'lotes',
          registroUuid: saved.uuid,
          operacao: 'insert',
          payload: saved.toMap(),
        );
        return saved;
      } else {
        final rows = await txn.query('lotes', where: 'id = ?', whereArgs: [id]);
        final existing = Lote.fromMap(rows.first);
        final updated = existing.copyWith(
          nome: nome.trim(),
          descricao: descricao?.trim().isEmpty == true ? null : descricao?.trim(),
          updatedAt: now,
          syncStatus: 'pending',
        );
        await txn.update('lotes', updated.toMap(), where: 'id = ?', whereArgs: [id]);
        await _enqueue(
          txn,
          tabela: 'lotes',
          registroUuid: updated.uuid,
          operacao: 'update',
          payload: updated.toMap(),
        );
        return updated;
      }
    });
  }

  Future<void> softDeleteLote(int loteId) async {
    final now = AppDateUtils.nowUtcIso();
    await _appDb.raw.transaction((txn) async {
      final rows = await txn.query('lotes', where: 'id = ?', whereArgs: [loteId]);
      if (rows.isEmpty) return;
      final existing = Lote.fromMap(rows.first);
      await txn.update(
        'animais',
        {'lote_id': null, 'updated_at': now, 'sync_status': 'pending'},
        where: 'lote_id = ?',
        whereArgs: [loteId],
      );
      await txn.update(
        'lotes',
        {'deleted_at': now, 'updated_at': now, 'sync_status': 'pending'},
        where: 'id = ?',
        whereArgs: [loteId],
      );
      await _enqueue(
        txn,
        tabela: 'lotes',
        registroUuid: existing.uuid,
        operacao: 'delete',
        payload: {'deleted_at': now},
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Animais
  // ---------------------------------------------------------------------------

  Future<List<Animal>> listAnimals(
    int propriedadeId, {
    bool includeInactive = false,
  }) async {
    final rows = await _appDb.raw.query(
      'animais',
      where: includeInactive
          ? 'propriedade_id = ? AND deleted_at IS NULL'
          : 'propriedade_id = ? AND deleted_at IS NULL AND ativo = 1',
      whereArgs: [propriedadeId],
      orderBy: 'identificacao COLLATE NOCASE ASC',
    );
    return rows.map(Animal.fromMap).toList();
  }

  Future<Animal> insertAnimal(Animal animal) async {
    final now = AppDateUtils.nowUtcIso();
    final toInsert = animal.copyWith(
      uuid: animal.uuid.isEmpty ? _uuid.v4() : animal.uuid,
      identificacao: animal.identificacao.trim(),
      updatedAt: now,
      syncStatus: 'pending',
    );
    try {
      return await _appDb.raw.transaction((txn) async {
        final id = await txn.insert('animais', toInsert.toMap());
        final saved = toInsert.copyWith(id: id);
        await _enqueue(
          txn,
          tabela: 'animais',
          registroUuid: saved.uuid,
          operacao: 'insert',
          payload: saved.toMap(),
        );
        return saved;
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateTagException(toInsert.identificacao);
      }
      rethrow;
    }
  }

  Future<Animal> updateAnimal(Animal animal) async {
    final now = AppDateUtils.nowUtcIso();
    final updated = animal.copyWith(
      identificacao: animal.identificacao.trim(),
      updatedAt: now,
      syncStatus: 'pending',
    );
    try {
      return await _appDb.raw.transaction((txn) async {
        await txn.update(
          'animais',
          updated.toMap(),
          where: 'id = ?',
          whereArgs: [updated.id],
        );
        await _enqueue(
          txn,
          tabela: 'animais',
          registroUuid: updated.uuid,
          operacao: 'update',
          payload: updated.toMap(),
        );
        return updated;
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateTagException(updated.identificacao);
      }
      rethrow;
    }
  }

  Future<void> softDeleteAnimal(int animalId) async {
    final now = AppDateUtils.nowUtcIso();
    await _appDb.raw.transaction((txn) async {
      final rows = await txn.query('animais', where: 'id = ?', whereArgs: [animalId]);
      if (rows.isEmpty) return;
      final existing = Animal.fromMap(rows.first);
      await txn.update(
        'animais',
        {
          'ativo': 0,
          'deleted_at': now,
          'updated_at': now,
          'sync_status': 'pending',
        },
        where: 'id = ?',
        whereArgs: [animalId],
      );
      await _enqueue(
        txn,
        tabela: 'animais',
        registroUuid: existing.uuid,
        operacao: 'delete',
        payload: {'deleted_at': now, 'ativo': 0},
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Campanhas Sanitárias
  // ---------------------------------------------------------------------------

  Future<List<CampanhaSanitaria>> listActiveCampaigns() async {
    final rows = await _appDb.raw.query(
      'campanhas_sanitarias',
      where: 'ativo = 1',
      orderBy: 'data_inicio ASC',
    );
    return rows.map(CampanhaSanitaria.fromMap).toList();
  }

  Future<void> replaceCampaignsAndRebuildAlerts({
    required List<CampanhaSanitaria> newCampaigns,
    int? produtorId,
    int? vacLeadDays,
    int? decLeadDays,
  }) async {
    final now = AppDateUtils.nowUtcIso();
    await _appDb.raw.transaction((txn) async {
      await txn.update(
        'campanhas_sanitarias',
        {'ativo': 0, 'updated_at': now},
        where: 'ativo = 1',
      );

      final inserted = <CampanhaSanitaria>[];
      for (final c in newCampaigns) {
        final id = await txn.insert('campanhas_sanitarias', c.toMap());
        inserted.add(
          CampanhaSanitaria(
            id: id,
            uuid: c.uuid,
            codigoOficial: c.codigoOficial,
            nome: c.nome,
            tipo: c.tipo,
            uf: c.uf,
            dataInicio: c.dataInicio,
            dataFim: c.dataFim,
            antecedenciaPadraoDias: c.antecedenciaPadraoDias,
            versaoCalendario: c.versaoCalendario,
            origem: c.origem,
            apenasExemplo: c.apenasExemplo,
            fonteUrl: c.fonteUrl,
            ativo: true,
            updatedAt: now,
          ),
        );
      }

      if (produtorId != null) {
        // Remove old pending campaign alerts (soft delete)
        await txn.update(
          'alertas',
          {'deleted_at': now, 'updated_at': now, 'sync_status': 'pending'},
          where: "campanha_id IS NOT NULL AND status = 'pendente' AND deleted_at IS NULL",
        );

        for (final camp in inserted) {
          final alert = AlertRuleEngine.buildAlertForCampaign(
            produtorId: produtorId,
            campanha: camp,
            overrideVacLeadDays: vacLeadDays,
            overrideDecLeadDays: decLeadDays,
            nowUtcIso: now,
          );
          if (alert != null) {
            await txn.insert('alertas', alert.toMap());
          }
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Eventos Sanitários (Atomic Transaction)
  // ---------------------------------------------------------------------------

  Future<({EventoSanitario evento, Alerta? alerta})> registrarEvento({
    required int produtorId,
    required EventoSanitario evento,
    Vacinacao? vacinacao,
    Tratamento? tratamento,
    Movimentacao? movimentacao,
    double? novoPesoKg,
    int? antecedenciaAlertaDias,
    void Function()? beforeCommitHookForTest,
  }) async {
    final now = AppDateUtils.nowUtcIso();

    return _appDb.raw.transaction((txn) async {
      final animalRows = await txn.query(
        'animais',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [evento.animalId],
        limit: 1,
      );
      if (animalRows.isEmpty) {
        throw StateError('Animal #${evento.animalId} não encontrado.');
      }
      final animal = Animal.fromMap(animalRows.first);

      final evToInsert = EventoSanitario(
        uuid: evento.uuid.isEmpty ? _uuid.v4() : evento.uuid,
        animalId: evento.animalId,
        tipoEvento: evento.tipoEvento,
        dataEvento: evento.dataEvento,
        descricao: evento.descricao,
        responsavel: evento.responsavel,
        updatedAt: now,
      );
      final eventoId = await txn.insert('eventos_sanitarios', evToInsert.toMap());

      Vacinacao? savedVac;
      Tratamento? savedTrat;
      Movimentacao? savedMov;
      Alerta? createdAlert;

      if (evento.tipoEvento == 'vacinacao' && vacinacao != null) {
        await txn.insert(
          'vacinacoes',
          vacinacao.toMap(overrideEventoId: eventoId),
        );
        savedVac = vacinacao;

        if (vacinacao.dataProxDose != null &&
            vacinacao.dataProxDose!.trim().isNotEmpty) {
          final alert = AlertRuleEngine.buildNextDoseAlert(
            produtorId: produtorId,
            animalId: animal.id!,
            identificacaoAnimal: animal.identificacao,
            eventoId: eventoId,
            tipoVacina: vacinacao.tipoVacina,
            dataProxDoseIso: vacinacao.dataProxDose!,
            antecedenciaDias: antecedenciaAlertaDias ?? 15,
            nowUtcIso: now,
          );
          final aId = await txn.insert('alertas', alert.toMap());
          createdAlert = alert.copyWith(id: aId);
        }
      } else if (evento.tipoEvento == 'tratamento' && tratamento != null) {
        await txn.insert(
          'tratamentos',
          tratamento.toMap(overrideEventoId: eventoId),
        );
        savedTrat = tratamento;

        if (tratamento.dataRevisao != null &&
            tratamento.dataRevisao!.trim().isNotEmpty) {
          final alert = AlertRuleEngine.buildTreatmentReviewAlert(
            produtorId: produtorId,
            animalId: animal.id!,
            identificacaoAnimal: animal.identificacao,
            eventoId: eventoId,
            dataRevisaoIso: tratamento.dataRevisao!,
            antecedenciaDias: antecedenciaAlertaDias ?? 0,
            nowUtcIso: now,
          );
          final aId = await txn.insert('alertas', alert.toMap());
          createdAlert = alert.copyWith(id: aId);
        }
      } else if (evento.tipoEvento == 'movimentacao' && movimentacao != null) {
        await txn.insert(
          'movimentacoes',
          movimentacao.toMap(overrideEventoId: eventoId),
        );
        savedMov = movimentacao;
      }

      // Automatic domain effects on animal
      final animalUpdates = <String, Object?>{
        'updated_at': now,
        'sync_status': 'pending',
      };

      if (evento.tipoEvento == 'obito') {
        animalUpdates['ativo'] = 0;
      } else if (evento.tipoEvento == 'movimentacao' && movimentacao != null) {
        if (movimentacao.tipoMovimentacao == 'venda' ||
            movimentacao.tipoMovimentacao == 'abate') {
          animalUpdates['ativo'] = 0;
        } else if (movimentacao.tipoMovimentacao == 'transferencia_interna' &&
            movimentacao.loteDestinoId != null) {
          animalUpdates['lote_id'] = movimentacao.loteDestinoId;
        }
      } else if (evento.tipoEvento == 'pesagem' && novoPesoKg != null) {
        animalUpdates['peso_kg'] = novoPesoKg;
      }

      if (evento.tipoEvento == 'vacinacao') {
        final evList = await _listEventsForAnimalTxn(txn, animal.id!);
        final campRows = await txn.query('campanhas_sanitarias', where: 'ativo = 1');
        final camps = campRows.map(CampanhaSanitaria.fromMap).toList();
        animalUpdates['status_vacinal'] = VaccineStatusCalculator.calculate(
          animalEvents: evList,
          activeCampaigns: camps,
        );
      }

      if (animalUpdates.length > 2) {
        await txn.update(
          'animais',
          animalUpdates,
          where: 'id = ?',
          whereArgs: [animal.id],
        );
      }

      await _enqueue(
        txn,
        tabela: 'eventos_sanitarios',
        registroUuid: evToInsert.uuid,
        operacao: 'insert',
        payload: evToInsert.toMap(),
      );

      // Hook to verify atomic rollback in automated tests
      beforeCommitHookForTest?.call();

      return (
        evento: evToInsert.copyWith(
          id: eventoId,
          vacinacao: savedVac,
          tratamento: savedTrat,
          movimentacao: savedMov,
        ),
        alerta: createdAlert,
      );
    });
  }

  Future<List<EventoSanitario>> _listEventsForAnimalTxn(
    DatabaseExecutor txn,
    int animalId,
  ) async {
    final rows = await txn.query(
      'eventos_sanitarios',
      where: 'animal_id = ? AND deleted_at IS NULL',
      whereArgs: [animalId],
      orderBy: 'data_evento DESC, id DESC',
    );
    final result = <EventoSanitario>[];
    for (final row in rows) {
      final ev = EventoSanitario.fromMap(row);
      final vacRows = await txn.query('vacinacoes', where: 'evento_id = ?', whereArgs: [ev.id]);
      final tratRows = await txn.query('tratamentos', where: 'evento_id = ?', whereArgs: [ev.id]);
      final movRows = await txn.query('movimentacoes', where: 'evento_id = ?', whereArgs: [ev.id]);
      result.add(
        ev.copyWith(
          vacinacao: vacRows.isEmpty ? null : Vacinacao.fromMap(vacRows.first),
          tratamento: tratRows.isEmpty ? null : Tratamento.fromMap(tratRows.first),
          movimentacao: movRows.isEmpty ? null : Movimentacao.fromMap(movRows.first),
        ),
      );
    }
    return result;
  }

  Future<List<EventoSanitario>> listEventsForAnimal(int animalId) {
    return _listEventsForAnimalTxn(_appDb.raw, animalId);
  }

  Future<List<EventoSanitario>> listAllEvents({
    String? startIso,
    String? endIso,
  }) async {
    final whereParts = <String>['deleted_at IS NULL'];
    final args = <Object?>[];
    if (startIso != null && startIso.isNotEmpty) {
      whereParts.add('data_evento >= ?');
      args.add(startIso);
    }
    if (endIso != null && endIso.isNotEmpty) {
      whereParts.add('data_evento <= ?');
      args.add(endIso);
    }

    final rows = await _appDb.raw.query(
      'eventos_sanitarios',
      where: whereParts.join(' AND '),
      whereArgs: args,
      orderBy: 'data_evento DESC, id DESC',
    );

    final result = <EventoSanitario>[];
    for (final row in rows) {
      final ev = EventoSanitario.fromMap(row);
      final vacRows = await _appDb.raw.query('vacinacoes', where: 'evento_id = ?', whereArgs: [ev.id]);
      final tratRows = await _appDb.raw.query('tratamentos', where: 'evento_id = ?', whereArgs: [ev.id]);
      final movRows = await _appDb.raw.query('movimentacoes', where: 'evento_id = ?', whereArgs: [ev.id]);
      result.add(
        ev.copyWith(
          vacinacao: vacRows.isEmpty ? null : Vacinacao.fromMap(vacRows.first),
          tratamento: tratRows.isEmpty ? null : Tratamento.fromMap(tratRows.first),
          movimentacao: movRows.isEmpty ? null : Movimentacao.fromMap(movRows.first),
        ),
      );
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Alertas
  // ---------------------------------------------------------------------------

  Future<List<Alerta>> listAlerts({bool includeDone = true}) async {
    final rows = await _appDb.raw.query(
      'alertas',
      where: includeDone
          ? 'deleted_at IS NULL'
          : "deleted_at IS NULL AND status IN ('pendente', 'disparado')",
      orderBy: 'data_disparo ASC, id ASC',
    );
    return rows.map(Alerta.fromMap).toList();
  }

  Future<void> updateAlertStatus(int alertId, String status) async {
    final now = AppDateUtils.nowUtcIso();
    await _appDb.raw.update(
      'alertas',
      {'status': status, 'updated_at': now, 'sync_status': 'pending'},
      where: 'id = ?',
      whereArgs: [alertId],
    );
  }

  Future<void> updateAlertLeadDays(Alerta alerta, int newLeadDays) async {
    final now = AppDateUtils.nowUtcIso();
    final oldTrigger = AppDateUtils.parseIsoDate(alerta.dataDisparo);
    if (oldTrigger == null) return;
    final targetDate = oldTrigger.add(Duration(days: alerta.antecedenciaDias));
    final newTrigger = targetDate.subtract(Duration(days: newLeadDays));
    await _appDb.raw.update(
      'alertas',
      {
        'antecedencia_dias': newLeadDays,
        'data_disparo': AppDateUtils.formatIsoDate(newTrigger),
        'updated_at': now,
        'sync_status': 'pending',
      },
      where: 'id = ?',
      whereArgs: [alerta.id],
    );
  }

  // ---------------------------------------------------------------------------
  // Relatórios & Backups
  // ---------------------------------------------------------------------------

  Future<RelatorioSanitario> insertReportRecord(RelatorioSanitario report) async {
    final id = await _appDb.raw.insert('relatorios_sanitarios', report.toMap());
    return RelatorioSanitario(
      id: id,
      uuid: report.uuid,
      produtorId: report.produtorId,
      propriedadeId: report.propriedadeId,
      tipoAgrupamento: report.tipoAgrupamento,
      periodoInicio: report.periodoInicio,
      periodoFim: report.periodoFim,
      versaoCalendario: report.versaoCalendario,
      formato: report.formato,
      caminhoArquivo: report.caminhoArquivo,
      hashSha256: report.hashSha256,
      observacoes: report.observacoes,
      assinaturaDeclarada: report.assinaturaDeclarada,
      dataEmissao: report.dataEmissao,
    );
  }

  Future<List<RelatorioSanitario>> listReports() async {
    final rows = await _appDb.raw.query(
      'relatorios_sanitarios',
      orderBy: 'data_emissao DESC, id DESC',
    );
    return rows.map(RelatorioSanitario.fromMap).toList();
  }

  Future<BackupExportacao> insertBackupRecord(BackupExportacao backup) async {
    final id = await _appDb.raw.insert('backups_exportacao', backup.toMap());
    return BackupExportacao(
      id: id,
      tipo: backup.tipo,
      caminhoArquivo: backup.caminhoArquivo,
      qtdRegistros: backup.qtdRegistros,
      hashSha256: backup.hashSha256,
      criptografado: backup.criptografado,
      criadoEm: backup.criadoEm,
    );
  }

  Future<List<BackupExportacao>> listBackups() async {
    final rows = await _appDb.raw.query(
      'backups_exportacao',
      orderBy: 'criado_em DESC, id DESC',
    );
    return rows.map(BackupExportacao.fromMap).toList();
  }

  Future<int> syncQueueCount() async {
    final rows = await _appDb.raw.rawQuery(
      "SELECT COUNT(*) AS cnt FROM sync_queue WHERE status = 'pendente'",
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Full Local Reset (LGPD definitive erasure)
  // ---------------------------------------------------------------------------

  Future<void> clearAllLocalData() async {
    final managedFiles = <String>{};

    await _appDb.raw.transaction((txn) async {
      final repRows = await txn.query(
        'relatorios_sanitarios',
        columns: ['caminho_arquivo'],
      );
      for (final r in repRows) {
        final path = r['caminho_arquivo'];
        if (path is String && path.isNotEmpty) managedFiles.add(path);
      }
      final bkpRows = await txn.query(
        'backups_exportacao',
        columns: ['caminho_arquivo'],
      );
      for (final r in bkpRows) {
        final path = r['caminho_arquivo'];
        if (path is String && path.isNotEmpty) managedFiles.add(path);
      }

      await txn.delete('sync_queue');
      await txn.delete('backups_exportacao');
      await txn.delete('relatorios_sanitarios');
      await txn.delete('alertas');
      await txn.delete('movimentacoes');
      await txn.delete('tratamentos');
      await txn.delete('vacinacoes');
      await txn.delete('eventos_sanitarios');
      await txn.delete('animais');
      await txn.delete('lotes');
      await txn.delete('propriedades');
      await txn.delete('produtores_rurais');
    });

    for (final filePath in managedFiles) {
      try {
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    // Reclaim freed pages outside transaction
    await _appDb.raw.execute('VACUUM;');
  }
}
