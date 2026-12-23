import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../core/date_utils.dart';
import '../models/campanha_sanitaria.dart';

class CalendarValidationResult {
  const CalendarValidationResult._({
    required this.isValid,
    this.error,
    this.versao,
    this.uf,
    this.apenasExemplo = false,
    this.aviso,
    this.campanhas = const [],
  });

  final bool isValid;
  final String? error;
  final String? versao;
  final String? uf;
  final bool apenasExemplo;
  final String? aviso;
  final List<CampanhaSanitaria> campanhas;

  factory CalendarValidationResult.failure(String error) =>
      CalendarValidationResult._(isValid: false, error: error);

  factory CalendarValidationResult.success({
    required String versao,
    required String uf,
    required bool apenasExemplo,
    String? aviso,
    required List<CampanhaSanitaria> campanhas,
  }) =>
      CalendarValidationResult._(
        isValid: true,
        versao: versao,
        uf: uf,
        apenasExemplo: apenasExemplo,
        aviso: aviso,
        campanhas: campanhas,
      );
}

class CalendarValidator {
  CalendarValidator._();

  static const Uuid _uuid = Uuid();
  static const Set<String> _validTypes = {'vacinacao', 'declaracao', 'outro'};

  static const int maxCalendarFileBytes = 2 * 1024 * 1024; // 2 MB
  static const int maxCampaigns = 100;
  static const int maxVersionLength = 64;
  static const int maxNameLength = 120;
  static const int maxCodeLength = 64;
  static const int maxNoticeLength = 500;

  static CalendarValidationResult validateAndParse(
    String rawJson, {
    String origem = 'importado_json',
  }) {
    if (rawJson.trim().isEmpty) {
      return CalendarValidationResult.failure('O arquivo JSON está vazio.');
    }

    if (utf8.encode(rawJson).length > maxCalendarFileBytes) {
      return CalendarValidationResult.failure(
        'O arquivo JSON excede o limite máximo permitido de 2 MB.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      return CalendarValidationResult.failure(
        'JSON malformado: ${e.message}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return CalendarValidationResult.failure(
        'Estrutura inválida: o JSON deve ser um objeto raiz.',
      );
    }

    final versao = decoded['versao'];
    if (versao is! String ||
        versao.trim().isEmpty ||
        versao.trim().length > maxVersionLength) {
      return CalendarValidationResult.failure(
        'Campo obrigatório ausente ou inválido: "versao" (máx. $maxVersionLength caracteres).',
      );
    }

    final uf = decoded['uf'];
    if (uf is! String || uf.trim().length != 2) {
      return CalendarValidationResult.failure(
        'Campo obrigatório ausente ou inválido: "uf" (ex.: "MT").',
      );
    }

    final apenasExemplo = decoded['apenas_exemplo'];
    if (apenasExemplo is! bool) {
      return CalendarValidationResult.failure(
        'Campo obrigatório ausente ou inválido: "apenas_exemplo" (true/false).',
      );
    }

    final avisoRaw = decoded['aviso'];
    if (avisoRaw != null &&
        (avisoRaw is! String || avisoRaw.trim().length > maxNoticeLength)) {
      return CalendarValidationResult.failure(
        'Campo "aviso" inválido (máx. $maxNoticeLength caracteres).',
      );
    }
    final aviso = avisoRaw is String ? avisoRaw.trim() : null;

    final campanhasRaw = decoded['campanhas'];
    if (campanhasRaw is! List || campanhasRaw.isEmpty) {
      return CalendarValidationResult.failure(
        'Campo "campanhas" deve ser uma lista não vazia.',
      );
    }
    if (campanhasRaw.length > maxCampaigns) {
      return CalendarValidationResult.failure(
        'Número máximo de campanhas excedido (máx. $maxCampaigns).',
      );
    }

    final nowIso = AppDateUtils.nowUtcIso();
    final parsed = <CampanhaSanitaria>[];

    for (var i = 0; i < campanhasRaw.length; i++) {
      final item = campanhasRaw[i];
      if (item is! Map<String, dynamic>) {
        return CalendarValidationResult.failure(
          'Campanha #${i + 1} inválida: esperado objeto JSON.',
        );
      }

      final nome = item['nome'];
      if (nome is! String ||
          nome.trim().isEmpty ||
          nome.trim().length > maxNameLength) {
        return CalendarValidationResult.failure(
          'Campanha #${i + 1}: campo "nome" obrigatório (máx. $maxNameLength caracteres).',
        );
      }

      final tipo = item['tipo'];
      if (tipo is! String || !_validTypes.contains(tipo)) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": "tipo" inválido (use vacinacao, declaracao ou outro).',
        );
      }

      final dataInicio = item['data_inicio'];
      final dataFim = item['data_fim'];
      final startDt =
          dataInicio is String ? AppDateUtils.parseIsoDate(dataInicio) : null;
      final endDt =
          dataFim is String ? AppDateUtils.parseIsoDate(dataFim) : null;
      if (startDt == null || endDt == null) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": datas devem estar em formato ISO YYYY-MM-DD.',
        );
      }
      if (endDt.isBefore(startDt)) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": data_fim anterior a data_inicio.',
        );
      }

      final leadRaw = item['antecedencia_padrao_dias'] ?? 15;
      if (leadRaw is! int || leadRaw < 0 || leadRaw > 365) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": antecedencia_padrao_dias deve ser inteiro entre 0 e 365.',
        );
      }

      final codigo = item['codigo_oficial'];
      if (codigo != null &&
          (codigo is! String || codigo.trim().length > maxCodeLength)) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": "codigo_oficial" inválido (máx. $maxCodeLength caracteres).',
        );
      }
      final fonteUrl = item['fonte_url'];
      if (fonteUrl != null &&
          (fonteUrl is! String || fonteUrl.trim().length > 256)) {
        return CalendarValidationResult.failure(
          'Campanha "${nome.trim()}": "fonte_url" inválido.',
        );
      }

      parsed.add(
        CampanhaSanitaria(
          uuid: _uuid.v4(),
          codigoOficial: codigo is String ? codigo.trim() : null,
          nome: nome.trim(),
          tipo: tipo,
          uf: uf.trim().toUpperCase(),
          dataInicio: AppDateUtils.formatIsoDate(startDt),
          dataFim: AppDateUtils.formatIsoDate(endDt),
          antecedenciaPadraoDias: leadRaw,
          versaoCalendario: versao.trim(),
          origem: origem,
          apenasExemplo: apenasExemplo,
          fonteUrl: fonteUrl is String ? fonteUrl.trim() : null,
          ativo: true,
          updatedAt: nowIso,
        ),
      );
    }

    return CalendarValidationResult.success(
      versao: versao.trim(),
      uf: uf.trim().toUpperCase(),
      apenasExemplo: apenasExemplo,
      aviso: aviso,
      campanhas: parsed,
    );
  }
}
