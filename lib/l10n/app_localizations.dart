import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'SaniBov'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão Sanitária Bovina — Offline'**
  String get appSubtitle;

  /// No description provided for @navDashboard.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navDashboard;

  /// No description provided for @navAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Alertas'**
  String get navAlerts;

  /// No description provided for @navHerd.
  ///
  /// In pt, this message translates to:
  /// **'Rebanho'**
  String get navHerd;

  /// No description provided for @navReports.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios'**
  String get navReports;

  /// No description provided for @navSettings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @onboardingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao SaniBov'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Configure seu cadastro local. Seus dados ficam criptografados somente neste aparelho, sem precisar de internet.'**
  String get onboardingSubtitle;

  /// No description provided for @producerNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do produtor'**
  String get producerNameLabel;

  /// No description provided for @municipalityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Município'**
  String get municipalityLabel;

  /// No description provided for @stateLabel.
  ///
  /// In pt, this message translates to:
  /// **'UF'**
  String get stateLabel;

  /// No description provided for @propertyNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da propriedade'**
  String get propertyNameLabel;

  /// No description provided for @officialCodeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código oficial (opcional)'**
  String get officialCodeLabel;

  /// No description provided for @areaHaLabel.
  ///
  /// In pt, this message translates to:
  /// **'Área em hectares (opcional)'**
  String get areaHaLabel;

  /// No description provided for @saveAndStart.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e começar'**
  String get saveAndStart;

  /// No description provided for @loadDemoData.
  ///
  /// In pt, this message translates to:
  /// **'Carregar dados de demonstração'**
  String get loadDemoData;

  /// No description provided for @loadDemoConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carregar dados de demonstração?'**
  String get loadDemoConfirmTitle;

  /// No description provided for @loadDemoConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Isso adicionará produtor, propriedade, lotes, animais e eventos fictícios de Rondonópolis-MT para testes locais. Deseja continuar?'**
  String get loadDemoConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @requiredField.
  ///
  /// In pt, this message translates to:
  /// **'Campo obrigatório'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número inválido'**
  String get invalidNumber;

  /// No description provided for @invalidDate.
  ///
  /// In pt, this message translates to:
  /// **'Data inválida (use DD/MM/AAAA)'**
  String get invalidDate;

  /// No description provided for @exampleCalendarBanner.
  ///
  /// In pt, this message translates to:
  /// **'Calendário de exemplo — validar datas oficiais no INDEA-MT antes do piloto.'**
  String get exampleCalendarBanner;

  /// No description provided for @exampleCalendarBadge.
  ///
  /// In pt, this message translates to:
  /// **'Calendário de exemplo — validar INDEA-MT'**
  String get exampleCalendarBadge;

  /// No description provided for @dashboardHerdSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo do Rebanho'**
  String get dashboardHerdSummary;

  /// No description provided for @totalActiveAnimals.
  ///
  /// In pt, this message translates to:
  /// **'Animais ativos'**
  String get totalActiveAnimals;

  /// No description provided for @statusUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Em dia'**
  String get statusUpToDate;

  /// No description provided for @statusPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get statusPending;

  /// No description provided for @statusOverdue.
  ///
  /// In pt, this message translates to:
  /// **'Atrasado'**
  String get statusOverdue;

  /// No description provided for @statusUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Desconhecido'**
  String get statusUnknown;

  /// No description provided for @quickActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações rápidas'**
  String get quickActions;

  /// No description provided for @newAnimal.
  ///
  /// In pt, this message translates to:
  /// **'Novo animal'**
  String get newAnimal;

  /// No description provided for @newEvent.
  ///
  /// In pt, this message translates to:
  /// **'Novo evento'**
  String get newEvent;

  /// No description provided for @openReports.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios'**
  String get openReports;

  /// No description provided for @upcomingAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Próximos alertas'**
  String get upcomingAlerts;

  /// No description provided for @noPendingAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alerta pendente no momento.'**
  String get noPendingAlerts;

  /// No description provided for @viewAllAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos os alertas'**
  String get viewAllAlerts;

  /// No description provided for @alertsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Agenda de Alertas'**
  String get alertsTitle;

  /// No description provided for @markDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get markDone;

  /// No description provided for @ignoreAlert.
  ///
  /// In pt, this message translates to:
  /// **'Ignorar'**
  String get ignoreAlert;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In pt, this message translates to:
  /// **'Permissão de notificação negada. Os alertas continuam visíveis no aplicativo, mas não serão exibidos na barra do sistema.'**
  String get notificationPermissionDenied;

  /// No description provided for @requestPermission.
  ///
  /// In pt, this message translates to:
  /// **'Ativar notificações'**
  String get requestPermission;

  /// No description provided for @herdTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rebanho'**
  String get herdTitle;

  /// No description provided for @searchByTag.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por brinco / ID'**
  String get searchByTag;

  /// No description provided for @allLots.
  ///
  /// In pt, this message translates to:
  /// **'Todos os lotes'**
  String get allLots;

  /// No description provided for @allStatuses.
  ///
  /// In pt, this message translates to:
  /// **'Todos os status'**
  String get allStatuses;

  /// No description provided for @includeInactive.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar inativos'**
  String get includeInactive;

  /// No description provided for @noAnimalsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum animal encontrado.'**
  String get noAnimalsFound;

  /// No description provided for @tagLabel.
  ///
  /// In pt, this message translates to:
  /// **'Brinco / Identificação'**
  String get tagLabel;

  /// No description provided for @breedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Raça'**
  String get breedLabel;

  /// No description provided for @sexLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sexo'**
  String get sexLabel;

  /// No description provided for @sexMale.
  ///
  /// In pt, this message translates to:
  /// **'Macho'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In pt, this message translates to:
  /// **'Fêmea'**
  String get sexFemale;

  /// No description provided for @birthDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data de nascimento (DD/MM/AAAA)'**
  String get birthDateLabel;

  /// No description provided for @weightKgLabel.
  ///
  /// In pt, this message translates to:
  /// **'Peso (kg)'**
  String get weightKgLabel;

  /// No description provided for @lotLabel.
  ///
  /// In pt, this message translates to:
  /// **'Lote'**
  String get lotLabel;

  /// No description provided for @noLot.
  ///
  /// In pt, this message translates to:
  /// **'Sem lote'**
  String get noLot;

  /// No description provided for @duplicateTagError.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um animal ativo com este brinco nesta propriedade.'**
  String get duplicateTagError;

  /// No description provided for @animalDetailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ficha do Animal'**
  String get animalDetailTitle;

  /// No description provided for @eventHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de eventos'**
  String get eventHistory;

  /// No description provided for @noEventsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum evento registrado.'**
  String get noEventsYet;

  /// No description provided for @registerEvent.
  ///
  /// In pt, this message translates to:
  /// **'Registrar evento'**
  String get registerEvent;

  /// No description provided for @eventTypeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de evento'**
  String get eventTypeLabel;

  /// No description provided for @eventVaccination.
  ///
  /// In pt, this message translates to:
  /// **'Vacinação'**
  String get eventVaccination;

  /// No description provided for @eventTreatment.
  ///
  /// In pt, this message translates to:
  /// **'Tratamento'**
  String get eventTreatment;

  /// No description provided for @eventBirth.
  ///
  /// In pt, this message translates to:
  /// **'Nascimento'**
  String get eventBirth;

  /// No description provided for @eventDeath.
  ///
  /// In pt, this message translates to:
  /// **'Óbito'**
  String get eventDeath;

  /// No description provided for @eventMovement.
  ///
  /// In pt, this message translates to:
  /// **'Movimentação'**
  String get eventMovement;

  /// No description provided for @eventWeighing.
  ///
  /// In pt, this message translates to:
  /// **'Pesagem'**
  String get eventWeighing;

  /// No description provided for @eventOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get eventOther;

  /// No description provided for @eventDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data do evento (DD/MM/AAAA)'**
  String get eventDateLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição / Observações'**
  String get descriptionLabel;

  /// No description provided for @responsibleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Responsável'**
  String get responsibleLabel;

  /// No description provided for @vaccineTypeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de vacina'**
  String get vaccineTypeLabel;

  /// No description provided for @manufacturerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fabricante'**
  String get manufacturerLabel;

  /// No description provided for @vaccineLotLabel.
  ///
  /// In pt, this message translates to:
  /// **'Lote da vacina'**
  String get vaccineLotLabel;

  /// No description provided for @doseMlLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dose (ml)'**
  String get doseMlLabel;

  /// No description provided for @nextDoseDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Próxima dose (DD/MM/AAAA)'**
  String get nextDoseDateLabel;

  /// No description provided for @medicationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Medicamento'**
  String get medicationLabel;

  /// No description provided for @dosageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dosagem'**
  String get dosageLabel;

  /// No description provided for @routeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Via de aplicação'**
  String get routeLabel;

  /// No description provided for @withdrawalDaysLabel.
  ///
  /// In pt, this message translates to:
  /// **'Carência (dias)'**
  String get withdrawalDaysLabel;

  /// No description provided for @reviewDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data de revisão (DD/MM/AAAA)'**
  String get reviewDateLabel;

  /// No description provided for @movementTypeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de movimentação'**
  String get movementTypeLabel;

  /// No description provided for @movEntry.
  ///
  /// In pt, this message translates to:
  /// **'Entrada'**
  String get movEntry;

  /// No description provided for @movExit.
  ///
  /// In pt, this message translates to:
  /// **'Saída'**
  String get movExit;

  /// No description provided for @movInternalTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Transferência interna'**
  String get movInternalTransfer;

  /// No description provided for @movSale.
  ///
  /// In pt, this message translates to:
  /// **'Venda'**
  String get movSale;

  /// No description provided for @movSlaughter.
  ///
  /// In pt, this message translates to:
  /// **'Abate'**
  String get movSlaughter;

  /// No description provided for @originLabel.
  ///
  /// In pt, this message translates to:
  /// **'Origem'**
  String get originLabel;

  /// No description provided for @destinationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Destino'**
  String get destinationLabel;

  /// No description provided for @destLotLabel.
  ///
  /// In pt, this message translates to:
  /// **'Lote de destino'**
  String get destLotLabel;

  /// No description provided for @gtaNumberLabel.
  ///
  /// In pt, this message translates to:
  /// **'Número GTA (opcional)'**
  String get gtaNumberLabel;

  /// No description provided for @leadDaysLabel.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência do alerta (dias)'**
  String get leadDaysLabel;

  /// No description provided for @animalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Animal'**
  String get animalLabel;

  /// No description provided for @reportsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios e Exportação'**
  String get reportsTitle;

  /// No description provided for @groupingLabel.
  ///
  /// In pt, this message translates to:
  /// **'Agrupamento'**
  String get groupingLabel;

  /// No description provided for @groupByAnimal.
  ///
  /// In pt, this message translates to:
  /// **'Por animal'**
  String get groupByAnimal;

  /// No description provided for @groupByLot.
  ///
  /// In pt, this message translates to:
  /// **'Por lote'**
  String get groupByLot;

  /// No description provided for @groupByEvent.
  ///
  /// In pt, this message translates to:
  /// **'Por tipo de evento'**
  String get groupByEvent;

  /// No description provided for @groupGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get groupGeneral;

  /// No description provided for @periodStartLabel.
  ///
  /// In pt, this message translates to:
  /// **'Início (DD/MM/AAAA)'**
  String get periodStartLabel;

  /// No description provided for @periodEndLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fim (DD/MM/AAAA)'**
  String get periodEndLabel;

  /// No description provided for @generatePdf.
  ///
  /// In pt, this message translates to:
  /// **'Gerar relatório PDF'**
  String get generatePdf;

  /// No description provided for @generateHtml.
  ///
  /// In pt, this message translates to:
  /// **'Gerar relatório HTML'**
  String get generateHtml;

  /// No description provided for @printReport.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir PDF'**
  String get printReport;

  /// No description provided for @shareFile.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar arquivo'**
  String get shareFile;

  /// No description provided for @exportCsvTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportação CSV (RF05)'**
  String get exportCsvTitle;

  /// No description provided for @csvPlainTextWarning.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: o arquivo CSV exportado fica em texto aberto (não criptografado). Guarde-o em local seguro.'**
  String get csvPlainTextWarning;

  /// No description provided for @exportAnimalsCsv.
  ///
  /// In pt, this message translates to:
  /// **'Exportar animais (CSV)'**
  String get exportAnimalsCsv;

  /// No description provided for @exportEventsCsv.
  ///
  /// In pt, this message translates to:
  /// **'Exportar eventos (CSV)'**
  String get exportEventsCsv;

  /// No description provided for @backupHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de exportações e backups'**
  String get backupHistory;

  /// No description provided for @noBackupsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma exportação registrada ainda.'**
  String get noBackupsYet;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @producerSection.
  ///
  /// In pt, this message translates to:
  /// **'Produtor e Propriedade'**
  String get producerSection;

  /// No description provided for @lotsSection.
  ///
  /// In pt, this message translates to:
  /// **'Lotes'**
  String get lotsSection;

  /// No description provided for @addLot.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar lote'**
  String get addLot;

  /// No description provided for @lotNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do lote'**
  String get lotNameLabel;

  /// No description provided for @preferencesSection.
  ///
  /// In pt, this message translates to:
  /// **'Preferências e Alertas'**
  String get preferencesSection;

  /// No description provided for @timezoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fuso horário'**
  String get timezoneLabel;

  /// No description provided for @languageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @langPortuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português (BR)'**
  String get langPortuguese;

  /// No description provided for @langSpanish.
  ///
  /// In pt, this message translates to:
  /// **'Español'**
  String get langSpanish;

  /// No description provided for @vacLeadDaysLabel.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência padrão — Vacinação (dias)'**
  String get vacLeadDaysLabel;

  /// No description provided for @decLeadDaysLabel.
  ///
  /// In pt, this message translates to:
  /// **'Antecedência padrão — Declaração (dias)'**
  String get decLeadDaysLabel;

  /// No description provided for @calendarSection.
  ///
  /// In pt, this message translates to:
  /// **'Calendário Sanitário (RF06)'**
  String get calendarSection;

  /// No description provided for @calendarVersionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Versão ativa'**
  String get calendarVersionLabel;

  /// No description provided for @importCalendarJson.
  ///
  /// In pt, this message translates to:
  /// **'Importar calendário (.json)'**
  String get importCalendarJson;

  /// No description provided for @calendarImportedOk.
  ///
  /// In pt, this message translates to:
  /// **'Calendário importado com sucesso! Alertas atualizados.'**
  String get calendarImportedOk;

  /// No description provided for @calendarImportError.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo inválido. A versão anterior foi preservada.'**
  String get calendarImportError;

  /// No description provided for @dataSection.
  ///
  /// In pt, this message translates to:
  /// **'Dados Locais'**
  String get dataSection;

  /// No description provided for @clearLocalData.
  ///
  /// In pt, this message translates to:
  /// **'Limpar dados locais'**
  String get clearLocalData;

  /// No description provided for @clearConfirm1Title.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os dados?'**
  String get clearConfirm1Title;

  /// No description provided for @clearConfirm1Body.
  ///
  /// In pt, this message translates to:
  /// **'Esta ação apagará produtor, propriedade, lotes, animais, eventos, alertas e histórico de exportações deste aparelho.'**
  String get clearConfirm1Body;

  /// No description provided for @clearConfirm2Title.
  ///
  /// In pt, this message translates to:
  /// **'Confirmação final'**
  String get clearConfirm2Title;

  /// No description provided for @clearConfirm2Body.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza absoluta? Os dados apagados não poderão ser recuperados sem um backup externo.'**
  String get clearConfirm2Body;

  /// No description provided for @clearConfirm2Button.
  ///
  /// In pt, this message translates to:
  /// **'Apagar tudo'**
  String get clearConfirm2Button;

  /// No description provided for @localDataCleared.
  ///
  /// In pt, this message translates to:
  /// **'Dados locais apagados com sucesso.'**
  String get localDataCleared;

  /// No description provided for @demoDataLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Dados de demonstração carregados!'**
  String get demoDataLoaded;

  /// No description provided for @demoDataBanner.
  ///
  /// In pt, this message translates to:
  /// **'Modo demonstração ativo — dados fictícios para testes locais.'**
  String get demoDataBanner;

  /// No description provided for @privacyNoticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aviso de Privacidade (Offline)'**
  String get privacyNoticeTitle;

  /// No description provided for @privacyNoticeButton.
  ///
  /// In pt, this message translates to:
  /// **'Aviso de Privacidade'**
  String get privacyNoticeButton;

  /// No description provided for @privacyNoticeBody.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados ficam armazenados somente neste aparelho em banco criptografado (SQLCipher). Na Fase 1 o aplicativo não envia informações pela internet e não utiliza login em nuvem.\n\nAtenção: arquivos exportados (CSV, PDF ou HTML) ficam em texto aberto fora do banco criptografado. Guarde e compartilhe com cuidado.\n\nVocê pode apagar definitivamente todos os dados e arquivos gerenciados pelo aplicativo em Ajustes > Limpar dados locais.'**
  String get privacyNoticeBody;

  /// No description provided for @exportPlainTextConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atenção ao exportar'**
  String get exportPlainTextConfirmTitle;

  /// No description provided for @exportPlainTextConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo gerado/compartilhado (CSV, PDF ou HTML) não é criptografado e fica em texto aberto fora do cofre do aplicativo. Deseja continuar?'**
  String get exportPlainTextConfirmBody;

  /// No description provided for @registerFirstAnimal.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar primeiro animal'**
  String get registerFirstAnimal;

  /// No description provided for @inactiveSuffix.
  ///
  /// In pt, this message translates to:
  /// **' (Inativo)'**
  String get inactiveSuffix;

  /// No description provided for @declarativeSignatureNote.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura declarativa local (não se trata de assinatura eletrônica qualificada ICP-Brasil/Gov.br).'**
  String get declarativeSignatureNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
