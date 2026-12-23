import '../../core/date_utils.dart';
import '../models/campanha_sanitaria.dart';
import '../models/evento_sanitario.dart';

class VaccineStatusCalculator {
  VaccineStatusCalculator._();

  /// Computes `em_dia`, `pendente`, or `atrasado` for an animal based on
  /// its vaccination events, active vaccination campaigns, and [referenceDate].
  static String calculate({
    required List<EventoSanitario> animalEvents,
    required List<CampanhaSanitaria> activeCampaigns,
    DateTime? referenceDate,
  }) {
    final today = referenceDate != null
        ? DateTime(referenceDate.year, referenceDate.month, referenceDate.day)
        : DateTime.now();
    final ref = DateTime(today.year, today.month, today.day);

    final vacEvents = animalEvents
        .where((e) => e.deletedAt == null && e.tipoEvento == 'vacinacao')
        .toList()
      ..sort((a, b) => b.dataEvento.compareTo(a.dataEvento));

    // Check if any recorded vaccination has a next dose date that is overdue
    for (final ev in vacEvents) {
      final nextDose = AppDateUtils.parseIsoDate(ev.vacinacao?.dataProxDose);
      if (nextDose != null && nextDose.isBefore(ref)) {
        return 'atrasado';
      }
    }

    // Check active vaccination campaigns
    final vacCampaigns = activeCampaigns
        .where((c) => c.ativo && c.tipo == 'vacinacao')
        .toList();

    bool hasOverdueCampaign = false;
    bool hasPendingCampaign = false;

    for (final camp in vacCampaigns) {
      final end = AppDateUtils.parseIsoDate(camp.dataFim);
      final start = AppDateUtils.parseIsoDate(camp.dataInicio);
      if (start == null || end == null) continue;

      final covered = vacEvents.any((ev) {
        if (ev.vacinacao?.campanhaId != null &&
            ev.vacinacao!.campanhaId == camp.id) {
          return true;
        }
        final evDate = AppDateUtils.parseIsoDate(ev.dataEvento);
        if (evDate == null) return false;
        return !evDate.isBefore(start) && !evDate.isAfter(end);
      });

      if (!covered) {
        if (end.isBefore(ref)) {
          hasOverdueCampaign = true;
        } else if (!start.isAfter(ref)) {
          hasPendingCampaign = true;
        }
      }
    }

    if (hasOverdueCampaign) return 'atrasado';
    if (hasPendingCampaign) return 'pendente';

    if (vacEvents.isNotEmpty) {
      return 'em_dia';
    }

    return 'pendente';
  }
}
