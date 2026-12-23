import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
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

class HtmlReportResult {
  const HtmlReportResult({
    required this.html,
    required this.hashSha256,
    required this.filePath,
    required this.record,
  });

  final String html;
  final String hashSha256;
  final String filePath;
  final RelatorioSanitario record;
}

class HtmlReportBuilder {
  HtmlReportBuilder._();

  static const HtmlEscape _esc = HtmlEscape(HtmlEscapeMode.element);
  static const Uuid _uuid = Uuid();

  static String _e(String? value) => _esc.convert(value ?? '');

  static String buildHtmlString({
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
  }) {
    final nowBr = AppDateUtils.isoToBrDateTime(AppDateUtils.nowUtcIso());
    final calendarVersion = activeCampaigns.isNotEmpty
        ? activeCampaigns.first.versaoCalendario
        : 'nenhuma';
    final isExample = activeCampaigns.any((c) => c.apenasExemplo);

    final animalsById = {for (final a in animals) if (a.id != null) a.id!: a};
    final lotesById = {for (final l in lotes) if (l.id != null) l.id!: l};

    final digestSource = [
      produtor.nome,
      propriedade.nome,
      grouping,
      periodStartIso,
      periodEndIso,
      calendarVersion,
      events.map((e) => '${e.uuid}:${e.dataEvento}:${e.tipoEvento}').join('|'),
      pendingAlerts.map((a) => '${a.uuid}:${a.dataDisparo}').join('|'),
    ].join('\n');
    final hash = HashUtils.sha256OfString(digestSource);

    final buf = StringBuffer()
      ..writeln('<!DOCTYPE html>')
      ..writeln('<html lang="pt-BR"><head><meta charset="UTF-8">')
      ..writeln('<meta name="viewport" content="width=device-width,initial-scale=1">')
      ..writeln('<title>Relatório Sanitário — ${_e(propriedade.nome)}</title>')
      ..writeln('<style>')
      ..writeln('body{font-family:sans-serif;color:#1b2620;margin:24px;line-height:1.4;}')
      ..writeln('h1,h2{color:#1b5e20;}')
      ..writeln('.warn{background:#fff8e1;border:1px solid #f57f17;padding:10px;margin:12px 0;}')
      ..writeln('table{width:100%;border-collapse:collapse;margin:10px 0 18px;}')
      ..writeln('th,td{border:1px solid #cfd8dc;padding:6px 8px;text-align:left;font-size:13px;}')
      ..writeln('th{background:#2e7d32;color:#fff;}')
      ..writeln('footer{border-top:1px solid #90a4ae;margin-top:20px;padding-top:10px;font-size:12px;}')
      ..writeln('</style></head><body>')
      ..writeln('<h1>Relatório Sanitário — ${_e(propriedade.nome)}</h1>')
      ..writeln('<p><strong>Produtor:</strong> ${_e(produtor.nome)} | '
          '<strong>Município/UF:</strong> ${_e(propriedade.municipio)}/${_e(propriedade.uf)}<br>'
          '<strong>Período:</strong> ${_e(AppDateUtils.isoToBrDate(periodStartIso))} a '
          '${_e(AppDateUtils.isoToBrDate(periodEndIso))} | '
          '<strong>Agrupamento:</strong> ${_e(grouping)} | '
          '<strong>Emissão:</strong> ${_e(nowBr)}<br>'
          '<strong>Versão do calendário:</strong> ${_e(calendarVersion)}</p>');

    if (isExample) {
      buf.writeln(
        '<div class="warn"><strong>AVISO:</strong> Calendário de exemplo '
        '(apenas_exemplo: true). Valide datas e obrigatoriedades oficiais '
        'junto ao INDEA-MT antes do piloto.</div>',
      );
    }

    buf.writeln('<h2>1. Histórico Sanitário Realizado (${events.length})</h2>');
    if (events.isEmpty) {
      buf.writeln('<p>Nenhum evento registrado no período selecionado.</p>');
    } else {
      buf.writeln(
        '<table><thead><tr><th>Data</th><th>Animal</th><th>Lote</th>'
        '<th>Evento</th><th>Detalhes</th></tr></thead><tbody>',
      );
      for (final ev in events) {
        final animal = animalsById[ev.animalId];
        final loteNome = animal?.loteId != null
            ? (lotesById[animal!.loteId!]?.nome ?? '-')
            : '-';
        final extra = <String>[
          if (ev.vacinacao != null) 'Vacina: ${ev.vacinacao!.tipoVacina}',
          if (ev.tratamento != null) 'Med.: ${ev.tratamento!.medicamento}',
          if (ev.movimentacao != null)
            'Mov.: ${ev.movimentacao!.tipoMovimentacao}',
          if (ev.descricao != null && ev.descricao!.isNotEmpty) ev.descricao!,
        ].join(' | ');

        buf.writeln(
          '<tr><td>${_e(AppDateUtils.isoToBrDate(ev.dataEvento))}</td>'
          '<td>${_e(animal?.identificacao ?? '#${ev.animalId}')}</td>'
          '<td>${_e(loteNome)}</td>'
          '<td>${_e(ev.tipoEvento)}</td>'
          '<td>${_e(extra)}</td></tr>',
        );
      }
      buf.writeln('</tbody></table>');
    }

    buf.writeln('<h2>2. Pendências Sanitárias (${pendingAlerts.length})</h2>');
    if (pendingAlerts.isEmpty) {
      buf.writeln('<p>Nenhuma pendência sanitária registrada.</p>');
    } else {
      buf.writeln(
        '<table><thead><tr><th>Data Disparo</th><th>Título</th>'
        '<th>Mensagem</th></tr></thead><tbody>',
      );
      for (final a in pendingAlerts) {
        buf.writeln(
          '<tr><td>${_e(AppDateUtils.isoToBrDate(a.dataDisparo))}</td>'
          '<td>${_e(a.titulo)}</td>'
          '<td>${_e(a.mensagem)}</td></tr>',
        );
      }
      buf.writeln('</tbody></table>');
    }

    buf
      ..writeln('<footer>')
      ..writeln('<p><strong>Assinatura declarativa:</strong> ${_e(produtor.nome)} '
          '— Produtor Rural (${_e(nowBr)})<br>'
          '${_e(AppConstants.declarativeSignatureNote)}<br>'
          '<strong>SHA-256:</strong> ${_e(hash)}</p>')
      ..writeln('</footer></body></html>');

    return buf.toString();
  }

  static Future<HtmlReportResult> buildAndSave({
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
    final html = buildHtmlString(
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

    final bytes = Uint8List.fromList(utf8.encode(html));
    final hash = HashUtils.sha256OfBytes(bytes);
    final dir = targetDir ?? await getApplicationDocumentsDirectory();
    final safeName = FileSafetyUtils.sanitizeFileName(
      'sanibov_relatorio_${DateTime.now().millisecondsSinceEpoch}.html',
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
        formato: 'html',
        caminhoArquivo: filePath,
        hashSha256: hash,
        assinaturaDeclarada: '${produtor.nome} — Produtor Rural',
        dataEmissao: AppDateUtils.nowUtcIso(),
      ),
    );

    return HtmlReportResult(
      html: html,
      hashSha256: hash,
      filePath: filePath,
      record: record,
    );
  }
}
