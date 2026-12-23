import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/date_utils.dart';
import '../../core/file_safety_utils.dart';
import '../../core/hash_utils.dart';
import '../../domain/models/animal.dart';
import '../../domain/models/backup_exportacao.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../domain/models/lote.dart';
import '../repositories/sanibov_repository.dart';

class CsvExportResult {
  const CsvExportResult({
    required this.filePath,
    required this.recordCount,
    required this.hashSha256,
    required this.csvContent,
  });

  final String filePath;
  final int recordCount;
  final String hashSha256;
  final String csvContent;
}

class CsvExporter {
  CsvExporter._();

  /// Mitigates spreadsheet formula injection (CWE-1236) by prefixing `'`
  /// to text cells starting (directly or after leading whitespace) with
  /// `=`, `+`, `-`, `@`, `\t`, or `\r`.
  static String sanitizeCell(Object? value) {
    if (value == null) return '';
    final str = value.toString();
    if (str.isEmpty) return '';
    final first = str[0];
    final trimmed = str.trimLeft();
    final trimmedFirst = trimmed.isNotEmpty ? trimmed[0] : '';
    const dangerous = {'=', '+', '-', '@', '\t', '\r'};
    if (dangerous.contains(first) || dangerous.contains(trimmedFirst)) {
      return "'$str";
    }
    return str;
  }

  static String buildAnimalsCsvString({
    required List<Animal> animals,
    required Map<int, Lote> lotesById,
    bool includeUtf8Bom = true,
  }) {
    final rows = <List<dynamic>>[
      [
        'Brinco/ID',
        'Raça',
        'Sexo',
        'Nascimento',
        'Peso (kg)',
        'Status Vacinal',
        'Lote',
        'Ativo',
        'UUID',
      ],
    ];

    for (final a in animals) {
      final loteNome = a.loteId != null ? (lotesById[a.loteId!]?.nome ?? '') : '';
      rows.add([
        sanitizeCell(a.identificacao),
        sanitizeCell(a.raca ?? ''),
        sanitizeCell(a.sexo),
        sanitizeCell(a.dataNascimento != null
            ? AppDateUtils.isoToBrDate(a.dataNascimento)
            : ''),
        a.pesoKg != null ? a.pesoKg!.toStringAsFixed(1) : '',
        sanitizeCell(a.statusVacinal),
        sanitizeCell(loteNome),
        a.ativo ? 'Sim' : 'Não',
        sanitizeCell(a.uuid),
      ]);
    }

    final csv = CsvEncoder().convert(rows);
    return includeUtf8Bom ? '\uFEFF$csv' : csv;
  }

  static String buildEventsCsvString({
    required List<EventoSanitario> events,
    required Map<int, Animal> animalsById,
    bool includeUtf8Bom = true,
  }) {
    final rows = <List<dynamic>>[
      [
        'Data',
        'Animal',
        'Tipo de Evento',
        'Detalhe',
        'Descrição',
        'Responsável',
        'UUID',
      ],
    ];

    for (final e in events) {
      final animalTag = animalsById[e.animalId]?.identificacao ?? '#${e.animalId}';
      String detalhe = '';
      if (e.vacinacao != null) {
        detalhe = 'Vacina: ${e.vacinacao!.tipoVacina}';
        if (e.vacinacao!.dataProxDose != null) {
          detalhe += ' | Próx: ${AppDateUtils.isoToBrDate(e.vacinacao!.dataProxDose)}';
        }
      } else if (e.tratamento != null) {
        detalhe = 'Med: ${e.tratamento!.medicamento}';
        if (e.tratamento!.dataRevisao != null) {
          detalhe += ' | Rev: ${AppDateUtils.isoToBrDate(e.tratamento!.dataRevisao)}';
        }
      } else if (e.movimentacao != null) {
        detalhe = 'Mov: ${e.movimentacao!.tipoMovimentacao}';
        if (e.movimentacao!.numeroGta != null) {
          detalhe += ' | GTA: ${e.movimentacao!.numeroGta}';
        }
      }

      rows.add([
        sanitizeCell(AppDateUtils.isoToBrDate(e.dataEvento)),
        sanitizeCell(animalTag),
        sanitizeCell(e.tipoEvento),
        sanitizeCell(detalhe),
        sanitizeCell(e.descricao ?? ''),
        sanitizeCell(e.responsavel ?? ''),
        sanitizeCell(e.uuid),
      ]);
    }

    final csv = CsvEncoder().convert(rows);
    return includeUtf8Bom ? '\uFEFF$csv' : csv;
  }

  static Future<CsvExportResult> exportAnimalsToFile({
    required SaniBovRepository repository,
    required List<Animal> animals,
    required Map<int, Lote> lotesById,
    Directory? targetDir,
  }) async {
    final content = buildAnimalsCsvString(
      animals: animals,
      lotesById: lotesById,
    );
    return _writeAndRecord(
      repository: repository,
      content: content,
      recordCount: animals.length,
      prefix: 'sanibov_animais',
      targetDir: targetDir,
    );
  }

  static Future<CsvExportResult> exportEventsToFile({
    required SaniBovRepository repository,
    required List<EventoSanitario> events,
    required Map<int, Animal> animalsById,
    Directory? targetDir,
  }) async {
    final content = buildEventsCsvString(
      events: events,
      animalsById: animalsById,
    );
    return _writeAndRecord(
      repository: repository,
      content: content,
      recordCount: events.length,
      prefix: 'sanibov_eventos',
      targetDir: targetDir,
    );
  }

  static Future<CsvExportResult> _writeAndRecord({
    required SaniBovRepository repository,
    required String content,
    required int recordCount,
    required String prefix,
    Directory? targetDir,
  }) async {
    final dir = targetDir ?? await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final safeName = FileSafetyUtils.sanitizeFileName('${prefix}_$stamp.csv');
    final filePath = p.join(dir.path, safeName);
    final bytes = Uint8List.fromList(utf8.encode(content));
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    final hash = HashUtils.sha256OfBytes(bytes);
    await repository.insertBackupRecord(
      BackupExportacao(
        tipo: 'csv',
        caminhoArquivo: filePath,
        qtdRegistros: recordCount,
        hashSha256: hash,
        criptografado: false,
        criadoEm: AppDateUtils.nowUtcIso(),
      ),
    );

    return CsvExportResult(
      filePath: filePath,
      recordCount: recordCount,
      hashSha256: hash,
      csvContent: content,
    );
  }
}
