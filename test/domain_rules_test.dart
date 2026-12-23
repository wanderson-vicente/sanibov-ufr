import 'package:flutter_test/flutter_test.dart';
import 'package:sanibov/domain/models/campanha_sanitaria.dart';
import 'package:sanibov/domain/models/evento_sanitario.dart';
import 'package:sanibov/domain/rules/alert_rule_engine.dart';
import 'package:sanibov/domain/rules/vaccine_status_calculator.dart';

void main() {
  group('VaccineStatusCalculator', () {
    final campaign = CampanhaSanitaria(
      id: 1,
      uuid: 'c-1',
      nome: 'Campanha Teste',
      tipo: 'vacinacao',
      dataInicio: '2026-05-01',
      dataFim: '2026-05-31',
      versaoCalendario: '1.0.0',
      updatedAt: '2026-01-01T00:00:00Z',
    );

    test('returns atrasado when next dose is overdue', () {
      final ev = EventoSanitario(
        id: 1,
        uuid: 'e-1',
        animalId: 10,
        tipoEvento: 'vacinacao',
        dataEvento: '2026-01-01',
        updatedAt: '2026-01-01T00:00:00Z',
        vacinacao: const Vacinacao(
          tipoVacina: 'Vacina A',
          dataProxDose: '2026-04-01',
        ),
      );
      final status = VaccineStatusCalculator.calculate(
        animalEvents: [ev],
        activeCampaigns: [campaign],
        referenceDate: DateTime(2026, 5, 10),
      );
      expect(status, 'atrasado');
    });

    test('returns pendente during open campaign without vaccination', () {
      final status = VaccineStatusCalculator.calculate(
        animalEvents: const [],
        activeCampaigns: [campaign],
        referenceDate: DateTime(2026, 5, 10),
      );
      expect(status, 'pendente');
    });

    test('returns atrasado after campaign ends without vaccination', () {
      final status = VaccineStatusCalculator.calculate(
        animalEvents: const [],
        activeCampaigns: [campaign],
        referenceDate: DateTime(2026, 6, 5),
      );
      expect(status, 'atrasado');
    });

    test('returns em_dia when animal was vaccinated during campaign', () {
      final ev = EventoSanitario(
        id: 1,
        uuid: 'e-2',
        animalId: 10,
        tipoEvento: 'vacinacao',
        dataEvento: '2026-05-12',
        updatedAt: '2026-05-12T00:00:00Z',
        vacinacao: const Vacinacao(
          campanhaId: 1,
          tipoVacina: 'Vacina Teste',
          dataProxDose: '2026-11-12',
        ),
      );
      final status = VaccineStatusCalculator.calculate(
        animalEvents: [ev],
        activeCampaigns: [campaign],
        referenceDate: DateTime(2026, 5, 20),
      );
      expect(status, 'em_dia');
    });
  });

  group('AlertRuleEngine', () {
    test('vaccination alert uses 15-day default lead time', () {
      final c = CampanhaSanitaria(
        id: 1,
        uuid: 'c-vac',
        nome: 'Aftosa Exemplo',
        tipo: 'vacinacao',
        dataInicio: '2027-05-01',
        dataFim: '2027-05-31',
        antecedenciaPadraoDias: 15,
        versaoCalendario: '0.1',
        updatedAt: '2026-01-01T00:00:00Z',
      );
      final alert = AlertRuleEngine.buildVaccinationCampaignAlert(
        produtorId: 1,
        campanha: c,
      );
      expect(alert.tipoAlerta, 'vacinacao_obrigatoria');
      expect(alert.dataDisparo, '2027-04-16');
      expect(alert.titulo, contains('Aftosa Exemplo'));
      expect(alert.mensagem, contains('01/05/2027'));
    });

    test('declaration alert uses 10-day default lead time before data_fim', () {
      final c = CampanhaSanitaria(
        id: 2,
        uuid: 'c-dec',
        nome: 'Declaração Exemplo',
        tipo: 'declaracao',
        dataInicio: '2027-11-01',
        dataFim: '2027-11-30',
        antecedenciaPadraoDias: 10,
        versaoCalendario: '0.1',
        updatedAt: '2026-01-01T00:00:00Z',
      );
      final alert = AlertRuleEngine.buildDeclarationCampaignAlert(
        produtorId: 1,
        campanha: c,
      );
      expect(alert.tipoAlerta, 'declaracao_obrigatoria');
      expect(alert.dataDisparo, '2027-11-20');
      expect(alert.mensagem, contains('30/11/2027'));
    });

    test('treatment review alert uses custom lead time', () {
      final alert = AlertRuleEngine.buildTreatmentReviewAlert(
        produtorId: 1,
        animalId: 5,
        identificacaoAnimal: 'MT-005',
        eventoId: 12,
        dataRevisaoIso: '2027-02-20',
        antecedenciaDias: 3,
      );
      expect(alert.tipoAlerta, 'tratamento_personalizado');
      expect(alert.dataDisparo, '2027-02-17');
      expect(alert.mensagem, contains('MT-005'));
      expect(alert.mensagem, contains('20/02/2027'));
    });
  });
}
