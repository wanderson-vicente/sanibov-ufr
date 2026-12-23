// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'SaniBov';

  @override
  String get appSubtitle => 'Gestión Sanitaria Bovina — Sin conexión';

  @override
  String get navDashboard => 'Inicio';

  @override
  String get navAlerts => 'Alertas';

  @override
  String get navHerd => 'Rebaño';

  @override
  String get navReports => 'Informes';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get onboardingTitle => 'Bienvenido a SaniBov';

  @override
  String get onboardingSubtitle =>
      'Configure su registro local. Sus datos permanecen cifrados solo en este dispositivo, sin necesidad de internet.';

  @override
  String get producerNameLabel => 'Nombre del productor';

  @override
  String get municipalityLabel => 'Municipio';

  @override
  String get stateLabel => 'Estado/UF';

  @override
  String get propertyNameLabel => 'Nombre de la propiedad';

  @override
  String get officialCodeLabel => 'Código oficial (opcional)';

  @override
  String get areaHaLabel => 'Área en hectáreas (opcional)';

  @override
  String get saveAndStart => 'Guardar y comenzar';

  @override
  String get loadDemoData => 'Cargar datos de demostración';

  @override
  String get loadDemoConfirmTitle => '¿Cargar datos de demostración?';

  @override
  String get loadDemoConfirmBody =>
      'Esto agregará productor, propiedad, lotes, animales y eventos ficticios para pruebas locales. ¿Desea continuar?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get ok => 'OK';

  @override
  String get requiredField => 'Campo obligatorio';

  @override
  String get invalidNumber => 'Número inválido';

  @override
  String get invalidDate => 'Fecha inválida (use DD/MM/AAAA)';

  @override
  String get exampleCalendarBanner =>
      'Calendario de ejemplo — valide las fechas oficiales en el INDEA-MT antes del piloto.';

  @override
  String get exampleCalendarBadge => 'Calendario de ejemplo — validar INDEA-MT';

  @override
  String get dashboardHerdSummary => 'Resumen del Rebaño';

  @override
  String get totalActiveAnimals => 'Animales activos';

  @override
  String get statusUpToDate => 'Al día';

  @override
  String get statusPending => 'Pendiente';

  @override
  String get statusOverdue => 'Atrasado';

  @override
  String get statusUnknown => 'Desconocido';

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get newAnimal => 'Nuevo animal';

  @override
  String get newEvent => 'Nuevo evento';

  @override
  String get openReports => 'Informes';

  @override
  String get upcomingAlerts => 'Próximas alertas';

  @override
  String get noPendingAlerts => 'No hay alertas pendientes en este momento.';

  @override
  String get viewAllAlerts => 'Ver todas las alertas';

  @override
  String get alertsTitle => 'Agenda de Alertas';

  @override
  String get markDone => 'Completar';

  @override
  String get ignoreAlert => 'Ignorar';

  @override
  String get notificationPermissionDenied =>
      'Permiso de notificación denegado. Las alertas siguen visibles dentro de la aplicación.';

  @override
  String get requestPermission => 'Activar notificaciones';

  @override
  String get herdTitle => 'Rebaño';

  @override
  String get searchByTag => 'Buscar por caravana / ID';

  @override
  String get allLots => 'Todos los lotes';

  @override
  String get allStatuses => 'Todos los estados';

  @override
  String get includeInactive => 'Mostrar inactivos';

  @override
  String get noAnimalsFound => 'No se encontraron animales.';

  @override
  String get tagLabel => 'Caravana / Identificación';

  @override
  String get breedLabel => 'Raza';

  @override
  String get sexLabel => 'Sexo';

  @override
  String get sexMale => 'Macho';

  @override
  String get sexFemale => 'Hembra';

  @override
  String get birthDateLabel => 'Fecha de nacimiento (DD/MM/AAAA)';

  @override
  String get weightKgLabel => 'Peso (kg)';

  @override
  String get lotLabel => 'Lote';

  @override
  String get noLot => 'Sin lote';

  @override
  String get duplicateTagError =>
      'Ya existe un animal activo con esta identificación en esta propiedad.';

  @override
  String get animalDetailTitle => 'Ficha del Animal';

  @override
  String get eventHistory => 'Historial de eventos';

  @override
  String get noEventsYet => 'Ningún evento registrado.';

  @override
  String get registerEvent => 'Registrar evento';

  @override
  String get eventTypeLabel => 'Tipo de evento';

  @override
  String get eventVaccination => 'Vacunación';

  @override
  String get eventTreatment => 'Tratamiento';

  @override
  String get eventBirth => 'Nacimiento';

  @override
  String get eventDeath => 'Muerte';

  @override
  String get eventMovement => 'Movimiento';

  @override
  String get eventWeighing => 'Pesaje';

  @override
  String get eventOther => 'Otro';

  @override
  String get eventDateLabel => 'Fecha del evento (DD/MM/AAAA)';

  @override
  String get descriptionLabel => 'Descripción / Observaciones';

  @override
  String get responsibleLabel => 'Responsable';

  @override
  String get vaccineTypeLabel => 'Tipo de vacuna';

  @override
  String get manufacturerLabel => 'Fabricante';

  @override
  String get vaccineLotLabel => 'Lote de vacuna';

  @override
  String get doseMlLabel => 'Dosis (ml)';

  @override
  String get nextDoseDateLabel => 'Próxima dosis (DD/MM/AAAA)';

  @override
  String get medicationLabel => 'Medicamento';

  @override
  String get dosageLabel => 'Dosificación';

  @override
  String get routeLabel => 'Vía de aplicación';

  @override
  String get withdrawalDaysLabel => 'Carencia (días)';

  @override
  String get reviewDateLabel => 'Fecha de revisión (DD/MM/AAAA)';

  @override
  String get movementTypeLabel => 'Tipo de movimiento';

  @override
  String get movEntry => 'Entrada';

  @override
  String get movExit => 'Salida';

  @override
  String get movInternalTransfer => 'Transferencia interna';

  @override
  String get movSale => 'Venta';

  @override
  String get movSlaughter => 'Faena';

  @override
  String get originLabel => 'Origen';

  @override
  String get destinationLabel => 'Destino';

  @override
  String get destLotLabel => 'Lote de destino';

  @override
  String get gtaNumberLabel => 'Número GTA (opcional)';

  @override
  String get leadDaysLabel => 'Anticipación de alerta (días)';

  @override
  String get animalLabel => 'Animal';

  @override
  String get reportsTitle => 'Informes y Exportación';

  @override
  String get groupingLabel => 'Agrupamiento';

  @override
  String get groupByAnimal => 'Por animal';

  @override
  String get groupByLot => 'Por lote';

  @override
  String get groupByEvent => 'Por tipo de evento';

  @override
  String get groupGeneral => 'General';

  @override
  String get periodStartLabel => 'Inicio (DD/MM/AAAA)';

  @override
  String get periodEndLabel => 'Fin (DD/MM/AAAA)';

  @override
  String get generatePdf => 'Generar informe PDF';

  @override
  String get generateHtml => 'Generar informe HTML';

  @override
  String get printReport => 'Imprimir PDF';

  @override
  String get shareFile => 'Compartir archivo';

  @override
  String get exportCsvTitle => 'Exportación CSV (RF05)';

  @override
  String get csvPlainTextWarning =>
      'Atención: el archivo CSV exportado queda en texto plano (sin cifrar). Guárdelo en un lugar seguro.';

  @override
  String get exportAnimalsCsv => 'Exportar animales (CSV)';

  @override
  String get exportEventsCsv => 'Exportar eventos (CSV)';

  @override
  String get backupHistory => 'Historial de exportaciones';

  @override
  String get noBackupsYet => 'Aún no hay exportaciones registradas.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get producerSection => 'Productor y Propiedad';

  @override
  String get lotsSection => 'Lotes';

  @override
  String get addLot => 'Agregar lote';

  @override
  String get lotNameLabel => 'Nombre del lote';

  @override
  String get preferencesSection => 'Preferencias y Alertas';

  @override
  String get timezoneLabel => 'Zona horaria';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get langPortuguese => 'Português (BR)';

  @override
  String get langSpanish => 'Español';

  @override
  String get vacLeadDaysLabel =>
      'Anticipación predeterminada — Vacunación (días)';

  @override
  String get decLeadDaysLabel =>
      'Anticipación predeterminada — Declaración (días)';

  @override
  String get calendarSection => 'Calendario Sanitario (RF06)';

  @override
  String get calendarVersionLabel => 'Versión activa';

  @override
  String get importCalendarJson => 'Importar calendario (.json)';

  @override
  String get calendarImportedOk =>
      '¡Calendario importado con éxito! Alertas actualizadas.';

  @override
  String get calendarImportError =>
      'Archivo inválido. Se conservó la versión anterior.';

  @override
  String get dataSection => 'Datos Locales';

  @override
  String get clearLocalData => 'Borrar datos locales';

  @override
  String get clearConfirm1Title => '¿Borrar todos los datos?';

  @override
  String get clearConfirm1Body =>
      'Esta acción eliminará productor, propiedad, lotes, animales, eventos, alertas e historial de exportaciones de este dispositivo.';

  @override
  String get clearConfirm2Title => 'Confirmación final';

  @override
  String get clearConfirm2Body =>
      '¿Está completamente seguro? Los datos eliminados no se podrán recuperar sin una copia externa.';

  @override
  String get clearConfirm2Button => 'Borrar todo';

  @override
  String get localDataCleared => 'Datos locales eliminados con éxito.';

  @override
  String get demoDataLoaded => '¡Datos de demostración cargados!';

  @override
  String get demoDataBanner =>
      'Modo demostración activo — datos ficticios para pruebas locales.';

  @override
  String get privacyNoticeTitle => 'Aviso de Privacidad (Sin conexión)';

  @override
  String get privacyNoticeButton => 'Aviso de Privacidad';

  @override
  String get privacyNoticeBody =>
      'Sus datos se almacenan únicamente en este dispositivo en una base de datos cifrada (SQLCipher). En la Fase 1 la aplicación no envía información por internet ni requiere cuenta en la nube.\n\nAtención: los archivos exportados (CSV, PDF o HTML) quedan en texto plano sin cifrar. Guárdelos y compártalos con cuidado.\n\nPuede eliminar definitivamente todos los datos y archivos en Ajustes > Borrar datos locales.';

  @override
  String get exportPlainTextConfirmTitle => 'Atención al exportar';

  @override
  String get exportPlainTextConfirmBody =>
      'El archivo generado/compartido (CSV, PDF o HTML) no está cifrado y queda en texto plano fuera de la bóveda de la aplicación. ¿Desea continuar?';

  @override
  String get registerFirstAnimal => 'Registrar primer animal';

  @override
  String get inactiveSuffix => ' (Inactivo)';

  @override
  String get declarativeSignatureNote =>
      'Firma declarativa local (no constituye firma electrónica cualificada ICP-Brasil/Gov.br).';
}
