import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/constants.dart';

class AppPreferences {
  const AppPreferences({
    this.localeCode = AppConstants.defaultLocale,
    this.timezoneName = AppConstants.defaultTimezone,
    this.vaccinationLeadDays = AppConstants.defaultVaccinationLeadDays,
    this.declarationLeadDays = AppConstants.defaultDeclarationLeadDays,
    this.demoDataActive = false,
  });

  final String localeCode;
  final String timezoneName;
  final int vaccinationLeadDays;
  final int declarationLeadDays;
  final bool demoDataActive;

  Map<String, Object?> toJson() => {
        'localeCode': localeCode,
        'timezoneName': timezoneName,
        'vaccinationLeadDays': vaccinationLeadDays,
        'declarationLeadDays': declarationLeadDays,
        'demoDataActive': demoDataActive,
      };

  factory AppPreferences.fromJson(Map<String, Object?> map) => AppPreferences(
        localeCode:
            (map['localeCode'] as String?) ?? AppConstants.defaultLocale,
        timezoneName:
            (map['timezoneName'] as String?) ?? AppConstants.defaultTimezone,
        vaccinationLeadDays: (map['vaccinationLeadDays'] as int?) ??
            AppConstants.defaultVaccinationLeadDays,
        declarationLeadDays: (map['declarationLeadDays'] as int?) ??
            AppConstants.defaultDeclarationLeadDays,
        demoDataActive: (map['demoDataActive'] as bool?) ?? false,
      );

  AppPreferences copyWith({
    String? localeCode,
    String? timezoneName,
    int? vaccinationLeadDays,
    int? declarationLeadDays,
    bool? demoDataActive,
  }) =>
      AppPreferences(
        localeCode: localeCode ?? this.localeCode,
        timezoneName: timezoneName ?? this.timezoneName,
        vaccinationLeadDays: vaccinationLeadDays ?? this.vaccinationLeadDays,
        declarationLeadDays: declarationLeadDays ?? this.declarationLeadDays,
        demoDataActive: demoDataActive ?? this.demoDataActive,
      );
}

abstract class LocalPreferencesStore {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences prefs);
}

class FilePreferencesStore implements LocalPreferencesStore {
  static const String _fileName = 'sanibov_prefs.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, _fileName));
  }

  @override
  Future<AppPreferences> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return const AppPreferences();
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is Map<String, Object?>) {
        return AppPreferences.fromJson(decoded);
      }
      return const AppPreferences();
    } catch (_) {
      return const AppPreferences();
    }
  }

  @override
  Future<void> save(AppPreferences prefs) async {
    final f = await _file();
    await f.writeAsString(jsonEncode(prefs.toJson()));
  }
}

class InMemoryPreferencesStore implements LocalPreferencesStore {
  AppPreferences _prefs = const AppPreferences();

  @override
  Future<AppPreferences> load() async => _prefs;

  @override
  Future<void> save(AppPreferences prefs) async {
    _prefs = prefs;
  }
}
