import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _addLotDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addLot),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: l10n.lotNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                Navigator.pop(ctx, ctrl.text.trim());
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && mounted) {
      await context.read<AppState>().saveLote(nome: name);
    }
  }

  Future<void> _importCalendar() async {
    final l10n = AppLocalizations.of(context)!;
    final res = await context.read<AppState>().importCalendarFromFile();
    if (!mounted || res.cancelled) return;
    final msg = res.success
        ? '${l10n.calendarImportedOk} (${res.versao})'
        : '${l10n.calendarImportError} ${res.error ?? ''}';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmDemo() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.loadDemoConfirmTitle),
        content: Text(l10n.loadDemoConfirmBody),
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
    if (ok == true && mounted) {
      await context.read<AppState>().loadDemoData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.demoDataLoaded)),
        );
      }
    }
  }

  Future<void> _doubleConfirmClear() async {
    final l10n = AppLocalizations.of(context)!;
    final first = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearConfirm1Title),
        content: Text(l10n.clearConfirm1Body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (first != true || !mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearConfirm2Title),
        content: Text(l10n.clearConfirm2Body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearConfirm2Button),
          ),
        ],
      ),
    );
    if (second != true || !mounted) return;

    await context.read<AppState>().clearAllLocalData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.localDataCleared)),
      );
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
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(state.produtor?.nome ?? '-'),
            subtitle: Text(
              '${state.propriedade?.nome ?? '-'}\n'
              '${state.propriedade?.municipio ?? ''}/${state.propriedade?.uf ?? ''}',
            ),
            isThreeLine: true,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.lotsSection,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    OutlinedButton.icon(
                      onPressed: _addLotDialog,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addLot),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final l in state.lotes)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.nome),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => state.deleteLote(l.id!),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.preferencesSection,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: state.prefs.localeCode,
                  decoration: InputDecoration(labelText: l10n.languageLabel),
                  items: [
                    DropdownMenuItem(
                      value: 'pt',
                      child: Text(l10n.langPortuguese),
                    ),
                    DropdownMenuItem(
                      value: 'es',
                      child: Text(l10n.langSpanish),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.updatePreferences(
                        state.prefs.copyWith(localeCode: v),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: AppConstants.supportedTimezones
                          .contains(state.prefs.timezoneName)
                      ? state.prefs.timezoneName
                      : AppConstants.defaultTimezone,
                  decoration: InputDecoration(labelText: l10n.timezoneLabel),
                  items: [
                    for (final tzName in AppConstants.supportedTimezones)
                      DropdownMenuItem(value: tzName, child: Text(tzName)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.updatePreferences(
                        state.prefs.copyWith(timezoneName: v),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.calendarSection,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (state.isExampleCalendar)
                  ExampleCalendarBanner(text: l10n.exampleCalendarBadge),
                Text('${l10n.calendarVersionLabel}: ${state.calendarVersion}'),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _importCalendar,
                  icon: const Icon(Icons.upload_file),
                  label: Text(l10n.importCalendarJson),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.dataSection,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _confirmDemo,
                  icon: const Icon(Icons.science_outlined),
                  label: Text(l10n.loadDemoData),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => showPrivacyNoticeDialog(
                    context,
                    title: l10n.privacyNoticeTitle,
                    body: l10n.privacyNoticeBody,
                    closeLabel: l10n.close,
                  ),
                  icon: const Icon(Icons.privacy_tip_outlined),
                  label: Text(l10n.privacyNoticeButton),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade800,
                    side: BorderSide(color: Colors.red.shade800),
                  ),
                  onPressed: _doubleConfirmClear,
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text(l10n.clearLocalData),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
