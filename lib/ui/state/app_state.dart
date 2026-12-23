import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/repositories/sanibov_repository.dart';
import '../../domain/models/alerta.dart';
import '../../domain/models/animal.dart';
import '../../domain/models/backup_exportacao.dart';
import '../../domain/models/campanha_sanitaria.dart';
import '../../domain/models/evento_sanitario.dart';
import '../../domain/models/lote.dart';
import '../../domain/models/produtor_rural.dart';
import '../../domain/models/propriedade.dart';
import '../../domain/models/relatorio_sanitario.dart';
import '../../services/calendar_import_service.dart';
import '../../services/demo_data_service.dart';
import '../../services/local_notification_service.dart';
import '../../services/local_preferences_store.dart';

class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.notificationService,
    required this.calendarService,
    required this.preferencesStore,
    this.onCleanupTempFiles,
  });

  final SaniBovRepository repository;
  final LocalNotificationService notificationService;
  final CalendarImportService calendarService;
  final LocalPreferencesStore preferencesStore;
  final Future<void> Function()? onCleanupTempFiles;

  bool isLoading = true;
  String? lastError;

  AppPreferences prefs = const AppPreferences();
  ProdutorRural? produtor;
  Propriedade? propriedade;
  List<Lote> lotes = const [];
  List<Animal> animals = const [];
  List<EventoSanitario> events = const [];
  List<CampanhaSanitaria> activeCampaigns = const [];
  List<Alerta> alerts = const [];
  List<BackupExportacao> backups = const [];
  List<RelatorioSanitario> reports = const [];
  int? lastUsedLoteId;

  bool get needsOnboarding => produtor == null || propriedade == null;
  bool get isExampleCalendar => activeCampaigns.any((c) => c.apenasExemplo);
  String get calendarVersion => activeCampaigns.isNotEmpty
      ? activeCampaigns.first.versaoCalendario
      : '—';
  Locale get locale => Locale(prefs.localeCode);
  bool get notificationPermissionGranted =>
      notificationService.permissionGranted;

  Future<void> initialize({bool seedCalendar = true}) async {
    isLoading = true;
    notifyListeners();
    try {
      prefs = await preferencesStore.load();
      await notificationService.initialize(timezoneName: prefs.timezoneName);
      if (seedCalendar) {
        await calendarService.seedIfEmpty(
          vacLeadDays: prefs.vaccinationLeadDays,
          decLeadDays: prefs.declarationLeadDays,
        );
      }
      await refreshAll();
    } catch (e) {
      lastError = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
      final cleanup = onCleanupTempFiles;
      if (cleanup != null) {
        unawaited(
          cleanup().catchError((_) {}),
        );
      }
    }
  }

  Future<void> refreshAll() async {
    produtor = await repository.getActiveProducer();
    if (produtor != null) {
      propriedade = await repository.getActiveProperty(produtor!.id!);
    } else {
      propriedade = null;
    }

    activeCampaigns = await repository.listActiveCampaigns();
    alerts = await repository.listAlerts(includeDone: true);
    backups = await repository.listBackups();
    reports = await repository.listReports();

    if (propriedade != null) {
      lotes = await repository.listLotes(propriedade!.id!);
      animals = await repository.listAnimals(
        propriedade!.id!,
        includeInactive: true,
      );
      events = await repository.listAllEvents();
      if (lastUsedLoteId == null && lotes.isNotEmpty) {
        lastUsedLoteId = lotes.first.id;
      }
    } else {
      lotes = const [];
      animals = const [];
      events = const [];
      lastUsedLoteId = null;
    }

    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String nomeProdutor,
    required String municipio,
    required String uf,
    required String nomePropriedade,
    String? codigoOficial,
    double? areaHa,
  }) async {
    final saved = await repository.saveOnboarding(
      nomeProdutor: nomeProdutor,
      municipio: municipio,
      uf: uf,
      nomePropriedade: nomePropriedade,
      codigoOficial: codigoOficial,
      areaHa: areaHa,
    );
    produtor = saved.produtor;
    propriedade = saved.propriedade;

    // Generate initial campaign alerts for this producer
    if (activeCampaigns.isNotEmpty) {
      await repository.replaceCampaignsAndRebuildAlerts(
        newCampaigns: activeCampaigns,
        produtorId: produtor!.id,
        vacLeadDays: prefs.vaccinationLeadDays,
        decLeadDays: prefs.declarationLeadDays,
      );
      final pending = await repository.listAlerts(includeDone: false);
      await notificationService.rescheduleAll(pending);
    }

    await refreshAll();
  }

  Future<void> loadDemoData() async {
    await DemoDataService.loadDemoDataset(repository);
    prefs = prefs.copyWith(demoDataActive: true);
    await preferencesStore.save(prefs);
    final p = await repository.getActiveProducer();
    if (p != null) {
      final currentAlerts = await repository.listAlerts(includeDone: false);
      await notificationService.rescheduleAll(currentAlerts);
    }
    await refreshAll();
  }

  Future<void> clearAllLocalData() async {
    await repository.clearAllLocalData();
    await notificationService.cancelAll();
    prefs = prefs.copyWith(demoDataActive: false);
    await preferencesStore.save(prefs);
    await refreshAll();
  }

  Future<void> updateProducerAndProperty({
    required ProdutorRural updatedProdutor,
    required Propriedade updatedPropriedade,
  }) async {
    await repository.updateProducerAndProperty(
      produtor: updatedProdutor,
      propriedade: updatedPropriedade,
    );
    await refreshAll();
  }

  Future<Lote> saveLote({int? id, required String nome, String? descricao}) async {
    final lote = await repository.saveLote(
      id: id,
      propriedadeId: propriedade!.id!,
      nome: nome,
      descricao: descricao,
    );
    lastUsedLoteId = lote.id;
    await refreshAll();
    return lote;
  }

  Future<void> deleteLote(int loteId) async {
    await repository.softDeleteLote(loteId);
    if (lastUsedLoteId == loteId) lastUsedLoteId = null;
    await refreshAll();
  }

  Future<Animal> saveAnimal(Animal animal, {bool isEdit = false}) async {
    final saved = isEdit
        ? await repository.updateAnimal(animal)
        : await repository.insertAnimal(animal);
    if (saved.loteId != null) {
      lastUsedLoteId = saved.loteId;
    }
    await refreshAll();
    return saved;
  }

  Future<void> deleteAnimal(int animalId) async {
    await repository.softDeleteAnimal(animalId);
    await refreshAll();
  }

  Future<void> registerEvent({
    required EventoSanitario evento,
    Vacinacao? vacinacao,
    Tratamento? tratamento,
    Movimentacao? movimentacao,
    double? novoPesoKg,
    int? antecedenciaAlertaDias,
  }) async {
    final res = await repository.registrarEvento(
      produtorId: produtor!.id!,
      evento: evento,
      vacinacao: vacinacao,
      tratamento: tratamento,
      movimentacao: movimentacao,
      novoPesoKg: novoPesoKg,
      antecedenciaAlertaDias: antecedenciaAlertaDias,
    );
    if (res.alerta != null) {
      await notificationService.scheduleAlert(res.alerta!);
    }
    await refreshAll();
  }

  Future<void> updateAlertStatus(int alertId, String status) async {
    await repository.updateAlertStatus(alertId, status);
    if (status != 'pendente') {
      await notificationService.cancelAlert(alertId);
    }
    await refreshAll();
  }

  Future<void> updateAlertLeadDays(Alerta alerta, int days) async {
    await repository.updateAlertLeadDays(alerta, days);
    await refreshAll();
    final updated = alerts.where((a) => a.id == alerta.id).firstOrNull;
    if (updated != null) {
      await notificationService.scheduleAlert(updated);
    }
  }

  Future<void> requestNotificationPermission() async {
    await notificationService.requestPermission();
    notifyListeners();
  }

  Future<void> updatePreferences(AppPreferences newPrefs) async {
    final tzChanged = newPrefs.timezoneName != prefs.timezoneName;
    prefs = newPrefs;
    await preferencesStore.save(newPrefs);
    if (tzChanged) {
      await notificationService.setTimezone(newPrefs.timezoneName);
      final pending = await repository.listAlerts(includeDone: false);
      await notificationService.rescheduleAll(pending);
    }
    notifyListeners();
  }

  Future<CalendarImportResult> importCalendarFromFile() async {
    final res = await calendarService.pickAndImportFile(
      produtorId: produtor?.id,
      vacLeadDays: prefs.vaccinationLeadDays,
      decLeadDays: prefs.declarationLeadDays,
    );
    if (res.success) {
      await refreshAll();
    }
    return res;
  }

  Future<CalendarImportResult> importCalendarFromJsonString(String json) async {
    final res = await calendarService.importFromJsonString(
      json,
      origem: 'importado_json',
      produtorId: produtor?.id,
      vacLeadDays: prefs.vaccinationLeadDays,
      decLeadDays: prefs.declarationLeadDays,
    );
    if (res.success) {
      await refreshAll();
    }
    return res;
  }
}
