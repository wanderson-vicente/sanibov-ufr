import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/constants.dart';
import '../data/repositories/sanibov_repository.dart';
import '../domain/rules/calendar_validator.dart';
import 'local_notification_service.dart';

class CalendarImportResult {
  const CalendarImportResult({
    required this.success,
    this.versao,
    this.error,
    this.cancelled = false,
  });

  final bool success;
  final String? versao;
  final String? error;
  final bool cancelled;
}

class CalendarImportService {
  CalendarImportService({
    required this.repository,
    required this.notificationService,
  });

  final SaniBovRepository repository;
  final LocalNotificationService notificationService;

  /// Loads `assets/calendario_sanitario_mt.json` if there are no active campaigns yet.
  Future<void> seedIfEmpty({
    int? produtorId,
    int? vacLeadDays,
    int? decLeadDays,
  }) async {
    final active = await repository.listActiveCampaigns();
    if (active.isNotEmpty) return;

    final rawJson = await rootBundle.loadString(AppConstants.calendarAssetPath);
    await importFromJsonString(
      rawJson,
      origem: 'seed_local',
      produtorId: produtorId,
      vacLeadDays: vacLeadDays,
      decLeadDays: decLeadDays,
    );
  }

  /// Validates [jsonContent] before replacing active campaigns.
  /// If invalid, leaves existing campaigns untouched.
  Future<CalendarImportResult> importFromJsonString(
    String jsonContent, {
    String origem = 'importado_json',
    int? produtorId,
    int? vacLeadDays,
    int? decLeadDays,
  }) async {
    final parsed = CalendarValidator.validateAndParse(
      jsonContent,
      origem: origem,
    );
    if (!parsed.isValid) {
      return CalendarImportResult(
        success: false,
        error: parsed.error ?? 'Arquivo de calendário inválido.',
      );
    }

    await repository.replaceCampaignsAndRebuildAlerts(
      newCampaigns: parsed.campanhas,
      produtorId: produtorId,
      vacLeadDays: vacLeadDays,
      decLeadDays: decLeadDays,
    );

    if (produtorId != null) {
      final alerts = await repository.listAlerts(includeDone: false);
      await notificationService.rescheduleAll(alerts);
    }

    return CalendarImportResult(
      success: true,
      versao: parsed.versao,
    );
  }

  Future<CalendarImportResult> pickAndImportFile({
    int? produtorId,
    int? vacLeadDays,
    int? decLeadDays,
  }) async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked.isEmpty) {
      return const CalendarImportResult(success: false, cancelled: true);
    }
    final path = picked.first.path;
    if (path == null) {
      return const CalendarImportResult(
        success: false,
        error: 'Não foi possível ler o caminho do arquivo selecionado.',
      );
    }

    if (!path.toLowerCase().endsWith('.json')) {
      return const CalendarImportResult(
        success: false,
        error: 'Formato inválido: selecione apenas arquivos com extensão .json.',
      );
    }

    final file = File(path);
    final fileSize = await file.length();
    if (fileSize > CalendarValidator.maxCalendarFileBytes) {
      return const CalendarImportResult(
        success: false,
        error: 'Arquivo muito grande: o limite máximo permitido é de 2 MB.',
      );
    }

    final content = await file.readAsString();
    return importFromJsonString(
      content,
      origem: 'importado_json',
      produtorId: produtorId,
      vacLeadDays: vacLeadDays,
      decLeadDays: decLeadDays,
    );
  }
}
