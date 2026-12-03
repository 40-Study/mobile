// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `ForteX`
  String get appTitle {
    return Intl.message(
      'ForteX',
      name: 'appTitle',
      desc: 'The title of the application',
      args: [],
    );
  }

  /// `Sample Items`
  String get itemsTitle {
    return Intl.message(
      'Sample Items',
      name: 'itemsTitle',
      desc: 'The title of the sample items',
      args: [],
    );
  }

  /// `Emails`
  String get emailsTitle {
    return Intl.message(
      'Emails',
      name: 'emailsTitle',
      desc: 'The title of the emails screen',
      args: [],
    );
  }

  /// `Launches`
  String get launchesTitle {
    return Intl.message(
      'Launches',
      name: 'launchesTitle',
      desc: 'The title of the launches screen',
      args: [],
    );
  }

  /// `Sample Item {id}`
  String itemTitle(Object id) {
    return Intl.message(
      'Sample Item $id',
      name: 'itemTitle',
      desc: 'The title of the item',
      args: [id],
    );
  }

  /// `Settings`
  String get settingsTitle {
    return Intl.message(
      'Settings',
      name: 'settingsTitle',
      desc: 'The title of the settings',
      args: [],
    );
  }

  /// `Appearance`
  String get appearanceTitle {
    return Intl.message(
      'Appearance',
      name: 'appearanceTitle',
      desc: 'Title for appearance screen',
      args: [],
    );
  }

  /// `Use dynamic colors`
  String get dynamicColorSettingsItemTitle {
    return Intl.message(
      'Use dynamic colors',
      name: 'dynamicColorSettingsItemTitle',
      desc: 'Title for enabling dynamic colors from wallpaper',
      args: [],
    );
  }

  /// `Adapt app colors to your wallpaper`
  String get dynamicColorSettingsItemDescription {
    return Intl.message(
      'Adapt app colors to your wallpaper',
      name: 'dynamicColorSettingsItemDescription',
      desc: 'Description for dynamic color setting',
      args: [],
    );
  }

  /// `Theme mode`
  String get darkThemeSettingsItemTitle {
    return Intl.message(
      'Theme mode',
      name: 'darkThemeSettingsItemTitle',
      desc: 'Title for selecting light/dark/system theme',
      args: [],
    );
  }

  /// `Dark`
  String get darkThemeOnSettingsItemTitle {
    return Intl.message(
      'Dark',
      name: 'darkThemeOnSettingsItemTitle',
      desc: 'Dark theme option',
      args: [],
    );
  }

  /// `Light`
  String get darkThemeOffSettingsItemTitle {
    return Intl.message(
      'Light',
      name: 'darkThemeOffSettingsItemTitle',
      desc: 'Light theme option',
      args: [],
    );
  }

  /// `System default`
  String get darkThemeFollowSystemSettingsItemTitle {
    return Intl.message(
      'System default',
      name: 'darkThemeFollowSystemSettingsItemTitle',
      desc: 'Option to follow system theme',
      args: [],
    );
  }

  /// `Try Again`
  String get tryAgainButton {
    return Intl.message(
      'Try Again',
      name: 'tryAgainButton',
      desc: 'Label for the retry button on error screens',
      args: [],
    );
  }

  /// `Appearance`
  String get appearanceSettingsItem {
    return Intl.message(
      'Appearance',
      name: 'appearanceSettingsItem',
      desc: 'Title for appearance settings item',
      args: [],
    );
  }

  /// `Dark theme dynamic color, languages`
  String get appearanceSettingsItemDescription {
    return Intl.message(
      'Dark theme dynamic color, languages',
      name: 'appearanceSettingsItemDescription',
      desc: 'Description for appearance settings item',
      args: [],
    );
  }

  /// `About`
  String get aboutSettingsItem {
    return Intl.message(
      'About',
      name: 'aboutSettingsItem',
      desc: 'Title for about settings item',
      args: [],
    );
  }

  /// `Version, links, feedback`
  String get aboutSettingsItemDescription {
    return Intl.message(
      'Version, links, feedback',
      name: 'aboutSettingsItemDescription',
      desc: 'Description for about settings item',
      args: [],
    );
  }

  /// `Mission: {mission}`
  String missionTitle(Object mission) {
    return Intl.message(
      'Mission: $mission',
      name: 'missionTitle',
      desc: 'The mission launch item label',
      args: [mission],
    );
  }

  /// `Launched at: {launchedAt}`
  String launchedAt(Object launchedAt) {
    return Intl.message(
      'Launched at: $launchedAt',
      name: 'launchedAt',
      desc: 'Launched at item label',
      args: [launchedAt],
    );
  }

  /// `Rocket: {rocketName} ({rocketType})`
  String rocket(Object rocketName, Object rocketType) {
    return Intl.message(
      'Rocket: $rocketName ($rocketType)',
      name: 'rocket',
      desc: 'Rocket item label',
      args: [rocketName, rocketType],
    );
  }

  /// `{days} days ago`
  String daysSinceTodayTitle(Object days) {
    return Intl.message(
      '$days days ago',
      name: 'daysSinceTodayTitle',
      desc: 'Shows how many days ago from today',
      args: [days],
    );
  }

  /// `In {days} days`
  String daysFromTodayTitle(Object days) {
    return Intl.message(
      'In $days days',
      name: 'daysFromTodayTitle',
      desc: 'Shows how many days from today',
      args: [days],
    );
  }

  /// `Theme`
  String get themeTitle {
    return Intl.message('Theme', name: 'themeTitle', desc: '', args: []);
  }

  /// `System Theme`
  String get systemThemeTitle {
    return Intl.message(
      'System Theme',
      name: 'systemThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Light Theme`
  String get lightThemeTitle {
    return Intl.message(
      'Light Theme',
      name: 'lightThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Dark Theme`
  String get darkThemeTitle {
    return Intl.message(
      'Dark Theme',
      name: 'darkThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Light Gold`
  String get lightGoldThemeTitle {
    return Intl.message(
      'Light Gold',
      name: 'lightGoldThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Dark Gold`
  String get darkGoldThemeTitle {
    return Intl.message(
      'Dark Gold',
      name: 'darkGoldThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Light Mint`
  String get lightMintThemeTitle {
    return Intl.message(
      'Light Mint',
      name: 'lightMintThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Dark Mint`
  String get darkMintThemeTitle {
    return Intl.message(
      'Dark Mint',
      name: 'darkMintThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Experimental Theme`
  String get experimentalThemeTitle {
    return Intl.message(
      'Experimental Theme',
      name: 'experimentalThemeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Item Details`
  String get itemDetailsTitle {
    return Intl.message(
      'Item Details',
      name: 'itemDetailsTitle',
      desc: 'The title of the Item Details screen',
      args: [],
    );
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `Empty list`
  String get emptyList {
    return Intl.message('Empty list', name: 'emptyList', desc: '', args: []);
  }

  /// `Home`
  String get tabHome {
    return Intl.message('Home', name: 'tabHome', desc: '', args: []);
  }

  /// `Settings`
  String get tabSettings {
    return Intl.message('Settings', name: 'tabSettings', desc: '', args: []);
  }

  /// `News`
  String get newsScreen {
    return Intl.message('News', name: 'newsScreen', desc: '', args: []);
  }

  /// `Disabled`
  String get disabledButtonTitle {
    return Intl.message(
      'Disabled',
      name: 'disabledButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Disabled Rounded`
  String get disabledRoundedButtonTitle {
    return Intl.message(
      'Disabled Rounded',
      name: 'disabledRoundedButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Disabled With Icon`
  String get disabledWithIconButtonTitle {
    return Intl.message(
      'Disabled With Icon',
      name: 'disabledWithIconButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enabled`
  String get enabledButtonTitle {
    return Intl.message(
      'Enabled',
      name: 'enabledButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `BorderRadius`
  String get borderRadiusButtonTitle {
    return Intl.message(
      'BorderRadius',
      name: 'borderRadiusButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `BorderSide`
  String get borderSideButtonTitle {
    return Intl.message(
      'BorderSide',
      name: 'borderSideButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `With Icon`
  String get iconButtonTitle {
    return Intl.message(
      'With Icon',
      name: 'iconButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `With Icon Padding`
  String get iconAndPaddingButtonTitle {
    return Intl.message(
      'With Icon Padding',
      name: 'iconAndPaddingButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Transparent`
  String get transparentButtonTitle {
    return Intl.message(
      'Transparent',
      name: 'transparentButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mission Timeline`
  String get missionTimeline {
    return Intl.message(
      'Mission Timeline',
      name: 'missionTimeline',
      desc: 'The title for the mission timeline card',
      args: [],
    );
  }

  /// `Static Fire Test`
  String get staticFireTest {
    return Intl.message(
      'Static Fire Test',
      name: 'staticFireTest',
      desc: 'Label for the static fire test item in the timeline',
      args: [],
    );
  }

  /// `Launch`
  String get launch {
    return Intl.message(
      'Launch',
      name: 'launch',
      desc: 'Label for the launch item in the timeline',
      args: [],
    );
  }

  /// `Mission Success`
  String get missionSuccess {
    return Intl.message(
      'Mission Success',
      name: 'missionSuccess',
      desc: 'Label for the mission success item in the timeline',
      args: [],
    );
  }

  /// `Objectives Completed`
  String get objectivesCompleted {
    return Intl.message(
      'Objectives Completed',
      name: 'objectivesCompleted',
      desc: 'Subtitle for mission success item',
      args: [],
    );
  }

  /// `Mission Successful`
  String get missionSuccessful {
    return Intl.message(
      'Mission Successful',
      name: 'missionSuccessful',
      desc: 'Displayed when the mission has succeeded',
      args: [],
    );
  }

  /// `Mission Failed`
  String get missionFailed {
    return Intl.message(
      'Mission Failed',
      name: 'missionFailed',
      desc: 'Displayed when the mission has failed',
      args: [],
    );
  }

  /// `All objectives completed`
  String get allObjectivesCompleted {
    return Intl.message(
      'All objectives completed',
      name: 'allObjectivesCompleted',
      desc: 'Subtitle when mission succeeded',
      args: [],
    );
  }

  /// `Mission objectives not met`
  String get objectivesNotMet {
    return Intl.message(
      'Mission objectives not met',
      name: 'objectivesNotMet',
      desc: 'Subtitle when mission failed',
      args: [],
    );
  }

  /// `Rocket`
  String get rocketTitle {
    return Intl.message(
      'Rocket',
      name: 'rocketTitle',
      desc: 'Label for the rocket stat card',
      args: [],
    );
  }

  /// `Payload`
  String get payload {
    return Intl.message(
      'Payload',
      name: 'payload',
      desc: 'Label for the payload stat card',
      args: [],
    );
  }

  /// `Orbit`
  String get orbit {
    return Intl.message(
      'Orbit',
      name: 'orbit',
      desc: 'Label for the orbit stat card',
      args: [],
    );
  }

  /// `Rocket Details`
  String get rocketDetails {
    return Intl.message(
      'Rocket Details',
      name: 'rocketDetails',
      desc: 'Title for the rocket card section',
      args: [],
    );
  }

  /// `Rocket Name`
  String get rocketName {
    return Intl.message(
      'Rocket Name',
      name: 'rocketName',
      desc: 'Label for rocket name in rocket details',
      args: [],
    );
  }

  /// `Type`
  String get rocketType {
    return Intl.message(
      'Type',
      name: 'rocketType',
      desc: 'Label for rocket type in rocket details',
      args: [],
    );
  }

  /// `Block`
  String get rocketBlock {
    return Intl.message(
      'Block',
      name: 'rocketBlock',
      desc: 'Label for rocket block number',
      args: [],
    );
  }

  /// `🚀 First Stage`
  String get firstStage {
    return Intl.message(
      '🚀 First Stage',
      name: 'firstStage',
      desc: 'Title for the first stage details',
      args: [],
    );
  }

  /// `Core Serial`
  String get coreSerial {
    return Intl.message(
      'Core Serial',
      name: 'coreSerial',
      desc: 'Label for the core serial number',
      args: [],
    );
  }

  /// `Flight`
  String get flight {
    return Intl.message(
      'Flight',
      name: 'flight',
      desc: 'Label for flight number',
      args: [],
    );
  }

  /// `Landing`
  String get landing {
    return Intl.message(
      'Landing',
      name: 'landing',
      desc: 'Label for landing type',
      args: [],
    );
  }

  /// `Landing Success`
  String get landingSuccess {
    return Intl.message(
      'Landing Success',
      name: 'landingSuccess',
      desc: 'Label for landing success indicator',
      args: [],
    );
  }

  /// `Grid Fins`
  String get gridFins {
    return Intl.message(
      'Grid Fins',
      name: 'gridFins',
      desc: 'Label for grid fins feature',
      args: [],
    );
  }

  /// `Landing Legs`
  String get landingLegs {
    return Intl.message(
      'Landing Legs',
      name: 'landingLegs',
      desc: 'Label for landing legs feature',
      args: [],
    );
  }

  /// `Reused`
  String get reused {
    return Intl.message(
      'Reused',
      name: 'reused',
      desc: 'Label for reused feature',
      args: [],
    );
  }

  /// `N/A`
  String get notAvailable {
    return Intl.message(
      'N/A',
      name: 'notAvailable',
      desc: 'Displayed when data is not available',
      args: [],
    );
  }

  /// `Recovery Ships`
  String get recoveryShips {
    return Intl.message(
      'Recovery Ships',
      name: 'recoveryShips',
      desc: 'Title for the recovery ships section',
      args: [],
    );
  }

  /// `Payload`
  String get payloadTitle {
    return Intl.message(
      'Payload',
      name: 'payloadTitle',
      desc: 'Title of the payload section',
      args: [],
    );
  }

  /// `ID`
  String get id {
    return Intl.message(
      'ID',
      name: 'id',
      desc: 'Label for payload ID',
      args: [],
    );
  }

  /// `Type`
  String get type {
    return Intl.message(
      'Type',
      name: 'type',
      desc: 'Label for payload type',
      args: [],
    );
  }

  /// `Mass`
  String get mass {
    return Intl.message(
      'Mass',
      name: 'mass',
      desc: 'Label for payload mass',
      args: [],
    );
  }

  /// `Manufacturer`
  String get manufacturer {
    return Intl.message(
      'Manufacturer',
      name: 'manufacturer',
      desc: 'Label for payload manufacturer',
      args: [],
    );
  }

  /// `Nationality`
  String get nationality {
    return Intl.message(
      'Nationality',
      name: 'nationality',
      desc: 'Label for payload nationality',
      args: [],
    );
  }

  /// `Customers`
  String get customers {
    return Intl.message(
      'Customers',
      name: 'customers',
      desc: 'Label for payload customers',
      args: [],
    );
  }

  /// `Mission Overview`
  String get missionOverview {
    return Intl.message(
      'Mission Overview',
      name: 'missionOverview',
      desc: 'Title for the mission overview section',
      args: [],
    );
  }

  /// `No details available`
  String get noDetails {
    return Intl.message(
      'No details available',
      name: 'noDetails',
      desc: 'Displayed when no mission details are provided',
      args: [],
    );
  }

  /// `Links & Resources`
  String get linksResources {
    return Intl.message(
      'Links & Resources',
      name: 'linksResources',
      desc: 'Title for links and resources section',
      args: [],
    );
  }

  /// `Watch Video`
  String get watchVideo {
    return Intl.message(
      'Watch Video',
      name: 'watchVideo',
      desc: 'Button label to watch video',
      args: [],
    );
  }

  /// `Wikipedia`
  String get wikipedia {
    return Intl.message(
      'Wikipedia',
      name: 'wikipedia',
      desc: 'Button label for Wikipedia link',
      args: [],
    );
  }

  /// `Article`
  String get article {
    return Intl.message(
      'Article',
      name: 'article',
      desc: 'Button label for article link',
      args: [],
    );
  }

  /// `Reddit`
  String get reddit {
    return Intl.message(
      'Reddit',
      name: 'reddit',
      desc: 'Button label for Reddit discussion',
      args: [],
    );
  }

  /// `Press Kit`
  String get pressKit {
    return Intl.message(
      'Press Kit',
      name: 'pressKit',
      desc: 'Button label for press kit link',
      args: [],
    );
  }

  /// `Launch Site`
  String get launchSite {
    return Intl.message(
      'Launch Site',
      name: 'launchSite',
      desc: 'Title for the launch site section',
      args: [],
    );
  }

  /// `Site ID:`
  String get siteIdLabel {
    return Intl.message(
      'Site ID:',
      name: 'siteIdLabel',
      desc: 'Label for site ID',
      args: [],
    );
  }

  /// `Flight #{number}`
  String flightNumber(Object number) {
    return Intl.message(
      'Flight #$number',
      name: 'flightNumber',
      desc: 'Label for the flight number',
      args: [number],
    );
  }

  /// `Rockets`
  String get rocketsTab {
    return Intl.message(
      'Rockets',
      name: 'rocketsTab',
      desc: 'The title of the Rockets tab',
      args: [],
    );
  }

  /// `Active`
  String get activeStatus {
    return Intl.message(
      'Active',
      name: 'activeStatus',
      desc: 'Label for active rocket',
      args: [],
    );
  }

  /// `Retired`
  String get retiredStatus {
    return Intl.message(
      'Retired',
      name: 'retiredStatus',
      desc: 'Label for retired rocket',
      args: [],
    );
  }

  /// `{percentage}% success`
  String successRate(Object percentage) {
    return Intl.message(
      '$percentage% success',
      name: 'successRate',
      desc: 'Label for rocket success rate with percentage',
      args: [percentage],
    );
  }

  /// `Rockets`
  String get rocketsTitle {
    return Intl.message(
      'Rockets',
      name: 'rocketsTitle',
      desc: 'The title of the Rockets screen',
      args: [],
    );
  }

  /// `Overview`
  String get overview {
    return Intl.message('Overview', name: 'overview', desc: '', args: []);
  }

  /// `Specifications`
  String get specifications {
    return Intl.message(
      'Specifications',
      name: 'specifications',
      desc: '',
      args: [],
    );
  }

  /// `Payload Capacity`
  String get payloadCapacity {
    return Intl.message(
      'Payload Capacity',
      name: 'payloadCapacity',
      desc: '',
      args: [],
    );
  }

  /// `Engine Details`
  String get engineDetails {
    return Intl.message(
      'Engine Details',
      name: 'engineDetails',
      desc: '',
      args: [],
    );
  }

  /// `Height`
  String get heightLabel {
    return Intl.message('Height', name: 'heightLabel', desc: '', args: []);
  }

  /// `Diameter`
  String get diameterLabel {
    return Intl.message('Diameter', name: 'diameterLabel', desc: '', args: []);
  }

  /// `Mass`
  String get massLabel {
    return Intl.message('Mass', name: 'massLabel', desc: '', args: []);
  }

  /// `Stages`
  String get stagesLabel {
    return Intl.message('Stages', name: 'stagesLabel', desc: '', args: []);
  }

  /// `Type`
  String get typeLabel {
    return Intl.message('Type', name: 'typeLabel', desc: '', args: []);
  }

  /// `Version`
  String get versionLabel {
    return Intl.message('Version', name: 'versionLabel', desc: '', args: []);
  }

  /// `Number`
  String get numberLabel {
    return Intl.message('Number', name: 'numberLabel', desc: '', args: []);
  }

  /// `Propellant 1`
  String get propellant1Label {
    return Intl.message(
      'Propellant 1',
      name: 'propellant1Label',
      desc: '',
      args: [],
    );
  }

  /// `Propellant 2`
  String get propellant2Label {
    return Intl.message(
      'Propellant 2',
      name: 'propellant2Label',
      desc: '',
      args: [],
    );
  }

  /// `Thrust (Sea Level)`
  String get thrustSeaLevelLabel {
    return Intl.message(
      'Thrust (Sea Level)',
      name: 'thrustSeaLevelLabel',
      desc: '',
      args: [],
    );
  }

  /// `tons`
  String get tons {
    return Intl.message('tons', name: 'tons', desc: '', args: []);
  }

  /// `Learn More`
  String get learnMore {
    return Intl.message('Learn More', name: 'learnMore', desc: '', args: []);
  }

  /// `Launch Information`
  String get launchInformation {
    return Intl.message(
      'Launch Information',
      name: 'launchInformation',
      desc: '',
      args: [],
    );
  }

  /// `Launch Mass`
  String get launchMass {
    return Intl.message('Launch Mass', name: 'launchMass', desc: '', args: []);
  }

  /// `Launch Vehicle`
  String get launchVehicle {
    return Intl.message(
      'Launch Vehicle',
      name: 'launchVehicle',
      desc: '',
      args: [],
    );
  }

  /// `Orbital Parameters`
  String get orbitalParameters {
    return Intl.message(
      'Orbital Parameters',
      name: 'orbitalParameters',
      desc: '',
      args: [],
    );
  }

  /// `million km`
  String get millionKm {
    return Intl.message('million km', name: 'millionKm', desc: '', args: []);
  }

  /// `Mission Details`
  String get missionDetails {
    return Intl.message(
      'Mission Details',
      name: 'missionDetails',
      desc: '',
      args: [],
    );
  }

  /// `Track Live`
  String get trackLive {
    return Intl.message('Track Live', name: 'trackLive', desc: '', args: []);
  }

  /// `Mars Distance`
  String get marsDistance {
    return Intl.message(
      'Mars Distance',
      name: 'marsDistance',
      desc: '',
      args: [],
    );
  }

  /// `Earth Distance`
  String get earthDistance {
    return Intl.message(
      'Earth Distance',
      name: 'earthDistance',
      desc: '',
      args: [],
    );
  }

  /// `Current Speed`
  String get currentSpeed {
    return Intl.message(
      'Current Speed',
      name: 'currentSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Orbital Period`
  String get orbitalPeriod {
    return Intl.message(
      'Orbital Period',
      name: 'orbitalPeriod',
      desc: '',
      args: [],
    );
  }

  /// `days`
  String get unitDays {
    return Intl.message('days', name: 'unitDays', desc: '', args: []);
  }

  /// `km/h`
  String get unitKph {
    return Intl.message('km/h', name: 'unitKph', desc: '', args: []);
  }

  /// `Launched: {date}`
  String launched(Object date) {
    return Intl.message(
      'Launched: $date',
      name: 'launched',
      desc: '',
      args: [date],
    );
  }

  /// `Roadster`
  String get roadsterTitle {
    return Intl.message('Roadster', name: 'roadsterTitle', desc: '', args: []);
  }

  /// `Elon Musk's Tesla Roadster`
  String get roadsterDescription {
    return Intl.message(
      'Elon Musk\'s Tesla Roadster',
      name: 'roadsterDescription',
      desc: '',
      args: [],
    );
  }

  /// `Apoapsis`
  String get apoapsis {
    return Intl.message('Apoapsis', name: 'apoapsis', desc: '', args: []);
  }

  /// `Periapsis`
  String get periapsis {
    return Intl.message('Periapsis', name: 'periapsis', desc: '', args: []);
  }

  /// `Semi-major axis`
  String get semiMajorAxis {
    return Intl.message(
      'Semi-major axis',
      name: 'semiMajorAxis',
      desc: '',
      args: [],
    );
  }

  /// `Eccentricity`
  String get eccentricity {
    return Intl.message(
      'Eccentricity',
      name: 'eccentricity',
      desc: '',
      args: [],
    );
  }

  /// `Inclination`
  String get inclination {
    return Intl.message('Inclination', name: 'inclination', desc: '', args: []);
  }

  /// `Longitude`
  String get longitude {
    return Intl.message('Longitude', name: 'longitude', desc: '', args: []);
  }

  /// `active`
  String get core_status_active {
    return Intl.message(
      'active',
      name: 'core_status_active',
      desc: '',
      args: [],
    );
  }

  /// `lost`
  String get core_status_lost {
    return Intl.message('lost', name: 'core_status_lost', desc: '', args: []);
  }

  /// `inactive`
  String get core_status_inactive {
    return Intl.message(
      'inactive',
      name: 'core_status_inactive',
      desc: '',
      args: [],
    );
  }

  /// `unknown`
  String get core_status_unknown {
    return Intl.message(
      'unknown',
      name: 'core_status_unknown',
      desc: '',
      args: [],
    );
  }

  /// `Error loading cores`
  String get errorLoadingCores {
    return Intl.message(
      'Error loading cores',
      name: 'errorLoadingCores',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `First Launch`
  String get firstLaunch {
    return Intl.message(
      'First Launch',
      name: 'firstLaunch',
      desc: '',
      args: [],
    );
  }

  /// `{count} missions`
  String missions(Object count) {
    return Intl.message(
      '$count missions',
      name: 'missions',
      desc: '',
      args: [count],
    );
  }

  /// `{count} reuses`
  String reuses(Object count) {
    return Intl.message(
      '$count reuses',
      name: 'reuses',
      desc: '',
      args: [count],
    );
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `N/A`
  String get na {
    return Intl.message('N/A', name: 'na', desc: '', args: []);
  }

  /// `All`
  String get core_filter_status_all {
    return Intl.message(
      'All',
      name: 'core_filter_status_all',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get core_filter_status_active {
    return Intl.message(
      'Active',
      name: 'core_filter_status_active',
      desc: '',
      args: [],
    );
  }

  /// `Lost`
  String get core_filter_status_lost {
    return Intl.message(
      'Lost',
      name: 'core_filter_status_lost',
      desc: '',
      args: [],
    );
  }

  /// `Inactive`
  String get core_filter_status_inactive {
    return Intl.message(
      'Inactive',
      name: 'core_filter_status_inactive',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get core_filter_status_unknown {
    return Intl.message(
      'Unknown',
      name: 'core_filter_status_unknown',
      desc: '',
      args: [],
    );
  }

  /// `Search cores or missions...`
  String get core_filter_search_hint {
    return Intl.message(
      'Search cores or missions...',
      name: 'core_filter_search_hint',
      desc: '',
      args: [],
    );
  }

  /// `No cores found for "{query}"`
  String noCoresFound(Object query) {
    return Intl.message(
      'No cores found for "$query"',
      name: 'noCoresFound',
      desc: '',
      args: [query],
    );
  }

  /// `Block {blockNumber}`
  String blockLabel(Object blockNumber) {
    return Intl.message(
      'Block $blockNumber',
      name: 'blockLabel',
      desc: '',
      args: [blockNumber],
    );
  }

  /// `SpaceX Falcon Cores`
  String get spaceXCoresTitle {
    return Intl.message(
      'SpaceX Falcon Cores',
      name: 'spaceXCoresTitle',
      desc: '',
      args: [],
    );
  }

  /// `Cores`
  String get coresLabel {
    return Intl.message('Cores', name: 'coresLabel', desc: '', args: []);
  }

  /// `Select Role`
  String get selectRoleTitle {
    return Intl.message(
      'Select Role',
      name: 'selectRoleTitle',
      desc: '',
      args: [],
    );
  }

  /// `Swipe to explore`
  String get selectRoleSubtitle {
    return Intl.message(
      'Swipe to explore',
      name: 'selectRoleSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Continue with {role}`
  String continueWithRole(Object role) {
    return Intl.message(
      'Continue with $role',
      name: 'continueWithRole',
      desc: '',
      args: [role],
    );
  }

  /// `Tap to select`
  String get tapToSelect {
    return Intl.message(
      'Tap to select',
      name: 'tapToSelect',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get alreadyHaveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Register`
  String get register {
    return Intl.message('Register', name: 'register', desc: '', args: []);
  }

  /// `Student`
  String get roleStudent {
    return Intl.message('Student', name: 'roleStudent', desc: '', args: []);
  }

  /// `Teacher`
  String get roleTeacher {
    return Intl.message('Teacher', name: 'roleTeacher', desc: '', args: []);
  }

  /// `Parent`
  String get roleParent {
    return Intl.message('Parent', name: 'roleParent', desc: '', args: []);
  }

  /// `Organization`
  String get roleOrganization {
    return Intl.message(
      'Organization',
      name: 'roleOrganization',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get loginTitle {
    return Intl.message('Login', name: 'loginTitle', desc: '', args: []);
  }

  /// `Welcome back`
  String get loginSubtitle {
    return Intl.message(
      'Welcome back',
      name: 'loginSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get emailLabel {
    return Intl.message('Email', name: 'emailLabel', desc: '', args: []);
  }

  /// `Enter your email`
  String get emailHint {
    return Intl.message(
      'Enter your email',
      name: 'emailHint',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get passwordLabel {
    return Intl.message('Password', name: 'passwordLabel', desc: '', args: []);
  }

  /// `Enter password`
  String get passwordHint {
    return Intl.message(
      'Enter password',
      name: 'passwordHint',
      desc: '',
      args: [],
    );
  }

  /// `Forgot password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot password?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get loginButton {
    return Intl.message('Login', name: 'loginButton', desc: '', args: []);
  }

  /// `Or continue with`
  String get orContinueWith {
    return Intl.message(
      'Or continue with',
      name: 'orContinueWith',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account?`
  String get dontHaveAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'dontHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Create Account`
  String get registerTitle {
    return Intl.message(
      'Create Account',
      name: 'registerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Start your learning journey`
  String get registerSubtitle {
    return Intl.message(
      'Start your learning journey',
      name: 'registerSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Full Name`
  String get fullNameLabel {
    return Intl.message('Full Name', name: 'fullNameLabel', desc: '', args: []);
  }

  /// `Enter your full name`
  String get fullNameHint {
    return Intl.message(
      'Enter your full name',
      name: 'fullNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get usernameLabel {
    return Intl.message('Username', name: 'usernameLabel', desc: '', args: []);
  }

  /// `Enter username`
  String get usernameHint {
    return Intl.message(
      'Enter username',
      name: 'usernameHint',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get confirmPasswordLabel {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Re-enter password`
  String get confirmPasswordHint {
    return Intl.message(
      'Re-enter password',
      name: 'confirmPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Register`
  String get registerButton {
    return Intl.message('Register', name: 'registerButton', desc: '', args: []);
  }

  /// `I agree to the`
  String get agreeToTerms {
    return Intl.message(
      'I agree to the',
      name: 'agreeToTerms',
      desc: '',
      args: [],
    );
  }

  /// `Terms of Service`
  String get termsOfService {
    return Intl.message(
      'Terms of Service',
      name: 'termsOfService',
      desc: '',
      args: [],
    );
  }

  /// `and`
  String get and {
    return Intl.message('and', name: 'and', desc: '', args: []);
  }

  /// `Privacy Policy`
  String get privacyPolicy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `OTP Verification`
  String get otpTitle {
    return Intl.message(
      'OTP Verification',
      name: 'otpTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter the OTP sent to {email}`
  String otpSubtitle(Object email) {
    return Intl.message(
      'Enter the OTP sent to $email',
      name: 'otpSubtitle',
      desc: '',
      args: [email],
    );
  }

  /// `Resend code`
  String get resendOtp {
    return Intl.message('Resend code', name: 'resendOtp', desc: '', args: []);
  }

  /// `Resend in {seconds}`
  String resendOtpIn(Object seconds) {
    return Intl.message(
      'Resend in $seconds',
      name: 'resendOtpIn',
      desc: '',
      args: [seconds],
    );
  }

  /// `Verify`
  String get verifyButton {
    return Intl.message('Verify', name: 'verifyButton', desc: '', args: []);
  }

  /// `Forgot Password`
  String get forgotPasswordTitle {
    return Intl.message(
      'Forgot Password',
      name: 'forgotPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter email to receive recovery code`
  String get forgotPasswordSubtitle {
    return Intl.message(
      'Enter email to receive recovery code',
      name: 'forgotPasswordSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Send Recovery Code`
  String get sendResetCode {
    return Intl.message(
      'Send Recovery Code',
      name: 'sendResetCode',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPasswordTitle {
    return Intl.message(
      'Reset Password',
      name: 'resetPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPasswordLabel {
    return Intl.message(
      'New Password',
      name: 'newPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter new password`
  String get newPasswordHint {
    return Intl.message(
      'Enter new password',
      name: 'newPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPasswordButton {
    return Intl.message(
      'Reset Password',
      name: 'resetPasswordButton',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profileTitle {
    return Intl.message('Profile', name: 'profileTitle', desc: '', args: []);
  }

  /// `Edit Profile`
  String get editProfile {
    return Intl.message(
      'Edit Profile',
      name: 'editProfile',
      desc: '',
      args: [],
    );
  }

  /// `Phone Number`
  String get phoneLabel {
    return Intl.message('Phone Number', name: 'phoneLabel', desc: '', args: []);
  }

  /// `Date of Birth`
  String get dateOfBirthLabel {
    return Intl.message(
      'Date of Birth',
      name: 'dateOfBirthLabel',
      desc: '',
      args: [],
    );
  }

  /// `Bio`
  String get bioLabel {
    return Intl.message('Bio', name: 'bioLabel', desc: '', args: []);
  }

  /// `Save Changes`
  String get saveChanges {
    return Intl.message(
      'Save Changes',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePasswordTitle {
    return Intl.message(
      'Change Password',
      name: 'changePasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Current Password`
  String get currentPasswordLabel {
    return Intl.message(
      'Current Password',
      name: 'currentPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePasswordButton {
    return Intl.message(
      'Change Password',
      name: 'changePasswordButton',
      desc: '',
      args: [],
    );
  }

  /// `Security`
  String get securityTitle {
    return Intl.message('Security', name: 'securityTitle', desc: '', args: []);
  }

  /// `Linked Accounts`
  String get linkedAccounts {
    return Intl.message(
      'Linked Accounts',
      name: 'linkedAccounts',
      desc: '',
      args: [],
    );
  }

  /// `Logged In Devices`
  String get devices {
    return Intl.message(
      'Logged In Devices',
      name: 'devices',
      desc: '',
      args: [],
    );
  }

  /// `Logout All Devices`
  String get logoutAllDevices {
    return Intl.message(
      'Logout All Devices',
      name: 'logoutAllDevices',
      desc: '',
      args: [],
    );
  }

  /// `Delete Account`
  String get deleteAccount {
    return Intl.message(
      'Delete Account',
      name: 'deleteAccount',
      desc: '',
      args: [],
    );
  }

  /// `Logout`
  String get logout {
    return Intl.message('Logout', name: 'logout', desc: '', args: []);
  }

  /// `Are you sure you want to logout?`
  String get logoutConfirm {
    return Intl.message(
      'Are you sure you want to logout?',
      name: 'logoutConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `This field is required`
  String get errorRequired {
    return Intl.message(
      'This field is required',
      name: 'errorRequired',
      desc: '',
      args: [],
    );
  }

  /// `Invalid email address`
  String get errorInvalidEmail {
    return Intl.message(
      'Invalid email address',
      name: 'errorInvalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 8 characters`
  String get errorPasswordTooShort {
    return Intl.message(
      'Password must be at least 8 characters',
      name: 'errorPasswordTooShort',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get errorPasswordMismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'errorPasswordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Invalid OTP code`
  String get errorInvalidOtp {
    return Intl.message(
      'Invalid OTP code',
      name: 'errorInvalidOtp',
      desc: '',
      args: [],
    );
  }

  /// `Network connection error`
  String get errorNetworkError {
    return Intl.message(
      'Network connection error',
      name: 'errorNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The connection is too slow, please try again.`
  String get errorNetworkTimeout {
    return Intl.message(
      'The connection is too slow, please try again.',
      name: 'errorNetworkTimeout',
      desc: '',
      args: [],
    );
  }

  /// `The connection certificate is invalid.`
  String get errorNetworkBadCertificate {
    return Intl.message(
      'The connection certificate is invalid.',
      name: 'errorNetworkBadCertificate',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred`
  String get errorUnknown {
    return Intl.message(
      'An error occurred',
      name: 'errorUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get languageTitle {
    return Intl.message('Language', name: 'languageTitle', desc: '', args: []);
  }

  /// `Students`
  String get students {
    return Intl.message('Students', name: 'students', desc: '', args: []);
  }

  /// `Courses`
  String get courses {
    return Intl.message('Courses', name: 'courses', desc: '', args: []);
  }

  /// `Rating`
  String get rating {
    return Intl.message('Rating', name: 'rating', desc: '', args: []);
  }

  /// `View All`
  String get viewAll {
    return Intl.message('View All', name: 'viewAll', desc: '', args: []);
  }

  /// `Featured Courses`
  String get featuredCourses {
    return Intl.message(
      'Featured Courses',
      name: 'featuredCourses',
      desc: '',
      args: [],
    );
  }

  /// `Edit Cover`
  String get editCover {
    return Intl.message('Edit Cover', name: 'editCover', desc: '', args: []);
  }

  /// `XP Points`
  String get xpPoints {
    return Intl.message('XP Points', name: 'xpPoints', desc: '', args: []);
  }

  /// `Streak`
  String get streak {
    return Intl.message('Streak', name: 'streak', desc: '', args: []);
  }

  /// `Overview`
  String get tabOverview {
    return Intl.message('Overview', name: 'tabOverview', desc: '', args: []);
  }

  /// `Achievements`
  String get tabAchievements {
    return Intl.message(
      'Achievements',
      name: 'tabAchievements',
      desc: '',
      args: [],
    );
  }

  /// `Children`
  String get tabChildren {
    return Intl.message('Children', name: 'tabChildren', desc: '', args: []);
  }

  /// `Notifications`
  String get tabNotifications {
    return Intl.message(
      'Notifications',
      name: 'tabNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Joined {date}`
  String joinedOn(Object date) {
    return Intl.message(
      'Joined $date',
      name: 'joinedOn',
      desc: '',
      args: [date],
    );
  }

  /// `Account Information`
  String get accountInfo {
    return Intl.message(
      'Account Information',
      name: 'accountInfo',
      desc: '',
      args: [],
    );
  }

  /// `Not updated`
  String get notUpdated {
    return Intl.message('Not updated', name: 'notUpdated', desc: '', args: []);
  }

  /// `Joined Date`
  String get joinedDate {
    return Intl.message('Joined Date', name: 'joinedDate', desc: '', args: []);
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Switch Role`
  String get switchRole {
    return Intl.message('Switch Role', name: 'switchRole', desc: '', args: []);
  }

  /// `Skills`
  String get skills {
    return Intl.message('Skills', name: 'skills', desc: '', args: []);
  }

  /// `Interests`
  String get interests {
    return Intl.message('Interests', name: 'interests', desc: '', args: []);
  }

  /// `Achievements`
  String get achievements {
    return Intl.message(
      'Achievements',
      name: 'achievements',
      desc: '',
      args: [],
    );
  }

  /// `Contact`
  String get contact {
    return Intl.message('Contact', name: 'contact', desc: '', args: []);
  }

  /// `Total Earnings`
  String get totalEarnings {
    return Intl.message(
      'Total Earnings',
      name: 'totalEarnings',
      desc: '',
      args: [],
    );
  }

  /// `this month`
  String get thisMonth {
    return Intl.message('this month', name: 'thisMonth', desc: '', args: []);
  }

  /// `Children`
  String get children {
    return Intl.message('Children', name: 'children', desc: '', args: []);
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `Classes`
  String get classes {
    return Intl.message('Classes', name: 'classes', desc: '', args: []);
  }

  /// `Password & Security`
  String get passwordAndSecurity {
    return Intl.message(
      'Password & Security',
      name: 'passwordAndSecurity',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get loginSection {
    return Intl.message('Login', name: 'loginSection', desc: '', args: []);
  }

  /// `Change Password`
  String get changePassword {
    return Intl.message(
      'Change Password',
      name: 'changePassword',
      desc: '',
      args: [],
    );
  }

  /// `Use a strong password you don't use elsewhere`
  String get changePasswordHint {
    return Intl.message(
      'Use a strong password you don\'t use elsewhere',
      name: 'changePasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Password changed successfully`
  String get passwordChangedSuccess {
    return Intl.message(
      'Password changed successfully',
      name: 'passwordChangedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Logged out all devices`
  String get loggedOutAllDevices {
    return Intl.message(
      'Logged out all devices',
      name: 'loggedOutAllDevices',
      desc: '',
      args: [],
    );
  }

  /// `Unlinked {provider}`
  String unlinkedAccount(Object provider) {
    return Intl.message(
      'Unlinked $provider',
      name: 'unlinkedAccount',
      desc: '',
      args: [provider],
    );
  }

  /// `Where you're logged in`
  String get whereYouLoggedIn {
    return Intl.message(
      'Where you\'re logged in',
      name: 'whereYouLoggedIn',
      desc: '',
      args: [],
    );
  }

  /// `Logout All`
  String get logoutAll {
    return Intl.message('Logout All', name: 'logoutAll', desc: '', args: []);
  }

  /// `Advanced`
  String get advanced {
    return Intl.message('Advanced', name: 'advanced', desc: '', args: []);
  }

  /// `Security notification emails`
  String get securityEmails {
    return Intl.message(
      'Security notification emails',
      name: 'securityEmails',
      desc: '',
      args: [],
    );
  }

  /// `View official emails from us`
  String get securityEmailsHint {
    return Intl.message(
      'View official emails from us',
      name: 'securityEmailsHint',
      desc: '',
      args: [],
    );
  }

  /// `Activity history`
  String get activityHistory {
    return Intl.message(
      'Activity history',
      name: 'activityHistory',
      desc: '',
      args: [],
    );
  }

  /// `View all account-related actions`
  String get activityHistoryHint {
    return Intl.message(
      'View all account-related actions',
      name: 'activityHistoryHint',
      desc: '',
      args: [],
    );
  }

  /// `Account ID: {id}`
  String accountId(Object id) {
    return Intl.message(
      'Account ID: $id',
      name: 'accountId',
      desc: '',
      args: [id],
    );
  }

  /// `Logout all devices`
  String get logoutAllDevicesTitle {
    return Intl.message(
      'Logout all devices',
      name: 'logoutAllDevicesTitle',
      desc: '',
      args: [],
    );
  }

  /// `You will be logged out of all devices, including this one. You will need to log in again.`
  String get logoutAllDevicesContent {
    return Intl.message(
      'You will be logged out of all devices, including this one. You will need to log in again.',
      name: 'logoutAllDevicesContent',
      desc: '',
      args: [],
    );
  }

  /// `Unlink {provider}`
  String unlinkAccount(Object provider) {
    return Intl.message(
      'Unlink $provider',
      name: 'unlinkAccount',
      desc: '',
      args: [provider],
    );
  }

  /// `You will not be able to log in with {provider} after unlinking. Are you sure?`
  String unlinkAccountContent(Object provider) {
    return Intl.message(
      'You will not be able to log in with $provider after unlinking. Are you sure?',
      name: 'unlinkAccountContent',
      desc: '',
      args: [provider],
    );
  }

  /// `Unlink`
  String get unlink {
    return Intl.message('Unlink', name: 'unlink', desc: '', args: []);
  }

  /// `Linking {provider} is only available in production`
  String linkOnlyProduction(Object provider) {
    return Intl.message(
      'Linking $provider is only available in production',
      name: 'linkOnlyProduction',
      desc: '',
      args: [provider],
    );
  }

  /// `Server not configured`
  String get serverNotConfigured {
    return Intl.message(
      'Server not configured',
      name: 'serverNotConfigured',
      desc: '',
      args: [],
    );
  }

  /// `Cannot open browser`
  String get cannotOpenBrowser {
    return Intl.message(
      'Cannot open browser',
      name: 'cannotOpenBrowser',
      desc: '',
      args: [],
    );
  }

  /// `Cannot link with {provider}`
  String cannotLink(Object provider) {
    return Intl.message(
      'Cannot link with $provider',
      name: 'cannotLink',
      desc: '',
      args: [provider],
    );
  }

  /// `No devices found`
  String get noDevices {
    return Intl.message(
      'No devices found',
      name: 'noDevices',
      desc: '',
      args: [],
    );
  }

  /// `Reload`
  String get reload {
    return Intl.message('Reload', name: 'reload', desc: '', args: []);
  }

  /// `This device`
  String get thisDevice {
    return Intl.message('This device', name: 'thisDevice', desc: '', args: []);
  }

  /// `Unknown device`
  String get unknownDevice {
    return Intl.message(
      'Unknown device',
      name: 'unknownDevice',
      desc: '',
      args: [],
    );
  }

  /// `Link with {provider}`
  String linkWith(Object provider) {
    return Intl.message(
      'Link with $provider',
      name: 'linkWith',
      desc: '',
      args: [provider],
    );
  }

  /// `Login with this profile`
  String get loginWithThisProfile {
    return Intl.message(
      'Login with this profile',
      name: 'loginWithThisProfile',
      desc: '',
      args: [],
    );
  }

  /// `Swipe to change profile`
  String get swipeToChangeProfile {
    return Intl.message(
      'Swipe to change profile',
      name: 'swipeToChangeProfile',
      desc: '',
      args: [],
    );
  }

  /// `Organization profile`
  String get organizationProfile {
    return Intl.message(
      'Organization profile',
      name: 'organizationProfile',
      desc: '',
      args: [],
    );
  }

  /// `System profile`
  String get systemProfile {
    return Intl.message(
      'System profile',
      name: 'systemProfile',
      desc: '',
      args: [],
    );
  }

  /// `Choose profile`
  String get chooseProfileTitle {
    return Intl.message(
      'Choose profile',
      name: 'chooseProfileTitle',
      desc: '',
      args: [],
    );
  }

  /// `You have multiple profiles. Choose one to continue.`
  String get chooseProfileSubtitle {
    return Intl.message(
      'You have multiple profiles. Choose one to continue.',
      name: 'chooseProfileSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Achievement`
  String get achievementTitle {
    return Intl.message(
      'Achievement',
      name: 'achievementTitle',
      desc: '',
      args: [],
    );
  }

  /// `All Badges`
  String get allBadges {
    return Intl.message('All Badges', name: 'allBadges', desc: '', args: []);
  }

  /// `{earned} / {total} badges earned`
  String badgesEarned(Object earned, Object total) {
    return Intl.message(
      '$earned / $total badges earned',
      name: 'badgesEarned',
      desc: '',
      args: [earned, total],
    );
  }

  /// `Overall Progress`
  String get overallProgress {
    return Intl.message(
      'Overall Progress',
      name: 'overallProgress',
      desc: '',
      args: [],
    );
  }

  /// `Earned`
  String get earned {
    return Intl.message('Earned', name: 'earned', desc: '', args: []);
  }

  /// `In Progress`
  String get inProgress {
    return Intl.message('In Progress', name: 'inProgress', desc: '', args: []);
  }

  /// `Not Earned`
  String get notEarned {
    return Intl.message('Not Earned', name: 'notEarned', desc: '', args: []);
  }

  /// `Filter`
  String get filter {
    return Intl.message('Filter', name: 'filter', desc: '', args: []);
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `Learning`
  String get learning {
    return Intl.message('Learning', name: 'learning', desc: '', args: []);
  }

  /// `Habit`
  String get habit {
    return Intl.message('Habit', name: 'habit', desc: '', args: []);
  }

  /// `Achievement`
  String get achievement {
    return Intl.message('Achievement', name: 'achievement', desc: '', args: []);
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `Category`
  String get category {
    return Intl.message('Category', name: 'category', desc: '', args: []);
  }

  /// `Apply`
  String get apply {
    return Intl.message('Apply', name: 'apply', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `NEW`
  String get newBadge {
    return Intl.message('NEW', name: 'newBadge', desc: '', args: []);
  }

  /// `Certificate`
  String get certificate {
    return Intl.message('Certificate', name: 'certificate', desc: '', args: []);
  }

  /// `Your Certificates`
  String get yourCertificates {
    return Intl.message(
      'Your Certificates',
      name: 'yourCertificates',
      desc: '',
      args: [],
    );
  }

  /// `{count} certificates earned`
  String certificatesEarned(Object count) {
    return Intl.message(
      '$count certificates earned',
      name: 'certificatesEarned',
      desc: '',
      args: [count],
    );
  }

  /// `Completed`
  String get completed {
    return Intl.message('Completed', name: 'completed', desc: '', args: []);
  }

  /// `Studying`
  String get studying {
    return Intl.message('Studying', name: 'studying', desc: '', args: []);
  }

  /// `Design`
  String get design {
    return Intl.message('Design', name: 'design', desc: '', args: []);
  }

  /// `Programming`
  String get programming {
    return Intl.message('Programming', name: 'programming', desc: '', args: []);
  }

  /// `Business`
  String get business {
    return Intl.message('Business', name: 'business', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `lessons`
  String get lessons {
    return Intl.message('lessons', name: 'lessons', desc: '', args: []);
  }

  /// `Certificate Detail`
  String get certificateDetail {
    return Intl.message(
      'Certificate Detail',
      name: 'certificateDetail',
      desc: '',
      args: [],
    );
  }

  /// `This certificate confirms you have completed the course and mastered the fundamentals.`
  String get certificateConfirm {
    return Intl.message(
      'This certificate confirms you have completed the course and mastered the fundamentals.',
      name: 'certificateConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `Share`
  String get share {
    return Intl.message('Share', name: 'share', desc: '', args: []);
  }

  /// `Add to\nLinkedIn`
  String get addToLinkedIn {
    return Intl.message(
      'Add to\nLinkedIn',
      name: 'addToLinkedIn',
      desc: '',
      args: [],
    );
  }

  /// `Print`
  String get printCertificate {
    return Intl.message('Print', name: 'printCertificate', desc: '', args: []);
  }

  /// `Course Information`
  String get courseInfo {
    return Intl.message(
      'Course Information',
      name: 'courseInfo',
      desc: '',
      args: [],
    );
  }

  /// `Course`
  String get course {
    return Intl.message('Course', name: 'course', desc: '', args: []);
  }

  /// `Completion Date`
  String get completionDate {
    return Intl.message(
      'Completion Date',
      name: 'completionDate',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get duration {
    return Intl.message('Duration', name: 'duration', desc: '', args: []);
  }

  /// `Instructor`
  String get instructor {
    return Intl.message('Instructor', name: 'instructor', desc: '', args: []);
  }

  /// `Level`
  String get level {
    return Intl.message('Level', name: 'level', desc: '', args: []);
  }

  /// `Basic`
  String get basic {
    return Intl.message('Basic', name: 'basic', desc: '', args: []);
  }

  /// `Skills Earned`
  String get skillsEarned {
    return Intl.message(
      'Skills Earned',
      name: 'skillsEarned',
      desc: '',
      args: [],
    );
  }

  /// `Download PDF`
  String get downloadPdf {
    return Intl.message(
      'Download PDF',
      name: 'downloadPdf',
      desc: '',
      args: [],
    );
  }

  /// `Copy Link`
  String get copyLink {
    return Intl.message('Copy Link', name: 'copyLink', desc: '', args: []);
  }

  /// `Show QR Code`
  String get showQrCode {
    return Intl.message('Show QR Code', name: 'showQrCode', desc: '', args: []);
  }

  /// `Report Issue`
  String get reportIssue {
    return Intl.message(
      'Report Issue',
      name: 'reportIssue',
      desc: '',
      args: [],
    );
  }

  /// `View Certificate`
  String get viewCertificate {
    return Intl.message(
      'View Certificate',
      name: 'viewCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Continue Learning`
  String get continueLearning {
    return Intl.message(
      'Continue Learning',
      name: 'continueLearning',
      desc: '',
      args: [],
    );
  }

  /// `Recent Badges`
  String get recentBadges {
    return Intl.message(
      'Recent Badges',
      name: 'recentBadges',
      desc: '',
      args: [],
    );
  }

  /// `Learning Activity`
  String get learningActivity {
    return Intl.message(
      'Learning Activity',
      name: 'learningActivity',
      desc: '',
      args: [],
    );
  }

  /// `{count} days learned`
  String daysLearned(Object count) {
    return Intl.message(
      '$count days learned',
      name: 'daysLearned',
      desc: '',
      args: [count],
    );
  }

  /// `Less`
  String get less {
    return Intl.message('Less', name: 'less', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Learning Trend`
  String get learningTrend {
    return Intl.message(
      'Learning Trend',
      name: 'learningTrend',
      desc: '',
      args: [],
    );
  }

  /// `Last 7 days`
  String get last7Days {
    return Intl.message('Last 7 days', name: 'last7Days', desc: '', args: []);
  }

  /// `min`
  String get minutes {
    return Intl.message('min', name: 'minutes', desc: '', args: []);
  }

  /// `Study Hours`
  String get studyHours {
    return Intl.message('Study Hours', name: 'studyHours', desc: '', args: []);
  }

  /// `Completed Lessons`
  String get completedLessons {
    return Intl.message(
      'Completed Lessons',
      name: 'completedLessons',
      desc: '',
      args: [],
    );
  }

  /// `Badges`
  String get badges {
    return Intl.message('Badges', name: 'badges', desc: '', args: []);
  }

  /// `Good morning`
  String get goodMorning {
    return Intl.message(
      'Good morning',
      name: 'goodMorning',
      desc: '',
      args: [],
    );
  }

  /// `Good afternoon`
  String get goodAfternoon {
    return Intl.message(
      'Good afternoon',
      name: 'goodAfternoon',
      desc: '',
      args: [],
    );
  }

  /// `Good evening`
  String get goodEvening {
    return Intl.message(
      'Good evening',
      name: 'goodEvening',
      desc: '',
      args: [],
    );
  }

  /// `Your account`
  String get yourAccount {
    return Intl.message(
      'Your account',
      name: 'yourAccount',
      desc: '',
      args: [],
    );
  }

  /// `Switch profile`
  String get switchProfile {
    return Intl.message(
      'Switch profile',
      name: 'switchProfile',
      desc: '',
      args: [],
    );
  }

  /// `Add profile`
  String get addProfile {
    return Intl.message('Add profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Update your personal details`
  String get updatePersonalDetails {
    return Intl.message(
      'Update your personal details',
      name: 'updatePersonalDetails',
      desc: '',
      args: [],
    );
  }

  /// `Password, 2FA, login devices`
  String get passwordSecurityHint {
    return Intl.message(
      'Password, 2FA, login devices',
      name: 'passwordSecurityHint',
      desc: '',
      args: [],
    );
  }

  /// `Subscription`
  String get subscription {
    return Intl.message(
      'Subscription',
      name: 'subscription',
      desc: '',
      args: [],
    );
  }

  /// `Manage your plan and billing`
  String get managePlanBilling {
    return Intl.message(
      'Manage your plan and billing',
      name: 'managePlanBilling',
      desc: '',
      args: [],
    );
  }

  /// `Customize your notifications`
  String get customizeNotifications {
    return Intl.message(
      'Customize your notifications',
      name: 'customizeNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get privacy {
    return Intl.message('Privacy', name: 'privacy', desc: '', args: []);
  }

  /// `Manage your privacy settings`
  String get managePrivacySettings {
    return Intl.message(
      'Manage your privacy settings',
      name: 'managePrivacySettings',
      desc: '',
      args: [],
    );
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Help center`
  String get helpCenter {
    return Intl.message('Help center', name: 'helpCenter', desc: '', args: []);
  }

  /// `FAQ and support`
  String get faqAndSupport {
    return Intl.message(
      'FAQ and support',
      name: 'faqAndSupport',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}`
  String version(Object version) {
    return Intl.message(
      'Version $version',
      name: 'version',
      desc: '',
      args: [version],
    );
  }

  /// `Sign out from your current account`
  String get signOutHint {
    return Intl.message(
      'Sign out from your current account',
      name: 'signOutHint',
      desc: '',
      args: [],
    );
  }

  /// `Premium`
  String get premium {
    return Intl.message('Premium', name: 'premium', desc: '', args: []);
  }

  /// `Student`
  String get student {
    return Intl.message('Student', name: 'student', desc: '', args: []);
  }

  /// `Change photo`
  String get changePhoto {
    return Intl.message(
      'Change photo',
      name: 'changePhoto',
      desc: '',
      args: [],
    );
  }

  /// `Tell us about yourself...`
  String get bioHint {
    return Intl.message(
      'Tell us about yourself...',
      name: 'bioHint',
      desc: '',
      args: [],
    );
  }

  /// `Verified`
  String get verified {
    return Intl.message('Verified', name: 'verified', desc: '', args: []);
  }

  /// `Portfolio`
  String get portfolio {
    return Intl.message('Portfolio', name: 'portfolio', desc: '', args: []);
  }

  /// `My Portfolio`
  String get myPortfolio {
    return Intl.message(
      'My Portfolio',
      name: 'myPortfolio',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get editPortfolio {
    return Intl.message('Edit', name: 'editPortfolio', desc: '', args: []);
  }

  /// `Preview`
  String get previewPortfolio {
    return Intl.message(
      'Preview',
      name: 'previewPortfolio',
      desc: '',
      args: [],
    );
  }

  /// `Introduction`
  String get introduction {
    return Intl.message(
      'Introduction',
      name: 'introduction',
      desc: '',
      args: [],
    );
  }

  /// `Featured Projects`
  String get featuredProjects {
    return Intl.message(
      'Featured Projects',
      name: 'featuredProjects',
      desc: '',
      args: [],
    );
  }

  /// `Experience`
  String get experience {
    return Intl.message('Experience', name: 'experience', desc: '', args: []);
  }

  /// `Education`
  String get education {
    return Intl.message('Education', name: 'education', desc: '', args: []);
  }

  /// `Years experience`
  String get yearsExperience {
    return Intl.message(
      'Years experience',
      name: 'yearsExperience',
      desc: '',
      args: [],
    );
  }

  /// `Projects completed`
  String get projectsCompleted {
    return Intl.message(
      'Projects completed',
      name: 'projectsCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Followers`
  String get followers {
    return Intl.message('Followers', name: 'followers', desc: '', args: []);
  }

  /// `Add project`
  String get addProject {
    return Intl.message('Add project', name: 'addProject', desc: '', args: []);
  }

  /// `Add experience`
  String get addExperience {
    return Intl.message(
      'Add experience',
      name: 'addExperience',
      desc: '',
      args: [],
    );
  }

  /// `Add education`
  String get addEducation {
    return Intl.message(
      'Add education',
      name: 'addEducation',
      desc: '',
      args: [],
    );
  }

  /// `Add skill`
  String get addSkill {
    return Intl.message('Add skill', name: 'addSkill', desc: '', args: []);
  }

  /// `Present`
  String get present {
    return Intl.message('Present', name: 'present', desc: '', args: []);
  }

  /// `Customize portfolio`
  String get customizePortfolio {
    return Intl.message(
      'Customize portfolio',
      name: 'customizePortfolio',
      desc: '',
      args: [],
    );
  }

  /// `Manage layout`
  String get manageLayout {
    return Intl.message(
      'Manage layout',
      name: 'manageLayout',
      desc: '',
      args: [],
    );
  }

  /// `Toggle section visibility`
  String get toggleVisibility {
    return Intl.message(
      'Toggle section visibility',
      name: 'toggleVisibility',
      desc: '',
      args: [],
    );
  }

  /// `Public`
  String get publicPortfolio {
    return Intl.message('Public', name: 'publicPortfolio', desc: '', args: []);
  }

  /// `Only me`
  String get privatePortfolio {
    return Intl.message(
      'Only me',
      name: 'privatePortfolio',
      desc: '',
      args: [],
    );
  }

  /// `People with link`
  String get linkOnlyPortfolio {
    return Intl.message(
      'People with link',
      name: 'linkOnlyPortfolio',
      desc: '',
      args: [],
    );
  }

  /// `Saved`
  String get saved {
    return Intl.message('Saved', name: 'saved', desc: '', args: []);
  }

  /// `Saving...`
  String get saving {
    return Intl.message('Saving...', name: 'saving', desc: '', args: []);
  }

  /// `View Portfolio`
  String get viewPortfolio {
    return Intl.message(
      'View Portfolio',
      name: 'viewPortfolio',
      desc: '',
      args: [],
    );
  }

  /// `Project name`
  String get projectName {
    return Intl.message(
      'Project name',
      name: 'projectName',
      desc: '',
      args: [],
    );
  }

  /// `E.g: EduFlow`
  String get projectNameHint {
    return Intl.message(
      'E.g: EduFlow',
      name: 'projectNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Short description`
  String get shortDescription {
    return Intl.message(
      'Short description',
      name: 'shortDescription',
      desc: '',
      args: [],
    );
  }

  /// `E.g: Learning management system`
  String get shortDescriptionHint {
    return Intl.message(
      'E.g: Learning management system',
      name: 'shortDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Details`
  String get details {
    return Intl.message('Details', name: 'details', desc: '', args: []);
  }

  /// `Category`
  String get categoryLabel {
    return Intl.message('Category', name: 'categoryLabel', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Skill name`
  String get skillName {
    return Intl.message('Skill name', name: 'skillName', desc: '', args: []);
  }

  /// `E.g: UI Design, Figma, React...`
  String get skillNameHint {
    return Intl.message(
      'E.g: UI Design, Figma, React...',
      name: 'skillNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Proficiency level`
  String get proficiencyLevel {
    return Intl.message(
      'Proficiency level',
      name: 'proficiencyLevel',
      desc: '',
      args: [],
    );
  }

  /// `Position`
  String get position {
    return Intl.message('Position', name: 'position', desc: '', args: []);
  }

  /// `E.g: UI/UX Designer`
  String get positionHint {
    return Intl.message(
      'E.g: UI/UX Designer',
      name: 'positionHint',
      desc: '',
      args: [],
    );
  }

  /// `Company`
  String get company {
    return Intl.message('Company', name: 'company', desc: '', args: []);
  }

  /// `E.g: Google, Vela Studio...`
  String get companyHint {
    return Intl.message(
      'E.g: Google, Vela Studio...',
      name: 'companyHint',
      desc: '',
      args: [],
    );
  }

  /// `Job description`
  String get jobDescription {
    return Intl.message(
      'Job description',
      name: 'jobDescription',
      desc: '',
      args: [],
    );
  }

  /// `Edit introduction`
  String get editIntroduction {
    return Intl.message(
      'Edit introduction',
      name: 'editIntroduction',
      desc: '',
      args: [],
    );
  }

  /// `Full name`
  String get fullName {
    return Intl.message('Full name', name: 'fullName', desc: '', args: []);
  }

  /// `Job title`
  String get jobTitle {
    return Intl.message('Job title', name: 'jobTitle', desc: '', args: []);
  }

  /// `E.g: UI/UX Designer`
  String get jobTitleHint {
    return Intl.message(
      'E.g: UI/UX Designer',
      name: 'jobTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Location`
  String get locationLabel {
    return Intl.message('Location', name: 'locationLabel', desc: '', args: []);
  }

  /// `E.g: Hanoi, Vietnam`
  String get locationHint {
    return Intl.message(
      'E.g: Hanoi, Vietnam',
      name: 'locationHint',
      desc: '',
      args: [],
    );
  }

  /// `Website`
  String get websiteLabel {
    return Intl.message('Website', name: 'websiteLabel', desc: '', args: []);
  }

  /// `E.g: yourname.design`
  String get websiteHint {
    return Intl.message(
      'E.g: yourname.design',
      name: 'websiteHint',
      desc: '',
      args: [],
    );
  }

  /// `About yourself`
  String get aboutYourself {
    return Intl.message(
      'About yourself',
      name: 'aboutYourself',
      desc: '',
      args: [],
    );
  }

  /// `Write a few lines about you...`
  String get aboutYourselfHint {
    return Intl.message(
      'Write a few lines about you...',
      name: 'aboutYourselfHint',
      desc: '',
      args: [],
    );
  }

  /// `Drag to reorder sections`
  String get dragToReorder {
    return Intl.message(
      'Drag to reorder sections',
      name: 'dragToReorder',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get privacySettings {
    return Intl.message('Privacy', name: 'privacySettings', desc: '', args: []);
  }

  /// `Everyone can view`
  String get everyoneCanView {
    return Intl.message(
      'Everyone can view',
      name: 'everyoneCanView',
      desc: '',
      args: [],
    );
  }

  /// `Only you can view`
  String get onlyYouCanView {
    return Intl.message(
      'Only you can view',
      name: 'onlyYouCanView',
      desc: '',
      args: [],
    );
  }

  /// `Only people with link can view`
  String get onlyWithLink {
    return Intl.message(
      'Only people with link can view',
      name: 'onlyWithLink',
      desc: '',
      args: [],
    );
  }

  /// `Link copied for sharing`
  String get linkCopiedToShare {
    return Intl.message(
      'Link copied for sharing',
      name: 'linkCopiedToShare',
      desc: '',
      args: [],
    );
  }

  /// `Link copied`
  String get linkCopied {
    return Intl.message('Link copied', name: 'linkCopied', desc: '', args: []);
  }

  /// `Creating PDF...`
  String get creatingPdf {
    return Intl.message(
      'Creating PDF...',
      name: 'creatingPdf',
      desc: '',
      args: [],
    );
  }

  /// `View portfolio as others see it`
  String get viewAsOthers {
    return Intl.message(
      'View portfolio as others see it',
      name: 'viewAsOthers',
      desc: '',
      args: [],
    );
  }

  /// `Share portfolio on social media`
  String get shareOnSocial {
    return Intl.message(
      'Share portfolio on social media',
      name: 'shareOnSocial',
      desc: '',
      args: [],
    );
  }

  /// `Copy portfolio link`
  String get copyPortfolioLink {
    return Intl.message(
      'Copy portfolio link',
      name: 'copyPortfolioLink',
      desc: '',
      args: [],
    );
  }

  /// `Download portfolio as PDF`
  String get downloadPortfolioPdf {
    return Intl.message(
      'Download portfolio as PDF',
      name: 'downloadPortfolioPdf',
      desc: '',
      args: [],
    );
  }

  /// `Add item`
  String get addItem {
    return Intl.message('Add item', name: 'addItem', desc: '', args: []);
  }

  /// `Cannot load course`
  String get courseLoadError {
    return Intl.message(
      'Cannot load course',
      name: 'courseLoadError',
      desc: '',
      args: [],
    );
  }

  /// `You need to complete the previous lesson to unlock this one`
  String get lessonUnlockError {
    return Intl.message(
      'You need to complete the previous lesson to unlock this one',
      name: 'lessonUnlockError',
      desc: '',
      args: [],
    );
  }

  /// `Certificate issue error: {error}`
  String certificateIssueError(Object error) {
    return Intl.message(
      'Certificate issue error: $error',
      name: 'certificateIssueError',
      desc: '',
      args: [error],
    );
  }

  /// `Course removed from saved`
  String get courseUnsaved {
    return Intl.message(
      'Course removed from saved',
      name: 'courseUnsaved',
      desc: '',
      args: [],
    );
  }

  /// `Course saved`
  String get courseSaved {
    return Intl.message(
      'Course saved',
      name: 'courseSaved',
      desc: '',
      args: [],
    );
  }

  /// `Enrollment feature is under development`
  String get enrollmentDeveloping {
    return Intl.message(
      'Enrollment feature is under development',
      name: 'enrollmentDeveloping',
      desc: '',
      args: [],
    );
  }

  /// `Enroll Now`
  String get enrollNow {
    return Intl.message('Enroll Now', name: 'enrollNow', desc: '', args: []);
  }

  /// `View Certificate`
  String get viewCertificateButton {
    return Intl.message(
      'View Certificate',
      name: 'viewCertificateButton',
      desc: '',
      args: [],
    );
  }

  /// `Progress`
  String get progress {
    return Intl.message('Progress', name: 'progress', desc: '', args: []);
  }

  /// `You have completed {completed} / {total} lessons`
  String lessonsCompleted(Object completed, Object total) {
    return Intl.message(
      'You have completed $completed / $total lessons',
      name: 'lessonsCompleted',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Free`
  String get freeCourse {
    return Intl.message('Free', name: 'freeCourse', desc: '', args: []);
  }

  /// `{count} lessons`
  String lessonCount(Object count) {
    return Intl.message(
      '$count lessons',
      name: 'lessonCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} minutes`
  String minuteCount(Object count) {
    return Intl.message(
      '$count minutes',
      name: 'minuteCount',
      desc: '',
      args: [count],
    );
  }

  /// `Download course materials`
  String get downloadCourseMaterial {
    return Intl.message(
      'Download course materials',
      name: 'downloadCourseMaterial',
      desc: '',
      args: [],
    );
  }

  /// `Open all`
  String get openAll {
    return Intl.message('Open all', name: 'openAll', desc: '', args: []);
  }

  /// `View instructor page`
  String get viewInstructorPage {
    return Intl.message(
      'View instructor page',
      name: 'viewInstructorPage',
      desc: '',
      args: [],
    );
  }

  /// `{courses} courses • {students} students`
  String coursesAndStudents(Object courses, Object students) {
    return Intl.message(
      '$courses courses • $students students',
      name: 'coursesAndStudents',
      desc: '',
      args: [courses, students],
    );
  }

  /// `Message instructor`
  String get messageInstructor {
    return Intl.message(
      'Message instructor',
      name: 'messageInstructor',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get lessonCompleted {
    return Intl.message(
      'Completed',
      name: 'lessonCompleted',
      desc: '',
      args: [],
    );
  }

  /// `In Progress`
  String get lessonInProgress {
    return Intl.message(
      'In Progress',
      name: 'lessonInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Locked`
  String get lessonLocked {
    return Intl.message('Locked', name: 'lessonLocked', desc: '', args: []);
  }

  /// `Not Started`
  String get lessonNotStarted {
    return Intl.message(
      'Not Started',
      name: 'lessonNotStarted',
      desc: '',
      args: [],
    );
  }

  /// `Watched`
  String get lessonWatched {
    return Intl.message('Watched', name: 'lessonWatched', desc: '', args: []);
  }

  /// `Lesson Progress`
  String get lessonProgress {
    return Intl.message(
      'Lesson Progress',
      name: 'lessonProgress',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get settingsAppearance {
    return Intl.message(
      'Appearance',
      name: 'settingsAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get settingsNotifications {
    return Intl.message(
      'Notifications',
      name: 'settingsNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Learning`
  String get settingsLearning {
    return Intl.message(
      'Learning',
      name: 'settingsLearning',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get settingsOther {
    return Intl.message('Other', name: 'settingsOther', desc: '', args: []);
  }

  /// `Language`
  String get settingsLanguage {
    return Intl.message(
      'Language',
      name: 'settingsLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Vietnamese`
  String get settingsLanguageVietnamese {
    return Intl.message(
      'Vietnamese',
      name: 'settingsLanguageVietnamese',
      desc: '',
      args: [],
    );
  }

  /// `Push notifications`
  String get settingsPushNotifications {
    return Intl.message(
      'Push notifications',
      name: 'settingsPushNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Email notifications`
  String get settingsEmailNotifications {
    return Intl.message(
      'Email notifications',
      name: 'settingsEmailNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Schedule reminders`
  String get settingsScheduleReminders {
    return Intl.message(
      'Schedule reminders',
      name: 'settingsScheduleReminders',
      desc: '',
      args: [],
    );
  }

  /// `Autoplay video`
  String get settingsAutoplayVideo {
    return Intl.message(
      'Autoplay video',
      name: 'settingsAutoplayVideo',
      desc: '',
      args: [],
    );
  }

  /// `Default playback speed`
  String get settingsPlaybackSpeed {
    return Intl.message(
      'Default playback speed',
      name: 'settingsPlaybackSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Download over Wi-Fi only`
  String get settingsWifiDownload {
    return Intl.message(
      'Download over Wi-Fi only',
      name: 'settingsWifiDownload',
      desc: '',
      args: [],
    );
  }

  /// `Clear cache`
  String get settingsClearCache {
    return Intl.message(
      'Clear cache',
      name: 'settingsClearCache',
      desc: '',
      args: [],
    );
  }

  /// `Cache cleared`
  String get settingsCacheCleared {
    return Intl.message(
      'Cache cleared',
      name: 'settingsCacheCleared',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get settingsVersion {
    return Intl.message('Version', name: 'settingsVersion', desc: '', args: []);
  }

  /// `Dark theme`
  String get settingsDarkTheme {
    return Intl.message(
      'Dark theme',
      name: 'settingsDarkTheme',
      desc: '',
      args: [],
    );
  }

  /// `Help center`
  String get helpCenterTitle {
    return Intl.message(
      'Help center',
      name: 'helpCenterTitle',
      desc: '',
      args: [],
    );
  }

  /// `How can we help you?`
  String get helpCenterQuestion {
    return Intl.message(
      'How can we help you?',
      name: 'helpCenterQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Contact support`
  String get helpContactSupport {
    return Intl.message(
      'Contact support',
      name: 'helpContactSupport',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get helpEmail {
    return Intl.message('Email', name: 'helpEmail', desc: '', args: []);
  }

  /// `Hotline`
  String get helpHotline {
    return Intl.message('Hotline', name: 'helpHotline', desc: '', args: []);
  }

  /// `Live chat`
  String get helpLiveChat {
    return Intl.message('Live chat', name: 'helpLiveChat', desc: '', args: []);
  }

  /// `Response within minutes`
  String get helpLiveChatResponse {
    return Intl.message(
      'Response within minutes',
      name: 'helpLiveChatResponse',
      desc: '',
      args: [],
    );
  }

  /// `Frequently asked questions`
  String get helpFaq {
    return Intl.message(
      'Frequently asked questions',
      name: 'helpFaq',
      desc: '',
      args: [],
    );
  }

  /// `How to change password?`
  String get helpFaqPasswordChange {
    return Intl.message(
      'How to change password?',
      name: 'helpFaqPasswordChange',
      desc: '',
      args: [],
    );
  }

  /// `Go to Account > Password & Security > Change Password to update your password.`
  String get helpFaqPasswordChangeAnswer {
    return Intl.message(
      'Go to Account > Password & Security > Change Password to update your password.',
      name: 'helpFaqPasswordChangeAnswer',
      desc: '',
      args: [],
    );
  }

  /// `I forgot my password, what should I do?`
  String get helpFaqForgotPassword {
    return Intl.message(
      'I forgot my password, what should I do?',
      name: 'helpFaqForgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `On the login screen, tap 'Forgot password' and follow the instructions to reset your password via email.`
  String get helpFaqForgotPasswordAnswer {
    return Intl.message(
      'On the login screen, tap \'Forgot password\' and follow the instructions to reset your password via email.',
      name: 'helpFaqForgotPasswordAnswer',
      desc: '',
      args: [],
    );
  }

  /// `How to view earned certificates?`
  String get helpFaqViewCertificate {
    return Intl.message(
      'How to view earned certificates?',
      name: 'helpFaqViewCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Go to the Achievements tab to view all certificates you have earned.`
  String get helpFaqViewCertificateAnswer {
    return Intl.message(
      'Go to the Achievements tab to view all certificates you have earned.',
      name: 'helpFaqViewCertificateAnswer',
      desc: '',
      args: [],
    );
  }

  /// `I want a refund for a course?`
  String get helpFaqRefund {
    return Intl.message(
      'I want a refund for a course?',
      name: 'helpFaqRefund',
      desc: '',
      args: [],
    );
  }

  /// `Contact us via email or hotline within 7 days of purchase for refund support.`
  String get helpFaqRefundAnswer {
    return Intl.message(
      'Contact us via email or hotline within 7 days of purchase for refund support.',
      name: 'helpFaqRefundAnswer',
      desc: '',
      args: [],
    );
  }

  /// `Cannot load data`
  String get scheduleErrorLoadData {
    return Intl.message(
      'Cannot load data',
      name: 'scheduleErrorLoadData',
      desc: '',
      args: [],
    );
  }

  /// `Open: {title}`
  String scheduleOpenItem(Object title) {
    return Intl.message(
      'Open: $title',
      name: 'scheduleOpenItem',
      desc: '',
      args: [title],
    );
  }

  /// `Course not found`
  String get scheduleCourseNotFound {
    return Intl.message(
      'Course not found',
      name: 'scheduleCourseNotFound',
      desc: '',
      args: [],
    );
  }

  /// `You are not enrolled in this course`
  String get scheduleNotEnrolled {
    return Intl.message(
      'You are not enrolled in this course',
      name: 'scheduleNotEnrolled',
      desc: '',
      args: [],
    );
  }

  /// `Exit quiz?`
  String get quizExitTitle {
    return Intl.message(
      'Exit quiz?',
      name: 'quizExitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your progress will not be saved.`
  String get quizExitContent {
    return Intl.message(
      'Your progress will not be saved.',
      name: 'quizExitContent',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get quizContinue {
    return Intl.message('Continue', name: 'quizContinue', desc: '', args: []);
  }

  /// `Exit`
  String get quizExit {
    return Intl.message('Exit', name: 'quizExit', desc: '', args: []);
  }

  /// `Previous`
  String get quizPrevious {
    return Intl.message('Previous', name: 'quizPrevious', desc: '', args: []);
  }

  /// `Next`
  String get quizNext {
    return Intl.message('Next', name: 'quizNext', desc: '', args: []);
  }

  /// `Submit`
  String get quizSubmit {
    return Intl.message('Submit', name: 'quizSubmit', desc: '', args: []);
  }

  /// `Back to lesson`
  String get quizBackToLesson {
    return Intl.message(
      'Back to lesson',
      name: 'quizBackToLesson',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get quizRetry {
    return Intl.message('Retry', name: 'quizRetry', desc: '', args: []);
  }

  /// `{duration} minutes`
  String exerciseMinutes(Object duration) {
    return Intl.message(
      '$duration minutes',
      name: 'exerciseMinutes',
      desc: '',
      args: [duration],
    );
  }

  /// `{points} points`
  String exercisePoints(Object points) {
    return Intl.message(
      '$points points',
      name: 'exercisePoints',
      desc: '',
      args: [points],
    );
  }

  /// `{rate}% completed`
  String exerciseCompletion(Object rate) {
    return Intl.message(
      '$rate% completed',
      name: 'exerciseCompletion',
      desc: '',
      args: [rate],
    );
  }

  /// `Do on web`
  String get exerciseDoOnWeb {
    return Intl.message(
      'Do on web',
      name: 'exerciseDoOnWeb',
      desc: '',
      args: [],
    );
  }

  /// `View score`
  String get exerciseViewScore {
    return Intl.message(
      'View score',
      name: 'exerciseViewScore',
      desc: '',
      args: [],
    );
  }

  /// `Do exercise`
  String get exerciseDoExercise {
    return Intl.message(
      'Do exercise',
      name: 'exerciseDoExercise',
      desc: '',
      args: [],
    );
  }

  /// `Unlimited`
  String get exerciseUnlimited {
    return Intl.message(
      'Unlimited',
      name: 'exerciseUnlimited',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get exerciseSubmit {
    return Intl.message('Submit', name: 'exerciseSubmit', desc: '', args: []);
  }

  /// `Error: {message}`
  String errorGeneric(Object message) {
    return Intl.message(
      'Error: $message',
      name: 'errorGeneric',
      desc: '',
      args: [message],
    );
  }

  /// `Cannot load video`
  String get videoLoadError {
    return Intl.message(
      'Cannot load video',
      name: 'videoLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Removed from saved list`
  String get removeFromSaved {
    return Intl.message(
      'Removed from saved list',
      name: 'removeFromSaved',
      desc: '',
      args: [],
    );
  }

  /// `Open menu`
  String get openMenu {
    return Intl.message('Open menu', name: 'openMenu', desc: '', args: []);
  }

  /// `Account`
  String get accountLabel {
    return Intl.message('Account', name: 'accountLabel', desc: '', args: []);
  }

  /// `Notifications`
  String get notificationLabel {
    return Intl.message(
      'Notifications',
      name: 'notificationLabel',
      desc: '',
      args: [],
    );
  }

  /// `Your session has expired`
  String get notificationSessionExpired {
    return Intl.message(
      'Your session has expired',
      name: 'notificationSessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `This notification no longer exists`
  String get notificationNotFound {
    return Intl.message(
      'This notification no longer exists',
      name: 'notificationNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Could not mark as read`
  String get notificationMarkReadFailed {
    return Intl.message(
      'Could not mark as read',
      name: 'notificationMarkReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not mark all as read`
  String get notificationMarkAllReadFailed {
    return Intl.message(
      'Could not mark all as read',
      name: 'notificationMarkAllReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete notification`
  String get notificationDeleteFailed {
    return Intl.message(
      'Could not delete notification',
      name: 'notificationDeleteFailed',
      desc: '',
      args: [],
    );
  }

  /// `Feature is under development`
  String get featureDeveloping {
    return Intl.message(
      'Feature is under development',
      name: 'featureDeveloping',
      desc: '',
      args: [],
    );
  }

  /// `Go back`
  String get goBack {
    return Intl.message('Go back', name: 'goBack', desc: '', args: []);
  }

  /// `Contact support`
  String get contactSupport {
    return Intl.message(
      'Contact support',
      name: 'contactSupport',
      desc: '',
      args: [],
    );
  }

  /// `Take photo`
  String get takePhoto {
    return Intl.message('Take photo', name: 'takePhoto', desc: '', args: []);
  }

  /// `Choose from gallery`
  String get chooseFromGallery {
    return Intl.message(
      'Choose from gallery',
      name: 'chooseFromGallery',
      desc: '',
      args: [],
    );
  }

  /// `Updated successfully`
  String get updateSuccess {
    return Intl.message(
      'Updated successfully',
      name: 'updateSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Added role {role}`
  String addRoleSuccess(Object role) {
    return Intl.message(
      'Added role $role',
      name: 'addRoleSuccess',
      desc: '',
      args: [role],
    );
  }

  /// `Error: Cannot add role`
  String get addRoleError {
    return Intl.message(
      'Error: Cannot add role',
      name: 'addRoleError',
      desc: '',
      args: [],
    );
  }

  /// `You don't have a role, please register`
  String get noRoleError {
    return Intl.message(
      'You don\'t have a role, please register',
      name: 'noRoleError',
      desc: '',
      args: [],
    );
  }

  /// `Cannot login with {provider}`
  String cannotLoginWith(Object provider) {
    return Intl.message(
      'Cannot login with $provider',
      name: 'cannotLoginWith',
      desc: '',
      args: [provider],
    );
  }

  /// `Please go back to select a role`
  String get pleaseSelectRole {
    return Intl.message(
      'Please go back to select a role',
      name: 'pleaseSelectRole',
      desc: '',
      args: [],
    );
  }

  /// `Link child profile`
  String get parentLinkChild {
    return Intl.message(
      'Link child profile',
      name: 'parentLinkChild',
      desc: '',
      args: [],
    );
  }

  /// `Manage children`
  String get parentManageChildren {
    return Intl.message(
      'Manage children',
      name: 'parentManageChildren',
      desc: '',
      args: [],
    );
  }

  /// `Learning`
  String get parentLearning {
    return Intl.message('Learning', name: 'parentLearning', desc: '', args: []);
  }

  /// `Home`
  String get parentHome {
    return Intl.message('Home', name: 'parentHome', desc: '', args: []);
  }

  /// `Add`
  String get addButton {
    return Intl.message('Add', name: 'addButton', desc: '', args: []);
  }

  /// `Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.`
  String get authOrgRoleUnsupported {
    return Intl.message(
      'Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.',
      name: 'authOrgRoleUnsupported',
      desc:
          'Shown when the server grants an organization role the mobile app cannot open',
      args: [],
    );
  }

  /// `Your session has expired. Please sign in again to choose a role.`
  String get authRoleSessionExpired {
    return Intl.message(
      'Your session has expired. Please sign in again to choose a role.',
      name: 'authRoleSessionExpired',
      desc: 'Role registration: pending login session expired',
      args: [],
    );
  }

  /// `Couldn't load the list of roles`
  String get authRoleLoadFailed {
    return Intl.message(
      'Couldn\'t load the list of roles',
      name: 'authRoleLoadFailed',
      desc: 'Role registration: loading roles failed',
      args: [],
    );
  }

  /// `Couldn't select the role, please try again`
  String get authRoleSelectFailed {
    return Intl.message(
      'Couldn\'t select the role, please try again',
      name: 'authRoleSelectFailed',
      desc: 'Role registration: select-role request failed',
      args: [],
    );
  }

  /// `Couldn't complete sign-in, please try again`
  String get authLoginIncomplete {
    return Intl.message(
      'Couldn\'t complete sign-in, please try again',
      name: 'authLoginIncomplete',
      desc: 'Role registration: server response missing token/user',
      args: [],
    );
  }

  /// `Choose your role`
  String get authRoleRegistrationTitle {
    return Intl.message(
      'Choose your role',
      name: 'authRoleRegistrationTitle',
      desc: 'Role registration screen title',
      args: [],
    );
  }

  /// `Your account doesn't have a role yet. Choose one to get started.`
  String get authRoleRegistrationSubtitle {
    return Intl.message(
      'Your account doesn\'t have a role yet. Choose one to get started.',
      name: 'authRoleRegistrationSubtitle',
      desc: 'Role registration screen subtitle',
      args: [],
    );
  }

  /// `No roles are available to register.`
  String get authRoleRegistrationEmpty {
    return Intl.message(
      'No roles are available to register.',
      name: 'authRoleRegistrationEmpty',
      desc: 'Role registration: backend returned no self-service roles',
      args: [],
    );
  }

  /// `Sign in with another account`
  String get authSignInWithAnotherAccount {
    return Intl.message(
      'Sign in with another account',
      name: 'authSignInWithAnotherAccount',
      desc: 'Role registration: go back to login',
      args: [],
    );
  }

  /// `Added role {role}`
  String authRoleAdded(String role) {
    return Intl.message(
      'Added role $role',
      name: 'authRoleAdded',
      desc: '',
      args: [role],
    );
  }

  /// `Continue`
  String get authContinue {
    return Intl.message(
      'Continue',
      name: 'authContinue',
      desc: 'Role registration submit button',
      args: [],
    );
  }

  /// `Apply to become a teacher`
  String get authTeacherApplicantLabel {
    return Intl.message(
      'Apply to become a teacher',
      name: 'authTeacherApplicantLabel',
      desc: 'Label for TEACHER_APPLICANT role',
      args: [],
    );
  }

  /// `Submit a teacher application and wait for admin approval`
  String get authTeacherApplicantDescription {
    return Intl.message(
      'Submit a teacher application and wait for admin approval',
      name: 'authTeacherApplicantDescription',
      desc: 'Description for TEACHER_APPLICANT role',
      args: [],
    );
  }

  /// `Please enter your full name`
  String get authFullNameRequired {
    return Intl.message(
      'Please enter your full name',
      name: 'authFullNameRequired',
      desc: 'Edit profile: full name validation',
      args: [],
    );
  }

  /// `Sample data · UI preview only`
  String get teacherPreviewBanner {
    return Intl.message(
      'Sample data · UI preview only',
      name: 'teacherPreviewBanner',
      desc: 'Banner on teacher screens using preview sample data',
      args: [],
    );
  }

  /// `40STUDY TEACHER`
  String get teacherCategoryLabel {
    return Intl.message(
      '40STUDY TEACHER',
      name: 'teacherCategoryLabel',
      desc: 'Teacher shell header category label',
      args: [],
    );
  }

  /// `Workplace · {label}`
  String teacherWorkplaceWithLabel(String label) {
    return Intl.message(
      'Workplace · $label',
      name: 'teacherWorkplaceWithLabel',
      desc: 'Teacher shell workplace switcher',
      args: [label],
    );
  }

  /// `Edit on web`
  String get teacherEditOnWeb {
    return Intl.message(
      'Edit on web',
      name: 'teacherEditOnWeb',
      desc: 'Button/dialog title for coding contests editable only on web',
      args: [],
    );
  }

  /// `Coding contests need their problems and test cases edited on the 40Study website (Teacher → Contests). The app can only edit multiple-choice contests.`
  String get teacherEditOnWebCodingContest {
    return Intl.message(
      'Coding contests need their problems and test cases edited on the 40Study website (Teacher → Contests). The app can only edit multiple-choice contests.',
      name: 'teacherEditOnWebCodingContest',
      desc: 'Dialog body explaining coding contests are edited on web',
      args: [],
    );
  }

  /// `Got it`
  String get teacherGotIt {
    return Intl.message(
      'Got it',
      name: 'teacherGotIt',
      desc: 'Dismiss dialog button',
      args: [],
    );
  }

  /// `Edit`
  String get teacherEdit {
    return Intl.message(
      'Edit',
      name: 'teacherEdit',
      desc: 'Edit contest button',
      args: [],
    );
  }

  /// `All`
  String get teacherWalletFilterAll {
    return Intl.message(
      'All',
      name: 'teacherWalletFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `Income`
  String get teacherWalletFilterIncome {
    return Intl.message(
      'Income',
      name: 'teacherWalletFilterIncome',
      desc: '',
      args: [],
    );
  }

  /// `Refunds`
  String get teacherWalletRefund {
    return Intl.message(
      'Refunds',
      name: 'teacherWalletRefund',
      desc: 'Wallet history filter: refunds',
      args: [],
    );
  }

  /// `Your session has expired. Please sign in again.`
  String get studentSessionExpired {
    return Intl.message(
      'Your session has expired. Please sign in again.',
      name: 'studentSessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `This quiz has no questions`
  String get studentQuizNoQuestions {
    return Intl.message(
      'This quiz has no questions',
      name: 'studentQuizNoQuestions',
      desc: '',
      args: [],
    );
  }

  /// `You have used all attempts for this quiz`
  String get studentQuizMaxAttempts {
    return Intl.message(
      'You have used all attempts for this quiz',
      name: 'studentQuizMaxAttempts',
      desc: '',
      args: [],
    );
  }

  /// `You are not enrolled or this quiz is locked.`
  String get studentQuizForbidden {
    return Intl.message(
      'You are not enrolled or this quiz is locked.',
      name: 'studentQuizForbidden',
      desc: '',
      args: [],
    );
  }

  /// `Quiz not found.`
  String get studentQuizNotFound {
    return Intl.message(
      'Quiz not found.',
      name: 'studentQuizNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Could not submit: you are not enrolled or this quiz has been locked.`
  String get studentQuizSubmitForbidden {
    return Intl.message(
      'Could not submit: you are not enrolled or this quiz has been locked.',
      name: 'studentQuizSubmitForbidden',
      desc: '',
      args: [],
    );
  }

  /// `This attempt could not be found, so it was not submitted. Please take the quiz again.`
  String get studentQuizSubmitNotFound {
    return Intl.message(
      'This attempt could not be found, so it was not submitted. Please take the quiz again.',
      name: 'studentQuizSubmitNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Could not submit the quiz. Please try again.`
  String get studentQuizSubmitFailed {
    return Intl.message(
      'Could not submit the quiz. Please try again.',
      name: 'studentQuizSubmitFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load the quiz. Please try again.`
  String get studentQuizLoadFailed {
    return Intl.message(
      'Could not load the quiz. Please try again.',
      name: 'studentQuizLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `No network connection. Please try again.`
  String get studentWishlistNetworkError {
    return Intl.message(
      'No network connection. Please try again.',
      name: 'studentWishlistNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `This course is no longer available to save.`
  String get studentWishlistCourseUnavailable {
    return Intl.message(
      'This course is no longer available to save.',
      name: 'studentWishlistCourseUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Could not update your saved courses. Please try again.`
  String get studentWishlistUpdateFailed {
    return Intl.message(
      'Could not update your saved courses. Please try again.',
      name: 'studentWishlistUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Saved`
  String get studentBookmarkTitle {
    return Intl.message(
      'Saved',
      name: 'studentBookmarkTitle',
      desc: '',
      args: [],
    );
  }

  /// `No saved courses yet`
  String get studentBookmarkEmptyTitle {
    return Intl.message(
      'No saved courses yet',
      name: 'studentBookmarkEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Save courses to come back to them later`
  String get studentBookmarkEmptySubtitle {
    return Intl.message(
      'Save courses to come back to them later',
      name: 'studentBookmarkEmptySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Course`
  String get studentBookmarkUntitledCourse {
    return Intl.message(
      'Course',
      name: 'studentBookmarkUntitledCourse',
      desc: '',
      args: [],
    );
  }

  /// `Remove from saved`
  String get studentBookmarkRemoveTooltip {
    return Intl.message(
      'Remove from saved',
      name: 'studentBookmarkRemoveTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Remove course from saved`
  String get studentCourseUnsaveTooltip {
    return Intl.message(
      'Remove course from saved',
      name: 'studentCourseUnsaveTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Save course`
  String get studentCourseSaveTooltip {
    return Intl.message(
      'Save course',
      name: 'studentCourseSaveTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Course materials not available yet`
  String get studentCourseMaterialsUnavailable {
    return Intl.message(
      'Course materials not available yet',
      name: 'studentCourseMaterialsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No longer for sale`
  String get studentCourseNotForSaleHeadline {
    return Intl.message(
      'No longer for sale',
      name: 'studentCourseNotForSaleHeadline',
      desc: '',
      args: [],
    );
  }

  /// `Course unavailable`
  String get studentCourseUnavailableHeadline {
    return Intl.message(
      'Course unavailable',
      name: 'studentCourseUnavailableHeadline',
      desc: '',
      args: [],
    );
  }

  /// `Cannot enroll`
  String get studentCourseNotEligibleHeadline {
    return Intl.message(
      'Cannot enroll',
      name: 'studentCourseNotEligibleHeadline',
      desc: '',
      args: [],
    );
  }

  /// `Paid course: purchase it on the web. In-app payment is not supported yet.`
  String get studentCoursePaidSubtitle {
    return Intl.message(
      'Paid course: purchase it on the web. In-app payment is not supported yet.',
      name: 'studentCoursePaidSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `This course is not accepting new enrollments.`
  String get studentCourseNotForSaleSubtitle {
    return Intl.message(
      'This course is not accepting new enrollments.',
      name: 'studentCourseNotForSaleSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `This course does not exist or has not been published.`
  String get studentCourseUnavailableSubtitle {
    return Intl.message(
      'This course does not exist or has not been published.',
      name: 'studentCourseUnavailableSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Your current account cannot enroll in this course.`
  String get studentCourseNotEligibleSubtitle {
    return Intl.message(
      'Your current account cannot enroll in this course.',
      name: 'studentCourseNotEligibleSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Congratulations!`
  String get studentLessonCongratsTitle {
    return Intl.message(
      'Congratulations!',
      name: 'studentLessonCongratsTitle',
      desc: '',
      args: [],
    );
  }

  /// `You have completed the course!`
  String get studentLessonCourseCompleted {
    return Intl.message(
      'You have completed the course!',
      name: 'studentLessonCourseCompleted',
      desc: '',
      args: [],
    );
  }

  /// `You have completed the course!\n\nTap "View Certificate" to get your certificate.`
  String get studentLessonCourseCompletedWithCertificate {
    return Intl.message(
      'You have completed the course!\n\nTap "View Certificate" to get your certificate.',
      name: 'studentLessonCourseCompletedWithCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get studentLessonCloseButton {
    return Intl.message(
      'Close',
      name: 'studentLessonCloseButton',
      desc: '',
      args: [],
    );
  }

  /// `Video not finished`
  String get studentLessonVideoUnwatchedTitle {
    return Intl.message(
      'Video not finished',
      name: 'studentLessonVideoUnwatchedTitle',
      desc: '',
      args: [],
    );
  }

  /// `You have not watched the video as required by the course.\n\nAre you sure you want to go to the next lesson?`
  String get studentLessonVideoUnwatchedMessage {
    return Intl.message(
      'You have not watched the video as required by the course.\n\nAre you sure you want to go to the next lesson?',
      name: 'studentLessonVideoUnwatchedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Keep watching`
  String get studentLessonKeepWatching {
    return Intl.message(
      'Keep watching',
      name: 'studentLessonKeepWatching',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get studentLessonSkip {
    return Intl.message('Skip', name: 'studentLessonSkip', desc: '', args: []);
  }

  /// `Exercises not finished`
  String get studentLessonQuizIncompleteTitle {
    return Intl.message(
      'Exercises not finished',
      name: 'studentLessonQuizIncompleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Unfinished exercises: {count}.\n\nAre you sure you want to go to the next lesson?`
  String studentLessonQuizIncompleteMessage(int count) {
    return Intl.message(
      'Unfinished exercises: $count.\n\nAre you sure you want to go to the next lesson?',
      name: 'studentLessonQuizIncompleteMessage',
      desc: '',
      args: [count],
    );
  }

  /// `Do exercises`
  String get studentLessonDoExercises {
    return Intl.message(
      'Do exercises',
      name: 'studentLessonDoExercises',
      desc: '',
      args: [],
    );
  }

  /// `Lesson not completed. Watch the full video and complete the quizzes required by the course.`
  String get studentLessonNotCompleted {
    return Intl.message(
      'Lesson not completed. Watch the full video and complete the quizzes required by the course.',
      name: 'studentLessonNotCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get studentLessonTabContent {
    return Intl.message(
      'Content',
      name: 'studentLessonTabContent',
      desc: '',
      args: [],
    );
  }

  /// `Documents`
  String get studentLessonTabDocuments {
    return Intl.message(
      'Documents',
      name: 'studentLessonTabDocuments',
      desc: '',
      args: [],
    );
  }

  /// `Exercises`
  String get studentLessonTabExercises {
    return Intl.message(
      'Exercises',
      name: 'studentLessonTabExercises',
      desc: '',
      args: [],
    );
  }

  /// `Notes`
  String get studentLessonTabNotes {
    return Intl.message(
      'Notes',
      name: 'studentLessonTabNotes',
      desc: '',
      args: [],
    );
  }

  /// `No documents for this lesson yet`
  String get studentLessonDocumentsEmptyTitle {
    return Intl.message(
      'No documents for this lesson yet',
      name: 'studentLessonDocumentsEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Lesson attachments are not available in the app yet.`
  String get studentLessonDocumentsEmptySubtitle {
    return Intl.message(
      'Lesson attachments are not available in the app yet.',
      name: 'studentLessonDocumentsEmptySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Sample data (demo): no real files, downloads are not supported.`
  String get studentLessonDocumentsPreviewBanner {
    return Intl.message(
      'Sample data (demo): no real files, downloads are not supported.',
      name: 'studentLessonDocumentsPreviewBanner',
      desc: '',
      args: [],
    );
  }

  /// `Download not available yet`
  String get studentLessonDocumentDownloadUnavailable {
    return Intl.message(
      'Download not available yet',
      name: 'studentLessonDocumentDownloadUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `This lesson has no required exercises`
  String get studentExerciseNoRequired {
    return Intl.message(
      'This lesson has no required exercises',
      name: 'studentExerciseNoRequired',
      desc: '',
      args: [],
    );
  }

  /// `{completed}/{total} passed`
  String studentExercisePassedCount(int completed, int total) {
    return Intl.message(
      '$completed/$total passed',
      name: 'studentExercisePassedCount',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Not synced`
  String get studentQuizStatusNotSynced {
    return Intl.message(
      'Not synced',
      name: 'studentQuizStatusNotSynced',
      desc: '',
      args: [],
    );
  }

  /// `Passed`
  String get studentQuizStatusPassed {
    return Intl.message(
      'Passed',
      name: 'studentQuizStatusPassed',
      desc: '',
      args: [],
    );
  }

  /// `Practice`
  String get studentQuizStatusPractice {
    return Intl.message(
      'Practice',
      name: 'studentQuizStatusPractice',
      desc: '',
      args: [],
    );
  }

  /// `Not passed`
  String get studentQuizStatusFailed {
    return Intl.message(
      'Not passed',
      name: 'studentQuizStatusFailed',
      desc: '',
      args: [],
    );
  }

  /// `Easy`
  String get studentQuizDifficultyEasy {
    return Intl.message(
      'Easy',
      name: 'studentQuizDifficultyEasy',
      desc: '',
      args: [],
    );
  }

  /// `Medium`
  String get studentQuizDifficultyMedium {
    return Intl.message(
      'Medium',
      name: 'studentQuizDifficultyMedium',
      desc: '',
      args: [],
    );
  }

  /// `Advanced`
  String get studentQuizDifficultyAdvanced {
    return Intl.message(
      'Advanced',
      name: 'studentQuizDifficultyAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 question} other{{count} questions}}`
  String studentQuizQuestionCount(int count) {
    return Intl.plural(
      count,
      one: '1 question',
      other: '$count questions',
      name: 'studentQuizQuestionCount',
      desc: '',
      args: [count],
    );
  }

  /// `Could not load results from the server. Scores shown (if any) are saved on this device and do not count toward completion.`
  String get studentQuizSyncWarning {
    return Intl.message(
      'Could not load results from the server. Scores shown (if any) are saved on this device and do not count toward completion.',
      name: 'studentQuizSyncWarning',
      desc: '',
      args: [],
    );
  }

  /// `Official`
  String get studentQuizModeOfficial {
    return Intl.message(
      'Official',
      name: 'studentQuizModeOfficial',
      desc: '',
      args: [],
    );
  }

  /// `Practice`
  String get studentQuizModePractice {
    return Intl.message(
      'Practice',
      name: 'studentQuizModePractice',
      desc: '',
      args: [],
    );
  }

  /// `Contest`
  String get studentQuizModeContest {
    return Intl.message(
      'Contest',
      name: 'studentQuizModeContest',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get studentQuizModeOther {
    return Intl.message(
      'Other',
      name: 'studentQuizModeOther',
      desc: '',
      args: [],
    );
  }

  /// `Could not load exercises`
  String get studentExerciseLoadFailedTitle {
    return Intl.message(
      'Could not load exercises',
      name: 'studentExerciseLoadFailedTitle',
      desc: '',
      args: [],
    );
  }

  /// `No exercises yet`
  String get studentExerciseEmptyTitle {
    return Intl.message(
      'No exercises yet',
      name: 'studentExerciseEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Check your connection and reopen the lesson`
  String get studentExerciseLoadFailedSubtitle {
    return Intl.message(
      'Check your connection and reopen the lesson',
      name: 'studentExerciseLoadFailedSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `This lesson has no exercises or multiple-choice questions yet`
  String get studentExerciseEmptySubtitle {
    return Intl.message(
      'This lesson has no exercises or multiple-choice questions yet',
      name: 'studentExerciseEmptySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Score: {percent}%`
  String studentQuizScore(int percent) {
    return Intl.message(
      'Score: $percent%',
      name: 'studentQuizScore',
      desc: '',
      args: [percent],
    );
  }

  /// `Score: {percent}% • not synced`
  String studentQuizScoreUnsynced(int percent) {
    return Intl.message(
      'Score: $percent% • not synced',
      name: 'studentQuizScoreUnsynced',
      desc: '',
      args: [percent],
    );
  }

  /// `Could not identify the course. Open the certificate from the course page.`
  String get studentCertificateCourseUnknown {
    return Intl.message(
      'Could not identify the course. Open the certificate from the course page.',
      name: 'studentCertificateCourseUnknown',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get studentDefaultUserName {
    return Intl.message(
      'You',
      name: 'studentDefaultUserName',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get studentNavHome {
    return Intl.message('Home', name: 'studentNavHome', desc: '', args: []);
  }

  /// `Learning`
  String get studentNavLearning {
    return Intl.message(
      'Learning',
      name: 'studentNavLearning',
      desc: '',
      args: [],
    );
  }

  /// `Schedule`
  String get studentNavSchedule {
    return Intl.message(
      'Schedule',
      name: 'studentNavSchedule',
      desc: '',
      args: [],
    );
  }

  /// `Achievements`
  String get studentNavAchievements {
    return Intl.message(
      'Achievements',
      name: 'studentNavAchievements',
      desc: '',
      args: [],
    );
  }

  /// `Account`
  String get studentNavAccount {
    return Intl.message(
      'Account',
      name: 'studentNavAccount',
      desc: '',
      args: [],
    );
  }

  /// `Could not process the request. Please try again.`
  String get studentFamilyRespondFailed {
    return Intl.message(
      'Could not process the request. Please try again.',
      name: 'studentFamilyRespondFailed',
      desc: '',
      args: [],
    );
  }

  /// `Parent link confirmed.`
  String get studentFamilyAccepted {
    return Intl.message(
      'Parent link confirmed.',
      name: 'studentFamilyAccepted',
      desc: '',
      args: [],
    );
  }

  /// `Link request declined.`
  String get studentFamilyRejected {
    return Intl.message(
      'Link request declined.',
      name: 'studentFamilyRejected',
      desc: '',
      args: [],
    );
  }

  /// `Could not remove the link. Please try again.`
  String get studentFamilyUnlinkFailed {
    return Intl.message(
      'Could not remove the link. Please try again.',
      name: 'studentFamilyUnlinkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Parent link removed.`
  String get studentFamilyUnlinked {
    return Intl.message(
      'Parent link removed.',
      name: 'studentFamilyUnlinked',
      desc: '',
      args: [],
    );
  }

  /// `Could not load family link data.`
  String get studentFamilyLoadFailed {
    return Intl.message(
      'Could not load family link data.',
      name: 'studentFamilyLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load link requests.`
  String get studentFamilyRequestsLoadFailed {
    return Intl.message(
      'Could not load link requests.',
      name: 'studentFamilyRequestsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load linked parents.`
  String get studentFamilyParentsLoadFailed {
    return Intl.message(
      'Could not load linked parents.',
      name: 'studentFamilyParentsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Remove link`
  String get studentFamilyUnlinkTooltip {
    return Intl.message(
      'Remove link',
      name: 'studentFamilyUnlinkTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Parent`
  String get studentFamilyRelationshipParent {
    return Intl.message(
      'Parent',
      name: 'studentFamilyRelationshipParent',
      desc: '',
      args: [],
    );
  }

  /// `Guardian`
  String get studentFamilyRelationshipGuardian {
    return Intl.message(
      'Guardian',
      name: 'studentFamilyRelationshipGuardian',
      desc: '',
      args: [],
    );
  }

  /// `Grandparent`
  String get studentFamilyRelationshipGrandparent {
    return Intl.message(
      'Grandparent',
      name: 'studentFamilyRelationshipGrandparent',
      desc: '',
      args: [],
    );
  }

  /// `Relative`
  String get studentFamilyRelationshipOther {
    return Intl.message(
      'Relative',
      name: 'studentFamilyRelationshipOther',
      desc: '',
      args: [],
    );
  }

  /// `Your session has expired, please sign in again.`
  String get studentFamilySessionExpired {
    return Intl.message(
      'Your session has expired, please sign in again.',
      name: 'studentFamilySessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `You don't have permission to do this.`
  String get studentFamilyForbidden {
    return Intl.message(
      'You don\'t have permission to do this.',
      name: 'studentFamilyForbidden',
      desc: '',
      args: [],
    );
  }

  /// `You're doing that too fast. Please try again in a few minutes.`
  String get studentFamilyRateLimited {
    return Intl.message(
      'You\'re doing that too fast. Please try again in a few minutes.',
      name: 'studentFamilyRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `No student account found with this email. Check the email or ask your child to sign up first.`
  String get studentFamilyErrorStudentNotFound {
    return Intl.message(
      'No student account found with this email. Check the email or ask your child to sign up first.',
      name: 'studentFamilyErrorStudentNotFound',
      desc: '',
      args: [],
    );
  }

  /// `You've already sent a request to this email, please wait for your child to confirm.`
  String get studentFamilyErrorPendingExists {
    return Intl.message(
      'You\'ve already sent a request to this email, please wait for your child to confirm.',
      name: 'studentFamilyErrorPendingExists',
      desc: '',
      args: [],
    );
  }

  /// `You're already linked with this student.`
  String get studentFamilyErrorAlreadyActive {
    return Intl.message(
      'You\'re already linked with this student.',
      name: 'studentFamilyErrorAlreadyActive',
      desc: '',
      args: [],
    );
  }

  /// `Your child recently declined or removed the link. Please try again later.`
  String get studentFamilyErrorCooldown {
    return Intl.message(
      'Your child recently declined or removed the link. Please try again later.',
      name: 'studentFamilyErrorCooldown',
      desc: '',
      args: [],
    );
  }

  /// `You've reached the maximum number of link requests in 24 hours. Please try again later.`
  String get studentFamilyErrorDailyLimit {
    return Intl.message(
      'You\'ve reached the maximum number of link requests in 24 hours. Please try again later.',
      name: 'studentFamilyErrorDailyLimit',
      desc: '',
      args: [],
    );
  }

  /// `You can't send a link request to yourself.`
  String get studentFamilyErrorLinkSelf {
    return Intl.message(
      'You can\'t send a link request to yourself.',
      name: 'studentFamilyErrorLinkSelf',
      desc: '',
      args: [],
    );
  }

  /// `Only parent accounts can send link requests.`
  String get studentFamilyErrorParentRoleRequired {
    return Intl.message(
      'Only parent accounts can send link requests.',
      name: 'studentFamilyErrorParentRoleRequired',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid student email and choose a relationship.`
  String get studentFamilyErrorValidationFailed {
    return Intl.message(
      'Please enter a valid student email and choose a relationship.',
      name: 'studentFamilyErrorValidationFailed',
      desc: '',
      args: [],
    );
  }

  /// `This account is already your parent, so it cannot be linked the other way.`
  String get studentFamilyErrorCircular {
    return Intl.message(
      'This account is already your parent, so it cannot be linked the other way.',
      name: 'studentFamilyErrorCircular',
      desc: '',
      args: [],
    );
  }

  /// `The requesting account is no longer a parent account, so it cannot be confirmed.`
  String get studentFamilyErrorParentRoleRevoked {
    return Intl.message(
      'The requesting account is no longer a parent account, so it cannot be confirmed.',
      name: 'studentFamilyErrorParentRoleRevoked',
      desc: '',
      args: [],
    );
  }

  /// `Link request not found.`
  String get studentFamilyErrorRequestNotFound {
    return Intl.message(
      'Link request not found.',
      name: 'studentFamilyErrorRequestNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This request has already been handled.`
  String get studentFamilyErrorRequestNotPending {
    return Intl.message(
      'This request has already been handled.',
      name: 'studentFamilyErrorRequestNotPending',
      desc: '',
      args: [],
    );
  }

  /// `No active link found.`
  String get studentFamilyErrorLinkNotFound {
    return Intl.message(
      'No active link found.',
      name: 'studentFamilyErrorLinkNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load sent requests.`
  String get parentLinkLoadSentFailed {
    return Intl.message(
      'Couldn\'t load sent requests.',
      name: 'parentLinkLoadSentFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't send the request, please try again.`
  String get parentLinkSendFailed {
    return Intl.message(
      'Couldn\'t send the request, please try again.',
      name: 'parentLinkSendFailed',
      desc: '',
      args: [],
    );
  }

  /// `You've sent too many link requests. Please try again later.`
  String get parentLinkSendRateLimited {
    return Intl.message(
      'You\'ve sent too many link requests. Please try again later.',
      name: 'parentLinkSendRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Link request sent. Your child needs to sign in and confirm.`
  String get parentLinkRequestSent {
    return Intl.message(
      'Link request sent. Your child needs to sign in and confirm.',
      name: 'parentLinkRequestSent',
      desc: '',
      args: [],
    );
  }

  /// `Link request cancelled.`
  String get parentLinkRequestCancelled {
    return Intl.message(
      'Link request cancelled.',
      name: 'parentLinkRequestCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't cancel the request, please try again.`
  String get parentLinkCancelFailed {
    return Intl.message(
      'Couldn\'t cancel the request, please try again.',
      name: 'parentLinkCancelFailed',
      desc: '',
      args: [],
    );
  }

  /// `Unlinked from your child.`
  String get parentLinkChildUnlinked {
    return Intl.message(
      'Unlinked from your child.',
      name: 'parentLinkChildUnlinked',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't unlink, please try again.`
  String get parentLinkUnlinkFailed {
    return Intl.message(
      'Couldn\'t unlink, please try again.',
      name: 'parentLinkUnlinkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your child's student account email.`
  String get parentLinkEmailRequired {
    return Intl.message(
      'Please enter your child\'s student account email.',
      name: 'parentLinkEmailRequired',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid student account email.`
  String get parentLinkEmailInvalid {
    return Intl.message(
      'Please enter a valid student account email.',
      name: 'parentLinkEmailInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Please choose your relationship to your child.`
  String get parentLinkRelationshipRequired {
    return Intl.message(
      'Please choose your relationship to your child.',
      name: 'parentLinkRelationshipRequired',
      desc: '',
      args: [],
    );
  }

  /// `Message can be at most {max} characters.`
  String parentLinkMessageTooLong(int max) {
    return Intl.message(
      'Message can be at most $max characters.',
      name: 'parentLinkMessageTooLong',
      desc: '',
      args: [max],
    );
  }

  /// `Send link request`
  String get parentLinkSendTitle {
    return Intl.message(
      'Send link request',
      name: 'parentLinkSendTitle',
      desc: '',
      args: [],
    );
  }

  /// `Child's email`
  String get parentLinkEmailLabel {
    return Intl.message(
      'Child\'s email',
      name: 'parentLinkEmailLabel',
      desc: '',
      args: [],
    );
  }

  /// `e.g. child@example.com`
  String get parentLinkEmailHint {
    return Intl.message(
      'e.g. child@example.com',
      name: 'parentLinkEmailHint',
      desc: '',
      args: [],
    );
  }

  /// `You are`
  String get parentLinkRelationshipLabel {
    return Intl.message(
      'You are',
      name: 'parentLinkRelationshipLabel',
      desc: '',
      args: [],
    );
  }

  /// `Message to your child (optional)`
  String get parentLinkMessageLabel {
    return Intl.message(
      'Message to your child (optional)',
      name: 'parentLinkMessageLabel',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for your child to confirm`
  String get parentLinkStatusPending {
    return Intl.message(
      'Waiting for your child to confirm',
      name: 'parentLinkStatusPending',
      desc: '',
      args: [],
    );
  }

  /// `Cancel request`
  String get parentLinkCancelRequest {
    return Intl.message(
      'Cancel request',
      name: 'parentLinkCancelRequest',
      desc: '',
      args: [],
    );
  }

  /// `Cancel link request?`
  String get parentLinkCancelRequestTitle {
    return Intl.message(
      'Cancel link request?',
      name: 'parentLinkCancelRequestTitle',
      desc: '',
      args: [],
    );
  }

  /// `The request sent to {email} will be cancelled.`
  String parentLinkCancelRequestContent(String email) {
    return Intl.message(
      'The request sent to $email will be cancelled.',
      name: 'parentLinkCancelRequestContent',
      desc: '',
      args: [email],
    );
  }

  /// `No`
  String get parentNo {
    return Intl.message('No', name: 'parentNo', desc: '', args: []);
  }

  /// `Unlink from your child?`
  String get parentUnlinkChildTitle {
    return Intl.message(
      'Unlink from your child?',
      name: 'parentUnlinkChildTitle',
      desc: '',
      args: [],
    );
  }

  /// `You will no longer follow {name}'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.`
  String parentUnlinkChildContent(String name) {
    return Intl.message(
      'You will no longer follow $name\'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.',
      name: 'parentUnlinkChildContent',
      desc: '',
      args: [name],
    );
  }

  /// `Unlink`
  String get parentUnlinkChild {
    return Intl.message(
      'Unlink',
      name: 'parentUnlinkChild',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load learning data. Please try again.`
  String get parentLearningLoadFailed {
    return Intl.message(
      'Couldn\'t load learning data. Please try again.',
      name: 'parentLearningLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `The children list may not be up to date.`
  String get parentHomeChildrenSyncFailed {
    return Intl.message(
      'The children list may not be up to date.',
      name: 'parentHomeChildrenSyncFailed',
      desc: '',
      args: [],
    );
  }

  /// `Demo data`
  String get parentDemoDataBadge {
    return Intl.message(
      'Demo data',
      name: 'parentDemoDataBadge',
      desc: '',
      args: [],
    );
  }

  /// `Please try again.`
  String get parentPleaseTryAgain {
    return Intl.message(
      'Please try again.',
      name: 'parentPleaseTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Check your network connection and try again.`
  String get parentNetworkErrorRetry {
    return Intl.message(
      'Check your network connection and try again.',
      name: 'parentNetworkErrorRetry',
      desc: '',
      args: [],
    );
  }

  /// `Your session has expired.`
  String get parentSessionExpired {
    return Intl.message(
      'Your session has expired.',
      name: 'parentSessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load learning analytics`
  String get parentAnalyticsLoadFailed {
    return Intl.message(
      'Couldn\'t load learning analytics',
      name: 'parentAnalyticsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't refresh the inbox. Please try again.`
  String get parentInboxRefreshFailed {
    return Intl.message(
      'Couldn\'t refresh the inbox. Please try again.',
      name: 'parentInboxRefreshFailed',
      desc: '',
      args: [],
    );
  }

  /// `No analytics for your child yet`
  String get parentInboxEmptyTitle {
    return Intl.message(
      'No analytics for your child yet',
      name: 'parentInboxEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `The system doesn't provide per-child feedback and weekly reports yet.`
  String get parentInboxEmptyMessage {
    return Intl.message(
      'The system doesn\'t provide per-child feedback and weekly reports yet.',
      name: 'parentInboxEmptyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Breakthrough progress`
  String get parentInsightBreakthrough {
    return Intl.message(
      'Breakthrough progress',
      name: 'parentInsightBreakthrough',
      desc: '',
      args: [],
    );
  }

  /// `Needs attention`
  String get parentInsightAttention {
    return Intl.message(
      'Needs attention',
      name: 'parentInsightAttention',
      desc: '',
      args: [],
    );
  }

  /// `Reward`
  String get parentInsightReward {
    return Intl.message(
      'Reward',
      name: 'parentInsightReward',
      desc: '',
      args: [],
    );
  }

  /// `{label} (unavailable)`
  String parentLabelUnavailable(String label) {
    return Intl.message(
      '$label (unavailable)',
      name: 'parentLabelUnavailable',
      desc: '',
      args: [label],
    );
  }

  /// `Message`
  String get parentMessageTeacher {
    return Intl.message(
      'Message',
      name: 'parentMessageTeacher',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load course information. Please try again.`
  String get parentCourseLoadFailed {
    return Intl.message(
      'Couldn\'t load course information. Please try again.',
      name: 'parentCourseLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `The system doesn't provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.`
  String get parentInsightsNoDataMessage {
    return Intl.message(
      'The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.',
      name: 'parentInsightsNoDataMessage',
      desc: '',
      args: [],
    );
  }

  /// `No course recommendations for {name} yet`
  String parentRecommendedEmptyTitle(String name) {
    return Intl.message(
      'No course recommendations for $name yet',
      name: 'parentRecommendedEmptyTitle',
      desc: '',
      args: [name],
    );
  }

  /// `The system has no per-child course recommendations yet.`
  String get parentRecommendedEmptyMessage {
    return Intl.message(
      'The system has no per-child course recommendations yet.',
      name: 'parentRecommendedEmptyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Untitled assignment`
  String get parentHomeworkUntitled {
    return Intl.message(
      'Untitled assignment',
      name: 'parentHomeworkUntitled',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get parentHomeworkStatusCompleted {
    return Intl.message(
      'Completed',
      name: 'parentHomeworkStatusCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Submitted, awaiting grading`
  String get parentHomeworkStatusAwaitingGrade {
    return Intl.message(
      'Submitted, awaiting grading',
      name: 'parentHomeworkStatusAwaitingGrade',
      desc: '',
      args: [],
    );
  }

  /// `Grading error, reprocessing`
  String get parentHomeworkStatusGradingError {
    return Intl.message(
      'Grading error, reprocessing',
      name: 'parentHomeworkStatusGradingError',
      desc: '',
      args: [],
    );
  }

  /// `Submitted, not passed`
  String get parentHomeworkStatusNotPassed {
    return Intl.message(
      'Submitted, not passed',
      name: 'parentHomeworkStatusNotPassed',
      desc: '',
      args: [],
    );
  }

  /// `Overdue, not submitted`
  String get parentHomeworkStatusOverdueNotSubmitted {
    return Intl.message(
      'Overdue, not submitted',
      name: 'parentHomeworkStatusOverdueNotSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Not submitted`
  String get parentHomeworkStatusNotSubmitted {
    return Intl.message(
      'Not submitted',
      name: 'parentHomeworkStatusNotSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `COMPLETED`
  String get parentHomeworkTagCompleted {
    return Intl.message(
      'COMPLETED',
      name: 'parentHomeworkTagCompleted',
      desc: '',
      args: [],
    );
  }

  /// `OVERDUE`
  String get parentHomeworkTagOverdue {
    return Intl.message(
      'OVERDUE',
      name: 'parentHomeworkTagOverdue',
      desc: '',
      args: [],
    );
  }

  /// `DUE SOON`
  String get parentHomeworkTagUrgent {
    return Intl.message(
      'DUE SOON',
      name: 'parentHomeworkTagUrgent',
      desc: '',
      args: [],
    );
  }

  /// `NO DEADLINE`
  String get parentHomeworkTagNoDue {
    return Intl.message(
      'NO DEADLINE',
      name: 'parentHomeworkTagNoDue',
      desc: '',
      args: [],
    );
  }

  /// `EXPIRED`
  String get parentHomeworkTagExpired {
    return Intl.message(
      'EXPIRED',
      name: 'parentHomeworkTagExpired',
      desc: '',
      args: [],
    );
  }

  /// `DUE {date}`
  String parentHomeworkTagDueOn(String date) {
    return Intl.message(
      'DUE $date',
      name: 'parentHomeworkTagDueOn',
      desc: '',
      args: [date],
    );
  }

  /// `No deadline yet`
  String get parentHomeworkNoDueDate {
    return Intl.message(
      'No deadline yet',
      name: 'parentHomeworkNoDueDate',
      desc: '',
      args: [],
    );
  }

  /// `Due {date}`
  String parentHomeworkDueAt(String date) {
    return Intl.message(
      'Due $date',
      name: 'parentHomeworkDueAt',
      desc: '',
      args: [date],
    );
  }

  /// `Expired {date}`
  String parentHomeworkExpiredAt(String date) {
    return Intl.message(
      'Expired $date',
      name: 'parentHomeworkExpiredAt',
      desc: '',
      args: [date],
    );
  }

  /// `Overdue by {count, plural, =1{1 day} other{{count} days}}`
  String parentHomeworkOverdueDays(int count) {
    return Intl.message(
      'Overdue by ${Intl.plural(count, one: '1 day', other: '$count days')}',
      name: 'parentHomeworkOverdueDays',
      desc: '',
      args: [count],
    );
  }

  /// `Overdue by less than 1 day`
  String get parentHomeworkOverdueUnderOneDay {
    return Intl.message(
      'Overdue by less than 1 day',
      name: 'parentHomeworkOverdueUnderOneDay',
      desc: '',
      args: [],
    );
  }

  /// `Less than 1 hour left`
  String get parentHomeworkUnderOneHourLeft {
    return Intl.message(
      'Less than 1 hour left',
      name: 'parentHomeworkUnderOneHourLeft',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 hour left} other{{count} hours left}}`
  String parentHomeworkHoursLeft(int count) {
    return Intl.plural(
      count,
      one: '1 hour left',
      other: '$count hours left',
      name: 'parentHomeworkHoursLeft',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day left} other{{count} days left}}`
  String parentHomeworkDaysLeft(int count) {
    return Intl.plural(
      count,
      one: '1 day left',
      other: '$count days left',
      name: 'parentHomeworkDaysLeft',
      desc: '',
      args: [count],
    );
  }

  /// `Last submitted {date}`
  String parentHomeworkLastSubmitted(String date) {
    return Intl.message(
      'Last submitted $date',
      name: 'parentHomeworkLastSubmitted',
      desc: '',
      args: [date],
    );
  }

  /// `{passed}/{total} test cases passed`
  String parentHomeworkTestCasesPassed(int passed, int total) {
    return Intl.message(
      '$passed/$total test cases passed',
      name: 'parentHomeworkTestCasesPassed',
      desc: '',
      args: [passed, total],
    );
  }

  /// `Assignment details`
  String get parentHomeworkDetailTitle {
    return Intl.message(
      'Assignment details',
      name: 'parentHomeworkDetailTitle',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load assignment information`
  String get parentHomeworkDetailLoadFailed {
    return Intl.message(
      'Couldn\'t load assignment information',
      name: 'parentHomeworkDetailLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Assignment information not found`
  String get parentHomeworkDetailNotFound {
    return Intl.message(
      'Assignment information not found',
      name: 'parentHomeworkDetailNotFound',
      desc: '',
      args: [],
    );
  }

  /// `GRADED RESULT`
  String get parentHomeworkGradedResult {
    return Intl.message(
      'GRADED RESULT',
      name: 'parentHomeworkGradedResult',
      desc: '',
      args: [],
    );
  }

  /// `No assignment description available for parents yet.`
  String get parentHomeworkNoRequirements {
    return Intl.message(
      'No assignment description available for parents yet.',
      name: 'parentHomeworkNoRequirements',
      desc: '',
      args: [],
    );
  }

  /// `Submissions: {count}`
  String parentHomeworkSubmissionCount(int count) {
    return Intl.message(
      'Submissions: $count',
      name: 'parentHomeworkSubmissionCount',
      desc: '',
      args: [count],
    );
  }

  /// `All`
  String get parentHomeworkFilterAll {
    return Intl.message(
      'All',
      name: 'parentHomeworkFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `Submitted`
  String get parentHomeworkFilterSubmitted {
    return Intl.message(
      'Submitted',
      name: 'parentHomeworkFilterSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Overdue`
  String get parentHomeworkFilterOverdue {
    return Intl.message(
      'Overdue',
      name: 'parentHomeworkFilterOverdue',
      desc: '',
      args: [],
    );
  }

  /// `Child`
  String get parentChildDefaultName {
    return Intl.message(
      'Child',
      name: 'parentChildDefaultName',
      desc: '',
      args: [],
    );
  }

  /// `Homework`
  String get parentHomeworkTitle {
    return Intl.message(
      'Homework',
      name: 'parentHomeworkTitle',
      desc: '',
      args: [],
    );
  }

  /// `No assignments yet`
  String get parentHomeworkEmptyAllTitle {
    return Intl.message(
      'No assignments yet',
      name: 'parentHomeworkEmptyAllTitle',
      desc: '',
      args: [],
    );
  }

  /// `No overdue assignments in the loaded list`
  String get parentHomeworkEmptyOverdueTitle {
    return Intl.message(
      'No overdue assignments in the loaded list',
      name: 'parentHomeworkEmptyOverdueTitle',
      desc: '',
      args: [],
    );
  }

  /// `No assignments in this section`
  String get parentHomeworkEmptyFilterTitle {
    return Intl.message(
      'No assignments in this section',
      name: 'parentHomeworkEmptyFilterTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} currently has no homework to complete.`
  String parentHomeworkEmptyAllMessage(String name) {
    return Intl.message(
      '$name currently has no homework to complete.',
      name: 'parentHomeworkEmptyAllMessage',
      desc: '',
      args: [name],
    );
  }

  /// `The list isn't fully loaded, so some overdue assignments may not be shown yet.`
  String get parentHomeworkEmptyOverdueMessage {
    return Intl.message(
      'The list isn\'t fully loaded, so some overdue assignments may not be shown yet.',
      name: 'parentHomeworkEmptyOverdueMessage',
      desc: '',
      args: [],
    );
  }

  /// `No assignments match the selected filter.`
  String get parentHomeworkEmptyFilterMessage {
    return Intl.message(
      'No assignments match the selected filter.',
      name: 'parentHomeworkEmptyFilterMessage',
      desc: '',
      args: [],
    );
  }

  /// `Showing {loaded}/{total} assignments.`
  String parentHomeworkShowingOf(int loaded, int total) {
    return Intl.message(
      'Showing $loaded/$total assignments.',
      name: 'parentHomeworkShowingOf',
      desc: '',
      args: [loaded, total],
    );
  }

  /// `Showing the first {count} assignments.`
  String parentHomeworkShowingFirst(int count) {
    return Intl.message(
      'Showing the first $count assignments.',
      name: 'parentHomeworkShowingFirst',
      desc: '',
      args: [count],
    );
  }

  /// `{scope} The list isn't fully loaded; filter counts only include loaded assignments.`
  String parentHomeworkPartialNotice(String scope) {
    return Intl.message(
      '$scope The list isn\'t fully loaded; filter counts only include loaded assignments.',
      name: 'parentHomeworkPartialNotice',
      desc: '',
      args: [scope],
    );
  }

  /// `Couldn't load the assignment list`
  String get parentHomeworkListLoadFailed {
    return Intl.message(
      'Couldn\'t load the assignment list',
      name: 'parentHomeworkListLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Please check your connection or parent viewing permission and try again.`
  String get parentHomeworkListLoadFailedMessage {
    return Intl.message(
      'Please check your connection or parent viewing permission and try again.',
      name: 'parentHomeworkListLoadFailedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Connection timed out. Please try again.`
  String get parentProgressTimeout {
    return Intl.message(
      'Connection timed out. Please try again.',
      name: 'parentProgressTimeout',
      desc: '',
      args: [],
    );
  }

  /// `You don't have permission to view your child's learning progress.`
  String get parentProgressForbidden {
    return Intl.message(
      'You don\'t have permission to view your child\'s learning progress.',
      name: 'parentProgressForbidden',
      desc: '',
      args: [],
    );
  }

  /// `Your child's information was not found.`
  String get parentProgressChildNotFound {
    return Intl.message(
      'Your child\'s information was not found.',
      name: 'parentProgressChildNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load learning progress. Please try again.`
  String get parentProgressLoadFailed {
    return Intl.message(
      'Couldn\'t load learning progress. Please try again.',
      name: 'parentProgressLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load progress`
  String get parentProgressLoadFailedTitle {
    return Intl.message(
      'Couldn\'t load progress',
      name: 'parentProgressLoadFailedTitle',
      desc: '',
      args: [],
    );
  }

  /// `No linked child yet`
  String get parentProgressNoChildTitle {
    return Intl.message(
      'No linked child yet',
      name: 'parentProgressNoChildTitle',
      desc: '',
      args: [],
    );
  }

  /// `Link your child's account to follow their learning progress.`
  String get parentProgressNoChildMessage {
    return Intl.message(
      'Link your child\'s account to follow their learning progress.',
      name: 'parentProgressNoChildMessage',
      desc: '',
      args: [],
    );
  }

  /// `No progress data yet`
  String get parentProgressNoData {
    return Intl.message(
      'No progress data yet',
      name: 'parentProgressNoData',
      desc: '',
      args: [],
    );
  }

  /// `The system has no progress data for your child yet.`
  String get parentProgressNoDataMessage {
    return Intl.message(
      'The system has no progress data for your child yet.',
      name: 'parentProgressNoDataMessage',
      desc: '',
      args: [],
    );
  }

  /// `Showing {loaded}/{total} courses.`
  String parentProgressShowingCourses(int loaded, int total) {
    return Intl.message(
      'Showing $loaded/$total courses.',
      name: 'parentProgressShowingCourses',
      desc: '',
      args: [loaded, total],
    );
  }

  /// `Among {loaded}/{total} loaded courses: `
  String parentProgressLoadedScope(int loaded, int total) {
    return Intl.message(
      'Among $loaded/$total loaded courses: ',
      name: 'parentProgressLoadedScope',
      desc: '',
      args: [loaded, total],
    );
  }

  /// `{studying} in progress · {completed} completed`
  String parentProgressStudyingCompleted(int studying, int completed) {
    return Intl.message(
      '$studying in progress · $completed completed',
      name: 'parentProgressStudyingCompleted',
      desc: '',
      args: [studying, completed],
    );
  }

  /// `Course progress`
  String get parentCourseProgressLabel {
    return Intl.message(
      'Course progress',
      name: 'parentCourseProgressLabel',
      desc: '',
      args: [],
    );
  }

  /// `DEMO DATA — figures are for preview only, not real learning results.`
  String get parentPreviewDataDefault {
    return Intl.message(
      'DEMO DATA — figures are for preview only, not real learning results.',
      name: 'parentPreviewDataDefault',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load tuition data.`
  String get parentPaymentLoadFailed {
    return Intl.message(
      'Couldn\'t load tuition data.',
      name: 'parentPaymentLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `{name}, remember to finish {homework}!`
  String parentReminderMessage(String name, String homework) {
    return Intl.message(
      '$name, remember to finish $homework!',
      name: 'parentReminderMessage',
      desc: '',
      args: [name, homework],
    );
  }

  /// `Message copied! You can paste it into Zalo/SMS to send to your child.`
  String get parentReminderCopied {
    return Intl.message(
      'Message copied! You can paste it into Zalo/SMS to send to your child.',
      name: 'parentReminderCopied',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't copy the message, please try again.`
  String get parentReminderCopyFailed {
    return Intl.message(
      'Couldn\'t copy the message, please try again.',
      name: 'parentReminderCopyFailed',
      desc: '',
      args: [],
    );
  }

  /// `{name}'s schedule:\n• Subject: {subject}\n• Time: {time} on {date}\n• Room: {room}\n• Teacher: {teacher}`
  String parentSessionShareSummary(
    String name,
    String subject,
    String time,
    String date,
    String room,
    String teacher,
  ) {
    return Intl.message(
      '$name\'s schedule:\n• Subject: $subject\n• Time: $time on $date\n• Room: $room\n• Teacher: $teacher',
      name: 'parentSessionShareSummary',
      desc: '',
      args: [name, subject, time, date, room, teacher],
    );
  }

  /// `SHARE SESSION INFO`
  String get parentShareSessionTitle {
    return Intl.message(
      'SHARE SESSION INFO',
      name: 'parentShareSessionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Copy summary`
  String get parentCopySummary {
    return Intl.message(
      'Copy summary',
      name: 'parentCopySummary',
      desc: '',
      args: [],
    );
  }

  /// `Online`
  String get parentOnline {
    return Intl.message('Online', name: 'parentOnline', desc: '', args: []);
  }

  /// `Summary copied to clipboard.`
  String get parentSummaryCopied {
    return Intl.message(
      'Summary copied to clipboard.',
      name: 'parentSummaryCopied',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't copy the summary, please try again.`
  String get parentSummaryCopyFailed {
    return Intl.message(
      'Couldn\'t copy the summary, please try again.',
      name: 'parentSummaryCopyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Material {name} has no download link yet (unavailable).`
  String parentMaterialNoLink(String name) {
    return Intl.message(
      'Material $name has no download link yet (unavailable).',
      name: 'parentMaterialNoLink',
      desc: '',
      args: [name],
    );
  }

  /// `Course`
  String get parentCourseDefaultName {
    return Intl.message(
      'Course',
      name: 'parentCourseDefaultName',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get parentCourseStudying {
    return Intl.message(
      'In progress',
      name: 'parentCourseStudying',
      desc: '',
      args: [],
    );
  }

  /// `Class`
  String get parentClassDefaultName {
    return Intl.message(
      'Class',
      name: 'parentClassDefaultName',
      desc: '',
      args: [],
    );
  }

  /// `the first {count}`
  String parentAlertPartialFirst(int count) {
    return Intl.message(
      'the first $count',
      name: 'parentAlertPartialFirst',
      desc: '',
      args: [count],
    );
  }

  /// `Homework`
  String get parentAlertHomework {
    return Intl.message(
      'Homework',
      name: 'parentAlertHomework',
      desc: '',
      args: [],
    );
  }

  /// `Only {scope} assignments could be checked; there may be overdue ones not shown`
  String parentAlertPartialDetail(String scope) {
    return Intl.message(
      'Only $scope assignments could be checked; there may be overdue ones not shown',
      name: 'parentAlertPartialDetail',
      desc: '',
      args: [scope],
    );
  }

  /// `Incomplete data`
  String get parentAlertPartialTag {
    return Intl.message(
      'Incomplete data',
      name: 'parentAlertPartialTag',
      desc: '',
      args: [],
    );
  }

  /// `No documents yet`
  String get studentAttachmentsEmpty {
    return Intl.message(
      'No documents yet',
      name: 'studentAttachmentsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Complete the required lessons or enroll to access these documents.`
  String get studentAttachmentsLocked {
    return Intl.message(
      'Complete the required lessons or enroll to access these documents.',
      name: 'studentAttachmentsLocked',
      desc: '',
      args: [],
    );
  }

  /// `You do not have permission to access these documents.`
  String get studentAttachmentsForbidden {
    return Intl.message(
      'You do not have permission to access these documents.',
      name: 'studentAttachmentsForbidden',
      desc: '',
      args: [],
    );
  }

  /// `Documents are unavailable. Please try again later.`
  String get studentAttachmentsUnavailable {
    return Intl.message(
      'Documents are unavailable. Please try again later.',
      name: 'studentAttachmentsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Could not open this file. Refresh the list and try again.`
  String get studentAttachmentsOpenFailed {
    return Intl.message(
      'Could not open this file. Refresh the list and try again.',
      name: 'studentAttachmentsOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Open document`
  String get studentAttachmentsOpen {
    return Intl.message(
      'Open document',
      name: 'studentAttachmentsOpen',
      desc: '',
      args: [],
    );
  }

  /// `Refresh documents`
  String get studentAttachmentsRefresh {
    return Intl.message(
      'Refresh documents',
      name: 'studentAttachmentsRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Complete the course before requesting a certificate.`
  String get studentCertificateNotEligible {
    return Intl.message(
      'Complete the course before requesting a certificate.',
      name: 'studentCertificateNotEligible',
      desc: '',
      args: [],
    );
  }

  /// `No valid enrollment was found for this certificate.`
  String get studentCertificateEnrollmentMissing {
    return Intl.message(
      'No valid enrollment was found for this certificate.',
      name: 'studentCertificateEnrollmentMissing',
      desc: '',
      args: [],
    );
  }

  /// `You don't have permission to view this information for your child.`
  String get parentApiForbidden {
    return Intl.message(
      'You don\'t have permission to view this information for your child.',
      name: 'parentApiForbidden',
      desc: '',
      args: [],
    );
  }

  /// `Your account is not linked (or the link is not active yet) with this child.`
  String get parentApiNotLinked {
    return Intl.message(
      'Your account is not linked (or the link is not active yet) with this child.',
      name: 'parentApiNotLinked',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load data. Please try again.`
  String get parentApiLoadFailed {
    return Intl.message(
      'Couldn\'t load data. Please try again.',
      name: 'parentApiLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 class} other{{count} classes}}`
  String parentLearningClassCount(int count) {
    return Intl.plural(
      count,
      one: '1 class',
      other: '$count classes',
      name: 'parentLearningClassCount',
      desc: '',
      args: [count],
    );
  }

  /// `No classes yet`
  String get parentLearningNoClasses {
    return Intl.message(
      'No classes yet',
      name: 'parentLearningNoClasses',
      desc: '',
      args: [],
    );
  }

  /// `{name} hasn't joined any class yet.`
  String parentClassNoClassesMessage(String name) {
    return Intl.message(
      '$name hasn\'t joined any class yet.',
      name: 'parentClassNoClassesMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Class not found`
  String get parentClassNotFound {
    return Intl.message(
      'Class not found',
      name: 'parentClassNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This class doesn't belong to your child or is no longer available.`
  String get parentClassNotFoundMessage {
    return Intl.message(
      'This class doesn\'t belong to your child or is no longer available.',
      name: 'parentClassNotFoundMessage',
      desc: '',
      args: [],
    );
  }

  /// `No teacher assigned yet`
  String get parentClassNoTeacher {
    return Intl.message(
      'No teacher assigned yet',
      name: 'parentClassNoTeacher',
      desc: '',
      args: [],
    );
  }

  /// `Attendance`
  String get parentClassMetricAttendance {
    return Intl.message(
      'Attendance',
      name: 'parentClassMetricAttendance',
      desc: '',
      args: [],
    );
  }

  /// `This class has no sessions yet.`
  String get parentClassNoSessions {
    return Intl.message(
      'This class has no sessions yet.',
      name: 'parentClassNoSessions',
      desc: '',
      args: [],
    );
  }

  /// `Just finished`
  String get parentClassSessionToday {
    return Intl.message(
      'Just finished',
      name: 'parentClassSessionToday',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get parentClassSessionCompleted {
    return Intl.message(
      'Completed',
      name: 'parentClassSessionCompleted',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get parentClassSessionInProgress {
    return Intl.message(
      'In progress',
      name: 'parentClassSessionInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Upcoming`
  String get parentClassSessionUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'parentClassSessionUpcoming',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get parentClassSessionCancelled {
    return Intl.message(
      'Cancelled',
      name: 'parentClassSessionCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Present`
  String get parentClassAttendancePresent {
    return Intl.message(
      'Present',
      name: 'parentClassAttendancePresent',
      desc: '',
      args: [],
    );
  }

  /// `Absent`
  String get parentClassAttendanceAbsent {
    return Intl.message(
      'Absent',
      name: 'parentClassAttendanceAbsent',
      desc: '',
      args: [],
    );
  }

  /// `Late`
  String get parentClassAttendanceLate {
    return Intl.message(
      'Late',
      name: 'parentClassAttendanceLate',
      desc: '',
      args: [],
    );
  }

  /// `Excused`
  String get parentClassAttendanceExcused {
    return Intl.message(
      'Excused',
      name: 'parentClassAttendanceExcused',
      desc: '',
      args: [],
    );
  }

  /// `Your child hasn't submitted yet`
  String get parentHomeworkNoSubmission {
    return Intl.message(
      'Your child hasn\'t submitted yet',
      name: 'parentHomeworkNoSubmission',
      desc: '',
      args: [],
    );
  }

  /// `Last 7 days`
  String get parentInsightsPeriodWeek {
    return Intl.message(
      'Last 7 days',
      name: 'parentInsightsPeriodWeek',
      desc: '',
      args: [],
    );
  }

  /// `Last 4 weeks`
  String get parentInsightsPeriodMonth {
    return Intl.message(
      'Last 4 weeks',
      name: 'parentInsightsPeriodMonth',
      desc: '',
      args: [],
    );
  }

  /// `Average score`
  String get parentInsightsAverageScore {
    return Intl.message(
      'Average score',
      name: 'parentInsightsAverageScore',
      desc: '',
      args: [],
    );
  }

  /// `Attendance`
  String get parentInsightsAttendanceRate {
    return Intl.message(
      'Attendance',
      name: 'parentInsightsAttendanceRate',
      desc: '',
      args: [],
    );
  }

  /// `Submitted`
  String get parentInsightsSubmitted {
    return Intl.message(
      'Submitted',
      name: 'parentInsightsSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Overdue`
  String get parentInsightsOverdue {
    return Intl.message(
      'Overdue',
      name: 'parentInsightsOverdue',
      desc: '',
      args: [],
    );
  }

  /// `No warnings in this period.`
  String get parentInsightsNoNotes {
    return Intl.message(
      'No warnings in this period.',
      name: 'parentInsightsNoNotes',
      desc: '',
      args: [],
    );
  }

  /// `{count} submitted`
  String parentInsightsSubmittedCount(int count) {
    return Intl.message(
      '$count submitted',
      name: 'parentInsightsSubmittedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Previous: {value}`
  String parentInsightsPrevious(String value) {
    return Intl.message(
      'Previous: $value',
      name: 'parentInsightsPrevious',
      desc: '',
      args: [value],
    );
  }

  /// `Figures are computed by fixed rules from grades, submissions and attendance (no AI).`
  String get parentInsightsRuleBased {
    return Intl.message(
      'Figures are computed by fixed rules from grades, submissions and attendance (no AI).',
      name: 'parentInsightsRuleBased',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String parentRecommendedLessons(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'parentRecommendedLessons',
      desc: '',
      args: [count],
    );
  }

  /// `Free`
  String get parentRecommendedFree {
    return Intl.message(
      'Free',
      name: 'parentRecommendedFree',
      desc: '',
      args: [],
    );
  }

  /// `Based on the courses your child is taking`
  String get parentRecommendedRuleSubtitle {
    return Intl.message(
      'Based on the courses your child is taking',
      name: 'parentRecommendedRuleSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Previous`
  String get studentLessonPrevious {
    return Intl.message(
      'Previous',
      name: 'studentLessonPrevious',
      desc: 'Small caption above the previous-lesson button',
      args: [],
    );
  }

  /// `Previous lesson`
  String get studentLessonPreviousLesson {
    return Intl.message(
      'Previous lesson',
      name: 'studentLessonPreviousLesson',
      desc: 'Previous-lesson button label',
      args: [],
    );
  }

  /// `Course start`
  String get studentLessonCourseStart {
    return Intl.message(
      'Course start',
      name: 'studentLessonCourseStart',
      desc: 'Shown instead of previous lesson on the first lesson',
      args: [],
    );
  }

  /// `Lesson`
  String get studentLessonCounterLabel {
    return Intl.message(
      'Lesson',
      name: 'studentLessonCounterLabel',
      desc: 'Caption under the lesson counter, e.g. 2/10',
      args: [],
    );
  }

  /// `Next lesson`
  String get studentLessonNextLesson {
    return Intl.message(
      'Next lesson',
      name: 'studentLessonNextLesson',
      desc: 'Next-lesson button label',
      args: [],
    );
  }

  /// `Finish`
  String get studentLessonFinish {
    return Intl.message(
      'Finish',
      name: 'studentLessonFinish',
      desc: 'Button label on the last lesson',
      args: [],
    );
  }

  /// `Sharing courses is not available in the app yet`
  String get studentCourseShareUnavailable {
    return Intl.message(
      'Sharing courses is not available in the app yet',
      name: 'studentCourseShareUnavailable',
      desc: 'Shown when tapping share on course detail',
      args: [],
    );
  }

  /// `English`
  String get settingsLanguageEnglish {
    return Intl.message(
      'English',
      name: 'settingsLanguageEnglish',
      desc: 'Language option: English',
      args: [],
    );
  }

  /// `Device language`
  String get settingsLanguageSystem {
    return Intl.message(
      'Device language',
      name: 'settingsLanguageSystem',
      desc: 'Language option that follows the device',
      args: [],
    );
  }

  /// `Family`
  String get settingsFamily {
    return Intl.message(
      'Family',
      name: 'settingsFamily',
      desc: 'Settings section title for family features',
      args: [],
    );
  }

  /// `Parent link`
  String get settingsFamilyLink {
    return Intl.message(
      'Parent link',
      name: 'settingsFamilyLink',
      desc: 'Settings item that opens the parent link screen',
      args: [],
    );
  }

  /// `Assignments`
  String get studentAssignmentsTitle {
    return Intl.message(
      'Assignments',
      name: 'studentAssignmentsTitle',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Assignments to complete`
  String get studentAssignmentsHomeTitle {
    return Intl.message(
      'Assignments to complete',
      name: 'studentAssignmentsHomeTitle',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `See all`
  String get studentAssignmentsSeeAll {
    return Intl.message(
      'See all',
      name: 'studentAssignmentsSeeAll',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `{label} ({count})`
  String studentAssignmentsTabLabel(String label, int count) {
    return Intl.message(
      '$label ($count)',
      name: 'studentAssignmentsTabLabel',
      desc: 'Student class assignments',
      args: [label, count],
    );
  }

  /// `To do`
  String get studentAssignmentStatusTodo {
    return Intl.message(
      'To do',
      name: 'studentAssignmentStatusTodo',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Overdue`
  String get studentAssignmentStatusOverdue {
    return Intl.message(
      'Overdue',
      name: 'studentAssignmentStatusOverdue',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Submitted`
  String get studentAssignmentStatusSubmitted {
    return Intl.message(
      'Submitted',
      name: 'studentAssignmentStatusSubmitted',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Graded`
  String get studentAssignmentStatusGraded {
    return Intl.message(
      'Graded',
      name: 'studentAssignmentStatusGraded',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Awaiting grade`
  String get studentAssignmentAwaitingGrade {
    return Intl.message(
      'Awaiting grade',
      name: 'studentAssignmentAwaitingGrade',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `{count, plural, =1{1 day left} other{{count} days left}}`
  String studentAssignmentDaysLeft(int count) {
    return Intl.plural(
      count,
      one: '1 day left',
      other: '$count days left',
      name: 'studentAssignmentDaysLeft',
      desc: 'Student class assignments',
      args: [count],
    );
  }

  /// `Due today`
  String get studentAssignmentDueToday {
    return Intl.message(
      'Due today',
      name: 'studentAssignmentDueToday',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `No due date`
  String get studentAssignmentNoDue {
    return Intl.message(
      'No due date',
      name: 'studentAssignmentNoDue',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Due {date}`
  String studentAssignmentDueAt(String date) {
    return Intl.message(
      'Due $date',
      name: 'studentAssignmentDueAt',
      desc: 'Student class assignments',
      args: [date],
    );
  }

  /// `Score {score}/{max}`
  String studentAssignmentScore(String score, String max) {
    return Intl.message(
      'Score $score/$max',
      name: 'studentAssignmentScore',
      desc: 'Student class assignments',
      args: [score, max],
    );
  }

  /// `Submitted on the web at {time}`
  String studentAssignmentSubmittedAt(String time) {
    return Intl.message(
      'Submitted on the web at $time',
      name: 'studentAssignmentSubmittedAt',
      desc: 'Student class assignments',
      args: [time],
    );
  }

  /// `Submitted on the web`
  String get studentAssignmentSubmittedOnWeb {
    return Intl.message(
      'Submitted on the web',
      name: 'studentAssignmentSubmittedOnWeb',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Your teacher has not graded it yet.`
  String get studentAssignmentWaitingGrade {
    return Intl.message(
      'Your teacher has not graded it yet.',
      name: 'studentAssignmentWaitingGrade',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Your teacher has graded this assignment.`
  String get studentAssignmentGradedMessage {
    return Intl.message(
      'Your teacher has graded this assignment.',
      name: 'studentAssignmentGradedMessage',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Submit this assignment on the 40Study website. The app does not support submitting yet.`
  String get studentAssignmentSubmitOnWeb {
    return Intl.message(
      'Submit this assignment on the 40Study website. The app does not support submitting yet.',
      name: 'studentAssignmentSubmitOnWeb',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `The deadline has passed, but late submissions are still accepted.`
  String get studentAssignmentLateAllowed {
    return Intl.message(
      'The deadline has passed, but late submissions are still accepted.',
      name: 'studentAssignmentLateAllowed',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `The deadline has passed.`
  String get studentAssignmentLateClosed {
    return Intl.message(
      'The deadline has passed.',
      name: 'studentAssignmentLateClosed',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Homework`
  String get studentAssignmentTypeHomework {
    return Intl.message(
      'Homework',
      name: 'studentAssignmentTypeHomework',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Project`
  String get studentAssignmentTypeProject {
    return Intl.message(
      'Project',
      name: 'studentAssignmentTypeProject',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Live coding`
  String get studentAssignmentTypeLiveCoding {
    return Intl.message(
      'Live coding',
      name: 'studentAssignmentTypeLiveCoding',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Description`
  String get studentAssignmentDescription {
    return Intl.message(
      'Description',
      name: 'studentAssignmentDescription',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `No description yet.`
  String get studentAssignmentNoDescription {
    return Intl.message(
      'No description yet.',
      name: 'studentAssignmentNoDescription',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Open course`
  String get studentAssignmentOpenCourse {
    return Intl.message(
      'Open course',
      name: 'studentAssignmentOpenCourse',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Assignment details`
  String get studentAssignmentDetailTitle {
    return Intl.message(
      'Assignment details',
      name: 'studentAssignmentDetailTitle',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `No assignments here`
  String get studentAssignmentsEmptyTab {
    return Intl.message(
      'No assignments here',
      name: 'studentAssignmentsEmptyTab',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `No pending assignments`
  String get studentAssignmentsEmptyHomeTitle {
    return Intl.message(
      'No pending assignments',
      name: 'studentAssignmentsEmptyHomeTitle',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Great! You have completed all assigned tasks.`
  String get studentAssignmentsEmptyHomeMessage {
    return Intl.message(
      'Great! You have completed all assigned tasks.',
      name: 'studentAssignmentsEmptyHomeMessage',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Could not load assignments`
  String get studentAssignmentsLoadFailed {
    return Intl.message(
      'Could not load assignments',
      name: 'studentAssignmentsLoadFailed',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Class assignment`
  String get studentAssignmentCourseFallback {
    return Intl.message(
      'Class assignment',
      name: 'studentAssignmentCourseFallback',
      desc: 'Student class assignments',
      args: [],
    );
  }

  /// `Search courses, lessons...`
  String get studentSearchHint {
    return Intl.message(
      'Search courses, lessons...',
      name: 'studentSearchHint',
      desc: 'studentSearchHint',
      args: [],
    );
  }

  /// `Recent searches`
  String get studentSearchRecent {
    return Intl.message(
      'Recent searches',
      name: 'studentSearchRecent',
      desc: 'studentSearchRecent',
      args: [],
    );
  }

  /// `Clear all`
  String get studentSearchClearAll {
    return Intl.message(
      'Clear all',
      name: 'studentSearchClearAll',
      desc: 'studentSearchClearAll',
      args: [],
    );
  }

  /// `Recommended for you`
  String get studentSearchRecommended {
    return Intl.message(
      'Recommended for you',
      name: 'studentSearchRecommended',
      desc: 'studentSearchRecommended',
      args: [],
    );
  }

  /// `Personalized`
  String get studentSearchPersonalized {
    return Intl.message(
      'Personalized',
      name: 'studentSearchPersonalized',
      desc: 'studentSearchPersonalized',
      args: [],
    );
  }

  /// `No course recommendations yet`
  String get studentSearchNoRecommendations {
    return Intl.message(
      'No course recommendations yet',
      name: 'studentSearchNoRecommendations',
      desc: 'studentSearchNoRecommendations',
      args: [],
    );
  }

  /// `No results found`
  String get studentSearchNoResults {
    return Intl.message(
      'No results found',
      name: 'studentSearchNoResults',
      desc: 'studentSearchNoResults',
      args: [],
    );
  }

  /// `No results for "{query}". Try another keyword.`
  String studentSearchEmptyQuery(String query) {
    return Intl.message(
      'No results for "$query". Try another keyword.',
      name: 'studentSearchEmptyQuery',
      desc: 'studentSearchEmptyQuery',
      args: [query],
    );
  }

  /// `{count, plural, =1{1 result} other{{count} results}}`
  String studentSearchResultCount(int count) {
    return Intl.plural(
      count,
      one: '1 result',
      other: '$count results',
      name: 'studentSearchResultCount',
      desc: 'studentSearchResultCount',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String studentSearchLessons(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'studentSearchLessons',
      desc: 'studentSearchLessons',
      args: [count],
    );
  }

  /// `All`
  String get studentSearchAll {
    return Intl.message(
      'All',
      name: 'studentSearchAll',
      desc: 'studentSearchAll',
      args: [],
    );
  }

  /// `Course`
  String get studentSearchCourse {
    return Intl.message(
      'Course',
      name: 'studentSearchCourse',
      desc: 'studentSearchCourse',
      args: [],
    );
  }

  /// `Lesson`
  String get studentSearchLesson {
    return Intl.message(
      'Lesson',
      name: 'studentSearchLesson',
      desc: 'studentSearchLesson',
      args: [],
    );
  }

  /// `Quiz`
  String get studentSearchQuiz {
    return Intl.message(
      'Quiz',
      name: 'studentSearchQuiz',
      desc: 'studentSearchQuiz',
      args: [],
    );
  }

  /// `Related to your searches`
  String get studentSearchHistoryReason {
    return Intl.message(
      'Related to your searches',
      name: 'studentSearchHistoryReason',
      desc: 'studentSearchHistoryReason',
      args: [],
    );
  }

  /// `Related to your learning`
  String get studentSearchLearningReason {
    return Intl.message(
      'Related to your learning',
      name: 'studentSearchLearningReason',
      desc: 'studentSearchLearningReason',
      args: [],
    );
  }

  /// `Learner rating: {rating}`
  String studentSearchRatingReason(String rating) {
    return Intl.message(
      'Learner rating: $rating',
      name: 'studentSearchRatingReason',
      desc: 'studentSearchRatingReason',
      args: [rating],
    );
  }

  /// `Explore this course`
  String get studentSearchDiscoverReason {
    return Intl.message(
      'Explore this course',
      name: 'studentSearchDiscoverReason',
      desc: 'studentSearchDiscoverReason',
      args: [],
    );
  }

  /// `Live chat (Not available yet)`
  String get studentHelpUnavailable {
    return Intl.message(
      'Live chat (Not available yet)',
      name: 'studentHelpUnavailable',
      desc: 'studentHelpUnavailable',
      args: [],
    );
  }

  /// `This feature is not available yet`
  String get studentHelpUnavailableDescription {
    return Intl.message(
      'This feature is not available yet',
      name: 'studentHelpUnavailableDescription',
      desc: 'studentHelpUnavailableDescription',
      args: [],
    );
  }

  /// `support@fortex.edu.vn`
  String get studentHelpEmailAddress {
    return Intl.message(
      'support@fortex.edu.vn',
      name: 'studentHelpEmailAddress',
      desc: 'studentHelpEmailAddress',
      args: [],
    );
  }

  /// `DEMO — Sample portfolio data`
  String get studentPortfolioDemo {
    return Intl.message(
      'DEMO — Sample portfolio data',
      name: 'studentPortfolioDemo',
      desc: 'studentPortfolioDemo',
      args: [],
    );
  }

  /// `Portfolio is not available yet`
  String get studentPortfolioUnavailable {
    return Intl.message(
      'Portfolio is not available yet',
      name: 'studentPortfolioUnavailable',
      desc: 'studentPortfolioUnavailable',
      args: [],
    );
  }

  /// `STUDENT ACCOUNT`
  String get studentPortfolioAccountCategory {
    return Intl.message(
      'STUDENT ACCOUNT',
      name: 'studentPortfolioAccountCategory',
      desc: 'studentPortfolioAccountCategory',
      args: [],
    );
  }

  /// `Personal information`
  String get studentPortfolioProfileTitle {
    return Intl.message(
      'Personal information',
      name: 'studentPortfolioProfileTitle',
      desc: 'studentPortfolioProfileTitle',
      args: [],
    );
  }

  /// `My grades`
  String get studentGradesTitle {
    return Intl.message(
      'My grades',
      name: 'studentGradesTitle',
      desc: 'studentGradesTitle',
      args: [],
    );
  }

  /// `No grades yet. Grades appear after your teacher marks your work.`
  String get studentGradesEmpty {
    return Intl.message(
      'No grades yet. Grades appear after your teacher marks your work.',
      name: 'studentGradesEmpty',
      desc: 'studentGradesEmpty',
      args: [],
    );
  }

  /// `No data available`
  String get studentGradesNoData {
    return Intl.message(
      'No data available',
      name: 'studentGradesNoData',
      desc: 'studentGradesNoData',
      args: [],
    );
  }

  /// `Graded by {name}`
  String studentGradesGradedBy(String name) {
    return Intl.message(
      'Graded by $name',
      name: 'studentGradesGradedBy',
      desc: 'studentGradesGradedBy',
      args: [name],
    );
  }

  /// `{score}/{maxScore}`
  String studentGradesScore(String score, String maxScore) {
    return Intl.message(
      '$score/$maxScore',
      name: 'studentGradesScore',
      desc: 'studentGradesScore',
      args: [score, maxScore],
    );
  }

  /// `Attendance`
  String get studentAttendanceTitle {
    return Intl.message(
      'Attendance',
      name: 'studentAttendanceTitle',
      desc: 'studentAttendanceTitle',
      args: [],
    );
  }

  /// `No attendance records yet.`
  String get studentAttendanceEmpty {
    return Intl.message(
      'No attendance records yet.',
      name: 'studentAttendanceEmpty',
      desc: 'studentAttendanceEmpty',
      args: [],
    );
  }

  /// `Present`
  String get studentAttendancePresent {
    return Intl.message(
      'Present',
      name: 'studentAttendancePresent',
      desc: 'studentAttendancePresent',
      args: [],
    );
  }

  /// `Absent`
  String get studentAttendanceAbsent {
    return Intl.message(
      'Absent',
      name: 'studentAttendanceAbsent',
      desc: 'studentAttendanceAbsent',
      args: [],
    );
  }

  /// `Late`
  String get studentAttendanceLate {
    return Intl.message(
      'Late',
      name: 'studentAttendanceLate',
      desc: 'studentAttendanceLate',
      args: [],
    );
  }

  /// `Excused`
  String get studentAttendanceExcused {
    return Intl.message(
      'Excused',
      name: 'studentAttendanceExcused',
      desc: 'studentAttendanceExcused',
      args: [],
    );
  }

  /// `No data available`
  String get studentAttendanceUnknown {
    return Intl.message(
      'No data available',
      name: 'studentAttendanceUnknown',
      desc: 'studentAttendanceUnknown',
      args: [],
    );
  }

  /// `Load more`
  String get studentAttendanceLoadMore {
    return Intl.message(
      'Load more',
      name: 'studentAttendanceLoadMore',
      desc: 'studentAttendanceLoadMore',
      args: [],
    );
  }

  /// `{count, plural, =1{1 minute late} other{{count} minutes late}}`
  String studentAttendanceLateMinutes(int count) {
    return Intl.plural(
      count,
      one: '1 minute late',
      other: '$count minutes late',
      name: 'studentAttendanceLateMinutes',
      desc: 'studentAttendanceLateMinutes',
      args: [count],
    );
  }

  /// `Section {section} • Lesson {lesson}`
  String studentLessonContentSectionLessonBadge(int section, int lesson) {
    return Intl.message(
      'Section $section • Lesson $lesson',
      name: 'studentLessonContentSectionLessonBadge',
      desc: 'Lesson content tab: section and lesson position badge',
      args: [section, lesson],
    );
  }

  /// `Completed`
  String get studentLessonContentStatusCompleted {
    return Intl.message(
      'Completed',
      name: 'studentLessonContentStatusCompleted',
      desc: 'Lesson content tab: lesson completed status',
      args: [],
    );
  }

  /// `In progress`
  String get studentLessonContentStatusInProgress {
    return Intl.message(
      'In progress',
      name: 'studentLessonContentStatusInProgress',
      desc: 'Lesson content tab: lesson not yet completed status',
      args: [],
    );
  }

  /// `Lesson progress: {percent}%`
  String studentLessonContentProgressLabel(int percent) {
    return Intl.message(
      'Lesson progress: $percent%',
      name: 'studentLessonContentProgressLabel',
      desc: 'Lesson content tab: real lesson progress percentage',
      args: [percent],
    );
  }

  /// `Total duration: {duration}`
  String studentLessonContentTotalDuration(String duration) {
    return Intl.message(
      'Total duration: $duration',
      name: 'studentLessonContentTotalDuration',
      desc: 'Lesson content tab: sum of content durations',
      args: [duration],
    );
  }

  /// `About this lesson`
  String get studentLessonContentDescriptionTitle {
    return Intl.message(
      'About this lesson',
      name: 'studentLessonContentDescriptionTitle',
      desc: 'Lesson content tab: lesson description block title',
      args: [],
    );
  }

  /// `Lesson outline`
  String get studentLessonContentOutlineTitle {
    return Intl.message(
      'Lesson outline',
      name: 'studentLessonContentOutlineTitle',
      desc: 'Lesson content tab: list of lesson contents title',
      args: [],
    );
  }

  /// `{count, plural, =1{1 part} other{{count} parts}}`
  String studentLessonContentPartCount(int count) {
    return Intl.plural(
      count,
      one: '1 part',
      other: '$count parts',
      name: 'studentLessonContentPartCount',
      desc: 'Lesson content tab: number of contents in lesson',
      args: [count],
    );
  }

  /// `This lesson has no content yet`
  String get studentLessonContentEmpty {
    return Intl.message(
      'This lesson has no content yet',
      name: 'studentLessonContentEmpty',
      desc: 'Lesson content tab: no contents',
      args: [],
    );
  }

  /// `Video`
  String get studentLessonContentTypeVideo {
    return Intl.message(
      'Video',
      name: 'studentLessonContentTypeVideo',
      desc: 'Lesson content type label: video',
      args: [],
    );
  }

  /// `Article`
  String get studentLessonContentTypeArticle {
    return Intl.message(
      'Article',
      name: 'studentLessonContentTypeArticle',
      desc: 'Lesson content type label: article',
      args: [],
    );
  }

  /// `Exercise`
  String get studentLessonContentTypeExercise {
    return Intl.message(
      'Exercise',
      name: 'studentLessonContentTypeExercise',
      desc: 'Lesson content type label: exercise',
      args: [],
    );
  }

  /// `Quiz`
  String get studentLessonContentTypeQuiz {
    return Intl.message(
      'Quiz',
      name: 'studentLessonContentTypeQuiz',
      desc: 'Lesson content type label: quiz',
      args: [],
    );
  }

  /// `Live`
  String get studentLessonContentTypeLivestream {
    return Intl.message(
      'Live',
      name: 'studentLessonContentTypeLivestream',
      desc: 'Lesson content type label: livestream',
      args: [],
    );
  }

  /// `Content`
  String get studentLessonContentTypeOther {
    return Intl.message(
      'Content',
      name: 'studentLessonContentTypeOther',
      desc: 'Lesson content type label: unknown type',
      args: [],
    );
  }

  /// `Viewed`
  String get studentLessonContentViewed {
    return Intl.message(
      'Viewed',
      name: 'studentLessonContentViewed',
      desc: 'Lesson content item: content of a completed lesson',
      args: [],
    );
  }

  /// `No weekly study data yet`
  String get studentAchievementTrendNoData {
    return Intl.message(
      'No weekly study data yet',
      name: 'studentAchievementTrendNoData',
      desc: 'Learning trend chart empty state',
      args: [],
    );
  }

  /// `Total study time: {minutes} min`
  String studentAchievementTotalStudyMinutes(int minutes) {
    return Intl.message(
      'Total study time: $minutes min',
      name: 'studentAchievementTotalStudyMinutes',
      desc: 'Total study time from total_study_time_minutes',
      args: [minutes],
    );
  }

  /// `Mon`
  String get studentAchievementWeekdayMon {
    return Intl.message(
      'Mon',
      name: 'studentAchievementWeekdayMon',
      desc: 'Short weekday Monday',
      args: [],
    );
  }

  /// `Tue`
  String get studentAchievementWeekdayTue {
    return Intl.message(
      'Tue',
      name: 'studentAchievementWeekdayTue',
      desc: 'Short weekday Tuesday',
      args: [],
    );
  }

  /// `Wed`
  String get studentAchievementWeekdayWed {
    return Intl.message(
      'Wed',
      name: 'studentAchievementWeekdayWed',
      desc: 'Short weekday Wednesday',
      args: [],
    );
  }

  /// `Thu`
  String get studentAchievementWeekdayThu {
    return Intl.message(
      'Thu',
      name: 'studentAchievementWeekdayThu',
      desc: 'Short weekday Thursday',
      args: [],
    );
  }

  /// `Fri`
  String get studentAchievementWeekdayFri {
    return Intl.message(
      'Fri',
      name: 'studentAchievementWeekdayFri',
      desc: 'Short weekday Friday',
      args: [],
    );
  }

  /// `Sat`
  String get studentAchievementWeekdaySat {
    return Intl.message(
      'Sat',
      name: 'studentAchievementWeekdaySat',
      desc: 'Short weekday Saturday',
      args: [],
    );
  }

  /// `Sun`
  String get studentAchievementWeekdaySun {
    return Intl.message(
      'Sun',
      name: 'studentAchievementWeekdaySun',
      desc: 'Short weekday Sunday',
      args: [],
    );
  }

  /// `LEVEL {level}`
  String studentAchievementLevelBadge(int level) {
    return Intl.message(
      'LEVEL $level',
      name: 'studentAchievementLevelBadge',
      desc: 'Uppercase level chip',
      args: [level],
    );
  }

  /// `Level {level}`
  String studentAchievementLevelLabel(int level) {
    return Intl.message(
      'Level $level',
      name: 'studentAchievementLevelLabel',
      desc: 'Level label',
      args: [level],
    );
  }

  /// `Progress to level {level}`
  String studentAchievementLevelProgressTo(int level) {
    return Intl.message(
      'Progress to level $level',
      name: 'studentAchievementLevelProgressTo',
      desc: 'Progress bar caption towards next level',
      args: [level],
    );
  }

  /// `{percent}% of level {level} completed`
  String studentAchievementLevelProgressHint(int percent, int level) {
    return Intl.message(
      '$percent% of level $level completed',
      name: 'studentAchievementLevelProgressHint',
      desc: 'Percent progress within current level (backend level_progress)',
      args: [percent, level],
    );
  }

  /// `Current level goal completed!`
  String get studentAchievementLevelProgressComplete {
    return Intl.message(
      'Current level goal completed!',
      name: 'studentAchievementLevelProgressComplete',
      desc: 'Shown when level_progress is 100',
      args: [],
    );
  }

  /// `{xp} XP`
  String studentAchievementXpValue(String xp) {
    return Intl.message(
      '$xp XP',
      name: 'studentAchievementXpValue',
      desc: 'Total XP (total_points)',
      args: [xp],
    );
  }

  /// `{xp} XP earned`
  String studentAchievementXpEarned(String xp) {
    return Intl.message(
      '$xp XP earned',
      name: 'studentAchievementXpEarned',
      desc: 'Total XP earned',
      args: [xp],
    );
  }

  /// `{count, plural, =1{1 badge} other{{count} badges}}`
  String studentAchievementBadgeCount(int count) {
    return Intl.plural(
      count,
      one: '1 badge',
      other: '$count badges',
      name: 'studentAchievementBadgeCount',
      desc: 'Badge count',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 badge unlocked} other{{count} badges unlocked}}`
  String studentAchievementBadgesUnlocked(int count) {
    return Intl.plural(
      count,
      one: '1 badge unlocked',
      other: '$count badges unlocked',
      name: 'studentAchievementBadgesUnlocked',
      desc: 'Unlocked badge count on home card',
      args: [count],
    );
  }

  /// `{count, plural, =1{1-day learning streak} other{{count}-day learning streak}}`
  String studentAchievementStreakTitle(int count) {
    return Intl.plural(
      count,
      one: '1-day learning streak',
      other: '$count-day learning streak',
      name: 'studentAchievementStreakTitle',
      desc: 'Home weekly card streak title',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day} other{{count} days}}`
  String studentAchievementPodStreakValue(int count) {
    return Intl.plural(
      count,
      one: '1 day',
      other: '$count days',
      name: 'studentAchievementPodStreakValue',
      desc: 'Streak pod value',
      args: [count],
    );
  }

  /// `Streak`
  String get studentAchievementPodStreakLabel {
    return Intl.message(
      'Streak',
      name: 'studentAchievementPodStreakLabel',
      desc: 'Streak pod label',
      args: [],
    );
  }

  /// `{hours} h`
  String studentAchievementPodHoursValue(String hours) {
    return Intl.message(
      '$hours h',
      name: 'studentAchievementPodHoursValue',
      desc: 'Study hours pod value',
      args: [hours],
    );
  }

  /// `Study time`
  String get studentAchievementPodHoursLabel {
    return Intl.message(
      'Study time',
      name: 'studentAchievementPodHoursLabel',
      desc: 'Study hours pod label',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String studentAchievementPodLessonsValue(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'studentAchievementPodLessonsValue',
      desc: 'Completed lessons pod value',
      args: [count],
    );
  }

  /// `Completed`
  String get studentAchievementPodLessonsLabel {
    return Intl.message(
      'Completed',
      name: 'studentAchievementPodLessonsLabel',
      desc: 'Completed lessons pod label',
      args: [],
    );
  }

  /// `day streak`
  String get studentAchievementHeroStreakLabel {
    return Intl.message(
      'day streak',
      name: 'studentAchievementHeroStreakLabel',
      desc: 'Stats hero streak label',
      args: [],
    );
  }

  /// `courses completed`
  String get studentAchievementHeroCoursesLabel {
    return Intl.message(
      'courses completed',
      name: 'studentAchievementHeroCoursesLabel',
      desc: 'Stats hero completed courses label',
      args: [],
    );
  }

  /// `studied`
  String get studentAchievementHeroStudiedLabel {
    return Intl.message(
      'studied',
      name: 'studentAchievementHeroStudiedLabel',
      desc: 'Stats hero study hours label',
      args: [],
    );
  }

  /// `Level progress`
  String get studentAchievementLevelProgress {
    return Intl.message(
      'Level progress',
      name: 'studentAchievementLevelProgress',
      desc: 'Generic level progress caption',
      args: [],
    );
  }

  /// `CONTINUE LEARNING`
  String get studentAchievementContinueTag {
    return Intl.message(
      'CONTINUE LEARNING',
      name: 'studentAchievementContinueTag',
      desc: 'Continue learning card tag',
      args: [],
    );
  }

  /// `Your course`
  String get studentAchievementContinueCourseFallback {
    return Intl.message(
      'Your course',
      name: 'studentAchievementContinueCourseFallback',
      desc: 'Continue learning card when course title missing',
      args: [],
    );
  }

  /// `Lesson {number}`
  String studentAchievementContinueLesson(int number) {
    return Intl.message(
      'Lesson $number',
      name: 'studentAchievementContinueLesson',
      desc: 'Next lesson number on continue learning card',
      args: [number],
    );
  }

  /// `Issued certificates`
  String get studentCertificateSectionIssued {
    return Intl.message(
      'Issued certificates',
      name: 'studentCertificateSectionIssued',
      desc: 'Section header for issued certificates',
      args: [],
    );
  }

  /// `No certificates in this category yet`
  String get studentCertificateEmptyCategory {
    return Intl.message(
      'No certificates in this category yet',
      name: 'studentCertificateEmptyCategory',
      desc: 'Empty category state',
      args: [],
    );
  }

  /// `Course`
  String get studentCertificateCourseFallback {
    return Intl.message(
      'Course',
      name: 'studentCertificateCourseFallback',
      desc: 'Certificate course title missing',
      args: [],
    );
  }

  /// `{count, plural, =1{1 certificate issued} other{{count} certificates issued}}`
  String studentCertificateIssuedCount(int count) {
    return Intl.plural(
      count,
      one: '1 certificate issued',
      other: '$count certificates issued',
      name: 'studentCertificateIssuedCount',
      desc: 'Issued certificate count on hero banner',
      args: [count],
    );
  }

  /// `ACADEMIC CREDENTIALS`
  String get studentCertificateHeroOverline {
    return Intl.message(
      'ACADEMIC CREDENTIALS',
      name: 'studentCertificateHeroOverline',
      desc: 'Certificates hero overline',
      args: [],
    );
  }

  /// `Certificates & Diplomas`
  String get studentCertificateHeroTitle {
    return Intl.message(
      'Certificates & Diplomas',
      name: 'studentCertificateHeroTitle',
      desc: 'Certificates hero title',
      args: [],
    );
  }

  /// `Each certificate has a verifiable certificate number`
  String get studentCertificateHeroVerifyNote {
    return Intl.message(
      'Each certificate has a verifiable certificate number',
      name: 'studentCertificateHeroVerifyNote',
      desc: 'Certificates hero note',
      args: [],
    );
  }

  /// `COMPLETION CERTIFICATE`
  String get studentCertificateCardTag {
    return Intl.message(
      'COMPLETION CERTIFICATE',
      name: 'studentCertificateCardTag',
      desc: 'Certificate card tag',
      args: [],
    );
  }

  /// `VALID`
  String get studentCertificateValidBadge {
    return Intl.message(
      'VALID',
      name: 'studentCertificateValidBadge',
      desc: 'Certificate is_valid true badge',
      args: [],
    );
  }

  /// `NO LONGER VALID`
  String get studentCertificateInvalidBadge {
    return Intl.message(
      'NO LONGER VALID',
      name: 'studentCertificateInvalidBadge',
      desc: 'Certificate is_valid false badge',
      args: [],
    );
  }

  /// `Instructor: {name}`
  String studentCertificateInstructor(String name) {
    return Intl.message(
      'Instructor: $name',
      name: 'studentCertificateInstructor',
      desc: 'Certificate instructor line',
      args: [name],
    );
  }

  /// `Instructor profile`
  String get studentInstructorProfileTitle {
    return Intl.message(
      'Instructor profile',
      name: 'studentInstructorProfileTitle',
      desc: 'studentInstructorProfileTitle',
      args: [],
    );
  }

  /// `Instructor`
  String get studentInstructorFallbackName {
    return Intl.message(
      'Instructor',
      name: 'studentInstructorFallbackName',
      desc: 'studentInstructorFallbackName',
      args: [],
    );
  }

  /// `Verified`
  String get studentInstructorVerified {
    return Intl.message(
      'Verified',
      name: 'studentInstructorVerified',
      desc: 'studentInstructorVerified',
      args: [],
    );
  }

  /// `Joined {date}`
  String studentInstructorJoinedSince(String date) {
    return Intl.message(
      'Joined $date',
      name: 'studentInstructorJoinedSince',
      desc: 'studentInstructorJoinedSince',
      args: [date],
    );
  }

  /// `This instructor has hidden their personal information. You can still view their courses.`
  String get studentInstructorProfileHidden {
    return Intl.message(
      'This instructor has hidden their personal information. You can still view their courses.',
      name: 'studentInstructorProfileHidden',
      desc: 'studentInstructorProfileHidden',
      args: [],
    );
  }

  /// `Courses`
  String get studentInstructorStatCourses {
    return Intl.message(
      'Courses',
      name: 'studentInstructorStatCourses',
      desc: 'studentInstructorStatCourses',
      args: [],
    );
  }

  /// `Students`
  String get studentInstructorStatStudents {
    return Intl.message(
      'Students',
      name: 'studentInstructorStatStudents',
      desc: 'studentInstructorStatStudents',
      args: [],
    );
  }

  /// `Reviews`
  String get studentInstructorStatReviews {
    return Intl.message(
      'Reviews',
      name: 'studentInstructorStatReviews',
      desc: 'studentInstructorStatReviews',
      args: [],
    );
  }

  /// `Avg. rating`
  String get studentInstructorStatRating {
    return Intl.message(
      'Avg. rating',
      name: 'studentInstructorStatRating',
      desc: 'studentInstructorStatRating',
      args: [],
    );
  }

  /// `N/A`
  String get studentInstructorNoRating {
    return Intl.message(
      'N/A',
      name: 'studentInstructorNoRating',
      desc: 'studentInstructorNoRating',
      args: [],
    );
  }

  /// `About`
  String get studentInstructorAbout {
    return Intl.message(
      'About',
      name: 'studentInstructorAbout',
      desc: 'studentInstructorAbout',
      args: [],
    );
  }

  /// `Specialization`
  String get studentInstructorSpecialization {
    return Intl.message(
      'Specialization',
      name: 'studentInstructorSpecialization',
      desc: 'studentInstructorSpecialization',
      args: [],
    );
  }

  /// `Education`
  String get studentInstructorEducation {
    return Intl.message(
      'Education',
      name: 'studentInstructorEducation',
      desc: 'studentInstructorEducation',
      args: [],
    );
  }

  /// `Experience`
  String get studentInstructorExperience {
    return Intl.message(
      'Experience',
      name: 'studentInstructorExperience',
      desc: 'studentInstructorExperience',
      args: [],
    );
  }

  /// `{count, plural, =1{1 year of experience} other{{count} years of experience}}`
  String studentInstructorExperienceYears(int count) {
    return Intl.plural(
      count,
      one: '1 year of experience',
      other: '$count years of experience',
      name: 'studentInstructorExperienceYears',
      desc: 'studentInstructorExperienceYears',
      args: [count],
    );
  }

  /// `Department`
  String get studentInstructorDepartment {
    return Intl.message(
      'Department',
      name: 'studentInstructorDepartment',
      desc: 'studentInstructorDepartment',
      args: [],
    );
  }

  /// `Courses by {name}`
  String studentInstructorCoursesOf(String name) {
    return Intl.message(
      'Courses by $name',
      name: 'studentInstructorCoursesOf',
      desc: 'studentInstructorCoursesOf',
      args: [name],
    );
  }

  /// `Instructor's courses`
  String get studentInstructorCoursesTitle {
    return Intl.message(
      'Instructor\'s courses',
      name: 'studentInstructorCoursesTitle',
      desc: 'studentInstructorCoursesTitle',
      args: [],
    );
  }

  /// `See all`
  String get studentInstructorSeeAll {
    return Intl.message(
      'See all',
      name: 'studentInstructorSeeAll',
      desc: 'studentInstructorSeeAll',
      args: [],
    );
  }

  /// `This instructor has no published courses yet.`
  String get studentInstructorNoCourses {
    return Intl.message(
      'This instructor has no published courses yet.',
      name: 'studentInstructorNoCourses',
      desc: 'studentInstructorNoCourses',
      args: [],
    );
  }

  /// `Couldn't load the instructor profile`
  String get studentInstructorLoadFailed {
    return Intl.message(
      'Couldn\'t load the instructor profile',
      name: 'studentInstructorLoadFailed',
      desc: 'studentInstructorLoadFailed',
      args: [],
    );
  }

  /// `This instructor could not be found.`
  String get studentInstructorNotFound {
    return Intl.message(
      'This instructor could not be found.',
      name: 'studentInstructorNotFound',
      desc: 'studentInstructorNotFound',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String studentInstructorLessons(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'studentInstructorLessons',
      desc: 'studentInstructorLessons',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 course} other{{count} courses}}`
  String studentInstructorCourseCount(int count) {
    return Intl.plural(
      count,
      one: '1 course',
      other: '$count courses',
      name: 'studentInstructorCourseCount',
      desc: 'studentInstructorCourseCount',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 student} other{{count} students}}`
  String studentInstructorStudentCount(int count) {
    return Intl.plural(
      count,
      one: '1 student',
      other: '$count students',
      name: 'studentInstructorStudentCount',
      desc: 'studentInstructorStudentCount',
      args: [count],
    );
  }

  /// `{hours}h {minutes}m`
  String studentInstructorDurationHoursMinutes(int hours, int minutes) {
    return Intl.message(
      '${hours}h ${minutes}m',
      name: 'studentInstructorDurationHoursMinutes',
      desc: 'studentInstructorDurationHoursMinutes',
      args: [hours, minutes],
    );
  }

  /// `{minutes}m`
  String studentInstructorDurationMinutes(int minutes) {
    return Intl.message(
      '${minutes}m',
      name: 'studentInstructorDurationMinutes',
      desc: 'studentInstructorDurationMinutes',
      args: [minutes],
    );
  }

  /// `Free`
  String get studentInstructorFree {
    return Intl.message(
      'Free',
      name: 'studentInstructorFree',
      desc: 'studentInstructorFree',
      args: [],
    );
  }

  /// `{amount} ₫`
  String studentInstructorPrice(String amount) {
    return Intl.message(
      '$amount ₫',
      name: 'studentInstructorPrice',
      desc: 'studentInstructorPrice',
      args: [amount],
    );
  }

  /// `Beginner`
  String get studentInstructorLevelBeginner {
    return Intl.message(
      'Beginner',
      name: 'studentInstructorLevelBeginner',
      desc: 'studentInstructorLevelBeginner',
      args: [],
    );
  }

  /// `Intermediate`
  String get studentInstructorLevelIntermediate {
    return Intl.message(
      'Intermediate',
      name: 'studentInstructorLevelIntermediate',
      desc: 'studentInstructorLevelIntermediate',
      args: [],
    );
  }

  /// `Advanced`
  String get studentInstructorLevelAdvanced {
    return Intl.message(
      'Advanced',
      name: 'studentInstructorLevelAdvanced',
      desc: 'studentInstructorLevelAdvanced',
      args: [],
    );
  }

  /// `View instructor page`
  String get studentInstructorViewPage {
    return Intl.message(
      'View instructor page',
      name: 'studentInstructorViewPage',
      desc: 'studentInstructorViewPage',
      args: [],
    );
  }

  /// `Student reviews`
  String get studentInstructorReviewsTitle {
    return Intl.message(
      'Student reviews',
      name: 'studentInstructorReviewsTitle',
      desc: 'studentInstructorReviewsTitle',
      args: [],
    );
  }

  /// `No data yet. Reviews are shown on each course page.`
  String get studentInstructorReviewsNoData {
    return Intl.message(
      'No data yet. Reviews are shown on each course page.',
      name: 'studentInstructorReviewsNoData',
      desc: 'studentInstructorReviewsNoData',
      args: [],
    );
  }

  /// `{count, plural, =1{(1 review)} other{({count} reviews)}}`
  String studentInstructorReviewCount(int count) {
    return Intl.plural(
      count,
      one: '(1 review)',
      other: '($count reviews)',
      name: 'studentInstructorReviewCount',
      desc: 'studentInstructorReviewCount',
      args: [count],
    );
  }

  /// `Write down what you just learned...`
  String get studentNotesComposerHint {
    return Intl.message(
      'Write down what you just learned...',
      name: 'studentNotesComposerHint',
      desc: 'Lesson notes composer hint',
      args: [],
    );
  }

  /// `At {time}`
  String studentNotesAtTimestamp(String time) {
    return Intl.message(
      'At $time',
      name: 'studentNotesAtTimestamp',
      desc: 'Note will be attached to the current video time',
      args: [time],
    );
  }

  /// `Save note`
  String get studentNotesSaveButton {
    return Intl.message(
      'Save note',
      name: 'studentNotesSaveButton',
      desc: 'Save note button',
      args: [],
    );
  }

  /// `Saving...`
  String get studentNotesSaving {
    return Intl.message(
      'Saving...',
      name: 'studentNotesSaving',
      desc: 'Note is being saved',
      args: [],
    );
  }

  /// `Your notes ({count})`
  String studentNotesHeader(int count) {
    return Intl.message(
      'Your notes ($count)',
      name: 'studentNotesHeader',
      desc: 'Lesson notes list header',
      args: [count],
    );
  }

  /// `Synced with web`
  String get studentNotesSyncedBadge {
    return Intl.message(
      'Synced with web',
      name: 'studentNotesSyncedBadge',
      desc: 'Notes are stored on the server and shared with web',
      args: [],
    );
  }

  /// `No notes yet`
  String get studentNotesEmptyTitle {
    return Intl.message(
      'No notes yet',
      name: 'studentNotesEmptyTitle',
      desc: 'Lesson notes empty title',
      args: [],
    );
  }

  /// `Take notes to remember what you have learned!`
  String get studentNotesEmptyMessage {
    return Intl.message(
      'Take notes to remember what you have learned!',
      name: 'studentNotesEmptyMessage',
      desc: 'Lesson notes empty message',
      args: [],
    );
  }

  /// `Couldn't load your notes.`
  String get studentNotesLoadFailed {
    return Intl.message(
      'Couldn\'t load your notes.',
      name: 'studentNotesLoadFailed',
      desc: 'Lesson notes load error',
      args: [],
    );
  }

  /// `Note saved`
  String get studentNotesCreated {
    return Intl.message(
      'Note saved',
      name: 'studentNotesCreated',
      desc: 'Note created snackbar',
      args: [],
    );
  }

  /// `Note updated`
  String get studentNotesUpdated {
    return Intl.message(
      'Note updated',
      name: 'studentNotesUpdated',
      desc: 'Note updated snackbar',
      args: [],
    );
  }

  /// `Note deleted`
  String get studentNotesDeleted {
    return Intl.message(
      'Note deleted',
      name: 'studentNotesDeleted',
      desc: 'Note deleted snackbar',
      args: [],
    );
  }

  /// `Note copied to clipboard`
  String get studentNotesCopied {
    return Intl.message(
      'Note copied to clipboard',
      name: 'studentNotesCopied',
      desc: 'Note copied snackbar',
      args: [],
    );
  }

  /// `Copy note`
  String get studentNotesCopyTooltip {
    return Intl.message(
      'Copy note',
      name: 'studentNotesCopyTooltip',
      desc: 'Copy note tooltip',
      args: [],
    );
  }

  /// `Edit note`
  String get studentNotesEditTooltip {
    return Intl.message(
      'Edit note',
      name: 'studentNotesEditTooltip',
      desc: 'Edit note tooltip',
      args: [],
    );
  }

  /// `Delete note`
  String get studentNotesDeleteTooltip {
    return Intl.message(
      'Delete note',
      name: 'studentNotesDeleteTooltip',
      desc: 'Delete note tooltip',
      args: [],
    );
  }

  /// `Delete this note?`
  String get studentNotesDeleteConfirmTitle {
    return Intl.message(
      'Delete this note?',
      name: 'studentNotesDeleteConfirmTitle',
      desc: 'Delete note confirm title',
      args: [],
    );
  }

  /// `This note will be permanently deleted.`
  String get studentNotesDeleteConfirmMessage {
    return Intl.message(
      'This note will be permanently deleted.',
      name: 'studentNotesDeleteConfirmMessage',
      desc: 'Delete note confirm message',
      args: [],
    );
  }

  /// `Delete`
  String get studentNotesDeleteButton {
    return Intl.message(
      'Delete',
      name: 'studentNotesDeleteButton',
      desc: 'Delete note confirm button',
      args: [],
    );
  }

  /// `Enroll in this course to use notes.`
  String get studentNotesForbidden {
    return Intl.message(
      'Enroll in this course to use notes.',
      name: 'studentNotesForbidden',
      desc: 'Notes 403 error',
      args: [],
    );
  }

  /// `Couldn't save the note. Your text has been kept.`
  String get studentNotesSaveFailed {
    return Intl.message(
      'Couldn\'t save the note. Your text has been kept.',
      name: 'studentNotesSaveFailed',
      desc: 'Note create/update error',
      args: [],
    );
  }

  /// `Couldn't delete the note.`
  String get studentNotesDeleteFailed {
    return Intl.message(
      'Couldn\'t delete the note.',
      name: 'studentNotesDeleteFailed',
      desc: 'Note delete error',
      args: [],
    );
  }

  /// `Just now`
  String get studentNotesJustNow {
    return Intl.message(
      'Just now',
      name: 'studentNotesJustNow',
      desc: 'Relative time under 1 minute',
      args: [],
    );
  }

  /// `{count, plural, =1{1 minute ago} other{{count} minutes ago}}`
  String studentNotesMinutesAgo(int count) {
    return Intl.plural(
      count,
      one: '1 minute ago',
      other: '$count minutes ago',
      name: 'studentNotesMinutesAgo',
      desc: 'Relative time in minutes',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour ago} other{{count} hours ago}}`
  String studentNotesHoursAgo(int count) {
    return Intl.plural(
      count,
      one: '1 hour ago',
      other: '$count hours ago',
      name: 'studentNotesHoursAgo',
      desc: 'Relative time in hours',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day ago} other{{count} days ago}}`
  String studentNotesDaysAgo(int count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'studentNotesDaysAgo',
      desc: 'Relative time in days',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 review} other{{count} reviews}}`
  String studentReviewCount(int count) {
    return Intl.plural(
      count,
      one: '1 review',
      other: '$count reviews',
      name: 'studentReviewCount',
      desc: 'Course review total',
      args: [count],
    );
  }

  /// `This course has no reviews yet.`
  String get studentReviewEmpty {
    return Intl.message(
      'This course has no reviews yet.',
      name: 'studentReviewEmpty',
      desc: 'Course reviews empty',
      args: [],
    );
  }

  /// `Couldn't load reviews.`
  String get studentReviewLoadFailed {
    return Intl.message(
      'Couldn\'t load reviews.',
      name: 'studentReviewLoadFailed',
      desc: 'Course reviews load error',
      args: [],
    );
  }

  /// `Load more reviews`
  String get studentReviewLoadMore {
    return Intl.message(
      'Load more reviews',
      name: 'studentReviewLoadMore',
      desc: 'Load next page of reviews',
      args: [],
    );
  }

  /// `Write your review`
  String get studentReviewWriteTitle {
    return Intl.message(
      'Write your review',
      name: 'studentReviewWriteTitle',
      desc: 'Review form title (create)',
      args: [],
    );
  }

  /// `Edit your review`
  String get studentReviewEditTitle {
    return Intl.message(
      'Edit your review',
      name: 'studentReviewEditTitle',
      desc: 'Review form title (edit)',
      args: [],
    );
  }

  /// `Your review`
  String get studentReviewYourReview {
    return Intl.message(
      'Your review',
      name: 'studentReviewYourReview',
      desc: 'Label on the viewer\'s own review',
      args: [],
    );
  }

  /// `Share your thoughts about the course (optional)`
  String get studentReviewCommentHint {
    return Intl.message(
      'Share your thoughts about the course (optional)',
      name: 'studentReviewCommentHint',
      desc: 'Review comment hint',
      args: [],
    );
  }

  /// `Submit review`
  String get studentReviewSubmit {
    return Intl.message(
      'Submit review',
      name: 'studentReviewSubmit',
      desc: 'Create review button',
      args: [],
    );
  }

  /// `Update review`
  String get studentReviewUpdate {
    return Intl.message(
      'Update review',
      name: 'studentReviewUpdate',
      desc: 'Update review button',
      args: [],
    );
  }

  /// `Cancel`
  String get studentReviewCancel {
    return Intl.message(
      'Cancel',
      name: 'studentReviewCancel',
      desc: 'Cancel editing review',
      args: [],
    );
  }

  /// `Edit`
  String get studentReviewEdit {
    return Intl.message(
      'Edit',
      name: 'studentReviewEdit',
      desc: 'Edit own review',
      args: [],
    );
  }

  /// `Delete`
  String get studentReviewDelete {
    return Intl.message(
      'Delete',
      name: 'studentReviewDelete',
      desc: 'Delete own review',
      args: [],
    );
  }

  /// `Delete your review?`
  String get studentReviewDeleteConfirmTitle {
    return Intl.message(
      'Delete your review?',
      name: 'studentReviewDeleteConfirmTitle',
      desc: 'Delete review confirm title',
      args: [],
    );
  }

  /// `Your review will be removed from this course.`
  String get studentReviewDeleteConfirmMessage {
    return Intl.message(
      'Your review will be removed from this course.',
      name: 'studentReviewDeleteConfirmMessage',
      desc: 'Delete review confirm message',
      args: [],
    );
  }

  /// `{count, plural, =1{1 star} other{{count} stars}}`
  String studentReviewStarLabel(int count) {
    return Intl.plural(
      count,
      one: '1 star',
      other: '$count stars',
      name: 'studentReviewStarLabel',
      desc: 'Star rating semantics label',
      args: [count],
    );
  }

  /// `Pick a star rating to submit.`
  String get studentReviewRatingRequired {
    return Intl.message(
      'Pick a star rating to submit.',
      name: 'studentReviewRatingRequired',
      desc: 'Rating required hint',
      args: [],
    );
  }

  /// `Helpful ({count})`
  String studentReviewHelpful(int count) {
    return Intl.message(
      'Helpful ($count)',
      name: 'studentReviewHelpful',
      desc: 'Helpful reaction button',
      args: [count],
    );
  }

  /// `Learner`
  String get studentReviewAnonymous {
    return Intl.message(
      'Learner',
      name: 'studentReviewAnonymous',
      desc: 'Fallback reviewer name',
      args: [],
    );
  }

  /// `Review submitted. Thank you!`
  String get studentReviewCreated {
    return Intl.message(
      'Review submitted. Thank you!',
      name: 'studentReviewCreated',
      desc: 'Review created snackbar',
      args: [],
    );
  }

  /// `Review updated`
  String get studentReviewUpdated {
    return Intl.message(
      'Review updated',
      name: 'studentReviewUpdated',
      desc: 'Review updated snackbar',
      args: [],
    );
  }

  /// `Review deleted`
  String get studentReviewDeleted {
    return Intl.message(
      'Review deleted',
      name: 'studentReviewDeleted',
      desc: 'Review deleted snackbar',
      args: [],
    );
  }

  /// `Only enrolled learners who don't teach this course can review it.`
  String get studentReviewNotEnrolled {
    return Intl.message(
      'Only enrolled learners who don\'t teach this course can review it.',
      name: 'studentReviewNotEnrolled',
      desc: 'Review 403 error',
      args: [],
    );
  }

  /// `You have already reviewed this course.`
  String get studentReviewAlreadyReviewed {
    return Intl.message(
      'You have already reviewed this course.',
      name: 'studentReviewAlreadyReviewed',
      desc: 'Review 409 error',
      args: [],
    );
  }

  /// `This review no longer exists.`
  String get studentReviewNotFound {
    return Intl.message(
      'This review no longer exists.',
      name: 'studentReviewNotFound',
      desc: 'Review 404 error',
      args: [],
    );
  }

  /// `Something went wrong. Please try again.`
  String get studentReviewActionFailed {
    return Intl.message(
      'Something went wrong. Please try again.',
      name: 'studentReviewActionFailed',
      desc: 'Generic review action error',
      args: [],
    );
  }

  /// `Enroll in this course to write a review.`
  String get studentReviewEnrollToWrite {
    return Intl.message(
      'Enroll in this course to write a review.',
      name: 'studentReviewEnrollToWrite',
      desc: 'Hint for signed-in learners not enrolled',
      args: [],
    );
  }

  /// `SAMPLE VIDEO (DEMO)`
  String get studentNotesVideoDemoBadge {
    return Intl.message(
      'SAMPLE VIDEO (DEMO)',
      name: 'studentNotesVideoDemoBadge',
      desc:
          'Badge when the lesson video failed and a demo clip is shown (preview builds only)',
      args: [],
    );
  }

  /// `Notes can be at most {max} characters.`
  String studentNotesTooLong(int max) {
    return Intl.message(
      'Notes can be at most $max characters.',
      name: 'studentNotesTooLong',
      desc: 'Note content exceeds backend limit',
      args: [max],
    );
  }

  /// `{count}/{max}`
  String studentNotesCharCount(int count, int max) {
    return Intl.message(
      '$count/$max',
      name: 'studentNotesCharCount',
      desc: 'Note character counter',
      args: [count, max],
    );
  }

  /// `Could not open an email app. Please email {email}.`
  String studentHelpEmailOpenFailed(String email) {
    return Intl.message(
      'Could not open an email app. Please email $email.',
      name: 'studentHelpEmailOpenFailed',
      desc: 'Shown when no email app can handle mailto',
      args: [email],
    );
  }

  /// `My coins`
  String get studentCoinsTitle {
    return Intl.message(
      'My coins',
      name: 'studentCoinsTitle',
      desc: 'studentCoinsTitle',
      args: [],
    );
  }

  /// `Balance: {amount} coins`
  String studentCoinsBalance(String amount) {
    return Intl.message(
      'Balance: $amount coins',
      name: 'studentCoinsBalance',
      desc: 'studentCoinsBalance',
      args: [amount],
    );
  }

  /// `Transaction history`
  String get studentCoinsHistory {
    return Intl.message(
      'Transaction history',
      name: 'studentCoinsHistory',
      desc: 'studentCoinsHistory',
      args: [],
    );
  }

  /// `Coin transaction`
  String get studentCoinsTransaction {
    return Intl.message(
      'Coin transaction',
      name: 'studentCoinsTransaction',
      desc: 'studentCoinsTransaction',
      args: [],
    );
  }

  /// `No transactions yet`
  String get studentCoinsEmpty {
    return Intl.message(
      'No transactions yet',
      name: 'studentCoinsEmpty',
      desc: 'studentCoinsEmpty',
      args: [],
    );
  }

  /// `Coin rewards`
  String get studentCoinsRewards {
    return Intl.message(
      'Coin rewards',
      name: 'studentCoinsRewards',
      desc: 'studentCoinsRewards',
      args: [],
    );
  }

  /// `No rewards available`
  String get studentCoinsRewardsEmpty {
    return Intl.message(
      'No rewards available',
      name: 'studentCoinsRewardsEmpty',
      desc: 'studentCoinsRewardsEmpty',
      args: [],
    );
  }

  /// `{amount} coins`
  String studentCoinsCost(String amount) {
    return Intl.message(
      '$amount coins',
      name: 'studentCoinsCost',
      desc: 'studentCoinsCost',
      args: [amount],
    );
  }

  /// `Redeem`
  String get studentCoinsRedeem {
    return Intl.message(
      'Redeem',
      name: 'studentCoinsRedeem',
      desc: 'studentCoinsRedeem',
      args: [],
    );
  }

  /// `Redeem {title} for {amount} coins?`
  String studentCoinsConfirm(String title, String amount) {
    return Intl.message(
      'Redeem $title for $amount coins?',
      name: 'studentCoinsConfirm',
      desc: 'studentCoinsConfirm',
      args: [title, amount],
    );
  }

  /// `Cancel`
  String get studentCoinsCancel {
    return Intl.message(
      'Cancel',
      name: 'studentCoinsCancel',
      desc: 'studentCoinsCancel',
      args: [],
    );
  }

  /// `Reward redeemed. View it in My vouchers.`
  String get studentCoinsSuccess {
    return Intl.message(
      'Reward redeemed. View it in My vouchers.',
      name: 'studentCoinsSuccess',
      desc: 'studentCoinsSuccess',
      args: [],
    );
  }

  /// `Not enough coins`
  String get studentCoinsInsufficient {
    return Intl.message(
      'Not enough coins',
      name: 'studentCoinsInsufficient',
      desc: 'studentCoinsInsufficient',
      args: [],
    );
  }

  /// `Out of stock`
  String get studentCoinsOutOfStock {
    return Intl.message(
      'Out of stock',
      name: 'studentCoinsOutOfStock',
      desc: 'studentCoinsOutOfStock',
      args: [],
    );
  }

  /// `You already own this voucher`
  String get studentCoinsOwned {
    return Intl.message(
      'You already own this voucher',
      name: 'studentCoinsOwned',
      desc: 'studentCoinsOwned',
      args: [],
    );
  }

  /// `Reward unavailable`
  String get studentCoinsUnavailable {
    return Intl.message(
      'Reward unavailable',
      name: 'studentCoinsUnavailable',
      desc: 'studentCoinsUnavailable',
      args: [],
    );
  }

  /// `Load more`
  String get studentCoinsMore {
    return Intl.message(
      'Load more',
      name: 'studentCoinsMore',
      desc: 'studentCoinsMore',
      args: [],
    );
  }

  /// `My vouchers`
  String get studentVoucherTitle {
    return Intl.message(
      'My vouchers',
      name: 'studentVoucherTitle',
      desc: 'studentVoucherTitle',
      args: [],
    );
  }

  /// `No vouchers yet`
  String get studentVoucherEmpty {
    return Intl.message(
      'No vouchers yet',
      name: 'studentVoucherEmpty',
      desc: 'studentVoucherEmpty',
      args: [],
    );
  }

  /// `Use when buying courses on the web.`
  String get studentVoucherWeb {
    return Intl.message(
      'Use when buying courses on the web.',
      name: 'studentVoucherWeb',
      desc: 'studentVoucherWeb',
      args: [],
    );
  }

  /// `Eligible to use`
  String get studentVoucherActive {
    return Intl.message(
      'Eligible to use',
      name: 'studentVoucherActive',
      desc: 'studentVoucherActive',
      args: [],
    );
  }

  /// `Inactive`
  String get studentVoucherInactive {
    return Intl.message(
      'Inactive',
      name: 'studentVoucherInactive',
      desc: 'studentVoucherInactive',
      args: [],
    );
  }

  /// `Expired`
  String get studentVoucherExpired {
    return Intl.message(
      'Expired',
      name: 'studentVoucherExpired',
      desc: 'studentVoucherExpired',
      args: [],
    );
  }

  /// `Currently unavailable`
  String get studentVoucherUnavailable {
    return Intl.message(
      'Currently unavailable',
      name: 'studentVoucherUnavailable',
      desc: 'studentVoucherUnavailable',
      args: [],
    );
  }

  /// `Personal usage history is unavailable. Eligibility is checked by the server.`
  String get studentVoucherUsageNote {
    return Intl.message(
      'Personal usage history is unavailable. Eligibility is checked by the server.',
      name: 'studentVoucherUsageNote',
      desc: 'studentVoucherUsageNote',
      args: [],
    );
  }

  /// `{amount} off`
  String studentVoucherDiscount(String amount) {
    return Intl.message(
      '$amount off',
      name: 'studentVoucherDiscount',
      desc: 'studentVoucherDiscount',
      args: [amount],
    );
  }

  /// `{amount} points`
  String studentVoucherPoints(String amount) {
    return Intl.message(
      '$amount points',
      name: 'studentVoucherPoints',
      desc: 'studentVoucherPoints',
      args: [amount],
    );
  }

  /// `Discount information unavailable`
  String get studentVoucherNoData {
    return Intl.message(
      'Discount information unavailable',
      name: 'studentVoucherNoData',
      desc: 'studentVoucherNoData',
      args: [],
    );
  }

  /// `Expires: {date}`
  String studentVoucherExpiry(String date) {
    return Intl.message(
      'Expires: $date',
      name: 'studentVoucherExpiry',
      desc: 'studentVoucherExpiry',
      args: [date],
    );
  }

  /// `No expiry date`
  String get studentVoucherNoExpiry {
    return Intl.message(
      'No expiry date',
      name: 'studentVoucherNoExpiry',
      desc: 'studentVoucherNoExpiry',
      args: [],
    );
  }

  /// `Copy code`
  String get studentVoucherCopy {
    return Intl.message(
      'Copy code',
      name: 'studentVoucherCopy',
      desc: 'studentVoucherCopy',
      args: [],
    );
  }

  /// `Code copied`
  String get studentVoucherCopied {
    return Intl.message(
      'Code copied',
      name: 'studentVoucherCopied',
      desc: 'studentVoucherCopied',
      args: [],
    );
  }

  /// `Could not copy. Select the code to copy manually.`
  String get studentVoucherCopyFailed {
    return Intl.message(
      'Could not copy. Select the code to copy manually.',
      name: 'studentVoucherCopyFailed',
      desc: 'studentVoucherCopyFailed',
      args: [],
    );
  }

  /// `Leaderboard`
  String get studentLeaderboardTitle {
    return Intl.message(
      'Leaderboard',
      name: 'studentLeaderboardTitle',
      desc: 'studentLeaderboardTitle',
      args: [],
    );
  }

  /// `Scope`
  String get studentLeaderboardScope {
    return Intl.message(
      'Scope',
      name: 'studentLeaderboardScope',
      desc: 'studentLeaderboardScope',
      args: [],
    );
  }

  /// `All students`
  String get studentLeaderboardGlobal {
    return Intl.message(
      'All students',
      name: 'studentLeaderboardGlobal',
      desc: 'studentLeaderboardGlobal',
      args: [],
    );
  }

  /// `Week`
  String get studentLeaderboardWeekly {
    return Intl.message(
      'Week',
      name: 'studentLeaderboardWeekly',
      desc: 'studentLeaderboardWeekly',
      args: [],
    );
  }

  /// `Month`
  String get studentLeaderboardMonthly {
    return Intl.message(
      'Month',
      name: 'studentLeaderboardMonthly',
      desc: 'studentLeaderboardMonthly',
      args: [],
    );
  }

  /// `All time`
  String get studentLeaderboardAllTime {
    return Intl.message(
      'All time',
      name: 'studentLeaderboardAllTime',
      desc: 'studentLeaderboardAllTime',
      args: [],
    );
  }

  /// `My rank`
  String get studentLeaderboardMyRank {
    return Intl.message(
      'My rank',
      name: 'studentLeaderboardMyRank',
      desc: 'studentLeaderboardMyRank',
      args: [],
    );
  }

  /// `No rank data for this period.`
  String get studentLeaderboardUnranked {
    return Intl.message(
      'No rank data for this period.',
      name: 'studentLeaderboardUnranked',
      desc: 'studentLeaderboardUnranked',
      args: [],
    );
  }

  /// `Your rank is unavailable in the top 100 for this class.`
  String get studentLeaderboardClassUnranked {
    return Intl.message(
      'Your rank is unavailable in the top 100 for this class.',
      name: 'studentLeaderboardClassUnranked',
      desc: 'studentLeaderboardClassUnranked',
      args: [],
    );
  }

  /// `No learners on this leaderboard yet.`
  String get studentLeaderboardEmpty {
    return Intl.message(
      'No learners on this leaderboard yet.',
      name: 'studentLeaderboardEmpty',
      desc: 'studentLeaderboardEmpty',
      args: [],
    );
  }

  /// `Anonymous learner`
  String get studentLeaderboardAnonymous {
    return Intl.message(
      'Anonymous learner',
      name: 'studentLeaderboardAnonymous',
      desc: 'studentLeaderboardAnonymous',
      args: [],
    );
  }

  /// `Showing up to 100 learners.`
  String get studentLeaderboardTopLimit {
    return Intl.message(
      'Showing up to 100 learners.',
      name: 'studentLeaderboardTopLimit',
      desc: 'studentLeaderboardTopLimit',
      args: [],
    );
  }

  /// `Could not load class choices.`
  String get studentLeaderboardClassesError {
    return Intl.message(
      'Could not load class choices.',
      name: 'studentLeaderboardClassesError',
      desc: 'studentLeaderboardClassesError',
      args: [],
    );
  }

  /// `Could not load your rank.`
  String get studentLeaderboardMyRankError {
    return Intl.message(
      'Could not load your rank.',
      name: 'studentLeaderboardMyRankError',
      desc: 'studentLeaderboardMyRankError',
      args: [],
    );
  }

  /// `This leaderboard is unavailable or you no longer have access.`
  String get studentLeaderboardUnavailable {
    return Intl.message(
      'This leaderboard is unavailable or you no longer have access.',
      name: 'studentLeaderboardUnavailable',
      desc: 'studentLeaderboardUnavailable',
      args: [],
    );
  }

  /// `{points, plural, =1{1 point} other{{points} points}}`
  String studentLeaderboardPoints(int points) {
    return Intl.plural(
      points,
      one: '1 point',
      other: '$points points',
      name: 'studentLeaderboardPoints',
      desc: 'studentLeaderboardPoints',
      args: [points],
    );
  }

  /// `Rank {rank}`
  String studentLeaderboardRank(int rank) {
    return Intl.message(
      'Rank $rank',
      name: 'studentLeaderboardRank',
      desc: 'studentLeaderboardRank',
      args: [rank],
    );
  }

  /// `{points, plural, =1{1 point} other{{points} points}}`
  String studentLeaderboardPointsCount(int points) {
    return Intl.plural(
      points,
      one: '1 point',
      other: '$points points',
      name: 'studentLeaderboardPointsCount',
      desc: 'studentLeaderboardPointsCount',
      args: [points],
    );
  }

  /// `Public profile`
  String get studentPublicProfileTitle {
    return Intl.message(
      'Public profile',
      name: 'studentPublicProfileTitle',
      desc: 'studentPublicProfileTitle',
      args: [],
    );
  }

  /// `This profile is private.`
  String get studentPublicProfilePrivate {
    return Intl.message(
      'This profile is private.',
      name: 'studentPublicProfilePrivate',
      desc: 'studentPublicProfilePrivate',
      args: [],
    );
  }

  /// `Profile not found.`
  String get studentPublicProfileNotFound {
    return Intl.message(
      'Profile not found.',
      name: 'studentPublicProfileNotFound',
      desc: 'studentPublicProfileNotFound',
      args: [],
    );
  }

  /// `Joined: {date}`
  String studentPublicProfileJoined(String date) {
    return Intl.message(
      'Joined: $date',
      name: 'studentPublicProfileJoined',
      desc: 'studentPublicProfileJoined',
      args: [date],
    );
  }

  /// `Level`
  String get studentPublicProfileLevel {
    return Intl.message(
      'Level',
      name: 'studentPublicProfileLevel',
      desc: 'studentPublicProfileLevel',
      args: [],
    );
  }

  /// `Points`
  String get studentPublicProfilePoints {
    return Intl.message(
      'Points',
      name: 'studentPublicProfilePoints',
      desc: 'studentPublicProfilePoints',
      args: [],
    );
  }

  /// `Daily streak`
  String get studentPublicProfileStreak {
    return Intl.message(
      'Daily streak',
      name: 'studentPublicProfileStreak',
      desc: 'studentPublicProfileStreak',
      args: [],
    );
  }

  /// `Courses completed`
  String get studentPublicProfileCourseCount {
    return Intl.message(
      'Courses completed',
      name: 'studentPublicProfileCourseCount',
      desc: 'studentPublicProfileCourseCount',
      args: [],
    );
  }

  /// `Featured achievements`
  String get studentPublicProfileAchievements {
    return Intl.message(
      'Featured achievements',
      name: 'studentPublicProfileAchievements',
      desc: 'studentPublicProfileAchievements',
      args: [],
    );
  }

  /// `Completed courses`
  String get studentPublicProfileCourses {
    return Intl.message(
      'Completed courses',
      name: 'studentPublicProfileCourses',
      desc: 'studentPublicProfileCourses',
      args: [],
    );
  }

  /// `Learning activity`
  String get studentPublicProfileActivity {
    return Intl.message(
      'Learning activity',
      name: 'studentPublicProfileActivity',
      desc: 'studentPublicProfileActivity',
      args: [],
    );
  }

  /// `{count, plural, =1{1 activity} other{{count} activities}}`
  String studentPublicProfileActivityCount(int count) {
    return Intl.plural(
      count,
      one: '1 activity',
      other: '$count activities',
      name: 'studentPublicProfileActivityCount',
      desc: 'studentPublicProfileActivityCount',
      args: [count],
    );
  }

  /// `No data yet.`
  String get studentPublicProfileEmpty {
    return Intl.message(
      'No data yet.',
      name: 'studentPublicProfileEmpty',
      desc: 'studentPublicProfileEmpty',
      args: [],
    );
  }

  /// `Verify certificate`
  String get studentCertVerifyTitle {
    return Intl.message(
      'Verify certificate',
      name: 'studentCertVerifyTitle',
      desc: 'studentCertVerifyTitle',
      args: [],
    );
  }

  /// `Certificate number`
  String get studentCertVerifyNumber {
    return Intl.message(
      'Certificate number',
      name: 'studentCertVerifyNumber',
      desc: 'studentCertVerifyNumber',
      args: [],
    );
  }

  /// `Verify`
  String get studentCertVerifySubmit {
    return Intl.message(
      'Verify',
      name: 'studentCertVerifySubmit',
      desc: 'studentCertVerifySubmit',
      args: [],
    );
  }

  /// `Enter a certificate number.`
  String get studentCertVerifyRequired {
    return Intl.message(
      'Enter a certificate number.',
      name: 'studentCertVerifyRequired',
      desc: 'studentCertVerifyRequired',
      args: [],
    );
  }

  /// `Valid certificate`
  String get studentCertVerifyValid {
    return Intl.message(
      'Valid certificate',
      name: 'studentCertVerifyValid',
      desc: 'studentCertVerifyValid',
      args: [],
    );
  }

  /// `Invalid certificate or certificate not found.`
  String get studentCertVerifyInvalid {
    return Intl.message(
      'Invalid certificate or certificate not found.',
      name: 'studentCertVerifyInvalid',
      desc: 'studentCertVerifyInvalid',
      args: [],
    );
  }

  /// `This certificate has been revoked.`
  String get studentCertVerifyRevoked {
    return Intl.message(
      'This certificate has been revoked.',
      name: 'studentCertVerifyRevoked',
      desc: 'studentCertVerifyRevoked',
      args: [],
    );
  }

  /// `Learner`
  String get studentCertVerifyName {
    return Intl.message(
      'Learner',
      name: 'studentCertVerifyName',
      desc: 'studentCertVerifyName',
      args: [],
    );
  }

  /// `Course`
  String get studentCertVerifyCourse {
    return Intl.message(
      'Course',
      name: 'studentCertVerifyCourse',
      desc: 'studentCertVerifyCourse',
      args: [],
    );
  }

  /// `Issued on: {date}`
  String studentCertVerifyIssued(String date) {
    return Intl.message(
      'Issued on: $date',
      name: 'studentCertVerifyIssued',
      desc: 'studentCertVerifyIssued',
      args: [date],
    );
  }

  /// `Discussion forum`
  String get studentDiscussionForumTitle {
    return Intl.message(
      'Discussion forum',
      name: 'studentDiscussionForumTitle',
      desc: 'Forum screen title',
      args: [],
    );
  }

  /// `Discussion`
  String get studentDiscussionDetailTitle {
    return Intl.message(
      'Discussion',
      name: 'studentDiscussionDetailTitle',
      desc: 'Discussion detail screen title',
      args: [],
    );
  }

  /// `Q&A`
  String get studentDiscussionLessonTab {
    return Intl.message(
      'Q&A',
      name: 'studentDiscussionLessonTab',
      desc: 'Lesson Q&A tab label',
      args: [],
    );
  }

  /// `All`
  String get studentDiscussionCategoryAll {
    return Intl.message(
      'All',
      name: 'studentDiscussionCategoryAll',
      desc: 'Forum filter: all categories',
      args: [],
    );
  }

  /// `Programming`
  String get studentDiscussionCategoryProgramming {
    return Intl.message(
      'Programming',
      name: 'studentDiscussionCategoryProgramming',
      desc: 'Forum category',
      args: [],
    );
  }

  /// `Design`
  String get studentDiscussionCategoryDesign {
    return Intl.message(
      'Design',
      name: 'studentDiscussionCategoryDesign',
      desc: 'Forum category',
      args: [],
    );
  }

  /// `Learning tips`
  String get studentDiscussionCategoryLearningTips {
    return Intl.message(
      'Learning tips',
      name: 'studentDiscussionCategoryLearningTips',
      desc: 'Forum category',
      args: [],
    );
  }

  /// `Projects`
  String get studentDiscussionCategoryProject {
    return Intl.message(
      'Projects',
      name: 'studentDiscussionCategoryProject',
      desc: 'Forum category',
      args: [],
    );
  }

  /// `Q&A`
  String get studentDiscussionCategoryQna {
    return Intl.message(
      'Q&A',
      name: 'studentDiscussionCategoryQna',
      desc: 'Forum category',
      args: [],
    );
  }

  /// `General`
  String get studentDiscussionCategoryGeneral {
    return Intl.message(
      'General',
      name: 'studentDiscussionCategoryGeneral',
      desc: 'Forum category for unknown/general',
      args: [],
    );
  }

  /// `No posts yet.`
  String get studentDiscussionForumEmpty {
    return Intl.message(
      'No posts yet.',
      name: 'studentDiscussionForumEmpty',
      desc: 'Forum empty state',
      args: [],
    );
  }

  /// `No questions for this lesson yet. Ask the first one!`
  String get studentDiscussionLessonEmpty {
    return Intl.message(
      'No questions for this lesson yet. Ask the first one!',
      name: 'studentDiscussionLessonEmpty',
      desc: 'Lesson Q&A empty state',
      args: [],
    );
  }

  /// `New post`
  String get studentDiscussionNewPost {
    return Intl.message(
      'New post',
      name: 'studentDiscussionNewPost',
      desc: 'Create forum post button/title',
      args: [],
    );
  }

  /// `Ask a question`
  String get studentDiscussionAskQuestion {
    return Intl.message(
      'Ask a question',
      name: 'studentDiscussionAskQuestion',
      desc: 'Ask lesson question button/title',
      args: [],
    );
  }

  /// `Title`
  String get studentDiscussionTitleLabel {
    return Intl.message(
      'Title',
      name: 'studentDiscussionTitleLabel',
      desc: 'Post title field',
      args: [],
    );
  }

  /// `Content`
  String get studentDiscussionContentLabel {
    return Intl.message(
      'Content',
      name: 'studentDiscussionContentLabel',
      desc: 'Post content field',
      args: [],
    );
  }

  /// `Category`
  String get studentDiscussionCategoryLabel {
    return Intl.message(
      'Category',
      name: 'studentDiscussionCategoryLabel',
      desc: 'Post category field',
      args: [],
    );
  }

  /// `Title must be at least {min} characters`
  String studentDiscussionTitleTooShort(int min) {
    return Intl.message(
      'Title must be at least $min characters',
      name: 'studentDiscussionTitleTooShort',
      desc: 'Title min length validation',
      args: [min],
    );
  }

  /// `Title must be at most {max} characters`
  String studentDiscussionTitleTooLong(int max) {
    return Intl.message(
      'Title must be at most $max characters',
      name: 'studentDiscussionTitleTooLong',
      desc: 'Title max length validation',
      args: [max],
    );
  }

  /// `Please enter content`
  String get studentDiscussionContentRequired {
    return Intl.message(
      'Please enter content',
      name: 'studentDiscussionContentRequired',
      desc: 'Content required validation',
      args: [],
    );
  }

  /// `Post`
  String get studentDiscussionSubmit {
    return Intl.message(
      'Post',
      name: 'studentDiscussionSubmit',
      desc: 'Submit post button',
      args: [],
    );
  }

  /// `Posted`
  String get studentDiscussionPosted {
    return Intl.message(
      'Posted',
      name: 'studentDiscussionPosted',
      desc: 'Post created snackbar',
      args: [],
    );
  }

  /// `Could not post. Please try again.`
  String get studentDiscussionSubmitFailed {
    return Intl.message(
      'Could not post. Please try again.',
      name: 'studentDiscussionSubmitFailed',
      desc: 'Create post failed',
      args: [],
    );
  }

  /// `{count, plural, =1{1 comment} other{{count} comments}}`
  String studentDiscussionReplyCount(int count) {
    return Intl.plural(
      count,
      one: '1 comment',
      other: '$count comments',
      name: 'studentDiscussionReplyCount',
      desc: 'Reply count',
      args: [count],
    );
  }

  /// `Mark as helpful`
  String get studentDiscussionUpvote {
    return Intl.message(
      'Mark as helpful',
      name: 'studentDiscussionUpvote',
      desc: 'Upvote button semantics',
      args: [],
    );
  }

  /// `Remove helpful mark`
  String get studentDiscussionRemoveUpvote {
    return Intl.message(
      'Remove helpful mark',
      name: 'studentDiscussionRemoveUpvote',
      desc: 'Remove upvote semantics',
      args: [],
    );
  }

  /// `User`
  String get studentDiscussionAuthorUnknown {
    return Intl.message(
      'User',
      name: 'studentDiscussionAuthorUnknown',
      desc: 'Author fallback when name missing',
      args: [],
    );
  }

  /// `Comments ({count})`
  String studentDiscussionCommentsTitle(int count) {
    return Intl.message(
      'Comments ($count)',
      name: 'studentDiscussionCommentsTitle',
      desc: 'Comments header',
      args: [count],
    );
  }

  /// `No comments yet.`
  String get studentDiscussionCommentsEmpty {
    return Intl.message(
      'No comments yet.',
      name: 'studentDiscussionCommentsEmpty',
      desc: 'No comments',
      args: [],
    );
  }

  /// `Write a comment...`
  String get studentDiscussionCommentHint {
    return Intl.message(
      'Write a comment...',
      name: 'studentDiscussionCommentHint',
      desc: 'Comment input hint',
      args: [],
    );
  }

  /// `Send comment`
  String get studentDiscussionCommentSend {
    return Intl.message(
      'Send comment',
      name: 'studentDiscussionCommentSend',
      desc: 'Send comment button',
      args: [],
    );
  }

  /// `Could not send the comment. Please try again.`
  String get studentDiscussionCommentFailed {
    return Intl.message(
      'Could not send the comment. Please try again.',
      name: 'studentDiscussionCommentFailed',
      desc: 'Comment failed',
      args: [],
    );
  }

  /// `Delete`
  String get studentDiscussionDelete {
    return Intl.message(
      'Delete',
      name: 'studentDiscussionDelete',
      desc: 'Delete button',
      args: [],
    );
  }

  /// `Delete this post?`
  String get studentDiscussionDeletePostTitle {
    return Intl.message(
      'Delete this post?',
      name: 'studentDiscussionDeletePostTitle',
      desc: 'Delete post confirm title',
      args: [],
    );
  }

  /// `The post and its comments will be removed. This cannot be undone.`
  String get studentDiscussionDeletePostMessage {
    return Intl.message(
      'The post and its comments will be removed. This cannot be undone.',
      name: 'studentDiscussionDeletePostMessage',
      desc: 'Delete post confirm message',
      args: [],
    );
  }

  /// `Delete this comment?`
  String get studentDiscussionDeleteCommentTitle {
    return Intl.message(
      'Delete this comment?',
      name: 'studentDiscussionDeleteCommentTitle',
      desc: 'Delete comment confirm title',
      args: [],
    );
  }

  /// `This cannot be undone.`
  String get studentDiscussionDeleteCommentMessage {
    return Intl.message(
      'This cannot be undone.',
      name: 'studentDiscussionDeleteCommentMessage',
      desc: 'Delete comment confirm message',
      args: [],
    );
  }

  /// `Deleted`
  String get studentDiscussionDeleted {
    return Intl.message(
      'Deleted',
      name: 'studentDiscussionDeleted',
      desc: 'Deleted snackbar',
      args: [],
    );
  }

  /// `You don't have permission to do this.`
  String get studentDiscussionForbidden {
    return Intl.message(
      'You don\'t have permission to do this.',
      name: 'studentDiscussionForbidden',
      desc: '403 generic',
      args: [],
    );
  }

  /// `Enroll in the course to view and ask questions.`
  String get studentDiscussionNotEnrolled {
    return Intl.message(
      'Enroll in the course to view and ask questions.',
      name: 'studentDiscussionNotEnrolled',
      desc: 'Lesson Q&A 403',
      args: [],
    );
  }

  /// `This post doesn't exist or has been removed.`
  String get studentDiscussionNotFound {
    return Intl.message(
      'This post doesn\'t exist or has been removed.',
      name: 'studentDiscussionNotFound',
      desc: 'Post 404',
      args: [],
    );
  }

  /// `Lesson not found.`
  String get studentDiscussionLessonNotFound {
    return Intl.message(
      'Lesson not found.',
      name: 'studentDiscussionLessonNotFound',
      desc: 'Lesson 404',
      args: [],
    );
  }

  /// `Load more`
  String get studentDiscussionLoadMore {
    return Intl.message(
      'Load more',
      name: 'studentDiscussionLoadMore',
      desc: 'Load more button',
      args: [],
    );
  }

  /// `Could not load more.`
  String get studentDiscussionLoadMoreFailed {
    return Intl.message(
      'Could not load more.',
      name: 'studentDiscussionLoadMoreFailed',
      desc: 'Load more failed',
      args: [],
    );
  }

  /// `Could not update. Please try again.`
  String get studentDiscussionActionFailed {
    return Intl.message(
      'Could not update. Please try again.',
      name: 'studentDiscussionActionFailed',
      desc: 'Vote/delete failed',
      args: [],
    );
  }

  /// `Could not refresh; showing previous data.`
  String get studentDiscussionRefreshFailed {
    return Intl.message(
      'Could not refresh; showing previous data.',
      name: 'studentDiscussionRefreshFailed',
      desc: 'Refresh failed with stale data',
      args: [],
    );
  }

  /// `View discussion`
  String get studentDiscussionOpenDetail {
    return Intl.message(
      'View discussion',
      name: 'studentDiscussionOpenDetail',
      desc: 'Open discussion semantics',
      args: [],
    );
  }

  /// `Your previous redemption is still processing. Try again shortly.`
  String get studentCoinsPending {
    return Intl.message(
      'Your previous redemption is still processing. Try again shortly.',
      name: 'studentCoinsPending',
      desc: 'studentCoinsPending',
      args: [],
    );
  }

  /// `Live class`
  String get studentLiveRoomTitle {
    return Intl.message(
      'Live class',
      name: 'studentLiveRoomTitle',
      desc: 'Live room app bar title fallback',
      args: [],
    );
  }

  /// `Joining the class…`
  String get studentLiveLoading {
    return Intl.message(
      'Joining the class…',
      name: 'studentLiveLoading',
      desc: 'Fetching live token',
      args: [],
    );
  }

  /// `Connecting to the classroom…`
  String get studentLiveConnecting {
    return Intl.message(
      'Connecting to the classroom…',
      name: 'studentLiveConnecting',
      desc: 'LiveKit connecting',
      args: [],
    );
  }

  /// `Connection lost, reconnecting…`
  String get studentLiveReconnecting {
    return Intl.message(
      'Connection lost, reconnecting…',
      name: 'studentLiveReconnecting',
      desc: 'LiveKit reconnecting banner',
      args: [],
    );
  }

  /// `You were disconnected from the classroom.`
  String get studentLiveDisconnected {
    return Intl.message(
      'You were disconnected from the classroom.',
      name: 'studentLiveDisconnected',
      desc: 'LiveKit disconnected by network',
      args: [],
    );
  }

  /// `Reconnect`
  String get studentLiveReconnectButton {
    return Intl.message(
      'Reconnect',
      name: 'studentLiveReconnectButton',
      desc: 'Rejoin live room',
      args: [],
    );
  }

  /// `The teacher hasn't turned on the camera or shared the screen yet.`
  String get studentLiveWaitingTeacher {
    return Intl.message(
      'The teacher hasn\'t turned on the camera or shared the screen yet.',
      name: 'studentLiveWaitingTeacher',
      desc: 'No remote video',
      args: [],
    );
  }

  /// `You can hear the teacher's audio`
  String get studentLiveAudioActive {
    return Intl.message(
      'You can hear the teacher\'s audio',
      name: 'studentLiveAudioActive',
      desc: 'Remote audio indicator',
      args: [],
    );
  }

  /// `{name} · Screen`
  String studentLiveScreenShareLabel(String name) {
    return Intl.message(
      '$name · Screen',
      name: 'studentLiveScreenShareLabel',
      desc: 'Label for screen share tile',
      args: [name],
    );
  }

  /// `You are watching and listening. Your mic and camera stay off.`
  String get studentLiveViewOnlyHint {
    return Intl.message(
      'You are watching and listening. Your mic and camera stay off.',
      name: 'studentLiveViewOnlyHint',
      desc: 'Student view-only hint',
      args: [],
    );
  }

  /// `{count, plural, =1{1 other person in the room} other{{count} other people in the room}}`
  String studentLiveParticipantCount(int count) {
    return Intl.plural(
      count,
      one: '1 other person in the room',
      other: '$count other people in the room',
      name: 'studentLiveParticipantCount',
      desc: 'Remote participant count',
      args: [count],
    );
  }

  /// `Leave class`
  String get studentLiveLeaveButton {
    return Intl.message(
      'Leave class',
      name: 'studentLiveLeaveButton',
      desc: 'Leave live room',
      args: [],
    );
  }

  /// `Go back`
  String get studentLiveBackButton {
    return Intl.message(
      'Go back',
      name: 'studentLiveBackButton',
      desc: 'Back from live error',
      args: [],
    );
  }

  /// `The class hasn't started yet. Come back when the teacher starts it.`
  String get studentLiveErrorNotStarted {
    return Intl.message(
      'The class hasn\'t started yet. Come back when the teacher starts it.',
      name: 'studentLiveErrorNotStarted',
      desc: 'Join before live',
      args: [],
    );
  }

  /// `This class has ended.`
  String get studentLiveErrorEnded {
    return Intl.message(
      'This class has ended.',
      name: 'studentLiveErrorEnded',
      desc: 'Session ended',
      args: [],
    );
  }

  /// `You are not in the class for this session.`
  String get studentLiveErrorNotMember {
    return Intl.message(
      'You are not in the class for this session.',
      name: 'studentLiveErrorNotMember',
      desc: '403 NOT_SESSION_MEMBER',
      args: [],
    );
  }

  /// `The teacher removed you from this class.`
  String get studentLiveErrorKicked {
    return Intl.message(
      'The teacher removed you from this class.',
      name: 'studentLiveErrorKicked',
      desc: '403 KICKED or removed',
      args: [],
    );
  }

  /// `The classroom is full. Please try again later.`
  String get studentLiveErrorFull {
    return Intl.message(
      'The classroom is full. Please try again later.',
      name: 'studentLiveErrorFull',
      desc: 'Session full',
      args: [],
    );
  }

  /// `This class could not be found.`
  String get studentLiveErrorNotFound {
    return Intl.message(
      'This class could not be found.',
      name: 'studentLiveErrorNotFound',
      desc: '404 session',
      args: [],
    );
  }

  /// `Live classes are not available right now. Please try again later.`
  String get studentLiveErrorUnavailable {
    return Intl.message(
      'Live classes are not available right now. Please try again later.',
      name: 'studentLiveErrorUnavailable',
      desc: '503 ERR_LIVE_UNAVAILABLE',
      args: [],
    );
  }

  /// `Couldn't connect to the classroom. Check your network and try again.`
  String get studentLiveErrorConnectFailed {
    return Intl.message(
      'Couldn\'t connect to the classroom. Check your network and try again.',
      name: 'studentLiveErrorConnectFailed',
      desc: 'LiveKit connect failed',
      args: [],
    );
  }

  /// `You joined this class on another device.`
  String get studentLiveErrorDuplicate {
    return Intl.message(
      'You joined this class on another device.',
      name: 'studentLiveErrorDuplicate',
      desc: 'Duplicate identity',
      args: [],
    );
  }

  /// `Join live class`
  String get studentLiveJoinButton {
    return Intl.message(
      'Join live class',
      name: 'studentLiveJoinButton',
      desc: 'Open live room',
      args: [],
    );
  }

  /// `Live now`
  String get studentLiveNowTitle {
    return Intl.message(
      'Live now',
      name: 'studentLiveNowTitle',
      desc: 'Schedule live sessions header',
      args: [],
    );
  }

  /// `Couldn't load live classes.`
  String get studentLiveSessionsError {
    return Intl.message(
      'Couldn\'t load live classes.',
      name: 'studentLiveSessionsError',
      desc: 'Live sessions list error',
      args: [],
    );
  }

  /// `Live session`
  String get studentLiveUntitled {
    return Intl.message(
      'Live session',
      name: 'studentLiveUntitled',
      desc: 'Fallback when session has no title',
      args: [],
    );
  }

  /// `Contests`
  String get studentContestsTitle {
    return Intl.message(
      'Contests',
      name: 'studentContestsTitle',
      desc: 'studentContestsTitle',
      args: [],
    );
  }

  /// `All`
  String get studentContestTabAll {
    return Intl.message(
      'All',
      name: 'studentContestTabAll',
      desc: 'studentContestTabAll',
      args: [],
    );
  }

  /// `Ongoing`
  String get studentContestTabActive {
    return Intl.message(
      'Ongoing',
      name: 'studentContestTabActive',
      desc: 'studentContestTabActive',
      args: [],
    );
  }

  /// `Upcoming`
  String get studentContestTabUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'studentContestTabUpcoming',
      desc: 'studentContestTabUpcoming',
      args: [],
    );
  }

  /// `Ended`
  String get studentContestTabEnded {
    return Intl.message(
      'Ended',
      name: 'studentContestTabEnded',
      desc: 'studentContestTabEnded',
      args: [],
    );
  }

  /// `Results out`
  String get studentContestTabFinalized {
    return Intl.message(
      'Results out',
      name: 'studentContestTabFinalized',
      desc: 'studentContestTabFinalized',
      args: [],
    );
  }

  /// `My contests`
  String get studentContestTabMine {
    return Intl.message(
      'My contests',
      name: 'studentContestTabMine',
      desc: 'studentContestTabMine',
      args: [],
    );
  }

  /// `No contests yet`
  String get studentContestEmpty {
    return Intl.message(
      'No contests yet',
      name: 'studentContestEmpty',
      desc: 'studentContestEmpty',
      args: [],
    );
  }

  /// `You have not joined any contest yet`
  String get studentContestEmptyMine {
    return Intl.message(
      'You have not joined any contest yet',
      name: 'studentContestEmptyMine',
      desc: 'studentContestEmptyMine',
      args: [],
    );
  }

  /// `No contests in this tab`
  String get studentContestEmptyFiltered {
    return Intl.message(
      'No contests in this tab',
      name: 'studentContestEmptyFiltered',
      desc: 'studentContestEmptyFiltered',
      args: [],
    );
  }

  /// `Could not load contests`
  String get studentContestLoadFailed {
    return Intl.message(
      'Could not load contests',
      name: 'studentContestLoadFailed',
      desc: 'studentContestLoadFailed',
      args: [],
    );
  }

  /// `Load more`
  String get studentContestLoadMore {
    return Intl.message(
      'Load more',
      name: 'studentContestLoadMore',
      desc: 'studentContestLoadMore',
      args: [],
    );
  }

  /// `Quiz`
  String get studentContestTypeQuiz {
    return Intl.message(
      'Quiz',
      name: 'studentContestTypeQuiz',
      desc: 'studentContestTypeQuiz',
      args: [],
    );
  }

  /// `Coding`
  String get studentContestTypeCoding {
    return Intl.message(
      'Coding',
      name: 'studentContestTypeCoding',
      desc: 'studentContestTypeCoding',
      args: [],
    );
  }

  /// `Upcoming`
  String get studentContestPhaseUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'studentContestPhaseUpcoming',
      desc: 'studentContestPhaseUpcoming',
      args: [],
    );
  }

  /// `Ongoing`
  String get studentContestPhaseActive {
    return Intl.message(
      'Ongoing',
      name: 'studentContestPhaseActive',
      desc: 'studentContestPhaseActive',
      args: [],
    );
  }

  /// `Ended`
  String get studentContestPhaseEnded {
    return Intl.message(
      'Ended',
      name: 'studentContestPhaseEnded',
      desc: 'studentContestPhaseEnded',
      args: [],
    );
  }

  /// `Results out`
  String get studentContestPhaseFinalized {
    return Intl.message(
      'Results out',
      name: 'studentContestPhaseFinalized',
      desc: 'studentContestPhaseFinalized',
      args: [],
    );
  }

  /// `Unavailable`
  String get studentContestPhaseOther {
    return Intl.message(
      'Unavailable',
      name: 'studentContestPhaseOther',
      desc: 'studentContestPhaseOther',
      args: [],
    );
  }

  /// `Starts: {time}`
  String studentContestStartsAt(String time) {
    return Intl.message(
      'Starts: $time',
      name: 'studentContestStartsAt',
      desc: 'studentContestStartsAt',
      args: [time],
    );
  }

  /// `Ends: {time}`
  String studentContestEndsAt(String time) {
    return Intl.message(
      'Ends: $time',
      name: 'studentContestEndsAt',
      desc: 'studentContestEndsAt',
      args: [time],
    );
  }

  /// `{minutes, plural, =1{1 minute} other{{minutes} minutes}}`
  String studentContestDuration(int minutes) {
    return Intl.plural(
      minutes,
      one: '1 minute',
      other: '$minutes minutes',
      name: 'studentContestDuration',
      desc: 'studentContestDuration',
      args: [minutes],
    );
  }

  /// `{count, plural, =1{1 question} other{{count} questions}}`
  String studentContestQuestionCount(int count) {
    return Intl.plural(
      count,
      one: '1 question',
      other: '$count questions',
      name: 'studentContestQuestionCount',
      desc: 'studentContestQuestionCount',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 participant} other{{count} participants}}`
  String studentContestParticipants(int count) {
    return Intl.plural(
      count,
      one: '1 participant',
      other: '$count participants',
      name: 'studentContestParticipants',
      desc: 'studentContestParticipants',
      args: [count],
    );
  }

  /// `{count}/{max} participants`
  String studentContestParticipantsMax(int count, int max) {
    return Intl.message(
      '$count/$max participants',
      name: 'studentContestParticipantsMax',
      desc: 'studentContestParticipantsMax',
      args: [count, max],
    );
  }

  /// `Course: {title}`
  String studentContestCourse(String title) {
    return Intl.message(
      'Course: $title',
      name: 'studentContestCourse',
      desc: 'studentContestCourse',
      args: [title],
    );
  }

  /// `Contest`
  String get studentContestDetailTitle {
    return Intl.message(
      'Contest',
      name: 'studentContestDetailTitle',
      desc: 'studentContestDetailTitle',
      args: [],
    );
  }

  /// `Description`
  String get studentContestDescription {
    return Intl.message(
      'Description',
      name: 'studentContestDescription',
      desc: 'studentContestDescription',
      args: [],
    );
  }

  /// `Schedule`
  String get studentContestSchedule {
    return Intl.message(
      'Schedule',
      name: 'studentContestSchedule',
      desc: 'studentContestSchedule',
      args: [],
    );
  }

  /// `Prizes`
  String get studentContestPrizes {
    return Intl.message(
      'Prizes',
      name: 'studentContestPrizes',
      desc: 'studentContestPrizes',
      args: [],
    );
  }

  /// `Rank {rank}`
  String studentContestPrizeRank(int rank) {
    return Intl.message(
      'Rank $rank',
      name: 'studentContestPrizeRank',
      desc: 'studentContestPrizeRank',
      args: [rank],
    );
  }

  /// `Rank {from}–{to}`
  String studentContestPrizeRankRange(int from, int to) {
    return Intl.message(
      'Rank $from–$to',
      name: 'studentContestPrizeRankRange',
      desc: 'studentContestPrizeRankRange',
      args: [from, to],
    );
  }

  /// `Certificate`
  String get studentContestPrizeCertificate {
    return Intl.message(
      'Certificate',
      name: 'studentContestPrizeCertificate',
      desc: 'studentContestPrizeCertificate',
      args: [],
    );
  }

  /// `Voucher: {name}`
  String studentContestPrizeVoucher(String name) {
    return Intl.message(
      'Voucher: $name',
      name: 'studentContestPrizeVoucher',
      desc: 'studentContestPrizeVoucher',
      args: [name],
    );
  }

  /// `Certificate for scores from {percent}`
  String studentContestCertificateMin(String percent) {
    return Intl.message(
      'Certificate for scores from $percent',
      name: 'studentContestCertificateMin',
      desc: 'studentContestCertificateMin',
      args: [percent],
    );
  }

  /// `Coding contests are done on the 40Study website.`
  String get studentContestCodingOnWeb {
    return Intl.message(
      'Coding contests are done on the 40Study website.',
      name: 'studentContestCodingOnWeb',
      desc: 'studentContestCodingOnWeb',
      args: [],
    );
  }

  /// `Join contest`
  String get studentContestJoin {
    return Intl.message(
      'Join contest',
      name: 'studentContestJoin',
      desc: 'studentContestJoin',
      args: [],
    );
  }

  /// `Start`
  String get studentContestStart {
    return Intl.message(
      'Start',
      name: 'studentContestStart',
      desc: 'studentContestStart',
      args: [],
    );
  }

  /// `Continue`
  String get studentContestContinue {
    return Intl.message(
      'Continue',
      name: 'studentContestContinue',
      desc: 'studentContestContinue',
      args: [],
    );
  }

  /// `View result`
  String get studentContestViewResult {
    return Intl.message(
      'View result',
      name: 'studentContestViewResult',
      desc: 'studentContestViewResult',
      args: [],
    );
  }

  /// `View certificate`
  String get studentContestViewCertificate {
    return Intl.message(
      'View certificate',
      name: 'studentContestViewCertificate',
      desc: 'studentContestViewCertificate',
      args: [],
    );
  }

  /// `Leaderboard`
  String get studentContestViewLeaderboard {
    return Intl.message(
      'Leaderboard',
      name: 'studentContestViewLeaderboard',
      desc: 'studentContestViewLeaderboard',
      args: [],
    );
  }

  /// `You are registered. The contest starts at {time}.`
  String studentContestRegisteredUpcoming(String time) {
    return Intl.message(
      'You are registered. The contest starts at $time.',
      name: 'studentContestRegisteredUpcoming',
      desc: 'studentContestRegisteredUpcoming',
      args: [time],
    );
  }

  /// `You registered but did not take the contest in time.`
  String get studentContestRegisteredMissed {
    return Intl.message(
      'You registered but did not take the contest in time.',
      name: 'studentContestRegisteredMissed',
      desc: 'studentContestRegisteredMissed',
      args: [],
    );
  }

  /// `Your time ran out; this attempt was not counted.`
  String get studentContestExpiredInfo {
    return Intl.message(
      'Your time ran out; this attempt was not counted.',
      name: 'studentContestExpiredInfo',
      desc: 'studentContestExpiredInfo',
      args: [],
    );
  }

  /// `Sign in to join this contest.`
  String get studentContestBlockLogin {
    return Intl.message(
      'Sign in to join this contest.',
      name: 'studentContestBlockLogin',
      desc: 'studentContestBlockLogin',
      args: [],
    );
  }

  /// `Only students can join contests.`
  String get studentContestBlockRole {
    return Intl.message(
      'Only students can join contests.',
      name: 'studentContestBlockRole',
      desc: 'studentContestBlockRole',
      args: [],
    );
  }

  /// `You created this contest so you cannot join it.`
  String get studentContestBlockOwner {
    return Intl.message(
      'You created this contest so you cannot join it.',
      name: 'studentContestBlockOwner',
      desc: 'studentContestBlockOwner',
      args: [],
    );
  }

  /// `This contest is only for students of the linked course.`
  String get studentContestBlockCourse {
    return Intl.message(
      'This contest is only for students of the linked course.',
      name: 'studentContestBlockCourse',
      desc: 'studentContestBlockCourse',
      args: [],
    );
  }

  /// `This contest is full.`
  String get studentContestBlockFull {
    return Intl.message(
      'This contest is full.',
      name: 'studentContestBlockFull',
      desc: 'studentContestBlockFull',
      args: [],
    );
  }

  /// `Registration is closed.`
  String get studentContestBlockClosed {
    return Intl.message(
      'Registration is closed.',
      name: 'studentContestBlockClosed',
      desc: 'studentContestBlockClosed',
      args: [],
    );
  }

  /// `You cannot join this contest right now.`
  String get studentContestBlockUnknown {
    return Intl.message(
      'You cannot join this contest right now.',
      name: 'studentContestBlockUnknown',
      desc: 'studentContestBlockUnknown',
      args: [],
    );
  }

  /// `Could not join: {reason}`
  String studentContestJoinFailed(String reason) {
    return Intl.message(
      'Could not join: $reason',
      name: 'studentContestJoinFailed',
      desc: 'studentContestJoinFailed',
      args: [reason],
    );
  }

  /// `Contest not found.`
  String get studentContestNotFound {
    return Intl.message(
      'Contest not found.',
      name: 'studentContestNotFound',
      desc: 'studentContestNotFound',
      args: [],
    );
  }

  /// `The contest is not open for taking right now.`
  String get studentContestErrorNotActive {
    return Intl.message(
      'The contest is not open for taking right now.',
      name: 'studentContestErrorNotActive',
      desc: 'studentContestErrorNotActive',
      args: [],
    );
  }

  /// `You have not registered for this contest.`
  String get studentContestErrorNotJoined {
    return Intl.message(
      'You have not registered for this contest.',
      name: 'studentContestErrorNotJoined',
      desc: 'studentContestErrorNotJoined',
      args: [],
    );
  }

  /// `You have already submitted.`
  String get studentContestErrorAlreadySubmitted {
    return Intl.message(
      'You have already submitted.',
      name: 'studentContestErrorAlreadySubmitted',
      desc: 'studentContestErrorAlreadySubmitted',
      args: [],
    );
  }

  /// `Time is up for this attempt.`
  String get studentContestErrorDeadline {
    return Intl.message(
      'Time is up for this attempt.',
      name: 'studentContestErrorDeadline',
      desc: 'studentContestErrorDeadline',
      args: [],
    );
  }

  /// `Too many requests. Please wait a moment.`
  String get studentContestErrorRateLimited {
    return Intl.message(
      'Too many requests. Please wait a moment.',
      name: 'studentContestErrorRateLimited',
      desc: 'studentContestErrorRateLimited',
      args: [],
    );
  }

  /// `Ready to start?`
  String get studentContestReadyTitle {
    return Intl.message(
      'Ready to start?',
      name: 'studentContestReadyTitle',
      desc: 'studentContestReadyTitle',
      args: [],
    );
  }

  /// `The timer starts when you tap Start and the server keeps the time. When time runs out your answers are submitted automatically. You can submit only once.`
  String get studentContestReadyBody {
    return Intl.message(
      'The timer starts when you tap Start and the server keeps the time. When time runs out your answers are submitted automatically. You can submit only once.',
      name: 'studentContestReadyBody',
      desc: 'studentContestReadyBody',
      args: [],
    );
  }

  /// `Preparing questions…`
  String get studentContestPreparing {
    return Intl.message(
      'Preparing questions…',
      name: 'studentContestPreparing',
      desc: 'studentContestPreparing',
      args: [],
    );
  }

  /// `Could not start the contest`
  String get studentContestStartFailed {
    return Intl.message(
      'Could not start the contest',
      name: 'studentContestStartFailed',
      desc: 'studentContestStartFailed',
      args: [],
    );
  }

  /// `Answered {answered}/{total}`
  String studentContestAnswered(int answered, int total) {
    return Intl.message(
      'Answered $answered/$total',
      name: 'studentContestAnswered',
      desc: 'studentContestAnswered',
      args: [answered, total],
    );
  }

  /// `Time left`
  String get studentContestTimeLeft {
    return Intl.message(
      'Time left',
      name: 'studentContestTimeLeft',
      desc: 'studentContestTimeLeft',
      args: [],
    );
  }

  /// `Submit`
  String get studentContestSubmit {
    return Intl.message(
      'Submit',
      name: 'studentContestSubmit',
      desc: 'studentContestSubmit',
      args: [],
    );
  }

  /// `Submitting…`
  String get studentContestSubmitting {
    return Intl.message(
      'Submitting…',
      name: 'studentContestSubmitting',
      desc: 'studentContestSubmitting',
      args: [],
    );
  }

  /// `Submit your answers?`
  String get studentContestSubmitConfirmTitle {
    return Intl.message(
      'Submit your answers?',
      name: 'studentContestSubmitConfirmTitle',
      desc: 'studentContestSubmitConfirmTitle',
      args: [],
    );
  }

  /// `You answered {answered}/{total} questions. You cannot change answers after submitting.`
  String studentContestSubmitConfirmBody(int answered, int total) {
    return Intl.message(
      'You answered $answered/$total questions. You cannot change answers after submitting.',
      name: 'studentContestSubmitConfirmBody',
      desc: 'studentContestSubmitConfirmBody',
      args: [answered, total],
    );
  }

  /// `Keep working`
  String get studentContestKeepWorking {
    return Intl.message(
      'Keep working',
      name: 'studentContestKeepWorking',
      desc: 'studentContestKeepWorking',
      args: [],
    );
  }

  /// `Submission failed, your answers are kept. {reason}`
  String studentContestSubmitFailed(String reason) {
    return Intl.message(
      'Submission failed, your answers are kept. $reason',
      name: 'studentContestSubmitFailed',
      desc: 'studentContestSubmitFailed',
      args: [reason],
    );
  }

  /// `Submit again`
  String get studentContestRetrySubmit {
    return Intl.message(
      'Submit again',
      name: 'studentContestRetrySubmit',
      desc: 'studentContestRetrySubmit',
      args: [],
    );
  }

  /// `Time is up. Submitting your answers…`
  String get studentContestTimeUp {
    return Intl.message(
      'Time is up. Submitting your answers…',
      name: 'studentContestTimeUp',
      desc: 'studentContestTimeUp',
      args: [],
    );
  }

  /// `Time is up. Submit again before the grace period ends.`
  String get studentContestTimeUpRetry {
    return Intl.message(
      'Time is up. Submit again before the grace period ends.',
      name: 'studentContestTimeUpRetry',
      desc: 'studentContestTimeUpRetry',
      args: [],
    );
  }

  /// `Question {index}`
  String studentContestQuestionLabel(int index) {
    return Intl.message(
      'Question $index',
      name: 'studentContestQuestionLabel',
      desc: 'studentContestQuestionLabel',
      args: [index],
    );
  }

  /// `{points} pts`
  String studentContestPoints(String points) {
    return Intl.message(
      '$points pts',
      name: 'studentContestPoints',
      desc: 'studentContestPoints',
      args: [points],
    );
  }

  /// `Choose one answer`
  String get studentContestHintSingle {
    return Intl.message(
      'Choose one answer',
      name: 'studentContestHintSingle',
      desc: 'studentContestHintSingle',
      args: [],
    );
  }

  /// `Choose all correct answers`
  String get studentContestHintMultiple {
    return Intl.message(
      'Choose all correct answers',
      name: 'studentContestHintMultiple',
      desc: 'studentContestHintMultiple',
      args: [],
    );
  }

  /// `True or false`
  String get studentContestHintTrueFalse {
    return Intl.message(
      'True or false',
      name: 'studentContestHintTrueFalse',
      desc: 'studentContestHintTrueFalse',
      args: [],
    );
  }

  /// `Type your answer`
  String get studentContestHintFill {
    return Intl.message(
      'Type your answer',
      name: 'studentContestHintFill',
      desc: 'studentContestHintFill',
      args: [],
    );
  }

  /// `This question type is not supported in the app and will be left blank.`
  String get studentContestHintUnsupported {
    return Intl.message(
      'This question type is not supported in the app and will be left blank.',
      name: 'studentContestHintUnsupported',
      desc: 'studentContestHintUnsupported',
      args: [],
    );
  }

  /// `This contest has no questions.`
  String get studentContestNoQuestions {
    return Intl.message(
      'This contest has no questions.',
      name: 'studentContestNoQuestions',
      desc: 'studentContestNoQuestions',
      args: [],
    );
  }

  /// `Your answer…`
  String get studentContestAnswerPlaceholder {
    return Intl.message(
      'Your answer…',
      name: 'studentContestAnswerPlaceholder',
      desc: 'studentContestAnswerPlaceholder',
      args: [],
    );
  }

  /// `Leave the contest?`
  String get studentContestLeaveTitle {
    return Intl.message(
      'Leave the contest?',
      name: 'studentContestLeaveTitle',
      desc: 'studentContestLeaveTitle',
      args: [],
    );
  }

  /// `The timer keeps running on the server. You can come back while time remains.`
  String get studentContestLeaveBody {
    return Intl.message(
      'The timer keeps running on the server. You can come back while time remains.',
      name: 'studentContestLeaveBody',
      desc: 'studentContestLeaveBody',
      args: [],
    );
  }

  /// `Leave`
  String get studentContestLeave {
    return Intl.message(
      'Leave',
      name: 'studentContestLeave',
      desc: 'studentContestLeave',
      args: [],
    );
  }

  /// `Submitted`
  String get studentContestSubmittedTitle {
    return Intl.message(
      'Submitted',
      name: 'studentContestSubmittedTitle',
      desc: 'studentContestSubmittedTitle',
      args: [],
    );
  }

  /// `Time is up, your answers were submitted`
  String get studentContestAutoSubmittedTitle {
    return Intl.message(
      'Time is up, your answers were submitted',
      name: 'studentContestAutoSubmittedTitle',
      desc: 'studentContestAutoSubmittedTitle',
      args: [],
    );
  }

  /// `Score from server: {score}/{total}`
  String studentContestServerScore(String score, String total) {
    return Intl.message(
      'Score from server: $score/$total',
      name: 'studentContestServerScore',
      desc: 'studentContestServerScore',
      args: [score, total],
    );
  }

  /// `Each participant can submit only once.`
  String get studentContestAlreadySubmittedBody {
    return Intl.message(
      'Each participant can submit only once.',
      name: 'studentContestAlreadySubmittedBody',
      desc: 'studentContestAlreadySubmittedBody',
      args: [],
    );
  }

  /// `Time is up`
  String get studentContestExpiredTitle {
    return Intl.message(
      'Time is up',
      name: 'studentContestExpiredTitle',
      desc: 'studentContestExpiredTitle',
      args: [],
    );
  }

  /// `Back to contest`
  String get studentContestBackToContest {
    return Intl.message(
      'Back to contest',
      name: 'studentContestBackToContest',
      desc: 'studentContestBackToContest',
      args: [],
    );
  }

  /// `Your result`
  String get studentContestResultTitle {
    return Intl.message(
      'Your result',
      name: 'studentContestResultTitle',
      desc: 'studentContestResultTitle',
      args: [],
    );
  }

  /// `Score`
  String get studentContestResultScore {
    return Intl.message(
      'Score',
      name: 'studentContestResultScore',
      desc: 'studentContestResultScore',
      args: [],
    );
  }

  /// `Percent`
  String get studentContestResultPercent {
    return Intl.message(
      'Percent',
      name: 'studentContestResultPercent',
      desc: 'studentContestResultPercent',
      args: [],
    );
  }

  /// `Time`
  String get studentContestResultTime {
    return Intl.message(
      'Time',
      name: 'studentContestResultTime',
      desc: 'studentContestResultTime',
      args: [],
    );
  }

  /// `Rank`
  String get studentContestResultRank {
    return Intl.message(
      'Rank',
      name: 'studentContestResultRank',
      desc: 'studentContestResultRank',
      args: [],
    );
  }

  /// `Pending`
  String get studentContestRankPending {
    return Intl.message(
      'Pending',
      name: 'studentContestRankPending',
      desc: 'studentContestRankPending',
      args: [],
    );
  }

  /// `Submitted at {time}`
  String studentContestSubmittedAt(String time) {
    return Intl.message(
      'Submitted at $time',
      name: 'studentContestSubmittedAt',
      desc: 'studentContestSubmittedAt',
      args: [time],
    );
  }

  /// `You have not submitted this contest yet.`
  String get studentContestNoResult {
    return Intl.message(
      'You have not submitted this contest yet.',
      name: 'studentContestNoResult',
      desc: 'studentContestNoResult',
      args: [],
    );
  }

  /// `Could not load your result`
  String get studentContestResultLoadFailed {
    return Intl.message(
      'Could not load your result',
      name: 'studentContestResultLoadFailed',
      desc: 'studentContestResultLoadFailed',
      args: [],
    );
  }

  /// `Your award`
  String get studentContestAwardTitle {
    return Intl.message(
      'Your award',
      name: 'studentContestAwardTitle',
      desc: 'studentContestAwardTitle',
      args: [],
    );
  }

  /// `Certificate no. {number}`
  String studentContestAwardCertificate(String number) {
    return Intl.message(
      'Certificate no. $number',
      name: 'studentContestAwardCertificate',
      desc: 'studentContestAwardCertificate',
      args: [number],
    );
  }

  /// `Code: {code}`
  String studentContestAwardVoucherCode(String code) {
    return Intl.message(
      'Code: $code',
      name: 'studentContestAwardVoucherCode',
      desc: 'studentContestAwardVoucherCode',
      args: [code],
    );
  }

  /// `Results are final. You did not win a prize this time.`
  String get studentContestNoAwardFinalized {
    return Intl.message(
      'Results are final. You did not win a prize this time.',
      name: 'studentContestNoAwardFinalized',
      desc: 'studentContestNoAwardFinalized',
      args: [],
    );
  }

  /// `Rank and prizes are available after results are finalized.`
  String get studentContestAwardPending {
    return Intl.message(
      'Rank and prizes are available after results are finalized.',
      name: 'studentContestAwardPending',
      desc: 'studentContestAwardPending',
      args: [],
    );
  }

  /// `Answers and explanations`
  String get studentContestReviewTitle {
    return Intl.message(
      'Answers and explanations',
      name: 'studentContestReviewTitle',
      desc: 'studentContestReviewTitle',
      args: [],
    );
  }

  /// `Answers will be published at {time}.`
  String studentContestAnswersAt(String time) {
    return Intl.message(
      'Answers will be published at $time.',
      name: 'studentContestAnswersAt',
      desc: 'studentContestAnswersAt',
      args: [time],
    );
  }

  /// `Answers are published after the contest ends.`
  String get studentContestAnswersPending {
    return Intl.message(
      'Answers are published after the contest ends.',
      name: 'studentContestAnswersPending',
      desc: 'studentContestAnswersPending',
      args: [],
    );
  }

  /// `Your answer: {answer}`
  String studentContestReviewYourAnswer(String answer) {
    return Intl.message(
      'Your answer: $answer',
      name: 'studentContestReviewYourAnswer',
      desc: 'studentContestReviewYourAnswer',
      args: [answer],
    );
  }

  /// `No answer`
  String get studentContestReviewNoAnswer {
    return Intl.message(
      'No answer',
      name: 'studentContestReviewNoAnswer',
      desc: 'studentContestReviewNoAnswer',
      args: [],
    );
  }

  /// `Accepted answers: {answers}`
  String studentContestReviewAccepted(String answers) {
    return Intl.message(
      'Accepted answers: $answers',
      name: 'studentContestReviewAccepted',
      desc: 'studentContestReviewAccepted',
      args: [answers],
    );
  }

  /// `Correct`
  String get studentContestReviewCorrect {
    return Intl.message(
      'Correct',
      name: 'studentContestReviewCorrect',
      desc: 'studentContestReviewCorrect',
      args: [],
    );
  }

  /// `Incorrect`
  String get studentContestReviewWrong {
    return Intl.message(
      'Incorrect',
      name: 'studentContestReviewWrong',
      desc: 'studentContestReviewWrong',
      args: [],
    );
  }

  /// `Explanation: {text}`
  String studentContestReviewExplanation(String text) {
    return Intl.message(
      'Explanation: $text',
      name: 'studentContestReviewExplanation',
      desc: 'studentContestReviewExplanation',
      args: [text],
    );
  }

  /// `Correct answer`
  String get studentContestReviewCorrectOption {
    return Intl.message(
      'Correct answer',
      name: 'studentContestReviewCorrectOption',
      desc: 'studentContestReviewCorrectOption',
      args: [],
    );
  }

  /// `Your choice`
  String get studentContestReviewYourOption {
    return Intl.message(
      'Your choice',
      name: 'studentContestReviewYourOption',
      desc: 'studentContestReviewYourOption',
      args: [],
    );
  }

  /// `Leaderboard`
  String get studentContestLeaderboardTitle {
    return Intl.message(
      'Leaderboard',
      name: 'studentContestLeaderboardTitle',
      desc: 'studentContestLeaderboardTitle',
      args: [],
    );
  }

  /// `No ranked participants yet`
  String get studentContestLeaderboardEmpty {
    return Intl.message(
      'No ranked participants yet',
      name: 'studentContestLeaderboardEmpty',
      desc: 'studentContestLeaderboardEmpty',
      args: [],
    );
  }

  /// `The leaderboard is shown after the contest ends.`
  String get studentContestLeaderboardHidden {
    return Intl.message(
      'The leaderboard is shown after the contest ends.',
      name: 'studentContestLeaderboardHidden',
      desc: 'studentContestLeaderboardHidden',
      args: [],
    );
  }

  /// `Live ranking, not final yet`
  String get studentContestLeaderboardLive {
    return Intl.message(
      'Live ranking, not final yet',
      name: 'studentContestLeaderboardLive',
      desc: 'studentContestLeaderboardLive',
      args: [],
    );
  }

  /// `Final ranking`
  String get studentContestLeaderboardFinal {
    return Intl.message(
      'Final ranking',
      name: 'studentContestLeaderboardFinal',
      desc: 'studentContestLeaderboardFinal',
      args: [],
    );
  }

  /// `Could not load the leaderboard`
  String get studentContestLeaderboardLoadFailed {
    return Intl.message(
      'Could not load the leaderboard',
      name: 'studentContestLeaderboardLoadFailed',
      desc: 'studentContestLeaderboardLoadFailed',
      args: [],
    );
  }

  /// `You`
  String get studentContestYou {
    return Intl.message(
      'You',
      name: 'studentContestYou',
      desc: 'studentContestYou',
      args: [],
    );
  }

  /// `Contest certificate`
  String get studentContestCertificateTitle {
    return Intl.message(
      'Contest certificate',
      name: 'studentContestCertificateTitle',
      desc: 'studentContestCertificateTitle',
      args: [],
    );
  }

  /// `You have no certificate for this contest.`
  String get studentContestCertificateNone {
    return Intl.message(
      'You have no certificate for this contest.',
      name: 'studentContestCertificateNone',
      desc: 'studentContestCertificateNone',
      args: [],
    );
  }

  /// `Could not load the certificate`
  String get studentContestCertificateLoadFailed {
    return Intl.message(
      'Could not load the certificate',
      name: 'studentContestCertificateLoadFailed',
      desc: 'studentContestCertificateLoadFailed',
      args: [],
    );
  }

  /// `is awarded this certificate for`
  String get studentContestCertificateAwarded {
    return Intl.message(
      'is awarded this certificate for',
      name: 'studentContestCertificateAwarded',
      desc: 'studentContestCertificateAwarded',
      args: [],
    );
  }

  /// `Rank {rank}`
  String studentContestCertificateRank(int rank) {
    return Intl.message(
      'Rank $rank',
      name: 'studentContestCertificateRank',
      desc: 'studentContestCertificateRank',
      args: [rank],
    );
  }

  /// `Certificate no.: {number}`
  String studentContestCertificateNumber(String number) {
    return Intl.message(
      'Certificate no.: $number',
      name: 'studentContestCertificateNumber',
      desc: 'studentContestCertificateNumber',
      args: [number],
    );
  }

  /// `Issued: {date}`
  String studentContestCertificateIssued(String date) {
    return Intl.message(
      'Issued: $date',
      name: 'studentContestCertificateIssued',
      desc: 'studentContestCertificateIssued',
      args: [date],
    );
  }

  /// `NOW`
  String get studentContestNowMarker {
    return Intl.message(
      'NOW',
      name: 'studentContestNowMarker',
      desc: 'Contest agenda: line marking the current time',
      args: [],
    );
  }

  /// `Enter`
  String get studentContestEnter {
    return Intl.message(
      'Enter',
      name: 'studentContestEnter',
      desc: 'Contest agenda: small button on a live contest row',
      args: [],
    );
  }

  /// `until {date}`
  String studentContestUntil(String date) {
    return Intl.message(
      'until $date',
      name: 'studentContestUntil',
      desc: 'Contest agenda: time column for a live contest',
      args: [date],
    );
  }

  /// `Today · {date}`
  String studentContestAgendaToday(String date) {
    return Intl.message(
      'Today · $date',
      name: 'studentContestAgendaToday',
      desc: 'Contest agenda: day header for today',
      args: [date],
    );
  }

  /// `Notifications`
  String get drawerNotifications {
    return Intl.message(
      'Notifications',
      name: 'drawerNotifications',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Saved`
  String get drawerBookmarks {
    return Intl.message(
      'Saved',
      name: 'drawerBookmarks',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Search`
  String get drawerSearch {
    return Intl.message(
      'Search',
      name: 'drawerSearch',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Settings`
  String get drawerSettings {
    return Intl.message(
      'Settings',
      name: 'drawerSettings',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Help`
  String get drawerHelp {
    return Intl.message(
      'Help',
      name: 'drawerHelp',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Sign out`
  String get drawerLogout {
    return Intl.message(
      'Sign out',
      name: 'drawerLogout',
      desc: 'Drawer item',
      args: [],
    );
  }

  /// `Skip`
  String get studentQuizSkip {
    return Intl.message(
      'Skip',
      name: 'studentQuizSkip',
      desc: 'Quiz bottom bar: skip unanswered question',
      args: [],
    );
  }

  /// `Continue`
  String get studentQuizContinue {
    return Intl.message(
      'Continue',
      name: 'studentQuizContinue',
      desc: 'Quiz bottom bar: go to next question after answering',
      args: [],
    );
  }

  /// `Submit quiz?`
  String get studentQuizConfirmSubmitTitle {
    return Intl.message(
      'Submit quiz?',
      name: 'studentQuizConfirmSubmitTitle',
      desc: 'Quiz confirm submit dialog title',
      args: [],
    );
  }

  /// `You have {count} unanswered question(s).\n\nAre you sure you want to submit now?`
  String studentQuizConfirmUnanswered(int count) {
    return Intl.message(
      'You have $count unanswered question(s).\n\nAre you sure you want to submit now?',
      name: 'studentQuizConfirmUnanswered',
      desc: 'Quiz confirm submit: unanswered only',
      args: [count],
    );
  }

  /// `You have {count} unanswered question(s) and {flagged} flagged for review.\n\nAre you sure you want to submit now?`
  String studentQuizConfirmUnansweredFlagged(int count, int flagged) {
    return Intl.message(
      'You have $count unanswered question(s) and $flagged flagged for review.\n\nAre you sure you want to submit now?',
      name: 'studentQuizConfirmUnansweredFlagged',
      desc: 'Quiz confirm submit: unanswered and flagged',
      args: [count, flagged],
    );
  }

  /// `You have {flagged} question(s) flagged for review.\n\nAre you sure you want to submit now?`
  String studentQuizConfirmFlagged(int flagged) {
    return Intl.message(
      'You have $flagged question(s) flagged for review.\n\nAre you sure you want to submit now?',
      name: 'studentQuizConfirmFlagged',
      desc: 'Quiz confirm submit: flagged only',
      args: [flagged],
    );
  }

  /// `Keep working`
  String get studentQuizKeepWorking {
    return Intl.message(
      'Keep working',
      name: 'studentQuizKeepWorking',
      desc: 'Quiz confirm submit: cancel',
      args: [],
    );
  }

  /// `Submit now`
  String get studentQuizSubmitNow {
    return Intl.message(
      'Submit now',
      name: 'studentQuizSubmitNow',
      desc: 'Quiz confirm submit: confirm',
      args: [],
    );
  }

  /// `Question {current}/{total} • Answered {answered}/{total}`
  String studentQuizHeaderProgress(int current, int total, int answered) {
    return Intl.message(
      'Question $current/$total • Answered $answered/$total',
      name: 'studentQuizHeaderProgress',
      desc: 'Quiz header progress line',
      args: [current, total, answered],
    );
  }

  /// `Question palette`
  String get studentQuizQuestionPalette {
    return Intl.message(
      'Question palette',
      name: 'studentQuizQuestionPalette',
      desc: 'Quiz header palette button tooltip',
      args: [],
    );
  }

  /// `MODULES & COURSES`
  String get studentLearningCategory {
    return Intl.message(
      'MODULES & COURSES',
      name: 'studentLearningCategory',
      desc: 'studentLearningCategory',
      args: [],
    );
  }

  /// `My learning`
  String get studentLearningTitle {
    return Intl.message(
      'My learning',
      name: 'studentLearningTitle',
      desc: 'studentLearningTitle',
      args: [],
    );
  }

  /// `Couldn't load your learning content`
  String get studentLearningLoadError {
    return Intl.message(
      'Couldn\'t load your learning content',
      name: 'studentLearningLoadError',
      desc: 'studentLearningLoadError',
      args: [],
    );
  }

  /// `Couldn't refresh. Showing previously loaded courses.`
  String get studentLearningRefreshFailed {
    return Intl.message(
      'Couldn\'t refresh. Showing previously loaded courses.',
      name: 'studentLearningRefreshFailed',
      desc: 'studentLearningRefreshFailed',
      args: [],
    );
  }

  /// `My courses`
  String get studentLearningMyCourses {
    return Intl.message(
      'My courses',
      name: 'studentLearningMyCourses',
      desc: 'studentLearningMyCourses',
      args: [],
    );
  }

  /// `Recent`
  String get studentLearningRecent {
    return Intl.message(
      'Recent',
      name: 'studentLearningRecent',
      desc: 'studentLearningRecent',
      args: [],
    );
  }

  /// `Recommended for you`
  String get studentLearningRecommended {
    return Intl.message(
      'Recommended for you',
      name: 'studentLearningRecommended',
      desc: 'studentLearningRecommended',
      args: [],
    );
  }

  /// `You haven't joined any courses yet`
  String get studentLearningEmptyTitle {
    return Intl.message(
      'You haven\'t joined any courses yet',
      name: 'studentLearningEmptyTitle',
      desc: 'studentLearningEmptyTitle',
      args: [],
    );
  }

  /// `Explore courses that suit you.`
  String get studentLearningEmptyMessage {
    return Intl.message(
      'Explore courses that suit you.',
      name: 'studentLearningEmptyMessage',
      desc: 'studentLearningEmptyMessage',
      args: [],
    );
  }

  /// `Explore courses`
  String get studentLearningExploreCourses {
    return Intl.message(
      'Explore courses',
      name: 'studentLearningExploreCourses',
      desc: 'studentLearningExploreCourses',
      args: [],
    );
  }

  /// `No courses.`
  String get studentLearningEmptyAll {
    return Intl.message(
      'No courses.',
      name: 'studentLearningEmptyAll',
      desc: 'studentLearningEmptyAll',
      args: [],
    );
  }

  /// `No courses in progress.`
  String get studentLearningEmptyInProgress {
    return Intl.message(
      'No courses in progress.',
      name: 'studentLearningEmptyInProgress',
      desc: 'studentLearningEmptyInProgress',
      args: [],
    );
  }

  /// `You haven't completed any courses yet.`
  String get studentLearningEmptyCompleted {
    return Intl.message(
      'You haven\'t completed any courses yet.',
      name: 'studentLearningEmptyCompleted',
      desc: 'studentLearningEmptyCompleted',
      args: [],
    );
  }

  /// `No upcoming courses.`
  String get studentLearningEmptyUpcoming {
    return Intl.message(
      'No upcoming courses.',
      name: 'studentLearningEmptyUpcoming',
      desc: 'studentLearningEmptyUpcoming',
      args: [],
    );
  }

  /// `Completed`
  String get studentCourseHeroCompleted {
    return Intl.message(
      'Completed',
      name: 'studentCourseHeroCompleted',
      desc: 'studentCourseHeroCompleted',
      args: [],
    );
  }

  /// `In progress`
  String get studentCourseHeroInProgress {
    return Intl.message(
      'In progress',
      name: 'studentCourseHeroInProgress',
      desc: 'studentCourseHeroInProgress',
      args: [],
    );
  }

  /// `Not started`
  String get studentCourseHeroNotStarted {
    return Intl.message(
      'Not started',
      name: 'studentCourseHeroNotStarted',
      desc: 'studentCourseHeroNotStarted',
      args: [],
    );
  }

  /// `{count, plural, =1{1 student} other{{label} students}}`
  String studentCourseHeroStudents(int count, String label) {
    return Intl.plural(
      count,
      one: '1 student',
      other: '$label students',
      name: 'studentCourseHeroStudents',
      desc: 'studentCourseHeroStudents; label là count đã rút gọn (1.2k)',
      args: [count, label],
    );
  }

  /// `Close menu`
  String get drawerCloseMenu {
    return Intl.message(
      'Close menu',
      name: 'drawerCloseMenu',
      desc: 'Tooltip nút đóng drawer',
      args: [],
    );
  }

  /// `Couldn't load badges. Please try again.`
  String get studentAchievementBadgesLoadFailed {
    return Intl.message(
      'Couldn\'t load badges. Please try again.',
      name: 'studentAchievementBadgesLoadFailed',
      desc:
          'Achievement screen: badge section failed to load while other sections loaded',
      args: [],
    );
  }

  /// `Sign out of other devices`
  String get authChangePasswordRevokeOthers {
    return Intl.message(
      'Sign out of other devices',
      name: 'authChangePasswordRevokeOthers',
      desc: 'Nhãn checkbox đăng xuất thiết bị khác khi đổi mật khẩu',
      args: [],
    );
  }

  /// `All other sign-in sessions will be signed out`
  String get authChangePasswordRevokeOthersHint {
    return Intl.message(
      'All other sign-in sessions will be signed out',
      name: 'authChangePasswordRevokeOthersHint',
      desc: 'Mô tả checkbox đăng xuất thiết bị khác',
      args: [],
    );
  }

  /// `Verified`
  String get authEditProfileEmailVerified {
    return Intl.message(
      'Verified',
      name: 'authEditProfileEmailVerified',
      desc: 'Badge email đã xác thực trong màn sửa hồ sơ',
      args: [],
    );
  }

  /// `Lesson {index}. {title}`
  String studentW1LessonHeaderTitle(int index, String title) {
    return Intl.message(
      'Lesson $index. $title',
      name: 'studentW1LessonHeaderTitle',
      desc: 'Lesson detail header title',
      args: [index, title],
    );
  }

  /// `Save course`
  String get studentW1LessonBookmarkCourse {
    return Intl.message(
      'Save course',
      name: 'studentW1LessonBookmarkCourse',
      desc: 'Tooltip: save the lesson\'s course to bookmarks',
      args: [],
    );
  }

  /// `Remove course from saved`
  String get studentW1LessonUnbookmarkCourse {
    return Intl.message(
      'Remove course from saved',
      name: 'studentW1LessonUnbookmarkCourse',
      desc: 'Tooltip: remove the lesson\'s course from bookmarks',
      args: [],
    );
  }

  /// `Course completed`
  String get studentW1ContinueCourseCompleted {
    return Intl.message(
      'Course completed',
      name: 'studentW1ContinueCourseCompleted',
      desc: 'Continue learning card: course completed',
      args: [],
    );
  }

  /// `Lesson {lesson} · {minutes} min`
  String studentW1ContinueLessonMeta(int lesson, int minutes) {
    return Intl.message(
      'Lesson $lesson · $minutes min',
      name: 'studentW1ContinueLessonMeta',
      desc: 'Continue learning card: next lesson and total duration',
      args: [lesson, minutes],
    );
  }

  /// `Certificate verification link copied`
  String get studentW2CertificateLinkCopied {
    return Intl.message(
      'Certificate verification link copied',
      name: 'studentW2CertificateLinkCopied',
      desc: 'studentW2CertificateLinkCopied',
      args: [],
    );
  }

  /// `Certificate number copied`
  String get studentW2CertificateCodeCopied {
    return Intl.message(
      'Certificate number copied',
      name: 'studentW2CertificateCodeCopied',
      desc: 'studentW2CertificateCodeCopied',
      args: [],
    );
  }

  /// `Couldn't open the link`
  String get studentW2CertificateOpenFailed {
    return Intl.message(
      'Couldn\'t open the link',
      name: 'studentW2CertificateOpenFailed',
      desc: 'studentW2CertificateOpenFailed',
      args: [],
    );
  }

  /// `Novice Scholar`
  String get studentW2AcademicTitle1 {
    return Intl.message(
      'Novice Scholar',
      name: 'studentW2AcademicTitle1',
      desc: 'studentW2AcademicTitle1',
      args: [],
    );
  }

  /// `Proficient Novice`
  String get studentW2AcademicTitle2 {
    return Intl.message(
      'Proficient Novice',
      name: 'studentW2AcademicTitle2',
      desc: 'studentW2AcademicTitle2',
      args: [],
    );
  }

  /// `Rising Scholar`
  String get studentW2AcademicTitle3 {
    return Intl.message(
      'Rising Scholar',
      name: 'studentW2AcademicTitle3',
      desc: 'studentW2AcademicTitle3',
      args: [],
    );
  }

  /// `Steady Scholar`
  String get studentW2AcademicTitle4 {
    return Intl.message(
      'Steady Scholar',
      name: 'studentW2AcademicTitle4',
      desc: 'studentW2AcademicTitle4',
      args: [],
    );
  }

  /// `Elite Scholar`
  String get studentW2AcademicTitle5 {
    return Intl.message(
      'Elite Scholar',
      name: 'studentW2AcademicTitle5',
      desc: 'studentW2AcademicTitle5',
      args: [],
    );
  }

  /// `Honored Academician`
  String get studentW2AcademicTitle6 {
    return Intl.message(
      'Honored Academician',
      name: 'studentW2AcademicTitle6',
      desc: 'studentW2AcademicTitle6',
      args: [],
    );
  }

  /// `Erudite Scholar`
  String get studentW2AcademicTitle7 {
    return Intl.message(
      'Erudite Scholar',
      name: 'studentW2AcademicTitle7',
      desc: 'studentW2AcademicTitle7',
      args: [],
    );
  }

  /// `Master Scholar`
  String get studentW2AcademicTitle8 {
    return Intl.message(
      'Master Scholar',
      name: 'studentW2AcademicTitle8',
      desc: 'studentW2AcademicTitle8',
      args: [],
    );
  }

  /// `ForteX Grand Scholar`
  String get studentW2AcademicTitle9 {
    return Intl.message(
      'ForteX Grand Scholar',
      name: 'studentW2AcademicTitle9',
      desc: 'studentW2AcademicTitle9',
      args: [],
    );
  }

  /// `Novice`
  String get studentW2AcademicShort1 {
    return Intl.message(
      'Novice',
      name: 'studentW2AcademicShort1',
      desc: 'studentW2AcademicShort1',
      args: [],
    );
  }

  /// `Proficient`
  String get studentW2AcademicShort2 {
    return Intl.message(
      'Proficient',
      name: 'studentW2AcademicShort2',
      desc: 'studentW2AcademicShort2',
      args: [],
    );
  }

  /// `Rising`
  String get studentW2AcademicShort3 {
    return Intl.message(
      'Rising',
      name: 'studentW2AcademicShort3',
      desc: 'studentW2AcademicShort3',
      args: [],
    );
  }

  /// `Steady`
  String get studentW2AcademicShort4 {
    return Intl.message(
      'Steady',
      name: 'studentW2AcademicShort4',
      desc: 'studentW2AcademicShort4',
      args: [],
    );
  }

  /// `Elite`
  String get studentW2AcademicShort5 {
    return Intl.message(
      'Elite',
      name: 'studentW2AcademicShort5',
      desc: 'studentW2AcademicShort5',
      args: [],
    );
  }

  /// `Honored`
  String get studentW2AcademicShort6 {
    return Intl.message(
      'Honored',
      name: 'studentW2AcademicShort6',
      desc: 'studentW2AcademicShort6',
      args: [],
    );
  }

  /// `Erudite`
  String get studentW2AcademicShort7 {
    return Intl.message(
      'Erudite',
      name: 'studentW2AcademicShort7',
      desc: 'studentW2AcademicShort7',
      args: [],
    );
  }

  /// `Scholar`
  String get studentW2AcademicShort8 {
    return Intl.message(
      'Scholar',
      name: 'studentW2AcademicShort8',
      desc: 'studentW2AcademicShort8',
      args: [],
    );
  }

  /// `ACADEMIC JOURNEY`
  String get studentW2AcademicJourneyLabel {
    return Intl.message(
      'ACADEMIC JOURNEY',
      name: 'studentW2AcademicJourneyLabel',
      desc: 'studentW2AcademicJourneyLabel',
      args: [],
    );
  }

  /// `Level Progression Map`
  String get studentW2LevelRoadmapTitle {
    return Intl.message(
      'Level Progression Map',
      name: 'studentW2LevelRoadmapTitle',
      desc: 'studentW2LevelRoadmapTitle',
      args: [],
    );
  }

  /// `In progress`
  String get studentW2InProgress {
    return Intl.message(
      'In progress',
      name: 'studentW2InProgress',
      desc: 'studentW2InProgress',
      args: [],
    );
  }

  /// `HALL OF ACHIEVEMENTS`
  String get studentW2AchievementHeaderLabel {
    return Intl.message(
      'HALL OF ACHIEVEMENTS',
      name: 'studentW2AchievementHeaderLabel',
      desc: 'studentW2AchievementHeaderLabel',
      args: [],
    );
  }

  /// `Achievements & Rewards`
  String get studentW2AchievementHeaderTitle {
    return Intl.message(
      'Achievements & Rewards',
      name: 'studentW2AchievementHeaderTitle',
      desc: 'studentW2AchievementHeaderTitle',
      args: [],
    );
  }

  /// `Couldn't load achievements`
  String get studentW2AchievementLoadFailed {
    return Intl.message(
      'Couldn\'t load achievements',
      name: 'studentW2AchievementLoadFailed',
      desc: 'studentW2AchievementLoadFailed',
      args: [],
    );
  }

  /// `No badges in this category yet`
  String get studentW2BadgeCategoryEmpty {
    return Intl.message(
      'No badges in this category yet',
      name: 'studentW2BadgeCategoryEmpty',
      desc: 'studentW2BadgeCategoryEmpty',
      args: [],
    );
  }

  /// `No description yet`
  String get studentW2BadgeNoDescription {
    return Intl.message(
      'No description yet',
      name: 'studentW2BadgeNoDescription',
      desc: 'studentW2BadgeNoDescription',
      args: [],
    );
  }

  /// `Earned`
  String get studentW2BadgeEarned {
    return Intl.message(
      'Earned',
      name: 'studentW2BadgeEarned',
      desc: 'studentW2BadgeEarned',
      args: [],
    );
  }

  /// `Locked`
  String get studentW2BadgeLocked {
    return Intl.message(
      'Locked',
      name: 'studentW2BadgeLocked',
      desc: 'studentW2BadgeLocked',
      args: [],
    );
  }

  /// `No badges unlocked yet`
  String get studentW2RecentBadgesEmptyTitle {
    return Intl.message(
      'No badges unlocked yet',
      name: 'studentW2RecentBadgesEmptyTitle',
      desc: 'studentW2RecentBadgesEmptyTitle',
      args: [],
    );
  }

  /// `Complete lessons to earn your first badge!`
  String get studentW2RecentBadgesEmptyHint {
    return Intl.message(
      'Complete lessons to earn your first badge!',
      name: 'studentW2RecentBadgesEmptyHint',
      desc: 'studentW2RecentBadgesEmptyHint',
      args: [],
    );
  }

  /// `HALL OF FAME`
  String get studentW2HallOfFameLabel {
    return Intl.message(
      'HALL OF FAME',
      name: 'studentW2HallOfFameLabel',
      desc: 'studentW2HallOfFameLabel',
      args: [],
    );
  }

  /// `Student Honor Board`
  String get studentW2HallOfFameTitle {
    return Intl.message(
      'Student Honor Board',
      name: 'studentW2HallOfFameTitle',
      desc: 'studentW2HallOfFameTitle',
      args: [],
    );
  }

  /// `Unlocked {earned}/{total} badges`
  String studentW2BadgesUnlocked(int earned, int total) {
    return Intl.message(
      'Unlocked $earned/$total badges',
      name: 'studentW2BadgesUnlocked',
      desc: 'studentW2BadgesUnlocked',
      args: [earned, total],
    );
  }

  /// `{percent}% complete`
  String studentW2PercentComplete(int percent) {
    return Intl.message(
      '$percent% complete',
      name: 'studentW2PercentComplete',
      desc: 'studentW2PercentComplete',
      args: [percent],
    );
  }

  /// `📚 Learning`
  String get studentW2BadgePillLearning {
    return Intl.message(
      '📚 Learning',
      name: 'studentW2BadgePillLearning',
      desc: 'studentW2BadgePillLearning',
      args: [],
    );
  }

  /// `⚡ Habits`
  String get studentW2BadgePillHabit {
    return Intl.message(
      '⚡ Habits',
      name: 'studentW2BadgePillHabit',
      desc: 'studentW2BadgePillHabit',
      args: [],
    );
  }

  /// `⭐ Feats`
  String get studentW2BadgePillFeat {
    return Intl.message(
      '⭐ Feats',
      name: 'studentW2BadgePillFeat',
      desc: 'studentW2BadgePillFeat',
      args: [],
    );
  }

  /// `Platinum tier`
  String get studentW2TierPlatinum {
    return Intl.message(
      'Platinum tier',
      name: 'studentW2TierPlatinum',
      desc: 'studentW2TierPlatinum',
      args: [],
    );
  }

  /// `Gold tier`
  String get studentW2TierGold {
    return Intl.message(
      'Gold tier',
      name: 'studentW2TierGold',
      desc: 'studentW2TierGold',
      args: [],
    );
  }

  /// `Silver tier`
  String get studentW2TierSilver {
    return Intl.message(
      'Silver tier',
      name: 'studentW2TierSilver',
      desc: 'studentW2TierSilver',
      args: [],
    );
  }

  /// `Bronze tier`
  String get studentW2TierBronze {
    return Intl.message(
      'Bronze tier',
      name: 'studentW2TierBronze',
      desc: 'studentW2TierBronze',
      args: [],
    );
  }

  /// `{version} ({build})`
  String studentW2AppVersion(String version, String build) {
    return Intl.message(
      '$version ($build)',
      name: 'studentW2AppVersion',
      desc: 'studentW2AppVersion',
      args: [version, build],
    );
  }

  /// `Copy certificate number`
  String get studentW2CopyCertificateCode {
    return Intl.message(
      'Copy certificate number',
      name: 'studentW2CopyCertificateCode',
      desc: 'studentW2CopyCertificateCode',
      args: [],
    );
  }

  /// `Couldn't copy, please try again`
  String get studentW2CopyFailed {
    return Intl.message(
      'Couldn\'t copy, please try again',
      name: 'studentW2CopyFailed',
      desc: 'studentW2CopyFailed',
      args: [],
    );
  }

  /// `Friends`
  String get studentFriendsTitle {
    return Intl.message(
      'Friends',
      name: 'studentFriendsTitle',
      desc: 'studentFriendsTitle',
      args: [],
    );
  }

  /// `Friends`
  String get studentFriendsTabFriends {
    return Intl.message(
      'Friends',
      name: 'studentFriendsTabFriends',
      desc: 'studentFriendsTabFriends',
      args: [],
    );
  }

  /// `Friends ({count})`
  String studentFriendsTabFriendsCount(int count) {
    return Intl.message(
      'Friends ($count)',
      name: 'studentFriendsTabFriendsCount',
      desc: 'studentFriendsTabFriendsCount',
      args: [count],
    );
  }

  /// `Requests`
  String get studentFriendsTabRequests {
    return Intl.message(
      'Requests',
      name: 'studentFriendsTabRequests',
      desc: 'studentFriendsTabRequests',
      args: [],
    );
  }

  /// `Requests ({count})`
  String studentFriendsTabRequestsCount(int count) {
    return Intl.message(
      'Requests ($count)',
      name: 'studentFriendsTabRequestsCount',
      desc: 'studentFriendsTabRequestsCount',
      args: [count],
    );
  }

  /// `Find people`
  String get studentFriendsTabSearch {
    return Intl.message(
      'Find people',
      name: 'studentFriendsTabSearch',
      desc: 'studentFriendsTabSearch',
      args: [],
    );
  }

  /// `Blocked`
  String get studentFriendsTabBlocked {
    return Intl.message(
      'Blocked',
      name: 'studentFriendsTabBlocked',
      desc: 'studentFriendsTabBlocked',
      args: [],
    );
  }

  /// `Search your friends`
  String get studentFriendFilterHint {
    return Intl.message(
      'Search your friends',
      name: 'studentFriendFilterHint',
      desc: 'studentFriendFilterHint',
      args: [],
    );
  }

  /// `You have no friends yet. Find classmates and send them a request.`
  String get studentFriendEmpty {
    return Intl.message(
      'You have no friends yet. Find classmates and send them a request.',
      name: 'studentFriendEmpty',
      desc: 'studentFriendEmpty',
      args: [],
    );
  }

  /// `No friends match your search`
  String get studentFriendEmptyFiltered {
    return Intl.message(
      'No friends match your search',
      name: 'studentFriendEmptyFiltered',
      desc: 'studentFriendEmptyFiltered',
      args: [],
    );
  }

  /// `Find friends`
  String get studentFriendFindPeople {
    return Intl.message(
      'Find friends',
      name: 'studentFriendFindPeople',
      desc: 'studentFriendFindPeople',
      args: [],
    );
  }

  /// `Received`
  String get studentFriendRequestsIncoming {
    return Intl.message(
      'Received',
      name: 'studentFriendRequestsIncoming',
      desc: 'studentFriendRequestsIncoming',
      args: [],
    );
  }

  /// `Sent`
  String get studentFriendRequestsOutgoing {
    return Intl.message(
      'Sent',
      name: 'studentFriendRequestsOutgoing',
      desc: 'studentFriendRequestsOutgoing',
      args: [],
    );
  }

  /// `No friend requests yet`
  String get studentFriendRequestsIncomingEmpty {
    return Intl.message(
      'No friend requests yet',
      name: 'studentFriendRequestsIncomingEmpty',
      desc: 'studentFriendRequestsIncomingEmpty',
      args: [],
    );
  }

  /// `No pending sent requests`
  String get studentFriendRequestsOutgoingEmpty {
    return Intl.message(
      'No pending sent requests',
      name: 'studentFriendRequestsOutgoingEmpty',
      desc: 'studentFriendRequestsOutgoingEmpty',
      args: [],
    );
  }

  /// `You haven't blocked anyone`
  String get studentFriendBlockedEmpty {
    return Intl.message(
      'You haven\'t blocked anyone',
      name: 'studentFriendBlockedEmpty',
      desc: 'studentFriendBlockedEmpty',
      args: [],
    );
  }

  /// `Search students by name`
  String get studentFriendSearchHint {
    return Intl.message(
      'Search students by name',
      name: 'studentFriendSearchHint',
      desc: 'studentFriendSearchHint',
      args: [],
    );
  }

  /// `Type at least {count} characters to search`
  String studentFriendSearchMinChars(int count) {
    return Intl.message(
      'Type at least $count characters to search',
      name: 'studentFriendSearchMinChars',
      desc: 'studentFriendSearchMinChars',
      args: [count],
    );
  }

  /// `No matching students found`
  String get studentFriendSearchEmpty {
    return Intl.message(
      'No matching students found',
      name: 'studentFriendSearchEmpty',
      desc: 'studentFriendSearchEmpty',
      args: [],
    );
  }

  /// `Add friend`
  String get studentFriendAdd {
    return Intl.message(
      'Add friend',
      name: 'studentFriendAdd',
      desc: 'studentFriendAdd',
      args: [],
    );
  }

  /// `Sent · Cancel`
  String get studentFriendCancelRequest {
    return Intl.message(
      'Sent · Cancel',
      name: 'studentFriendCancelRequest',
      desc: 'studentFriendCancelRequest',
      args: [],
    );
  }

  /// `Accept`
  String get studentFriendAccept {
    return Intl.message(
      'Accept',
      name: 'studentFriendAccept',
      desc: 'studentFriendAccept',
      args: [],
    );
  }

  /// `Decline`
  String get studentFriendDecline {
    return Intl.message(
      'Decline',
      name: 'studentFriendDecline',
      desc: 'studentFriendDecline',
      args: [],
    );
  }

  /// `Cancel request`
  String get studentFriendCancel {
    return Intl.message(
      'Cancel request',
      name: 'studentFriendCancel',
      desc: 'studentFriendCancel',
      args: [],
    );
  }

  /// `Friends`
  String get studentFriendFriends {
    return Intl.message(
      'Friends',
      name: 'studentFriendFriends',
      desc: 'studentFriendFriends',
      args: [],
    );
  }

  /// `Message`
  String get studentFriendMessage {
    return Intl.message(
      'Message',
      name: 'studentFriendMessage',
      desc: 'studentFriendMessage',
      args: [],
    );
  }

  /// `Unfriend`
  String get studentFriendUnfriend {
    return Intl.message(
      'Unfriend',
      name: 'studentFriendUnfriend',
      desc: 'studentFriendUnfriend',
      args: [],
    );
  }

  /// `Block`
  String get studentFriendBlock {
    return Intl.message(
      'Block',
      name: 'studentFriendBlock',
      desc: 'studentFriendBlock',
      args: [],
    );
  }

  /// `Unblock`
  String get studentFriendUnblock {
    return Intl.message(
      'Unblock',
      name: 'studentFriendUnblock',
      desc: 'studentFriendUnblock',
      args: [],
    );
  }

  /// `More options`
  String get studentFriendMoreActions {
    return Intl.message(
      'More options',
      name: 'studentFriendMoreActions',
      desc: 'studentFriendMoreActions',
      args: [],
    );
  }

  /// `Reload friendship status`
  String get studentFriendRetryStatus {
    return Intl.message(
      'Reload friendship status',
      name: 'studentFriendRetryStatus',
      desc: 'studentFriendRetryStatus',
      args: [],
    );
  }

  /// `Unfriend?`
  String get studentFriendUnfriendTitle {
    return Intl.message(
      'Unfriend?',
      name: 'studentFriendUnfriendTitle',
      desc: 'studentFriendUnfriendTitle',
      args: [],
    );
  }

  /// `You and {name} will no longer be friends.`
  String studentFriendUnfriendMessage(String name) {
    return Intl.message(
      'You and $name will no longer be friends.',
      name: 'studentFriendUnfriendMessage',
      desc: 'studentFriendUnfriendMessage',
      args: [name],
    );
  }

  /// `Block this user?`
  String get studentFriendBlockTitle {
    return Intl.message(
      'Block this user?',
      name: 'studentFriendBlockTitle',
      desc: 'studentFriendBlockTitle',
      args: [],
    );
  }

  /// `{name} will be removed from your friends, can't send you requests and won't appear in your searches.`
  String studentFriendBlockMessage(String name) {
    return Intl.message(
      '$name will be removed from your friends, can\'t send you requests and won\'t appear in your searches.',
      name: 'studentFriendBlockMessage',
      desc: 'studentFriendBlockMessage',
      args: [name],
    );
  }

  /// `Load more`
  String get studentFriendLoadMore {
    return Intl.message(
      'Load more',
      name: 'studentFriendLoadMore',
      desc: 'studentFriendLoadMore',
      args: [],
    );
  }

  /// `Couldn't load more.`
  String get studentFriendLoadMoreFailed {
    return Intl.message(
      'Couldn\'t load more.',
      name: 'studentFriendLoadMoreFailed',
      desc: 'studentFriendLoadMoreFailed',
      args: [],
    );
  }

  /// `Couldn't refresh.`
  String get studentFriendRefreshFailed {
    return Intl.message(
      'Couldn\'t refresh.',
      name: 'studentFriendRefreshFailed',
      desc: 'studentFriendRefreshFailed',
      args: [],
    );
  }

  /// `You can't add yourself as a friend`
  String get studentFriendErrorSelf {
    return Intl.message(
      'You can\'t add yourself as a friend',
      name: 'studentFriendErrorSelf',
      desc: 'studentFriendErrorSelf',
      args: [],
    );
  }

  /// `Friends are only available for students`
  String get studentFriendErrorRole {
    return Intl.message(
      'Friends are only available for students',
      name: 'studentFriendErrorRole',
      desc: 'studentFriendErrorRole',
      args: [],
    );
  }

  /// `You can't send a friend request to this person`
  String get studentFriendErrorNotAllowed {
    return Intl.message(
      'You can\'t send a friend request to this person',
      name: 'studentFriendErrorNotAllowed',
      desc: 'studentFriendErrorNotAllowed',
      args: [],
    );
  }

  /// `User not found`
  String get studentFriendErrorUserNotFound {
    return Intl.message(
      'User not found',
      name: 'studentFriendErrorUserNotFound',
      desc: 'studentFriendErrorUserNotFound',
      args: [],
    );
  }

  /// `This request is no longer pending`
  String get studentFriendErrorRequestGone {
    return Intl.message(
      'This request is no longer pending',
      name: 'studentFriendErrorRequestGone',
      desc: 'studentFriendErrorRequestGone',
      args: [],
    );
  }

  /// `You are not friends`
  String get studentFriendErrorNotFriends {
    return Intl.message(
      'You are not friends',
      name: 'studentFriendErrorNotFriends',
      desc: 'studentFriendErrorNotFriends',
      args: [],
    );
  }

  /// `You are already friends`
  String get studentFriendErrorAlreadyFriends {
    return Intl.message(
      'You are already friends',
      name: 'studentFriendErrorAlreadyFriends',
      desc: 'studentFriendErrorAlreadyFriends',
      args: [],
    );
  }

  /// `You already sent this person a request`
  String get studentFriendErrorRequestExists {
    return Intl.message(
      'You already sent this person a request',
      name: 'studentFriendErrorRequestExists',
      desc: 'studentFriendErrorRequestExists',
      args: [],
    );
  }

  /// `You can't send this person a request right now. Please try again later`
  String get studentFriendErrorCooldown {
    return Intl.message(
      'You can\'t send this person a request right now. Please try again later',
      name: 'studentFriendErrorCooldown',
      desc: 'studentFriendErrorCooldown',
      args: [],
    );
  }

  /// `One of you has reached the maximum number of friends`
  String get studentFriendErrorLimit {
    return Intl.message(
      'One of you has reached the maximum number of friends',
      name: 'studentFriendErrorLimit',
      desc: 'studentFriendErrorLimit',
      args: [],
    );
  }

  /// `You've sent too many requests in the last 24 hours`
  String get studentFriendErrorDailyLimit {
    return Intl.message(
      'You\'ve sent too many requests in the last 24 hours',
      name: 'studentFriendErrorDailyLimit',
      desc: 'studentFriendErrorDailyLimit',
      args: [],
    );
  }

  /// `You have too many pending requests`
  String get studentFriendErrorPendingLimit {
    return Intl.message(
      'You have too many pending requests',
      name: 'studentFriendErrorPendingLimit',
      desc: 'studentFriendErrorPendingLimit',
      args: [],
    );
  }

  /// `You're doing that too fast. Please wait about a minute and try again.`
  String get studentFriendErrorRateLimited {
    return Intl.message(
      'You\'re doing that too fast. Please wait about a minute and try again.',
      name: 'studentFriendErrorRateLimited',
      desc: 'studentFriendErrorRateLimited',
      args: [],
    );
  }

  /// `[Image]`
  String get studentW1ArticleImage {
    return Intl.message(
      '[Image]',
      name: 'studentW1ArticleImage',
      desc: 'Article placeholder for an image without alt text',
      args: [],
    );
  }

  /// `[Image: {alt}]`
  String studentW1ArticleImageAlt(String alt) {
    return Intl.message(
      '[Image: $alt]',
      name: 'studentW1ArticleImageAlt',
      desc: 'Article placeholder for an image with alt text',
      args: [alt],
    );
  }

  /// `AI assistant`
  String get studentAiTitle {
    return Intl.message(
      'AI assistant',
      name: 'studentAiTitle',
      desc: 'studentAiTitle',
      args: [],
    );
  }

  /// `New conversation`
  String get studentAiNewChat {
    return Intl.message(
      'New conversation',
      name: 'studentAiNewChat',
      desc: 'studentAiNewChat',
      args: [],
    );
  }

  /// `Ask the AI assistant about your lessons`
  String get studentAiEmptyTitle {
    return Intl.message(
      'Ask the AI assistant about your lessons',
      name: 'studentAiEmptyTitle',
      desc: 'studentAiEmptyTitle',
      args: [],
    );
  }

  /// `Answers are AI-generated and may be inaccurate. Double-check important information.`
  String get studentAiDisclaimer {
    return Intl.message(
      'Answers are AI-generated and may be inaccurate. Double-check important information.',
      name: 'studentAiDisclaimer',
      desc: 'studentAiDisclaimer',
      args: [],
    );
  }

  /// `Type your question…`
  String get studentAiInputHint {
    return Intl.message(
      'Type your question…',
      name: 'studentAiInputHint',
      desc: 'studentAiInputHint',
      args: [],
    );
  }

  /// `Send`
  String get studentAiSend {
    return Intl.message(
      'Send',
      name: 'studentAiSend',
      desc: 'studentAiSend',
      args: [],
    );
  }

  /// `Stop answering`
  String get studentAiStop {
    return Intl.message(
      'Stop answering',
      name: 'studentAiStop',
      desc: 'studentAiStop',
      args: [],
    );
  }

  /// `Answering…`
  String get studentAiThinking {
    return Intl.message(
      'Answering…',
      name: 'studentAiThinking',
      desc: 'studentAiThinking',
      args: [],
    );
  }

  /// `Stopped`
  String get studentAiStopped {
    return Intl.message(
      'Stopped',
      name: 'studentAiStopped',
      desc: 'studentAiStopped',
      args: [],
    );
  }

  /// `Try again`
  String get studentAiRetry {
    return Intl.message(
      'Try again',
      name: 'studentAiRetry',
      desc: 'studentAiRetry',
      args: [],
    );
  }

  /// `Asking about: {title}`
  String studentAiAskingAbout(String title) {
    return Intl.message(
      'Asking about: $title',
      name: 'studentAiAskingAbout',
      desc: 'studentAiAskingAbout',
      args: [title],
    );
  }

  /// `Remove lesson context`
  String get studentAiRemoveContext {
    return Intl.message(
      'Remove lesson context',
      name: 'studentAiRemoveContext',
      desc: 'studentAiRemoveContext',
      args: [],
    );
  }

  /// `You're sending too fast. Try again in {seconds, plural, =1{1 second} other{{seconds} seconds}}.`
  String studentAiRateLimited(int seconds) {
    return Intl.message(
      'You\'re sending too fast. Try again in ${Intl.plural(seconds, one: '1 second', other: '$seconds seconds')}.',
      name: 'studentAiRateLimited',
      desc: 'studentAiRateLimited',
      args: [seconds],
    );
  }

  /// `You're sending too fast. Please try again in a few minutes.`
  String get studentAiRateLimitedNoTime {
    return Intl.message(
      'You\'re sending too fast. Please try again in a few minutes.',
      name: 'studentAiRateLimitedNoTime',
      desc: 'studentAiRateLimitedNoTime',
      args: [],
    );
  }

  /// `The AI assistant is temporarily unavailable. Please try again later.`
  String get studentAiUnavailable {
    return Intl.message(
      'The AI assistant is temporarily unavailable. Please try again later.',
      name: 'studentAiUnavailable',
      desc: 'studentAiUnavailable',
      args: [],
    );
  }

  /// `The answer was interrupted.`
  String get studentAiInterrupted {
    return Intl.message(
      'The answer was interrupted.',
      name: 'studentAiInterrupted',
      desc: 'studentAiInterrupted',
      args: [],
    );
  }

  /// `Questions must be 1 to 4000 characters.`
  String get studentAiInvalidMessage {
    return Intl.message(
      'Questions must be 1 to 4000 characters.',
      name: 'studentAiInvalidMessage',
      desc: 'studentAiInvalidMessage',
      args: [],
    );
  }

  /// `Copy code`
  String get studentAiCopyCode {
    return Intl.message(
      'Copy code',
      name: 'studentAiCopyCode',
      desc: 'studentAiCopyCode',
      args: [],
    );
  }

  /// `Copied`
  String get studentAiCopied {
    return Intl.message(
      'Copied',
      name: 'studentAiCopied',
      desc: 'studentAiCopied',
      args: [],
    );
  }

  /// `Code`
  String get studentAiCode {
    return Intl.message(
      'Code',
      name: 'studentAiCode',
      desc: 'studentAiCode',
      args: [],
    );
  }

  /// `You`
  String get studentAiYou {
    return Intl.message(
      'You',
      name: 'studentAiYou',
      desc: 'studentAiYou',
      args: [],
    );
  }

  /// `Couldn't open the link`
  String get studentAiOpenLinkFailed {
    return Intl.message(
      'Couldn\'t open the link',
      name: 'studentAiOpenLinkFailed',
      desc: 'studentAiOpenLinkFailed',
      args: [],
    );
  }

  /// `this person`
  String get studentFriendThisPerson {
    return Intl.message(
      'this person',
      name: 'studentFriendThisPerson',
      desc: 'studentFriendThisPerson',
      args: [],
    );
  }

  /// `Today`
  String get studentMsgToday {
    return Intl.message(
      'Today',
      name: 'studentMsgToday',
      desc: 'studentMsgToday',
      args: [],
    );
  }

  /// `Yesterday`
  String get studentMsgYesterday {
    return Intl.message(
      'Yesterday',
      name: 'studentMsgYesterday',
      desc: 'studentMsgYesterday',
      args: [],
    );
  }

  /// `edited`
  String get studentMsgEdited {
    return Intl.message(
      'edited',
      name: 'studentMsgEdited',
      desc: 'studentMsgEdited',
      args: [],
    );
  }

  /// `Sending…`
  String get studentMsgSending {
    return Intl.message(
      'Sending…',
      name: 'studentMsgSending',
      desc: 'studentMsgSending',
      args: [],
    );
  }

  /// `Not sent. Tap to retry`
  String get studentMsgSendFailed {
    return Intl.message(
      'Not sent. Tap to retry',
      name: 'studentMsgSendFailed',
      desc: 'studentMsgSendFailed',
      args: [],
    );
  }

  /// `Type a message…`
  String get studentMsgComposerHint {
    return Intl.message(
      'Type a message…',
      name: 'studentMsgComposerHint',
      desc: 'studentMsgComposerHint',
      args: [],
    );
  }

  /// `Send`
  String get studentMsgSend {
    return Intl.message(
      'Send',
      name: 'studentMsgSend',
      desc: 'studentMsgSend',
      args: [],
    );
  }

  /// `{name} is typing…`
  String studentMsgTypingOne(String name) {
    return Intl.message(
      '$name is typing…',
      name: 'studentMsgTypingOne',
      desc: 'studentMsgTypingOne',
      args: [name],
    );
  }

  /// `Several people are typing…`
  String get studentMsgTypingMany {
    return Intl.message(
      'Several people are typing…',
      name: 'studentMsgTypingMany',
      desc: 'studentMsgTypingMany',
      args: [],
    );
  }

  /// `Someone is typing…`
  String get studentMsgTypingSomeone {
    return Intl.message(
      'Someone is typing…',
      name: 'studentMsgTypingSomeone',
      desc: 'studentMsgTypingSomeone',
      args: [],
    );
  }

  /// `Pinned message`
  String get studentMsgPinned {
    return Intl.message(
      'Pinned message',
      name: 'studentMsgPinned',
      desc: 'studentMsgPinned',
      args: [],
    );
  }

  /// `Editing message`
  String get studentMsgEditing {
    return Intl.message(
      'Editing message',
      name: 'studentMsgEditing',
      desc: 'studentMsgEditing',
      args: [],
    );
  }

  /// `Cancel editing`
  String get studentMsgCancelEdit {
    return Intl.message(
      'Cancel editing',
      name: 'studentMsgCancelEdit',
      desc: 'studentMsgCancelEdit',
      args: [],
    );
  }

  /// `Sent an attachment`
  String get studentMsgAttachment {
    return Intl.message(
      'Sent an attachment',
      name: 'studentMsgAttachment',
      desc: 'studentMsgAttachment',
      args: [],
    );
  }

  /// `Messages`
  String get studentMsgTitle {
    return Intl.message(
      'Messages',
      name: 'studentMsgTitle',
      desc: 'studentMsgTitle',
      args: [],
    );
  }

  /// `Search conversations and messages`
  String get studentMsgSearchHint {
    return Intl.message(
      'Search conversations and messages',
      name: 'studentMsgSearchHint',
      desc: 'studentMsgSearchHint',
      args: [],
    );
  }

  /// `No conversations yet`
  String get studentMsgEmpty {
    return Intl.message(
      'No conversations yet',
      name: 'studentMsgEmpty',
      desc: 'studentMsgEmpty',
      args: [],
    );
  }

  /// `No matching conversations`
  String get studentMsgNoMatch {
    return Intl.message(
      'No matching conversations',
      name: 'studentMsgNoMatch',
      desc: 'studentMsgNoMatch',
      args: [],
    );
  }

  /// `Matching messages`
  String get studentMsgSearchMessagesSection {
    return Intl.message(
      'Matching messages',
      name: 'studentMsgSearchMessagesSection',
      desc: 'studentMsgSearchMessagesSection',
      args: [],
    );
  }

  /// `Conversations`
  String get studentMsgSearchConversationsSection {
    return Intl.message(
      'Conversations',
      name: 'studentMsgSearchConversationsSection',
      desc: 'studentMsgSearchConversationsSection',
      args: [],
    );
  }

  /// `No messages found`
  String get studentMsgSearchNoResult {
    return Intl.message(
      'No messages found',
      name: 'studentMsgSearchNoResult',
      desc: 'studentMsgSearchNoResult',
      args: [],
    );
  }

  /// `No messages yet`
  String get studentMsgNoMessagesYet {
    return Intl.message(
      'No messages yet',
      name: 'studentMsgNoMessagesYet',
      desc: 'studentMsgNoMessagesYet',
      args: [],
    );
  }

  /// `Open to view messages`
  String get studentMsgPreviewFallback {
    return Intl.message(
      'Open to view messages',
      name: 'studentMsgPreviewFallback',
      desc: 'studentMsgPreviewFallback',
      args: [],
    );
  }

  /// `You: {text}`
  String studentMsgYou(String text) {
    return Intl.message(
      'You: $text',
      name: 'studentMsgYou',
      desc: 'studentMsgYou',
      args: [text],
    );
  }

  /// `Pin`
  String get studentMsgPin {
    return Intl.message(
      'Pin',
      name: 'studentMsgPin',
      desc: 'studentMsgPin',
      args: [],
    );
  }

  /// `Unpin`
  String get studentMsgUnpin {
    return Intl.message(
      'Unpin',
      name: 'studentMsgUnpin',
      desc: 'studentMsgUnpin',
      args: [],
    );
  }

  /// `Mute notifications`
  String get studentMsgMute {
    return Intl.message(
      'Mute notifications',
      name: 'studentMsgMute',
      desc: 'studentMsgMute',
      args: [],
    );
  }

  /// `Unmute notifications`
  String get studentMsgUnmute {
    return Intl.message(
      'Unmute notifications',
      name: 'studentMsgUnmute',
      desc: 'studentMsgUnmute',
      args: [],
    );
  }

  /// `Muted`
  String get studentMsgMuted {
    return Intl.message(
      'Muted',
      name: 'studentMsgMuted',
      desc: 'studentMsgMuted',
      args: [],
    );
  }

  /// `Pinned`
  String get studentMsgPinnedConversation {
    return Intl.message(
      'Pinned',
      name: 'studentMsgPinnedConversation',
      desc: 'studentMsgPinnedConversation',
      args: [],
    );
  }

  /// `Group`
  String get studentMsgGroup {
    return Intl.message(
      'Group',
      name: 'studentMsgGroup',
      desc: 'studentMsgGroup',
      args: [],
    );
  }

  /// `User`
  String get studentMsgUnknownUser {
    return Intl.message(
      'User',
      name: 'studentMsgUnknownUser',
      desc: 'studentMsgUnknownUser',
      args: [],
    );
  }

  /// `Edit`
  String get studentMsgEdit {
    return Intl.message(
      'Edit',
      name: 'studentMsgEdit',
      desc: 'studentMsgEdit',
      args: [],
    );
  }

  /// `Delete`
  String get studentMsgDelete {
    return Intl.message(
      'Delete',
      name: 'studentMsgDelete',
      desc: 'studentMsgDelete',
      args: [],
    );
  }

  /// `Copy`
  String get studentMsgCopy {
    return Intl.message(
      'Copy',
      name: 'studentMsgCopy',
      desc: 'studentMsgCopy',
      args: [],
    );
  }

  /// `Copied`
  String get studentMsgCopied {
    return Intl.message(
      'Copied',
      name: 'studentMsgCopied',
      desc: 'studentMsgCopied',
      args: [],
    );
  }

  /// `Delete message?`
  String get studentMsgDeleteTitle {
    return Intl.message(
      'Delete message?',
      name: 'studentMsgDeleteTitle',
      desc: 'studentMsgDeleteTitle',
      args: [],
    );
  }

  /// `This message will be removed for everyone.`
  String get studentMsgDeleteMessage {
    return Intl.message(
      'This message will be removed for everyone.',
      name: 'studentMsgDeleteMessage',
      desc: 'studentMsgDeleteMessage',
      args: [],
    );
  }

  /// `Remove`
  String get studentMsgDiscard {
    return Intl.message(
      'Remove',
      name: 'studentMsgDiscard',
      desc: 'studentMsgDiscard',
      args: [],
    );
  }

  /// `Send again`
  String get studentMsgRetry {
    return Intl.message(
      'Send again',
      name: 'studentMsgRetry',
      desc: 'studentMsgRetry',
      args: [],
    );
  }

  /// `You can't send messages in this conversation.`
  String get studentMsgBlocked {
    return Intl.message(
      'You can\'t send messages in this conversation.',
      name: 'studentMsgBlocked',
      desc: 'studentMsgBlocked',
      args: [],
    );
  }

  /// `Action failed.`
  String get studentMsgActionFailed {
    return Intl.message(
      'Action failed.',
      name: 'studentMsgActionFailed',
      desc: 'studentMsgActionFailed',
      args: [],
    );
  }

  /// `Conversation not found or you are no longer a member.`
  String get studentMsgNotFound {
    return Intl.message(
      'Conversation not found or you are no longer a member.',
      name: 'studentMsgNotFound',
      desc: 'studentMsgNotFound',
      args: [],
    );
  }

  /// `You can only message teachers of your courses, linked parents, friends or admins.`
  String get studentMsgNotAllowed {
    return Intl.message(
      'You can only message teachers of your courses, linked parents, friends or admins.',
      name: 'studentMsgNotAllowed',
      desc: 'studentMsgNotAllowed',
      args: [],
    );
  }

  /// `Online`
  String get studentMsgOnline {
    return Intl.message(
      'Online',
      name: 'studentMsgOnline',
      desc: 'studentMsgOnline',
      args: [],
    );
  }

  /// `{count, plural, =1{1 member} other{{count} members}}`
  String studentMsgMembers(int count) {
    return Intl.plural(
      count,
      one: '1 member',
      other: '$count members',
      name: 'studentMsgMembers',
      desc: 'studentMsgMembers',
      args: [count],
    );
  }

  /// `Couldn't open the conversation.`
  String get studentMsgOpenFailed {
    return Intl.message(
      'Couldn\'t open the conversation.',
      name: 'studentMsgOpenFailed',
      desc: 'studentMsgOpenFailed',
      args: [],
    );
  }

  /// `Messages, {count} unread`
  String studentMsgUnreadBadge(int count) {
    return Intl.message(
      'Messages, $count unread',
      name: 'studentMsgUnreadBadge',
      desc: 'studentMsgUnreadBadge',
      args: [count],
    );
  }

  /// `Message is too long`
  String get studentMsgTooLong {
    return Intl.message(
      'Message is too long',
      name: 'studentMsgTooLong',
      desc: 'studentMsgTooLong',
      args: [],
    );
  }

  /// `More options`
  String get studentMsgMore {
    return Intl.message(
      'More options',
      name: 'studentMsgMore',
      desc: 'studentMsgMore',
      args: [],
    );
  }

  /// `Chat`
  String get studentLiveTabChat {
    return Intl.message(
      'Chat',
      name: 'studentLiveTabChat',
      desc: 'studentLiveTabChat',
      args: [],
    );
  }

  /// `Whiteboard`
  String get studentLiveTabWhiteboard {
    return Intl.message(
      'Whiteboard',
      name: 'studentLiveTabWhiteboard',
      desc: 'studentLiveTabWhiteboard',
      args: [],
    );
  }

  /// `Participants`
  String get studentLiveTabParticipants {
    return Intl.message(
      'Participants',
      name: 'studentLiveTabParticipants',
      desc: 'studentLiveTabParticipants',
      args: [],
    );
  }

  /// `No messages yet. Say hi to the class!`
  String get studentLiveChatEmpty {
    return Intl.message(
      'No messages yet. Say hi to the class!',
      name: 'studentLiveChatEmpty',
      desc: 'studentLiveChatEmpty',
      args: [],
    );
  }

  /// `Message the class…`
  String get studentLiveChatHint {
    return Intl.message(
      'Message the class…',
      name: 'studentLiveChatHint',
      desc: 'studentLiveChatHint',
      args: [],
    );
  }

  /// `Send`
  String get studentLiveChatSend {
    return Intl.message(
      'Send',
      name: 'studentLiveChatSend',
      desc: 'studentLiveChatSend',
      args: [],
    );
  }

  /// `Load older messages`
  String get studentLiveChatLoadOlder {
    return Intl.message(
      'Load older messages',
      name: 'studentLiveChatLoadOlder',
      desc: 'studentLiveChatLoadOlder',
      args: [],
    );
  }

  /// `Couldn't load the chat.`
  String get studentLiveChatLoadError {
    return Intl.message(
      'Couldn\'t load the chat.',
      name: 'studentLiveChatLoadError',
      desc: 'studentLiveChatLoadError',
      args: [],
    );
  }

  /// `Pinned`
  String get studentLiveChatPinned {
    return Intl.message(
      'Pinned',
      name: 'studentLiveChatPinned',
      desc: 'studentLiveChatPinned',
      args: [],
    );
  }

  /// `You`
  String get studentLiveChatYou {
    return Intl.message(
      'You',
      name: 'studentLiveChatYou',
      desc: 'studentLiveChatYou',
      args: [],
    );
  }

  /// `Class member`
  String get studentLiveChatUnknownSender {
    return Intl.message(
      'Class member',
      name: 'studentLiveChatUnknownSender',
      desc: 'studentLiveChatUnknownSender',
      args: [],
    );
  }

  /// `Messages can be at most {max} characters.`
  String studentLiveChatTooLong(int max) {
    return Intl.message(
      'Messages can be at most $max characters.',
      name: 'studentLiveChatTooLong',
      desc: 'studentLiveChatTooLong',
      args: [max],
    );
  }

  /// `You just sent this message.`
  String get studentLiveChatRepeated {
    return Intl.message(
      'You just sent this message.',
      name: 'studentLiveChatRepeated',
      desc: 'studentLiveChatRepeated',
      args: [],
    );
  }

  /// `Sending…`
  String get studentLiveChatSending {
    return Intl.message(
      'Sending…',
      name: 'studentLiveChatSending',
      desc: 'studentLiveChatSending',
      args: [],
    );
  }

  /// `The teacher hasn't drawn anything yet.`
  String get studentLiveWhiteboardEmpty {
    return Intl.message(
      'The teacher hasn\'t drawn anything yet.',
      name: 'studentLiveWhiteboardEmpty',
      desc: 'studentLiveWhiteboardEmpty',
      args: [],
    );
  }

  /// `Couldn't load the whiteboard.`
  String get studentLiveWhiteboardError {
    return Intl.message(
      'Couldn\'t load the whiteboard.',
      name: 'studentLiveWhiteboardError',
      desc: 'studentLiveWhiteboardError',
      args: [],
    );
  }

  /// `View only · Pinch to zoom`
  String get studentLiveWhiteboardViewOnly {
    return Intl.message(
      'View only · Pinch to zoom',
      name: 'studentLiveWhiteboardViewOnly',
      desc: 'studentLiveWhiteboardViewOnly',
      args: [],
    );
  }

  /// `The teacher has locked the board`
  String get studentLiveWhiteboardLocked {
    return Intl.message(
      'The teacher has locked the board',
      name: 'studentLiveWhiteboardLocked',
      desc: 'studentLiveWhiteboardLocked',
      args: [],
    );
  }

  /// `{count, plural, =1{1 person in the room} other{{count} people in the room}}`
  String studentLiveParticipantsTitle(int count) {
    return Intl.plural(
      count,
      one: '1 person in the room',
      other: '$count people in the room',
      name: 'studentLiveParticipantsTitle',
      desc: 'studentLiveParticipantsTitle',
      args: [count],
    );
  }

  /// `{name} (you)`
  String studentLiveParticipantYou(String name) {
    return Intl.message(
      '$name (you)',
      name: 'studentLiveParticipantYou',
      desc: 'studentLiveParticipantYou',
      args: [name],
    );
  }

  /// `Couldn't load roles. Showing names only.`
  String get studentLiveParticipantsRolesUnavailable {
    return Intl.message(
      'Couldn\'t load roles. Showing names only.',
      name: 'studentLiveParticipantsRolesUnavailable',
      desc: 'studentLiveParticipantsRolesUnavailable',
      args: [],
    );
  }

  /// `Teacher`
  String get studentLiveRoleTeacher {
    return Intl.message(
      'Teacher',
      name: 'studentLiveRoleTeacher',
      desc: 'studentLiveRoleTeacher',
      args: [],
    );
  }

  /// `Assistant`
  String get studentLiveRoleAssistant {
    return Intl.message(
      'Assistant',
      name: 'studentLiveRoleAssistant',
      desc: 'studentLiveRoleAssistant',
      args: [],
    );
  }

  /// `Mute speaker`
  String get studentLiveSpeakerOff {
    return Intl.message(
      'Mute speaker',
      name: 'studentLiveSpeakerOff',
      desc: 'studentLiveSpeakerOff',
      args: [],
    );
  }

  /// `Unmute speaker`
  String get studentLiveSpeakerOn {
    return Intl.message(
      'Unmute speaker',
      name: 'studentLiveSpeakerOn',
      desc: 'studentLiveSpeakerOn',
      args: [],
    );
  }

  /// `Open chat`
  String get studentLiveOpenChat {
    return Intl.message(
      'Open chat',
      name: 'studentLiveOpenChat',
      desc: 'studentLiveOpenChat',
      args: [],
    );
  }

  /// `Close chat`
  String get studentLiveCloseChat {
    return Intl.message(
      'Close chat',
      name: 'studentLiveCloseChat',
      desc: 'studentLiveCloseChat',
      args: [],
    );
  }

  /// `The class has ended`
  String get studentLiveEndedTitle {
    return Intl.message(
      'The class has ended',
      name: 'studentLiveEndedTitle',
      desc: 'studentLiveEndedTitle',
      args: [],
    );
  }

  /// `Thanks for joining. The teacher has ended this class.`
  String get studentLiveEndedBody {
    return Intl.message(
      'Thanks for joining. The teacher has ended this class.',
      name: 'studentLiveEndedBody',
      desc: 'studentLiveEndedBody',
      args: [],
    );
  }

  /// `You left the class`
  String get studentLiveKickedTitle {
    return Intl.message(
      'You left the class',
      name: 'studentLiveKickedTitle',
      desc: 'studentLiveKickedTitle',
      args: [],
    );
  }

  /// `OK`
  String get studentLiveKickedConfirm {
    return Intl.message(
      'OK',
      name: 'studentLiveKickedConfirm',
      desc: 'studentLiveKickedConfirm',
      args: [],
    );
  }

  /// `You can't send this person a request right now. Try again in {time}`
  String studentFriendErrorCooldownAfter(String time) {
    return Intl.message(
      'You can\'t send this person a request right now. Try again in $time',
      name: 'studentFriendErrorCooldownAfter',
      desc: 'studentFriendErrorCooldownAfter',
      args: [time],
    );
  }

  /// `{count, plural, =1{1 second} other{{count} seconds}}`
  String studentFriendDurationSeconds(int count) {
    return Intl.plural(
      count,
      one: '1 second',
      other: '$count seconds',
      name: 'studentFriendDurationSeconds',
      desc: 'studentFriendDurationSeconds',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 minute} other{{count} minutes}}`
  String studentFriendDurationMinutes(int count) {
    return Intl.plural(
      count,
      one: '1 minute',
      other: '$count minutes',
      name: 'studentFriendDurationMinutes',
      desc: 'studentFriendDurationMinutes',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour} other{{count} hours}}`
  String studentFriendDurationHours(int count) {
    return Intl.plural(
      count,
      one: '1 hour',
      other: '$count hours',
      name: 'studentFriendDurationHours',
      desc: 'studentFriendDurationHours',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day} other{{count} days}}`
  String studentFriendDurationDays(int count) {
    return Intl.plural(
      count,
      one: '1 day',
      other: '$count days',
      name: 'studentFriendDurationDays',
      desc: 'studentFriendDurationDays',
      args: [count],
    );
  }

  /// `Study groups`
  String get studentGroupsTitle {
    return Intl.message(
      'Study groups',
      name: 'studentGroupsTitle',
      desc: 'studentGroupsTitle',
      args: [],
    );
  }

  /// `Discover`
  String get studentGroupTabDiscover {
    return Intl.message(
      'Discover',
      name: 'studentGroupTabDiscover',
      desc: 'studentGroupTabDiscover',
      args: [],
    );
  }

  /// `My groups`
  String get studentGroupTabMine {
    return Intl.message(
      'My groups',
      name: 'studentGroupTabMine',
      desc: 'studentGroupTabMine',
      args: [],
    );
  }

  /// `Joined`
  String get studentGroupMineJoined {
    return Intl.message(
      'Joined',
      name: 'studentGroupMineJoined',
      desc: 'studentGroupMineJoined',
      args: [],
    );
  }

  /// `Created by me`
  String get studentGroupMineOwned {
    return Intl.message(
      'Created by me',
      name: 'studentGroupMineOwned',
      desc: 'studentGroupMineOwned',
      args: [],
    );
  }

  /// `Search groups by name or description`
  String get studentGroupSearchHint {
    return Intl.message(
      'Search groups by name or description',
      name: 'studentGroupSearchHint',
      desc: 'studentGroupSearchHint',
      args: [],
    );
  }

  /// `All`
  String get studentGroupFilterAll {
    return Intl.message(
      'All',
      name: 'studentGroupFilterAll',
      desc: 'studentGroupFilterAll',
      args: [],
    );
  }

  /// `Public`
  String get studentGroupPrivacyPublic {
    return Intl.message(
      'Public',
      name: 'studentGroupPrivacyPublic',
      desc: 'studentGroupPrivacyPublic',
      args: [],
    );
  }

  /// `Private`
  String get studentGroupPrivacyPrivate {
    return Intl.message(
      'Private',
      name: 'studentGroupPrivacyPrivate',
      desc: 'studentGroupPrivacyPrivate',
      args: [],
    );
  }

  /// `Secret`
  String get studentGroupPrivacySecret {
    return Intl.message(
      'Secret',
      name: 'studentGroupPrivacySecret',
      desc: 'studentGroupPrivacySecret',
      args: [],
    );
  }

  /// `Anyone can join`
  String get studentGroupPrivacyPublicHint {
    return Intl.message(
      'Anyone can join',
      name: 'studentGroupPrivacyPublicHint',
      desc: 'studentGroupPrivacyPublicHint',
      args: [],
    );
  }

  /// `Joining needs approval`
  String get studentGroupPrivacyPrivateHint {
    return Intl.message(
      'Joining needs approval',
      name: 'studentGroupPrivacyPrivateHint',
      desc: 'studentGroupPrivacyPrivateHint',
      args: [],
    );
  }

  /// `Only invited people can see this group`
  String get studentGroupPrivacySecretHint {
    return Intl.message(
      'Only invited people can see this group',
      name: 'studentGroupPrivacySecretHint',
      desc: 'studentGroupPrivacySecretHint',
      args: [],
    );
  }

  /// `Study group`
  String get studentGroupTypeStudy {
    return Intl.message(
      'Study group',
      name: 'studentGroupTypeStudy',
      desc: 'studentGroupTypeStudy',
      args: [],
    );
  }

  /// `Class group`
  String get studentGroupTypeClass {
    return Intl.message(
      'Class group',
      name: 'studentGroupTypeClass',
      desc: 'studentGroupTypeClass',
      args: [],
    );
  }

  /// `Course group`
  String get studentGroupTypeCourse {
    return Intl.message(
      'Course group',
      name: 'studentGroupTypeCourse',
      desc: 'studentGroupTypeCourse',
      args: [],
    );
  }

  /// `Custom group`
  String get studentGroupTypeCustom {
    return Intl.message(
      'Custom group',
      name: 'studentGroupTypeCustom',
      desc: 'studentGroupTypeCustom',
      args: [],
    );
  }

  /// `Owner`
  String get studentGroupRoleOwner {
    return Intl.message(
      'Owner',
      name: 'studentGroupRoleOwner',
      desc: 'studentGroupRoleOwner',
      args: [],
    );
  }

  /// `Admin`
  String get studentGroupRoleAdmin {
    return Intl.message(
      'Admin',
      name: 'studentGroupRoleAdmin',
      desc: 'studentGroupRoleAdmin',
      args: [],
    );
  }

  /// `Moderator`
  String get studentGroupRoleModerator {
    return Intl.message(
      'Moderator',
      name: 'studentGroupRoleModerator',
      desc: 'studentGroupRoleModerator',
      args: [],
    );
  }

  /// `Member`
  String get studentGroupRoleMember {
    return Intl.message(
      'Member',
      name: 'studentGroupRoleMember',
      desc: 'studentGroupRoleMember',
      args: [],
    );
  }

  /// `No groups yet`
  String get studentGroupEmptyDiscover {
    return Intl.message(
      'No groups yet',
      name: 'studentGroupEmptyDiscover',
      desc: 'studentGroupEmptyDiscover',
      args: [],
    );
  }

  /// `No matching groups`
  String get studentGroupEmptyFiltered {
    return Intl.message(
      'No matching groups',
      name: 'studentGroupEmptyFiltered',
      desc: 'studentGroupEmptyFiltered',
      args: [],
    );
  }

  /// `You have not joined any group`
  String get studentGroupEmptyJoined {
    return Intl.message(
      'You have not joined any group',
      name: 'studentGroupEmptyJoined',
      desc: 'studentGroupEmptyJoined',
      args: [],
    );
  }

  /// `You have not created any group`
  String get studentGroupEmptyOwned {
    return Intl.message(
      'You have not created any group',
      name: 'studentGroupEmptyOwned',
      desc: 'studentGroupEmptyOwned',
      args: [],
    );
  }

  /// `Discover groups`
  String get studentGroupFindGroups {
    return Intl.message(
      'Discover groups',
      name: 'studentGroupFindGroups',
      desc: 'studentGroupFindGroups',
      args: [],
    );
  }

  /// `Load more`
  String get studentGroupLoadMore {
    return Intl.message(
      'Load more',
      name: 'studentGroupLoadMore',
      desc: 'studentGroupLoadMore',
      args: [],
    );
  }

  /// `Could not load more.`
  String get studentGroupLoadMoreFailed {
    return Intl.message(
      'Could not load more.',
      name: 'studentGroupLoadMoreFailed',
      desc: 'studentGroupLoadMoreFailed',
      args: [],
    );
  }

  /// `Could not refresh.`
  String get studentGroupRefreshFailed {
    return Intl.message(
      'Could not refresh.',
      name: 'studentGroupRefreshFailed',
      desc: 'studentGroupRefreshFailed',
      args: [],
    );
  }

  /// `This group has no description yet.`
  String get studentGroupNoDescription {
    return Intl.message(
      'This group has no description yet.',
      name: 'studentGroupNoDescription',
      desc: 'studentGroupNoDescription',
      args: [],
    );
  }

  /// `About`
  String get studentGroupAbout {
    return Intl.message(
      'About',
      name: 'studentGroupAbout',
      desc: 'studentGroupAbout',
      args: [],
    );
  }

  /// `Join`
  String get studentGroupJoin {
    return Intl.message(
      'Join',
      name: 'studentGroupJoin',
      desc: 'studentGroupJoin',
      args: [],
    );
  }

  /// `Request to join`
  String get studentGroupRequestJoin {
    return Intl.message(
      'Request to join',
      name: 'studentGroupRequestJoin',
      desc: 'studentGroupRequestJoin',
      args: [],
    );
  }

  /// `Request sent, waiting for approval`
  String get studentGroupRequested {
    return Intl.message(
      'Request sent, waiting for approval',
      name: 'studentGroupRequested',
      desc: 'studentGroupRequested',
      args: [],
    );
  }

  /// `Leave group`
  String get studentGroupLeave {
    return Intl.message(
      'Leave group',
      name: 'studentGroupLeave',
      desc: 'studentGroupLeave',
      args: [],
    );
  }

  /// `Leave group?`
  String get studentGroupLeaveTitle {
    return Intl.message(
      'Leave group?',
      name: 'studentGroupLeaveTitle',
      desc: 'studentGroupLeaveTitle',
      args: [],
    );
  }

  /// `You are the owner. The owner cannot leave the group.`
  String get studentGroupOwnerNote {
    return Intl.message(
      'You are the owner. The owner cannot leave the group.',
      name: 'studentGroupOwnerNote',
      desc: 'studentGroupOwnerNote',
      args: [],
    );
  }

  /// `This group is full`
  String get studentGroupFullNote {
    return Intl.message(
      'This group is full',
      name: 'studentGroupFullNote',
      desc: 'studentGroupFullNote',
      args: [],
    );
  }

  /// `Request to join`
  String get studentGroupRequestTitle {
    return Intl.message(
      'Request to join',
      name: 'studentGroupRequestTitle',
      desc: 'studentGroupRequestTitle',
      args: [],
    );
  }

  /// `Message to the group admins (optional)`
  String get studentGroupRequestMessageHint {
    return Intl.message(
      'Message to the group admins (optional)',
      name: 'studentGroupRequestMessageHint',
      desc: 'studentGroupRequestMessageHint',
      args: [],
    );
  }

  /// `Send request`
  String get studentGroupRequestSend {
    return Intl.message(
      'Send request',
      name: 'studentGroupRequestSend',
      desc: 'studentGroupRequestSend',
      args: [],
    );
  }

  /// `You joined the group`
  String get studentGroupJoinedToast {
    return Intl.message(
      'You joined the group',
      name: 'studentGroupJoinedToast',
      desc: 'studentGroupJoinedToast',
      args: [],
    );
  }

  /// `Join request sent`
  String get studentGroupRequestedToast {
    return Intl.message(
      'Join request sent',
      name: 'studentGroupRequestedToast',
      desc: 'studentGroupRequestedToast',
      args: [],
    );
  }

  /// `You left the group`
  String get studentGroupLeftToast {
    return Intl.message(
      'You left the group',
      name: 'studentGroupLeftToast',
      desc: 'studentGroupLeftToast',
      args: [],
    );
  }

  /// `Group chat`
  String get studentGroupChat {
    return Intl.message(
      'Group chat',
      name: 'studentGroupChat',
      desc: 'studentGroupChat',
      args: [],
    );
  }

  /// `Members`
  String get studentGroupMembers {
    return Intl.message(
      'Members',
      name: 'studentGroupMembers',
      desc: 'studentGroupMembers',
      args: [],
    );
  }

  /// `View members`
  String get studentGroupViewMembers {
    return Intl.message(
      'View members',
      name: 'studentGroupViewMembers',
      desc: 'studentGroupViewMembers',
      args: [],
    );
  }

  /// `Only members can see the member list of a private group.`
  String get studentGroupMembersHidden {
    return Intl.message(
      'Only members can see the member list of a private group.',
      name: 'studentGroupMembersHidden',
      desc: 'studentGroupMembersHidden',
      args: [],
    );
  }

  /// `This group has no members`
  String get studentGroupMembersEmpty {
    return Intl.message(
      'This group has no members',
      name: 'studentGroupMembersEmpty',
      desc: 'studentGroupMembersEmpty',
      args: [],
    );
  }

  /// `Student`
  String get studentGroupAnonymousMember {
    return Intl.message(
      'Student',
      name: 'studentGroupAnonymousMember',
      desc: 'studentGroupAnonymousMember',
      args: [],
    );
  }

  /// `Join requests`
  String get studentGroupRequests {
    return Intl.message(
      'Join requests',
      name: 'studentGroupRequests',
      desc: 'studentGroupRequests',
      args: [],
    );
  }

  /// `No pending requests`
  String get studentGroupRequestsEmpty {
    return Intl.message(
      'No pending requests',
      name: 'studentGroupRequestsEmpty',
      desc: 'studentGroupRequestsEmpty',
      args: [],
    );
  }

  /// `Approve`
  String get studentGroupApprove {
    return Intl.message(
      'Approve',
      name: 'studentGroupApprove',
      desc: 'studentGroupApprove',
      args: [],
    );
  }

  /// `Reject`
  String get studentGroupReject {
    return Intl.message(
      'Reject',
      name: 'studentGroupReject',
      desc: 'studentGroupReject',
      args: [],
    );
  }

  /// `Approve request?`
  String get studentGroupApproveTitle {
    return Intl.message(
      'Approve request?',
      name: 'studentGroupApproveTitle',
      desc: 'studentGroupApproveTitle',
      args: [],
    );
  }

  /// `Reject request?`
  String get studentGroupRejectTitle {
    return Intl.message(
      'Reject request?',
      name: 'studentGroupRejectTitle',
      desc: 'studentGroupRejectTitle',
      args: [],
    );
  }

  /// `Reason (optional)`
  String get studentGroupRejectReasonHint {
    return Intl.message(
      'Reason (optional)',
      name: 'studentGroupRejectReasonHint',
      desc: 'studentGroupRejectReasonHint',
      args: [],
    );
  }

  /// `Remove from group`
  String get studentGroupRemove {
    return Intl.message(
      'Remove from group',
      name: 'studentGroupRemove',
      desc: 'studentGroupRemove',
      args: [],
    );
  }

  /// `Remove member?`
  String get studentGroupRemoveTitle {
    return Intl.message(
      'Remove member?',
      name: 'studentGroupRemoveTitle',
      desc: 'studentGroupRemoveTitle',
      args: [],
    );
  }

  /// `Ban from group`
  String get studentGroupBan {
    return Intl.message(
      'Ban from group',
      name: 'studentGroupBan',
      desc: 'studentGroupBan',
      args: [],
    );
  }

  /// `Ban member?`
  String get studentGroupBanTitle {
    return Intl.message(
      'Ban member?',
      name: 'studentGroupBanTitle',
      desc: 'studentGroupBanTitle',
      args: [],
    );
  }

  /// `Member actions`
  String get studentGroupMemberActions {
    return Intl.message(
      'Member actions',
      name: 'studentGroupMemberActions',
      desc: 'studentGroupMemberActions',
      args: [],
    );
  }

  /// `Request approved`
  String get studentGroupApprovedToast {
    return Intl.message(
      'Request approved',
      name: 'studentGroupApprovedToast',
      desc: 'studentGroupApprovedToast',
      args: [],
    );
  }

  /// `Request rejected`
  String get studentGroupRejectedToast {
    return Intl.message(
      'Request rejected',
      name: 'studentGroupRejectedToast',
      desc: 'studentGroupRejectedToast',
      args: [],
    );
  }

  /// `Member removed`
  String get studentGroupRemovedToast {
    return Intl.message(
      'Member removed',
      name: 'studentGroupRemovedToast',
      desc: 'studentGroupRemovedToast',
      args: [],
    );
  }

  /// `Member banned`
  String get studentGroupBannedToast {
    return Intl.message(
      'Member banned',
      name: 'studentGroupBannedToast',
      desc: 'studentGroupBannedToast',
      args: [],
    );
  }

  /// `This group does not exist or you cannot view it.`
  String get studentGroupNotFound {
    return Intl.message(
      'This group does not exist or you cannot view it.',
      name: 'studentGroupNotFound',
      desc: 'studentGroupNotFound',
      args: [],
    );
  }

  /// `You do not have permission to do this.`
  String get studentGroupErrorForbidden {
    return Intl.message(
      'You do not have permission to do this.',
      name: 'studentGroupErrorForbidden',
      desc: 'studentGroupErrorForbidden',
      args: [],
    );
  }

  /// `You are no longer a member of this group.`
  String get studentGroupErrorNotMember {
    return Intl.message(
      'You are no longer a member of this group.',
      name: 'studentGroupErrorNotMember',
      desc: 'studentGroupErrorNotMember',
      args: [],
    );
  }

  /// `You are already a member of this group.`
  String get studentGroupErrorAlreadyMember {
    return Intl.message(
      'You are already a member of this group.',
      name: 'studentGroupErrorAlreadyMember',
      desc: 'studentGroupErrorAlreadyMember',
      args: [],
    );
  }

  /// `You are banned from this group.`
  String get studentGroupErrorBanned {
    return Intl.message(
      'You are banned from this group.',
      name: 'studentGroupErrorBanned',
      desc: 'studentGroupErrorBanned',
      args: [],
    );
  }

  /// `This group is full.`
  String get studentGroupErrorFull {
    return Intl.message(
      'This group is full.',
      name: 'studentGroupErrorFull',
      desc: 'studentGroupErrorFull',
      args: [],
    );
  }

  /// `You already sent a join request. It is waiting for approval.`
  String get studentGroupErrorRequestExists {
    return Intl.message(
      'You already sent a join request. It is waiting for approval.',
      name: 'studentGroupErrorRequestExists',
      desc: 'studentGroupErrorRequestExists',
      args: [],
    );
  }

  /// `The owner cannot leave the group.`
  String get studentGroupErrorOwnerLeave {
    return Intl.message(
      'The owner cannot leave the group.',
      name: 'studentGroupErrorOwnerLeave',
      desc: 'studentGroupErrorOwnerLeave',
      args: [],
    );
  }

  /// `This request has already been handled.`
  String get studentGroupErrorRequestGone {
    return Intl.message(
      'This request has already been handled.',
      name: 'studentGroupErrorRequestGone',
      desc: 'studentGroupErrorRequestGone',
      args: [],
    );
  }

  /// `This person is no longer in the group.`
  String get studentGroupErrorMemberGone {
    return Intl.message(
      'This person is no longer in the group.',
      name: 'studentGroupErrorMemberGone',
      desc: 'studentGroupErrorMemberGone',
      args: [],
    );
  }

  /// `You cannot do this to the group owner.`
  String get studentGroupErrorOwnerTarget {
    return Intl.message(
      'You cannot do this to the group owner.',
      name: 'studentGroupErrorOwnerTarget',
      desc: 'studentGroupErrorOwnerTarget',
      args: [],
    );
  }

  /// `{count, plural, =1{1 member} other{{count} members}}`
  String studentGroupMemberCount(int count) {
    return Intl.plural(
      count,
      one: '1 member',
      other: '$count members',
      name: 'studentGroupMemberCount',
      desc: 'studentGroupMemberCount',
      args: [count],
    );
  }

  /// `{count}/{max} members`
  String studentGroupMemberCountMax(int count, int max) {
    return Intl.message(
      '$count/$max members',
      name: 'studentGroupMemberCountMax',
      desc: 'studentGroupMemberCountMax',
      args: [count, max],
    );
  }

  /// `You will no longer see messages and activity of "{name}".`
  String studentGroupLeaveMessage(String name) {
    return Intl.message(
      'You will no longer see messages and activity of "$name".',
      name: 'studentGroupLeaveMessage',
      desc: 'studentGroupLeaveMessage',
      args: [name],
    );
  }

  /// `Your role: {role}`
  String studentGroupYourRole(String role) {
    return Intl.message(
      'Your role: $role',
      name: 'studentGroupYourRole',
      desc: 'studentGroupYourRole',
      args: [role],
    );
  }

  /// `{name} will become a member of the group.`
  String studentGroupApproveMessage(String name) {
    return Intl.message(
      '$name will become a member of the group.',
      name: 'studentGroupApproveMessage',
      desc: 'studentGroupApproveMessage',
      args: [name],
    );
  }

  /// `The request from {name} will be rejected.`
  String studentGroupRejectMessage(String name) {
    return Intl.message(
      'The request from $name will be rejected.',
      name: 'studentGroupRejectMessage',
      desc: 'studentGroupRejectMessage',
      args: [name],
    );
  }

  /// `{name} will be removed from the group and its chat.`
  String studentGroupRemoveMessage(String name) {
    return Intl.message(
      '$name will be removed from the group and its chat.',
      name: 'studentGroupRemoveMessage',
      desc: 'studentGroupRemoveMessage',
      args: [name],
    );
  }

  /// `{name} will be removed and cannot join again.`
  String studentGroupBanMessage(String name) {
    return Intl.message(
      '$name will be removed and cannot join again.',
      name: 'studentGroupBanMessage',
      desc: 'studentGroupBanMessage',
      args: [name],
    );
  }

  /// `Privacy: {privacy}`
  String studentGroupPrivacyLabel(String privacy) {
    return Intl.message(
      'Privacy: $privacy',
      name: 'studentGroupPrivacyLabel',
      desc: 'studentGroupPrivacyLabel',
      args: [privacy],
    );
  }

  /// `Fit board to screen`
  String get studentLiveWhiteboardFit {
    return Intl.message(
      'Fit board to screen',
      name: 'studentLiveWhiteboardFit',
      desc: 'studentLiveWhiteboardFit',
      args: [],
    );
  }

  /// `The message you were editing was deleted.`
  String get studentMsgEditTargetDeleted {
    return Intl.message(
      'The message you were editing was deleted.',
      name: 'studentMsgEditTargetDeleted',
      desc: 'studentMsgEditTargetDeleted',
      args: [],
    );
  }

  /// `Full screen`
  String get studentLiveFullscreen {
    return Intl.message(
      'Full screen',
      name: 'studentLiveFullscreen',
      desc: 'studentLiveFullscreen',
      args: [],
    );
  }

  /// `Exit full screen`
  String get studentLiveExitFullscreen {
    return Intl.message(
      'Exit full screen',
      name: 'studentLiveExitFullscreen',
      desc: 'studentLiveExitFullscreen',
      args: [],
    );
  }

  /// `Open whiteboard full screen`
  String get studentLiveWhiteboardFullscreen {
    return Intl.message(
      'Open whiteboard full screen',
      name: 'studentLiveWhiteboardFullscreen',
      desc: 'studentLiveWhiteboardFullscreen',
      args: [],
    );
  }

  /// `Close whiteboard`
  String get studentLiveCloseWhiteboard {
    return Intl.message(
      'Close whiteboard',
      name: 'studentLiveCloseWhiteboard',
      desc: 'studentLiveCloseWhiteboard',
      args: [],
    );
  }

  /// `Turn on microphone`
  String get studentLiveMicTurnOn {
    return Intl.message(
      'Turn on microphone',
      name: 'studentLiveMicTurnOn',
      desc: 'studentLiveMicTurnOn',
      args: [],
    );
  }

  /// `Turn off microphone`
  String get studentLiveMicTurnOff {
    return Intl.message(
      'Turn off microphone',
      name: 'studentLiveMicTurnOff',
      desc: 'studentLiveMicTurnOff',
      args: [],
    );
  }

  /// `Turn on camera`
  String get studentLiveCameraTurnOn {
    return Intl.message(
      'Turn on camera',
      name: 'studentLiveCameraTurnOn',
      desc: 'studentLiveCameraTurnOn',
      args: [],
    );
  }

  /// `Turn off camera`
  String get studentLiveCameraTurnOff {
    return Intl.message(
      'Turn off camera',
      name: 'studentLiveCameraTurnOff',
      desc: 'studentLiveCameraTurnOff',
      args: [],
    );
  }

  /// `The teacher allowed you to speak. You can turn on your microphone.`
  String get studentLivePublishGranted {
    return Intl.message(
      'The teacher allowed you to speak. You can turn on your microphone.',
      name: 'studentLivePublishGranted',
      desc: 'studentLivePublishGranted',
      args: [],
    );
  }

  /// `The teacher turned off your permission to broadcast.`
  String get studentLivePublishRevoked {
    return Intl.message(
      'The teacher turned off your permission to broadcast.',
      name: 'studentLivePublishRevoked',
      desc: 'studentLivePublishRevoked',
      args: [],
    );
  }

  /// `The app has no microphone/camera permission. Open Settings to allow it.`
  String get studentLivePublishOsDenied {
    return Intl.message(
      'The app has no microphone/camera permission. Open Settings to allow it.',
      name: 'studentLivePublishOsDenied',
      desc: 'studentLivePublishOsDenied',
      args: [],
    );
  }

  /// `Couldn't turn on the device. Please try again.`
  String get studentLivePublishFailed {
    return Intl.message(
      'Couldn\'t turn on the device. Please try again.',
      name: 'studentLivePublishFailed',
      desc: 'studentLivePublishFailed',
      args: [],
    );
  }

  /// `You`
  String get studentLiveSelfPreview {
    return Intl.message(
      'You',
      name: 'studentLiveSelfPreview',
      desc: 'studentLiveSelfPreview',
      args: [],
    );
  }

  /// `{count, plural, =1{1 friend request} other{{count} friend requests}}`
  String studentFriendRequestsBadge(int count) {
    return Intl.plural(
      count,
      one: '1 friend request',
      other: '$count friend requests',
      name: 'studentFriendRequestsBadge',
      desc: 'studentFriendRequestsBadge',
      args: [count],
    );
  }

  /// `Create group`
  String get studentGroupCreate {
    return Intl.message(
      'Create group',
      name: 'studentGroupCreate',
      desc: 'studentGroupCreate',
      args: [],
    );
  }

  /// `New group`
  String get studentGroupCreateTitle {
    return Intl.message(
      'New group',
      name: 'studentGroupCreateTitle',
      desc: 'studentGroupCreateTitle',
      args: [],
    );
  }

  /// `Edit group`
  String get studentGroupEditTitle {
    return Intl.message(
      'Edit group',
      name: 'studentGroupEditTitle',
      desc: 'studentGroupEditTitle',
      args: [],
    );
  }

  /// `Edit group`
  String get studentGroupEdit {
    return Intl.message(
      'Edit group',
      name: 'studentGroupEdit',
      desc: 'studentGroupEdit',
      args: [],
    );
  }

  /// `Save`
  String get studentGroupSave {
    return Intl.message(
      'Save',
      name: 'studentGroupSave',
      desc: 'studentGroupSave',
      args: [],
    );
  }

  /// `Group name`
  String get studentGroupFieldName {
    return Intl.message(
      'Group name',
      name: 'studentGroupFieldName',
      desc: 'studentGroupFieldName',
      args: [],
    );
  }

  /// `Description`
  String get studentGroupFieldDescription {
    return Intl.message(
      'Description',
      name: 'studentGroupFieldDescription',
      desc: 'studentGroupFieldDescription',
      args: [],
    );
  }

  /// `Privacy`
  String get studentGroupFieldPrivacy {
    return Intl.message(
      'Privacy',
      name: 'studentGroupFieldPrivacy',
      desc: 'studentGroupFieldPrivacy',
      args: [],
    );
  }

  /// `Group type`
  String get studentGroupFieldType {
    return Intl.message(
      'Group type',
      name: 'studentGroupFieldType',
      desc: 'studentGroupFieldType',
      args: [],
    );
  }

  /// `Maximum members`
  String get studentGroupFieldMaxMembers {
    return Intl.message(
      'Maximum members',
      name: 'studentGroupFieldMaxMembers',
      desc: 'studentGroupFieldMaxMembers',
      args: [],
    );
  }

  /// `Group created`
  String get studentGroupCreatedToast {
    return Intl.message(
      'Group created',
      name: 'studentGroupCreatedToast',
      desc: 'studentGroupCreatedToast',
      args: [],
    );
  }

  /// `Group updated`
  String get studentGroupUpdatedToast {
    return Intl.message(
      'Group updated',
      name: 'studentGroupUpdatedToast',
      desc: 'studentGroupUpdatedToast',
      args: [],
    );
  }

  /// `Delete group`
  String get studentGroupDelete {
    return Intl.message(
      'Delete group',
      name: 'studentGroupDelete',
      desc: 'studentGroupDelete',
      args: [],
    );
  }

  /// `Delete group?`
  String get studentGroupDeleteTitle {
    return Intl.message(
      'Delete group?',
      name: 'studentGroupDeleteTitle',
      desc: 'studentGroupDeleteTitle',
      args: [],
    );
  }

  /// `All members and the group chat will be deleted permanently. This cannot be undone.`
  String get studentGroupDeleteMessage {
    return Intl.message(
      'All members and the group chat will be deleted permanently. This cannot be undone.',
      name: 'studentGroupDeleteMessage',
      desc: 'studentGroupDeleteMessage',
      args: [],
    );
  }

  /// `Continue`
  String get studentGroupDeleteContinue {
    return Intl.message(
      'Continue',
      name: 'studentGroupDeleteContinue',
      desc: 'studentGroupDeleteContinue',
      args: [],
    );
  }

  /// `Confirm deletion`
  String get studentGroupDeleteConfirmTitle {
    return Intl.message(
      'Confirm deletion',
      name: 'studentGroupDeleteConfirmTitle',
      desc: 'studentGroupDeleteConfirmTitle',
      args: [],
    );
  }

  /// `Group deleted`
  String get studentGroupDeletedToast {
    return Intl.message(
      'Group deleted',
      name: 'studentGroupDeletedToast',
      desc: 'studentGroupDeletedToast',
      args: [],
    );
  }

  /// `Manage group`
  String get studentGroupAdminMenu {
    return Intl.message(
      'Manage group',
      name: 'studentGroupAdminMenu',
      desc: 'studentGroupAdminMenu',
      args: [],
    );
  }

  /// `Invite friends`
  String get studentGroupInvite {
    return Intl.message(
      'Invite friends',
      name: 'studentGroupInvite',
      desc: 'studentGroupInvite',
      args: [],
    );
  }

  /// `Search your friends`
  String get studentGroupInviteSearchHint {
    return Intl.message(
      'Search your friends',
      name: 'studentGroupInviteSearchHint',
      desc: 'studentGroupInviteSearchHint',
      args: [],
    );
  }

  /// `You have no friends to invite yet`
  String get studentGroupInviteEmpty {
    return Intl.message(
      'You have no friends to invite yet',
      name: 'studentGroupInviteEmpty',
      desc: 'studentGroupInviteEmpty',
      args: [],
    );
  }

  /// `No matching friends`
  String get studentGroupInviteEmptyFiltered {
    return Intl.message(
      'No matching friends',
      name: 'studentGroupInviteEmptyFiltered',
      desc: 'studentGroupInviteEmptyFiltered',
      args: [],
    );
  }

  /// `Invite result`
  String get studentGroupInviteResultTitle {
    return Intl.message(
      'Invite result',
      name: 'studentGroupInviteResultTitle',
      desc: 'studentGroupInviteResultTitle',
      args: [],
    );
  }

  /// `Done`
  String get studentGroupInviteDone {
    return Intl.message(
      'Done',
      name: 'studentGroupInviteDone',
      desc: 'studentGroupInviteDone',
      args: [],
    );
  }

  /// `already in the group`
  String get studentGroupRejectAlreadyMember {
    return Intl.message(
      'already in the group',
      name: 'studentGroupRejectAlreadyMember',
      desc: 'studentGroupRejectAlreadyMember',
      args: [],
    );
  }

  /// `is banned from the group`
  String get studentGroupRejectBanned {
    return Intl.message(
      'is banned from the group',
      name: 'studentGroupRejectBanned',
      desc: 'studentGroupRejectBanned',
      args: [],
    );
  }

  /// `group is full`
  String get studentGroupRejectFull {
    return Intl.message(
      'group is full',
      name: 'studentGroupRejectFull',
      desc: 'studentGroupRejectFull',
      args: [],
    );
  }

  /// `no valid relationship to invite`
  String get studentGroupRejectNotAllowed {
    return Intl.message(
      'no valid relationship to invite',
      name: 'studentGroupRejectNotAllowed',
      desc: 'studentGroupRejectNotAllowed',
      args: [],
    );
  }

  /// `could not be invited`
  String get studentGroupRejectUnknown {
    return Intl.message(
      'could not be invited',
      name: 'studentGroupRejectUnknown',
      desc: 'studentGroupRejectUnknown',
      args: [],
    );
  }

  /// `Change role`
  String get studentGroupChangeRole {
    return Intl.message(
      'Change role',
      name: 'studentGroupChangeRole',
      desc: 'studentGroupChangeRole',
      args: [],
    );
  }

  /// `Choose a role`
  String get studentGroupChangeRoleTitle {
    return Intl.message(
      'Choose a role',
      name: 'studentGroupChangeRoleTitle',
      desc: 'studentGroupChangeRoleTitle',
      args: [],
    );
  }

  /// `Role updated`
  String get studentGroupRoleChangedToast {
    return Intl.message(
      'Role updated',
      name: 'studentGroupRoleChangedToast',
      desc: 'studentGroupRoleChangedToast',
      args: [],
    );
  }

  /// `Banned members`
  String get studentGroupBanned {
    return Intl.message(
      'Banned members',
      name: 'studentGroupBanned',
      desc: 'studentGroupBanned',
      args: [],
    );
  }

  /// `No banned members`
  String get studentGroupBannedEmpty {
    return Intl.message(
      'No banned members',
      name: 'studentGroupBannedEmpty',
      desc: 'studentGroupBannedEmpty',
      args: [],
    );
  }

  /// `Unban`
  String get studentGroupUnban {
    return Intl.message(
      'Unban',
      name: 'studentGroupUnban',
      desc: 'studentGroupUnban',
      args: [],
    );
  }

  /// `Unban member?`
  String get studentGroupUnbanTitle {
    return Intl.message(
      'Unban member?',
      name: 'studentGroupUnbanTitle',
      desc: 'studentGroupUnbanTitle',
      args: [],
    );
  }

  /// `Member unbanned`
  String get studentGroupUnbannedToast {
    return Intl.message(
      'Member unbanned',
      name: 'studentGroupUnbannedToast',
      desc: 'studentGroupUnbannedToast',
      args: [],
    );
  }

  /// `Some information is invalid. Please check again.`
  String get studentGroupErrorValidation {
    return Intl.message(
      'Some information is invalid. Please check again.',
      name: 'studentGroupErrorValidation',
      desc: 'studentGroupErrorValidation',
      args: [],
    );
  }

  /// `You can only invite people you have a valid relationship with.`
  String get studentGroupErrorInviteNotAllowed {
    return Intl.message(
      'You can only invite people you have a valid relationship with.',
      name: 'studentGroupErrorInviteNotAllowed',
      desc: 'studentGroupErrorInviteNotAllowed',
      args: [],
    );
  }

  /// `Name must be {min}–{max} characters`
  String studentGroupNameError(int min, int max) {
    return Intl.message(
      'Name must be $min–$max characters',
      name: 'studentGroupNameError',
      desc: 'studentGroupNameError',
      args: [min, max],
    );
  }

  /// `Must be between {min} and {max}`
  String studentGroupMaxMembersError(int min, int max) {
    return Intl.message(
      'Must be between $min and $max',
      name: 'studentGroupMaxMembersError',
      desc: 'studentGroupMaxMembersError',
      args: [min, max],
    );
  }

  /// `The group already has {count, plural, =1{1 member} other{{count} members}}`
  String studentGroupMaxMembersBelowCount(int count) {
    return Intl.message(
      'The group already has ${Intl.plural(count, one: '1 member', other: '$count members')}',
      name: 'studentGroupMaxMembersBelowCount',
      desc: 'studentGroupMaxMembersBelowCount',
      args: [count],
    );
  }

  /// `Type "{name}" to delete`
  String studentGroupDeleteTypeName(String name) {
    return Intl.message(
      'Type "$name" to delete',
      name: 'studentGroupDeleteTypeName',
      desc: 'studentGroupDeleteTypeName',
      args: [name],
    );
  }

  /// `Invite ({count})`
  String studentGroupInviteSend(int count) {
    return Intl.message(
      'Invite ($count)',
      name: 'studentGroupInviteSend',
      desc: 'studentGroupInviteSend',
      args: [count],
    );
  }

  /// `Up to {max} people per invite`
  String studentGroupInviteLimit(int max) {
    return Intl.message(
      'Up to $max people per invite',
      name: 'studentGroupInviteLimit',
      desc: 'studentGroupInviteLimit',
      args: [max],
    );
  }

  /// `Added {count} to the group`
  String studentGroupInvitedCount(int count) {
    return Intl.message(
      'Added $count to the group',
      name: 'studentGroupInvitedCount',
      desc: 'studentGroupInvitedCount',
      args: [count],
    );
  }

  /// `{name}: {reason}`
  String studentGroupInviteRejectedLine(String name, String reason) {
    return Intl.message(
      '$name: $reason',
      name: 'studentGroupInviteRejectedLine',
      desc: 'studentGroupInviteRejectedLine',
      args: [name, reason],
    );
  }

  /// `{name} will be able to join again.`
  String studentGroupUnbanMessage(String name) {
    return Intl.message(
      '$name will be able to join again.',
      name: 'studentGroupUnbanMessage',
      desc: 'studentGroupUnbanMessage',
      args: [name],
    );
  }

  /// `Study time (minutes)`
  String get parentP3StudyMinutesTitle {
    return Intl.message(
      'Study time (minutes)',
      name: 'parentP3StudyMinutesTitle',
      desc: 'parentP3StudyMinutesTitle',
      args: [],
    );
  }

  /// `Focus score (0–100)`
  String get parentP3FocusScoreTitle {
    return Intl.message(
      'Focus score (0–100)',
      name: 'parentP3FocusScoreTitle',
      desc: 'parentP3FocusScoreTitle',
      args: [],
    );
  }

  /// `Total study time`
  String get parentP3TotalMinutes {
    return Intl.message(
      'Total study time',
      name: 'parentP3TotalMinutes',
      desc: 'parentP3TotalMinutes',
      args: [],
    );
  }

  /// `Avg. focus score`
  String get parentP3AverageFocus {
    return Intl.message(
      'Avg. focus score',
      name: 'parentP3AverageFocus',
      desc: 'parentP3AverageFocus',
      args: [],
    );
  }

  /// `{minutes} min`
  String parentP3MinutesValue(int minutes) {
    return Intl.message(
      '$minutes min',
      name: 'parentP3MinutesValue',
      desc: 'parentP3MinutesValue',
      args: [minutes],
    );
  }

  /// `{hours} h {minutes} min`
  String parentP3HoursMinutesValue(int hours, int minutes) {
    return Intl.message(
      '$hours h $minutes min',
      name: 'parentP3HoursMinutesValue',
      desc: 'parentP3HoursMinutesValue',
      args: [hours, minutes],
    );
  }

  /// `No data yet`
  String get parentP3NoData {
    return Intl.message(
      'No data yet',
      name: 'parentP3NoData',
      desc: 'parentP3NoData',
      args: [],
    );
  }

  /// `Data appears once your child studies video lessons on the platform.`
  String get parentP3NoFocusDataHint {
    return Intl.message(
      'Data appears once your child studies video lessons on the platform.',
      name: 'parentP3NoFocusDataHint',
      desc: 'parentP3NoFocusDataHint',
      args: [],
    );
  }

  /// `No study session in this period was long enough to compute focus.`
  String get parentP3NoFocusScore {
    return Intl.message(
      'No study session in this period was long enough to compute focus.',
      name: 'parentP3NoFocusScore',
      desc: 'parentP3NoFocusScore',
      args: [],
    );
  }

  /// `The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).`
  String get parentP3FocusNote {
    return Intl.message(
      'The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).',
      name: 'parentP3FocusNote',
      desc: 'parentP3FocusNote',
      args: [],
    );
  }

  /// `This feature is temporarily unavailable. Please try again later.`
  String get parentP3Unavailable {
    return Intl.message(
      'This feature is temporarily unavailable. Please try again later.',
      name: 'parentP3Unavailable',
      desc: 'parentP3Unavailable',
      args: [],
    );
  }

  /// `Too many requests. Please try again in a few seconds.`
  String get parentP3RateLimited {
    return Intl.message(
      'Too many requests. Please try again in a few seconds.',
      name: 'parentP3RateLimited',
      desc: 'parentP3RateLimited',
      args: [],
    );
  }

  /// `Couldn't refresh. Showing previous data.`
  String get parentP3StaleData {
    return Intl.message(
      'Couldn\'t refresh. Showing previous data.',
      name: 'parentP3StaleData',
      desc: 'parentP3StaleData',
      args: [],
    );
  }

  /// `No score`
  String get parentP3NoScore {
    return Intl.message(
      'No score',
      name: 'parentP3NoScore',
      desc: 'parentP3NoScore',
      args: [],
    );
  }

  /// `Period`
  String get parentP3PeriodLabel {
    return Intl.message(
      'Period',
      name: 'parentP3PeriodLabel',
      desc: 'parentP3PeriodLabel',
      args: [],
    );
  }

  /// `Refresh`
  String get parentP3AiReportRefresh {
    return Intl.message(
      'Refresh',
      name: 'parentP3AiReportRefresh',
      desc: 'parentP3AiReportRefresh',
      args: [],
    );
  }

  /// `Preparing the report…`
  String get parentP3AiReportGenerating {
    return Intl.message(
      'Preparing the report…',
      name: 'parentP3AiReportGenerating',
      desc: 'parentP3AiReportGenerating',
      args: [],
    );
  }

  /// `No report for this period yet. It is created once your child has enough learning data.`
  String get parentP3AiReportUnavailable {
    return Intl.message(
      'No report for this period yet. It is created once your child has enough learning data.',
      name: 'parentP3AiReportUnavailable',
      desc: 'parentP3AiReportUnavailable',
      args: [],
    );
  }

  /// `Updated {time}`
  String parentP3AiReportUpdatedAt(String time) {
    return Intl.message(
      'Updated $time',
      name: 'parentP3AiReportUpdatedAt',
      desc: 'parentP3AiReportUpdatedAt',
      args: [time],
    );
  }

  /// `Generated automatically by fixed rules from your child's scores, attendance and study time. Not written by a teacher.`
  String get parentP3AiReportSourceRule {
    return Intl.message(
      'Generated automatically by fixed rules from your child\'s scores, attendance and study time. Not written by a teacher.',
      name: 'parentP3AiReportSourceRule',
      desc: 'parentP3AiReportSourceRule',
      args: [],
    );
  }

  /// `Source: {source}`
  String parentP3AiReportSourceOther(String source) {
    return Intl.message(
      'Source: $source',
      name: 'parentP3AiReportSourceOther',
      desc: 'parentP3AiReportSourceOther',
      args: [source],
    );
  }

  /// `Drop-off risk: low`
  String get parentP3RiskLow {
    return Intl.message(
      'Drop-off risk: low',
      name: 'parentP3RiskLow',
      desc: 'parentP3RiskLow',
      args: [],
    );
  }

  /// `Drop-off risk: medium`
  String get parentP3RiskMedium {
    return Intl.message(
      'Drop-off risk: medium',
      name: 'parentP3RiskMedium',
      desc: 'parentP3RiskMedium',
      args: [],
    );
  }

  /// `Drop-off risk: high`
  String get parentP3RiskHigh {
    return Intl.message(
      'Drop-off risk: high',
      name: 'parentP3RiskHigh',
      desc: 'parentP3RiskHigh',
      args: [],
    );
  }

  /// `Attendance`
  String get parentP3MetricAttendance {
    return Intl.message(
      'Attendance',
      name: 'parentP3MetricAttendance',
      desc: 'parentP3MetricAttendance',
      args: [],
    );
  }

  /// `Learning attitude`
  String get parentP3MetricAttitude {
    return Intl.message(
      'Learning attitude',
      name: 'parentP3MetricAttitude',
      desc: 'parentP3MetricAttitude',
      args: [],
    );
  }

  /// `Focus`
  String get parentP3MetricFocus {
    return Intl.message(
      'Focus',
      name: 'parentP3MetricFocus',
      desc: 'parentP3MetricFocus',
      args: [],
    );
  }

  /// `Progress vs. goal`
  String get parentP3MetricProgress {
    return Intl.message(
      'Progress vs. goal',
      name: 'parentP3MetricProgress',
      desc: 'parentP3MetricProgress',
      args: [],
    );
  }

  /// `{value}/100`
  String parentP3FocusOutOf100(String value) {
    return Intl.message(
      '$value/100',
      name: 'parentP3FocusOutOf100',
      desc: 'parentP3FocusOutOf100',
      args: [value],
    );
  }

  /// `Weekly timetable`
  String get parentP1TimetableTitle {
    return Intl.message(
      'Weekly timetable',
      name: 'parentP1TimetableTitle',
      desc: 'Parent schedule weekly timetable section title',
      args: [],
    );
  }

  /// `No timetable data yet`
  String get parentP1TimetableEmpty {
    return Intl.message(
      'No timetable data yet',
      name: 'parentP1TimetableEmpty',
      desc: 'Timetable empty',
      args: [],
    );
  }

  /// `You don't have permission to view this child's schedule`
  String get parentP1TimetableDenied {
    return Intl.message(
      'You don\'t have permission to view this child\'s schedule',
      name: 'parentP1TimetableDenied',
      desc: 'Timetable 403',
      args: [],
    );
  }

  /// `Couldn't load the timetable`
  String get parentP1TimetableLoadFailed {
    return Intl.message(
      'Couldn\'t load the timetable',
      name: 'parentP1TimetableLoadFailed',
      desc: 'Timetable load failure',
      args: [],
    );
  }

  /// `Retry`
  String get parentP1TimetableRetry {
    return Intl.message(
      'Retry',
      name: 'parentP1TimetableRetry',
      desc: 'Retry',
      args: [],
    );
  }

  /// `Room {room}`
  String parentP1TimetableRoom(String room) {
    return Intl.message(
      'Room $room',
      name: 'parentP1TimetableRoom',
      desc: 'Room label',
      args: [room],
    );
  }

  /// `Until {date}`
  String parentP1TimetableUntil(String date) {
    return Intl.message(
      'Until $date',
      name: 'parentP1TimetableUntil',
      desc: 'Effective until',
      args: [date],
    );
  }

  /// `From {date}`
  String parentP1TimetableFrom(String date) {
    return Intl.message(
      'From $date',
      name: 'parentP1TimetableFrom',
      desc: 'Effective from',
      args: [date],
    );
  }

  /// `Tuition`
  String get parentP4HeaderTitle {
    return Intl.message(
      'Tuition',
      name: 'parentP4HeaderTitle',
      desc: 'parentP4HeaderTitle',
      args: [],
    );
  }

  /// `No orders with this status.`
  String get parentP4EmptyFiltered {
    return Intl.message(
      'No orders with this status.',
      name: 'parentP4EmptyFiltered',
      desc: 'parentP4EmptyFiltered',
      args: [],
    );
  }

  /// `Unpaid`
  String get parentP4StatePending {
    return Intl.message(
      'Unpaid',
      name: 'parentP4StatePending',
      desc: 'parentP4StatePending',
      args: [],
    );
  }

  /// `Paid`
  String get parentP4StateSuccess {
    return Intl.message(
      'Paid',
      name: 'parentP4StateSuccess',
      desc: 'parentP4StateSuccess',
      args: [],
    );
  }

  /// `Unsuccessful`
  String get parentP4StateFailed {
    return Intl.message(
      'Unsuccessful',
      name: 'parentP4StateFailed',
      desc: 'parentP4StateFailed',
      args: [],
    );
  }

  /// `Reconciling`
  String get parentP4StateUnknown {
    return Intl.message(
      'Reconciling',
      name: 'parentP4StateUnknown',
      desc: 'parentP4StateUnknown',
      args: [],
    );
  }

  /// `Pending`
  String get parentP4StatusPending {
    return Intl.message(
      'Pending',
      name: 'parentP4StatusPending',
      desc: 'parentP4StatusPending',
      args: [],
    );
  }

  /// `Awaiting transfer`
  String get parentP4StatusProcessing {
    return Intl.message(
      'Awaiting transfer',
      name: 'parentP4StatusProcessing',
      desc: 'parentP4StatusProcessing',
      args: [],
    );
  }

  /// `Completed`
  String get parentP4StatusCompleted {
    return Intl.message(
      'Completed',
      name: 'parentP4StatusCompleted',
      desc: 'parentP4StatusCompleted',
      args: [],
    );
  }

  /// `Cancelled`
  String get parentP4StatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'parentP4StatusCancelled',
      desc: 'parentP4StatusCancelled',
      args: [],
    );
  }

  /// `Refunded`
  String get parentP4StatusRefunded {
    return Intl.message(
      'Refunded',
      name: 'parentP4StatusRefunded',
      desc: 'parentP4StatusRefunded',
      args: [],
    );
  }

  /// `Expired`
  String get parentP4StatusExpired {
    return Intl.message(
      'Expired',
      name: 'parentP4StatusExpired',
      desc: 'parentP4StatusExpired',
      args: [],
    );
  }

  /// `Unknown`
  String get parentP4StatusUnknown {
    return Intl.message(
      'Unknown',
      name: 'parentP4StatusUnknown',
      desc: 'parentP4StatusUnknown',
      args: [],
    );
  }

  /// `All`
  String get parentP4FilterAll {
    return Intl.message(
      'All',
      name: 'parentP4FilterAll',
      desc: 'parentP4FilterAll',
      args: [],
    );
  }

  /// `Order details`
  String get parentP4OrderDetail {
    return Intl.message(
      'Order details',
      name: 'parentP4OrderDetail',
      desc: 'parentP4OrderDetail',
      args: [],
    );
  }

  /// `Class`
  String get parentP4Class {
    return Intl.message(
      'Class',
      name: 'parentP4Class',
      desc: 'parentP4Class',
      args: [],
    );
  }

  /// `Subtotal`
  String get parentP4Subtotal {
    return Intl.message(
      'Subtotal',
      name: 'parentP4Subtotal',
      desc: 'parentP4Subtotal',
      args: [],
    );
  }

  /// `Discount`
  String get parentP4Discount {
    return Intl.message(
      'Discount',
      name: 'parentP4Discount',
      desc: 'parentP4Discount',
      args: [],
    );
  }

  /// `Total`
  String get parentP4Total {
    return Intl.message(
      'Total',
      name: 'parentP4Total',
      desc: 'parentP4Total',
      args: [],
    );
  }

  /// `Paid at`
  String get parentP4PaidAt {
    return Intl.message(
      'Paid at',
      name: 'parentP4PaidAt',
      desc: 'parentP4PaidAt',
      args: [],
    );
  }

  /// `Could not reach the bank. Please check again later.`
  String get parentP4BankUnavailable {
    return Intl.message(
      'Could not reach the bank. Please check again later.',
      name: 'parentP4BankUnavailable',
      desc: 'parentP4BankUnavailable',
      args: [],
    );
  }

  /// `Could not refresh the order; showing loaded data.`
  String get parentP4StaleDetail {
    return Intl.message(
      'Could not refresh the order; showing loaded data.',
      name: 'parentP4StaleDetail',
      desc: 'parentP4StaleDetail',
      args: [],
    );
  }

  /// `This order was not found.`
  String get parentP4OrderNotFound {
    return Intl.message(
      'This order was not found.',
      name: 'parentP4OrderNotFound',
      desc: 'parentP4OrderNotFound',
      args: [],
    );
  }

  /// `No data yet`
  String get parentP4NoData {
    return Intl.message(
      'No data yet',
      name: 'parentP4NoData',
      desc: 'parentP4NoData',
      args: [],
    );
  }

  /// `Order {number}`
  String parentP4OrderNumber(String number) {
    return Intl.message(
      'Order $number',
      name: 'parentP4OrderNumber',
      desc: 'parentP4OrderNumber',
      args: [number],
    );
  }

  /// `Present`
  String get parentP2AttendancePresent {
    return Intl.message(
      'Present',
      name: 'parentP2AttendancePresent',
      desc: 'parentP2AttendancePresent',
      args: [],
    );
  }

  /// `Late`
  String get parentP2AttendanceLate {
    return Intl.message(
      'Late',
      name: 'parentP2AttendanceLate',
      desc: 'parentP2AttendanceLate',
      args: [],
    );
  }

  /// `Absent`
  String get parentP2AttendanceAbsent {
    return Intl.message(
      'Absent',
      name: 'parentP2AttendanceAbsent',
      desc: 'parentP2AttendanceAbsent',
      args: [],
    );
  }

  /// `Excused`
  String get parentP2AttendanceExcused {
    return Intl.message(
      'Excused',
      name: 'parentP2AttendanceExcused',
      desc: 'parentP2AttendanceExcused',
      args: [],
    );
  }

  /// `Unknown`
  String get parentP2AttendanceUnknown {
    return Intl.message(
      'Unknown',
      name: 'parentP2AttendanceUnknown',
      desc: 'parentP2AttendanceUnknown',
      args: [],
    );
  }

  /// `{minutes} min late`
  String parentP2AttendanceLateMinutes(int minutes) {
    return Intl.message(
      '$minutes min late',
      name: 'parentP2AttendanceLateMinutes',
      desc: 'parentP2AttendanceLateMinutes',
      args: [minutes],
    );
  }

  /// `Checked in at {time}`
  String parentP2AttendanceCheckIn(String time) {
    return Intl.message(
      'Checked in at $time',
      name: 'parentP2AttendanceCheckIn',
      desc: 'parentP2AttendanceCheckIn',
      args: [time],
    );
  }

  /// `Session {number}`
  String parentP2SessionNumber(int number) {
    return Intl.message(
      'Session $number',
      name: 'parentP2SessionNumber',
      desc: 'parentP2SessionNumber',
      args: [number],
    );
  }

  /// `No attendance data yet.`
  String get parentP2AttendanceEmpty {
    return Intl.message(
      'No attendance data yet.',
      name: 'parentP2AttendanceEmpty',
      desc: 'parentP2AttendanceEmpty',
      args: [],
    );
  }

  /// `No data yet`
  String get parentP2NoData {
    return Intl.message(
      'No data yet',
      name: 'parentP2NoData',
      desc: 'parentP2NoData',
      args: [],
    );
  }

  /// `Load more`
  String get parentP2LoadMore {
    return Intl.message(
      'Load more',
      name: 'parentP2LoadMore',
      desc: 'parentP2LoadMore',
      args: [],
    );
  }

  /// `Class`
  String get parentP2UnknownClass {
    return Intl.message(
      'Class',
      name: 'parentP2UnknownClass',
      desc: 'parentP2UnknownClass',
      args: [],
    );
  }

  /// `You don't have permission to view this for your child.`
  String get parentP2ErrorNoPermission {
    return Intl.message(
      'You don\'t have permission to view this for your child.',
      name: 'parentP2ErrorNoPermission',
      desc: 'parentP2ErrorNoPermission',
      args: [],
    );
  }

  /// `The link with this child is inactive or was removed.`
  String get parentP2ErrorNotLinked {
    return Intl.message(
      'The link with this child is inactive or was removed.',
      name: 'parentP2ErrorNotLinked',
      desc: 'parentP2ErrorNotLinked',
      args: [],
    );
  }

  /// `Couldn't load data. Please try again.`
  String get parentP2ErrorLoad {
    return Intl.message(
      'Couldn\'t load data. Please try again.',
      name: 'parentP2ErrorLoad',
      desc: 'parentP2ErrorLoad',
      args: [],
    );
  }

  /// `This session was cancelled, no request needed.`
  String get parentP2ErrorSessionCancelled {
    return Intl.message(
      'This session was cancelled, no request needed.',
      name: 'parentP2ErrorSessionCancelled',
      desc: 'parentP2ErrorSessionCancelled',
      args: [],
    );
  }

  /// `A pending request already exists for this session.`
  String get parentP2ErrorDuplicate {
    return Intl.message(
      'A pending request already exists for this session.',
      name: 'parentP2ErrorDuplicate',
      desc: 'parentP2ErrorDuplicate',
      args: [],
    );
  }

  /// `The teacher already approved an absence for this session.`
  String get parentP2ErrorAlreadyApproved {
    return Intl.message(
      'The teacher already approved an absence for this session.',
      name: 'parentP2ErrorAlreadyApproved',
      desc: 'parentP2ErrorAlreadyApproved',
      args: [],
    );
  }

  /// `This request was already processed and can't be cancelled.`
  String get parentP2ErrorNotPending {
    return Intl.message(
      'This request was already processed and can\'t be cancelled.',
      name: 'parentP2ErrorNotPending',
      desc: 'parentP2ErrorNotPending',
      args: [],
    );
  }

  /// `This session wasn't found for your child.`
  String get parentP2ErrorSessionNotFound {
    return Intl.message(
      'This session wasn\'t found for your child.',
      name: 'parentP2ErrorSessionNotFound',
      desc: 'parentP2ErrorSessionNotFound',
      args: [],
    );
  }

  /// `Absence request not found.`
  String get parentP2ErrorRequestNotFound {
    return Intl.message(
      'Absence request not found.',
      name: 'parentP2ErrorRequestNotFound',
      desc: 'parentP2ErrorRequestNotFound',
      args: [],
    );
  }

  /// `Some information is invalid, please check again.`
  String get parentP2ErrorValidation {
    return Intl.message(
      'Some information is invalid, please check again.',
      name: 'parentP2ErrorValidation',
      desc: 'parentP2ErrorValidation',
      args: [],
    );
  }

  /// `Couldn't send the request, please try again.`
  String get parentP2ErrorSubmit {
    return Intl.message(
      'Couldn\'t send the request, please try again.',
      name: 'parentP2ErrorSubmit',
      desc: 'parentP2ErrorSubmit',
      args: [],
    );
  }

  /// `Couldn't cancel the request, please try again.`
  String get parentP2ErrorCancel {
    return Intl.message(
      'Couldn\'t cancel the request, please try again.',
      name: 'parentP2ErrorCancel',
      desc: 'parentP2ErrorCancel',
      args: [],
    );
  }

  /// `All`
  String get parentP2AbsenceFilterAll {
    return Intl.message(
      'All',
      name: 'parentP2AbsenceFilterAll',
      desc: 'parentP2AbsenceFilterAll',
      args: [],
    );
  }

  /// `Pending`
  String get parentP2AbsencePending {
    return Intl.message(
      'Pending',
      name: 'parentP2AbsencePending',
      desc: 'parentP2AbsencePending',
      args: [],
    );
  }

  /// `Approved`
  String get parentP2AbsenceApproved {
    return Intl.message(
      'Approved',
      name: 'parentP2AbsenceApproved',
      desc: 'parentP2AbsenceApproved',
      args: [],
    );
  }

  /// `Rejected`
  String get parentP2AbsenceRejected {
    return Intl.message(
      'Rejected',
      name: 'parentP2AbsenceRejected',
      desc: 'parentP2AbsenceRejected',
      args: [],
    );
  }

  /// `Cancelled`
  String get parentP2AbsenceCancelledStatus {
    return Intl.message(
      'Cancelled',
      name: 'parentP2AbsenceCancelledStatus',
      desc: 'parentP2AbsenceCancelledStatus',
      args: [],
    );
  }

  /// `Unknown`
  String get parentP2AbsenceUnknownStatus {
    return Intl.message(
      'Unknown',
      name: 'parentP2AbsenceUnknownStatus',
      desc: 'parentP2AbsenceUnknownStatus',
      args: [],
    );
  }

  /// `No absence requests yet.`
  String get parentP2AbsenceEmpty {
    return Intl.message(
      'No absence requests yet.',
      name: 'parentP2AbsenceEmpty',
      desc: 'parentP2AbsenceEmpty',
      args: [],
    );
  }

  /// `No requests with this status.`
  String get parentP2AbsenceEmptyFiltered {
    return Intl.message(
      'No requests with this status.',
      name: 'parentP2AbsenceEmptyFiltered',
      desc: 'parentP2AbsenceEmptyFiltered',
      args: [],
    );
  }

  /// `Reason: {reason}`
  String parentP2AbsenceReason(String reason) {
    return Intl.message(
      'Reason: $reason',
      name: 'parentP2AbsenceReason',
      desc: 'parentP2AbsenceReason',
      args: [reason],
    );
  }

  /// `Teacher's note: {note}`
  String parentP2AbsenceReviewNote(String note) {
    return Intl.message(
      'Teacher\'s note: $note',
      name: 'parentP2AbsenceReviewNote',
      desc: 'parentP2AbsenceReviewNote',
      args: [note],
    );
  }

  /// `Sent at {time}`
  String parentP2AbsenceSentAt(String time) {
    return Intl.message(
      'Sent at $time',
      name: 'parentP2AbsenceSentAt',
      desc: 'parentP2AbsenceSentAt',
      args: [time],
    );
  }

  /// `Cancel request`
  String get parentP2AbsenceCancelAction {
    return Intl.message(
      'Cancel request',
      name: 'parentP2AbsenceCancelAction',
      desc: 'parentP2AbsenceCancelAction',
      args: [],
    );
  }

  /// `Cancel this request?`
  String get parentP2AbsenceCancelConfirmTitle {
    return Intl.message(
      'Cancel this request?',
      name: 'parentP2AbsenceCancelConfirmTitle',
      desc: 'parentP2AbsenceCancelConfirmTitle',
      args: [],
    );
  }

  /// `The teacher won't review this request anymore. You can send a new one later.`
  String get parentP2AbsenceCancelConfirmBody {
    return Intl.message(
      'The teacher won\'t review this request anymore. You can send a new one later.',
      name: 'parentP2AbsenceCancelConfirmBody',
      desc: 'parentP2AbsenceCancelConfirmBody',
      args: [],
    );
  }

  /// `Keep`
  String get parentP2AbsenceKeep {
    return Intl.message(
      'Keep',
      name: 'parentP2AbsenceKeep',
      desc: 'parentP2AbsenceKeep',
      args: [],
    );
  }

  /// `Absence request cancelled.`
  String get parentP2AbsenceCancelledNotice {
    return Intl.message(
      'Absence request cancelled.',
      name: 'parentP2AbsenceCancelledNotice',
      desc: 'parentP2AbsenceCancelledNotice',
      args: [],
    );
  }

  /// `Absence request sent.`
  String get parentP2AbsenceCreatedNotice {
    return Intl.message(
      'Absence request sent.',
      name: 'parentP2AbsenceCreatedNotice',
      desc: 'parentP2AbsenceCreatedNotice',
      args: [],
    );
  }

  /// `Choose a session`
  String get parentP2FormSessionLabel {
    return Intl.message(
      'Choose a session',
      name: 'parentP2FormSessionLabel',
      desc: 'parentP2FormSessionLabel',
      args: [],
    );
  }

  /// `Your child has no upcoming sessions to request absence for.`
  String get parentP2FormNoSessions {
    return Intl.message(
      'Your child has no upcoming sessions to request absence for.',
      name: 'parentP2FormNoSessions',
      desc: 'parentP2FormNoSessions',
      args: [],
    );
  }

  /// `Already requested`
  String get parentP2FormSessionRequested {
    return Intl.message(
      'Already requested',
      name: 'parentP2FormSessionRequested',
      desc: 'parentP2FormSessionRequested',
      args: [],
    );
  }

  /// `Reason`
  String get parentP2FormReasonLabel {
    return Intl.message(
      'Reason',
      name: 'parentP2FormReasonLabel',
      desc: 'parentP2FormReasonLabel',
      args: [],
    );
  }

  /// `E.g. My child has a fever and will miss this session.`
  String get parentP2FormReasonHint {
    return Intl.message(
      'E.g. My child has a fever and will miss this session.',
      name: 'parentP2FormReasonHint',
      desc: 'parentP2FormReasonHint',
      args: [],
    );
  }

  /// `Please enter a reason.`
  String get parentP2FormReasonRequired {
    return Intl.message(
      'Please enter a reason.',
      name: 'parentP2FormReasonRequired',
      desc: 'parentP2FormReasonRequired',
      args: [],
    );
  }

  /// `Reason must be at most {max} characters.`
  String parentP2FormReasonTooLong(int max) {
    return Intl.message(
      'Reason must be at most $max characters.',
      name: 'parentP2FormReasonTooLong',
      desc: 'parentP2FormReasonTooLong',
      args: [max],
    );
  }

  /// `Please choose a session.`
  String get parentP2FormSessionRequired {
    return Intl.message(
      'Please choose a session.',
      name: 'parentP2FormSessionRequired',
      desc: 'parentP2FormSessionRequired',
      args: [],
    );
  }

  /// `Send request`
  String get parentP2FormSubmit {
    return Intl.message(
      'Send request',
      name: 'parentP2FormSubmit',
      desc: 'parentP2FormSubmit',
      args: [],
    );
  }

  /// `Cancelled sessions and sessions with a request can't be chosen. The class teacher will review it.`
  String get parentP2FormHelper {
    return Intl.message(
      'Cancelled sessions and sessions with a request can\'t be chosen. The class teacher will review it.',
      name: 'parentP2FormHelper',
      desc: 'parentP2FormHelper',
      args: [],
    );
  }

  /// `Message a teacher`
  String get parentP5MessageTeacher {
    return Intl.message(
      'Message a teacher',
      name: 'parentP5MessageTeacher',
      desc: 'parentP5MessageTeacher',
      args: [],
    );
  }

  /// `Your children's teachers`
  String get parentP5TeacherContactsTitle {
    return Intl.message(
      'Your children\'s teachers',
      name: 'parentP5TeacherContactsTitle',
      desc: 'parentP5TeacherContactsTitle',
      args: [],
    );
  }

  /// `Your children have no courses yet, so there is no teacher to message.`
  String get parentP5TeacherContactsNoCourses {
    return Intl.message(
      'Your children have no courses yet, so there is no teacher to message.',
      name: 'parentP5TeacherContactsNoCourses',
      desc: 'parentP5TeacherContactsNoCourses',
      args: [],
    );
  }

  /// `Your children's courses have no teacher information yet.`
  String get parentP5TeacherContactsMissingInstructor {
    return Intl.message(
      'Your children\'s courses have no teacher information yet.',
      name: 'parentP5TeacherContactsMissingInstructor',
      desc: 'parentP5TeacherContactsMissingInstructor',
      args: [],
    );
  }

  /// `Could not load the teacher list.`
  String get parentP5TeacherContactsLoadFailed {
    return Intl.message(
      'Could not load the teacher list.',
      name: 'parentP5TeacherContactsLoadFailed',
      desc: 'parentP5TeacherContactsLoadFailed',
      args: [],
    );
  }

  /// `Teacher`
  String get parentP5TeacherFallbackName {
    return Intl.message(
      'Teacher',
      name: 'parentP5TeacherFallbackName',
      desc: 'parentP5TeacherFallbackName',
      args: [],
    );
  }

  /// `{course} (child: {child})`
  String parentP5TeacherContext(String course, String child) {
    return Intl.message(
      '$course (child: $child)',
      name: 'parentP5TeacherContext',
      desc: 'parentP5TeacherContext',
      args: [course, child],
    );
  }

  /// `Retry`
  String get parentP5Retry {
    return Intl.message(
      'Retry',
      name: 'parentP5Retry',
      desc: 'parentP5Retry',
      args: [],
    );
  }

  /// `Invitations from your children`
  String get parentP5InvitationsTitle {
    return Intl.message(
      'Invitations from your children',
      name: 'parentP5InvitationsTitle',
      desc: 'parentP5InvitationsTitle',
      args: [],
    );
  }

  /// `invites you to be their {relationship}`
  String parentP5InvitationInvitesYou(String relationship) {
    return Intl.message(
      'invites you to be their $relationship',
      name: 'parentP5InvitationInvitesYou',
      desc: 'parentP5InvitationInvitesYou',
      args: [relationship],
    );
  }

  /// `Student`
  String get parentP5InvitationUnknownChild {
    return Intl.message(
      'Student',
      name: 'parentP5InvitationUnknownChild',
      desc: 'parentP5InvitationUnknownChild',
      args: [],
    );
  }

  /// `Accept`
  String get parentP5InvitationAccept {
    return Intl.message(
      'Accept',
      name: 'parentP5InvitationAccept',
      desc: 'parentP5InvitationAccept',
      args: [],
    );
  }

  /// `Decline`
  String get parentP5InvitationReject {
    return Intl.message(
      'Decline',
      name: 'parentP5InvitationReject',
      desc: 'parentP5InvitationReject',
      args: [],
    );
  }

  /// `Decline invitation?`
  String get parentP5InvitationRejectTitle {
    return Intl.message(
      'Decline invitation?',
      name: 'parentP5InvitationRejectTitle',
      desc: 'parentP5InvitationRejectTitle',
      args: [],
    );
  }

  /// `Decline the invitation from {name}? They can invite you again later.`
  String parentP5InvitationRejectContent(String name) {
    return Intl.message(
      'Decline the invitation from $name? They can invite you again later.',
      name: 'parentP5InvitationRejectContent',
      desc: 'parentP5InvitationRejectContent',
      args: [name],
    );
  }

  /// `Invitation accepted. Your child is now linked.`
  String get parentP5InvitationAccepted {
    return Intl.message(
      'Invitation accepted. Your child is now linked.',
      name: 'parentP5InvitationAccepted',
      desc: 'parentP5InvitationAccepted',
      args: [],
    );
  }

  /// `Invitation declined.`
  String get parentP5InvitationRejected {
    return Intl.message(
      'Invitation declined.',
      name: 'parentP5InvitationRejected',
      desc: 'parentP5InvitationRejected',
      args: [],
    );
  }

  /// `Could not respond to the invitation. Please try again.`
  String get parentP5InvitationRespondFailed {
    return Intl.message(
      'Could not respond to the invitation. Please try again.',
      name: 'parentP5InvitationRespondFailed',
      desc: 'parentP5InvitationRespondFailed',
      args: [],
    );
  }

  /// `Could not load invitations from your children.`
  String get parentP5InvitationsLoadFailed {
    return Intl.message(
      'Could not load invitations from your children.',
      name: 'parentP5InvitationsLoadFailed',
      desc: 'parentP5InvitationsLoadFailed',
      args: [],
    );
  }

  /// `Expired`
  String get parentP5InvitationExpired {
    return Intl.message(
      'Expired',
      name: 'parentP5InvitationExpired',
      desc: 'parentP5InvitationExpired',
      args: [],
    );
  }

  /// `{count, plural, =1{1 day left} other{{count} days left}}`
  String parentP5InvitationExpiresInDays(int count) {
    return Intl.plural(
      count,
      one: '1 day left',
      other: '$count days left',
      name: 'parentP5InvitationExpiresInDays',
      desc: 'parentP5InvitationExpiresInDays',
      args: [count],
    );
  }

  /// `In progress`
  String get parentP1ScheduleOngoing {
    return Intl.message(
      'In progress',
      name: 'parentP1ScheduleOngoing',
      desc: 'Home upcoming session happening now',
      args: [],
    );
  }

  /// `You can't message this teacher. Check that your child is still linked and that teacher contact is allowed for the link.`
  String get parentP5MsgNotAllowed {
    return Intl.message(
      'You can\'t message this teacher. Check that your child is still linked and that teacher contact is allowed for the link.',
      name: 'parentP5MsgNotAllowed',
      desc: 'parentP5MsgNotAllowed',
      args: [],
    );
  }

  /// `{count, plural, =1{1 hour left} other{{count} hours left}}`
  String parentP5InvitationExpiresInHours(int count) {
    return Intl.plural(
      count,
      one: '1 hour left',
      other: '$count hours left',
      name: 'parentP5InvitationExpiresInHours',
      desc: 'parentP5InvitationExpiresInHours',
      args: [count],
    );
  }

  /// `Couldn't refresh, data may be out of date.`
  String get parentP2StaleData {
    return Intl.message(
      'Couldn\'t refresh, data may be out of date.',
      name: 'parentP2StaleData',
      desc: 'parentP2StaleData',
      args: [],
    );
  }

  /// `Already held`
  String get parentP2SessionPast {
    return Intl.message(
      'Already held',
      name: 'parentP2SessionPast',
      desc: 'parentP2SessionPast',
      args: [],
    );
  }

  /// `Load more`
  String get parentP4LoadMore {
    return Intl.message(
      'Load more',
      name: 'parentP4LoadMore',
      desc: 'parentP4LoadMore',
      args: [],
    );
  }

  /// `Tax`
  String get parentP4Tax {
    return Intl.message(
      'Tax',
      name: 'parentP4Tax',
      desc: 'parentP4Tax',
      args: [],
    );
  }

  /// `You don't have permission to view grades`
  String get parentP1InsightGradesDenied {
    return Intl.message(
      'You don\'t have permission to view grades',
      name: 'parentP1InsightGradesDenied',
      desc: 'Insight metric denied grades',
      args: [],
    );
  }

  /// `You don't have permission to view attendance`
  String get parentP1InsightAttendanceDenied {
    return Intl.message(
      'You don\'t have permission to view attendance',
      name: 'parentP1InsightAttendanceDenied',
      desc: 'Insight metric denied attendance',
      args: [],
    );
  }

  /// `Room {room}`
  String parentP1ScheduleRoom(String room) {
    return Intl.message(
      'Room $room',
      name: 'parentP1ScheduleRoom',
      desc: 'Schedule room',
      args: [room],
    );
  }

  /// `On campus`
  String get parentP1ScheduleAtCampus {
    return Intl.message(
      'On campus',
      name: 'parentP1ScheduleAtCampus',
      desc: 'Offline session',
      args: [],
    );
  }

  /// `Online`
  String get parentP1ScheduleOnline {
    return Intl.message(
      'Online',
      name: 'parentP1ScheduleOnline',
      desc: 'Online session',
      args: [],
    );
  }

  /// `Couldn't load the schedule right now`
  String get parentP1UpcomingLoadFailed {
    return Intl.message(
      'Couldn\'t load the schedule right now',
      name: 'parentP1UpcomingLoadFailed',
      desc: 'Upcoming load failed',
      args: [],
    );
  }

  /// `Upcoming online sessions`
  String get parentP1TimetableLiveTitle {
    return Intl.message(
      'Upcoming online sessions',
      name: 'parentP1TimetableLiveTitle',
      desc: 'Timetable livestream sub-section',
      args: [],
    );
  }

  /// `This child isn't linked or the link isn't active yet`
  String get parentP1TimetableNotLinked {
    return Intl.message(
      'This child isn\'t linked or the link isn\'t active yet',
      name: 'parentP1TimetableNotLinked',
      desc: 'Timetable 403 not linked',
      args: [],
    );
  }

  /// `The connection timed out. Check saved data before trying again.`
  String get teacherErrorTimeout {
    return Intl.message(
      'The connection timed out. Check saved data before trying again.',
      name: 'teacherErrorTimeout',
      desc: 'teacherErrorTimeout',
      args: [],
    );
  }

  /// `Your session has expired. Please sign in again.`
  String get teacherErrorSessionExpired {
    return Intl.message(
      'Your session has expired. Please sign in again.',
      name: 'teacherErrorSessionExpired',
      desc: 'teacherErrorSessionExpired',
      args: [],
    );
  }

  /// `You don't have permission to do this.`
  String get teacherErrorForbidden {
    return Intl.message(
      'You don\'t have permission to do this.',
      name: 'teacherErrorForbidden',
      desc: 'teacherErrorForbidden',
      args: [],
    );
  }

  /// `This content is no longer available or you don't have access.`
  String get teacherErrorNotFound {
    return Intl.message(
      'This content is no longer available or you don\'t have access.',
      name: 'teacherErrorNotFound',
      desc: 'teacherErrorNotFound',
      args: [],
    );
  }

  /// `The status has changed. Reload the data before continuing.`
  String get teacherErrorConflict {
    return Intl.message(
      'The status has changed. Reload the data before continuing.',
      name: 'teacherErrorConflict',
      desc: 'teacherErrorConflict',
      args: [],
    );
  }

  /// `Couldn't connect to the server. Please try again.`
  String get teacherErrorServerUnavailable {
    return Intl.message(
      'Couldn\'t connect to the server. Please try again.',
      name: 'teacherErrorServerUnavailable',
      desc: 'teacherErrorServerUnavailable',
      args: [],
    );
  }

  /// `Couldn't complete the action. Please try again.`
  String get teacherErrorGeneric {
    return Intl.message(
      'Couldn\'t complete the action. Please try again.',
      name: 'teacherErrorGeneric',
      desc: 'teacherErrorGeneric',
      args: [],
    );
  }

  /// `You're no longer an active member of the selected workplace. Choose a workplace again or sign in again.`
  String get teacherErrorWorkplaceInactiveMember {
    return Intl.message(
      'You\'re no longer an active member of the selected workplace. Choose a workplace again or sign in again.',
      name: 'teacherErrorWorkplaceInactiveMember',
      desc: 'teacherErrorWorkplaceInactiveMember',
      args: [],
    );
  }

  /// `This workplace is no longer available.`
  String get teacherErrorWorkplaceUnavailable {
    return Intl.message(
      'This workplace is no longer available.',
      name: 'teacherErrorWorkplaceUnavailable',
      desc: 'teacherErrorWorkplaceUnavailable',
      args: [],
    );
  }

  /// `No new session was received. Please sign in again.`
  String get teacherErrorNoNewSession {
    return Intl.message(
      'No new session was received. Please sign in again.',
      name: 'teacherErrorNoNewSession',
      desc: 'teacherErrorNoNewSession',
      args: [],
    );
  }

  /// `Select the exact original video again (name and size must match).`
  String get teacherErrorVideoMismatch {
    return Intl.message(
      'Select the exact original video again (name and size must match).',
      name: 'teacherErrorVideoMismatch',
      desc: 'teacherErrorVideoMismatch',
      args: [],
    );
  }

  /// `Invalid video upload session.`
  String get teacherErrorUploadSessionInvalid {
    return Intl.message(
      'Invalid video upload session.',
      name: 'teacherErrorUploadSessionInvalid',
      desc: 'teacherErrorUploadSessionInvalid',
      args: [],
    );
  }

  /// `Invalid storage address.`
  String get teacherErrorStorageUrlInvalid {
    return Intl.message(
      'Invalid storage address.',
      name: 'teacherErrorStorageUrlInvalid',
      desc: 'teacherErrorStorageUrlInvalid',
      args: [],
    );
  }

  /// `The storage server hasn't confirmed this part of the video. You can resume this session.`
  String get teacherErrorChunkUnconfirmed {
    return Intl.message(
      'The storage server hasn\'t confirmed this part of the video. You can resume this session.',
      name: 'teacherErrorChunkUnconfirmed',
      desc: 'teacherErrorChunkUnconfirmed',
      args: [],
    );
  }

  /// `Enter a valid, non-negative amount`
  String get teacherCoursePriceInvalid {
    return Intl.message(
      'Enter a valid, non-negative amount',
      name: 'teacherCoursePriceInvalid',
      desc: 'teacherCoursePriceInvalid',
      args: [],
    );
  }

  /// `The discount price must be greater than 0 and less than the original price`
  String get teacherCourseDiscountInvalid {
    return Intl.message(
      'The discount price must be greater than 0 and less than the original price',
      name: 'teacherCourseDiscountInvalid',
      desc: 'teacherCourseDiscountInvalid',
      args: [],
    );
  }

  /// `Draft`
  String get teacherCourseStatusDraft {
    return Intl.message(
      'Draft',
      name: 'teacherCourseStatusDraft',
      desc: 'teacherCourseStatusDraft',
      args: [],
    );
  }

  /// `Pending review`
  String get teacherCourseStatusPendingReview {
    return Intl.message(
      'Pending review',
      name: 'teacherCourseStatusPendingReview',
      desc: 'teacherCourseStatusPendingReview',
      args: [],
    );
  }

  /// `Published`
  String get teacherCourseStatusPublished {
    return Intl.message(
      'Published',
      name: 'teacherCourseStatusPublished',
      desc: 'teacherCourseStatusPublished',
      args: [],
    );
  }

  /// `Rejected`
  String get teacherCourseStatusRejected {
    return Intl.message(
      'Rejected',
      name: 'teacherCourseStatusRejected',
      desc: 'teacherCourseStatusRejected',
      args: [],
    );
  }

  /// `Archived`
  String get teacherCourseStatusArchived {
    return Intl.message(
      'Archived',
      name: 'teacherCourseStatusArchived',
      desc: 'teacherCourseStatusArchived',
      args: [],
    );
  }

  /// `A request is being processed. Check your history.`
  String get teacherWithdrawOpenRequest {
    return Intl.message(
      'A request is being processed. Check your history.',
      name: 'teacherWithdrawOpenRequest',
      desc: 'teacherWithdrawOpenRequest',
      args: [],
    );
  }

  /// `Please complete your bank account details.`
  String get teacherWithdrawBankIncomplete {
    return Intl.message(
      'Please complete your bank account details.',
      name: 'teacherWithdrawBankIncomplete',
      desc: 'teacherWithdrawBankIncomplete',
      args: [],
    );
  }

  /// `Enter a whole amount greater than 0.`
  String get teacherWithdrawAmountInvalid {
    return Intl.message(
      'Enter a whole amount greater than 0.',
      name: 'teacherWithdrawAmountInvalid',
      desc: 'teacherWithdrawAmountInvalid',
      args: [],
    );
  }

  /// `The amount is below the minimum withdrawal.`
  String get teacherWithdrawBelowMinimum {
    return Intl.message(
      'The amount is below the minimum withdrawal.',
      name: 'teacherWithdrawBelowMinimum',
      desc: 'teacherWithdrawBelowMinimum',
      args: [],
    );
  }

  /// `Insufficient available balance.`
  String get teacherWithdrawInsufficient {
    return Intl.message(
      'Insufficient available balance.',
      name: 'teacherWithdrawInsufficient',
      desc: 'teacherWithdrawInsufficient',
      args: [],
    );
  }

  /// `Score must be between 0 and {max}.`
  String teacherScoreRange(String max) {
    return Intl.message(
      'Score must be between 0 and $max.',
      name: 'teacherScoreRange',
      desc: 'teacherScoreRange',
      args: [max],
    );
  }

  /// `Scheduled`
  String get teacherStatusScheduled {
    return Intl.message(
      'Scheduled',
      name: 'teacherStatusScheduled',
      desc: 'teacherStatusScheduled',
      args: [],
    );
  }

  /// `In progress`
  String get teacherStatusInProgress {
    return Intl.message(
      'In progress',
      name: 'teacherStatusInProgress',
      desc: 'teacherStatusInProgress',
      args: [],
    );
  }

  /// `Completed`
  String get teacherStatusCompleted {
    return Intl.message(
      'Completed',
      name: 'teacherStatusCompleted',
      desc: 'teacherStatusCompleted',
      args: [],
    );
  }

  /// `Cancelled`
  String get teacherStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'teacherStatusCancelled',
      desc: 'teacherStatusCancelled',
      args: [],
    );
  }

  /// `Draft`
  String get teacherStatusDraft {
    return Intl.message(
      'Draft',
      name: 'teacherStatusDraft',
      desc: 'teacherStatusDraft',
      args: [],
    );
  }

  /// `Active`
  String get teacherStatusActive {
    return Intl.message(
      'Active',
      name: 'teacherStatusActive',
      desc: 'teacherStatusActive',
      args: [],
    );
  }

  /// `Archived`
  String get teacherStatusArchived {
    return Intl.message(
      'Archived',
      name: 'teacherStatusArchived',
      desc: 'teacherStatusArchived',
      args: [],
    );
  }

  /// `Pending`
  String get teacherStatusPending {
    return Intl.message(
      'Pending',
      name: 'teacherStatusPending',
      desc: 'teacherStatusPending',
      args: [],
    );
  }

  /// `Approved`
  String get teacherStatusApproved {
    return Intl.message(
      'Approved',
      name: 'teacherStatusApproved',
      desc: 'teacherStatusApproved',
      args: [],
    );
  }

  /// `Rejected`
  String get teacherStatusRejected {
    return Intl.message(
      'Rejected',
      name: 'teacherStatusRejected',
      desc: 'teacherStatusRejected',
      args: [],
    );
  }

  /// `Schedule`
  String get parentNavSchedule {
    return Intl.message(
      'Schedule',
      name: 'parentNavSchedule',
      desc: 'Parent bottom nav: schedule tab',
      args: [],
    );
  }

  /// `Unable to load action items`
  String get parentHomeActionLoadFailed {
    return Intl.message(
      'Unable to load action items',
      name: 'parentHomeActionLoadFailed',
      desc: 'Action required section load error',
      args: [],
    );
  }

  /// `Unable to load learning analytics`
  String get parentHomeAnalyticsLoadFailed {
    return Intl.message(
      'Unable to load learning analytics',
      name: 'parentHomeAnalyticsLoadFailed',
      desc: 'Analytics section load error',
      args: [],
    );
  }

  /// `{greeting}, Family!`
  String parentHomeGreetingFamily(String greeting) {
    return Intl.message(
      '$greeting, Family!',
      name: 'parentHomeGreetingFamily',
      desc: 'Greeting without name',
      args: [greeting],
    );
  }

  /// `{greeting}, {name}!`
  String parentHomeGreetingName(String greeting, String name) {
    return Intl.message(
      '$greeting, $name!',
      name: 'parentHomeGreetingName',
      desc: 'Greeting with name',
      args: [greeting, name],
    );
  }

  /// `Today's schedule`
  String get studentHomeScheduleTodayTitle {
    return Intl.message(
      'Today\'s schedule',
      name: 'studentHomeScheduleTodayTitle',
      desc: 'Student UI: Today\'s schedule',
      args: [],
    );
  }

  /// `Teacher: {name}`
  String studentScheduleTeacherShort(String name) {
    return Intl.message(
      'Teacher: $name',
      name: 'studentScheduleTeacherShort',
      desc: 'Student UI: Teacher: {name}',
      args: [name],
    );
  }

  /// `Online self-study`
  String get studentScheduleSelfStudyOnline {
    return Intl.message(
      'Online self-study',
      name: 'studentScheduleSelfStudyOnline',
      desc: 'Student UI: Online self-study',
      args: [],
    );
  }

  /// `Today's goals`
  String get studentGoalsTodayTitle {
    return Intl.message(
      'Today\'s goals',
      name: 'studentGoalsTodayTitle',
      desc: 'Student UI: Today\'s goals',
      args: [],
    );
  }

  /// `This week's achievements`
  String get studentHomeWeeklyAchievementsTitle {
    return Intl.message(
      'This week\'s achievements',
      name: 'studentHomeWeeklyAchievementsTitle',
      desc: 'Student UI: This week\'s achievements',
      args: [],
    );
  }

  /// `there`
  String get studentHomeGreetingFallbackName {
    return Intl.message(
      'there',
      name: 'studentHomeGreetingFallbackName',
      desc: 'Student UI: there',
      args: [],
    );
  }

  /// `Live`
  String get studentScheduleTypeLive {
    return Intl.message(
      'Live',
      name: 'studentScheduleTypeLive',
      desc: 'Student UI: Live',
      args: [],
    );
  }

  /// `Video`
  String get studentScheduleTypeVideo {
    return Intl.message(
      'Video',
      name: 'studentScheduleTypeVideo',
      desc: 'Student UI: Video',
      args: [],
    );
  }

  /// `Quiz`
  String get studentScheduleTypeQuiz {
    return Intl.message(
      'Quiz',
      name: 'studentScheduleTypeQuiz',
      desc: 'Student UI: Quiz',
      args: [],
    );
  }

  /// `Deadline`
  String get studentScheduleTypeDeadline {
    return Intl.message(
      'Deadline',
      name: 'studentScheduleTypeDeadline',
      desc: 'Student UI: Deadline',
      args: [],
    );
  }

  /// `Start learning now!`
  String get studentHomeExploreTitle {
    return Intl.message(
      'Start learning now!',
      name: 'studentHomeExploreTitle',
      desc: 'Student UI: Start learning now!',
      args: [],
    );
  }

  /// `Discover courses & lessons for you`
  String get studentHomeExploreSubtitle {
    return Intl.message(
      'Discover courses & lessons for you',
      name: 'studentHomeExploreSubtitle',
      desc: 'Student UI: Discover courses & lessons for you',
      args: [],
    );
  }

  /// `Hall of achievements`
  String get studentHomeAchievementPlaceholderTitle {
    return Intl.message(
      'Hall of achievements',
      name: 'studentHomeAchievementPlaceholderTitle',
      desc: 'Student UI: Hall of achievements',
      args: [],
    );
  }

  /// `See your badges and reward points`
  String get studentHomeAchievementPlaceholderSubtitle {
    return Intl.message(
      'See your badges and reward points',
      name: 'studentHomeAchievementPlaceholderSubtitle',
      desc: 'Student UI: See your badges and reward points',
      args: [],
    );
  }

  /// `{count, plural, =1{1 session today} other{{count} sessions today}}`
  String studentHomeTodaySessions(int count) {
    return Intl.plural(
      count,
      one: '1 session today',
      other: '$count sessions today',
      name: 'studentHomeTodaySessions',
      desc: 'Student UI: {count} sessions today',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 task} other{{count} tasks}} to do`
  String studentHomeTodayAssignments(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 task', other: '$count tasks')} to do',
      name: 'studentHomeTodayAssignments',
      desc: 'Student UI: {count} tasks to do',
      args: [count],
    );
  }

  /// `Complete the next lesson`
  String get studentHomeNextLessonGoalTitle {
    return Intl.message(
      'Complete the next lesson',
      name: 'studentHomeNextLessonGoalTitle',
      desc: 'Student UI: Complete the next lesson',
      args: [],
    );
  }

  /// `Continue lesson {lesson} in the course you're following.`
  String studentHomeNextLessonGoalDesc(int lesson) {
    return Intl.message(
      'Continue lesson $lesson in the course you\'re following.',
      name: 'studentHomeNextLessonGoalDesc',
      desc:
          'Student UI: Continue lesson {lesson} in the course you\'re following.',
      args: [lesson],
    );
  }

  /// `All goals completed!`
  String get studentHomeGoalsAllDone {
    return Intl.message(
      'All goals completed!',
      name: 'studentHomeGoalsAllDone',
      desc: 'Student UI: All goals completed!',
      args: [],
    );
  }

  /// `{count, plural, =1{1 goal} other{{count} goals}} left today`
  String studentHomeGoalsRemaining(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 goal', other: '$count goals')} left today',
      name: 'studentHomeGoalsRemaining',
      desc: 'Student UI: {count} goals left today',
      args: [count],
    );
  }

  /// `Great! You're all done.`
  String get studentHomeGoalsDoneFallback {
    return Intl.message(
      'Great! You\'re all done.',
      name: 'studentHomeGoalsDoneFallback',
      desc: 'Student UI: Great! You\'re all done.',
      args: [],
    );
  }

  /// `Set today's goals`
  String get studentHomeGoalsSetTitle {
    return Intl.message(
      'Set today\'s goals',
      name: 'studentHomeGoalsSetTitle',
      desc: 'Student UI: Set today\'s goals',
      args: [],
    );
  }

  /// `Build 1-2 study habits to level up`
  String get studentHomeGoalsSetSubtitle {
    return Intl.message(
      'Build 1-2 study habits to level up',
      name: 'studentHomeGoalsSetSubtitle',
      desc: 'Student UI: Build 1-2 study habits to level up',
      args: [],
    );
  }

  /// `No sessions today`
  String get studentHomeNoSessionTitle {
    return Intl.message(
      'No sessions today',
      name: 'studentHomeNoSessionTitle',
      desc: 'Student UI: No sessions today',
      args: [],
    );
  }

  /// `You can review on your own or rest to recharge!`
  String get studentHomeNoSessionSubtitle {
    return Intl.message(
      'You can review on your own or rest to recharge!',
      name: 'studentHomeNoSessionSubtitle',
      desc: 'Student UI: You can review on your own or rest to recharge!',
      args: [],
    );
  }

  /// `Today's quote`
  String get studentHomeQuoteTitle {
    return Intl.message(
      'Today\'s quote',
      name: 'studentHomeQuoteTitle',
      desc: 'Student UI: Today\'s quote',
      args: [],
    );
  }

  /// `TIMETABLE`
  String get studentScheduleCategoryLabel {
    return Intl.message(
      'TIMETABLE',
      name: 'studentScheduleCategoryLabel',
      desc: 'Student UI: TIMETABLE',
      args: [],
    );
  }

  /// `Schedule`
  String get studentScheduleTitle {
    return Intl.message(
      'Schedule',
      name: 'studentScheduleTitle',
      desc: 'Student UI: Schedule',
      args: [],
    );
  }

  /// `Unable to load schedule`
  String get studentScheduleLoadError {
    return Intl.message(
      'Unable to load schedule',
      name: 'studentScheduleLoadError',
      desc: 'Student UI: Unable to load schedule',
      args: [],
    );
  }

  /// `This class's course is no longer available`
  String get studentScheduleClassCourseNotFound {
    return Intl.message(
      'This class\'s course is no longer available',
      name: 'studentScheduleClassCourseNotFound',
      desc: 'Student UI: This class\'s course is no longer available',
      args: [],
    );
  }

  /// `You are not enrolled in this class's course`
  String get studentScheduleClassCourseNotEnrolled {
    return Intl.message(
      'You are not enrolled in this class\'s course',
      name: 'studentScheduleClassCourseNotEnrolled',
      desc: 'Student UI: You are not enrolled in this class\'s course',
      args: [],
    );
  }

  /// `Goals for {day}/{month}`
  String studentGoalsDayTitle(int day, int month) {
    return Intl.message(
      'Goals for $day/$month',
      name: 'studentGoalsDayTitle',
      desc: 'Student UI: Goals for {day}/{month}',
      args: [day, month],
    );
  }

  /// `Completed {done}/{total}`
  String studentGoalsCompletedCount(int done, int total) {
    return Intl.message(
      'Completed $done/$total',
      name: 'studentGoalsCompletedCount',
      desc: 'Student UI: Completed {done}/{total}',
      args: [done, total],
    );
  }

  /// `Add a new goal...`
  String get studentGoalsAddHint {
    return Intl.message(
      'Add a new goal...',
      name: 'studentGoalsAddHint',
      desc: 'Student UI: Add a new goal...',
      args: [],
    );
  }

  /// `No goals yet`
  String get studentGoalsEmptyTitle {
    return Intl.message(
      'No goals yet',
      name: 'studentGoalsEmptyTitle',
      desc: 'Student UI: No goals yet',
      args: [],
    );
  }

  /// `Add a goal to start your day!`
  String get studentGoalsEmptySubtitle {
    return Intl.message(
      'Add a goal to start your day!',
      name: 'studentGoalsEmptySubtitle',
      desc: 'Student UI: Add a goal to start your day!',
      args: [],
    );
  }

  /// `Exercise`
  String get studentGoalCategoryExercise {
    return Intl.message(
      'Exercise',
      name: 'studentGoalCategoryExercise',
      desc: 'Student UI: Exercise',
      args: [],
    );
  }

  /// `Review`
  String get studentGoalCategoryReview {
    return Intl.message(
      'Review',
      name: 'studentGoalCategoryReview',
      desc: 'Student UI: Review',
      args: [],
    );
  }

  /// `Course`
  String get studentGoalCategoryCourse {
    return Intl.message(
      'Course',
      name: 'studentGoalCategoryCourse',
      desc: 'Student UI: Course',
      args: [],
    );
  }

  /// `Study`
  String get studentGoalCategoryStudy {
    return Intl.message(
      'Study',
      name: 'studentGoalCategoryStudy',
      desc: 'Student UI: Study',
      args: [],
    );
  }

  /// `Other`
  String get studentGoalCategoryOther {
    return Intl.message(
      'Other',
      name: 'studentGoalCategoryOther',
      desc: 'Student UI: Other',
      args: [],
    );
  }

  /// `Delete goal`
  String get studentGoalDelete {
    return Intl.message(
      'Delete goal',
      name: 'studentGoalDelete',
      desc: 'Student UI: Delete goal',
      args: [],
    );
  }

  /// `Completed`
  String get studentGoalStatusDone {
    return Intl.message(
      'Completed',
      name: 'studentGoalStatusDone',
      desc: 'Student UI: Completed',
      args: [],
    );
  }

  /// `In progress`
  String get studentGoalStatusInProgress {
    return Intl.message(
      'In progress',
      name: 'studentGoalStatusInProgress',
      desc: 'Student UI: In progress',
      args: [],
    );
  }

  /// `Set clear study goals to make today a breakthrough!`
  String get studentGoalsQuoteEmpty {
    return Intl.message(
      'Set clear study goals to make today a breakthrough!',
      name: 'studentGoalsQuoteEmpty',
      desc: 'Student UI: Set clear study goals to make today a breakthrough!',
      args: [],
    );
  }

  /// `Awesome! You've completed 100% of today's goals 🎉`
  String get studentGoalsQuoteAllDone {
    return Intl.message(
      'Awesome! You\'ve completed 100% of today\'s goals 🎉',
      name: 'studentGoalsQuoteAllDone',
      desc: 'Student UI: Awesome! You\'ve completed 100% of today\'s goals 🎉',
      args: [],
    );
  }

  /// `Keep going, you're almost done for the day!`
  String get studentGoalsQuoteHalf {
    return Intl.message(
      'Keep going, you\'re almost done for the day!',
      name: 'studentGoalsQuoteHalf',
      desc: 'Student UI: Keep going, you\'re almost done for the day!',
      args: [],
    );
  }

  /// `Great start! Keep up the study energy 💪`
  String get studentGoalsQuoteStarted {
    return Intl.message(
      'Great start! Keep up the study energy 💪',
      name: 'studentGoalsQuoteStarted',
      desc: 'Student UI: Great start! Keep up the study energy 💪',
      args: [],
    );
  }

  /// `Kick off your day with your first goal 🚀`
  String get studentGoalsQuoteNone {
    return Intl.message(
      'Kick off your day with your first goal 🚀',
      name: 'studentGoalsQuoteNone',
      desc: 'Student UI: Kick off your day with your first goal 🚀',
      args: [],
    );
  }

  /// `0 goals`
  String get studentGoalsZeroBadge {
    return Intl.message(
      '0 goals',
      name: 'studentGoalsZeroBadge',
      desc: 'Student UI: 0 goals',
      args: [],
    );
  }

  /// `Done {done}/{total}`
  String studentGoalsDoneBadge(int done, int total) {
    return Intl.message(
      'Done $done/$total',
      name: 'studentGoalsDoneBadge',
      desc: 'Student UI: Done {done}/{total}',
      args: [done, total],
    );
  }

  /// `Enter a new study goal...`
  String get studentGoalsNewHint {
    return Intl.message(
      'Enter a new study goal...',
      name: 'studentGoalsNewHint',
      desc: 'Student UI: Enter a new study goal...',
      args: [],
    );
  }

  /// `Category:`
  String get studentGoalsCategoryPrompt {
    return Intl.message(
      'Category:',
      name: 'studentGoalsCategoryPrompt',
      desc: 'Student UI: Category:',
      args: [],
    );
  }

  /// `Enter a custom category (e.g. Reading, Project...)`
  String get studentGoalsCustomCategoryHint {
    return Intl.message(
      'Enter a custom category (e.g. Reading, Project...)',
      name: 'studentGoalsCustomCategoryHint',
      desc: 'Student UI: Enter a custom category (e.g. Reading, Project...)',
      args: [],
    );
  }

  /// `Suggestions:`
  String get studentGoalsSuggestionPrompt {
    return Intl.message(
      'Suggestions:',
      name: 'studentGoalsSuggestionPrompt',
      desc: 'Student UI: Suggestions:',
      args: [],
    );
  }

  /// `📖 Learn 1 new lesson`
  String get studentGoalsSuggestLesson {
    return Intl.message(
      '📖 Learn 1 new lesson',
      name: 'studentGoalsSuggestLesson',
      desc: 'Student UI: 📖 Learn 1 new lesson',
      args: [],
    );
  }

  /// `✍️ Take a quiz`
  String get studentGoalsSuggestQuiz {
    return Intl.message(
      '✍️ Take a quiz',
      name: 'studentGoalsSuggestQuiz',
      desc: 'Student UI: ✍️ Take a quiz',
      args: [],
    );
  }

  /// `⏱ Review for 30 minutes`
  String get studentGoalsSuggestReview {
    return Intl.message(
      '⏱ Review for 30 minutes',
      name: 'studentGoalsSuggestReview',
      desc: 'Student UI: ⏱ Review for 30 minutes',
      args: [],
    );
  }

  /// `Add goal`
  String get studentGoalsAddButton {
    return Intl.message(
      'Add goal',
      name: 'studentGoalsAddButton',
      desc: 'Student UI: Add goal',
      args: [],
    );
  }

  /// `Add a new goal for today`
  String get studentGoalsAddForToday {
    return Intl.message(
      'Add a new goal for today',
      name: 'studentGoalsAddForToday',
      desc: 'Student UI: Add a new goal for today',
      args: [],
    );
  }

  /// `No goals for this day`
  String get studentGoalsEmptyDayTitle {
    return Intl.message(
      'No goals for this day',
      name: 'studentGoalsEmptyDayTitle',
      desc: 'Student UI: No goals for this day',
      args: [],
    );
  }

  /// `Setting goals helps you focus and study more effectively!`
  String get studentGoalsEmptyDaySubtitle {
    return Intl.message(
      'Setting goals helps you focus and study more effectively!',
      name: 'studentGoalsEmptyDaySubtitle',
      desc:
          'Student UI: Setting goals helps you focus and study more effectively!',
      args: [],
    );
  }

  /// `Add your first goal`
  String get studentGoalsAddFirst {
    return Intl.message(
      'Add your first goal',
      name: 'studentGoalsAddFirst',
      desc: 'Student UI: Add your first goal',
      args: [],
    );
  }

  /// `No sessions`
  String get studentScheduleFreeDayTitle {
    return Intl.message(
      'No sessions',
      name: 'studentScheduleFreeDayTitle',
      desc: 'Student UI: No sessions',
      args: [],
    );
  }

  /// `You have no classes today. Review on your own or take a rest!`
  String get studentScheduleFreeDaySubtitle {
    return Intl.message(
      'You have no classes today. Review on your own or take a rest!',
      name: 'studentScheduleFreeDaySubtitle',
      desc:
          'Student UI: You have no classes today. Review on your own or take a rest!',
      args: [],
    );
  }

  /// `Today's agenda`
  String get studentScheduleDayTitle {
    return Intl.message(
      'Today\'s agenda',
      name: 'studentScheduleDayTitle',
      desc: 'Student UI: Today\'s agenda',
      args: [],
    );
  }

  /// `Today`
  String get studentScheduleTodayBadge {
    return Intl.message(
      'Today',
      name: 'studentScheduleTodayBadge',
      desc: 'Student UI: Today',
      args: [],
    );
  }

  /// `{count, plural, =1{1 activity} other{{count} activities}}`
  String studentScheduleActivityCount(int count) {
    return Intl.plural(
      count,
      one: '1 activity',
      other: '$count activities',
      name: 'studentScheduleActivityCount',
      desc: 'Student UI: {count} activities',
      args: [count],
    );
  }

  /// `Monday`
  String get studentWeekdayMonday {
    return Intl.message(
      'Monday',
      name: 'studentWeekdayMonday',
      desc: 'Student UI: Monday',
      args: [],
    );
  }

  /// `Tuesday`
  String get studentWeekdayTuesday {
    return Intl.message(
      'Tuesday',
      name: 'studentWeekdayTuesday',
      desc: 'Student UI: Tuesday',
      args: [],
    );
  }

  /// `Wednesday`
  String get studentWeekdayWednesday {
    return Intl.message(
      'Wednesday',
      name: 'studentWeekdayWednesday',
      desc: 'Student UI: Wednesday',
      args: [],
    );
  }

  /// `Thursday`
  String get studentWeekdayThursday {
    return Intl.message(
      'Thursday',
      name: 'studentWeekdayThursday',
      desc: 'Student UI: Thursday',
      args: [],
    );
  }

  /// `Friday`
  String get studentWeekdayFriday {
    return Intl.message(
      'Friday',
      name: 'studentWeekdayFriday',
      desc: 'Student UI: Friday',
      args: [],
    );
  }

  /// `Saturday`
  String get studentWeekdaySaturday {
    return Intl.message(
      'Saturday',
      name: 'studentWeekdaySaturday',
      desc: 'Student UI: Saturday',
      args: [],
    );
  }

  /// `Sunday`
  String get studentWeekdaySunday {
    return Intl.message(
      'Sunday',
      name: 'studentWeekdaySunday',
      desc: 'Student UI: Sunday',
      args: [],
    );
  }

  /// `Month {month}/{year}`
  String studentScheduleMonthYear(int month, int year) {
    return Intl.message(
      'Month $month/$year',
      name: 'studentScheduleMonthYear',
      desc: 'Student UI: Month {month}/{year}',
      args: [month, year],
    );
  }

  /// `{count, plural, =1{1 day} other{{count} days}} with classes`
  String studentScheduleMonthEventDays(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 day', other: '$count days')} with classes',
      name: 'studentScheduleMonthEventDays',
      desc: 'Student UI: {count} days with classes',
      args: [count],
    );
  }

  /// `Previous month`
  String get studentCalendarPrevMonth {
    return Intl.message(
      'Previous month',
      name: 'studentCalendarPrevMonth',
      desc: 'Student UI: Previous month',
      args: [],
    );
  }

  /// `Next month`
  String get studentCalendarNextMonth {
    return Intl.message(
      'Next month',
      name: 'studentCalendarNextMonth',
      desc: 'Student UI: Next month',
      args: [],
    );
  }

  /// `January`
  String get studentMonthJanuary {
    return Intl.message(
      'January',
      name: 'studentMonthJanuary',
      desc: 'Student UI: January',
      args: [],
    );
  }

  /// `February`
  String get studentMonthFebruary {
    return Intl.message(
      'February',
      name: 'studentMonthFebruary',
      desc: 'Student UI: February',
      args: [],
    );
  }

  /// `March`
  String get studentMonthMarch {
    return Intl.message(
      'March',
      name: 'studentMonthMarch',
      desc: 'Student UI: March',
      args: [],
    );
  }

  /// `April`
  String get studentMonthApril {
    return Intl.message(
      'April',
      name: 'studentMonthApril',
      desc: 'Student UI: April',
      args: [],
    );
  }

  /// `May`
  String get studentMonthMay {
    return Intl.message(
      'May',
      name: 'studentMonthMay',
      desc: 'Student UI: May',
      args: [],
    );
  }

  /// `June`
  String get studentMonthJune {
    return Intl.message(
      'June',
      name: 'studentMonthJune',
      desc: 'Student UI: June',
      args: [],
    );
  }

  /// `July`
  String get studentMonthJuly {
    return Intl.message(
      'July',
      name: 'studentMonthJuly',
      desc: 'Student UI: July',
      args: [],
    );
  }

  /// `August`
  String get studentMonthAugust {
    return Intl.message(
      'August',
      name: 'studentMonthAugust',
      desc: 'Student UI: August',
      args: [],
    );
  }

  /// `September`
  String get studentMonthSeptember {
    return Intl.message(
      'September',
      name: 'studentMonthSeptember',
      desc: 'Student UI: September',
      args: [],
    );
  }

  /// `October`
  String get studentMonthOctober {
    return Intl.message(
      'October',
      name: 'studentMonthOctober',
      desc: 'Student UI: October',
      args: [],
    );
  }

  /// `November`
  String get studentMonthNovember {
    return Intl.message(
      'November',
      name: 'studentMonthNovember',
      desc: 'Student UI: November',
      args: [],
    );
  }

  /// `December`
  String get studentMonthDecember {
    return Intl.message(
      'December',
      name: 'studentMonthDecember',
      desc: 'Student UI: December',
      args: [],
    );
  }

  /// `No account number yet`
  String get teacherWalletNoAccountNumber {
    return Intl.message(
      'No account number yet',
      name: 'teacherWalletNoAccountNumber',
      desc: 'teacherWalletNoAccountNumber',
      args: [],
    );
  }

  /// `Available balance`
  String get teacherWalletAvailableBalance {
    return Intl.message(
      'Available balance',
      name: 'teacherWalletAvailableBalance',
      desc: 'teacherWalletAvailableBalance',
      args: [],
    );
  }

  /// `No bank yet`
  String get teacherWalletNoBank {
    return Intl.message(
      'No bank yet',
      name: 'teacherWalletNoBank',
      desc: 'teacherWalletNoBank',
      args: [],
    );
  }

  /// `Update bank`
  String get teacherWalletUpdateBank {
    return Intl.message(
      'Update bank',
      name: 'teacherWalletUpdateBank',
      desc: 'teacherWalletUpdateBank',
      args: [],
    );
  }

  /// `Changing your bank doesn't change the payout details of requests already sent.`
  String get teacherWalletBankChangeNote {
    return Intl.message(
      'Changing your bank doesn\'t change the payout details of requests already sent.',
      name: 'teacherWalletBankChangeNote',
      desc: 'teacherWalletBankChangeNote',
      args: [],
    );
  }

  /// `Total earnings`
  String get teacherWalletTotalEarnings {
    return Intl.message(
      'Total earnings',
      name: 'teacherWalletTotalEarnings',
      desc: 'teacherWalletTotalEarnings',
      args: [],
    );
  }

  /// `Paid out`
  String get teacherWalletTotalPaidOut {
    return Intl.message(
      'Paid out',
      name: 'teacherWalletTotalPaidOut',
      desc: 'teacherWalletTotalPaidOut',
      args: [],
    );
  }

  /// `Processing`
  String get teacherWalletPendingWithdrawal {
    return Intl.message(
      'Processing',
      name: 'teacherWalletPendingWithdrawal',
      desc: 'teacherWalletPendingWithdrawal',
      args: [],
    );
  }

  /// `Withdrawal request`
  String get teacherWithdrawTitle {
    return Intl.message(
      'Withdrawal request',
      name: 'teacherWithdrawTitle',
      desc: 'teacherWithdrawTitle',
      args: [],
    );
  }

  /// `Review and send`
  String get teacherWithdrawReviewSend {
    return Intl.message(
      'Review and send',
      name: 'teacherWithdrawReviewSend',
      desc: 'teacherWithdrawReviewSend',
      args: [],
    );
  }

  /// `Amount (VND)`
  String get teacherWithdrawAmountLabel {
    return Intl.message(
      'Amount (VND)',
      name: 'teacherWithdrawAmountLabel',
      desc: 'teacherWithdrawAmountLabel',
      args: [],
    );
  }

  /// `The previous submission result is unclear. Close the form and check your history; don't resend.`
  String get teacherWithdrawUncertainResend {
    return Intl.message(
      'The previous submission result is unclear. Close the form and check your history; don\'t resend.',
      name: 'teacherWithdrawUncertainResend',
      desc: 'teacherWithdrawUncertainResend',
      args: [],
    );
  }

  /// `Withdraw {amount} to {bank} · {account}\nAccount holder: {holder}?`
  String teacherWithdrawConfirm(
    String amount,
    String bank,
    String account,
    String holder,
  ) {
    return Intl.message(
      'Withdraw $amount to $bank · $account\nAccount holder: $holder?',
      name: 'teacherWithdrawConfirm',
      desc: 'teacherWithdrawConfirm',
      args: [amount, bank, account, holder],
    );
  }

  /// `Submission not confirmed.`
  String get teacherWithdrawNotConfirmed {
    return Intl.message(
      'Submission not confirmed.',
      name: 'teacherWithdrawNotConfirmed',
      desc: 'teacherWithdrawNotConfirmed',
      args: [],
    );
  }

  /// `It's unclear whether the request was recorded. Check your history and balance; don't resend the request in this session.`
  String get teacherWithdrawUncertain {
    return Intl.message(
      'It\'s unclear whether the request was recorded. Check your history and balance; don\'t resend the request in this session.',
      name: 'teacherWithdrawUncertain',
      desc: 'teacherWithdrawUncertain',
      args: [],
    );
  }

  /// `Bank account`
  String get teacherWalletBankTitle {
    return Intl.message(
      'Bank account',
      name: 'teacherWalletBankTitle',
      desc: 'teacherWalletBankTitle',
      args: [],
    );
  }

  /// `Bank`
  String get teacherWalletBankName {
    return Intl.message(
      'Bank',
      name: 'teacherWalletBankName',
      desc: 'teacherWalletBankName',
      args: [],
    );
  }

  /// `Account number`
  String get teacherWalletAccountNumber {
    return Intl.message(
      'Account number',
      name: 'teacherWalletAccountNumber',
      desc: 'teacherWalletAccountNumber',
      args: [],
    );
  }

  /// `Account holder name`
  String get teacherWalletAccountHolder {
    return Intl.message(
      'Account holder name',
      name: 'teacherWalletAccountHolder',
      desc: 'teacherWalletAccountHolder',
      args: [],
    );
  }

  /// `Fill in all bank details.`
  String get teacherWalletBankFillAll {
    return Intl.message(
      'Fill in all bank details.',
      name: 'teacherWalletBankFillAll',
      desc: 'teacherWalletBankFillAll',
      args: [],
    );
  }

  /// `Personal earnings`
  String get teacherEarningsTitle {
    return Intl.message(
      'Personal earnings',
      name: 'teacherEarningsTitle',
      desc: 'teacherEarningsTitle',
      args: [],
    );
  }

  /// `Refresh balance`
  String get teacherEarningsRefresh {
    return Intl.message(
      'Refresh balance',
      name: 'teacherEarningsRefresh',
      desc: 'teacherEarningsRefresh',
      args: [],
    );
  }

  /// `Your course revenue, always in your personal account.`
  String get teacherEarningsIntro {
    return Intl.message(
      'Your course revenue, always in your personal account.',
      name: 'teacherEarningsIntro',
      desc: 'teacherEarningsIntro',
      args: [],
    );
  }

  /// `Payout account`
  String get teacherEarningsPayoutAccount {
    return Intl.message(
      'Payout account',
      name: 'teacherEarningsPayoutAccount',
      desc: 'teacherEarningsPayoutAccount',
      args: [],
    );
  }

  /// `Minimum withdrawal: {amount}`
  String teacherEarningsMinWithdrawal(String amount) {
    return Intl.message(
      'Minimum withdrawal: $amount',
      name: 'teacherEarningsMinWithdrawal',
      desc: 'teacherEarningsMinWithdrawal',
      args: [amount],
    );
  }

  /// `Sending…`
  String get teacherEarningsSending {
    return Intl.message(
      'Sending…',
      name: 'teacherEarningsSending',
      desc: 'teacherEarningsSending',
      args: [],
    );
  }

  /// `Withdraw`
  String get teacherEarningsWithdraw {
    return Intl.message(
      'Withdraw',
      name: 'teacherEarningsWithdraw',
      desc: 'teacherEarningsWithdraw',
      args: [],
    );
  }

  /// `Earnings overview`
  String get teacherEarningsOverview {
    return Intl.message(
      'Earnings overview',
      name: 'teacherEarningsOverview',
      desc: 'teacherEarningsOverview',
      args: [],
    );
  }

  /// `Transaction history`
  String get teacherEarningsHistory {
    return Intl.message(
      'Transaction history',
      name: 'teacherEarningsHistory',
      desc: 'teacherEarningsHistory',
      args: [],
    );
  }

  /// `Track revenue and payouts`
  String get teacherEarningsHistorySubtitle {
    return Intl.message(
      'Track revenue and payouts',
      name: 'teacherEarningsHistorySubtitle',
      desc: 'teacherEarningsHistorySubtitle',
      args: [],
    );
  }

  /// `Request status and history`
  String get teacherEarningsWithdrawSubtitle {
    return Intl.message(
      'Request status and history',
      name: 'teacherEarningsWithdrawSubtitle',
      desc: 'teacherEarningsWithdrawSubtitle',
      args: [],
    );
  }

  /// `Pending`
  String get teacherWalletStatusPending {
    return Intl.message(
      'Pending',
      name: 'teacherWalletStatusPending',
      desc: 'teacherWalletStatusPending',
      args: [],
    );
  }

  /// `Approved`
  String get teacherWalletStatusApproved {
    return Intl.message(
      'Approved',
      name: 'teacherWalletStatusApproved',
      desc: 'teacherWalletStatusApproved',
      args: [],
    );
  }

  /// `Transferred`
  String get teacherWalletStatusCompleted {
    return Intl.message(
      'Transferred',
      name: 'teacherWalletStatusCompleted',
      desc: 'teacherWalletStatusCompleted',
      args: [],
    );
  }

  /// `Rejected`
  String get teacherWalletStatusRejected {
    return Intl.message(
      'Rejected',
      name: 'teacherWalletStatusRejected',
      desc: 'teacherWalletStatusRejected',
      args: [],
    );
  }

  /// `Cancelled`
  String get teacherWalletStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'teacherWalletStatusCancelled',
      desc: 'teacherWalletStatusCancelled',
      args: [],
    );
  }

  /// `Personal transactions`
  String get teacherWalletTransactionsTitle {
    return Intl.message(
      'Personal transactions',
      name: 'teacherWalletTransactionsTitle',
      desc: 'teacherWalletTransactionsTitle',
      args: [],
    );
  }

  /// `No withdrawal requests yet`
  String get teacherWalletNoWithdrawals {
    return Intl.message(
      'No withdrawal requests yet',
      name: 'teacherWalletNoWithdrawals',
      desc: 'teacherWalletNoWithdrawals',
      args: [],
    );
  }

  /// `No transactions yet`
  String get teacherWalletNoTransactions {
    return Intl.message(
      'No transactions yet',
      name: 'teacherWalletNoTransactions',
      desc: 'teacherWalletNoTransactions',
      args: [],
    );
  }

  /// `Withdrawal requests and their progress will appear here.`
  String get teacherWalletNoWithdrawalsMessage {
    return Intl.message(
      'Withdrawal requests and their progress will appear here.',
      name: 'teacherWalletNoWithdrawalsMessage',
      desc: 'teacherWalletNoWithdrawalsMessage',
      args: [],
    );
  }

  /// `Course transactions will be updated as they occur.`
  String get teacherWalletNoTransactionsMessage {
    return Intl.message(
      'Course transactions will be updated as they occur.',
      name: 'teacherWalletNoTransactionsMessage',
      desc: 'teacherWalletNoTransactionsMessage',
      args: [],
    );
  }

  /// `Details`
  String get teacherWalletDetailTitle {
    return Intl.message(
      'Details',
      name: 'teacherWalletDetailTitle',
      desc: 'teacherWalletDetailTitle',
      args: [],
    );
  }

  /// `Amount: {value}`
  String teacherWalletDetailAmount(String value) {
    return Intl.message(
      'Amount: $value',
      name: 'teacherWalletDetailAmount',
      desc: 'teacherWalletDetailAmount',
      args: [value],
    );
  }

  /// `Status: {value}`
  String teacherWalletDetailStatus(String value) {
    return Intl.message(
      'Status: $value',
      name: 'teacherWalletDetailStatus',
      desc: 'teacherWalletDetailStatus',
      args: [value],
    );
  }

  /// `Time: {value}`
  String teacherWalletDetailTime(String value) {
    return Intl.message(
      'Time: $value',
      name: 'teacherWalletDetailTime',
      desc: 'teacherWalletDetailTime',
      args: [value],
    );
  }

  /// `Bank: {value}`
  String teacherWalletDetailBank(String value) {
    return Intl.message(
      'Bank: $value',
      name: 'teacherWalletDetailBank',
      desc: 'teacherWalletDetailBank',
      args: [value],
    );
  }

  /// `Account holder: {value}`
  String teacherWalletDetailHolder(String value) {
    return Intl.message(
      'Account holder: $value',
      name: 'teacherWalletDetailHolder',
      desc: 'teacherWalletDetailHolder',
      args: [value],
    );
  }

  /// `Account number: ••••{digits}`
  String teacherWalletDetailAccount(String digits) {
    return Intl.message(
      'Account number: ••••$digits',
      name: 'teacherWalletDetailAccount',
      desc: 'teacherWalletDetailAccount',
      args: [digits],
    );
  }

  /// `Rejection reason: {value}`
  String teacherWalletDetailReason(String value) {
    return Intl.message(
      'Rejection reason: $value',
      name: 'teacherWalletDetailReason',
      desc: 'teacherWalletDetailReason',
      args: [value],
    );
  }

  /// `Transfer ID: {value}`
  String teacherWalletDetailTransferId(String value) {
    return Intl.message(
      'Transfer ID: $value',
      name: 'teacherWalletDetailTransferId',
      desc: 'teacherWalletDetailTransferId',
      args: [value],
    );
  }

  /// `Course: {value}`
  String teacherWalletDetailCourse(String value) {
    return Intl.message(
      'Course: $value',
      name: 'teacherWalletDetailCourse',
      desc: 'teacherWalletDetailCourse',
      args: [value],
    );
  }

  /// `Order: {value}`
  String teacherWalletDetailOrder(String value) {
    return Intl.message(
      'Order: $value',
      name: 'teacherWalletDetailOrder',
      desc: 'teacherWalletDetailOrder',
      args: [value],
    );
  }

  /// `Buyer: {value}`
  String teacherWalletDetailBuyer(String value) {
    return Intl.message(
      'Buyer: $value',
      name: 'teacherWalletDetailBuyer',
      desc: 'teacherWalletDetailBuyer',
      args: [value],
    );
  }

  /// `Cancel the {amount} withdrawal request?`
  String teacherWalletCancelConfirm(String amount) {
    return Intl.message(
      'Cancel the $amount withdrawal request?',
      name: 'teacherWalletCancelConfirm',
      desc: 'teacherWalletCancelConfirm',
      args: [amount],
    );
  }

  /// `Couldn't cancel: {error}`
  String teacherWalletCancelFailed(String error) {
    return Intl.message(
      'Couldn\'t cancel: $error',
      name: 'teacherWalletCancelFailed',
      desc: 'teacherWalletCancelFailed',
      args: [error],
    );
  }

  /// `Previous page`
  String get teacherPreviousPage {
    return Intl.message(
      'Previous page',
      name: 'teacherPreviousPage',
      desc: 'teacherPreviousPage',
      args: [],
    );
  }

  /// `Next page`
  String get teacherNextPage {
    return Intl.message(
      'Next page',
      name: 'teacherNextPage',
      desc: 'teacherNextPage',
      args: [],
    );
  }

  /// `Page {page} / {total}`
  String teacherPageOf(String page, String total) {
    return Intl.message(
      'Page $page / $total',
      name: 'teacherPageOf',
      desc: 'teacherPageOf',
      args: [page, total],
    );
  }

  /// `Discard changes and go back?`
  String get teacherDiscardChangesPrompt {
    return Intl.message(
      'Discard changes and go back?',
      name: 'teacherDiscardChangesPrompt',
      desc: 'teacherDiscardChangesPrompt',
      args: [],
    );
  }

  /// `Keep editing`
  String get teacherKeepEditing {
    return Intl.message(
      'Keep editing',
      name: 'teacherKeepEditing',
      desc: 'teacherKeepEditing',
      args: [],
    );
  }

  /// `Discard changes`
  String get teacherDiscardChanges {
    return Intl.message(
      'Discard changes',
      name: 'teacherDiscardChanges',
      desc: 'teacherDiscardChanges',
      args: [],
    );
  }

  /// `Saving…`
  String get teacherSaving {
    return Intl.message(
      'Saving…',
      name: 'teacherSaving',
      desc: 'teacherSaving',
      args: [],
    );
  }

  /// `Couldn't save. {error}`
  String teacherSaveFailed(String error) {
    return Intl.message(
      'Couldn\'t save. $error',
      name: 'teacherSaveFailed',
      desc: 'teacherSaveFailed',
      args: [error],
    );
  }

  /// `Student`
  String get teacherStudentFallbackName {
    return Intl.message(
      'Student',
      name: 'teacherStudentFallbackName',
      desc: 'Fallback name when a student has no name',
      args: [],
    );
  }

  /// `Teacher`
  String get teacherTeacherFallbackName {
    return Intl.message(
      'Teacher',
      name: 'teacherTeacherFallbackName',
      desc: 'Fallback name when a teacher has no name',
      args: [],
    );
  }

  /// `Lead teacher`
  String get teacherRolePrimary {
    return Intl.message(
      'Lead teacher',
      name: 'teacherRolePrimary',
      desc: 'teacherRolePrimary',
      args: [],
    );
  }

  /// `Teaching assistant`
  String get teacherRoleAssistant {
    return Intl.message(
      'Teaching assistant',
      name: 'teacherRoleAssistant',
      desc: 'teacherRoleAssistant',
      args: [],
    );
  }

  /// `Couldn't delete: {error}`
  String teacherDeleteFailed(String error) {
    return Intl.message(
      'Couldn\'t delete: $error',
      name: 'teacherDeleteFailed',
      desc: 'teacherDeleteFailed',
      args: [error],
    );
  }

  /// `Teaching application`
  String get teacherApplicantTitle {
    return Intl.message(
      'Teaching application',
      name: 'teacherApplicantTitle',
      desc: 'teacherApplicantTitle',
      args: [],
    );
  }

  /// `Check for updates`
  String get teacherApplicantCheckUpdates {
    return Intl.message(
      'Check for updates',
      name: 'teacherApplicantCheckUpdates',
      desc: 'teacherApplicantCheckUpdates',
      args: [],
    );
  }

  /// `Complete your teacher profile`
  String get teacherApplicantCompleteTitle {
    return Intl.message(
      'Complete your teacher profile',
      name: 'teacherApplicantCompleteTitle',
      desc: 'teacherApplicantCompleteTitle',
      args: [],
    );
  }

  /// `Your profile is under review. You can view what you submitted and check for updates.`
  String get teacherApplicantPendingMessage {
    return Intl.message(
      'Your profile is under review. You can view what you submitted and check for updates.',
      name: 'teacherApplicantPendingMessage',
      desc: 'teacherApplicantPendingMessage',
      args: [],
    );
  }

  /// `Update your information based on the feedback, save your profile, then resubmit.`
  String get teacherApplicantRejectedCanResubmit {
    return Intl.message(
      'Update your information based on the feedback, save your profile, then resubmit.',
      name: 'teacherApplicantRejectedCanResubmit',
      desc: 'teacherApplicantRejectedCanResubmit',
      args: [],
    );
  }

  /// `Your profile has no resubmissions left. You can still view your information and use other roles.`
  String get teacherApplicantRejectedNoResubmit {
    return Intl.message(
      'Your profile has no resubmissions left. You can still view your information and use other roles.',
      name: 'teacherApplicantRejectedNoResubmit',
      desc: 'teacherApplicantRejectedNoResubmit',
      args: [],
    );
  }

  /// `Your profile has been approved. Refresh your session to start teaching.`
  String get teacherApplicantApprovedMessage {
    return Intl.message(
      'Your profile has been approved. Refresh your session to start teaching.',
      name: 'teacherApplicantApprovedMessage',
      desc: 'teacherApplicantApprovedMessage',
      args: [],
    );
  }

  /// `Provide your specialization, education, experience and certificates to submit for review.`
  String get teacherApplicantDefaultMessage {
    return Intl.message(
      'Provide your specialization, education, experience and certificates to submit for review.',
      name: 'teacherApplicantDefaultMessage',
      desc: 'teacherApplicantDefaultMessage',
      args: [],
    );
  }

  /// `Reason: {reason}`
  String teacherApplicantRejectionReason(String reason) {
    return Intl.message(
      'Reason: $reason',
      name: 'teacherApplicantRejectionReason',
      desc: 'teacherApplicantRejectionReason',
      args: [reason],
    );
  }

  /// `Resubmitted {count}/{max} times`
  String teacherApplicantResubmissionCount(String count, String max) {
    return Intl.message(
      'Resubmitted $count/$max times',
      name: 'teacherApplicantResubmissionCount',
      desc: 'teacherApplicantResubmissionCount',
      args: [count, max],
    );
  }

  /// `Certificates: {info}`
  String teacherApplicantCertificate(String info) {
    return Intl.message(
      'Certificates: $info',
      name: 'teacherApplicantCertificate',
      desc: 'teacherApplicantCertificate',
      args: [info],
    );
  }

  /// `Complete profile`
  String get teacherApplicantCompleteProfile {
    return Intl.message(
      'Complete profile',
      name: 'teacherApplicantCompleteProfile',
      desc: 'teacherApplicantCompleteProfile',
      args: [],
    );
  }

  /// `Edit profile`
  String get teacherApplicantEditProfile {
    return Intl.message(
      'Edit profile',
      name: 'teacherApplicantEditProfile',
      desc: 'teacherApplicantEditProfile',
      args: [],
    );
  }

  /// `Submitting…`
  String get teacherApplicantSending {
    return Intl.message(
      'Submitting…',
      name: 'teacherApplicantSending',
      desc: 'teacherApplicantSending',
      args: [],
    );
  }

  /// `Resubmit profile`
  String get teacherApplicantResubmit {
    return Intl.message(
      'Resubmit profile',
      name: 'teacherApplicantResubmit',
      desc: 'teacherApplicantResubmit',
      args: [],
    );
  }

  /// `Updating…`
  String get teacherApplicantUpdating {
    return Intl.message(
      'Updating…',
      name: 'teacherApplicantUpdating',
      desc: 'teacherApplicantUpdating',
      args: [],
    );
  }

  /// `Start teaching`
  String get teacherApplicantStartTeaching {
    return Intl.message(
      'Start teaching',
      name: 'teacherApplicantStartTeaching',
      desc: 'teacherApplicantStartTeaching',
      args: [],
    );
  }

  /// `Other roles`
  String get teacherApplicantOtherRoles {
    return Intl.message(
      'Other roles',
      name: 'teacherApplicantOtherRoles',
      desc: 'teacherApplicantOtherRoles',
      args: [],
    );
  }

  /// `Your teacher access hasn't been updated yet. Please try again or sign in again.`
  String get teacherApplicantRoleNotReady {
    return Intl.message(
      'Your teacher access hasn\'t been updated yet. Please try again or sign in again.',
      name: 'teacherApplicantRoleNotReady',
      desc: 'teacherApplicantRoleNotReady',
      args: [],
    );
  }

  /// `Specialization`
  String get teacherFieldSpecialization {
    return Intl.message(
      'Specialization',
      name: 'teacherFieldSpecialization',
      desc: 'teacherFieldSpecialization',
      args: [],
    );
  }

  /// `Education level`
  String get teacherFieldEducationLevel {
    return Intl.message(
      'Education level',
      name: 'teacherFieldEducationLevel',
      desc: 'teacherFieldEducationLevel',
      args: [],
    );
  }

  /// `Years of experience`
  String get teacherFieldExperienceYears {
    return Intl.message(
      'Years of experience',
      name: 'teacherFieldExperienceYears',
      desc: 'teacherFieldExperienceYears',
      args: [],
    );
  }

  /// `Department`
  String get teacherFieldDepartment {
    return Intl.message(
      'Department',
      name: 'teacherFieldDepartment',
      desc: 'teacherFieldDepartment',
      args: [],
    );
  }

  /// `Certificate information`
  String get teacherFieldCertificateInfo {
    return Intl.message(
      'Certificate information',
      name: 'teacherFieldCertificateInfo',
      desc: 'teacherFieldCertificateInfo',
      args: [],
    );
  }

  /// `Unsaved profile`
  String get teacherProfessionalUnsavedTitle {
    return Intl.message(
      'Unsaved profile',
      name: 'teacherProfessionalUnsavedTitle',
      desc: 'teacherProfessionalUnsavedTitle',
      args: [],
    );
  }

  /// `Professional profile`
  String get teacherProfessionalTitle {
    return Intl.message(
      'Professional profile',
      name: 'teacherProfessionalTitle',
      desc: 'teacherProfessionalTitle',
      args: [],
    );
  }

  /// `Complete your professional information to submit your teacher application for review.`
  String get teacherProfessionalIntro {
    return Intl.message(
      'Complete your professional information to submit your teacher application for review.',
      name: 'teacherProfessionalIntro',
      desc: 'teacherProfessionalIntro',
      args: [],
    );
  }

  /// `Enter a whole number from 0.`
  String get teacherProfessionalExperienceInvalid {
    return Intl.message(
      'Enter a whole number from 0.',
      name: 'teacherProfessionalExperienceInvalid',
      desc: 'teacherProfessionalExperienceInvalid',
      args: [],
    );
  }

  /// `Please fill in this information.`
  String get teacherProfessionalFieldRequired {
    return Intl.message(
      'Please fill in this information.',
      name: 'teacherProfessionalFieldRequired',
      desc: 'teacherProfessionalFieldRequired',
      args: [],
    );
  }

  /// `Submit profile`
  String get teacherProfessionalSubmit {
    return Intl.message(
      'Submit profile',
      name: 'teacherProfessionalSubmit',
      desc: 'teacherProfessionalSubmit',
      args: [],
    );
  }

  /// `Save profile`
  String get teacherProfessionalSave {
    return Intl.message(
      'Save profile',
      name: 'teacherProfessionalSave',
      desc: 'teacherProfessionalSave',
      args: [],
    );
  }

  /// `Saving changes doesn't resubmit your profile. Go back to the status page to submit for review.`
  String get teacherProfessionalRejectedNote {
    return Intl.message(
      'Saving changes doesn\'t resubmit your profile. Go back to the status page to submit for review.',
      name: 'teacherProfessionalRejectedNote',
      desc: 'teacherProfessionalRejectedNote',
      args: [],
    );
  }

  /// `Schedule reminders`
  String get teacherRemindersTitle {
    return Intl.message(
      'Schedule reminders',
      name: 'teacherRemindersTitle',
      desc: 'teacherRemindersTitle',
      args: [],
    );
  }

  /// `No reminder settings from the server yet.`
  String get teacherRemindersEmpty {
    return Intl.message(
      'No reminder settings from the server yet.',
      name: 'teacherRemindersEmpty',
      desc: 'teacherRemindersEmpty',
      args: [],
    );
  }

  /// `Class session`
  String get teacherReminderEventClass {
    return Intl.message(
      'Class session',
      name: 'teacherReminderEventClass',
      desc: 'teacherReminderEventClass',
      args: [],
    );
  }

  /// `Online class`
  String get teacherReminderEventLivestream {
    return Intl.message(
      'Online class',
      name: 'teacherReminderEventLivestream',
      desc: 'teacherReminderEventLivestream',
      args: [],
    );
  }

  /// `Assignment`
  String get teacherReminderEventAssignment {
    return Intl.message(
      'Assignment',
      name: 'teacherReminderEventAssignment',
      desc: 'teacherReminderEventAssignment',
      args: [],
    );
  }

  /// `Quiz`
  String get teacherReminderEventQuiz {
    return Intl.message(
      'Quiz',
      name: 'teacherReminderEventQuiz',
      desc: 'teacherReminderEventQuiz',
      args: [],
    );
  }

  /// `{minutes} minutes before`
  String teacherReminderBefore(String minutes) {
    return Intl.message(
      '$minutes minutes before',
      name: 'teacherReminderBefore',
      desc: 'teacherReminderBefore',
      args: [minutes],
    );
  }

  /// `{message} · Try again`
  String teacherRoleSwitcherRetry(String message) {
    return Intl.message(
      '$message · Try again',
      name: 'teacherRoleSwitcherRetry',
      desc: 'teacherRoleSwitcherRetry',
      args: [message],
    );
  }

  /// `You don't have permission to edit this class.`
  String get teacherClassNoEditPermission {
    return Intl.message(
      'You don\'t have permission to edit this class.',
      name: 'teacherClassNoEditPermission',
      desc: 'teacherClassNoEditPermission',
      args: [],
    );
  }

  /// `Unsaved class information`
  String get teacherClassEditorUnsavedTitle {
    return Intl.message(
      'Unsaved class information',
      name: 'teacherClassEditorUnsavedTitle',
      desc: 'teacherClassEditorUnsavedTitle',
      args: [],
    );
  }

  /// `Create personal class`
  String get teacherClassCreatePersonal {
    return Intl.message(
      'Create personal class',
      name: 'teacherClassCreatePersonal',
      desc: 'teacherClassCreatePersonal',
      args: [],
    );
  }

  /// `Edit class`
  String get teacherClassEditTitle {
    return Intl.message(
      'Edit class',
      name: 'teacherClassEditTitle',
      desc: 'teacherClassEditTitle',
      args: [],
    );
  }

  /// `New classes start as drafts. After creating one, assign teachers so the class appears in schedules and assignment lists.`
  String get teacherClassEditorDraftNote {
    return Intl.message(
      'New classes start as drafts. After creating one, assign teachers so the class appears in schedules and assignment lists.',
      name: 'teacherClassEditorDraftNote',
      desc: 'teacherClassEditorDraftNote',
      args: [],
    );
  }

  /// `Class name`
  String get teacherClassFieldName {
    return Intl.message(
      'Class name',
      name: 'teacherClassFieldName',
      desc: 'teacherClassFieldName',
      args: [],
    );
  }

  /// `Enter at least 2 characters.`
  String get teacherClassFieldNameInvalid {
    return Intl.message(
      'Enter at least 2 characters.',
      name: 'teacherClassFieldNameInvalid',
      desc: 'teacherClassFieldNameInvalid',
      args: [],
    );
  }

  /// `Description`
  String get teacherClassFieldDescription {
    return Intl.message(
      'Description',
      name: 'teacherClassFieldDescription',
      desc: 'teacherClassFieldDescription',
      args: [],
    );
  }

  /// `Maximum students (optional)`
  String get teacherClassFieldMaxStudents {
    return Intl.message(
      'Maximum students (optional)',
      name: 'teacherClassFieldMaxStudents',
      desc: 'teacherClassFieldMaxStudents',
      args: [],
    );
  }

  /// `Enter a positive whole number.`
  String get teacherClassFieldMaxStudentsInvalid {
    return Intl.message(
      'Enter a positive whole number.',
      name: 'teacherClassFieldMaxStudentsInvalid',
      desc: 'teacherClassFieldMaxStudentsInvalid',
      args: [],
    );
  }

  /// `Archiving makes class operations read-only.`
  String get teacherClassArchiveNote {
    return Intl.message(
      'Archiving makes class operations read-only.',
      name: 'teacherClassArchiveNote',
      desc: 'teacherClassArchiveNote',
      args: [],
    );
  }

  /// `Save class`
  String get teacherClassSave {
    return Intl.message(
      'Save class',
      name: 'teacherClassSave',
      desc: 'teacherClassSave',
      args: [],
    );
  }

  /// `Classes`
  String get teacherClassesTitle {
    return Intl.message(
      'Classes',
      name: 'teacherClassesTitle',
      desc: 'teacherClassesTitle',
      args: [],
    );
  }

  /// `Assigned`
  String get teacherClassesAssigned {
    return Intl.message(
      'Assigned',
      name: 'teacherClassesAssigned',
      desc: 'teacherClassesAssigned',
      args: [],
    );
  }

  /// `With access`
  String get teacherClassesAccessible {
    return Intl.message(
      'With access',
      name: 'teacherClassesAccessible',
      desc: 'teacherClassesAccessible',
      args: [],
    );
  }

  /// `Search classes`
  String get teacherClassesSearch {
    return Intl.message(
      'Search classes',
      name: 'teacherClassesSearch',
      desc: 'teacherClassesSearch',
      args: [],
    );
  }

  /// `Teaching`
  String get teacherClassesFilterActive {
    return Intl.message(
      'Teaching',
      name: 'teacherClassesFilterActive',
      desc: 'teacherClassesFilterActive',
      args: [],
    );
  }

  /// `Draft`
  String get teacherClassesFilterDraft {
    return Intl.message(
      'Draft',
      name: 'teacherClassesFilterDraft',
      desc: 'teacherClassesFilterDraft',
      args: [],
    );
  }

  /// `Archived`
  String get teacherClassesFilterArchived {
    return Intl.message(
      'Archived',
      name: 'teacherClassesFilterArchived',
      desc: 'teacherClassesFilterArchived',
      args: [],
    );
  }

  /// `No classes found`
  String get teacherClassesNotFoundTitle {
    return Intl.message(
      'No classes found',
      name: 'teacherClassesNotFoundTitle',
      desc: 'teacherClassesNotFoundTitle',
      args: [],
    );
  }

  /// `Classes will appear here`
  String get teacherClassesEmptyTitle {
    return Intl.message(
      'Classes will appear here',
      name: 'teacherClassesEmptyTitle',
      desc: 'teacherClassesEmptyTitle',
      args: [],
    );
  }

  /// `Try another keyword or clear filters to see more classes.`
  String get teacherClassesNotFoundMessage {
    return Intl.message(
      'Try another keyword or clear filters to see more classes.',
      name: 'teacherClassesNotFoundMessage',
      desc: 'teacherClassesNotFoundMessage',
      args: [],
    );
  }

  /// `You have no assigned classes at {workplace}.`
  String teacherClassesEmptyAssigned(String workplace) {
    return Intl.message(
      'You have no assigned classes at $workplace.',
      name: 'teacherClassesEmptyAssigned',
      desc: 'teacherClassesEmptyAssigned',
      args: [workplace],
    );
  }

  /// `You have no accessible classes at {workplace}.`
  String teacherClassesEmptyAccessible(String workplace) {
    return Intl.message(
      'You have no accessible classes at $workplace.',
      name: 'teacherClassesEmptyAccessible',
      desc: 'teacherClassesEmptyAccessible',
      args: [workplace],
    );
  }

  /// `Clear filters`
  String get teacherClassesClearFilters {
    return Intl.message(
      'Clear filters',
      name: 'teacherClassesClearFilters',
      desc: 'teacherClassesClearFilters',
      args: [],
    );
  }

  /// `Class details`
  String get teacherClassDetailTitle {
    return Intl.message(
      'Class details',
      name: 'teacherClassDetailTitle',
      desc: 'teacherClassDetailTitle',
      args: [],
    );
  }

  /// `Sessions`
  String get teacherClassTabSessions {
    return Intl.message(
      'Sessions',
      name: 'teacherClassTabSessions',
      desc: 'teacherClassTabSessions',
      args: [],
    );
  }

  /// `Students`
  String get teacherClassTabStudents {
    return Intl.message(
      'Students',
      name: 'teacherClassTabStudents',
      desc: 'teacherClassTabStudents',
      args: [],
    );
  }

  /// `Assignments`
  String get teacherClassTabAssignments {
    return Intl.message(
      'Assignments',
      name: 'teacherClassTabAssignments',
      desc: 'teacherClassTabAssignments',
      args: [],
    );
  }

  /// `Gradebook`
  String get teacherClassTabGradebook {
    return Intl.message(
      'Gradebook',
      name: 'teacherClassTabGradebook',
      desc: 'teacherClassTabGradebook',
      args: [],
    );
  }

  /// `Manage students`
  String get teacherClassManageStudents {
    return Intl.message(
      'Manage students',
      name: 'teacherClassManageStudents',
      desc: 'teacherClassManageStudents',
      args: [],
    );
  }

  /// `Delete recurring schedule?`
  String get teacherClassDeleteScheduleTitle {
    return Intl.message(
      'Delete recurring schedule?',
      name: 'teacherClassDeleteScheduleTitle',
      desc: 'teacherClassDeleteScheduleTitle',
      args: [],
    );
  }

  /// `Sessions already created are managed separately. Review and cancel each session if needed.`
  String get teacherClassDeleteScheduleMessage {
    return Intl.message(
      'Sessions already created are managed separately. Review and cancel each session if needed.',
      name: 'teacherClassDeleteScheduleMessage',
      desc: 'teacherClassDeleteScheduleMessage',
      args: [],
    );
  }

  /// `Delete schedule`
  String get teacherClassDeleteSchedule {
    return Intl.message(
      'Delete schedule',
      name: 'teacherClassDeleteSchedule',
      desc: 'teacherClassDeleteSchedule',
      args: [],
    );
  }

  /// `Students in class`
  String get teacherClassStudentsInClass {
    return Intl.message(
      'Students in class',
      name: 'teacherClassStudentsInClass',
      desc: 'teacherClassStudentsInClass',
      args: [],
    );
  }

  /// `Enrollment status: {status}`
  String teacherClassEnrollmentStatus(String status) {
    return Intl.message(
      'Enrollment status: $status',
      name: 'teacherClassEnrollmentStatus',
      desc: 'teacherClassEnrollmentStatus',
      args: [status],
    );
  }

  /// `Enrollment date: {date}`
  String teacherClassEnrolledDate(String date) {
    return Intl.message(
      'Enrollment date: $date',
      name: 'teacherClassEnrolledDate',
      desc: 'teacherClassEnrolledDate',
      args: [date],
    );
  }

  /// `View class gradebook`
  String get teacherClassViewGradebook {
    return Intl.message(
      'View class gradebook',
      name: 'teacherClassViewGradebook',
      desc: 'teacherClassViewGradebook',
      args: [],
    );
  }

  /// `{count, plural, =1{1 student} other{{count} students}}`
  String teacherClassCardStudentCount(int count) {
    return Intl.plural(
      count,
      one: '1 student',
      other: '$count students',
      name: 'teacherClassCardStudentCount',
      desc: 'teacherClassCardStudentCount',
      args: [count],
    );
  }

  /// `View class`
  String get teacherClassCardView {
    return Intl.message(
      'View class',
      name: 'teacherClassCardView',
      desc: 'teacherClassCardView',
      args: [],
    );
  }

  /// `View only`
  String get teacherClassReadOnly {
    return Intl.message(
      'View only',
      name: 'teacherClassReadOnly',
      desc: 'teacherClassReadOnly',
      args: [],
    );
  }

  /// `This class is archived. You can look up information but can't make changes.`
  String get teacherClassArchivedNote {
    return Intl.message(
      'This class is archived. You can look up information but can\'t make changes.',
      name: 'teacherClassArchivedNote',
      desc: 'teacherClassArchivedNote',
      args: [],
    );
  }

  /// `Teachers in class`
  String get teacherClassTeachersInClass {
    return Intl.message(
      'Teachers in class',
      name: 'teacherClassTeachersInClass',
      desc: 'teacherClassTeachersInClass',
      args: [],
    );
  }

  /// `General information`
  String get teacherClassGeneralInfo {
    return Intl.message(
      'General information',
      name: 'teacherClassGeneralInfo',
      desc: 'teacherClassGeneralInfo',
      args: [],
    );
  }

  /// `Teachers`
  String get teacherClassSummaryTeachers {
    return Intl.message(
      'Teachers',
      name: 'teacherClassSummaryTeachers',
      desc: 'teacherClassSummaryTeachers',
      args: [],
    );
  }

  /// `Starts`
  String get teacherClassStart {
    return Intl.message(
      'Starts',
      name: 'teacherClassStart',
      desc: 'teacherClassStart',
      args: [],
    );
  }

  /// `Ends`
  String get teacherClassEnd {
    return Intl.message(
      'Ends',
      name: 'teacherClassEnd',
      desc: 'teacherClassEnd',
      args: [],
    );
  }

  /// `Assigned teachers`
  String get teacherClassAssignedTeachers {
    return Intl.message(
      'Assigned teachers',
      name: 'teacherClassAssignedTeachers',
      desc: 'teacherClassAssignedTeachers',
      args: [],
    );
  }

  /// `Recurring schedule`
  String get teacherClassRecurringSchedules {
    return Intl.message(
      'Recurring schedule',
      name: 'teacherClassRecurringSchedules',
      desc: 'teacherClassRecurringSchedules',
      args: [],
    );
  }

  /// `Add schedule`
  String get teacherClassAddSchedule {
    return Intl.message(
      'Add schedule',
      name: 'teacherClassAddSchedule',
      desc: 'teacherClassAddSchedule',
      args: [],
    );
  }

  /// `No recurring schedule yet.`
  String get teacherClassNoSchedules {
    return Intl.message(
      'No recurring schedule yet.',
      name: 'teacherClassNoSchedules',
      desc: 'teacherClassNoSchedules',
      args: [],
    );
  }

  /// `Sunday`
  String get teacherWeekdaySunday {
    return Intl.message(
      'Sunday',
      name: 'teacherWeekdaySunday',
      desc: 'teacherWeekdaySunday',
      args: [],
    );
  }

  /// `Weekday {number}`
  String teacherWeekdayNumber(String number) {
    return Intl.message(
      'Weekday $number',
      name: 'teacherWeekdayNumber',
      desc: 'Weekday label; number = day_of_week + 1 (2 = Monday)',
      args: [number],
    );
  }

  /// `Inactive`
  String get teacherClassScheduleInactive {
    return Intl.message(
      'Inactive',
      name: 'teacherClassScheduleInactive',
      desc: 'teacherClassScheduleInactive',
      args: [],
    );
  }

  /// `Active`
  String get teacherClassScheduleActive {
    return Intl.message(
      'Active',
      name: 'teacherClassScheduleActive',
      desc: 'teacherClassScheduleActive',
      args: [],
    );
  }

  /// `Schedule actions`
  String get teacherClassScheduleActions {
    return Intl.message(
      'Schedule actions',
      name: 'teacherClassScheduleActions',
      desc: 'teacherClassScheduleActions',
      args: [],
    );
  }

  /// `Delete recurring schedule`
  String get teacherClassDeleteRecurring {
    return Intl.message(
      'Delete recurring schedule',
      name: 'teacherClassDeleteRecurring',
      desc: 'teacherClassDeleteRecurring',
      args: [],
    );
  }

  /// `Generate sessions from schedule`
  String get teacherClassGenerateSessions {
    return Intl.message(
      'Generate sessions from schedule',
      name: 'teacherClassGenerateSessions',
      desc: 'teacherClassGenerateSessions',
      args: [],
    );
  }

  /// `Create session`
  String get teacherClassCreateSession {
    return Intl.message(
      'Create session',
      name: 'teacherClassCreateSession',
      desc: 'teacherClassCreateSession',
      args: [],
    );
  }

  /// `No sessions yet.`
  String get teacherClassNoSessions {
    return Intl.message(
      'No sessions yet.',
      name: 'teacherClassNoSessions',
      desc: 'teacherClassNoSessions',
      args: [],
    );
  }

  /// `Session`
  String get teacherClassSessionFallback {
    return Intl.message(
      'Session',
      name: 'teacherClassSessionFallback',
      desc: 'Fallback session title',
      args: [],
    );
  }

  /// `This class has no students yet.`
  String get teacherClassNoStudents {
    return Intl.message(
      'This class has no students yet.',
      name: 'teacherClassNoStudents',
      desc: 'teacherClassNoStudents',
      args: [],
    );
  }

  /// `Studying`
  String get teacherClassStudentActive {
    return Intl.message(
      'Studying',
      name: 'teacherClassStudentActive',
      desc: 'teacherClassStudentActive',
      args: [],
    );
  }

  /// `Joined {date}`
  String teacherClassStudentJoined(String date) {
    return Intl.message(
      'Joined $date',
      name: 'teacherClassStudentJoined',
      desc: 'teacherClassStudentJoined',
      args: [date],
    );
  }

  /// `No teachers assigned to this class yet.`
  String get teacherClassNoTeachers {
    return Intl.message(
      'No teachers assigned to this class yet.',
      name: 'teacherClassNoTeachers',
      desc: 'teacherClassNoTeachers',
      args: [],
    );
  }

  /// `No deadline set`
  String get teacherAssignmentNoDeadline {
    return Intl.message(
      'No deadline set',
      name: 'teacherAssignmentNoDeadline',
      desc: 'teacherAssignmentNoDeadline',
      args: [],
    );
  }

  /// `Due {date}`
  String teacherAssignmentDeadline(String date) {
    return Intl.message(
      'Due $date',
      name: 'teacherAssignmentDeadline',
      desc: 'teacherAssignmentDeadline',
      args: [date],
    );
  }

  /// `Easy`
  String get teacherDifficultyEasy {
    return Intl.message(
      'Easy',
      name: 'teacherDifficultyEasy',
      desc: 'teacherDifficultyEasy',
      args: [],
    );
  }

  /// `Medium`
  String get teacherDifficultyMedium {
    return Intl.message(
      'Medium',
      name: 'teacherDifficultyMedium',
      desc: 'teacherDifficultyMedium',
      args: [],
    );
  }

  /// `Hard`
  String get teacherDifficultyHard {
    return Intl.message(
      'Hard',
      name: 'teacherDifficultyHard',
      desc: 'teacherDifficultyHard',
      args: [],
    );
  }

  /// `Publish this assignment to students?`
  String get teacherAssignmentPublishConfirm {
    return Intl.message(
      'Publish this assignment to students?',
      name: 'teacherAssignmentPublishConfirm',
      desc: 'teacherAssignmentPublishConfirm',
      args: [],
    );
  }

  /// `Unpublish this assignment?`
  String get teacherAssignmentUnpublishConfirm {
    return Intl.message(
      'Unpublish this assignment?',
      name: 'teacherAssignmentUnpublishConfirm',
      desc: 'teacherAssignmentUnpublishConfirm',
      args: [],
    );
  }

  /// `Assignment details`
  String get teacherAssignmentDetailTitle {
    return Intl.message(
      'Assignment details',
      name: 'teacherAssignmentDetailTitle',
      desc: 'teacherAssignmentDetailTitle',
      args: [],
    );
  }

  /// `Published`
  String get teacherAssignmentPublished {
    return Intl.message(
      'Published',
      name: 'teacherAssignmentPublished',
      desc: 'teacherAssignmentPublished',
      args: [],
    );
  }

  /// `Draft`
  String get teacherAssignmentDraft {
    return Intl.message(
      'Draft',
      name: 'teacherAssignmentDraft',
      desc: 'teacherAssignmentDraft',
      args: [],
    );
  }

  /// `Languages: {languages}`
  String teacherAssignmentLanguages(String languages) {
    return Intl.message(
      'Languages: $languages',
      name: 'teacherAssignmentLanguages',
      desc: 'teacherAssignmentLanguages',
      args: [languages],
    );
  }

  /// `Unpublish`
  String get teacherAssignmentUnpublish {
    return Intl.message(
      'Unpublish',
      name: 'teacherAssignmentUnpublish',
      desc: 'teacherAssignmentUnpublish',
      args: [],
    );
  }

  /// `Publish`
  String get teacherAssignmentPublish {
    return Intl.message(
      'Publish',
      name: 'teacherAssignmentPublish',
      desc: 'teacherAssignmentPublish',
      args: [],
    );
  }

  /// `Edit assignment content`
  String get teacherAssignmentEditTitle {
    return Intl.message(
      'Edit assignment content',
      name: 'teacherAssignmentEditTitle',
      desc: 'teacherAssignmentEditTitle',
      args: [],
    );
  }

  /// `Title`
  String get teacherAssignmentFieldTitle {
    return Intl.message(
      'Title',
      name: 'teacherAssignmentFieldTitle',
      desc: 'teacherAssignmentFieldTitle',
      args: [],
    );
  }

  /// `Problem statement`
  String get teacherAssignmentFieldContent {
    return Intl.message(
      'Problem statement',
      name: 'teacherAssignmentFieldContent',
      desc: 'teacherAssignmentFieldContent',
      args: [],
    );
  }

  /// `Starter code`
  String get teacherAssignmentFieldStarterCode {
    return Intl.message(
      'Starter code',
      name: 'teacherAssignmentFieldStarterCode',
      desc: 'teacherAssignmentFieldStarterCode',
      args: [],
    );
  }

  /// `Fill in both the title and content.`
  String get teacherAssignmentEditInvalid {
    return Intl.message(
      'Fill in both the title and content.',
      name: 'teacherAssignmentEditInvalid',
      desc: 'teacherAssignmentEditInvalid',
      args: [],
    );
  }

  /// `Edit`
  String get teacherAssignmentEdit {
    return Intl.message(
      'Edit',
      name: 'teacherAssignmentEdit',
      desc: 'teacherAssignmentEdit',
      args: [],
    );
  }

  /// `Testcases`
  String get teacherAssignmentTestcases {
    return Intl.message(
      'Testcases',
      name: 'teacherAssignmentTestcases',
      desc: 'teacherAssignmentTestcases',
      args: [],
    );
  }

  /// `Submissions`
  String get teacherAssignmentSubmissions {
    return Intl.message(
      'Submissions',
      name: 'teacherAssignmentSubmissions',
      desc: 'teacherAssignmentSubmissions',
      args: [],
    );
  }

  /// `Each row is one submission, not one student.`
  String get teacherAssignmentSubmissionsHint {
    return Intl.message(
      'Each row is one submission, not one student.',
      name: 'teacherAssignmentSubmissionsHint',
      desc: 'teacherAssignmentSubmissionsHint',
      args: [],
    );
  }

  /// `New coding assignment`
  String get teacherAssignmentNewTitle {
    return Intl.message(
      'New coding assignment',
      name: 'teacherAssignmentNewTitle',
      desc: 'teacherAssignmentNewTitle',
      args: [],
    );
  }

  /// `Difficulty`
  String get teacherAssignmentFieldDifficulty {
    return Intl.message(
      'Difficulty',
      name: 'teacherAssignmentFieldDifficulty',
      desc: 'teacherAssignmentFieldDifficulty',
      args: [],
    );
  }

  /// `Assignment type`
  String get teacherAssignmentFieldType {
    return Intl.message(
      'Assignment type',
      name: 'teacherAssignmentFieldType',
      desc: 'teacherAssignmentFieldType',
      args: [],
    );
  }

  /// `Homework`
  String get teacherAssignmentTypeHomework {
    return Intl.message(
      'Homework',
      name: 'teacherAssignmentTypeHomework',
      desc: 'teacherAssignmentTypeHomework',
      args: [],
    );
  }

  /// `Project`
  String get teacherAssignmentTypeProject {
    return Intl.message(
      'Project',
      name: 'teacherAssignmentTypeProject',
      desc: 'teacherAssignmentTypeProject',
      args: [],
    );
  }

  /// `Allow late submissions`
  String get teacherAssignmentFieldAllowLate {
    return Intl.message(
      'Allow late submissions',
      name: 'teacherAssignmentFieldAllowLate',
      desc: 'teacherAssignmentFieldAllowLate',
      args: [],
    );
  }

  /// `Allow`
  String get teacherAssignmentAllow {
    return Intl.message(
      'Allow',
      name: 'teacherAssignmentAllow',
      desc: 'teacherAssignmentAllow',
      args: [],
    );
  }

  /// `Don't allow`
  String get teacherAssignmentDisallow {
    return Intl.message(
      'Don\'t allow',
      name: 'teacherAssignmentDisallow',
      desc: 'teacherAssignmentDisallow',
      args: [],
    );
  }

  /// `Start`
  String get teacherAssignmentFieldStart {
    return Intl.message(
      'Start',
      name: 'teacherAssignmentFieldStart',
      desc: 'teacherAssignmentFieldStart',
      args: [],
    );
  }

  /// `Deadline`
  String get teacherAssignmentFieldDeadline {
    return Intl.message(
      'Deadline',
      name: 'teacherAssignmentFieldDeadline',
      desc: 'teacherAssignmentFieldDeadline',
      args: [],
    );
  }

  /// `Languages (comma-separated)`
  String get teacherAssignmentFieldLanguages {
    return Intl.message(
      'Languages (comma-separated)',
      name: 'teacherAssignmentFieldLanguages',
      desc: 'teacherAssignmentFieldLanguages',
      args: [],
    );
  }

  /// `Late penalty (%)`
  String get teacherAssignmentFieldLatePenalty {
    return Intl.message(
      'Late penalty (%)',
      name: 'teacherAssignmentFieldLatePenalty',
      desc: 'teacherAssignmentFieldLatePenalty',
      args: [],
    );
  }

  /// `Maximum late days`
  String get teacherAssignmentFieldMaxLateDays {
    return Intl.message(
      'Maximum late days',
      name: 'teacherAssignmentFieldMaxLateDays',
      desc: 'teacherAssignmentFieldMaxLateDays',
      args: [],
    );
  }

  /// `Grace period (minutes)`
  String get teacherAssignmentFieldGracePeriod {
    return Intl.message(
      'Grace period (minutes)',
      name: 'teacherAssignmentFieldGracePeriod',
      desc: 'teacherAssignmentFieldGracePeriod',
      args: [],
    );
  }

  /// `Enter a title of at least 3 characters and the problem statement.`
  String get teacherAssignmentCreateInvalidTitle {
    return Intl.message(
      'Enter a title of at least 3 characters and the problem statement.',
      name: 'teacherAssignmentCreateInvalidTitle',
      desc: 'teacherAssignmentCreateInvalidTitle',
      args: [],
    );
  }

  /// `Invalid difficulty.`
  String get teacherAssignmentInvalidDifficulty {
    return Intl.message(
      'Invalid difficulty.',
      name: 'teacherAssignmentInvalidDifficulty',
      desc: 'teacherAssignmentInvalidDifficulty',
      args: [],
    );
  }

  /// `Choose at least one language.`
  String get teacherAssignmentLanguageRequired {
    return Intl.message(
      'Choose at least one language.',
      name: 'teacherAssignmentLanguageRequired',
      desc: 'teacherAssignmentLanguageRequired',
      args: [],
    );
  }

  /// `Please choose the start time and deadline again.`
  String get teacherAssignmentInvalidTimes {
    return Intl.message(
      'Please choose the start time and deadline again.',
      name: 'teacherAssignmentInvalidTimes',
      desc: 'teacherAssignmentInvalidTimes',
      args: [],
    );
  }

  /// `The deadline must be after the start time.`
  String get teacherAssignmentDeadlineAfterStart {
    return Intl.message(
      'The deadline must be after the start time.',
      name: 'teacherAssignmentDeadlineAfterStart',
      desc: 'teacherAssignmentDeadlineAfterStart',
      args: [],
    );
  }

  /// `Allow late submissions accepts true or false.`
  String get teacherAssignmentAllowLateInvalid {
    return Intl.message(
      'Allow late submissions accepts true or false.',
      name: 'teacherAssignmentAllowLateInvalid',
      desc: 'teacherAssignmentAllowLateInvalid',
      args: [],
    );
  }

  /// `{field} is invalid.`
  String teacherFieldInvalid(String field) {
    return Intl.message(
      '$field is invalid.',
      name: 'teacherFieldInvalid',
      desc: 'teacherFieldInvalid',
      args: [field],
    );
  }

  /// `Coding assignments`
  String get teacherAssignmentListTitle {
    return Intl.message(
      'Coding assignments',
      name: 'teacherAssignmentListTitle',
      desc: 'teacherAssignmentListTitle',
      args: [],
    );
  }

  /// `Create assignment`
  String get teacherAssignmentCreate {
    return Intl.message(
      'Create assignment',
      name: 'teacherAssignmentCreate',
      desc: 'teacherAssignmentCreate',
      args: [],
    );
  }

  /// `No coding assignments yet.`
  String get teacherAssignmentEmpty {
    return Intl.message(
      'No coding assignments yet.',
      name: 'teacherAssignmentEmpty',
      desc: 'teacherAssignmentEmpty',
      args: [],
    );
  }

  /// `Submissions`
  String get teacherAssignmentSubmissionList {
    return Intl.message(
      'Submissions',
      name: 'teacherAssignmentSubmissionList',
      desc: 'teacherAssignmentSubmissionList',
      args: [],
    );
  }

  /// `Add testcase`
  String get teacherTestcaseAdd {
    return Intl.message(
      'Add testcase',
      name: 'teacherTestcaseAdd',
      desc: 'teacherTestcaseAdd',
      args: [],
    );
  }

  /// `New testcase`
  String get teacherTestcaseNew {
    return Intl.message(
      'New testcase',
      name: 'teacherTestcaseNew',
      desc: 'teacherTestcaseNew',
      args: [],
    );
  }

  /// `Hidden from students`
  String get teacherTestcaseFieldHidden {
    return Intl.message(
      'Hidden from students',
      name: 'teacherTestcaseFieldHidden',
      desc: 'teacherTestcaseFieldHidden',
      args: [],
    );
  }

  /// `Hidden`
  String get teacherTestcaseHidden {
    return Intl.message(
      'Hidden',
      name: 'teacherTestcaseHidden',
      desc: 'teacherTestcaseHidden',
      args: [],
    );
  }

  /// `Public`
  String get teacherTestcasePublic {
    return Intl.message(
      'Public',
      name: 'teacherTestcasePublic',
      desc: 'teacherTestcasePublic',
      args: [],
    );
  }

  /// `Input`
  String get teacherTestcaseFieldInput {
    return Intl.message(
      'Input',
      name: 'teacherTestcaseFieldInput',
      desc: 'teacherTestcaseFieldInput',
      args: [],
    );
  }

  /// `Expected output`
  String get teacherTestcaseFieldExpectedOutput {
    return Intl.message(
      'Expected output',
      name: 'teacherTestcaseFieldExpectedOutput',
      desc: 'teacherTestcaseFieldExpectedOutput',
      args: [],
    );
  }

  /// `Fill in Input/Output and choose true or false for hidden testcase.`
  String get teacherTestcaseInvalid {
    return Intl.message(
      'Fill in Input/Output and choose true or false for hidden testcase.',
      name: 'teacherTestcaseInvalid',
      desc: 'teacherTestcaseInvalid',
      args: [],
    );
  }

  /// `No testcases yet.`
  String get teacherTestcaseEmpty {
    return Intl.message(
      'No testcases yet.',
      name: 'teacherTestcaseEmpty',
      desc: 'teacherTestcaseEmpty',
      args: [],
    );
  }

  /// `No submissions yet.`
  String get teacherSubmissionEmpty {
    return Intl.message(
      'No submissions yet.',
      name: 'teacherSubmissionEmpty',
      desc: 'teacherSubmissionEmpty',
      args: [],
    );
  }

  /// `Testcase {number}`
  String teacherTestcaseTitle(int number) {
    return Intl.message(
      'Testcase $number',
      name: 'teacherTestcaseTitle',
      desc: 'teacherTestcaseTitle',
      args: [number],
    );
  }

  /// `Input: {input}\nOutput: {output}`
  String teacherTestcaseInputOutput(String input, String output) {
    return Intl.message(
      'Input: $input\nOutput: $output',
      name: 'teacherTestcaseInputOutput',
      desc: 'teacherTestcaseInputOutput',
      args: [input, output],
    );
  }

  /// `Not provided`
  String get teacherTestcaseOutputNotProvided {
    return Intl.message(
      'Not provided',
      name: 'teacherTestcaseOutputNotProvided',
      desc: 'teacherTestcaseOutputNotProvided',
      args: [],
    );
  }

  /// `{language} · {passed}/{total} testcase\n{createdAt}`
  String teacherSubmissionSummary(
    String language,
    String passed,
    String total,
    String createdAt,
  ) {
    return Intl.message(
      '$language · $passed/$total testcase\n$createdAt',
      name: 'teacherSubmissionSummary',
      desc: 'teacherSubmissionSummary',
      args: [language, passed, total, createdAt],
    );
  }

  /// `Submission · Read only`
  String get teacherSubmissionReadOnlyTitle {
    return Intl.message(
      'Submission · Read only',
      name: 'teacherSubmissionReadOnlyTitle',
      desc: 'teacherSubmissionReadOnlyTitle',
      args: [],
    );
  }

  /// `Result: {verdict}\nScore: {score}\nTime: {time} · Memory: {memory}`
  String teacherSubmissionDetail(
    String verdict,
    String score,
    String time,
    String memory,
  ) {
    return Intl.message(
      'Result: $verdict\nScore: $score\nTime: $time · Memory: $memory',
      name: 'teacherSubmissionDetail',
      desc: 'teacherSubmissionDetail',
      args: [verdict, score, time, memory],
    );
  }

  /// `Delete testcase`
  String get teacherTestcaseDelete {
    return Intl.message(
      'Delete testcase',
      name: 'teacherTestcaseDelete',
      desc: 'teacherTestcaseDelete',
      args: [],
    );
  }

  /// `Delete this testcase?`
  String get teacherTestcaseDeleteConfirm {
    return Intl.message(
      'Delete this testcase?',
      name: 'teacherTestcaseDeleteConfirm',
      desc: 'teacherTestcaseDeleteConfirm',
      args: [],
    );
  }

  /// `Clear time`
  String get teacherToolClearTime {
    return Intl.message(
      'Clear time',
      name: 'teacherToolClearTime',
      desc: 'teacherToolClearTime',
      args: [],
    );
  }

  /// `Class tools`
  String get teacherClassToolsTitle {
    return Intl.message(
      'Class tools',
      name: 'teacherClassToolsTitle',
      desc: 'teacherClassToolsTitle',
      args: [],
    );
  }

  /// `Class archived · View only`
  String get teacherClassToolsArchived {
    return Intl.message(
      'Class archived · View only',
      name: 'teacherClassToolsArchived',
      desc: 'teacherClassToolsArchived',
      args: [],
    );
  }

  /// `Class`
  String get teacherClassFallbackName {
    return Intl.message(
      'Class',
      name: 'teacherClassFallbackName',
      desc: 'Fallback class name',
      args: [],
    );
  }

  /// `Permissions follow your assignment.`
  String get teacherClassToolsPermissionNote {
    return Intl.message(
      'Permissions follow your assignment.',
      name: 'teacherClassToolsPermissionNote',
      desc: 'teacherClassToolsPermissionNote',
      args: [],
    );
  }

  /// `Assignments, testcases and submissions`
  String get teacherClassToolsAssignmentsSubtitle {
    return Intl.message(
      'Assignments, testcases and submissions',
      name: 'teacherClassToolsAssignmentsSubtitle',
      desc: 'teacherClassToolsAssignmentsSubtitle',
      args: [],
    );
  }

  /// `Gradebook and final results`
  String get teacherClassToolsGradebook {
    return Intl.message(
      'Gradebook and final results',
      name: 'teacherClassToolsGradebook',
      desc: 'teacherClassToolsGradebook',
      args: [],
    );
  }

  /// `Find teachers by name`
  String get teacherPeopleFindTeacher {
    return Intl.message(
      'Find teachers by name',
      name: 'teacherPeopleFindTeacher',
      desc: 'teacherPeopleFindTeacher',
      args: [],
    );
  }

  /// `Find students by name`
  String get teacherPeopleFindStudent {
    return Intl.message(
      'Find students by name',
      name: 'teacherPeopleFindStudent',
      desc: 'teacherPeopleFindStudent',
      args: [],
    );
  }

  /// `Role`
  String get teacherPeopleFieldRole {
    return Intl.message(
      'Role',
      name: 'teacherPeopleFieldRole',
      desc: 'teacherPeopleFieldRole',
      args: [],
    );
  }

  /// `Keyword`
  String get teacherPeopleFieldKeyword {
    return Intl.message(
      'Keyword',
      name: 'teacherPeopleFieldKeyword',
      desc: 'teacherPeopleFieldKeyword',
      args: [],
    );
  }

  /// `Enter a name to search.`
  String get teacherPeopleKeywordRequired {
    return Intl.message(
      'Enter a name to search.',
      name: 'teacherPeopleKeywordRequired',
      desc: 'teacherPeopleKeywordRequired',
      args: [],
    );
  }

  /// `Role must be primary or assistant.`
  String get teacherPeopleRoleInvalid {
    return Intl.message(
      'Role must be primary or assistant.',
      name: 'teacherPeopleRoleInvalid',
      desc: 'teacherPeopleRoleInvalid',
      args: [],
    );
  }

  /// `Choose a match`
  String get teacherPeopleChoose {
    return Intl.message(
      'Choose a match',
      name: 'teacherPeopleChoose',
      desc: 'teacherPeopleChoose',
      args: [],
    );
  }

  /// `No one found who can be added.`
  String get teacherPeopleNoMatch {
    return Intl.message(
      'No one found who can be added.',
      name: 'teacherPeopleNoMatch',
      desc: 'teacherPeopleNoMatch',
      args: [],
    );
  }

  /// `No one selected.`
  String get teacherPeopleNotChosen {
    return Intl.message(
      'No one selected.',
      name: 'teacherPeopleNotChosen',
      desc: 'teacherPeopleNotChosen',
      args: [],
    );
  }

  /// `Add member`
  String get teacherPeopleAddMember {
    return Intl.message(
      'Add member',
      name: 'teacherPeopleAddMember',
      desc: 'teacherPeopleAddMember',
      args: [],
    );
  }

  /// `No members yet.`
  String get teacherPeopleEmpty {
    return Intl.message(
      'No members yet.',
      name: 'teacherPeopleEmpty',
      desc: 'teacherPeopleEmpty',
      args: [],
    );
  }

  /// `Member`
  String get teacherPeopleMemberFallback {
    return Intl.message(
      'Member',
      name: 'teacherPeopleMemberFallback',
      desc: 'teacherPeopleMemberFallback',
      args: [],
    );
  }

  /// `Remove from class`
  String get teacherPeopleRemove {
    return Intl.message(
      'Remove from class',
      name: 'teacherPeopleRemove',
      desc: 'teacherPeopleRemove',
      args: [],
    );
  }

  /// `Remove this person from the class?`
  String get teacherPeopleRemoveConfirm {
    return Intl.message(
      'Remove this person from the class?',
      name: 'teacherPeopleRemoveConfirm',
      desc: 'teacherPeopleRemoveConfirm',
      args: [],
    );
  }

  /// `Add grade column`
  String get teacherGradeColumnAdd {
    return Intl.message(
      'Add grade column',
      name: 'teacherGradeColumnAdd',
      desc: 'teacherGradeColumnAdd',
      args: [],
    );
  }

  /// `Edit grade column`
  String get teacherGradeColumnEditTitle {
    return Intl.message(
      'Edit grade column',
      name: 'teacherGradeColumnEditTitle',
      desc: 'teacherGradeColumnEditTitle',
      args: [],
    );
  }

  /// `Grade type`
  String get teacherGradeFieldType {
    return Intl.message(
      'Grade type',
      name: 'teacherGradeFieldType',
      desc: 'teacherGradeFieldType',
      args: [],
    );
  }

  /// `Assignment`
  String get teacherGradeTypeAssignment {
    return Intl.message(
      'Assignment',
      name: 'teacherGradeTypeAssignment',
      desc: 'teacherGradeTypeAssignment',
      args: [],
    );
  }

  /// `Quick quiz`
  String get teacherGradeTypeQuiz {
    return Intl.message(
      'Quick quiz',
      name: 'teacherGradeTypeQuiz',
      desc: 'teacherGradeTypeQuiz',
      args: [],
    );
  }

  /// `Midterm`
  String get teacherGradeTypeMidterm {
    return Intl.message(
      'Midterm',
      name: 'teacherGradeTypeMidterm',
      desc: 'teacherGradeTypeMidterm',
      args: [],
    );
  }

  /// `Final`
  String get teacherGradeTypeFinal {
    return Intl.message(
      'Final',
      name: 'teacherGradeTypeFinal',
      desc: 'teacherGradeTypeFinal',
      args: [],
    );
  }

  /// `Attendance`
  String get teacherGradeTypeAttendance {
    return Intl.message(
      'Attendance',
      name: 'teacherGradeTypeAttendance',
      desc: 'teacherGradeTypeAttendance',
      args: [],
    );
  }

  /// `Participation`
  String get teacherGradeTypeParticipation {
    return Intl.message(
      'Participation',
      name: 'teacherGradeTypeParticipation',
      desc: 'teacherGradeTypeParticipation',
      args: [],
    );
  }

  /// `Project`
  String get teacherGradeTypeProject {
    return Intl.message(
      'Project',
      name: 'teacherGradeTypeProject',
      desc: 'teacherGradeTypeProject',
      args: [],
    );
  }

  /// `Other`
  String get teacherGradeTypeOther {
    return Intl.message(
      'Other',
      name: 'teacherGradeTypeOther',
      desc: 'teacherGradeTypeOther',
      args: [],
    );
  }

  /// `Column name`
  String get teacherGradeFieldColumnName {
    return Intl.message(
      'Column name',
      name: 'teacherGradeFieldColumnName',
      desc: 'teacherGradeFieldColumnName',
      args: [],
    );
  }

  /// `Max score`
  String get teacherGradeFieldMaxScore {
    return Intl.message(
      'Max score',
      name: 'teacherGradeFieldMaxScore',
      desc: 'teacherGradeFieldMaxScore',
      args: [],
    );
  }

  /// `Weight (0–1)`
  String get teacherGradeFieldWeight {
    return Intl.message(
      'Weight (0–1)',
      name: 'teacherGradeFieldWeight',
      desc: 'teacherGradeFieldWeight',
      args: [],
    );
  }

  /// `Column name must be 1–100 characters.`
  String get teacherGradeColumnNameInvalid {
    return Intl.message(
      'Column name must be 1–100 characters.',
      name: 'teacherGradeColumnNameInvalid',
      desc: 'teacherGradeColumnNameInvalid',
      args: [],
    );
  }

  /// `Valid types: {types}`
  String teacherGradeTypeInvalid(String types) {
    return Intl.message(
      'Valid types: $types',
      name: 'teacherGradeTypeInvalid',
      desc: 'teacherGradeTypeInvalid',
      args: [types],
    );
  }

  /// `Max score must be greater than 0; weight within (0, 1].`
  String get teacherGradeScaleInvalid {
    return Intl.message(
      'Max score must be greater than 0; weight within (0, 1].',
      name: 'teacherGradeScaleInvalid',
      desc: 'teacherGradeScaleInvalid',
      args: [],
    );
  }

  /// `Delete the configuration of column “{name}”? Students' saved grades are kept. This doesn't delete grades or recalculate final results.`
  String teacherGradeColumnDeleteConfirm(String name) {
    return Intl.message(
      'Delete the configuration of column “$name”? Students\' saved grades are kept. This doesn\'t delete grades or recalculate final results.',
      name: 'teacherGradeColumnDeleteConfirm',
      desc: 'teacherGradeColumnDeleteConfirm',
      args: [name],
    );
  }

  /// `Grade column updated.`
  String get teacherGradeColumnUpdated {
    return Intl.message(
      'Grade column updated.',
      name: 'teacherGradeColumnUpdated',
      desc: 'teacherGradeColumnUpdated',
      args: [],
    );
  }

  /// `Grade columns`
  String get teacherGradeColumnsTitle {
    return Intl.message(
      'Grade columns',
      name: 'teacherGradeColumnsTitle',
      desc: 'teacherGradeColumnsTitle',
      args: [],
    );
  }

  /// `Set the name, max score and weight before entering grades. Changing the configuration doesn't modify saved grades.`
  String get teacherGradeColumnsIntro {
    return Intl.message(
      'Set the name, max score and weight before entering grades. Changing the configuration doesn\'t modify saved grades.',
      name: 'teacherGradeColumnsIntro',
      desc: 'teacherGradeColumnsIntro',
      args: [],
    );
  }

  /// `No grade columns yet. Add a column to get started.`
  String get teacherGradeColumnsEmpty {
    return Intl.message(
      'No grade columns yet. Add a column to get started.',
      name: 'teacherGradeColumnsEmpty',
      desc: 'teacherGradeColumnsEmpty',
      args: [],
    );
  }

  /// `Max score {max} · Weight {weight}`
  String teacherGradeColumnSubtitle(String max, String weight) {
    return Intl.message(
      'Max score $max · Weight $weight',
      name: 'teacherGradeColumnSubtitle',
      desc: 'teacherGradeColumnSubtitle',
      args: [max, weight],
    );
  }

  /// `Actions for column {name}`
  String teacherGradeColumnActions(String name) {
    return Intl.message(
      'Actions for column $name',
      name: 'teacherGradeColumnActions',
      desc: 'teacherGradeColumnActions',
      args: [name],
    );
  }

  /// `Edit column`
  String get teacherGradeColumnEdit {
    return Intl.message(
      'Edit column',
      name: 'teacherGradeColumnEdit',
      desc: 'teacherGradeColumnEdit',
      args: [],
    );
  }

  /// `Move up`
  String get teacherGradeColumnMoveUp {
    return Intl.message(
      'Move up',
      name: 'teacherGradeColumnMoveUp',
      desc: 'teacherGradeColumnMoveUp',
      args: [],
    );
  }

  /// `Move down`
  String get teacherGradeColumnMoveDown {
    return Intl.message(
      'Move down',
      name: 'teacherGradeColumnMoveDown',
      desc: 'teacherGradeColumnMoveDown',
      args: [],
    );
  }

  /// `Delete column configuration`
  String get teacherGradeColumnDelete {
    return Intl.message(
      'Delete column configuration',
      name: 'teacherGradeColumnDelete',
      desc: 'teacherGradeColumnDelete',
      args: [],
    );
  }

  /// `Student {id}: {error}`
  String teacherGradeStudentError(String id, String error) {
    return Intl.message(
      'Student $id: $error',
      name: 'teacherGradeStudentError',
      desc: 'teacherGradeStudentError',
      args: [id, error],
    );
  }

  /// `It's unclear whether the grade batch was saved. Your drafts are kept. Go back and check the gradebook before entering more; don't resubmit.`
  String get teacherGradeUncertainSave {
    return Intl.message(
      'It\'s unclear whether the grade batch was saved. Your drafts are kept. Go back and check the gradebook before entering more; don\'t resubmit.',
      name: 'teacherGradeUncertainSave',
      desc: 'teacherGradeUncertainSave',
      args: [],
    );
  }

  /// `Score`
  String get teacherGradeFieldScore {
    return Intl.message(
      'Score',
      name: 'teacherGradeFieldScore',
      desc: 'teacherGradeFieldScore',
      args: [],
    );
  }

  /// `Feedback`
  String get teacherGradeFieldFeedback {
    return Intl.message(
      'Feedback',
      name: 'teacherGradeFieldFeedback',
      desc: 'teacherGradeFieldFeedback',
      args: [],
    );
  }

  /// `Discard unsaved grade drafts?`
  String get teacherGradeDiscardDrafts {
    return Intl.message(
      'Discard unsaved grade drafts?',
      name: 'teacherGradeDiscardDrafts',
      desc: 'teacherGradeDiscardDrafts',
      args: [],
    );
  }

  /// `Class gradebook`
  String get teacherGradebookTitle {
    return Intl.message(
      'Class gradebook',
      name: 'teacherGradebookTitle',
      desc: 'teacherGradebookTitle',
      args: [],
    );
  }

  /// `Manage grade columns`
  String get teacherGradeManageColumns {
    return Intl.message(
      'Manage grade columns',
      name: 'teacherGradeManageColumns',
      desc: 'teacherGradeManageColumns',
      args: [],
    );
  }

  /// `Final results`
  String get teacherGradeFinal {
    return Intl.message(
      'Final results',
      name: 'teacherGradeFinal',
      desc: 'teacherGradeFinal',
      args: [],
    );
  }

  /// `No students in the gradebook yet.`
  String get teacherGradebookEmpty {
    return Intl.message(
      'No students in the gradebook yet.',
      name: 'teacherGradebookEmpty',
      desc: 'teacherGradebookEmpty',
      args: [],
    );
  }

  /// `Recalculate final grades from saved grades?`
  String get teacherFinalRecalculateConfirm {
    return Intl.message(
      'Recalculate final grades from saved grades?',
      name: 'teacherFinalRecalculateConfirm',
      desc: 'teacherFinalRecalculateConfirm',
      args: [],
    );
  }

  /// `Finalize the whole class's results? Review each student before confirming.`
  String get teacherFinalFinalizeConfirm {
    return Intl.message(
      'Finalize the whole class\'s results? Review each student before confirming.',
      name: 'teacherFinalFinalizeConfirm',
      desc: 'teacherFinalFinalizeConfirm',
      args: [],
    );
  }

  /// `Class final results`
  String get teacherFinalTitle {
    return Intl.message(
      'Class final results',
      name: 'teacherFinalTitle',
      desc: 'teacherFinalTitle',
      args: [],
    );
  }

  /// `Calculate results`
  String get teacherFinalCalculate {
    return Intl.message(
      'Calculate results',
      name: 'teacherFinalCalculate',
      desc: 'teacherFinalCalculate',
      args: [],
    );
  }

  /// `Finalize results`
  String get teacherFinalFinalize {
    return Intl.message(
      'Finalize results',
      name: 'teacherFinalFinalize',
      desc: 'teacherFinalFinalize',
      args: [],
    );
  }

  /// `Final results not calculated yet.`
  String get teacherFinalEmpty {
    return Intl.message(
      'Final results not calculated yet.',
      name: 'teacherFinalEmpty',
      desc: 'teacherFinalEmpty',
      args: [],
    );
  }

  /// `Rank {rank}`
  String teacherFinalRank(String rank) {
    return Intl.message(
      'Rank $rank',
      name: 'teacherFinalRank',
      desc: 'teacherFinalRank',
      args: [rank],
    );
  }

  /// `Not finalized`
  String get teacherFinalNotFinalized {
    return Intl.message(
      'Not finalized',
      name: 'teacherFinalNotFinalized',
      desc: 'teacherFinalNotFinalized',
      args: [],
    );
  }

  /// `Finalized: {date}`
  String teacherFinalFinalizedAt(String date) {
    return Intl.message(
      'Finalized: $date',
      name: 'teacherFinalFinalizedAt',
      desc: 'teacherFinalFinalizedAt',
      args: [date],
    );
  }

  /// `Edit final comment`
  String get teacherFinalEditNote {
    return Intl.message(
      'Edit final comment',
      name: 'teacherFinalEditNote',
      desc: 'teacherFinalEditNote',
      args: [],
    );
  }

  /// `Final comment`
  String get teacherFinalNoteTitle {
    return Intl.message(
      'Final comment',
      name: 'teacherFinalNoteTitle',
      desc: 'teacherFinalNoteTitle',
      args: [],
    );
  }

  /// `Grade column for new entries`
  String get teacherGradeColumnForEntry {
    return Intl.message(
      'Grade column for new entries',
      name: 'teacherGradeColumnForEntry',
      desc: 'teacherGradeColumnForEntry',
      args: [],
    );
  }

  /// `{name} · /{max} · weight {weight}`
  String teacherGradeColumnOption(String name, String max, String weight) {
    return Intl.message(
      '$name · /$max · weight $weight',
      name: 'teacherGradeColumnOption',
      desc: 'teacherGradeColumnOption',
      args: [name, max, weight],
    );
  }

  /// `Edit column configuration`
  String get teacherGradeColumnConfigEdit {
    return Intl.message(
      'Edit column configuration',
      name: 'teacherGradeColumnConfigEdit',
      desc: 'teacherGradeColumnConfigEdit',
      args: [],
    );
  }

  /// `Empty cells mean no grade yet. Existing grades are edited individually; final results use each saved grade's weight.`
  String get teacherGradeEntryHint {
    return Intl.message(
      'Empty cells mean no grade yet. Existing grades are edited individually; final results use each saved grade\'s weight.',
      name: 'teacherGradeEntryHint',
      desc: 'teacherGradeEntryHint',
      args: [],
    );
  }

  /// `Save {count} new grades`
  String teacherGradeSaveNew(int count) {
    return Intl.message(
      'Save $count new grades',
      name: 'teacherGradeSaveNew',
      desc: 'teacherGradeSaveNew',
      args: [count],
    );
  }

  /// `{count} saved grades`
  String teacherGradeSavedCount(int count) {
    return Intl.message(
      '$count saved grades',
      name: 'teacherGradeSavedCount',
      desc: 'teacherGradeSavedCount',
      args: [count],
    );
  }

  /// `{feedback}\nWeight {weight} · {gradedBy} · {gradedAt}`
  String teacherGradeItemSubtitle(
    String feedback,
    String weight,
    String gradedBy,
    String gradedAt,
  ) {
    return Intl.message(
      '$feedback\nWeight $weight · $gradedBy · $gradedAt',
      name: 'teacherGradeItemSubtitle',
      desc: 'teacherGradeItemSubtitle',
      args: [feedback, weight, gradedBy, gradedAt],
    );
  }

  /// `Edit grade`
  String get teacherGradeEdit {
    return Intl.message(
      'Edit grade',
      name: 'teacherGradeEdit',
      desc: 'teacherGradeEdit',
      args: [],
    );
  }

  /// `{name} · max {max}`
  String teacherGradeInputLabel(String name, String max) {
    return Intl.message(
      '$name · max $max',
      name: 'teacherGradeInputLabel',
      desc: 'teacherGradeInputLabel',
      args: [name, max],
    );
  }

  /// `Leave empty if not graded`
  String get teacherGradeInputHelper {
    return Intl.message(
      'Leave empty if not graded',
      name: 'teacherGradeInputHelper',
      desc: 'teacherGradeInputHelper',
      args: [],
    );
  }

  /// `Something went wrong. Please try again.`
  String get authErrorTryAgain {
    return Intl.message(
      'Something went wrong. Please try again.',
      name: 'authErrorTryAgain',
      desc: 'Generic auth/account error with retry hint',
      args: [],
    );
  }

  /// `Current password is incorrect`
  String get authWrongOldPassword {
    return Intl.message(
      'Current password is incorrect',
      name: 'authWrongOldPassword',
      desc: 'Change password: wrong old password',
      args: [],
    );
  }

  /// `Something went wrong while signing in`
  String get authLoginFailedGeneric {
    return Intl.message(
      'Something went wrong while signing in',
      name: 'authLoginFailedGeneric',
      desc: 'Login: unexpected response',
      args: [],
    );
  }

  /// `Couldn't determine the profile for the selected role, please sign in again`
  String get authSelectRoleProfileMismatch {
    return Intl.message(
      'Couldn\'t determine the profile for the selected role, please sign in again',
      name: 'authSelectRoleProfileMismatch',
      desc: 'Select role: profile mismatch',
      args: [],
    );
  }

  /// `Can't switch role: missing role information`
  String get authSwitchRoleMissingInfo {
    return Intl.message(
      'Can\'t switch role: missing role information',
      name: 'authSwitchRoleMissingInfo',
      desc: 'Profile switch failed because role id is missing',
      args: [],
    );
  }

  /// `Retry loading roles`
  String get accountRetryRoles {
    return Intl.message(
      'Retry loading roles',
      name: 'accountRetryRoles',
      desc: 'Shared account: retry loading role list',
      args: [],
    );
  }

  /// `Couldn't load data. Please try again.`
  String get authAddProfileLoadFailed {
    return Intl.message(
      'Couldn\'t load data. Please try again.',
      name: 'authAddProfileLoadFailed',
      desc: 'Add profile: load failed',
      args: [],
    );
  }

  /// `You already have all roles`
  String get authAddProfileAllRolesTitle {
    return Intl.message(
      'You already have all roles',
      name: 'authAddProfileAllRolesTitle',
      desc: 'Add profile: no more roles title',
      args: [],
    );
  }

  /// `There are no other roles to add to your account`
  String get authAddProfileAllRolesMessage {
    return Intl.message(
      'There are no other roles to add to your account',
      name: 'authAddProfileAllRolesMessage',
      desc: 'Add profile: no more roles message',
      args: [],
    );
  }

  /// `Choose a role to add`
  String get authAddProfileHeaderTitle {
    return Intl.message(
      'Choose a role to add',
      name: 'authAddProfileHeaderTitle',
      desc: 'Add profile header title',
      args: [],
    );
  }

  /// `The new role will be added to your account`
  String get authAddProfileHeaderSubtitle {
    return Intl.message(
      'The new role will be added to your account',
      name: 'authAddProfileHeaderSubtitle',
      desc: 'Add profile header subtitle',
      args: [],
    );
  }

  /// `AVAILABLE ROLES`
  String get authAddProfileAvailableSection {
    return Intl.message(
      'AVAILABLE ROLES',
      name: 'authAddProfileAvailableSection',
      desc: 'Add profile: available roles section header',
      args: [],
    );
  }

  /// `YOUR ROLES`
  String get authAddProfileExistingSection {
    return Intl.message(
      'YOUR ROLES',
      name: 'authAddProfileExistingSection',
      desc: 'Add profile: existing roles section header',
      args: [],
    );
  }

  /// `Full name must be at least 2 characters`
  String get authFullNameTooShort {
    return Intl.message(
      'Full name must be at least 2 characters',
      name: 'authFullNameTooShort',
      desc: 'Edit profile: name too short',
      args: [],
    );
  }

  /// `Phone number must have 10-11 digits`
  String get authPhoneInvalidLength {
    return Intl.message(
      'Phone number must have 10-11 digits',
      name: 'authPhoneInvalidLength',
      desc: 'Edit profile: invalid phone length',
      args: [],
    );
  }

  /// `Expires in {time}`
  String authOtpExpiresIn(String time) {
    return Intl.message(
      'Expires in $time',
      name: 'authOtpExpiresIn',
      desc: 'OTP countdown',
      args: [time],
    );
  }

  /// `Signing in with {provider} is only available in production`
  String authOAuthProductionOnly(String provider) {
    return Intl.message(
      'Signing in with $provider is only available in production',
      name: 'authOAuthProductionOnly',
      desc: 'OAuth not available on local env',
      args: [provider],
    );
  }

  /// `Couldn't sign in with {provider}`
  String authOAuthFailed(String provider) {
    return Intl.message(
      'Couldn\'t sign in with $provider',
      name: 'authOAuthFailed',
      desc: 'OAuth launch failed',
      args: [provider],
    );
  }

  /// `Organization owner`
  String get authRoleOrgOwner {
    return Intl.message(
      'Organization owner',
      name: 'authRoleOrgOwner',
      desc: 'Role label: org owner',
      args: [],
    );
  }

  /// `Administrator`
  String get authRoleAdmin {
    return Intl.message(
      'Administrator',
      name: 'authRoleAdmin',
      desc: 'Role label: admin',
      args: [],
    );
  }

  /// `Study, practice tests and track progress`
  String get authRoleStudentDescription {
    return Intl.message(
      'Study, practice tests and track progress',
      name: 'authRoleStudentDescription',
      desc: 'Role description: student',
      args: [],
    );
  }

  /// `Create courses, manage students`
  String get authRoleTeacherDescription {
    return Intl.message(
      'Create courses, manage students',
      name: 'authRoleTeacherDescription',
      desc: 'Role description: teacher',
      args: [],
    );
  }

  /// `Follow your child's learning results`
  String get authRoleParentDescription {
    return Intl.message(
      'Follow your child\'s learning results',
      name: 'authRoleParentDescription',
      desc: 'Role description: parent',
      args: [],
    );
  }

  /// `Manage your education organization`
  String get authRoleOrgOwnerDescription {
    return Intl.message(
      'Manage your education organization',
      name: 'authRoleOrgOwnerDescription',
      desc: 'Role description: org owner',
      args: [],
    );
  }

  /// `System administration`
  String get authRoleAdminDescription {
    return Intl.message(
      'System administration',
      name: 'authRoleAdminDescription',
      desc: 'Role description: admin',
      args: [],
    );
  }

  /// `Please enter your email`
  String get authValidatorEmailRequired {
    return Intl.message(
      'Please enter your email',
      name: 'authValidatorEmailRequired',
      desc: 'Validator: email required',
      args: [],
    );
  }

  /// `Please enter your password`
  String get authValidatorPasswordRequired {
    return Intl.message(
      'Please enter your password',
      name: 'authValidatorPasswordRequired',
      desc: 'Validator: password required',
      args: [],
    );
  }

  /// `Password must be at least 8 characters`
  String get authValidatorPasswordMinLength {
    return Intl.message(
      'Password must be at least 8 characters',
      name: 'authValidatorPasswordMinLength',
      desc: 'Validator: password min length',
      args: [],
    );
  }

  /// `Please enter a username`
  String get authValidatorUsernameRequired {
    return Intl.message(
      'Please enter a username',
      name: 'authValidatorUsernameRequired',
      desc: 'Validator: username required',
      args: [],
    );
  }

  /// `Username must be at least 3 characters`
  String get authValidatorUsernameMinLength {
    return Intl.message(
      'Username must be at least 3 characters',
      name: 'authValidatorUsernameMinLength',
      desc: 'Validator: username min length',
      args: [],
    );
  }

  /// `Please enter the OTP code`
  String get authValidatorOtpRequired {
    return Intl.message(
      'Please enter the OTP code',
      name: 'authValidatorOtpRequired',
      desc: 'Validator: OTP required',
      args: [],
    );
  }

  /// `OTP code must be 6 digits`
  String get authValidatorOtpLength {
    return Intl.message(
      'OTP code must be 6 digits',
      name: 'authValidatorOtpLength',
      desc: 'Validator: OTP length',
      args: [],
    );
  }

  /// `Please enter {field}`
  String authValidatorFieldRequired(String field) {
    return Intl.message(
      'Please enter $field',
      name: 'authValidatorFieldRequired',
      desc: 'Validator: generic required field',
      args: [field],
    );
  }

  /// `the information`
  String get authValidatorDefaultField {
    return Intl.message(
      'the information',
      name: 'authValidatorDefaultField',
      desc: 'Validator: default field name',
      args: [],
    );
  }

  /// `Learn anytime, anywhere`
  String get authCapStudentAnywhere {
    return Intl.message(
      'Learn anytime, anywhere',
      name: 'authCapStudentAnywhere',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Do exercises and tests`
  String get authCapStudentTests {
    return Intl.message(
      'Do exercises and tests',
      name: 'authCapStudentTests',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Track your own progress`
  String get authCapStudentProgress {
    return Intl.message(
      'Track your own progress',
      name: 'authCapStudentProgress',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Follow learning progress`
  String get authCapParentProgress {
    return Intl.message(
      'Follow learning progress',
      name: 'authCapParentProgress',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Get notifications and reports`
  String get authCapParentReports {
    return Intl.message(
      'Get notifications and reports',
      name: 'authCapParentReports',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Connect with teachers`
  String get authCapParentTeachers {
    return Intl.message(
      'Connect with teachers',
      name: 'authCapParentTeachers',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Manage classes easily`
  String get authCapTeacherClasses {
    return Intl.message(
      'Manage classes easily',
      name: 'authCapTeacherClasses',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Create and assign lessons`
  String get authCapTeacherLessons {
    return Intl.message(
      'Create and assign lessons',
      name: 'authCapTeacherLessons',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Track student results`
  String get authCapTeacherResults {
    return Intl.message(
      'Track student results',
      name: 'authCapTeacherResults',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Manage the organization`
  String get authCapOrgManage {
    return Intl.message(
      'Manage the organization',
      name: 'authCapOrgManage',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Manage staff`
  String get authCapOrgStaff {
    return Intl.message(
      'Manage staff',
      name: 'authCapOrgStaff',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Reports and statistics`
  String get authCapOrgReports {
    return Intl.message(
      'Reports and statistics',
      name: 'authCapOrgReports',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Your own workspace`
  String get authCapDefaultWorkspace {
    return Intl.message(
      'Your own workspace',
      name: 'authCapDefaultWorkspace',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `Appropriate access rights`
  String get authCapDefaultAccess {
    return Intl.message(
      'Appropriate access rights',
      name: 'authCapDefaultAccess',
      desc: 'Role capability',
      args: [],
    );
  }

  /// `No information`
  String get authDeviceNoInfo {
    return Intl.message(
      'No information',
      name: 'authDeviceNoInfo',
      desc: 'Device item: no info',
      args: [],
    );
  }

  /// `Just now`
  String get authDeviceJustNow {
    return Intl.message(
      'Just now',
      name: 'authDeviceJustNow',
      desc: 'Device last login: just now',
      args: [],
    );
  }

  /// `{count} min ago`
  String authDeviceMinutesAgo(int count) {
    return Intl.message(
      '$count min ago',
      name: 'authDeviceMinutesAgo',
      desc: 'Device last login minutes',
      args: [count],
    );
  }

  /// `{count} h ago`
  String authDeviceHoursAgo(int count) {
    return Intl.message(
      '$count h ago',
      name: 'authDeviceHoursAgo',
      desc: 'Device last login hours',
      args: [count],
    );
  }

  /// `Yesterday`
  String get authDeviceYesterday {
    return Intl.message(
      'Yesterday',
      name: 'authDeviceYesterday',
      desc: 'Device last login yesterday',
      args: [],
    );
  }

  /// `{count, plural, =1{1 day} other{{count} days}} ago`
  String authDeviceDaysAgo(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 day', other: '$count days')} ago',
      name: 'authDeviceDaysAgo',
      desc: 'Device last login days',
      args: [count],
    );
  }

  /// `Linked`
  String get authLinkedAccountLinked {
    return Intl.message(
      'Linked',
      name: 'authLinkedAccountLinked',
      desc: 'Linked account status',
      args: [],
    );
  }

  /// `Not linked`
  String get authLinkedAccountNotLinked {
    return Intl.message(
      'Not linked',
      name: 'authLinkedAccountNotLinked',
      desc: 'Linked account status',
      args: [],
    );
  }

  /// `Unlink`
  String get authLinkedAccountUnlink {
    return Intl.message(
      'Unlink',
      name: 'authLinkedAccountUnlink',
      desc: 'Linked account action: unlink',
      args: [],
    );
  }

  /// `Link`
  String get authLinkedAccountLink {
    return Intl.message(
      'Link',
      name: 'authLinkedAccountLink',
      desc: 'Linked account action: link',
      args: [],
    );
  }

  /// `Couldn't determine the account's role.`
  String get authInvalidSessionRole {
    return Intl.message(
      'Couldn\'t determine the account\'s role.',
      name: 'authInvalidSessionRole',
      desc: 'Main screen: session without role',
      args: [],
    );
  }

  /// `Master every skill`
  String get onboardingPage1Title {
    return Intl.message(
      'Master every skill',
      name: 'onboardingPage1Title',
      desc: 'Onboarding page 1 title',
      args: [],
    );
  }

  /// `Follow the right path and progress at your own pace.`
  String get onboardingPage1Subtitle {
    return Intl.message(
      'Follow the right path and progress at your own pace.',
      name: 'onboardingPage1Subtitle',
      desc: 'Onboarding page 1 subtitle',
      args: [],
    );
  }

  /// `every skill`
  String get onboardingPage1Highlight {
    return Intl.message(
      'every skill',
      name: 'onboardingPage1Highlight',
      desc:
          'Highlighted part of onboarding page 1 title (must be a substring of the title)',
      args: [],
    );
  }

  /// `Learn by doing`
  String get onboardingPage2Title {
    return Intl.message(
      'Learn by doing',
      name: 'onboardingPage2Title',
      desc: 'Onboarding page 2 title',
      args: [],
    );
  }

  /// `Turn knowledge into skills with exercises and real projects.`
  String get onboardingPage2Subtitle {
    return Intl.message(
      'Turn knowledge into skills with exercises and real projects.',
      name: 'onboardingPage2Subtitle',
      desc: 'Onboarding page 2 subtitle',
      args: [],
    );
  }

  /// `doing`
  String get onboardingPage2Highlight {
    return Intl.message(
      'doing',
      name: 'onboardingPage2Highlight',
      desc:
          'Highlighted part of onboarding page 2 title (must be a substring of the title)',
      args: [],
    );
  }

  /// `Grow together`
  String get onboardingPage3Title {
    return Intl.message(
      'Grow together',
      name: 'onboardingPage3Title',
      desc: 'Onboarding page 3 title',
      args: [],
    );
  }

  /// `Connect with a community of learners and instructors.`
  String get onboardingPage3Subtitle {
    return Intl.message(
      'Connect with a community of learners and instructors.',
      name: 'onboardingPage3Subtitle',
      desc: 'Onboarding page 3 subtitle',
      args: [],
    );
  }

  /// `together`
  String get onboardingPage3Highlight {
    return Intl.message(
      'together',
      name: 'onboardingPage3Highlight',
      desc:
          'Highlighted part of onboarding page 3 title (must be a substring of the title)',
      args: [],
    );
  }

  /// `Start learning`
  String get onboardingStartLearning {
    return Intl.message(
      'Start learning',
      name: 'onboardingStartLearning',
      desc: 'Onboarding last page button',
      args: [],
    );
  }

  /// `Skip`
  String get onboardingSkip {
    return Intl.message(
      'Skip',
      name: 'onboardingSkip',
      desc: 'Onboarding skip button',
      args: [],
    );
  }

  /// `No data`
  String get commonNoData {
    return Intl.message(
      'No data',
      name: 'commonNoData',
      desc: 'Default empty list title',
      args: [],
    );
  }

  /// `You`
  String get commonDefaultUserName {
    return Intl.message(
      'You',
      name: 'commonDefaultUserName',
      desc: 'Fallback display name when user has no name',
      args: [],
    );
  }

  /// `Today`
  String get teacherNavToday {
    return Intl.message(
      'Today',
      name: 'teacherNavToday',
      desc: 'Teacher UI: teacherNavToday',
      args: [],
    );
  }

  /// `Schedule`
  String get teacherNavSchedule {
    return Intl.message(
      'Schedule',
      name: 'teacherNavSchedule',
      desc: 'Teacher UI: teacherNavSchedule',
      args: [],
    );
  }

  /// `Classes`
  String get teacherNavClasses {
    return Intl.message(
      'Classes',
      name: 'teacherNavClasses',
      desc: 'Teacher UI: teacherNavClasses',
      args: [],
    );
  }

  /// `Courses`
  String get teacherNavCourses {
    return Intl.message(
      'Courses',
      name: 'teacherNavCourses',
      desc: 'Teacher UI: teacherNavCourses',
      args: [],
    );
  }

  /// `Account`
  String get teacherNavAccount {
    return Intl.message(
      'Account',
      name: 'teacherNavAccount',
      desc: 'Teacher UI: teacherNavAccount',
      args: [],
    );
  }

  /// `Workplace`
  String get teacherWorkplaceTitle {
    return Intl.message(
      'Workplace',
      name: 'teacherWorkplaceTitle',
      desc: 'Teacher UI: teacherWorkplaceTitle',
      args: [],
    );
  }

  /// `Classes and schedules follow your workplace. Courses and earnings always stay personal.`
  String get teacherWorkplaceScopeHint {
    return Intl.message(
      'Classes and schedules follow your workplace. Courses and earnings always stay personal.',
      name: 'teacherWorkplaceScopeHint',
      desc: 'Teacher UI: teacherWorkplaceScopeHint',
      args: [],
    );
  }

  /// `Search organizations`
  String get teacherWorkplaceSearchLabel {
    return Intl.message(
      'Search organizations',
      name: 'teacherWorkplaceSearchLabel',
      desc: 'Teacher UI: teacherWorkplaceSearchLabel',
      args: [],
    );
  }

  /// `Personal`
  String get teacherWorkplacePersonal {
    return Intl.message(
      'Personal',
      name: 'teacherWorkplacePersonal',
      desc: 'Teacher UI: teacherWorkplacePersonal',
      args: [],
    );
  }

  /// `Couldn't switch workplace. {error}`
  String teacherWorkplaceSwitchFailed(String error) {
    return Intl.message(
      'Couldn\'t switch workplace. $error',
      name: 'teacherWorkplaceSwitchFailed',
      desc: 'Teacher UI: teacherWorkplaceSwitchFailed',
      args: [error],
    );
  }

  /// `Couldn't load workplace.`
  String get teacherWorkplaceLoadFailed {
    return Intl.message(
      'Couldn\'t load workplace.',
      name: 'teacherWorkplaceLoadFailed',
      desc: 'Teacher UI: teacherWorkplaceLoadFailed',
      args: [],
    );
  }

  /// `Choose workplace again`
  String get teacherWorkplaceReselect {
    return Intl.message(
      'Choose workplace again',
      name: 'teacherWorkplaceReselect',
      desc: 'Teacher UI: teacherWorkplaceReselect',
      args: [],
    );
  }

  /// `You can still manage your personal info, switch roles or sign out in Account.`
  String get teacherWorkplaceErrorHint {
    return Intl.message(
      'You can still manage your personal info, switch roles or sign out in Account.',
      name: 'teacherWorkplaceErrorHint',
      desc: 'Teacher UI: teacherWorkplaceErrorHint',
      args: [],
    );
  }

  /// `Hi {name}`
  String teacherHomeGreetingName(String name) {
    return Intl.message(
      'Hi $name',
      name: 'teacherHomeGreetingName',
      desc: 'Teacher UI: teacherHomeGreetingName',
      args: [name],
    );
  }

  /// `Inbox`
  String get teacherHomeInbox {
    return Intl.message(
      'Inbox',
      name: 'teacherHomeInbox',
      desc: 'Teacher UI: teacherHomeInbox',
      args: [],
    );
  }

  /// `{count, plural, =1{1 session} other{{count} sessions}}`
  String teacherHomeSessionCount(int count) {
    return Intl.plural(
      count,
      one: '1 session',
      other: '$count sessions',
      name: 'teacherHomeSessionCount',
      desc: 'Teacher UI: teacherHomeSessionCount',
      args: [count],
    );
  }

  /// `{count} completed`
  String teacherHomeCompletedCount(int count) {
    return Intl.message(
      '$count completed',
      name: 'teacherHomeCompletedCount',
      desc: 'Teacher UI: teacherHomeCompletedCount',
      args: [count],
    );
  }

  /// `Next session`
  String get teacherHomeNextSession {
    return Intl.message(
      'Next session',
      name: 'teacherHomeNextSession',
      desc: 'Teacher UI: teacherHomeNextSession',
      args: [],
    );
  }

  /// `Some sessions overlap. Check your schedule before starting.`
  String get teacherHomeOverlapWarning {
    return Intl.message(
      'Some sessions overlap. Check your schedule before starting.',
      name: 'teacherHomeOverlapWarning',
      desc: 'Teacher UI: teacherHomeOverlapWarning',
      args: [],
    );
  }

  /// `Today's schedule`
  String get teacherHomeTodaySchedule {
    return Intl.message(
      'Today\'s schedule',
      name: 'teacherHomeTodaySchedule',
      desc: 'Teacher UI: teacherHomeTodaySchedule',
      args: [],
    );
  }

  /// `View schedule`
  String get teacherHomeViewSchedule {
    return Intl.message(
      'View schedule',
      name: 'teacherHomeViewSchedule',
      desc: 'Teacher UI: teacherHomeViewSchedule',
      args: [],
    );
  }

  /// `You have no sessions today.`
  String get teacherHomeEmptyTitle {
    return Intl.message(
      'You have no sessions today.',
      name: 'teacherHomeEmptyTitle',
      desc: 'Teacher UI: teacherHomeEmptyTitle',
      args: [],
    );
  }

  /// `You can check upcoming sessions or keep preparing materials.`
  String get teacherHomeEmptyMessage {
    return Intl.message(
      'You can check upcoming sessions or keep preparing materials.',
      name: 'teacherHomeEmptyMessage',
      desc: 'Teacher UI: teacherHomeEmptyMessage',
      args: [],
    );
  }

  /// `View teaching schedule`
  String get teacherHomeEmptyAction {
    return Intl.message(
      'View teaching schedule',
      name: 'teacherHomeEmptyAction',
      desc: 'Teacher UI: teacherHomeEmptyAction',
      args: [],
    );
  }

  /// `Teaching tasks`
  String get teacherHomeTeachingWork {
    return Intl.message(
      'Teaching tasks',
      name: 'teacherHomeTeachingWork',
      desc: 'Teacher UI: teacherHomeTeachingWork',
      args: [],
    );
  }

  /// `Teaching profile`
  String get teacherTeachingProfile {
    return Intl.message(
      'Teaching profile',
      name: 'teacherTeachingProfile',
      desc: 'Teacher UI: teacherTeachingProfile',
      args: [],
    );
  }

  /// `Expertise, experience and certificates`
  String get teacherHomeProfileSubtitle {
    return Intl.message(
      'Expertise, experience and certificates',
      name: 'teacherHomeProfileSubtitle',
      desc: 'Teacher UI: teacherHomeProfileSubtitle',
      args: [],
    );
  }

  /// `Teaching tools`
  String get teacherHomeToolsTitle {
    return Intl.message(
      'Teaching tools',
      name: 'teacherHomeToolsTitle',
      desc: 'Teacher UI: teacherHomeToolsTitle',
      args: [],
    );
  }

  /// `Classrooms, messaging and materials`
  String get teacherHomeToolsSubtitle {
    return Intl.message(
      'Classrooms, messaging and materials',
      name: 'teacherHomeToolsSubtitle',
      desc: 'Teacher UI: teacherHomeToolsSubtitle',
      args: [],
    );
  }

  /// `My classes`
  String get teacherHomeMyClasses {
    return Intl.message(
      'My classes',
      name: 'teacherHomeMyClasses',
      desc: 'Teacher UI: teacherHomeMyClasses',
      args: [],
    );
  }

  /// `Students & assignments`
  String get teacherHomeMyClassesSubtitle {
    return Intl.message(
      'Students & assignments',
      name: 'teacherHomeMyClassesSubtitle',
      desc: 'Teacher UI: teacherHomeMyClassesSubtitle',
      args: [],
    );
  }

  /// `Build courses`
  String get teacherHomeAuthorCourses {
    return Intl.message(
      'Build courses',
      name: 'teacherHomeAuthorCourses',
      desc: 'Teacher UI: teacherHomeAuthorCourses',
      args: [],
    );
  }

  /// `Your content`
  String get teacherHomeAuthorCoursesSubtitle {
    return Intl.message(
      'Your content',
      name: 'teacherHomeAuthorCoursesSubtitle',
      desc: 'Teacher UI: teacherHomeAuthorCoursesSubtitle',
      args: [],
    );
  }

  /// `Planned · session not created yet`
  String get teacherHomeProjectedSession {
    return Intl.message(
      'Planned · session not created yet',
      name: 'teacherHomeProjectedSession',
      desc: 'Teacher UI: teacherHomeProjectedSession',
      args: [],
    );
  }

  /// `View session`
  String get teacherHomeViewSession {
    return Intl.message(
      'View session',
      name: 'teacherHomeViewSession',
      desc: 'Teacher UI: teacherHomeViewSession',
      args: [],
    );
  }

  /// `Loading content`
  String get teacherLoadingContent {
    return Intl.message(
      'Loading content',
      name: 'teacherLoadingContent',
      desc: 'Teacher UI: teacherLoadingContent',
      args: [],
    );
  }

  /// `Personal courses`
  String get teacherCoursesTitle {
    return Intl.message(
      'Personal courses',
      name: 'teacherCoursesTitle',
      desc: 'Teacher UI: teacherCoursesTitle',
      args: [],
    );
  }

  /// `Teaching management`
  String get teacherCoursesManageMenu {
    return Intl.message(
      'Teaching management',
      name: 'teacherCoursesManageMenu',
      desc: 'Teacher UI: teacherCoursesManageMenu',
      args: [],
    );
  }

  /// `Video uploads`
  String get teacherCoursesVideoUploads {
    return Intl.message(
      'Video uploads',
      name: 'teacherCoursesVideoUploads',
      desc: 'Teacher UI: teacherCoursesVideoUploads',
      args: [],
    );
  }

  /// `My contests`
  String get teacherCoursesMyContests {
    return Intl.message(
      'My contests',
      name: 'teacherCoursesMyContests',
      desc: 'Teacher UI: teacherCoursesMyContests',
      args: [],
    );
  }

  /// `Create course`
  String get teacherCoursesCreate {
    return Intl.message(
      'Create course',
      name: 'teacherCoursesCreate',
      desc: 'Teacher UI: teacherCoursesCreate',
      args: [],
    );
  }

  /// `Share your knowledge, your way.`
  String get teacherCoursesTagline {
    return Intl.message(
      'Share your knowledge, your way.',
      name: 'teacherCoursesTagline',
      desc: 'Teacher UI: teacherCoursesTagline',
      args: [],
    );
  }

  /// `Personal earnings`
  String get teacherCoursesEarningsTitle {
    return Intl.message(
      'Personal earnings',
      name: 'teacherCoursesEarningsTitle',
      desc: 'Teacher UI: teacherCoursesEarningsTitle',
      args: [],
    );
  }

  /// `Course revenue and payout account`
  String get teacherCoursesEarningsSubtitle {
    return Intl.message(
      'Course revenue and payout account',
      name: 'teacherCoursesEarningsSubtitle',
      desc: 'Teacher UI: teacherCoursesEarningsSubtitle',
      args: [],
    );
  }

  /// `Search my courses`
  String get teacherCoursesSearchLabel {
    return Intl.message(
      'Search my courses',
      name: 'teacherCoursesSearchLabel',
      desc: 'Teacher UI: teacherCoursesSearchLabel',
      args: [],
    );
  }

  /// `No courses match the filters`
  String get teacherCoursesEmptyFilteredTitle {
    return Intl.message(
      'No courses match the filters',
      name: 'teacherCoursesEmptyFilteredTitle',
      desc: 'Teacher UI: teacherCoursesEmptyFilteredTitle',
      args: [],
    );
  }

  /// `Your first course`
  String get teacherCoursesEmptyTitle {
    return Intl.message(
      'Your first course',
      name: 'teacherCoursesEmptyTitle',
      desc: 'Teacher UI: teacherCoursesEmptyTitle',
      args: [],
    );
  }

  /// `Try another keyword or clear the filters to see other courses.`
  String get teacherCoursesEmptyFilteredMessage {
    return Intl.message(
      'Try another keyword or clear the filters to see other courses.',
      name: 'teacherCoursesEmptyFilteredMessage',
      desc: 'Teacher UI: teacherCoursesEmptyFilteredMessage',
      args: [],
    );
  }

  /// `Start with a topic you want to share. Courses always belong to your personal account, even when you work for an organization.`
  String get teacherCoursesEmptyMessage {
    return Intl.message(
      'Start with a topic you want to share. Courses always belong to your personal account, even when you work for an organization.',
      name: 'teacherCoursesEmptyMessage',
      desc: 'Teacher UI: teacherCoursesEmptyMessage',
      args: [],
    );
  }

  /// `Clear filters`
  String get teacherCoursesClearFilters {
    return Intl.message(
      'Clear filters',
      name: 'teacherCoursesClearFilters',
      desc: 'Teacher UI: teacherCoursesClearFilters',
      args: [],
    );
  }

  /// `Create your first course`
  String get teacherCoursesCreateFirst {
    return Intl.message(
      'Create your first course',
      name: 'teacherCoursesCreateFirst',
      desc: 'Teacher UI: teacherCoursesCreateFirst',
      args: [],
    );
  }

  /// `{count, plural, =1{1 course} other{{count} courses}} · Personal`
  String teacherCoursesTotalPersonal(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 course', other: '$count courses')} · Personal',
      name: 'teacherCoursesTotalPersonal',
      desc: 'Teacher UI: teacherCoursesTotalPersonal',
      args: [count],
    );
  }

  /// `Page {page} · {total} courses`
  String teacherCoursesPageSummary(int page, int total) {
    return Intl.message(
      'Page $page · $total courses',
      name: 'teacherCoursesPageSummary',
      desc: 'Teacher UI: teacherCoursesPageSummary',
      args: [page, total],
    );
  }

  /// `Page {page}`
  String teacherPageNumber(int page) {
    return Intl.message(
      'Page $page',
      name: 'teacherPageNumber',
      desc: 'Teacher UI: teacherPageNumber',
      args: [page],
    );
  }

  /// `Curriculum not ready`
  String get teacherCourseOutlineNotReady {
    return Intl.message(
      'Curriculum not ready',
      name: 'teacherCourseOutlineNotReady',
      desc: 'Teacher UI: teacherCourseOutlineNotReady',
      args: [],
    );
  }

  /// `Add at least one lesson before submitting for review.`
  String get teacherCourseNeedLesson {
    return Intl.message(
      'Add at least one lesson before submitting for review.',
      name: 'teacherCourseNeedLesson',
      desc: 'Teacher UI: teacherCourseNeedLesson',
      args: [],
    );
  }

  /// `Lessons without content:\n{lessons}`
  String teacherCourseEmptyLessons(String lessons) {
    return Intl.message(
      'Lessons without content:\n$lessons',
      name: 'teacherCourseEmptyLessons',
      desc: 'Teacher UI: teacherCourseEmptyLessons',
      args: [lessons],
    );
  }

  /// `Open curriculum`
  String get teacherCourseOpenOutline {
    return Intl.message(
      'Open curriculum',
      name: 'teacherCourseOpenOutline',
      desc: 'Teacher UI: teacherCourseOpenOutline',
      args: [],
    );
  }

  /// `Withdraw review request?`
  String get teacherCourseWithdrawTitle {
    return Intl.message(
      'Withdraw review request?',
      name: 'teacherCourseWithdrawTitle',
      desc: 'Teacher UI: teacherCourseWithdrawTitle',
      args: [],
    );
  }

  /// `Submit course for review?`
  String get teacherCourseSubmitTitle {
    return Intl.message(
      'Submit course for review?',
      name: 'teacherCourseSubmitTitle',
      desc: 'Teacher UI: teacherCourseSubmitTitle',
      args: [],
    );
  }

  /// `The course returns to draft so you can keep editing.`
  String get teacherCourseWithdrawBody {
    return Intl.message(
      'The course returns to draft so you can keep editing.',
      name: 'teacherCourseWithdrawBody',
      desc: 'Teacher UI: teacherCourseWithdrawBody',
      args: [],
    );
  }

  /// `The curriculum has content. It will be checked again before acceptance. You can't edit while it's pending review.`
  String get teacherCourseSubmitBody {
    return Intl.message(
      'The curriculum has content. It will be checked again before acceptance. You can\'t edit while it\'s pending review.',
      name: 'teacherCourseSubmitBody',
      desc: 'Teacher UI: teacherCourseSubmitBody',
      args: [],
    );
  }

  /// `Manage personal course`
  String get teacherCourseDetailTitle {
    return Intl.message(
      'Manage personal course',
      name: 'teacherCourseDetailTitle',
      desc: 'Teacher UI: teacherCourseDetailTitle',
      args: [],
    );
  }

  /// `Discard changes?`
  String get teacherFormDiscardTitle {
    return Intl.message(
      'Discard changes?',
      name: 'teacherFormDiscardTitle',
      desc: 'Teacher UI: teacherFormDiscardTitle',
      args: [],
    );
  }

  /// `Unsaved content will be lost.`
  String get teacherFormDiscardBody {
    return Intl.message(
      'Unsaved content will be lost.',
      name: 'teacherFormDiscardBody',
      desc: 'Teacher UI: teacherFormDiscardBody',
      args: [],
    );
  }

  /// `Discard changes`
  String get teacherFormDiscardConfirm {
    return Intl.message(
      'Discard changes',
      name: 'teacherFormDiscardConfirm',
      desc: 'Teacher UI: teacherFormDiscardConfirm',
      args: [],
    );
  }

  /// `You have unsaved changes`
  String get teacherFormUnsaved {
    return Intl.message(
      'You have unsaved changes',
      name: 'teacherFormUnsaved',
      desc: 'Teacher UI: teacherFormUnsaved',
      args: [],
    );
  }

  /// `Saving…`
  String get teacherFormSaving {
    return Intl.message(
      'Saving…',
      name: 'teacherFormSaving',
      desc: 'Teacher UI: teacherFormSaving',
      args: [],
    );
  }

  /// `Please enter {field}`
  String teacherFormFieldRequired(String field) {
    return Intl.message(
      'Please enter $field',
      name: 'teacherFormFieldRequired',
      desc: 'Teacher UI: teacherFormFieldRequired',
      args: [field],
    );
  }

  /// `Delete chapter?`
  String get teacherOutlineDeleteSectionTitle {
    return Intl.message(
      'Delete chapter?',
      name: 'teacherOutlineDeleteSectionTitle',
      desc: 'Teacher UI: teacherOutlineDeleteSectionTitle',
      args: [],
    );
  }

  /// `Delete lesson?`
  String get teacherOutlineDeleteLessonTitle {
    return Intl.message(
      'Delete lesson?',
      name: 'teacherOutlineDeleteLessonTitle',
      desc: 'Teacher UI: teacherOutlineDeleteLessonTitle',
      args: [],
    );
  }

  /// `Delete “{name}” along with all its lessons and content. This can't be undone.`
  String teacherOutlineDeleteSectionBody(String name) {
    return Intl.message(
      'Delete “$name” along with all its lessons and content. This can\'t be undone.',
      name: 'teacherOutlineDeleteSectionBody',
      desc: 'Teacher UI: teacherOutlineDeleteSectionBody',
      args: [name],
    );
  }

  /// `Delete “{name}” along with all its content. This can't be undone.`
  String teacherOutlineDeleteLessonBody(String name) {
    return Intl.message(
      'Delete “$name” along with all its content. This can\'t be undone.',
      name: 'teacherOutlineDeleteLessonBody',
      desc: 'Teacher UI: teacherOutlineDeleteLessonBody',
      args: [name],
    );
  }

  /// `Delete`
  String get teacherDelete {
    return Intl.message(
      'Delete',
      name: 'teacherDelete',
      desc: 'Teacher UI: teacherDelete',
      args: [],
    );
  }

  /// `Actions`
  String get teacherOutlineActions {
    return Intl.message(
      'Actions',
      name: 'teacherOutlineActions',
      desc: 'Teacher UI: teacherOutlineActions',
      args: [],
    );
  }

  /// `Edit details`
  String get teacherOutlineEditInfo {
    return Intl.message(
      'Edit details',
      name: 'teacherOutlineEditInfo',
      desc: 'Teacher UI: teacherOutlineEditInfo',
      args: [],
    );
  }

  /// `Move up`
  String get teacherMoveUp {
    return Intl.message(
      'Move up',
      name: 'teacherMoveUp',
      desc: 'Teacher UI: teacherMoveUp',
      args: [],
    );
  }

  /// `Move down`
  String get teacherMoveDown {
    return Intl.message(
      'Move down',
      name: 'teacherMoveDown',
      desc: 'Teacher UI: teacherMoveDown',
      args: [],
    );
  }

  /// `Curriculum`
  String get teacherCourseOutline {
    return Intl.message(
      'Curriculum',
      name: 'teacherCourseOutline',
      desc: 'Teacher UI: teacherCourseOutline',
      args: [],
    );
  }

  /// `View-only curriculum`
  String get teacherOutlineReadOnlyTitle {
    return Intl.message(
      'View-only curriculum',
      name: 'teacherOutlineReadOnlyTitle',
      desc: 'Teacher UI: teacherOutlineReadOnlyTitle',
      args: [],
    );
  }

  /// `The curriculum is read-only due to the course's current status.`
  String get teacherOutlineReadOnlyBody {
    return Intl.message(
      'The curriculum is read-only due to the course\'s current status.',
      name: 'teacherOutlineReadOnlyBody',
      desc: 'Teacher UI: teacherOutlineReadOnlyBody',
      args: [],
    );
  }

  /// `{sections, plural, =1{1 chapter} other{{sections} chapters}} · {lessons, plural, =1{1 lesson} other{{lessons} lessons}}`
  String teacherOutlineSummary(int sections, int lessons) {
    return Intl.message(
      '${Intl.plural(sections, one: '1 chapter', other: '$sections chapters')} · ${Intl.plural(lessons, one: '1 lesson', other: '$lessons lessons')}',
      name: 'teacherOutlineSummary',
      desc: 'Teacher UI: teacherOutlineSummary',
      args: [sections, lessons],
    );
  }

  /// `Organize knowledge by chapter. Open a lesson to write its content.`
  String get teacherOutlineHintWritable {
    return Intl.message(
      'Organize knowledge by chapter. Open a lesson to write its content.',
      name: 'teacherOutlineHintWritable',
      desc: 'Teacher UI: teacherOutlineHintWritable',
      args: [],
    );
  }

  /// `Open each chapter to see its lessons and materials.`
  String get teacherOutlineHintReadOnly {
    return Intl.message(
      'Open each chapter to see its lessons and materials.',
      name: 'teacherOutlineHintReadOnly',
      desc: 'Teacher UI: teacherOutlineHintReadOnly',
      args: [],
    );
  }

  /// `No chapters yet. Add the first chapter to start building the curriculum.`
  String get teacherOutlineEmpty {
    return Intl.message(
      'No chapters yet. Add the first chapter to start building the curriculum.',
      name: 'teacherOutlineEmpty',
      desc: 'Teacher UI: teacherOutlineEmpty',
      args: [],
    );
  }

  /// `Add chapter`
  String get teacherOutlineAddSection {
    return Intl.message(
      'Add chapter',
      name: 'teacherOutlineAddSection',
      desc: 'Teacher UI: teacherOutlineAddSection',
      args: [],
    );
  }

  /// `Edit chapter`
  String get teacherOutlineEditSection {
    return Intl.message(
      'Edit chapter',
      name: 'teacherOutlineEditSection',
      desc: 'Teacher UI: teacherOutlineEditSection',
      args: [],
    );
  }

  /// `Add lesson`
  String get teacherOutlineAddLesson {
    return Intl.message(
      'Add lesson',
      name: 'teacherOutlineAddLesson',
      desc: 'Teacher UI: teacherOutlineAddLesson',
      args: [],
    );
  }

  /// `Edit lesson`
  String get teacherOutlineEditLesson {
    return Intl.message(
      'Edit lesson',
      name: 'teacherOutlineEditLesson',
      desc: 'Teacher UI: teacherOutlineEditLesson',
      args: [],
    );
  }

  /// `Add lesson to chapter`
  String get teacherOutlineAddLessonToSection {
    return Intl.message(
      'Add lesson to chapter',
      name: 'teacherOutlineAddLessonToSection',
      desc: 'Teacher UI: teacherOutlineAddLessonToSection',
      args: [],
    );
  }

  /// `Read-only: the course status doesn't allow editing.`
  String get teacherLessonContentsReadOnly {
    return Intl.message(
      'Read-only: the course status doesn\'t allow editing.',
      name: 'teacherLessonContentsReadOnly',
      desc: 'Teacher UI: teacherLessonContentsReadOnly',
      args: [],
    );
  }

  /// `No content yet. Add an article, video, quiz or coding exercise.`
  String get teacherLessonContentsEmpty {
    return Intl.message(
      'No content yet. Add an article, video, quiz or coding exercise.',
      name: 'teacherLessonContentsEmpty',
      desc: 'Teacher UI: teacherLessonContentsEmpty',
      args: [],
    );
  }

  /// `Article`
  String get teacherContentArticle {
    return Intl.message(
      'Article',
      name: 'teacherContentArticle',
      desc: 'Teacher UI: teacherContentArticle',
      args: [],
    );
  }

  /// `Video`
  String get teacherContentVideo {
    return Intl.message(
      'Video',
      name: 'teacherContentVideo',
      desc: 'Teacher UI: teacherContentVideo',
      args: [],
    );
  }

  /// `Quiz`
  String get teacherContentQuiz {
    return Intl.message(
      'Quiz',
      name: 'teacherContentQuiz',
      desc: 'Teacher UI: teacherContentQuiz',
      args: [],
    );
  }

  /// `Coding exercise`
  String get teacherContentExercise {
    return Intl.message(
      'Coding exercise',
      name: 'teacherContentExercise',
      desc: 'Teacher UI: teacherContentExercise',
      args: [],
    );
  }

  /// `Livestream`
  String get teacherContentLivestream {
    return Intl.message(
      'Livestream',
      name: 'teacherContentLivestream',
      desc: 'Teacher UI: teacherContentLivestream',
      args: [],
    );
  }

  /// `Content actions`
  String get teacherLessonContentsActions {
    return Intl.message(
      'Content actions',
      name: 'teacherLessonContentsActions',
      desc: 'Teacher UI: teacherLessonContentsActions',
      args: [],
    );
  }

  /// `Delete content`
  String get teacherLessonContentsDelete {
    return Intl.message(
      'Delete content',
      name: 'teacherLessonContentsDelete',
      desc: 'Teacher UI: teacherLessonContentsDelete',
      args: [],
    );
  }

  /// `Delete content?`
  String get teacherLessonContentsDeleteTitle {
    return Intl.message(
      'Delete content?',
      name: 'teacherLessonContentsDeleteTitle',
      desc: 'Teacher UI: teacherLessonContentsDeleteTitle',
      args: [],
    );
  }

  /// `Remove the content from the lesson. Linked quizzes/coding exercises are kept.`
  String get teacherLessonContentsDeleteBody {
    return Intl.message(
      'Remove the content from the lesson. Linked quizzes/coding exercises are kept.',
      name: 'teacherLessonContentsDeleteBody',
      desc: 'Teacher UI: teacherLessonContentsDeleteBody',
      args: [],
    );
  }

  /// `Choose course tags`
  String get teacherCourseTagPick {
    return Intl.message(
      'Choose course tags',
      name: 'teacherCourseTagPick',
      desc: 'Teacher UI: teacherCourseTagPick',
      args: [],
    );
  }

  /// `Search tags`
  String get teacherTagSearch {
    return Intl.message(
      'Search tags',
      name: 'teacherTagSearch',
      desc: 'Teacher UI: teacherTagSearch',
      args: [],
    );
  }

  /// `{count, plural, =1{1 tag} other{{count} tags}} selected`
  String teacherTagSelectedCount(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 tag', other: '$count tags')} selected',
      name: 'teacherTagSelectedCount',
      desc: 'Teacher UI: teacherTagSelectedCount',
      args: [count],
    );
  }

  /// `No matching tags found.`
  String get teacherTagEmpty {
    return Intl.message(
      'No matching tags found.',
      name: 'teacherTagEmpty',
      desc: 'Teacher UI: teacherTagEmpty',
      args: [],
    );
  }

  /// `Delete test case?`
  String get teacherExerciseDeleteTestcaseTitle {
    return Intl.message(
      'Delete test case?',
      name: 'teacherExerciseDeleteTestcaseTitle',
      desc: 'Teacher UI: teacherExerciseDeleteTestcaseTitle',
      args: [],
    );
  }

  /// `The test case will be permanently deleted.`
  String get teacherExerciseDeleteTestcaseBody {
    return Intl.message(
      'The test case will be permanently deleted.',
      name: 'teacherExerciseDeleteTestcaseBody',
      desc: 'Teacher UI: teacherExerciseDeleteTestcaseBody',
      args: [],
    );
  }

  /// `Choose this exercise`
  String get teacherExercisePick {
    return Intl.message(
      'Choose this exercise',
      name: 'teacherExercisePick',
      desc: 'Teacher UI: teacherExercisePick',
      args: [],
    );
  }

  /// `Write the problem, then add sample and hidden test cases. The exercise is only attached to the lesson after you save the content on the previous screen.`
  String get teacherExerciseIntro {
    return Intl.message(
      'Write the problem, then add sample and hidden test cases. The exercise is only attached to the lesson after you save the content on the previous screen.',
      name: 'teacherExerciseIntro',
      desc: 'Teacher UI: teacherExerciseIntro',
      args: [],
    );
  }

  /// `Create coding exercise`
  String get teacherExerciseCreate {
    return Intl.message(
      'Create coding exercise',
      name: 'teacherExerciseCreate',
      desc: 'Teacher UI: teacherExerciseCreate',
      args: [],
    );
  }

  /// `{languages} · {seconds} s/test case · {memory} MB`
  String teacherExerciseLimits(
    String languages,
    String seconds,
    String memory,
  ) {
    return Intl.message(
      '$languages · $seconds s/test case · $memory MB',
      name: 'teacherExerciseLimits',
      desc: 'Teacher UI: teacherExerciseLimits',
      args: [languages, seconds, memory],
    );
  }

  /// `Edit problem and settings`
  String get teacherExerciseEditSettings {
    return Intl.message(
      'Edit problem and settings',
      name: 'teacherExerciseEditSettings',
      desc: 'Teacher UI: teacherExerciseEditSettings',
      args: [],
    );
  }

  /// `Test cases`
  String get teacherTestcase {
    return Intl.message(
      'Test cases',
      name: 'teacherTestcase',
      desc: 'Teacher UI: teacherTestcase',
      args: [],
    );
  }

  /// `No test cases yet; the exercise can't be auto-graded.`
  String get teacherExerciseNoTestcases {
    return Intl.message(
      'No test cases yet; the exercise can\'t be auto-graded.',
      name: 'teacherExerciseNoTestcases',
      desc: 'Teacher UI: teacherExerciseNoTestcases',
      args: [],
    );
  }

  /// `Test case {index} · {visibility}`
  String teacherExerciseTestcaseTitle(int index, String visibility) {
    return Intl.message(
      'Test case $index · $visibility',
      name: 'teacherExerciseTestcaseTitle',
      desc: 'Teacher UI: teacherExerciseTestcaseTitle',
      args: [index, visibility],
    );
  }

  /// `Hidden from students`
  String get teacherTestcaseHiddenFromStudents {
    return Intl.message(
      'Hidden from students',
      name: 'teacherTestcaseHiddenFromStudents',
      desc: 'Teacher UI: teacherTestcaseHiddenFromStudents',
      args: [],
    );
  }

  /// `Public sample`
  String get teacherTestcasePublicSample {
    return Intl.message(
      'Public sample',
      name: 'teacherTestcasePublicSample',
      desc: 'Teacher UI: teacherTestcasePublicSample',
      args: [],
    );
  }

  /// `Delete test case {index}`
  String teacherExerciseDeleteTestcaseTooltip(int index) {
    return Intl.message(
      'Delete test case $index',
      name: 'teacherExerciseDeleteTestcaseTooltip',
      desc: 'Teacher UI: teacherExerciseDeleteTestcaseTooltip',
      args: [index],
    );
  }

  /// `Input`
  String get teacherTestcaseInput {
    return Intl.message(
      'Input',
      name: 'teacherTestcaseInput',
      desc: 'Teacher UI: teacherTestcaseInput',
      args: [],
    );
  }

  /// `Expected output`
  String get teacherTestcaseExpected {
    return Intl.message(
      'Expected output',
      name: 'teacherTestcaseExpected',
      desc: 'Teacher UI: teacherTestcaseExpected',
      args: [],
    );
  }

  /// `Import test cases`
  String get teacherTestcaseImportMany {
    return Intl.message(
      'Import test cases',
      name: 'teacherTestcaseImportMany',
      desc: 'Teacher UI: teacherTestcaseImportMany',
      args: [],
    );
  }

  /// `Enter a valid http/https URL`
  String get teacherCourseUrlInvalid {
    return Intl.message(
      'Enter a valid http/https URL',
      name: 'teacherCourseUrlInvalid',
      desc: 'Teacher UI: teacherCourseUrlInvalid',
      args: [],
    );
  }

  /// `Create personal course`
  String get teacherCourseCreateTitle {
    return Intl.message(
      'Create personal course',
      name: 'teacherCourseCreateTitle',
      desc: 'Teacher UI: teacherCourseCreateTitle',
      args: [],
    );
  }

  /// `Edit course details`
  String get teacherCourseEditTitle {
    return Intl.message(
      'Edit course details',
      name: 'teacherCourseEditTitle',
      desc: 'Teacher UI: teacherCourseEditTitle',
      args: [],
    );
  }

  /// `Content`
  String get teacherCourseSectionContent {
    return Intl.message(
      'Content',
      name: 'teacherCourseSectionContent',
      desc: 'Teacher UI: teacherCourseSectionContent',
      args: [],
    );
  }

  /// `Course name`
  String get teacherCourseFieldTitle {
    return Intl.message(
      'Course name',
      name: 'teacherCourseFieldTitle',
      desc: 'Teacher UI: teacherCourseFieldTitle',
      args: [],
    );
  }

  /// `Name must be 2 to 255 characters`
  String get teacherCourseTitleLength {
    return Intl.message(
      'Name must be 2 to 255 characters',
      name: 'teacherCourseTitleLength',
      desc: 'Teacher UI: teacherCourseTitleLength',
      args: [],
    );
  }

  /// `Short description`
  String get teacherCourseFieldShortDescription {
    return Intl.message(
      'Short description',
      name: 'teacherCourseFieldShortDescription',
      desc: 'Teacher UI: teacherCourseFieldShortDescription',
      args: [],
    );
  }

  /// `Full description`
  String get teacherCourseFieldDescription {
    return Intl.message(
      'Full description',
      name: 'teacherCourseFieldDescription',
      desc: 'Teacher UI: teacherCourseFieldDescription',
      args: [],
    );
  }

  /// `Objectives`
  String get teacherCourseFieldObjectives {
    return Intl.message(
      'Objectives',
      name: 'teacherCourseFieldObjectives',
      desc: 'Teacher UI: teacherCourseFieldObjectives',
      args: [],
    );
  }

  /// `Requirements`
  String get teacherCourseFieldRequirements {
    return Intl.message(
      'Requirements',
      name: 'teacherCourseFieldRequirements',
      desc: 'Teacher UI: teacherCourseFieldRequirements',
      args: [],
    );
  }

  /// `Target audience`
  String get teacherCourseFieldAudience {
    return Intl.message(
      'Target audience',
      name: 'teacherCourseFieldAudience',
      desc: 'Teacher UI: teacherCourseFieldAudience',
      args: [],
    );
  }

  /// `One item per line`
  String get teacherCourseOnePerLine {
    return Intl.message(
      'One item per line',
      name: 'teacherCourseOnePerLine',
      desc: 'Teacher UI: teacherCourseOnePerLine',
      args: [],
    );
  }

  /// `Level`
  String get teacherCourseFieldLevel {
    return Intl.message(
      'Level',
      name: 'teacherCourseFieldLevel',
      desc: 'Teacher UI: teacherCourseFieldLevel',
      args: [],
    );
  }

  /// `Beginner`
  String get teacherCourseLevelBeginner {
    return Intl.message(
      'Beginner',
      name: 'teacherCourseLevelBeginner',
      desc: 'Teacher UI: teacherCourseLevelBeginner',
      args: [],
    );
  }

  /// `Intermediate`
  String get teacherCourseLevelIntermediate {
    return Intl.message(
      'Intermediate',
      name: 'teacherCourseLevelIntermediate',
      desc: 'Teacher UI: teacherCourseLevelIntermediate',
      args: [],
    );
  }

  /// `Advanced`
  String get teacherCourseLevelAdvanced {
    return Intl.message(
      'Advanced',
      name: 'teacherCourseLevelAdvanced',
      desc: 'Teacher UI: teacherCourseLevelAdvanced',
      args: [],
    );
  }

  /// `All levels`
  String get teacherCourseLevelAll {
    return Intl.message(
      'All levels',
      name: 'teacherCourseLevelAll',
      desc: 'Teacher UI: teacherCourseLevelAll',
      args: [],
    );
  }

  /// `Language`
  String get teacherCourseFieldLanguage {
    return Intl.message(
      'Language',
      name: 'teacherCourseFieldLanguage',
      desc: 'Teacher UI: teacherCourseFieldLanguage',
      args: [],
    );
  }

  /// `Language code must be 1 to 10 characters`
  String get teacherCourseLanguageLength {
    return Intl.message(
      'Language code must be 1 to 10 characters',
      name: 'teacherCourseLanguageLength',
      desc: 'Teacher UI: teacherCourseLanguageLength',
      args: [],
    );
  }

  /// `Category (optional)`
  String get teacherCourseFieldCategory {
    return Intl.message(
      'Category (optional)',
      name: 'teacherCourseFieldCategory',
      desc: 'Teacher UI: teacherCourseFieldCategory',
      args: [],
    );
  }

  /// `Images and introduction`
  String get teacherCourseSectionMedia {
    return Intl.message(
      'Images and introduction',
      name: 'teacherCourseSectionMedia',
      desc: 'Teacher UI: teacherCourseSectionMedia',
      args: [],
    );
  }

  /// `Cover image URL`
  String get teacherCourseFieldThumbnail {
    return Intl.message(
      'Cover image URL',
      name: 'teacherCourseFieldThumbnail',
      desc: 'Teacher UI: teacherCourseFieldThumbnail',
      args: [],
    );
  }

  /// `Intro video URL`
  String get teacherCourseFieldPreviewVideo {
    return Intl.message(
      'Intro video URL',
      name: 'teacherCourseFieldPreviewVideo',
      desc: 'Teacher UI: teacherCourseFieldPreviewVideo',
      args: [],
    );
  }

  /// `Price`
  String get teacherCourseSectionPrice {
    return Intl.message(
      'Price',
      name: 'teacherCourseSectionPrice',
      desc: 'Teacher UI: teacherCourseSectionPrice',
      args: [],
    );
  }

  /// `Free course`
  String get teacherCourseFieldFree {
    return Intl.message(
      'Free course',
      name: 'teacherCourseFieldFree',
      desc: 'Teacher UI: teacherCourseFieldFree',
      args: [],
    );
  }

  /// `Original price (VND)`
  String get teacherCourseFieldPrice {
    return Intl.message(
      'Original price (VND)',
      name: 'teacherCourseFieldPrice',
      desc: 'Teacher UI: teacherCourseFieldPrice',
      args: [],
    );
  }

  /// `Discount price (optional)`
  String get teacherCourseFieldDiscountPrice {
    return Intl.message(
      'Discount price (optional)',
      name: 'teacherCourseFieldDiscountPrice',
      desc: 'Teacher UI: teacherCourseFieldDiscountPrice',
      args: [],
    );
  }

  /// `Leave empty to remove the current discount`
  String get teacherCourseDiscountPriceHelper {
    return Intl.message(
      'Leave empty to remove the current discount',
      name: 'teacherCourseDiscountPriceHelper',
      desc: 'Teacher UI: teacherCourseDiscountPriceHelper',
      args: [],
    );
  }

  /// `Discount ends (optional)`
  String get teacherCourseFieldDiscountEnd {
    return Intl.message(
      'Discount ends (optional)',
      name: 'teacherCourseFieldDiscountEnd',
      desc: 'Teacher UI: teacherCourseFieldDiscountEnd',
      args: [],
    );
  }

  /// `Uses device time. The end date is removed when the discount is removed.`
  String get teacherCourseDiscountEndHelper {
    return Intl.message(
      'Uses device time. The end date is removed when the discount is removed.',
      name: 'teacherCourseDiscountEndHelper',
      desc: 'Teacher UI: teacherCourseDiscountEndHelper',
      args: [],
    );
  }

  /// `Choose date and time`
  String get teacherCoursePickDateTime {
    return Intl.message(
      'Choose date and time',
      name: 'teacherCoursePickDateTime',
      desc: 'Teacher UI: teacherCoursePickDateTime',
      args: [],
    );
  }

  /// `Learning mode`
  String get teacherCourseSectionLearning {
    return Intl.message(
      'Learning mode',
      name: 'teacherCourseSectionLearning',
      desc: 'Teacher UI: teacherCourseSectionLearning',
      args: [],
    );
  }

  /// `Learn in order`
  String get teacherCourseFieldSequential {
    return Intl.message(
      'Learn in order',
      name: 'teacherCourseFieldSequential',
      desc: 'Teacher UI: teacherCourseFieldSequential',
      args: [],
    );
  }

  /// `Students finish a lesson before the next one unlocks.`
  String get teacherCourseSequentialHint {
    return Intl.message(
      'Students finish a lesson before the next one unlocks.',
      name: 'teacherCourseSequentialHint',
      desc: 'Teacher UI: teacherCourseSequentialHint',
      args: [],
    );
  }

  /// `Minimum video watch rate (%)`
  String get teacherCourseFieldMinVideo {
    return Intl.message(
      'Minimum video watch rate (%)',
      name: 'teacherCourseFieldMinVideo',
      desc: 'Teacher UI: teacherCourseFieldMinVideo',
      args: [],
    );
  }

  /// `Enter a number from 1 to 100`
  String get teacherCourseMinVideoRange {
    return Intl.message(
      'Enter a number from 1 to 100',
      name: 'teacherCourseMinVideoRange',
      desc: 'Teacher UI: teacherCourseMinVideoRange',
      args: [],
    );
  }

  /// `Saving details doesn't submit for review. You can build the curriculum, then submit from the course management page.`
  String get teacherCourseSaveNote {
    return Intl.message(
      'Saving details doesn\'t submit for review. You can build the curriculum, then submit from the course management page.',
      name: 'teacherCourseSaveNote',
      desc: 'Teacher UI: teacherCourseSaveNote',
      args: [],
    );
  }

  /// `Build quiz`
  String get teacherQuizEditorTitle {
    return Intl.message(
      'Build quiz',
      name: 'teacherQuizEditorTitle',
      desc: 'Teacher UI: teacherQuizEditorTitle',
      args: [],
    );
  }

  /// `Choose this quiz`
  String get teacherQuizPick {
    return Intl.message(
      'Choose this quiz',
      name: 'teacherQuizPick',
      desc: 'Teacher UI: teacherQuizPick',
      args: [],
    );
  }

  /// `Create the settings first, then add questions. The quiz is only attached to the lesson content after you save on the previous screen.`
  String get teacherQuizIntro {
    return Intl.message(
      'Create the settings first, then add questions. The quiz is only attached to the lesson content after you save on the previous screen.',
      name: 'teacherQuizIntro',
      desc: 'Teacher UI: teacherQuizIntro',
      args: [],
    );
  }

  /// `Create quiz`
  String get teacherQuizCreate {
    return Intl.message(
      'Create quiz',
      name: 'teacherQuizCreate',
      desc: 'Teacher UI: teacherQuizCreate',
      args: [],
    );
  }

  /// `Pass: {pass}% · Up to {attempts} attempts`
  String teacherQuizSummary(String pass, String attempts) {
    return Intl.message(
      'Pass: $pass% · Up to $attempts attempts',
      name: 'teacherQuizSummary',
      desc: 'Teacher UI: teacherQuizSummary',
      args: [pass, attempts],
    );
  }

  /// `unlimited`
  String get teacherQuizUnlimited {
    return Intl.message(
      'unlimited',
      name: 'teacherQuizUnlimited',
      desc: 'Teacher UI: teacherQuizUnlimited',
      args: [],
    );
  }

  /// `Edit quiz settings`
  String get teacherQuizEditSettings {
    return Intl.message(
      'Edit quiz settings',
      name: 'teacherQuizEditSettings',
      desc: 'Teacher UI: teacherQuizEditSettings',
      args: [],
    );
  }

  /// `No questions yet. Students can't take this quiz.`
  String get teacherQuizNoQuestions {
    return Intl.message(
      'No questions yet. Students can\'t take this quiz.',
      name: 'teacherQuizNoQuestions',
      desc: 'Teacher UI: teacherQuizNoQuestions',
      args: [],
    );
  }

  /// `{points} points · {type}`
  String teacherQuizQuestionMeta(String points, String type) {
    return Intl.message(
      '$points points · $type',
      name: 'teacherQuizQuestionMeta',
      desc: 'Teacher UI: teacherQuizQuestionMeta',
      args: [points, type],
    );
  }

  /// `Question actions`
  String get teacherQuizQuestionActions {
    return Intl.message(
      'Question actions',
      name: 'teacherQuizQuestionActions',
      desc: 'Teacher UI: teacherQuizQuestionActions',
      args: [],
    );
  }

  /// `Edit question`
  String get teacherQuizEditQuestion {
    return Intl.message(
      'Edit question',
      name: 'teacherQuizEditQuestion',
      desc: 'Teacher UI: teacherQuizEditQuestion',
      args: [],
    );
  }

  /// `Delete question`
  String get teacherQuizDeleteQuestion {
    return Intl.message(
      'Delete question',
      name: 'teacherQuizDeleteQuestion',
      desc: 'Teacher UI: teacherQuizDeleteQuestion',
      args: [],
    );
  }

  /// `Delete question?`
  String get teacherQuizDeleteQuestionTitle {
    return Intl.message(
      'Delete question?',
      name: 'teacherQuizDeleteQuestionTitle',
      desc: 'Teacher UI: teacherQuizDeleteQuestionTitle',
      args: [],
    );
  }

  /// `The question and its answers will be removed from the quiz.`
  String get teacherQuizDeleteQuestionBody {
    return Intl.message(
      'The question and its answers will be removed from the quiz.',
      name: 'teacherQuizDeleteQuestionBody',
      desc: 'Teacher UI: teacherQuizDeleteQuestionBody',
      args: [],
    );
  }

  /// `Explanation: {text}`
  String teacherQuizExplanation(String text) {
    return Intl.message(
      'Explanation: $text',
      name: 'teacherQuizExplanation',
      desc: 'Teacher UI: teacherQuizExplanation',
      args: [text],
    );
  }

  /// `Add question`
  String get teacherQuizAddQuestion {
    return Intl.message(
      'Add question',
      name: 'teacherQuizAddQuestion',
      desc: 'Teacher UI: teacherQuizAddQuestion',
      args: [],
    );
  }

  /// `Single answer`
  String get teacherQuestionTypeSingle {
    return Intl.message(
      'Single answer',
      name: 'teacherQuestionTypeSingle',
      desc: 'Teacher UI: teacherQuestionTypeSingle',
      args: [],
    );
  }

  /// `Multiple answers`
  String get teacherQuestionTypeMultiple {
    return Intl.message(
      'Multiple answers',
      name: 'teacherQuestionTypeMultiple',
      desc: 'Teacher UI: teacherQuestionTypeMultiple',
      args: [],
    );
  }

  /// `True / False`
  String get teacherQuestionTypeTrueFalse {
    return Intl.message(
      'True / False',
      name: 'teacherQuestionTypeTrueFalse',
      desc: 'Teacher UI: teacherQuestionTypeTrueFalse',
      args: [],
    );
  }

  /// `Fill in the blank`
  String get teacherQuestionTypeFillBlank {
    return Intl.message(
      'Fill in the blank',
      name: 'teacherQuestionTypeFillBlank',
      desc: 'Teacher UI: teacherQuestionTypeFillBlank',
      args: [],
    );
  }

  /// `Essay`
  String get teacherQuestionTypeEssay {
    return Intl.message(
      'Essay',
      name: 'teacherQuestionTypeEssay',
      desc: 'Teacher UI: teacherQuestionTypeEssay',
      args: [],
    );
  }

  /// `Fill in all answers`
  String get teacherQuestionAnswersRequired {
    return Intl.message(
      'Fill in all answers',
      name: 'teacherQuestionAnswersRequired',
      desc: 'Teacher UI: teacherQuestionAnswersRequired',
      args: [],
    );
  }

  /// `Select exactly one correct answer`
  String get teacherQuestionExactlyOneCorrect {
    return Intl.message(
      'Select exactly one correct answer',
      name: 'teacherQuestionExactlyOneCorrect',
      desc: 'Teacher UI: teacherQuestionExactlyOneCorrect',
      args: [],
    );
  }

  /// `True/false questions need two answers`
  String get teacherQuestionTrueFalseTwo {
    return Intl.message(
      'True/false questions need two answers',
      name: 'teacherQuestionTrueFalseTwo',
      desc: 'Teacher UI: teacherQuestionTrueFalseTwo',
      args: [],
    );
  }

  /// `Select at least one correct answer`
  String get teacherQuestionAtLeastOneCorrect {
    return Intl.message(
      'Select at least one correct answer',
      name: 'teacherQuestionAtLeastOneCorrect',
      desc: 'Teacher UI: teacherQuestionAtLeastOneCorrect',
      args: [],
    );
  }

  /// `Question`
  String get teacherQuestionField {
    return Intl.message(
      'Question',
      name: 'teacherQuestionField',
      desc: 'Teacher UI: teacherQuestionField',
      args: [],
    );
  }

  /// `Question type`
  String get teacherQuestionTypeField {
    return Intl.message(
      'Question type',
      name: 'teacherQuestionTypeField',
      desc: 'Teacher UI: teacherQuestionTypeField',
      args: [],
    );
  }

  /// `Points`
  String get teacherQuestionPoints {
    return Intl.message(
      'Points',
      name: 'teacherQuestionPoints',
      desc: 'Teacher UI: teacherQuestionPoints',
      args: [],
    );
  }

  /// `Points must be greater than 0`
  String get teacherQuestionPointsPositive {
    return Intl.message(
      'Points must be greater than 0',
      name: 'teacherQuestionPointsPositive',
      desc: 'Teacher UI: teacherQuestionPointsPositive',
      args: [],
    );
  }

  /// `The backend doesn't support manual grading of essay questions in quizzes yet. Don't use this to promise manual grading.`
  String get teacherQuestionEssayNote {
    return Intl.message(
      'The backend doesn\'t support manual grading of essay questions in quizzes yet. Don\'t use this to promise manual grading.',
      name: 'teacherQuestionEssayNote',
      desc: 'Teacher UI: teacherQuestionEssayNote',
      args: [],
    );
  }

  /// `Accepted answers`
  String get teacherQuestionAcceptedAnswers {
    return Intl.message(
      'Accepted answers',
      name: 'teacherQuestionAcceptedAnswers',
      desc: 'Teacher UI: teacherQuestionAcceptedAnswers',
      args: [],
    );
  }

  /// `Mark the correct answers`
  String get teacherQuestionMarkCorrect {
    return Intl.message(
      'Mark the correct answers',
      name: 'teacherQuestionMarkCorrect',
      desc: 'Teacher UI: teacherQuestionMarkCorrect',
      args: [],
    );
  }

  /// `Answer {index}`
  String teacherQuestionAnswer(int index) {
    return Intl.message(
      'Answer $index',
      name: 'teacherQuestionAnswer',
      desc: 'Teacher UI: teacherQuestionAnswer',
      args: [index],
    );
  }

  /// `Delete answer {index}`
  String teacherQuestionDeleteAnswer(int index) {
    return Intl.message(
      'Delete answer $index',
      name: 'teacherQuestionDeleteAnswer',
      desc: 'Teacher UI: teacherQuestionDeleteAnswer',
      args: [index],
    );
  }

  /// `Add answer`
  String get teacherQuestionAddAnswer {
    return Intl.message(
      'Add answer',
      name: 'teacherQuestionAddAnswer',
      desc: 'Teacher UI: teacherQuestionAddAnswer',
      args: [],
    );
  }

  /// `Answer explanation`
  String get teacherQuestionExplanation {
    return Intl.message(
      'Answer explanation',
      name: 'teacherQuestionExplanation',
      desc: 'Teacher UI: teacherQuestionExplanation',
      args: [],
    );
  }

  /// `Enter a whole number greater than 0`
  String get teacherExercisePositiveInt {
    return Intl.message(
      'Enter a whole number greater than 0',
      name: 'teacherExercisePositiveInt',
      desc: 'Teacher UI: teacherExercisePositiveInt',
      args: [],
    );
  }

  /// `Coding problem`
  String get teacherExerciseSettingsTitle {
    return Intl.message(
      'Coding problem',
      name: 'teacherExerciseSettingsTitle',
      desc: 'Teacher UI: teacherExerciseSettingsTitle',
      args: [],
    );
  }

  /// `Problem name`
  String get teacherExerciseFieldTitle {
    return Intl.message(
      'Problem name',
      name: 'teacherExerciseFieldTitle',
      desc: 'Teacher UI: teacherExerciseFieldTitle',
      args: [],
    );
  }

  /// `Name must be 3 to 255 characters`
  String get teacherNameLength3 {
    return Intl.message(
      'Name must be 3 to 255 characters',
      name: 'teacherNameLength3',
      desc: 'Teacher UI: teacherNameLength3',
      args: [],
    );
  }

  /// `Problem description`
  String get teacherExerciseFieldDescription {
    return Intl.message(
      'Problem description',
      name: 'teacherExerciseFieldDescription',
      desc: 'Teacher UI: teacherExerciseFieldDescription',
      args: [],
    );
  }

  /// `Difficulty`
  String get teacherExerciseFieldDifficulty {
    return Intl.message(
      'Difficulty',
      name: 'teacherExerciseFieldDifficulty',
      desc: 'Teacher UI: teacherExerciseFieldDifficulty',
      args: [],
    );
  }

  /// `Programming languages`
  String get teacherExerciseFieldLanguages {
    return Intl.message(
      'Programming languages',
      name: 'teacherExerciseFieldLanguages',
      desc: 'Teacher UI: teacherExerciseFieldLanguages',
      args: [],
    );
  }

  /// `Comma-separated language codes: python, go, javascript`
  String get teacherExerciseLanguagesHelper {
    return Intl.message(
      'Comma-separated language codes: python, go, javascript',
      name: 'teacherExerciseLanguagesHelper',
      desc: 'Teacher UI: teacherExerciseLanguagesHelper',
      args: [],
    );
  }

  /// `Enter at least one language code; no blanks between commas`
  String get teacherExerciseLanguagesError {
    return Intl.message(
      'Enter at least one language code; no blanks between commas',
      name: 'teacherExerciseLanguagesError',
      desc: 'Teacher UI: teacherExerciseLanguagesError',
      args: [],
    );
  }

  /// `Starter code`
  String get teacherExerciseFieldStarter {
    return Intl.message(
      'Starter code',
      name: 'teacherExerciseFieldStarter',
      desc: 'Teacher UI: teacherExerciseFieldStarter',
      args: [],
    );
  }

  /// `Time limit per test case (seconds)`
  String get teacherExerciseFieldTimeLimit {
    return Intl.message(
      'Time limit per test case (seconds)',
      name: 'teacherExerciseFieldTimeLimit',
      desc: 'Teacher UI: teacherExerciseFieldTimeLimit',
      args: [],
    );
  }

  /// `Memory limit (MB)`
  String get teacherExerciseFieldMemory {
    return Intl.message(
      'Memory limit (MB)',
      name: 'teacherExerciseFieldMemory',
      desc: 'Teacher UI: teacherExerciseFieldMemory',
      args: [],
    );
  }

  /// `Test cases required to pass (%)`
  String get teacherExerciseFieldPass {
    return Intl.message(
      'Test cases required to pass (%)',
      name: 'teacherExerciseFieldPass',
      desc: 'Teacher UI: teacherExerciseFieldPass',
      args: [],
    );
  }

  /// `Enter 1 to 100`
  String get teacherRange1To100 {
    return Intl.message(
      'Enter 1 to 100',
      name: 'teacherRange1To100',
      desc: 'Teacher UI: teacherRange1To100',
      args: [],
    );
  }

  /// `Enter 0 to 100`
  String get teacherRange0To100 {
    return Intl.message(
      'Enter 0 to 100',
      name: 'teacherRange0To100',
      desc: 'Teacher UI: teacherRange0To100',
      args: [],
    );
  }

  /// `Title`
  String get teacherFieldTitle {
    return Intl.message(
      'Title',
      name: 'teacherFieldTitle',
      desc: 'Teacher UI: teacherFieldTitle',
      args: [],
    );
  }

  /// `Enter 2 to 255 characters`
  String get teacherTitleLength2 {
    return Intl.message(
      'Enter 2 to 255 characters',
      name: 'teacherTitleLength2',
      desc: 'Teacher UI: teacherTitleLength2',
      args: [],
    );
  }

  /// `Description`
  String get teacherFieldDescription {
    return Intl.message(
      'Description',
      name: 'teacherFieldDescription',
      desc: 'Teacher UI: teacherFieldDescription',
      args: [],
    );
  }

  /// `Duration (minutes)`
  String get teacherLessonFieldMinutes {
    return Intl.message(
      'Duration (minutes)',
      name: 'teacherLessonFieldMinutes',
      desc: 'Teacher UI: teacherLessonFieldMinutes',
      args: [],
    );
  }

  /// `Enter a non-negative number of minutes`
  String get teacherLessonMinutesError {
    return Intl.message(
      'Enter a non-negative number of minutes',
      name: 'teacherLessonMinutesError',
      desc: 'Teacher UI: teacherLessonMinutesError',
      args: [],
    );
  }

  /// `Allow preview`
  String get teacherLessonFieldPreview {
    return Intl.message(
      'Allow preview',
      name: 'teacherLessonFieldPreview',
      desc: 'Teacher UI: teacherLessonFieldPreview',
      args: [],
    );
  }

  /// `Required lesson`
  String get teacherLessonFieldMandatory {
    return Intl.message(
      'Required lesson',
      name: 'teacherLessonFieldMandatory',
      desc: 'Teacher UI: teacherLessonFieldMandatory',
      args: [],
    );
  }

  /// `Quiz settings`
  String get teacherQuizSettingsTitle {
    return Intl.message(
      'Quiz settings',
      name: 'teacherQuizSettingsTitle',
      desc: 'Teacher UI: teacherQuizSettingsTitle',
      args: [],
    );
  }

  /// `Quiz name`
  String get teacherQuizFieldTitle {
    return Intl.message(
      'Quiz name',
      name: 'teacherQuizFieldTitle',
      desc: 'Teacher UI: teacherQuizFieldTitle',
      args: [],
    );
  }

  /// `Passing score (%)`
  String get teacherQuizFieldPass {
    return Intl.message(
      'Passing score (%)',
      name: 'teacherQuizFieldPass',
      desc: 'Teacher UI: teacherQuizFieldPass',
      args: [],
    );
  }

  /// `Maximum attempts`
  String get teacherQuizFieldAttempts {
    return Intl.message(
      'Maximum attempts',
      name: 'teacherQuizFieldAttempts',
      desc: 'Teacher UI: teacherQuizFieldAttempts',
      args: [],
    );
  }

  /// `Time limit (minutes, optional)`
  String get teacherQuizFieldTimeLimit {
    return Intl.message(
      'Time limit (minutes, optional)',
      name: 'teacherQuizFieldTimeLimit',
      desc: 'Teacher UI: teacherQuizFieldTimeLimit',
      args: [],
    );
  }

  /// `Enter minutes greater than 0`
  String get teacherQuizMinutesError {
    return Intl.message(
      'Enter minutes greater than 0',
      name: 'teacherQuizMinutesError',
      desc: 'Teacher UI: teacherQuizMinutesError',
      args: [],
    );
  }

  /// `Shuffle questions`
  String get teacherQuizShuffleQuestions {
    return Intl.message(
      'Shuffle questions',
      name: 'teacherQuizShuffleQuestions',
      desc: 'Teacher UI: teacherQuizShuffleQuestions',
      args: [],
    );
  }

  /// `Shuffle answers`
  String get teacherQuizShuffleAnswers {
    return Intl.message(
      'Shuffle answers',
      name: 'teacherQuizShuffleAnswers',
      desc: 'Teacher UI: teacherQuizShuffleAnswers',
      args: [],
    );
  }

  /// `Show answers after submission`
  String get teacherQuizShowCorrect {
    return Intl.message(
      'Show answers after submission',
      name: 'teacherQuizShowCorrect',
      desc: 'Teacher UI: teacherQuizShowCorrect',
      args: [],
    );
  }

  /// `Import test cases (JSON)`
  String get teacherTestcaseImportTitle {
    return Intl.message(
      'Import test cases (JSON)',
      name: 'teacherTestcaseImportTitle',
      desc: 'Teacher UI: teacherTestcaseImportTitle',
      args: [],
    );
  }

  /// `Test case JSON array`
  String get teacherTestcaseJsonField {
    return Intl.message(
      'Test case JSON array',
      name: 'teacherTestcaseJsonField',
      desc: 'Teacher UI: teacherTestcaseJsonField',
      args: [],
    );
  }

  /// `Invalid JSON; check input, expected_output, is_hidden and display_order`
  String get teacherTestcaseJsonInvalid {
    return Intl.message(
      'Invalid JSON; check input, expected_output, is_hidden and display_order',
      name: 'teacherTestcaseJsonInvalid',
      desc: 'Teacher UI: teacherTestcaseJsonInvalid',
      args: [],
    );
  }

  /// `Hide test case from students`
  String get teacherTestcaseHideField {
    return Intl.message(
      'Hide test case from students',
      name: 'teacherTestcaseHideField',
      desc: 'Teacher UI: teacherTestcaseHideField',
      args: [],
    );
  }

  /// `Hidden test cases are still used for grading.`
  String get teacherTestcaseHideHint {
    return Intl.message(
      'Hidden test cases are still used for grading.',
      name: 'teacherTestcaseHideHint',
      desc: 'Teacher UI: teacherTestcaseHideHint',
      args: [],
    );
  }

  /// `Text preview · HTML formatting is kept when saved`
  String get teacherArticlePreviewNote {
    return Intl.message(
      'Text preview · HTML formatting is kept when saved',
      name: 'teacherArticlePreviewNote',
      desc: 'Teacher UI: teacherArticlePreviewNote',
      args: [],
    );
  }

  /// `Quizzes in lesson`
  String get teacherResourceQuizTitle {
    return Intl.message(
      'Quizzes in lesson',
      name: 'teacherResourceQuizTitle',
      desc: 'Teacher UI: teacherResourceQuizTitle',
      args: [],
    );
  }

  /// `Coding exercise library`
  String get teacherResourceExerciseTitle {
    return Intl.message(
      'Coding exercise library',
      name: 'teacherResourceExerciseTitle',
      desc: 'Teacher UI: teacherResourceExerciseTitle',
      args: [],
    );
  }

  /// `No matching content. Go back to create new content.`
  String get teacherResourceEmpty {
    return Intl.message(
      'No matching content. Go back to create new content.',
      name: 'teacherResourceEmpty',
      desc: 'Teacher UI: teacherResourceEmpty',
      args: [],
    );
  }

  /// `{count, plural, =1{1 question} other{{count} questions}}`
  String teacherResourceQuestionCount(int count) {
    return Intl.plural(
      count,
      one: '1 question',
      other: '$count questions',
      name: 'teacherResourceQuestionCount',
      desc: 'Teacher UI: teacherResourceQuestionCount',
      args: [count],
    );
  }

  /// `Add {type}`
  String teacherContentAddTitle(String type) {
    return Intl.message(
      'Add $type',
      name: 'teacherContentAddTitle',
      desc: 'Teacher UI: teacherContentAddTitle',
      args: [type],
    );
  }

  /// `Edit {type}`
  String teacherContentEditTitle(String type) {
    return Intl.message(
      'Edit $type',
      name: 'teacherContentEditTitle',
      desc: 'Teacher UI: teacherContentEditTitle',
      args: [type],
    );
  }

  /// `Content title`
  String get teacherContentFieldTitle {
    return Intl.message(
      'Content title',
      name: 'teacherContentFieldTitle',
      desc: 'Teacher UI: teacherContentFieldTitle',
      args: [],
    );
  }

  /// `Article content (HTML)`
  String get teacherContentFieldArticle {
    return Intl.message(
      'Article content (HTML)',
      name: 'teacherContentFieldArticle',
      desc: 'Teacher UI: teacherContentFieldArticle',
      args: [],
    );
  }

  /// `Enter the article content`
  String get teacherContentArticleRequired {
    return Intl.message(
      'Enter the article content',
      name: 'teacherContentArticleRequired',
      desc: 'Teacher UI: teacherContentArticleRequired',
      args: [],
    );
  }

  /// `Up to 200,000 characters`
  String get teacherContentArticleMax {
    return Intl.message(
      'Up to 200,000 characters',
      name: 'teacherContentArticleMax',
      desc: 'Teacher UI: teacherContentArticleMax',
      args: [],
    );
  }

  /// `HTML supported; e.g. <h2>Title</h2><p>Content</p>`
  String get teacherContentArticleHelper {
    return Intl.message(
      'HTML supported; e.g. <h2>Title</h2><p>Content</p>',
      name: 'teacherContentArticleHelper',
      desc: 'Teacher UI: teacherContentArticleHelper',
      args: [],
    );
  }

  /// `Close preview`
  String get teacherContentClosePreview {
    return Intl.message(
      'Close preview',
      name: 'teacherContentClosePreview',
      desc: 'Teacher UI: teacherContentClosePreview',
      args: [],
    );
  }

  /// `Preview article`
  String get teacherContentPreviewArticle {
    return Intl.message(
      'Preview article',
      name: 'teacherContentPreviewArticle',
      desc: 'Teacher UI: teacherContentPreviewArticle',
      args: [],
    );
  }

  /// `Upload video from device`
  String get teacherContentUploadVideo {
    return Intl.message(
      'Upload video from device',
      name: 'teacherContentUploadVideo',
      desc: 'Teacher UI: teacherContentUploadVideo',
      args: [],
    );
  }

  /// `Uploaded video URL`
  String get teacherContentFieldVideoUrl {
    return Intl.message(
      'Uploaded video URL',
      name: 'teacherContentFieldVideoUrl',
      desc: 'Teacher UI: teacherContentFieldVideoUrl',
      args: [],
    );
  }

  /// `Use a URL owned by your account. The server checks ownership.`
  String get teacherContentVideoUrlHelper {
    return Intl.message(
      'Use a URL owned by your account. The server checks ownership.',
      name: 'teacherContentVideoUrlHelper',
      desc: 'Teacher UI: teacherContentVideoUrlHelper',
      args: [],
    );
  }

  /// `VTT subtitle URL (optional)`
  String get teacherContentFieldSubtitle {
    return Intl.message(
      'VTT subtitle URL (optional)',
      name: 'teacherContentFieldSubtitle',
      desc: 'Teacher UI: teacherContentFieldSubtitle',
      args: [],
    );
  }

  /// `Leave empty to remove subtitles`
  String get teacherContentSubtitleHelper {
    return Intl.message(
      'Leave empty to remove subtitles',
      name: 'teacherContentSubtitleHelper',
      desc: 'Teacher UI: teacherContentSubtitleHelper',
      args: [],
    );
  }

  /// `Duration (seconds)`
  String get teacherContentFieldDuration {
    return Intl.message(
      'Duration (seconds)',
      name: 'teacherContentFieldDuration',
      desc: 'Teacher UI: teacherContentFieldDuration',
      args: [],
    );
  }

  /// `Enter a non-negative number of seconds`
  String get teacherContentDurationError {
    return Intl.message(
      'Enter a non-negative number of seconds',
      name: 'teacherContentDurationError',
      desc: 'Teacher UI: teacherContentDurationError',
      args: [],
    );
  }

  /// `Choose content before saving`
  String get teacherContentResourceRequired {
    return Intl.message(
      'Choose content before saving',
      name: 'teacherContentResourceRequired',
      desc: 'Teacher UI: teacherContentResourceRequired',
      args: [],
    );
  }

  /// `No content selected`
  String get teacherContentResourceNone {
    return Intl.message(
      'No content selected',
      name: 'teacherContentResourceNone',
      desc: 'Teacher UI: teacherContentResourceNone',
      args: [],
    );
  }

  /// `Linked content selected`
  String get teacherContentResourceSelected {
    return Intl.message(
      'Linked content selected',
      name: 'teacherContentResourceSelected',
      desc: 'Teacher UI: teacherContentResourceSelected',
      args: [],
    );
  }

  /// `Choose from library`
  String get teacherContentPickLibrary {
    return Intl.message(
      'Choose from library',
      name: 'teacherContentPickLibrary',
      desc: 'Teacher UI: teacherContentPickLibrary',
      args: [],
    );
  }

  /// `Create new content`
  String get teacherContentAuthorNew {
    return Intl.message(
      'Create new content',
      name: 'teacherContentAuthorNew',
      desc: 'Teacher UI: teacherContentAuthorNew',
      args: [],
    );
  }

  /// `Edit selected content`
  String get teacherContentEditSelected {
    return Intl.message(
      'Edit selected content',
      name: 'teacherContentEditSelected',
      desc: 'Teacher UI: teacherContentEditSelected',
      args: [],
    );
  }

  /// `Content is attached to the lesson only when you tap Save.`
  String get teacherContentAttachNote {
    return Intl.message(
      'Content is attached to the lesson only when you tap Save.',
      name: 'teacherContentAttachNote',
      desc: 'Teacher UI: teacherContentAttachNote',
      args: [],
    );
  }

  /// `Livestream content is created in the curriculum. Class links and schedules are managed under classes; saving this content doesn't create a session.`
  String get teacherContentLivestreamNote {
    return Intl.message(
      'Livestream content is created in the curriculum. Class links and schedules are managed under classes; saving this content doesn\'t create a session.',
      name: 'teacherContentLivestreamNote',
      desc: 'Teacher UI: teacherContentLivestreamNote',
      args: [],
    );
  }

  /// `Required content`
  String get teacherContentFieldMandatory {
    return Intl.message(
      'Required content',
      name: 'teacherContentFieldMandatory',
      desc: 'Teacher UI: teacherContentFieldMandatory',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String teacherCourseLessonCount(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'teacherCourseLessonCount',
      desc: 'Teacher UI: teacherCourseLessonCount',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 student} other{{count} students}}`
  String teacherCourseStudentCount(int count) {
    return Intl.plural(
      count,
      one: '1 student',
      other: '$count students',
      name: 'teacherCourseStudentCount',
      desc: 'Teacher UI: teacherCourseStudentCount',
      args: [count],
    );
  }

  /// `Course students`
  String get teacherEnrollmentsTitle {
    return Intl.message(
      'Course students',
      name: 'teacherEnrollmentsTitle',
      desc: 'Teacher UI: teacherEnrollmentsTitle',
      args: [],
    );
  }

  /// `No students have enrolled in this course yet.`
  String get teacherEnrollmentsEmpty {
    return Intl.message(
      'No students have enrolled in this course yet.',
      name: 'teacherEnrollmentsEmpty',
      desc: 'Teacher UI: teacherEnrollmentsEmpty',
      args: [],
    );
  }

  /// `Progress {progress}%\nEnrolled: {date}`
  String teacherEnrollmentsSubtitle(String progress, String date) {
    return Intl.message(
      'Progress $progress%\nEnrolled: $date',
      name: 'teacherEnrollmentsSubtitle',
      desc: 'Teacher UI: teacherEnrollmentsSubtitle',
      args: [progress, date],
    );
  }

  /// `Page {page} · {total} students`
  String teacherEnrollmentsPageSummary(int page, int total) {
    return Intl.message(
      'Page $page · $total students',
      name: 'teacherEnrollmentsPageSummary',
      desc: 'Teacher UI: teacherEnrollmentsPageSummary',
      args: [page, total],
    );
  }

  /// `{minutes} min`
  String teacherLessonMinutes(String minutes) {
    return Intl.message(
      '$minutes min',
      name: 'teacherLessonMinutes',
      desc: 'Teacher UI: teacherLessonMinutes',
      args: [minutes],
    );
  }

  /// `Preview`
  String get teacherLessonPreview {
    return Intl.message(
      'Preview',
      name: 'teacherLessonPreview',
      desc: 'Teacher UI: teacherLessonPreview',
      args: [],
    );
  }

  /// `Open lesson content`
  String get teacherLessonOpenContent {
    return Intl.message(
      'Open lesson content',
      name: 'teacherLessonOpenContent',
      desc: 'Teacher UI: teacherLessonOpenContent',
      args: [],
    );
  }

  /// `Manage course`
  String get teacherCourseManage {
    return Intl.message(
      'Manage course',
      name: 'teacherCourseManage',
      desc: 'Teacher UI: teacherCourseManage',
      args: [],
    );
  }

  /// `Details and price`
  String get teacherCourseInfoAndPrice {
    return Intl.message(
      'Details and price',
      name: 'teacherCourseInfoAndPrice',
      desc: 'Teacher UI: teacherCourseInfoAndPrice',
      args: [],
    );
  }

  /// `Course name, objectives, cover image and fee`
  String get teacherCourseInfoWritable {
    return Intl.message(
      'Course name, objectives, cover image and fee',
      name: 'teacherCourseInfoWritable',
      desc: 'Teacher UI: teacherCourseInfoWritable',
      args: [],
    );
  }

  /// `Read-only due to the course's current status`
  String get teacherCourseReadOnlyByStatus {
    return Intl.message(
      'Read-only due to the course\'s current status',
      name: 'teacherCourseReadOnlyByStatus',
      desc: 'Teacher UI: teacherCourseReadOnlyByStatus',
      args: [],
    );
  }

  /// `Enrolled students`
  String get teacherCourseEnrolledTitle {
    return Intl.message(
      'Enrolled students',
      name: 'teacherCourseEnrolledTitle',
      desc: 'Teacher UI: teacherCourseEnrolledTitle',
      args: [],
    );
  }

  /// `Track students and learning progress`
  String get teacherCourseEnrolledSubtitle {
    return Intl.message(
      'Track students and learning progress',
      name: 'teacherCourseEnrolledSubtitle',
      desc: 'Teacher UI: teacherCourseEnrolledSubtitle',
      args: [],
    );
  }

  /// `Build each chapter, lesson and material for your course.`
  String get teacherCourseOutlineWritable {
    return Intl.message(
      'Build each chapter, lesson and material for your course.',
      name: 'teacherCourseOutlineWritable',
      desc: 'Teacher UI: teacherCourseOutlineWritable',
      args: [],
    );
  }

  /// `View existing chapters, lessons and content.`
  String get teacherCourseOutlineReadOnly {
    return Intl.message(
      'View existing chapters, lessons and content.',
      name: 'teacherCourseOutlineReadOnly',
      desc: 'Teacher UI: teacherCourseOutlineReadOnly',
      args: [],
    );
  }

  /// `Review status`
  String get teacherReviewTitle {
    return Intl.message(
      'Review status',
      name: 'teacherReviewTitle',
      desc: 'Teacher UI: teacherReviewTitle',
      args: [],
    );
  }

  /// `Rejection reason: {reason}`
  String teacherReviewRejectionReason(String reason) {
    return Intl.message(
      'Rejection reason: $reason',
      name: 'teacherReviewRejectionReason',
      desc: 'Teacher UI: teacherReviewRejectionReason',
      args: [reason],
    );
  }

  /// `The course is pending review. Withdraw the request if you need to edit.`
  String get teacherReviewPendingHint {
    return Intl.message(
      'The course is pending review. Withdraw the request if you need to edit.',
      name: 'teacherReviewPendingHint',
      desc: 'Teacher UI: teacherReviewPendingHint',
      args: [],
    );
  }

  /// `The course is archived; content is read-only.`
  String get teacherReviewArchivedHint {
    return Intl.message(
      'The course is archived; content is read-only.',
      name: 'teacherReviewArchivedHint',
      desc: 'Teacher UI: teacherReviewArchivedHint',
      args: [],
    );
  }

  /// `Complete the details and curriculum before submitting. The course is published only after approval.`
  String get teacherReviewDraftHint {
    return Intl.message(
      'Complete the details and curriculum before submitting. The course is published only after approval.',
      name: 'teacherReviewDraftHint',
      desc: 'Teacher UI: teacherReviewDraftHint',
      args: [],
    );
  }

  /// `Processing…`
  String get teacherProcessing {
    return Intl.message(
      'Processing…',
      name: 'teacherProcessing',
      desc: 'Teacher UI: teacherProcessing',
      args: [],
    );
  }

  /// `Withdraw review request`
  String get teacherReviewWithdraw {
    return Intl.message(
      'Withdraw review request',
      name: 'teacherReviewWithdraw',
      desc: 'Teacher UI: teacherReviewWithdraw',
      args: [],
    );
  }

  /// `Check and submit for review`
  String get teacherReviewSubmit {
    return Intl.message(
      'Check and submit for review',
      name: 'teacherReviewSubmit',
      desc: 'Teacher UI: teacherReviewSubmit',
      args: [],
    );
  }

  /// `Continue editing`
  String get teacherCourseContinueEditing {
    return Intl.message(
      'Continue editing',
      name: 'teacherCourseContinueEditing',
      desc: 'Teacher UI: teacherCourseContinueEditing',
      args: [],
    );
  }

  /// `Overdue · Not started`
  String get teacherSessionOverdue {
    return Intl.message(
      'Overdue · Not started',
      name: 'teacherSessionOverdue',
      desc: 'teacherSessionOverdue',
      args: [],
    );
  }

  /// `Planned · session not created`
  String get teacherSessionProjected {
    return Intl.message(
      'Planned · session not created',
      name: 'teacherSessionProjected',
      desc: 'teacherSessionProjected',
      args: [],
    );
  }

  /// `Filter by class`
  String get teacherScheduleFilterTitle {
    return Intl.message(
      'Filter by class',
      name: 'teacherScheduleFilterTitle',
      desc: 'teacherScheduleFilterTitle',
      args: [],
    );
  }

  /// `All classes`
  String get teacherScheduleAllClasses {
    return Intl.message(
      'All classes',
      name: 'teacherScheduleAllClasses',
      desc: 'teacherScheduleAllClasses',
      args: [],
    );
  }

  /// `Selected class`
  String get teacherScheduleSelectedClass {
    return Intl.message(
      'Selected class',
      name: 'teacherScheduleSelectedClass',
      desc: 'teacherScheduleSelectedClass',
      args: [],
    );
  }

  /// `Week`
  String get teacherScheduleWeek {
    return Intl.message(
      'Week',
      name: 'teacherScheduleWeek',
      desc: 'teacherScheduleWeek',
      args: [],
    );
  }

  /// `Month`
  String get teacherScheduleMonth {
    return Intl.message(
      'Month',
      name: 'teacherScheduleMonth',
      desc: 'teacherScheduleMonth',
      args: [],
    );
  }

  /// `Schedule options`
  String get teacherScheduleOptions {
    return Intl.message(
      'Schedule options',
      name: 'teacherScheduleOptions',
      desc: 'teacherScheduleOptions',
      args: [],
    );
  }

  /// `Reminders`
  String get teacherScheduleReminders {
    return Intl.message(
      'Reminders',
      name: 'teacherScheduleReminders',
      desc: 'teacherScheduleReminders',
      args: [],
    );
  }

  /// `Reload`
  String get teacherScheduleReload {
    return Intl.message(
      'Reload',
      name: 'teacherScheduleReload',
      desc: 'teacherScheduleReload',
      args: [],
    );
  }

  /// `Previous period`
  String get teacherSchedulePrevious {
    return Intl.message(
      'Previous period',
      name: 'teacherSchedulePrevious',
      desc: 'teacherSchedulePrevious',
      args: [],
    );
  }

  /// `Next period`
  String get teacherScheduleNext {
    return Intl.message(
      'Next period',
      name: 'teacherScheduleNext',
      desc: 'teacherScheduleNext',
      args: [],
    );
  }

  /// `Today`
  String get teacherScheduleToday {
    return Intl.message(
      'Today',
      name: 'teacherScheduleToday',
      desc: 'teacherScheduleToday',
      args: [],
    );
  }

  /// `Mon`
  String get teacherScheduleWeekdayMon {
    return Intl.message(
      'Mon',
      name: 'teacherScheduleWeekdayMon',
      desc: 'teacherScheduleWeekdayMon',
      args: [],
    );
  }

  /// `Tue`
  String get teacherScheduleWeekdayTue {
    return Intl.message(
      'Tue',
      name: 'teacherScheduleWeekdayTue',
      desc: 'teacherScheduleWeekdayTue',
      args: [],
    );
  }

  /// `Wed`
  String get teacherScheduleWeekdayWed {
    return Intl.message(
      'Wed',
      name: 'teacherScheduleWeekdayWed',
      desc: 'teacherScheduleWeekdayWed',
      args: [],
    );
  }

  /// `Thu`
  String get teacherScheduleWeekdayThu {
    return Intl.message(
      'Thu',
      name: 'teacherScheduleWeekdayThu',
      desc: 'teacherScheduleWeekdayThu',
      args: [],
    );
  }

  /// `Fri`
  String get teacherScheduleWeekdayFri {
    return Intl.message(
      'Fri',
      name: 'teacherScheduleWeekdayFri',
      desc: 'teacherScheduleWeekdayFri',
      args: [],
    );
  }

  /// `Sat`
  String get teacherScheduleWeekdaySat {
    return Intl.message(
      'Sat',
      name: 'teacherScheduleWeekdaySat',
      desc: 'teacherScheduleWeekdaySat',
      args: [],
    );
  }

  /// `Sun`
  String get teacherScheduleWeekdaySun {
    return Intl.message(
      'Sun',
      name: 'teacherScheduleWeekdaySun',
      desc: 'teacherScheduleWeekdaySun',
      args: [],
    );
  }

  /// `{count, plural, =1{1 session} other{{count} sessions}}`
  String teacherScheduleSessionCount(int count) {
    return Intl.plural(
      count,
      one: '1 session',
      other: '$count sessions',
      name: 'teacherScheduleSessionCount',
      desc: 'teacherScheduleSessionCount',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 teaching session} other{{count} teaching sessions}} · {date}`
  String teacherScheduleDaySummary(int count, String date) {
    return Intl.message(
      '${Intl.plural(count, one: '1 teaching session', other: '$count teaching sessions')} · $date',
      name: 'teacherScheduleDaySummary',
      desc: 'teacherScheduleDaySummary',
      args: [count, date],
    );
  }

  /// `No matching teaching sessions on this day.`
  String get teacherScheduleEmptyDay {
    return Intl.message(
      'No matching teaching sessions on this day.',
      name: 'teacherScheduleEmptyDay',
      desc: 'teacherScheduleEmptyDay',
      args: [],
    );
  }

  /// `Your child's schedule`
  String get parentScheduleTitle {
    return Intl.message(
      'Your child\'s schedule',
      name: 'parentScheduleTitle',
      desc: 'Schedule header title',
      args: [],
    );
  }

  /// `Share session`
  String get parentSessionShareMenu {
    return Intl.message(
      'Share session',
      name: 'parentSessionShareMenu',
      desc: 'Menu: share session',
      args: [],
    );
  }

  /// `Message teacher`
  String get parentSessionMessageTeacher {
    return Intl.message(
      'Message teacher',
      name: 'parentSessionMessageTeacher',
      desc: 'Bottom bar: message teacher',
      args: [],
    );
  }

  /// `Ended`
  String get parentSessionStatusEnded {
    return Intl.message(
      'Ended',
      name: 'parentSessionStatusEnded',
      desc: 'Session status ended',
      args: [],
    );
  }

  /// `Rescheduled`
  String get parentSessionStatusRescheduled {
    return Intl.message(
      'Rescheduled',
      name: 'parentSessionStatusRescheduled',
      desc: 'Session status rescheduled',
      args: [],
    );
  }

  /// `Check the end time and date range.`
  String get teacherScheduleCheckRange {
    return Intl.message(
      'Check the end time and date range.',
      name: 'teacherScheduleCheckRange',
      desc: 'teacherScheduleCheckRange',
      args: [],
    );
  }

  /// `This class is read-only or you don't have permission to edit the schedule.`
  String get teacherScheduleReadOnly {
    return Intl.message(
      'This class is read-only or you don\'t have permission to edit the schedule.',
      name: 'teacherScheduleReadOnly',
      desc: 'teacherScheduleReadOnly',
      args: [],
    );
  }

  /// `Unsaved schedule`
  String get teacherScheduleUnsavedTitle {
    return Intl.message(
      'Unsaved schedule',
      name: 'teacherScheduleUnsavedTitle',
      desc: 'teacherScheduleUnsavedTitle',
      args: [],
    );
  }

  /// `Discard changes and go back?`
  String get teacherScheduleUnsavedMessage {
    return Intl.message(
      'Discard changes and go back?',
      name: 'teacherScheduleUnsavedMessage',
      desc: 'teacherScheduleUnsavedMessage',
      args: [],
    );
  }

  /// `Keep editing`
  String get teacherScheduleKeepEditing {
    return Intl.message(
      'Keep editing',
      name: 'teacherScheduleKeepEditing',
      desc: 'teacherScheduleKeepEditing',
      args: [],
    );
  }

  /// `Discard changes`
  String get teacherScheduleDiscard {
    return Intl.message(
      'Discard changes',
      name: 'teacherScheduleDiscard',
      desc: 'teacherScheduleDiscard',
      args: [],
    );
  }

  /// `Generate sessions from recurring schedule`
  String get teacherScheduleGenerateTitle {
    return Intl.message(
      'Generate sessions from recurring schedule',
      name: 'teacherScheduleGenerateTitle',
      desc: 'teacherScheduleGenerateTitle',
      args: [],
    );
  }

  /// `Recurring teaching schedule`
  String get teacherScheduleRecurringTitle {
    return Intl.message(
      'Recurring teaching schedule',
      name: 'teacherScheduleRecurringTitle',
      desc: 'teacherScheduleRecurringTitle',
      args: [],
    );
  }

  /// `Session details`
  String get teacherScheduleSessionInfoTitle {
    return Intl.message(
      'Session details',
      name: 'teacherScheduleSessionInfoTitle',
      desc: 'teacherScheduleSessionInfoTitle',
      args: [],
    );
  }

  /// `Day of week`
  String get teacherScheduleWeekdayLabel {
    return Intl.message(
      'Day of week',
      name: 'teacherScheduleWeekdayLabel',
      desc: 'teacherScheduleWeekdayLabel',
      args: [],
    );
  }

  /// `Sunday`
  String get teacherScheduleSunday {
    return Intl.message(
      'Sunday',
      name: 'teacherScheduleSunday',
      desc: 'teacherScheduleSunday',
      args: [],
    );
  }

  /// `From date`
  String get teacherScheduleFromDate {
    return Intl.message(
      'From date',
      name: 'teacherScheduleFromDate',
      desc: 'teacherScheduleFromDate',
      args: [],
    );
  }

  /// `Session date`
  String get teacherScheduleSessionDate {
    return Intl.message(
      'Session date',
      name: 'teacherScheduleSessionDate',
      desc: 'teacherScheduleSessionDate',
      args: [],
    );
  }

  /// `To date`
  String get teacherScheduleToDate {
    return Intl.message(
      'To date',
      name: 'teacherScheduleToDate',
      desc: 'teacherScheduleToDate',
      args: [],
    );
  }

  /// `Required`
  String get teacherScheduleRequired {
    return Intl.message(
      'Required',
      name: 'teacherScheduleRequired',
      desc: 'teacherScheduleRequired',
      args: [],
    );
  }

  /// `No limit`
  String get teacherScheduleNoLimit {
    return Intl.message(
      'No limit',
      name: 'teacherScheduleNoLimit',
      desc: 'teacherScheduleNoLimit',
      args: [],
    );
  }

  /// `Start`
  String get teacherScheduleStart {
    return Intl.message(
      'Start',
      name: 'teacherScheduleStart',
      desc: 'teacherScheduleStart',
      args: [],
    );
  }

  /// `End`
  String get teacherScheduleEnd {
    return Intl.message(
      'End',
      name: 'teacherScheduleEnd',
      desc: 'teacherScheduleEnd',
      args: [],
    );
  }

  /// `Room`
  String get teacherScheduleRoom {
    return Intl.message(
      'Room',
      name: 'teacherScheduleRoom',
      desc: 'teacherScheduleRoom',
      args: [],
    );
  }

  /// `Topic`
  String get teacherScheduleTopic {
    return Intl.message(
      'Topic',
      name: 'teacherScheduleTopic',
      desc: 'teacherScheduleTopic',
      args: [],
    );
  }

  /// `Notes`
  String get teacherScheduleNotes {
    return Intl.message(
      'Notes',
      name: 'teacherScheduleNotes',
      desc: 'teacherScheduleNotes',
      args: [],
    );
  }

  /// `Couldn't save. {error}`
  String teacherScheduleSaveFailed(String error) {
    return Intl.message(
      'Couldn\'t save. $error',
      name: 'teacherScheduleSaveFailed',
      desc: 'teacherScheduleSaveFailed',
      args: [error],
    );
  }

  /// `Generate sessions`
  String get teacherScheduleGenerate {
    return Intl.message(
      'Generate sessions',
      name: 'teacherScheduleGenerate',
      desc: 'teacherScheduleGenerate',
      args: [],
    );
  }

  /// `Save schedule`
  String get teacherScheduleSave {
    return Intl.message(
      'Save schedule',
      name: 'teacherScheduleSave',
      desc: 'teacherScheduleSave',
      args: [],
    );
  }

  /// `{count, plural, =1{1 course} other{{count} courses}}`
  String studentAllCoursesCount(int count) {
    return Intl.plural(
      count,
      one: '1 course',
      other: '$count courses',
      name: 'studentAllCoursesCount',
      desc: 'Student UI: {count} courses',
      args: [count],
    );
  }

  /// `Recently studied`
  String get studentAllCoursesSortRecent {
    return Intl.message(
      'Recently studied',
      name: 'studentAllCoursesSortRecent',
      desc: 'Student UI: Recently studied',
      args: [],
    );
  }

  /// `Highest progress`
  String get studentAllCoursesSortProgress {
    return Intl.message(
      'Highest progress',
      name: 'studentAllCoursesSortProgress',
      desc: 'Student UI: Highest progress',
      args: [],
    );
  }

  /// `Name A - Z`
  String get studentAllCoursesSortTitle {
    return Intl.message(
      'Name A - Z',
      name: 'studentAllCoursesSortTitle',
      desc: 'Student UI: Name A - Z',
      args: [],
    );
  }

  /// `OVERALL LEARNING PROGRESS`
  String get studentAllCoursesOverviewLabel {
    return Intl.message(
      'OVERALL LEARNING PROGRESS',
      name: 'studentAllCoursesOverviewLabel',
      desc: 'Student UI: OVERALL LEARNING PROGRESS',
      args: [],
    );
  }

  /// `Total`
  String get studentAllCoursesStatTotal {
    return Intl.message(
      'Total',
      name: 'studentAllCoursesStatTotal',
      desc: 'Student UI: Total',
      args: [],
    );
  }

  /// `Search by course or instructor name...`
  String get studentAllCoursesSearchHint {
    return Intl.message(
      'Search by course or instructor name...',
      name: 'studentAllCoursesSearchHint',
      desc: 'Student UI: Search by course or instructor name...',
      args: [],
    );
  }

  /// `All ({count})`
  String studentAllCoursesFilterAll(int count) {
    return Intl.message(
      'All ($count)',
      name: 'studentAllCoursesFilterAll',
      desc: 'Student UI: All ({count})',
      args: [count],
    );
  }

  /// `In progress ({count})`
  String studentAllCoursesFilterInProgress(int count) {
    return Intl.message(
      'In progress ($count)',
      name: 'studentAllCoursesFilterInProgress',
      desc: 'Student UI: In progress ({count})',
      args: [count],
    );
  }

  /// `Completed ({count})`
  String studentAllCoursesFilterCompleted(int count) {
    return Intl.message(
      'Completed ($count)',
      name: 'studentAllCoursesFilterCompleted',
      desc: 'Student UI: Completed ({count})',
      args: [count],
    );
  }

  /// `No matching courses found`
  String get studentCoursesNoMatchTitle {
    return Intl.message(
      'No matching courses found',
      name: 'studentCoursesNoMatchTitle',
      desc: 'Student UI: No matching courses found',
      args: [],
    );
  }

  /// `Try changing the keyword or status filter.`
  String get studentAllCoursesNoMatchSubtitle {
    return Intl.message(
      'Try changing the keyword or status filter.',
      name: 'studentAllCoursesNoMatchSubtitle',
      desc: 'Student UI: Try changing the keyword or status filter.',
      args: [],
    );
  }

  /// `No courses yet`
  String get studentAllCoursesEmptyTitle {
    return Intl.message(
      'No courses yet',
      name: 'studentAllCoursesEmptyTitle',
      desc: 'Student UI: No courses yet',
      args: [],
    );
  }

  /// `You haven't enrolled in any courses. Explore the course library to start your learning journey!`
  String get studentAllCoursesEmptySubtitle {
    return Intl.message(
      'You haven\'t enrolled in any courses. Explore the course library to start your learning journey!',
      name: 'studentAllCoursesEmptySubtitle',
      desc:
          'Student UI: You haven\'t enrolled in any courses. Explore the course library to start your learning journey!',
      args: [],
    );
  }

  /// `Most popular`
  String get studentExploreSortPopular {
    return Intl.message(
      'Most popular',
      name: 'studentExploreSortPopular',
      desc: 'Student UI: Most popular',
      args: [],
    );
  }

  /// `Newest`
  String get studentExploreSortNewest {
    return Intl.message(
      'Newest',
      name: 'studentExploreSortNewest',
      desc: 'Student UI: Newest',
      args: [],
    );
  }

  /// `Top rated`
  String get studentExploreSortRating {
    return Intl.message(
      'Top rated',
      name: 'studentExploreSortRating',
      desc: 'Student UI: Top rated',
      args: [],
    );
  }

  /// `Price: Low to High`
  String get studentExploreSortPriceLow {
    return Intl.message(
      'Price: Low to High',
      name: 'studentExploreSortPriceLow',
      desc: 'Student UI: Price: Low to High',
      args: [],
    );
  }

  /// `Price: High to Low`
  String get studentExploreSortPriceHigh {
    return Intl.message(
      'Price: High to Low',
      name: 'studentExploreSortPriceHigh',
      desc: 'Student UI: Price: High to Low',
      args: [],
    );
  }

  /// `🎁 Free`
  String get studentExplorePriceFree {
    return Intl.message(
      '🎁 Free',
      name: 'studentExplorePriceFree',
      desc: 'Student UI: 🎁 Free',
      args: [],
    );
  }

  /// `💳 Paid`
  String get studentExplorePricePaid {
    return Intl.message(
      '💳 Paid',
      name: 'studentExplorePricePaid',
      desc: 'Student UI: 💳 Paid',
      args: [],
    );
  }

  /// `Unable to load courses`
  String get studentExploreLoadError {
    return Intl.message(
      'Unable to load courses',
      name: 'studentExploreLoadError',
      desc: 'Student UI: Unable to load courses',
      args: [],
    );
  }

  /// `Search courses, instructors, skills...`
  String get studentExploreSearchHint {
    return Intl.message(
      'Search courses, instructors, skills...',
      name: 'studentExploreSearchHint',
      desc: 'Student UI: Search courses, instructors, skills...',
      args: [],
    );
  }

  /// `FEATURED COURSE`
  String get studentExploreFeaturedBadge {
    return Intl.message(
      'FEATURED COURSE',
      name: 'studentExploreFeaturedBadge',
      desc: 'Student UI: FEATURED COURSE',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String studentLessonCount(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'studentLessonCount',
      desc: 'Student UI: {count} lessons',
      args: [count],
    );
  }

  /// `Try another keyword or remove some of the current filters.`
  String get studentExploreNoMatchSubtitle {
    return Intl.message(
      'Try another keyword or remove some of the current filters.',
      name: 'studentExploreNoMatchSubtitle',
      desc:
          'Student UI: Try another keyword or remove some of the current filters.',
      args: [],
    );
  }

  /// `Reset filters`
  String get studentExploreResetFilters {
    return Intl.message(
      'Reset filters',
      name: 'studentExploreResetFilters',
      desc: 'Student UI: Reset filters',
      args: [],
    );
  }

  /// `All levels`
  String get studentExploreLevelAll {
    return Intl.message(
      'All levels',
      name: 'studentExploreLevelAll',
      desc: 'Student UI: All levels',
      args: [],
    );
  }

  /// `{count, plural, =1{1 lesson} other{{count} lessons}}`
  String studentLessonCountShort(int count) {
    return Intl.plural(
      count,
      one: '1 lesson',
      other: '$count lessons',
      name: 'studentLessonCountShort',
      desc: 'Student UI: {count} lessons',
      args: [count],
    );
  }

  /// `Cancel session?`
  String get teacherSessionCancelTitle {
    return Intl.message(
      'Cancel session?',
      name: 'teacherSessionCancelTitle',
      desc: 'teacherSessionCancelTitle',
      args: [],
    );
  }

  /// `Cancellation reason`
  String get teacherSessionCancelReason {
    return Intl.message(
      'Cancellation reason',
      name: 'teacherSessionCancelReason',
      desc: 'teacherSessionCancelReason',
      args: [],
    );
  }

  /// `Cancel session`
  String get teacherSessionCancel {
    return Intl.message(
      'Cancel session',
      name: 'teacherSessionCancel',
      desc: 'teacherSessionCancel',
      args: [],
    );
  }

  /// `Session details`
  String get teacherSessionDetailTitle {
    return Intl.message(
      'Session details',
      name: 'teacherSessionDetailTitle',
      desc: 'teacherSessionDetailTitle',
      args: [],
    );
  }

  /// `Planned schedule · session not created`
  String get teacherSessionProjectedSchedule {
    return Intl.message(
      'Planned schedule · session not created',
      name: 'teacherSessionProjectedSchedule',
      desc: 'teacherSessionProjectedSchedule',
      args: [],
    );
  }

  /// `Session content`
  String get teacherSessionContent {
    return Intl.message(
      'Session content',
      name: 'teacherSessionContent',
      desc: 'teacherSessionContent',
      args: [],
    );
  }

  /// `Room: {room}`
  String teacherSessionRoom(String room) {
    return Intl.message(
      'Room: $room',
      name: 'teacherSessionRoom',
      desc: 'teacherSessionRoom',
      args: [room],
    );
  }

  /// `Cancellation reason: {reason}`
  String teacherSessionCancelledReason(String reason) {
    return Intl.message(
      'Cancellation reason: $reason',
      name: 'teacherSessionCancelledReason',
      desc: 'teacherSessionCancelledReason',
      args: [reason],
    );
  }

  /// `None`
  String get teacherSessionNoReason {
    return Intl.message(
      'None',
      name: 'teacherSessionNoReason',
      desc: 'teacherSessionNoReason',
      args: [],
    );
  }

  /// `This class is archived and is view-only.`
  String get teacherSessionArchived {
    return Intl.message(
      'This class is archived and is view-only.',
      name: 'teacherSessionArchived',
      desc: 'teacherSessionArchived',
      args: [],
    );
  }

  /// `Attendance`
  String get teacherSessionAttendance {
    return Intl.message(
      'Attendance',
      name: 'teacherSessionAttendance',
      desc: 'teacherSessionAttendance',
      args: [],
    );
  }

  /// `Create session to take attendance`
  String get teacherSessionCreateForAttendance {
    return Intl.message(
      'Create session to take attendance',
      name: 'teacherSessionCreateForAttendance',
      desc: 'teacherSessionCreateForAttendance',
      args: [],
    );
  }

  /// `View class and students`
  String get teacherSessionViewClass {
    return Intl.message(
      'View class and students',
      name: 'teacherSessionViewClass',
      desc: 'teacherSessionViewClass',
      args: [],
    );
  }

  /// `Manage session`
  String get teacherSessionManage {
    return Intl.message(
      'Manage session',
      name: 'teacherSessionManage',
      desc: 'teacherSessionManage',
      args: [],
    );
  }

  /// `Edit session`
  String get teacherSessionEdit {
    return Intl.message(
      'Edit session',
      name: 'teacherSessionEdit',
      desc: 'teacherSessionEdit',
      args: [],
    );
  }

  /// `Updating…`
  String get teacherSessionUpdating {
    return Intl.message(
      'Updating…',
      name: 'teacherSessionUpdating',
      desc: 'teacherSessionUpdating',
      args: [],
    );
  }

  /// `View online classroom`
  String get teacherSessionViewLiveRoom {
    return Intl.message(
      'View online classroom',
      name: 'teacherSessionViewLiveRoom',
      desc: 'teacherSessionViewLiveRoom',
      args: [],
    );
  }

  /// `Class online sessions`
  String get teacherSessionClassLiveSessions {
    return Intl.message(
      'Class online sessions',
      name: 'teacherSessionClassLiveSessions',
      desc: 'teacherSessionClassLiveSessions',
      args: [],
    );
  }

  /// `Couldn't update: {error}`
  String teacherSessionUpdateFailed(String error) {
    return Intl.message(
      'Couldn\'t update: $error',
      name: 'teacherSessionUpdateFailed',
      desc: 'teacherSessionUpdateFailed',
      args: [error],
    );
  }

  /// `Present`
  String get teacherAttendancePresent {
    return Intl.message(
      'Present',
      name: 'teacherAttendancePresent',
      desc: 'teacherAttendancePresent',
      args: [],
    );
  }

  /// `Absent`
  String get teacherAttendanceAbsent {
    return Intl.message(
      'Absent',
      name: 'teacherAttendanceAbsent',
      desc: 'teacherAttendanceAbsent',
      args: [],
    );
  }

  /// `Late`
  String get teacherAttendanceLate {
    return Intl.message(
      'Late',
      name: 'teacherAttendanceLate',
      desc: 'teacherAttendanceLate',
      args: [],
    );
  }

  /// `Excused`
  String get teacherAttendanceExcused {
    return Intl.message(
      'Excused',
      name: 'teacherAttendanceExcused',
      desc: 'teacherAttendanceExcused',
      args: [],
    );
  }

  /// `Attendance saved.`
  String get teacherAttendanceSaved {
    return Intl.message(
      'Attendance saved.',
      name: 'teacherAttendanceSaved',
      desc: 'teacherAttendanceSaved',
      args: [],
    );
  }

  /// `Unsaved attendance`
  String get teacherAttendanceUnsavedTitle {
    return Intl.message(
      'Unsaved attendance',
      name: 'teacherAttendanceUnsavedTitle',
      desc: 'teacherAttendanceUnsavedTitle',
      args: [],
    );
  }

  /// `Save attendance before leaving the session?`
  String get teacherAttendanceUnsavedMessage {
    return Intl.message(
      'Save attendance before leaving the session?',
      name: 'teacherAttendanceUnsavedMessage',
      desc: 'teacherAttendanceUnsavedMessage',
      args: [],
    );
  }

  /// `Save and go back`
  String get teacherAttendanceSaveAndBack {
    return Intl.message(
      'Save and go back',
      name: 'teacherAttendanceSaveAndBack',
      desc: 'teacherAttendanceSaveAndBack',
      args: [],
    );
  }

  /// `Overwrite selected attendance?`
  String get teacherAttendanceOverwriteTitle {
    return Intl.message(
      'Overwrite selected attendance?',
      name: 'teacherAttendanceOverwriteTitle',
      desc: 'teacherAttendanceOverwriteTitle',
      args: [],
    );
  }

  /// `Marked statuses will change to Present. Changes are only recorded when you tap Save.`
  String get teacherAttendanceOverwriteMessage {
    return Intl.message(
      'Marked statuses will change to Present. Changes are only recorded when you tap Save.',
      name: 'teacherAttendanceOverwriteMessage',
      desc: 'teacherAttendanceOverwriteMessage',
      args: [],
    );
  }

  /// `Mark all`
  String get teacherAttendanceMarkAll {
    return Intl.message(
      'Mark all',
      name: 'teacherAttendanceMarkAll',
      desc: 'teacherAttendanceMarkAll',
      args: [],
    );
  }

  /// `Note · {name}`
  String teacherAttendanceNoteTitle(String name) {
    return Intl.message(
      'Note · $name',
      name: 'teacherAttendanceNoteTitle',
      desc: 'teacherAttendanceNoteTitle',
      args: [name],
    );
  }

  /// `Attendance note`
  String get teacherAttendanceNoteLabel {
    return Intl.message(
      'Attendance note',
      name: 'teacherAttendanceNoteLabel',
      desc: 'teacherAttendanceNoteLabel',
      args: [],
    );
  }

  /// `Apply`
  String get teacherAttendanceApply {
    return Intl.message(
      'Apply',
      name: 'teacherAttendanceApply',
      desc: 'teacherAttendanceApply',
      args: [],
    );
  }

  /// `Select a status before adding a note.`
  String get teacherAttendanceSelectStatusFirst {
    return Intl.message(
      'Select a status before adding a note.',
      name: 'teacherAttendanceSelectStatusFirst',
      desc: 'teacherAttendanceSelectStatusFirst',
      args: [],
    );
  }

  /// `{students} students · {marked} with status`
  String teacherAttendanceSummary(int students, int marked) {
    return Intl.message(
      '$students students · $marked with status',
      name: 'teacherAttendanceSummary',
      desc: 'teacherAttendanceSummary',
      args: [students, marked],
    );
  }

  /// ` · Unsaved`
  String get teacherAttendanceUnsavedSuffix {
    return Intl.message(
      ' · Unsaved',
      name: 'teacherAttendanceUnsavedSuffix',
      desc: 'teacherAttendanceUnsavedSuffix',
      args: [],
    );
  }

  /// `Search students`
  String get teacherAttendanceSearch {
    return Intl.message(
      'Search students',
      name: 'teacherAttendanceSearch',
      desc: 'teacherAttendanceSearch',
      args: [],
    );
  }

  /// `Mark all present`
  String get teacherAttendanceMarkAllPresent {
    return Intl.message(
      'Mark all present',
      name: 'teacherAttendanceMarkAllPresent',
      desc: 'teacherAttendanceMarkAllPresent',
      args: [],
    );
  }

  /// `Couldn't confirm the save. Your edits are kept.\n{error}`
  String teacherAttendanceSaveUncertain(String error) {
    return Intl.message(
      'Couldn\'t confirm the save. Your edits are kept.\n$error',
      name: 'teacherAttendanceSaveUncertain',
      desc: 'teacherAttendanceSaveUncertain',
      args: [error],
    );
  }

  /// `This class has no students yet.`
  String get teacherAttendanceNoStudents {
    return Intl.message(
      'This class has no students yet.',
      name: 'teacherAttendanceNoStudents',
      desc: 'teacherAttendanceNoStudents',
      args: [],
    );
  }

  /// `Student`
  String get teacherStudentFallback {
    return Intl.message(
      'Student',
      name: 'teacherStudentFallback',
      desc: 'teacherStudentFallback',
      args: [],
    );
  }

  /// `Add note`
  String get teacherAttendanceAddNote {
    return Intl.message(
      'Add note',
      name: 'teacherAttendanceAddNote',
      desc: 'teacherAttendanceAddNote',
      args: [],
    );
  }

  /// `Not marked`
  String get teacherAttendanceNotMarked {
    return Intl.message(
      'Not marked',
      name: 'teacherAttendanceNotMarked',
      desc: 'teacherAttendanceNotMarked',
      args: [],
    );
  }

  /// `Save attendance`
  String get teacherAttendanceSave {
    return Intl.message(
      'Save attendance',
      name: 'teacherAttendanceSave',
      desc: 'teacherAttendanceSave',
      args: [],
    );
  }

  /// `Your child's learning`
  String get parentLearningTitle {
    return Intl.message(
      'Your child\'s learning',
      name: 'parentLearningTitle',
      desc: 'Learning header title',
      args: [],
    );
  }

  /// `{count} new comments this week`
  String parentLearningNewInsights(int count) {
    return Intl.message(
      '$count new comments this week',
      name: 'parentLearningNewInsights',
      desc: 'New insights count',
      args: [count],
    );
  }

  /// `No homework to submit`
  String get parentLearningNoPendingHomework {
    return Intl.message(
      'No homework to submit',
      name: 'parentLearningNoPendingHomework',
      desc: 'No pending homework',
      args: [],
    );
  }

  /// `{count} nearly overdue`
  String parentLearningOverdueSoon(int count) {
    return Intl.message(
      '$count nearly overdue',
      name: 'parentLearningOverdueSoon',
      desc: 'Overdue soon count',
      args: [count],
    );
  }

  /// `No course progress yet`
  String get parentLearningNoCourseProgress {
    return Intl.message(
      'No course progress yet',
      name: 'parentLearningNoCourseProgress',
      desc: 'No course progress',
      args: [],
    );
  }

  /// `No new suggested topics`
  String get parentLearningNoSuggestedTopic {
    return Intl.message(
      'No new suggested topics',
      name: 'parentLearningNoSuggestedTopic',
      desc: 'No suggested topic',
      args: [],
    );
  }

  /// `Learning progress`
  String get parentProgressTitle {
    return Intl.message(
      'Learning progress',
      name: 'parentProgressTitle',
      desc: 'Progress screen title',
      args: [],
    );
  }

  /// `No courses yet`
  String get parentProgressNoCourses {
    return Intl.message(
      'No courses yet',
      name: 'parentProgressNoCourses',
      desc: 'Progress empty title',
      args: [],
    );
  }

  /// `{name} isn't tracking any courses yet.`
  String parentProgressNoCoursesBody(String name) {
    return Intl.message(
      '$name isn\'t tracking any courses yet.',
      name: 'parentProgressNoCoursesBody',
      desc: 'Progress empty body',
      args: [name],
    );
  }

  /// `Based on learning skill analysis`
  String get parentRecommendedSkillSubtitle {
    return Intl.message(
      'Based on learning skill analysis',
      name: 'parentRecommendedSkillSubtitle',
      desc: 'Recommended subtitle',
      args: [],
    );
  }

  /// `No overdue homework`
  String get parentHomeworkNoOverdue {
    return Intl.message(
      'No overdue homework',
      name: 'parentHomeworkNoOverdue',
      desc: 'All clear title',
      args: [],
    );
  }

  /// `{name} is finishing homework on time. Great job!`
  String parentHomeworkAllClearBody(String name) {
    return Intl.message(
      '$name is finishing homework on time. Great job!',
      name: 'parentHomeworkAllClearBody',
      desc: 'All clear body',
      args: [name],
    );
  }

  /// `Quiz score: {score}`
  String parentClassQuizScore(String score) {
    return Intl.message(
      'Quiz score: $score',
      name: 'parentClassQuizScore',
      desc: 'Lesson subtitle part',
      args: [score],
    );
  }

  /// `Replay video available`
  String get parentClassHasRecording {
    return Intl.message(
      'Replay video available',
      name: 'parentClassHasRecording',
      desc: 'Lesson subtitle part',
      args: [],
    );
  }

  /// `Draft`
  String get teacherContestStatusDraft {
    return Intl.message(
      'Draft',
      name: 'teacherContestStatusDraft',
      desc: 'teacherContestStatusDraft',
      args: [],
    );
  }

  /// `Under review`
  String get teacherContestStatusPendingReview {
    return Intl.message(
      'Under review',
      name: 'teacherContestStatusPendingReview',
      desc: 'teacherContestStatusPendingReview',
      args: [],
    );
  }

  /// `Published`
  String get teacherContestStatusPublished {
    return Intl.message(
      'Published',
      name: 'teacherContestStatusPublished',
      desc: 'teacherContestStatusPublished',
      args: [],
    );
  }

  /// `Needs changes`
  String get teacherContestStatusRejected {
    return Intl.message(
      'Needs changes',
      name: 'teacherContestStatusRejected',
      desc: 'teacherContestStatusRejected',
      args: [],
    );
  }

  /// `Cancelled`
  String get teacherContestStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'teacherContestStatusCancelled',
      desc: 'teacherContestStatusCancelled',
      args: [],
    );
  }

  /// `Teaching tools`
  String get teacherAdvancedTitle {
    return Intl.message(
      'Teaching tools',
      name: 'teacherAdvancedTitle',
      desc: 'teacherAdvancedTitle',
      args: [],
    );
  }

  /// `Choose tools for your sessions and content.`
  String get teacherAdvancedIntro {
    return Intl.message(
      'Choose tools for your sessions and content.',
      name: 'teacherAdvancedIntro',
      desc: 'teacherAdvancedIntro',
      args: [],
    );
  }

  /// `Tools for the class you're viewing.`
  String get teacherAdvancedIntroClass {
    return Intl.message(
      'Tools for the class you\'re viewing.',
      name: 'teacherAdvancedIntroClass',
      desc: 'teacherAdvancedIntroClass',
      args: [],
    );
  }

  /// `Teaching and communication`
  String get teacherAdvancedTeachingSection {
    return Intl.message(
      'Teaching and communication',
      name: 'teacherAdvancedTeachingSection',
      desc: 'teacherAdvancedTeachingSection',
      args: [],
    );
  }

  /// `Online classroom`
  String get teacherAdvancedLiveTitle {
    return Intl.message(
      'Online classroom',
      name: 'teacherAdvancedLiveTitle',
      desc: 'teacherAdvancedLiveTitle',
      args: [],
    );
  }

  /// `Live schedule and classrooms`
  String get teacherAdvancedLiveSubtitle {
    return Intl.message(
      'Live schedule and classrooms',
      name: 'teacherAdvancedLiveSubtitle',
      desc: 'teacherAdvancedLiveSubtitle',
      args: [],
    );
  }

  /// `Messages`
  String get teacherAdvancedMessagesTitle {
    return Intl.message(
      'Messages',
      name: 'teacherAdvancedMessagesTitle',
      desc: 'teacherAdvancedMessagesTitle',
      args: [],
    );
  }

  /// `Chat with students`
  String get teacherAdvancedMessagesSubtitle {
    return Intl.message(
      'Chat with students',
      name: 'teacherAdvancedMessagesSubtitle',
      desc: 'teacherAdvancedMessagesSubtitle',
      args: [],
    );
  }

  /// `Discussions & Q&A`
  String get teacherAdvancedDiscussionsTitle {
    return Intl.message(
      'Discussions & Q&A',
      name: 'teacherAdvancedDiscussionsTitle',
      desc: 'teacherAdvancedDiscussionsTitle',
      args: [],
    );
  }

  /// `Questions and learning discussions`
  String get teacherAdvancedDiscussionsSubtitle {
    return Intl.message(
      'Questions and learning discussions',
      name: 'teacherAdvancedDiscussionsSubtitle',
      desc: 'teacherAdvancedDiscussionsSubtitle',
      args: [],
    );
  }

  /// `Personal materials`
  String get teacherAdvancedMaterialsSection {
    return Intl.message(
      'Personal materials',
      name: 'teacherAdvancedMaterialsSection',
      desc: 'teacherAdvancedMaterialsSection',
      args: [],
    );
  }

  /// `Lecture videos`
  String get teacherAdvancedVideoTitle {
    return Intl.message(
      'Lecture videos',
      name: 'teacherAdvancedVideoTitle',
      desc: 'teacherAdvancedVideoTitle',
      args: [],
    );
  }

  /// `Upload videos and resume unfinished sessions`
  String get teacherAdvancedVideoSubtitle {
    return Intl.message(
      'Upload videos and resume unfinished sessions',
      name: 'teacherAdvancedVideoSubtitle',
      desc: 'teacherAdvancedVideoSubtitle',
      args: [],
    );
  }

  /// `My contests`
  String get teacherAdvancedContestsTitle {
    return Intl.message(
      'My contests',
      name: 'teacherAdvancedContestsTitle',
      desc: 'teacherAdvancedContestsTitle',
      args: [],
    );
  }

  /// `Create contests from question sets and submit for review`
  String get teacherAdvancedContestsSubtitle {
    return Intl.message(
      'Create contests from question sets and submit for review',
      name: 'teacherAdvancedContestsSubtitle',
      desc: 'teacherAdvancedContestsSubtitle',
      args: [],
    );
  }

  /// `Create contest`
  String get teacherContestsCreate {
    return Intl.message(
      'Create contest',
      name: 'teacherContestsCreate',
      desc: 'teacherContestsCreate',
      args: [],
    );
  }

  /// `No contests yet. Create one from your question sets.`
  String get teacherContestsEmpty {
    return Intl.message(
      'No contests yet. Create one from your question sets.',
      name: 'teacherContestsEmpty',
      desc: 'teacherContestsEmpty',
      args: [],
    );
  }

  /// `{status} · {count, plural, =1{1 participant} other{{count} participants}}`
  String teacherContestsSubtitle(String status, int count) {
    return Intl.message(
      '$status · ${Intl.plural(count, one: '1 participant', other: '$count participants')}',
      name: 'teacherContestsSubtitle',
      desc: 'teacherContestsSubtitle',
      args: [status, count],
    );
  }

  /// `Previous`
  String get teacherPrevious {
    return Intl.message(
      'Previous',
      name: 'teacherPrevious',
      desc: 'teacherPrevious',
      args: [],
    );
  }

  /// `Next`
  String get teacherNext {
    return Intl.message(
      'Next',
      name: 'teacherNext',
      desc: 'teacherNext',
      args: [],
    );
  }

  /// `Page {page}`
  String teacherPage(String page) {
    return Intl.message(
      'Page $page',
      name: 'teacherPage',
      desc: 'teacherPage',
      args: [page],
    );
  }

  /// `New message`
  String get teacherMessagesNew {
    return Intl.message(
      'New message',
      name: 'teacherMessagesNew',
      desc: 'teacherMessagesNew',
      args: [],
    );
  }

  /// `Start a conversation`
  String get teacherMessagesEmptyTitle {
    return Intl.message(
      'Start a conversation',
      name: 'teacherMessagesEmptyTitle',
      desc: 'teacherMessagesEmptyTitle',
      args: [],
    );
  }

  /// `Choose a student in a class or course to discuss lessons.`
  String get teacherMessagesEmptyMessage {
    return Intl.message(
      'Choose a student in a class or course to discuss lessons.',
      name: 'teacherMessagesEmptyMessage',
      desc: 'teacherMessagesEmptyMessage',
      args: [],
    );
  }

  /// `Choose student`
  String get teacherMessagesChooseStudent {
    return Intl.message(
      'Choose student',
      name: 'teacherMessagesChooseStudent',
      desc: 'teacherMessagesChooseStudent',
      args: [],
    );
  }

  /// `Conversation`
  String get teacherMessagesConversation {
    return Intl.message(
      'Conversation',
      name: 'teacherMessagesConversation',
      desc: 'teacherMessagesConversation',
      args: [],
    );
  }

  /// `No messages yet`
  String get teacherMessagesNoMessages {
    return Intl.message(
      'No messages yet',
      name: 'teacherMessagesNoMessages',
      desc: 'teacherMessagesNoMessages',
      args: [],
    );
  }

  /// `Delete draft?`
  String get teacherContestDeleteTitle {
    return Intl.message(
      'Delete draft?',
      name: 'teacherContestDeleteTitle',
      desc: 'teacherContestDeleteTitle',
      args: [],
    );
  }

  /// `Submit contest for review?`
  String get teacherContestSubmitTitle {
    return Intl.message(
      'Submit contest for review?',
      name: 'teacherContestSubmitTitle',
      desc: 'teacherContestSubmitTitle',
      args: [],
    );
  }

  /// `This contest will be deleted.`
  String get teacherContestDeleteMessage {
    return Intl.message(
      'This contest will be deleted.',
      name: 'teacherContestDeleteMessage',
      desc: 'teacherContestDeleteMessage',
      args: [],
    );
  }

  /// `After submitting, the content will be locked during review.`
  String get teacherContestSubmitMessage {
    return Intl.message(
      'After submitting, the content will be locked during review.',
      name: 'teacherContestSubmitMessage',
      desc: 'teacherContestSubmitMessage',
      args: [],
    );
  }

  /// `Contest details`
  String get teacherContestDetailTitle {
    return Intl.message(
      'Contest details',
      name: 'teacherContestDetailTitle',
      desc: 'teacherContestDetailTitle',
      args: [],
    );
  }

  /// `{questions} questions · {minutes} minutes`
  String teacherContestQuestionsDuration(String questions, String minutes) {
    return Intl.message(
      '$questions questions · $minutes minutes',
      name: 'teacherContestQuestionsDuration',
      desc: 'teacherContestQuestionsDuration',
      args: [questions, minutes],
    );
  }

  /// `Start: {time}`
  String teacherContestStart(String time) {
    return Intl.message(
      'Start: $time',
      name: 'teacherContestStart',
      desc: 'teacherContestStart',
      args: [time],
    );
  }

  /// `End: {time}`
  String teacherContestEnd(String time) {
    return Intl.message(
      'End: $time',
      name: 'teacherContestEnd',
      desc: 'teacherContestEnd',
      args: [time],
    );
  }

  /// `Changes needed: {reason}`
  String teacherContestRejectReason(String reason) {
    return Intl.message(
      'Changes needed: $reason',
      name: 'teacherContestRejectReason',
      desc: 'teacherContestRejectReason',
      args: [reason],
    );
  }

  /// `Submit for review`
  String get teacherContestSubmit {
    return Intl.message(
      'Submit for review',
      name: 'teacherContestSubmit',
      desc: 'teacherContestSubmit',
      args: [],
    );
  }

  /// `Delete draft`
  String get teacherContestDeleteDraft {
    return Intl.message(
      'Delete draft',
      name: 'teacherContestDeleteDraft',
      desc: 'teacherContestDeleteDraft',
      args: [],
    );
  }

  /// `Participants`
  String get teacherContestParticipants {
    return Intl.message(
      'Participants',
      name: 'teacherContestParticipants',
      desc: 'teacherContestParticipants',
      args: [],
    );
  }

  /// `No participants yet.`
  String get teacherContestNoParticipants {
    return Intl.message(
      'No participants yet.',
      name: 'teacherContestNoParticipants',
      desc: 'teacherContestNoParticipants',
      args: [],
    );
  }

  /// `No score yet`
  String get teacherContestNoScore {
    return Intl.message(
      'No score yet',
      name: 'teacherContestNoScore',
      desc: 'teacherContestNoScore',
      args: [],
    );
  }

  /// `{score} points`
  String teacherContestScore(String score) {
    return Intl.message(
      '$score points',
      name: 'teacherContestScore',
      desc: 'teacherContestScore',
      args: [score],
    );
  }

  /// `Choose a question set and a time window long enough for the duration.`
  String get teacherContestEditorTimeInvalid {
    return Intl.message(
      'Choose a question set and a time window long enough for the duration.',
      name: 'teacherContestEditorTimeInvalid',
      desc: 'teacherContestEditorTimeInvalid',
      args: [],
    );
  }

  /// `Edit contest`
  String get teacherContestEditTitle {
    return Intl.message(
      'Edit contest',
      name: 'teacherContestEditTitle',
      desc: 'teacherContestEditTitle',
      args: [],
    );
  }

  /// `Contest name`
  String get teacherContestNameLabel {
    return Intl.message(
      'Contest name',
      name: 'teacherContestNameLabel',
      desc: 'teacherContestNameLabel',
      args: [],
    );
  }

  /// `Enter at least 2 characters`
  String get teacherMinTwoChars {
    return Intl.message(
      'Enter at least 2 characters',
      name: 'teacherMinTwoChars',
      desc: 'teacherMinTwoChars',
      args: [],
    );
  }

  /// `Description`
  String get teacherContestDescriptionLabel {
    return Intl.message(
      'Description',
      name: 'teacherContestDescriptionLabel',
      desc: 'teacherContestDescriptionLabel',
      args: [],
    );
  }

  /// `Your question set`
  String get teacherContestQuizLabel {
    return Intl.message(
      'Your question set',
      name: 'teacherContestQuizLabel',
      desc: 'teacherContestQuizLabel',
      args: [],
    );
  }

  /// `{title} ({count} questions)`
  String teacherContestQuizOption(String title, String count) {
    return Intl.message(
      '$title ($count questions)',
      name: 'teacherContestQuizOption',
      desc: 'teacherContestQuizOption',
      args: [title, count],
    );
  }

  /// `Duration (minutes)`
  String get teacherContestDurationLabel {
    return Intl.message(
      'Duration (minutes)',
      name: 'teacherContestDurationLabel',
      desc: 'teacherContestDurationLabel',
      args: [],
    );
  }

  /// `1 to 600 minutes`
  String get teacherContestDurationRange {
    return Intl.message(
      '1 to 600 minutes',
      name: 'teacherContestDurationRange',
      desc: 'teacherContestDurationRange',
      args: [],
    );
  }

  /// `Max participants (0: unlimited)`
  String get teacherContestCapacityLabel {
    return Intl.message(
      'Max participants (0: unlimited)',
      name: 'teacherContestCapacityLabel',
      desc: 'teacherContestCapacityLabel',
      args: [],
    );
  }

  /// `0 to 100,000`
  String get teacherContestCapacityRange {
    return Intl.message(
      '0 to 100,000',
      name: 'teacherContestCapacityRange',
      desc: 'teacherContestCapacityRange',
      args: [],
    );
  }

  /// `Show publicly`
  String get teacherContestPublic {
    return Intl.message(
      'Show publicly',
      name: 'teacherContestPublic',
      desc: 'teacherContestPublic',
      args: [],
    );
  }

  /// `Save draft`
  String get teacherContestSaveDraft {
    return Intl.message(
      'Save draft',
      name: 'teacherContestSaveDraft',
      desc: 'teacherContestSaveDraft',
      args: [],
    );
  }

  /// `Unable to load attempt details`
  String get studentQuizResultReviewLoadFailed {
    return Intl.message(
      'Unable to load attempt details',
      name: 'studentQuizResultReviewLoadFailed',
      desc: 'Student UI: Unable to load attempt details',
      args: [],
    );
  }

  /// `An error occurred while loading the attempt`
  String get studentQuizResultReviewError {
    return Intl.message(
      'An error occurred while loading the attempt',
      name: 'studentQuizResultReviewError',
      desc: 'Student UI: An error occurred while loading the attempt',
      args: [],
    );
  }

  /// `Academic transcript snapshot created for sharing!`
  String get studentQuizResultShareSnack {
    return Intl.message(
      'Academic transcript snapshot created for sharing!',
      name: 'studentQuizResultShareSnack',
      desc: 'Student UI: Academic transcript snapshot created for sharing!',
      args: [],
    );
  }

  /// `Quiz result`
  String get studentQuizResultTitle {
    return Intl.message(
      'Quiz result',
      name: 'studentQuizResultTitle',
      desc: 'Student UI: Quiz result',
      args: [],
    );
  }

  /// `Share achievement`
  String get studentQuizResultShareTooltip {
    return Intl.message(
      'Share achievement',
      name: 'studentQuizResultShareTooltip',
      desc: 'Student UI: Share achievement',
      args: [],
    );
  }

  /// `DETAILED ATTEMPT ANALYSIS`
  String get studentQuizResultAnalysisLabel {
    return Intl.message(
      'DETAILED ATTEMPT ANALYSIS',
      name: 'studentQuizResultAnalysisLabel',
      desc: 'Student UI: DETAILED ATTEMPT ANALYSIS',
      args: [],
    );
  }

  /// `Retake quiz`
  String get studentQuizResultRetake {
    return Intl.message(
      'Retake quiz',
      name: 'studentQuizResultRetake',
      desc: 'Student UI: Retake quiz',
      args: [],
    );
  }

  /// `Back to lesson`
  String get studentQuizResultBackToLesson {
    return Intl.message(
      'Back to lesson',
      name: 'studentQuizResultBackToLesson',
      desc: 'Student UI: Back to lesson',
      args: [],
    );
  }

  /// `No correct answers`
  String get studentQuizResultEmptyCorrect {
    return Intl.message(
      'No correct answers',
      name: 'studentQuizResultEmptyCorrect',
      desc: 'Student UI: No correct answers',
      args: [],
    );
  }

  /// `Great! You didn't get any question wrong 🎉`
  String get studentQuizResultEmptyWrong {
    return Intl.message(
      'Great! You didn\'t get any question wrong 🎉',
      name: 'studentQuizResultEmptyWrong',
      desc: 'Student UI: Great! You didn\'t get any question wrong 🎉',
      args: [],
    );
  }

  /// `No questions in the list`
  String get studentQuizResultEmptyAll {
    return Intl.message(
      'No questions in the list',
      name: 'studentQuizResultEmptyAll',
      desc: 'Student UI: No questions in the list',
      args: [],
    );
  }

  /// `Excellent! All done`
  String get studentExerciseAllDone {
    return Intl.message(
      'Excellent! All done',
      name: 'studentExerciseAllDone',
      desc: 'Student UI: Excellent! All done',
      args: [],
    );
  }

  /// `Exercise progress`
  String get studentExerciseProgress {
    return Intl.message(
      'Exercise progress',
      name: 'studentExerciseProgress',
      desc: 'Student UI: Exercise progress',
      args: [],
    );
  }

  /// `Exercises ({count})`
  String studentExerciseListTitle(int count) {
    return Intl.message(
      'Exercises ($count)',
      name: 'studentExerciseListTitle',
      desc: 'Student UI: Exercises ({count})',
      args: [count],
    );
  }

  /// `Minimum 70% to pass`
  String get studentExercisePassHint {
    return Intl.message(
      'Minimum 70% to pass',
      name: 'studentExercisePassHint',
      desc: 'Student UI: Minimum 70% to pass',
      args: [],
    );
  }

  /// `EX {index}`
  String studentExerciseIndexLabel(String index) {
    return Intl.message(
      'EX $index',
      name: 'studentExerciseIndexLabel',
      desc: 'Student UI: EX {index}',
      args: [index],
    );
  }

  /// `Not attempted`
  String get studentQuizNotAttempted {
    return Intl.message(
      'Not attempted',
      name: 'studentQuizNotAttempted',
      desc: 'Student UI: Not attempted',
      args: [],
    );
  }

  /// `Course introduction`
  String get studentCourseIntroTitle {
    return Intl.message(
      'Course introduction',
      name: 'studentCourseIntroTitle',
      desc: 'Student UI: Course introduction',
      args: [],
    );
  }

  /// `This course helps you master essential knowledge and skills.`
  String get studentCourseIntroFallback {
    return Intl.message(
      'This course helps you master essential knowledge and skills.',
      name: 'studentCourseIntroFallback',
      desc:
          'Student UI: This course helps you master essential knowledge and skills.',
      args: [],
    );
  }

  /// `Lessons`
  String get studentCourseStatLessons {
    return Intl.message(
      'Lessons',
      name: 'studentCourseStatLessons',
      desc: 'Student UI: Lessons',
      args: [],
    );
  }

  /// `Level`
  String get studentCourseStatLevel {
    return Intl.message(
      'Level',
      name: 'studentCourseStatLevel',
      desc: 'Student UI: Level',
      args: [],
    );
  }

  /// `Yes`
  String get studentCourseStatCertificateYes {
    return Intl.message(
      'Yes',
      name: 'studentCourseStatCertificateYes',
      desc: 'Student UI: Yes',
      args: [],
    );
  }

  /// `What you'll learn`
  String get studentCourseObjectivesTitle {
    return Intl.message(
      'What you\'ll learn',
      name: 'studentCourseObjectivesTitle',
      desc: 'Student UI: What you\'ll learn',
      args: [],
    );
  }

  /// `Course content`
  String get studentCourseContentTitle {
    return Intl.message(
      'Course content',
      name: 'studentCourseContentTitle',
      desc: 'Student UI: Course content',
      args: [],
    );
  }

  /// `EXCELLENTLY COMPLETED`
  String get studentCourseCompletedBadge {
    return Intl.message(
      'EXCELLENTLY COMPLETED',
      name: 'studentCourseCompletedBadge',
      desc: 'Student UI: EXCELLENTLY COMPLETED',
      args: [],
    );
  }

  /// `Course completion certificate`
  String get studentCourseCertificateTitle {
    return Intl.message(
      'Course completion certificate',
      name: 'studentCourseCertificateTitle',
      desc: 'Student UI: Course completion certificate',
      args: [],
    );
  }

  /// `You've completed every lesson and are eligible for the completion certificate.`
  String get studentCourseCertificateDesc {
    return Intl.message(
      'You\'ve completed every lesson and are eligible for the completion certificate.',
      name: 'studentCourseCertificateDesc',
      desc:
          'Student UI: You\'ve completed every lesson and are eligible for the completion certificate.',
      args: [],
    );
  }

  /// `{sections, plural, =1{1 section} other{{sections} sections}} • {lessons, plural, =1{1 lesson} other{{lessons} lessons}}`
  String studentCourseContentSummary(int lessons, int sections) {
    return Intl.message(
      '${Intl.plural(sections, one: '1 section', other: '$sections sections')} • ${Intl.plural(lessons, one: '1 lesson', other: '$lessons lessons')}',
      name: 'studentCourseContentSummary',
      desc: 'Student UI: {sections} sections • {lessons} lessons',
      args: [lessons, sections],
    );
  }

  /// `Collapse all`
  String get studentCourseCollapseAll {
    return Intl.message(
      'Collapse all',
      name: 'studentCourseCollapseAll',
      desc: 'Student UI: Collapse all',
      args: [],
    );
  }

  /// `Completed`
  String get studentCourseDone {
    return Intl.message(
      'Completed',
      name: 'studentCourseDone',
      desc: 'Student UI: Completed',
      args: [],
    );
  }

  /// `{done}/{total} lessons`
  String studentLessonsProgressShort(int done, int total) {
    return Intl.message(
      '$done/$total lessons',
      name: 'studentLessonsProgressShort',
      desc: 'Student UI: {done}/{total} lessons',
      args: [done, total],
    );
  }

  /// `{category} • {instructor}`
  String studentCourseCategoryInstructor(String category, String instructor) {
    return Intl.message(
      '$category • $instructor',
      name: 'studentCourseCategoryInstructor',
      desc: 'Student UI: {category} • {instructor}',
      args: [category, instructor],
    );
  }

  /// `Section {index}: {title}`
  String studentSectionTitle(int index, String title) {
    return Intl.message(
      'Section $index: $title',
      name: 'studentSectionTitle',
      desc: 'Student UI: Session {index}: {title}',
      args: [index, title],
    );
  }

  /// `{lessons, plural, =1{1 lesson} other{{lessons} lessons}} • {minutes} min`
  String studentSectionSummary(int lessons, int minutes) {
    return Intl.message(
      '${Intl.plural(lessons, one: '1 lesson', other: '$lessons lessons')} • $minutes min',
      name: 'studentSectionSummary',
      desc: 'Student UI: {lessons} lessons • {minutes} min',
      args: [lessons, minutes],
    );
  }

  /// `Lesson {index}. {title}`
  String studentLessonIndexedTitle(int index, String title) {
    return Intl.message(
      'Lesson $index. $title',
      name: 'studentLessonIndexedTitle',
      desc: 'Student UI: Lesson {index}. {title}',
      args: [index, title],
    );
  }

  /// `{count, plural, =1{1 sub-lesson} other{{count} sub-lessons}}`
  String studentLessonSubContents(int count) {
    return Intl.plural(
      count,
      one: '1 sub-lesson',
      other: '$count sub-lessons',
      name: 'studentLessonSubContents',
      desc: 'Student UI: {count} sub-lessons',
      args: [count],
    );
  }

  /// `{count} min`
  String studentMinutes(int count) {
    return Intl.message(
      '$count min',
      name: 'studentMinutes',
      desc: 'Student UI: {count} min',
      args: [count],
    );
  }

  /// `Session {number}`
  String studentSessionNumber(int number) {
    return Intl.message(
      'Session $number',
      name: 'studentSessionNumber',
      desc: 'Student UI: Session {number}',
      args: [number],
    );
  }

  /// `Studying`
  String get studentLessonItemCurrent {
    return Intl.message(
      'Studying',
      name: 'studentLessonItemCurrent',
      desc: 'Student UI: Studying',
      args: [],
    );
  }

  /// `Correct`
  String get studentQuizReviewCorrect {
    return Intl.message(
      'Correct',
      name: 'studentQuizReviewCorrect',
      desc: 'Student UI: Correct',
      args: [],
    );
  }

  /// `Incorrect`
  String get studentQuizReviewIncorrect {
    return Intl.message(
      'Incorrect',
      name: 'studentQuizReviewIncorrect',
      desc: 'Student UI: Incorrect',
      args: [],
    );
  }

  /// `Question {index}`
  String studentQuizQuestionIndex(int index) {
    return Intl.message(
      'Question $index',
      name: 'studentQuizQuestionIndex',
      desc: 'Student UI: Question {index}',
      args: [index],
    );
  }

  /// `Multi-select`
  String get studentQuizMultiSelectTag {
    return Intl.message(
      'Multi-select',
      name: 'studentQuizMultiSelectTag',
      desc: 'Student UI: Multi-select',
      args: [],
    );
  }

  /// `• Question with more than one correct answer`
  String get studentQuizMultiSelectNote {
    return Intl.message(
      '• Question with more than one correct answer',
      name: 'studentQuizMultiSelectNote',
      desc: 'Student UI: • Question with more than one correct answer',
      args: [],
    );
  }

  /// `You chose correctly`
  String get studentQuizReviewYouChoseCorrect {
    return Intl.message(
      'You chose correctly',
      name: 'studentQuizReviewYouChoseCorrect',
      desc: 'Student UI: You chose correctly',
      args: [],
    );
  }

  /// `Correct answer (Not chosen)`
  String get studentQuizReviewCorrectNotChosen {
    return Intl.message(
      'Correct answer (Not chosen)',
      name: 'studentQuizReviewCorrectNotChosen',
      desc: 'Student UI: Correct answer (Not chosen)',
      args: [],
    );
  }

  /// `Correct answer`
  String get studentQuizReviewCorrectAnswer {
    return Intl.message(
      'Correct answer',
      name: 'studentQuizReviewCorrectAnswer',
      desc: 'Student UI: Correct answer',
      args: [],
    );
  }

  /// `(Your choice)`
  String get studentQuizReviewYouChose {
    return Intl.message(
      '(Your choice)',
      name: 'studentQuizReviewYouChose',
      desc: 'Student UI: (Your choice)',
      args: [],
    );
  }

  /// `Explanation`
  String get studentQuizReviewExplanation {
    return Intl.message(
      'Explanation',
      name: 'studentQuizReviewExplanation',
      desc: 'Student UI: Explanation',
      args: [],
    );
  }

  /// `★ CERTIFIED EXCELLENT ★`
  String get studentQuizStampMastery {
    return Intl.message(
      '★ CERTIFIED EXCELLENT ★',
      name: 'studentQuizStampMastery',
      desc: 'Student UI: ★ CERTIFIED EXCELLENT ★',
      args: [],
    );
  }

  /// `✓ MEETS THE STANDARD`
  String get studentQuizStampPassed {
    return Intl.message(
      '✓ MEETS THE STANDARD',
      name: 'studentQuizStampPassed',
      desc: 'Student UI: ✓ MEETS THE STANDARD',
      args: [],
    );
  }

  /// `⚑ NEEDS MORE STUDY`
  String get studentQuizStampNeedsWork {
    return Intl.message(
      '⚑ NEEDS MORE STUDY',
      name: 'studentQuizStampNeedsWork',
      desc: 'Student UI: ⚑ NEEDS MORE STUDY',
      args: [],
    );
  }

  /// `A perfect 100%! Flawless mastery`
  String get studentQuizFeedbackPerfectTitle {
    return Intl.message(
      'A perfect 100%! Flawless mastery',
      name: 'studentQuizFeedbackPerfectTitle',
      desc: 'Student UI: A perfect 100%! Flawless mastery',
      args: [],
    );
  }

  /// `You've fully mastered all the in-depth knowledge of this module.`
  String get studentQuizFeedbackPerfectDesc {
    return Intl.message(
      'You\'ve fully mastered all the in-depth knowledge of this module.',
      name: 'studentQuizFeedbackPerfectDesc',
      desc:
          'Student UI: You\'ve fully mastered all the in-depth knowledge of this module.',
      args: [],
    );
  }

  /// `Excellent! Very solid knowledge`
  String get studentQuizFeedbackExcellentTitle {
    return Intl.message(
      'Excellent! Very solid knowledge',
      name: 'studentQuizFeedbackExcellentTitle',
      desc: 'Student UI: Excellent! Very solid knowledge',
      args: [],
    );
  }

  /// `You show outstanding academic thinking and are ready for the next lesson.`
  String get studentQuizFeedbackExcellentDesc {
    return Intl.message(
      'You show outstanding academic thinking and are ready for the next lesson.',
      name: 'studentQuizFeedbackExcellentDesc',
      desc:
          'Student UI: You show outstanding academic thinking and are ready for the next lesson.',
      args: [],
    );
  }

  /// `Congratulations, you passed! 👏`
  String get studentQuizFeedbackPassedTitle {
    return Intl.message(
      'Congratulations, you passed! 👏',
      name: 'studentQuizFeedbackPassedTitle',
      desc: 'Student UI: Congratulations, you passed! 👏',
      args: [],
    );
  }

  /// `You've met the academic standard for this lesson's fundamentals.`
  String get studentQuizFeedbackPassedDesc {
    return Intl.message(
      'You\'ve met the academic standard for this lesson\'s fundamentals.',
      name: 'studentQuizFeedbackPassedDesc',
      desc:
          'Student UI: You\'ve met the academic standard for this lesson\'s fundamentals.',
      args: [],
    );
  }

  /// `Just a little more effort!`
  String get studentQuizFeedbackAlmostTitle {
    return Intl.message(
      'Just a little more effort!',
      name: 'studentQuizFeedbackAlmostTitle',
      desc: 'Student UI: Just a little more effort!',
      args: [],
    );
  }

  /// `You're just short of 70%. Review the wrong answers and try again.`
  String get studentQuizFeedbackAlmostDesc {
    return Intl.message(
      'You\'re just short of 70%. Review the wrong answers and try again.',
      name: 'studentQuizFeedbackAlmostDesc',
      desc:
          'Student UI: You\'re just short of 70%. Review the wrong answers and try again.',
      args: [],
    );
  }

  /// `Below the academic requirement`
  String get studentQuizFeedbackFailedTitle {
    return Intl.message(
      'Below the academic requirement',
      name: 'studentQuizFeedbackFailedTitle',
      desc: 'Student UI: Below the academic requirement',
      args: [],
    );
  }

  /// `Take a few minutes to review the lecture before retaking.`
  String get studentQuizFeedbackFailedDesc {
    return Intl.message(
      'Take a few minutes to review the lecture before retaking.',
      name: 'studentQuizFeedbackFailedDesc',
      desc:
          'Student UI: Take a few minutes to review the lecture before retaking.',
      args: [],
    );
  }

  /// `Pass rate: {percent}%`
  String studentQuizPassRate(int percent) {
    return Intl.message(
      'Pass rate: $percent%',
      name: 'studentQuizPassRate',
      desc: 'Student UI: Pass rate: {percent}%',
      args: [percent],
    );
  }

  /// `Passing (≥{percent}%)`
  String studentQuizBenchmarkLabel(int percent) {
    return Intl.message(
      'Passing (≥$percent%)',
      name: 'studentQuizBenchmarkLabel',
      desc: 'Student UI: Passing (≥{percent}%)',
      args: [percent],
    );
  }

  /// `+{percent}% above standard`
  String studentQuizBenchmarkAbove(int percent) {
    return Intl.message(
      '+$percent% above standard',
      name: 'studentQuizBenchmarkAbove',
      desc: 'Student UI: +{percent}% above standard',
      args: [percent],
    );
  }

  /// `{percent}% short`
  String studentQuizBenchmarkBelow(int percent) {
    return Intl.message(
      '$percent% short',
      name: 'studentQuizBenchmarkBelow',
      desc: 'Student UI: {percent}% short',
      args: [percent],
    );
  }

  /// `NEXT LESSON UNLOCKED`
  String get studentQuizNextUnlocked {
    return Intl.message(
      'NEXT LESSON UNLOCKED',
      name: 'studentQuizNextUnlocked',
      desc: 'Student UI: NEXT LESSON UNLOCKED',
      args: [],
    );
  }

  /// `Ready to move on to the next lesson in your path`
  String get studentQuizNextUnlockedDesc {
    return Intl.message(
      'Ready to move on to the next lesson in your path',
      name: 'studentQuizNextUnlockedDesc',
      desc: 'Student UI: Ready to move on to the next lesson in your path',
      args: [],
    );
  }

  /// `NEXT LESSON LOCKED (NEED ≥ 70%)`
  String get studentQuizNextLocked {
    return Intl.message(
      'NEXT LESSON LOCKED (NEED ≥ 70%)',
      name: 'studentQuizNextLocked',
      desc: 'Student UI: NEXT LESSON LOCKED (NEED ≥ 70%)',
      args: [],
    );
  }

  /// `You have {count, plural, =1{1 retake} other{{count} retakes}} left • Review the lecture and try again to unlock`
  String studentQuizNextLockedDesc(int count) {
    return Intl.message(
      'You have ${Intl.plural(count, one: '1 retake', other: '$count retakes')} left • Review the lecture and try again to unlock',
      name: 'studentQuizNextLockedDesc',
      desc:
          'Student UI: You have {count} retakes left • Review the lecture and try again to unlock',
      args: [count],
    );
  }

  /// `PROGRESS: {answered}/{total} QUESTIONS`
  String studentQuizProgressLabel(int answered, int total) {
    return Intl.message(
      'PROGRESS: $answered/$total QUESTIONS',
      name: 'studentQuizProgressLabel',
      desc: 'Student UI: PROGRESS: {answered}/{total} QUESTIONS',
      args: [answered, total],
    );
  }

  /// `Grid`
  String get studentQuizPaletteButton {
    return Intl.message(
      'Grid',
      name: 'studentQuizPaletteButton',
      desc: 'Student UI: Grid',
      args: [],
    );
  }

  /// `QUESTION GRID ({answered}/{total})`
  String studentQuizPaletteTitle(int answered, int total) {
    return Intl.message(
      'QUESTION GRID ($answered/$total)',
      name: 'studentQuizPaletteTitle',
      desc: 'Student UI: QUESTION GRID ({answered}/{total})',
      args: [answered, total],
    );
  }

  /// `Current`
  String get studentQuizLegendCurrent {
    return Intl.message(
      'Current',
      name: 'studentQuizLegendCurrent',
      desc: 'Student UI: Current',
      args: [],
    );
  }

  /// `Answered`
  String get studentQuizLegendAnswered {
    return Intl.message(
      'Answered',
      name: 'studentQuizLegendAnswered',
      desc: 'Student UI: Answered',
      args: [],
    );
  }

  /// `Flagged ({count})`
  String studentQuizLegendFlagged(int count) {
    return Intl.message(
      'Flagged ($count)',
      name: 'studentQuizLegendFlagged',
      desc: 'Student UI: Flagged ({count})',
      args: [count],
    );
  }

  /// `Submit ({count} unanswered)`
  String studentQuizSubmitWithUnanswered(int count) {
    return Intl.message(
      'Submit ($count unanswered)',
      name: 'studentQuizSubmitWithUnanswered',
      desc: 'Student UI: Submit ({count} unanswered)',
      args: [count],
    );
  }

  /// `Submit quiz now`
  String get studentQuizSubmitQuizNow {
    return Intl.message(
      'Submit quiz now',
      name: 'studentQuizSubmitQuizNow',
      desc: 'Student UI: Submit quiz now',
      args: [],
    );
  }

  /// `Out of attempts`
  String get studentQuizOutOfAttempts {
    return Intl.message(
      'Out of attempts',
      name: 'studentQuizOutOfAttempts',
      desc: 'Student UI: Out of attempts',
      args: [],
    );
  }

  /// `Unable to load quiz`
  String get studentQuizCannotLoad {
    return Intl.message(
      'Unable to load quiz',
      name: 'studentQuizCannotLoad',
      desc: 'Student UI: Unable to load quiz',
      args: [],
    );
  }

  /// `Each quiz is limited to 5 attempts`
  String get studentQuizAttemptLimitNote {
    return Intl.message(
      'Each quiz is limited to 5 attempts',
      name: 'studentQuizAttemptLimitNote',
      desc: 'Student UI: Each quiz is limited to 5 attempts',
      args: [],
    );
  }

  /// `Total`
  String get studentQuizFilterTotal {
    return Intl.message(
      'Total',
      name: 'studentQuizFilterTotal',
      desc: 'Student UI: Total',
      args: [],
    );
  }

  /// `Correct`
  String get studentQuizFilterCorrect {
    return Intl.message(
      'Correct',
      name: 'studentQuizFilterCorrect',
      desc: 'Student UI: Correct',
      args: [],
    );
  }

  /// `Wrong`
  String get studentQuizFilterWrong {
    return Intl.message(
      'Wrong',
      name: 'studentQuizFilterWrong',
      desc: 'Student UI: Wrong',
      args: [],
    );
  }

  /// `Question {current} / {total}`
  String studentQuizQuestionOf(int current, int total) {
    return Intl.message(
      'Question $current / $total',
      name: 'studentQuizQuestionOf',
      desc: 'Student UI: Question {current} / {total}',
      args: [current, total],
    );
  }

  /// `Multiple answers`
  String get studentQuizMultiSelectBadge {
    return Intl.message(
      'Multiple answers',
      name: 'studentQuizMultiSelectBadge',
      desc: 'Student UI: Multiple answers',
      args: [],
    );
  }

  /// `Flagged`
  String get studentQuizFlagged {
    return Intl.message(
      'Flagged',
      name: 'studentQuizFlagged',
      desc: 'Student UI: Flagged',
      args: [],
    );
  }

  /// `Review`
  String get studentQuizMarkReview {
    return Intl.message(
      'Review',
      name: 'studentQuizMarkReview',
      desc: 'Student UI: Review',
      args: [],
    );
  }

  /// `You can choose more than one correct answer`
  String get studentQuizMultiSelectHint {
    return Intl.message(
      'You can choose more than one correct answer',
      name: 'studentQuizMultiSelectHint',
      desc: 'Student UI: You can choose more than one correct answer',
      args: [],
    );
  }

  /// `~20s/question`
  String get studentQuizPaceDefault {
    return Intl.message(
      '~20s/question',
      name: 'studentQuizPaceDefault',
      desc: 'Student UI: ~20s/question',
      args: [],
    );
  }

  /// `{seconds}s/question`
  String studentQuizPacePerQuestion(int seconds) {
    return Intl.message(
      '${seconds}s/question',
      name: 'studentQuizPacePerQuestion',
      desc: 'Student UI: {seconds}s/question',
      args: [seconds],
    );
  }

  /// `Steady pace`
  String get studentQuizPaceOk {
    return Intl.message(
      'Steady pace',
      name: 'studentQuizPaceOk',
      desc: 'Student UI: Steady pace',
      args: [],
    );
  }

  /// `Fast pace`
  String get studentQuizPaceFast {
    return Intl.message(
      'Fast pace',
      name: 'studentQuizPaceFast',
      desc: 'Student UI: Fast pace',
      args: [],
    );
  }

  /// `Standard pace`
  String get studentQuizPaceStandard {
    return Intl.message(
      'Standard pace',
      name: 'studentQuizPaceStandard',
      desc: 'Student UI: Standard pace',
      args: [],
    );
  }

  /// `Careful`
  String get studentQuizPaceCareful {
    return Intl.message(
      'Careful',
      name: 'studentQuizPaceCareful',
      desc: 'Student UI: Careful',
      args: [],
    );
  }

  /// `TIME`
  String get studentQuizMetricTime {
    return Intl.message(
      'TIME',
      name: 'studentQuizMetricTime',
      desc: 'Student UI: TIME',
      args: [],
    );
  }

  /// `{minutes}m max`
  String studentQuizMetricTimeLimit(int minutes) {
    return Intl.message(
      '${minutes}m max',
      name: 'studentQuizMetricTimeLimit',
      desc: 'Student UI: {minutes}m max',
      args: [minutes],
    );
  }

  /// `SPEED`
  String get studentQuizMetricSpeed {
    return Intl.message(
      'SPEED',
      name: 'studentQuizMetricSpeed',
      desc: 'Student UI: SPEED',
      args: [],
    );
  }

  /// `ACCURACY`
  String get studentQuizMetricAccuracy {
    return Intl.message(
      'ACCURACY',
      name: 'studentQuizMetricAccuracy',
      desc: 'Student UI: ACCURACY',
      args: [],
    );
  }

  /// `{percent}% correct`
  String studentQuizMetricCorrectPercent(int percent) {
    return Intl.message(
      '$percent% correct',
      name: 'studentQuizMetricCorrectPercent',
      desc: 'Student UI: {percent}% correct',
      args: [percent],
    );
  }

  /// `REWARD`
  String get studentQuizMetricReward {
    return Intl.message(
      'REWARD',
      name: 'studentQuizMetricReward',
      desc: 'Student UI: REWARD',
      args: [],
    );
  }

  /// `🔥 {days}-day streak`
  String studentQuizMetricStreak(int days) {
    return Intl.message(
      '🔥 $days-day streak',
      name: 'studentQuizMetricStreak',
      desc: 'Student UI: 🔥 {days}-day streak',
      args: [days],
    );
  }

  /// `Score`
  String get studentQuizScoreLabel {
    return Intl.message(
      'Score',
      name: 'studentQuizScoreLabel',
      desc: 'Student UI: Score',
      args: [],
    );
  }

  /// `Course content`
  String get studentCourseTabContent {
    return Intl.message(
      'Course content',
      name: 'studentCourseTabContent',
      desc: 'Student UI: Course content',
      args: [],
    );
  }

  /// `Message a student`
  String get teacherContactTitle {
    return Intl.message(
      'Message a student',
      name: 'teacherContactTitle',
      desc: 'teacherContactTitle',
      args: [],
    );
  }

  /// `By class`
  String get teacherContactByClass {
    return Intl.message(
      'By class',
      name: 'teacherContactByClass',
      desc: 'teacherContactByClass',
      args: [],
    );
  }

  /// `Personal courses`
  String get teacherContactByCourse {
    return Intl.message(
      'Personal courses',
      name: 'teacherContactByCourse',
      desc: 'teacherContactByCourse',
      args: [],
    );
  }

  /// `Choose a class you teach`
  String get teacherContactClassLabel {
    return Intl.message(
      'Choose a class you teach',
      name: 'teacherContactClassLabel',
      desc: 'teacherContactClassLabel',
      args: [],
    );
  }

  /// `Choose a class to find students.`
  String get teacherContactChooseClass {
    return Intl.message(
      'Choose a class to find students.',
      name: 'teacherContactChooseClass',
      desc: 'teacherContactChooseClass',
      args: [],
    );
  }

  /// `No students to contact yet.`
  String get teacherContactEmpty {
    return Intl.message(
      'No students to contact yet.',
      name: 'teacherContactEmpty',
      desc: 'teacherContactEmpty',
      args: [],
    );
  }

  /// `Not connected live. You can reload messages.`
  String get teacherConversationOffline {
    return Intl.message(
      'Not connected live. You can reload messages.',
      name: 'teacherConversationOffline',
      desc: 'teacherConversationOffline',
      args: [],
    );
  }

  /// `This conversation is blocked. Messages can't be sent.`
  String get teacherConversationBlocked {
    return Intl.message(
      'This conversation is blocked. Messages can\'t be sent.',
      name: 'teacherConversationBlocked',
      desc: 'teacherConversationBlocked',
      args: [],
    );
  }

  /// `[Attachment]`
  String get teacherConversationAttachment {
    return Intl.message(
      '[Attachment]',
      name: 'teacherConversationAttachment',
      desc: 'teacherConversationAttachment',
      args: [],
    );
  }

  /// `Newer`
  String get teacherConversationNewer {
    return Intl.message(
      'Newer',
      name: 'teacherConversationNewer',
      desc: 'teacherConversationNewer',
      args: [],
    );
  }

  /// `Older`
  String get teacherConversationOlder {
    return Intl.message(
      'Older',
      name: 'teacherConversationOlder',
      desc: 'teacherConversationOlder',
      args: [],
    );
  }

  /// `Write a message…`
  String get teacherConversationHint {
    return Intl.message(
      'Write a message…',
      name: 'teacherConversationHint',
      desc: 'teacherConversationHint',
      args: [],
    );
  }

  /// `Send`
  String get teacherSend {
    return Intl.message(
      'Send',
      name: 'teacherSend',
      desc: 'teacherSend',
      args: [],
    );
  }

  /// `{days}-day streak`
  String parentInsightsStreakDays(int days) {
    return Intl.message(
      '$days-day streak',
      name: 'parentInsightsStreakDays',
      desc: 'Insight streak badge',
      args: [days],
    );
  }

  /// `No name yet`
  String get parentChildNoName {
    return Intl.message(
      'No name yet',
      name: 'parentChildNoName',
      desc: 'Child name fallback',
      args: [],
    );
  }

  /// `Link another child profile`
  String get parentChildLinkMore {
    return Intl.message(
      'Link another child profile',
      name: 'parentChildLinkMore',
      desc: 'Add another child',
      args: [],
    );
  }

  /// `No child profiles yet`
  String get parentChildrenEmptyTitle {
    return Intl.message(
      'No child profiles yet',
      name: 'parentChildrenEmptyTitle',
      desc: 'Children empty title',
      args: [],
    );
  }

  /// `Link a child profile to track learning progress`
  String get parentChildrenEmptyBody {
    return Intl.message(
      'Link a child profile to track learning progress',
      name: 'parentChildrenEmptyBody',
      desc: 'Children empty body',
      args: [],
    );
  }

  /// `Create discussion`
  String get teacherDiscussionCreateTitle {
    return Intl.message(
      'Create discussion',
      name: 'teacherDiscussionCreateTitle',
      desc: 'teacherDiscussionCreateTitle',
      args: [],
    );
  }

  /// `Title`
  String get teacherDiscussionTitleLabel {
    return Intl.message(
      'Title',
      name: 'teacherDiscussionTitleLabel',
      desc: 'teacherDiscussionTitleLabel',
      args: [],
    );
  }

  /// `Content`
  String get teacherDiscussionContentLabel {
    return Intl.message(
      'Content',
      name: 'teacherDiscussionContentLabel',
      desc: 'teacherDiscussionContentLabel',
      args: [],
    );
  }

  /// `Enter a title of at least 3 characters and some content.`
  String get teacherDiscussionInvalid {
    return Intl.message(
      'Enter a title of at least 3 characters and some content.',
      name: 'teacherDiscussionInvalid',
      desc: 'teacherDiscussionInvalid',
      args: [],
    );
  }

  /// `Posting…`
  String get teacherDiscussionPosting {
    return Intl.message(
      'Posting…',
      name: 'teacherDiscussionPosting',
      desc: 'teacherDiscussionPosting',
      args: [],
    );
  }

  /// `Post`
  String get teacherDiscussionPost {
    return Intl.message(
      'Post',
      name: 'teacherDiscussionPost',
      desc: 'teacherDiscussionPost',
      args: [],
    );
  }

  /// `Ask a question`
  String get teacherDiscussionAsk {
    return Intl.message(
      'Ask a question',
      name: 'teacherDiscussionAsk',
      desc: 'teacherDiscussionAsk',
      args: [],
    );
  }

  /// `Discuss lessons together`
  String get teacherDiscussionEmptyTitle {
    return Intl.message(
      'Discuss lessons together',
      name: 'teacherDiscussionEmptyTitle',
      desc: 'teacherDiscussionEmptyTitle',
      args: [],
    );
  }

  /// `Ask questions and share learning tips with the community.`
  String get teacherDiscussionEmptyMessage {
    return Intl.message(
      'Ask questions and share learning tips with the community.',
      name: 'teacherDiscussionEmptyMessage',
      desc: 'teacherDiscussionEmptyMessage',
      args: [],
    );
  }

  /// `{author} · {count, plural, =1{1 reply} other{{count} replies}}`
  String teacherDiscussionReplies(String author, int count) {
    return Intl.message(
      '$author · ${Intl.plural(count, one: '1 reply', other: '$count replies')}',
      name: 'teacherDiscussionReplies',
      desc: 'teacherDiscussionReplies',
      args: [author, count],
    );
  }

  /// `Discussion details`
  String get teacherDiscussionDetailTitle {
    return Intl.message(
      'Discussion details',
      name: 'teacherDiscussionDetailTitle',
      desc: 'teacherDiscussionDetailTitle',
      args: [],
    );
  }

  /// `Replies`
  String get teacherDiscussionRepliesSection {
    return Intl.message(
      'Replies',
      name: 'teacherDiscussionRepliesSection',
      desc: 'teacherDiscussionRepliesSection',
      args: [],
    );
  }

  /// `Write a reply`
  String get teacherDiscussionReplyLabel {
    return Intl.message(
      'Write a reply',
      name: 'teacherDiscussionReplyLabel',
      desc: 'teacherDiscussionReplyLabel',
      args: [],
    );
  }

  /// `Send reply`
  String get teacherDiscussionSendReply {
    return Intl.message(
      'Send reply',
      name: 'teacherDiscussionSendReply',
      desc: 'teacherDiscussionSendReply',
      args: [],
    );
  }

  /// `Upload lecture video`
  String get teacherVideoTitle {
    return Intl.message(
      'Upload lecture video',
      name: 'teacherVideoTitle',
      desc: 'teacherVideoTitle',
      args: [],
    );
  }

  /// `Videos belong to personal courses. Interrupted sessions can be resumed with the exact original file.`
  String get teacherVideoIntro {
    return Intl.message(
      'Videos belong to personal courses. Interrupted sessions can be resumed with the exact original file.',
      name: 'teacherVideoIntro',
      desc: 'teacherVideoIntro',
      args: [],
    );
  }

  /// `Course`
  String get teacherVideoCourseLabel {
    return Intl.message(
      'Course',
      name: 'teacherVideoCourseLabel',
      desc: 'teacherVideoCourseLabel',
      args: [],
    );
  }

  /// `Choose video`
  String get teacherVideoPick {
    return Intl.message(
      'Choose video',
      name: 'teacherVideoPick',
      desc: 'teacherVideoPick',
      args: [],
    );
  }

  /// `{percent}% uploaded`
  String teacherVideoProgress(String percent) {
    return Intl.message(
      '$percent% uploaded',
      name: 'teacherVideoProgress',
      desc: 'teacherVideoProgress',
      args: [percent],
    );
  }

  /// `The video is ready.`
  String get teacherVideoReady {
    return Intl.message(
      'The video is ready.',
      name: 'teacherVideoReady',
      desc: 'teacherVideoReady',
      args: [],
    );
  }

  /// `Video processing failed. You can request reprocessing.`
  String get teacherVideoFailed {
    return Intl.message(
      'Video processing failed. You can request reprocessing.',
      name: 'teacherVideoFailed',
      desc: 'teacherVideoFailed',
      args: [],
    );
  }

  /// `Upload complete; the server is processing it. It can only be played once processing finishes.`
  String get teacherVideoProcessing {
    return Intl.message(
      'Upload complete; the server is processing it. It can only be played once processing finishes.',
      name: 'teacherVideoProcessing',
      desc: 'teacherVideoProcessing',
      args: [],
    );
  }

  /// `Check processing`
  String get teacherVideoCheckStatus {
    return Intl.message(
      'Check processing',
      name: 'teacherVideoCheckStatus',
      desc: 'teacherVideoCheckStatus',
      args: [],
    );
  }

  /// `Use this video`
  String get teacherVideoUseThis {
    return Intl.message(
      'Use this video',
      name: 'teacherVideoUseThis',
      desc: 'teacherVideoUseThis',
      args: [],
    );
  }

  /// `Request reprocessing`
  String get teacherVideoReprocess {
    return Intl.message(
      'Request reprocessing',
      name: 'teacherVideoReprocess',
      desc: 'teacherVideoReprocess',
      args: [],
    );
  }

  /// `Resume upload`
  String get teacherVideoResume {
    return Intl.message(
      'Resume upload',
      name: 'teacherVideoResume',
      desc: 'teacherVideoResume',
      args: [],
    );
  }

  /// `Start upload`
  String get teacherVideoStart {
    return Intl.message(
      'Start upload',
      name: 'teacherVideoStart',
      desc: 'teacherVideoStart',
      args: [],
    );
  }

  /// `Pause`
  String get teacherVideoPause {
    return Intl.message(
      'Pause',
      name: 'teacherVideoPause',
      desc: 'teacherVideoPause',
      args: [],
    );
  }

  /// `Cancel upload session`
  String get teacherVideoCancelSession {
    return Intl.message(
      'Cancel upload session',
      name: 'teacherVideoCancelSession',
      desc: 'teacherVideoCancelSession',
      args: [],
    );
  }

  /// `Incomplete upload sessions`
  String get teacherVideoIncomplete {
    return Intl.message(
      'Incomplete upload sessions',
      name: 'teacherVideoIncomplete',
      desc: 'teacherVideoIncomplete',
      args: [],
    );
  }

  /// `No unfinished upload sessions.`
  String get teacherVideoNoIncomplete {
    return Intl.message(
      'No unfinished upload sessions.',
      name: 'teacherVideoNoIncomplete',
      desc: 'teacherVideoNoIncomplete',
      args: [],
    );
  }

  /// `Create classroom`
  String get teacherLiveCreateTitle {
    return Intl.message(
      'Create classroom',
      name: 'teacherLiveCreateTitle',
      desc: 'teacherLiveCreateTitle',
      args: [],
    );
  }

  /// `Session name`
  String get teacherLiveSessionNameLabel {
    return Intl.message(
      'Session name',
      name: 'teacherLiveSessionNameLabel',
      desc: 'teacherLiveSessionNameLabel',
      args: [],
    );
  }

  /// `Class`
  String get teacherLiveClassLabel {
    return Intl.message(
      'Class',
      name: 'teacherLiveClassLabel',
      desc: 'teacherLiveClassLabel',
      args: [],
    );
  }

  /// `The room is created in waiting status. It only starts when you're ready.`
  String get teacherLiveCreateNote {
    return Intl.message(
      'The room is created in waiting status. It only starts when you\'re ready.',
      name: 'teacherLiveCreateNote',
      desc: 'teacherLiveCreateNote',
      args: [],
    );
  }

  /// `Enter a name of at least 3 characters and choose a class.`
  String get teacherLiveCreateInvalid {
    return Intl.message(
      'Enter a name of at least 3 characters and choose a class.',
      name: 'teacherLiveCreateInvalid',
      desc: 'teacherLiveCreateInvalid',
      args: [],
    );
  }

  /// `Creating…`
  String get teacherLiveCreating {
    return Intl.message(
      'Creating…',
      name: 'teacherLiveCreating',
      desc: 'teacherLiveCreating',
      args: [],
    );
  }

  /// `Create room`
  String get teacherLiveCreateRoom {
    return Intl.message(
      'Create room',
      name: 'teacherLiveCreateRoom',
      desc: 'teacherLiveCreateRoom',
      args: [],
    );
  }

  /// `No online sessions on this page`
  String get teacherLiveEmptyTitle {
    return Intl.message(
      'No online sessions on this page',
      name: 'teacherLiveEmptyTitle',
      desc: 'teacherLiveEmptyTitle',
      args: [],
    );
  }

  /// `Create a room for your class or view the other pages.`
  String get teacherLiveEmptyMessage {
    return Intl.message(
      'Create a room for your class or view the other pages.',
      name: 'teacherLiveEmptyMessage',
      desc: 'teacherLiveEmptyMessage',
      args: [],
    );
  }

  /// `In progress`
  String get teacherLiveStatusLive {
    return Intl.message(
      'In progress',
      name: 'teacherLiveStatusLive',
      desc: 'teacherLiveStatusLive',
      args: [],
    );
  }

  /// `Ended`
  String get teacherLiveStatusEnded {
    return Intl.message(
      'Ended',
      name: 'teacherLiveStatusEnded',
      desc: 'teacherLiveStatusEnded',
      args: [],
    );
  }

  /// `Not started · Overdue`
  String get teacherLiveStatusOverdue {
    return Intl.message(
      'Not started · Overdue',
      name: 'teacherLiveStatusOverdue',
      desc: 'teacherLiveStatusOverdue',
      args: [],
    );
  }

  /// `Not started`
  String get teacherLiveStatusScheduled {
    return Intl.message(
      'Not started',
      name: 'teacherLiveStatusScheduled',
      desc: 'teacherLiveStatusScheduled',
      args: [],
    );
  }

  /// `Updating status`
  String get teacherLiveStatusUpdating {
    return Intl.message(
      'Updating status',
      name: 'teacherLiveStatusUpdating',
      desc: 'teacherLiveStatusUpdating',
      args: [],
    );
  }

  /// `End session?`
  String get teacherLiveEndTitle {
    return Intl.message(
      'End session?',
      name: 'teacherLiveEndTitle',
      desc: 'teacherLiveEndTitle',
      args: [],
    );
  }

  /// `Delete classroom?`
  String get teacherLiveDeleteTitle {
    return Intl.message(
      'Delete classroom?',
      name: 'teacherLiveDeleteTitle',
      desc: 'teacherLiveDeleteTitle',
      args: [],
    );
  }

  /// `All participants will leave the room.`
  String get teacherLiveEndMessage {
    return Intl.message(
      'All participants will leave the room.',
      name: 'teacherLiveEndMessage',
      desc: 'teacherLiveEndMessage',
      args: [],
    );
  }

  /// `The classroom that hasn't started will be deleted.`
  String get teacherLiveDeleteMessage {
    return Intl.message(
      'The classroom that hasn\'t started will be deleted.',
      name: 'teacherLiveDeleteMessage',
      desc: 'teacherLiveDeleteMessage',
      args: [],
    );
  }

  /// `Classroom details weren't received.`
  String get teacherLiveJoinMissing {
    return Intl.message(
      'Classroom details weren\'t received.',
      name: 'teacherLiveJoinMissing',
      desc: 'teacherLiveJoinMissing',
      args: [],
    );
  }

  /// `Online session`
  String get teacherLiveSessionTitle {
    return Intl.message(
      'Online session',
      name: 'teacherLiveSessionTitle',
      desc: 'teacherLiveSessionTitle',
      args: [],
    );
  }

  /// `Scheduled: {time}`
  String teacherLiveScheduledAt(String time) {
    return Intl.message(
      'Scheduled: $time',
      name: 'teacherLiveScheduledAt',
      desc: 'teacherLiveScheduledAt',
      args: [time],
    );
  }

  /// `Enter classroom`
  String get teacherLiveJoin {
    return Intl.message(
      'Enter classroom',
      name: 'teacherLiveJoin',
      desc: 'teacherLiveJoin',
      args: [],
    );
  }

  /// `Start session`
  String get teacherLiveStart {
    return Intl.message(
      'Start session',
      name: 'teacherLiveStart',
      desc: 'teacherLiveStart',
      args: [],
    );
  }

  /// `Delete unstarted room`
  String get teacherLiveDeleteUnstarted {
    return Intl.message(
      'Delete unstarted room',
      name: 'teacherLiveDeleteUnstarted',
      desc: 'teacherLiveDeleteUnstarted',
      args: [],
    );
  }

  /// `End session`
  String get teacherLiveEnd {
    return Intl.message(
      'End session',
      name: 'teacherLiveEnd',
      desc: 'teacherLiveEnd',
      args: [],
    );
  }

  /// `The session has ended.`
  String get teacherLiveEnded {
    return Intl.message(
      'The session has ended.',
      name: 'teacherLiveEnded',
      desc: 'teacherLiveEnded',
      args: [],
    );
  }

  /// `Couldn't turn on the device. Check camera/microphone permissions. {error}`
  String teacherLiveDeviceFailed(String error) {
    return Intl.message(
      'Couldn\'t turn on the device. Check camera/microphone permissions. $error',
      name: 'teacherLiveDeviceFailed',
      desc: 'teacherLiveDeviceFailed',
      args: [error],
    );
  }

  /// `Classroom`
  String get teacherLiveRoomTitle {
    return Intl.message(
      'Classroom',
      name: 'teacherLiveRoomTitle',
      desc: 'teacherLiveRoomTitle',
      args: [],
    );
  }

  /// `Video`
  String get teacherLiveTabVideo {
    return Intl.message(
      'Video',
      name: 'teacherLiveTabVideo',
      desc: 'teacherLiveTabVideo',
      args: [],
    );
  }

  /// `Chat`
  String get teacherLiveTabChat {
    return Intl.message(
      'Chat',
      name: 'teacherLiveTabChat',
      desc: 'teacherLiveTabChat',
      args: [],
    );
  }

  /// `Whiteboard`
  String get teacherLiveTabWhiteboard {
    return Intl.message(
      'Whiteboard',
      name: 'teacherLiveTabWhiteboard',
      desc: 'teacherLiveTabWhiteboard',
      args: [],
    );
  }

  /// `Reconnecting. Please keep the screen open.`
  String get teacherLiveReconnectingKeepOpen {
    return Intl.message(
      'Reconnecting. Please keep the screen open.',
      name: 'teacherLiveReconnectingKeepOpen',
      desc: 'teacherLiveReconnectingKeepOpen',
      args: [],
    );
  }

  /// `Connecting…`
  String get teacherLiveConnecting {
    return Intl.message(
      'Connecting…',
      name: 'teacherLiveConnecting',
      desc: 'teacherLiveConnecting',
      args: [],
    );
  }

  /// `Camera and microphone are off by default. Turn them on after joining.`
  String get teacherLiveMediaOffNote {
    return Intl.message(
      'Camera and microphone are off by default. Turn them on after joining.',
      name: 'teacherLiveMediaOffNote',
      desc: 'teacherLiveMediaOffNote',
      args: [],
    );
  }

  /// `Reconnecting…`
  String get teacherLiveReconnecting {
    return Intl.message(
      'Reconnecting…',
      name: 'teacherLiveReconnecting',
      desc: 'teacherLiveReconnecting',
      args: [],
    );
  }

  /// `Connect to classroom`
  String get teacherLiveConnect {
    return Intl.message(
      'Connect to classroom',
      name: 'teacherLiveConnect',
      desc: 'teacherLiveConnect',
      args: [],
    );
  }

  /// `No video yet. Turn on the camera to start.`
  String get teacherLiveNoVideo {
    return Intl.message(
      'No video yet. Turn on the camera to start.',
      name: 'teacherLiveNoVideo',
      desc: 'teacherLiveNoVideo',
      args: [],
    );
  }

  /// `Turn off microphone`
  String get teacherLiveMicOff {
    return Intl.message(
      'Turn off microphone',
      name: 'teacherLiveMicOff',
      desc: 'teacherLiveMicOff',
      args: [],
    );
  }

  /// `Turn on microphone`
  String get teacherLiveMicOn {
    return Intl.message(
      'Turn on microphone',
      name: 'teacherLiveMicOn',
      desc: 'teacherLiveMicOn',
      args: [],
    );
  }

  /// `Turn off camera`
  String get teacherLiveCameraOff {
    return Intl.message(
      'Turn off camera',
      name: 'teacherLiveCameraOff',
      desc: 'teacherLiveCameraOff',
      args: [],
    );
  }

  /// `Turn on camera`
  String get teacherLiveCameraOn {
    return Intl.message(
      'Turn on camera',
      name: 'teacherLiveCameraOn',
      desc: 'teacherLiveCameraOn',
      args: [],
    );
  }

  /// `Members`
  String get teacherLiveMembers {
    return Intl.message(
      'Members',
      name: 'teacherLiveMembers',
      desc: 'teacherLiveMembers',
      args: [],
    );
  }

  /// `Leave room`
  String get teacherLiveLeave {
    return Intl.message(
      'Leave room',
      name: 'teacherLiveLeave',
      desc: 'teacherLiveLeave',
      args: [],
    );
  }

  /// `Ask this person to leave the room?`
  String get teacherLiveKickConfirm {
    return Intl.message(
      'Ask this person to leave the room?',
      name: 'teacherLiveKickConfirm',
      desc: 'teacherLiveKickConfirm',
      args: [],
    );
  }

  /// `Mute this person?`
  String get teacherLiveMuteConfirm {
    return Intl.message(
      'Mute this person?',
      name: 'teacherLiveMuteConfirm',
      desc: 'teacherLiveMuteConfirm',
      args: [],
    );
  }

  /// `Participants`
  String get teacherLiveParticipantsTitle {
    return Intl.message(
      'Participants',
      name: 'teacherLiveParticipantsTitle',
      desc: 'teacherLiveParticipantsTitle',
      args: [],
    );
  }

  /// `Ask to leave`
  String get teacherLiveKick {
    return Intl.message(
      'Ask to leave',
      name: 'teacherLiveKick',
      desc: 'teacherLiveKick',
      args: [],
    );
  }

  /// `No messages in this session yet.`
  String get teacherLiveChatEmpty {
    return Intl.message(
      'No messages in this session yet.',
      name: 'teacherLiveChatEmpty',
      desc: 'teacherLiveChatEmpty',
      args: [],
    );
  }

  /// `Unpin`
  String get teacherLiveUnpin {
    return Intl.message(
      'Unpin',
      name: 'teacherLiveUnpin',
      desc: 'teacherLiveUnpin',
      args: [],
    );
  }

  /// `Pin`
  String get teacherLivePin {
    return Intl.message(
      'Pin',
      name: 'teacherLivePin',
      desc: 'teacherLivePin',
      args: [],
    );
  }

  /// `Delete message`
  String get teacherLiveDeleteMessage2 {
    return Intl.message(
      'Delete message',
      name: 'teacherLiveDeleteMessage2',
      desc: 'teacherLiveDeleteMessage2',
      args: [],
    );
  }

  /// `Message the class…`
  String get teacherLiveChatHint {
    return Intl.message(
      'Message the class…',
      name: 'teacherLiveChatHint',
      desc: 'teacherLiveChatHint',
      args: [],
    );
  }

  /// `The board was changed by someone else. Reload before drawing again.`
  String get teacherBoardConflict {
    return Intl.message(
      'The board was changed by someone else. Reload before drawing again.',
      name: 'teacherBoardConflict',
      desc: 'teacherBoardConflict',
      args: [],
    );
  }

  /// `Student drawing is locked.`
  String get teacherBoardLocked {
    return Intl.message(
      'Student drawing is locked.',
      name: 'teacherBoardLocked',
      desc: 'teacherBoardLocked',
      args: [],
    );
  }

  /// `Student drawing is unlocked.`
  String get teacherBoardUnlocked {
    return Intl.message(
      'Student drawing is unlocked.',
      name: 'teacherBoardUnlocked',
      desc: 'teacherBoardUnlocked',
      args: [],
    );
  }

  /// `Save board`
  String get teacherBoardSave {
    return Intl.message(
      'Save board',
      name: 'teacherBoardSave',
      desc: 'teacherBoardSave',
      args: [],
    );
  }

  /// `Lock student drawing`
  String get teacherBoardLock {
    return Intl.message(
      'Lock student drawing',
      name: 'teacherBoardLock',
      desc: 'teacherBoardLock',
      args: [],
    );
  }

  /// `Allow drawing`
  String get teacherBoardUnlock {
    return Intl.message(
      'Allow drawing',
      name: 'teacherBoardUnlock',
      desc: 'teacherBoardUnlock',
      args: [],
    );
  }

  /// `There are unsaved strokes.`
  String get teacherBoardUnsaved {
    return Intl.message(
      'There are unsaved strokes.',
      name: 'teacherBoardUnsaved',
      desc: 'teacherBoardUnsaved',
      args: [],
    );
  }

  /// `Freehand strokes are shown in the app. Other content types are kept when saving.`
  String get teacherBoardNote {
    return Intl.message(
      'Freehand strokes are shown in the app. Other content types are kept when saving.',
      name: 'teacherBoardNote',
      desc: 'teacherBoardNote',
      args: [],
    );
  }

  /// `Connection timed out. Please check your network and try again.`
  String get parentLoadErrorTimeout {
    return Intl.message(
      'Connection timed out. Please check your network and try again.',
      name: 'parentLoadErrorTimeout',
      desc: 'Parent load error: timeout',
      args: [],
    );
  }

  /// `Something went wrong. Please try again.`
  String get parentLoadErrorGeneric {
    return Intl.message(
      'Something went wrong. Please try again.',
      name: 'parentLoadErrorGeneric',
      desc: 'Parent load error: failure without message',
      args: [],
    );
  }

  /// `Unable to connect to the server. Please check your network.`
  String get parentLoadErrorNetwork {
    return Intl.message(
      'Unable to connect to the server. Please check your network.',
      name: 'parentLoadErrorNetwork',
      desc: 'Parent load error: network',
      args: [],
    );
  }

  /// `Your session has expired. Please sign in again.`
  String get parentLoadErrorUnauthorized {
    return Intl.message(
      'Your session has expired. Please sign in again.',
      name: 'parentLoadErrorUnauthorized',
      desc: 'Parent load error: unauthorized',
      args: [],
    );
  }

  /// `Unable to load data right now.`
  String get parentLoadErrorHomeUnknown {
    return Intl.message(
      'Unable to load data right now.',
      name: 'parentLoadErrorHomeUnknown',
      desc: 'Parent home load error fallback',
      args: [],
    );
  }

  /// `Unable to load the schedule. Please tap "Try again".`
  String get parentLoadErrorScheduleUnknown {
    return Intl.message(
      'Unable to load the schedule. Please tap "Try again".',
      name: 'parentLoadErrorScheduleUnknown',
      desc: 'Parent schedule load error fallback',
      args: [],
    );
  }

  /// `Error: {error}`
  String parentManageChildrenError(String error) {
    return Intl.message(
      'Error: $error',
      name: 'parentManageChildrenError',
      desc: 'Manage children generic error',
      args: [error],
    );
  }

  /// `{count} min`
  String studentNotifMinutesAgo(int count) {
    return Intl.message(
      '$count min',
      name: 'studentNotifMinutesAgo',
      desc: 'Student UI: {count} min',
      args: [count],
    );
  }

  /// `{count} h`
  String studentNotifHoursAgo(int count) {
    return Intl.message(
      '$count h',
      name: 'studentNotifHoursAgo',
      desc: 'Student UI: {count} h',
      args: [count],
    );
  }

  /// `{count} d`
  String studentNotifDaysAgo(int count) {
    return Intl.message(
      '$count d',
      name: 'studentNotifDaysAgo',
      desc: 'Student UI: {count} d',
      args: [count],
    );
  }

  /// `Mark all read`
  String get studentNotifMarkAllRead {
    return Intl.message(
      'Mark all read',
      name: 'studentNotifMarkAllRead',
      desc: 'Student UI: Mark all read',
      args: [],
    );
  }

  /// `Earlier`
  String get studentNotifEarlier {
    return Intl.message(
      'Earlier',
      name: 'studentNotifEarlier',
      desc: 'Student UI: Earlier',
      args: [],
    );
  }

  /// `No notifications`
  String get studentNotifEmptyTitle {
    return Intl.message(
      'No notifications',
      name: 'studentNotifEmptyTitle',
      desc: 'Student UI: No notifications',
      args: [],
    );
  }

  /// `You'll be notified when there are new updates on courses, assignments or events.`
  String get studentNotifEmptySubtitle {
    return Intl.message(
      'You\'ll be notified when there are new updates on courses, assignments or events.',
      name: 'studentNotifEmptySubtitle',
      desc:
          'Student UI: You\'ll be notified when there are new updates on courses, assignments or events.',
      args: [],
    );
  }

  /// `Unable to load notifications`
  String get studentNotifLoadError {
    return Intl.message(
      'Unable to load notifications',
      name: 'studentNotifLoadError',
      desc: 'Student UI: Unable to load notifications',
      args: [],
    );
  }

  /// `Family link`
  String get studentFamilyTitle {
    return Intl.message(
      'Family link',
      name: 'studentFamilyTitle',
      desc: 'Student UI: Family link',
      args: [],
    );
  }

  /// `Link requests`
  String get studentFamilyRequestsTitle {
    return Intl.message(
      'Link requests',
      name: 'studentFamilyRequestsTitle',
      desc: 'Student UI: Link requests',
      args: [],
    );
  }

  /// `Linked parents`
  String get studentFamilyLinkedParentsTitle {
    return Intl.message(
      'Linked parents',
      name: 'studentFamilyLinkedParentsTitle',
      desc: 'Student UI: Linked parents',
      args: [],
    );
  }

  /// `No parents are linked with you yet.`
  String get studentFamilyNoLinkedParents {
    return Intl.message(
      'No parents are linked with you yet.',
      name: 'studentFamilyNoLinkedParents',
      desc: 'Student UI: No parents are linked with you yet.',
      args: [],
    );
  }

  /// `No links yet`
  String get studentFamilyEmptyTitle {
    return Intl.message(
      'No links yet',
      name: 'studentFamilyEmptyTitle',
      desc: 'Student UI: No links yet',
      args: [],
    );
  }

  /// `Parents can send a link request from their app to follow your learning progress.`
  String get studentFamilyEmptySubtitle {
    return Intl.message(
      'Parents can send a link request from their app to follow your learning progress.',
      name: 'studentFamilyEmptySubtitle',
      desc:
          'Student UI: Parents can send a link request from their app to follow your learning progress.',
      args: [],
    );
  }

  /// `Unlink?`
  String get studentFamilyUnlinkConfirmTitle {
    return Intl.message(
      'Unlink?',
      name: 'studentFamilyUnlinkConfirmTitle',
      desc: 'Student UI: Unlink?',
      args: [],
    );
  }

  /// `Are you sure you want to unlink from {name}? The parent will no longer be able to follow your learning progress.`
  String studentFamilyUnlinkConfirmMessage(String name) {
    return Intl.message(
      'Are you sure you want to unlink from $name? The parent will no longer be able to follow your learning progress.',
      name: 'studentFamilyUnlinkConfirmMessage',
      desc:
          'Student UI: Are you sure you want to unlink from {name}? The parent will no longer be able to follow your learning progress.',
      args: [name],
    );
  }

  /// `Trending searches`
  String get studentSearchTrendingTitle {
    return Intl.message(
      'Trending searches',
      name: 'studentSearchTrendingTitle',
      desc: 'Student UI: Trending searches',
      args: [],
    );
  }

  /// `Menu`
  String get studentTopBarMenuTooltip {
    return Intl.message(
      'Menu',
      name: 'studentTopBarMenuTooltip',
      desc: 'Student UI: Menu',
      args: [],
    );
  }

  /// `Filter`
  String get studentAchievementFilterLabel {
    return Intl.message(
      'Filter',
      name: 'studentAchievementFilterLabel',
      desc: 'Student UI: Filter',
      args: [],
    );
  }

  /// `{minutes}m`
  String studentExerciseTimeLimitShort(int minutes) {
    return Intl.message(
      '${minutes}m',
      name: 'studentExerciseTimeLimitShort',
      desc: 'Student UI: {minutes}m',
      args: [minutes],
    );
  }

  /// `{points} pts`
  String studentExercisePointsShort(int points) {
    return Intl.message(
      '$points pts',
      name: 'studentExercisePointsShort',
      desc: 'Student UI: {points} pts',
      args: [points],
    );
  }

  /// `Topic: {subject}`
  String parentScheduleTopicFallback(String subject) {
    return Intl.message(
      'Topic: $subject',
      name: 'parentScheduleTopicFallback',
      desc: 'Lesson topic fallback from subject',
      args: [subject],
    );
  }

  /// `Monday`
  String get teacherScheduleMonday {
    return Intl.message(
      'Monday',
      name: 'teacherScheduleMonday',
      desc: 'Teacher schedule editor weekday: Monday',
      args: [],
    );
  }

  /// `Tuesday`
  String get teacherScheduleTuesday {
    return Intl.message(
      'Tuesday',
      name: 'teacherScheduleTuesday',
      desc: 'Teacher schedule editor weekday: Tuesday',
      args: [],
    );
  }

  /// `Wednesday`
  String get teacherScheduleWednesday {
    return Intl.message(
      'Wednesday',
      name: 'teacherScheduleWednesday',
      desc: 'Teacher schedule editor weekday: Wednesday',
      args: [],
    );
  }

  /// `Thursday`
  String get teacherScheduleThursday {
    return Intl.message(
      'Thursday',
      name: 'teacherScheduleThursday',
      desc: 'Teacher schedule editor weekday: Thursday',
      args: [],
    );
  }

  /// `Friday`
  String get teacherScheduleFriday {
    return Intl.message(
      'Friday',
      name: 'teacherScheduleFriday',
      desc: 'Teacher schedule editor weekday: Friday',
      args: [],
    );
  }

  /// `Saturday`
  String get teacherScheduleSaturday {
    return Intl.message(
      'Saturday',
      name: 'teacherScheduleSaturday',
      desc: 'Teacher schedule editor weekday: Saturday',
      args: [],
    );
  }

  /// `Study minutes, last 7 days`
  String get studentPublicProfileWeeklyMinutes {
    return Intl.message(
      'Study minutes, last 7 days',
      name: 'studentPublicProfileWeeklyMinutes',
      desc: 'Title of the 7-day study minutes bar chart on a public profile',
      args: [],
    );
  }

  /// `{minutes} min total`
  String studentPublicProfileWeeklyMinutesTotal(int minutes) {
    return Intl.message(
      '$minutes min total',
      name: 'studentPublicProfileWeeklyMinutesTotal',
      desc: 'Sum of the 7-day study minutes',
      args: [minutes],
    );
  }

  /// `{day}: {minutes} min`
  String studentPublicProfileWeeklyMinutesBar(String day, int minutes) {
    return Intl.message(
      '$day: $minutes min',
      name: 'studentPublicProfileWeeklyMinutesBar',
      desc: 'Tooltip/semantics for one day bar',
      args: [day, minutes],
    );
  }

  /// `Today`
  String get studentPublicProfileToday {
    return Intl.message(
      'Today',
      name: 'studentPublicProfileToday',
      desc: 'Label for today in the weekly study chart',
      args: [],
    );
  }

  /// `{level} ({progress}%)`
  String studentPublicProfileLevelValue(int level, int progress) {
    return Intl.message(
      '$level ($progress%)',
      name: 'studentPublicProfileLevelValue',
      desc: 'Level with percent progress inside the level',
      args: [level, progress],
    );
  }

  /// `View {name}'s profile`
  String studentContestLeaderboardOpenProfile(String name) {
    return Intl.message(
      'View $name\'s profile',
      name: 'studentContestLeaderboardOpenProfile',
      desc: 'Semantics hint for tapping a contest leaderboard row',
      args: [name],
    );
  }

  /// `Attach`
  String get studentMsgAttach {
    return Intl.message(
      'Attach',
      name: 'studentMsgAttach',
      desc: 'Chat composer attach button tooltip',
      args: [],
    );
  }

  /// `Photo`
  String get studentMsgAttachImage {
    return Intl.message(
      'Photo',
      name: 'studentMsgAttachImage',
      desc: 'Attach sheet option: pick images',
      args: [],
    );
  }

  /// `File`
  String get studentMsgAttachFile {
    return Intl.message(
      'File',
      name: 'studentMsgAttachFile',
      desc: 'Attach sheet option: pick files',
      args: [],
    );
  }

  /// `Remove {name}`
  String studentMsgAttachRemove(String name) {
    return Intl.message(
      'Remove $name',
      name: 'studentMsgAttachRemove',
      desc: 'Remove pending attachment',
      args: [name],
    );
  }

  /// `Uploading…`
  String get studentMsgAttachUploading {
    return Intl.message(
      'Uploading…',
      name: 'studentMsgAttachUploading',
      desc: 'Pending attachment uploading',
      args: [],
    );
  }

  /// `The file is larger than 4 MB.`
  String get studentMsgAttachTooLarge {
    return Intl.message(
      'The file is larger than 4 MB.',
      name: 'studentMsgAttachTooLarge',
      desc: 'ATTACHMENT_TOO_LARGE',
      args: [],
    );
  }

  /// `Unsupported file type. You can send images, PDF, Word, Excel, PowerPoint, ZIP or TXT.`
  String get studentMsgAttachTypeNotAllowed {
    return Intl.message(
      'Unsupported file type. You can send images, PDF, Word, Excel, PowerPoint, ZIP or TXT.',
      name: 'studentMsgAttachTypeNotAllowed',
      desc: 'ATTACHMENT_TYPE_NOT_ALLOWED',
      args: [],
    );
  }

  /// `Could not read the selected file.`
  String get studentMsgAttachUnreadable {
    return Intl.message(
      'Could not read the selected file.',
      name: 'studentMsgAttachUnreadable',
      desc: 'ATTACHMENT_FILE_REQUIRED / picker error',
      args: [],
    );
  }

  /// `The attachment is no longer available. Please choose it again.`
  String get studentMsgAttachGone {
    return Intl.message(
      'The attachment is no longer available. Please choose it again.',
      name: 'studentMsgAttachGone',
      desc: 'ATTACHMENT_NOT_FOUND',
      args: [],
    );
  }

  /// `This file was already sent. Please choose it again.`
  String get studentMsgAttachUsed {
    return Intl.message(
      'This file was already sent. Please choose it again.',
      name: 'studentMsgAttachUsed',
      desc: 'ATTACHMENT_ALREADY_USED',
      args: [],
    );
  }

  /// `You can send up to 10 files per message.`
  String get studentMsgAttachTooMany {
    return Intl.message(
      'You can send up to 10 files per message.',
      name: 'studentMsgAttachTooMany',
      desc: 'TOO_MANY_ATTACHMENTS',
      args: [],
    );
  }

  /// `Attachments are temporarily unavailable.`
  String get studentMsgAttachUnavailable {
    return Intl.message(
      'Attachments are temporarily unavailable.',
      name: 'studentMsgAttachUnavailable',
      desc: 'ATTACHMENTS_UNAVAILABLE',
      args: [],
    );
  }

  /// `Could not open the file. Please try again.`
  String get studentMsgAttachOpenFailed {
    return Intl.message(
      'Could not open the file. Please try again.',
      name: 'studentMsgAttachOpenFailed',
      desc: 'Open attachment failed',
      args: [],
    );
  }

  /// `[Photo]`
  String get studentMsgPreviewImage {
    return Intl.message(
      '[Photo]',
      name: 'studentMsgPreviewImage',
      desc: 'Conversation list preview for image-only message',
      args: [],
    );
  }

  /// `[File]`
  String get studentMsgPreviewFile {
    return Intl.message(
      '[File]',
      name: 'studentMsgPreviewFile',
      desc: 'Conversation list preview for file-only message',
      args: [],
    );
  }

  /// `This class has been cancelled.`
  String get studentLiveErrorCancelled {
    return Intl.message(
      'This class has been cancelled.',
      name: 'studentLiveErrorCancelled',
      desc: 'Join livestream 409 SESSION_CANCELLED',
      args: [],
    );
  }

  /// `This quiz is being used in a contest. Please take it from the Contests section.`
  String get studentQuizLockedByContest {
    return Intl.message(
      'This quiz is being used in a contest. Please take it from the Contests section.',
      name: 'studentQuizLockedByContest',
      desc: 'Quiz 403 QUIZ_LOCKED_BY_CONTEST',
      args: [],
    );
  }

  /// `Self-paced`
  String get courseDeliverySelfPaced {
    return Intl.message(
      'Self-paced',
      name: 'courseDeliverySelfPaced',
      desc: 'Badge delivery_mode=self_paced',
      args: [],
    );
  }

  /// `Class-based`
  String get courseDeliveryCohort {
    return Intl.message(
      'Class-based',
      name: 'courseDeliveryCohort',
      desc: 'Badge delivery_mode=cohort',
      args: [],
    );
  }

  /// `No open class yet`
  String get courseNoOpenClassHeadline {
    return Intl.message(
      'No open class yet',
      name: 'courseNoOpenClassHeadline',
      desc: 'Course access card headline when cohort course has no open class',
      args: [],
    );
  }

  /// `This class-based course has no class with open seats yet.`
  String get courseNoOpenClassSubtitle {
    return Intl.message(
      'This class-based course has no class with open seats yet.',
      name: 'courseNoOpenClassSubtitle',
      desc: 'Course access card subtitle when no open class',
      args: [],
    );
  }

  /// `This course has no open class yet. Turn on "Notify me when a class opens" to get notified.`
  String get courseEnrollNoOpenClass {
    return Intl.message(
      'This course has no open class yet. Turn on "Notify me when a class opens" to get notified.',
      name: 'courseEnrollNoOpenClass',
      desc: 'Snackbar when free enroll returns 409 COURSE_NO_OPEN_CLASS',
      args: [],
    );
  }

  /// `Notify me when a class opens`
  String get courseIntakeNotifyTitle {
    return Intl.message(
      'Notify me when a class opens',
      name: 'courseIntakeNotifyTitle',
      desc: 'Intake subscription toggle label',
      args: [],
    );
  }

  /// `You will be notified when a class opens`
  String get courseIntakeSubscribed {
    return Intl.message(
      'You will be notified when a class opens',
      name: 'courseIntakeSubscribed',
      desc: 'Snackbar after subscribing intake',
      args: [],
    );
  }

  /// `Class opening notifications turned off`
  String get courseIntakeUnsubscribed {
    return Intl.message(
      'Class opening notifications turned off',
      name: 'courseIntakeUnsubscribed',
      desc: 'Snackbar after unsubscribing intake',
      args: [],
    );
  }

  /// `A class is now open, you can enroll now`
  String get courseIntakeHasOpenClass {
    return Intl.message(
      'A class is now open, you can enroll now',
      name: 'courseIntakeHasOpenClass',
      desc: 'Intake error COURSE_HAS_OPEN_CLASS',
      args: [],
    );
  }

  /// `You are already enrolled in this course`
  String get courseIntakeAlreadyEnrolled {
    return Intl.message(
      'You are already enrolled in this course',
      name: 'courseIntakeAlreadyEnrolled',
      desc: 'Intake error ALREADY_ENROLLED',
      args: [],
    );
  }

  /// `This course is not class-based`
  String get courseIntakeNotCohort {
    return Intl.message(
      'This course is not class-based',
      name: 'courseIntakeNotCohort',
      desc: 'Intake error COURSE_NOT_COHORT',
      args: [],
    );
  }

  /// `This course is no longer available`
  String get courseIntakeCourseUnavailable {
    return Intl.message(
      'This course is no longer available',
      name: 'courseIntakeCourseUnavailable',
      desc: 'Intake error 404',
      args: [],
    );
  }

  /// `Couldn't update class opening notifications, please try again`
  String get courseIntakeUpdateFailed {
    return Intl.message(
      'Couldn\'t update class opening notifications, please try again',
      name: 'courseIntakeUpdateFailed',
      desc: 'Intake generic toggle error',
      args: [],
    );
  }

  /// `Couldn't load class opening notification status`
  String get courseIntakeLoadFailed {
    return Intl.message(
      'Couldn\'t load class opening notification status',
      name: 'courseIntakeLoadFailed',
      desc: 'Intake load error',
      args: [],
    );
  }

  /// `The certificate PDF is being prepared, please try again in a few minutes`
  String get certificatePdfPreparing {
    return Intl.message(
      'The certificate PDF is being prepared, please try again in a few minutes',
      name: 'certificatePdfPreparing',
      desc: 'Certificate PDF url missing',
      args: [],
    );
  }

  /// `Couldn't get the certificate file, please try again`
  String get certificatePdfLoadFailed {
    return Intl.message(
      'Couldn\'t get the certificate file, please try again',
      name: 'certificatePdfLoadFailed',
      desc: 'Certificate refetch failed',
      args: [],
    );
  }

  /// `Cancel request`
  String get studentGroupCancelRequest {
    return Intl.message(
      'Cancel request',
      name: 'studentGroupCancelRequest',
      desc: 'studentGroupCancelRequest',
      args: [],
    );
  }

  /// `Cancel join request?`
  String get studentGroupCancelRequestTitle {
    return Intl.message(
      'Cancel join request?',
      name: 'studentGroupCancelRequestTitle',
      desc: 'studentGroupCancelRequestTitle',
      args: [],
    );
  }

  /// `Your request to join "{name}" will be withdrawn. You can send a new one later.`
  String studentGroupCancelRequestMessage(String name) {
    return Intl.message(
      'Your request to join "$name" will be withdrawn. You can send a new one later.',
      name: 'studentGroupCancelRequestMessage',
      desc: 'studentGroupCancelRequestMessage',
      args: [name],
    );
  }

  /// `Join request cancelled`
  String get studentGroupRequestCancelledToast {
    return Intl.message(
      'Join request cancelled',
      name: 'studentGroupRequestCancelledToast',
      desc: 'studentGroupRequestCancelledToast',
      args: [],
    );
  }

  /// `This join request no longer exists.`
  String get studentGroupErrorRequestNotFound {
    return Intl.message(
      'This join request no longer exists.',
      name: 'studentGroupErrorRequestNotFound',
      desc: 'studentGroupErrorRequestNotFound',
      args: [],
    );
  }

  /// `This person is not banned.`
  String get studentGroupErrorMemberNotBanned {
    return Intl.message(
      'This person is not banned.',
      name: 'studentGroupErrorMemberNotBanned',
      desc: 'studentGroupErrorMemberNotBanned',
      args: [],
    );
  }

  /// `You cannot review your own course.`
  String get studentReviewOwnCourse {
    return Intl.message(
      'You cannot review your own course.',
      name: 'studentReviewOwnCourse',
      desc: 'studentReviewOwnCourse',
      args: [],
    );
  }

  /// `You need to enroll in this course to review it.`
  String get studentReviewNeedEnrollment {
    return Intl.message(
      'You need to enroll in this course to review it.',
      name: 'studentReviewNeedEnrollment',
      desc: 'studentReviewNeedEnrollment',
      args: [],
    );
  }

  /// `Load more results`
  String get studentSearchLoadMore {
    return Intl.message(
      'Load more results',
      name: 'studentSearchLoadMore',
      desc: 'studentSearchLoadMore',
      args: [],
    );
  }

  /// `Keywords must be 1 to 100 characters.`
  String get studentSearchKeywordInvalid {
    return Intl.message(
      'Keywords must be 1 to 100 characters.',
      name: 'studentSearchKeywordInvalid',
      desc: 'studentSearchKeywordInvalid',
      args: [],
    );
  }

  /// `Some results could not be loaded.`
  String get studentSearchPartialFailed {
    return Intl.message(
      'Some results could not be loaded.',
      name: 'studentSearchPartialFailed',
      desc: 'studentSearchPartialFailed',
      args: [],
    );
  }

  /// `In {course}`
  String studentSearchInCourse(String course) {
    return Intl.message(
      'In $course',
      name: 'studentSearchInCourse',
      desc: 'studentSearchInCourse',
      args: [course],
    );
  }

  /// `This instructor has no reviews yet.`
  String get studentInstructorReviewsEmpty {
    return Intl.message(
      'This instructor has no reviews yet.',
      name: 'studentInstructorReviewsEmpty',
      desc: 'studentInstructorReviewsEmpty',
      args: [],
    );
  }

  /// `Could not load reviews.`
  String get studentInstructorReviewsLoadFailed {
    return Intl.message(
      'Could not load reviews.',
      name: 'studentInstructorReviewsLoadFailed',
      desc: 'studentInstructorReviewsLoadFailed',
      args: [],
    );
  }

  /// `Show more reviews`
  String get studentInstructorReviewsLoadMore {
    return Intl.message(
      'Show more reviews',
      name: 'studentInstructorReviewsLoadMore',
      desc: 'studentInstructorReviewsLoadMore',
      args: [],
    );
  }

  /// `Course: {course}`
  String studentInstructorReviewCourse(String course) {
    return Intl.message(
      'Course: $course',
      name: 'studentInstructorReviewCourse',
      desc: 'studentInstructorReviewCourse',
      args: [course],
    );
  }

  /// `You upvoted`
  String get studentDiscussionYouUpvoted {
    return Intl.message(
      'You upvoted',
      name: 'studentDiscussionYouUpvoted',
      desc: 'studentDiscussionYouUpvoted',
      args: [],
    );
  }

  /// `You downvoted`
  String get studentDiscussionYouDownvoted {
    return Intl.message(
      'You downvoted',
      name: 'studentDiscussionYouDownvoted',
      desc: 'studentDiscussionYouDownvoted',
      args: [],
    );
  }

  /// `No ratings yet`
  String get studentExploreNoRating {
    return Intl.message(
      'No ratings yet',
      name: 'studentExploreNoRating',
      desc: 'Explore course card when course has no ratings',
      args: [],
    );
  }

  /// `See all {count} lessons`
  String studentSearchSeeAllLessons(int count) {
    return Intl.message(
      'See all $count lessons',
      name: 'studentSearchSeeAllLessons',
      desc: 'studentSearchSeeAllLessons',
      args: [count],
    );
  }

  /// `See all {count} quizzes`
  String studentSearchSeeAllQuizzes(int count) {
    return Intl.message(
      'See all $count quizzes',
      name: 'studentSearchSeeAllQuizzes',
      desc: 'studentSearchSeeAllQuizzes',
      args: [count],
    );
  }

  /// `Opens the lesson containing it · {course}`
  String studentSearchQuizInLesson(String course) {
    return Intl.message(
      'Opens the lesson containing it · $course',
      name: 'studentSearchQuizInLesson',
      desc: 'studentSearchQuizInLesson',
      args: [course],
    );
  }

  /// `Course updates and new lessons`
  String get settingsNotifCourseUpdates {
    return Intl.message(
      'Course updates and new lessons',
      name: 'settingsNotifCourseUpdates',
      desc: 'Switch: push_course_updates',
      args: [],
    );
  }

  /// `Quiz reminders`
  String get settingsNotifQuizReminders {
    return Intl.message(
      'Quiz reminders',
      name: 'settingsNotifQuizReminders',
      desc: 'Switch: push_quiz_reminders',
      args: [],
    );
  }

  /// `Promotions`
  String get settingsNotifPromotions {
    return Intl.message(
      'Promotions',
      name: 'settingsNotifPromotions',
      desc: 'Switch: push_promotions',
      args: [],
    );
  }

  /// `Achievements, certificates and points`
  String get settingsNotifAchievements {
    return Intl.message(
      'Achievements, certificates and points',
      name: 'settingsNotifAchievements',
      desc: 'Switch: push_achievements',
      args: [],
    );
  }

  /// `Streak reminders`
  String get settingsNotifStreakReminders {
    return Intl.message(
      'Streak reminders',
      name: 'settingsNotifStreakReminders',
      desc: 'Switch: push_streak_reminders',
      args: [],
    );
  }

  /// `Turning an item off stops instant alerts for it, but those notifications still appear in your notification list. Account, payment, security and schedule reminder notifications are always sent.`
  String get settingsNotifNote {
    return Intl.message(
      'Turning an item off stops instant alerts for it, but those notifications still appear in your notification list. Account, payment, security and schedule reminder notifications are always sent.',
      name: 'settingsNotifNote',
      desc: 'Note under notification switches',
      args: [],
    );
  }

  /// `Couldn't save notification settings. The previous value was restored.`
  String get settingsNotifSaveFailed {
    return Intl.message(
      'Couldn\'t save notification settings. The previous value was restored.',
      name: 'settingsNotifSaveFailed',
      desc: 'Snackbar when PUT notification settings fails',
      args: [],
    );
  }

  /// `Couldn't load notification settings. {reason}`
  String settingsNotifLoadFailed(String reason) {
    return Intl.message(
      'Couldn\'t load notification settings. $reason',
      name: 'settingsNotifLoadFailed',
      desc: 'Inline error when GET notification settings fails',
      args: [reason],
    );
  }

  /// `Class recordings`
  String get studentLiveRecordingsTitle {
    return Intl.message(
      'Class recordings',
      name: 'studentLiveRecordingsTitle',
      desc: 'Recordings section on ended live class',
      args: [],
    );
  }

  /// `No recordings yet`
  String get studentLiveRecordingsEmpty {
    return Intl.message(
      'No recordings yet',
      name: 'studentLiveRecordingsEmpty',
      desc: 'No recordings for ended live class',
      args: [],
    );
  }

  /// `Couldn't load recordings.`
  String get studentLiveRecordingsLoadFailed {
    return Intl.message(
      'Couldn\'t load recordings.',
      name: 'studentLiveRecordingsLoadFailed',
      desc: 'Recordings list failed',
      args: [],
    );
  }

  /// `Recording is processing`
  String get studentLiveRecordingProcessing {
    return Intl.message(
      'Recording is processing',
      name: 'studentLiveRecordingProcessing',
      desc: 'Recording status active',
      args: [],
    );
  }

  /// `Recording failed`
  String get studentLiveRecordingFailed {
    return Intl.message(
      'Recording failed',
      name: 'studentLiveRecordingFailed',
      desc: 'Recording status failed',
      args: [],
    );
  }

  /// `This recording can't be played right now.`
  String get studentLiveRecordingUnavailable {
    return Intl.message(
      'This recording can\'t be played right now.',
      name: 'studentLiveRecordingUnavailable',
      desc: 'Recording no longer playable',
      args: [],
    );
  }

  /// `Recording {time}`
  String studentLiveRecordingItem(String time) {
    return Intl.message(
      'Recording $time',
      name: 'studentLiveRecordingItem',
      desc: 'Recording list item title',
      args: [time],
    );
  }

  /// `Elevating education`
  String get splashTagline {
    return Intl.message(
      'Elevating education',
      name: 'splashTagline',
      desc: '',
      args: [],
    );
  }

  /// `AI Engine`
  String get onboardingAiEngine {
    return Intl.message(
      'AI Engine',
      name: 'onboardingAiEngine',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get onboardingAiEngineActive {
    return Intl.message(
      'Active',
      name: 'onboardingAiEngineActive',
      desc: '',
      args: [],
    );
  }

  /// `Expert mentors`
  String get onboardingMentorsLabel {
    return Intl.message(
      'Expert mentors',
      name: 'onboardingMentorsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Active learners`
  String get onboardingLearnersLabel {
    return Intl.message(
      'Active learners',
      name: 'onboardingLearnersLabel',
      desc: '',
      args: [],
    );
  }

  /// `How will you use ForteX?`
  String get authSelectRoleListSubtitle {
    return Intl.message(
      'How will you use ForteX?',
      name: 'authSelectRoleListSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Learning`
  String get drawerGroupStudy {
    return Intl.message(
      'Learning',
      name: 'drawerGroupStudy',
      desc: '',
      args: [],
    );
  }

  /// `Community`
  String get drawerGroupCommunity {
    return Intl.message(
      'Community',
      name: 'drawerGroupCommunity',
      desc: '',
      args: [],
    );
  }

  /// `Compete`
  String get drawerGroupCompete {
    return Intl.message(
      'Compete',
      name: 'drawerGroupCompete',
      desc: '',
      args: [],
    );
  }

  /// `Wallet`
  String get drawerGroupWallet {
    return Intl.message(
      'Wallet',
      name: 'drawerGroupWallet',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get drawerGroupOther {
    return Intl.message('More', name: 'drawerGroupOther', desc: '', args: []);
  }

  /// `Notifications, {count} unread`
  String studentHeaderNotificationsUnread(int count) {
    return Intl.message(
      'Notifications, $count unread',
      name: 'studentHeaderNotificationsUnread',
      desc: 'studentHeaderNotificationsUnread',
      args: [count],
    );
  }

  /// `in progress`
  String get studentLearningStatInProgress {
    return Intl.message(
      'in progress',
      name: 'studentLearningStatInProgress',
      desc: '',
      args: [],
    );
  }

  /// `completed`
  String get studentLearningStatCompleted {
    return Intl.message(
      'completed',
      name: 'studentLearningStatCompleted',
      desc: '',
      args: [],
    );
  }

  /// `lessons done`
  String get studentLearningStatLessonsDone {
    return Intl.message(
      'lessons done',
      name: 'studentLearningStatLessonsDone',
      desc: '',
      args: [],
    );
  }

  /// `Explore`
  String get studentLearningShortcutExplore {
    return Intl.message(
      'Explore',
      name: 'studentLearningShortcutExplore',
      desc: '',
      args: [],
    );
  }

  /// `Find courses`
  String get studentLearningShortcutSearch {
    return Intl.message(
      'Find courses',
      name: 'studentLearningShortcutSearch',
      desc: '',
      args: [],
    );
  }

  /// `Avg. progress`
  String get studentAllCoursesStatAvgProgress {
    return Intl.message(
      'Avg. progress',
      name: 'studentAllCoursesStatAvgProgress',
      desc: '',
      args: [],
    );
  }

  /// `Swipe left to remove`
  String get studentBookmarkSwipeHint {
    return Intl.message(
      'Swipe left to remove',
      name: 'studentBookmarkSwipeHint',
      desc: '',
      args: [],
    );
  }

  /// `Keep learning, {name}!`
  String studentHomeGreetingTitle(String name) {
    return Intl.message(
      'Keep learning, $name!',
      name: 'studentHomeGreetingTitle',
      desc: 'Home greeting title',
      args: [name],
    );
  }

  /// `Next session · {time}`
  String studentHomeNextSessionEyebrow(String time) {
    return Intl.message(
      'Next session · $time',
      name: 'studentHomeNextSessionEyebrow',
      desc: 'Home next session eyebrow',
      args: [time],
    );
  }

  /// `View session details`
  String get studentHomeSessionDetails {
    return Intl.message(
      'View session details',
      name: 'studentHomeSessionDetails',
      desc: '',
      args: [],
    );
  }

  /// `Due soon`
  String get studentHomeDueSoonTitle {
    return Intl.message(
      'Due soon',
      name: 'studentHomeDueSoonTitle',
      desc: '',
      args: [],
    );
  }

  /// `View class`
  String get studentGradesViewClass {
    return Intl.message(
      'View class',
      name: 'studentGradesViewClass',
      desc: 'Grades: open one class grades',
      args: [],
    );
  }

  /// `Month`
  String get studentScheduleStripMonth {
    return Intl.message(
      'Month',
      name: 'studentScheduleStripMonth',
      desc: 'Schedule header strip: month label',
      args: [],
    );
  }

  /// `days with classes`
  String get studentScheduleStripEventDays {
    return Intl.message(
      'days with classes',
      name: 'studentScheduleStripEventDays',
      desc: 'Schedule header strip: event days label',
      args: [],
    );
  }

  /// `activities that day`
  String get studentScheduleStripDayActivities {
    return Intl.message(
      'activities that day',
      name: 'studentScheduleStripDayActivities',
      desc: 'Schedule header strip: selected day activity count label',
      args: [],
    );
  }

  /// `Hide {section}`
  String studentPortfolioHideSection(String section) {
    return Intl.message(
      'Hide $section',
      name: 'studentPortfolioHideSection',
      desc: 'studentPortfolioHideSection',
      args: [section],
    );
  }

  /// `Show {section}`
  String studentPortfolioShowSection(String section) {
    return Intl.message(
      'Show $section',
      name: 'studentPortfolioShowSection',
      desc: 'studentPortfolioShowSection',
      args: [section],
    );
  }

  /// `Remove {name}`
  String studentPortfolioRemoveItem(String name) {
    return Intl.message(
      'Remove $name',
      name: 'studentPortfolioRemoveItem',
      desc: 'studentPortfolioRemoveItem',
      args: [name],
    );
  }

  /// `Role`
  String get studentGroupRoleLabel {
    return Intl.message(
      'Role',
      name: 'studentGroupRoleLabel',
      desc: '',
      args: [],
    );
  }

  /// `Compete & Wallet`
  String get studentAchievementCompeteWalletTitle {
    return Intl.message(
      'Compete & Wallet',
      name: 'studentAchievementCompeteWalletTitle',
      desc: 'Achievement tab shortcut section title',
      args: [],
    );
  }

  /// `Coins`
  String get studentAchievementShortcutCoins {
    return Intl.message(
      'Coins',
      name: 'studentAchievementShortcutCoins',
      desc: 'Achievement shortcut to coins',
      args: [],
    );
  }

  /// `Vouchers`
  String get studentAchievementShortcutVouchers {
    return Intl.message(
      'Vouchers',
      name: 'studentAchievementShortcutVouchers',
      desc: 'Achievement shortcut to vouchers',
      args: [],
    );
  }

  /// `Rank`
  String get studentLeaderboardRankShort {
    return Intl.message(
      'Rank',
      name: 'studentLeaderboardRankShort',
      desc: 'Short rank label in my-rank bar',
      args: [],
    );
  }

  /// `Friends and friend requests`
  String get accountCommunityFriendsHint {
    return Intl.message(
      'Friends and friend requests',
      name: 'accountCommunityFriendsHint',
      desc: 'Account community row subtitle',
      args: [],
    );
  }

  /// `Study groups with friends`
  String get accountCommunityGroupsHint {
    return Intl.message(
      'Study groups with friends',
      name: 'accountCommunityGroupsHint',
      desc: 'Account community row subtitle',
      args: [],
    );
  }

  /// `Q&A and discussions`
  String get accountCommunityForumHint {
    return Intl.message(
      'Q&A and discussions',
      name: 'accountCommunityForumHint',
      desc: 'Account community row subtitle',
      args: [],
    );
  }

  /// `Check a certificate number`
  String get accountCommunityCertHint {
    return Intl.message(
      'Check a certificate number',
      name: 'accountCommunityCertHint',
      desc: 'Account community row subtitle',
      args: [],
    );
  }

  /// `Buy on the web`
  String get studentCourseBuyOnWeb {
    return Intl.message(
      'Buy on the web',
      name: 'studentCourseBuyOnWeb',
      desc: '',
      args: [],
    );
  }

  /// `By class`
  String get studentAttendanceByClass {
    return Intl.message(
      'By class',
      name: 'studentAttendanceByClass',
      desc: '',
      args: [],
    );
  }

  /// `Recent sessions`
  String get studentAttendanceRecent {
    return Intl.message(
      'Recent sessions',
      name: 'studentAttendanceRecent',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 session} other{{count} sessions}}`
  String studentAttendanceClassCount(int count) {
    return Intl.plural(
      count,
      one: '1 session',
      other: '$count sessions',
      name: 'studentAttendanceClassCount',
      desc: '',
      args: [count],
    );
  }

  /// `Latest`
  String get studentGradesLatest {
    return Intl.message(
      'Latest',
      name: 'studentGradesLatest',
      desc: '',
      args: [],
    );
  }

  /// `View public profile`
  String get studentViewPublicProfile {
    return Intl.message(
      'View public profile',
      name: 'studentViewPublicProfile',
      desc: 'Account row opening own public profile',
      args: [],
    );
  }

  /// `See what others see`
  String get studentViewPublicProfileHint {
    return Intl.message(
      'See what others see',
      name: 'studentViewPublicProfileHint',
      desc: 'Account row subtitle for own public profile',
      args: [],
    );
  }

  /// `Level {level}`
  String studentPublicProfileStatLevel(int level) {
    return Intl.message(
      'Level $level',
      name: 'studentPublicProfileStatLevel',
      desc: 'Inline level stat on a public profile',
      args: [level],
    );
  }

  /// `{points} points`
  String studentPublicProfileStatPoints(String points) {
    return Intl.message(
      '$points points',
      name: 'studentPublicProfileStatPoints',
      desc: 'Inline points stat; points is pre-formatted',
      args: [points],
    );
  }

  /// `{days}-day streak`
  String studentPublicProfileStatStreak(int days) {
    return Intl.message(
      '$days-day streak',
      name: 'studentPublicProfileStatStreak',
      desc: 'Inline daily streak stat',
      args: [days],
    );
  }

  /// `{count, plural, =1{1 course} other{{count} courses}}`
  String studentPublicProfileStatCourses(int count) {
    return Intl.plural(
      count,
      one: '1 course',
      other: '$count courses',
      name: 'studentPublicProfileStatCourses',
      desc: 'Inline completed courses stat',
      args: [count],
    );
  }

  /// `{progress}% to level {next}`
  String studentPublicProfileLevelNext(int progress, int next) {
    return Intl.message(
      '$progress% to level $next',
      name: 'studentPublicProfileLevelNext',
      desc: 'Caption next to the level progress bar',
      args: [progress, next],
    );
  }

  /// `Achievements`
  String get studentPublicProfileTabAchievements {
    return Intl.message(
      'Achievements',
      name: 'studentPublicProfileTabAchievements',
      desc: 'Public profile tab: achievements',
      args: [],
    );
  }

  /// `Courses`
  String get studentPublicProfileTabCourses {
    return Intl.message(
      'Courses',
      name: 'studentPublicProfileTabCourses',
      desc: 'Public profile tab: completed courses',
      args: [],
    );
  }

  /// `Activity`
  String get studentPublicProfileTabActivity {
    return Intl.message(
      'Activity',
      name: 'studentPublicProfileTabActivity',
      desc: 'Public profile tab: activity',
      args: [],
    );
  }

  /// `Daily activity`
  String get studentPublicProfileDailyActivity {
    return Intl.message(
      'Daily activity',
      name: 'studentPublicProfileDailyActivity',
      desc: 'Caption of the daily activity grid on a public profile',
      args: [],
    );
  }

  /// `Account`
  String get parentNavAccount {
    return Intl.message(
      'Account',
      name: 'parentNavAccount',
      desc: 'Parent bottom nav tab: account',
      args: [],
    );
  }

  /// `Change child`
  String get parentChildBarHint {
    return Intl.message(
      'Change child',
      name: 'parentChildBarHint',
      desc: 'Semantics hint of the parent child picker row',
      args: [],
    );
  }

  /// `Viewing`
  String get parentChildPickerTitle {
    return Intl.message(
      'Viewing',
      name: 'parentChildPickerTitle',
      desc: 'Title of the parent child picker sheet',
      args: [],
    );
  }

  /// `All {count} children`
  String parentChildAll(int count) {
    return Intl.message(
      'All $count children',
      name: 'parentChildAll',
      desc: 'Child picker option to view every linked child (home only)',
      args: [count],
    );
  }

  /// `Home only`
  String get parentChildAllHomeOnly {
    return Intl.message(
      'Home only',
      name: 'parentChildAllHomeOnly',
      desc: 'Subtitle of the all-children option',
      args: [],
    );
  }

  /// `Your child`
  String get parentDrawerGroupTrack {
    return Intl.message(
      'Your child',
      name: 'parentDrawerGroupTrack',
      desc: 'Parent drawer group: child tracking',
      args: [],
    );
  }

  /// `Contact`
  String get parentDrawerGroupContact {
    return Intl.message(
      'Contact',
      name: 'parentDrawerGroupContact',
      desc: 'Parent drawer group: messaging',
      args: [],
    );
  }

  /// `Tuition`
  String get parentDrawerGroupTuition {
    return Intl.message(
      'Tuition',
      name: 'parentDrawerGroupTuition',
      desc: 'Parent drawer group: tuition',
      args: [],
    );
  }

  /// `Attendance`
  String get parentDrawerAttendance {
    return Intl.message(
      'Attendance',
      name: 'parentDrawerAttendance',
      desc: 'Parent drawer item: attendance',
      args: [],
    );
  }

  /// `Request absence`
  String get parentDrawerAbsence {
    return Intl.message(
      'Request absence',
      name: 'parentDrawerAbsence',
      desc: 'Parent drawer item: absence requests',
      args: [],
    );
  }

  /// `Insights & feedback`
  String get parentDrawerInsights {
    return Intl.message(
      'Insights & feedback',
      name: 'parentDrawerInsights',
      desc: 'Parent drawer item: insights',
      args: [],
    );
  }

  /// `Your child's teachers`
  String get parentDrawerTeachers {
    return Intl.message(
      'Your child\'s teachers',
      name: 'parentDrawerTeachers',
      desc: 'Parent drawer item: teacher contacts',
      args: [],
    );
  }

  /// `Orders & tuition`
  String get parentDrawerOrders {
    return Intl.message(
      'Orders & tuition',
      name: 'parentDrawerOrders',
      desc: 'Parent drawer item: tuition tab',
      args: [],
    );
  }

  /// `Transaction history`
  String get parentDrawerPaymentHistory {
    return Intl.message(
      'Transaction history',
      name: 'parentDrawerPaymentHistory',
      desc: 'Parent drawer item: payment history',
      args: [],
    );
  }

  /// `Link children`
  String get settingsLinkChildren {
    return Intl.message(
      'Link children',
      name: 'settingsLinkChildren',
      desc: 'Settings row for parents to manage linked children',
      args: [],
    );
  }

  /// `Awaiting payment`
  String get parentPaySectionPending {
    return Intl.message(
      'Awaiting payment',
      name: 'parentPaySectionPending',
      desc: 'parentPaySectionPending',
      args: [],
    );
  }

  /// `Recent orders`
  String get parentPaySectionRecent {
    return Intl.message(
      'Recent orders',
      name: 'parentPaySectionRecent',
      desc: 'parentPaySectionRecent',
      args: [],
    );
  }

  /// `History`
  String get parentPayHistory {
    return Intl.message(
      'History',
      name: 'parentPayHistory',
      desc: 'parentPayHistory',
      args: [],
    );
  }

  /// `Pending`
  String get parentPayFilterPending {
    return Intl.message(
      'Pending',
      name: 'parentPayFilterPending',
      desc: 'parentPayFilterPending',
      args: [],
    );
  }

  /// `Created by {name} · {date}`
  String parentPayCreatedBy(String name, String date) {
    return Intl.message(
      'Created by $name · $date',
      name: 'parentPayCreatedBy',
      desc: 'parentPayCreatedBy',
      args: [name, date],
    );
  }

  /// `Ordered by child · {date}`
  String parentPayOrderedByChild(String date) {
    return Intl.message(
      'Ordered by child · $date',
      name: 'parentPayOrderedByChild',
      desc: 'Parent tuition: order subtitle, child placed the order',
      args: [date],
    );
  }

  /// `To pay`
  String get parentPaySegmentPending {
    return Intl.message(
      'To pay',
      name: 'parentPaySegmentPending',
      desc: 'Parent tuition: segmented filter, orders awaiting payment',
      args: [],
    );
  }

  /// `Done`
  String get parentPaySegmentDone {
    return Intl.message(
      'Done',
      name: 'parentPaySegmentDone',
      desc: 'Parent tuition: segmented filter, paid or closed orders',
      args: [],
    );
  }

  /// `Pay for child`
  String get parentPayOnBehalf {
    return Intl.message(
      'Pay for child',
      name: 'parentPayOnBehalf',
      desc: 'parentPayOnBehalf',
      args: [],
    );
  }

  /// `Held until today`
  String get parentPayHoldToday {
    return Intl.message(
      'Held until today',
      name: 'parentPayHoldToday',
      desc: 'parentPayHoldToday',
      args: [],
    );
  }

  /// `Held until {time}`
  String parentPayHoldUntil(String time) {
    return Intl.message(
      'Held until $time',
      name: 'parentPayHoldUntil',
      desc: 'parentPayHoldUntil',
      args: [time],
    );
  }

  /// `Reconciling`
  String get parentPayReconciling {
    return Intl.message(
      'Reconciling',
      name: 'parentPayReconciling',
      desc: 'parentPayReconciling',
      args: [],
    );
  }

  /// `No orders yet`
  String get parentPayEmptyTitle {
    return Intl.message(
      'No orders yet',
      name: 'parentPayEmptyTitle',
      desc: 'parentPayEmptyTitle',
      args: [],
    );
  }

  /// `Orders your child creates will appear here.`
  String get parentPayEmptyText {
    return Intl.message(
      'Orders your child creates will appear here.',
      name: 'parentPayEmptyText',
      desc: 'parentPayEmptyText',
      args: [],
    );
  }

  /// `No permission yet`
  String get parentPayDeniedTitle {
    return Intl.message(
      'No permission yet',
      name: 'parentPayDeniedTitle',
      desc: 'parentPayDeniedTitle',
      args: [],
    );
  }

  /// `Ask your child to turn on Tuition access.`
  String get parentPayDeniedText {
    return Intl.message(
      'Ask your child to turn on Tuition access.',
      name: 'parentPayDeniedText',
      desc: 'parentPayDeniedText',
      args: [],
    );
  }

  /// `{name} has not turned on Tuition access.`
  String parentPayDeniedChild(String name) {
    return Intl.message(
      '$name has not turned on Tuition access.',
      name: 'parentPayDeniedChild',
      desc: 'parentPayDeniedChild',
      args: [name],
    );
  }

  /// `Sample data`
  String get parentPayDemoLabel {
    return Intl.message(
      'Sample data',
      name: 'parentPayDemoLabel',
      desc: 'parentPayDemoLabel',
      args: [],
    );
  }

  /// `Courses`
  String get parentPayCourses {
    return Intl.message(
      'Courses',
      name: 'parentPayCourses',
      desc: 'parentPayCourses',
      args: [],
    );
  }

  /// `Already transferred? Don't transfer again.`
  String get parentPayTransferNote {
    return Intl.message(
      'Already transferred? Don\'t transfer again.',
      name: 'parentPayTransferNote',
      desc: 'parentPayTransferNote',
      args: [],
    );
  }

  /// `Payment received after the deadline, it will be refunded.`
  String get parentPayLateNote {
    return Intl.message(
      'Payment received after the deadline, it will be refunded.',
      name: 'parentPayLateNote',
      desc: 'parentPayLateNote',
      args: [],
    );
  }

  /// `Pay {amount}`
  String parentPayAmountButton(String amount) {
    return Intl.message(
      'Pay $amount',
      name: 'parentPayAmountButton',
      desc: 'parentPayAmountButton',
      args: [amount],
    );
  }

  /// `Reopen QR code`
  String get parentPayReopenQr {
    return Intl.message(
      'Reopen QR code',
      name: 'parentPayReopenQr',
      desc: 'parentPayReopenQr',
      args: [],
    );
  }

  /// `Download receipt`
  String get parentPayDownloadReceipt {
    return Intl.message(
      'Download receipt',
      name: 'parentPayDownloadReceipt',
      desc: 'parentPayDownloadReceipt',
      args: [],
    );
  }

  /// `Couldn't download the receipt.`
  String get parentPayReceiptFailed {
    return Intl.message(
      'Couldn\'t download the receipt.',
      name: 'parentPayReceiptFailed',
      desc: 'parentPayReceiptFailed',
      args: [],
    );
  }

  /// `Payment`
  String get parentPayQrTitle {
    return Intl.message(
      'Payment',
      name: 'parentPayQrTitle',
      desc: 'parentPayQrTitle',
      args: [],
    );
  }

  /// `Expires in {time}`
  String parentPayQrExpiresIn(String time) {
    return Intl.message(
      'Expires in $time',
      name: 'parentPayQrExpiresIn',
      desc: 'parentPayQrExpiresIn',
      args: [time],
    );
  }

  /// `Scan with your banking app`
  String get parentPayQrScanHint {
    return Intl.message(
      'Scan with your banking app',
      name: 'parentPayQrScanHint',
      desc: 'parentPayQrScanHint',
      args: [],
    );
  }

  /// `Transfer using the details below.`
  String get parentPayQrNoQr {
    return Intl.message(
      'Transfer using the details below.',
      name: 'parentPayQrNoQr',
      desc: 'parentPayQrNoQr',
      args: [],
    );
  }

  /// `VietQR code`
  String get parentPayQrSemantics {
    return Intl.message(
      'VietQR code',
      name: 'parentPayQrSemantics',
      desc: 'parentPayQrSemantics',
      args: [],
    );
  }

  /// `When done, tap the button below.`
  String get parentPayQrWaiting {
    return Intl.message(
      'When done, tap the button below.',
      name: 'parentPayQrWaiting',
      desc: 'parentPayQrWaiting',
      args: [],
    );
  }

  /// `Checking…`
  String get parentPayQrChecking {
    return Intl.message(
      'Checking…',
      name: 'parentPayQrChecking',
      desc: 'parentPayQrChecking',
      args: [],
    );
  }

  /// `No transfer yet. The app will check again in {seconds} s.`
  String parentPayQrNotFound(int seconds) {
    return Intl.message(
      'No transfer yet. The app will check again in $seconds s.',
      name: 'parentPayQrNotFound',
      desc: 'parentPayQrNotFound',
      args: [seconds],
    );
  }

  /// `No transfer yet. We keep reconciling in the background.`
  String get parentPayQrExhausted {
    return Intl.message(
      'No transfer yet. We keep reconciling in the background.',
      name: 'parentPayQrExhausted',
      desc: 'parentPayQrExhausted',
      args: [],
    );
  }

  /// `Account no.`
  String get parentPayQrAccount {
    return Intl.message(
      'Account no.',
      name: 'parentPayQrAccount',
      desc: 'parentPayQrAccount',
      args: [],
    );
  }

  /// `Amount`
  String get parentPayQrAmount {
    return Intl.message(
      'Amount',
      name: 'parentPayQrAmount',
      desc: 'parentPayQrAmount',
      args: [],
    );
  }

  /// `Description`
  String get parentPayQrContent {
    return Intl.message(
      'Description',
      name: 'parentPayQrContent',
      desc: 'parentPayQrContent',
      args: [],
    );
  }

  /// `Copy {label}`
  String parentPayQrCopy(String label) {
    return Intl.message(
      'Copy $label',
      name: 'parentPayQrCopy',
      desc: 'parentPayQrCopy',
      args: [label],
    );
  }

  /// `{label} copied`
  String parentPayQrCopied(String label) {
    return Intl.message(
      '$label copied',
      name: 'parentPayQrCopied',
      desc: 'parentPayQrCopied',
      args: [label],
    );
  }

  /// `I've transferred`
  String get parentPayQrConfirm {
    return Intl.message(
      'I\'ve transferred',
      name: 'parentPayQrConfirm',
      desc: 'parentPayQrConfirm',
      args: [],
    );
  }

  /// `Check again`
  String get parentPayQrRecheck {
    return Intl.message(
      'Check again',
      name: 'parentPayQrRecheck',
      desc: 'parentPayQrRecheck',
      args: [],
    );
  }

  /// `Couldn't create the payment code`
  String get parentPayQrCreateFailed {
    return Intl.message(
      'Couldn\'t create the payment code',
      name: 'parentPayQrCreateFailed',
      desc: 'parentPayQrCreateFailed',
      args: [],
    );
  }

  /// `This order can no longer be paid.`
  String get parentPayQrNotPayable {
    return Intl.message(
      'This order can no longer be paid.',
      name: 'parentPayQrNotPayable',
      desc: 'parentPayQrNotPayable',
      args: [],
    );
  }

  /// `The course is now in your child's account.`
  String get parentPayResultSuccessText {
    return Intl.message(
      'The course is now in your child\'s account.',
      name: 'parentPayResultSuccessText',
      desc: 'parentPayResultSuccessText',
      args: [],
    );
  }

  /// `Order`
  String get parentPayResultOrderCode {
    return Intl.message(
      'Order',
      name: 'parentPayResultOrderCode',
      desc: 'parentPayResultOrderCode',
      args: [],
    );
  }

  /// `Back to Tuition`
  String get parentPayBackToTuition {
    return Intl.message(
      'Back to Tuition',
      name: 'parentPayBackToTuition',
      desc: 'parentPayBackToTuition',
      args: [],
    );
  }

  /// `QR code expired`
  String get parentPayResultExpiredTitle {
    return Intl.message(
      'QR code expired',
      name: 'parentPayResultExpiredTitle',
      desc: 'parentPayResultExpiredTitle',
      args: [],
    );
  }

  /// `View order`
  String get parentPayViewOrder {
    return Intl.message(
      'View order',
      name: 'parentPayViewOrder',
      desc: 'parentPayViewOrder',
      args: [],
    );
  }

  /// `Couldn't check yet`
  String get parentPayResultErrorTitle {
    return Intl.message(
      'Couldn\'t check yet',
      name: 'parentPayResultErrorTitle',
      desc: 'parentPayResultErrorTitle',
      args: [],
    );
  }

  /// `Money you sent is safe. Try again in a few minutes.`
  String get parentPayResultErrorText {
    return Intl.message(
      'Money you sent is safe. Try again in a few minutes.',
      name: 'parentPayResultErrorText',
      desc: 'parentPayResultErrorText',
      args: [],
    );
  }

  /// `Transaction history`
  String get parentPayHistoryTitle {
    return Intl.message(
      'Transaction history',
      name: 'parentPayHistoryTitle',
      desc: 'parentPayHistoryTitle',
      args: [],
    );
  }

  /// `No transactions`
  String get parentPayHistoryEmpty {
    return Intl.message(
      'No transactions',
      name: 'parentPayHistoryEmpty',
      desc: 'parentPayHistoryEmpty',
      args: [],
    );
  }

  /// `Month {month}`
  String parentPayMonth(int month) {
    return Intl.message(
      'Month $month',
      name: 'parentPayMonth',
      desc: 'parentPayMonth',
      args: [month],
    );
  }

  /// `M{month}`
  String parentPayMonthShort(int month) {
    return Intl.message(
      'M$month',
      name: 'parentPayMonthShort',
      desc: 'parentPayMonthShort',
      args: [month],
    );
  }

  /// `refunded`
  String get parentPayRefundedSuffix {
    return Intl.message(
      'refunded',
      name: 'parentPayRefundedSuffix',
      desc: 'parentPayRefundedSuffix',
      args: [],
    );
  }

  /// `Paid this year`
  String get parentPayHeroPaidYear {
    return Intl.message(
      'Paid this year',
      name: 'parentPayHeroPaidYear',
      desc: 'Parent tuition hero: amount paid this calendar year',
      args: [],
    );
  }

  /// `Pending orders`
  String get parentPayHeroPendingCount {
    return Intl.message(
      'Pending orders',
      name: 'parentPayHeroPendingCount',
      desc: 'Parent tuition hero: number of orders waiting for payment',
      args: [],
    );
  }

  /// `{value}k`
  String parentPayAmountThousands(String value) {
    return Intl.message(
      '${value}k',
      name: 'parentPayAmountThousands',
      desc: 'Short money amount in thousands',
      args: [value],
    );
  }

  /// `{value}M`
  String parentPayAmountMillions(String value) {
    return Intl.message(
      '${value}M',
      name: 'parentPayAmountMillions',
      desc: 'Short money amount in millions',
      args: [value],
    );
  }

  /// `{value}B`
  String parentPayAmountBillions(String value) {
    return Intl.message(
      '${value}B',
      name: 'parentPayAmountBillions',
      desc: 'Short money amount in billions',
      args: [value],
    );
  }

  /// `To do`
  String get parentHomeTodoTitle {
    return Intl.message(
      'To do',
      name: 'parentHomeTodoTitle',
      desc: 'Parent home: section of items needing action',
      args: [],
    );
  }

  /// `Today`
  String get parentHomeTodayTitle {
    return Intl.message(
      'Today',
      name: 'parentHomeTodayTitle',
      desc: 'Parent home: today\'s classes section',
      args: [],
    );
  }

  /// `No classes today`
  String get parentHomeTodayEmpty {
    return Intl.message(
      'No classes today',
      name: 'parentHomeTodayEmpty',
      desc: 'Parent home: no class today',
      args: [],
    );
  }

  /// `View schedule`
  String get parentHomeViewSchedule {
    return Intl.message(
      'View schedule',
      name: 'parentHomeViewSchedule',
      desc: 'Parent home: link to schedule tab',
      args: [],
    );
  }

  /// `This week`
  String get parentHomeWeekTitle {
    return Intl.message(
      'This week',
      name: 'parentHomeWeekTitle',
      desc: 'Parent home: weekly summary section',
      args: [],
    );
  }

  /// `Insights`
  String get parentHomeViewInsights {
    return Intl.message(
      'Insights',
      name: 'parentHomeViewInsights',
      desc: 'Parent home: link to insights',
      args: [],
    );
  }

  /// `avg score`
  String get parentHomeAvgScoreLabel {
    return Intl.message(
      'avg score',
      name: 'parentHomeAvgScoreLabel',
      desc: 'Parent home: label after average score value',
      args: [],
    );
  }

  /// `graded classes`
  String get parentHomeGradedClassesLabel {
    return Intl.message(
      'graded classes',
      name: 'parentHomeGradedClassesLabel',
      desc: 'Parent home: label after graded class count',
      args: [],
    );
  }

  /// `Couldn't load`
  String get parentHomeLoadFailedTitle {
    return Intl.message(
      'Couldn\'t load',
      name: 'parentHomeLoadFailedTitle',
      desc: 'Parent home: full-screen error title',
      args: [],
    );
  }

  /// `No child linked`
  String get parentHomeNoChildTitle {
    return Intl.message(
      'No child linked',
      name: 'parentHomeNoChildTitle',
      desc: 'Parent home: empty state title',
      args: [],
    );
  }

  /// `Link your child to follow their learning.`
  String get parentHomeNoChildBody {
    return Intl.message(
      'Link your child to follow their learning.',
      name: 'parentHomeNoChildBody',
      desc: 'Parent home: empty state body',
      args: [],
    );
  }

  /// `Link child`
  String get parentHomeNoChildAction {
    return Intl.message(
      'Link child',
      name: 'parentHomeNoChildAction',
      desc: 'Parent home: empty state button',
      args: [],
    );
  }

  /// `Report`
  String get parentInsightsTabReport {
    return Intl.message(
      'Report',
      name: 'parentInsightsTabReport',
      desc: 'Parent insights tab: monthly/weekly report',
      args: [],
    );
  }

  /// `Weekly`
  String get parentInsightsTabWeekly {
    return Intl.message(
      'Weekly',
      name: 'parentInsightsTabWeekly',
      desc: 'Parent insights tab: weekly notes',
      args: [],
    );
  }

  /// `Scores`
  String get parentInsightsTabScores {
    return Intl.message(
      'Scores',
      name: 'parentInsightsTabScores',
      desc: 'Parent insights tab: scores',
      args: [],
    );
  }

  /// `Time`
  String get parentInsightsTabTime {
    return Intl.message(
      'Time',
      name: 'parentInsightsTabTime',
      desc: 'Parent insights tab: study time',
      args: [],
    );
  }

  /// `Criteria`
  String get parentInsightsCriteria {
    return Intl.message(
      'Criteria',
      name: 'parentInsightsCriteria',
      desc: 'Parent insights report: criteria section',
      args: [],
    );
  }

  /// `Summary`
  String get parentInsightsSummary {
    return Intl.message(
      'Summary',
      name: 'parentInsightsSummary',
      desc: 'Parent insights report: summary section',
      args: [],
    );
  }

  /// `During the period`
  String get parentInsightsSeries {
    return Intl.message(
      'During the period',
      name: 'parentInsightsSeries',
      desc: 'Parent insights scores: series section',
      args: [],
    );
  }

  /// `Notes`
  String get parentInsightsNotes {
    return Intl.message(
      'Notes',
      name: 'parentInsightsNotes',
      desc: 'Parent insights scores: notes section',
      args: [],
    );
  }

  /// `Details`
  String get parentInsightsByBucket {
    return Intl.message(
      'Details',
      name: 'parentInsightsByBucket',
      desc: 'Parent insights time: per-bucket section',
      args: [],
    );
  }

  /// `Your children`
  String get parentAccountChildrenTitle {
    return Intl.message(
      'Your children',
      name: 'parentAccountChildrenTitle',
      desc: 'Parent account: children section title',
      args: [],
    );
  }

  /// `{count, plural, =0{No linked children} =1{1 linked child} other{{count} linked children}}`
  String parentAccountLinkedChildren(int count) {
    return Intl.plural(
      count,
      zero: 'No linked children',
      one: '1 linked child',
      other: '$count linked children',
      name: 'parentAccountLinkedChildren',
      desc: 'Parent account hero: number of linked children',
      args: [count],
    );
  }

  /// `New feedback`
  String get parentHomeLatestComment {
    return Intl.message(
      'New feedback',
      name: 'parentHomeLatestComment',
      desc: 'Parent home: section with the latest feedback',
      args: [],
    );
  }

  /// `Manage`
  String get parentAccountManage {
    return Intl.message(
      'Manage',
      name: 'parentAccountManage',
      desc: 'Parent account: link to manage children',
      args: [],
    );
  }

  /// `Linked`
  String get parentChildrenLinkedTitle {
    return Intl.message(
      'Linked',
      name: 'parentChildrenLinkedTitle',
      desc: 'Manage children: linked children section',
      args: [],
    );
  }

  /// `Pending`
  String get parentChildrenPendingTitle {
    return Intl.message(
      'Pending',
      name: 'parentChildrenPendingTitle',
      desc: 'Manage children: pending sent requests section',
      args: [],
    );
  }

  /// `Your child confirms in the app.`
  String get parentLinkEmailHelper {
    return Intl.message(
      'Your child confirms in the app.',
      name: 'parentLinkEmailHelper',
      desc: 'Link child: helper under email field',
      args: [],
    );
  }

  /// `Message`
  String get parentTeacherMessageShort {
    return Intl.message(
      'Message',
      name: 'parentTeacherMessageShort',
      desc: 'Teacher contacts: short message action',
      args: [],
    );
  }

  /// `Classes`
  String get parentLearnSectionClasses {
    return Intl.message(
      'Classes',
      name: 'parentLearnSectionClasses',
      desc: 'Learning tab: classes section',
      args: [],
    );
  }

  /// `Homework`
  String get parentLearnSectionHomework {
    return Intl.message(
      'Homework',
      name: 'parentLearnSectionHomework',
      desc: 'Learning tab: homework section',
      args: [],
    );
  }

  /// `Online courses`
  String get parentLearnSectionCourses {
    return Intl.message(
      'Online courses',
      name: 'parentLearnSectionCourses',
      desc: 'Learning tab: online courses section',
      args: [],
    );
  }

  /// `Insights`
  String get parentLearnSectionInsights {
    return Intl.message(
      'Insights',
      name: 'parentLearnSectionInsights',
      desc: 'Learning tab: insights section',
      args: [],
    );
  }

  /// `Suggestions`
  String get parentLearnSectionSuggestions {
    return Intl.message(
      'Suggestions',
      name: 'parentLearnSectionSuggestions',
      desc: 'Learning tab: suggestions section',
      args: [],
    );
  }

  /// `See more`
  String get parentLearnSeeMore {
    return Intl.message(
      'See more',
      name: 'parentLearnSeeMore',
      desc: 'Learning tab: see more action',
      args: [],
    );
  }

  /// `View suggested courses`
  String get parentLearnViewSuggested {
    return Intl.message(
      'View suggested courses',
      name: 'parentLearnViewSuggested',
      desc: 'Learning: open suggested courses',
      args: [],
    );
  }

  /// `Feedback`
  String get parentLearnTabReport {
    return Intl.message(
      'Feedback',
      name: 'parentLearnTabReport',
      desc: 'Insights shortcut: report tab',
      args: [],
    );
  }

  /// `Weekly`
  String get parentLearnTabWeekly {
    return Intl.message(
      'Weekly',
      name: 'parentLearnTabWeekly',
      desc: 'Insights shortcut: weekly tab',
      args: [],
    );
  }

  /// `Scores`
  String get parentLearnTabScores {
    return Intl.message(
      'Scores',
      name: 'parentLearnTabScores',
      desc: 'Insights shortcut: scores tab',
      args: [],
    );
  }

  /// `Time`
  String get parentLearnTabTime {
    return Intl.message(
      'Time',
      name: 'parentLearnTabTime',
      desc: 'Insights shortcut: time tab',
      args: [],
    );
  }

  /// `{count} to submit`
  String parentLearnHomeworkToSubmit(int count) {
    return Intl.message(
      '$count to submit',
      name: 'parentLearnHomeworkToSubmit',
      desc: 'Learning tab: homework to submit',
      args: [count],
    );
  }

  /// `{count} overdue`
  String parentLearnHomeworkOverdue(int count) {
    return Intl.message(
      '$count overdue',
      name: 'parentLearnHomeworkOverdue',
      desc: 'Learning tab: overdue homework count',
      args: [count],
    );
  }

  /// `{count} not submitted`
  String parentLearnHomeworkNotSubmitted(int count) {
    return Intl.message(
      '$count not submitted',
      name: 'parentLearnHomeworkNotSubmitted',
      desc: 'Learning tab: homework not yet submitted (incl. overdue)',
      args: [count],
    );
  }

  /// `{count} awaiting review`
  String parentLearnHomeworkAwaitingReview(int count) {
    return Intl.message(
      '$count awaiting review',
      name: 'parentLearnHomeworkAwaitingReview',
      desc: 'Learning tab: submitted homework awaiting grade or not passed',
      args: [count],
    );
  }

  /// `Submitted, awaiting grade or not passed`
  String get parentLearnHomeworkAwaitingReviewHint {
    return Intl.message(
      'Submitted, awaiting grade or not passed',
      name: 'parentLearnHomeworkAwaitingReviewHint',
      desc: 'Learning tab: subtitle of awaiting review homework row',
      args: [],
    );
  }

  /// `sessions`
  String get parentLearnStatSessions {
    return Intl.message(
      'sessions',
      name: 'parentLearnStatSessions',
      desc: 'Class detail: sessions stat label',
      args: [],
    );
  }

  /// `Sessions`
  String get parentLearnSectionSessions {
    return Intl.message(
      'Sessions',
      name: 'parentLearnSectionSessions',
      desc: 'Class detail: sessions section',
      args: [],
    );
  }

  /// `To submit`
  String get parentLearnFilterToSubmit {
    return Intl.message(
      'To submit',
      name: 'parentLearnFilterToSubmit',
      desc: 'Homework filter: not submitted yet',
      args: [],
    );
  }

  /// `Due`
  String get parentLearnDueLabel {
    return Intl.message(
      'Due',
      name: 'parentLearnDueLabel',
      desc: 'Homework detail: due label',
      args: [],
    );
  }

  /// `Submission`
  String get parentLearnSubmissionLabel {
    return Intl.message(
      'Submission',
      name: 'parentLearnSubmissionLabel',
      desc: 'Homework detail: submission label',
      args: [],
    );
  }

  /// `Assignment`
  String get parentLearnSectionRequirements {
    return Intl.message(
      'Assignment',
      name: 'parentLearnSectionRequirements',
      desc: 'Homework detail: requirements section',
      args: [],
    );
  }

  /// `Child's work`
  String get parentLearnSectionChildWork {
    return Intl.message(
      'Child\'s work',
      name: 'parentLearnSectionChildWork',
      desc: 'Homework detail: child submission section',
      args: [],
    );
  }

  /// `Remind child`
  String get parentLearnRemindChild {
    return Intl.message(
      'Remind child',
      name: 'parentLearnRemindChild',
      desc: 'Homework detail: copy reminder for child',
      args: [],
    );
  }

  /// `avg. progress`
  String get parentLearnStatAverage {
    return Intl.message(
      'avg. progress',
      name: 'parentLearnStatAverage',
      desc: 'Progress: average stat label',
      args: [],
    );
  }

  /// `enrolled courses`
  String get parentLearnStatEnrolled {
    return Intl.message(
      'enrolled courses',
      name: 'parentLearnStatEnrolled',
      desc: 'Progress: enrolled stat label',
      args: [],
    );
  }

  /// `Not submitted`
  String get parentLearnHeroNotSubmitted {
    return Intl.message(
      'Not submitted',
      name: 'parentLearnHeroNotSubmitted',
      desc: 'Learning tab hero: count of homework not submitted yet',
      args: [],
    );
  }

  /// `Homeroom teacher note`
  String get parentLearnHomeroomNote {
    return Intl.message(
      'Homeroom teacher note',
      name: 'parentLearnHomeroomNote',
      desc: 'Progress: homeroom note section',
      args: [],
    );
  }

  /// `Suggested courses`
  String get parentLearnRecommendedTitle {
    return Intl.message(
      'Suggested courses',
      name: 'parentLearnRecommendedTitle',
      desc: 'Recommended courses title',
      args: [],
    );
  }

  /// `Attendance {rate}%`
  String parentScheduleQuickAttendance(int rate) {
    return Intl.message(
      'Attendance $rate%',
      name: 'parentScheduleQuickAttendance',
      desc: 'Schedule tab quick link to attendance with rate',
      args: [rate],
    );
  }

  /// `No classes`
  String get parentScheduleEmptyWeekTitle {
    return Intl.message(
      'No classes',
      name: 'parentScheduleEmptyWeekTitle',
      desc: 'Schedule tab: no sessions for the rest of the week',
      args: [],
    );
  }

  /// `No more classes this week.`
  String get parentScheduleEmptyWeekBody {
    return Intl.message(
      'No more classes this week.',
      name: 'parentScheduleEmptyWeekBody',
      desc: 'Schedule tab empty week body',
      args: [],
    );
  }

  /// `Previous week`
  String get parentSchedulePrevWeek {
    return Intl.message(
      'Previous week',
      name: 'parentSchedulePrevWeek',
      desc: 'Tooltip: go to previous week',
      args: [],
    );
  }

  /// `Next week`
  String get parentScheduleNextWeek {
    return Intl.message(
      'Next week',
      name: 'parentScheduleNextWeek',
      desc: 'Tooltip: go to next week',
      args: [],
    );
  }

  /// `Today`
  String get parentScheduleDayToday {
    return Intl.message(
      'Today',
      name: 'parentScheduleDayToday',
      desc: 'Day header for today in schedule list',
      args: [],
    );
  }

  /// `{weekday} {date}`
  String parentScheduleDayHeader(String weekday, String date) {
    return Intl.message(
      '$weekday $date',
      name: 'parentScheduleDayHeader',
      desc: 'Day header: weekday + dd/MM',
      args: [weekday, date],
    );
  }

  /// `Class session`
  String get parentSessionDetailTitle {
    return Intl.message(
      'Class session',
      name: 'parentSessionDetailTitle',
      desc: 'Parent session detail app bar title',
      args: [],
    );
  }

  /// `Upcoming`
  String get parentSessionStatusUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'parentSessionStatusUpcoming',
      desc: 'Session status: upcoming',
      args: [],
    );
  }

  /// `In progress`
  String get parentSessionStatusLive {
    return Intl.message(
      'In progress',
      name: 'parentSessionStatusLive',
      desc: 'Session status: in progress',
      args: [],
    );
  }

  /// `Cancelled`
  String get parentSessionStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'parentSessionStatusCancelled',
      desc: 'Session status: cancelled',
      args: [],
    );
  }

  /// `Leave pending`
  String get parentSessionLeavePending {
    return Intl.message(
      'Leave pending',
      name: 'parentSessionLeavePending',
      desc: 'Session status when an absence request is pending',
      args: [],
    );
  }

  /// `Leave approved`
  String get parentSessionLeaveApproved {
    return Intl.message(
      'Leave approved',
      name: 'parentSessionLeaveApproved',
      desc: 'Session status when an absence request is approved',
      args: [],
    );
  }

  /// `Time`
  String get parentSessionKvTime {
    return Intl.message(
      'Time',
      name: 'parentSessionKvTime',
      desc: 'Session detail label: time',
      args: [],
    );
  }

  /// `Room`
  String get parentSessionKvRoom {
    return Intl.message(
      'Room',
      name: 'parentSessionKvRoom',
      desc: 'Session detail label: room or platform',
      args: [],
    );
  }

  /// `Teacher`
  String get parentSessionKvTeacher {
    return Intl.message(
      'Teacher',
      name: 'parentSessionKvTeacher',
      desc: 'Session detail label: teacher',
      args: [],
    );
  }

  /// `Child`
  String get parentSessionKvChild {
    return Intl.message(
      'Child',
      name: 'parentSessionKvChild',
      desc: 'Session detail label: child',
      args: [],
    );
  }

  /// `Quick quiz`
  String get parentSessionKvQuiz {
    return Intl.message(
      'Quick quiz',
      name: 'parentSessionKvQuiz',
      desc: 'Session detail label: quiz score',
      args: [],
    );
  }

  /// `Note`
  String get parentSessionKvNote {
    return Intl.message(
      'Note',
      name: 'parentSessionKvNote',
      desc: 'Session detail label: reschedule/cancel note',
      args: [],
    );
  }

  /// `Content`
  String get parentSessionContentTitle {
    return Intl.message(
      'Content',
      name: 'parentSessionContentTitle',
      desc: 'Session detail section: content',
      args: [],
    );
  }

  /// `Teacher's comment`
  String get parentSessionCommentTitle {
    return Intl.message(
      'Teacher\'s comment',
      name: 'parentSessionCommentTitle',
      desc: 'Session detail section: teacher comment',
      args: [],
    );
  }

  /// `Request leave for this class`
  String get parentSessionRequestLeave {
    return Intl.message(
      'Request leave for this class',
      name: 'parentSessionRequestLeave',
      desc: 'Session detail footer: request absence',
      args: [],
    );
  }

  /// `View request`
  String get parentSessionViewRequest {
    return Intl.message(
      'View request',
      name: 'parentSessionViewRequest',
      desc: 'Session detail footer: view absence request',
      args: [],
    );
  }

  /// `Message {name}`
  String parentSessionMessageNamed(String name) {
    return Intl.message(
      'Message $name',
      name: 'parentSessionMessageNamed',
      desc: 'Session detail footer: message teacher',
      args: [name],
    );
  }

  /// `sessions`
  String get parentAttendanceSessionsUnit {
    return Intl.message(
      'sessions',
      name: 'parentAttendanceSessionsUnit',
      desc: 'Attendance inline stat unit after x/y',
      args: [],
    );
  }

  /// `attendance`
  String get parentAttendanceRateUnit {
    return Intl.message(
      'attendance',
      name: 'parentAttendanceRateUnit',
      desc: 'Attendance inline stat unit after percent',
      args: [],
    );
  }

  /// `No request sent`
  String get parentAttendanceNotExcused {
    return Intl.message(
      'No request sent',
      name: 'parentAttendanceNotExcused',
      desc: 'Attendance popover: absent without request',
      args: [],
    );
  }

  /// `Send a late request`
  String get parentAttendanceRequestLate {
    return Intl.message(
      'Send a late request',
      name: 'parentAttendanceRequestLate',
      desc: 'Attendance popover link to absence form',
      args: [],
    );
  }

  /// `Sent requests ({count})`
  String parentAttendanceSentRequests(int count) {
    return Intl.message(
      'Sent requests ($count)',
      name: 'parentAttendanceSentRequests',
      desc: 'Attendance link to absence list with count',
      args: [count],
    );
  }

  /// `Sent requests`
  String get parentAttendanceSentRequestsPlain {
    return Intl.message(
      'Sent requests',
      name: 'parentAttendanceSentRequestsPlain',
      desc: 'Attendance link to absence list',
      args: [],
    );
  }

  /// `{status}, {date}`
  String parentAttendanceCellLabel(String status, String date) {
    return Intl.message(
      '$status, $date',
      name: 'parentAttendanceCellLabel',
      desc: 'Semantics label for one attendance cell',
      args: [status, date],
    );
  }

  /// `Absence requests`
  String get parentAbsenceListTitle {
    return Intl.message(
      'Absence requests',
      name: 'parentAbsenceListTitle',
      desc: 'Absence request list title',
      args: [],
    );
  }

  /// `Class to miss`
  String get parentAbsenceFormSessionLabel {
    return Intl.message(
      'Class to miss',
      name: 'parentAbsenceFormSessionLabel',
      desc: 'Absence form field label: session',
      args: [],
    );
  }

  /// `Note`
  String get parentAbsenceFormNoteLabel {
    return Intl.message(
      'Note',
      name: 'parentAbsenceFormNoteLabel',
      desc: 'Absence form field label: note',
      args: [],
    );
  }

  /// `Sick`
  String get parentAbsenceReasonSick {
    return Intl.message(
      'Sick',
      name: 'parentAbsenceReasonSick',
      desc: 'Absence reason chip',
      args: [],
    );
  }

  /// `Family matters`
  String get parentAbsenceReasonFamily {
    return Intl.message(
      'Family matters',
      name: 'parentAbsenceReasonFamily',
      desc: 'Absence reason chip',
      args: [],
    );
  }

  /// `Exams`
  String get parentAbsenceReasonExam {
    return Intl.message(
      'Exams',
      name: 'parentAbsenceReasonExam',
      desc: 'Absence reason chip',
      args: [],
    );
  }

  /// `Other`
  String get parentAbsenceReasonOther {
    return Intl.message(
      'Other',
      name: 'parentAbsenceReasonOther',
      desc: 'Absence reason chip',
      args: [],
    );
  }

  /// `Search classes, homework, courses, orders`
  String get parentSearchHint {
    return Intl.message(
      'Search classes, homework, courses, orders',
      name: 'parentSearchHint',
      desc: 'Search field hint on parent search',
      args: [],
    );
  }

  /// `Recent`
  String get parentSearchRecent {
    return Intl.message(
      'Recent',
      name: 'parentSearchRecent',
      desc: 'Recent searches header',
      args: [],
    );
  }

  /// `Clear`
  String get parentSearchClearRecent {
    return Intl.message(
      'Clear',
      name: 'parentSearchClearRecent',
      desc: 'Clear recent searches',
      args: [],
    );
  }

  /// `Clear search`
  String get parentSearchClearQuery {
    return Intl.message(
      'Clear search',
      name: 'parentSearchClearQuery',
      desc: 'Tooltip: clear the search field',
      args: [],
    );
  }

  /// `All`
  String get parentSearchFilterAll {
    return Intl.message(
      'All',
      name: 'parentSearchFilterAll',
      desc: 'Filter chip',
      args: [],
    );
  }

  /// `Classes`
  String get parentSearchFilterClasses {
    return Intl.message(
      'Classes',
      name: 'parentSearchFilterClasses',
      desc: 'Filter chip / group header',
      args: [],
    );
  }

  /// `Homework`
  String get parentSearchFilterHomework {
    return Intl.message(
      'Homework',
      name: 'parentSearchFilterHomework',
      desc: 'Filter chip / group header',
      args: [],
    );
  }

  /// `Courses`
  String get parentSearchFilterCourses {
    return Intl.message(
      'Courses',
      name: 'parentSearchFilterCourses',
      desc: 'Filter chip / group header',
      args: [],
    );
  }

  /// `Orders`
  String get parentSearchFilterOrders {
    return Intl.message(
      'Orders',
      name: 'parentSearchFilterOrders',
      desc: 'Filter chip / group header',
      args: [],
    );
  }

  /// `No results`
  String get parentSearchNoResults {
    return Intl.message(
      'No results',
      name: 'parentSearchNoResults',
      desc: 'Empty search result',
      args: [],
    );
  }

  /// `Couldn't load your children's data`
  String get parentSearchLoadFailed {
    return Intl.message(
      'Couldn\'t load your children\'s data',
      name: 'parentSearchLoadFailed',
      desc: 'Search data load error',
      args: [],
    );
  }

  /// `Some data couldn't be loaded`
  String get parentSearchPartialFailed {
    return Intl.message(
      'Some data couldn\'t be loaded',
      name: 'parentSearchPartialFailed',
      desc: 'Some search sources failed',
      args: [],
    );
  }

  /// `Try again`
  String get parentSearchRetry {
    return Intl.message(
      'Try again',
      name: 'parentSearchRetry',
      desc: 'Retry button',
      args: [],
    );
  }

  /// `{name} is learning · {percent}%`
  String parentCourseChildLearning(String name, String percent) {
    return Intl.message(
      '$name is learning · $percent%',
      name: 'parentCourseChildLearning',
      desc: 'Parent course detail: child owns the course, with progress',
      args: [name, percent],
    );
  }

  /// `{name} has an order awaiting payment.`
  String parentCoursePendingOrder(String name) {
    return Intl.message(
      '$name has an order awaiting payment.',
      name: 'parentCoursePendingOrder',
      desc: 'Parent course detail: child has a pending order for this course',
      args: [name],
    );
  }

  /// `Trial`
  String get parentCourseTrialLesson {
    return Intl.message(
      'Trial',
      name: 'parentCourseTrialLesson',
      desc: 'Parent course detail: lesson open for trial',
      args: [],
    );
  }

  /// `Next session`
  String get parentHomeNextSession {
    return Intl.message(
      'Next session',
      name: 'parentHomeNextSession',
      desc: 'Parent home: label of the next class session block',
      args: [],
    );
  }

  /// `See all ({count})`
  String parentHomeViewAllCount(String count) {
    return Intl.message(
      'See all ($count)',
      name: 'parentHomeViewAllCount',
      desc: 'Parent home: link opening the full to-do sheet',
      args: [count],
    );
  }

  /// `To do ({count})`
  String parentHomeTodoAllTitle(String count) {
    return Intl.message(
      'To do ($count)',
      name: 'parentHomeTodoAllTitle',
      desc: 'Parent home: title of the full to-do sheet',
      args: [count],
    );
  }

  /// `Absent: {className}`
  String parentHomeAbsentClass(String className) {
    return Intl.message(
      'Absent: $className',
      name: 'parentHomeAbsentClass',
      desc: 'Parent home: to-do row for an unexcused absence',
      args: [className],
    );
  }

  /// `Tuition {amount}`
  String parentHomeTuitionAmount(String amount) {
    return Intl.message(
      'Tuition $amount',
      name: 'parentHomeTuitionAmount',
      desc: 'Parent home: to-do row for an order awaiting payment',
      args: [amount],
    );
  }

  /// `Sessions left this week`
  String get parentScheduleStatWeekSessions {
    return Intl.message(
      'Sessions left this week',
      name: 'parentScheduleStatWeekSessions',
      desc: 'Parent schedule hero stat: number of sessions this week',
      args: [],
    );
  }

  /// `Unexcused absences`
  String get parentScheduleStatUnexcused {
    return Intl.message(
      'Unexcused absences',
      name: 'parentScheduleStatUnexcused',
      desc: 'Parent schedule/attendance stat: absences without approved leave',
      args: [],
    );
  }

  /// `Sessions`
  String get parentAttendanceStatSessions {
    return Intl.message(
      'Sessions',
      name: 'parentAttendanceStatSessions',
      desc: 'Parent attendance summary stat: total sessions',
      args: [],
    );
  }

  /// `{attended}/{total} sessions attended`
  String parentAttendanceSummarySub(int attended, int total) {
    return Intl.message(
      '$attended/$total sessions attended',
      name: 'parentAttendanceSummarySub',
      desc: 'Parent attendance summary subtitle',
      args: [attended, total],
    );
  }

  /// `Class`
  String get parentSessionKvClass {
    return Intl.message(
      'Class',
      name: 'parentSessionKvClass',
      desc: 'Session detail key-value label: class',
      args: [],
    );
  }

  /// `Leave`
  String get parentHomeShortcutAbsence {
    return Intl.message(
      'Leave',
      name: 'parentHomeShortcutAbsence',
      desc: 'Parent home shortcut: open the leave request form',
      args: [],
    );
  }

  /// `Homework`
  String get parentHomeShortcutHomework {
    return Intl.message(
      'Homework',
      name: 'parentHomeShortcutHomework',
      desc: 'Parent home shortcut: open the child\'s homework list',
      args: [],
    );
  }

  /// `Message`
  String get parentHomeShortcutMessage {
    return Intl.message(
      'Message',
      name: 'parentHomeShortcutMessage',
      desc: 'Parent home shortcut: open the child\'s teachers to message',
      args: [],
    );
  }

  /// `All good, nothing to do`
  String get parentHomeAllClear {
    return Intl.message(
      'All good, nothing to do',
      name: 'parentHomeAllClear',
      desc:
          'Parent home: shown in the to-do section when there is nothing to handle',
      args: [],
    );
  }

  /// `This week`
  String get parentHomeThisWeek {
    return Intl.message(
      'This week',
      name: 'parentHomeThisWeek',
      desc: 'Parent home: section title of the weekly attendance strip',
      args: [],
    );
  }

  /// `{done}/{total} sessions`
  String parentHomeWeekSessions(int done, int total) {
    return Intl.message(
      '$done/$total sessions',
      name: 'parentHomeWeekSessions',
      desc: 'Parent home: link with sessions held / total sessions this week',
      args: [done, total],
    );
  }

  /// `Upcoming`
  String get parentHomeWeekUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'parentHomeWeekUpcoming',
      desc:
          'Parent home week strip: accessibility label of a day with an upcoming session',
      args: [],
    );
  }

  /// `No session`
  String get parentHomeWeekNoSession {
    return Intl.message(
      'No session',
      name: 'parentHomeWeekNoSession',
      desc:
          'Parent home week strip: accessibility label of a day without sessions',
      args: [],
    );
  }

  /// `Create`
  String get teacherCreateShort {
    return Intl.message(
      'Create',
      name: 'teacherCreateShort',
      desc: '',
      args: [],
    );
  }

  /// `Show amounts`
  String get teacherMoneyShow {
    return Intl.message(
      'Show amounts',
      name: 'teacherMoneyShow',
      desc: '',
      args: [],
    );
  }

  /// `Hide amounts`
  String get teacherMoneyHide {
    return Intl.message(
      'Hide amounts',
      name: 'teacherMoneyHide',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get teacherRequestPending {
    return Intl.message(
      'Pending',
      name: 'teacherRequestPending',
      desc: '',
      args: [],
    );
  }

  /// `Approved`
  String get teacherRequestApproved {
    return Intl.message(
      'Approved',
      name: 'teacherRequestApproved',
      desc: '',
      args: [],
    );
  }

  /// `Rejected`
  String get teacherRequestRejected {
    return Intl.message(
      'Rejected',
      name: 'teacherRequestRejected',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get teacherRequestCancelled {
    return Intl.message(
      'Cancelled',
      name: 'teacherRequestCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Absence requests`
  String get teacherAbsenceTitle {
    return Intl.message(
      'Absence requests',
      name: 'teacherAbsenceTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get teacherAbsenceTabPending {
    return Intl.message(
      'Pending',
      name: 'teacherAbsenceTabPending',
      desc: '',
      args: [],
    );
  }

  /// `Processed`
  String get teacherAbsenceTabDone {
    return Intl.message(
      'Processed',
      name: 'teacherAbsenceTabDone',
      desc: '',
      args: [],
    );
  }

  /// `All classes`
  String get teacherAbsenceAllClasses {
    return Intl.message(
      'All classes',
      name: 'teacherAbsenceAllClasses',
      desc: '',
      args: [],
    );
  }

  /// `No pending requests`
  String get teacherAbsenceEmptyPending {
    return Intl.message(
      'No pending requests',
      name: 'teacherAbsenceEmptyPending',
      desc: '',
      args: [],
    );
  }

  /// `No processed requests yet`
  String get teacherAbsenceEmptyDone {
    return Intl.message(
      'No processed requests yet',
      name: 'teacherAbsenceEmptyDone',
      desc: '',
      args: [],
    );
  }

  /// `Approve request?`
  String get teacherAbsenceApproveTitle {
    return Intl.message(
      'Approve request?',
      name: 'teacherAbsenceApproveTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} will be marked excused for {date}.`
  String teacherAbsenceApproveMessage(String name, String date) {
    return Intl.message(
      '$name will be marked excused for $date.',
      name: 'teacherAbsenceApproveMessage',
      desc: '',
      args: [name, date],
    );
  }

  /// `Reject request?`
  String get teacherAbsenceRejectTitle {
    return Intl.message(
      'Reject request?',
      name: 'teacherAbsenceRejectTitle',
      desc: '',
      args: [],
    );
  }

  /// `The parent will see your reason.`
  String get teacherAbsenceRejectMessage {
    return Intl.message(
      'The parent will see your reason.',
      name: 'teacherAbsenceRejectMessage',
      desc: '',
      args: [],
    );
  }

  /// `Approve`
  String get teacherAbsenceApprove {
    return Intl.message(
      'Approve',
      name: 'teacherAbsenceApprove',
      desc: '',
      args: [],
    );
  }

  /// `Reject`
  String get teacherAbsenceReject {
    return Intl.message(
      'Reject',
      name: 'teacherAbsenceReject',
      desc: '',
      args: [],
    );
  }

  /// `Note (optional)`
  String get teacherAbsenceNoteOptional {
    return Intl.message(
      'Note (optional)',
      name: 'teacherAbsenceNoteOptional',
      desc: '',
      args: [],
    );
  }

  /// `Rejection reason`
  String get teacherAbsenceRejectReason {
    return Intl.message(
      'Rejection reason',
      name: 'teacherAbsenceRejectReason',
      desc: '',
      args: [],
    );
  }

  /// `Request approved`
  String get teacherAbsenceApproved {
    return Intl.message(
      'Request approved',
      name: 'teacherAbsenceApproved',
      desc: '',
      args: [],
    );
  }

  /// `Request rejected`
  String get teacherAbsenceRejected {
    return Intl.message(
      'Request rejected',
      name: 'teacherAbsenceRejected',
      desc: '',
      args: [],
    );
  }

  /// `Session`
  String get teacherAbsenceSession {
    return Intl.message(
      'Session',
      name: 'teacherAbsenceSession',
      desc: '',
      args: [],
    );
  }

  /// `Parent`
  String get teacherAbsenceParent {
    return Intl.message(
      'Parent',
      name: 'teacherAbsenceParent',
      desc: '',
      args: [],
    );
  }

  /// `Sent`
  String get teacherAbsenceSentAt {
    return Intl.message(
      'Sent',
      name: 'teacherAbsenceSentAt',
      desc: '',
      args: [],
    );
  }

  /// `Reason`
  String get teacherAbsenceReason {
    return Intl.message(
      'Reason',
      name: 'teacherAbsenceReason',
      desc: '',
      args: [],
    );
  }

  /// `Your note`
  String get teacherAbsenceYourNote {
    return Intl.message(
      'Your note',
      name: 'teacherAbsenceYourNote',
      desc: '',
      args: [],
    );
  }

  /// `{className} · Session {number}`
  String teacherClassSessionLabel(String className, String number) {
    return Intl.message(
      '$className · Session $number',
      name: 'teacherClassSessionLabel',
      desc: '',
      args: [className, number],
    );
  }

  /// `Students`
  String get teacherStudentsTitle {
    return Intl.message(
      'Students',
      name: 'teacherStudentsTitle',
      desc: '',
      args: [],
    );
  }

  /// `No students yet`
  String get teacherStudentsEmpty {
    return Intl.message(
      'No students yet',
      name: 'teacherStudentsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Search students`
  String get teacherStudentsSearch {
    return Intl.message(
      'Search students',
      name: 'teacherStudentsSearch',
      desc: '',
      args: [],
    );
  }

  /// `No matching students`
  String get teacherStudentsNoMatch {
    return Intl.message(
      'No matching students',
      name: 'teacherStudentsNoMatch',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get teacherFilterAll {
    return Intl.message('All', name: 'teacherFilterAll', desc: '', args: []);
  }

  /// `Studying`
  String get teacherStudentActive {
    return Intl.message(
      'Studying',
      name: 'teacherStudentActive',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get teacherStudentGraduated {
    return Intl.message(
      'Completed',
      name: 'teacherStudentGraduated',
      desc: '',
      args: [],
    );
  }

  /// `Classes`
  String get teacherStudentClasses {
    return Intl.message(
      'Classes',
      name: 'teacherStudentClasses',
      desc: '',
      args: [],
    );
  }

  /// `Parent contact`
  String get teacherStudentParent {
    return Intl.message(
      'Parent contact',
      name: 'teacherStudentParent',
      desc: '',
      args: [],
    );
  }

  /// `Message student`
  String get teacherStudentMessage {
    return Intl.message(
      'Message student',
      name: 'teacherStudentMessage',
      desc: '',
      args: [],
    );
  }

  /// `Assignments`
  String get teacherAssignmentsTitle {
    return Intl.message(
      'Assignments',
      name: 'teacherAssignmentsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose a class`
  String get teacherAssignmentsPickClass {
    return Intl.message(
      'Choose a class',
      name: 'teacherAssignmentsPickClass',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get teacherAssignmentsOpen {
    return Intl.message(
      'Open',
      name: 'teacherAssignmentsOpen',
      desc: '',
      args: [],
    );
  }

  /// `Closed`
  String get teacherAssignmentsClosed {
    return Intl.message(
      'Closed',
      name: 'teacherAssignmentsClosed',
      desc: '',
      args: [],
    );
  }

  /// `due {date}`
  String teacherAssignmentsDue(String date) {
    return Intl.message(
      'due $date',
      name: 'teacherAssignmentsDue',
      desc: '',
      args: [date],
    );
  }

  /// `Teaching`
  String get teacherDrawerTeaching {
    return Intl.message(
      'Teaching',
      name: 'teacherDrawerTeaching',
      desc: '',
      args: [],
    );
  }

  /// `Students`
  String get teacherDrawerStudents {
    return Intl.message(
      'Students',
      name: 'teacherDrawerStudents',
      desc: '',
      args: [],
    );
  }

  /// `Reports`
  String get teacherDrawerReports {
    return Intl.message(
      'Reports',
      name: 'teacherDrawerReports',
      desc: '',
      args: [],
    );
  }

  /// `Assignments`
  String get teacherDrawerAssignments {
    return Intl.message(
      'Assignments',
      name: 'teacherDrawerAssignments',
      desc: '',
      args: [],
    );
  }

  /// `Online classes`
  String get teacherDrawerLive {
    return Intl.message(
      'Online classes',
      name: 'teacherDrawerLive',
      desc: '',
      args: [],
    );
  }

  /// `Contests`
  String get teacherDrawerContests {
    return Intl.message(
      'Contests',
      name: 'teacherDrawerContests',
      desc: '',
      args: [],
    );
  }

  /// `Manage students`
  String get teacherDrawerManageStudents {
    return Intl.message(
      'Manage students',
      name: 'teacherDrawerManageStudents',
      desc: '',
      args: [],
    );
  }

  /// `Absence requests`
  String get teacherDrawerAbsence {
    return Intl.message(
      'Absence requests',
      name: 'teacherDrawerAbsence',
      desc: '',
      args: [],
    );
  }

  /// `Statistics`
  String get teacherDrawerStats {
    return Intl.message(
      'Statistics',
      name: 'teacherDrawerStats',
      desc: '',
      args: [],
    );
  }

  /// `Teacher · {place}`
  String teacherDrawerRole(String place) {
    return Intl.message(
      'Teacher · $place',
      name: 'teacherDrawerRole',
      desc: '',
      args: [place],
    );
  }

  /// `Needs attention`
  String get teacherHomeTodo {
    return Intl.message(
      'Needs attention',
      name: 'teacherHomeTodo',
      desc: '',
      args: [],
    );
  }

  /// `{count} absence requests`
  String teacherHomeAbsenceCount(int count) {
    return Intl.message(
      '$count absence requests',
      name: 'teacherHomeAbsenceCount',
      desc: '',
      args: [count],
    );
  }

  /// `Take attendance: {name}`
  String teacherHomeAttendanceFor(String name) {
    return Intl.message(
      'Take attendance: $name',
      name: 'teacherHomeAttendanceFor',
      desc: '',
      args: [name],
    );
  }

  /// `{time} session is over`
  String teacherHomeSessionEnded(String time) {
    return Intl.message(
      '$time session is over',
      name: 'teacherHomeSessionEnded',
      desc: '',
      args: [time],
    );
  }

  /// `Not marked`
  String get teacherHomeUnmarked {
    return Intl.message(
      'Not marked',
      name: 'teacherHomeUnmarked',
      desc: '',
      args: [],
    );
  }

  /// `No sessions today.`
  String get teacherHomeNoSessionToday {
    return Intl.message(
      'No sessions today.',
      name: 'teacherHomeNoSessionToday',
      desc: '',
      args: [],
    );
  }

  /// `sessions`
  String get teacherHomeSessionsWord {
    return Intl.message(
      'sessions',
      name: 'teacherHomeSessionsWord',
      desc: '',
      args: [],
    );
  }

  /// `done`
  String get teacherHomeDoneWord {
    return Intl.message(
      'done',
      name: 'teacherHomeDoneWord',
      desc: '',
      args: [],
    );
  }

  /// `Overlaps`
  String get teacherHomeOverlap {
    return Intl.message(
      'Overlaps',
      name: 'teacherHomeOverlap',
      desc: '',
      args: [],
    );
  }

  /// `Teaching now`
  String get teacherHomeTeachingNow {
    return Intl.message(
      'Teaching now',
      name: 'teacherHomeTeachingNow',
      desc: '',
      args: [],
    );
  }

  /// `Take attendance`
  String get teacherHomeTakeAttendance {
    return Intl.message(
      'Take attendance',
      name: 'teacherHomeTakeAttendance',
      desc: '',
      args: [],
    );
  }

  /// `Live session`
  String get teacherSchedNewLive {
    return Intl.message(
      'Live session',
      name: 'teacherSchedNewLive',
      desc: '',
      args: [],
    );
  }

  /// `Overlap`
  String get teacherSchedConflict {
    return Intl.message(
      'Overlap',
      name: 'teacherSchedConflict',
      desc: '',
      args: [],
    );
  }

  /// `No sessions`
  String get teacherSchedEmpty {
    return Intl.message(
      'No sessions',
      name: 'teacherSchedEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Session {n}`
  String teacherSchedSessionNo(int n) {
    return Intl.message(
      'Session $n',
      name: 'teacherSchedSessionNo',
      desc: '',
      args: [n],
    );
  }

  /// `Online`
  String get teacherSchedOnline {
    return Intl.message(
      'Online',
      name: 'teacherSchedOnline',
      desc: '',
      args: [],
    );
  }

  /// `Room {room}`
  String teacherSchedRoomValue(String room) {
    return Intl.message(
      'Room $room',
      name: 'teacherSchedRoomValue',
      desc: '',
      args: [room],
    );
  }

  /// `Upcoming`
  String get teacherSchedUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'teacherSchedUpcoming',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get teacherSchedInProgress {
    return Intl.message(
      'In progress',
      name: 'teacherSchedInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get teacherSchedDone {
    return Intl.message('Done', name: 'teacherSchedDone', desc: '', args: []);
  }

  /// `Cancelled`
  String get teacherSchedCancelled {
    return Intl.message(
      'Cancelled',
      name: 'teacherSchedCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Planned`
  String get teacherSchedProjected {
    return Intl.message(
      'Planned',
      name: 'teacherSchedProjected',
      desc: '',
      args: [],
    );
  }

  /// `Session`
  String get teacherSchedTitle {
    return Intl.message(
      'Session',
      name: 'teacherSchedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get teacherSchedTime {
    return Intl.message('Time', name: 'teacherSchedTime', desc: '', args: []);
  }

  /// `Room`
  String get teacherSchedRoom {
    return Intl.message('Room', name: 'teacherSchedRoom', desc: '', args: []);
  }

  /// `Class`
  String get teacherSchedClass {
    return Intl.message('Class', name: 'teacherSchedClass', desc: '', args: []);
  }

  /// `Students`
  String get teacherSchedHeadcount {
    return Intl.message(
      'Students',
      name: 'teacherSchedHeadcount',
      desc: '',
      args: [],
    );
  }

  /// `Attendance`
  String get teacherSchedAttendance {
    return Intl.message(
      'Attendance',
      name: 'teacherSchedAttendance',
      desc: '',
      args: [],
    );
  }

  /// `Reason`
  String get teacherSchedReason {
    return Intl.message(
      'Reason',
      name: 'teacherSchedReason',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get teacherSchedContent {
    return Intl.message(
      'Content',
      name: 'teacherSchedContent',
      desc: '',
      args: [],
    );
  }

  /// `Absence requests`
  String get teacherSchedAbsence {
    return Intl.message(
      'Absence requests',
      name: 'teacherSchedAbsence',
      desc: '',
      args: [],
    );
  }

  /// `Class live session`
  String get teacherSchedLiveOfClass {
    return Intl.message(
      'Class live session',
      name: 'teacherSchedLiveOfClass',
      desc: '',
      args: [],
    );
  }

  /// `Not started`
  String get teacherSchedLiveNotStarted {
    return Intl.message(
      'Not started',
      name: 'teacherSchedLiveNotStarted',
      desc: '',
      args: [],
    );
  }

  /// `Live`
  String get teacherSchedLiveBtn {
    return Intl.message(
      'Live',
      name: 'teacherSchedLiveBtn',
      desc: '',
      args: [],
    );
  }

  /// `Edit attendance`
  String get teacherSchedEditAttendance {
    return Intl.message(
      'Edit attendance',
      name: 'teacherSchedEditAttendance',
      desc: '',
      args: [],
    );
  }

  /// `Edit session`
  String get teacherSchedEditSession {
    return Intl.message(
      'Edit session',
      name: 'teacherSchedEditSession',
      desc: '',
      args: [],
    );
  }

  /// `Request leave for this session`
  String get teacherSchedRequestLeave {
    return Intl.message(
      'Request leave for this session',
      name: 'teacherSchedRequestLeave',
      desc: '',
      args: [],
    );
  }

  /// `Cancel session`
  String get teacherSchedCancelSession {
    return Intl.message(
      'Cancel session',
      name: 'teacherSchedCancelSession',
      desc: '',
      args: [],
    );
  }

  /// `Cancel this session?`
  String get teacherSchedCancelTitle {
    return Intl.message(
      'Cancel this session?',
      name: 'teacherSchedCancelTitle',
      desc: '',
      args: [],
    );
  }

  /// `Students and parents will see the session as cancelled.`
  String get teacherSchedCancelMessage {
    return Intl.message(
      'Students and parents will see the session as cancelled.',
      name: 'teacherSchedCancelMessage',
      desc: '',
      args: [],
    );
  }

  /// `Keep session`
  String get teacherSchedKeepSession {
    return Intl.message(
      'Keep session',
      name: 'teacherSchedKeepSession',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get teacherSchedMore {
    return Intl.message('More', name: 'teacherSchedMore', desc: '', args: []);
  }

  /// `Schedule a live session`
  String get teacherSchedCreateLive {
    return Intl.message(
      'Schedule a live session',
      name: 'teacherSchedCreateLive',
      desc: '',
      args: [],
    );
  }

  /// `Class live sessions`
  String get teacherSchedClassLives {
    return Intl.message(
      'Class live sessions',
      name: 'teacherSchedClassLives',
      desc: '',
      args: [],
    );
  }

  /// `Open live session`
  String get teacherSchedOpenLive {
    return Intl.message(
      'Open live session',
      name: 'teacherSchedOpenLive',
      desc: '',
      args: [],
    );
  }

  /// `{count} present`
  String teacherAttCountPresent(int count) {
    return Intl.message(
      '$count present',
      name: 'teacherAttCountPresent',
      desc: '',
      args: [count],
    );
  }

  /// `{count} late`
  String teacherAttCountLate(int count) {
    return Intl.message(
      '$count late',
      name: 'teacherAttCountLate',
      desc: '',
      args: [count],
    );
  }

  /// `{count} absent`
  String teacherAttCountAbsent(int count) {
    return Intl.message(
      '$count absent',
      name: 'teacherAttCountAbsent',
      desc: '',
      args: [count],
    );
  }

  /// `{count} excused`
  String teacherAttCountExcused(int count) {
    return Intl.message(
      '$count excused',
      name: 'teacherAttCountExcused',
      desc: '',
      args: [count],
    );
  }

  /// `Late`
  String get teacherAttLate {
    return Intl.message('Late', name: 'teacherAttLate', desc: '', args: []);
  }

  /// `Not marked`
  String get teacherAttUnmarked {
    return Intl.message(
      'Not marked',
      name: 'teacherAttUnmarked',
      desc: '',
      args: [],
    );
  }

  /// `Search students`
  String get teacherAttSearch {
    return Intl.message(
      'Search students',
      name: 'teacherAttSearch',
      desc: '',
      args: [],
    );
  }

  /// `All {count}`
  String teacherAttAll(int count) {
    return Intl.message(
      'All $count',
      name: 'teacherAttAll',
      desc: '',
      args: [count],
    );
  }

  /// `Exceptions {count}`
  String teacherAttExceptions(int count) {
    return Intl.message(
      'Exceptions $count',
      name: 'teacherAttExceptions',
      desc: '',
      args: [count],
    );
  }

  /// `Whole class present`
  String get teacherAttAllPresent {
    return Intl.message(
      'Whole class present',
      name: 'teacherAttAllPresent',
      desc: '',
      args: [],
    );
  }

  /// `Then tap absent or late students to change them.`
  String get teacherAttAllPresentHint {
    return Intl.message(
      'Then tap absent or late students to change them.',
      name: 'teacherAttAllPresentHint',
      desc: '',
      args: [],
    );
  }

  /// `Marked {count} students: Present`
  String teacherAttAllPresentDone(int count) {
    return Intl.message(
      'Marked $count students: Present',
      name: 'teacherAttAllPresentDone',
      desc: '',
      args: [count],
    );
  }

  /// `{count} students not marked`
  String teacherAttRemaining(int count) {
    return Intl.message(
      '$count students not marked',
      name: 'teacherAttRemaining',
      desc: '',
      args: [count],
    );
  }

  /// `Set whole class`
  String get teacherAttSetAll {
    return Intl.message(
      'Set whole class',
      name: 'teacherAttSetAll',
      desc: '',
      args: [],
    );
  }

  /// `Applies to all {count} students. Saved only when you tap Save.`
  String teacherAttSetAllMessage(int count) {
    return Intl.message(
      'Applies to all $count students. Saved only when you tap Save.',
      name: 'teacherAttSetAllMessage',
      desc: '',
      args: [count],
    );
  }

  /// `Note (optional)`
  String get teacherAttNoteOptional {
    return Intl.message(
      'Note (optional)',
      name: 'teacherAttNoteOptional',
      desc: '',
      args: [],
    );
  }

  /// `{name}: {status}. Tap to change`
  String teacherAttRowHint(String name, String status) {
    return Intl.message(
      '$name: $status. Tap to change',
      name: 'teacherAttRowHint',
      desc: '',
      args: [name, status],
    );
  }

  /// `Approved absence request`
  String get teacherAttExcusedByRequest {
    return Intl.message(
      'Approved absence request',
      name: 'teacherAttExcusedByRequest',
      desc: '',
      args: [],
    );
  }

  /// `Offline · you can keep marking, saved on this device`
  String get teacherAttOfflineBanner {
    return Intl.message(
      'Offline · you can keep marking, saved on this device',
      name: 'teacherAttOfflineBanner',
      desc: '',
      args: [],
    );
  }

  /// `Save when online`
  String get teacherAttSaveWhenOnline {
    return Intl.message(
      'Save when online',
      name: 'teacherAttSaveWhenOnline',
      desc: '',
      args: [],
    );
  }

  /// `Saved on this device · sends automatically when online`
  String get teacherAttPendingBanner {
    return Intl.message(
      'Saved on this device · sends automatically when online',
      name: 'teacherAttPendingBanner',
      desc: '',
      args: [],
    );
  }

  /// `Waiting to send…`
  String get teacherAttPendingButton {
    return Intl.message(
      'Waiting to send…',
      name: 'teacherAttPendingButton',
      desc: '',
      args: [],
    );
  }

  /// `Saved on this device`
  String get teacherAttLocalSaved {
    return Intl.message(
      'Saved on this device',
      name: 'teacherAttLocalSaved',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't send · data is kept on this device`
  String get teacherAttFailedBanner {
    return Intl.message(
      'Couldn\'t send · data is kept on this device',
      name: 'teacherAttFailedBanner',
      desc: '',
      args: [],
    );
  }

  /// `Retry sending`
  String get teacherAttRetry {
    return Intl.message(
      'Retry sending',
      name: 'teacherAttRetry',
      desc: '',
      args: [],
    );
  }

  /// `Attendance already saved`
  String get teacherAttConflictTitle {
    return Intl.message(
      'Attendance already saved',
      name: 'teacherAttConflictTitle',
      desc: '',
      args: [],
    );
  }

  /// `Someone else just saved this session. Load the latest, then change only the students you need.`
  String get teacherAttConflictMessage {
    return Intl.message(
      'Someone else just saved this session. Load the latest, then change only the students you need.',
      name: 'teacherAttConflictMessage',
      desc: '',
      args: [],
    );
  }

  /// `Load latest`
  String get teacherAttConflictLoad {
    return Intl.message(
      'Load latest',
      name: 'teacherAttConflictLoad',
      desc: '',
      args: [],
    );
  }

  /// `Attendance opens when the session starts ({time})`
  String teacherAttNotStarted(String time) {
    return Intl.message(
      'Attendance opens when the session starts ($time)',
      name: 'teacherAttNotStarted',
      desc: '',
      args: [time],
    );
  }

  /// `This class has no students yet`
  String get teacherAttNoStudents {
    return Intl.message(
      'This class has no students yet',
      name: 'teacherAttNoStudents',
      desc: '',
      args: [],
    );
  }

  /// `Keep editing`
  String get teacherAttStay {
    return Intl.message(
      'Keep editing',
      name: 'teacherAttStay',
      desc: '',
      args: [],
    );
  }

  /// `Leave requests`
  String get teacherLeaveTitle {
    return Intl.message(
      'Leave requests',
      name: 'teacherLeaveTitle',
      desc: '',
      args: [],
    );
  }

  /// `Request leave`
  String get teacherLeaveNew {
    return Intl.message(
      'Request leave',
      name: 'teacherLeaveNew',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get teacherLeaveAll {
    return Intl.message('All', name: 'teacherLeaveAll', desc: '', args: []);
  }

  /// `Pending`
  String get teacherLeavePending {
    return Intl.message(
      'Pending',
      name: 'teacherLeavePending',
      desc: '',
      args: [],
    );
  }

  /// `Approved`
  String get teacherLeaveApproved {
    return Intl.message(
      'Approved',
      name: 'teacherLeaveApproved',
      desc: '',
      args: [],
    );
  }

  /// `Rejected`
  String get teacherLeaveRejected {
    return Intl.message(
      'Rejected',
      name: 'teacherLeaveRejected',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get teacherLeaveCancelledStatus {
    return Intl.message(
      'Cancelled',
      name: 'teacherLeaveCancelledStatus',
      desc: '',
      args: [],
    );
  }

  /// `No requests yet`
  String get teacherLeaveEmpty {
    return Intl.message(
      'No requests yet',
      name: 'teacherLeaveEmpty',
      desc: '',
      args: [],
    );
  }

  /// `{reason} · substitute: {name}`
  String teacherLeaveSubstituteSub(String reason, String name) {
    return Intl.message(
      '$reason · substitute: $name',
      name: 'teacherLeaveSubstituteSub',
      desc: '',
      args: [reason, name],
    );
  }

  /// `Cancel request`
  String get teacherLeaveCancel {
    return Intl.message(
      'Cancel request',
      name: 'teacherLeaveCancel',
      desc: '',
      args: [],
    );
  }

  /// `Cancel this leave request?`
  String get teacherLeaveCancelTitle {
    return Intl.message(
      'Cancel this leave request?',
      name: 'teacherLeaveCancelTitle',
      desc: '',
      args: [],
    );
  }

  /// `Keep request`
  String get teacherLeaveKeep {
    return Intl.message(
      'Keep request',
      name: 'teacherLeaveKeep',
      desc: '',
      args: [],
    );
  }

  /// `Request cancelled`
  String get teacherLeaveCancelDone {
    return Intl.message(
      'Request cancelled',
      name: 'teacherLeaveCancelDone',
      desc: '',
      args: [],
    );
  }

  /// `Session`
  String get teacherLeaveSession {
    return Intl.message(
      'Session',
      name: 'teacherLeaveSession',
      desc: '',
      args: [],
    );
  }

  /// `Only your upcoming sessions can be chosen`
  String get teacherLeaveSessionHint {
    return Intl.message(
      'Only your upcoming sessions can be chosen',
      name: 'teacherLeaveSessionHint',
      desc: '',
      args: [],
    );
  }

  /// `Choose a session`
  String get teacherLeavePickSession {
    return Intl.message(
      'Choose a session',
      name: 'teacherLeavePickSession',
      desc: '',
      args: [],
    );
  }

  /// `No upcoming sessions`
  String get teacherLeaveNoSessions {
    return Intl.message(
      'No upcoming sessions',
      name: 'teacherLeaveNoSessions',
      desc: '',
      args: [],
    );
  }

  /// `Reason`
  String get teacherLeaveReason {
    return Intl.message(
      'Reason',
      name: 'teacherLeaveReason',
      desc: '',
      args: [],
    );
  }

  /// `Enter a reason`
  String get teacherLeaveReasonRequired {
    return Intl.message(
      'Enter a reason',
      name: 'teacherLeaveReasonRequired',
      desc: '',
      args: [],
    );
  }

  /// `Substitute teacher (optional)`
  String get teacherLeaveSubstitute {
    return Intl.message(
      'Substitute teacher (optional)',
      name: 'teacherLeaveSubstitute',
      desc: '',
      args: [],
    );
  }

  /// `None`
  String get teacherLeaveNoSubstitute {
    return Intl.message(
      'None',
      name: 'teacherLeaveNoSubstitute',
      desc: '',
      args: [],
    );
  }

  /// `Send request`
  String get teacherLeaveSubmit {
    return Intl.message(
      'Send request',
      name: 'teacherLeaveSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Leave request sent`
  String get teacherLeaveSent {
    return Intl.message(
      'Leave request sent',
      name: 'teacherLeaveSent',
      desc: '',
      args: [],
    );
  }

  /// `New live session`
  String get teacherSchedLiveNewTitle {
    return Intl.message(
      'New live session',
      name: 'teacherSchedLiveNewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get teacherSchedLiveTitleField {
    return Intl.message(
      'Title',
      name: 'teacherSchedLiveTitleField',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get teacherSchedDate {
    return Intl.message('Date', name: 'teacherSchedDate', desc: '', args: []);
  }

  /// `Time`
  String get teacherSchedStartTime {
    return Intl.message(
      'Time',
      name: 'teacherSchedStartTime',
      desc: '',
      args: [],
    );
  }

  /// `End`
  String get teacherSchedEndTime {
    return Intl.message('End', name: 'teacherSchedEndTime', desc: '', args: []);
  }

  /// `Location (optional)`
  String get teacherSchedLocation {
    return Intl.message(
      'Location (optional)',
      name: 'teacherSchedLocation',
      desc: '',
      args: [],
    );
  }

  /// `Start now`
  String get teacherSchedStartNow {
    return Intl.message(
      'Start now',
      name: 'teacherSchedStartNow',
      desc: '',
      args: [],
    );
  }

  /// `Schedule`
  String get teacherSchedSchedule {
    return Intl.message(
      'Schedule',
      name: 'teacherSchedSchedule',
      desc: '',
      args: [],
    );
  }

  /// `Live session scheduled`
  String get teacherSchedLiveScheduled {
    return Intl.message(
      'Live session scheduled',
      name: 'teacherSchedLiveScheduled',
      desc: '',
      args: [],
    );
  }

  /// `Enter at least 3 characters`
  String get teacherSchedTitleInvalid {
    return Intl.message(
      'Enter at least 3 characters',
      name: 'teacherSchedTitleInvalid',
      desc: '',
      args: [],
    );
  }

  /// `End time must be after the start time.`
  String get teacherSchedEndAfterStart {
    return Intl.message(
      'End time must be after the start time.',
      name: 'teacherSchedEndAfterStart',
      desc: '',
      args: [],
    );
  }

  /// `Pick a time in the future.`
  String get teacherSchedFutureOnly {
    return Intl.message(
      'Pick a time in the future.',
      name: 'teacherSchedFutureOnly',
      desc: '',
      args: [],
    );
  }

  /// `Choose a class`
  String get teacherSchedPickClass {
    return Intl.message(
      'Choose a class',
      name: 'teacherSchedPickClass',
      desc: '',
      args: [],
    );
  }

  /// `Repeats weekly`
  String get teacherSchedRepeatWeekly {
    return Intl.message(
      'Repeats weekly',
      name: 'teacherSchedRepeatWeekly',
      desc: '',
      args: [],
    );
  }

  /// `Delete recurring schedule`
  String get teacherSchedDeleteRecurring {
    return Intl.message(
      'Delete recurring schedule',
      name: 'teacherSchedDeleteRecurring',
      desc: '',
      args: [],
    );
  }

  /// `Delete this recurring schedule?`
  String get teacherSchedDeleteTitle {
    return Intl.message(
      'Delete this recurring schedule?',
      name: 'teacherSchedDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `New sessions won't be created from this schedule any more.`
  String get teacherSchedDeleteMessage {
    return Intl.message(
      'New sessions won\'t be created from this schedule any more.',
      name: 'teacherSchedDeleteMessage',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get teacherSchedDelete {
    return Intl.message(
      'Delete',
      name: 'teacherSchedDelete',
      desc: '',
      args: [],
    );
  }

  /// `Schedule saved`
  String get teacherSchedSaved {
    return Intl.message(
      'Schedule saved',
      name: 'teacherSchedSaved',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get teacherSchedSave {
    return Intl.message('Save', name: 'teacherSchedSave', desc: '', args: []);
  }

  /// `{count} students`
  String teacherClassStudentsCount(int count) {
    return Intl.message(
      '$count students',
      name: 'teacherClassStudentsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} requests`
  String teacherClassPendingRequests(int count) {
    return Intl.message(
      '$count requests',
      name: 'teacherClassPendingRequests',
      desc: '',
      args: [count],
    );
  }

  /// `No classes yet`
  String get teacherClassesEmptyNewTitle {
    return Intl.message(
      'No classes yet',
      name: 'teacherClassesEmptyNewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Create a personal class to teach on your own, or wait for your workplace to assign you.`
  String get teacherClassesEmptyNewText {
    return Intl.message(
      'Create a personal class to teach on your own, or wait for your workplace to assign you.',
      name: 'teacherClassesEmptyNewText',
      desc: '',
      args: [],
    );
  }

  /// `No classes assigned`
  String get teacherClassesEmptyAssignedTitle {
    return Intl.message(
      'No classes assigned',
      name: 'teacherClassesEmptyAssignedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Class`
  String get teacherClassTitle {
    return Intl.message('Class', name: 'teacherClassTitle', desc: '', args: []);
  }

  /// `Sessions`
  String get teacherClassTabSessionsShort {
    return Intl.message(
      'Sessions',
      name: 'teacherClassTabSessionsShort',
      desc: '',
      args: [],
    );
  }

  /// `Students`
  String get teacherClassTabStudentsShort {
    return Intl.message(
      'Students',
      name: 'teacherClassTabStudentsShort',
      desc: '',
      args: [],
    );
  }

  /// `students`
  String get teacherClassStatStudents {
    return Intl.message(
      'students',
      name: 'teacherClassStatStudents',
      desc: '',
      args: [],
    );
  }

  /// `sessions taught`
  String get teacherClassStatTaught {
    return Intl.message(
      'sessions taught',
      name: 'teacherClassStatTaught',
      desc: '',
      args: [],
    );
  }

  /// `assignments`
  String get teacherClassStatAssignments {
    return Intl.message(
      'assignments',
      name: 'teacherClassStatAssignments',
      desc: '',
      args: [],
    );
  }

  /// `To do`
  String get teacherClassTodo {
    return Intl.message('To do', name: 'teacherClassTodo', desc: '', args: []);
  }

  /// `{count} pending`
  String teacherClassAbsencePending(int count) {
    return Intl.message(
      '$count pending',
      name: 'teacherClassAbsencePending',
      desc: '',
      args: [count],
    );
  }

  /// `New`
  String get teacherClassNew {
    return Intl.message('New', name: 'teacherClassNew', desc: '', args: []);
  }

  /// `Next session`
  String get teacherClassNextSession {
    return Intl.message(
      'Next session',
      name: 'teacherClassNextSession',
      desc: '',
      args: [],
    );
  }

  /// `Tracking`
  String get teacherClassTrack {
    return Intl.message(
      'Tracking',
      name: 'teacherClassTrack',
      desc: '',
      args: [],
    );
  }

  /// `Gradebook`
  String get teacherClassGradebookRow {
    return Intl.message(
      'Gradebook',
      name: 'teacherClassGradebookRow',
      desc: '',
      args: [],
    );
  }

  /// `{count} columns`
  String teacherClassGradebookSub(int count) {
    return Intl.message(
      '$count columns',
      name: 'teacherClassGradebookSub',
      desc: '',
      args: [count],
    );
  }

  /// `Term attendance`
  String get teacherClassAttendanceRow {
    return Intl.message(
      'Term attendance',
      name: 'teacherClassAttendanceRow',
      desc: '',
      args: [],
    );
  }

  /// `Add teacher`
  String get teacherClassAddTeacher {
    return Intl.message(
      'Add teacher',
      name: 'teacherClassAddTeacher',
      desc: '',
      args: [],
    );
  }

  /// `Add student`
  String get teacherClassAddStudent {
    return Intl.message(
      'Add student',
      name: 'teacherClassAddStudent',
      desc: '',
      args: [],
    );
  }

  /// `{role} · you`
  String teacherClassYou(String role) {
    return Intl.message(
      '$role · you',
      name: 'teacherClassYou',
      desc: '',
      args: [role],
    );
  }

  /// `Upcoming`
  String get teacherClassUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'teacherClassUpcoming',
      desc: '',
      args: [],
    );
  }

  /// `Held`
  String get teacherClassPast {
    return Intl.message('Held', name: 'teacherClassPast', desc: '', args: []);
  }

  /// `Fixed schedule`
  String get teacherClassFixedSchedule {
    return Intl.message(
      'Fixed schedule',
      name: 'teacherClassFixedSchedule',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get teacherClassAdd {
    return Intl.message('Add', name: 'teacherClassAdd', desc: '', args: []);
  }

  /// `+ Session`
  String get teacherClassAddSession {
    return Intl.message(
      '+ Session',
      name: 'teacherClassAddSession',
      desc: '',
      args: [],
    );
  }

  /// `Session {number}`
  String teacherClassSessionTitle(String number) {
    return Intl.message(
      'Session $number',
      name: 'teacherClassSessionTitle',
      desc: '',
      args: [number],
    );
  }

  /// `Today`
  String get teacherClassToday {
    return Intl.message('Today', name: 'teacherClassToday', desc: '', args: []);
  }

  /// `joined {date}`
  String teacherClassJoinedOn(String date) {
    return Intl.message(
      'joined $date',
      name: 'teacherClassJoinedOn',
      desc: '',
      args: [date],
    );
  }

  /// `More actions`
  String get teacherClassMoreActions {
    return Intl.message(
      'More actions',
      name: 'teacherClassMoreActions',
      desc: '',
      args: [],
    );
  }

  /// `Remove {name} from the class?`
  String teacherClassRemoveTitle(String name) {
    return Intl.message(
      'Remove $name from the class?',
      name: 'teacherClassRemoveTitle',
      desc: '',
      args: [name],
    );
  }

  /// `You can add them again later.`
  String get teacherClassRemoveMessage {
    return Intl.message(
      'You can add them again later.',
      name: 'teacherClassRemoveMessage',
      desc: '',
      args: [],
    );
  }

  /// `Search by name`
  String get teacherClassSearchPeople {
    return Intl.message(
      'Search by name',
      name: 'teacherClassSearchPeople',
      desc: '',
      args: [],
    );
  }

  /// `Added to class`
  String get teacherClassAdded {
    return Intl.message(
      'Added to class',
      name: 'teacherClassAdded',
      desc: '',
      args: [],
    );
  }

  /// `Removed from class`
  String get teacherClassRemoved {
    return Intl.message(
      'Removed from class',
      name: 'teacherClassRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Class archived, view only.`
  String get teacherClassArchivedReadOnly {
    return Intl.message(
      'Class archived, view only.',
      name: 'teacherClassArchivedReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `Due {date}`
  String teacherClassAssignmentDue(String date) {
    return Intl.message(
      'Due $date',
      name: 'teacherClassAssignmentDue',
      desc: '',
      args: [date],
    );
  }

  /// `End date must not be before the start date.`
  String get teacherClassDateInvalid {
    return Intl.message(
      'End date must not be before the start date.',
      name: 'teacherClassDateInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Class saved`
  String get teacherClassSaved {
    return Intl.message(
      'Class saved',
      name: 'teacherClassSaved',
      desc: '',
      args: [],
    );
  }

  /// `Edit class`
  String get teacherClassEditShort {
    return Intl.message(
      'Edit class',
      name: 'teacherClassEditShort',
      desc: '',
      args: [],
    );
  }

  /// `Attendance · {name}`
  String teacherClassAttTitle(String name) {
    return Intl.message(
      'Attendance · $name',
      name: 'teacherClassAttTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Attendance`
  String get teacherClassAttTitleShort {
    return Intl.message(
      'Attendance',
      name: 'teacherClassAttTitleShort',
      desc: '',
      args: [],
    );
  }

  /// `present`
  String get teacherClassAttPresent {
    return Intl.message(
      'present',
      name: 'teacherClassAttPresent',
      desc: '',
      args: [],
    );
  }

  /// `sessions`
  String get teacherClassAttSessions {
    return Intl.message(
      'sessions',
      name: 'teacherClassAttSessions',
      desc: '',
      args: [],
    );
  }

  /// `need attention`
  String get teacherClassAttAttention {
    return Intl.message(
      'need attention',
      name: 'teacherClassAttAttention',
      desc: '',
      args: [],
    );
  }

  /// `By student`
  String get teacherClassAttByStudent {
    return Intl.message(
      'By student',
      name: 'teacherClassAttByStudent',
      desc: '',
      args: [],
    );
  }

  /// `By session`
  String get teacherClassAttBySession {
    return Intl.message(
      'By session',
      name: 'teacherClassAttBySession',
      desc: '',
      args: [],
    );
  }

  /// `Needs attention {count}`
  String teacherClassAttAttentionChip(int count) {
    return Intl.message(
      'Needs attention $count',
      name: 'teacherClassAttAttentionChip',
      desc: '',
      args: [count],
    );
  }

  /// `Absent {count}`
  String teacherClassAttAbsent(int count) {
    return Intl.message(
      'Absent $count',
      name: 'teacherClassAttAbsent',
      desc: '',
      args: [count],
    );
  }

  /// `Late {count}`
  String teacherClassAttLate(int count) {
    return Intl.message(
      'Late $count',
      name: 'teacherClassAttLate',
      desc: '',
      args: [count],
    );
  }

  /// `Excused {count}`
  String teacherClassAttExcused(int count) {
    return Intl.message(
      'Excused $count',
      name: 'teacherClassAttExcused',
      desc: '',
      args: [count],
    );
  }

  /// `Full attendance`
  String get teacherClassAttFull {
    return Intl.message(
      'Full attendance',
      name: 'teacherClassAttFull',
      desc: '',
      args: [],
    );
  }

  /// `Not marked yet`
  String get teacherClassAttNoData {
    return Intl.message(
      'Not marked yet',
      name: 'teacherClassAttNoData',
      desc: '',
      args: [],
    );
  }

  /// `{present}/{total} present`
  String teacherClassAttSessionSummary(String present, int total) {
    return Intl.message(
      '$present/$total present',
      name: 'teacherClassAttSessionSummary',
      desc: '',
      args: [present, total],
    );
  }

  /// `{count} absent`
  String teacherClassAttAbsentLower(int count) {
    return Intl.message(
      '$count absent',
      name: 'teacherClassAttAbsentLower',
      desc: '',
      args: [count],
    );
  }

  /// `{count} late`
  String teacherClassAttLateLower(int count) {
    return Intl.message(
      '$count late',
      name: 'teacherClassAttLateLower',
      desc: '',
      args: [count],
    );
  }

  /// `{count} excused`
  String teacherClassAttExcusedLower(int count) {
    return Intl.message(
      '$count excused',
      name: 'teacherClassAttExcusedLower',
      desc: '',
      args: [count],
    );
  }

  /// `Missing {count}`
  String teacherClassAttMissing(int count) {
    return Intl.message(
      'Missing $count',
      name: 'teacherClassAttMissing',
      desc: '',
      args: [count],
    );
  }

  /// `absent {absent}/{total} sessions`
  String teacherClassAttStudentSummary(String absent, int total) {
    return Intl.message(
      'absent $absent/$total sessions',
      name: 'teacherClassAttStudentSummary',
      desc: '',
      args: [absent, total],
    );
  }

  /// `No sessions held yet`
  String get teacherClassAttEmpty {
    return Intl.message(
      'No sessions held yet',
      name: 'teacherClassAttEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Everyone is above 90%`
  String get teacherClassAttNoAttention {
    return Intl.message(
      'Everyone is above 90%',
      name: 'teacherClassAttNoAttention',
      desc: '',
      args: [],
    );
  }

  /// `Gradebook`
  String get teacherGradebookShort {
    return Intl.message(
      'Gradebook',
      name: 'teacherGradebookShort',
      desc: '',
      args: [],
    );
  }

  /// `class avg`
  String get teacherGradeClassAvg {
    return Intl.message(
      'class avg',
      name: 'teacherGradeClassAvg',
      desc: '',
      args: [],
    );
  }

  /// `columns incomplete`
  String get teacherGradeIncomplete {
    return Intl.message(
      'columns incomplete',
      name: 'teacherGradeIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `By column`
  String get teacherGradeByColumn {
    return Intl.message(
      'By column',
      name: 'teacherGradeByColumn',
      desc: '',
      args: [],
    );
  }

  /// `By student`
  String get teacherGradeByStudent {
    return Intl.message(
      'By student',
      name: 'teacherGradeByStudent',
      desc: '',
      args: [],
    );
  }

  /// `{type} · weight {weight}`
  String teacherGradeColumnSub(String type, String weight) {
    return Intl.message(
      '$type · weight $weight',
      name: 'teacherGradeColumnSub',
      desc: '',
      args: [type, weight],
    );
  }

  /// `Not entered`
  String get teacherGradeNotEntered {
    return Intl.message(
      'Not entered',
      name: 'teacherGradeNotEntered',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get teacherGradeMore {
    return Intl.message('More', name: 'teacherGradeMore', desc: '', args: []);
  }

  /// `Calculate and finalize`
  String get teacherGradeFinalizeAction {
    return Intl.message(
      'Calculate and finalize',
      name: 'teacherGradeFinalizeAction',
      desc: '',
      args: [],
    );
  }

  /// `Calculate and finalize final grades?`
  String get teacherGradeFinalizeTitle {
    return Intl.message(
      'Calculate and finalize final grades?',
      name: 'teacherGradeFinalizeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Final grades are recalculated from saved scores. You can still edit or recalculate them afterwards.`
  String get teacherGradeFinalizeMessage {
    return Intl.message(
      'Final grades are recalculated from saved scores. You can still edit or recalculate them afterwards.',
      name: 'teacherGradeFinalizeMessage',
      desc: '',
      args: [],
    );
  }

  /// `{count} columns are not fully entered.`
  String teacherGradeFinalizeIncomplete(int count) {
    return Intl.message(
      '$count columns are not fully entered.',
      name: 'teacherGradeFinalizeIncomplete',
      desc: '',
      args: [count],
    );
  }

  /// `Calculate and finalize`
  String get teacherGradeFinalizeConfirm {
    return Intl.message(
      'Calculate and finalize',
      name: 'teacherGradeFinalizeConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Finalized`
  String get teacherGradeFinalized {
    return Intl.message(
      'Finalized',
      name: 'teacherGradeFinalized',
      desc: '',
      args: [],
    );
  }

  /// `Final grades finalized`
  String get teacherGradeFinalizedDone {
    return Intl.message(
      'Final grades finalized',
      name: 'teacherGradeFinalizedDone',
      desc: '',
      args: [],
    );
  }

  /// `No grade columns yet`
  String get teacherGradeNoColumns {
    return Intl.message(
      'No grade columns yet',
      name: 'teacherGradeNoColumns',
      desc: '',
      args: [],
    );
  }

  /// `Add column`
  String get teacherGradeAddColumn {
    return Intl.message(
      'Add column',
      name: 'teacherGradeAddColumn',
      desc: '',
      args: [],
    );
  }

  /// `Student`
  String get teacherGradeStudentCol {
    return Intl.message(
      'Student',
      name: 'teacherGradeStudentCol',
      desc: '',
      args: [],
    );
  }

  /// `Avg`
  String get teacherGradeAvg {
    return Intl.message('Avg', name: 'teacherGradeAvg', desc: '', args: []);
  }

  /// `weight {weight}`
  String teacherGradeWeightShort(String weight) {
    return Intl.message(
      'weight $weight',
      name: 'teacherGradeWeightShort',
      desc: '',
      args: [weight],
    );
  }

  /// `Tap a column to enter · "–" not entered`
  String get teacherGradeTableHint {
    return Intl.message(
      'Tap a column to enter · "–" not entered',
      name: 'teacherGradeTableHint',
      desc: '',
      args: [],
    );
  }

  /// `Weight`
  String get teacherGradeEntryWeight {
    return Intl.message(
      'Weight',
      name: 'teacherGradeEntryWeight',
      desc: '',
      args: [],
    );
  }

  /// `Scale`
  String get teacherGradeEntryScale {
    return Intl.message(
      'Scale',
      name: 'teacherGradeEntryScale',
      desc: '',
      args: [],
    );
  }

  /// `entered`
  String get teacherGradeEntryEntered {
    return Intl.message(
      'entered',
      name: 'teacherGradeEntryEntered',
      desc: '',
      args: [],
    );
  }

  /// `Max {max}`
  String teacherGradeMax(String max) {
    return Intl.message(
      'Max $max',
      name: 'teacherGradeMax',
      desc: '',
      args: [max],
    );
  }

  /// `Save grades`
  String get teacherGradeSave {
    return Intl.message(
      'Save grades',
      name: 'teacherGradeSave',
      desc: '',
      args: [],
    );
  }

  /// `Save grades ({count} errors)`
  String teacherGradeSaveErrors(int count) {
    return Intl.message(
      'Save grades ($count errors)',
      name: 'teacherGradeSaveErrors',
      desc: '',
      args: [count],
    );
  }

  /// `Grades saved`
  String get teacherGradeSaved {
    return Intl.message(
      'Grades saved',
      name: 'teacherGradeSaved',
      desc: '',
      args: [],
    );
  }

  /// `Grades not saved`
  String get teacherGradeLeaveTitle {
    return Intl.message(
      'Grades not saved',
      name: 'teacherGradeLeaveTitle',
      desc: '',
      args: [],
    );
  }

  /// `Summary`
  String get teacherGradeSummary {
    return Intl.message(
      'Summary',
      name: 'teacherGradeSummary',
      desc: '',
      args: [],
    );
  }

  /// `Final grades`
  String get teacherGradeFinalRow {
    return Intl.message(
      'Final grades',
      name: 'teacherGradeFinalRow',
      desc: '',
      args: [],
    );
  }

  /// `Calculated from weights`
  String get teacherGradeFinalRowSub {
    return Intl.message(
      'Calculated from weights',
      name: 'teacherGradeFinalRowSub',
      desc: '',
      args: [],
    );
  }

  /// `View only`
  String get teacherGradeEntryReadOnly {
    return Intl.message(
      'View only',
      name: 'teacherGradeEntryReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `Late submission`
  String get teacherAssignmentLate {
    return Intl.message(
      'Late submission',
      name: 'teacherAssignmentLate',
      desc: '',
      args: [],
    );
  }

  /// `Allowed · −{percent}%/day`
  String teacherAssignmentLateValue(String percent) {
    return Intl.message(
      'Allowed · −$percent%/day',
      name: 'teacherAssignmentLateValue',
      desc: '',
      args: [percent],
    );
  }

  /// `Languages`
  String get teacherAssignmentLanguage {
    return Intl.message(
      'Languages',
      name: 'teacherAssignmentLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Problem`
  String get teacherAssignmentStatement {
    return Intl.message(
      'Problem',
      name: 'teacherAssignmentStatement',
      desc: '',
      args: [],
    );
  }

  /// `submitted`
  String get teacherAssignmentSubmitted {
    return Intl.message(
      'submitted',
      name: 'teacherAssignmentSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `avg score`
  String get teacherAssignmentAvgScore {
    return Intl.message(
      'avg score',
      name: 'teacherAssignmentAvgScore',
      desc: '',
      args: [],
    );
  }

  /// `View submissions ({count})`
  String teacherAssignmentViewSubmissions(int count) {
    return Intl.message(
      'View submissions ($count)',
      name: 'teacherAssignmentViewSubmissions',
      desc: '',
      args: [count],
    );
  }

  /// `Unpublish`
  String get teacherAssignmentUnpublishAction {
    return Intl.message(
      'Unpublish',
      name: 'teacherAssignmentUnpublishAction',
      desc: '',
      args: [],
    );
  }

  /// `Students will no longer see this assignment. Submissions are kept.`
  String get teacherAssignmentUnpublishMessage {
    return Intl.message(
      'Students will no longer see this assignment. Submissions are kept.',
      name: 'teacherAssignmentUnpublishMessage',
      desc: '',
      args: [],
    );
  }

  /// `Assignment published`
  String get teacherAssignmentPublishedToast {
    return Intl.message(
      'Assignment published',
      name: 'teacherAssignmentPublishedToast',
      desc: '',
      args: [],
    );
  }

  /// `Start date`
  String get teacherAssignmentStartDate {
    return Intl.message(
      'Start date',
      name: 'teacherAssignmentStartDate',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get teacherAssignmentTime {
    return Intl.message(
      'Time',
      name: 'teacherAssignmentTime',
      desc: '',
      args: [],
    );
  }

  /// `−{percent}%/day · max {days} days`
  String teacherAssignmentLateSummary(String percent, String days) {
    return Intl.message(
      '−$percent%/day · max $days days',
      name: 'teacherAssignmentLateSummary',
      desc: '',
      args: [percent, days],
    );
  }

  /// `Save draft`
  String get teacherAssignmentSaveDraft {
    return Intl.message(
      'Save draft',
      name: 'teacherAssignmentSaveDraft',
      desc: '',
      args: [],
    );
  }

  /// `Saved`
  String get teacherAssignmentSaved {
    return Intl.message(
      'Saved',
      name: 'teacherAssignmentSaved',
      desc: '',
      args: [],
    );
  }

  /// `Pick date`
  String get teacherAssignmentPickDate {
    return Intl.message(
      'Pick date',
      name: 'teacherAssignmentPickDate',
      desc: '',
      args: [],
    );
  }

  /// `Late`
  String get teacherSubmissionLate {
    return Intl.message(
      'Late',
      name: 'teacherSubmissionLate',
      desc: '',
      args: [],
    );
  }

  /// `Ungraded`
  String get teacherSubmissionUngraded {
    return Intl.message(
      'Ungraded',
      name: 'teacherSubmissionUngraded',
      desc: '',
      args: [],
    );
  }

  /// `Each row is one attempt.`
  String get teacherSubmissionPerAttempt {
    return Intl.message(
      'Each row is one attempt.',
      name: 'teacherSubmissionPerAttempt',
      desc: '',
      args: [],
    );
  }

  /// `attempt {count}`
  String teacherSubmissionAttempt(int count) {
    return Intl.message(
      'attempt $count',
      name: 'teacherSubmissionAttempt',
      desc: '',
      args: [count],
    );
  }

  /// `Grading`
  String get teacherSubmissionGrading {
    return Intl.message(
      'Grading',
      name: 'teacherSubmissionGrading',
      desc: '',
      args: [],
    );
  }

  /// `Attempt {count} · {date} · {language}`
  String teacherSubmissionHeader(int count, String date, String language) {
    return Intl.message(
      'Attempt $count · $date · $language',
      name: 'teacherSubmissionHeader',
      desc: '',
      args: [count, date, language],
    );
  }

  /// `/100 points`
  String get teacherSubmissionScoreUnit {
    return Intl.message(
      '/100 points',
      name: 'teacherSubmissionScoreUnit',
      desc: '',
      args: [],
    );
  }

  /// `Code`
  String get teacherSubmissionCode {
    return Intl.message(
      'Code',
      name: 'teacherSubmissionCode',
      desc: '',
      args: [],
    );
  }

  /// `(hidden)`
  String get teacherSubmissionHiddenTest {
    return Intl.message(
      '(hidden)',
      name: 'teacherSubmissionHiddenTest',
      desc: '',
      args: [],
    );
  }

  /// `Passed`
  String get teacherSubmissionTestPassed {
    return Intl.message(
      'Passed',
      name: 'teacherSubmissionTestPassed',
      desc: '',
      args: [],
    );
  }

  /// `Wrong`
  String get teacherSubmissionTestFailed {
    return Intl.message(
      'Wrong',
      name: 'teacherSubmissionTestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Runtime error`
  String get teacherSubmissionTestError {
    return Intl.message(
      'Runtime error',
      name: 'teacherSubmissionTestError',
      desc: '',
      args: [],
    );
  }

  /// `Time limit`
  String get teacherSubmissionTestTimeout {
    return Intl.message(
      'Time limit',
      name: 'teacherSubmissionTestTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Running`
  String get teacherSubmissionTestRunning {
    return Intl.message(
      'Running',
      name: 'teacherSubmissionTestRunning',
      desc: '',
      args: [],
    );
  }

  /// `Not run`
  String get teacherSubmissionTestSkipped {
    return Intl.message(
      'Not run',
      name: 'teacherSubmissionTestSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Graded`
  String get teacherSubmissionGraded {
    return Intl.message(
      'Graded',
      name: 'teacherSubmissionGraded',
      desc: '',
      args: [],
    );
  }

  /// `Running testcases`
  String get teacherSubmissionRunning {
    return Intl.message(
      'Running testcases',
      name: 'teacherSubmissionRunning',
      desc: '',
      args: [],
    );
  }

  /// `No testcase results yet.`
  String get teacherSubmissionNoTests {
    return Intl.message(
      'No testcase results yet.',
      name: 'teacherSubmissionNoTests',
      desc: '',
      args: [],
    );
  }

  /// `Compile error`
  String get teacherSubmissionCompile {
    return Intl.message(
      'Compile error',
      name: 'teacherSubmissionCompile',
      desc: '',
      args: [],
    );
  }

  /// `late`
  String get teacherSubmissionLateBy {
    return Intl.message(
      'late',
      name: 'teacherSubmissionLateBy',
      desc: '',
      args: [],
    );
  }

  /// `M{month}`
  String teacherLeaveMonthShort(String month) {
    return Intl.message(
      'M$month',
      name: 'teacherLeaveMonthShort',
      desc: '',
      args: [month],
    );
  }

  /// `M{month}`
  String teacherClassMonthShort(String month) {
    return Intl.message(
      'M$month',
      name: 'teacherClassMonthShort',
      desc: '',
      args: [month],
    );
  }

  /// `Add content`
  String get teacherLessonAddContent {
    return Intl.message(
      'Add content',
      name: 'teacherLessonAddContent',
      desc: '',
      args: [],
    );
  }

  /// `Unanswered`
  String get teacherCourseUnanswered {
    return Intl.message(
      'Unanswered',
      name: 'teacherCourseUnanswered',
      desc: '',
      args: [],
    );
  }

  /// `Reviews`
  String get teacherCourseReviews {
    return Intl.message(
      'Reviews',
      name: 'teacherCourseReviews',
      desc: '',
      args: [],
    );
  }

  /// `Reviews`
  String get teacherCourseReviewCount {
    return Intl.message(
      'Reviews',
      name: 'teacherCourseReviewCount',
      desc: '',
      args: [],
    );
  }

  /// `No reviews yet`
  String get teacherCourseReviewEmpty {
    return Intl.message(
      'No reviews yet',
      name: 'teacherCourseReviewEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Find learner`
  String get teacherCourseMembersSearch {
    return Intl.message(
      'Find learner',
      name: 'teacherCourseMembersSearch',
      desc: '',
      args: [],
    );
  }

  /// `Learning`
  String get teacherCourseLearning {
    return Intl.message(
      'Learning',
      name: 'teacherCourseLearning',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get teacherCourseCompleted {
    return Intl.message(
      'Completed',
      name: 'teacherCourseCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Results & ranking`
  String get teacherCourseResults {
    return Intl.message(
      'Results & ranking',
      name: 'teacherCourseResults',
      desc: '',
      args: [],
    );
  }

  /// `No submissions yet`
  String get teacherCourseResultsEmpty {
    return Intl.message(
      'No submissions yet',
      name: 'teacherCourseResultsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Ranking updates as submissions arrive, including during the contest.`
  String get teacherCourseResultsHint {
    return Intl.message(
      'Ranking updates as submissions arrive, including during the contest.',
      name: 'teacherCourseResultsHint',
      desc: '',
      args: [],
    );
  }

  /// `Average`
  String get teacherCourseAverage {
    return Intl.message(
      'Average',
      name: 'teacherCourseAverage',
      desc: '',
      args: [],
    );
  }

  /// `Highest`
  String get teacherCourseHighest {
    return Intl.message(
      'Highest',
      name: 'teacherCourseHighest',
      desc: '',
      args: [],
    );
  }

  /// `Participants`
  String get teacherCourseParticipants {
    return Intl.message(
      'Participants',
      name: 'teacherCourseParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Upcoming`
  String get teacherContestPhaseUpcoming {
    return Intl.message(
      'Upcoming',
      name: 'teacherContestPhaseUpcoming',
      desc: '',
      args: [],
    );
  }

  /// `In progress`
  String get teacherContestPhaseActive {
    return Intl.message(
      'In progress',
      name: 'teacherContestPhaseActive',
      desc: '',
      args: [],
    );
  }

  /// `Ended`
  String get teacherContestPhaseEnded {
    return Intl.message(
      'Ended',
      name: 'teacherContestPhaseEnded',
      desc: '',
      args: [],
    );
  }

  /// `Finalized`
  String get teacherContestPhaseFinalized {
    return Intl.message(
      'Finalized',
      name: 'teacherContestPhaseFinalized',
      desc: '',
      args: [],
    );
  }

  /// `Rating`
  String get teacherCourseRatingFilter {
    return Intl.message(
      'Rating',
      name: 'teacherCourseRatingFilter',
      desc: '',
      args: [],
    );
  }

  /// `Teaching`
  String get teacherAccountTeaching {
    return Intl.message(
      'Teaching',
      name: 'teacherAccountTeaching',
      desc: '',
      args: [],
    );
  }

  /// `Teaching profile`
  String get teacherAccountProfessional {
    return Intl.message(
      'Teaching profile',
      name: 'teacherAccountProfessional',
      desc: '',
      args: [],
    );
  }

  /// `Public profile`
  String get teacherAccountPublicProfile {
    return Intl.message(
      'Public profile',
      name: 'teacherAccountPublicProfile',
      desc: '',
      args: [],
    );
  }

  /// `What students see`
  String get teacherAccountPublicProfileSub {
    return Intl.message(
      'What students see',
      name: 'teacherAccountPublicProfileSub',
      desc: '',
      args: [],
    );
  }

  /// `Earnings`
  String get teacherAccountEarnings {
    return Intl.message(
      'Earnings',
      name: 'teacherAccountEarnings',
      desc: '',
      args: [],
    );
  }

  /// `Needs more information`
  String get teacherProfessionalNeedsInfo {
    return Intl.message(
      'Needs more information',
      name: 'teacherProfessionalNeedsInfo',
      desc: '',
      args: [],
    );
  }

  /// `Not submitted`
  String get teacherApplicantStatusNotSent {
    return Intl.message(
      'Not submitted',
      name: 'teacherApplicantStatusNotSent',
      desc: '',
      args: [],
    );
  }

  /// `Certificates`
  String get teacherApplicantCertificateLabel {
    return Intl.message(
      'Certificates',
      name: 'teacherApplicantCertificateLabel',
      desc: '',
      args: [],
    );
  }

  /// `{n} years`
  String teacherApplicantYears(int n) {
    return Intl.message(
      '$n years',
      name: 'teacherApplicantYears',
      desc: '',
      args: [n],
    );
  }

  /// `Reason`
  String get teacherApplicantReasonTitle {
    return Intl.message(
      'Reason',
      name: 'teacherApplicantReasonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Minimum withdrawal {amount}`
  String teacherEarningsMinShort(String amount) {
    return Intl.message(
      'Minimum withdrawal $amount',
      name: 'teacherEarningsMinShort',
      desc: '',
      args: [amount],
    );
  }

  /// `total earned`
  String get teacherEarningsTotalIn {
    return Intl.message(
      'total earned',
      name: 'teacherEarningsTotalIn',
      desc: '',
      args: [],
    );
  }

  /// `paid out`
  String get teacherEarningsPaidOut {
    return Intl.message(
      'paid out',
      name: 'teacherEarningsPaidOut',
      desc: '',
      args: [],
    );
  }

  /// `Withdraw {amount}`
  String teacherEarningsWithdrawRow(String amount) {
    return Intl.message(
      'Withdraw $amount',
      name: 'teacherEarningsWithdrawRow',
      desc: '',
      args: [amount],
    );
  }

  /// `Sent {date}`
  String teacherEarningsSentOn(String date) {
    return Intl.message(
      'Sent $date',
      name: 'teacherEarningsSentOn',
      desc: '',
      args: [date],
    );
  }

  /// `Recent transactions`
  String get teacherEarningsRecent {
    return Intl.message(
      'Recent transactions',
      name: 'teacherEarningsRecent',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get teacherEarningsAll {
    return Intl.message('All', name: 'teacherEarningsAll', desc: '', args: []);
  }

  /// `Request in progress`
  String get teacherEarningsOpenRequest {
    return Intl.message(
      'Request in progress',
      name: 'teacherEarningsOpenRequest',
      desc: '',
      args: [],
    );
  }

  /// `Withdraw to {bank}`
  String teacherWalletWithdrawTo(String bank) {
    return Intl.message(
      'Withdraw to $bank',
      name: 'teacherWalletWithdrawTo',
      desc: '',
      args: [bank],
    );
  }

  /// `Order {order} · {date}`
  String teacherWalletOrderOn(String order, String date) {
    return Intl.message(
      'Order $order · $date',
      name: 'teacherWalletOrderOn',
      desc: '',
      args: [order, date],
    );
  }

  /// `History`
  String get teacherWalletHistoryTitle {
    return Intl.message(
      'History',
      name: 'teacherWalletHistoryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Transactions`
  String get teacherWalletTabTransactions {
    return Intl.message(
      'Transactions',
      name: 'teacherWalletTabTransactions',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawals`
  String get teacherWalletTabWithdrawals {
    return Intl.message(
      'Withdrawals',
      name: 'teacherWalletTabWithdrawals',
      desc: '',
      args: [],
    );
  }

  /// `Course income`
  String get teacherWalletIncomeKind {
    return Intl.message(
      'Course income',
      name: 'teacherWalletIncomeKind',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal`
  String get teacherWalletWithdrawalKind {
    return Intl.message(
      'Withdrawal',
      name: 'teacherWalletWithdrawalKind',
      desc: '',
      args: [],
    );
  }

  /// `Transfer ID`
  String get teacherWalletTransferIdLabel {
    return Intl.message(
      'Transfer ID',
      name: 'teacherWalletTransferIdLabel',
      desc: '',
      args: [],
    );
  }

  /// `Sent at`
  String get teacherWalletSentAt {
    return Intl.message(
      'Sent at',
      name: 'teacherWalletSentAt',
      desc: '',
      args: [],
    );
  }

  /// `Processed at`
  String get teacherWalletProcessedAt {
    return Intl.message(
      'Processed at',
      name: 'teacherWalletProcessedAt',
      desc: '',
      args: [],
    );
  }

  /// `Course`
  String get teacherWalletCourseLabel {
    return Intl.message(
      'Course',
      name: 'teacherWalletCourseLabel',
      desc: '',
      args: [],
    );
  }

  /// `Order`
  String get teacherWalletOrderLabel {
    return Intl.message(
      'Order',
      name: 'teacherWalletOrderLabel',
      desc: '',
      args: [],
    );
  }

  /// `Buyer`
  String get teacherWalletBuyerLabel {
    return Intl.message(
      'Buyer',
      name: 'teacherWalletBuyerLabel',
      desc: '',
      args: [],
    );
  }

  /// `Rejection reason`
  String get teacherWalletReasonLabel {
    return Intl.message(
      'Rejection reason',
      name: 'teacherWalletReasonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get teacherWalletTimeLabel {
    return Intl.message(
      'Time',
      name: 'teacherWalletTimeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Cancel request`
  String get teacherWalletCancelRequest {
    return Intl.message(
      'Cancel request',
      name: 'teacherWalletCancelRequest',
      desc: '',
      args: [],
    );
  }

  /// `Request cancelled`
  String get teacherWalletCancelled {
    return Intl.message(
      'Request cancelled',
      name: 'teacherWalletCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Keep`
  String get teacherWalletKeep {
    return Intl.message('Keep', name: 'teacherWalletKeep', desc: '', args: []);
  }

  /// `{n} years of experience`
  String teacherPublicYears(int n) {
    return Intl.message(
      '$n years of experience',
      name: 'teacherPublicYears',
      desc: '',
      args: [n],
    );
  }

  /// `students`
  String get teacherPublicStudents {
    return Intl.message(
      'students',
      name: 'teacherPublicStudents',
      desc: '',
      args: [],
    );
  }

  /// `courses`
  String get teacherPublicCourses {
    return Intl.message(
      'courses',
      name: 'teacherPublicCourses',
      desc: '',
      args: [],
    );
  }

  /// `reviews`
  String get teacherPublicReviews {
    return Intl.message(
      'reviews',
      name: 'teacherPublicReviews',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get teacherPublicAbout {
    return Intl.message(
      'About',
      name: 'teacherPublicAbout',
      desc: '',
      args: [],
    );
  }

  /// `Courses`
  String get teacherPublicCoursesTitle {
    return Intl.message(
      'Courses',
      name: 'teacherPublicCoursesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reviews`
  String get teacherPublicReviewsTitle {
    return Intl.message(
      'Reviews',
      name: 'teacherPublicReviewsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your profile is hidden: students only see your name and published courses.`
  String get teacherPublicHidden {
    return Intl.message(
      'Your profile is hidden: students only see your name and published courses.',
      name: 'teacherPublicHidden',
      desc: '',
      args: [],
    );
  }

  /// `Edit teaching profile`
  String get teacherPublicEdit {
    return Intl.message(
      'Edit teaching profile',
      name: 'teacherPublicEdit',
      desc: '',
      args: [],
    );
  }

  /// `{rating} ★ · {count} students`
  String teacherPublicCourseSub(String rating, int count) {
    return Intl.message(
      '$rating ★ · $count students',
      name: 'teacherPublicCourseSub',
      desc: '',
      args: [rating, count],
    );
  }

  /// `Free`
  String get teacherPublicFree {
    return Intl.message('Free', name: 'teacherPublicFree', desc: '', args: []);
  }

  /// `No published courses yet`
  String get teacherPublicNoCourses {
    return Intl.message(
      'No published courses yet',
      name: 'teacherPublicNoCourses',
      desc: '',
      args: [],
    );
  }

  /// `No reviews yet`
  String get teacherPublicNoReviews {
    return Intl.message(
      'No reviews yet',
      name: 'teacherPublicNoReviews',
      desc: '',
      args: [],
    );
  }

  /// `Statistics`
  String get teacherStatsTitle {
    return Intl.message(
      'Statistics',
      name: 'teacherStatsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Live sessions`
  String get teacherStatsTabLive {
    return Intl.message(
      'Live sessions',
      name: 'teacherStatsTabLive',
      desc: '',
      args: [],
    );
  }

  /// `Quizzes`
  String get teacherStatsTabQuiz {
    return Intl.message(
      'Quizzes',
      name: 'teacherStatsTabQuiz',
      desc: '',
      args: [],
    );
  }

  /// `Video`
  String get teacherStatsTabVideo {
    return Intl.message(
      'Video',
      name: 'teacherStatsTabVideo',
      desc: '',
      args: [],
    );
  }

  /// `Choose`
  String get teacherStatsPick {
    return Intl.message('Choose', name: 'teacherStatsPick', desc: '', args: []);
  }

  /// `Choose a course`
  String get teacherStatsPickCourse {
    return Intl.message(
      'Choose a course',
      name: 'teacherStatsPickCourse',
      desc: '',
      args: [],
    );
  }

  /// `Choose a lesson`
  String get teacherStatsPickLesson {
    return Intl.message(
      'Choose a lesson',
      name: 'teacherStatsPickLesson',
      desc: '',
      args: [],
    );
  }

  /// `No statistics yet`
  String get teacherStatsEmpty {
    return Intl.message(
      'No statistics yet',
      name: 'teacherStatsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `No live sessions yet`
  String get teacherStatsNoLive {
    return Intl.message(
      'No live sessions yet',
      name: 'teacherStatsNoLive',
      desc: '',
      args: [],
    );
  }

  /// `No quizzes yet`
  String get teacherStatsNoQuiz {
    return Intl.message(
      'No quizzes yet',
      name: 'teacherStatsNoQuiz',
      desc: '',
      args: [],
    );
  }

  /// `No courses yet`
  String get teacherStatsNoCourse {
    return Intl.message(
      'No courses yet',
      name: 'teacherStatsNoCourse',
      desc: '',
      args: [],
    );
  }

  /// `This course has no lessons`
  String get teacherStatsNoLesson {
    return Intl.message(
      'This course has no lessons',
      name: 'teacherStatsNoLesson',
      desc: '',
      args: [],
    );
  }

  /// `joined`
  String get teacherStatsJoined {
    return Intl.message(
      'joined',
      name: 'teacherStatsJoined',
      desc: '',
      args: [],
    );
  }

  /// `at peak`
  String get teacherStatsPeak {
    return Intl.message(
      'at peak',
      name: 'teacherStatsPeak',
      desc: '',
      args: [],
    );
  }

  /// `min avg`
  String get teacherStatsAvgMinutes {
    return Intl.message(
      'min avg',
      name: 'teacherStatsAvgMinutes',
      desc: '',
      args: [],
    );
  }

  /// `messages`
  String get teacherStatsMessages {
    return Intl.message(
      'messages',
      name: 'teacherStatsMessages',
      desc: '',
      args: [],
    );
  }

  /// `attempts`
  String get teacherStatsAttempts {
    return Intl.message(
      'attempts',
      name: 'teacherStatsAttempts',
      desc: '',
      args: [],
    );
  }

  /// `avg score`
  String get teacherStatsAvgScore {
    return Intl.message(
      'avg score',
      name: 'teacherStatsAvgScore',
      desc: '',
      args: [],
    );
  }

  /// `passed`
  String get teacherStatsPassed {
    return Intl.message(
      'passed',
      name: 'teacherStatsPassed',
      desc: '',
      args: [],
    );
  }

  /// `Most missed`
  String get teacherStatsMostWrong {
    return Intl.message(
      'Most missed',
      name: 'teacherStatsMostWrong',
      desc: '',
      args: [],
    );
  }

  /// `All questions`
  String get teacherStatsAllQuestions {
    return Intl.message(
      'All questions',
      name: 'teacherStatsAllQuestions',
      desc: '',
      args: [],
    );
  }

  /// `Question {n}`
  String teacherStatsQuestionN(int n) {
    return Intl.message(
      'Question $n',
      name: 'teacherStatsQuestionN',
      desc: '',
      args: [n],
    );
  }

  /// `{pct}% wrong`
  String teacherStatsWrongPct(String pct) {
    return Intl.message(
      '$pct% wrong',
      name: 'teacherStatsWrongPct',
      desc: '',
      args: [pct],
    );
  }

  /// `{pct}% right first try`
  String teacherStatsFirstTry(String pct) {
    return Intl.message(
      '$pct% right first try',
      name: 'teacherStatsFirstTry',
      desc: '',
      args: [pct],
    );
  }

  /// `No frequently missed questions`
  String get teacherStatsNoMistakes {
    return Intl.message(
      'No frequently missed questions',
      name: 'teacherStatsNoMistakes',
      desc: '',
      args: [],
    );
  }

  /// `Question statistics`
  String get teacherStatsQuizTitle {
    return Intl.message(
      'Question statistics',
      name: 'teacherStatsQuizTitle',
      desc: '',
      args: [],
    );
  }

  /// `{n} answers`
  String teacherStatsQuestionAttempts(int n) {
    return Intl.message(
      '$n answers',
      name: 'teacherStatsQuestionAttempts',
      desc: '',
      args: [n],
    );
  }

  /// `Most rewound`
  String get teacherStatsRewindTitle {
    return Intl.message(
      'Most rewound',
      name: 'teacherStatsRewindTitle',
      desc: '',
      args: [],
    );
  }

  /// `rewinds`
  String get teacherStatsRewinds {
    return Intl.message(
      'rewinds',
      name: 'teacherStatsRewinds',
      desc: '',
      args: [],
    );
  }

  /// `Rewound the most`
  String get teacherStatsRewindTop {
    return Intl.message(
      'Rewound the most',
      name: 'teacherStatsRewindTop',
      desc: '',
      args: [],
    );
  }

  /// `Explain more`
  String get teacherStatsRewindHint {
    return Intl.message(
      'Explain more',
      name: 'teacherStatsRewindHint',
      desc: '',
      args: [],
    );
  }

  /// `Camera is off`
  String get teacherLiveCameraOffNote {
    return Intl.message(
      'Camera is off',
      name: 'teacherLiveCameraOffNote',
      desc: '',
      args: [],
    );
  }

  /// `No live sessions yet`
  String get teacherLiveEmptyShort {
    return Intl.message(
      'No live sessions yet',
      name: 'teacherLiveEmptyShort',
      desc: '',
      args: [],
    );
  }

  /// `End`
  String get teacherLiveEndShort {
    return Intl.message('End', name: 'teacherLiveEndShort', desc: '', args: []);
  }

  /// `in the room`
  String get teacherLiveInRoom {
    return Intl.message(
      'in the room',
      name: 'teacherLiveInRoom',
      desc: '',
      args: [],
    );
  }

  /// `Live · {name}`
  String teacherLiveListTitle(String name) {
    return Intl.message(
      'Live · $name',
      name: 'teacherLiveListTitle',
      desc: '',
      args: [name],
    );
  }

  /// `More actions`
  String get teacherLiveMore {
    return Intl.message(
      'More actions',
      name: 'teacherLiveMore',
      desc: '',
      args: [],
    );
  }

  /// `On air`
  String get teacherLiveOnAir {
    return Intl.message('On air', name: 'teacherLiveOnAir', desc: '', args: []);
  }

  /// `Recording · {time}`
  String teacherLiveRecActive(String time) {
    return Intl.message(
      'Recording · $time',
      name: 'teacherLiveRecActive',
      desc: '',
      args: [time],
    );
  }

  /// `Recording`
  String get teacherLiveRecActiveNoTime {
    return Intl.message(
      'Recording',
      name: 'teacherLiveRecActiveNoTime',
      desc: '',
      args: [],
    );
  }

  /// `This session is already being recorded.`
  String get teacherLiveRecAlreadyOn {
    return Intl.message(
      'This session is already being recorded.',
      name: 'teacherLiveRecAlreadyOn',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get teacherLiveRecDate {
    return Intl.message('Date', name: 'teacherLiveRecDate', desc: '', args: []);
  }

  /// `Duration`
  String get teacherLiveRecDuration {
    return Intl.message(
      'Duration',
      name: 'teacherLiveRecDuration',
      desc: '',
      args: [],
    );
  }

  /// `External link`
  String get teacherLiveRecExternal {
    return Intl.message(
      'External link',
      name: 'teacherLiveRecExternal',
      desc: '',
      args: [],
    );
  }

  /// `Failed`
  String get teacherLiveRecFailed {
    return Intl.message(
      'Failed',
      name: 'teacherLiveRecFailed',
      desc: '',
      args: [],
    );
  }

  /// `Attended`
  String get teacherLiveRecJoined {
    return Intl.message(
      'Attended',
      name: 'teacherLiveRecJoined',
      desc: '',
      args: [],
    );
  }

  /// `No recording for this session`
  String get teacherLiveRecNone {
    return Intl.message(
      'No recording for this session',
      name: 'teacherLiveRecNone',
      desc: '',
      args: [],
    );
  }

  /// `REC`
  String get teacherLiveRecOn {
    return Intl.message('REC', name: 'teacherLiveRecOn', desc: '', args: []);
  }

  /// `Couldn't open the recording link.`
  String get teacherLiveRecOpenFailed {
    return Intl.message(
      'Couldn\'t open the recording link.',
      name: 'teacherLiveRecOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Part {n}`
  String teacherLiveRecPart(int n) {
    return Intl.message(
      'Part $n',
      name: 'teacherLiveRecPart',
      desc: '',
      args: [n],
    );
  }

  /// `Processing`
  String get teacherLiveRecProcessing {
    return Intl.message(
      'Processing',
      name: 'teacherLiveRecProcessing',
      desc: '',
      args: [],
    );
  }

  /// `Rec`
  String get teacherLiveRecShort {
    return Intl.message('Rec', name: 'teacherLiveRecShort', desc: '', args: []);
  }

  /// `Start recording`
  String get teacherLiveRecStart {
    return Intl.message(
      'Start recording',
      name: 'teacherLiveRecStart',
      desc: '',
      args: [],
    );
  }

  /// `Recording started`
  String get teacherLiveRecStarted {
    return Intl.message(
      'Recording started',
      name: 'teacherLiveRecStarted',
      desc: '',
      args: [],
    );
  }

  /// `Stop recording`
  String get teacherLiveRecStop {
    return Intl.message(
      'Stop recording',
      name: 'teacherLiveRecStop',
      desc: '',
      args: [],
    );
  }

  /// `Recording stopped`
  String get teacherLiveRecStopped {
    return Intl.message(
      'Recording stopped',
      name: 'teacherLiveRecStopped',
      desc: '',
      args: [],
    );
  }

  /// `Recording isn't available on this server yet.`
  String get teacherLiveRecUnavailable {
    return Intl.message(
      'Recording isn\'t available on this server yet.',
      name: 'teacherLiveRecUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Reconnecting`
  String get teacherLiveReconnectingShort {
    return Intl.message(
      'Reconnecting',
      name: 'teacherLiveReconnectingShort',
      desc: '',
      args: [],
    );
  }

  /// `Recording`
  String get teacherLiveRecordingLink {
    return Intl.message(
      'Recording',
      name: 'teacherLiveRecordingLink',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get teacherLiveSearchHint {
    return Intl.message(
      'Search',
      name: 'teacherLiveSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Students in the class can join right away.`
  String get teacherLiveStartMessage {
    return Intl.message(
      'Students in the class can join right away.',
      name: 'teacherLiveStartMessage',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get teacherLiveStartShort {
    return Intl.message(
      'Start',
      name: 'teacherLiveStartShort',
      desc: '',
      args: [],
    );
  }

  /// `Start this live session?`
  String get teacherLiveStartTitle {
    return Intl.message(
      'Start this live session?',
      name: 'teacherLiveStartTitle',
      desc: '',
      args: [],
    );
  }

  /// `avg. watch`
  String get teacherLiveStatsAvg {
    return Intl.message(
      'avg. watch',
      name: 'teacherLiveStatsAvg',
      desc: '',
      args: [],
    );
  }

  /// `messages`
  String get teacherLiveStatsMessages {
    return Intl.message(
      'messages',
      name: 'teacherLiveStatsMessages',
      desc: '',
      args: [],
    );
  }

  /// `peak viewers`
  String get teacherLiveStatsPeak {
    return Intl.message(
      'peak viewers',
      name: 'teacherLiveStatsPeak',
      desc: '',
      args: [],
    );
  }

  /// `This session's stats`
  String get teacherLiveStatsTitle {
    return Intl.message(
      'This session\'s stats',
      name: 'teacherLiveStatsTitle',
      desc: '',
      args: [],
    );
  }

  /// `watching`
  String get teacherLiveWatching {
    return Intl.message(
      'watching',
      name: 'teacherLiveWatching',
      desc: '',
      args: [],
    );
  }

  /// `Your camera`
  String get teacherLiveYourCamera {
    return Intl.message(
      'Your camera',
      name: 'teacherLiveYourCamera',
      desc: '',
      args: [],
    );
  }

  /// `Search conversations`
  String get teacherMessagesSearch {
    return Intl.message(
      'Search conversations',
      name: 'teacherMessagesSearch',
      desc: '',
      args: [],
    );
  }

  /// `Student or parent name`
  String get teacherContactSearch {
    return Intl.message(
      'Student or parent name',
      name: 'teacherContactSearch',
      desc: '',
      args: [],
    );
  }

  /// `Parent · {name}`
  String teacherContactParentOf(String name) {
    return Intl.message(
      'Parent · $name',
      name: 'teacherContactParentOf',
      desc: '',
      args: [name],
    );
  }

  /// `All classes`
  String get teacherContactAllClasses {
    return Intl.message(
      'All classes',
      name: 'teacherContactAllClasses',
      desc: '',
      args: [],
    );
  }

  /// `Blocked`
  String get teacherContactBlocked {
    return Intl.message(
      'Blocked',
      name: 'teacherContactBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Course review results`
  String get teacherSettingsCourseReview {
    return Intl.message(
      'Course review results',
      name: 'teacherSettingsCourseReview',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get teacherCourseQuizTime {
    return Intl.message(
      'Time',
      name: 'teacherCourseQuizTime',
      desc: '',
      args: [],
    );
  }

  /// `Passing score`
  String get teacherCourseQuizPass {
    return Intl.message(
      'Passing score',
      name: 'teacherCourseQuizPass',
      desc: '',
      args: [],
    );
  }

  /// `Attempts`
  String get teacherCourseQuizAttempts {
    return Intl.message(
      'Attempts',
      name: 'teacherCourseQuizAttempts',
      desc: '',
      args: [],
    );
  }

  /// `Statement`
  String get teacherCourseExerciseStatement {
    return Intl.message(
      'Statement',
      name: 'teacherCourseExerciseStatement',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get teacherCourseSettings {
    return Intl.message(
      'Settings',
      name: 'teacherCourseSettings',
      desc: '',
      args: [],
    );
  }

  /// `You can only view attendance for this session.`
  String get teacherAttNoPermission {
    return Intl.message(
      'You can only view attendance for this session.',
      name: 'teacherAttNoPermission',
      desc: 'teacherAttNoPermission',
      args: [],
    );
  }

  /// `Reviewer note: {note}`
  String teacherLeaveReviewNote(String note) {
    return Intl.message(
      'Reviewer note: $note',
      name: 'teacherLeaveReviewNote',
      desc: 'teacherLeaveReviewNote',
      args: [note],
    );
  }

  /// `Remind before`
  String get teacherReminderPickBefore {
    return Intl.message(
      'Remind before',
      name: 'teacherReminderPickBefore',
      desc: 'teacherReminderPickBefore',
      args: [],
    );
  }

  /// `Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.`
  String get teacherErrorPlatformFeeExpired {
    return Intl.message(
      'Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.',
      name: 'teacherErrorPlatformFeeExpired',
      desc: 'teacherErrorPlatformFeeExpired',
      args: [],
    );
  }

  /// `This class is archived and read-only. Reopen the class to make changes.`
  String get teacherErrorClassArchived {
    return Intl.message(
      'This class is archived and read-only. Reopen the class to make changes.',
      name: 'teacherErrorClassArchived',
      desc: 'teacherErrorClassArchived',
      args: [],
    );
  }

  /// `The live session has already started or ended. Reload to see its latest status.`
  String get teacherErrorLiveStateConflict {
    return Intl.message(
      'The live session has already started or ended. Reload to see its latest status.',
      name: 'teacherErrorLiveStateConflict',
      desc: 'teacherErrorLiveStateConflict',
      args: [],
    );
  }

  /// `Some information is invalid. Please check and try again.`
  String get teacherErrorValidation {
    return Intl.message(
      'Some information is invalid. Please check and try again.',
      name: 'teacherErrorValidation',
      desc: 'teacherErrorValidation',
      args: [],
    );
  }

  /// `The field "{field}" is invalid. Please check and try again.`
  String teacherErrorValidationField(String field) {
    return Intl.message(
      'The field "$field" is invalid. Please check and try again.',
      name: 'teacherErrorValidationField',
      desc: 'teacherErrorValidationField',
      args: [field],
    );
  }

  /// `Not completed`
  String get teacherWalletOrderNotCompleted {
    return Intl.message(
      'Not completed',
      name: 'teacherWalletOrderNotCompleted',
      desc: 'teacherWalletOrderNotCompleted',
      args: [],
    );
  }

  /// `Sale price (before platform fee)`
  String get teacherWalletGrossPrice {
    return Intl.message(
      'Sale price (before platform fee)',
      name: 'teacherWalletGrossPrice',
      desc: 'teacherWalletGrossPrice',
      args: [],
    );
  }

  /// `Amounts are sale prices before the platform fee; your balance is net of the fee.`
  String get teacherWalletGrossNote {
    return Intl.message(
      'Amounts are sale prices before the platform fee; your balance is net of the fee.',
      name: 'teacherWalletGrossNote',
      desc: 'teacherWalletGrossNote',
      args: [],
    );
  }

  /// `Cancel`
  String get teacherWalletCancelShort {
    return Intl.message(
      'Cancel',
      name: 'teacherWalletCancelShort',
      desc: 'teacherWalletCancelShort',
      args: [],
    );
  }

  /// `Delivery mode`
  String get teacherCourseFieldDeliveryMode {
    return Intl.message(
      'Delivery mode',
      name: 'teacherCourseFieldDeliveryMode',
      desc: 'Course delivery_mode field label',
      args: [],
    );
  }

  /// `Only class-based courses can have classes. Self-paced: students start right after buying.`
  String get teacherCourseDeliveryModeHint {
    return Intl.message(
      'Only class-based courses can have classes. Self-paced: students start right after buying.',
      name: 'teacherCourseDeliveryModeHint',
      desc: 'Helper under delivery mode field',
      args: [],
    );
  }

  /// `Not started`
  String get teacherVideoStatusInitialized {
    return Intl.message(
      'Not started',
      name: 'teacherVideoStatusInitialized',
      desc: 'Incomplete upload status initialized',
      args: [],
    );
  }

  /// `Paused at {percent}%`
  String teacherVideoStatusUploading(String percent) {
    return Intl.message(
      'Paused at $percent%',
      name: 'teacherVideoStatusUploading',
      desc: 'Incomplete upload status uploading',
      args: [percent],
    );
  }

  /// `Enter a whole number from {min} to {max} seconds`
  String teacherExerciseTimeLimitRange(int min, int max) {
    return Intl.message(
      'Enter a whole number from $min to $max seconds',
      name: 'teacherExerciseTimeLimitRange',
      desc: 'Exercise time limit range',
      args: [min, max],
    );
  }

  /// `Enter a whole number from {min} to {max} MB`
  String teacherExerciseMemoryLimitRange(int min, int max) {
    return Intl.message(
      'Enter a whole number from $min to $max MB',
      name: 'teacherExerciseMemoryLimitRange',
      desc: 'Exercise memory limit range',
      args: [min, max],
    );
  }

  /// `Calculate: takes each student's weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.`
  String get teacherFinalExplain {
    return Intl.message(
      'Calculate: takes each student\'s weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.',
      name: 'teacherFinalExplain',
      desc: 'Explanation on class final grades screen',
      args: [],
    );
  }

  /// `The gradebook has no columns yet. Add columns and enter scores before calculating.`
  String get teacherFinalNeedColumns {
    return Intl.message(
      'The gradebook has no columns yet. Add columns and enter scores before calculating.',
      name: 'teacherFinalNeedColumns',
      desc: 'Final grades disabled because no grade columns',
      args: [],
    );
  }

  /// `Needs at least one grade column`
  String get teacherGradeFinalizeNeedColumns {
    return Intl.message(
      'Needs at least one grade column',
      name: 'teacherGradeFinalizeNeedColumns',
      desc: 'Subtitle of disabled finalize menu item',
      args: [],
    );
  }

  /// `graded students`
  String get teacherGradeGradedStudents {
    return Intl.message(
      'graded students',
      name: 'teacherGradeGradedStudents',
      desc: 'Gradebook stat: students with at least one score, shown as N/M',
      args: [],
    );
  }

  /// `New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.`
  String get teacherGradePartialSave {
    return Intl.message(
      'New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.',
      name: 'teacherGradePartialSave',
      desc: 'Grade entry: bulk insert ok, later update failed',
      args: [],
    );
  }

  /// `{count} attempts`
  String teacherSubmissionAttemptCount(int count) {
    return Intl.message(
      '$count attempts',
      name: 'teacherSubmissionAttemptCount',
      desc: 'Number of attempts by one student',
      args: [count],
    );
  }

  /// `best {score}`
  String teacherSubmissionBestScore(String score) {
    return Intl.message(
      'best $score',
      name: 'teacherSubmissionBestScore',
      desc: 'Best score across attempts',
      args: [score],
    );
  }

  /// `not submitted`
  String get teacherAssignmentNotSubmitted {
    return Intl.message(
      'not submitted',
      name: 'teacherAssignmentNotSubmitted',
      desc: 'Assignment stat label: students without submission',
      args: [],
    );
  }

  /// `Not submitted`
  String get teacherAssignmentNotSubmittedLabel {
    return Intl.message(
      'Not submitted',
      name: 'teacherAssignmentNotSubmittedLabel',
      desc: 'Status/filter for students without submission',
      args: [],
    );
  }

  /// `One row per student, showing the latest attempt. {count} students submitted.`
  String teacherSubmissionPerStudent(int count) {
    return Intl.message(
      'One row per student, showing the latest attempt. $count students submitted.',
      name: 'teacherSubmissionPerStudent',
      desc: 'Submissions list hint without roster',
      args: [count],
    );
  }

  /// `One row per student, showing the latest attempt. {submitted}/{total} students submitted.`
  String teacherSubmissionPerStudentOf(int submitted, int total) {
    return Intl.message(
      'One row per student, showing the latest attempt. $submitted/$total students submitted.',
      name: 'teacherSubmissionPerStudentOf',
      desc: 'Submissions list hint with class roster',
      args: [submitted, total],
    );
  }

  /// `Cancelled`
  String get teacherVideoStatusAborted {
    return Intl.message(
      'Cancelled',
      name: 'teacherVideoStatusAborted',
      desc: 'Upload status aborted',
      args: [],
    );
  }

  /// `Student`
  String get teacherStudentDetailTitle {
    return Intl.message(
      'Student',
      name: 'teacherStudentDetailTitle',
      desc: 'Student detail screen title',
      args: [],
    );
  }

  /// `Gradebook average`
  String get teacherStudentGradeAverage {
    return Intl.message(
      'Gradebook average',
      name: 'teacherStudentGradeAverage',
      desc: 'Student detail: weighted average from the class gradebook',
      args: [],
    );
  }

  /// `Joined class`
  String get teacherStudentJoinedClass {
    return Intl.message(
      'Joined class',
      name: 'teacherStudentJoinedClass',
      desc: 'Student detail: date joined the class',
      args: [],
    );
  }

  /// `Report`
  String get studentReportAction {
    return Intl.message(
      'Report',
      name: 'studentReportAction',
      desc: 'Report entry tooltip/menu',
      args: [],
    );
  }

  /// `Report course`
  String get studentReportTitleCourse {
    return Intl.message(
      'Report course',
      name: 'studentReportTitleCourse',
      desc: 'Report sheet title',
      args: [],
    );
  }

  /// `Report review`
  String get studentReportTitleReview {
    return Intl.message(
      'Report review',
      name: 'studentReportTitleReview',
      desc: 'Report sheet title',
      args: [],
    );
  }

  /// `Report post`
  String get studentReportTitleDiscussion {
    return Intl.message(
      'Report post',
      name: 'studentReportTitleDiscussion',
      desc: 'Report sheet title',
      args: [],
    );
  }

  /// `Report user`
  String get studentReportTitleUser {
    return Intl.message(
      'Report user',
      name: 'studentReportTitleUser',
      desc: 'Report sheet title',
      args: [],
    );
  }

  /// `Moderators will review it. The reported person won't know it was you.`
  String get studentReportSubtitle {
    return Intl.message(
      'Moderators will review it. The reported person won\'t know it was you.',
      name: 'studentReportSubtitle',
      desc: 'Report sheet subtitle',
      args: [],
    );
  }

  /// `Spam or advertising`
  String get studentReportReasonSpam {
    return Intl.message(
      'Spam or advertising',
      name: 'studentReportReasonSpam',
      desc: 'Report reason',
      args: [],
    );
  }

  /// `Inappropriate content`
  String get studentReportReasonInappropriate {
    return Intl.message(
      'Inappropriate content',
      name: 'studentReportReasonInappropriate',
      desc: 'Report reason',
      args: [],
    );
  }

  /// `Copyright violation`
  String get studentReportReasonCopyright {
    return Intl.message(
      'Copyright violation',
      name: 'studentReportReasonCopyright',
      desc: 'Report reason',
      args: [],
    );
  }

  /// `Harassment or abuse`
  String get studentReportReasonHarassment {
    return Intl.message(
      'Harassment or abuse',
      name: 'studentReportReasonHarassment',
      desc: 'Report reason',
      args: [],
    );
  }

  /// `Other reason`
  String get studentReportReasonOther {
    return Intl.message(
      'Other reason',
      name: 'studentReportReasonOther',
      desc: 'Report reason',
      args: [],
    );
  }

  /// `More details`
  String get studentReportDescriptionLabel {
    return Intl.message(
      'More details',
      name: 'studentReportDescriptionLabel',
      desc: 'Report description field label',
      args: [],
    );
  }

  /// `Optional`
  String get studentReportDescriptionHint {
    return Intl.message(
      'Optional',
      name: 'studentReportDescriptionHint',
      desc: 'Report description hint',
      args: [],
    );
  }

  /// `Send report`
  String get studentReportSubmit {
    return Intl.message(
      'Send report',
      name: 'studentReportSubmit',
      desc: 'Report submit button',
      args: [],
    );
  }

  /// `Report sent`
  String get studentReportSent {
    return Intl.message(
      'Report sent',
      name: 'studentReportSent',
      desc: 'Report sent toast',
      args: [],
    );
  }

  /// `You've already reported this. Track it in Settings → My reports.`
  String get studentReportDuplicate {
    return Intl.message(
      'You\'ve already reported this. Track it in Settings → My reports.',
      name: 'studentReportDuplicate',
      desc: 'Duplicate report notice',
      args: [],
    );
  }

  /// `Couldn't send the report`
  String get studentReportFailed {
    return Intl.message(
      'Couldn\'t send the report',
      name: 'studentReportFailed',
      desc: 'Report submit failed',
      args: [],
    );
  }

  /// `My reports`
  String get studentMyReportsTitle {
    return Intl.message(
      'My reports',
      name: 'studentMyReportsTitle',
      desc: 'My reports screen title / settings entry',
      args: [],
    );
  }

  /// `You haven't sent any reports`
  String get studentMyReportsEmpty {
    return Intl.message(
      'You haven\'t sent any reports',
      name: 'studentMyReportsEmpty',
      desc: 'My reports empty',
      args: [],
    );
  }

  /// `Couldn't load reports`
  String get studentMyReportsLoadFailed {
    return Intl.message(
      'Couldn\'t load reports',
      name: 'studentMyReportsLoadFailed',
      desc: 'My reports load failed',
      args: [],
    );
  }

  /// `Course`
  String get studentReportTypeCourse {
    return Intl.message(
      'Course',
      name: 'studentReportTypeCourse',
      desc: 'Reported type',
      args: [],
    );
  }

  /// `Review`
  String get studentReportTypeReview {
    return Intl.message(
      'Review',
      name: 'studentReportTypeReview',
      desc: 'Reported type',
      args: [],
    );
  }

  /// `Forum post`
  String get studentReportTypeDiscussion {
    return Intl.message(
      'Forum post',
      name: 'studentReportTypeDiscussion',
      desc: 'Reported type',
      args: [],
    );
  }

  /// `User`
  String get studentReportTypeUser {
    return Intl.message(
      'User',
      name: 'studentReportTypeUser',
      desc: 'Reported type',
      args: [],
    );
  }

  /// `Content`
  String get studentReportTypeUnknown {
    return Intl.message(
      'Content',
      name: 'studentReportTypeUnknown',
      desc: 'Reported type unknown',
      args: [],
    );
  }

  /// `Pending`
  String get studentReportStatusPending {
    return Intl.message(
      'Pending',
      name: 'studentReportStatusPending',
      desc: 'Report status',
      args: [],
    );
  }

  /// `In review`
  String get studentReportStatusReviewing {
    return Intl.message(
      'In review',
      name: 'studentReportStatusReviewing',
      desc: 'Report status',
      args: [],
    );
  }

  /// `Resolved`
  String get studentReportStatusResolved {
    return Intl.message(
      'Resolved',
      name: 'studentReportStatusResolved',
      desc: 'Report status',
      args: [],
    );
  }

  /// `Dismissed`
  String get studentReportStatusDismissed {
    return Intl.message(
      'Dismissed',
      name: 'studentReportStatusDismissed',
      desc: 'Report status',
      args: [],
    );
  }

  /// `Unknown`
  String get studentReportStatusUnknown {
    return Intl.message(
      'Unknown',
      name: 'studentReportStatusUnknown',
      desc: 'Report status',
      args: [],
    );
  }

  /// `Report`
  String get studentReportDetailTitle {
    return Intl.message(
      'Report',
      name: 'studentReportDetailTitle',
      desc: 'Report detail title',
      args: [],
    );
  }

  /// `{type} · sent {date}`
  String studentReportSentOn(String type, String date) {
    return Intl.message(
      '$type · sent $date',
      name: 'studentReportSentOn',
      desc: 'Report detail header',
      args: [type, date],
    );
  }

  /// `Reason`
  String get studentReportReasonLabel {
    return Intl.message(
      'Reason',
      name: 'studentReportReasonLabel',
      desc: 'Report detail label',
      args: [],
    );
  }

  /// `Description`
  String get studentReportDescriptionShort {
    return Intl.message(
      'Description',
      name: 'studentReportDescriptionShort',
      desc: 'Report detail label',
      args: [],
    );
  }

  /// `Moderator response`
  String get studentReportAdminReply {
    return Intl.message(
      'Moderator response',
      name: 'studentReportAdminReply',
      desc: 'Report detail section',
      args: [],
    );
  }

  /// `Handled on {date}`
  String studentReportHandledOn(String date) {
    return Intl.message(
      'Handled on $date',
      name: 'studentReportHandledOn',
      desc: 'Report detail admin note date',
      args: [date],
    );
  }

  /// `Session reviews`
  String get studentEvalTitle {
    return Intl.message(
      'Session reviews',
      name: 'studentEvalTitle',
      desc: 'studentEvalTitle',
      args: [],
    );
  }

  /// `AI feedback after each session`
  String get studentEvalEntryHint {
    return Intl.message(
      'AI feedback after each session',
      name: 'studentEvalEntryHint',
      desc: 'studentEvalEntryHint',
      args: [],
    );
  }

  /// `Avg score`
  String get studentEvalAvgScore {
    return Intl.message(
      'Avg score',
      name: 'studentEvalAvgScore',
      desc: 'studentEvalAvgScore',
      args: [],
    );
  }

  /// `Sessions reviewed`
  String get studentEvalCount {
    return Intl.message(
      'Sessions reviewed',
      name: 'studentEvalCount',
      desc: 'studentEvalCount',
      args: [],
    );
  }

  /// `No reviews yet`
  String get studentEvalEmptyTitle {
    return Intl.message(
      'No reviews yet',
      name: 'studentEvalEmptyTitle',
      desc: 'studentEvalEmptyTitle',
      args: [],
    );
  }

  /// `Reviews appear after you finish a video or livestream session.`
  String get studentEvalEmptyMessage {
    return Intl.message(
      'Reviews appear after you finish a video or livestream session.',
      name: 'studentEvalEmptyMessage',
      desc: 'studentEvalEmptyMessage',
      args: [],
    );
  }

  /// `Video`
  String get studentEvalSourceVideo {
    return Intl.message(
      'Video',
      name: 'studentEvalSourceVideo',
      desc: 'studentEvalSourceVideo',
      args: [],
    );
  }

  /// `Livestream`
  String get studentEvalSourceLive {
    return Intl.message(
      'Livestream',
      name: 'studentEvalSourceLive',
      desc: 'studentEvalSourceLive',
      args: [],
    );
  }

  /// `{count} min`
  String studentEvalMinutes(int count) {
    return Intl.message(
      '$count min',
      name: 'studentEvalMinutes',
      desc: 'studentEvalMinutes',
      args: [count],
    );
  }

  /// `Excellent`
  String get studentEvalBandExcellent {
    return Intl.message(
      'Excellent',
      name: 'studentEvalBandExcellent',
      desc: 'studentEvalBandExcellent',
      args: [],
    );
  }

  /// `Good`
  String get studentEvalBandGood {
    return Intl.message(
      'Good',
      name: 'studentEvalBandGood',
      desc: 'studentEvalBandGood',
      args: [],
    );
  }

  /// `Fair`
  String get studentEvalBandAverage {
    return Intl.message(
      'Fair',
      name: 'studentEvalBandAverage',
      desc: 'studentEvalBandAverage',
      args: [],
    );
  }

  /// `Needs effort`
  String get studentEvalBandNeedsAttention {
    return Intl.message(
      'Needs effort',
      name: 'studentEvalBandNeedsAttention',
      desc: 'studentEvalBandNeedsAttention',
      args: [],
    );
  }

  /// `Session review`
  String get studentEvalDetailTitle {
    return Intl.message(
      'Session review',
      name: 'studentEvalDetailTitle',
      desc: 'studentEvalDetailTitle',
      args: [],
    );
  }

  /// `Overall score`
  String get studentEvalOverall {
    return Intl.message(
      'Overall score',
      name: 'studentEvalOverall',
      desc: 'studentEvalOverall',
      args: [],
    );
  }

  /// `Breakdown`
  String get studentEvalComponents {
    return Intl.message(
      'Breakdown',
      name: 'studentEvalComponents',
      desc: 'studentEvalComponents',
      args: [],
    );
  }

  /// `Focus`
  String get studentEvalFocus {
    return Intl.message(
      'Focus',
      name: 'studentEvalFocus',
      desc: 'studentEvalFocus',
      args: [],
    );
  }

  /// `Engagement`
  String get studentEvalEngagement {
    return Intl.message(
      'Engagement',
      name: 'studentEvalEngagement',
      desc: 'studentEvalEngagement',
      args: [],
    );
  }

  /// `Understanding`
  String get studentEvalComprehension {
    return Intl.message(
      'Understanding',
      name: 'studentEvalComprehension',
      desc: 'studentEvalComprehension',
      args: [],
    );
  }

  /// `Discipline`
  String get studentEvalDiscipline {
    return Intl.message(
      'Discipline',
      name: 'studentEvalDiscipline',
      desc: 'studentEvalDiscipline',
      args: [],
    );
  }

  /// `N/A`
  String get studentEvalNoScore {
    return Intl.message(
      'N/A',
      name: 'studentEvalNoScore',
      desc: 'studentEvalNoScore',
      args: [],
    );
  }

  /// `Feedback`
  String get studentEvalFeedback {
    return Intl.message(
      'Feedback',
      name: 'studentEvalFeedback',
      desc: 'studentEvalFeedback',
      args: [],
    );
  }

  /// `Metrics`
  String get studentEvalMetrics {
    return Intl.message(
      'Metrics',
      name: 'studentEvalMetrics',
      desc: 'studentEvalMetrics',
      args: [],
    );
  }

  /// `Active time`
  String get studentEvalActiveTime {
    return Intl.message(
      'Active time',
      name: 'studentEvalActiveTime',
      desc: 'studentEvalActiveTime',
      args: [],
    );
  }

  /// `{active}/{total} min`
  String studentEvalMinutesOf(int active, int total) {
    return Intl.message(
      '$active/$total min',
      name: 'studentEvalMinutesOf',
      desc: 'studentEvalMinutesOf',
      args: [active, total],
    );
  }

  /// `Rewinds`
  String get studentEvalRewinds {
    return Intl.message(
      'Rewinds',
      name: 'studentEvalRewinds',
      desc: 'studentEvalRewinds',
      args: [],
    );
  }

  /// `Late / left early`
  String get studentEvalLateEarly {
    return Intl.message(
      'Late / left early',
      name: 'studentEvalLateEarly',
      desc: 'studentEvalLateEarly',
      args: [],
    );
  }

  /// `{late} min / {early} min`
  String studentEvalLateEarlyValue(int late, int early) {
    return Intl.message(
      '$late min / $early min',
      name: 'studentEvalLateEarlyValue',
      desc: 'studentEvalLateEarlyValue',
      args: [late, early],
    );
  }

  /// `Chat messages`
  String get studentEvalChatMessages {
    return Intl.message(
      'Chat messages',
      name: 'studentEvalChatMessages',
      desc: 'studentEvalChatMessages',
      args: [],
    );
  }

  /// `Review not found`
  String get studentEvalNotFound {
    return Intl.message(
      'Review not found',
      name: 'studentEvalNotFound',
      desc: 'studentEvalNotFound',
      args: [],
    );
  }

  /// `Learning streak`
  String get studentStreakTitle {
    return Intl.message(
      'Learning streak',
      name: 'studentStreakTitle',
      desc: 'studentStreakTitle',
      args: [],
    );
  }

  /// `Open learning streak`
  String get studentStreakOpen {
    return Intl.message(
      'Open learning streak',
      name: 'studentStreakOpen',
      desc: 'studentStreakOpen',
      args: [],
    );
  }

  /// `days`
  String get studentStreakDaysUnit {
    return Intl.message(
      'days',
      name: 'studentStreakDaysUnit',
      desc: 'studentStreakDaysUnit',
      args: [],
    );
  }

  /// `Current streak · longest {days} days`
  String studentStreakLongest(int days) {
    return Intl.message(
      'Current streak · longest $days days',
      name: 'studentStreakLongest',
      desc: 'studentStreakLongest',
      args: [days],
    );
  }

  /// `Streak freezes`
  String get studentStreakFreezes {
    return Intl.message(
      'Streak freezes',
      name: 'studentStreakFreezes',
      desc: 'studentStreakFreezes',
      args: [],
    );
  }

  /// `Price per freeze`
  String get studentStreakPrice {
    return Intl.message(
      'Price per freeze',
      name: 'studentStreakPrice',
      desc: 'studentStreakPrice',
      args: [],
    );
  }

  /// `Balance`
  String get studentStreakBalance {
    return Intl.message(
      'Balance',
      name: 'studentStreakBalance',
      desc: 'studentStreakBalance',
      args: [],
    );
  }

  /// `A freeze keeps your streak when you skip one day.`
  String get studentStreakFreezeHint {
    return Intl.message(
      'A freeze keeps your streak when you skip one day.',
      name: 'studentStreakFreezeHint',
      desc: 'studentStreakFreezeHint',
      args: [],
    );
  }

  /// `Buy 1 freeze · {price}`
  String studentStreakBuy(String price) {
    return Intl.message(
      'Buy 1 freeze · $price',
      name: 'studentStreakBuy',
      desc: 'studentStreakBuy',
      args: [price],
    );
  }

  /// `Bought 1 streak freeze`
  String get studentStreakBought {
    return Intl.message(
      'Bought 1 streak freeze',
      name: 'studentStreakBought',
      desc: 'studentStreakBought',
      args: [],
    );
  }

  /// `Your previous purchase is processing. Try again shortly.`
  String get studentStreakPurchasePending {
    return Intl.message(
      'Your previous purchase is processing. Try again shortly.',
      name: 'studentStreakPurchasePending',
      desc: 'studentStreakPurchasePending',
      args: [],
    );
  }

  /// `Order {code}`
  String studentPayOrderLabel(String code) {
    return Intl.message(
      'Order $code',
      name: 'studentPayOrderLabel',
      desc: 'studentPayOrderLabel',
      args: [code],
    );
  }

  /// `Buy {coins} coins`
  String studentPayCoinLabel(String coins) {
    return Intl.message(
      'Buy $coins coins',
      name: 'studentPayCoinLabel',
      desc: 'studentPayCoinLabel',
      args: [coins],
    );
  }

  /// `Use the exact transfer note so the system can match it.`
  String get studentPayManualNote {
    return Intl.message(
      'Use the exact transfer note so the system can match it.',
      name: 'studentPayManualNote',
      desc: 'studentPayManualNote',
      args: [],
    );
  }

  /// `Bank`
  String get studentPayBank {
    return Intl.message(
      'Bank',
      name: 'studentPayBank',
      desc: 'studentPayBank',
      args: [],
    );
  }

  /// `Holder`
  String get studentPayAccountName {
    return Intl.message(
      'Holder',
      name: 'studentPayAccountName',
      desc: 'studentPayAccountName',
      args: [],
    );
  }

  /// `More options`
  String get studentPayMore {
    return Intl.message(
      'More options',
      name: 'studentPayMore',
      desc: 'studentPayMore',
      args: [],
    );
  }

  /// `Save QR code`
  String get studentPaySaveQr {
    return Intl.message(
      'Save QR code',
      name: 'studentPaySaveQr',
      desc: 'studentPaySaveQr',
      args: [],
    );
  }

  /// `Couldn't save the QR code`
  String get studentPaySaveQrFailed {
    return Intl.message(
      'Couldn\'t save the QR code',
      name: 'studentPaySaveQrFailed',
      desc: 'studentPaySaveQrFailed',
      args: [],
    );
  }

  /// `Cancel order`
  String get studentPayCancelOrder {
    return Intl.message(
      'Cancel order',
      name: 'studentPayCancelOrder',
      desc: 'studentPayCancelOrder',
      args: [],
    );
  }

  /// `Cancel order {code}?`
  String studentPayCancelTitle(String code) {
    return Intl.message(
      'Cancel order $code?',
      name: 'studentPayCancelTitle',
      desc: 'studentPayCancelTitle',
      args: [code],
    );
  }

  /// `If you already paid, don't cancel. Tap "I've transferred" instead.`
  String get studentPayCancelText {
    return Intl.message(
      'If you already paid, don\'t cancel. Tap "I\'ve transferred" instead.',
      name: 'studentPayCancelText',
      desc: 'studentPayCancelText',
      args: [],
    );
  }

  /// `Keep order`
  String get studentPayKeepOrder {
    return Intl.message(
      'Keep order',
      name: 'studentPayKeepOrder',
      desc: 'studentPayKeepOrder',
      args: [],
    );
  }

  /// `This order is being reconciled. Try again later.`
  String get studentPayVerifying {
    return Intl.message(
      'This order is being reconciled. Try again later.',
      name: 'studentPayVerifying',
      desc: 'studentPayVerifying',
      args: [],
    );
  }

  /// `This course is no longer for sale.`
  String get studentPayNotForSale {
    return Intl.message(
      'This course is no longer for sale.',
      name: 'studentPayNotForSale',
      desc: 'studentPayNotForSale',
      args: [],
    );
  }

  /// `This voucher only works on your first order.`
  String get studentPayVoucherFirstOrder {
    return Intl.message(
      'This voucher only works on your first order.',
      name: 'studentPayVoucherFirstOrder',
      desc: 'studentPayVoucherFirstOrder',
      args: [],
    );
  }

  /// `Your parent created this order, so only they can cancel it.`
  String get studentPayParentOrder {
    return Intl.message(
      'Your parent created this order, so only they can cancel it.',
      name: 'studentPayParentOrder',
      desc: 'studentPayParentOrder',
      args: [],
    );
  }

  /// `Payment successful`
  String get studentPayResultSuccessTitle {
    return Intl.message(
      'Payment successful',
      name: 'studentPayResultSuccessTitle',
      desc: 'studentPayResultSuccessTitle',
      args: [],
    );
  }

  /// `Unlocked`
  String get studentPayResultUnlocked {
    return Intl.message(
      'Unlocked',
      name: 'studentPayResultUnlocked',
      desc: 'studentPayResultUnlocked',
      args: [],
    );
  }

  /// `Start learning`
  String get studentPayResultStartLearning {
    return Intl.message(
      'Start learning',
      name: 'studentPayResultStartLearning',
      desc: 'studentPayResultStartLearning',
      args: [],
    );
  }

  /// `View order`
  String get studentPayResultViewOrder {
    return Intl.message(
      'View order',
      name: 'studentPayResultViewOrder',
      desc: 'studentPayResultViewOrder',
      args: [],
    );
  }

  /// `Confirming payment`
  String get studentPayResultProcessingTitle {
    return Intl.message(
      'Confirming payment',
      name: 'studentPayResultProcessingTitle',
      desc: 'studentPayResultProcessingTitle',
      args: [],
    );
  }

  /// `This usually takes a few minutes. You'll be notified when it's done.`
  String get studentPayResultProcessingText {
    return Intl.message(
      'This usually takes a few minutes. You\'ll be notified when it\'s done.',
      name: 'studentPayResultProcessingText',
      desc: 'studentPayResultProcessingText',
      args: [],
    );
  }

  /// `Back to home`
  String get studentPayResultHome {
    return Intl.message(
      'Back to home',
      name: 'studentPayResultHome',
      desc: 'studentPayResultHome',
      args: [],
    );
  }

  /// `If you already paid, don't pay again. Open the order to check.`
  String get studentPayResultExpiredText {
    return Intl.message(
      'If you already paid, don\'t pay again. Open the order to check.',
      name: 'studentPayResultExpiredText',
      desc: 'studentPayResultExpiredText',
      args: [],
    );
  }

  /// `Your payment arrived late. Support will refund you.`
  String get studentPayResultLateText {
    return Intl.message(
      'Your payment arrived late. Support will refund you.',
      name: 'studentPayResultLateText',
      desc: 'studentPayResultLateText',
      args: [],
    );
  }

  /// `New code`
  String get studentPayResultNewCode {
    return Intl.message(
      'New code',
      name: 'studentPayResultNewCode',
      desc: 'studentPayResultNewCode',
      args: [],
    );
  }

  /// `Order cancelled`
  String get studentPayResultCancelledTitle {
    return Intl.message(
      'Order cancelled',
      name: 'studentPayResultCancelledTitle',
      desc: 'studentPayResultCancelledTitle',
      args: [],
    );
  }

  /// `You can order the course again any time.`
  String get studentPayResultCancelledText {
    return Intl.message(
      'You can order the course again any time.',
      name: 'studentPayResultCancelledText',
      desc: 'studentPayResultCancelledText',
      args: [],
    );
  }

  /// `Payment not completed`
  String get studentPayResultFailedTitle {
    return Intl.message(
      'Payment not completed',
      name: 'studentPayResultFailedTitle',
      desc: 'studentPayResultFailedTitle',
      args: [],
    );
  }

  /// `If you already paid, contact support with the order code.`
  String get studentPayResultFailedText {
    return Intl.message(
      'If you already paid, contact support with the order code.',
      name: 'studentPayResultFailedText',
      desc: 'studentPayResultFailedText',
      args: [],
    );
  }

  /// `{coins} coins added to your wallet.`
  String studentPayResultCoinsText(String coins) {
    return Intl.message(
      '$coins coins added to your wallet.',
      name: 'studentPayResultCoinsText',
      desc: 'studentPayResultCoinsText',
      args: [coins],
    );
  }

  /// `My orders`
  String get studentOrdersTitle {
    return Intl.message(
      'My orders',
      name: 'studentOrdersTitle',
      desc: 'studentOrdersTitle',
      args: [],
    );
  }

  /// `Course orders and payment status`
  String get studentOrdersHint {
    return Intl.message(
      'Course orders and payment status',
      name: 'studentOrdersHint',
      desc: 'studentOrdersHint',
      args: [],
    );
  }

  /// `All`
  String get studentOrdersAll {
    return Intl.message(
      'All',
      name: 'studentOrdersAll',
      desc: 'studentOrdersAll',
      args: [],
    );
  }

  /// `Awaiting payment`
  String get studentOrdersAwaiting {
    return Intl.message(
      'Awaiting payment',
      name: 'studentOrdersAwaiting',
      desc: 'studentOrdersAwaiting',
      args: [],
    );
  }

  /// `Completed`
  String get studentOrdersCompleted {
    return Intl.message(
      'Completed',
      name: 'studentOrdersCompleted',
      desc: 'studentOrdersCompleted',
      args: [],
    );
  }

  /// `Cancelled`
  String get studentOrdersCancelled {
    return Intl.message(
      'Cancelled',
      name: 'studentOrdersCancelled',
      desc: 'studentOrdersCancelled',
      args: [],
    );
  }

  /// `Refunded`
  String get studentOrdersRefunded {
    return Intl.message(
      'Refunded',
      name: 'studentOrdersRefunded',
      desc: 'studentOrdersRefunded',
      args: [],
    );
  }

  /// `Expired`
  String get studentOrderStatusExpired {
    return Intl.message(
      'Expired',
      name: 'studentOrderStatusExpired',
      desc: 'studentOrderStatusExpired',
      args: [],
    );
  }

  /// `Failed`
  String get studentOrderStatusFailed {
    return Intl.message(
      'Failed',
      name: 'studentOrderStatusFailed',
      desc: 'studentOrderStatusFailed',
      args: [],
    );
  }

  /// `{first} + {count} more`
  String studentOrdersItemsMore(String first, String count) {
    return Intl.message(
      '$first + $count more',
      name: 'studentOrdersItemsMore',
      desc: 'studentOrdersItemsMore',
      args: [first, count],
    );
  }

  /// `No orders yet`
  String get studentOrdersEmptyTitle {
    return Intl.message(
      'No orders yet',
      name: 'studentOrdersEmptyTitle',
      desc: 'studentOrdersEmptyTitle',
      args: [],
    );
  }

  /// `Your course orders will show up here.`
  String get studentOrdersEmptyText {
    return Intl.message(
      'Your course orders will show up here.',
      name: 'studentOrdersEmptyText',
      desc: 'studentOrdersEmptyText',
      args: [],
    );
  }

  /// `Couldn't load orders`
  String get studentOrdersLoadFailed {
    return Intl.message(
      'Couldn\'t load orders',
      name: 'studentOrdersLoadFailed',
      desc: 'studentOrdersLoadFailed',
      args: [],
    );
  }

  /// `Order details`
  String get studentOrderDetailTitle {
    return Intl.message(
      'Order details',
      name: 'studentOrderDetailTitle',
      desc: 'studentOrderDetailTitle',
      args: [],
    );
  }

  /// `Copy order code`
  String get studentOrderCopyCode {
    return Intl.message(
      'Copy order code',
      name: 'studentOrderCopyCode',
      desc: 'studentOrderCopyCode',
      args: [],
    );
  }

  /// `Order code`
  String get studentOrderCodeLabel {
    return Intl.message(
      'Order code',
      name: 'studentOrderCodeLabel',
      desc: 'studentOrderCodeLabel',
      args: [],
    );
  }

  /// `Courses`
  String get studentOrderCourses {
    return Intl.message(
      'Courses',
      name: 'studentOrderCourses',
      desc: 'studentOrderCourses',
      args: [],
    );
  }

  /// `Payment`
  String get studentOrderPayment {
    return Intl.message(
      'Payment',
      name: 'studentOrderPayment',
      desc: 'studentOrderPayment',
      args: [],
    );
  }

  /// `Timeline`
  String get studentOrderTimeline {
    return Intl.message(
      'Timeline',
      name: 'studentOrderTimeline',
      desc: 'studentOrderTimeline',
      args: [],
    );
  }

  /// `Subtotal`
  String get studentOrderSubtotal {
    return Intl.message(
      'Subtotal',
      name: 'studentOrderSubtotal',
      desc: 'studentOrderSubtotal',
      args: [],
    );
  }

  /// `Discount`
  String get studentOrderDiscount {
    return Intl.message(
      'Discount',
      name: 'studentOrderDiscount',
      desc: 'studentOrderDiscount',
      args: [],
    );
  }

  /// `Fee`
  String get studentOrderFee {
    return Intl.message(
      'Fee',
      name: 'studentOrderFee',
      desc: 'studentOrderFee',
      args: [],
    );
  }

  /// `Method`
  String get studentOrderMethod {
    return Intl.message(
      'Method',
      name: 'studentOrderMethod',
      desc: 'studentOrderMethod',
      args: [],
    );
  }

  /// `VietQR`
  String get studentOrderMethodQr {
    return Intl.message(
      'VietQR',
      name: 'studentOrderMethodQr',
      desc: 'studentOrderMethodQr',
      args: [],
    );
  }

  /// `Bank transfer`
  String get studentOrderMethodBank {
    return Intl.message(
      'Bank transfer',
      name: 'studentOrderMethodBank',
      desc: 'studentOrderMethodBank',
      args: [],
    );
  }

  /// `Self-paced`
  String get studentOrderSelfStudy {
    return Intl.message(
      'Self-paced',
      name: 'studentOrderSelfStudy',
      desc: 'studentOrderSelfStudy',
      args: [],
    );
  }

  /// `Order placed`
  String get studentOrderCreated {
    return Intl.message(
      'Order placed',
      name: 'studentOrderCreated',
      desc: 'studentOrderCreated',
      args: [],
    );
  }

  /// `Payment received`
  String get studentOrderPaid {
    return Intl.message(
      'Payment received',
      name: 'studentOrderPaid',
      desc: 'studentOrderPaid',
      args: [],
    );
  }

  /// `Pay by`
  String get studentOrderPayBy {
    return Intl.message(
      'Pay by',
      name: 'studentOrderPayBy',
      desc: 'studentOrderPayBy',
      args: [],
    );
  }

  /// `Order cancelled`
  String get studentOrderCancelledEvent {
    return Intl.message(
      'Order cancelled',
      name: 'studentOrderCancelledEvent',
      desc: 'studentOrderCancelledEvent',
      args: [],
    );
  }

  /// `Continue payment`
  String get studentOrderContinuePay {
    return Intl.message(
      'Continue payment',
      name: 'studentOrderContinuePay',
      desc: 'studentOrderContinuePay',
      args: [],
    );
  }

  /// `Payment arrived late. Support will refund you.`
  String get studentOrderRefundNeeded {
    return Intl.message(
      'Payment arrived late. Support will refund you.',
      name: 'studentOrderRefundNeeded',
      desc: 'studentOrderRefundNeeded',
      args: [],
    );
  }

  /// `Created by your parent`
  String get studentOrderParentNote {
    return Intl.message(
      'Created by your parent',
      name: 'studentOrderParentNote',
      desc: 'studentOrderParentNote',
      args: [],
    );
  }

  /// `Order not found`
  String get studentOrderNotFound {
    return Intl.message(
      'Order not found',
      name: 'studentOrderNotFound',
      desc: 'studentOrderNotFound',
      args: [],
    );
  }

  /// `Order cancelled`
  String get studentOrderCancelDone {
    return Intl.message(
      'Order cancelled',
      name: 'studentOrderCancelDone',
      desc: 'studentOrderCancelDone',
      args: [],
    );
  }

  /// `Buy coins`
  String get studentCoinBuyTitle {
    return Intl.message(
      'Buy coins',
      name: 'studentCoinBuyTitle',
      desc: 'studentCoinBuyTitle',
      args: [],
    );
  }

  /// `Coin purchases`
  String get studentCoinBuyHistory {
    return Intl.message(
      'Coin purchases',
      name: 'studentCoinBuyHistory',
      desc: 'studentCoinBuyHistory',
      args: [],
    );
  }

  /// `Current balance`
  String get studentCoinBalanceLabel {
    return Intl.message(
      'Current balance',
      name: 'studentCoinBalanceLabel',
      desc: 'studentCoinBalanceLabel',
      args: [],
    );
  }

  /// `Choose a package`
  String get studentCoinPickPackage {
    return Intl.message(
      'Choose a package',
      name: 'studentCoinPickPackage',
      desc: 'studentCoinPickPackage',
      args: [],
    );
  }

  /// `+{amount} bonus coins`
  String studentCoinBonus(String amount) {
    return Intl.message(
      '+$amount bonus coins',
      name: 'studentCoinBonus',
      desc: 'studentCoinBonus',
      args: [amount],
    );
  }

  /// `Popular`
  String get studentCoinFeatured {
    return Intl.message(
      'Popular',
      name: 'studentCoinFeatured',
      desc: 'studentCoinFeatured',
      args: [],
    );
  }

  /// `−{percent}%`
  String studentCoinDiscount(String percent) {
    return Intl.message(
      '−$percent%',
      name: 'studentCoinDiscount',
      desc: 'studentCoinDiscount',
      args: [percent],
    );
  }

  /// `Pay`
  String get studentCoinPay {
    return Intl.message(
      'Pay',
      name: 'studentCoinPay',
      desc: 'studentCoinPay',
      args: [],
    );
  }

  /// `Couldn't load coin packages`
  String get studentCoinPackagesFailed {
    return Intl.message(
      'Couldn\'t load coin packages',
      name: 'studentCoinPackagesFailed',
      desc: 'studentCoinPackagesFailed',
      args: [],
    );
  }

  /// `No coin packages yet`
  String get studentCoinPackagesEmpty {
    return Intl.message(
      'No coin packages yet',
      name: 'studentCoinPackagesEmpty',
      desc: 'studentCoinPackagesEmpty',
      args: [],
    );
  }

  /// `Couldn't start the purchase`
  String get studentCoinPurchaseFailed {
    return Intl.message(
      'Couldn\'t start the purchase',
      name: 'studentCoinPurchaseFailed',
      desc: 'studentCoinPurchaseFailed',
      args: [],
    );
  }

  /// `Credited`
  String get studentCoinStatusCredited {
    return Intl.message(
      'Credited',
      name: 'studentCoinStatusCredited',
      desc: 'studentCoinStatusCredited',
      args: [],
    );
  }

  /// `No coin purchases yet`
  String get studentCoinHistoryEmpty {
    return Intl.message(
      'No coin purchases yet',
      name: 'studentCoinHistoryEmpty',
      desc: 'studentCoinHistoryEmpty',
      args: [],
    );
  }

  /// `Couldn't load coin purchases`
  String get studentCoinHistoryFailed {
    return Intl.message(
      'Couldn\'t load coin purchases',
      name: 'studentCoinHistoryFailed',
      desc: 'studentCoinHistoryFailed',
      args: [],
    );
  }

  /// `{coins} + {bonus} coins`
  String studentCoinHistoryTotal(String coins, String bonus) {
    return Intl.message(
      '$coins + $bonus coins',
      name: 'studentCoinHistoryTotal',
      desc: 'studentCoinHistoryTotal',
      args: [coins, bonus],
    );
  }

  /// `Gift coins`
  String get studentCoinGiftTitle {
    return Intl.message(
      'Gift coins',
      name: 'studentCoinGiftTitle',
      desc: 'studentCoinGiftTitle',
      args: [],
    );
  }

  /// `Recipient`
  String get studentCoinGiftReceiver {
    return Intl.message(
      'Recipient',
      name: 'studentCoinGiftReceiver',
      desc: 'studentCoinGiftReceiver',
      args: [],
    );
  }

  /// `Choose recipient`
  String get studentCoinGiftPick {
    return Intl.message(
      'Choose recipient',
      name: 'studentCoinGiftPick',
      desc: 'studentCoinGiftPick',
      args: [],
    );
  }

  /// `Change`
  String get studentCoinGiftChange {
    return Intl.message(
      'Change',
      name: 'studentCoinGiftChange',
      desc: 'studentCoinGiftChange',
      args: [],
    );
  }

  /// `friend`
  String get studentCoinGiftFriend {
    return Intl.message(
      'friend',
      name: 'studentCoinGiftFriend',
      desc: 'studentCoinGiftFriend',
      args: [],
    );
  }

  /// `Coins`
  String get studentCoinGiftAmount {
    return Intl.message(
      'Coins',
      name: 'studentCoinGiftAmount',
      desc: 'studentCoinGiftAmount',
      args: [],
    );
  }

  /// `Balance {balance} · {left} left after gifting`
  String studentCoinGiftRemaining(String balance, String left) {
    return Intl.message(
      'Balance $balance · $left left after gifting',
      name: 'studentCoinGiftRemaining',
      desc: 'studentCoinGiftRemaining',
      args: [balance, left],
    );
  }

  /// `Not enough coins, balance {balance}`
  String studentCoinGiftInsufficient(String balance) {
    return Intl.message(
      'Not enough coins, balance $balance',
      name: 'studentCoinGiftInsufficient',
      desc: 'studentCoinGiftInsufficient',
      args: [balance],
    );
  }

  /// `Message`
  String get studentCoinGiftMessage {
    return Intl.message(
      'Message',
      name: 'studentCoinGiftMessage',
      desc: 'studentCoinGiftMessage',
      args: [],
    );
  }

  /// `Gift {amount} coins`
  String studentCoinGiftSubmit(String amount) {
    return Intl.message(
      'Gift $amount coins',
      name: 'studentCoinGiftSubmit',
      desc: 'studentCoinGiftSubmit',
      args: [amount],
    );
  }

  /// `Gift {amount} coins to {name}?`
  String studentCoinGiftConfirmTitle(String amount, String name) {
    return Intl.message(
      'Gift $amount coins to $name?',
      name: 'studentCoinGiftConfirmTitle',
      desc: 'studentCoinGiftConfirmTitle',
      args: [amount, name],
    );
  }

  /// `Gifts can't be undone.`
  String get studentCoinGiftConfirmText {
    return Intl.message(
      'Gifts can\'t be undone.',
      name: 'studentCoinGiftConfirmText',
      desc: 'studentCoinGiftConfirmText',
      args: [],
    );
  }

  /// `Gift`
  String get studentCoinGiftConfirm {
    return Intl.message(
      'Gift',
      name: 'studentCoinGiftConfirm',
      desc: 'studentCoinGiftConfirm',
      args: [],
    );
  }

  /// `Gifted {amount} coins`
  String studentCoinGiftDoneTitle(String amount) {
    return Intl.message(
      'Gifted $amount coins',
      name: 'studentCoinGiftDoneTitle',
      desc: 'studentCoinGiftDoneTitle',
      args: [amount],
    );
  }

  /// `{name} has received the coins.`
  String studentCoinGiftDoneText(String name) {
    return Intl.message(
      '$name has received the coins.',
      name: 'studentCoinGiftDoneText',
      desc: 'studentCoinGiftDoneText',
      args: [name],
    );
  }

  /// `New balance`
  String get studentCoinGiftNewBalance {
    return Intl.message(
      'New balance',
      name: 'studentCoinGiftNewBalance',
      desc: 'studentCoinGiftNewBalance',
      args: [],
    );
  }

  /// `Couldn't send the gift`
  String get studentCoinGiftFailed {
    return Intl.message(
      'Couldn\'t send the gift',
      name: 'studentCoinGiftFailed',
      desc: 'studentCoinGiftFailed',
      args: [],
    );
  }

  /// `No friends to gift yet`
  String get studentCoinGiftFriendsEmpty {
    return Intl.message(
      'No friends to gift yet',
      name: 'studentCoinGiftFriendsEmpty',
      desc: 'studentCoinGiftFriendsEmpty',
      args: [],
    );
  }

  /// `Couldn't load friends`
  String get studentCoinGiftFriendsFailed {
    return Intl.message(
      'Couldn\'t load friends',
      name: 'studentCoinGiftFriendsFailed',
      desc: 'studentCoinGiftFriendsFailed',
      args: [],
    );
  }

  /// `Permanently disable this account`
  String get accountDeleteRowSubtitle {
    return Intl.message(
      'Permanently disable this account',
      name: 'accountDeleteRowSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete account permanently`
  String get accountDeleteHeading {
    return Intl.message(
      'Delete account permanently',
      name: 'accountDeleteHeading',
      desc: '',
      args: [],
    );
  }

  /// `What happens`
  String get accountDeleteEffectsTitle {
    return Intl.message(
      'What happens',
      name: 'accountDeleteEffectsTitle',
      desc: '',
      args: [],
    );
  }

  /// `The account is disabled and can no longer sign in.`
  String get accountDeleteEffectDisabled {
    return Intl.message(
      'The account is disabled and can no longer sign in.',
      name: 'accountDeleteEffectDisabled',
      desc: '',
      args: [],
    );
  }

  /// `You are signed out on every device.`
  String get accountDeleteEffectSignedOut {
    return Intl.message(
      'You are signed out on every device.',
      name: 'accountDeleteEffectSignedOut',
      desc: '',
      args: [],
    );
  }

  /// `Purchased courses, coins and certificates can no longer be accessed.`
  String get accountDeleteEffectContent {
    return Intl.message(
      'Purchased courses, coins and certificates can no longer be accessed.',
      name: 'accountDeleteEffectContent',
      desc: '',
      args: [],
    );
  }

  /// `Teachers must withdraw their whole wallet balance and wait for pending withdrawals first.`
  String get accountDeleteEffectTeacherBalance {
    return Intl.message(
      'Teachers must withdraw their whole wallet balance and wait for pending withdrawals first.',
      name: 'accountDeleteEffectTeacherBalance',
      desc: '',
      args: [],
    );
  }

  /// `Enter your password to confirm`
  String get accountDeletePasswordLabel {
    return Intl.message(
      'Enter your password to confirm',
      name: 'accountDeletePasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Signed up with Google or Facebook and have no password? Sign out and use “Forgot password” to set one first.`
  String get accountDeleteOauthHint {
    return Intl.message(
      'Signed up with Google or Facebook and have no password? Sign out and use “Forgot password” to set one first.',
      name: 'accountDeleteOauthHint',
      desc: '',
      args: [],
    );
  }

  /// `Delete permanently`
  String get accountDeleteSubmit {
    return Intl.message(
      'Delete permanently',
      name: 'accountDeleteSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Delete account now?`
  String get accountDeleteConfirmTitle {
    return Intl.message(
      'Delete account now?',
      name: 'accountDeleteConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `You cannot restore this account yourself.`
  String get accountDeleteConfirmBody {
    return Intl.message(
      'You cannot restore this account yourself.',
      name: 'accountDeleteConfirmBody',
      desc: '',
      args: [],
    );
  }

  /// `Keep account`
  String get accountDeleteKeep {
    return Intl.message(
      'Keep account',
      name: 'accountDeleteKeep',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get accountDeleteConfirmAction {
    return Intl.message(
      'Delete',
      name: 'accountDeleteConfirmAction',
      desc: '',
      args: [],
    );
  }

  /// `Incorrect password`
  String get accountDeleteWrongPassword {
    return Intl.message(
      'Incorrect password',
      name: 'accountDeleteWrongPassword',
      desc: '',
      args: [],
    );
  }

  /// `Your wallet still has a balance or a pending withdrawal. Withdraw everything before deleting.`
  String get accountDeleteHasBalance {
    return Intl.message(
      'Your wallet still has a balance or a pending withdrawal. Withdraw everything before deleting.',
      name: 'accountDeleteHasBalance',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete the account. Please try again.`
  String get accountDeleteFailed {
    return Intl.message(
      'Could not delete the account. Please try again.',
      name: 'accountDeleteFailed',
      desc: '',
      args: [],
    );
  }

  /// `Who sees your profile and leaderboard name`
  String get privacyRowSubtitle {
    return Intl.message(
      'Who sees your profile and leaderboard name',
      name: 'privacyRowSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Who can see your profile`
  String get privacyProfileSection {
    return Intl.message(
      'Who can see your profile',
      name: 'privacyProfileSection',
      desc: '',
      args: [],
    );
  }

  /// `Public`
  String get privacyProfilePublic {
    return Intl.message(
      'Public',
      name: 'privacyProfilePublic',
      desc: '',
      args: [],
    );
  }

  /// `Everyone sees your full profile`
  String get privacyProfilePublicHint {
    return Intl.message(
      'Everyone sees your full profile',
      name: 'privacyProfilePublicHint',
      desc: '',
      args: [],
    );
  }

  /// `Friends`
  String get privacyProfileFriends {
    return Intl.message(
      'Friends',
      name: 'privacyProfileFriends',
      desc: '',
      args: [],
    );
  }

  /// `Only friends see everything; others see name and photo`
  String get privacyProfileFriendsHint {
    return Intl.message(
      'Only friends see everything; others see name and photo',
      name: 'privacyProfileFriendsHint',
      desc: '',
      args: [],
    );
  }

  /// `Private`
  String get privacyProfilePrivate {
    return Intl.message(
      'Private',
      name: 'privacyProfilePrivate',
      desc: '',
      args: [],
    );
  }

  /// `Others only see your name and photo`
  String get privacyProfilePrivateHint {
    return Intl.message(
      'Others only see your name and photo',
      name: 'privacyProfilePrivateHint',
      desc: '',
      args: [],
    );
  }

  /// `Hidden`
  String get privacyProfileHidden {
    return Intl.message(
      'Hidden',
      name: 'privacyProfileHidden',
      desc: '',
      args: [],
    );
  }

  /// `Others cannot open your profile`
  String get privacyProfileHiddenHint {
    return Intl.message(
      'Others cannot open your profile',
      name: 'privacyProfileHiddenHint',
      desc: '',
      args: [],
    );
  }

  /// `Activity status`
  String get privacyActivitySection {
    return Intl.message(
      'Activity status',
      name: 'privacyActivitySection',
      desc: '',
      args: [],
    );
  }

  /// `Everyone`
  String get privacyActivityEveryone {
    return Intl.message(
      'Everyone',
      name: 'privacyActivityEveryone',
      desc: '',
      args: [],
    );
  }

  /// `Friends only`
  String get privacyActivityFriends {
    return Intl.message(
      'Friends only',
      name: 'privacyActivityFriends',
      desc: '',
      args: [],
    );
  }

  /// `No one`
  String get privacyActivityNone {
    return Intl.message(
      'No one',
      name: 'privacyActivityNone',
      desc: '',
      args: [],
    );
  }

  /// `Name on leaderboards`
  String get privacyLeaderboardSection {
    return Intl.message(
      'Name on leaderboards',
      name: 'privacyLeaderboardSection',
      desc: '',
      args: [],
    );
  }

  /// `Full name`
  String get privacyLeaderboardName {
    return Intl.message(
      'Full name',
      name: 'privacyLeaderboardName',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get privacyLeaderboardUsername {
    return Intl.message(
      'Username',
      name: 'privacyLeaderboardUsername',
      desc: '',
      args: [],
    );
  }

  /// `Anonymous`
  String get privacyLeaderboardAnonymous {
    return Intl.message(
      'Anonymous',
      name: 'privacyLeaderboardAnonymous',
      desc: '',
      args: [],
    );
  }

  /// `Shown as “Anonymous learner”`
  String get privacyLeaderboardAnonymousHint {
    return Intl.message(
      'Shown as “Anonymous learner”',
      name: 'privacyLeaderboardAnonymousHint',
      desc: '',
      args: [],
    );
  }

  /// `Saved`
  String get privacySaved {
    return Intl.message('Saved', name: 'privacySaved', desc: '', args: []);
  }

  /// `Could not save, your previous choice was restored`
  String get privacySaveFailed {
    return Intl.message(
      'Could not save, your previous choice was restored',
      name: 'privacySaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load privacy settings`
  String get privacyLoadFailed {
    return Intl.message(
      'Could not load privacy settings',
      name: 'privacyLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Resume from {time}`
  String lessonResumeFrom(String time) {
    return Intl.message(
      'Resume from $time',
      name: 'lessonResumeFrom',
      desc: '',
      args: [time],
    );
  }

  /// `Watched {percent}%`
  String lessonWatchedPercent(int percent) {
    return Intl.message(
      'Watched $percent%',
      name: 'lessonWatchedPercent',
      desc: '',
      args: [percent],
    );
  }

  /// `No time limit`
  String get quizNoTimeLimit {
    return Intl.message(
      'No time limit',
      name: 'quizNoTimeLimit',
      desc: '',
      args: [],
    );
  }

  /// `Your teacher hid the answers`
  String get quizAnswersHiddenTitle {
    return Intl.message(
      'Your teacher hid the answers',
      name: 'quizAnswersHiddenTitle',
      desc: '',
      args: [],
    );
  }

  /// `You can only see the score of this attempt.`
  String get quizAnswersHiddenBody {
    return Intl.message(
      'You can only see the score of this attempt.',
      name: 'quizAnswersHiddenBody',
      desc: '',
      args: [],
    );
  }

  /// `Answered`
  String get quizReviewAnswered {
    return Intl.message(
      'Answered',
      name: 'quizReviewAnswered',
      desc: '',
      args: [],
    );
  }

  /// `Skipped`
  String get quizReviewSkipped {
    return Intl.message(
      'Skipped',
      name: 'quizReviewSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get scheduleSessionCancelled {
    return Intl.message(
      'Cancelled',
      name: 'scheduleSessionCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Extra`
  String get scheduleSessionExtra {
    return Intl.message(
      'Extra',
      name: 'scheduleSessionExtra',
      desc: '',
      args: [],
    );
  }

  /// `Class session`
  String get sessionDetailTitle {
    return Intl.message(
      'Class session',
      name: 'sessionDetailTitle',
      desc: '',
      args: [],
    );
  }

  /// `Class`
  String get sessionDetailClass {
    return Intl.message(
      'Class',
      name: 'sessionDetailClass',
      desc: '',
      args: [],
    );
  }

  /// `Teacher`
  String get sessionDetailTeacher {
    return Intl.message(
      'Teacher',
      name: 'sessionDetailTeacher',
      desc: '',
      args: [],
    );
  }

  /// `Room`
  String get sessionDetailRoom {
    return Intl.message('Room', name: 'sessionDetailRoom', desc: '', args: []);
  }

  /// `Topic`
  String get sessionDetailTopic {
    return Intl.message(
      'Topic',
      name: 'sessionDetailTopic',
      desc: '',
      args: [],
    );
  }

  /// `Notes`
  String get sessionDetailNotes {
    return Intl.message(
      'Notes',
      name: 'sessionDetailNotes',
      desc: '',
      args: [],
    );
  }

  /// `Attendance`
  String get sessionDetailAttendance {
    return Intl.message(
      'Attendance',
      name: 'sessionDetailAttendance',
      desc: '',
      args: [],
    );
  }

  /// `Not checked in`
  String get sessionDetailNotCheckedIn {
    return Intl.message(
      'Not checked in',
      name: 'sessionDetailNotCheckedIn',
      desc: '',
      args: [],
    );
  }

  /// `Checked in {time}`
  String sessionDetailCheckedInAt(String time) {
    return Intl.message(
      'Checked in $time',
      name: 'sessionDetailCheckedInAt',
      desc: '',
      args: [time],
    );
  }

  /// `{start} – {end}`
  String sessionDetailAttendedRange(String start, String end) {
    return Intl.message(
      '$start – $end',
      name: 'sessionDetailAttendedRange',
      desc: '',
      args: [start, end],
    );
  }

  /// `Check in`
  String get sessionDetailCheckIn {
    return Intl.message(
      'Check in',
      name: 'sessionDetailCheckIn',
      desc: '',
      args: [],
    );
  }

  /// `Check out`
  String get sessionDetailCheckOut {
    return Intl.message(
      'Check out',
      name: 'sessionDetailCheckOut',
      desc: '',
      args: [],
    );
  }

  /// `Open course`
  String get sessionDetailOpenCourse {
    return Intl.message(
      'Open course',
      name: 'sessionDetailOpenCourse',
      desc: '',
      args: [],
    );
  }

  /// `Could not record attendance. Please try again.`
  String get sessionDetailCheckFailed {
    return Intl.message(
      'Could not record attendance. Please try again.',
      name: 'sessionDetailCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `Attendance for this session is closed`
  String get sessionDetailCheckClosed {
    return Intl.message(
      'Attendance for this session is closed',
      name: 'sessionDetailCheckClosed',
      desc: '',
      args: [],
    );
  }

  /// `You can only check in on the session day`
  String get sessionDetailCheckOtherDay {
    return Intl.message(
      'You can only check in on the session day',
      name: 'sessionDetailCheckOtherDay',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'de'),
      Locale.fromSubtags(languageCode: 'pt'),
      Locale.fromSubtags(languageCode: 'uk'),
      Locale.fromSubtags(languageCode: 'vi'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
