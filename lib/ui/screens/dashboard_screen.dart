import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'event_form_screen.dart';
import 'herd_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();

    final activeAnimals = state.animals.where((a) => a.ativo).toList();
    final upToDate =
        activeAnimals.where((a) => a.statusVacinal == 'em_dia').length;
    final pending =
        activeAnimals.where((a) => a.statusVacinal == 'pendente').length;
    final overdue =
        activeAnimals.where((a) => a.statusVacinal == 'atrasado').length;

    final upcomingAlerts = state.alerts
        .where((a) => a.status == 'pendente' || a.status == 'disparado')
        .take(3)
        .toList();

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.propriedade?.nome ?? l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.produtor?.nome ?? ''} • '
                  '${state.propriedade?.municipio ?? ''}/${state.propriedade?.uf ?? ''}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.dashboardHerdSummary,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossCount = constraints.maxWidth >= 520 ? 4 : 2;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: crossCount == 4 ? 1.35 : 1.55,
              children: [
                _SummaryCard(
                  label: l10n.totalActiveAnimals,
                  value: '${activeAnimals.length}',
                  color: AppTheme.primaryGreen,
                  icon: Icons.pets,
                ),
                _SummaryCard(
                  label: l10n.statusUpToDate,
                  value: '$upToDate',
                  color: const Color(0xFF2E7D32),
                  icon: Icons.check_circle,
                ),
                _SummaryCard(
                  label: l10n.statusPending,
                  value: '$pending',
                  color: AppTheme.warningAmber,
                  icon: Icons.schedule,
                ),
                _SummaryCard(
                  label: l10n.statusOverdue,
                  value: '$overdue',
                  color: AppTheme.dangerRed,
                  icon: Icons.error,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Text(l10n.quickActions, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnimalFormScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.newAnimal),
            ),
            ElevatedButton.icon(
              onPressed: activeAnimals.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EventFormScreen(),
                        ),
                      );
                    },
              icon: const Icon(Icons.medical_services_outlined),
              label: Text(l10n.newEvent),
            ),
            OutlinedButton.icon(
              onPressed: () => onNavigateTab(3),
              icon: const Icon(Icons.description_outlined),
              label: Text(l10n.openReports),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.upcomingAlerts,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => onNavigateTab(1),
              child: Text(l10n.viewAllAlerts),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (upcomingAlerts.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.noPendingAlerts),
            ),
          )
        else
          for (final a in upcomingAlerts)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.warningAmber,
                ),
                title: Text(
                  a.titulo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${AppDateUtils.isoToBrDate(a.dataDisparo)} — ${a.mensagem}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 22),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
