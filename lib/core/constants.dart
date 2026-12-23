class AppConstants {
  AppConstants._();

  static const String appName = 'SaniBov';
  static const String defaultMunicipality = 'Rondonópolis';
  static const String defaultUf = 'MT';
  static const String defaultTimezone = 'America/Cuiaba';
  static const String defaultLocale = 'pt';
  static const String calendarAssetPath = 'assets/calendario_sanitario_mt.json';
  static const String fontRegularAssetPath = 'assets/fonts/LiberationSans-Regular.ttf';
  static const String fontBoldAssetPath = 'assets/fonts/LiberationSans-Bold.ttf';
  static const String dbFileName = 'sanibov_offline.db';
  static const String dbKeyStorageKey = 'sanibov_sqlcipher_key_v1';

  static const int defaultVaccinationLeadDays = 15;
  static const int defaultDeclarationLeadDays = 10;
  static const int defaultTreatmentLeadDays = 3;

  static const List<String> supportedTimezones = <String>[
    'America/Cuiaba',
    'America/Sao_Paulo',
    'America/Manaus',
    'America/Rio_Branco',
  ];

  static const String declarativeSignatureNote =
      'Assinatura declarativa local — não constitui assinatura eletrônica '
      'qualificada (ICP-Brasil/Gov.br).';
}
