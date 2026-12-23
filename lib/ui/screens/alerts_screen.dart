import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../domain/models/alerta.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  Future<void> _editLeadDays(BuildContext context, Alerta alerta) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(text: '${alerta.antecedenciaDias}');
    final saved = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.leadDaysLabel),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.leadDaysLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(ctrl.text.trim());
              if (parsed != null && parsed >= 0) {
                Navigator.pop(ctx, parsed);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved != null && context.mounted) {
      await context.read<AppState>().updateAlertLeadDays(alerta, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();

    final pending = state.alerts
        .where((a) => a.status == 'pendente' || a.status == 'disparado')
        .toList();
    final history = state.alerts
        .where((a) => a.status == 'concluido' || a.status == 'ignorado')
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!state.notificationPermissionGranted)
          Card(
            color: const Color(0xFFFFF3CD),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.notificationPermissionDenied),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => state.requestNotificationPermission(),
                    icon: const Icon(Icons.notifications_active),
                    label: Text(l10n.requestPermission),
                  ),
                ],
              ),
            ),
          ),
        if (state.isExampleCalendar)
          ExampleCalendarBanner(text: l10n.exampleCalendarBanner),
        if (pending.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(l10n.noPendingAlerts),
            ),
          )
        else
          for (final a in pending)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active,
                          color: AppTheme.warningAmber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            a.titulo,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Text(
                          AppDateUtils.isoToBrDate(a.dataDisparo),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(a.mensagem),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.leadDaysLabel}: ${a.antecedenciaDias}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () =>
                              state.updateAlertStatus(a.id!, 'concluido'),
                          icon: const Icon(Icons.check),
                          label: Text(l10n.markDone),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _editLeadDays(context, a),
                          icon: const Icon(Icons.tune),
                          label: Text(l10n.edit),
                        ),
                        TextButton(
                          onPressed: () =>
                              state.updateAlertStatus(a.id!, 'ignorado'),
                          child: Text(l10n.ignoreAlert),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l10n.eventHistory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final a in history)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  a.status == 'concluido'
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                ),
                title: Text(a.titulo),
                subtitle: Text(
                  '${AppDateUtils.isoToBrDate(a.dataDisparo)} • ${a.status}',
                ),
              ),
            ),
        ],
      ],
    );
  }
}
