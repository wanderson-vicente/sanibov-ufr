import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../../core/file_safety_utils.dart';
import '../../core/hash_utils.dart';
import '../../domain/models/alerta.dart';
import '../../domain/models/animal.dart';
import '../../domain/models/campanha_sanitaria.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../domain/models/lote.dart';
import '../../domain/models/produtor_rural.dart';
import '../../domain/models/propriedade.dart';
import '../../domain/models/relatorio_sanitario.dart';
import '../repositories/sanibov_repository.dart';

class BuiltReportResult {
  const BuiltReportResult({
    required this.bytes,
    required this.hashSha256,
    required this.filePath,
    required this.record,
  });

  final Uint8List bytes;
  final String hashSha256;
  final String filePath;
  final RelatorioSanitario record;
}

class PdfReportBuilder {
  PdfReportBuilder._();

  static const Uuid _uuid = Uuid();

  static Future<pw.Font> _loadFont(String assetPath, Uint8List? override) async {
    if (override != null) {
      return pw.Font.ttf(override.buffer.asByteData());
    }
    final data = await rootBundle.load(assetPath);
    return pw.Font.ttf(data);
  }

  static Future<Uint8List> buildBytes({
    required ProdutorRural produtor,
    required Propriedade propriedade,
    required String grouping, // animal|lote|evento|geral
    required String periodStartIso,
    required String periodEndIso,
    required List<Animal> animals,
    required List<Lote> lotes,
    required List<EventoSanitario> events,
    required List<Alerta> pendingAlerts,
    required List<CampanhaSanitaria> activeCampaigns,
    Uint8List? regularFontBytes,
    Uint8List? boldFontBytes,
  }) async {
    final fontRegular = await _loadFont(
      AppConstants.fontRegularAssetPath,
      regularFontBytes,
    );
    final fontBold = await _loadFont(
      AppConstants.fontBoldAssetPath,
      boldFontBytes,
    );

    final theme = pw.ThemeData.withFont(
      base: fontRegular,
      bold: fontBold,
    );

    final doc = pw.Document(theme: theme);
    final nowBr = AppDateUtils.isoToBrDateTime(AppDateUtils.nowUtcIso());
    final periodLabel =
        '${AppDateUtils.isoToBrDate(periodStartIso)} a ${AppDateUtils.isoToBrDate(periodEndIso)}';

    final calendarVersion = activeCampaigns.isNotEmpty
        ? activeCampaigns.first.versaoCalendario
        : 'nenhuma';
    final isExampleCalendar = activeCampaigns.any((c) => c.apenasExemplo);

    final animalsById = {for (final a in animals) if (a.id != null) a.id!: a};
    final lotesById = {for (final l in lotes) if (l.id != null) l.id!: l};

    final contentDigestSource = [
      produtor.nome,
      propriedade.nome,
      grouping,
      periodStartIso,
      periodEndIso,
      calendarVersion,
      events.map((e) => '${e.uuid}:${e.dataEvento}:${e.tipoEvento}').join('|'),
      pendingAlerts.map((a) => '${a.uuid}:${a.dataDisparo}').join('|'),
    ].join('\n');
    final contentHash = HashUtils.sha256OfString(contentDigestSource);

    String groupLabel(EventoSanitario e) {
      final animal = animalsById[e.animalId];
      switch (grouping) {
        case 'animal':
          return 'Animal: ${animal?.identificacao ?? '#${e.animalId}'}';
        case 'lote':
          final lNome = animal?.loteId != null
              ? (lotesById[animal!.loteId!]?.nome ?? 'Sem lote')
              : 'Sem lote';
          return 'Lote: $lNome';
        case 'evento':
          return 'Tipo de evento: ${e.tipoEvento.toUpperCase()}';
        default:
          return 'Geral';
      }
    }

    final grouped = <String, List<EventoSanitario>>{};
    for (final ev in events) {
      final key = groupLabel(ev);
      grouped.putIfAbsent(key, () => []).add(ev);
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            'Relatório Sanitário — ${propriedade.nome}',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Produtor: ${produtor.nome}  |  Município/UF: ${propriedade.municipio}/${propriedade.uf}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Período: $periodLabel  |  Agrupamento: $grouping  |  Emissão: $nowBr',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Versão do calendário sanitário: $calendarVersion',
            style: const pw.TextStyle(fontSize: 10),
          ),
          if (isExampleCalendar) ...[
            pw.SizedBox(height: 8),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.amber100,
                border: pw.Border.all(color: PdfColors.amber800),
              ),
              child: pw.Text(
                'AVISO: Este relatório utiliza um calendário de EXEMPLO '
                '(apenas_exemplo: true). Valide datas e obrigatoriedades '
                'oficiais junto ao INDEA-MT.',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.amber900,
                ),
              ),
            ),
          ],
          pw.SizedBox(height: 14),
          pw.Text(
            '1. Histórico Sanitário Realizado (${events.length} registro(s))',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 6),
          if (events.isEmpty)
            pw.Text(
              'Nenhum evento registrado no período selecionado.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            for (final entry in grouped.entries) ...[
              pw.SizedBox(height: 6),
              pw.Text(
                entry.key,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.green800,
                ),
                cellStyle: const pw.TextStyle(fontSize: 8.5),
                headers: const ['Data', 'Animal', 'Evento', 'Detalhes / Obs.'],
                data: entry.value.map((e) {
                  final tag = animalsById[e.animalId]?.identificacao ?? '#${e.animalId}';
                  final extra = <String>[
                    if (e.vacinacao != null) 'Vacina: ${e.vacinacao!.tipoVacina}',
                    if (e.tratamento != null) 'Med.: ${e.tratamento!.medicamento}',
                    if (e.movimentacao != null)
                      'Mov.: ${e.movimentacao!.tipoMovimentacao}',
                    if (e.descricao != null && e.descricao!.isNotEmpty)
                      e.descricao!,
                  ].join(' | ');
                  return [
                    AppDateUtils.isoToBrDate(e.dataEvento),
                    tag,
                    e.tipoEvento,
                    extra,
                  ];
                }).toList(),
              ),
            ],
          pw.SizedBox(height: 16),
          pw.Text(
            '2. Pendências Sanitárias (${pendingAlerts.length} alerta(s))',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 6),
          if (pendingAlerts.isEmpty)
            pw.Text(
              'Nenhuma pendência sanitária registrada.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.orange800,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              headers: const ['Data Disparo', 'Título', 'Mensagem'],
              data: pendingAlerts
                  .map((a) => [
                        AppDateUtils.isoToBrDate(a.dataDisparo),
                        a.titulo,
                        a.mensagem,
                      ])
                  .toList(),
            ),
          pw.SizedBox(height: 18),
          pw.Divider(),
          pw.Text(
            'Observação: Este relatório reflete exclusivamente os registros '
            'informados localmente pelo produtor no aplicativo SaniBov.',
            style: const pw.TextStyle(fontSize: 8.5),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Assinatura declarativa: ${produtor.nome} — Produtor Rural  |  $nowBr',
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            AppConstants.declarativeSignatureNote,
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'SHA-256 do conteúdo: $contentHash',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<BuiltReportResult> buildAndSave({
    required SaniBovRepository repository,
    required ProdutorRural produtor,
    required Propriedade propriedade,
    required String grouping,
    required String periodStartIso,
    required String periodEndIso,
    required List<Animal> animals,
    required List<Lote> lotes,
    required List<EventoSanitario> events,
    required List<Alerta> pendingAlerts,
    required List<CampanhaSanitaria> activeCampaigns,
    Directory? targetDir,
  }) async {
    final bytes = await buildBytes(
      produtor: produtor,
      propriedade: propriedade,
      grouping: grouping,
      periodStartIso: periodStartIso,
      periodEndIso: periodEndIso,
      animals: animals,
      lotes: lotes,
      events: events,
      pendingAlerts: pendingAlerts,
      activeCampaigns: activeCampaigns,
    );

    final hash = HashUtils.sha256OfBytes(bytes);
    final dir = targetDir ?? await getApplicationDocumentsDirectory();
    final safeName = FileSafetyUtils.sanitizeFileName(
      'sanibov_relatorio_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    final filePath = p.join(dir.path, safeName);
    await File(filePath).writeAsBytes(bytes, flush: true);

    final calendarVersion = activeCampaigns.isNotEmpty
        ? activeCampaigns.first.versaoCalendario
        : null;

    final record = await repository.insertReportRecord(
      RelatorioSanitario(
        uuid: _uuid.v4(),
        produtorId: produtor.id!,
        propriedadeId: propriedade.id,
        tipoAgrupamento: grouping,
        periodoInicio: periodStartIso,
        periodoFim: periodEndIso,
        versaoCalendario: calendarVersion,
        formato: 'pdf',
        caminhoArquivo: filePath,
        hashSha256: hash,
        assinaturaDeclarada: '${produtor.nome} — Produtor Rural',
        dataEmissao: AppDateUtils.nowUtcIso(),
      ),
    );

    return BuiltReportResult(
      bytes: bytes,
      hashSha256: hash,
      filePath: filePath,
      record: record,
    );
  }
}
