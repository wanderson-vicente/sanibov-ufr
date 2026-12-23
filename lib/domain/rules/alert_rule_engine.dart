import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../models/alerta.dart';
import '../models/campanha_sanitaria.dart';

class AlertRuleEngine {
  AlertRuleEngine._();

  static const Uuid _uuid = Uuid();

  static Alerta buildVaccinationCampaignAlert({
    required int produtorId,
    required CampanhaSanitaria campanha,
    int? antecedenciaDias,
    String? nowUtcIso,
  }) {
    final lead = antecedenciaDias ??
        (campanha.antecedenciaPadraoDias >= 0
            ? campanha.antecedenciaPadraoDias
            : AppConstants.defaultVaccinationLeadDays);
    final start = AppDateUtils.parseIsoDate(campanha.dataInicio) ?? DateTime.now();
    final triggerDate = start.subtract(Duration(days: lead));
    final dataInicioBr = AppDateUtils.isoToBrDate(campanha.dataInicio);

    return Alerta(
      uuid: _uuid.v4(),
      produtorId: produtorId,
      campanhaId: campanha.id,
      tipoAlerta: 'vacinacao_obrigatoria',
      titulo: 'Lembrete de Vacinação: ${campanha.nome}',
      mensagem:
          'Olá, produtor! A campanha de ${campanha.nome} inicia em $dataInicioBr. '
          'Prepare seu rebanho e registre a aplicação no aplicativo.',
      dataDisparo: AppDateUtils.formatIsoDate(triggerDate),
      antecedenciaDias: lead,
      status: 'pendente',
      updatedAt: nowUtcIso ?? AppDateUtils.nowUtcIso(),
    );
  }

  static Alerta buildDeclarationCampaignAlert({
    required int produtorId,
    required CampanhaSanitaria campanha,
    int? antecedenciaDias,
    String? nowUtcIso,
  }) {
    final lead = antecedenciaDias ??
        (campanha.antecedenciaPadraoDias >= 0
            ? campanha.antecedenciaPadraoDias
            : AppConstants.defaultDeclarationLeadDays);
    final end = AppDateUtils.parseIsoDate(campanha.dataFim) ?? DateTime.now();
    final triggerDate = end.subtract(Duration(days: lead));
    final dataFimBr = AppDateUtils.isoToBrDate(campanha.dataFim);

    return Alerta(
      uuid: _uuid.v4(),
      produtorId: produtorId,
      campanhaId: campanha.id,
      tipoAlerta: 'declaracao_obrigatoria',
      titulo: 'Declaração Sanitária ao INDEA-MT',
      mensagem:
          'Atenção! O prazo da declaração sanitária ao INDEA-MT termina em $dataFimBr. '
          'Gere seu relatório no aplicativo para conferir os registros.',
      dataDisparo: AppDateUtils.formatIsoDate(triggerDate),
      antecedenciaDias: lead,
      status: 'pendente',
      updatedAt: nowUtcIso ?? AppDateUtils.nowUtcIso(),
    );
  }

  static Alerta buildTreatmentReviewAlert({
    required int produtorId,
    required int animalId,
    required String identificacaoAnimal,
    required int eventoId,
    required String dataRevisaoIso,
    int antecedenciaDias = 0,
    String? nowUtcIso,
  }) {
    final reviewDate =
        AppDateUtils.parseIsoDate(dataRevisaoIso) ?? DateTime.now();
    final lead = antecedenciaDias < 0 ? 0 : antecedenciaDias;
    final triggerDate = reviewDate.subtract(Duration(days: lead));
    final dataRevisaoBr = AppDateUtils.isoToBrDate(dataRevisaoIso);

    return Alerta(
      uuid: _uuid.v4(),
      produtorId: produtorId,
      animalId: animalId,
      eventoId: eventoId,
      tipoAlerta: 'tratamento_personalizado',
      titulo: 'Revisar Tratamento Veterinário',
      mensagem:
          'Revisão: o tratamento do animal ID $identificacaoAnimal está previsto '
          'para $dataRevisaoBr. Confira os registros e atualize o status.',
      dataDisparo: AppDateUtils.formatIsoDate(triggerDate),
      antecedenciaDias: lead,
      status: 'pendente',
      updatedAt: nowUtcIso ?? AppDateUtils.nowUtcIso(),
    );
  }

  static Alerta buildNextDoseAlert({
    required int produtorId,
    required int animalId,
    required String identificacaoAnimal,
    required int eventoId,
    required String tipoVacina,
    required String dataProxDoseIso,
    int antecedenciaDias = AppConstants.defaultVaccinationLeadDays,
    String? nowUtcIso,
  }) {
    final nextDate =
        AppDateUtils.parseIsoDate(dataProxDoseIso) ?? DateTime.now();
    final lead = antecedenciaDias < 0 ? 0 : antecedenciaDias;
    final triggerDate = nextDate.subtract(Duration(days: lead));
    final nextDateBr = AppDateUtils.isoToBrDate(dataProxDoseIso);

    return Alerta(
      uuid: _uuid.v4(),
      produtorId: produtorId,
      animalId: animalId,
      eventoId: eventoId,
      tipoAlerta: 'vacinacao_obrigatoria',
      titulo: 'Lembrete de Vacinação: $tipoVacina',
      mensagem:
          'Próxima dose de $tipoVacina para o animal ID $identificacaoAnimal '
          'prevista para $nextDateBr.',
      dataDisparo: AppDateUtils.formatIsoDate(triggerDate),
      antecedenciaDias: lead,
      status: 'pendente',
      updatedAt: nowUtcIso ?? AppDateUtils.nowUtcIso(),
    );
  }

  static Alerta? buildAlertForCampaign({
    required int produtorId,
    required CampanhaSanitaria campanha,
    int? overrideVacLeadDays,
    int? overrideDecLeadDays,
    String? nowUtcIso,
  }) {
    if (!campanha.ativo) return null;
    switch (campanha.tipo) {
      case 'vacinacao':
        return buildVaccinationCampaignAlert(
          produtorId: produtorId,
          campanha: campanha,
          antecedenciaDias: overrideVacLeadDays ?? campanha.antecedenciaPadraoDias,
          nowUtcIso: nowUtcIso,
        );
      case 'declaracao':
        return buildDeclarationCampaignAlert(
          produtorId: produtorId,
          campanha: campanha,
          antecedenciaDias: overrideDecLeadDays ?? campanha.antecedenciaPadraoDias,
          nowUtcIso: nowUtcIso,
        );
      default:
        return buildVaccinationCampaignAlert(
          produtorId: produtorId,
          campanha: campanha,
          antecedenciaDias: campanha.antecedenciaPadraoDias,
          nowUtcIso: nowUtcIso,
        );
    }
  }
}
