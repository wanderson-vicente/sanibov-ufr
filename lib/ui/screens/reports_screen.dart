import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../data/exporters/csv_exporter.dart';
import '../../data/exporters/html_report_builder.dart';
import '../../data/exporters/pdf_report_builder.dart';
import '../../l10n/app_localizations.dart';
import '../../services/share_service.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _grouping = 'geral';
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  bool _busy = false;
  Uint8List? _lastPdfBytes;
  String? _lastFilePath;
  String? _lastHash;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startCtrl = TextEditingController(
      text: AppDateUtils.isoToBrDate(
        AppDateUtils.formatIsoDate(DateTime(now.year, 1, 1)),
      ),
    );
    _endCtrl = TextEditingController(
      text: AppDateUtils.isoToBrDate(AppDateUtils.formatIsoDate(now)),
    );
  }

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  Future<bool> _confirmPlainTextExport() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.exportPlainTextConfirmTitle),
        content: Text(l10n.exportPlainTextConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _generatePdf() async {
    if (!await _confirmPlainTextExport() || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final state = context.read<AppState>();
    final startIso = AppDateUtils.brToIsoDate(_startCtrl.text.trim());
    final endIso = AppDateUtils.brToIsoDate(_endCtrl.text.trim());
    if (startIso == null || endIso == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.invalidDate)));
      return;
    }

    setState(() => _busy = true);
    try {
      final events = await state.repository.listAllEvents(
        startIso: startIso,
        endIso: endIso,
      );
      final pendingAlerts =
          state.alerts.where((a) => a.status == 'pendente').toList();

      final result = await PdfReportBuilder.buildAndSave(
        repository: state.repository,
        produtor: state.produtor!,
        propriedade: state.propriedade!,
        grouping: _grouping,
        periodStartIso: startIso,
        periodEndIso: endIso,
        animals: state.animals,
        lotes: state.lotes,
        events: events,
        pendingAlerts: pendingAlerts,
        activeCampaigns: state.activeCampaigns,
      );

      await state.refreshAll();
      setState(() {
        _lastPdfBytes = result.bytes;
        _lastFilePath = result.filePath;
        _lastHash = result.hashSha256;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _generateHtml() async {
    if (!await _confirmPlainTextExport() || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final state = context.read<AppState>();
    final startIso = AppDateUtils.brToIsoDate(_startCtrl.text.trim());
    final endIso = AppDateUtils.brToIsoDate(_endCtrl.text.trim());
    if (startIso == null || endIso == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.invalidDate)));
      return;
    }

    setState(() => _busy = true);
    try {
      final events = await state.repository.listAllEvents(
        startIso: startIso,
        endIso: endIso,
      );
      final pendingAlerts =
          state.alerts.where((a) => a.status == 'pendente').toList();

      final result = await HtmlReportBuilder.buildAndSave(
        repository: state.repository,
        produtor: state.produtor!,
        propriedade: state.propriedade!,
        grouping: _grouping,
        periodStartIso: startIso,
        periodEndIso: endIso,
        animals: state.animals,
        lotes: state.lotes,
        events: events,
        pendingAlerts: pendingAlerts,
        activeCampaigns: state.activeCampaigns,
      );

      await state.refreshAll();
      setState(() {
        _lastPdfBytes = null;
        _lastFilePath = result.filePath;
        _lastHash = result.hashSha256;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportAnimalsCsv() async {
    if (!await _confirmPlainTextExport() || !mounted) return;
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      final lotesById = {for (final l in state.lotes) if (l.id != null) l.id!: l};
      final result = await CsvExporter.exportAnimalsToFile(
        repository: state.repository,
        animals: state.animals,
        lotesById: lotesById,
      );
      await state.refreshAll();
      setState(() {
        _lastPdfBytes = null;
        _lastFilePath = result.filePath;
        _lastHash = result.hashSha256;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportEventsCsv() async {
    if (!await _confirmPlainTextExport() || !mounted) return;
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      final animalsById = {
        for (final a in state.animals) if (a.id != null) a.id!: a,
      };
      final result = await CsvExporter.exportEventsToFile(
        repository: state.repository,
        events: state.events,
        animalsById: animalsById,
      );
      await state.refreshAll();
      setState(() {
        _lastPdfBytes = null;
        _lastFilePath = result.filePath;
        _lastHash = result.hashSha256;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.prefs.demoDataActive)
          DemoDataBanner(text: l10n.demoDataBanner),
        if (state.isExampleCalendar)
          ExampleCalendarBanner(text: l10n.exampleCalendarBanner),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.reportsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _grouping,
                  decoration: InputDecoration(labelText: l10n.groupingLabel),
                  items: [
                    DropdownMenuItem(
                      value: 'geral',
                      child: Text(l10n.groupGeneral),
                    ),
                    DropdownMenuItem(
                      value: 'animal',
                      child: Text(l10n.groupByAnimal),
                    ),
                    DropdownMenuItem(
                      value: 'lote',
                      child: Text(l10n.groupByLot),
                    ),
                    DropdownMenuItem(
                      value: 'evento',
                      child: Text(l10n.groupByEvent),
                    ),
                  ],
                  onChanged: (v) => setState(() => _grouping = v ?? 'geral'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _startCtrl,
                        decoration:
                            InputDecoration(labelText: l10n.periodStartLabel),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _endCtrl,
                        decoration:
                            InputDecoration(labelText: l10n.periodEndLabel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.declarativeSignatureNote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _busy ? null : _generatePdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: Text(l10n.generatePdf),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _generateHtml,
                      icon: const Icon(Icons.code),
                      label: Text(l10n.generateHtml),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_lastFilePath != null) ...[
          const SizedBox(height: 12),
          Card(
            color: const Color(0xFFE8F5E9),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _lastFilePath!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_lastHash != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'SHA-256: $_lastHash',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_lastPdfBytes != null)
                        ElevatedButton.icon(
                          onPressed: () => ShareService.printPdf(_lastPdfBytes!),
                          icon: const Icon(Icons.print),
                          label: Text(l10n.printReport),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => ShareService.shareFile(
                          _lastFilePath!,
                          subject: 'SaniBov',
                        ),
                        icon: const Icon(Icons.share),
                        label: Text(l10n.shareFile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.exportCsvTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCC7A00)),
                  ),
                  child: Text(l10n.csvPlainTextWarning),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _busy ? null : _exportAnimalsCsv,
                      icon: const Icon(Icons.table_view),
                      label: Text(l10n.exportAnimalsCsv),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _exportEventsCsv,
                      icon: const Icon(Icons.history),
                      label: Text(l10n.exportEventsCsv),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.backupHistory,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (state.backups.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(l10n.noBackupsYet),
            ),
          )
        else
          for (final b in state.backups)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(
                  '${b.tipo.toUpperCase()} • ${b.qtdRegistros} reg.',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${AppDateUtils.isoToBrDateTime(b.criadoEm)}\nSHA-256: ${b.hashSha256}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
      ],
    );
  }
}
