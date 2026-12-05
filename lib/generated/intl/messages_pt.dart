// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a pt locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'pt';

  static String m34(blockNumber) => "Bloco ${blockNumber}";

  static String m0(days) => "Em ${days} dias";

  static String m1(days) => "Há ${days} dias";

  static String m2(number) => "Voo #${number}";

  static String m3(id) => "Artigo de Exemplo ${id}";

  static String m4(date) => "Lançado: ${date}";

  static String m5(launchedAt) => "Lançado em: ${launchedAt}";

  static String m6(mission) => "Missão: ${mission}";

  static String m62(count) => "${count} missões";

  static String m63(query) => "Nenhum núcleo encontrado para \"${query}\"";

  static String m196(count) => "${count} reutilizações";

  static String m7(rocketName, rocketType) =>
      "Foguete: ${rocketName} (${rocketType})";

  static String m8(percentage) => "${percentage}% de sucesso";

  static String m9(field) =>
      "The field \"${field}\" is invalid. Please check and try again.";

  static String m10(min, max) =>
      "Enter a whole number from ${min} to ${max} MB";

  static String m11(min, max) =>
      "Enter a whole number from ${min} to ${max} seconds";

  static String m12(note) => "Reviewer note: ${note}";

  static String m13(count) => "${count} attempts";

  static String m14(score) => "best ${score}";

  static String m15(count) =>
      "One row per student, showing the latest attempt. ${count} students submitted.";

  static String m16(submitted, total) =>
      "One row per student, showing the latest attempt. ${submitted}/${total} students submitted.";

  static String m17(percent) => "Paused at ${percent}%";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutSettingsItem": MessageLookupByLibrary.simpleMessage("About"),
    "aboutSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Version, links, feedback",
    ),
    "activeStatus": MessageLookupByLibrary.simpleMessage("Ativa"),
    "allObjectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "Todos os objetivos concluídos",
    ),
    "apoapsis": MessageLookupByLibrary.simpleMessage("Apoápse"),
    "appTitle": MessageLookupByLibrary.simpleMessage("ForteX"),
    "appearanceSettingsItem": MessageLookupByLibrary.simpleMessage(
      "Appearance",
    ),
    "appearanceSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Dark theme dynamic color, languages",
    ),
    "appearanceTitle": MessageLookupByLibrary.simpleMessage("Aparência"),
    "article": MessageLookupByLibrary.simpleMessage("Artigo"),
    "blockLabel": m34,
    "borderRadiusButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Raio da Borda",
    ),
    "borderSideButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Lado da Borda",
    ),
    "coreSerial": MessageLookupByLibrary.simpleMessage(
      "Número de Série do Núcleo",
    ),
    "core_filter_search_hint": MessageLookupByLibrary.simpleMessage(
      "Pesquisar núcleos ou missões...",
    ),
    "core_filter_status_active": MessageLookupByLibrary.simpleMessage("Ativo"),
    "core_filter_status_all": MessageLookupByLibrary.simpleMessage("Todos"),
    "core_filter_status_inactive": MessageLookupByLibrary.simpleMessage(
      "Inativo",
    ),
    "core_filter_status_lost": MessageLookupByLibrary.simpleMessage("Perdido"),
    "core_filter_status_unknown": MessageLookupByLibrary.simpleMessage(
      "Desconhecido",
    ),
    "core_status_active": MessageLookupByLibrary.simpleMessage("ativo"),
    "core_status_inactive": MessageLookupByLibrary.simpleMessage("inativo"),
    "core_status_lost": MessageLookupByLibrary.simpleMessage("perdido"),
    "core_status_unknown": MessageLookupByLibrary.simpleMessage("desconhecido"),
    "coresLabel": MessageLookupByLibrary.simpleMessage("Núcleos"),
    "currentSpeed": MessageLookupByLibrary.simpleMessage("Velocidade Atual"),
    "customers": MessageLookupByLibrary.simpleMessage("Clientes"),
    "darkGoldThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Tema Dourado Escuro",
    ),
    "darkMintThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Tema Menta Escuro",
    ),
    "darkThemeFollowSystemSettingsItemTitle":
        MessageLookupByLibrary.simpleMessage("Padrão do sistema"),
    "darkThemeOffSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Claro",
    ),
    "darkThemeOnSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Escuro",
    ),
    "darkThemeSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Modo de tema",
    ),
    "darkThemeTitle": MessageLookupByLibrary.simpleMessage("Tema Escuro"),
    "daysFromTodayTitle": m0,
    "daysSinceTodayTitle": m1,
    "diameterLabel": MessageLookupByLibrary.simpleMessage("Diâmetro"),
    "disabledButtonTitle": MessageLookupByLibrary.simpleMessage("Desativado"),
    "disabledRoundedButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Desativado com Bordas Arredondadas",
    ),
    "disabledWithIconButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Desativado com Ícone",
    ),
    "dynamicColorSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Adaptar as cores do app ao papel de parede",
    ),
    "dynamicColorSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Usar cores dinâmicas",
    ),
    "earthDistance": MessageLookupByLibrary.simpleMessage("Distância à Terra"),
    "eccentricity": MessageLookupByLibrary.simpleMessage("Excentricidade"),
    "emailsTitle": MessageLookupByLibrary.simpleMessage("E-mails"),
    "emptyList": MessageLookupByLibrary.simpleMessage("Lista Vazia"),
    "enabledButtonTitle": MessageLookupByLibrary.simpleMessage("Ativado"),
    "engineDetails": MessageLookupByLibrary.simpleMessage("Detalhes do Motor"),
    "error": MessageLookupByLibrary.simpleMessage("Erro"),
    "errorLoadingCores": MessageLookupByLibrary.simpleMessage(
      "Erro ao carregar núcleos",
    ),
    "firstLaunch": MessageLookupByLibrary.simpleMessage("Primeiro lançamento"),
    "firstStage": MessageLookupByLibrary.simpleMessage("🚀 Primeiro Estágio"),
    "flight": MessageLookupByLibrary.simpleMessage("Voo"),
    "flightNumber": m2,
    "gridFins": MessageLookupByLibrary.simpleMessage("Aletas de grade"),
    "heightLabel": MessageLookupByLibrary.simpleMessage("Altura"),
    "iconAndPaddingButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Com Ícone e Espaçamento",
    ),
    "iconButtonTitle": MessageLookupByLibrary.simpleMessage("Com Ícone"),
    "id": MessageLookupByLibrary.simpleMessage("ID"),
    "inclination": MessageLookupByLibrary.simpleMessage("Inclinação"),
    "itemDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Detalhes do Artigo",
    ),
    "itemTitle": m3,
    "itemsTitle": MessageLookupByLibrary.simpleMessage("Artigos de Exemplo"),
    "landing": MessageLookupByLibrary.simpleMessage("Pouso"),
    "landingLegs": MessageLookupByLibrary.simpleMessage("Pernas de pouso"),
    "landingSuccess": MessageLookupByLibrary.simpleMessage(
      "Pouso bem-sucedido",
    ),
    "launch": MessageLookupByLibrary.simpleMessage("Lançamento"),
    "launchInformation": MessageLookupByLibrary.simpleMessage(
      "Informações do lançamento",
    ),
    "launchMass": MessageLookupByLibrary.simpleMessage("Massa do lançamento"),
    "launchSite": MessageLookupByLibrary.simpleMessage("Local de Lançamento"),
    "launchVehicle": MessageLookupByLibrary.simpleMessage(
      "Veículo de lançamento",
    ),
    "launched": m4,
    "launchedAt": m5,
    "launchesTitle": MessageLookupByLibrary.simpleMessage("Lançamentos"),
    "learnMore": MessageLookupByLibrary.simpleMessage("Saiba mais"),
    "lightGoldThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Tema Dourado Claro",
    ),
    "lightMintThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Tema Menta Claro",
    ),
    "lightThemeTitle": MessageLookupByLibrary.simpleMessage("Tema Claro"),
    "linksResources": MessageLookupByLibrary.simpleMessage("Links e Recursos"),
    "longitude": MessageLookupByLibrary.simpleMessage("Longitude"),
    "manufacturer": MessageLookupByLibrary.simpleMessage("Fabricante"),
    "marsDistance": MessageLookupByLibrary.simpleMessage("Distância a Marte"),
    "mass": MessageLookupByLibrary.simpleMessage("Massa"),
    "massLabel": MessageLookupByLibrary.simpleMessage("Massa"),
    "millionKm": MessageLookupByLibrary.simpleMessage("milhões km"),
    "missionDetails": MessageLookupByLibrary.simpleMessage(
      "Detalhes da missão",
    ),
    "missionFailed": MessageLookupByLibrary.simpleMessage("Missão falhou"),
    "missionOverview": MessageLookupByLibrary.simpleMessage(
      "Visão geral da missão",
    ),
    "missionSuccess": MessageLookupByLibrary.simpleMessage("Sucesso da Missão"),
    "missionSuccessful": MessageLookupByLibrary.simpleMessage(
      "Missão bem-sucedida",
    ),
    "missionTimeline": MessageLookupByLibrary.simpleMessage(
      "Cronograma da Missão",
    ),
    "missionTitle": m6,
    "missions": m62,
    "na": MessageLookupByLibrary.simpleMessage("N/D"),
    "nationality": MessageLookupByLibrary.simpleMessage("Nacionalidade"),
    "newsScreen": MessageLookupByLibrary.simpleMessage("Notícias"),
    "noCoresFound": m63,
    "noDetails": MessageLookupByLibrary.simpleMessage(
      "Nenhum detalhe disponível",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("N/D"),
    "numberLabel": MessageLookupByLibrary.simpleMessage("Número"),
    "objectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "Objetivos Concluídos",
    ),
    "objectivesNotMet": MessageLookupByLibrary.simpleMessage(
      "Objetivos da missão não alcançados",
    ),
    "orbit": MessageLookupByLibrary.simpleMessage("Órbita"),
    "orbitalParameters": MessageLookupByLibrary.simpleMessage(
      "Parâmetros orbitais",
    ),
    "orbitalPeriod": MessageLookupByLibrary.simpleMessage("Período Orbital"),
    "overview": MessageLookupByLibrary.simpleMessage("Visão Geral"),
    "payload": MessageLookupByLibrary.simpleMessage("Carga útil"),
    "payloadCapacity": MessageLookupByLibrary.simpleMessage(
      "Capacidade de Carga",
    ),
    "payloadTitle": MessageLookupByLibrary.simpleMessage("Carga útil"),
    "periapsis": MessageLookupByLibrary.simpleMessage("Periápse"),
    "pressKit": MessageLookupByLibrary.simpleMessage("Kit de Imprensa"),
    "propellant1Label": MessageLookupByLibrary.simpleMessage("Propelente 1"),
    "propellant2Label": MessageLookupByLibrary.simpleMessage("Propelente 2"),
    "recoveryShips": MessageLookupByLibrary.simpleMessage(
      "Navios de Recuperação",
    ),
    "reddit": MessageLookupByLibrary.simpleMessage("Reddit"),
    "retiredStatus": MessageLookupByLibrary.simpleMessage("Aposentada"),
    "retry": MessageLookupByLibrary.simpleMessage("Tentar novamente"),
    "reused": MessageLookupByLibrary.simpleMessage("Reutilizado"),
    "reuses": m196,
    "roadsterDescription": MessageLookupByLibrary.simpleMessage(
      "Tesla Roadster de Elon Musk",
    ),
    "roadsterTitle": MessageLookupByLibrary.simpleMessage("Roadster"),
    "rocket": m7,
    "rocketBlock": MessageLookupByLibrary.simpleMessage("Bloco"),
    "rocketDetails": MessageLookupByLibrary.simpleMessage(
      "Detalhes do Foguete",
    ),
    "rocketName": MessageLookupByLibrary.simpleMessage("Nome do Foguete"),
    "rocketTitle": MessageLookupByLibrary.simpleMessage("Foguete"),
    "rocketType": MessageLookupByLibrary.simpleMessage("Tipo"),
    "rocketsTab": MessageLookupByLibrary.simpleMessage("Foguetes"),
    "rocketsTitle": MessageLookupByLibrary.simpleMessage("Foguetes"),
    "semiMajorAxis": MessageLookupByLibrary.simpleMessage("Eixo semi-maior"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Configurações"),
    "siteIdLabel": MessageLookupByLibrary.simpleMessage("ID do Local:"),
    "spaceXCoresTitle": MessageLookupByLibrary.simpleMessage(
      "Núcleos Falcon da SpaceX",
    ),
    "specifications": MessageLookupByLibrary.simpleMessage("Especificações"),
    "stagesLabel": MessageLookupByLibrary.simpleMessage("Estágios"),
    "staticFireTest": MessageLookupByLibrary.simpleMessage(
      "Teste de Fogo Estático",
    ),
    "successRate": m8,
    "systemThemeTitle": MessageLookupByLibrary.simpleMessage("Tema do Sistema"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Início"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Configurações"),
    "teacherAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "not submitted",
    ),
    "teacherAssignmentNotSubmittedLabel": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "teacherAttNoPermission": MessageLookupByLibrary.simpleMessage(
      "You can only view attendance for this session.",
    ),
    "teacherCourseDeliveryModeHint": MessageLookupByLibrary.simpleMessage(
      "Only class-based courses can have classes. Self-paced: students start right after buying.",
    ),
    "teacherCourseFieldDeliveryMode": MessageLookupByLibrary.simpleMessage(
      "Delivery mode",
    ),
    "teacherErrorClassArchived": MessageLookupByLibrary.simpleMessage(
      "This class is archived and read-only. Reopen the class to make changes.",
    ),
    "teacherErrorLiveStateConflict": MessageLookupByLibrary.simpleMessage(
      "The live session has already started or ended. Reload to see its latest status.",
    ),
    "teacherErrorPlatformFeeExpired": MessageLookupByLibrary.simpleMessage(
      "Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.",
    ),
    "teacherErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Some information is invalid. Please check and try again.",
    ),
    "teacherErrorValidationField": m9,
    "teacherExerciseMemoryLimitRange": m10,
    "teacherExerciseTimeLimitRange": m11,
    "teacherFinalExplain": MessageLookupByLibrary.simpleMessage(
      "Calculate: takes each student\'s weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.",
    ),
    "teacherFinalNeedColumns": MessageLookupByLibrary.simpleMessage(
      "The gradebook has no columns yet. Add columns and enter scores before calculating.",
    ),
    "teacherGradeFinalizeNeedColumns": MessageLookupByLibrary.simpleMessage(
      "Needs at least one grade column",
    ),
    "teacherGradeGradedStudents": MessageLookupByLibrary.simpleMessage(
      "graded students",
    ),
    "teacherGradePartialSave": MessageLookupByLibrary.simpleMessage(
      "New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.",
    ),
    "teacherLeaveReviewNote": m12,
    "teacherReminderPickBefore": MessageLookupByLibrary.simpleMessage(
      "Remind before",
    ),
    "teacherStudentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "teacherStudentGradeAverage": MessageLookupByLibrary.simpleMessage(
      "Gradebook average",
    ),
    "teacherStudentJoinedClass": MessageLookupByLibrary.simpleMessage(
      "Joined class",
    ),
    "teacherSubmissionAttemptCount": m13,
    "teacherSubmissionBestScore": m14,
    "teacherSubmissionPerStudent": m15,
    "teacherSubmissionPerStudentOf": m16,
    "teacherVideoStatusAborted": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherVideoStatusInitialized": MessageLookupByLibrary.simpleMessage(
      "Not started",
    ),
    "teacherVideoStatusUploading": m17,
    "teacherWalletCancelShort": MessageLookupByLibrary.simpleMessage("Cancel"),
    "teacherWalletGrossNote": MessageLookupByLibrary.simpleMessage(
      "Amounts are sale prices before the platform fee; your balance is net of the fee.",
    ),
    "teacherWalletGrossPrice": MessageLookupByLibrary.simpleMessage(
      "Sale price (before platform fee)",
    ),
    "teacherWalletOrderNotCompleted": MessageLookupByLibrary.simpleMessage(
      "Not completed",
    ),
    "themeTitle": MessageLookupByLibrary.simpleMessage("Tema"),
    "thrustSeaLevelLabel": MessageLookupByLibrary.simpleMessage(
      "Empuxo (nível do mar)",
    ),
    "tons": MessageLookupByLibrary.simpleMessage("toneladas"),
    "trackLive": MessageLookupByLibrary.simpleMessage("Acompanhar ao vivo"),
    "transparentButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Transparente",
    ),
    "tryAgainButton": MessageLookupByLibrary.simpleMessage("Tentar novamente"),
    "type": MessageLookupByLibrary.simpleMessage("Tipo"),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Tipo"),
    "unitDays": MessageLookupByLibrary.simpleMessage("dias"),
    "unitKph": MessageLookupByLibrary.simpleMessage("km/h"),
    "unknown": MessageLookupByLibrary.simpleMessage("Desconhecido"),
    "versionLabel": MessageLookupByLibrary.simpleMessage("Versão"),
    "watchVideo": MessageLookupByLibrary.simpleMessage("Assistir Vídeo"),
    "wikipedia": MessageLookupByLibrary.simpleMessage("Wikipédia"),
  };
}
