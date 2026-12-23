// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'SaniBov';

  @override
  String get appSubtitle => 'Gestão Sanitária Bovina — Offline';

  @override
  String get navDashboard => 'Início';

  @override
  String get navAlerts => 'Alertas';

  @override
  String get navHerd => 'Rebanho';

  @override
  String get navReports => 'Relatórios';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get onboardingTitle => 'Bem-vindo ao SaniBov';

  @override
  String get onboardingSubtitle =>
      'Configure seu cadastro local. Seus dados ficam criptografados somente neste aparelho, sem precisar de internet.';

  @override
  String get producerNameLabel => 'Nome do produtor';

  @override
  String get municipalityLabel => 'Município';

  @override
  String get stateLabel => 'UF';

  @override
  String get propertyNameLabel => 'Nome da propriedade';

  @override
  String get officialCodeLabel => 'Código oficial (opcional)';

  @override
  String get areaHaLabel => 'Área em hectares (opcional)';

  @override
  String get saveAndStart => 'Salvar e começar';

  @override
  String get loadDemoData => 'Carregar dados de demonstração';

  @override
  String get loadDemoConfirmTitle => 'Carregar dados de demonstração?';

  @override
  String get loadDemoConfirmBody =>
      'Isso adicionará produtor, propriedade, lotes, animais e eventos fictícios de Rondonópolis-MT para testes locais. Deseja continuar?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Fechar';

  @override
  String get ok => 'OK';

  @override
  String get requiredField => 'Campo obrigatório';

  @override
  String get invalidNumber => 'Número inválido';

  @override
  String get invalidDate => 'Data inválida (use DD/MM/AAAA)';

  @override
  String get exampleCalendarBanner =>
      'Calendário de exemplo — validar datas oficiais no INDEA-MT antes do piloto.';

  @override
  String get exampleCalendarBadge => 'Calendário de exemplo — validar INDEA-MT';

  @override
  String get dashboardHerdSummary => 'Resumo do Rebanho';

  @override
  String get totalActiveAnimals => 'Animais ativos';

  @override
  String get statusUpToDate => 'Em dia';

  @override
  String get statusPending => 'Pendente';

  @override
  String get statusOverdue => 'Atrasado';

  @override
  String get statusUnknown => 'Desconhecido';

  @override
  String get quickActions => 'Ações rápidas';

  @override
  String get newAnimal => 'Novo animal';

  @override
  String get newEvent => 'Novo evento';

  @override
  String get openReports => 'Relatórios';

  @override
  String get upcomingAlerts => 'Próximos alertas';

  @override
  String get noPendingAlerts => 'Nenhum alerta pendente no momento.';

  @override
  String get viewAllAlerts => 'Ver todos os alertas';

  @override
  String get alertsTitle => 'Agenda de Alertas';

  @override
  String get markDone => 'Concluir';

  @override
  String get ignoreAlert => 'Ignorar';

  @override
  String get notificationPermissionDenied =>
      'Permissão de notificação negada. Os alertas continuam visíveis no aplicativo, mas não serão exibidos na barra do sistema.';

  @override
  String get requestPermission => 'Ativar notificações';

  @override
  String get herdTitle => 'Rebanho';

  @override
  String get searchByTag => 'Buscar por brinco / ID';

  @override
  String get allLots => 'Todos os lotes';

  @override
  String get allStatuses => 'Todos os status';

  @override
  String get includeInactive => 'Mostrar inativos';

  @override
  String get noAnimalsFound => 'Nenhum animal encontrado.';

  @override
  String get tagLabel => 'Brinco / Identificação';

  @override
  String get breedLabel => 'Raça';

  @override
  String get sexLabel => 'Sexo';

  @override
  String get sexMale => 'Macho';

  @override
  String get sexFemale => 'Fêmea';

  @override
  String get birthDateLabel => 'Data de nascimento (DD/MM/AAAA)';

  @override
  String get weightKgLabel => 'Peso (kg)';

  @override
  String get lotLabel => 'Lote';

  @override
  String get noLot => 'Sem lote';

  @override
  String get duplicateTagError =>
      'Já existe um animal ativo com este brinco nesta propriedade.';

  @override
  String get animalDetailTitle => 'Ficha do Animal';

  @override
  String get eventHistory => 'Histórico de eventos';

  @override
  String get noEventsYet => 'Nenhum evento registrado.';

  @override
  String get registerEvent => 'Registrar evento';

  @override
  String get eventTypeLabel => 'Tipo de evento';

  @override
  String get eventVaccination => 'Vacinação';

  @override
  String get eventTreatment => 'Tratamento';

  @override
  String get eventBirth => 'Nascimento';

  @override
  String get eventDeath => 'Óbito';

  @override
  String get eventMovement => 'Movimentação';

  @override
  String get eventWeighing => 'Pesagem';

  @override
  String get eventOther => 'Outro';

  @override
  String get eventDateLabel => 'Data do evento (DD/MM/AAAA)';

  @override
  String get descriptionLabel => 'Descrição / Observações';

  @override
  String get responsibleLabel => 'Responsável';

  @override
  String get vaccineTypeLabel => 'Tipo de vacina';

  @override
  String get manufacturerLabel => 'Fabricante';

  @override
  String get vaccineLotLabel => 'Lote da vacina';

  @override
  String get doseMlLabel => 'Dose (ml)';

  @override
  String get nextDoseDateLabel => 'Próxima dose (DD/MM/AAAA)';

  @override
  String get medicationLabel => 'Medicamento';

  @override
  String get dosageLabel => 'Dosagem';

  @override
  String get routeLabel => 'Via de aplicação';

  @override
  String get withdrawalDaysLabel => 'Carência (dias)';

  @override
  String get reviewDateLabel => 'Data de revisão (DD/MM/AAAA)';

  @override
  String get movementTypeLabel => 'Tipo de movimentação';

  @override
  String get movEntry => 'Entrada';

  @override
  String get movExit => 'Saída';

  @override
  String get movInternalTransfer => 'Transferência interna';

  @override
  String get movSale => 'Venda';

  @override
  String get movSlaughter => 'Abate';

  @override
  String get originLabel => 'Origem';

  @override
  String get destinationLabel => 'Destino';

  @override
  String get destLotLabel => 'Lote de destino';

  @override
  String get gtaNumberLabel => 'Número GTA (opcional)';

  @override
  String get leadDaysLabel => 'Antecedência do alerta (dias)';

  @override
  String get animalLabel => 'Animal';

  @override
  String get reportsTitle => 'Relatórios e Exportação';

  @override
  String get groupingLabel => 'Agrupamento';

  @override
  String get groupByAnimal => 'Por animal';

  @override
  String get groupByLot => 'Por lote';

  @override
  String get groupByEvent => 'Por tipo de evento';

  @override
  String get groupGeneral => 'Geral';

  @override
  String get periodStartLabel => 'Início (DD/MM/AAAA)';

  @override
  String get periodEndLabel => 'Fim (DD/MM/AAAA)';

  @override
  String get generatePdf => 'Gerar relatório PDF';

  @override
  String get generateHtml => 'Gerar relatório HTML';

  @override
  String get printReport => 'Imprimir PDF';

  @override
  String get shareFile => 'Compartilhar arquivo';

  @override
  String get exportCsvTitle => 'Exportação CSV (RF05)';

  @override
  String get csvPlainTextWarning =>
      'Atenção: o arquivo CSV exportado fica em texto aberto (não criptografado). Guarde-o em local seguro.';

  @override
  String get exportAnimalsCsv => 'Exportar animais (CSV)';

  @override
  String get exportEventsCsv => 'Exportar eventos (CSV)';

  @override
  String get backupHistory => 'Histórico de exportações e backups';

  @override
  String get noBackupsYet => 'Nenhuma exportação registrada ainda.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get producerSection => 'Produtor e Propriedade';

  @override
  String get lotsSection => 'Lotes';

  @override
  String get addLot => 'Adicionar lote';

  @override
  String get lotNameLabel => 'Nome do lote';

  @override
  String get preferencesSection => 'Preferências e Alertas';

  @override
  String get timezoneLabel => 'Fuso horário';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get langPortuguese => 'Português (BR)';

  @override
  String get langSpanish => 'Español';

  @override
  String get vacLeadDaysLabel => 'Antecedência padrão — Vacinação (dias)';

  @override
  String get decLeadDaysLabel => 'Antecedência padrão — Declaração (dias)';

  @override
  String get calendarSection => 'Calendário Sanitário (RF06)';

  @override
  String get calendarVersionLabel => 'Versão ativa';

  @override
  String get importCalendarJson => 'Importar calendário (.json)';

  @override
  String get calendarImportedOk =>
      'Calendário importado com sucesso! Alertas atualizados.';

  @override
  String get calendarImportError =>
      'Arquivo inválido. A versão anterior foi preservada.';

  @override
  String get dataSection => 'Dados Locais';

  @override
  String get clearLocalData => 'Limpar dados locais';

  @override
  String get clearConfirm1Title => 'Limpar todos os dados?';

  @override
  String get clearConfirm1Body =>
      'Esta ação apagará produtor, propriedade, lotes, animais, eventos, alertas e histórico de exportações deste aparelho.';

  @override
  String get clearConfirm2Title => 'Confirmação final';

  @override
  String get clearConfirm2Body =>
      'Tem certeza absoluta? Os dados apagados não poderão ser recuperados sem um backup externo.';

  @override
  String get clearConfirm2Button => 'Apagar tudo';

  @override
  String get localDataCleared => 'Dados locais apagados com sucesso.';

  @override
  String get demoDataLoaded => 'Dados de demonstração carregados!';

  @override
  String get demoDataBanner =>
      'Modo demonstração ativo — dados fictícios para testes locais.';

  @override
  String get privacyNoticeTitle => 'Aviso de Privacidade (Offline)';

  @override
  String get privacyNoticeButton => 'Aviso de Privacidade';

  @override
  String get privacyNoticeBody =>
      'Seus dados ficam armazenados somente neste aparelho em banco criptografado (SQLCipher). Na Fase 1 o aplicativo não envia informações pela internet e não utiliza login em nuvem.\n\nAtenção: arquivos exportados (CSV, PDF ou HTML) ficam em texto aberto fora do banco criptografado. Guarde e compartilhe com cuidado.\n\nVocê pode apagar definitivamente todos os dados e arquivos gerenciados pelo aplicativo em Ajustes > Limpar dados locais.';

  @override
  String get exportPlainTextConfirmTitle => 'Atenção ao exportar';

  @override
  String get exportPlainTextConfirmBody =>
      'O arquivo gerado/compartilhado (CSV, PDF ou HTML) não é criptografado e fica em texto aberto fora do cofre do aplicativo. Deseja continuar?';

  @override
  String get registerFirstAnimal => 'Cadastrar primeiro animal';

  @override
  String get inactiveSuffix => ' (Inativo)';

  @override
  String get declarativeSignatureNote =>
      'Assinatura declarativa local (não se trata de assinatura eletrônica qualificada ICP-Brasil/Gov.br).';
}
