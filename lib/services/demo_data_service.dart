import 'package:uuid/uuid.dart';

import '../core/date_utils.dart';
import '../data/repositories/sanibov_repository.dart';
import '../domain/models/animal.dart';
import '../domain/models/evento_sanitario.dart';

class DemoDataService {
  DemoDataService._();

  static const Uuid _uuid = Uuid();

  /// Populates realistic fictional Rondonópolis-MT herd data for local tests.
  static Future<void> loadDemoDataset(SaniBovRepository repo) async {
    var produtor = await repo.getActiveProducer();
    var propriedade = produtor != null
        ? await repo.getActiveProperty(produtor.id!)
        : null;

    if (produtor == null || propriedade == null) {
      final saved = await repo.saveOnboarding(
        nomeProdutor: 'João Silva (Demo)',
        municipio: 'Rondonópolis',
        uf: 'MT',
        nomePropriedade: 'Sítio Primavera (Demo)',
        codigoOficial: 'DEMO-ROO-001',
        areaHa: 48.5,
      );
      produtor = saved.produtor;
      propriedade = saved.propriedade;
    }

    final existingLotes = await repo.listLotes(propriedade.id!);
    final loteA = existingLotes.isNotEmpty
        ? existingLotes.first
        : await repo.saveLote(
            propriedadeId: propriedade.id!,
            nome: 'Lote A — Matrizes',
            descricao: 'Fêmeas adultas em pasto rotacionado',
          );
    final loteB = existingLotes.length > 1
        ? existingLotes[1]
        : await repo.saveLote(
            propriedadeId: propriedade.id!,
            nome: 'Lote B — Recria',
            descricao: 'Bezerros e novilhas em crescimento',
          );

    final now = AppDateUtils.nowUtcIso();
    final today = DateTime.now();
    final nextMonth = AppDateUtils.formatIsoDate(today.add(const Duration(days: 35)));
    final nextWeek = AppDateUtils.formatIsoDate(today.add(const Duration(days: 7)));
    final yesterday = AppDateUtils.formatIsoDate(today.subtract(const Duration(days: 1)));

    final tags = ['MT-001', 'MT-002', 'MT-003', 'MT-004', 'MT-005'];
    final existingAnimals = await repo.listAnimals(
      propriedade.id!,
      includeInactive: true,
    );
    final existingTags = existingAnimals.map((a) => a.identificacao).toSet();

    Future<Animal?> createIfMissing(Animal a) async {
      if (existingTags.contains(a.identificacao)) return null;
      return repo.insertAnimal(a);
    }

    final a1 = await createIfMissing(Animal(
      uuid: _uuid.v4(),
      propriedadeId: propriedade.id!,
      loteId: loteA.id,
      identificacao: tags[0],
      raca: 'Nelore',
      sexo: 'F',
      dataNascimento: '2022-03-14',
      pesoKg: 430.0,
      statusVacinal: 'pendente',
      updatedAt: now,
    ));
    final a2 = await createIfMissing(Animal(
      uuid: _uuid.v4(),
      propriedadeId: propriedade.id!,
      loteId: loteA.id,
      identificacao: tags[1],
      raca: 'Nelore',
      sexo: 'F',
      dataNascimento: '2021-08-22',
      pesoKg: 465.0,
      statusVacinal: 'pendente',
      updatedAt: now,
    ));
    final a3 = await createIfMissing(Animal(
      uuid: _uuid.v4(),
      propriedadeId: propriedade.id!,
      loteId: loteB.id,
      identificacao: tags[2],
      raca: 'Angus',
      sexo: 'M',
      dataNascimento: '2024-01-10',
      pesoKg: 280.0,
      statusVacinal: 'pendente',
      updatedAt: now,
    ));
    await createIfMissing(Animal(
      uuid: _uuid.v4(),
      propriedadeId: propriedade.id!,
      loteId: loteB.id,
      identificacao: tags[3],
      raca: 'Girolando',
      sexo: 'F',
      dataNascimento: '2024-05-03',
      pesoKg: 215.0,
      statusVacinal: 'pendente',
      updatedAt: now,
    ));
    await createIfMissing(Animal(
      uuid: _uuid.v4(),
      propriedadeId: propriedade.id!,
      loteId: loteB.id,
      identificacao: tags[4],
      raca: 'Nelore',
      sexo: 'M',
      dataNascimento: '2023-11-18',
      pesoKg: 340.0,
      statusVacinal: 'pendente',
      updatedAt: now,
    ));

    if (a1 != null) {
      await repo.registrarEvento(
        produtorId: produtor.id!,
        evento: EventoSanitario(
          uuid: _uuid.v4(),
          animalId: a1.id!,
          tipoEvento: 'vacinacao',
          dataEvento: AppDateUtils.todayIso(),
          descricao: 'Aplicação preventiva registrada no curral (demo).',
          responsavel: produtor.nome,
          updatedAt: now,
        ),
        vacinacao: Vacinacao(
          tipoVacina: 'Vacina Demo Clostridiose',
          fabricante: 'Lab Exemplo',
          loteVacina: 'L-2026A',
          doseMl: 5.0,
          dataProxDose: nextMonth,
        ),
      );
    }

    if (a2 != null) {
      await repo.registrarEvento(
        produtorId: produtor.id!,
        evento: EventoSanitario(
          uuid: _uuid.v4(),
          animalId: a2.id!,
          tipoEvento: 'tratamento',
          dataEvento: yesterday,
          descricao: 'Acompanhamento de rotina (demo).',
          responsavel: produtor.nome,
          updatedAt: now,
        ),
        tratamento: Tratamento(
          medicamento: 'Antibiótico Demo',
          dosagem: '10 ml',
          viaAplicacao: 'Intramuscular',
          carenciaDias: 14,
          dataRevisao: nextWeek,
          observacoes: 'Conferir temperatura corporal na revisão.',
        ),
      );
    }

    if (a3 != null) {
      await repo.registrarEvento(
        produtorId: produtor.id!,
        evento: EventoSanitario(
          uuid: _uuid.v4(),
          animalId: a3.id!,
          tipoEvento: 'pesagem',
          dataEvento: AppDateUtils.todayIso(),
          descricao: 'Pesagem trimestral (demo).',
          responsavel: produtor.nome,
          updatedAt: now,
        ),
        novoPesoKg: 292.5,
      );
    }
  }
}
