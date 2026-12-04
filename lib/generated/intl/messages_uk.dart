// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a uk locale. All the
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
  String get localeName => 'uk';

  static String m30(blockNumber) => "Блок ${blockNumber}";

  static String m0(days) => "Через ${days} днів";

  static String m1(days) => "${days} днів тому";

  static String m2(number) => "Політ #${number}";

  static String m3(id) => "Приклад елементу ${id}";

  static String m4(date) => "Запуск: ${date}";

  static String m5(launchedAt) => "Запущено: ${launchedAt}";

  static String m6(mission) => "Місія: ${mission}";

  static String m50(count) => "${count} місій";

  static String m51(query) => "Ядра за запитом \"${query}\" не знайдено";

  static String m168(count) => "${count} повторів";

  static String m7(rocketName, rocketType) =>
      "Ракета: ${rocketName} (${rocketType})";

  static String m8(percentage) => "${percentage}% успішних запусків";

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
    "aboutSettingsItem": MessageLookupByLibrary.simpleMessage("Про додаток"),
    "aboutSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Версія, посилання, відгуки",
    ),
    "activeStatus": MessageLookupByLibrary.simpleMessage("Активна"),
    "allObjectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "Всі цілі досягнуті",
    ),
    "apoapsis": MessageLookupByLibrary.simpleMessage("Апоцентр"),
    "appTitle": MessageLookupByLibrary.simpleMessage("ForteX"),
    "appearanceSettingsItem": MessageLookupByLibrary.simpleMessage(
      "Зовнішній вигляд",
    ),
    "appearanceSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Темна тема, динамічні кольори, мови",
    ),
    "appearanceTitle": MessageLookupByLibrary.simpleMessage("Зовнішній вигляд"),
    "article": MessageLookupByLibrary.simpleMessage("Стаття"),
    "blockLabel": m30,
    "borderRadiusButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Радіус кордону",
    ),
    "borderSideButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Кордона сторона",
    ),
    "coreSerial": MessageLookupByLibrary.simpleMessage("Серійний номер ядра"),
    "core_filter_search_hint": MessageLookupByLibrary.simpleMessage(
      "Пошук ядер або місій...",
    ),
    "core_filter_status_active": MessageLookupByLibrary.simpleMessage(
      "Активний",
    ),
    "core_filter_status_all": MessageLookupByLibrary.simpleMessage("Усі"),
    "core_filter_status_inactive": MessageLookupByLibrary.simpleMessage(
      "Неактивний",
    ),
    "core_filter_status_lost": MessageLookupByLibrary.simpleMessage(
      "Втрачений",
    ),
    "core_filter_status_unknown": MessageLookupByLibrary.simpleMessage(
      "Невідомо",
    ),
    "core_status_active": MessageLookupByLibrary.simpleMessage("активний"),
    "core_status_inactive": MessageLookupByLibrary.simpleMessage("неактивний"),
    "core_status_lost": MessageLookupByLibrary.simpleMessage("втрачений"),
    "core_status_unknown": MessageLookupByLibrary.simpleMessage("невідомий"),
    "coresLabel": MessageLookupByLibrary.simpleMessage("Ядра"),
    "currentSpeed": MessageLookupByLibrary.simpleMessage("Поточна швидкість"),
    "customers": MessageLookupByLibrary.simpleMessage("Клієнти"),
    "darkGoldThemeTitle": MessageLookupByLibrary.simpleMessage("Темне золото"),
    "darkMintThemeTitle": MessageLookupByLibrary.simpleMessage("Темна м’ята"),
    "darkThemeFollowSystemSettingsItemTitle":
        MessageLookupByLibrary.simpleMessage("Системна за замовчуванням"),
    "darkThemeOffSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Світла",
    ),
    "darkThemeOnSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Темна",
    ),
    "darkThemeSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Режим теми",
    ),
    "darkThemeTitle": MessageLookupByLibrary.simpleMessage("Темна тема"),
    "daysFromTodayTitle": m0,
    "daysSinceTodayTitle": m1,
    "diameterLabel": MessageLookupByLibrary.simpleMessage("Діаметр"),
    "disabledButtonTitle": MessageLookupByLibrary.simpleMessage("Вимкнено"),
    "disabledRoundedButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Вимкнено (кругла)",
    ),
    "disabledWithIconButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Вимкнено з іконкою",
    ),
    "dynamicColorSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Адаптувати кольори додатку до шпалер",
    ),
    "dynamicColorSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Використовувати динамічні кольори",
    ),
    "earthDistance": MessageLookupByLibrary.simpleMessage("Відстань до Землі"),
    "eccentricity": MessageLookupByLibrary.simpleMessage("Ексцентриситет"),
    "emailsTitle": MessageLookupByLibrary.simpleMessage("Електронні листи"),
    "emptyList": MessageLookupByLibrary.simpleMessage("Список порожній"),
    "enabledButtonTitle": MessageLookupByLibrary.simpleMessage("Увімкнено"),
    "engineDetails": MessageLookupByLibrary.simpleMessage("Деталі двигуна"),
    "error": MessageLookupByLibrary.simpleMessage("Помилка"),
    "errorLoadingCores": MessageLookupByLibrary.simpleMessage(
      "Помилка завантаження ядер",
    ),
    "experimentalThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Експериментальна тема",
    ),
    "firstLaunch": MessageLookupByLibrary.simpleMessage("Перший запуск"),
    "firstStage": MessageLookupByLibrary.simpleMessage("🚀 Перша ступінь"),
    "flight": MessageLookupByLibrary.simpleMessage("Політ"),
    "flightNumber": m2,
    "gridFins": MessageLookupByLibrary.simpleMessage("Сітчасті кермові"),
    "heightLabel": MessageLookupByLibrary.simpleMessage("Висота"),
    "iconAndPaddingButtonTitle": MessageLookupByLibrary.simpleMessage(
      "З іконкою та відступом",
    ),
    "iconButtonTitle": MessageLookupByLibrary.simpleMessage("З іконкою"),
    "id": MessageLookupByLibrary.simpleMessage("ID"),
    "inclination": MessageLookupByLibrary.simpleMessage("Нахил"),
    "itemDetailsTitle": MessageLookupByLibrary.simpleMessage("Деталі елементу"),
    "itemTitle": m3,
    "itemsTitle": MessageLookupByLibrary.simpleMessage("Приклади елементів"),
    "landing": MessageLookupByLibrary.simpleMessage("Приземлення"),
    "landingLegs": MessageLookupByLibrary.simpleMessage("Ноги приземлення"),
    "landingSuccess": MessageLookupByLibrary.simpleMessage(
      "Приземлення успішне",
    ),
    "launch": MessageLookupByLibrary.simpleMessage("Запуск"),
    "launchInformation": MessageLookupByLibrary.simpleMessage(
      "Інформація про запуск",
    ),
    "launchMass": MessageLookupByLibrary.simpleMessage("Маса запуску"),
    "launchSite": MessageLookupByLibrary.simpleMessage("Місце запуску"),
    "launchVehicle": MessageLookupByLibrary.simpleMessage("Ракета-носій"),
    "launched": m4,
    "launchedAt": m5,
    "launchesTitle": MessageLookupByLibrary.simpleMessage("Запуски"),
    "learnMore": MessageLookupByLibrary.simpleMessage("Дізнатися більше"),
    "lightGoldThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Світле золото",
    ),
    "lightMintThemeTitle": MessageLookupByLibrary.simpleMessage("Світла м’ята"),
    "lightThemeTitle": MessageLookupByLibrary.simpleMessage("Світла тема"),
    "linksResources": MessageLookupByLibrary.simpleMessage(
      "Посилання та ресурси",
    ),
    "longitude": MessageLookupByLibrary.simpleMessage("Довгота"),
    "manufacturer": MessageLookupByLibrary.simpleMessage("Виробник"),
    "marsDistance": MessageLookupByLibrary.simpleMessage("Відстань до Марса"),
    "mass": MessageLookupByLibrary.simpleMessage("Маса"),
    "massLabel": MessageLookupByLibrary.simpleMessage("Маса"),
    "millionKm": MessageLookupByLibrary.simpleMessage("мільйон км"),
    "missionDetails": MessageLookupByLibrary.simpleMessage("Деталі місії"),
    "missionFailed": MessageLookupByLibrary.simpleMessage("Місія не вдалася"),
    "missionOverview": MessageLookupByLibrary.simpleMessage("Огляд місії"),
    "missionSuccess": MessageLookupByLibrary.simpleMessage("Місія успішна"),
    "missionSuccessful": MessageLookupByLibrary.simpleMessage("Місія успішна"),
    "missionTimeline": MessageLookupByLibrary.simpleMessage("Хронологія місії"),
    "missionTitle": m6,
    "missions": m50,
    "na": MessageLookupByLibrary.simpleMessage("Н/Д"),
    "nationality": MessageLookupByLibrary.simpleMessage("Національність"),
    "newsScreen": MessageLookupByLibrary.simpleMessage("Новини"),
    "noCoresFound": m51,
    "noDetails": MessageLookupByLibrary.simpleMessage("Деталі відсутні"),
    "notAvailable": MessageLookupByLibrary.simpleMessage("Н/Д"),
    "numberLabel": MessageLookupByLibrary.simpleMessage("Кількість"),
    "objectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "Цілі досягнуті",
    ),
    "objectivesNotMet": MessageLookupByLibrary.simpleMessage(
      "Цілі місії не досягнуті",
    ),
    "orbit": MessageLookupByLibrary.simpleMessage("Орбіта"),
    "orbitalParameters": MessageLookupByLibrary.simpleMessage(
      "Орбітальні параметри",
    ),
    "orbitalPeriod": MessageLookupByLibrary.simpleMessage("Орбітальний період"),
    "overview": MessageLookupByLibrary.simpleMessage("Огляд"),
    "payload": MessageLookupByLibrary.simpleMessage("Корисне навантаження"),
    "payloadCapacity": MessageLookupByLibrary.simpleMessage(
      "Корисне навантаження",
    ),
    "payloadTitle": MessageLookupByLibrary.simpleMessage(
      "Корисне навантаження",
    ),
    "periapsis": MessageLookupByLibrary.simpleMessage("Перицентр"),
    "pressKit": MessageLookupByLibrary.simpleMessage("Прес-кит"),
    "propellant1Label": MessageLookupByLibrary.simpleMessage("Паливо 1"),
    "propellant2Label": MessageLookupByLibrary.simpleMessage("Паливо 2"),
    "recoveryShips": MessageLookupByLibrary.simpleMessage("Судна порятунку"),
    "reddit": MessageLookupByLibrary.simpleMessage("Reddit"),
    "retiredStatus": MessageLookupByLibrary.simpleMessage(
      "Знято з експлуатації",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Повторити"),
    "reused": MessageLookupByLibrary.simpleMessage("Повторне використання"),
    "reuses": m168,
    "roadsterDescription": MessageLookupByLibrary.simpleMessage(
      "Tesla Roadster Ілона Маска",
    ),
    "roadsterTitle": MessageLookupByLibrary.simpleMessage("Роадстер"),
    "rocket": m7,
    "rocketBlock": MessageLookupByLibrary.simpleMessage("Блок"),
    "rocketDetails": MessageLookupByLibrary.simpleMessage("Деталі ракети"),
    "rocketName": MessageLookupByLibrary.simpleMessage("Назва ракети"),
    "rocketTitle": MessageLookupByLibrary.simpleMessage("Ракета"),
    "rocketType": MessageLookupByLibrary.simpleMessage("Тип"),
    "rocketsTab": MessageLookupByLibrary.simpleMessage("Ракети"),
    "rocketsTitle": MessageLookupByLibrary.simpleMessage("Ракети"),
    "semiMajorAxis": MessageLookupByLibrary.simpleMessage("Велика піввісь"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Налаштування"),
    "siteIdLabel": MessageLookupByLibrary.simpleMessage("ID сайту:"),
    "spaceXCoresTitle": MessageLookupByLibrary.simpleMessage(
      "Супутникові ядра Falcon від SpaceX",
    ),
    "specifications": MessageLookupByLibrary.simpleMessage(
      "Технічні характеристики",
    ),
    "stagesLabel": MessageLookupByLibrary.simpleMessage("Стадії"),
    "staticFireTest": MessageLookupByLibrary.simpleMessage(
      "Статичний вогневий тест",
    ),
    "successRate": m8,
    "systemThemeTitle": MessageLookupByLibrary.simpleMessage("Системна тема"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Головна"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Налаштування"),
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
    "themeTitle": MessageLookupByLibrary.simpleMessage("Тема"),
    "thrustSeaLevelLabel": MessageLookupByLibrary.simpleMessage(
      "Тяга (на рівні моря)",
    ),
    "tons": MessageLookupByLibrary.simpleMessage("тонн"),
    "trackLive": MessageLookupByLibrary.simpleMessage("Слідкувати онлайн"),
    "transparentButtonTitle": MessageLookupByLibrary.simpleMessage("Прозора"),
    "tryAgainButton": MessageLookupByLibrary.simpleMessage("Спробувати ще раз"),
    "type": MessageLookupByLibrary.simpleMessage("Тип"),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Тип"),
    "unitDays": MessageLookupByLibrary.simpleMessage("днів"),
    "unitKph": MessageLookupByLibrary.simpleMessage("км/год"),
    "unknown": MessageLookupByLibrary.simpleMessage("Невідомо"),
    "versionLabel": MessageLookupByLibrary.simpleMessage("Версія"),
    "watchVideo": MessageLookupByLibrary.simpleMessage("Дивитися відео"),
    "wikipedia": MessageLookupByLibrary.simpleMessage("Вікіпедія"),
  };
}
