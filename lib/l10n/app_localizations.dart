import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('pt'),
    Locale('uk'),
    Locale('vi'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'ForteX'**
  String get appTitle;

  /// The title of the sample items
  ///
  /// In en, this message translates to:
  /// **'Sample Items'**
  String get itemsTitle;

  /// The title of the emails screen
  ///
  /// In en, this message translates to:
  /// **'Emails'**
  String get emailsTitle;

  /// The title of the launches screen
  ///
  /// In en, this message translates to:
  /// **'Launches'**
  String get launchesTitle;

  /// The title of the item
  ///
  /// In en, this message translates to:
  /// **'Sample Item {id}'**
  String itemTitle(Object id);

  /// The title of the settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Title for appearance screen
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Title for enabling dynamic colors from wallpaper
  ///
  /// In en, this message translates to:
  /// **'Use dynamic colors'**
  String get dynamicColorSettingsItemTitle;

  /// Description for dynamic color setting
  ///
  /// In en, this message translates to:
  /// **'Adapt app colors to your wallpaper'**
  String get dynamicColorSettingsItemDescription;

  /// Title for selecting light/dark/system theme
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get darkThemeSettingsItemTitle;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkThemeOnSettingsItemTitle;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get darkThemeOffSettingsItemTitle;

  /// Option to follow system theme
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get darkThemeFollowSystemSettingsItemTitle;

  /// Label for the retry button on error screens
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgainButton;

  /// Title for appearance settings item
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSettingsItem;

  /// Description for appearance settings item
  ///
  /// In en, this message translates to:
  /// **'Dark theme dynamic color, languages'**
  String get appearanceSettingsItemDescription;

  /// Title for about settings item
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSettingsItem;

  /// Description for about settings item
  ///
  /// In en, this message translates to:
  /// **'Version, links, feedback'**
  String get aboutSettingsItemDescription;

  /// The mission launch item label
  ///
  /// In en, this message translates to:
  /// **'Mission: {mission}'**
  String missionTitle(Object mission);

  /// Launched at item label
  ///
  /// In en, this message translates to:
  /// **'Launched at: {launchedAt}'**
  String launchedAt(Object launchedAt);

  /// Rocket item label
  ///
  /// In en, this message translates to:
  /// **'Rocket: {rocketName} ({rocketType})'**
  String rocket(Object rocketName, Object rocketType);

  /// Shows how many days ago from today
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysSinceTodayTitle(Object days);

  /// Shows how many days from today
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String daysFromTodayTitle(Object days);

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @systemThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get systemThemeTitle;

  /// No description provided for @lightThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightThemeTitle;

  /// No description provided for @darkThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkThemeTitle;

  /// No description provided for @lightGoldThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Light Gold'**
  String get lightGoldThemeTitle;

  /// No description provided for @darkGoldThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark Gold'**
  String get darkGoldThemeTitle;

  /// No description provided for @lightMintThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Light Mint'**
  String get lightMintThemeTitle;

  /// No description provided for @darkMintThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark Mint'**
  String get darkMintThemeTitle;

  /// No description provided for @experimentalThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Experimental Theme'**
  String get experimentalThemeTitle;

  /// The title of the Item Details screen
  ///
  /// In en, this message translates to:
  /// **'Item Details'**
  String get itemDetailsTitle;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Empty list'**
  String get emptyList;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @newsScreen.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsScreen;

  /// No description provided for @disabledButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabledButtonTitle;

  /// No description provided for @disabledRoundedButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Disabled Rounded'**
  String get disabledRoundedButtonTitle;

  /// No description provided for @disabledWithIconButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Disabled With Icon'**
  String get disabledWithIconButtonTitle;

  /// No description provided for @enabledButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabledButtonTitle;

  /// No description provided for @borderRadiusButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'BorderRadius'**
  String get borderRadiusButtonTitle;

  /// No description provided for @borderSideButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'BorderSide'**
  String get borderSideButtonTitle;

  /// No description provided for @iconButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'With Icon'**
  String get iconButtonTitle;

  /// No description provided for @iconAndPaddingButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'With Icon Padding'**
  String get iconAndPaddingButtonTitle;

  /// No description provided for @transparentButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get transparentButtonTitle;

  /// The title for the mission timeline card
  ///
  /// In en, this message translates to:
  /// **'Mission Timeline'**
  String get missionTimeline;

  /// Label for the static fire test item in the timeline
  ///
  /// In en, this message translates to:
  /// **'Static Fire Test'**
  String get staticFireTest;

  /// Label for the launch item in the timeline
  ///
  /// In en, this message translates to:
  /// **'Launch'**
  String get launch;

  /// Label for the mission success item in the timeline
  ///
  /// In en, this message translates to:
  /// **'Mission Success'**
  String get missionSuccess;

  /// Subtitle for mission success item
  ///
  /// In en, this message translates to:
  /// **'Objectives Completed'**
  String get objectivesCompleted;

  /// Displayed when the mission has succeeded
  ///
  /// In en, this message translates to:
  /// **'Mission Successful'**
  String get missionSuccessful;

  /// Displayed when the mission has failed
  ///
  /// In en, this message translates to:
  /// **'Mission Failed'**
  String get missionFailed;

  /// Subtitle when mission succeeded
  ///
  /// In en, this message translates to:
  /// **'All objectives completed'**
  String get allObjectivesCompleted;

  /// Subtitle when mission failed
  ///
  /// In en, this message translates to:
  /// **'Mission objectives not met'**
  String get objectivesNotMet;

  /// Label for the rocket stat card
  ///
  /// In en, this message translates to:
  /// **'Rocket'**
  String get rocketTitle;

  /// Label for the payload stat card
  ///
  /// In en, this message translates to:
  /// **'Payload'**
  String get payload;

  /// Label for the orbit stat card
  ///
  /// In en, this message translates to:
  /// **'Orbit'**
  String get orbit;

  /// Title for the rocket card section
  ///
  /// In en, this message translates to:
  /// **'Rocket Details'**
  String get rocketDetails;

  /// Label for rocket name in rocket details
  ///
  /// In en, this message translates to:
  /// **'Rocket Name'**
  String get rocketName;

  /// Label for rocket type in rocket details
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get rocketType;

  /// Label for rocket block number
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get rocketBlock;

  /// Title for the first stage details
  ///
  /// In en, this message translates to:
  /// **'🚀 First Stage'**
  String get firstStage;

  /// Label for the core serial number
  ///
  /// In en, this message translates to:
  /// **'Core Serial'**
  String get coreSerial;

  /// Label for flight number
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get flight;

  /// Label for landing type
  ///
  /// In en, this message translates to:
  /// **'Landing'**
  String get landing;

  /// Label for landing success indicator
  ///
  /// In en, this message translates to:
  /// **'Landing Success'**
  String get landingSuccess;

  /// Label for grid fins feature
  ///
  /// In en, this message translates to:
  /// **'Grid Fins'**
  String get gridFins;

  /// Label for landing legs feature
  ///
  /// In en, this message translates to:
  /// **'Landing Legs'**
  String get landingLegs;

  /// Label for reused feature
  ///
  /// In en, this message translates to:
  /// **'Reused'**
  String get reused;

  /// Displayed when data is not available
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// Title for the recovery ships section
  ///
  /// In en, this message translates to:
  /// **'Recovery Ships'**
  String get recoveryShips;

  /// Title of the payload section
  ///
  /// In en, this message translates to:
  /// **'Payload'**
  String get payloadTitle;

  /// Label for payload ID
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// Label for payload type
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Label for payload mass
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get mass;

  /// Label for payload manufacturer
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturer;

  /// Label for payload nationality
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// Label for payload customers
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// Title for the mission overview section
  ///
  /// In en, this message translates to:
  /// **'Mission Overview'**
  String get missionOverview;

  /// Displayed when no mission details are provided
  ///
  /// In en, this message translates to:
  /// **'No details available'**
  String get noDetails;

  /// Title for links and resources section
  ///
  /// In en, this message translates to:
  /// **'Links & Resources'**
  String get linksResources;

  /// Button label to watch video
  ///
  /// In en, this message translates to:
  /// **'Watch Video'**
  String get watchVideo;

  /// Button label for Wikipedia link
  ///
  /// In en, this message translates to:
  /// **'Wikipedia'**
  String get wikipedia;

  /// Button label for article link
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get article;

  /// Button label for Reddit discussion
  ///
  /// In en, this message translates to:
  /// **'Reddit'**
  String get reddit;

  /// Button label for press kit link
  ///
  /// In en, this message translates to:
  /// **'Press Kit'**
  String get pressKit;

  /// Title for the launch site section
  ///
  /// In en, this message translates to:
  /// **'Launch Site'**
  String get launchSite;

  /// Label for site ID
  ///
  /// In en, this message translates to:
  /// **'Site ID:'**
  String get siteIdLabel;

  /// Label for the flight number
  ///
  /// In en, this message translates to:
  /// **'Flight #{number}'**
  String flightNumber(Object number);

  /// The title of the Rockets tab
  ///
  /// In en, this message translates to:
  /// **'Rockets'**
  String get rocketsTab;

  /// Label for active rocket
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// Label for retired rocket
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get retiredStatus;

  /// Label for rocket success rate with percentage
  ///
  /// In en, this message translates to:
  /// **'{percentage}% success'**
  String successRate(Object percentage);

  /// The title of the Rockets screen
  ///
  /// In en, this message translates to:
  /// **'Rockets'**
  String get rocketsTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @specifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specifications;

  /// No description provided for @payloadCapacity.
  ///
  /// In en, this message translates to:
  /// **'Payload Capacity'**
  String get payloadCapacity;

  /// No description provided for @engineDetails.
  ///
  /// In en, this message translates to:
  /// **'Engine Details'**
  String get engineDetails;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @diameterLabel.
  ///
  /// In en, this message translates to:
  /// **'Diameter'**
  String get diameterLabel;

  /// No description provided for @massLabel.
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get massLabel;

  /// No description provided for @stagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get stagesLabel;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @numberLabel.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get numberLabel;

  /// No description provided for @propellant1Label.
  ///
  /// In en, this message translates to:
  /// **'Propellant 1'**
  String get propellant1Label;

  /// No description provided for @propellant2Label.
  ///
  /// In en, this message translates to:
  /// **'Propellant 2'**
  String get propellant2Label;

  /// No description provided for @thrustSeaLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Thrust (Sea Level)'**
  String get thrustSeaLevelLabel;

  /// No description provided for @tons.
  ///
  /// In en, this message translates to:
  /// **'tons'**
  String get tons;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @launchInformation.
  ///
  /// In en, this message translates to:
  /// **'Launch Information'**
  String get launchInformation;

  /// No description provided for @launchMass.
  ///
  /// In en, this message translates to:
  /// **'Launch Mass'**
  String get launchMass;

  /// No description provided for @launchVehicle.
  ///
  /// In en, this message translates to:
  /// **'Launch Vehicle'**
  String get launchVehicle;

  /// No description provided for @orbitalParameters.
  ///
  /// In en, this message translates to:
  /// **'Orbital Parameters'**
  String get orbitalParameters;

  /// No description provided for @millionKm.
  ///
  /// In en, this message translates to:
  /// **'million km'**
  String get millionKm;

  /// No description provided for @missionDetails.
  ///
  /// In en, this message translates to:
  /// **'Mission Details'**
  String get missionDetails;

  /// No description provided for @trackLive.
  ///
  /// In en, this message translates to:
  /// **'Track Live'**
  String get trackLive;

  /// No description provided for @marsDistance.
  ///
  /// In en, this message translates to:
  /// **'Mars Distance'**
  String get marsDistance;

  /// No description provided for @earthDistance.
  ///
  /// In en, this message translates to:
  /// **'Earth Distance'**
  String get earthDistance;

  /// No description provided for @currentSpeed.
  ///
  /// In en, this message translates to:
  /// **'Current Speed'**
  String get currentSpeed;

  /// No description provided for @orbitalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Orbital Period'**
  String get orbitalPeriod;

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get unitDays;

  /// No description provided for @unitKph.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get unitKph;

  /// No description provided for @launched.
  ///
  /// In en, this message translates to:
  /// **'Launched: {date}'**
  String launched(Object date);

  /// No description provided for @roadsterTitle.
  ///
  /// In en, this message translates to:
  /// **'Roadster'**
  String get roadsterTitle;

  /// No description provided for @roadsterDescription.
  ///
  /// In en, this message translates to:
  /// **'Elon Musk\'s Tesla Roadster'**
  String get roadsterDescription;

  /// No description provided for @apoapsis.
  ///
  /// In en, this message translates to:
  /// **'Apoapsis'**
  String get apoapsis;

  /// No description provided for @periapsis.
  ///
  /// In en, this message translates to:
  /// **'Periapsis'**
  String get periapsis;

  /// No description provided for @semiMajorAxis.
  ///
  /// In en, this message translates to:
  /// **'Semi-major axis'**
  String get semiMajorAxis;

  /// No description provided for @eccentricity.
  ///
  /// In en, this message translates to:
  /// **'Eccentricity'**
  String get eccentricity;

  /// No description provided for @inclination.
  ///
  /// In en, this message translates to:
  /// **'Inclination'**
  String get inclination;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @core_status_active.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get core_status_active;

  /// No description provided for @core_status_lost.
  ///
  /// In en, this message translates to:
  /// **'lost'**
  String get core_status_lost;

  /// No description provided for @core_status_inactive.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get core_status_inactive;

  /// No description provided for @core_status_unknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get core_status_unknown;

  /// No description provided for @errorLoadingCores.
  ///
  /// In en, this message translates to:
  /// **'Error loading cores'**
  String get errorLoadingCores;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @firstLaunch.
  ///
  /// In en, this message translates to:
  /// **'First Launch'**
  String get firstLaunch;

  /// No description provided for @missions.
  ///
  /// In en, this message translates to:
  /// **'{count} missions'**
  String missions(Object count);

  /// No description provided for @reuses.
  ///
  /// In en, this message translates to:
  /// **'{count} reuses'**
  String reuses(Object count);

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @core_filter_status_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get core_filter_status_all;

  /// No description provided for @core_filter_status_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get core_filter_status_active;

  /// No description provided for @core_filter_status_lost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get core_filter_status_lost;

  /// No description provided for @core_filter_status_inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get core_filter_status_inactive;

  /// No description provided for @core_filter_status_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get core_filter_status_unknown;

  /// No description provided for @core_filter_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search cores or missions...'**
  String get core_filter_search_hint;

  /// No description provided for @noCoresFound.
  ///
  /// In en, this message translates to:
  /// **'No cores found for \"{query}\"'**
  String noCoresFound(Object query);

  /// No description provided for @blockLabel.
  ///
  /// In en, this message translates to:
  /// **'Block {blockNumber}'**
  String blockLabel(Object blockNumber);

  /// No description provided for @spaceXCoresTitle.
  ///
  /// In en, this message translates to:
  /// **'SpaceX Falcon Cores'**
  String get spaceXCoresTitle;

  /// No description provided for @coresLabel.
  ///
  /// In en, this message translates to:
  /// **'Cores'**
  String get coresLabel;

  /// No description provided for @selectRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get selectRoleTitle;

  /// No description provided for @selectRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe to explore'**
  String get selectRoleSubtitle;

  /// No description provided for @continueWithRole.
  ///
  /// In en, this message translates to:
  /// **'Continue with {role}'**
  String continueWithRole(Object role);

  /// No description provided for @tapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap to select'**
  String get tapToSelect;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParent;

  /// No description provided for @roleOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get roleOrganization;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your learning journey'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get usernameHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get confirmPasswordHint;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get agreeToTerms;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP sent to {email}'**
  String otpSubtitle(Object email);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendOtp;

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}'**
  String resendOtpIn(Object seconds);

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter email to receive recovery code'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Recovery Code'**
  String get sendResetCode;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get newPasswordHint;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordButton;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @dateOfBirthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirthLabel;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bioLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPasswordLabel;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordButton;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @linkedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Linked Accounts'**
  String get linkedAccounts;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Logged In Devices'**
  String get devices;

  /// No description provided for @logoutAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Logout All Devices'**
  String get logoutAllDevices;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get errorInvalidEmail;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errorPasswordTooShort;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMismatch;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP code'**
  String get errorInvalidOtp;

  /// No description provided for @errorNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network connection error'**
  String get errorNetworkError;

  /// No description provided for @errorNetworkTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection is too slow, please try again.'**
  String get errorNetworkTimeout;

  /// No description provided for @errorNetworkBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'The connection certificate is invalid.'**
  String get errorNetworkBadCertificate;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorUnknown;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @featuredCourses.
  ///
  /// In en, this message translates to:
  /// **'Featured Courses'**
  String get featuredCourses;

  /// No description provided for @editCover.
  ///
  /// In en, this message translates to:
  /// **'Edit Cover'**
  String get editCover;

  /// No description provided for @xpPoints.
  ///
  /// In en, this message translates to:
  /// **'XP Points'**
  String get xpPoints;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get tabAchievements;

  /// No description provided for @tabChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get tabChildren;

  /// No description provided for @tabNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tabNotifications;

  /// No description provided for @joinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joinedOn(Object date);

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInfo;

  /// No description provided for @notUpdated.
  ///
  /// In en, this message translates to:
  /// **'Not updated'**
  String get notUpdated;

  /// No description provided for @joinedDate.
  ///
  /// In en, this message translates to:
  /// **'Joined Date'**
  String get joinedDate;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @switchRole.
  ///
  /// In en, this message translates to:
  /// **'Switch Role'**
  String get switchRole;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @interests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interests;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get totalEarnings;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get thisMonth;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @classes.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get classes;

  /// No description provided for @passwordAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Password & Security'**
  String get passwordAndSecurity;

  /// No description provided for @loginSection.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginSection;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @changePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use a strong password you don\'t use elsewhere'**
  String get changePasswordHint;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccess;

  /// No description provided for @loggedOutAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Logged out all devices'**
  String get loggedOutAllDevices;

  /// No description provided for @unlinkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlinked {provider}'**
  String unlinkedAccount(Object provider);

  /// No description provided for @whereYouLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Where you\'re logged in'**
  String get whereYouLoggedIn;

  /// No description provided for @logoutAll.
  ///
  /// In en, this message translates to:
  /// **'Logout All'**
  String get logoutAll;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @securityEmails.
  ///
  /// In en, this message translates to:
  /// **'Security notification emails'**
  String get securityEmails;

  /// No description provided for @securityEmailsHint.
  ///
  /// In en, this message translates to:
  /// **'View official emails from us'**
  String get securityEmailsHint;

  /// No description provided for @activityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get activityHistory;

  /// No description provided for @activityHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'View all account-related actions'**
  String get activityHistoryHint;

  /// No description provided for @accountId.
  ///
  /// In en, this message translates to:
  /// **'Account ID: {id}'**
  String accountId(Object id);

  /// No description provided for @logoutAllDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout all devices'**
  String get logoutAllDevicesTitle;

  /// No description provided for @logoutAllDevicesContent.
  ///
  /// In en, this message translates to:
  /// **'You will be logged out of all devices, including this one. You will need to log in again.'**
  String get logoutAllDevicesContent;

  /// No description provided for @unlinkAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlink {provider}'**
  String unlinkAccount(Object provider);

  /// No description provided for @unlinkAccountContent.
  ///
  /// In en, this message translates to:
  /// **'You will not be able to log in with {provider} after unlinking. Are you sure?'**
  String unlinkAccountContent(Object provider);

  /// No description provided for @unlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get unlink;

  /// No description provided for @linkOnlyProduction.
  ///
  /// In en, this message translates to:
  /// **'Linking {provider} is only available in production'**
  String linkOnlyProduction(Object provider);

  /// No description provided for @serverNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Server not configured'**
  String get serverNotConfigured;

  /// No description provided for @cannotOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Cannot open browser'**
  String get cannotOpenBrowser;

  /// No description provided for @cannotLink.
  ///
  /// In en, this message translates to:
  /// **'Cannot link with {provider}'**
  String cannotLink(Object provider);

  /// No description provided for @noDevices.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get noDevices;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get unknownDevice;

  /// No description provided for @linkWith.
  ///
  /// In en, this message translates to:
  /// **'Link with {provider}'**
  String linkWith(Object provider);

  /// No description provided for @loginWithThisProfile.
  ///
  /// In en, this message translates to:
  /// **'Login with this profile'**
  String get loginWithThisProfile;

  /// No description provided for @swipeToChangeProfile.
  ///
  /// In en, this message translates to:
  /// **'Swipe to change profile'**
  String get swipeToChangeProfile;

  /// No description provided for @organizationProfile.
  ///
  /// In en, this message translates to:
  /// **'Organization profile'**
  String get organizationProfile;

  /// No description provided for @systemProfile.
  ///
  /// In en, this message translates to:
  /// **'System profile'**
  String get systemProfile;

  /// No description provided for @chooseProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose profile'**
  String get chooseProfileTitle;

  /// No description provided for @chooseProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have multiple profiles. Choose one to continue.'**
  String get chooseProfileSubtitle;

  /// No description provided for @achievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievementTitle;

  /// No description provided for @allBadges.
  ///
  /// In en, this message translates to:
  /// **'All Badges'**
  String get allBadges;

  /// No description provided for @badgesEarned.
  ///
  /// In en, this message translates to:
  /// **'{earned} / {total} badges earned'**
  String badgesEarned(Object earned, Object total);

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get overallProgress;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @notEarned.
  ///
  /// In en, this message translates to:
  /// **'Not Earned'**
  String get notEarned;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @habit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habit;

  /// No description provided for @achievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievement;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newBadge;

  /// No description provided for @certificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certificate;

  /// No description provided for @yourCertificates.
  ///
  /// In en, this message translates to:
  /// **'Your Certificates'**
  String get yourCertificates;

  /// No description provided for @certificatesEarned.
  ///
  /// In en, this message translates to:
  /// **'{count} certificates earned'**
  String certificatesEarned(Object count);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @studying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get studying;

  /// No description provided for @design.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get design;

  /// No description provided for @programming.
  ///
  /// In en, this message translates to:
  /// **'Programming'**
  String get programming;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'lessons'**
  String get lessons;

  /// No description provided for @certificateDetail.
  ///
  /// In en, this message translates to:
  /// **'Certificate Detail'**
  String get certificateDetail;

  /// No description provided for @certificateConfirm.
  ///
  /// In en, this message translates to:
  /// **'This certificate confirms you have completed the course and mastered the fundamentals.'**
  String get certificateConfirm;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @addToLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'Add to\nLinkedIn'**
  String get addToLinkedIn;

  /// No description provided for @printCertificate.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printCertificate;

  /// No description provided for @courseInfo.
  ///
  /// In en, this message translates to:
  /// **'Course Information'**
  String get courseInfo;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @completionDate.
  ///
  /// In en, this message translates to:
  /// **'Completion Date'**
  String get completionDate;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @instructor.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get instructor;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @basic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get basic;

  /// No description provided for @skillsEarned.
  ///
  /// In en, this message translates to:
  /// **'Skills Earned'**
  String get skillsEarned;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @showQrCode.
  ///
  /// In en, this message translates to:
  /// **'Show QR Code'**
  String get showQrCode;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get reportIssue;

  /// No description provided for @viewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View Certificate'**
  String get viewCertificate;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get continueLearning;

  /// No description provided for @recentBadges.
  ///
  /// In en, this message translates to:
  /// **'Recent Badges'**
  String get recentBadges;

  /// No description provided for @learningActivity.
  ///
  /// In en, this message translates to:
  /// **'Learning Activity'**
  String get learningActivity;

  /// No description provided for @daysLearned.
  ///
  /// In en, this message translates to:
  /// **'{count} days learned'**
  String daysLearned(Object count);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @learningTrend.
  ///
  /// In en, this message translates to:
  /// **'Learning Trend'**
  String get learningTrend;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @studyHours.
  ///
  /// In en, this message translates to:
  /// **'Study Hours'**
  String get studyHours;

  /// No description provided for @completedLessons.
  ///
  /// In en, this message translates to:
  /// **'Completed Lessons'**
  String get completedLessons;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get switchProfile;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfile;

  /// No description provided for @updatePersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Update your personal details'**
  String get updatePersonalDetails;

  /// No description provided for @passwordSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Password, 2FA, login devices'**
  String get passwordSecurityHint;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @managePlanBilling.
  ///
  /// In en, this message translates to:
  /// **'Manage your plan and billing'**
  String get managePlanBilling;

  /// No description provided for @customizeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Customize your notifications'**
  String get customizeNotifications;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @managePrivacySettings.
  ///
  /// In en, this message translates to:
  /// **'Manage your privacy settings'**
  String get managePrivacySettings;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get helpCenter;

  /// No description provided for @faqAndSupport.
  ///
  /// In en, this message translates to:
  /// **'FAQ and support'**
  String get faqAndSupport;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(Object version);

  /// No description provided for @signOutHint.
  ///
  /// In en, this message translates to:
  /// **'Sign out from your current account'**
  String get signOutHint;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself...'**
  String get bioHint;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @portfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolio;

  /// No description provided for @myPortfolio.
  ///
  /// In en, this message translates to:
  /// **'My Portfolio'**
  String get myPortfolio;

  /// No description provided for @editPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editPortfolio;

  /// No description provided for @previewPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewPortfolio;

  /// No description provided for @introduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introduction;

  /// No description provided for @featuredProjects.
  ///
  /// In en, this message translates to:
  /// **'Featured Projects'**
  String get featuredProjects;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @yearsExperience.
  ///
  /// In en, this message translates to:
  /// **'Years experience'**
  String get yearsExperience;

  /// No description provided for @projectsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Projects completed'**
  String get projectsCompleted;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @addProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get addProject;

  /// No description provided for @addExperience.
  ///
  /// In en, this message translates to:
  /// **'Add experience'**
  String get addExperience;

  /// No description provided for @addEducation.
  ///
  /// In en, this message translates to:
  /// **'Add education'**
  String get addEducation;

  /// No description provided for @addSkill.
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get addSkill;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @customizePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Customize portfolio'**
  String get customizePortfolio;

  /// No description provided for @manageLayout.
  ///
  /// In en, this message translates to:
  /// **'Manage layout'**
  String get manageLayout;

  /// No description provided for @toggleVisibility.
  ///
  /// In en, this message translates to:
  /// **'Toggle section visibility'**
  String get toggleVisibility;

  /// No description provided for @publicPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get publicPortfolio;

  /// No description provided for @privatePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get privatePortfolio;

  /// No description provided for @linkOnlyPortfolio.
  ///
  /// In en, this message translates to:
  /// **'People with link'**
  String get linkOnlyPortfolio;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @viewPortfolio.
  ///
  /// In en, this message translates to:
  /// **'View Portfolio'**
  String get viewPortfolio;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @projectNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: EduFlow'**
  String get projectNameHint;

  /// No description provided for @shortDescription.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get shortDescription;

  /// No description provided for @shortDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: Learning management system'**
  String get shortDescriptionHint;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @skillName.
  ///
  /// In en, this message translates to:
  /// **'Skill name'**
  String get skillName;

  /// No description provided for @skillNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: UI Design, Figma, React...'**
  String get skillNameHint;

  /// No description provided for @proficiencyLevel.
  ///
  /// In en, this message translates to:
  /// **'Proficiency level'**
  String get proficiencyLevel;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @positionHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: UI/UX Designer'**
  String get positionHint;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @companyHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: Google, Vela Studio...'**
  String get companyHint;

  /// No description provided for @jobDescription.
  ///
  /// In en, this message translates to:
  /// **'Job description'**
  String get jobDescription;

  /// No description provided for @editIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Edit introduction'**
  String get editIntroduction;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get jobTitle;

  /// No description provided for @jobTitleHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: UI/UX Designer'**
  String get jobTitleHint;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: Hanoi, Vietnam'**
  String get locationHint;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @websiteHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: yourname.design'**
  String get websiteHint;

  /// No description provided for @aboutYourself.
  ///
  /// In en, this message translates to:
  /// **'About yourself'**
  String get aboutYourself;

  /// No description provided for @aboutYourselfHint.
  ///
  /// In en, this message translates to:
  /// **'Write a few lines about you...'**
  String get aboutYourselfHint;

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder sections'**
  String get dragToReorder;

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacySettings;

  /// No description provided for @everyoneCanView.
  ///
  /// In en, this message translates to:
  /// **'Everyone can view'**
  String get everyoneCanView;

  /// No description provided for @onlyYouCanView.
  ///
  /// In en, this message translates to:
  /// **'Only you can view'**
  String get onlyYouCanView;

  /// No description provided for @onlyWithLink.
  ///
  /// In en, this message translates to:
  /// **'Only people with link can view'**
  String get onlyWithLink;

  /// No description provided for @linkCopiedToShare.
  ///
  /// In en, this message translates to:
  /// **'Link copied for sharing'**
  String get linkCopiedToShare;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @creatingPdf.
  ///
  /// In en, this message translates to:
  /// **'Creating PDF...'**
  String get creatingPdf;

  /// No description provided for @viewAsOthers.
  ///
  /// In en, this message translates to:
  /// **'View portfolio as others see it'**
  String get viewAsOthers;

  /// No description provided for @shareOnSocial.
  ///
  /// In en, this message translates to:
  /// **'Share portfolio on social media'**
  String get shareOnSocial;

  /// No description provided for @copyPortfolioLink.
  ///
  /// In en, this message translates to:
  /// **'Copy portfolio link'**
  String get copyPortfolioLink;

  /// No description provided for @downloadPortfolioPdf.
  ///
  /// In en, this message translates to:
  /// **'Download portfolio as PDF'**
  String get downloadPortfolioPdf;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @courseLoadError.
  ///
  /// In en, this message translates to:
  /// **'Cannot load course'**
  String get courseLoadError;

  /// No description provided for @lessonUnlockError.
  ///
  /// In en, this message translates to:
  /// **'You need to complete the previous lesson to unlock this one'**
  String get lessonUnlockError;

  /// No description provided for @certificateIssueError.
  ///
  /// In en, this message translates to:
  /// **'Certificate issue error: {error}'**
  String certificateIssueError(Object error);

  /// No description provided for @courseUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Course removed from saved'**
  String get courseUnsaved;

  /// No description provided for @courseSaved.
  ///
  /// In en, this message translates to:
  /// **'Course saved'**
  String get courseSaved;

  /// No description provided for @enrollmentDeveloping.
  ///
  /// In en, this message translates to:
  /// **'Enrollment feature is under development'**
  String get enrollmentDeveloping;

  /// No description provided for @enrollNow.
  ///
  /// In en, this message translates to:
  /// **'Enroll Now'**
  String get enrollNow;

  /// No description provided for @viewCertificateButton.
  ///
  /// In en, this message translates to:
  /// **'View Certificate'**
  String get viewCertificateButton;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @lessonsCompleted.
  ///
  /// In en, this message translates to:
  /// **'You have completed {completed} / {total} lessons'**
  String lessonsCompleted(Object completed, Object total);

  /// No description provided for @freeCourse.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get freeCourse;

  /// No description provided for @lessonCount.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String lessonCount(Object count);

  /// No description provided for @minuteCount.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String minuteCount(Object count);

  /// No description provided for @downloadCourseMaterial.
  ///
  /// In en, this message translates to:
  /// **'Download course materials'**
  String get downloadCourseMaterial;

  /// No description provided for @openAll.
  ///
  /// In en, this message translates to:
  /// **'Open all'**
  String get openAll;

  /// No description provided for @viewInstructorPage.
  ///
  /// In en, this message translates to:
  /// **'View instructor page'**
  String get viewInstructorPage;

  /// No description provided for @coursesAndStudents.
  ///
  /// In en, this message translates to:
  /// **'{courses} courses • {students} students'**
  String coursesAndStudents(Object courses, Object students);

  /// No description provided for @messageInstructor.
  ///
  /// In en, this message translates to:
  /// **'Message instructor'**
  String get messageInstructor;

  /// No description provided for @lessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get lessonCompleted;

  /// No description provided for @lessonInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get lessonInProgress;

  /// No description provided for @lessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lessonLocked;

  /// No description provided for @lessonNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get lessonNotStarted;

  /// No description provided for @lessonWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get lessonWatched;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson Progress'**
  String get lessonProgress;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get settingsLearning;

  /// No description provided for @settingsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get settingsOther;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get settingsLanguageVietnamese;

  /// No description provided for @settingsPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPushNotifications;

  /// No description provided for @settingsEmailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email notifications'**
  String get settingsEmailNotifications;

  /// No description provided for @settingsScheduleReminders.
  ///
  /// In en, this message translates to:
  /// **'Schedule reminders'**
  String get settingsScheduleReminders;

  /// No description provided for @settingsAutoplayVideo.
  ///
  /// In en, this message translates to:
  /// **'Autoplay video'**
  String get settingsAutoplayVideo;

  /// No description provided for @settingsPlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Default playback speed'**
  String get settingsPlaybackSpeed;

  /// No description provided for @settingsWifiDownload.
  ///
  /// In en, this message translates to:
  /// **'Download over Wi-Fi only'**
  String get settingsWifiDownload;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCache;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get settingsDarkTheme;

  /// No description provided for @helpCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get helpCenterTitle;

  /// No description provided for @helpCenterQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can we help you?'**
  String get helpCenterQuestion;

  /// No description provided for @helpContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get helpContactSupport;

  /// No description provided for @helpEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get helpEmail;

  /// No description provided for @helpHotline.
  ///
  /// In en, this message translates to:
  /// **'Hotline'**
  String get helpHotline;

  /// No description provided for @helpLiveChat.
  ///
  /// In en, this message translates to:
  /// **'Live chat'**
  String get helpLiveChat;

  /// No description provided for @helpLiveChatResponse.
  ///
  /// In en, this message translates to:
  /// **'Response within minutes'**
  String get helpLiveChatResponse;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaq;

  /// No description provided for @helpFaqPasswordChange.
  ///
  /// In en, this message translates to:
  /// **'How to change password?'**
  String get helpFaqPasswordChange;

  /// No description provided for @helpFaqPasswordChangeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Go to Account > Password & Security > Change Password to update your password.'**
  String get helpFaqPasswordChangeAnswer;

  /// No description provided for @helpFaqForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'I forgot my password, what should I do?'**
  String get helpFaqForgotPassword;

  /// No description provided for @helpFaqForgotPasswordAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the login screen, tap \'Forgot password\' and follow the instructions to reset your password via email.'**
  String get helpFaqForgotPasswordAnswer;

  /// No description provided for @helpFaqViewCertificate.
  ///
  /// In en, this message translates to:
  /// **'How to view earned certificates?'**
  String get helpFaqViewCertificate;

  /// No description provided for @helpFaqViewCertificateAnswer.
  ///
  /// In en, this message translates to:
  /// **'Go to the Achievements tab to view all certificates you have earned.'**
  String get helpFaqViewCertificateAnswer;

  /// No description provided for @helpFaqRefund.
  ///
  /// In en, this message translates to:
  /// **'I want a refund for a course?'**
  String get helpFaqRefund;

  /// No description provided for @helpFaqRefundAnswer.
  ///
  /// In en, this message translates to:
  /// **'Contact us via email or hotline within 7 days of purchase for refund support.'**
  String get helpFaqRefundAnswer;

  /// No description provided for @scheduleErrorLoadData.
  ///
  /// In en, this message translates to:
  /// **'Cannot load data'**
  String get scheduleErrorLoadData;

  /// No description provided for @scheduleOpenItem.
  ///
  /// In en, this message translates to:
  /// **'Open: {title}'**
  String scheduleOpenItem(Object title);

  /// No description provided for @scheduleCourseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Course not found'**
  String get scheduleCourseNotFound;

  /// No description provided for @scheduleNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'You are not enrolled in this course'**
  String get scheduleNotEnrolled;

  /// No description provided for @quizExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit quiz?'**
  String get quizExitTitle;

  /// No description provided for @quizExitContent.
  ///
  /// In en, this message translates to:
  /// **'Your progress will not be saved.'**
  String get quizExitContent;

  /// No description provided for @quizContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get quizContinue;

  /// No description provided for @quizExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get quizExit;

  /// No description provided for @quizPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get quizPrevious;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get quizNext;

  /// No description provided for @quizSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get quizSubmit;

  /// No description provided for @quizBackToLesson.
  ///
  /// In en, this message translates to:
  /// **'Back to lesson'**
  String get quizBackToLesson;

  /// No description provided for @quizRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get quizRetry;

  /// No description provided for @exerciseMinutes.
  ///
  /// In en, this message translates to:
  /// **'{duration} minutes'**
  String exerciseMinutes(Object duration);

  /// No description provided for @exercisePoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String exercisePoints(Object points);

  /// No description provided for @exerciseCompletion.
  ///
  /// In en, this message translates to:
  /// **'{rate}% completed'**
  String exerciseCompletion(Object rate);

  /// No description provided for @exerciseDoOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Do on web'**
  String get exerciseDoOnWeb;

  /// No description provided for @exerciseViewScore.
  ///
  /// In en, this message translates to:
  /// **'View score'**
  String get exerciseViewScore;

  /// No description provided for @exerciseDoExercise.
  ///
  /// In en, this message translates to:
  /// **'Do exercise'**
  String get exerciseDoExercise;

  /// No description provided for @exerciseUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get exerciseUnlimited;

  /// No description provided for @exerciseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get exerciseSubmit;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorGeneric(Object message);

  /// No description provided for @videoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Cannot load video'**
  String get videoLoadError;

  /// No description provided for @removeFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved list'**
  String get removeFromSaved;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @notificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationLabel;

  /// No description provided for @notificationSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get notificationSessionExpired;

  /// No description provided for @notificationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This notification no longer exists'**
  String get notificationNotFound;

  /// No description provided for @notificationMarkReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read'**
  String get notificationMarkReadFailed;

  /// No description provided for @notificationMarkAllReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark all as read'**
  String get notificationMarkAllReadFailed;

  /// No description provided for @notificationDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete notification'**
  String get notificationDeleteFailed;

  /// No description provided for @featureDeveloping.
  ///
  /// In en, this message translates to:
  /// **'Feature is under development'**
  String get featureDeveloping;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @updateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get updateSuccess;

  /// No description provided for @addRoleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Added role {role}'**
  String addRoleSuccess(Object role);

  /// No description provided for @addRoleError.
  ///
  /// In en, this message translates to:
  /// **'Error: Cannot add role'**
  String get addRoleError;

  /// No description provided for @noRoleError.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a role, please register'**
  String get noRoleError;

  /// No description provided for @cannotLoginWith.
  ///
  /// In en, this message translates to:
  /// **'Cannot login with {provider}'**
  String cannotLoginWith(Object provider);

  /// No description provided for @pleaseSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Please go back to select a role'**
  String get pleaseSelectRole;

  /// No description provided for @parentLinkChild.
  ///
  /// In en, this message translates to:
  /// **'Link child profile'**
  String get parentLinkChild;

  /// No description provided for @parentManageChildren.
  ///
  /// In en, this message translates to:
  /// **'Manage children'**
  String get parentManageChildren;

  /// No description provided for @parentLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get parentLearning;

  /// No description provided for @parentHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get parentHome;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// Shown when the server grants an organization role the mobile app cannot open
  ///
  /// In en, this message translates to:
  /// **'Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.'**
  String get authOrgRoleUnsupported;

  /// Role registration: pending login session expired
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again to choose a role.'**
  String get authRoleSessionExpired;

  /// Role registration: loading roles failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list of roles'**
  String get authRoleLoadFailed;

  /// Role registration: select-role request failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t select the role, please try again'**
  String get authRoleSelectFailed;

  /// Role registration: server response missing token/user
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete sign-in, please try again'**
  String get authLoginIncomplete;

  /// Role registration screen title
  ///
  /// In en, this message translates to:
  /// **'Choose your role'**
  String get authRoleRegistrationTitle;

  /// Role registration screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Your account doesn\'t have a role yet. Choose one to get started.'**
  String get authRoleRegistrationSubtitle;

  /// Role registration: backend returned no self-service roles
  ///
  /// In en, this message translates to:
  /// **'No roles are available to register.'**
  String get authRoleRegistrationEmpty;

  /// Role registration: go back to login
  ///
  /// In en, this message translates to:
  /// **'Sign in with another account'**
  String get authSignInWithAnotherAccount;

  /// No description provided for @authRoleAdded.
  ///
  /// In en, this message translates to:
  /// **'Added role {role}'**
  String authRoleAdded(String role);

  /// Role registration submit button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// Label for TEACHER_APPLICANT role
  ///
  /// In en, this message translates to:
  /// **'Apply to become a teacher'**
  String get authTeacherApplicantLabel;

  /// Description for TEACHER_APPLICANT role
  ///
  /// In en, this message translates to:
  /// **'Submit a teacher application and wait for admin approval'**
  String get authTeacherApplicantDescription;

  /// Edit profile: full name validation
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get authFullNameRequired;

  /// Banner on teacher screens using preview sample data
  ///
  /// In en, this message translates to:
  /// **'Sample data · UI preview only'**
  String get teacherPreviewBanner;

  /// Teacher shell header category label
  ///
  /// In en, this message translates to:
  /// **'40STUDY TEACHER'**
  String get teacherCategoryLabel;

  /// Teacher shell workplace switcher
  ///
  /// In en, this message translates to:
  /// **'Workplace · {label}'**
  String teacherWorkplaceWithLabel(String label);

  /// Button/dialog title for coding contests editable only on web
  ///
  /// In en, this message translates to:
  /// **'Edit on web'**
  String get teacherEditOnWeb;

  /// Dialog body explaining coding contests are edited on web
  ///
  /// In en, this message translates to:
  /// **'Coding contests need their problems and test cases edited on the 40Study website (Teacher → Contests). The app can only edit multiple-choice contests.'**
  String get teacherEditOnWebCodingContest;

  /// Dismiss dialog button
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get teacherGotIt;

  /// Edit contest button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get teacherEdit;

  /// No description provided for @teacherWalletFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teacherWalletFilterAll;

  /// No description provided for @teacherWalletFilterIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get teacherWalletFilterIncome;

  /// Wallet history filter: refunds
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get teacherWalletRefund;

  /// No description provided for @studentSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get studentSessionExpired;

  /// No description provided for @studentQuizNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'This quiz has no questions'**
  String get studentQuizNoQuestions;

  /// No description provided for @studentQuizMaxAttempts.
  ///
  /// In en, this message translates to:
  /// **'You have used all attempts for this quiz'**
  String get studentQuizMaxAttempts;

  /// No description provided for @studentQuizForbidden.
  ///
  /// In en, this message translates to:
  /// **'You are not enrolled or this quiz is locked.'**
  String get studentQuizForbidden;

  /// No description provided for @studentQuizNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quiz not found.'**
  String get studentQuizNotFound;

  /// No description provided for @studentQuizSubmitForbidden.
  ///
  /// In en, this message translates to:
  /// **'Could not submit: you are not enrolled or this quiz has been locked.'**
  String get studentQuizSubmitForbidden;

  /// No description provided for @studentQuizSubmitNotFound.
  ///
  /// In en, this message translates to:
  /// **'This attempt could not be found, so it was not submitted. Please take the quiz again.'**
  String get studentQuizSubmitNotFound;

  /// No description provided for @studentQuizSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the quiz. Please try again.'**
  String get studentQuizSubmitFailed;

  /// No description provided for @studentQuizLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the quiz. Please try again.'**
  String get studentQuizLoadFailed;

  /// No description provided for @studentWishlistNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No network connection. Please try again.'**
  String get studentWishlistNetworkError;

  /// No description provided for @studentWishlistCourseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This course is no longer available to save.'**
  String get studentWishlistCourseUnavailable;

  /// No description provided for @studentWishlistUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your saved courses. Please try again.'**
  String get studentWishlistUpdateFailed;

  /// No description provided for @studentBookmarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get studentBookmarkTitle;

  /// No description provided for @studentBookmarkEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved courses yet'**
  String get studentBookmarkEmptyTitle;

  /// No description provided for @studentBookmarkEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save courses to come back to them later'**
  String get studentBookmarkEmptySubtitle;

  /// No description provided for @studentBookmarkUntitledCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentBookmarkUntitledCourse;

  /// No description provided for @studentBookmarkRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get studentBookmarkRemoveTooltip;

  /// No description provided for @studentCourseUnsaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove course from saved'**
  String get studentCourseUnsaveTooltip;

  /// No description provided for @studentCourseSaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save course'**
  String get studentCourseSaveTooltip;

  /// No description provided for @studentCourseMaterialsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Course materials not available yet'**
  String get studentCourseMaterialsUnavailable;

  /// No description provided for @studentCourseNotForSaleHeadline.
  ///
  /// In en, this message translates to:
  /// **'No longer for sale'**
  String get studentCourseNotForSaleHeadline;

  /// No description provided for @studentCourseUnavailableHeadline.
  ///
  /// In en, this message translates to:
  /// **'Course unavailable'**
  String get studentCourseUnavailableHeadline;

  /// No description provided for @studentCourseNotEligibleHeadline.
  ///
  /// In en, this message translates to:
  /// **'Cannot enroll'**
  String get studentCourseNotEligibleHeadline;

  /// No description provided for @studentCoursePaidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paid course: purchase it on the web. In-app payment is not supported yet.'**
  String get studentCoursePaidSubtitle;

  /// No description provided for @studentCourseNotForSaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This course is not accepting new enrollments.'**
  String get studentCourseNotForSaleSubtitle;

  /// No description provided for @studentCourseUnavailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This course does not exist or has not been published.'**
  String get studentCourseUnavailableSubtitle;

  /// No description provided for @studentCourseNotEligibleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your current account cannot enroll in this course.'**
  String get studentCourseNotEligibleSubtitle;

  /// No description provided for @studentLessonCongratsTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get studentLessonCongratsTitle;

  /// No description provided for @studentLessonCourseCompleted.
  ///
  /// In en, this message translates to:
  /// **'You have completed the course!'**
  String get studentLessonCourseCompleted;

  /// No description provided for @studentLessonCourseCompletedWithCertificate.
  ///
  /// In en, this message translates to:
  /// **'You have completed the course!\n\nTap \"View Certificate\" to get your certificate.'**
  String get studentLessonCourseCompletedWithCertificate;

  /// No description provided for @studentLessonCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get studentLessonCloseButton;

  /// No description provided for @studentLessonVideoUnwatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Video not finished'**
  String get studentLessonVideoUnwatchedTitle;

  /// No description provided for @studentLessonVideoUnwatchedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have not watched the video as required by the course.\n\nAre you sure you want to go to the next lesson?'**
  String get studentLessonVideoUnwatchedMessage;

  /// No description provided for @studentLessonKeepWatching.
  ///
  /// In en, this message translates to:
  /// **'Keep watching'**
  String get studentLessonKeepWatching;

  /// No description provided for @studentLessonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get studentLessonSkip;

  /// No description provided for @studentLessonQuizIncompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises not finished'**
  String get studentLessonQuizIncompleteTitle;

  /// No description provided for @studentLessonQuizIncompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Unfinished exercises: {count}.\n\nAre you sure you want to go to the next lesson?'**
  String studentLessonQuizIncompleteMessage(int count);

  /// No description provided for @studentLessonDoExercises.
  ///
  /// In en, this message translates to:
  /// **'Do exercises'**
  String get studentLessonDoExercises;

  /// No description provided for @studentLessonNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lesson not completed. Watch the full video and complete the quizzes required by the course.'**
  String get studentLessonNotCompleted;

  /// No description provided for @studentLessonTabContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get studentLessonTabContent;

  /// No description provided for @studentLessonTabDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get studentLessonTabDocuments;

  /// No description provided for @studentLessonTabExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get studentLessonTabExercises;

  /// No description provided for @studentLessonTabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get studentLessonTabNotes;

  /// No description provided for @studentLessonDocumentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents for this lesson yet'**
  String get studentLessonDocumentsEmptyTitle;

  /// No description provided for @studentLessonDocumentsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson attachments are not available in the app yet.'**
  String get studentLessonDocumentsEmptySubtitle;

  /// No description provided for @studentLessonDocumentsPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample data (demo): no real files, downloads are not supported.'**
  String get studentLessonDocumentsPreviewBanner;

  /// No description provided for @studentLessonDocumentDownloadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Download not available yet'**
  String get studentLessonDocumentDownloadUnavailable;

  /// No description provided for @studentExerciseNoRequired.
  ///
  /// In en, this message translates to:
  /// **'This lesson has no required exercises'**
  String get studentExerciseNoRequired;

  /// No description provided for @studentExercisePassedCount.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} passed'**
  String studentExercisePassedCount(int completed, int total);

  /// No description provided for @studentQuizStatusNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get studentQuizStatusNotSynced;

  /// No description provided for @studentQuizStatusPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studentQuizStatusPassed;

  /// No description provided for @studentQuizStatusPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get studentQuizStatusPractice;

  /// No description provided for @studentQuizStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get studentQuizStatusFailed;

  /// No description provided for @studentQuizDifficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get studentQuizDifficultyEasy;

  /// No description provided for @studentQuizDifficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get studentQuizDifficultyMedium;

  /// No description provided for @studentQuizDifficultyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get studentQuizDifficultyAdvanced;

  /// No description provided for @studentQuizQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String studentQuizQuestionCount(int count);

  /// No description provided for @studentQuizSyncWarning.
  ///
  /// In en, this message translates to:
  /// **'Could not load results from the server. Scores shown (if any) are saved on this device and do not count toward completion.'**
  String get studentQuizSyncWarning;

  /// No description provided for @studentQuizModeOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get studentQuizModeOfficial;

  /// No description provided for @studentQuizModePractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get studentQuizModePractice;

  /// No description provided for @studentQuizModeContest.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get studentQuizModeContest;

  /// No description provided for @studentQuizModeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get studentQuizModeOther;

  /// No description provided for @studentExerciseLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load exercises'**
  String get studentExerciseLoadFailedTitle;

  /// No description provided for @studentExerciseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get studentExerciseEmptyTitle;

  /// No description provided for @studentExerciseLoadFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and reopen the lesson'**
  String get studentExerciseLoadFailedSubtitle;

  /// No description provided for @studentExerciseEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'This lesson has no exercises or multiple-choice questions yet'**
  String get studentExerciseEmptySubtitle;

  /// No description provided for @studentQuizScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {percent}%'**
  String studentQuizScore(int percent);

  /// No description provided for @studentQuizScoreUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Score: {percent}% • not synced'**
  String studentQuizScoreUnsynced(int percent);

  /// No description provided for @studentCertificateCourseUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not identify the course. Open the certificate from the course page.'**
  String get studentCertificateCourseUnknown;

  /// No description provided for @studentDefaultUserName.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentDefaultUserName;

  /// No description provided for @studentNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get studentNavHome;

  /// No description provided for @studentNavLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get studentNavLearning;

  /// No description provided for @studentNavSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get studentNavSchedule;

  /// No description provided for @studentNavAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get studentNavAchievements;

  /// No description provided for @studentNavAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get studentNavAccount;

  /// No description provided for @studentFamilyRespondFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not process the request. Please try again.'**
  String get studentFamilyRespondFailed;

  /// No description provided for @studentFamilyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Parent link confirmed.'**
  String get studentFamilyAccepted;

  /// No description provided for @studentFamilyRejected.
  ///
  /// In en, this message translates to:
  /// **'Link request declined.'**
  String get studentFamilyRejected;

  /// No description provided for @studentFamilyUnlinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the link. Please try again.'**
  String get studentFamilyUnlinkFailed;

  /// No description provided for @studentFamilyUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Parent link removed.'**
  String get studentFamilyUnlinked;

  /// No description provided for @studentFamilyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load family link data.'**
  String get studentFamilyLoadFailed;

  /// No description provided for @studentFamilyRequestsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load link requests.'**
  String get studentFamilyRequestsLoadFailed;

  /// No description provided for @studentFamilyParentsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load linked parents.'**
  String get studentFamilyParentsLoadFailed;

  /// No description provided for @studentFamilyUnlinkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get studentFamilyUnlinkTooltip;

  /// No description provided for @studentFamilyRelationshipParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get studentFamilyRelationshipParent;

  /// No description provided for @studentFamilyRelationshipGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get studentFamilyRelationshipGuardian;

  /// No description provided for @studentFamilyRelationshipGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get studentFamilyRelationshipGrandparent;

  /// No description provided for @studentFamilyRelationshipOther.
  ///
  /// In en, this message translates to:
  /// **'Relative'**
  String get studentFamilyRelationshipOther;

  /// No description provided for @studentFamilySessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired, please sign in again.'**
  String get studentFamilySessionExpired;

  /// No description provided for @studentFamilyForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get studentFamilyForbidden;

  /// No description provided for @studentFamilyRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing that too fast. Please try again in a few minutes.'**
  String get studentFamilyRateLimited;

  /// No description provided for @studentFamilyErrorStudentNotFound.
  ///
  /// In en, this message translates to:
  /// **'No student account found with this email. Check the email or ask your child to sign up first.'**
  String get studentFamilyErrorStudentNotFound;

  /// No description provided for @studentFamilyErrorPendingExists.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already sent a request to this email, please wait for your child to confirm.'**
  String get studentFamilyErrorPendingExists;

  /// No description provided for @studentFamilyErrorAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'You\'re already linked with this student.'**
  String get studentFamilyErrorAlreadyActive;

  /// No description provided for @studentFamilyErrorCooldown.
  ///
  /// In en, this message translates to:
  /// **'Your child recently declined or removed the link. Please try again later.'**
  String get studentFamilyErrorCooldown;

  /// No description provided for @studentFamilyErrorDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the maximum number of link requests in 24 hours. Please try again later.'**
  String get studentFamilyErrorDailyLimit;

  /// No description provided for @studentFamilyErrorLinkSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send a link request to yourself.'**
  String get studentFamilyErrorLinkSelf;

  /// No description provided for @studentFamilyErrorParentRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Only parent accounts can send link requests.'**
  String get studentFamilyErrorParentRoleRequired;

  /// No description provided for @studentFamilyErrorValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid student email and choose a relationship.'**
  String get studentFamilyErrorValidationFailed;

  /// No description provided for @studentFamilyErrorCircular.
  ///
  /// In en, this message translates to:
  /// **'This account is already your parent, so it cannot be linked the other way.'**
  String get studentFamilyErrorCircular;

  /// No description provided for @studentFamilyErrorParentRoleRevoked.
  ///
  /// In en, this message translates to:
  /// **'The requesting account is no longer a parent account, so it cannot be confirmed.'**
  String get studentFamilyErrorParentRoleRevoked;

  /// No description provided for @studentFamilyErrorRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Link request not found.'**
  String get studentFamilyErrorRequestNotFound;

  /// No description provided for @studentFamilyErrorRequestNotPending.
  ///
  /// In en, this message translates to:
  /// **'This request has already been handled.'**
  String get studentFamilyErrorRequestNotPending;

  /// No description provided for @studentFamilyErrorLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'No active link found.'**
  String get studentFamilyErrorLinkNotFound;

  /// No description provided for @parentLinkLoadSentFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load sent requests.'**
  String get parentLinkLoadSentFailed;

  /// No description provided for @parentLinkSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the request, please try again.'**
  String get parentLinkSendFailed;

  /// No description provided for @parentLinkCooldownUntil.
  ///
  /// In en, this message translates to:
  /// **'Your child recently declined or removed the link. You can send a new request after {time}.'**
  String parentLinkCooldownUntil(String time);

  /// No description provided for @parentLinkSendRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent too many link requests. Please try again later.'**
  String get parentLinkSendRateLimited;

  /// No description provided for @parentLinkRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Link request sent. Your child needs to sign in and confirm.'**
  String get parentLinkRequestSent;

  /// No description provided for @parentLinkRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Link request cancelled.'**
  String get parentLinkRequestCancelled;

  /// No description provided for @parentLinkCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel the request, please try again.'**
  String get parentLinkCancelFailed;

  /// No description provided for @parentLinkChildUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Unlinked from your child.'**
  String get parentLinkChildUnlinked;

  /// No description provided for @parentLinkUnlinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unlink, please try again.'**
  String get parentLinkUnlinkFailed;

  /// No description provided for @parentLinkEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your child\'s student account email.'**
  String get parentLinkEmailRequired;

  /// No description provided for @parentLinkEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid student account email.'**
  String get parentLinkEmailInvalid;

  /// No description provided for @parentLinkRelationshipRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your relationship to your child.'**
  String get parentLinkRelationshipRequired;

  /// No description provided for @parentLinkMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message can be at most {max} characters.'**
  String parentLinkMessageTooLong(int max);

  /// No description provided for @parentLinkSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send link request'**
  String get parentLinkSendTitle;

  /// No description provided for @parentLinkEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Child\'s email'**
  String get parentLinkEmailLabel;

  /// No description provided for @parentLinkEmailHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. child@example.com'**
  String get parentLinkEmailHint;

  /// No description provided for @parentLinkRelationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'You are'**
  String get parentLinkRelationshipLabel;

  /// No description provided for @parentLinkMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to your child (optional)'**
  String get parentLinkMessageLabel;

  /// No description provided for @parentLinkStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your child to confirm'**
  String get parentLinkStatusPending;

  /// No description provided for @parentLinkCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get parentLinkCancelRequest;

  /// No description provided for @parentLinkCancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel link request?'**
  String get parentLinkCancelRequestTitle;

  /// No description provided for @parentLinkCancelRequestContent.
  ///
  /// In en, this message translates to:
  /// **'The request sent to {email} will be cancelled.'**
  String parentLinkCancelRequestContent(String email);

  /// No description provided for @parentNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get parentNo;

  /// No description provided for @parentUnlinkChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink from your child?'**
  String get parentUnlinkChildTitle;

  /// No description provided for @parentUnlinkChildContent.
  ///
  /// In en, this message translates to:
  /// **'You will no longer follow {name}\'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.'**
  String parentUnlinkChildContent(String name);

  /// No description provided for @parentUnlinkChild.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get parentUnlinkChild;

  /// No description provided for @parentLearningLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load learning data. Please try again.'**
  String get parentLearningLoadFailed;

  /// No description provided for @parentHomeChildrenSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'The children list may not be up to date.'**
  String get parentHomeChildrenSyncFailed;

  /// No description provided for @parentDemoDataBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get parentDemoDataBadge;

  /// No description provided for @parentPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get parentPleaseTryAgain;

  /// No description provided for @parentNetworkErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your network connection and try again.'**
  String get parentNetworkErrorRetry;

  /// No description provided for @parentSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired.'**
  String get parentSessionExpired;

  /// No description provided for @parentAnalyticsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load learning analytics'**
  String get parentAnalyticsLoadFailed;

  /// No description provided for @parentInboxRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh the inbox. Please try again.'**
  String get parentInboxRefreshFailed;

  /// No description provided for @parentInboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No analytics for your child yet'**
  String get parentInboxEmptyTitle;

  /// No description provided for @parentInboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The system doesn\'t provide per-child feedback and weekly reports yet.'**
  String get parentInboxEmptyMessage;

  /// No description provided for @parentInsightBreakthrough.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough progress'**
  String get parentInsightBreakthrough;

  /// No description provided for @parentInsightAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get parentInsightAttention;

  /// No description provided for @parentInsightReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get parentInsightReward;

  /// No description provided for @parentLabelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{label} (unavailable)'**
  String parentLabelUnavailable(String label);

  /// No description provided for @parentMessageTeacher.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get parentMessageTeacher;

  /// No description provided for @parentCourseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load course information. Please try again.'**
  String get parentCourseLoadFailed;

  /// No description provided for @parentInsightsNoDataMessage.
  ///
  /// In en, this message translates to:
  /// **'The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.'**
  String get parentInsightsNoDataMessage;

  /// No description provided for @parentRecommendedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No course recommendations for {name} yet'**
  String parentRecommendedEmptyTitle(String name);

  /// No description provided for @parentRecommendedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The system has no per-child course recommendations yet.'**
  String get parentRecommendedEmptyMessage;

  /// No description provided for @parentHomeworkUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled assignment'**
  String get parentHomeworkUntitled;

  /// No description provided for @parentHomeworkStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get parentHomeworkStatusCompleted;

  /// No description provided for @parentHomeworkStatusAwaitingGrade.
  ///
  /// In en, this message translates to:
  /// **'Submitted, awaiting grading'**
  String get parentHomeworkStatusAwaitingGrade;

  /// No description provided for @parentHomeworkStatusGradingError.
  ///
  /// In en, this message translates to:
  /// **'Grading error, reprocessing'**
  String get parentHomeworkStatusGradingError;

  /// No description provided for @parentHomeworkStatusNotPassed.
  ///
  /// In en, this message translates to:
  /// **'Submitted, not passed'**
  String get parentHomeworkStatusNotPassed;

  /// No description provided for @parentHomeworkStatusOverdueNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Overdue, not submitted'**
  String get parentHomeworkStatusOverdueNotSubmitted;

  /// No description provided for @parentHomeworkStatusNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get parentHomeworkStatusNotSubmitted;

  /// No description provided for @parentHomeworkTagCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get parentHomeworkTagCompleted;

  /// No description provided for @parentHomeworkTagOverdue.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get parentHomeworkTagOverdue;

  /// No description provided for @parentHomeworkTagUrgent.
  ///
  /// In en, this message translates to:
  /// **'DUE SOON'**
  String get parentHomeworkTagUrgent;

  /// No description provided for @parentHomeworkTagNoDue.
  ///
  /// In en, this message translates to:
  /// **'NO DEADLINE'**
  String get parentHomeworkTagNoDue;

  /// No description provided for @parentHomeworkTagExpired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get parentHomeworkTagExpired;

  /// No description provided for @parentHomeworkTagDueOn.
  ///
  /// In en, this message translates to:
  /// **'DUE {date}'**
  String parentHomeworkTagDueOn(String date);

  /// No description provided for @parentHomeworkNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No deadline yet'**
  String get parentHomeworkNoDueDate;

  /// No description provided for @parentHomeworkDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String parentHomeworkDueAt(String date);

  /// No description provided for @parentHomeworkExpiredAt.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String parentHomeworkExpiredAt(String date);

  /// No description provided for @parentHomeworkOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {count, plural, =1{1 day} other{{count} days}}'**
  String parentHomeworkOverdueDays(int count);

  /// No description provided for @parentHomeworkOverdueUnderOneDay.
  ///
  /// In en, this message translates to:
  /// **'Overdue by less than 1 day'**
  String get parentHomeworkOverdueUnderOneDay;

  /// No description provided for @parentHomeworkUnderOneHourLeft.
  ///
  /// In en, this message translates to:
  /// **'Less than 1 hour left'**
  String get parentHomeworkUnderOneHourLeft;

  /// No description provided for @parentHomeworkHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour left} other{{count} hours left}}'**
  String parentHomeworkHoursLeft(int count);

  /// No description provided for @parentHomeworkDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String parentHomeworkDaysLeft(int count);

  /// No description provided for @parentHomeworkLastSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Last submitted {date}'**
  String parentHomeworkLastSubmitted(String date);

  /// No description provided for @parentHomeworkTestCasesPassed.
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} test cases passed'**
  String parentHomeworkTestCasesPassed(int passed, int total);

  /// No description provided for @parentHomeworkDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment details'**
  String get parentHomeworkDetailTitle;

  /// No description provided for @parentHomeworkDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load assignment information'**
  String get parentHomeworkDetailLoadFailed;

  /// No description provided for @parentHomeworkDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Assignment information not found'**
  String get parentHomeworkDetailNotFound;

  /// No description provided for @parentHomeworkGradedResult.
  ///
  /// In en, this message translates to:
  /// **'GRADED RESULT'**
  String get parentHomeworkGradedResult;

  /// No description provided for @parentHomeworkNoRequirements.
  ///
  /// In en, this message translates to:
  /// **'No assignment description available for parents yet.'**
  String get parentHomeworkNoRequirements;

  /// No description provided for @parentHomeworkSubmissionCount.
  ///
  /// In en, this message translates to:
  /// **'Submissions: {count}'**
  String parentHomeworkSubmissionCount(int count);

  /// No description provided for @parentHomeworkFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get parentHomeworkFilterAll;

  /// No description provided for @parentHomeworkFilterSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get parentHomeworkFilterSubmitted;

  /// No description provided for @parentHomeworkFilterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get parentHomeworkFilterOverdue;

  /// No description provided for @parentChildDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get parentChildDefaultName;

  /// No description provided for @parentHomeworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get parentHomeworkTitle;

  /// No description provided for @parentHomeworkEmptyAllTitle.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet'**
  String get parentHomeworkEmptyAllTitle;

  /// No description provided for @parentHomeworkEmptyOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'No overdue assignments in the loaded list'**
  String get parentHomeworkEmptyOverdueTitle;

  /// No description provided for @parentHomeworkEmptyFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'No assignments in this section'**
  String get parentHomeworkEmptyFilterTitle;

  /// No description provided for @parentHomeworkEmptyAllMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} currently has no homework to complete.'**
  String parentHomeworkEmptyAllMessage(String name);

  /// No description provided for @parentHomeworkEmptyOverdueMessage.
  ///
  /// In en, this message translates to:
  /// **'The list isn\'t fully loaded, so some overdue assignments may not be shown yet.'**
  String get parentHomeworkEmptyOverdueMessage;

  /// No description provided for @parentHomeworkEmptyFilterMessage.
  ///
  /// In en, this message translates to:
  /// **'No assignments match the selected filter.'**
  String get parentHomeworkEmptyFilterMessage;

  /// No description provided for @parentHomeworkShowingOf.
  ///
  /// In en, this message translates to:
  /// **'Showing {loaded}/{total} assignments.'**
  String parentHomeworkShowingOf(int loaded, int total);

  /// No description provided for @parentHomeworkShowingFirst.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} assignments.'**
  String parentHomeworkShowingFirst(int count);

  /// No description provided for @parentHomeworkPartialNotice.
  ///
  /// In en, this message translates to:
  /// **'{scope} The list isn\'t fully loaded; filter counts only include loaded assignments.'**
  String parentHomeworkPartialNotice(String scope);

  /// No description provided for @parentHomeworkListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the assignment list'**
  String get parentHomeworkListLoadFailed;

  /// No description provided for @parentHomeworkListLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection or parent viewing permission and try again.'**
  String get parentHomeworkListLoadFailedMessage;

  /// No description provided for @parentProgressTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get parentProgressTimeout;

  /// No description provided for @parentProgressForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view your child\'s learning progress.'**
  String get parentProgressForbidden;

  /// No description provided for @parentProgressChildNotFound.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s information was not found.'**
  String get parentProgressChildNotFound;

  /// No description provided for @parentProgressLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load learning progress. Please try again.'**
  String get parentProgressLoadFailed;

  /// No description provided for @parentProgressLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load progress'**
  String get parentProgressLoadFailedTitle;

  /// No description provided for @parentProgressNoChildTitle.
  ///
  /// In en, this message translates to:
  /// **'No linked child yet'**
  String get parentProgressNoChildTitle;

  /// No description provided for @parentProgressNoChildMessage.
  ///
  /// In en, this message translates to:
  /// **'Link your child\'s account to follow their learning progress.'**
  String get parentProgressNoChildMessage;

  /// No description provided for @parentProgressNoData.
  ///
  /// In en, this message translates to:
  /// **'No progress data yet'**
  String get parentProgressNoData;

  /// No description provided for @parentProgressNoDataMessage.
  ///
  /// In en, this message translates to:
  /// **'The system has no progress data for your child yet.'**
  String get parentProgressNoDataMessage;

  /// No description provided for @parentProgressShowingCourses.
  ///
  /// In en, this message translates to:
  /// **'Showing {loaded}/{total} courses.'**
  String parentProgressShowingCourses(int loaded, int total);

  /// No description provided for @parentProgressLoadedScope.
  ///
  /// In en, this message translates to:
  /// **'Among {loaded}/{total} loaded courses: '**
  String parentProgressLoadedScope(int loaded, int total);

  /// No description provided for @parentProgressStudyingCompleted.
  ///
  /// In en, this message translates to:
  /// **'{studying} in progress · {completed} completed'**
  String parentProgressStudyingCompleted(int studying, int completed);

  /// No description provided for @parentCourseProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Course progress'**
  String get parentCourseProgressLabel;

  /// No description provided for @parentPreviewDataDefault.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA — figures are for preview only, not real learning results.'**
  String get parentPreviewDataDefault;

  /// No description provided for @parentPaymentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load tuition data.'**
  String get parentPaymentLoadFailed;

  /// No description provided for @parentReminderMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}, remember to finish {homework}!'**
  String parentReminderMessage(String name, String homework);

  /// No description provided for @parentReminderCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied! You can paste it into Zalo/SMS to send to your child.'**
  String get parentReminderCopied;

  /// No description provided for @parentReminderCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the message, please try again.'**
  String get parentReminderCopyFailed;

  /// No description provided for @parentSessionShareSummary.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s schedule:\n• Subject: {subject}\n• Time: {time} on {date}\n• Room: {room}\n• Teacher: {teacher}'**
  String parentSessionShareSummary(
    String name,
    String subject,
    String time,
    String date,
    String room,
    String teacher,
  );

  /// No description provided for @parentShareSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'SHARE SESSION INFO'**
  String get parentShareSessionTitle;

  /// No description provided for @parentCopySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get parentCopySummary;

  /// No description provided for @parentOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get parentOnline;

  /// No description provided for @parentSummaryCopied.
  ///
  /// In en, this message translates to:
  /// **'Summary copied to clipboard.'**
  String get parentSummaryCopied;

  /// No description provided for @parentSummaryCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the summary, please try again.'**
  String get parentSummaryCopyFailed;

  /// No description provided for @parentMaterialNoLink.
  ///
  /// In en, this message translates to:
  /// **'Material {name} has no download link yet (unavailable).'**
  String parentMaterialNoLink(String name);

  /// No description provided for @parentCourseDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get parentCourseDefaultName;

  /// No description provided for @parentCourseStudying.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get parentCourseStudying;

  /// No description provided for @parentClassDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get parentClassDefaultName;

  /// No description provided for @parentAlertPartialFirst.
  ///
  /// In en, this message translates to:
  /// **'the first {count}'**
  String parentAlertPartialFirst(int count);

  /// No description provided for @parentAlertHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get parentAlertHomework;

  /// No description provided for @parentAlertPartialDetail.
  ///
  /// In en, this message translates to:
  /// **'Only {scope} assignments could be checked; there may be overdue ones not shown'**
  String parentAlertPartialDetail(String scope);

  /// No description provided for @parentAlertPartialTag.
  ///
  /// In en, this message translates to:
  /// **'Incomplete data'**
  String get parentAlertPartialTag;

  /// No description provided for @studentAttachmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get studentAttachmentsEmpty;

  /// No description provided for @studentAttachmentsLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete the required lessons or enroll to access these documents.'**
  String get studentAttachmentsLocked;

  /// No description provided for @studentAttachmentsForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access these documents.'**
  String get studentAttachmentsForbidden;

  /// No description provided for @studentAttachmentsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Documents are unavailable. Please try again later.'**
  String get studentAttachmentsUnavailable;

  /// No description provided for @studentAttachmentsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file. Refresh the list and try again.'**
  String get studentAttachmentsOpenFailed;

  /// No description provided for @studentAttachmentsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open document'**
  String get studentAttachmentsOpen;

  /// No description provided for @studentAttachmentsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh documents'**
  String get studentAttachmentsRefresh;

  /// No description provided for @studentCertificateNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Complete the course before requesting a certificate.'**
  String get studentCertificateNotEligible;

  /// No description provided for @studentCertificateEnrollmentMissing.
  ///
  /// In en, this message translates to:
  /// **'No valid enrollment was found for this certificate.'**
  String get studentCertificateEnrollmentMissing;

  /// No description provided for @parentApiForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view this information for your child.'**
  String get parentApiForbidden;

  /// No description provided for @parentApiNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Your account is not linked (or the link is not active yet) with this child.'**
  String get parentApiNotLinked;

  /// No description provided for @parentApiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data. Please try again.'**
  String get parentApiLoadFailed;

  /// No description provided for @parentLearningClassCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String parentLearningClassCount(int count);

  /// No description provided for @parentLearningNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes yet'**
  String get parentLearningNoClasses;

  /// No description provided for @parentClassNoClassesMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t joined any class yet.'**
  String parentClassNoClassesMessage(String name);

  /// No description provided for @parentClassNotFound.
  ///
  /// In en, this message translates to:
  /// **'Class not found'**
  String get parentClassNotFound;

  /// No description provided for @parentClassNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This class doesn\'t belong to your child or is no longer available.'**
  String get parentClassNotFoundMessage;

  /// No description provided for @parentClassNoTeacher.
  ///
  /// In en, this message translates to:
  /// **'No teacher assigned yet'**
  String get parentClassNoTeacher;

  /// No description provided for @parentClassMetricAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentClassMetricAttendance;

  /// No description provided for @parentClassNoSessions.
  ///
  /// In en, this message translates to:
  /// **'This class has no sessions yet.'**
  String get parentClassNoSessions;

  /// No description provided for @parentClassSessionToday.
  ///
  /// In en, this message translates to:
  /// **'Just finished'**
  String get parentClassSessionToday;

  /// No description provided for @parentClassSessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get parentClassSessionCompleted;

  /// No description provided for @parentClassSessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get parentClassSessionInProgress;

  /// No description provided for @parentClassSessionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get parentClassSessionUpcoming;

  /// No description provided for @parentClassSessionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentClassSessionCancelled;

  /// No description provided for @parentClassAttendancePresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get parentClassAttendancePresent;

  /// No description provided for @parentClassAttendanceAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get parentClassAttendanceAbsent;

  /// No description provided for @parentClassAttendanceLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get parentClassAttendanceLate;

  /// No description provided for @parentClassAttendanceExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get parentClassAttendanceExcused;

  /// No description provided for @parentHomeworkNoSubmission.
  ///
  /// In en, this message translates to:
  /// **'Your child hasn\'t submitted yet'**
  String get parentHomeworkNoSubmission;

  /// No description provided for @parentInsightsPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get parentInsightsPeriodWeek;

  /// No description provided for @parentInsightsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get parentInsightsPeriodMonth;

  /// No description provided for @parentInsightsAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get parentInsightsAverageScore;

  /// No description provided for @parentInsightsAttendanceRate.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentInsightsAttendanceRate;

  /// No description provided for @parentInsightsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get parentInsightsSubmitted;

  /// No description provided for @parentInsightsOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get parentInsightsOverdue;

  /// No description provided for @parentInsightsNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No warnings in this period.'**
  String get parentInsightsNoNotes;

  /// No description provided for @parentInsightsSubmittedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} submitted'**
  String parentInsightsSubmittedCount(int count);

  /// No description provided for @parentInsightsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous: {value}'**
  String parentInsightsPrevious(String value);

  /// No description provided for @parentInsightsRuleBased.
  ///
  /// In en, this message translates to:
  /// **'Figures are computed by fixed rules from grades, submissions and attendance (no AI).'**
  String get parentInsightsRuleBased;

  /// No description provided for @parentRecommendedLessons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String parentRecommendedLessons(int count);

  /// No description provided for @parentRecommendedFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get parentRecommendedFree;

  /// No description provided for @parentRecommendedRuleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on the courses your child is taking'**
  String get parentRecommendedRuleSubtitle;

  /// Small caption above the previous-lesson button
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get studentLessonPrevious;

  /// Previous-lesson button label
  ///
  /// In en, this message translates to:
  /// **'Previous lesson'**
  String get studentLessonPreviousLesson;

  /// Shown instead of previous lesson on the first lesson
  ///
  /// In en, this message translates to:
  /// **'Course start'**
  String get studentLessonCourseStart;

  /// Caption under the lesson counter, e.g. 2/10
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get studentLessonCounterLabel;

  /// Next-lesson button label
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get studentLessonNextLesson;

  /// Button label on the last lesson
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get studentLessonFinish;

  /// Shown when tapping share on course detail
  ///
  /// In en, this message translates to:
  /// **'Sharing courses is not available in the app yet'**
  String get studentCourseShareUnavailable;

  /// Language option: English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Language option that follows the device
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// Settings section title for family features
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get settingsFamily;

  /// Settings item that opens the parent link screen
  ///
  /// In en, this message translates to:
  /// **'Parent link'**
  String get settingsFamilyLink;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get studentAssignmentsTitle;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Assignments to complete'**
  String get studentAssignmentsHomeTitle;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get studentAssignmentsSeeAll;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'{label} ({count})'**
  String studentAssignmentsTabLabel(String label, int count);

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get studentAssignmentStatusTodo;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get studentAssignmentStatusOverdue;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get studentAssignmentStatusSubmitted;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get studentAssignmentStatusGraded;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Awaiting grade'**
  String get studentAssignmentAwaitingGrade;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String studentAssignmentDaysLeft(int count);

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get studentAssignmentDueToday;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get studentAssignmentNoDue;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String studentAssignmentDueAt(String date);

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Score {score}/{max}'**
  String studentAssignmentScore(String score, String max);

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Submitted on the web at {time}'**
  String studentAssignmentSubmittedAt(String time);

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Submitted on the web'**
  String get studentAssignmentSubmittedOnWeb;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Your teacher has not graded it yet.'**
  String get studentAssignmentWaitingGrade;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Your teacher has graded this assignment.'**
  String get studentAssignmentGradedMessage;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Submit this assignment on the 40Study website. The app does not support submitting yet.'**
  String get studentAssignmentSubmitOnWeb;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed, but late submissions are still accepted.'**
  String get studentAssignmentLateAllowed;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed.'**
  String get studentAssignmentLateClosed;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get studentAssignmentTypeHomework;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get studentAssignmentTypeProject;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Live coding'**
  String get studentAssignmentTypeLiveCoding;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get studentAssignmentDescription;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get studentAssignmentNoDescription;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Open course'**
  String get studentAssignmentOpenCourse;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Assignment details'**
  String get studentAssignmentDetailTitle;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'No assignments here'**
  String get studentAssignmentsEmptyTab;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'No pending assignments'**
  String get studentAssignmentsEmptyHomeTitle;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Great! You have completed all assigned tasks.'**
  String get studentAssignmentsEmptyHomeMessage;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Could not load assignments'**
  String get studentAssignmentsLoadFailed;

  /// Student class assignments
  ///
  /// In en, this message translates to:
  /// **'Class assignment'**
  String get studentAssignmentCourseFallback;

  /// studentSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search courses, lessons...'**
  String get studentSearchHint;

  /// studentSearchRecent
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get studentSearchRecent;

  /// studentSearchClearAll
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get studentSearchClearAll;

  /// studentSearchRecommended
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get studentSearchRecommended;

  /// studentSearchPersonalized
  ///
  /// In en, this message translates to:
  /// **'Personalized'**
  String get studentSearchPersonalized;

  /// studentSearchNoRecommendations
  ///
  /// In en, this message translates to:
  /// **'No course recommendations yet'**
  String get studentSearchNoRecommendations;

  /// studentSearchNoResults
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get studentSearchNoResults;

  /// studentSearchEmptyQuery
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\". Try another keyword.'**
  String studentSearchEmptyQuery(String query);

  /// studentSearchResultCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String studentSearchResultCount(int count);

  /// studentSearchLessons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String studentSearchLessons(int count);

  /// studentSearchAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentSearchAll;

  /// studentSearchCourse
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentSearchCourse;

  /// studentSearchLesson
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get studentSearchLesson;

  /// studentSearchQuiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get studentSearchQuiz;

  /// studentSearchHistoryReason
  ///
  /// In en, this message translates to:
  /// **'Related to your searches'**
  String get studentSearchHistoryReason;

  /// studentSearchLearningReason
  ///
  /// In en, this message translates to:
  /// **'Related to your learning'**
  String get studentSearchLearningReason;

  /// studentSearchRatingReason
  ///
  /// In en, this message translates to:
  /// **'Learner rating: {rating}'**
  String studentSearchRatingReason(String rating);

  /// studentSearchDiscoverReason
  ///
  /// In en, this message translates to:
  /// **'Explore this course'**
  String get studentSearchDiscoverReason;

  /// studentHelpUnavailable
  ///
  /// In en, this message translates to:
  /// **'Live chat (Not available yet)'**
  String get studentHelpUnavailable;

  /// studentHelpUnavailableDescription
  ///
  /// In en, this message translates to:
  /// **'This feature is not available yet'**
  String get studentHelpUnavailableDescription;

  /// studentHelpEmailAddress
  ///
  /// In en, this message translates to:
  /// **'support@fortex.edu.vn'**
  String get studentHelpEmailAddress;

  /// studentPortfolioDemo
  ///
  /// In en, this message translates to:
  /// **'DEMO — Sample portfolio data'**
  String get studentPortfolioDemo;

  /// studentPortfolioUnavailable
  ///
  /// In en, this message translates to:
  /// **'Portfolio is not available yet'**
  String get studentPortfolioUnavailable;

  /// studentPortfolioAccountCategory
  ///
  /// In en, this message translates to:
  /// **'STUDENT ACCOUNT'**
  String get studentPortfolioAccountCategory;

  /// studentPortfolioProfileTitle
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get studentPortfolioProfileTitle;

  /// studentGradesTitle
  ///
  /// In en, this message translates to:
  /// **'My grades'**
  String get studentGradesTitle;

  /// studentGradesEmpty
  ///
  /// In en, this message translates to:
  /// **'No grades yet. Grades appear after your teacher marks your work.'**
  String get studentGradesEmpty;

  /// studentGradesNoData
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get studentGradesNoData;

  /// studentGradesGradedBy
  ///
  /// In en, this message translates to:
  /// **'Graded by {name}'**
  String studentGradesGradedBy(String name);

  /// studentGradesScore
  ///
  /// In en, this message translates to:
  /// **'{score}/{maxScore}'**
  String studentGradesScore(String score, String maxScore);

  /// studentAttendanceTitle
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get studentAttendanceTitle;

  /// studentAttendanceEmpty
  ///
  /// In en, this message translates to:
  /// **'No attendance records yet.'**
  String get studentAttendanceEmpty;

  /// studentAttendancePresent
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get studentAttendancePresent;

  /// studentAttendanceAbsent
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get studentAttendanceAbsent;

  /// studentAttendanceLate
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get studentAttendanceLate;

  /// studentAttendanceExcused
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get studentAttendanceExcused;

  /// studentAttendanceUnknown
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get studentAttendanceUnknown;

  /// studentAttendanceLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentAttendanceLoadMore;

  /// studentAttendanceLateMinutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute late} other{{count} minutes late}}'**
  String studentAttendanceLateMinutes(int count);

  /// Lesson content tab: section and lesson position badge
  ///
  /// In en, this message translates to:
  /// **'Section {section} • Lesson {lesson}'**
  String studentLessonContentSectionLessonBadge(int section, int lesson);

  /// Lesson content tab: lesson completed status
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentLessonContentStatusCompleted;

  /// Lesson content tab: lesson not yet completed status
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentLessonContentStatusInProgress;

  /// Lesson content tab: real lesson progress percentage
  ///
  /// In en, this message translates to:
  /// **'Lesson progress: {percent}%'**
  String studentLessonContentProgressLabel(int percent);

  /// Lesson content tab: sum of content durations
  ///
  /// In en, this message translates to:
  /// **'Total duration: {duration}'**
  String studentLessonContentTotalDuration(String duration);

  /// Lesson content tab: lesson description block title
  ///
  /// In en, this message translates to:
  /// **'About this lesson'**
  String get studentLessonContentDescriptionTitle;

  /// Lesson content tab: list of lesson contents title
  ///
  /// In en, this message translates to:
  /// **'Lesson outline'**
  String get studentLessonContentOutlineTitle;

  /// Lesson content tab: number of contents in lesson
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String studentLessonContentPartCount(int count);

  /// Lesson content tab: no contents
  ///
  /// In en, this message translates to:
  /// **'This lesson has no content yet'**
  String get studentLessonContentEmpty;

  /// Lesson content type label: video
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get studentLessonContentTypeVideo;

  /// Lesson content type label: article
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get studentLessonContentTypeArticle;

  /// Lesson content type label: exercise
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get studentLessonContentTypeExercise;

  /// Lesson content type label: quiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get studentLessonContentTypeQuiz;

  /// Lesson content type label: livestream
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get studentLessonContentTypeLivestream;

  /// Lesson content type label: unknown type
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get studentLessonContentTypeOther;

  /// Lesson content item: content of a completed lesson
  ///
  /// In en, this message translates to:
  /// **'Viewed'**
  String get studentLessonContentViewed;

  /// Learning trend chart empty state
  ///
  /// In en, this message translates to:
  /// **'No weekly study data yet'**
  String get studentAchievementTrendNoData;

  /// Total study time from total_study_time_minutes
  ///
  /// In en, this message translates to:
  /// **'Total study time: {minutes} min'**
  String studentAchievementTotalStudyMinutes(int minutes);

  /// Short weekday Monday
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get studentAchievementWeekdayMon;

  /// Short weekday Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get studentAchievementWeekdayTue;

  /// Short weekday Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get studentAchievementWeekdayWed;

  /// Short weekday Thursday
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get studentAchievementWeekdayThu;

  /// Short weekday Friday
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get studentAchievementWeekdayFri;

  /// Short weekday Saturday
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get studentAchievementWeekdaySat;

  /// Short weekday Sunday
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get studentAchievementWeekdaySun;

  /// Uppercase level chip
  ///
  /// In en, this message translates to:
  /// **'LEVEL {level}'**
  String studentAchievementLevelBadge(int level);

  /// Level label
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String studentAchievementLevelLabel(int level);

  /// Progress bar caption towards next level
  ///
  /// In en, this message translates to:
  /// **'Progress to level {level}'**
  String studentAchievementLevelProgressTo(int level);

  /// Percent progress within current level (backend level_progress)
  ///
  /// In en, this message translates to:
  /// **'{percent}% of level {level} completed'**
  String studentAchievementLevelProgressHint(int percent, int level);

  /// Shown when level_progress is 100
  ///
  /// In en, this message translates to:
  /// **'Current level goal completed!'**
  String get studentAchievementLevelProgressComplete;

  /// Total XP (total_points)
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String studentAchievementXpValue(String xp);

  /// Total XP earned
  ///
  /// In en, this message translates to:
  /// **'{xp} XP earned'**
  String studentAchievementXpEarned(String xp);

  /// Badge count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 badge} other{{count} badges}}'**
  String studentAchievementBadgeCount(int count);

  /// Unlocked badge count on home card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 badge unlocked} other{{count} badges unlocked}}'**
  String studentAchievementBadgesUnlocked(int count);

  /// Home weekly card streak title
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day learning streak} other{{count}-day learning streak}}'**
  String studentAchievementStreakTitle(int count);

  /// Streak pod value
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String studentAchievementPodStreakValue(int count);

  /// Streak pod label
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get studentAchievementPodStreakLabel;

  /// Study hours pod value
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String studentAchievementPodHoursValue(String hours);

  /// Study hours pod label
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get studentAchievementPodHoursLabel;

  /// Completed lessons pod value
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String studentAchievementPodLessonsValue(int count);

  /// Completed lessons pod label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentAchievementPodLessonsLabel;

  /// Stats hero streak label
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get studentAchievementHeroStreakLabel;

  /// Stats hero completed courses label
  ///
  /// In en, this message translates to:
  /// **'courses completed'**
  String get studentAchievementHeroCoursesLabel;

  /// Stats hero study hours label
  ///
  /// In en, this message translates to:
  /// **'studied'**
  String get studentAchievementHeroStudiedLabel;

  /// Generic level progress caption
  ///
  /// In en, this message translates to:
  /// **'Level progress'**
  String get studentAchievementLevelProgress;

  /// Continue learning card tag
  ///
  /// In en, this message translates to:
  /// **'CONTINUE LEARNING'**
  String get studentAchievementContinueTag;

  /// Continue learning card when course title missing
  ///
  /// In en, this message translates to:
  /// **'Your course'**
  String get studentAchievementContinueCourseFallback;

  /// Next lesson number on continue learning card
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String studentAchievementContinueLesson(int number);

  /// Section header for issued certificates
  ///
  /// In en, this message translates to:
  /// **'Issued certificates'**
  String get studentCertificateSectionIssued;

  /// Empty category state
  ///
  /// In en, this message translates to:
  /// **'No certificates in this category yet'**
  String get studentCertificateEmptyCategory;

  /// Certificate course title missing
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentCertificateCourseFallback;

  /// Issued certificate count on hero banner
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 certificate issued} other{{count} certificates issued}}'**
  String studentCertificateIssuedCount(int count);

  /// Certificates hero overline
  ///
  /// In en, this message translates to:
  /// **'ACADEMIC CREDENTIALS'**
  String get studentCertificateHeroOverline;

  /// Certificates hero title
  ///
  /// In en, this message translates to:
  /// **'Certificates & Diplomas'**
  String get studentCertificateHeroTitle;

  /// Certificates hero note
  ///
  /// In en, this message translates to:
  /// **'Each certificate has a verifiable certificate number'**
  String get studentCertificateHeroVerifyNote;

  /// Certificate card tag
  ///
  /// In en, this message translates to:
  /// **'COMPLETION CERTIFICATE'**
  String get studentCertificateCardTag;

  /// Certificate is_valid true badge
  ///
  /// In en, this message translates to:
  /// **'VALID'**
  String get studentCertificateValidBadge;

  /// Certificate is_valid false badge
  ///
  /// In en, this message translates to:
  /// **'NO LONGER VALID'**
  String get studentCertificateInvalidBadge;

  /// Certificate instructor line
  ///
  /// In en, this message translates to:
  /// **'Instructor: {name}'**
  String studentCertificateInstructor(String name);

  /// studentInstructorProfileTitle
  ///
  /// In en, this message translates to:
  /// **'Instructor profile'**
  String get studentInstructorProfileTitle;

  /// studentInstructorFallbackName
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get studentInstructorFallbackName;

  /// studentInstructorVerified
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get studentInstructorVerified;

  /// studentInstructorJoinedSince
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String studentInstructorJoinedSince(String date);

  /// studentInstructorProfileHidden
  ///
  /// In en, this message translates to:
  /// **'This instructor has hidden their personal information. You can still view their courses.'**
  String get studentInstructorProfileHidden;

  /// studentInstructorStatCourses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studentInstructorStatCourses;

  /// studentInstructorStatStudents
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentInstructorStatStudents;

  /// studentInstructorStatReviews
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get studentInstructorStatReviews;

  /// studentInstructorStatRating
  ///
  /// In en, this message translates to:
  /// **'Avg. rating'**
  String get studentInstructorStatRating;

  /// studentInstructorNoRating
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get studentInstructorNoRating;

  /// studentInstructorAbout
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get studentInstructorAbout;

  /// studentInstructorSpecialization
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get studentInstructorSpecialization;

  /// studentInstructorEducation
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get studentInstructorEducation;

  /// studentInstructorExperience
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get studentInstructorExperience;

  /// studentInstructorExperienceYears
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year of experience} other{{count} years of experience}}'**
  String studentInstructorExperienceYears(int count);

  /// studentInstructorDepartment
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get studentInstructorDepartment;

  /// studentInstructorCoursesOf
  ///
  /// In en, this message translates to:
  /// **'Courses by {name}'**
  String studentInstructorCoursesOf(String name);

  /// studentInstructorCoursesTitle
  ///
  /// In en, this message translates to:
  /// **'Instructor\'s courses'**
  String get studentInstructorCoursesTitle;

  /// studentInstructorSeeAll
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get studentInstructorSeeAll;

  /// studentInstructorNoCourses
  ///
  /// In en, this message translates to:
  /// **'This instructor has no published courses yet.'**
  String get studentInstructorNoCourses;

  /// studentInstructorLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the instructor profile'**
  String get studentInstructorLoadFailed;

  /// studentInstructorNotFound
  ///
  /// In en, this message translates to:
  /// **'This instructor could not be found.'**
  String get studentInstructorNotFound;

  /// studentInstructorLessons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String studentInstructorLessons(int count);

  /// studentInstructorCourseCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String studentInstructorCourseCount(int count);

  /// studentInstructorStudentCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String studentInstructorStudentCount(int count);

  /// studentInstructorDurationHoursMinutes
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String studentInstructorDurationHoursMinutes(int hours, int minutes);

  /// studentInstructorDurationMinutes
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String studentInstructorDurationMinutes(int minutes);

  /// studentInstructorFree
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get studentInstructorFree;

  /// studentInstructorPrice
  ///
  /// In en, this message translates to:
  /// **'{amount} ₫'**
  String studentInstructorPrice(String amount);

  /// studentInstructorLevelBeginner
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get studentInstructorLevelBeginner;

  /// studentInstructorLevelIntermediate
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get studentInstructorLevelIntermediate;

  /// studentInstructorLevelAdvanced
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get studentInstructorLevelAdvanced;

  /// studentInstructorViewPage
  ///
  /// In en, this message translates to:
  /// **'View instructor page'**
  String get studentInstructorViewPage;

  /// studentInstructorReviewsTitle
  ///
  /// In en, this message translates to:
  /// **'Student reviews'**
  String get studentInstructorReviewsTitle;

  /// studentInstructorReviewsNoData
  ///
  /// In en, this message translates to:
  /// **'No data yet. Reviews are shown on each course page.'**
  String get studentInstructorReviewsNoData;

  /// studentInstructorReviewCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{(1 review)} other{({count} reviews)}}'**
  String studentInstructorReviewCount(int count);

  /// Lesson notes composer hint
  ///
  /// In en, this message translates to:
  /// **'Write down what you just learned...'**
  String get studentNotesComposerHint;

  /// Note will be attached to the current video time
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String studentNotesAtTimestamp(String time);

  /// Save note button
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get studentNotesSaveButton;

  /// Note is being saved
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get studentNotesSaving;

  /// Lesson notes list header
  ///
  /// In en, this message translates to:
  /// **'Your notes ({count})'**
  String studentNotesHeader(int count);

  /// Notes are stored on the server and shared with web
  ///
  /// In en, this message translates to:
  /// **'Synced with web'**
  String get studentNotesSyncedBadge;

  /// Lesson notes empty title
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get studentNotesEmptyTitle;

  /// Lesson notes empty message
  ///
  /// In en, this message translates to:
  /// **'Take notes to remember what you have learned!'**
  String get studentNotesEmptyMessage;

  /// Lesson notes load error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your notes.'**
  String get studentNotesLoadFailed;

  /// Note created snackbar
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get studentNotesCreated;

  /// Note updated snackbar
  ///
  /// In en, this message translates to:
  /// **'Note updated'**
  String get studentNotesUpdated;

  /// Note deleted snackbar
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get studentNotesDeleted;

  /// Note copied snackbar
  ///
  /// In en, this message translates to:
  /// **'Note copied to clipboard'**
  String get studentNotesCopied;

  /// Copy note tooltip
  ///
  /// In en, this message translates to:
  /// **'Copy note'**
  String get studentNotesCopyTooltip;

  /// Edit note tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get studentNotesEditTooltip;

  /// Delete note tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get studentNotesDeleteTooltip;

  /// Delete note confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get studentNotesDeleteConfirmTitle;

  /// Delete note confirm message
  ///
  /// In en, this message translates to:
  /// **'This note will be permanently deleted.'**
  String get studentNotesDeleteConfirmMessage;

  /// Delete note confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get studentNotesDeleteButton;

  /// Notes 403 error
  ///
  /// In en, this message translates to:
  /// **'Enroll in this course to use notes.'**
  String get studentNotesForbidden;

  /// Note create/update error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the note. Your text has been kept.'**
  String get studentNotesSaveFailed;

  /// Note delete error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the note.'**
  String get studentNotesDeleteFailed;

  /// Relative time under 1 minute
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get studentNotesJustNow;

  /// Relative time in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String studentNotesMinutesAgo(int count);

  /// Relative time in hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String studentNotesHoursAgo(int count);

  /// Relative time in days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String studentNotesDaysAgo(int count);

  /// Course review total
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String studentReviewCount(int count);

  /// Course reviews empty
  ///
  /// In en, this message translates to:
  /// **'This course has no reviews yet.'**
  String get studentReviewEmpty;

  /// Course reviews load error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reviews.'**
  String get studentReviewLoadFailed;

  /// Load next page of reviews
  ///
  /// In en, this message translates to:
  /// **'Load more reviews'**
  String get studentReviewLoadMore;

  /// Review form title (create)
  ///
  /// In en, this message translates to:
  /// **'Write your review'**
  String get studentReviewWriteTitle;

  /// Review form title (edit)
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get studentReviewEditTitle;

  /// Label on the viewer's own review
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get studentReviewYourReview;

  /// Review comment hint
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts about the course (optional)'**
  String get studentReviewCommentHint;

  /// Create review button
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get studentReviewSubmit;

  /// Update review button
  ///
  /// In en, this message translates to:
  /// **'Update review'**
  String get studentReviewUpdate;

  /// Cancel editing review
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get studentReviewCancel;

  /// Edit own review
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get studentReviewEdit;

  /// Delete own review
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get studentReviewDelete;

  /// Delete review confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete your review?'**
  String get studentReviewDeleteConfirmTitle;

  /// Delete review confirm message
  ///
  /// In en, this message translates to:
  /// **'Your review will be removed from this course.'**
  String get studentReviewDeleteConfirmMessage;

  /// Star rating semantics label
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String studentReviewStarLabel(int count);

  /// Rating required hint
  ///
  /// In en, this message translates to:
  /// **'Pick a star rating to submit.'**
  String get studentReviewRatingRequired;

  /// Helpful reaction button
  ///
  /// In en, this message translates to:
  /// **'Helpful ({count})'**
  String studentReviewHelpful(int count);

  /// Fallback reviewer name
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get studentReviewAnonymous;

  /// Review created snackbar
  ///
  /// In en, this message translates to:
  /// **'Review submitted. Thank you!'**
  String get studentReviewCreated;

  /// Review updated snackbar
  ///
  /// In en, this message translates to:
  /// **'Review updated'**
  String get studentReviewUpdated;

  /// Review deleted snackbar
  ///
  /// In en, this message translates to:
  /// **'Review deleted'**
  String get studentReviewDeleted;

  /// Review 403 error
  ///
  /// In en, this message translates to:
  /// **'Only enrolled learners who don\'t teach this course can review it.'**
  String get studentReviewNotEnrolled;

  /// Review 409 error
  ///
  /// In en, this message translates to:
  /// **'You have already reviewed this course.'**
  String get studentReviewAlreadyReviewed;

  /// Review 404 error
  ///
  /// In en, this message translates to:
  /// **'This review no longer exists.'**
  String get studentReviewNotFound;

  /// Generic review action error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get studentReviewActionFailed;

  /// Hint for signed-in learners not enrolled
  ///
  /// In en, this message translates to:
  /// **'Enroll in this course to write a review.'**
  String get studentReviewEnrollToWrite;

  /// Badge when the lesson video failed and a demo clip is shown (preview builds only)
  ///
  /// In en, this message translates to:
  /// **'SAMPLE VIDEO (DEMO)'**
  String get studentNotesVideoDemoBadge;

  /// Note content exceeds backend limit
  ///
  /// In en, this message translates to:
  /// **'Notes can be at most {max} characters.'**
  String studentNotesTooLong(int max);

  /// Note character counter
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String studentNotesCharCount(int count, int max);

  /// Shown when no email app can handle mailto
  ///
  /// In en, this message translates to:
  /// **'Could not open an email app. Please email {email}.'**
  String studentHelpEmailOpenFailed(String email);

  /// studentCoinsTitle
  ///
  /// In en, this message translates to:
  /// **'My coins'**
  String get studentCoinsTitle;

  /// studentCoinsBalance
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount} coins'**
  String studentCoinsBalance(String amount);

  /// studentCoinsHistory
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get studentCoinsHistory;

  /// studentCoinsTransaction
  ///
  /// In en, this message translates to:
  /// **'Coin transaction'**
  String get studentCoinsTransaction;

  /// studentCoinsEmpty
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get studentCoinsEmpty;

  /// studentCoinsRewards
  ///
  /// In en, this message translates to:
  /// **'Coin rewards'**
  String get studentCoinsRewards;

  /// studentCoinsRewardsEmpty
  ///
  /// In en, this message translates to:
  /// **'No rewards available'**
  String get studentCoinsRewardsEmpty;

  /// studentCoinsCost
  ///
  /// In en, this message translates to:
  /// **'{amount} coins'**
  String studentCoinsCost(String amount);

  /// studentCoinsRedeem
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get studentCoinsRedeem;

  /// studentCoinsConfirm
  ///
  /// In en, this message translates to:
  /// **'Redeem {title} for {amount} coins?'**
  String studentCoinsConfirm(String title, String amount);

  /// studentCoinsCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get studentCoinsCancel;

  /// studentCoinsSuccess
  ///
  /// In en, this message translates to:
  /// **'Reward redeemed. View it in My vouchers.'**
  String get studentCoinsSuccess;

  /// studentCoinsInsufficient
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get studentCoinsInsufficient;

  /// studentCoinsOutOfStock
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get studentCoinsOutOfStock;

  /// studentCoinsOwned
  ///
  /// In en, this message translates to:
  /// **'You already own this voucher'**
  String get studentCoinsOwned;

  /// studentCoinsUnavailable
  ///
  /// In en, this message translates to:
  /// **'Reward unavailable'**
  String get studentCoinsUnavailable;

  /// studentCoinsMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentCoinsMore;

  /// studentVoucherTitle
  ///
  /// In en, this message translates to:
  /// **'My vouchers'**
  String get studentVoucherTitle;

  /// studentVoucherEmpty
  ///
  /// In en, this message translates to:
  /// **'No vouchers yet'**
  String get studentVoucherEmpty;

  /// studentVoucherWeb
  ///
  /// In en, this message translates to:
  /// **'Use when buying courses on the web.'**
  String get studentVoucherWeb;

  /// studentVoucherActive
  ///
  /// In en, this message translates to:
  /// **'Eligible to use'**
  String get studentVoucherActive;

  /// studentVoucherInactive
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get studentVoucherInactive;

  /// studentVoucherExpired
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get studentVoucherExpired;

  /// studentVoucherUnavailable
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable'**
  String get studentVoucherUnavailable;

  /// studentVoucherUsageNote
  ///
  /// In en, this message translates to:
  /// **'Personal usage history is unavailable. Eligibility is checked by the server.'**
  String get studentVoucherUsageNote;

  /// studentVoucherDiscount
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String studentVoucherDiscount(String amount);

  /// studentVoucherPoints
  ///
  /// In en, this message translates to:
  /// **'{amount} points'**
  String studentVoucherPoints(String amount);

  /// studentVoucherNoData
  ///
  /// In en, this message translates to:
  /// **'Discount information unavailable'**
  String get studentVoucherNoData;

  /// studentVoucherExpiry
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String studentVoucherExpiry(String date);

  /// studentVoucherNoExpiry
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get studentVoucherNoExpiry;

  /// studentVoucherCopy
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get studentVoucherCopy;

  /// studentVoucherCopied
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get studentVoucherCopied;

  /// studentVoucherCopyFailed
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Select the code to copy manually.'**
  String get studentVoucherCopyFailed;

  /// studentLeaderboardTitle
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get studentLeaderboardTitle;

  /// studentLeaderboardScope
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get studentLeaderboardScope;

  /// studentLeaderboardGlobal
  ///
  /// In en, this message translates to:
  /// **'All students'**
  String get studentLeaderboardGlobal;

  /// studentLeaderboardWeekly
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get studentLeaderboardWeekly;

  /// studentLeaderboardMonthly
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get studentLeaderboardMonthly;

  /// studentLeaderboardAllTime
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get studentLeaderboardAllTime;

  /// studentLeaderboardMyRank
  ///
  /// In en, this message translates to:
  /// **'My rank'**
  String get studentLeaderboardMyRank;

  /// studentLeaderboardUnranked
  ///
  /// In en, this message translates to:
  /// **'No rank data for this period.'**
  String get studentLeaderboardUnranked;

  /// studentLeaderboardClassUnranked
  ///
  /// In en, this message translates to:
  /// **'Your rank is unavailable in the top 100 for this class.'**
  String get studentLeaderboardClassUnranked;

  /// studentLeaderboardEmpty
  ///
  /// In en, this message translates to:
  /// **'No learners on this leaderboard yet.'**
  String get studentLeaderboardEmpty;

  /// studentLeaderboardAnonymous
  ///
  /// In en, this message translates to:
  /// **'Anonymous learner'**
  String get studentLeaderboardAnonymous;

  /// studentLeaderboardTopLimit
  ///
  /// In en, this message translates to:
  /// **'Showing up to 100 learners.'**
  String get studentLeaderboardTopLimit;

  /// studentLeaderboardClassesError
  ///
  /// In en, this message translates to:
  /// **'Could not load class choices.'**
  String get studentLeaderboardClassesError;

  /// studentLeaderboardMyRankError
  ///
  /// In en, this message translates to:
  /// **'Could not load your rank.'**
  String get studentLeaderboardMyRankError;

  /// studentLeaderboardUnavailable
  ///
  /// In en, this message translates to:
  /// **'This leaderboard is unavailable or you no longer have access.'**
  String get studentLeaderboardUnavailable;

  /// studentLeaderboardPoints
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point} other{{points} points}}'**
  String studentLeaderboardPoints(int points);

  /// studentLeaderboardRank
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String studentLeaderboardRank(int rank);

  /// studentLeaderboardPointsCount
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point} other{{points} points}}'**
  String studentLeaderboardPointsCount(int points);

  /// studentPublicProfileTitle
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get studentPublicProfileTitle;

  /// studentPublicProfilePrivate
  ///
  /// In en, this message translates to:
  /// **'This profile is private.'**
  String get studentPublicProfilePrivate;

  /// studentPublicProfileNotFound
  ///
  /// In en, this message translates to:
  /// **'Profile not found.'**
  String get studentPublicProfileNotFound;

  /// studentPublicProfileJoined
  ///
  /// In en, this message translates to:
  /// **'Joined: {date}'**
  String studentPublicProfileJoined(String date);

  /// studentPublicProfileLevel
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get studentPublicProfileLevel;

  /// studentPublicProfilePoints
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get studentPublicProfilePoints;

  /// studentPublicProfileStreak
  ///
  /// In en, this message translates to:
  /// **'Daily streak'**
  String get studentPublicProfileStreak;

  /// studentPublicProfileCourseCount
  ///
  /// In en, this message translates to:
  /// **'Courses completed'**
  String get studentPublicProfileCourseCount;

  /// studentPublicProfileAchievements
  ///
  /// In en, this message translates to:
  /// **'Featured achievements'**
  String get studentPublicProfileAchievements;

  /// studentPublicProfileCourses
  ///
  /// In en, this message translates to:
  /// **'Completed courses'**
  String get studentPublicProfileCourses;

  /// studentPublicProfileActivity
  ///
  /// In en, this message translates to:
  /// **'Learning activity'**
  String get studentPublicProfileActivity;

  /// studentPublicProfileActivityCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String studentPublicProfileActivityCount(int count);

  /// studentPublicProfileEmpty
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get studentPublicProfileEmpty;

  /// studentCertVerifyTitle
  ///
  /// In en, this message translates to:
  /// **'Verify certificate'**
  String get studentCertVerifyTitle;

  /// studentCertVerifyNumber
  ///
  /// In en, this message translates to:
  /// **'Certificate number'**
  String get studentCertVerifyNumber;

  /// studentCertVerifySubmit
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get studentCertVerifySubmit;

  /// studentCertVerifyRequired
  ///
  /// In en, this message translates to:
  /// **'Enter a certificate number.'**
  String get studentCertVerifyRequired;

  /// studentCertVerifyValid
  ///
  /// In en, this message translates to:
  /// **'Valid certificate'**
  String get studentCertVerifyValid;

  /// studentCertVerifyInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid certificate or certificate not found.'**
  String get studentCertVerifyInvalid;

  /// studentCertVerifyRevoked
  ///
  /// In en, this message translates to:
  /// **'This certificate has been revoked.'**
  String get studentCertVerifyRevoked;

  /// studentCertVerifyName
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get studentCertVerifyName;

  /// studentCertVerifyCourse
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentCertVerifyCourse;

  /// studentCertVerifyIssued
  ///
  /// In en, this message translates to:
  /// **'Issued on: {date}'**
  String studentCertVerifyIssued(String date);

  /// Forum screen title
  ///
  /// In en, this message translates to:
  /// **'Discussion forum'**
  String get studentDiscussionForumTitle;

  /// Discussion detail screen title
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get studentDiscussionDetailTitle;

  /// Lesson Q&A tab label
  ///
  /// In en, this message translates to:
  /// **'Q&A'**
  String get studentDiscussionLessonTab;

  /// Forum filter: all categories
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentDiscussionCategoryAll;

  /// Forum category
  ///
  /// In en, this message translates to:
  /// **'Programming'**
  String get studentDiscussionCategoryProgramming;

  /// Forum category
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get studentDiscussionCategoryDesign;

  /// Forum category
  ///
  /// In en, this message translates to:
  /// **'Learning tips'**
  String get studentDiscussionCategoryLearningTips;

  /// Forum category
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get studentDiscussionCategoryProject;

  /// Forum category
  ///
  /// In en, this message translates to:
  /// **'Q&A'**
  String get studentDiscussionCategoryQna;

  /// Forum category for unknown/general
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get studentDiscussionCategoryGeneral;

  /// Forum empty state
  ///
  /// In en, this message translates to:
  /// **'No posts yet.'**
  String get studentDiscussionForumEmpty;

  /// Lesson Q&A empty state
  ///
  /// In en, this message translates to:
  /// **'No questions for this lesson yet. Ask the first one!'**
  String get studentDiscussionLessonEmpty;

  /// Create forum post button/title
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get studentDiscussionNewPost;

  /// Ask lesson question button/title
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get studentDiscussionAskQuestion;

  /// Post title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get studentDiscussionTitleLabel;

  /// Post content field
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get studentDiscussionContentLabel;

  /// Post category field
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get studentDiscussionCategoryLabel;

  /// Title min length validation
  ///
  /// In en, this message translates to:
  /// **'Title must be at least {min} characters'**
  String studentDiscussionTitleTooShort(int min);

  /// Title max length validation
  ///
  /// In en, this message translates to:
  /// **'Title must be at most {max} characters'**
  String studentDiscussionTitleTooLong(int max);

  /// Content required validation
  ///
  /// In en, this message translates to:
  /// **'Please enter content'**
  String get studentDiscussionContentRequired;

  /// Submit post button
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get studentDiscussionSubmit;

  /// Post created snackbar
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get studentDiscussionPosted;

  /// Create post failed
  ///
  /// In en, this message translates to:
  /// **'Could not post. Please try again.'**
  String get studentDiscussionSubmitFailed;

  /// Reply count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String studentDiscussionReplyCount(int count);

  /// Upvote button semantics
  ///
  /// In en, this message translates to:
  /// **'Mark as helpful'**
  String get studentDiscussionUpvote;

  /// Remove upvote semantics
  ///
  /// In en, this message translates to:
  /// **'Remove helpful mark'**
  String get studentDiscussionRemoveUpvote;

  /// Author fallback when name missing
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get studentDiscussionAuthorUnknown;

  /// Comments header
  ///
  /// In en, this message translates to:
  /// **'Comments ({count})'**
  String studentDiscussionCommentsTitle(int count);

  /// No comments
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get studentDiscussionCommentsEmpty;

  /// Comment input hint
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get studentDiscussionCommentHint;

  /// Send comment button
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get studentDiscussionCommentSend;

  /// Comment failed
  ///
  /// In en, this message translates to:
  /// **'Could not send the comment. Please try again.'**
  String get studentDiscussionCommentFailed;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get studentDiscussionDelete;

  /// Delete post confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get studentDiscussionDeletePostTitle;

  /// Delete post confirm message
  ///
  /// In en, this message translates to:
  /// **'The post and its comments will be removed. This cannot be undone.'**
  String get studentDiscussionDeletePostMessage;

  /// Delete comment confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get studentDiscussionDeleteCommentTitle;

  /// Delete comment confirm message
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get studentDiscussionDeleteCommentMessage;

  /// Deleted snackbar
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get studentDiscussionDeleted;

  /// 403 generic
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get studentDiscussionForbidden;

  /// Lesson Q&A 403
  ///
  /// In en, this message translates to:
  /// **'Enroll in the course to view and ask questions.'**
  String get studentDiscussionNotEnrolled;

  /// Post 404
  ///
  /// In en, this message translates to:
  /// **'This post doesn\'t exist or has been removed.'**
  String get studentDiscussionNotFound;

  /// Lesson 404
  ///
  /// In en, this message translates to:
  /// **'Lesson not found.'**
  String get studentDiscussionLessonNotFound;

  /// Load more button
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentDiscussionLoadMore;

  /// Load more failed
  ///
  /// In en, this message translates to:
  /// **'Could not load more.'**
  String get studentDiscussionLoadMoreFailed;

  /// Vote/delete failed
  ///
  /// In en, this message translates to:
  /// **'Could not update. Please try again.'**
  String get studentDiscussionActionFailed;

  /// Refresh failed with stale data
  ///
  /// In en, this message translates to:
  /// **'Could not refresh; showing previous data.'**
  String get studentDiscussionRefreshFailed;

  /// Open discussion semantics
  ///
  /// In en, this message translates to:
  /// **'View discussion'**
  String get studentDiscussionOpenDetail;

  /// studentCoinsPending
  ///
  /// In en, this message translates to:
  /// **'Your previous redemption is still processing. Try again shortly.'**
  String get studentCoinsPending;

  /// Live room app bar title fallback
  ///
  /// In en, this message translates to:
  /// **'Live class'**
  String get studentLiveRoomTitle;

  /// Fetching live token
  ///
  /// In en, this message translates to:
  /// **'Joining the class…'**
  String get studentLiveLoading;

  /// LiveKit connecting
  ///
  /// In en, this message translates to:
  /// **'Connecting to the classroom…'**
  String get studentLiveConnecting;

  /// LiveKit reconnecting banner
  ///
  /// In en, this message translates to:
  /// **'Connection lost, reconnecting…'**
  String get studentLiveReconnecting;

  /// LiveKit disconnected by network
  ///
  /// In en, this message translates to:
  /// **'You were disconnected from the classroom.'**
  String get studentLiveDisconnected;

  /// Rejoin live room
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get studentLiveReconnectButton;

  /// No remote video
  ///
  /// In en, this message translates to:
  /// **'The teacher hasn\'t turned on the camera or shared the screen yet.'**
  String get studentLiveWaitingTeacher;

  /// Remote audio indicator
  ///
  /// In en, this message translates to:
  /// **'You can hear the teacher\'s audio'**
  String get studentLiveAudioActive;

  /// Label for screen share tile
  ///
  /// In en, this message translates to:
  /// **'{name} · Screen'**
  String studentLiveScreenShareLabel(String name);

  /// Student view-only hint
  ///
  /// In en, this message translates to:
  /// **'You are watching and listening. Your mic and camera stay off.'**
  String get studentLiveViewOnlyHint;

  /// Remote participant count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other person in the room} other{{count} other people in the room}}'**
  String studentLiveParticipantCount(int count);

  /// Leave live room
  ///
  /// In en, this message translates to:
  /// **'Leave class'**
  String get studentLiveLeaveButton;

  /// Back from live error
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get studentLiveBackButton;

  /// Join before live
  ///
  /// In en, this message translates to:
  /// **'The class hasn\'t started yet. Come back when the teacher starts it.'**
  String get studentLiveErrorNotStarted;

  /// Session ended
  ///
  /// In en, this message translates to:
  /// **'This class has ended.'**
  String get studentLiveErrorEnded;

  /// 403 NOT_SESSION_MEMBER
  ///
  /// In en, this message translates to:
  /// **'You are not in the class for this session.'**
  String get studentLiveErrorNotMember;

  /// 403 KICKED or removed
  ///
  /// In en, this message translates to:
  /// **'The teacher removed you from this class.'**
  String get studentLiveErrorKicked;

  /// Session full
  ///
  /// In en, this message translates to:
  /// **'The classroom is full. Please try again later.'**
  String get studentLiveErrorFull;

  /// 404 session
  ///
  /// In en, this message translates to:
  /// **'This class could not be found.'**
  String get studentLiveErrorNotFound;

  /// 503 ERR_LIVE_UNAVAILABLE
  ///
  /// In en, this message translates to:
  /// **'Live classes are not available right now. Please try again later.'**
  String get studentLiveErrorUnavailable;

  /// LiveKit connect failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the classroom. Check your network and try again.'**
  String get studentLiveErrorConnectFailed;

  /// Duplicate identity
  ///
  /// In en, this message translates to:
  /// **'You joined this class on another device.'**
  String get studentLiveErrorDuplicate;

  /// Open live room
  ///
  /// In en, this message translates to:
  /// **'Join live class'**
  String get studentLiveJoinButton;

  /// Schedule live sessions header
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get studentLiveNowTitle;

  /// Live sessions list error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load live classes.'**
  String get studentLiveSessionsError;

  /// Fallback when session has no title
  ///
  /// In en, this message translates to:
  /// **'Live session'**
  String get studentLiveUntitled;

  /// studentContestsTitle
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get studentContestsTitle;

  /// studentContestTabAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentContestTabAll;

  /// studentContestTabActive
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get studentContestTabActive;

  /// studentContestTabUpcoming
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get studentContestTabUpcoming;

  /// studentContestTabEnded
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get studentContestTabEnded;

  /// studentContestTabFinalized
  ///
  /// In en, this message translates to:
  /// **'Results out'**
  String get studentContestTabFinalized;

  /// studentContestTabMine
  ///
  /// In en, this message translates to:
  /// **'My contests'**
  String get studentContestTabMine;

  /// studentContestEmpty
  ///
  /// In en, this message translates to:
  /// **'No contests yet'**
  String get studentContestEmpty;

  /// studentContestEmptyMine
  ///
  /// In en, this message translates to:
  /// **'You have not joined any contest yet'**
  String get studentContestEmptyMine;

  /// studentContestEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No contests in this tab'**
  String get studentContestEmptyFiltered;

  /// studentContestLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load contests'**
  String get studentContestLoadFailed;

  /// studentContestLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentContestLoadMore;

  /// studentContestTypeQuiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get studentContestTypeQuiz;

  /// studentContestTypeCoding
  ///
  /// In en, this message translates to:
  /// **'Coding'**
  String get studentContestTypeCoding;

  /// studentContestPhaseUpcoming
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get studentContestPhaseUpcoming;

  /// studentContestPhaseActive
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get studentContestPhaseActive;

  /// studentContestPhaseEnded
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get studentContestPhaseEnded;

  /// studentContestPhaseFinalized
  ///
  /// In en, this message translates to:
  /// **'Results out'**
  String get studentContestPhaseFinalized;

  /// studentContestPhaseOther
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get studentContestPhaseOther;

  /// studentContestStartsAt
  ///
  /// In en, this message translates to:
  /// **'Starts: {time}'**
  String studentContestStartsAt(String time);

  /// studentContestEndsAt
  ///
  /// In en, this message translates to:
  /// **'Ends: {time}'**
  String studentContestEndsAt(String time);

  /// studentContestDuration
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String studentContestDuration(int minutes);

  /// studentContestQuestionCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String studentContestQuestionCount(int count);

  /// studentContestParticipants
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String studentContestParticipants(int count);

  /// studentContestParticipantsMax
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} participants'**
  String studentContestParticipantsMax(int count, int max);

  /// studentContestCourse
  ///
  /// In en, this message translates to:
  /// **'Course: {title}'**
  String studentContestCourse(String title);

  /// studentContestDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get studentContestDetailTitle;

  /// studentContestDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get studentContestDescription;

  /// studentContestSchedule
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get studentContestSchedule;

  /// studentContestPrizes
  ///
  /// In en, this message translates to:
  /// **'Prizes'**
  String get studentContestPrizes;

  /// studentContestPrizeRank
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String studentContestPrizeRank(int rank);

  /// studentContestPrizeRankRange
  ///
  /// In en, this message translates to:
  /// **'Rank {from}–{to}'**
  String studentContestPrizeRankRange(int from, int to);

  /// studentContestPrizeCertificate
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get studentContestPrizeCertificate;

  /// studentContestPrizeVoucher
  ///
  /// In en, this message translates to:
  /// **'Voucher: {name}'**
  String studentContestPrizeVoucher(String name);

  /// studentContestCertificateMin
  ///
  /// In en, this message translates to:
  /// **'Certificate for scores from {percent}'**
  String studentContestCertificateMin(String percent);

  /// studentContestCodingOnWeb
  ///
  /// In en, this message translates to:
  /// **'Coding contests are done on the 40Study website.'**
  String get studentContestCodingOnWeb;

  /// studentContestJoin
  ///
  /// In en, this message translates to:
  /// **'Join contest'**
  String get studentContestJoin;

  /// studentContestStart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get studentContestStart;

  /// studentContestContinue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studentContestContinue;

  /// studentContestViewResult
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get studentContestViewResult;

  /// studentContestViewCertificate
  ///
  /// In en, this message translates to:
  /// **'View certificate'**
  String get studentContestViewCertificate;

  /// studentContestViewLeaderboard
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get studentContestViewLeaderboard;

  /// studentContestRegisteredUpcoming
  ///
  /// In en, this message translates to:
  /// **'You are registered. The contest starts at {time}.'**
  String studentContestRegisteredUpcoming(String time);

  /// studentContestRegisteredMissed
  ///
  /// In en, this message translates to:
  /// **'You registered but did not take the contest in time.'**
  String get studentContestRegisteredMissed;

  /// studentContestExpiredInfo
  ///
  /// In en, this message translates to:
  /// **'Your time ran out; this attempt was not counted.'**
  String get studentContestExpiredInfo;

  /// studentContestBlockLogin
  ///
  /// In en, this message translates to:
  /// **'Sign in to join this contest.'**
  String get studentContestBlockLogin;

  /// studentContestBlockRole
  ///
  /// In en, this message translates to:
  /// **'Only students can join contests.'**
  String get studentContestBlockRole;

  /// studentContestBlockOwner
  ///
  /// In en, this message translates to:
  /// **'You created this contest so you cannot join it.'**
  String get studentContestBlockOwner;

  /// studentContestBlockCourse
  ///
  /// In en, this message translates to:
  /// **'This contest is only for students of the linked course.'**
  String get studentContestBlockCourse;

  /// studentContestBlockFull
  ///
  /// In en, this message translates to:
  /// **'This contest is full.'**
  String get studentContestBlockFull;

  /// studentContestBlockClosed
  ///
  /// In en, this message translates to:
  /// **'Registration is closed.'**
  String get studentContestBlockClosed;

  /// studentContestBlockUnknown
  ///
  /// In en, this message translates to:
  /// **'You cannot join this contest right now.'**
  String get studentContestBlockUnknown;

  /// studentContestJoinFailed
  ///
  /// In en, this message translates to:
  /// **'Could not join: {reason}'**
  String studentContestJoinFailed(String reason);

  /// studentContestNotFound
  ///
  /// In en, this message translates to:
  /// **'Contest not found.'**
  String get studentContestNotFound;

  /// studentContestErrorNotActive
  ///
  /// In en, this message translates to:
  /// **'The contest is not open for taking right now.'**
  String get studentContestErrorNotActive;

  /// studentContestErrorNotJoined
  ///
  /// In en, this message translates to:
  /// **'You have not registered for this contest.'**
  String get studentContestErrorNotJoined;

  /// studentContestErrorAlreadySubmitted
  ///
  /// In en, this message translates to:
  /// **'You have already submitted.'**
  String get studentContestErrorAlreadySubmitted;

  /// studentContestErrorDeadline
  ///
  /// In en, this message translates to:
  /// **'Time is up for this attempt.'**
  String get studentContestErrorDeadline;

  /// studentContestErrorRateLimited
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a moment.'**
  String get studentContestErrorRateLimited;

  /// studentContestReadyTitle
  ///
  /// In en, this message translates to:
  /// **'Ready to start?'**
  String get studentContestReadyTitle;

  /// studentContestReadyBody
  ///
  /// In en, this message translates to:
  /// **'The timer starts when you tap Start and the server keeps the time. When time runs out your answers are submitted automatically. You can submit only once.'**
  String get studentContestReadyBody;

  /// studentContestPreparing
  ///
  /// In en, this message translates to:
  /// **'Preparing questions…'**
  String get studentContestPreparing;

  /// studentContestStartFailed
  ///
  /// In en, this message translates to:
  /// **'Could not start the contest'**
  String get studentContestStartFailed;

  /// studentContestAnswered
  ///
  /// In en, this message translates to:
  /// **'Answered {answered}/{total}'**
  String studentContestAnswered(int answered, int total);

  /// studentContestTimeLeft
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get studentContestTimeLeft;

  /// studentContestSubmit
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get studentContestSubmit;

  /// studentContestSubmitting
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get studentContestSubmitting;

  /// studentContestSubmitConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Submit your answers?'**
  String get studentContestSubmitConfirmTitle;

  /// studentContestSubmitConfirmBody
  ///
  /// In en, this message translates to:
  /// **'You answered {answered}/{total} questions. You cannot change answers after submitting.'**
  String studentContestSubmitConfirmBody(int answered, int total);

  /// studentContestKeepWorking
  ///
  /// In en, this message translates to:
  /// **'Keep working'**
  String get studentContestKeepWorking;

  /// studentContestSubmitFailed
  ///
  /// In en, this message translates to:
  /// **'Submission failed, your answers are kept. {reason}'**
  String studentContestSubmitFailed(String reason);

  /// studentContestRetrySubmit
  ///
  /// In en, this message translates to:
  /// **'Submit again'**
  String get studentContestRetrySubmit;

  /// studentContestTimeUp
  ///
  /// In en, this message translates to:
  /// **'Time is up. Submitting your answers…'**
  String get studentContestTimeUp;

  /// studentContestTimeUpRetry
  ///
  /// In en, this message translates to:
  /// **'Time is up. Submit again before the grace period ends.'**
  String get studentContestTimeUpRetry;

  /// studentContestQuestionLabel
  ///
  /// In en, this message translates to:
  /// **'Question {index}'**
  String studentContestQuestionLabel(int index);

  /// studentContestPoints
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String studentContestPoints(String points);

  /// studentContestHintSingle
  ///
  /// In en, this message translates to:
  /// **'Choose one answer'**
  String get studentContestHintSingle;

  /// studentContestHintMultiple
  ///
  /// In en, this message translates to:
  /// **'Choose all correct answers'**
  String get studentContestHintMultiple;

  /// studentContestHintTrueFalse
  ///
  /// In en, this message translates to:
  /// **'True or false'**
  String get studentContestHintTrueFalse;

  /// studentContestHintFill
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get studentContestHintFill;

  /// studentContestHintUnsupported
  ///
  /// In en, this message translates to:
  /// **'This question type is not supported in the app and will be left blank.'**
  String get studentContestHintUnsupported;

  /// studentContestNoQuestions
  ///
  /// In en, this message translates to:
  /// **'This contest has no questions.'**
  String get studentContestNoQuestions;

  /// studentContestAnswerPlaceholder
  ///
  /// In en, this message translates to:
  /// **'Your answer…'**
  String get studentContestAnswerPlaceholder;

  /// studentContestLeaveTitle
  ///
  /// In en, this message translates to:
  /// **'Leave the contest?'**
  String get studentContestLeaveTitle;

  /// studentContestLeaveBody
  ///
  /// In en, this message translates to:
  /// **'The timer keeps running on the server. You can come back while time remains.'**
  String get studentContestLeaveBody;

  /// studentContestLeave
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get studentContestLeave;

  /// studentContestSubmittedTitle
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get studentContestSubmittedTitle;

  /// studentContestAutoSubmittedTitle
  ///
  /// In en, this message translates to:
  /// **'Time is up, your answers were submitted'**
  String get studentContestAutoSubmittedTitle;

  /// studentContestServerScore
  ///
  /// In en, this message translates to:
  /// **'Score from server: {score}/{total}'**
  String studentContestServerScore(String score, String total);

  /// studentContestAlreadySubmittedBody
  ///
  /// In en, this message translates to:
  /// **'Each participant can submit only once.'**
  String get studentContestAlreadySubmittedBody;

  /// studentContestExpiredTitle
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get studentContestExpiredTitle;

  /// studentContestBackToContest
  ///
  /// In en, this message translates to:
  /// **'Back to contest'**
  String get studentContestBackToContest;

  /// studentContestResultTitle
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get studentContestResultTitle;

  /// studentContestResultScore
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get studentContestResultScore;

  /// studentContestResultPercent
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get studentContestResultPercent;

  /// studentContestResultTime
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get studentContestResultTime;

  /// studentContestResultRank
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get studentContestResultRank;

  /// studentContestRankPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get studentContestRankPending;

  /// studentContestSubmittedAt
  ///
  /// In en, this message translates to:
  /// **'Submitted at {time}'**
  String studentContestSubmittedAt(String time);

  /// studentContestNoResult
  ///
  /// In en, this message translates to:
  /// **'You have not submitted this contest yet.'**
  String get studentContestNoResult;

  /// studentContestResultLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load your result'**
  String get studentContestResultLoadFailed;

  /// studentContestAwardTitle
  ///
  /// In en, this message translates to:
  /// **'Your award'**
  String get studentContestAwardTitle;

  /// studentContestAwardCertificate
  ///
  /// In en, this message translates to:
  /// **'Certificate no. {number}'**
  String studentContestAwardCertificate(String number);

  /// studentContestAwardVoucherCode
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String studentContestAwardVoucherCode(String code);

  /// studentContestNoAwardFinalized
  ///
  /// In en, this message translates to:
  /// **'Results are final. You did not win a prize this time.'**
  String get studentContestNoAwardFinalized;

  /// studentContestAwardPending
  ///
  /// In en, this message translates to:
  /// **'Rank and prizes are available after results are finalized.'**
  String get studentContestAwardPending;

  /// studentContestReviewTitle
  ///
  /// In en, this message translates to:
  /// **'Answers and explanations'**
  String get studentContestReviewTitle;

  /// studentContestAnswersAt
  ///
  /// In en, this message translates to:
  /// **'Answers will be published at {time}.'**
  String studentContestAnswersAt(String time);

  /// studentContestAnswersPending
  ///
  /// In en, this message translates to:
  /// **'Answers are published after the contest ends.'**
  String get studentContestAnswersPending;

  /// studentContestReviewYourAnswer
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String studentContestReviewYourAnswer(String answer);

  /// studentContestReviewNoAnswer
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get studentContestReviewNoAnswer;

  /// studentContestReviewAccepted
  ///
  /// In en, this message translates to:
  /// **'Accepted answers: {answers}'**
  String studentContestReviewAccepted(String answers);

  /// studentContestReviewCorrect
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studentContestReviewCorrect;

  /// studentContestReviewWrong
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get studentContestReviewWrong;

  /// studentContestReviewExplanation
  ///
  /// In en, this message translates to:
  /// **'Explanation: {text}'**
  String studentContestReviewExplanation(String text);

  /// studentContestReviewCorrectOption
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get studentContestReviewCorrectOption;

  /// studentContestReviewYourOption
  ///
  /// In en, this message translates to:
  /// **'Your choice'**
  String get studentContestReviewYourOption;

  /// studentContestLeaderboardTitle
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get studentContestLeaderboardTitle;

  /// studentContestLeaderboardEmpty
  ///
  /// In en, this message translates to:
  /// **'No ranked participants yet'**
  String get studentContestLeaderboardEmpty;

  /// studentContestLeaderboardHidden
  ///
  /// In en, this message translates to:
  /// **'The leaderboard is shown after the contest ends.'**
  String get studentContestLeaderboardHidden;

  /// studentContestLeaderboardLive
  ///
  /// In en, this message translates to:
  /// **'Live ranking, not final yet'**
  String get studentContestLeaderboardLive;

  /// studentContestLeaderboardFinal
  ///
  /// In en, this message translates to:
  /// **'Final ranking'**
  String get studentContestLeaderboardFinal;

  /// studentContestLeaderboardLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard'**
  String get studentContestLeaderboardLoadFailed;

  /// studentContestYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentContestYou;

  /// studentContestCertificateTitle
  ///
  /// In en, this message translates to:
  /// **'Contest certificate'**
  String get studentContestCertificateTitle;

  /// studentContestCertificateNone
  ///
  /// In en, this message translates to:
  /// **'You have no certificate for this contest.'**
  String get studentContestCertificateNone;

  /// studentContestCertificateLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load the certificate'**
  String get studentContestCertificateLoadFailed;

  /// studentContestCertificateAwarded
  ///
  /// In en, this message translates to:
  /// **'is awarded this certificate for'**
  String get studentContestCertificateAwarded;

  /// studentContestCertificateRank
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String studentContestCertificateRank(int rank);

  /// studentContestCertificateNumber
  ///
  /// In en, this message translates to:
  /// **'Certificate no.: {number}'**
  String studentContestCertificateNumber(String number);

  /// studentContestCertificateIssued
  ///
  /// In en, this message translates to:
  /// **'Issued: {date}'**
  String studentContestCertificateIssued(String date);

  /// Contest agenda: line marking the current time
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get studentContestNowMarker;

  /// Contest agenda: small button on a live contest row
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get studentContestEnter;

  /// Contest agenda: time column for a live contest
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String studentContestUntil(String date);

  /// Contest agenda: day header for today
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String studentContestAgendaToday(String date);

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get drawerNotifications;

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get drawerBookmarks;

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get drawerSearch;

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get drawerHelp;

  /// Drawer item
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get drawerLogout;

  /// Quiz bottom bar: skip unanswered question
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get studentQuizSkip;

  /// Quiz bottom bar: go to next question after answering
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studentQuizContinue;

  /// Quiz confirm submit dialog title
  ///
  /// In en, this message translates to:
  /// **'Submit quiz?'**
  String get studentQuizConfirmSubmitTitle;

  /// Quiz confirm submit: unanswered only
  ///
  /// In en, this message translates to:
  /// **'You have {count} unanswered question(s).\n\nAre you sure you want to submit now?'**
  String studentQuizConfirmUnanswered(int count);

  /// Quiz confirm submit: unanswered and flagged
  ///
  /// In en, this message translates to:
  /// **'You have {count} unanswered question(s) and {flagged} flagged for review.\n\nAre you sure you want to submit now?'**
  String studentQuizConfirmUnansweredFlagged(int count, int flagged);

  /// Quiz confirm submit: flagged only
  ///
  /// In en, this message translates to:
  /// **'You have {flagged} question(s) flagged for review.\n\nAre you sure you want to submit now?'**
  String studentQuizConfirmFlagged(int flagged);

  /// Quiz confirm submit: cancel
  ///
  /// In en, this message translates to:
  /// **'Keep working'**
  String get studentQuizKeepWorking;

  /// Quiz confirm submit: confirm
  ///
  /// In en, this message translates to:
  /// **'Submit now'**
  String get studentQuizSubmitNow;

  /// Quiz header progress line
  ///
  /// In en, this message translates to:
  /// **'Question {current}/{total} • Answered {answered}/{total}'**
  String studentQuizHeaderProgress(int current, int total, int answered);

  /// Quiz header palette button tooltip
  ///
  /// In en, this message translates to:
  /// **'Question palette'**
  String get studentQuizQuestionPalette;

  /// studentLearningCategory
  ///
  /// In en, this message translates to:
  /// **'MODULES & COURSES'**
  String get studentLearningCategory;

  /// studentLearningTitle
  ///
  /// In en, this message translates to:
  /// **'My learning'**
  String get studentLearningTitle;

  /// studentLearningLoadError
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your learning content'**
  String get studentLearningLoadError;

  /// studentLearningRefreshFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing previously loaded courses.'**
  String get studentLearningRefreshFailed;

  /// studentLearningMyCourses
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get studentLearningMyCourses;

  /// studentLearningRecent
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get studentLearningRecent;

  /// studentLearningRecommended
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get studentLearningRecommended;

  /// studentLearningEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined any courses yet'**
  String get studentLearningEmptyTitle;

  /// studentLearningEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Explore courses that suit you.'**
  String get studentLearningEmptyMessage;

  /// studentLearningExploreCourses
  ///
  /// In en, this message translates to:
  /// **'Explore courses'**
  String get studentLearningExploreCourses;

  /// studentLearningEmptyAll
  ///
  /// In en, this message translates to:
  /// **'No courses.'**
  String get studentLearningEmptyAll;

  /// studentLearningEmptyInProgress
  ///
  /// In en, this message translates to:
  /// **'No courses in progress.'**
  String get studentLearningEmptyInProgress;

  /// studentLearningEmptyCompleted
  ///
  /// In en, this message translates to:
  /// **'You haven\'t completed any courses yet.'**
  String get studentLearningEmptyCompleted;

  /// studentLearningEmptyUpcoming
  ///
  /// In en, this message translates to:
  /// **'No upcoming courses.'**
  String get studentLearningEmptyUpcoming;

  /// studentCourseHeroCompleted
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentCourseHeroCompleted;

  /// studentCourseHeroInProgress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentCourseHeroInProgress;

  /// studentCourseHeroNotStarted
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get studentCourseHeroNotStarted;

  /// studentCourseHeroStudents; label là count đã rút gọn (1.2k)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{label} students}}'**
  String studentCourseHeroStudents(int count, String label);

  /// Tooltip nút đóng drawer
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get drawerCloseMenu;

  /// Achievement screen: badge section failed to load while other sections loaded
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load badges. Please try again.'**
  String get studentAchievementBadgesLoadFailed;

  /// Nhãn checkbox đăng xuất thiết bị khác khi đổi mật khẩu
  ///
  /// In en, this message translates to:
  /// **'Sign out of other devices'**
  String get authChangePasswordRevokeOthers;

  /// Mô tả checkbox đăng xuất thiết bị khác
  ///
  /// In en, this message translates to:
  /// **'All other sign-in sessions will be signed out'**
  String get authChangePasswordRevokeOthersHint;

  /// Badge email đã xác thực trong màn sửa hồ sơ
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get authEditProfileEmailVerified;

  /// Lesson detail header title
  ///
  /// In en, this message translates to:
  /// **'Lesson {index}. {title}'**
  String studentW1LessonHeaderTitle(int index, String title);

  /// Tooltip: save the lesson's course to bookmarks
  ///
  /// In en, this message translates to:
  /// **'Save course'**
  String get studentW1LessonBookmarkCourse;

  /// Tooltip: remove the lesson's course from bookmarks
  ///
  /// In en, this message translates to:
  /// **'Remove course from saved'**
  String get studentW1LessonUnbookmarkCourse;

  /// Continue learning card: course completed
  ///
  /// In en, this message translates to:
  /// **'Course completed'**
  String get studentW1ContinueCourseCompleted;

  /// Continue learning card: next lesson and total duration
  ///
  /// In en, this message translates to:
  /// **'Lesson {lesson} · {minutes} min'**
  String studentW1ContinueLessonMeta(int lesson, int minutes);

  /// studentW2CertificateLinkCopied
  ///
  /// In en, this message translates to:
  /// **'Certificate verification link copied'**
  String get studentW2CertificateLinkCopied;

  /// studentW2CertificateCodeCopied
  ///
  /// In en, this message translates to:
  /// **'Certificate number copied'**
  String get studentW2CertificateCodeCopied;

  /// studentW2CertificateOpenFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get studentW2CertificateOpenFailed;

  /// studentW2AcademicTitle1
  ///
  /// In en, this message translates to:
  /// **'Novice Scholar'**
  String get studentW2AcademicTitle1;

  /// studentW2AcademicTitle2
  ///
  /// In en, this message translates to:
  /// **'Proficient Novice'**
  String get studentW2AcademicTitle2;

  /// studentW2AcademicTitle3
  ///
  /// In en, this message translates to:
  /// **'Rising Scholar'**
  String get studentW2AcademicTitle3;

  /// studentW2AcademicTitle4
  ///
  /// In en, this message translates to:
  /// **'Steady Scholar'**
  String get studentW2AcademicTitle4;

  /// studentW2AcademicTitle5
  ///
  /// In en, this message translates to:
  /// **'Elite Scholar'**
  String get studentW2AcademicTitle5;

  /// studentW2AcademicTitle6
  ///
  /// In en, this message translates to:
  /// **'Honored Academician'**
  String get studentW2AcademicTitle6;

  /// studentW2AcademicTitle7
  ///
  /// In en, this message translates to:
  /// **'Erudite Scholar'**
  String get studentW2AcademicTitle7;

  /// studentW2AcademicTitle8
  ///
  /// In en, this message translates to:
  /// **'Master Scholar'**
  String get studentW2AcademicTitle8;

  /// studentW2AcademicTitle9
  ///
  /// In en, this message translates to:
  /// **'ForteX Grand Scholar'**
  String get studentW2AcademicTitle9;

  /// studentW2AcademicShort1
  ///
  /// In en, this message translates to:
  /// **'Novice'**
  String get studentW2AcademicShort1;

  /// studentW2AcademicShort2
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get studentW2AcademicShort2;

  /// studentW2AcademicShort3
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get studentW2AcademicShort3;

  /// studentW2AcademicShort4
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get studentW2AcademicShort4;

  /// studentW2AcademicShort5
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get studentW2AcademicShort5;

  /// studentW2AcademicShort6
  ///
  /// In en, this message translates to:
  /// **'Honored'**
  String get studentW2AcademicShort6;

  /// studentW2AcademicShort7
  ///
  /// In en, this message translates to:
  /// **'Erudite'**
  String get studentW2AcademicShort7;

  /// studentW2AcademicShort8
  ///
  /// In en, this message translates to:
  /// **'Scholar'**
  String get studentW2AcademicShort8;

  /// studentW2AcademicJourneyLabel
  ///
  /// In en, this message translates to:
  /// **'ACADEMIC JOURNEY'**
  String get studentW2AcademicJourneyLabel;

  /// studentW2LevelRoadmapTitle
  ///
  /// In en, this message translates to:
  /// **'Level Progression Map'**
  String get studentW2LevelRoadmapTitle;

  /// studentW2InProgress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentW2InProgress;

  /// studentW2AchievementHeaderLabel
  ///
  /// In en, this message translates to:
  /// **'HALL OF ACHIEVEMENTS'**
  String get studentW2AchievementHeaderLabel;

  /// studentW2AchievementHeaderTitle
  ///
  /// In en, this message translates to:
  /// **'Achievements & Rewards'**
  String get studentW2AchievementHeaderTitle;

  /// studentW2AchievementLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load achievements'**
  String get studentW2AchievementLoadFailed;

  /// studentW2BadgeCategoryEmpty
  ///
  /// In en, this message translates to:
  /// **'No badges in this category yet'**
  String get studentW2BadgeCategoryEmpty;

  /// studentW2BadgeNoDescription
  ///
  /// In en, this message translates to:
  /// **'No description yet'**
  String get studentW2BadgeNoDescription;

  /// studentW2BadgeEarned
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get studentW2BadgeEarned;

  /// studentW2BadgeLocked
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get studentW2BadgeLocked;

  /// studentW2RecentBadgesEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No badges unlocked yet'**
  String get studentW2RecentBadgesEmptyTitle;

  /// studentW2RecentBadgesEmptyHint
  ///
  /// In en, this message translates to:
  /// **'Complete lessons to earn your first badge!'**
  String get studentW2RecentBadgesEmptyHint;

  /// studentW2HallOfFameLabel
  ///
  /// In en, this message translates to:
  /// **'HALL OF FAME'**
  String get studentW2HallOfFameLabel;

  /// studentW2HallOfFameTitle
  ///
  /// In en, this message translates to:
  /// **'Student Honor Board'**
  String get studentW2HallOfFameTitle;

  /// studentW2BadgesUnlocked
  ///
  /// In en, this message translates to:
  /// **'Unlocked {earned}/{total} badges'**
  String studentW2BadgesUnlocked(int earned, int total);

  /// studentW2PercentComplete
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String studentW2PercentComplete(int percent);

  /// studentW2BadgePillLearning
  ///
  /// In en, this message translates to:
  /// **'📚 Learning'**
  String get studentW2BadgePillLearning;

  /// studentW2BadgePillHabit
  ///
  /// In en, this message translates to:
  /// **'⚡ Habits'**
  String get studentW2BadgePillHabit;

  /// studentW2BadgePillFeat
  ///
  /// In en, this message translates to:
  /// **'⭐ Feats'**
  String get studentW2BadgePillFeat;

  /// studentW2TierPlatinum
  ///
  /// In en, this message translates to:
  /// **'Platinum tier'**
  String get studentW2TierPlatinum;

  /// studentW2TierGold
  ///
  /// In en, this message translates to:
  /// **'Gold tier'**
  String get studentW2TierGold;

  /// studentW2TierSilver
  ///
  /// In en, this message translates to:
  /// **'Silver tier'**
  String get studentW2TierSilver;

  /// studentW2TierBronze
  ///
  /// In en, this message translates to:
  /// **'Bronze tier'**
  String get studentW2TierBronze;

  /// studentW2AppVersion
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String studentW2AppVersion(String version, String build);

  /// studentW2CopyCertificateCode
  ///
  /// In en, this message translates to:
  /// **'Copy certificate number'**
  String get studentW2CopyCertificateCode;

  /// studentW2CopyFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy, please try again'**
  String get studentW2CopyFailed;

  /// studentFriendsTitle
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get studentFriendsTitle;

  /// studentFriendsTabFriends
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get studentFriendsTabFriends;

  /// studentFriendsTabFriendsCount
  ///
  /// In en, this message translates to:
  /// **'Friends ({count})'**
  String studentFriendsTabFriendsCount(int count);

  /// studentFriendsTabRequests
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get studentFriendsTabRequests;

  /// studentFriendsTabRequestsCount
  ///
  /// In en, this message translates to:
  /// **'Requests ({count})'**
  String studentFriendsTabRequestsCount(int count);

  /// studentFriendsTabSearch
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get studentFriendsTabSearch;

  /// studentFriendsTabBlocked
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get studentFriendsTabBlocked;

  /// studentFriendFilterHint
  ///
  /// In en, this message translates to:
  /// **'Search your friends'**
  String get studentFriendFilterHint;

  /// studentFriendEmpty
  ///
  /// In en, this message translates to:
  /// **'You have no friends yet. Find classmates and send them a request.'**
  String get studentFriendEmpty;

  /// studentFriendEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No friends match your search'**
  String get studentFriendEmptyFiltered;

  /// studentFriendFindPeople
  ///
  /// In en, this message translates to:
  /// **'Find friends'**
  String get studentFriendFindPeople;

  /// studentFriendRequestsIncoming
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get studentFriendRequestsIncoming;

  /// studentFriendRequestsOutgoing
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get studentFriendRequestsOutgoing;

  /// studentFriendRequestsIncomingEmpty
  ///
  /// In en, this message translates to:
  /// **'No friend requests yet'**
  String get studentFriendRequestsIncomingEmpty;

  /// studentFriendRequestsOutgoingEmpty
  ///
  /// In en, this message translates to:
  /// **'No pending sent requests'**
  String get studentFriendRequestsOutgoingEmpty;

  /// studentFriendBlockedEmpty
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get studentFriendBlockedEmpty;

  /// studentFriendSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search students by name'**
  String get studentFriendSearchHint;

  /// studentFriendSearchMinChars
  ///
  /// In en, this message translates to:
  /// **'Type at least {count} characters to search'**
  String studentFriendSearchMinChars(int count);

  /// studentFriendSearchEmpty
  ///
  /// In en, this message translates to:
  /// **'No matching students found'**
  String get studentFriendSearchEmpty;

  /// studentFriendAdd
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get studentFriendAdd;

  /// studentFriendCancelRequest
  ///
  /// In en, this message translates to:
  /// **'Sent · Cancel'**
  String get studentFriendCancelRequest;

  /// studentFriendAccept
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get studentFriendAccept;

  /// studentFriendDecline
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get studentFriendDecline;

  /// studentFriendCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get studentFriendCancel;

  /// studentFriendFriends
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get studentFriendFriends;

  /// studentFriendMessage
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get studentFriendMessage;

  /// studentFriendUnfriend
  ///
  /// In en, this message translates to:
  /// **'Unfriend'**
  String get studentFriendUnfriend;

  /// studentFriendBlock
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get studentFriendBlock;

  /// studentFriendUnblock
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get studentFriendUnblock;

  /// studentFriendMoreActions
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get studentFriendMoreActions;

  /// studentFriendRetryStatus
  ///
  /// In en, this message translates to:
  /// **'Reload friendship status'**
  String get studentFriendRetryStatus;

  /// studentFriendUnfriendTitle
  ///
  /// In en, this message translates to:
  /// **'Unfriend?'**
  String get studentFriendUnfriendTitle;

  /// studentFriendUnfriendMessage
  ///
  /// In en, this message translates to:
  /// **'You and {name} will no longer be friends.'**
  String studentFriendUnfriendMessage(String name);

  /// studentFriendBlockTitle
  ///
  /// In en, this message translates to:
  /// **'Block this user?'**
  String get studentFriendBlockTitle;

  /// studentFriendBlockMessage
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your friends, can\'t send you requests and won\'t appear in your searches.'**
  String studentFriendBlockMessage(String name);

  /// studentFriendLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentFriendLoadMore;

  /// studentFriendLoadMoreFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more.'**
  String get studentFriendLoadMoreFailed;

  /// studentFriendRefreshFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh.'**
  String get studentFriendRefreshFailed;

  /// studentFriendErrorSelf
  ///
  /// In en, this message translates to:
  /// **'You can\'t add yourself as a friend'**
  String get studentFriendErrorSelf;

  /// studentFriendErrorRole
  ///
  /// In en, this message translates to:
  /// **'Friends are only available for students'**
  String get studentFriendErrorRole;

  /// studentFriendErrorNotAllowed
  ///
  /// In en, this message translates to:
  /// **'You can\'t send a friend request to this person'**
  String get studentFriendErrorNotAllowed;

  /// studentFriendErrorUserNotFound
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get studentFriendErrorUserNotFound;

  /// studentFriendErrorRequestGone
  ///
  /// In en, this message translates to:
  /// **'This request is no longer pending'**
  String get studentFriendErrorRequestGone;

  /// studentFriendErrorNotFriends
  ///
  /// In en, this message translates to:
  /// **'You are not friends'**
  String get studentFriendErrorNotFriends;

  /// studentFriendErrorAlreadyFriends
  ///
  /// In en, this message translates to:
  /// **'You are already friends'**
  String get studentFriendErrorAlreadyFriends;

  /// studentFriendErrorRequestExists
  ///
  /// In en, this message translates to:
  /// **'You already sent this person a request'**
  String get studentFriendErrorRequestExists;

  /// studentFriendErrorCooldown
  ///
  /// In en, this message translates to:
  /// **'You can\'t send this person a request right now. Please try again later'**
  String get studentFriendErrorCooldown;

  /// studentFriendErrorLimit
  ///
  /// In en, this message translates to:
  /// **'One of you has reached the maximum number of friends'**
  String get studentFriendErrorLimit;

  /// studentFriendErrorDailyLimit
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent too many requests in the last 24 hours'**
  String get studentFriendErrorDailyLimit;

  /// studentFriendErrorPendingLimit
  ///
  /// In en, this message translates to:
  /// **'You have too many pending requests'**
  String get studentFriendErrorPendingLimit;

  /// studentFriendErrorRateLimited
  ///
  /// In en, this message translates to:
  /// **'You\'re doing that too fast. Please wait about a minute and try again.'**
  String get studentFriendErrorRateLimited;

  /// Article placeholder for an image without alt text
  ///
  /// In en, this message translates to:
  /// **'[Image]'**
  String get studentW1ArticleImage;

  /// Article placeholder for an image with alt text
  ///
  /// In en, this message translates to:
  /// **'[Image: {alt}]'**
  String studentW1ArticleImageAlt(String alt);

  /// studentAiTitle
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get studentAiTitle;

  /// studentAiNewChat
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get studentAiNewChat;

  /// studentAiEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Ask the AI assistant about your lessons'**
  String get studentAiEmptyTitle;

  /// studentAiDisclaimer
  ///
  /// In en, this message translates to:
  /// **'Answers are AI-generated and may be inaccurate. Double-check important information.'**
  String get studentAiDisclaimer;

  /// studentAiInputHint
  ///
  /// In en, this message translates to:
  /// **'Type your question…'**
  String get studentAiInputHint;

  /// studentAiSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentAiSend;

  /// studentAiStop
  ///
  /// In en, this message translates to:
  /// **'Stop answering'**
  String get studentAiStop;

  /// studentAiThinking
  ///
  /// In en, this message translates to:
  /// **'Answering…'**
  String get studentAiThinking;

  /// studentAiStopped
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get studentAiStopped;

  /// studentAiRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get studentAiRetry;

  /// studentAiAskingAbout
  ///
  /// In en, this message translates to:
  /// **'Asking about: {title}'**
  String studentAiAskingAbout(String title);

  /// studentAiRemoveContext
  ///
  /// In en, this message translates to:
  /// **'Remove lesson context'**
  String get studentAiRemoveContext;

  /// studentAiRateLimited
  ///
  /// In en, this message translates to:
  /// **'You\'re sending too fast. Try again in {seconds, plural, =1{1 second} other{{seconds} seconds}}.'**
  String studentAiRateLimited(int seconds);

  /// studentAiRateLimitedNoTime
  ///
  /// In en, this message translates to:
  /// **'You\'re sending too fast. Please try again in a few minutes.'**
  String get studentAiRateLimitedNoTime;

  /// studentAiUnavailable
  ///
  /// In en, this message translates to:
  /// **'The AI assistant is temporarily unavailable. Please try again later.'**
  String get studentAiUnavailable;

  /// studentAiInterrupted
  ///
  /// In en, this message translates to:
  /// **'The answer was interrupted.'**
  String get studentAiInterrupted;

  /// studentAiInvalidMessage
  ///
  /// In en, this message translates to:
  /// **'Questions must be 1 to 4000 characters.'**
  String get studentAiInvalidMessage;

  /// studentAiCopyCode
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get studentAiCopyCode;

  /// studentAiCopied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get studentAiCopied;

  /// studentAiCode
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get studentAiCode;

  /// studentAiYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentAiYou;

  /// studentAiOpenLinkFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get studentAiOpenLinkFailed;

  /// studentFriendThisPerson
  ///
  /// In en, this message translates to:
  /// **'this person'**
  String get studentFriendThisPerson;

  /// studentMsgToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get studentMsgToday;

  /// studentMsgYesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get studentMsgYesterday;

  /// studentMsgEdited
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get studentMsgEdited;

  /// studentMsgSending
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get studentMsgSending;

  /// studentMsgSendFailed
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get studentMsgSendFailed;

  /// studentMsgComposerHint
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get studentMsgComposerHint;

  /// studentMsgSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentMsgSend;

  /// studentMsgTypingOne
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String studentMsgTypingOne(String name);

  /// studentMsgTypingMany
  ///
  /// In en, this message translates to:
  /// **'Several people are typing…'**
  String get studentMsgTypingMany;

  /// studentMsgTypingSomeone
  ///
  /// In en, this message translates to:
  /// **'Someone is typing…'**
  String get studentMsgTypingSomeone;

  /// studentMsgPinned
  ///
  /// In en, this message translates to:
  /// **'Pinned message'**
  String get studentMsgPinned;

  /// studentMsgEditing
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get studentMsgEditing;

  /// studentMsgCancelEdit
  ///
  /// In en, this message translates to:
  /// **'Cancel editing'**
  String get studentMsgCancelEdit;

  /// studentMsgAttachment
  ///
  /// In en, this message translates to:
  /// **'Sent an attachment'**
  String get studentMsgAttachment;

  /// studentMsgTitle
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get studentMsgTitle;

  /// studentMsgSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search conversations and messages'**
  String get studentMsgSearchHint;

  /// studentMsgEmpty
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get studentMsgEmpty;

  /// studentMsgNoMatch
  ///
  /// In en, this message translates to:
  /// **'No matching conversations'**
  String get studentMsgNoMatch;

  /// studentMsgSearchMessagesSection
  ///
  /// In en, this message translates to:
  /// **'Matching messages'**
  String get studentMsgSearchMessagesSection;

  /// studentMsgSearchConversationsSection
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get studentMsgSearchConversationsSection;

  /// studentMsgSearchNoResult
  ///
  /// In en, this message translates to:
  /// **'No messages found'**
  String get studentMsgSearchNoResult;

  /// studentMsgNoMessagesYet
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get studentMsgNoMessagesYet;

  /// studentMsgPreviewFallback
  ///
  /// In en, this message translates to:
  /// **'Open to view messages'**
  String get studentMsgPreviewFallback;

  /// studentMsgYou
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String studentMsgYou(String text);

  /// studentMsgPin
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get studentMsgPin;

  /// studentMsgUnpin
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get studentMsgUnpin;

  /// studentMsgMute
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get studentMsgMute;

  /// studentMsgUnmute
  ///
  /// In en, this message translates to:
  /// **'Unmute notifications'**
  String get studentMsgUnmute;

  /// studentMsgMuted
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get studentMsgMuted;

  /// studentMsgPinnedConversation
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get studentMsgPinnedConversation;

  /// studentMsgGroup
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get studentMsgGroup;

  /// studentMsgUnknownUser
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get studentMsgUnknownUser;

  /// studentMsgEdit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get studentMsgEdit;

  /// studentMsgDelete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get studentMsgDelete;

  /// studentMsgCopy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get studentMsgCopy;

  /// studentMsgCopied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get studentMsgCopied;

  /// studentMsgDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get studentMsgDeleteTitle;

  /// studentMsgDeleteMessage
  ///
  /// In en, this message translates to:
  /// **'This message will be removed for everyone.'**
  String get studentMsgDeleteMessage;

  /// studentMsgDiscard
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get studentMsgDiscard;

  /// studentMsgRetry
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get studentMsgRetry;

  /// studentMsgBlocked
  ///
  /// In en, this message translates to:
  /// **'You can\'t send messages in this conversation.'**
  String get studentMsgBlocked;

  /// studentMsgActionFailed
  ///
  /// In en, this message translates to:
  /// **'Action failed.'**
  String get studentMsgActionFailed;

  /// studentMsgNotFound
  ///
  /// In en, this message translates to:
  /// **'Conversation not found or you are no longer a member.'**
  String get studentMsgNotFound;

  /// studentMsgNotAllowed
  ///
  /// In en, this message translates to:
  /// **'You can only message teachers of your courses, linked parents, friends or admins.'**
  String get studentMsgNotAllowed;

  /// studentMsgOnline
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get studentMsgOnline;

  /// studentMsgMembers
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String studentMsgMembers(int count);

  /// studentMsgOpenFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the conversation.'**
  String get studentMsgOpenFailed;

  /// studentMsgUnreadBadge
  ///
  /// In en, this message translates to:
  /// **'Messages, {count} unread'**
  String studentMsgUnreadBadge(int count);

  /// studentMsgTooLong
  ///
  /// In en, this message translates to:
  /// **'Message is too long'**
  String get studentMsgTooLong;

  /// studentMsgMore
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get studentMsgMore;

  /// studentLiveTabChat
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get studentLiveTabChat;

  /// studentLiveTabWhiteboard
  ///
  /// In en, this message translates to:
  /// **'Whiteboard'**
  String get studentLiveTabWhiteboard;

  /// studentLiveTabParticipants
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get studentLiveTabParticipants;

  /// studentLiveChatEmpty
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hi to the class!'**
  String get studentLiveChatEmpty;

  /// studentLiveChatHint
  ///
  /// In en, this message translates to:
  /// **'Message the class…'**
  String get studentLiveChatHint;

  /// studentLiveChatSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentLiveChatSend;

  /// studentLiveChatLoadOlder
  ///
  /// In en, this message translates to:
  /// **'Load older messages'**
  String get studentLiveChatLoadOlder;

  /// studentLiveChatLoadError
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the chat.'**
  String get studentLiveChatLoadError;

  /// studentLiveChatPinned
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get studentLiveChatPinned;

  /// studentLiveChatYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentLiveChatYou;

  /// studentLiveChatUnknownSender
  ///
  /// In en, this message translates to:
  /// **'Class member'**
  String get studentLiveChatUnknownSender;

  /// studentLiveChatTooLong
  ///
  /// In en, this message translates to:
  /// **'Messages can be at most {max} characters.'**
  String studentLiveChatTooLong(int max);

  /// studentLiveChatRepeated
  ///
  /// In en, this message translates to:
  /// **'You just sent this message.'**
  String get studentLiveChatRepeated;

  /// studentLiveChatSending
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get studentLiveChatSending;

  /// studentLiveWhiteboardEmpty
  ///
  /// In en, this message translates to:
  /// **'The teacher hasn\'t drawn anything yet.'**
  String get studentLiveWhiteboardEmpty;

  /// studentLiveWhiteboardError
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the whiteboard.'**
  String get studentLiveWhiteboardError;

  /// studentLiveWhiteboardViewOnly
  ///
  /// In en, this message translates to:
  /// **'View only · Pinch to zoom'**
  String get studentLiveWhiteboardViewOnly;

  /// studentLiveWhiteboardLocked
  ///
  /// In en, this message translates to:
  /// **'The teacher has locked the board'**
  String get studentLiveWhiteboardLocked;

  /// studentLiveParticipantsTitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person in the room} other{{count} people in the room}}'**
  String studentLiveParticipantsTitle(int count);

  /// studentLiveParticipantYou
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String studentLiveParticipantYou(String name);

  /// studentLiveParticipantsRolesUnavailable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load roles. Showing names only.'**
  String get studentLiveParticipantsRolesUnavailable;

  /// studentLiveRoleTeacher
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get studentLiveRoleTeacher;

  /// studentLiveRoleAssistant
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get studentLiveRoleAssistant;

  /// studentLiveSpeakerOff
  ///
  /// In en, this message translates to:
  /// **'Mute speaker'**
  String get studentLiveSpeakerOff;

  /// studentLiveSpeakerOn
  ///
  /// In en, this message translates to:
  /// **'Unmute speaker'**
  String get studentLiveSpeakerOn;

  /// studentLiveOpenChat
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get studentLiveOpenChat;

  /// studentLiveCloseChat
  ///
  /// In en, this message translates to:
  /// **'Close chat'**
  String get studentLiveCloseChat;

  /// studentLiveEndedTitle
  ///
  /// In en, this message translates to:
  /// **'The class has ended'**
  String get studentLiveEndedTitle;

  /// studentLiveEndedBody
  ///
  /// In en, this message translates to:
  /// **'Thanks for joining. The teacher has ended this class.'**
  String get studentLiveEndedBody;

  /// studentLiveKickedTitle
  ///
  /// In en, this message translates to:
  /// **'You left the class'**
  String get studentLiveKickedTitle;

  /// studentLiveKickedConfirm
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get studentLiveKickedConfirm;

  /// studentFriendErrorCooldownAfter
  ///
  /// In en, this message translates to:
  /// **'You can\'t send this person a request right now. Try again in {time}'**
  String studentFriendErrorCooldownAfter(String time);

  /// studentFriendDurationSeconds
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String studentFriendDurationSeconds(int count);

  /// studentFriendDurationMinutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String studentFriendDurationMinutes(int count);

  /// studentFriendDurationHours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String studentFriendDurationHours(int count);

  /// studentFriendDurationDays
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String studentFriendDurationDays(int count);

  /// studentGroupsTitle
  ///
  /// In en, this message translates to:
  /// **'Study groups'**
  String get studentGroupsTitle;

  /// studentGroupTabDiscover
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get studentGroupTabDiscover;

  /// studentGroupTabMine
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get studentGroupTabMine;

  /// studentGroupMineJoined
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get studentGroupMineJoined;

  /// studentGroupMineOwned
  ///
  /// In en, this message translates to:
  /// **'Created by me'**
  String get studentGroupMineOwned;

  /// studentGroupSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search groups by name or description'**
  String get studentGroupSearchHint;

  /// studentGroupFilterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentGroupFilterAll;

  /// studentGroupPrivacyPublic
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get studentGroupPrivacyPublic;

  /// studentGroupPrivacyPrivate
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get studentGroupPrivacyPrivate;

  /// studentGroupPrivacySecret
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get studentGroupPrivacySecret;

  /// studentGroupPrivacyPublicHint
  ///
  /// In en, this message translates to:
  /// **'Anyone can join'**
  String get studentGroupPrivacyPublicHint;

  /// studentGroupPrivacyPrivateHint
  ///
  /// In en, this message translates to:
  /// **'Joining needs approval'**
  String get studentGroupPrivacyPrivateHint;

  /// studentGroupPrivacySecretHint
  ///
  /// In en, this message translates to:
  /// **'Only invited people can see this group'**
  String get studentGroupPrivacySecretHint;

  /// studentGroupTypeStudy
  ///
  /// In en, this message translates to:
  /// **'Study group'**
  String get studentGroupTypeStudy;

  /// studentGroupTypeClass
  ///
  /// In en, this message translates to:
  /// **'Class group'**
  String get studentGroupTypeClass;

  /// studentGroupTypeCourse
  ///
  /// In en, this message translates to:
  /// **'Course group'**
  String get studentGroupTypeCourse;

  /// studentGroupTypeCustom
  ///
  /// In en, this message translates to:
  /// **'Custom group'**
  String get studentGroupTypeCustom;

  /// studentGroupRoleOwner
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get studentGroupRoleOwner;

  /// studentGroupRoleAdmin
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get studentGroupRoleAdmin;

  /// studentGroupRoleModerator
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get studentGroupRoleModerator;

  /// studentGroupRoleMember
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get studentGroupRoleMember;

  /// studentGroupEmptyDiscover
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get studentGroupEmptyDiscover;

  /// studentGroupEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No matching groups'**
  String get studentGroupEmptyFiltered;

  /// studentGroupEmptyJoined
  ///
  /// In en, this message translates to:
  /// **'You have not joined any group'**
  String get studentGroupEmptyJoined;

  /// studentGroupEmptyOwned
  ///
  /// In en, this message translates to:
  /// **'You have not created any group'**
  String get studentGroupEmptyOwned;

  /// studentGroupFindGroups
  ///
  /// In en, this message translates to:
  /// **'Discover groups'**
  String get studentGroupFindGroups;

  /// studentGroupLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentGroupLoadMore;

  /// studentGroupLoadMoreFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load more.'**
  String get studentGroupLoadMoreFailed;

  /// studentGroupRefreshFailed
  ///
  /// In en, this message translates to:
  /// **'Could not refresh.'**
  String get studentGroupRefreshFailed;

  /// studentGroupNoDescription
  ///
  /// In en, this message translates to:
  /// **'This group has no description yet.'**
  String get studentGroupNoDescription;

  /// studentGroupAbout
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get studentGroupAbout;

  /// studentGroupJoin
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get studentGroupJoin;

  /// studentGroupRequestJoin
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get studentGroupRequestJoin;

  /// studentGroupRequested
  ///
  /// In en, this message translates to:
  /// **'Request sent, waiting for approval'**
  String get studentGroupRequested;

  /// studentGroupLeave
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get studentGroupLeave;

  /// studentGroupLeaveTitle
  ///
  /// In en, this message translates to:
  /// **'Leave group?'**
  String get studentGroupLeaveTitle;

  /// studentGroupOwnerNote
  ///
  /// In en, this message translates to:
  /// **'You are the owner. The owner cannot leave the group.'**
  String get studentGroupOwnerNote;

  /// studentGroupFullNote
  ///
  /// In en, this message translates to:
  /// **'This group is full'**
  String get studentGroupFullNote;

  /// studentGroupRequestTitle
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get studentGroupRequestTitle;

  /// studentGroupRequestMessageHint
  ///
  /// In en, this message translates to:
  /// **'Message to the group admins (optional)'**
  String get studentGroupRequestMessageHint;

  /// studentGroupRequestSend
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get studentGroupRequestSend;

  /// studentGroupJoinedToast
  ///
  /// In en, this message translates to:
  /// **'You joined the group'**
  String get studentGroupJoinedToast;

  /// studentGroupRequestedToast
  ///
  /// In en, this message translates to:
  /// **'Join request sent'**
  String get studentGroupRequestedToast;

  /// studentGroupLeftToast
  ///
  /// In en, this message translates to:
  /// **'You left the group'**
  String get studentGroupLeftToast;

  /// studentGroupChat
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get studentGroupChat;

  /// studentGroupMembers
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get studentGroupMembers;

  /// studentGroupViewMembers
  ///
  /// In en, this message translates to:
  /// **'View members'**
  String get studentGroupViewMembers;

  /// studentGroupMembersHidden
  ///
  /// In en, this message translates to:
  /// **'Only members can see the member list of a private group.'**
  String get studentGroupMembersHidden;

  /// studentGroupMembersEmpty
  ///
  /// In en, this message translates to:
  /// **'This group has no members'**
  String get studentGroupMembersEmpty;

  /// studentGroupAnonymousMember
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentGroupAnonymousMember;

  /// studentGroupRequests
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get studentGroupRequests;

  /// studentGroupRequestsEmpty
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get studentGroupRequestsEmpty;

  /// studentGroupApprove
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get studentGroupApprove;

  /// studentGroupReject
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get studentGroupReject;

  /// studentGroupApproveTitle
  ///
  /// In en, this message translates to:
  /// **'Approve request?'**
  String get studentGroupApproveTitle;

  /// studentGroupRejectTitle
  ///
  /// In en, this message translates to:
  /// **'Reject request?'**
  String get studentGroupRejectTitle;

  /// studentGroupRejectReasonHint
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get studentGroupRejectReasonHint;

  /// studentGroupRemove
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get studentGroupRemove;

  /// studentGroupRemoveTitle
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get studentGroupRemoveTitle;

  /// studentGroupBan
  ///
  /// In en, this message translates to:
  /// **'Ban from group'**
  String get studentGroupBan;

  /// studentGroupBanTitle
  ///
  /// In en, this message translates to:
  /// **'Ban member?'**
  String get studentGroupBanTitle;

  /// studentGroupMemberActions
  ///
  /// In en, this message translates to:
  /// **'Member actions'**
  String get studentGroupMemberActions;

  /// studentGroupApprovedToast
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get studentGroupApprovedToast;

  /// studentGroupRejectedToast
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get studentGroupRejectedToast;

  /// studentGroupRemovedToast
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get studentGroupRemovedToast;

  /// studentGroupBannedToast
  ///
  /// In en, this message translates to:
  /// **'Member banned'**
  String get studentGroupBannedToast;

  /// studentGroupNotFound
  ///
  /// In en, this message translates to:
  /// **'This group does not exist or you cannot view it.'**
  String get studentGroupNotFound;

  /// studentGroupErrorForbidden
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get studentGroupErrorForbidden;

  /// studentGroupErrorNotMember
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this group.'**
  String get studentGroupErrorNotMember;

  /// studentGroupErrorAlreadyMember
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this group.'**
  String get studentGroupErrorAlreadyMember;

  /// studentGroupErrorBanned
  ///
  /// In en, this message translates to:
  /// **'You are banned from this group.'**
  String get studentGroupErrorBanned;

  /// studentGroupErrorFull
  ///
  /// In en, this message translates to:
  /// **'This group is full.'**
  String get studentGroupErrorFull;

  /// studentGroupErrorRequestExists
  ///
  /// In en, this message translates to:
  /// **'You already sent a join request. It is waiting for approval.'**
  String get studentGroupErrorRequestExists;

  /// studentGroupErrorOwnerLeave
  ///
  /// In en, this message translates to:
  /// **'The owner cannot leave the group.'**
  String get studentGroupErrorOwnerLeave;

  /// studentGroupErrorRequestGone
  ///
  /// In en, this message translates to:
  /// **'This request has already been handled.'**
  String get studentGroupErrorRequestGone;

  /// studentGroupErrorMemberGone
  ///
  /// In en, this message translates to:
  /// **'This person is no longer in the group.'**
  String get studentGroupErrorMemberGone;

  /// studentGroupErrorOwnerTarget
  ///
  /// In en, this message translates to:
  /// **'You cannot do this to the group owner.'**
  String get studentGroupErrorOwnerTarget;

  /// studentGroupMemberCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String studentGroupMemberCount(int count);

  /// studentGroupMemberCountMax
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} members'**
  String studentGroupMemberCountMax(int count, int max);

  /// studentGroupLeaveMessage
  ///
  /// In en, this message translates to:
  /// **'You will no longer see messages and activity of \"{name}\".'**
  String studentGroupLeaveMessage(String name);

  /// studentGroupYourRole
  ///
  /// In en, this message translates to:
  /// **'Your role: {role}'**
  String studentGroupYourRole(String role);

  /// studentGroupApproveMessage
  ///
  /// In en, this message translates to:
  /// **'{name} will become a member of the group.'**
  String studentGroupApproveMessage(String name);

  /// studentGroupRejectMessage
  ///
  /// In en, this message translates to:
  /// **'The request from {name} will be rejected.'**
  String studentGroupRejectMessage(String name);

  /// studentGroupRemoveMessage
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from the group and its chat.'**
  String studentGroupRemoveMessage(String name);

  /// studentGroupBanMessage
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed and cannot join again.'**
  String studentGroupBanMessage(String name);

  /// studentGroupPrivacyLabel
  ///
  /// In en, this message translates to:
  /// **'Privacy: {privacy}'**
  String studentGroupPrivacyLabel(String privacy);

  /// studentLiveWhiteboardFit
  ///
  /// In en, this message translates to:
  /// **'Fit board to screen'**
  String get studentLiveWhiteboardFit;

  /// studentMsgEditTargetDeleted
  ///
  /// In en, this message translates to:
  /// **'The message you were editing was deleted.'**
  String get studentMsgEditTargetDeleted;

  /// studentLiveFullscreen
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get studentLiveFullscreen;

  /// studentLiveExitFullscreen
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get studentLiveExitFullscreen;

  /// studentLiveWhiteboardFullscreen
  ///
  /// In en, this message translates to:
  /// **'Open whiteboard full screen'**
  String get studentLiveWhiteboardFullscreen;

  /// studentLiveCloseWhiteboard
  ///
  /// In en, this message translates to:
  /// **'Close whiteboard'**
  String get studentLiveCloseWhiteboard;

  /// studentLiveMicTurnOn
  ///
  /// In en, this message translates to:
  /// **'Turn on microphone'**
  String get studentLiveMicTurnOn;

  /// studentLiveMicTurnOff
  ///
  /// In en, this message translates to:
  /// **'Turn off microphone'**
  String get studentLiveMicTurnOff;

  /// studentLiveCameraTurnOn
  ///
  /// In en, this message translates to:
  /// **'Turn on camera'**
  String get studentLiveCameraTurnOn;

  /// studentLiveCameraTurnOff
  ///
  /// In en, this message translates to:
  /// **'Turn off camera'**
  String get studentLiveCameraTurnOff;

  /// studentLivePublishGranted
  ///
  /// In en, this message translates to:
  /// **'The teacher allowed you to speak. You can turn on your microphone.'**
  String get studentLivePublishGranted;

  /// studentLivePublishRevoked
  ///
  /// In en, this message translates to:
  /// **'The teacher turned off your permission to broadcast.'**
  String get studentLivePublishRevoked;

  /// studentLivePublishOsDenied
  ///
  /// In en, this message translates to:
  /// **'The app has no microphone/camera permission. Open Settings to allow it.'**
  String get studentLivePublishOsDenied;

  /// studentLivePublishFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t turn on the device. Please try again.'**
  String get studentLivePublishFailed;

  /// studentLiveSelfPreview
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentLiveSelfPreview;

  /// studentFriendRequestsBadge
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend request} other{{count} friend requests}}'**
  String studentFriendRequestsBadge(int count);

  /// studentGroupCreate
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get studentGroupCreate;

  /// studentGroupCreateTitle
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get studentGroupCreateTitle;

  /// studentGroupEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get studentGroupEditTitle;

  /// studentGroupEdit
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get studentGroupEdit;

  /// studentGroupSave
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get studentGroupSave;

  /// studentGroupFieldName
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get studentGroupFieldName;

  /// studentGroupFieldDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get studentGroupFieldDescription;

  /// studentGroupFieldPrivacy
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get studentGroupFieldPrivacy;

  /// studentGroupFieldType
  ///
  /// In en, this message translates to:
  /// **'Group type'**
  String get studentGroupFieldType;

  /// studentGroupFieldMaxMembers
  ///
  /// In en, this message translates to:
  /// **'Maximum members'**
  String get studentGroupFieldMaxMembers;

  /// studentGroupCreatedToast
  ///
  /// In en, this message translates to:
  /// **'Group created'**
  String get studentGroupCreatedToast;

  /// studentGroupUpdatedToast
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get studentGroupUpdatedToast;

  /// studentGroupDelete
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get studentGroupDelete;

  /// studentGroupDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete group?'**
  String get studentGroupDeleteTitle;

  /// studentGroupDeleteMessage
  ///
  /// In en, this message translates to:
  /// **'All members and the group chat will be deleted permanently. This cannot be undone.'**
  String get studentGroupDeleteMessage;

  /// studentGroupDeleteContinue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studentGroupDeleteContinue;

  /// studentGroupDeleteConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get studentGroupDeleteConfirmTitle;

  /// studentGroupDeletedToast
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get studentGroupDeletedToast;

  /// studentGroupAdminMenu
  ///
  /// In en, this message translates to:
  /// **'Manage group'**
  String get studentGroupAdminMenu;

  /// studentGroupInvite
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get studentGroupInvite;

  /// studentGroupInviteSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search your friends'**
  String get studentGroupInviteSearchHint;

  /// studentGroupInviteEmpty
  ///
  /// In en, this message translates to:
  /// **'You have no friends to invite yet'**
  String get studentGroupInviteEmpty;

  /// studentGroupInviteEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No matching friends'**
  String get studentGroupInviteEmptyFiltered;

  /// studentGroupInviteResultTitle
  ///
  /// In en, this message translates to:
  /// **'Invite result'**
  String get studentGroupInviteResultTitle;

  /// studentGroupInviteDone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get studentGroupInviteDone;

  /// studentGroupRejectAlreadyMember
  ///
  /// In en, this message translates to:
  /// **'already in the group'**
  String get studentGroupRejectAlreadyMember;

  /// studentGroupRejectBanned
  ///
  /// In en, this message translates to:
  /// **'is banned from the group'**
  String get studentGroupRejectBanned;

  /// studentGroupRejectFull
  ///
  /// In en, this message translates to:
  /// **'group is full'**
  String get studentGroupRejectFull;

  /// studentGroupRejectNotAllowed
  ///
  /// In en, this message translates to:
  /// **'no valid relationship to invite'**
  String get studentGroupRejectNotAllowed;

  /// studentGroupRejectUnknown
  ///
  /// In en, this message translates to:
  /// **'could not be invited'**
  String get studentGroupRejectUnknown;

  /// studentGroupChangeRole
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get studentGroupChangeRole;

  /// studentGroupChangeRoleTitle
  ///
  /// In en, this message translates to:
  /// **'Choose a role'**
  String get studentGroupChangeRoleTitle;

  /// studentGroupRoleChangedToast
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get studentGroupRoleChangedToast;

  /// studentGroupBanned
  ///
  /// In en, this message translates to:
  /// **'Banned members'**
  String get studentGroupBanned;

  /// studentGroupBannedEmpty
  ///
  /// In en, this message translates to:
  /// **'No banned members'**
  String get studentGroupBannedEmpty;

  /// studentGroupUnban
  ///
  /// In en, this message translates to:
  /// **'Unban'**
  String get studentGroupUnban;

  /// studentGroupUnbanTitle
  ///
  /// In en, this message translates to:
  /// **'Unban member?'**
  String get studentGroupUnbanTitle;

  /// studentGroupUnbannedToast
  ///
  /// In en, this message translates to:
  /// **'Member unbanned'**
  String get studentGroupUnbannedToast;

  /// studentGroupErrorValidation
  ///
  /// In en, this message translates to:
  /// **'Some information is invalid. Please check again.'**
  String get studentGroupErrorValidation;

  /// studentGroupErrorInviteNotAllowed
  ///
  /// In en, this message translates to:
  /// **'You can only invite people you have a valid relationship with.'**
  String get studentGroupErrorInviteNotAllowed;

  /// studentGroupNameError
  ///
  /// In en, this message translates to:
  /// **'Name must be {min}–{max} characters'**
  String studentGroupNameError(int min, int max);

  /// studentGroupMaxMembersError
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String studentGroupMaxMembersError(int min, int max);

  /// studentGroupMaxMembersBelowCount
  ///
  /// In en, this message translates to:
  /// **'The group already has {count, plural, =1{1 member} other{{count} members}}'**
  String studentGroupMaxMembersBelowCount(int count);

  /// studentGroupDeleteTypeName
  ///
  /// In en, this message translates to:
  /// **'Type \"{name}\" to delete'**
  String studentGroupDeleteTypeName(String name);

  /// studentGroupInviteSend
  ///
  /// In en, this message translates to:
  /// **'Invite ({count})'**
  String studentGroupInviteSend(int count);

  /// studentGroupInviteLimit
  ///
  /// In en, this message translates to:
  /// **'Up to {max} people per invite'**
  String studentGroupInviteLimit(int max);

  /// studentGroupInvitedCount
  ///
  /// In en, this message translates to:
  /// **'Added {count} to the group'**
  String studentGroupInvitedCount(int count);

  /// studentGroupInviteRejectedLine
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String studentGroupInviteRejectedLine(String name, String reason);

  /// studentGroupUnbanMessage
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to join again.'**
  String studentGroupUnbanMessage(String name);

  /// parentP3StudyMinutesTitle
  ///
  /// In en, this message translates to:
  /// **'Study time (minutes)'**
  String get parentP3StudyMinutesTitle;

  /// parentP3FocusScoreTitle
  ///
  /// In en, this message translates to:
  /// **'Focus score (0–100)'**
  String get parentP3FocusScoreTitle;

  /// parentP3TotalMinutes
  ///
  /// In en, this message translates to:
  /// **'Total study time'**
  String get parentP3TotalMinutes;

  /// parentP3AverageFocus
  ///
  /// In en, this message translates to:
  /// **'Avg. focus score'**
  String get parentP3AverageFocus;

  /// parentP3MinutesValue
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String parentP3MinutesValue(int minutes);

  /// parentP3HoursMinutesValue
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String parentP3HoursMinutesValue(int hours, int minutes);

  /// parentP3NoData
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get parentP3NoData;

  /// parentP3NoFocusDataHint
  ///
  /// In en, this message translates to:
  /// **'Data appears once your child studies video lessons on the platform.'**
  String get parentP3NoFocusDataHint;

  /// parentP3NoFocusScore
  ///
  /// In en, this message translates to:
  /// **'No study session in this period was long enough to compute focus.'**
  String get parentP3NoFocusScore;

  /// parentP3FocusNote
  ///
  /// In en, this message translates to:
  /// **'The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).'**
  String get parentP3FocusNote;

  /// parentP3Unavailable
  ///
  /// In en, this message translates to:
  /// **'This feature is temporarily unavailable. Please try again later.'**
  String get parentP3Unavailable;

  /// parentP3RateLimited
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again in a few seconds.'**
  String get parentP3RateLimited;

  /// parentP3StaleData
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing previous data.'**
  String get parentP3StaleData;

  /// parentP3NoScore
  ///
  /// In en, this message translates to:
  /// **'No score'**
  String get parentP3NoScore;

  /// parentP3PeriodLabel
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get parentP3PeriodLabel;

  /// parentP3AiReportRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get parentP3AiReportRefresh;

  /// parentP3AiReportGenerating
  ///
  /// In en, this message translates to:
  /// **'Preparing the report…'**
  String get parentP3AiReportGenerating;

  /// parentP3AiReportUnavailable
  ///
  /// In en, this message translates to:
  /// **'No report for this period yet. It is created once your child has enough learning data.'**
  String get parentP3AiReportUnavailable;

  /// parentP3AiReportUpdatedAt
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String parentP3AiReportUpdatedAt(String time);

  /// parentP3AiReportSourceRule
  ///
  /// In en, this message translates to:
  /// **'Generated automatically by fixed rules from your child\'s scores, attendance and study time. Not written by a teacher.'**
  String get parentP3AiReportSourceRule;

  /// parentP3AiReportSourceOther
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String parentP3AiReportSourceOther(String source);

  /// parentP3RiskLow
  ///
  /// In en, this message translates to:
  /// **'Drop-off risk: low'**
  String get parentP3RiskLow;

  /// parentP3RiskMedium
  ///
  /// In en, this message translates to:
  /// **'Drop-off risk: medium'**
  String get parentP3RiskMedium;

  /// parentP3RiskHigh
  ///
  /// In en, this message translates to:
  /// **'Drop-off risk: high'**
  String get parentP3RiskHigh;

  /// parentP3MetricAttendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentP3MetricAttendance;

  /// parentP3MetricAttitude
  ///
  /// In en, this message translates to:
  /// **'Learning attitude'**
  String get parentP3MetricAttitude;

  /// parentP3MetricFocus
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get parentP3MetricFocus;

  /// parentP3MetricProgress
  ///
  /// In en, this message translates to:
  /// **'Progress vs. goal'**
  String get parentP3MetricProgress;

  /// parentP3FocusOutOf100
  ///
  /// In en, this message translates to:
  /// **'{value}/100'**
  String parentP3FocusOutOf100(String value);

  /// Parent schedule weekly timetable section title
  ///
  /// In en, this message translates to:
  /// **'Weekly timetable'**
  String get parentP1TimetableTitle;

  /// Timetable empty
  ///
  /// In en, this message translates to:
  /// **'No timetable data yet'**
  String get parentP1TimetableEmpty;

  /// Timetable 403
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view this child\'s schedule'**
  String get parentP1TimetableDenied;

  /// Timetable load failure
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the timetable'**
  String get parentP1TimetableLoadFailed;

  /// Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get parentP1TimetableRetry;

  /// Room label
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String parentP1TimetableRoom(String room);

  /// Effective until
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String parentP1TimetableUntil(String date);

  /// Effective from
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String parentP1TimetableFrom(String date);

  /// parentP4HeaderTitle
  ///
  /// In en, this message translates to:
  /// **'Tuition'**
  String get parentP4HeaderTitle;

  /// parentP4EmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No orders with this status.'**
  String get parentP4EmptyFiltered;

  /// parentP4StatePending
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get parentP4StatePending;

  /// parentP4StateSuccess
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get parentP4StateSuccess;

  /// parentP4StateFailed
  ///
  /// In en, this message translates to:
  /// **'Unsuccessful'**
  String get parentP4StateFailed;

  /// parentP4StateUnknown
  ///
  /// In en, this message translates to:
  /// **'Reconciling'**
  String get parentP4StateUnknown;

  /// parentP4StatusPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get parentP4StatusPending;

  /// parentP4StatusProcessing
  ///
  /// In en, this message translates to:
  /// **'Awaiting transfer'**
  String get parentP4StatusProcessing;

  /// parentP4StatusCompleted
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get parentP4StatusCompleted;

  /// parentP4StatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentP4StatusCancelled;

  /// parentP4StatusRefunded
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get parentP4StatusRefunded;

  /// parentP4StatusExpired
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get parentP4StatusExpired;

  /// parentP4StatusUnknown
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get parentP4StatusUnknown;

  /// parentP4FilterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get parentP4FilterAll;

  /// parentP4OrderDetail
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get parentP4OrderDetail;

  /// parentP4Class
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get parentP4Class;

  /// parentP4Subtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get parentP4Subtotal;

  /// parentP4Discount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get parentP4Discount;

  /// parentP4Total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get parentP4Total;

  /// parentP4PaidAt
  ///
  /// In en, this message translates to:
  /// **'Paid at'**
  String get parentP4PaidAt;

  /// parentP4BankUnavailable
  ///
  /// In en, this message translates to:
  /// **'Could not reach the bank. Please check again later.'**
  String get parentP4BankUnavailable;

  /// parentP4StaleDetail
  ///
  /// In en, this message translates to:
  /// **'Could not refresh the order; showing loaded data.'**
  String get parentP4StaleDetail;

  /// parentP4OrderNotFound
  ///
  /// In en, this message translates to:
  /// **'This order was not found.'**
  String get parentP4OrderNotFound;

  /// parentP4NoData
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get parentP4NoData;

  /// parentP4OrderNumber
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String parentP4OrderNumber(String number);

  /// parentP2AttendancePresent
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get parentP2AttendancePresent;

  /// parentP2AttendanceLate
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get parentP2AttendanceLate;

  /// parentP2AttendanceAbsent
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get parentP2AttendanceAbsent;

  /// parentP2AttendanceExcused
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get parentP2AttendanceExcused;

  /// parentP2AttendanceUnknown
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get parentP2AttendanceUnknown;

  /// parentP2AttendanceLateMinutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min late'**
  String parentP2AttendanceLateMinutes(int minutes);

  /// parentP2AttendanceCheckIn
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String parentP2AttendanceCheckIn(String time);

  /// parentP2SessionNumber
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String parentP2SessionNumber(int number);

  /// parentP2AttendanceEmpty
  ///
  /// In en, this message translates to:
  /// **'No attendance data yet.'**
  String get parentP2AttendanceEmpty;

  /// parentP2NoData
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get parentP2NoData;

  /// parentP2LoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get parentP2LoadMore;

  /// parentP2UnknownClass
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get parentP2UnknownClass;

  /// parentP2ErrorNoPermission
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view this for your child.'**
  String get parentP2ErrorNoPermission;

  /// parentP2ErrorNotLinked
  ///
  /// In en, this message translates to:
  /// **'The link with this child is inactive or was removed.'**
  String get parentP2ErrorNotLinked;

  /// parentP2ErrorLoad
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data. Please try again.'**
  String get parentP2ErrorLoad;

  /// No description provided for @parentP2ErrorClassArchived.
  ///
  /// In en, this message translates to:
  /// **'This class is archived, absence requests are closed.'**
  String get parentP2ErrorClassArchived;

  /// parentP2ErrorSessionCancelled
  ///
  /// In en, this message translates to:
  /// **'This session was cancelled, no request needed.'**
  String get parentP2ErrorSessionCancelled;

  /// parentP2ErrorDuplicate
  ///
  /// In en, this message translates to:
  /// **'A pending request already exists for this session.'**
  String get parentP2ErrorDuplicate;

  /// parentP2ErrorAlreadyApproved
  ///
  /// In en, this message translates to:
  /// **'The teacher already approved an absence for this session.'**
  String get parentP2ErrorAlreadyApproved;

  /// parentP2ErrorSessionStarted
  ///
  /// In en, this message translates to:
  /// **'This session has already started. Requests must be sent before it begins.'**
  String get parentP2ErrorSessionStarted;

  /// parentP2ErrorNotRequester
  ///
  /// In en, this message translates to:
  /// **'Your child sent this request, so only they can cancel it. The class teacher will review it.'**
  String get parentP2ErrorNotRequester;

  /// parentP2ErrorConfirmRequired
  ///
  /// In en, this message translates to:
  /// **'Your child has missed several sessions. Please confirm before sending, then try again.'**
  String get parentP2ErrorConfirmRequired;

  /// parentAbsenceFiledByChild
  ///
  /// In en, this message translates to:
  /// **'Sent by your child'**
  String get parentAbsenceFiledByChild;

  /// parentP2ErrorNotPending
  ///
  /// In en, this message translates to:
  /// **'This request was already processed and can\'t be cancelled.'**
  String get parentP2ErrorNotPending;

  /// parentP2ErrorSessionNotFound
  ///
  /// In en, this message translates to:
  /// **'This session wasn\'t found for your child.'**
  String get parentP2ErrorSessionNotFound;

  /// parentP2ErrorRequestNotFound
  ///
  /// In en, this message translates to:
  /// **'Absence request not found.'**
  String get parentP2ErrorRequestNotFound;

  /// parentP2ErrorValidation
  ///
  /// In en, this message translates to:
  /// **'Some information is invalid, please check again.'**
  String get parentP2ErrorValidation;

  /// parentP2ErrorSubmit
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the request, please try again.'**
  String get parentP2ErrorSubmit;

  /// parentP2ErrorCancel
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel the request, please try again.'**
  String get parentP2ErrorCancel;

  /// parentP2AbsenceFilterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get parentP2AbsenceFilterAll;

  /// parentP2AbsencePending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get parentP2AbsencePending;

  /// parentP2AbsenceApproved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get parentP2AbsenceApproved;

  /// parentP2AbsenceRejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get parentP2AbsenceRejected;

  /// parentP2AbsenceCancelledStatus
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentP2AbsenceCancelledStatus;

  /// parentP2AbsenceUnknownStatus
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get parentP2AbsenceUnknownStatus;

  /// parentP2AbsenceEmpty
  ///
  /// In en, this message translates to:
  /// **'No absence requests yet.'**
  String get parentP2AbsenceEmpty;

  /// parentP2AbsenceEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No requests with this status.'**
  String get parentP2AbsenceEmptyFiltered;

  /// parentP2AbsenceReason
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String parentP2AbsenceReason(String reason);

  /// parentP2AbsenceReviewNote
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s note: {note}'**
  String parentP2AbsenceReviewNote(String note);

  /// parentP2AbsenceSentAt
  ///
  /// In en, this message translates to:
  /// **'Sent at {time}'**
  String parentP2AbsenceSentAt(String time);

  /// parentP2AbsenceCancelAction
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get parentP2AbsenceCancelAction;

  /// parentP2AbsenceCancelConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get parentP2AbsenceCancelConfirmTitle;

  /// parentP2AbsenceCancelConfirmBody
  ///
  /// In en, this message translates to:
  /// **'The teacher won\'t review this request anymore. You can send a new one later.'**
  String get parentP2AbsenceCancelConfirmBody;

  /// parentP2AbsenceKeep
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get parentP2AbsenceKeep;

  /// parentP2AbsenceCancelledNotice
  ///
  /// In en, this message translates to:
  /// **'Absence request cancelled.'**
  String get parentP2AbsenceCancelledNotice;

  /// parentP2AbsenceCreatedNotice
  ///
  /// In en, this message translates to:
  /// **'Absence request sent.'**
  String get parentP2AbsenceCreatedNotice;

  /// parentP2FormSessionLabel
  ///
  /// In en, this message translates to:
  /// **'Choose a session'**
  String get parentP2FormSessionLabel;

  /// parentP2FormNoSessions
  ///
  /// In en, this message translates to:
  /// **'Your child has no upcoming sessions to request absence for.'**
  String get parentP2FormNoSessions;

  /// parentP2FormSessionRequested
  ///
  /// In en, this message translates to:
  /// **'Already requested'**
  String get parentP2FormSessionRequested;

  /// parentP2FormReasonLabel
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get parentP2FormReasonLabel;

  /// parentP2FormReasonHint
  ///
  /// In en, this message translates to:
  /// **'E.g. My child has a fever and will miss this session.'**
  String get parentP2FormReasonHint;

  /// parentP2FormReasonRequired
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason.'**
  String get parentP2FormReasonRequired;

  /// parentP2FormReasonTooLong
  ///
  /// In en, this message translates to:
  /// **'Reason must be at most {max} characters.'**
  String parentP2FormReasonTooLong(int max);

  /// parentP2FormSessionRequired
  ///
  /// In en, this message translates to:
  /// **'Please choose a session.'**
  String get parentP2FormSessionRequired;

  /// parentP2FormSubmit
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get parentP2FormSubmit;

  /// parentP2FormHelper
  ///
  /// In en, this message translates to:
  /// **'Cancelled sessions and sessions with a request can\'t be chosen. The class teacher will review it.'**
  String get parentP2FormHelper;

  /// parentP5MessageTeacher
  ///
  /// In en, this message translates to:
  /// **'Message a teacher'**
  String get parentP5MessageTeacher;

  /// parentP5TeacherContactsTitle
  ///
  /// In en, this message translates to:
  /// **'Your children\'s teachers'**
  String get parentP5TeacherContactsTitle;

  /// parentP5TeacherContactsNoCourses
  ///
  /// In en, this message translates to:
  /// **'Your children have no courses yet, so there is no teacher to message.'**
  String get parentP5TeacherContactsNoCourses;

  /// parentP5TeacherContactsMissingInstructor
  ///
  /// In en, this message translates to:
  /// **'Your children\'s courses have no teacher information yet.'**
  String get parentP5TeacherContactsMissingInstructor;

  /// parentP5TeacherContactsLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load the teacher list.'**
  String get parentP5TeacherContactsLoadFailed;

  /// parentP5TeacherFallbackName
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get parentP5TeacherFallbackName;

  /// parentP5TeacherContext
  ///
  /// In en, this message translates to:
  /// **'{course} (child: {child})'**
  String parentP5TeacherContext(String course, String child);

  /// parentP5Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get parentP5Retry;

  /// parentP5InvitationsTitle
  ///
  /// In en, this message translates to:
  /// **'Invitations from your children'**
  String get parentP5InvitationsTitle;

  /// parentP5InvitationInvitesYou
  ///
  /// In en, this message translates to:
  /// **'invites you to be their {relationship}'**
  String parentP5InvitationInvitesYou(String relationship);

  /// parentP5InvitationUnknownChild
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get parentP5InvitationUnknownChild;

  /// parentP5InvitationAccept
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get parentP5InvitationAccept;

  /// parentP5InvitationReject
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get parentP5InvitationReject;

  /// parentP5InvitationRejectTitle
  ///
  /// In en, this message translates to:
  /// **'Decline invitation?'**
  String get parentP5InvitationRejectTitle;

  /// parentP5InvitationRejectContent
  ///
  /// In en, this message translates to:
  /// **'Decline the invitation from {name}? They can invite you again later.'**
  String parentP5InvitationRejectContent(String name);

  /// parentP5InvitationAccepted
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted. Your child is now linked.'**
  String get parentP5InvitationAccepted;

  /// parentP5InvitationRejected
  ///
  /// In en, this message translates to:
  /// **'Invitation declined.'**
  String get parentP5InvitationRejected;

  /// parentP5InvitationRespondFailed
  ///
  /// In en, this message translates to:
  /// **'Could not respond to the invitation. Please try again.'**
  String get parentP5InvitationRespondFailed;

  /// parentP5InvitationsLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load invitations from your children.'**
  String get parentP5InvitationsLoadFailed;

  /// parentP5InvitationExpired
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get parentP5InvitationExpired;

  /// parentP5InvitationExpiresInDays
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String parentP5InvitationExpiresInDays(int count);

  /// Home upcoming session happening now
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get parentP1ScheduleOngoing;

  /// parentP5MsgNotAllowed
  ///
  /// In en, this message translates to:
  /// **'You can\'t message this teacher. Check that your child is still linked and that teacher contact is allowed for the link.'**
  String get parentP5MsgNotAllowed;

  /// parentP5InvitationExpiresInHours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour left} other{{count} hours left}}'**
  String parentP5InvitationExpiresInHours(int count);

  /// parentP2StaleData
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh, data may be out of date.'**
  String get parentP2StaleData;

  /// parentP2SessionPast
  ///
  /// In en, this message translates to:
  /// **'Already held'**
  String get parentP2SessionPast;

  /// parentP4LoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get parentP4LoadMore;

  /// parentP4Tax
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get parentP4Tax;

  /// Insight metric denied grades
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view grades'**
  String get parentP1InsightGradesDenied;

  /// Insight metric denied attendance
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view attendance'**
  String get parentP1InsightAttendanceDenied;

  /// Schedule room
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String parentP1ScheduleRoom(String room);

  /// Offline session
  ///
  /// In en, this message translates to:
  /// **'On campus'**
  String get parentP1ScheduleAtCampus;

  /// Online session
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get parentP1ScheduleOnline;

  /// Upcoming load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the schedule right now'**
  String get parentP1UpcomingLoadFailed;

  /// Timetable livestream sub-section
  ///
  /// In en, this message translates to:
  /// **'Upcoming online sessions'**
  String get parentP1TimetableLiveTitle;

  /// Timetable 403 not linked
  ///
  /// In en, this message translates to:
  /// **'This child isn\'t linked or the link isn\'t active yet'**
  String get parentP1TimetableNotLinked;

  /// teacherErrorTimeout
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Check saved data before trying again.'**
  String get teacherErrorTimeout;

  /// teacherErrorSessionExpired
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get teacherErrorSessionExpired;

  /// teacherErrorForbidden
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get teacherErrorForbidden;

  /// teacherErrorNotFound
  ///
  /// In en, this message translates to:
  /// **'This content is no longer available or you don\'t have access.'**
  String get teacherErrorNotFound;

  /// teacherErrorConflict
  ///
  /// In en, this message translates to:
  /// **'The status has changed. Reload the data before continuing.'**
  String get teacherErrorConflict;

  /// teacherErrorServerUnavailable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the server. Please try again.'**
  String get teacherErrorServerUnavailable;

  /// teacherErrorGeneric
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the action. Please try again.'**
  String get teacherErrorGeneric;

  /// teacherErrorWorkplaceInactiveMember
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer an active member of the selected workplace. Choose a workplace again or sign in again.'**
  String get teacherErrorWorkplaceInactiveMember;

  /// teacherErrorWorkplaceUnavailable
  ///
  /// In en, this message translates to:
  /// **'This workplace is no longer available.'**
  String get teacherErrorWorkplaceUnavailable;

  /// teacherErrorNoNewSession
  ///
  /// In en, this message translates to:
  /// **'No new session was received. Please sign in again.'**
  String get teacherErrorNoNewSession;

  /// teacherErrorVideoMismatch
  ///
  /// In en, this message translates to:
  /// **'Select the exact original video again (name and size must match).'**
  String get teacherErrorVideoMismatch;

  /// teacherErrorUploadSessionInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid video upload session.'**
  String get teacherErrorUploadSessionInvalid;

  /// teacherErrorStorageUrlInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid storage address.'**
  String get teacherErrorStorageUrlInvalid;

  /// teacherErrorChunkUnconfirmed
  ///
  /// In en, this message translates to:
  /// **'The storage server hasn\'t confirmed this part of the video. You can resume this session.'**
  String get teacherErrorChunkUnconfirmed;

  /// teacherCoursePriceInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid, non-negative amount'**
  String get teacherCoursePriceInvalid;

  /// teacherCourseDiscountInvalid
  ///
  /// In en, this message translates to:
  /// **'The discount price must be greater than 0 and less than the original price'**
  String get teacherCourseDiscountInvalid;

  /// teacherCourseStatusDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherCourseStatusDraft;

  /// teacherCourseStatusPendingReview
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get teacherCourseStatusPendingReview;

  /// teacherCourseStatusPublished
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get teacherCourseStatusPublished;

  /// teacherCourseStatusRejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherCourseStatusRejected;

  /// teacherCourseStatusArchived
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get teacherCourseStatusArchived;

  /// teacherWithdrawOpenRequest
  ///
  /// In en, this message translates to:
  /// **'A request is being processed. Check your history.'**
  String get teacherWithdrawOpenRequest;

  /// teacherWithdrawBankIncomplete
  ///
  /// In en, this message translates to:
  /// **'Please complete your bank account details.'**
  String get teacherWithdrawBankIncomplete;

  /// teacherWithdrawAmountInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a whole amount greater than 0.'**
  String get teacherWithdrawAmountInvalid;

  /// teacherWithdrawBelowMinimum
  ///
  /// In en, this message translates to:
  /// **'The amount is below the minimum withdrawal.'**
  String get teacherWithdrawBelowMinimum;

  /// teacherWithdrawInsufficient
  ///
  /// In en, this message translates to:
  /// **'Insufficient available balance.'**
  String get teacherWithdrawInsufficient;

  /// teacherScoreRange
  ///
  /// In en, this message translates to:
  /// **'Score must be between 0 and {max}.'**
  String teacherScoreRange(String max);

  /// teacherStatusScheduled
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get teacherStatusScheduled;

  /// teacherStatusInProgress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get teacherStatusInProgress;

  /// teacherStatusCompleted
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get teacherStatusCompleted;

  /// teacherStatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherStatusCancelled;

  /// teacherStatusDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherStatusDraft;

  /// teacherStatusActive
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teacherStatusActive;

  /// teacherStatusArchived
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get teacherStatusArchived;

  /// teacherStatusPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherStatusPending;

  /// teacherStatusApproved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get teacherStatusApproved;

  /// teacherStatusRejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherStatusRejected;

  /// Parent bottom nav: schedule tab
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get parentNavSchedule;

  /// Action required section load error
  ///
  /// In en, this message translates to:
  /// **'Unable to load action items'**
  String get parentHomeActionLoadFailed;

  /// Analytics section load error
  ///
  /// In en, this message translates to:
  /// **'Unable to load learning analytics'**
  String get parentHomeAnalyticsLoadFailed;

  /// Greeting without name
  ///
  /// In en, this message translates to:
  /// **'{greeting}, Family!'**
  String parentHomeGreetingFamily(String greeting);

  /// Greeting with name
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}!'**
  String parentHomeGreetingName(String greeting, String name);

  /// Student UI: Today's schedule
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get studentHomeScheduleTodayTitle;

  /// Student UI: Teacher: {name}
  ///
  /// In en, this message translates to:
  /// **'Teacher: {name}'**
  String studentScheduleTeacherShort(String name);

  /// Student UI: Online self-study
  ///
  /// In en, this message translates to:
  /// **'Online self-study'**
  String get studentScheduleSelfStudyOnline;

  /// Student UI: Today's goals
  ///
  /// In en, this message translates to:
  /// **'Today\'s goals'**
  String get studentGoalsTodayTitle;

  /// Student UI: This week's achievements
  ///
  /// In en, this message translates to:
  /// **'This week\'s achievements'**
  String get studentHomeWeeklyAchievementsTitle;

  /// Student UI: there
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get studentHomeGreetingFallbackName;

  /// Student UI: Live
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get studentScheduleTypeLive;

  /// Student UI: Video
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get studentScheduleTypeVideo;

  /// Student UI: Quiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get studentScheduleTypeQuiz;

  /// Student UI: Deadline
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get studentScheduleTypeDeadline;

  /// Student UI: Start learning now!
  ///
  /// In en, this message translates to:
  /// **'Start learning now!'**
  String get studentHomeExploreTitle;

  /// Student UI: Discover courses & lessons for you
  ///
  /// In en, this message translates to:
  /// **'Discover courses & lessons for you'**
  String get studentHomeExploreSubtitle;

  /// Student UI: Hall of achievements
  ///
  /// In en, this message translates to:
  /// **'Hall of achievements'**
  String get studentHomeAchievementPlaceholderTitle;

  /// Student UI: See your badges and reward points
  ///
  /// In en, this message translates to:
  /// **'See your badges and reward points'**
  String get studentHomeAchievementPlaceholderSubtitle;

  /// Student UI: {count} sessions today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session today} other{{count} sessions today}}'**
  String studentHomeTodaySessions(int count);

  /// Student UI: {count} tasks to do
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}} to do'**
  String studentHomeTodayAssignments(int count);

  /// Student UI: Complete the next lesson
  ///
  /// In en, this message translates to:
  /// **'Complete the next lesson'**
  String get studentHomeNextLessonGoalTitle;

  /// Student UI: Continue lesson {lesson} in the course you're following.
  ///
  /// In en, this message translates to:
  /// **'Continue lesson {lesson} in the course you\'re following.'**
  String studentHomeNextLessonGoalDesc(int lesson);

  /// Student UI: All goals completed!
  ///
  /// In en, this message translates to:
  /// **'All goals completed!'**
  String get studentHomeGoalsAllDone;

  /// Student UI: {count} goals left today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{count} goals}} left today'**
  String studentHomeGoalsRemaining(int count);

  /// Student UI: Great! You're all done.
  ///
  /// In en, this message translates to:
  /// **'Great! You\'re all done.'**
  String get studentHomeGoalsDoneFallback;

  /// Student UI: Set today's goals
  ///
  /// In en, this message translates to:
  /// **'Set today\'s goals'**
  String get studentHomeGoalsSetTitle;

  /// Student UI: Build 1-2 study habits to level up
  ///
  /// In en, this message translates to:
  /// **'Build 1-2 study habits to level up'**
  String get studentHomeGoalsSetSubtitle;

  /// Student UI: No sessions today
  ///
  /// In en, this message translates to:
  /// **'No sessions today'**
  String get studentHomeNoSessionTitle;

  /// Student UI: You can review on your own or rest to recharge!
  ///
  /// In en, this message translates to:
  /// **'You can review on your own or rest to recharge!'**
  String get studentHomeNoSessionSubtitle;

  /// Student UI: Today's quote
  ///
  /// In en, this message translates to:
  /// **'Today\'s quote'**
  String get studentHomeQuoteTitle;

  /// Student UI: TIMETABLE
  ///
  /// In en, this message translates to:
  /// **'TIMETABLE'**
  String get studentScheduleCategoryLabel;

  /// Student UI: Schedule
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get studentScheduleTitle;

  /// Student UI: Unable to load schedule
  ///
  /// In en, this message translates to:
  /// **'Unable to load schedule'**
  String get studentScheduleLoadError;

  /// Student UI: This class's course is no longer available
  ///
  /// In en, this message translates to:
  /// **'This class\'s course is no longer available'**
  String get studentScheduleClassCourseNotFound;

  /// Student UI: You are not enrolled in this class's course
  ///
  /// In en, this message translates to:
  /// **'You are not enrolled in this class\'s course'**
  String get studentScheduleClassCourseNotEnrolled;

  /// Student UI: Goals for {day}/{month}
  ///
  /// In en, this message translates to:
  /// **'Goals for {day}/{month}'**
  String studentGoalsDayTitle(int day, int month);

  /// Student UI: Completed {done}/{total}
  ///
  /// In en, this message translates to:
  /// **'Completed {done}/{total}'**
  String studentGoalsCompletedCount(int done, int total);

  /// Student UI: Add a new goal...
  ///
  /// In en, this message translates to:
  /// **'Add a new goal...'**
  String get studentGoalsAddHint;

  /// Student UI: No goals yet
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get studentGoalsEmptyTitle;

  /// Student UI: Add a goal to start your day!
  ///
  /// In en, this message translates to:
  /// **'Add a goal to start your day!'**
  String get studentGoalsEmptySubtitle;

  /// Student UI: Exercise
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get studentGoalCategoryExercise;

  /// Student UI: Review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studentGoalCategoryReview;

  /// Student UI: Course
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentGoalCategoryCourse;

  /// Student UI: Study
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get studentGoalCategoryStudy;

  /// Student UI: Other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get studentGoalCategoryOther;

  /// Student UI: Delete goal
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get studentGoalDelete;

  /// Student UI: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentGoalStatusDone;

  /// Student UI: In progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentGoalStatusInProgress;

  /// Student UI: Set clear study goals to make today a breakthrough!
  ///
  /// In en, this message translates to:
  /// **'Set clear study goals to make today a breakthrough!'**
  String get studentGoalsQuoteEmpty;

  /// Student UI: Awesome! You've completed 100% of today's goals 🎉
  ///
  /// In en, this message translates to:
  /// **'Awesome! You\'ve completed 100% of today\'s goals 🎉'**
  String get studentGoalsQuoteAllDone;

  /// Student UI: Keep going, you're almost done for the day!
  ///
  /// In en, this message translates to:
  /// **'Keep going, you\'re almost done for the day!'**
  String get studentGoalsQuoteHalf;

  /// Student UI: Great start! Keep up the study energy 💪
  ///
  /// In en, this message translates to:
  /// **'Great start! Keep up the study energy 💪'**
  String get studentGoalsQuoteStarted;

  /// Student UI: Kick off your day with your first goal 🚀
  ///
  /// In en, this message translates to:
  /// **'Kick off your day with your first goal 🚀'**
  String get studentGoalsQuoteNone;

  /// Student UI: 0 goals
  ///
  /// In en, this message translates to:
  /// **'0 goals'**
  String get studentGoalsZeroBadge;

  /// Student UI: Done {done}/{total}
  ///
  /// In en, this message translates to:
  /// **'Done {done}/{total}'**
  String studentGoalsDoneBadge(int done, int total);

  /// Student UI: Enter a new study goal...
  ///
  /// In en, this message translates to:
  /// **'Enter a new study goal...'**
  String get studentGoalsNewHint;

  /// Student UI: Category:
  ///
  /// In en, this message translates to:
  /// **'Category:'**
  String get studentGoalsCategoryPrompt;

  /// Student UI: Enter a custom category (e.g. Reading, Project...)
  ///
  /// In en, this message translates to:
  /// **'Enter a custom category (e.g. Reading, Project...)'**
  String get studentGoalsCustomCategoryHint;

  /// Student UI: Suggestions:
  ///
  /// In en, this message translates to:
  /// **'Suggestions:'**
  String get studentGoalsSuggestionPrompt;

  /// Student UI: 📖 Learn 1 new lesson
  ///
  /// In en, this message translates to:
  /// **'📖 Learn 1 new lesson'**
  String get studentGoalsSuggestLesson;

  /// Student UI: ✍️ Take a quiz
  ///
  /// In en, this message translates to:
  /// **'✍️ Take a quiz'**
  String get studentGoalsSuggestQuiz;

  /// Student UI: ⏱ Review for 30 minutes
  ///
  /// In en, this message translates to:
  /// **'⏱ Review for 30 minutes'**
  String get studentGoalsSuggestReview;

  /// Student UI: Add goal
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get studentGoalsAddButton;

  /// Student UI: Add a new goal for today
  ///
  /// In en, this message translates to:
  /// **'Add a new goal for today'**
  String get studentGoalsAddForToday;

  /// Student UI: No goals for this day
  ///
  /// In en, this message translates to:
  /// **'No goals for this day'**
  String get studentGoalsEmptyDayTitle;

  /// Student UI: Setting goals helps you focus and study more effectively!
  ///
  /// In en, this message translates to:
  /// **'Setting goals helps you focus and study more effectively!'**
  String get studentGoalsEmptyDaySubtitle;

  /// Student UI: Add your first goal
  ///
  /// In en, this message translates to:
  /// **'Add your first goal'**
  String get studentGoalsAddFirst;

  /// Student UI: No sessions
  ///
  /// In en, this message translates to:
  /// **'No sessions'**
  String get studentScheduleFreeDayTitle;

  /// Student UI: You have no classes today. Review on your own or take a rest!
  ///
  /// In en, this message translates to:
  /// **'You have no classes today. Review on your own or take a rest!'**
  String get studentScheduleFreeDaySubtitle;

  /// Student UI: Today's agenda
  ///
  /// In en, this message translates to:
  /// **'Today\'s agenda'**
  String get studentScheduleDayTitle;

  /// Student UI: Today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get studentScheduleTodayBadge;

  /// Student UI: {count} activities
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String studentScheduleActivityCount(int count);

  /// Student UI: Monday
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get studentWeekdayMonday;

  /// Student UI: Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get studentWeekdayTuesday;

  /// Student UI: Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get studentWeekdayWednesday;

  /// Student UI: Thursday
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get studentWeekdayThursday;

  /// Student UI: Friday
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get studentWeekdayFriday;

  /// Student UI: Saturday
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get studentWeekdaySaturday;

  /// Student UI: Sunday
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get studentWeekdaySunday;

  /// Student UI: Month {month}/{year}
  ///
  /// In en, this message translates to:
  /// **'Month {month}/{year}'**
  String studentScheduleMonthYear(int month, int year);

  /// Student UI: {count} days with classes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}} with classes'**
  String studentScheduleMonthEventDays(int count);

  /// Student UI: Previous month
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get studentCalendarPrevMonth;

  /// Student UI: Next month
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get studentCalendarNextMonth;

  /// Student UI: January
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get studentMonthJanuary;

  /// Student UI: February
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get studentMonthFebruary;

  /// Student UI: March
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get studentMonthMarch;

  /// Student UI: April
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get studentMonthApril;

  /// Student UI: May
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get studentMonthMay;

  /// Student UI: June
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get studentMonthJune;

  /// Student UI: July
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get studentMonthJuly;

  /// Student UI: August
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get studentMonthAugust;

  /// Student UI: September
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get studentMonthSeptember;

  /// Student UI: October
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get studentMonthOctober;

  /// Student UI: November
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get studentMonthNovember;

  /// Student UI: December
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get studentMonthDecember;

  /// teacherWalletNoAccountNumber
  ///
  /// In en, this message translates to:
  /// **'No account number yet'**
  String get teacherWalletNoAccountNumber;

  /// teacherWalletAvailableBalance
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get teacherWalletAvailableBalance;

  /// teacherWalletNoBank
  ///
  /// In en, this message translates to:
  /// **'No bank yet'**
  String get teacherWalletNoBank;

  /// teacherWalletUpdateBank
  ///
  /// In en, this message translates to:
  /// **'Update bank'**
  String get teacherWalletUpdateBank;

  /// teacherWalletBankChangeNote
  ///
  /// In en, this message translates to:
  /// **'Changing your bank doesn\'t change the payout details of requests already sent.'**
  String get teacherWalletBankChangeNote;

  /// teacherWalletTotalEarnings
  ///
  /// In en, this message translates to:
  /// **'Total earnings'**
  String get teacherWalletTotalEarnings;

  /// teacherWalletTotalPaidOut
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get teacherWalletTotalPaidOut;

  /// teacherWalletPendingWithdrawal
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get teacherWalletPendingWithdrawal;

  /// teacherWithdrawTitle
  ///
  /// In en, this message translates to:
  /// **'Withdrawal request'**
  String get teacherWithdrawTitle;

  /// teacherWithdrawReviewSend
  ///
  /// In en, this message translates to:
  /// **'Review and send'**
  String get teacherWithdrawReviewSend;

  /// teacherWithdrawAmountLabel
  ///
  /// In en, this message translates to:
  /// **'Amount (VND)'**
  String get teacherWithdrawAmountLabel;

  /// teacherWithdrawUncertainResend
  ///
  /// In en, this message translates to:
  /// **'The previous submission result is unclear. Close the form and check your history; don\'t resend.'**
  String get teacherWithdrawUncertainResend;

  /// teacherWithdrawConfirm
  ///
  /// In en, this message translates to:
  /// **'Withdraw {amount} to {bank} · {account}\nAccount holder: {holder}?'**
  String teacherWithdrawConfirm(
    String amount,
    String bank,
    String account,
    String holder,
  );

  /// teacherWithdrawNotConfirmed
  ///
  /// In en, this message translates to:
  /// **'Submission not confirmed.'**
  String get teacherWithdrawNotConfirmed;

  /// teacherWithdrawUncertain
  ///
  /// In en, this message translates to:
  /// **'It\'s unclear whether the request was recorded. Check your history and balance; don\'t resend the request in this session.'**
  String get teacherWithdrawUncertain;

  /// teacherWalletBankTitle
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get teacherWalletBankTitle;

  /// teacherWalletBankName
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get teacherWalletBankName;

  /// teacherWalletAccountNumber
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get teacherWalletAccountNumber;

  /// teacherWalletAccountHolder
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get teacherWalletAccountHolder;

  /// teacherWalletBankFillAll
  ///
  /// In en, this message translates to:
  /// **'Fill in all bank details.'**
  String get teacherWalletBankFillAll;

  /// teacherEarningsTitle
  ///
  /// In en, this message translates to:
  /// **'Personal earnings'**
  String get teacherEarningsTitle;

  /// teacherEarningsRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh balance'**
  String get teacherEarningsRefresh;

  /// teacherEarningsIntro
  ///
  /// In en, this message translates to:
  /// **'Your course revenue, always in your personal account.'**
  String get teacherEarningsIntro;

  /// teacherEarningsPayoutAccount
  ///
  /// In en, this message translates to:
  /// **'Payout account'**
  String get teacherEarningsPayoutAccount;

  /// teacherEarningsMinWithdrawal
  ///
  /// In en, this message translates to:
  /// **'Minimum withdrawal: {amount}'**
  String teacherEarningsMinWithdrawal(String amount);

  /// teacherEarningsSending
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get teacherEarningsSending;

  /// teacherEarningsWithdraw
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get teacherEarningsWithdraw;

  /// teacherEarningsOverview
  ///
  /// In en, this message translates to:
  /// **'Earnings overview'**
  String get teacherEarningsOverview;

  /// teacherEarningsHistory
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get teacherEarningsHistory;

  /// teacherEarningsHistorySubtitle
  ///
  /// In en, this message translates to:
  /// **'Track revenue and payouts'**
  String get teacherEarningsHistorySubtitle;

  /// teacherEarningsWithdrawSubtitle
  ///
  /// In en, this message translates to:
  /// **'Request status and history'**
  String get teacherEarningsWithdrawSubtitle;

  /// teacherWalletStatusPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherWalletStatusPending;

  /// teacherWalletStatusApproved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get teacherWalletStatusApproved;

  /// teacherWalletStatusCompleted
  ///
  /// In en, this message translates to:
  /// **'Transferred'**
  String get teacherWalletStatusCompleted;

  /// teacherWalletStatusRejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherWalletStatusRejected;

  /// teacherWalletStatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherWalletStatusCancelled;

  /// teacherWalletTransactionsTitle
  ///
  /// In en, this message translates to:
  /// **'Personal transactions'**
  String get teacherWalletTransactionsTitle;

  /// teacherWalletNoWithdrawals
  ///
  /// In en, this message translates to:
  /// **'No withdrawal requests yet'**
  String get teacherWalletNoWithdrawals;

  /// teacherWalletNoTransactions
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get teacherWalletNoTransactions;

  /// teacherWalletNoWithdrawalsMessage
  ///
  /// In en, this message translates to:
  /// **'Withdrawal requests and their progress will appear here.'**
  String get teacherWalletNoWithdrawalsMessage;

  /// teacherWalletNoTransactionsMessage
  ///
  /// In en, this message translates to:
  /// **'Course transactions will be updated as they occur.'**
  String get teacherWalletNoTransactionsMessage;

  /// teacherWalletDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get teacherWalletDetailTitle;

  /// teacherWalletDetailAmount
  ///
  /// In en, this message translates to:
  /// **'Amount: {value}'**
  String teacherWalletDetailAmount(String value);

  /// teacherWalletDetailStatus
  ///
  /// In en, this message translates to:
  /// **'Status: {value}'**
  String teacherWalletDetailStatus(String value);

  /// teacherWalletDetailTime
  ///
  /// In en, this message translates to:
  /// **'Time: {value}'**
  String teacherWalletDetailTime(String value);

  /// teacherWalletDetailBank
  ///
  /// In en, this message translates to:
  /// **'Bank: {value}'**
  String teacherWalletDetailBank(String value);

  /// teacherWalletDetailHolder
  ///
  /// In en, this message translates to:
  /// **'Account holder: {value}'**
  String teacherWalletDetailHolder(String value);

  /// teacherWalletDetailAccount
  ///
  /// In en, this message translates to:
  /// **'Account number: ••••{digits}'**
  String teacherWalletDetailAccount(String digits);

  /// teacherWalletDetailReason
  ///
  /// In en, this message translates to:
  /// **'Rejection reason: {value}'**
  String teacherWalletDetailReason(String value);

  /// teacherWalletDetailTransferId
  ///
  /// In en, this message translates to:
  /// **'Transfer ID: {value}'**
  String teacherWalletDetailTransferId(String value);

  /// teacherWalletDetailCourse
  ///
  /// In en, this message translates to:
  /// **'Course: {value}'**
  String teacherWalletDetailCourse(String value);

  /// teacherWalletDetailOrder
  ///
  /// In en, this message translates to:
  /// **'Order: {value}'**
  String teacherWalletDetailOrder(String value);

  /// teacherWalletDetailBuyer
  ///
  /// In en, this message translates to:
  /// **'Buyer: {value}'**
  String teacherWalletDetailBuyer(String value);

  /// teacherWalletCancelConfirm
  ///
  /// In en, this message translates to:
  /// **'Cancel the {amount} withdrawal request?'**
  String teacherWalletCancelConfirm(String amount);

  /// teacherWalletCancelFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel: {error}'**
  String teacherWalletCancelFailed(String error);

  /// teacherPreviousPage
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get teacherPreviousPage;

  /// teacherNextPage
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get teacherNextPage;

  /// teacherPageOf
  ///
  /// In en, this message translates to:
  /// **'Page {page} / {total}'**
  String teacherPageOf(String page, String total);

  /// teacherDiscardChangesPrompt
  ///
  /// In en, this message translates to:
  /// **'Discard changes and go back?'**
  String get teacherDiscardChangesPrompt;

  /// teacherKeepEditing
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get teacherKeepEditing;

  /// teacherDiscardChanges
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get teacherDiscardChanges;

  /// teacherSaving
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get teacherSaving;

  /// teacherSaveFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. {error}'**
  String teacherSaveFailed(String error);

  /// Fallback name when a student has no name
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherStudentFallbackName;

  /// Fallback name when a teacher has no name
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacherTeacherFallbackName;

  /// teacherRolePrimary
  ///
  /// In en, this message translates to:
  /// **'Lead teacher'**
  String get teacherRolePrimary;

  /// teacherRoleAssistant
  ///
  /// In en, this message translates to:
  /// **'Teaching assistant'**
  String get teacherRoleAssistant;

  /// teacherDeleteFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {error}'**
  String teacherDeleteFailed(String error);

  /// teacherApplicantTitle
  ///
  /// In en, this message translates to:
  /// **'Teaching application'**
  String get teacherApplicantTitle;

  /// teacherApplicantCheckUpdates
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get teacherApplicantCheckUpdates;

  /// teacherApplicantCompleteTitle
  ///
  /// In en, this message translates to:
  /// **'Complete your teacher profile'**
  String get teacherApplicantCompleteTitle;

  /// teacherApplicantPendingMessage
  ///
  /// In en, this message translates to:
  /// **'Your profile is under review. You can view what you submitted and check for updates.'**
  String get teacherApplicantPendingMessage;

  /// teacherApplicantRejectedCanResubmit
  ///
  /// In en, this message translates to:
  /// **'Update your information based on the feedback, save your profile, then resubmit.'**
  String get teacherApplicantRejectedCanResubmit;

  /// teacherApplicantRejectedNoResubmit
  ///
  /// In en, this message translates to:
  /// **'Your profile has no resubmissions left. You can still view your information and use other roles.'**
  String get teacherApplicantRejectedNoResubmit;

  /// teacherApplicantApprovedMessage
  ///
  /// In en, this message translates to:
  /// **'Your profile has been approved. Refresh your session to start teaching.'**
  String get teacherApplicantApprovedMessage;

  /// teacherApplicantDefaultMessage
  ///
  /// In en, this message translates to:
  /// **'Provide your specialization, education, experience and certificates to submit for review.'**
  String get teacherApplicantDefaultMessage;

  /// teacherApplicantRejectionReason
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String teacherApplicantRejectionReason(String reason);

  /// teacherApplicantResubmissionCount
  ///
  /// In en, this message translates to:
  /// **'Resubmitted {count}/{max} times'**
  String teacherApplicantResubmissionCount(String count, String max);

  /// teacherApplicantCertificate
  ///
  /// In en, this message translates to:
  /// **'Certificates: {info}'**
  String teacherApplicantCertificate(String info);

  /// teacherApplicantCompleteProfile
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get teacherApplicantCompleteProfile;

  /// teacherApplicantEditProfile
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get teacherApplicantEditProfile;

  /// teacherApplicantSending
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get teacherApplicantSending;

  /// teacherApplicantResubmit
  ///
  /// In en, this message translates to:
  /// **'Resubmit profile'**
  String get teacherApplicantResubmit;

  /// teacherApplicantUpdating
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get teacherApplicantUpdating;

  /// teacherApplicantStartTeaching
  ///
  /// In en, this message translates to:
  /// **'Start teaching'**
  String get teacherApplicantStartTeaching;

  /// teacherApplicantOtherRoles
  ///
  /// In en, this message translates to:
  /// **'Other roles'**
  String get teacherApplicantOtherRoles;

  /// teacherApplicantRoleNotReady
  ///
  /// In en, this message translates to:
  /// **'Your teacher access hasn\'t been updated yet. Please try again or sign in again.'**
  String get teacherApplicantRoleNotReady;

  /// teacherFieldSpecialization
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get teacherFieldSpecialization;

  /// teacherFieldEducationLevel
  ///
  /// In en, this message translates to:
  /// **'Education level'**
  String get teacherFieldEducationLevel;

  /// teacherFieldExperienceYears
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get teacherFieldExperienceYears;

  /// teacherFieldDepartment
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get teacherFieldDepartment;

  /// teacherFieldCertificateInfo
  ///
  /// In en, this message translates to:
  /// **'Certificate information'**
  String get teacherFieldCertificateInfo;

  /// teacherProfessionalUnsavedTitle
  ///
  /// In en, this message translates to:
  /// **'Unsaved profile'**
  String get teacherProfessionalUnsavedTitle;

  /// teacherProfessionalTitle
  ///
  /// In en, this message translates to:
  /// **'Professional profile'**
  String get teacherProfessionalTitle;

  /// teacherProfessionalIntro
  ///
  /// In en, this message translates to:
  /// **'Complete your professional information to submit your teacher application for review.'**
  String get teacherProfessionalIntro;

  /// teacherProfessionalExperienceInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 0.'**
  String get teacherProfessionalExperienceInvalid;

  /// teacherProfessionalFieldRequired
  ///
  /// In en, this message translates to:
  /// **'Please fill in this information.'**
  String get teacherProfessionalFieldRequired;

  /// teacherProfessionalSubmit
  ///
  /// In en, this message translates to:
  /// **'Submit profile'**
  String get teacherProfessionalSubmit;

  /// teacherProfessionalSave
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get teacherProfessionalSave;

  /// teacherProfessionalRejectedNote
  ///
  /// In en, this message translates to:
  /// **'Saving changes doesn\'t resubmit your profile. Go back to the status page to submit for review.'**
  String get teacherProfessionalRejectedNote;

  /// teacherRemindersTitle
  ///
  /// In en, this message translates to:
  /// **'Schedule reminders'**
  String get teacherRemindersTitle;

  /// teacherRemindersEmpty
  ///
  /// In en, this message translates to:
  /// **'No reminder settings from the server yet.'**
  String get teacherRemindersEmpty;

  /// teacherReminderEventClass
  ///
  /// In en, this message translates to:
  /// **'Class session'**
  String get teacherReminderEventClass;

  /// teacherReminderEventLivestream
  ///
  /// In en, this message translates to:
  /// **'Livestream'**
  String get teacherReminderEventLivestream;

  /// teacherReminderEventAssignment
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get teacherReminderEventAssignment;

  /// teacherReminderEventQuiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get teacherReminderEventQuiz;

  /// teacherRoleSwitcherRetry
  ///
  /// In en, this message translates to:
  /// **'{message} · Try again'**
  String teacherRoleSwitcherRetry(String message);

  /// teacherClassNoEditPermission
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to edit this class.'**
  String get teacherClassNoEditPermission;

  /// teacherClassEditorUnsavedTitle
  ///
  /// In en, this message translates to:
  /// **'Unsaved class information'**
  String get teacherClassEditorUnsavedTitle;

  /// teacherClassCreatePersonal
  ///
  /// In en, this message translates to:
  /// **'Create personal class'**
  String get teacherClassCreatePersonal;

  /// teacherClassEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit class'**
  String get teacherClassEditTitle;

  /// teacherClassEditorDraftNote
  ///
  /// In en, this message translates to:
  /// **'New classes start as drafts. After creating one, assign teachers so the class appears in schedules and assignment lists.'**
  String get teacherClassEditorDraftNote;

  /// teacherClassFieldName
  ///
  /// In en, this message translates to:
  /// **'Class name'**
  String get teacherClassFieldName;

  /// teacherClassFieldNameInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 characters.'**
  String get teacherClassFieldNameInvalid;

  /// teacherClassFieldDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get teacherClassFieldDescription;

  /// teacherClassFieldMaxStudents
  ///
  /// In en, this message translates to:
  /// **'Maximum students (optional)'**
  String get teacherClassFieldMaxStudents;

  /// teacherClassFieldMaxStudentsInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole number.'**
  String get teacherClassFieldMaxStudentsInvalid;

  /// teacherClassArchiveNote
  ///
  /// In en, this message translates to:
  /// **'Archiving makes class operations read-only.'**
  String get teacherClassArchiveNote;

  /// teacherClassSave
  ///
  /// In en, this message translates to:
  /// **'Save class'**
  String get teacherClassSave;

  /// teacherClassesTitle
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get teacherClassesTitle;

  /// teacherClassesAssigned
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get teacherClassesAssigned;

  /// teacherClassesAccessible
  ///
  /// In en, this message translates to:
  /// **'With access'**
  String get teacherClassesAccessible;

  /// teacherClassesSearch
  ///
  /// In en, this message translates to:
  /// **'Search classes'**
  String get teacherClassesSearch;

  /// teacherClassesFilterActive
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teacherClassesFilterActive;

  /// teacherClassesFilterDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherClassesFilterDraft;

  /// teacherClassesFilterArchived
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get teacherClassesFilterArchived;

  /// teacherClassesNotFoundTitle
  ///
  /// In en, this message translates to:
  /// **'No classes found'**
  String get teacherClassesNotFoundTitle;

  /// teacherClassesEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Classes will appear here'**
  String get teacherClassesEmptyTitle;

  /// teacherClassesNotFoundMessage
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear filters to see more classes.'**
  String get teacherClassesNotFoundMessage;

  /// teacherClassesEmptyAssigned
  ///
  /// In en, this message translates to:
  /// **'You have no assigned classes at {workplace}.'**
  String teacherClassesEmptyAssigned(String workplace);

  /// teacherClassesEmptyAccessible
  ///
  /// In en, this message translates to:
  /// **'You have no accessible classes at {workplace}.'**
  String teacherClassesEmptyAccessible(String workplace);

  /// teacherClassesClearFilters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get teacherClassesClearFilters;

  /// teacherClassDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Class details'**
  String get teacherClassDetailTitle;

  /// teacherClassTabSessions
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get teacherClassTabSessions;

  /// teacherClassTabStudents
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherClassTabStudents;

  /// teacherClassTabAssignments
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get teacherClassTabAssignments;

  /// teacherClassTabGradebook
  ///
  /// In en, this message translates to:
  /// **'Gradebook'**
  String get teacherClassTabGradebook;

  /// teacherClassManageStudents
  ///
  /// In en, this message translates to:
  /// **'Manage students'**
  String get teacherClassManageStudents;

  /// teacherClassDeleteScheduleTitle
  ///
  /// In en, this message translates to:
  /// **'Delete recurring schedule?'**
  String get teacherClassDeleteScheduleTitle;

  /// teacherClassDeleteScheduleMessage
  ///
  /// In en, this message translates to:
  /// **'Sessions already created are managed separately. Review and cancel each session if needed.'**
  String get teacherClassDeleteScheduleMessage;

  /// teacherClassDeleteSchedule
  ///
  /// In en, this message translates to:
  /// **'Delete schedule'**
  String get teacherClassDeleteSchedule;

  /// teacherClassStudentsInClass
  ///
  /// In en, this message translates to:
  /// **'Students in class'**
  String get teacherClassStudentsInClass;

  /// teacherClassEnrollmentStatus
  ///
  /// In en, this message translates to:
  /// **'Enrollment status: {status}'**
  String teacherClassEnrollmentStatus(String status);

  /// teacherClassEnrolledDate
  ///
  /// In en, this message translates to:
  /// **'Enrollment date: {date}'**
  String teacherClassEnrolledDate(String date);

  /// teacherClassViewGradebook
  ///
  /// In en, this message translates to:
  /// **'View class gradebook'**
  String get teacherClassViewGradebook;

  /// teacherClassCardStudentCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String teacherClassCardStudentCount(int count);

  /// teacherClassCardView
  ///
  /// In en, this message translates to:
  /// **'View class'**
  String get teacherClassCardView;

  /// teacherClassReadOnly
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get teacherClassReadOnly;

  /// teacherClassArchivedNote
  ///
  /// In en, this message translates to:
  /// **'This class is archived. You can look up information but can\'t make changes.'**
  String get teacherClassArchivedNote;

  /// teacherClassTeachersInClass
  ///
  /// In en, this message translates to:
  /// **'Teachers in class'**
  String get teacherClassTeachersInClass;

  /// teacherClassGeneralInfo
  ///
  /// In en, this message translates to:
  /// **'General information'**
  String get teacherClassGeneralInfo;

  /// teacherClassSummaryTeachers
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get teacherClassSummaryTeachers;

  /// teacherClassStart
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get teacherClassStart;

  /// teacherClassEnd
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get teacherClassEnd;

  /// teacherClassAssignedTeachers
  ///
  /// In en, this message translates to:
  /// **'Assigned teachers'**
  String get teacherClassAssignedTeachers;

  /// teacherClassRecurringSchedules
  ///
  /// In en, this message translates to:
  /// **'Recurring schedule'**
  String get teacherClassRecurringSchedules;

  /// teacherClassAddSchedule
  ///
  /// In en, this message translates to:
  /// **'Add schedule'**
  String get teacherClassAddSchedule;

  /// teacherClassNoSchedules
  ///
  /// In en, this message translates to:
  /// **'No recurring schedule yet.'**
  String get teacherClassNoSchedules;

  /// teacherWeekdaySunday
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get teacherWeekdaySunday;

  /// Weekday label; number = day_of_week + 1 (2 = Monday)
  ///
  /// In en, this message translates to:
  /// **'Weekday {number}'**
  String teacherWeekdayNumber(String number);

  /// teacherClassScheduleInactive
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get teacherClassScheduleInactive;

  /// teacherClassScheduleActive
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teacherClassScheduleActive;

  /// teacherClassScheduleActions
  ///
  /// In en, this message translates to:
  /// **'Schedule actions'**
  String get teacherClassScheduleActions;

  /// teacherClassDeleteRecurring
  ///
  /// In en, this message translates to:
  /// **'Delete recurring schedule'**
  String get teacherClassDeleteRecurring;

  /// teacherClassGenerateSessions
  ///
  /// In en, this message translates to:
  /// **'Generate sessions from schedule'**
  String get teacherClassGenerateSessions;

  /// teacherClassCreateSession
  ///
  /// In en, this message translates to:
  /// **'Create session'**
  String get teacherClassCreateSession;

  /// teacherClassNoSessions
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get teacherClassNoSessions;

  /// Fallback session title
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get teacherClassSessionFallback;

  /// teacherClassNoStudents
  ///
  /// In en, this message translates to:
  /// **'This class has no students yet.'**
  String get teacherClassNoStudents;

  /// teacherClassStudentActive
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get teacherClassStudentActive;

  /// teacherClassStudentJoined
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String teacherClassStudentJoined(String date);

  /// teacherClassNoTeachers
  ///
  /// In en, this message translates to:
  /// **'No teachers assigned to this class yet.'**
  String get teacherClassNoTeachers;

  /// teacherAssignmentNoDeadline
  ///
  /// In en, this message translates to:
  /// **'No deadline set'**
  String get teacherAssignmentNoDeadline;

  /// teacherAssignmentDeadline
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String teacherAssignmentDeadline(String date);

  /// teacherDifficultyEasy
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get teacherDifficultyEasy;

  /// teacherDifficultyMedium
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get teacherDifficultyMedium;

  /// teacherDifficultyHard
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get teacherDifficultyHard;

  /// teacherAssignmentPublishConfirm
  ///
  /// In en, this message translates to:
  /// **'Publish this assignment to students?'**
  String get teacherAssignmentPublishConfirm;

  /// teacherAssignmentUnpublishConfirm
  ///
  /// In en, this message translates to:
  /// **'Unpublish this assignment?'**
  String get teacherAssignmentUnpublishConfirm;

  /// teacherAssignmentDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Assignment details'**
  String get teacherAssignmentDetailTitle;

  /// teacherAssignmentPublished
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get teacherAssignmentPublished;

  /// teacherAssignmentDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherAssignmentDraft;

  /// teacherAssignmentLanguages
  ///
  /// In en, this message translates to:
  /// **'Languages: {languages}'**
  String teacherAssignmentLanguages(String languages);

  /// teacherAssignmentUnpublish
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get teacherAssignmentUnpublish;

  /// teacherAssignmentPublish
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get teacherAssignmentPublish;

  /// teacherAssignmentEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit assignment content'**
  String get teacherAssignmentEditTitle;

  /// teacherAssignmentFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get teacherAssignmentFieldTitle;

  /// teacherAssignmentFieldContent
  ///
  /// In en, this message translates to:
  /// **'Problem statement'**
  String get teacherAssignmentFieldContent;

  /// teacherAssignmentFieldStarterCode
  ///
  /// In en, this message translates to:
  /// **'Starter code'**
  String get teacherAssignmentFieldStarterCode;

  /// teacherAssignmentEditInvalid
  ///
  /// In en, this message translates to:
  /// **'Fill in both the title and content.'**
  String get teacherAssignmentEditInvalid;

  /// teacherAssignmentEdit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get teacherAssignmentEdit;

  /// teacherAssignmentTestcases
  ///
  /// In en, this message translates to:
  /// **'Testcases'**
  String get teacherAssignmentTestcases;

  /// teacherAssignmentSubmissions
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get teacherAssignmentSubmissions;

  /// teacherAssignmentSubmissionsHint
  ///
  /// In en, this message translates to:
  /// **'Each row is one submission, not one student.'**
  String get teacherAssignmentSubmissionsHint;

  /// teacherAssignmentNewTitle
  ///
  /// In en, this message translates to:
  /// **'New coding assignment'**
  String get teacherAssignmentNewTitle;

  /// teacherAssignmentFieldDifficulty
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get teacherAssignmentFieldDifficulty;

  /// teacherAssignmentFieldType
  ///
  /// In en, this message translates to:
  /// **'Assignment type'**
  String get teacherAssignmentFieldType;

  /// teacherAssignmentTypeHomework
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get teacherAssignmentTypeHomework;

  /// teacherAssignmentTypeProject
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get teacherAssignmentTypeProject;

  /// teacherAssignmentFieldAllowLate
  ///
  /// In en, this message translates to:
  /// **'Allow late submissions'**
  String get teacherAssignmentFieldAllowLate;

  /// teacherAssignmentAllow
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get teacherAssignmentAllow;

  /// teacherAssignmentDisallow
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow'**
  String get teacherAssignmentDisallow;

  /// teacherAssignmentFieldStart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get teacherAssignmentFieldStart;

  /// teacherAssignmentFieldDeadline
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get teacherAssignmentFieldDeadline;

  /// teacherAssignmentFieldLanguages
  ///
  /// In en, this message translates to:
  /// **'Languages (comma-separated)'**
  String get teacherAssignmentFieldLanguages;

  /// teacherAssignmentFieldLatePenalty
  ///
  /// In en, this message translates to:
  /// **'Late penalty (%)'**
  String get teacherAssignmentFieldLatePenalty;

  /// teacherAssignmentFieldMaxLateDays
  ///
  /// In en, this message translates to:
  /// **'Maximum late days'**
  String get teacherAssignmentFieldMaxLateDays;

  /// teacherAssignmentFieldGracePeriod
  ///
  /// In en, this message translates to:
  /// **'Grace period (minutes)'**
  String get teacherAssignmentFieldGracePeriod;

  /// teacherAssignmentCreateInvalidTitle
  ///
  /// In en, this message translates to:
  /// **'Enter a title of at least 3 characters and the problem statement.'**
  String get teacherAssignmentCreateInvalidTitle;

  /// teacherAssignmentInvalidDifficulty
  ///
  /// In en, this message translates to:
  /// **'Invalid difficulty.'**
  String get teacherAssignmentInvalidDifficulty;

  /// teacherAssignmentLanguageRequired
  ///
  /// In en, this message translates to:
  /// **'Choose at least one language.'**
  String get teacherAssignmentLanguageRequired;

  /// teacherAssignmentInvalidTimes
  ///
  /// In en, this message translates to:
  /// **'Please choose the start time and deadline again.'**
  String get teacherAssignmentInvalidTimes;

  /// teacherAssignmentDeadlineAfterStart
  ///
  /// In en, this message translates to:
  /// **'The deadline must be after the start time.'**
  String get teacherAssignmentDeadlineAfterStart;

  /// teacherAssignmentAllowLateInvalid
  ///
  /// In en, this message translates to:
  /// **'Allow late submissions accepts true or false.'**
  String get teacherAssignmentAllowLateInvalid;

  /// teacherFieldInvalid
  ///
  /// In en, this message translates to:
  /// **'{field} is invalid.'**
  String teacherFieldInvalid(String field);

  /// teacherAssignmentListTitle
  ///
  /// In en, this message translates to:
  /// **'Coding assignments'**
  String get teacherAssignmentListTitle;

  /// teacherAssignmentCreate
  ///
  /// In en, this message translates to:
  /// **'Create assignment'**
  String get teacherAssignmentCreate;

  /// teacherAssignmentEmpty
  ///
  /// In en, this message translates to:
  /// **'No coding assignments yet.'**
  String get teacherAssignmentEmpty;

  /// teacherAssignmentSubmissionList
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get teacherAssignmentSubmissionList;

  /// teacherTestcaseAdd
  ///
  /// In en, this message translates to:
  /// **'Add testcase'**
  String get teacherTestcaseAdd;

  /// teacherTestcaseNew
  ///
  /// In en, this message translates to:
  /// **'New testcase'**
  String get teacherTestcaseNew;

  /// teacherTestcaseFieldHidden
  ///
  /// In en, this message translates to:
  /// **'Hidden from students'**
  String get teacherTestcaseFieldHidden;

  /// teacherTestcaseHidden
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get teacherTestcaseHidden;

  /// teacherTestcasePublic
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get teacherTestcasePublic;

  /// teacherTestcaseFieldInput
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get teacherTestcaseFieldInput;

  /// teacherTestcaseFieldExpectedOutput
  ///
  /// In en, this message translates to:
  /// **'Expected output'**
  String get teacherTestcaseFieldExpectedOutput;

  /// teacherTestcaseInvalid
  ///
  /// In en, this message translates to:
  /// **'Fill in Input/Output and choose true or false for hidden testcase.'**
  String get teacherTestcaseInvalid;

  /// teacherTestcaseEmpty
  ///
  /// In en, this message translates to:
  /// **'No testcases yet.'**
  String get teacherTestcaseEmpty;

  /// teacherSubmissionEmpty
  ///
  /// In en, this message translates to:
  /// **'No submissions yet.'**
  String get teacherSubmissionEmpty;

  /// teacherTestcaseTitle
  ///
  /// In en, this message translates to:
  /// **'Testcase {number}'**
  String teacherTestcaseTitle(int number);

  /// teacherTestcaseInputOutput
  ///
  /// In en, this message translates to:
  /// **'Input: {input}\nOutput: {output}'**
  String teacherTestcaseInputOutput(String input, String output);

  /// teacherTestcaseOutputNotProvided
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get teacherTestcaseOutputNotProvided;

  /// teacherSubmissionSummary
  ///
  /// In en, this message translates to:
  /// **'{language} · {passed}/{total} testcase\n{createdAt}'**
  String teacherSubmissionSummary(
    String language,
    String passed,
    String total,
    String createdAt,
  );

  /// teacherSubmissionReadOnlyTitle
  ///
  /// In en, this message translates to:
  /// **'Submission · Read only'**
  String get teacherSubmissionReadOnlyTitle;

  /// teacherSubmissionDetail
  ///
  /// In en, this message translates to:
  /// **'Result: {verdict}\nScore: {score}\nTime: {time} · Memory: {memory}'**
  String teacherSubmissionDetail(
    String verdict,
    String score,
    String time,
    String memory,
  );

  /// teacherTestcaseDelete
  ///
  /// In en, this message translates to:
  /// **'Delete testcase'**
  String get teacherTestcaseDelete;

  /// teacherTestcaseDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete this testcase?'**
  String get teacherTestcaseDeleteConfirm;

  /// teacherToolClearTime
  ///
  /// In en, this message translates to:
  /// **'Clear time'**
  String get teacherToolClearTime;

  /// teacherClassToolsTitle
  ///
  /// In en, this message translates to:
  /// **'Class tools'**
  String get teacherClassToolsTitle;

  /// teacherClassToolsArchived
  ///
  /// In en, this message translates to:
  /// **'Class archived · View only'**
  String get teacherClassToolsArchived;

  /// Fallback class name
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get teacherClassFallbackName;

  /// teacherClassToolsPermissionNote
  ///
  /// In en, this message translates to:
  /// **'Permissions follow your assignment.'**
  String get teacherClassToolsPermissionNote;

  /// teacherClassToolsAssignmentsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Assignments, testcases and submissions'**
  String get teacherClassToolsAssignmentsSubtitle;

  /// teacherClassToolsGradebook
  ///
  /// In en, this message translates to:
  /// **'Gradebook and final results'**
  String get teacherClassToolsGradebook;

  /// teacherPeopleFindTeacher
  ///
  /// In en, this message translates to:
  /// **'Find teachers by name'**
  String get teacherPeopleFindTeacher;

  /// teacherPeopleFindStudent
  ///
  /// In en, this message translates to:
  /// **'Find students by name'**
  String get teacherPeopleFindStudent;

  /// teacherPeopleFieldRole
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teacherPeopleFieldRole;

  /// teacherPeopleFieldKeyword
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get teacherPeopleFieldKeyword;

  /// teacherPeopleKeywordRequired
  ///
  /// In en, this message translates to:
  /// **'Enter a name to search.'**
  String get teacherPeopleKeywordRequired;

  /// teacherPeopleRoleInvalid
  ///
  /// In en, this message translates to:
  /// **'Role must be primary or assistant.'**
  String get teacherPeopleRoleInvalid;

  /// teacherPeopleChoose
  ///
  /// In en, this message translates to:
  /// **'Choose a match'**
  String get teacherPeopleChoose;

  /// teacherPeopleNoMatch
  ///
  /// In en, this message translates to:
  /// **'No one found who can be added.'**
  String get teacherPeopleNoMatch;

  /// teacherPeopleNotChosen
  ///
  /// In en, this message translates to:
  /// **'No one selected.'**
  String get teacherPeopleNotChosen;

  /// teacherPeopleAddMember
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get teacherPeopleAddMember;

  /// teacherPeopleEmpty
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get teacherPeopleEmpty;

  /// teacherPeopleMemberFallback
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get teacherPeopleMemberFallback;

  /// teacherPeopleRemove
  ///
  /// In en, this message translates to:
  /// **'Remove from class'**
  String get teacherPeopleRemove;

  /// teacherPeopleRemoveConfirm
  ///
  /// In en, this message translates to:
  /// **'Remove this person from the class?'**
  String get teacherPeopleRemoveConfirm;

  /// teacherGradeColumnAdd
  ///
  /// In en, this message translates to:
  /// **'Add grade column'**
  String get teacherGradeColumnAdd;

  /// teacherGradeColumnEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit grade column'**
  String get teacherGradeColumnEditTitle;

  /// teacherGradeFieldType
  ///
  /// In en, this message translates to:
  /// **'Grade type'**
  String get teacherGradeFieldType;

  /// teacherGradeTypeAssignment
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get teacherGradeTypeAssignment;

  /// teacherGradeTypeQuiz
  ///
  /// In en, this message translates to:
  /// **'Quick quiz'**
  String get teacherGradeTypeQuiz;

  /// teacherGradeTypeMidterm
  ///
  /// In en, this message translates to:
  /// **'Midterm'**
  String get teacherGradeTypeMidterm;

  /// teacherGradeTypeFinal
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get teacherGradeTypeFinal;

  /// teacherGradeTypeAttendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherGradeTypeAttendance;

  /// teacherGradeTypeParticipation
  ///
  /// In en, this message translates to:
  /// **'Participation'**
  String get teacherGradeTypeParticipation;

  /// teacherGradeTypeProject
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get teacherGradeTypeProject;

  /// teacherGradeTypeOther
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get teacherGradeTypeOther;

  /// teacherGradeFieldColumnName
  ///
  /// In en, this message translates to:
  /// **'Column name'**
  String get teacherGradeFieldColumnName;

  /// teacherGradeFieldMaxScore
  ///
  /// In en, this message translates to:
  /// **'Max score'**
  String get teacherGradeFieldMaxScore;

  /// teacherGradeFieldWeight
  ///
  /// In en, this message translates to:
  /// **'Weight (0–1)'**
  String get teacherGradeFieldWeight;

  /// teacherGradeColumnNameInvalid
  ///
  /// In en, this message translates to:
  /// **'Column name must be 1–100 characters.'**
  String get teacherGradeColumnNameInvalid;

  /// teacherGradeTypeInvalid
  ///
  /// In en, this message translates to:
  /// **'Valid types: {types}'**
  String teacherGradeTypeInvalid(String types);

  /// teacherGradeScaleInvalid
  ///
  /// In en, this message translates to:
  /// **'Max score must be greater than 0; weight within (0, 1].'**
  String get teacherGradeScaleInvalid;

  /// teacherGradeColumnDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete the configuration of column “{name}”? Students\' saved grades are kept. This doesn\'t delete grades or recalculate final results.'**
  String teacherGradeColumnDeleteConfirm(String name);

  /// teacherGradeColumnUpdated
  ///
  /// In en, this message translates to:
  /// **'Grade column updated.'**
  String get teacherGradeColumnUpdated;

  /// teacherGradeColumnsTitle
  ///
  /// In en, this message translates to:
  /// **'Grade columns'**
  String get teacherGradeColumnsTitle;

  /// teacherGradeColumnsIntro
  ///
  /// In en, this message translates to:
  /// **'Set the name, max score and weight before entering grades. Changing the configuration doesn\'t modify saved grades.'**
  String get teacherGradeColumnsIntro;

  /// teacherGradeColumnsEmpty
  ///
  /// In en, this message translates to:
  /// **'No grade columns yet. Add a column to get started.'**
  String get teacherGradeColumnsEmpty;

  /// teacherGradeColumnSubtitle
  ///
  /// In en, this message translates to:
  /// **'Max score {max} · Weight {weight}'**
  String teacherGradeColumnSubtitle(String max, String weight);

  /// teacherGradeColumnActions
  ///
  /// In en, this message translates to:
  /// **'Actions for column {name}'**
  String teacherGradeColumnActions(String name);

  /// teacherGradeColumnEdit
  ///
  /// In en, this message translates to:
  /// **'Edit column'**
  String get teacherGradeColumnEdit;

  /// teacherGradeColumnMoveUp
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get teacherGradeColumnMoveUp;

  /// teacherGradeColumnMoveDown
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get teacherGradeColumnMoveDown;

  /// teacherGradeColumnDelete
  ///
  /// In en, this message translates to:
  /// **'Delete column configuration'**
  String get teacherGradeColumnDelete;

  /// teacherGradeStudentError
  ///
  /// In en, this message translates to:
  /// **'Student {id}: {error}'**
  String teacherGradeStudentError(String id, String error);

  /// teacherGradeUncertainSave
  ///
  /// In en, this message translates to:
  /// **'It\'s unclear whether the grade batch was saved. Your drafts are kept. Go back and check the gradebook before entering more; don\'t resubmit.'**
  String get teacherGradeUncertainSave;

  /// teacherGradeFieldScore
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get teacherGradeFieldScore;

  /// teacherGradeFieldFeedback
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get teacherGradeFieldFeedback;

  /// teacherGradeDiscardDrafts
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved grade drafts?'**
  String get teacherGradeDiscardDrafts;

  /// teacherGradebookTitle
  ///
  /// In en, this message translates to:
  /// **'Class gradebook'**
  String get teacherGradebookTitle;

  /// teacherGradeManageColumns
  ///
  /// In en, this message translates to:
  /// **'Manage grade columns'**
  String get teacherGradeManageColumns;

  /// teacherGradeFinal
  ///
  /// In en, this message translates to:
  /// **'Final results'**
  String get teacherGradeFinal;

  /// teacherGradebookEmpty
  ///
  /// In en, this message translates to:
  /// **'No students in the gradebook yet.'**
  String get teacherGradebookEmpty;

  /// teacherFinalRecalculateConfirm
  ///
  /// In en, this message translates to:
  /// **'Recalculate final grades from saved grades?'**
  String get teacherFinalRecalculateConfirm;

  /// teacherFinalFinalizeConfirm
  ///
  /// In en, this message translates to:
  /// **'Finalize the whole class\'s results? Review each student before confirming.'**
  String get teacherFinalFinalizeConfirm;

  /// teacherFinalTitle
  ///
  /// In en, this message translates to:
  /// **'Class final results'**
  String get teacherFinalTitle;

  /// teacherFinalCalculate
  ///
  /// In en, this message translates to:
  /// **'Calculate results'**
  String get teacherFinalCalculate;

  /// teacherFinalFinalize
  ///
  /// In en, this message translates to:
  /// **'Finalize results'**
  String get teacherFinalFinalize;

  /// teacherFinalEmpty
  ///
  /// In en, this message translates to:
  /// **'Final results not calculated yet.'**
  String get teacherFinalEmpty;

  /// teacherFinalRank
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String teacherFinalRank(String rank);

  /// teacherFinalNotFinalized
  ///
  /// In en, this message translates to:
  /// **'Not finalized'**
  String get teacherFinalNotFinalized;

  /// teacherFinalFinalizedAt
  ///
  /// In en, this message translates to:
  /// **'Finalized: {date}'**
  String teacherFinalFinalizedAt(String date);

  /// teacherFinalEditNote
  ///
  /// In en, this message translates to:
  /// **'Edit final comment'**
  String get teacherFinalEditNote;

  /// teacherFinalNoteTitle
  ///
  /// In en, this message translates to:
  /// **'Final comment'**
  String get teacherFinalNoteTitle;

  /// teacherGradeColumnForEntry
  ///
  /// In en, this message translates to:
  /// **'Grade column for new entries'**
  String get teacherGradeColumnForEntry;

  /// teacherGradeColumnOption
  ///
  /// In en, this message translates to:
  /// **'{name} · /{max} · weight {weight}'**
  String teacherGradeColumnOption(String name, String max, String weight);

  /// teacherGradeColumnConfigEdit
  ///
  /// In en, this message translates to:
  /// **'Edit column configuration'**
  String get teacherGradeColumnConfigEdit;

  /// teacherGradeEntryHint
  ///
  /// In en, this message translates to:
  /// **'Empty cells mean no grade yet. Existing grades are edited individually; final results use each saved grade\'s weight.'**
  String get teacherGradeEntryHint;

  /// teacherGradeSaveNew
  ///
  /// In en, this message translates to:
  /// **'Save {count} new grades'**
  String teacherGradeSaveNew(int count);

  /// teacherGradeSavedCount
  ///
  /// In en, this message translates to:
  /// **'{count} saved grades'**
  String teacherGradeSavedCount(int count);

  /// teacherGradeItemSubtitle
  ///
  /// In en, this message translates to:
  /// **'{feedback}\nWeight {weight} · {gradedBy} · {gradedAt}'**
  String teacherGradeItemSubtitle(
    String feedback,
    String weight,
    String gradedBy,
    String gradedAt,
  );

  /// teacherGradeEdit
  ///
  /// In en, this message translates to:
  /// **'Edit grade'**
  String get teacherGradeEdit;

  /// teacherGradeInputLabel
  ///
  /// In en, this message translates to:
  /// **'{name} · max {max}'**
  String teacherGradeInputLabel(String name, String max);

  /// teacherGradeInputHelper
  ///
  /// In en, this message translates to:
  /// **'Leave empty if not graded'**
  String get teacherGradeInputHelper;

  /// Generic auth/account error with retry hint
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorTryAgain;

  /// Change password: wrong old password
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get authWrongOldPassword;

  /// Login: unexpected response
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while signing in'**
  String get authLoginFailedGeneric;

  /// Select role: profile mismatch
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t determine the profile for the selected role, please sign in again'**
  String get authSelectRoleProfileMismatch;

  /// Profile switch failed because role id is missing
  ///
  /// In en, this message translates to:
  /// **'Can\'t switch role: missing role information'**
  String get authSwitchRoleMissingInfo;

  /// Shared account: retry loading role list
  ///
  /// In en, this message translates to:
  /// **'Retry loading roles'**
  String get accountRetryRoles;

  /// Add profile: load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data. Please try again.'**
  String get authAddProfileLoadFailed;

  /// Add profile: no more roles title
  ///
  /// In en, this message translates to:
  /// **'You already have all roles'**
  String get authAddProfileAllRolesTitle;

  /// Add profile: no more roles message
  ///
  /// In en, this message translates to:
  /// **'There are no other roles to add to your account'**
  String get authAddProfileAllRolesMessage;

  /// Add profile header title
  ///
  /// In en, this message translates to:
  /// **'Choose a role to add'**
  String get authAddProfileHeaderTitle;

  /// Add profile header subtitle
  ///
  /// In en, this message translates to:
  /// **'The new role will be added to your account'**
  String get authAddProfileHeaderSubtitle;

  /// Add profile: available roles section header
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE ROLES'**
  String get authAddProfileAvailableSection;

  /// Add profile: existing roles section header
  ///
  /// In en, this message translates to:
  /// **'YOUR ROLES'**
  String get authAddProfileExistingSection;

  /// Edit profile: name too short
  ///
  /// In en, this message translates to:
  /// **'Full name must be at least 2 characters'**
  String get authFullNameTooShort;

  /// Edit profile: invalid phone length
  ///
  /// In en, this message translates to:
  /// **'Phone number must have 10-11 digits'**
  String get authPhoneInvalidLength;

  /// OTP countdown
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String authOtpExpiresIn(String time);

  /// OAuth not available on local env
  ///
  /// In en, this message translates to:
  /// **'Signing in with {provider} is only available in production'**
  String authOAuthProductionOnly(String provider);

  /// OAuth launch failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with {provider}'**
  String authOAuthFailed(String provider);

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authOAuthErrorAccessDenied;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'The sign-in request was invalid. Please try again.'**
  String get authOAuthErrorInvalidRequest;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Linking accounts this way isn\'t supported yet.'**
  String get authOAuthErrorLinkUnsupported;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'This sign-in method isn\'t supported.'**
  String get authOAuthErrorUnsupportedProvider;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Your sign-in session expired. Please try again.'**
  String get authOAuthErrorInvalidState;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the sign-in provider. Please try again later.'**
  String get authOAuthErrorProvider;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'This email already has an account that isn\'t verified. Please sign in with your password first.'**
  String get authOAuthErrorAccountNotVerified;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Your social account has no email address. Please use another sign-in method.'**
  String get authOAuthErrorEmailRequired;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'The email on your social account isn\'t verified yet.'**
  String get authOAuthErrorEmailUnverified;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Please contact support.'**
  String get authOAuthErrorAccountDisabled;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get authOAuthErrorServer;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'This sign-in attempt has expired. Please sign in again.'**
  String get authOAuthErrorInvalidGrant;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'This account has been locked.'**
  String get authOAuthErrorAccountLocked;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authOAuthErrorRateLimited;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser to sign in.'**
  String get authOAuthErrorBrowserUnavailable;

  /// OAuth mobile error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with your social account. Please try again.'**
  String get authOAuthErrorGeneric;

  /// Role label: org owner
  ///
  /// In en, this message translates to:
  /// **'Organization owner'**
  String get authRoleOrgOwner;

  /// Role label: admin
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get authRoleAdmin;

  /// Role label: org admin
  ///
  /// In en, this message translates to:
  /// **'Organization admin'**
  String get authRoleOrgAdmin;

  /// Role label: org academic staff
  ///
  /// In en, this message translates to:
  /// **'Academic staff'**
  String get authRoleOrgAcademic;

  /// Role label: org accountant
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get authRoleOrgAccountant;

  /// Role description: student
  ///
  /// In en, this message translates to:
  /// **'Study, practice tests and track progress'**
  String get authRoleStudentDescription;

  /// Role description: teacher
  ///
  /// In en, this message translates to:
  /// **'Create courses, manage students'**
  String get authRoleTeacherDescription;

  /// Role description: parent
  ///
  /// In en, this message translates to:
  /// **'Follow your child\'s learning results'**
  String get authRoleParentDescription;

  /// Role description: org owner
  ///
  /// In en, this message translates to:
  /// **'Manage your education organization'**
  String get authRoleOrgOwnerDescription;

  /// Role description: admin
  ///
  /// In en, this message translates to:
  /// **'System administration'**
  String get authRoleAdminDescription;

  /// Role description: org admin
  ///
  /// In en, this message translates to:
  /// **'Run the organization alongside the owner'**
  String get authRoleOrgAdminDescription;

  /// Role description: org academic staff
  ///
  /// In en, this message translates to:
  /// **'Courses, classes, schedules and students of the organization'**
  String get authRoleOrgAcademicDescription;

  /// Role description: org accountant
  ///
  /// In en, this message translates to:
  /// **'The organization\'s finance, platform fees and reports'**
  String get authRoleOrgAccountantDescription;

  /// Validator: email required
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authValidatorEmailRequired;

  /// Validator: password required
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authValidatorPasswordRequired;

  /// Validator: password min length
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authValidatorPasswordMinLength;

  /// Validator: username required
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get authValidatorUsernameRequired;

  /// Validator: username min length
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get authValidatorUsernameMinLength;

  /// Validator: OTP required
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP code'**
  String get authValidatorOtpRequired;

  /// Validator: OTP length
  ///
  /// In en, this message translates to:
  /// **'OTP code must be 6 digits'**
  String get authValidatorOtpLength;

  /// Validator: generic required field
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String authValidatorFieldRequired(String field);

  /// Validator: default field name
  ///
  /// In en, this message translates to:
  /// **'the information'**
  String get authValidatorDefaultField;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Learn anytime, anywhere'**
  String get authCapStudentAnywhere;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Do exercises and tests'**
  String get authCapStudentTests;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Track your own progress'**
  String get authCapStudentProgress;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Follow learning progress'**
  String get authCapParentProgress;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Get notifications and reports'**
  String get authCapParentReports;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Connect with teachers'**
  String get authCapParentTeachers;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Manage classes easily'**
  String get authCapTeacherClasses;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Create and assign lessons'**
  String get authCapTeacherLessons;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Track student results'**
  String get authCapTeacherResults;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Manage the organization'**
  String get authCapOrgManage;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Manage staff'**
  String get authCapOrgStaff;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Reports and statistics'**
  String get authCapOrgReports;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Manage courses, classes and schedules'**
  String get authCapOrgClasses;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Manage students, approve absences'**
  String get authCapOrgStudents;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Track finance and platform fees'**
  String get authCapOrgFinance;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Contracts and timesheets'**
  String get authCapOrgContracts;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Your own workspace'**
  String get authCapDefaultWorkspace;

  /// Role capability
  ///
  /// In en, this message translates to:
  /// **'Appropriate access rights'**
  String get authCapDefaultAccess;

  /// Device item: no info
  ///
  /// In en, this message translates to:
  /// **'No information'**
  String get authDeviceNoInfo;

  /// Device last login: just now
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get authDeviceJustNow;

  /// Device last login minutes
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String authDeviceMinutesAgo(int count);

  /// Device last login hours
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String authDeviceHoursAgo(int count);

  /// Device last login yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get authDeviceYesterday;

  /// Device last login days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}} ago'**
  String authDeviceDaysAgo(int count);

  /// Linked account status
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get authLinkedAccountLinked;

  /// Linked account status
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get authLinkedAccountNotLinked;

  /// Linked account action: unlink
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get authLinkedAccountUnlink;

  /// Linked account action: link
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get authLinkedAccountLink;

  /// Main screen: session without role
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t determine the account\'s role.'**
  String get authInvalidSessionRole;

  /// Onboarding page 1 title
  ///
  /// In en, this message translates to:
  /// **'Master every skill'**
  String get onboardingPage1Title;

  /// Onboarding page 1 subtitle
  ///
  /// In en, this message translates to:
  /// **'Follow the right path and progress at your own pace.'**
  String get onboardingPage1Subtitle;

  /// Highlighted part of onboarding page 1 title (must be a substring of the title)
  ///
  /// In en, this message translates to:
  /// **'every skill'**
  String get onboardingPage1Highlight;

  /// Onboarding page 2 title
  ///
  /// In en, this message translates to:
  /// **'Learn by doing'**
  String get onboardingPage2Title;

  /// Onboarding page 2 subtitle
  ///
  /// In en, this message translates to:
  /// **'Turn knowledge into skills with exercises and real projects.'**
  String get onboardingPage2Subtitle;

  /// Highlighted part of onboarding page 2 title (must be a substring of the title)
  ///
  /// In en, this message translates to:
  /// **'doing'**
  String get onboardingPage2Highlight;

  /// Onboarding page 3 title
  ///
  /// In en, this message translates to:
  /// **'Grow together'**
  String get onboardingPage3Title;

  /// Onboarding page 3 subtitle
  ///
  /// In en, this message translates to:
  /// **'Connect with a community of learners and instructors.'**
  String get onboardingPage3Subtitle;

  /// Highlighted part of onboarding page 3 title (must be a substring of the title)
  ///
  /// In en, this message translates to:
  /// **'together'**
  String get onboardingPage3Highlight;

  /// Onboarding last page button
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get onboardingStartLearning;

  /// Onboarding skip button
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Default empty list title
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get commonNoData;

  /// Fallback display name when user has no name
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get commonDefaultUserName;

  /// Teacher UI: teacherNavToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get teacherNavToday;

  /// Teacher UI: teacherNavSchedule
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get teacherNavSchedule;

  /// Teacher UI: teacherNavClasses
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get teacherNavClasses;

  /// Teacher UI: teacherNavCourses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get teacherNavCourses;

  /// Teacher UI: teacherNavAccount
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get teacherNavAccount;

  /// Teacher UI: teacherWorkplaceTitle
  ///
  /// In en, this message translates to:
  /// **'Workplace'**
  String get teacherWorkplaceTitle;

  /// Teacher UI: teacherWorkplaceScopeHint
  ///
  /// In en, this message translates to:
  /// **'Classes and schedules follow your workplace. Courses and earnings always stay personal.'**
  String get teacherWorkplaceScopeHint;

  /// Teacher UI: teacherWorkplaceSearchLabel
  ///
  /// In en, this message translates to:
  /// **'Search organizations'**
  String get teacherWorkplaceSearchLabel;

  /// Teacher UI: teacherWorkplacePersonal
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get teacherWorkplacePersonal;

  /// Teacher UI: teacherWorkplaceSwitchFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t switch workplace. {error}'**
  String teacherWorkplaceSwitchFailed(String error);

  /// Teacher UI: teacherWorkplaceLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load workplace.'**
  String get teacherWorkplaceLoadFailed;

  /// Teacher UI: teacherWorkplaceReselect
  ///
  /// In en, this message translates to:
  /// **'Choose workplace again'**
  String get teacherWorkplaceReselect;

  /// Teacher UI: teacherWorkplaceErrorHint
  ///
  /// In en, this message translates to:
  /// **'You can still manage your personal info, switch roles or sign out in Account.'**
  String get teacherWorkplaceErrorHint;

  /// Teacher UI: teacherHomeGreetingName
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String teacherHomeGreetingName(String name);

  /// Teacher UI: teacherHomeInbox
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get teacherHomeInbox;

  /// Teacher UI: teacherHomeSessionCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String teacherHomeSessionCount(int count);

  /// Teacher UI: teacherHomeCompletedCount
  ///
  /// In en, this message translates to:
  /// **'{count} completed'**
  String teacherHomeCompletedCount(int count);

  /// Teacher UI: teacherHomeNextSession
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get teacherHomeNextSession;

  /// Teacher UI: teacherHomeOverlapWarning
  ///
  /// In en, this message translates to:
  /// **'Some sessions overlap. Check your schedule before starting.'**
  String get teacherHomeOverlapWarning;

  /// Teacher UI: teacherHomeTodaySchedule
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get teacherHomeTodaySchedule;

  /// Teacher UI: teacherHomeViewSchedule
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get teacherHomeViewSchedule;

  /// Teacher UI: teacherHomeEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'You have no sessions today.'**
  String get teacherHomeEmptyTitle;

  /// Teacher UI: teacherHomeEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'You can check upcoming sessions or keep preparing materials.'**
  String get teacherHomeEmptyMessage;

  /// Teacher UI: teacherHomeEmptyAction
  ///
  /// In en, this message translates to:
  /// **'View teaching schedule'**
  String get teacherHomeEmptyAction;

  /// Teacher UI: teacherHomeTeachingWork
  ///
  /// In en, this message translates to:
  /// **'Teaching tasks'**
  String get teacherHomeTeachingWork;

  /// Teacher UI: teacherTeachingProfile
  ///
  /// In en, this message translates to:
  /// **'Teaching profile'**
  String get teacherTeachingProfile;

  /// Teacher UI: teacherHomeProfileSubtitle
  ///
  /// In en, this message translates to:
  /// **'Expertise, experience and certificates'**
  String get teacherHomeProfileSubtitle;

  /// Teacher UI: teacherHomeToolsTitle
  ///
  /// In en, this message translates to:
  /// **'Teaching tools'**
  String get teacherHomeToolsTitle;

  /// Teacher UI: teacherHomeToolsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Classrooms, messaging and materials'**
  String get teacherHomeToolsSubtitle;

  /// Teacher UI: teacherHomeMyClasses
  ///
  /// In en, this message translates to:
  /// **'My classes'**
  String get teacherHomeMyClasses;

  /// Teacher UI: teacherHomeMyClassesSubtitle
  ///
  /// In en, this message translates to:
  /// **'Students & assignments'**
  String get teacherHomeMyClassesSubtitle;

  /// Teacher UI: teacherHomeAuthorCourses
  ///
  /// In en, this message translates to:
  /// **'Build courses'**
  String get teacherHomeAuthorCourses;

  /// Teacher UI: teacherHomeAuthorCoursesSubtitle
  ///
  /// In en, this message translates to:
  /// **'Your content'**
  String get teacherHomeAuthorCoursesSubtitle;

  /// Teacher UI: teacherHomeProjectedSession
  ///
  /// In en, this message translates to:
  /// **'Planned · session not created yet'**
  String get teacherHomeProjectedSession;

  /// Teacher UI: teacherHomeViewSession
  ///
  /// In en, this message translates to:
  /// **'View session'**
  String get teacherHomeViewSession;

  /// Teacher UI: teacherLoadingContent
  ///
  /// In en, this message translates to:
  /// **'Loading content'**
  String get teacherLoadingContent;

  /// Teacher UI: teacherCoursesTitle
  ///
  /// In en, this message translates to:
  /// **'Personal courses'**
  String get teacherCoursesTitle;

  /// Teacher UI: teacherCoursesManageMenu
  ///
  /// In en, this message translates to:
  /// **'Teaching management'**
  String get teacherCoursesManageMenu;

  /// Teacher UI: teacherCoursesVideoUploads
  ///
  /// In en, this message translates to:
  /// **'Video uploads'**
  String get teacherCoursesVideoUploads;

  /// Teacher UI: teacherCoursesMyContests
  ///
  /// In en, this message translates to:
  /// **'My contests'**
  String get teacherCoursesMyContests;

  /// Teacher UI: teacherCoursesCreate
  ///
  /// In en, this message translates to:
  /// **'Create course'**
  String get teacherCoursesCreate;

  /// Teacher UI: teacherCoursesTagline
  ///
  /// In en, this message translates to:
  /// **'Share your knowledge, your way.'**
  String get teacherCoursesTagline;

  /// Teacher UI: teacherCoursesEarningsTitle
  ///
  /// In en, this message translates to:
  /// **'Personal earnings'**
  String get teacherCoursesEarningsTitle;

  /// Teacher UI: teacherCoursesEarningsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Course revenue and payout account'**
  String get teacherCoursesEarningsSubtitle;

  /// Teacher UI: teacherCoursesSearchLabel
  ///
  /// In en, this message translates to:
  /// **'Search my courses'**
  String get teacherCoursesSearchLabel;

  /// Teacher UI: teacherCoursesEmptyFilteredTitle
  ///
  /// In en, this message translates to:
  /// **'No courses match the filters'**
  String get teacherCoursesEmptyFilteredTitle;

  /// Teacher UI: teacherCoursesEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Your first course'**
  String get teacherCoursesEmptyTitle;

  /// Teacher UI: teacherCoursesEmptyFilteredMessage
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the filters to see other courses.'**
  String get teacherCoursesEmptyFilteredMessage;

  /// Teacher UI: teacherCoursesEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Start with a topic you want to share. Courses always belong to your personal account, even when you work for an organization.'**
  String get teacherCoursesEmptyMessage;

  /// Teacher UI: teacherCoursesClearFilters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get teacherCoursesClearFilters;

  /// Teacher UI: teacherCoursesCreateFirst
  ///
  /// In en, this message translates to:
  /// **'Create your first course'**
  String get teacherCoursesCreateFirst;

  /// Teacher UI: teacherCoursesTotalPersonal
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}} · Personal'**
  String teacherCoursesTotalPersonal(int count);

  /// Teacher UI: teacherCoursesPageSummary
  ///
  /// In en, this message translates to:
  /// **'Page {page} · {total} courses'**
  String teacherCoursesPageSummary(int page, int total);

  /// Teacher UI: teacherPageNumber
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String teacherPageNumber(int page);

  /// Teacher UI: teacherCourseOutlineNotReady
  ///
  /// In en, this message translates to:
  /// **'Curriculum not ready'**
  String get teacherCourseOutlineNotReady;

  /// Teacher UI: teacherCourseNeedLesson
  ///
  /// In en, this message translates to:
  /// **'Add at least one lesson before submitting for review.'**
  String get teacherCourseNeedLesson;

  /// Teacher UI: teacherCourseEmptyLessons
  ///
  /// In en, this message translates to:
  /// **'Lessons without content:\n{lessons}'**
  String teacherCourseEmptyLessons(String lessons);

  /// Teacher UI: teacherCourseOpenOutline
  ///
  /// In en, this message translates to:
  /// **'Open curriculum'**
  String get teacherCourseOpenOutline;

  /// Teacher UI: teacherCourseWithdrawTitle
  ///
  /// In en, this message translates to:
  /// **'Withdraw review request?'**
  String get teacherCourseWithdrawTitle;

  /// Teacher UI: teacherCourseSubmitTitle
  ///
  /// In en, this message translates to:
  /// **'Submit course for review?'**
  String get teacherCourseSubmitTitle;

  /// Teacher UI: teacherCourseWithdrawBody
  ///
  /// In en, this message translates to:
  /// **'The course returns to draft so you can keep editing.'**
  String get teacherCourseWithdrawBody;

  /// Teacher UI: teacherCourseSubmitBody
  ///
  /// In en, this message translates to:
  /// **'The curriculum has content. It will be checked again before acceptance. You can\'t edit while it\'s pending review.'**
  String get teacherCourseSubmitBody;

  /// Teacher UI: teacherCourseDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Manage personal course'**
  String get teacherCourseDetailTitle;

  /// Teacher UI: teacherFormDiscardTitle
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get teacherFormDiscardTitle;

  /// Teacher UI: teacherFormDiscardBody
  ///
  /// In en, this message translates to:
  /// **'Unsaved content will be lost.'**
  String get teacherFormDiscardBody;

  /// Teacher UI: teacherFormDiscardConfirm
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get teacherFormDiscardConfirm;

  /// Teacher UI: teacherFormUnsaved
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes'**
  String get teacherFormUnsaved;

  /// Teacher UI: teacherFormSaving
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get teacherFormSaving;

  /// Teacher UI: teacherFormFieldRequired
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String teacherFormFieldRequired(String field);

  /// Teacher UI: teacherOutlineDeleteSectionTitle
  ///
  /// In en, this message translates to:
  /// **'Delete chapter?'**
  String get teacherOutlineDeleteSectionTitle;

  /// Teacher UI: teacherOutlineDeleteLessonTitle
  ///
  /// In en, this message translates to:
  /// **'Delete lesson?'**
  String get teacherOutlineDeleteLessonTitle;

  /// Teacher UI: teacherOutlineDeleteSectionBody
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” along with all its lessons and content. This can\'t be undone.'**
  String teacherOutlineDeleteSectionBody(String name);

  /// Teacher UI: teacherOutlineDeleteLessonBody
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” along with all its content. This can\'t be undone.'**
  String teacherOutlineDeleteLessonBody(String name);

  /// Teacher UI: teacherDelete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get teacherDelete;

  /// Teacher UI: teacherOutlineActions
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get teacherOutlineActions;

  /// Teacher UI: teacherOutlineEditInfo
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get teacherOutlineEditInfo;

  /// Teacher UI: teacherMoveUp
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get teacherMoveUp;

  /// Teacher UI: teacherMoveDown
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get teacherMoveDown;

  /// Teacher UI: teacherCourseOutline
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get teacherCourseOutline;

  /// Teacher UI: teacherOutlineReadOnlyTitle
  ///
  /// In en, this message translates to:
  /// **'View-only curriculum'**
  String get teacherOutlineReadOnlyTitle;

  /// Teacher UI: teacherOutlineReadOnlyBody
  ///
  /// In en, this message translates to:
  /// **'The curriculum is read-only due to the course\'s current status.'**
  String get teacherOutlineReadOnlyBody;

  /// Teacher UI: teacherOutlineSummary
  ///
  /// In en, this message translates to:
  /// **'{sections, plural, =1{1 chapter} other{{sections} chapters}} · {lessons, plural, =1{1 lesson} other{{lessons} lessons}}'**
  String teacherOutlineSummary(int sections, int lessons);

  /// Teacher UI: teacherOutlineHintWritable
  ///
  /// In en, this message translates to:
  /// **'Organize knowledge by chapter. Open a lesson to write its content.'**
  String get teacherOutlineHintWritable;

  /// Teacher UI: teacherOutlineHintReadOnly
  ///
  /// In en, this message translates to:
  /// **'Open each chapter to see its lessons and materials.'**
  String get teacherOutlineHintReadOnly;

  /// Teacher UI: teacherOutlineEmpty
  ///
  /// In en, this message translates to:
  /// **'No chapters yet. Add the first chapter to start building the curriculum.'**
  String get teacherOutlineEmpty;

  /// Teacher UI: teacherOutlineAddSection
  ///
  /// In en, this message translates to:
  /// **'Add chapter'**
  String get teacherOutlineAddSection;

  /// Teacher UI: teacherOutlineEditSection
  ///
  /// In en, this message translates to:
  /// **'Edit chapter'**
  String get teacherOutlineEditSection;

  /// Teacher UI: teacherOutlineAddLesson
  ///
  /// In en, this message translates to:
  /// **'Add lesson'**
  String get teacherOutlineAddLesson;

  /// Teacher UI: teacherOutlineEditLesson
  ///
  /// In en, this message translates to:
  /// **'Edit lesson'**
  String get teacherOutlineEditLesson;

  /// Teacher UI: teacherOutlineAddLessonToSection
  ///
  /// In en, this message translates to:
  /// **'Add lesson to chapter'**
  String get teacherOutlineAddLessonToSection;

  /// Teacher UI: teacherLessonContentsReadOnly
  ///
  /// In en, this message translates to:
  /// **'Read-only: the course status doesn\'t allow editing.'**
  String get teacherLessonContentsReadOnly;

  /// Teacher UI: teacherLessonContentsEmpty
  ///
  /// In en, this message translates to:
  /// **'No content yet. Add an article, video, quiz or coding exercise.'**
  String get teacherLessonContentsEmpty;

  /// Teacher UI: teacherContentArticle
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get teacherContentArticle;

  /// Teacher UI: teacherContentVideo
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get teacherContentVideo;

  /// Teacher UI: teacherContentQuiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get teacherContentQuiz;

  /// Teacher UI: teacherContentExercise
  ///
  /// In en, this message translates to:
  /// **'Coding exercise'**
  String get teacherContentExercise;

  /// Teacher UI: teacherContentLivestream
  ///
  /// In en, this message translates to:
  /// **'Livestream'**
  String get teacherContentLivestream;

  /// Teacher UI: teacherLessonContentsActions
  ///
  /// In en, this message translates to:
  /// **'Content actions'**
  String get teacherLessonContentsActions;

  /// Teacher UI: teacherLessonContentsDelete
  ///
  /// In en, this message translates to:
  /// **'Delete content'**
  String get teacherLessonContentsDelete;

  /// Teacher UI: teacherLessonContentsDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete content?'**
  String get teacherLessonContentsDeleteTitle;

  /// Teacher UI: teacherLessonContentsDeleteBody
  ///
  /// In en, this message translates to:
  /// **'Remove the content from the lesson. Linked quizzes/coding exercises are kept.'**
  String get teacherLessonContentsDeleteBody;

  /// Teacher UI: teacherCourseTagPick
  ///
  /// In en, this message translates to:
  /// **'Choose course tags'**
  String get teacherCourseTagPick;

  /// Teacher UI: teacherTagSearch
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get teacherTagSearch;

  /// Teacher UI: teacherTagSelectedCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}} selected'**
  String teacherTagSelectedCount(int count);

  /// Teacher UI: teacherTagEmpty
  ///
  /// In en, this message translates to:
  /// **'No matching tags found.'**
  String get teacherTagEmpty;

  /// Teacher UI: teacherExerciseDeleteTestcaseTitle
  ///
  /// In en, this message translates to:
  /// **'Delete test case?'**
  String get teacherExerciseDeleteTestcaseTitle;

  /// Teacher UI: teacherExerciseDeleteTestcaseBody
  ///
  /// In en, this message translates to:
  /// **'The test case will be permanently deleted.'**
  String get teacherExerciseDeleteTestcaseBody;

  /// Teacher UI: teacherExercisePick
  ///
  /// In en, this message translates to:
  /// **'Choose this exercise'**
  String get teacherExercisePick;

  /// Teacher UI: teacherExerciseIntro
  ///
  /// In en, this message translates to:
  /// **'Write the problem, then add sample and hidden test cases. The exercise is only attached to the lesson after you save the content on the previous screen.'**
  String get teacherExerciseIntro;

  /// Teacher UI: teacherExerciseCreate
  ///
  /// In en, this message translates to:
  /// **'Create coding exercise'**
  String get teacherExerciseCreate;

  /// Teacher UI: teacherExerciseLimits
  ///
  /// In en, this message translates to:
  /// **'{languages} · {seconds} s/test case · {memory} MB'**
  String teacherExerciseLimits(String languages, String seconds, String memory);

  /// Teacher UI: teacherExerciseEditSettings
  ///
  /// In en, this message translates to:
  /// **'Edit problem and settings'**
  String get teacherExerciseEditSettings;

  /// Teacher UI: teacherTestcase
  ///
  /// In en, this message translates to:
  /// **'Test cases'**
  String get teacherTestcase;

  /// Teacher UI: teacherExerciseNoTestcases
  ///
  /// In en, this message translates to:
  /// **'No test cases yet; the exercise can\'t be auto-graded.'**
  String get teacherExerciseNoTestcases;

  /// Teacher UI: teacherExerciseTestcaseTitle
  ///
  /// In en, this message translates to:
  /// **'Test case {index} · {visibility}'**
  String teacherExerciseTestcaseTitle(int index, String visibility);

  /// Teacher UI: teacherTestcaseHiddenFromStudents
  ///
  /// In en, this message translates to:
  /// **'Hidden from students'**
  String get teacherTestcaseHiddenFromStudents;

  /// Teacher UI: teacherTestcasePublicSample
  ///
  /// In en, this message translates to:
  /// **'Public sample'**
  String get teacherTestcasePublicSample;

  /// Teacher UI: teacherExerciseDeleteTestcaseTooltip
  ///
  /// In en, this message translates to:
  /// **'Delete test case {index}'**
  String teacherExerciseDeleteTestcaseTooltip(int index);

  /// Teacher UI: teacherTestcaseInput
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get teacherTestcaseInput;

  /// Teacher UI: teacherTestcaseExpected
  ///
  /// In en, this message translates to:
  /// **'Expected output'**
  String get teacherTestcaseExpected;

  /// Teacher UI: teacherTestcaseImportMany
  ///
  /// In en, this message translates to:
  /// **'Import test cases'**
  String get teacherTestcaseImportMany;

  /// Teacher UI: teacherCourseUrlInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http/https URL'**
  String get teacherCourseUrlInvalid;

  /// Teacher UI: teacherCourseCreateTitle
  ///
  /// In en, this message translates to:
  /// **'Create personal course'**
  String get teacherCourseCreateTitle;

  /// Teacher UI: teacherCourseEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit course details'**
  String get teacherCourseEditTitle;

  /// Teacher UI: teacherCourseSectionContent
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get teacherCourseSectionContent;

  /// Teacher UI: teacherCourseFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Course name'**
  String get teacherCourseFieldTitle;

  /// Teacher UI: teacherCourseTitleLength
  ///
  /// In en, this message translates to:
  /// **'Name must be 2 to 255 characters'**
  String get teacherCourseTitleLength;

  /// Teacher UI: teacherCourseFieldShortDescription
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get teacherCourseFieldShortDescription;

  /// Teacher UI: teacherCourseFieldDescription
  ///
  /// In en, this message translates to:
  /// **'Full description'**
  String get teacherCourseFieldDescription;

  /// Teacher UI: teacherCourseFieldObjectives
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get teacherCourseFieldObjectives;

  /// Teacher UI: teacherCourseFieldRequirements
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get teacherCourseFieldRequirements;

  /// Teacher UI: teacherCourseFieldAudience
  ///
  /// In en, this message translates to:
  /// **'Target audience'**
  String get teacherCourseFieldAudience;

  /// Teacher UI: teacherCourseOnePerLine
  ///
  /// In en, this message translates to:
  /// **'One item per line'**
  String get teacherCourseOnePerLine;

  /// Teacher UI: teacherCourseFieldLevel
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get teacherCourseFieldLevel;

  /// Teacher UI: teacherCourseLevelBeginner
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get teacherCourseLevelBeginner;

  /// Teacher UI: teacherCourseLevelIntermediate
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get teacherCourseLevelIntermediate;

  /// Teacher UI: teacherCourseLevelAdvanced
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get teacherCourseLevelAdvanced;

  /// Teacher UI: teacherCourseLevelAll
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get teacherCourseLevelAll;

  /// Teacher UI: teacherCourseFieldLanguage
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get teacherCourseFieldLanguage;

  /// Teacher UI: teacherCourseLanguageLength
  ///
  /// In en, this message translates to:
  /// **'Language code must be 1 to 10 characters'**
  String get teacherCourseLanguageLength;

  /// Teacher UI: teacherCourseFieldCategory
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get teacherCourseFieldCategory;

  /// Teacher UI: teacherCourseSectionMedia
  ///
  /// In en, this message translates to:
  /// **'Images and introduction'**
  String get teacherCourseSectionMedia;

  /// Teacher UI: teacherCourseFieldThumbnail
  ///
  /// In en, this message translates to:
  /// **'Cover image URL'**
  String get teacherCourseFieldThumbnail;

  /// Teacher UI: teacherCourseFieldPreviewVideo
  ///
  /// In en, this message translates to:
  /// **'Intro video URL'**
  String get teacherCourseFieldPreviewVideo;

  /// Teacher UI: teacherCourseSectionPrice
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get teacherCourseSectionPrice;

  /// Teacher UI: teacherCourseFieldFree
  ///
  /// In en, this message translates to:
  /// **'Free course'**
  String get teacherCourseFieldFree;

  /// Teacher UI: teacherCourseFieldPrice
  ///
  /// In en, this message translates to:
  /// **'Original price (VND)'**
  String get teacherCourseFieldPrice;

  /// Teacher UI: teacherCourseFieldDiscountPrice
  ///
  /// In en, this message translates to:
  /// **'Discount price (optional)'**
  String get teacherCourseFieldDiscountPrice;

  /// Teacher UI: teacherCourseDiscountPriceHelper
  ///
  /// In en, this message translates to:
  /// **'Leave empty to remove the current discount'**
  String get teacherCourseDiscountPriceHelper;

  /// Teacher UI: teacherCourseFieldDiscountEnd
  ///
  /// In en, this message translates to:
  /// **'Discount ends (optional)'**
  String get teacherCourseFieldDiscountEnd;

  /// Teacher UI: teacherCourseDiscountEndHelper
  ///
  /// In en, this message translates to:
  /// **'Uses device time. The end date is removed when the discount is removed.'**
  String get teacherCourseDiscountEndHelper;

  /// Teacher UI: teacherCoursePickDateTime
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get teacherCoursePickDateTime;

  /// Teacher UI: teacherCourseSectionLearning
  ///
  /// In en, this message translates to:
  /// **'Learning mode'**
  String get teacherCourseSectionLearning;

  /// Teacher UI: teacherCourseFieldSequential
  ///
  /// In en, this message translates to:
  /// **'Learn in order'**
  String get teacherCourseFieldSequential;

  /// Teacher UI: teacherCourseSequentialHint
  ///
  /// In en, this message translates to:
  /// **'Students finish a lesson before the next one unlocks.'**
  String get teacherCourseSequentialHint;

  /// Teacher UI: teacherCourseFieldMinVideo
  ///
  /// In en, this message translates to:
  /// **'Minimum video watch rate (%)'**
  String get teacherCourseFieldMinVideo;

  /// Teacher UI: teacherCourseMinVideoRange
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 100'**
  String get teacherCourseMinVideoRange;

  /// Teacher UI: teacherCourseSaveNote
  ///
  /// In en, this message translates to:
  /// **'Saving details doesn\'t submit for review. You can build the curriculum, then submit from the course management page.'**
  String get teacherCourseSaveNote;

  /// Teacher UI: teacherQuizEditorTitle
  ///
  /// In en, this message translates to:
  /// **'Build quiz'**
  String get teacherQuizEditorTitle;

  /// Teacher UI: teacherQuizPick
  ///
  /// In en, this message translates to:
  /// **'Choose this quiz'**
  String get teacherQuizPick;

  /// Teacher UI: teacherQuizIntro
  ///
  /// In en, this message translates to:
  /// **'Create the settings first, then add questions. The quiz is only attached to the lesson content after you save on the previous screen.'**
  String get teacherQuizIntro;

  /// Teacher UI: teacherQuizCreate
  ///
  /// In en, this message translates to:
  /// **'Create quiz'**
  String get teacherQuizCreate;

  /// Teacher UI: teacherQuizSummary
  ///
  /// In en, this message translates to:
  /// **'Pass: {pass}% · Up to {attempts} attempts'**
  String teacherQuizSummary(String pass, String attempts);

  /// Teacher UI: teacherQuizUnlimited
  ///
  /// In en, this message translates to:
  /// **'unlimited'**
  String get teacherQuizUnlimited;

  /// Teacher UI: teacherQuizEditSettings
  ///
  /// In en, this message translates to:
  /// **'Edit quiz settings'**
  String get teacherQuizEditSettings;

  /// Teacher UI: teacherQuizNoQuestions
  ///
  /// In en, this message translates to:
  /// **'No questions yet. Students can\'t take this quiz.'**
  String get teacherQuizNoQuestions;

  /// Teacher UI: teacherQuizQuestionMeta
  ///
  /// In en, this message translates to:
  /// **'{points} points · {type}'**
  String teacherQuizQuestionMeta(String points, String type);

  /// Teacher UI: teacherQuizQuestionActions
  ///
  /// In en, this message translates to:
  /// **'Question actions'**
  String get teacherQuizQuestionActions;

  /// Teacher UI: teacherQuizEditQuestion
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get teacherQuizEditQuestion;

  /// Teacher UI: teacherQuizDeleteQuestion
  ///
  /// In en, this message translates to:
  /// **'Delete question'**
  String get teacherQuizDeleteQuestion;

  /// Teacher UI: teacherQuizDeleteQuestionTitle
  ///
  /// In en, this message translates to:
  /// **'Delete question?'**
  String get teacherQuizDeleteQuestionTitle;

  /// Teacher UI: teacherQuizDeleteQuestionBody
  ///
  /// In en, this message translates to:
  /// **'The question and its answers will be removed from the quiz.'**
  String get teacherQuizDeleteQuestionBody;

  /// Teacher UI: teacherQuizExplanation
  ///
  /// In en, this message translates to:
  /// **'Explanation: {text}'**
  String teacherQuizExplanation(String text);

  /// Teacher UI: teacherQuizAddQuestion
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get teacherQuizAddQuestion;

  /// Teacher UI: teacherQuestionTypeSingle
  ///
  /// In en, this message translates to:
  /// **'Single answer'**
  String get teacherQuestionTypeSingle;

  /// Teacher UI: teacherQuestionTypeMultiple
  ///
  /// In en, this message translates to:
  /// **'Multiple answers'**
  String get teacherQuestionTypeMultiple;

  /// Teacher UI: teacherQuestionTypeTrueFalse
  ///
  /// In en, this message translates to:
  /// **'True / False'**
  String get teacherQuestionTypeTrueFalse;

  /// Teacher UI: teacherQuestionTypeFillBlank
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get teacherQuestionTypeFillBlank;

  /// Teacher UI: teacherQuestionTypeEssay
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get teacherQuestionTypeEssay;

  /// Teacher UI: teacherQuestionAnswersRequired
  ///
  /// In en, this message translates to:
  /// **'Fill in all answers'**
  String get teacherQuestionAnswersRequired;

  /// Teacher UI: teacherQuestionExactlyOneCorrect
  ///
  /// In en, this message translates to:
  /// **'Select exactly one correct answer'**
  String get teacherQuestionExactlyOneCorrect;

  /// Teacher UI: teacherQuestionTrueFalseTwo
  ///
  /// In en, this message translates to:
  /// **'True/false questions need two answers'**
  String get teacherQuestionTrueFalseTwo;

  /// Teacher UI: teacherQuestionAtLeastOneCorrect
  ///
  /// In en, this message translates to:
  /// **'Select at least one correct answer'**
  String get teacherQuestionAtLeastOneCorrect;

  /// Teacher UI: teacherQuestionField
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get teacherQuestionField;

  /// Teacher UI: teacherQuestionTypeField
  ///
  /// In en, this message translates to:
  /// **'Question type'**
  String get teacherQuestionTypeField;

  /// Teacher UI: teacherQuestionPoints
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get teacherQuestionPoints;

  /// Teacher UI: teacherQuestionPointsPositive
  ///
  /// In en, this message translates to:
  /// **'Points must be greater than 0'**
  String get teacherQuestionPointsPositive;

  /// Teacher UI: teacherQuestionEssayNote
  ///
  /// In en, this message translates to:
  /// **'The backend doesn\'t support manual grading of essay questions in quizzes yet. Don\'t use this to promise manual grading.'**
  String get teacherQuestionEssayNote;

  /// Teacher UI: teacherQuestionAcceptedAnswers
  ///
  /// In en, this message translates to:
  /// **'Accepted answers'**
  String get teacherQuestionAcceptedAnswers;

  /// Teacher UI: teacherQuestionMarkCorrect
  ///
  /// In en, this message translates to:
  /// **'Mark the correct answers'**
  String get teacherQuestionMarkCorrect;

  /// Teacher UI: teacherQuestionAnswer
  ///
  /// In en, this message translates to:
  /// **'Answer {index}'**
  String teacherQuestionAnswer(int index);

  /// Teacher UI: teacherQuestionDeleteAnswer
  ///
  /// In en, this message translates to:
  /// **'Delete answer {index}'**
  String teacherQuestionDeleteAnswer(int index);

  /// Teacher UI: teacherQuestionAddAnswer
  ///
  /// In en, this message translates to:
  /// **'Add answer'**
  String get teacherQuestionAddAnswer;

  /// Teacher UI: teacherQuestionExplanation
  ///
  /// In en, this message translates to:
  /// **'Answer explanation'**
  String get teacherQuestionExplanation;

  /// Teacher UI: teacherExercisePositiveInt
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number greater than 0'**
  String get teacherExercisePositiveInt;

  /// Teacher UI: teacherExerciseSettingsTitle
  ///
  /// In en, this message translates to:
  /// **'Coding problem'**
  String get teacherExerciseSettingsTitle;

  /// Teacher UI: teacherExerciseFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Problem name'**
  String get teacherExerciseFieldTitle;

  /// Teacher UI: teacherNameLength3
  ///
  /// In en, this message translates to:
  /// **'Name must be 3 to 255 characters'**
  String get teacherNameLength3;

  /// Teacher UI: teacherExerciseFieldDescription
  ///
  /// In en, this message translates to:
  /// **'Problem description'**
  String get teacherExerciseFieldDescription;

  /// Teacher UI: teacherExerciseFieldDifficulty
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get teacherExerciseFieldDifficulty;

  /// Teacher UI: teacherExerciseFieldLanguages
  ///
  /// In en, this message translates to:
  /// **'Programming languages'**
  String get teacherExerciseFieldLanguages;

  /// Teacher UI: teacherExerciseLanguagesHelper
  ///
  /// In en, this message translates to:
  /// **'Comma-separated language codes: python, go, javascript'**
  String get teacherExerciseLanguagesHelper;

  /// Teacher UI: teacherExerciseLanguagesError
  ///
  /// In en, this message translates to:
  /// **'Enter at least one language code; no blanks between commas'**
  String get teacherExerciseLanguagesError;

  /// Teacher UI: teacherExerciseFieldStarter
  ///
  /// In en, this message translates to:
  /// **'Starter code'**
  String get teacherExerciseFieldStarter;

  /// Teacher UI: teacherExerciseFieldTimeLimit
  ///
  /// In en, this message translates to:
  /// **'Time limit per test case (seconds)'**
  String get teacherExerciseFieldTimeLimit;

  /// Teacher UI: teacherExerciseFieldMemory
  ///
  /// In en, this message translates to:
  /// **'Memory limit (MB)'**
  String get teacherExerciseFieldMemory;

  /// Teacher UI: teacherExerciseFieldPass
  ///
  /// In en, this message translates to:
  /// **'Test cases required to pass (%)'**
  String get teacherExerciseFieldPass;

  /// Teacher UI: teacherRange1To100
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 100'**
  String get teacherRange1To100;

  /// Teacher UI: teacherRange0To100
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to 100'**
  String get teacherRange0To100;

  /// Teacher UI: teacherFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get teacherFieldTitle;

  /// Teacher UI: teacherTitleLength2
  ///
  /// In en, this message translates to:
  /// **'Enter 2 to 255 characters'**
  String get teacherTitleLength2;

  /// Teacher UI: teacherFieldDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get teacherFieldDescription;

  /// Teacher UI: teacherLessonFieldMinutes
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get teacherLessonFieldMinutes;

  /// Teacher UI: teacherLessonMinutesError
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative number of minutes'**
  String get teacherLessonMinutesError;

  /// Teacher UI: teacherLessonFieldPreview
  ///
  /// In en, this message translates to:
  /// **'Allow preview'**
  String get teacherLessonFieldPreview;

  /// Teacher UI: teacherLessonFieldMandatory
  ///
  /// In en, this message translates to:
  /// **'Required lesson'**
  String get teacherLessonFieldMandatory;

  /// Teacher UI: teacherQuizSettingsTitle
  ///
  /// In en, this message translates to:
  /// **'Quiz settings'**
  String get teacherQuizSettingsTitle;

  /// Teacher UI: teacherQuizFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Quiz name'**
  String get teacherQuizFieldTitle;

  /// Teacher UI: teacherQuizFieldPass
  ///
  /// In en, this message translates to:
  /// **'Passing score (%)'**
  String get teacherQuizFieldPass;

  /// Teacher UI: teacherQuizFieldAttempts
  ///
  /// In en, this message translates to:
  /// **'Maximum attempts'**
  String get teacherQuizFieldAttempts;

  /// Teacher UI: teacherQuizFieldTimeLimit
  ///
  /// In en, this message translates to:
  /// **'Time limit (minutes, optional)'**
  String get teacherQuizFieldTimeLimit;

  /// Teacher UI: teacherQuizMinutesError
  ///
  /// In en, this message translates to:
  /// **'Enter minutes greater than 0'**
  String get teacherQuizMinutesError;

  /// Teacher UI: teacherQuizShuffleQuestions
  ///
  /// In en, this message translates to:
  /// **'Shuffle questions'**
  String get teacherQuizShuffleQuestions;

  /// Teacher UI: teacherQuizShuffleAnswers
  ///
  /// In en, this message translates to:
  /// **'Shuffle answers'**
  String get teacherQuizShuffleAnswers;

  /// Teacher UI: teacherQuizShowCorrect
  ///
  /// In en, this message translates to:
  /// **'Show answers after submission'**
  String get teacherQuizShowCorrect;

  /// Teacher UI: teacherTestcaseImportTitle
  ///
  /// In en, this message translates to:
  /// **'Import test cases (JSON)'**
  String get teacherTestcaseImportTitle;

  /// Teacher UI: teacherTestcaseJsonField
  ///
  /// In en, this message translates to:
  /// **'Test case JSON array'**
  String get teacherTestcaseJsonField;

  /// Teacher UI: teacherTestcaseJsonInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON; check input, expected_output, is_hidden and display_order'**
  String get teacherTestcaseJsonInvalid;

  /// Teacher UI: teacherTestcaseHideField
  ///
  /// In en, this message translates to:
  /// **'Hide test case from students'**
  String get teacherTestcaseHideField;

  /// Teacher UI: teacherTestcaseHideHint
  ///
  /// In en, this message translates to:
  /// **'Hidden test cases are still used for grading.'**
  String get teacherTestcaseHideHint;

  /// Teacher UI: teacherArticlePreviewNote
  ///
  /// In en, this message translates to:
  /// **'Text preview · HTML formatting is kept when saved'**
  String get teacherArticlePreviewNote;

  /// Teacher UI: teacherResourceQuizTitle
  ///
  /// In en, this message translates to:
  /// **'Quizzes in lesson'**
  String get teacherResourceQuizTitle;

  /// Teacher UI: teacherResourceExerciseTitle
  ///
  /// In en, this message translates to:
  /// **'Coding exercise library'**
  String get teacherResourceExerciseTitle;

  /// Teacher UI: teacherResourceEmpty
  ///
  /// In en, this message translates to:
  /// **'No matching content. Go back to create new content.'**
  String get teacherResourceEmpty;

  /// Teacher UI: teacherResourceQuestionCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String teacherResourceQuestionCount(int count);

  /// Teacher UI: teacherContentAddTitle
  ///
  /// In en, this message translates to:
  /// **'Add {type}'**
  String teacherContentAddTitle(String type);

  /// Teacher UI: teacherContentEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit {type}'**
  String teacherContentEditTitle(String type);

  /// Teacher UI: teacherContentFieldTitle
  ///
  /// In en, this message translates to:
  /// **'Content title'**
  String get teacherContentFieldTitle;

  /// Teacher UI: teacherContentFieldArticle
  ///
  /// In en, this message translates to:
  /// **'Article content (HTML)'**
  String get teacherContentFieldArticle;

  /// Teacher UI: teacherContentArticleRequired
  ///
  /// In en, this message translates to:
  /// **'Enter the article content'**
  String get teacherContentArticleRequired;

  /// Teacher UI: teacherContentArticleMax
  ///
  /// In en, this message translates to:
  /// **'Up to 200,000 characters'**
  String get teacherContentArticleMax;

  /// Teacher UI: teacherContentArticleHelper
  ///
  /// In en, this message translates to:
  /// **'HTML supported; e.g. <h2>Title</h2><p>Content</p>'**
  String get teacherContentArticleHelper;

  /// Teacher UI: teacherContentClosePreview
  ///
  /// In en, this message translates to:
  /// **'Close preview'**
  String get teacherContentClosePreview;

  /// Teacher UI: teacherContentPreviewArticle
  ///
  /// In en, this message translates to:
  /// **'Preview article'**
  String get teacherContentPreviewArticle;

  /// Teacher UI: teacherContentUploadVideo
  ///
  /// In en, this message translates to:
  /// **'Upload video from device'**
  String get teacherContentUploadVideo;

  /// Teacher UI: teacherContentFieldVideoUrl
  ///
  /// In en, this message translates to:
  /// **'Uploaded video URL'**
  String get teacherContentFieldVideoUrl;

  /// Teacher UI: teacherContentVideoUrlHelper
  ///
  /// In en, this message translates to:
  /// **'Use a URL owned by your account. The server checks ownership.'**
  String get teacherContentVideoUrlHelper;

  /// Teacher UI: teacherContentFieldSubtitle
  ///
  /// In en, this message translates to:
  /// **'VTT subtitle URL (optional)'**
  String get teacherContentFieldSubtitle;

  /// Teacher UI: teacherContentSubtitleHelper
  ///
  /// In en, this message translates to:
  /// **'Leave empty to remove subtitles'**
  String get teacherContentSubtitleHelper;

  /// Teacher UI: teacherContentFieldDuration
  ///
  /// In en, this message translates to:
  /// **'Duration (seconds)'**
  String get teacherContentFieldDuration;

  /// Teacher UI: teacherContentDurationError
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative number of seconds'**
  String get teacherContentDurationError;

  /// Teacher UI: teacherContentResourceRequired
  ///
  /// In en, this message translates to:
  /// **'Choose content before saving'**
  String get teacherContentResourceRequired;

  /// Teacher UI: teacherContentResourceNone
  ///
  /// In en, this message translates to:
  /// **'No content selected'**
  String get teacherContentResourceNone;

  /// Teacher UI: teacherContentResourceSelected
  ///
  /// In en, this message translates to:
  /// **'Linked content selected'**
  String get teacherContentResourceSelected;

  /// Teacher UI: teacherContentPickLibrary
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get teacherContentPickLibrary;

  /// Teacher UI: teacherContentAuthorNew
  ///
  /// In en, this message translates to:
  /// **'Create new content'**
  String get teacherContentAuthorNew;

  /// Teacher UI: teacherContentEditSelected
  ///
  /// In en, this message translates to:
  /// **'Edit selected content'**
  String get teacherContentEditSelected;

  /// Teacher UI: teacherContentAttachNote
  ///
  /// In en, this message translates to:
  /// **'Content is attached to the lesson only when you tap Save.'**
  String get teacherContentAttachNote;

  /// Teacher UI: teacherContentLivestreamNote
  ///
  /// In en, this message translates to:
  /// **'Livestream content is created in the curriculum. Class links and schedules are managed under classes; saving this content doesn\'t create a session.'**
  String get teacherContentLivestreamNote;

  /// Teacher UI: teacherContentFieldMandatory
  ///
  /// In en, this message translates to:
  /// **'Required content'**
  String get teacherContentFieldMandatory;

  /// Teacher UI: teacherCourseLessonCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String teacherCourseLessonCount(int count);

  /// Teacher UI: teacherCourseStudentCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String teacherCourseStudentCount(int count);

  /// Teacher UI: teacherEnrollmentsTitle
  ///
  /// In en, this message translates to:
  /// **'Course students'**
  String get teacherEnrollmentsTitle;

  /// Teacher UI: teacherEnrollmentsEmpty
  ///
  /// In en, this message translates to:
  /// **'No students have enrolled in this course yet.'**
  String get teacherEnrollmentsEmpty;

  /// Teacher UI: teacherEnrollmentsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Progress {progress}%\nEnrolled: {date}'**
  String teacherEnrollmentsSubtitle(String progress, String date);

  /// Teacher UI: teacherEnrollmentsPageSummary
  ///
  /// In en, this message translates to:
  /// **'Page {page} · {total} students'**
  String teacherEnrollmentsPageSummary(int page, int total);

  /// Teacher UI: teacherLessonMinutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String teacherLessonMinutes(String minutes);

  /// Teacher UI: teacherLessonPreview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get teacherLessonPreview;

  /// Teacher UI: teacherLessonOpenContent
  ///
  /// In en, this message translates to:
  /// **'Open lesson content'**
  String get teacherLessonOpenContent;

  /// Teacher UI: teacherCourseManage
  ///
  /// In en, this message translates to:
  /// **'Manage course'**
  String get teacherCourseManage;

  /// Teacher UI: teacherCourseInfoAndPrice
  ///
  /// In en, this message translates to:
  /// **'Details and price'**
  String get teacherCourseInfoAndPrice;

  /// Teacher UI: teacherCourseInfoWritable
  ///
  /// In en, this message translates to:
  /// **'Course name, objectives, cover image and fee'**
  String get teacherCourseInfoWritable;

  /// Teacher UI: teacherCourseReadOnlyByStatus
  ///
  /// In en, this message translates to:
  /// **'Read-only due to the course\'s current status'**
  String get teacherCourseReadOnlyByStatus;

  /// Teacher UI: teacherCourseEnrolledTitle
  ///
  /// In en, this message translates to:
  /// **'Enrolled students'**
  String get teacherCourseEnrolledTitle;

  /// Teacher UI: teacherCourseEnrolledSubtitle
  ///
  /// In en, this message translates to:
  /// **'Track students and learning progress'**
  String get teacherCourseEnrolledSubtitle;

  /// Teacher UI: teacherCourseOutlineWritable
  ///
  /// In en, this message translates to:
  /// **'Build each chapter, lesson and material for your course.'**
  String get teacherCourseOutlineWritable;

  /// Teacher UI: teacherCourseOutlineReadOnly
  ///
  /// In en, this message translates to:
  /// **'View existing chapters, lessons and content.'**
  String get teacherCourseOutlineReadOnly;

  /// Teacher UI: teacherReviewTitle
  ///
  /// In en, this message translates to:
  /// **'Review status'**
  String get teacherReviewTitle;

  /// Teacher UI: teacherReviewRejectionReason
  ///
  /// In en, this message translates to:
  /// **'Rejection reason: {reason}'**
  String teacherReviewRejectionReason(String reason);

  /// Teacher UI: teacherReviewPendingHint
  ///
  /// In en, this message translates to:
  /// **'The course is pending review. Withdraw the request if you need to edit.'**
  String get teacherReviewPendingHint;

  /// Teacher UI: teacherReviewArchivedHint
  ///
  /// In en, this message translates to:
  /// **'The course is archived; content is read-only.'**
  String get teacherReviewArchivedHint;

  /// Teacher UI: teacherReviewDraftHint
  ///
  /// In en, this message translates to:
  /// **'Complete the details and curriculum before submitting. The course is published only after approval.'**
  String get teacherReviewDraftHint;

  /// Teacher UI: teacherProcessing
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get teacherProcessing;

  /// Teacher UI: teacherReviewWithdraw
  ///
  /// In en, this message translates to:
  /// **'Withdraw review request'**
  String get teacherReviewWithdraw;

  /// Teacher UI: teacherReviewSubmit
  ///
  /// In en, this message translates to:
  /// **'Check and submit for review'**
  String get teacherReviewSubmit;

  /// Teacher UI: teacherCourseContinueEditing
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get teacherCourseContinueEditing;

  /// teacherSessionOverdue
  ///
  /// In en, this message translates to:
  /// **'Overdue · Not started'**
  String get teacherSessionOverdue;

  /// teacherSessionProjected
  ///
  /// In en, this message translates to:
  /// **'Planned · session not created'**
  String get teacherSessionProjected;

  /// teacherScheduleFilterTitle
  ///
  /// In en, this message translates to:
  /// **'Filter by class'**
  String get teacherScheduleFilterTitle;

  /// teacherScheduleAllClasses
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get teacherScheduleAllClasses;

  /// teacherScheduleSelectedClass
  ///
  /// In en, this message translates to:
  /// **'Selected class'**
  String get teacherScheduleSelectedClass;

  /// teacherScheduleWeek
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get teacherScheduleWeek;

  /// teacherScheduleMonth
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get teacherScheduleMonth;

  /// teacherScheduleOptions
  ///
  /// In en, this message translates to:
  /// **'Schedule options'**
  String get teacherScheduleOptions;

  /// teacherScheduleReminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get teacherScheduleReminders;

  /// teacherScheduleReload
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get teacherScheduleReload;

  /// teacherSchedulePrevious
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get teacherSchedulePrevious;

  /// teacherScheduleNext
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get teacherScheduleNext;

  /// teacherScheduleToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get teacherScheduleToday;

  /// teacherScheduleWeekdayMon
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get teacherScheduleWeekdayMon;

  /// teacherScheduleWeekdayTue
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get teacherScheduleWeekdayTue;

  /// teacherScheduleWeekdayWed
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get teacherScheduleWeekdayWed;

  /// teacherScheduleWeekdayThu
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get teacherScheduleWeekdayThu;

  /// teacherScheduleWeekdayFri
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get teacherScheduleWeekdayFri;

  /// teacherScheduleWeekdaySat
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get teacherScheduleWeekdaySat;

  /// teacherScheduleWeekdaySun
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get teacherScheduleWeekdaySun;

  /// teacherScheduleSessionCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String teacherScheduleSessionCount(int count);

  /// teacherScheduleDaySummary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 teaching session} other{{count} teaching sessions}} · {date}'**
  String teacherScheduleDaySummary(int count, String date);

  /// teacherScheduleEmptyDay
  ///
  /// In en, this message translates to:
  /// **'No matching teaching sessions on this day.'**
  String get teacherScheduleEmptyDay;

  /// Schedule header title
  ///
  /// In en, this message translates to:
  /// **'Your child\'s schedule'**
  String get parentScheduleTitle;

  /// Menu: share session
  ///
  /// In en, this message translates to:
  /// **'Share session'**
  String get parentSessionShareMenu;

  /// Bottom bar: message teacher
  ///
  /// In en, this message translates to:
  /// **'Message teacher'**
  String get parentSessionMessageTeacher;

  /// Session status ended
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get parentSessionStatusEnded;

  /// Session status rescheduled
  ///
  /// In en, this message translates to:
  /// **'Rescheduled'**
  String get parentSessionStatusRescheduled;

  /// teacherScheduleCheckRange
  ///
  /// In en, this message translates to:
  /// **'Check the end time and date range.'**
  String get teacherScheduleCheckRange;

  /// teacherScheduleReadOnly
  ///
  /// In en, this message translates to:
  /// **'This class is read-only or you don\'t have permission to edit the schedule.'**
  String get teacherScheduleReadOnly;

  /// teacherScheduleUnsavedTitle
  ///
  /// In en, this message translates to:
  /// **'Unsaved schedule'**
  String get teacherScheduleUnsavedTitle;

  /// teacherScheduleUnsavedMessage
  ///
  /// In en, this message translates to:
  /// **'Discard changes and go back?'**
  String get teacherScheduleUnsavedMessage;

  /// teacherScheduleKeepEditing
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get teacherScheduleKeepEditing;

  /// teacherScheduleDiscard
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get teacherScheduleDiscard;

  /// teacherScheduleGenerateTitle
  ///
  /// In en, this message translates to:
  /// **'Generate sessions from recurring schedule'**
  String get teacherScheduleGenerateTitle;

  /// teacherScheduleRecurringTitle
  ///
  /// In en, this message translates to:
  /// **'Recurring teaching schedule'**
  String get teacherScheduleRecurringTitle;

  /// teacherScheduleSessionInfoTitle
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get teacherScheduleSessionInfoTitle;

  /// teacherScheduleWeekdayLabel
  ///
  /// In en, this message translates to:
  /// **'Day of week'**
  String get teacherScheduleWeekdayLabel;

  /// teacherScheduleSunday
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get teacherScheduleSunday;

  /// teacherScheduleFromDate
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get teacherScheduleFromDate;

  /// teacherScheduleSessionDate
  ///
  /// In en, this message translates to:
  /// **'Session date'**
  String get teacherScheduleSessionDate;

  /// teacherScheduleToDate
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get teacherScheduleToDate;

  /// teacherScheduleRequired
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get teacherScheduleRequired;

  /// teacherScheduleNoLimit
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get teacherScheduleNoLimit;

  /// teacherScheduleStart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get teacherScheduleStart;

  /// teacherScheduleEnd
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get teacherScheduleEnd;

  /// teacherScheduleRoom
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get teacherScheduleRoom;

  /// teacherScheduleTopic
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get teacherScheduleTopic;

  /// teacherScheduleNotes
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get teacherScheduleNotes;

  /// teacherScheduleSaveFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. {error}'**
  String teacherScheduleSaveFailed(String error);

  /// teacherScheduleGenerate
  ///
  /// In en, this message translates to:
  /// **'Generate sessions'**
  String get teacherScheduleGenerate;

  /// teacherScheduleSave
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get teacherScheduleSave;

  /// Student UI: {count} courses
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String studentAllCoursesCount(int count);

  /// Student UI: Recently studied
  ///
  /// In en, this message translates to:
  /// **'Recently studied'**
  String get studentAllCoursesSortRecent;

  /// Student UI: Highest progress
  ///
  /// In en, this message translates to:
  /// **'Highest progress'**
  String get studentAllCoursesSortProgress;

  /// Student UI: Name A - Z
  ///
  /// In en, this message translates to:
  /// **'Name A - Z'**
  String get studentAllCoursesSortTitle;

  /// Student UI: OVERALL LEARNING PROGRESS
  ///
  /// In en, this message translates to:
  /// **'OVERALL LEARNING PROGRESS'**
  String get studentAllCoursesOverviewLabel;

  /// Student UI: Total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get studentAllCoursesStatTotal;

  /// Student UI: Search by course or instructor name...
  ///
  /// In en, this message translates to:
  /// **'Search by course or instructor name...'**
  String get studentAllCoursesSearchHint;

  /// Student UI: All ({count})
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String studentAllCoursesFilterAll(int count);

  /// Student UI: In progress ({count})
  ///
  /// In en, this message translates to:
  /// **'In progress ({count})'**
  String studentAllCoursesFilterInProgress(int count);

  /// Student UI: Completed ({count})
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String studentAllCoursesFilterCompleted(int count);

  /// Student UI: No matching courses found
  ///
  /// In en, this message translates to:
  /// **'No matching courses found'**
  String get studentCoursesNoMatchTitle;

  /// Student UI: Try changing the keyword or status filter.
  ///
  /// In en, this message translates to:
  /// **'Try changing the keyword or status filter.'**
  String get studentAllCoursesNoMatchSubtitle;

  /// Student UI: No courses yet
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get studentAllCoursesEmptyTitle;

  /// Student UI: You haven't enrolled in any courses. Explore the course library to start your learning journey!
  ///
  /// In en, this message translates to:
  /// **'You haven\'t enrolled in any courses. Explore the course library to start your learning journey!'**
  String get studentAllCoursesEmptySubtitle;

  /// Student UI: Most popular
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get studentExploreSortPopular;

  /// Student UI: Newest
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get studentExploreSortNewest;

  /// Student UI: Top rated
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get studentExploreSortRating;

  /// Student UI: Price: Low to High
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get studentExploreSortPriceLow;

  /// Student UI: Price: High to Low
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get studentExploreSortPriceHigh;

  /// Student UI: 🎁 Free
  ///
  /// In en, this message translates to:
  /// **'🎁 Free'**
  String get studentExplorePriceFree;

  /// Student UI: 💳 Paid
  ///
  /// In en, this message translates to:
  /// **'💳 Paid'**
  String get studentExplorePricePaid;

  /// Student UI: Unable to load courses
  ///
  /// In en, this message translates to:
  /// **'Unable to load courses'**
  String get studentExploreLoadError;

  /// Student UI: Search courses, instructors, skills...
  ///
  /// In en, this message translates to:
  /// **'Search courses, instructors, skills...'**
  String get studentExploreSearchHint;

  /// Student UI: FEATURED COURSE
  ///
  /// In en, this message translates to:
  /// **'FEATURED COURSE'**
  String get studentExploreFeaturedBadge;

  /// Student UI: {count} lessons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String studentLessonCount(int count);

  /// Student UI: Try another keyword or remove some of the current filters.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or remove some of the current filters.'**
  String get studentExploreNoMatchSubtitle;

  /// Student UI: Reset filters
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get studentExploreResetFilters;

  /// Student UI: All levels
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get studentExploreLevelAll;

  /// Student UI: {count} lessons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String studentLessonCountShort(int count);

  /// teacherSessionCancelTitle
  ///
  /// In en, this message translates to:
  /// **'Cancel session?'**
  String get teacherSessionCancelTitle;

  /// teacherSessionCancelReason
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason'**
  String get teacherSessionCancelReason;

  /// teacherSessionCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get teacherSessionCancel;

  /// teacherSessionDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get teacherSessionDetailTitle;

  /// teacherSessionProjectedSchedule
  ///
  /// In en, this message translates to:
  /// **'Planned schedule · session not created'**
  String get teacherSessionProjectedSchedule;

  /// teacherSessionContent
  ///
  /// In en, this message translates to:
  /// **'Session content'**
  String get teacherSessionContent;

  /// teacherSessionRoom
  ///
  /// In en, this message translates to:
  /// **'Room: {room}'**
  String teacherSessionRoom(String room);

  /// teacherSessionCancelledReason
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason: {reason}'**
  String teacherSessionCancelledReason(String reason);

  /// teacherSessionNoReason
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get teacherSessionNoReason;

  /// teacherSessionArchived
  ///
  /// In en, this message translates to:
  /// **'This class is archived and is view-only.'**
  String get teacherSessionArchived;

  /// teacherSessionAttendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherSessionAttendance;

  /// teacherSessionCreateForAttendance
  ///
  /// In en, this message translates to:
  /// **'Create session to take attendance'**
  String get teacherSessionCreateForAttendance;

  /// teacherSessionViewClass
  ///
  /// In en, this message translates to:
  /// **'View class and students'**
  String get teacherSessionViewClass;

  /// teacherSessionManage
  ///
  /// In en, this message translates to:
  /// **'Manage session'**
  String get teacherSessionManage;

  /// teacherSessionEdit
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get teacherSessionEdit;

  /// teacherSessionUpdating
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get teacherSessionUpdating;

  /// teacherSessionViewLiveRoom
  ///
  /// In en, this message translates to:
  /// **'View online classroom'**
  String get teacherSessionViewLiveRoom;

  /// teacherSessionClassLiveSessions
  ///
  /// In en, this message translates to:
  /// **'Class online sessions'**
  String get teacherSessionClassLiveSessions;

  /// teacherSessionUpdateFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update: {error}'**
  String teacherSessionUpdateFailed(String error);

  /// teacherAttendancePresent
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get teacherAttendancePresent;

  /// teacherAttendanceAbsent
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get teacherAttendanceAbsent;

  /// teacherAttendanceLate
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teacherAttendanceLate;

  /// teacherAttendanceExcused
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get teacherAttendanceExcused;

  /// teacherAttendanceSaved
  ///
  /// In en, this message translates to:
  /// **'Attendance saved.'**
  String get teacherAttendanceSaved;

  /// teacherAttendanceUnsavedTitle
  ///
  /// In en, this message translates to:
  /// **'Unsaved attendance'**
  String get teacherAttendanceUnsavedTitle;

  /// teacherAttendanceUnsavedMessage
  ///
  /// In en, this message translates to:
  /// **'Save attendance before leaving the session?'**
  String get teacherAttendanceUnsavedMessage;

  /// teacherAttendanceSaveAndBack
  ///
  /// In en, this message translates to:
  /// **'Save and go back'**
  String get teacherAttendanceSaveAndBack;

  /// teacherAttendanceOverwriteTitle
  ///
  /// In en, this message translates to:
  /// **'Overwrite selected attendance?'**
  String get teacherAttendanceOverwriteTitle;

  /// teacherAttendanceOverwriteMessage
  ///
  /// In en, this message translates to:
  /// **'Marked statuses will change to Present. Changes are only recorded when you tap Save.'**
  String get teacherAttendanceOverwriteMessage;

  /// teacherAttendanceMarkAll
  ///
  /// In en, this message translates to:
  /// **'Mark all'**
  String get teacherAttendanceMarkAll;

  /// teacherAttendanceNoteTitle
  ///
  /// In en, this message translates to:
  /// **'Note · {name}'**
  String teacherAttendanceNoteTitle(String name);

  /// teacherAttendanceNoteLabel
  ///
  /// In en, this message translates to:
  /// **'Attendance note'**
  String get teacherAttendanceNoteLabel;

  /// teacherAttendanceApply
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get teacherAttendanceApply;

  /// teacherAttendanceSelectStatusFirst
  ///
  /// In en, this message translates to:
  /// **'Select a status before adding a note.'**
  String get teacherAttendanceSelectStatusFirst;

  /// teacherAttendanceSummary
  ///
  /// In en, this message translates to:
  /// **'{students} students · {marked} with status'**
  String teacherAttendanceSummary(int students, int marked);

  /// teacherAttendanceUnsavedSuffix
  ///
  /// In en, this message translates to:
  /// **' · Unsaved'**
  String get teacherAttendanceUnsavedSuffix;

  /// teacherAttendanceSearch
  ///
  /// In en, this message translates to:
  /// **'Search students'**
  String get teacherAttendanceSearch;

  /// teacherAttendanceMarkAllPresent
  ///
  /// In en, this message translates to:
  /// **'Mark all present'**
  String get teacherAttendanceMarkAllPresent;

  /// teacherAttendanceSaveUncertain
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the save. Your edits are kept.\n{error}'**
  String teacherAttendanceSaveUncertain(String error);

  /// teacherAttendanceNoStudents
  ///
  /// In en, this message translates to:
  /// **'This class has no students yet.'**
  String get teacherAttendanceNoStudents;

  /// teacherStudentFallback
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherStudentFallback;

  /// teacherAttendanceAddNote
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get teacherAttendanceAddNote;

  /// teacherAttendanceNotMarked
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get teacherAttendanceNotMarked;

  /// teacherAttendanceSave
  ///
  /// In en, this message translates to:
  /// **'Save attendance'**
  String get teacherAttendanceSave;

  /// Learning header title
  ///
  /// In en, this message translates to:
  /// **'Your child\'s learning'**
  String get parentLearningTitle;

  /// New insights count
  ///
  /// In en, this message translates to:
  /// **'{count} new comments this week'**
  String parentLearningNewInsights(int count);

  /// No pending homework
  ///
  /// In en, this message translates to:
  /// **'No homework to submit'**
  String get parentLearningNoPendingHomework;

  /// Overdue soon count
  ///
  /// In en, this message translates to:
  /// **'{count} nearly overdue'**
  String parentLearningOverdueSoon(int count);

  /// No course progress
  ///
  /// In en, this message translates to:
  /// **'No course progress yet'**
  String get parentLearningNoCourseProgress;

  /// No suggested topic
  ///
  /// In en, this message translates to:
  /// **'No new suggested topics'**
  String get parentLearningNoSuggestedTopic;

  /// Progress screen title
  ///
  /// In en, this message translates to:
  /// **'Learning progress'**
  String get parentProgressTitle;

  /// Progress empty title
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get parentProgressNoCourses;

  /// Progress empty body
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t tracking any courses yet.'**
  String parentProgressNoCoursesBody(String name);

  /// Recommended subtitle
  ///
  /// In en, this message translates to:
  /// **'Based on learning skill analysis'**
  String get parentRecommendedSkillSubtitle;

  /// All clear title
  ///
  /// In en, this message translates to:
  /// **'No overdue homework'**
  String get parentHomeworkNoOverdue;

  /// All clear body
  ///
  /// In en, this message translates to:
  /// **'{name} is finishing homework on time. Great job!'**
  String parentHomeworkAllClearBody(String name);

  /// Lesson subtitle part
  ///
  /// In en, this message translates to:
  /// **'Quiz score: {score}'**
  String parentClassQuizScore(String score);

  /// Lesson subtitle part
  ///
  /// In en, this message translates to:
  /// **'Replay video available'**
  String get parentClassHasRecording;

  /// teacherContestStatusDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teacherContestStatusDraft;

  /// teacherContestStatusPendingReview
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get teacherContestStatusPendingReview;

  /// teacherContestStatusPublished
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get teacherContestStatusPublished;

  /// teacherContestStatusRejected
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get teacherContestStatusRejected;

  /// teacherContestStatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherContestStatusCancelled;

  /// teacherAdvancedTitle
  ///
  /// In en, this message translates to:
  /// **'Teaching tools'**
  String get teacherAdvancedTitle;

  /// teacherAdvancedIntro
  ///
  /// In en, this message translates to:
  /// **'Choose tools for your sessions and content.'**
  String get teacherAdvancedIntro;

  /// teacherAdvancedIntroClass
  ///
  /// In en, this message translates to:
  /// **'Tools for the class you\'re viewing.'**
  String get teacherAdvancedIntroClass;

  /// teacherAdvancedTeachingSection
  ///
  /// In en, this message translates to:
  /// **'Teaching and communication'**
  String get teacherAdvancedTeachingSection;

  /// teacherAdvancedLiveTitle
  ///
  /// In en, this message translates to:
  /// **'Online classroom'**
  String get teacherAdvancedLiveTitle;

  /// teacherAdvancedLiveSubtitle
  ///
  /// In en, this message translates to:
  /// **'Live schedule and classrooms'**
  String get teacherAdvancedLiveSubtitle;

  /// teacherAdvancedMessagesTitle
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get teacherAdvancedMessagesTitle;

  /// teacherAdvancedMessagesSubtitle
  ///
  /// In en, this message translates to:
  /// **'Chat with students'**
  String get teacherAdvancedMessagesSubtitle;

  /// teacherAdvancedDiscussionsTitle
  ///
  /// In en, this message translates to:
  /// **'Discussions & Q&A'**
  String get teacherAdvancedDiscussionsTitle;

  /// teacherAdvancedDiscussionsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Questions and learning discussions'**
  String get teacherAdvancedDiscussionsSubtitle;

  /// teacherAdvancedMaterialsSection
  ///
  /// In en, this message translates to:
  /// **'Personal materials'**
  String get teacherAdvancedMaterialsSection;

  /// teacherAdvancedVideoTitle
  ///
  /// In en, this message translates to:
  /// **'Lecture videos'**
  String get teacherAdvancedVideoTitle;

  /// teacherAdvancedVideoSubtitle
  ///
  /// In en, this message translates to:
  /// **'Upload videos and resume unfinished sessions'**
  String get teacherAdvancedVideoSubtitle;

  /// teacherAdvancedContestsTitle
  ///
  /// In en, this message translates to:
  /// **'My contests'**
  String get teacherAdvancedContestsTitle;

  /// teacherAdvancedContestsSubtitle
  ///
  /// In en, this message translates to:
  /// **'Create contests from question sets and submit for review'**
  String get teacherAdvancedContestsSubtitle;

  /// teacherContestsCreate
  ///
  /// In en, this message translates to:
  /// **'Create contest'**
  String get teacherContestsCreate;

  /// teacherContestsEmpty
  ///
  /// In en, this message translates to:
  /// **'No contests yet. Create one from your question sets.'**
  String get teacherContestsEmpty;

  /// teacherContestsSubtitle
  ///
  /// In en, this message translates to:
  /// **'{status} · {count, plural, =1{1 participant} other{{count} participants}}'**
  String teacherContestsSubtitle(String status, int count);

  /// teacherPrevious
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get teacherPrevious;

  /// teacherNext
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get teacherNext;

  /// teacherPage
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String teacherPage(String page);

  /// teacherMessagesNew
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get teacherMessagesNew;

  /// teacherMessagesEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get teacherMessagesEmptyTitle;

  /// teacherMessagesEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Choose a student in a class or course to discuss lessons.'**
  String get teacherMessagesEmptyMessage;

  /// teacherMessagesChooseStudent
  ///
  /// In en, this message translates to:
  /// **'Choose student'**
  String get teacherMessagesChooseStudent;

  /// teacherMessagesConversation
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get teacherMessagesConversation;

  /// teacherMessagesNoMessages
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get teacherMessagesNoMessages;

  /// teacherContestDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete draft?'**
  String get teacherContestDeleteTitle;

  /// teacherContestSubmitTitle
  ///
  /// In en, this message translates to:
  /// **'Submit contest for review?'**
  String get teacherContestSubmitTitle;

  /// teacherContestDeleteMessage
  ///
  /// In en, this message translates to:
  /// **'This contest will be deleted.'**
  String get teacherContestDeleteMessage;

  /// teacherContestSubmitMessage
  ///
  /// In en, this message translates to:
  /// **'After submitting, the content will be locked during review.'**
  String get teacherContestSubmitMessage;

  /// teacherContestDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Contest details'**
  String get teacherContestDetailTitle;

  /// teacherContestQuestionsDuration
  ///
  /// In en, this message translates to:
  /// **'{questions} questions · {minutes} minutes'**
  String teacherContestQuestionsDuration(String questions, String minutes);

  /// teacherContestStart
  ///
  /// In en, this message translates to:
  /// **'Start: {time}'**
  String teacherContestStart(String time);

  /// teacherContestEnd
  ///
  /// In en, this message translates to:
  /// **'End: {time}'**
  String teacherContestEnd(String time);

  /// teacherContestRejectReason
  ///
  /// In en, this message translates to:
  /// **'Changes needed: {reason}'**
  String teacherContestRejectReason(String reason);

  /// teacherContestSubmit
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get teacherContestSubmit;

  /// teacherContestDeleteDraft
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get teacherContestDeleteDraft;

  /// teacherContestParticipants
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get teacherContestParticipants;

  /// teacherContestNoParticipants
  ///
  /// In en, this message translates to:
  /// **'No participants yet.'**
  String get teacherContestNoParticipants;

  /// teacherContestNoScore
  ///
  /// In en, this message translates to:
  /// **'No score yet'**
  String get teacherContestNoScore;

  /// teacherContestScore
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String teacherContestScore(String score);

  /// teacherContestEditorTimeInvalid
  ///
  /// In en, this message translates to:
  /// **'Choose a question set and a time window long enough for the duration.'**
  String get teacherContestEditorTimeInvalid;

  /// teacherContestEditTitle
  ///
  /// In en, this message translates to:
  /// **'Edit contest'**
  String get teacherContestEditTitle;

  /// teacherContestNameLabel
  ///
  /// In en, this message translates to:
  /// **'Contest name'**
  String get teacherContestNameLabel;

  /// teacherMinTwoChars
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 characters'**
  String get teacherMinTwoChars;

  /// teacherContestDescriptionLabel
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get teacherContestDescriptionLabel;

  /// teacherContestQuizLabel
  ///
  /// In en, this message translates to:
  /// **'Your question set'**
  String get teacherContestQuizLabel;

  /// teacherContestQuizOption
  ///
  /// In en, this message translates to:
  /// **'{title} ({count} questions)'**
  String teacherContestQuizOption(String title, String count);

  /// teacherContestDurationLabel
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get teacherContestDurationLabel;

  /// teacherContestDurationRange
  ///
  /// In en, this message translates to:
  /// **'1 to 600 minutes'**
  String get teacherContestDurationRange;

  /// teacherContestCapacityLabel
  ///
  /// In en, this message translates to:
  /// **'Max participants (0: unlimited)'**
  String get teacherContestCapacityLabel;

  /// teacherContestCapacityRange
  ///
  /// In en, this message translates to:
  /// **'0 to 100,000'**
  String get teacherContestCapacityRange;

  /// teacherContestPublic
  ///
  /// In en, this message translates to:
  /// **'Show publicly'**
  String get teacherContestPublic;

  /// teacherContestSaveDraft
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get teacherContestSaveDraft;

  /// Student UI: Unable to load attempt details
  ///
  /// In en, this message translates to:
  /// **'Unable to load attempt details'**
  String get studentQuizResultReviewLoadFailed;

  /// Student UI: An error occurred while loading the attempt
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading the attempt'**
  String get studentQuizResultReviewError;

  /// Student UI: Academic transcript snapshot created for sharing!
  ///
  /// In en, this message translates to:
  /// **'Academic transcript snapshot created for sharing!'**
  String get studentQuizResultShareSnack;

  /// Student UI: Quiz result
  ///
  /// In en, this message translates to:
  /// **'Quiz result'**
  String get studentQuizResultTitle;

  /// Student UI: Share achievement
  ///
  /// In en, this message translates to:
  /// **'Share achievement'**
  String get studentQuizResultShareTooltip;

  /// Student UI: DETAILED ATTEMPT ANALYSIS
  ///
  /// In en, this message translates to:
  /// **'DETAILED ATTEMPT ANALYSIS'**
  String get studentQuizResultAnalysisLabel;

  /// Student UI: Retake quiz
  ///
  /// In en, this message translates to:
  /// **'Retake quiz'**
  String get studentQuizResultRetake;

  /// Student UI: Back to lesson
  ///
  /// In en, this message translates to:
  /// **'Back to lesson'**
  String get studentQuizResultBackToLesson;

  /// Student UI: No correct answers
  ///
  /// In en, this message translates to:
  /// **'No correct answers'**
  String get studentQuizResultEmptyCorrect;

  /// Student UI: Great! You didn't get any question wrong 🎉
  ///
  /// In en, this message translates to:
  /// **'Great! You didn\'t get any question wrong 🎉'**
  String get studentQuizResultEmptyWrong;

  /// Student UI: No questions in the list
  ///
  /// In en, this message translates to:
  /// **'No questions in the list'**
  String get studentQuizResultEmptyAll;

  /// Student UI: Excellent! All done
  ///
  /// In en, this message translates to:
  /// **'Excellent! All done'**
  String get studentExerciseAllDone;

  /// Student UI: Exercise progress
  ///
  /// In en, this message translates to:
  /// **'Exercise progress'**
  String get studentExerciseProgress;

  /// Student UI: Exercises ({count})
  ///
  /// In en, this message translates to:
  /// **'Exercises ({count})'**
  String studentExerciseListTitle(int count);

  /// Student UI: Minimum 70% to pass
  ///
  /// In en, this message translates to:
  /// **'Minimum 70% to pass'**
  String get studentExercisePassHint;

  /// Student UI: EX {index}
  ///
  /// In en, this message translates to:
  /// **'EX {index}'**
  String studentExerciseIndexLabel(String index);

  /// Student UI: Not attempted
  ///
  /// In en, this message translates to:
  /// **'Not attempted'**
  String get studentQuizNotAttempted;

  /// Student UI: Course introduction
  ///
  /// In en, this message translates to:
  /// **'Course introduction'**
  String get studentCourseIntroTitle;

  /// Student UI: This course helps you master essential knowledge and skills.
  ///
  /// In en, this message translates to:
  /// **'This course helps you master essential knowledge and skills.'**
  String get studentCourseIntroFallback;

  /// Student UI: Lessons
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get studentCourseStatLessons;

  /// Student UI: Level
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get studentCourseStatLevel;

  /// Student UI: Yes
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get studentCourseStatCertificateYes;

  /// Student UI: What you'll learn
  ///
  /// In en, this message translates to:
  /// **'What you\'ll learn'**
  String get studentCourseObjectivesTitle;

  /// Student UI: Course content
  ///
  /// In en, this message translates to:
  /// **'Course content'**
  String get studentCourseContentTitle;

  /// Student UI: EXCELLENTLY COMPLETED
  ///
  /// In en, this message translates to:
  /// **'EXCELLENTLY COMPLETED'**
  String get studentCourseCompletedBadge;

  /// Student UI: Course completion certificate
  ///
  /// In en, this message translates to:
  /// **'Course completion certificate'**
  String get studentCourseCertificateTitle;

  /// Student UI: You've completed every lesson and are eligible for the completion certificate.
  ///
  /// In en, this message translates to:
  /// **'You\'ve completed every lesson and are eligible for the completion certificate.'**
  String get studentCourseCertificateDesc;

  /// Student UI: {sections} sections • {lessons} lessons
  ///
  /// In en, this message translates to:
  /// **'{sections, plural, =1{1 section} other{{sections} sections}} • {lessons, plural, =1{1 lesson} other{{lessons} lessons}}'**
  String studentCourseContentSummary(int lessons, int sections);

  /// Student UI: Collapse all
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get studentCourseCollapseAll;

  /// Student UI: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentCourseDone;

  /// Student UI: {done}/{total} lessons
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} lessons'**
  String studentLessonsProgressShort(int done, int total);

  /// Student UI: {category} • {instructor}
  ///
  /// In en, this message translates to:
  /// **'{category} • {instructor}'**
  String studentCourseCategoryInstructor(String category, String instructor);

  /// Student UI: Session {index}: {title}
  ///
  /// In en, this message translates to:
  /// **'Section {index}: {title}'**
  String studentSectionTitle(int index, String title);

  /// Student UI: {lessons} lessons • {minutes} min
  ///
  /// In en, this message translates to:
  /// **'{lessons, plural, =1{1 lesson} other{{lessons} lessons}} • {minutes} min'**
  String studentSectionSummary(int lessons, int minutes);

  /// Student UI: Lesson {index}. {title}
  ///
  /// In en, this message translates to:
  /// **'Lesson {index}. {title}'**
  String studentLessonIndexedTitle(int index, String title);

  /// Student UI: {count} sub-lessons
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sub-lesson} other{{count} sub-lessons}}'**
  String studentLessonSubContents(int count);

  /// Student UI: {count} min
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String studentMinutes(int count);

  /// Student UI: Session {number}
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String studentSessionNumber(int number);

  /// Student UI: Studying
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get studentLessonItemCurrent;

  /// Student UI: Correct
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studentQuizReviewCorrect;

  /// Student UI: Incorrect
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get studentQuizReviewIncorrect;

  /// Student UI: Question {index}
  ///
  /// In en, this message translates to:
  /// **'Question {index}'**
  String studentQuizQuestionIndex(int index);

  /// Student UI: Multi-select
  ///
  /// In en, this message translates to:
  /// **'Multi-select'**
  String get studentQuizMultiSelectTag;

  /// Student UI: • Question with more than one correct answer
  ///
  /// In en, this message translates to:
  /// **'• Question with more than one correct answer'**
  String get studentQuizMultiSelectNote;

  /// Student UI: You chose correctly
  ///
  /// In en, this message translates to:
  /// **'You chose correctly'**
  String get studentQuizReviewYouChoseCorrect;

  /// Student UI: Correct answer (Not chosen)
  ///
  /// In en, this message translates to:
  /// **'Correct answer (Not chosen)'**
  String get studentQuizReviewCorrectNotChosen;

  /// Student UI: Correct answer
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get studentQuizReviewCorrectAnswer;

  /// Student UI: (Your choice)
  ///
  /// In en, this message translates to:
  /// **'(Your choice)'**
  String get studentQuizReviewYouChose;

  /// Student UI: Explanation
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get studentQuizReviewExplanation;

  /// Student UI: ★ CERTIFIED EXCELLENT ★
  ///
  /// In en, this message translates to:
  /// **'★ CERTIFIED EXCELLENT ★'**
  String get studentQuizStampMastery;

  /// Student UI: ✓ MEETS THE STANDARD
  ///
  /// In en, this message translates to:
  /// **'✓ MEETS THE STANDARD'**
  String get studentQuizStampPassed;

  /// Student UI: ⚑ NEEDS MORE STUDY
  ///
  /// In en, this message translates to:
  /// **'⚑ NEEDS MORE STUDY'**
  String get studentQuizStampNeedsWork;

  /// Student UI: A perfect 100%! Flawless mastery
  ///
  /// In en, this message translates to:
  /// **'A perfect 100%! Flawless mastery'**
  String get studentQuizFeedbackPerfectTitle;

  /// Student UI: You've fully mastered all the in-depth knowledge of this module.
  ///
  /// In en, this message translates to:
  /// **'You\'ve fully mastered all the in-depth knowledge of this module.'**
  String get studentQuizFeedbackPerfectDesc;

  /// Student UI: Excellent! Very solid knowledge
  ///
  /// In en, this message translates to:
  /// **'Excellent! Very solid knowledge'**
  String get studentQuizFeedbackExcellentTitle;

  /// Student UI: You show outstanding academic thinking and are ready for the next lesson.
  ///
  /// In en, this message translates to:
  /// **'You show outstanding academic thinking and are ready for the next lesson.'**
  String get studentQuizFeedbackExcellentDesc;

  /// Student UI: Congratulations, you passed! 👏
  ///
  /// In en, this message translates to:
  /// **'Congratulations, you passed! 👏'**
  String get studentQuizFeedbackPassedTitle;

  /// Student UI: You've met the academic standard for this lesson's fundamentals.
  ///
  /// In en, this message translates to:
  /// **'You\'ve met the academic standard for this lesson\'s fundamentals.'**
  String get studentQuizFeedbackPassedDesc;

  /// Student UI: Just a little more effort!
  ///
  /// In en, this message translates to:
  /// **'Just a little more effort!'**
  String get studentQuizFeedbackAlmostTitle;

  /// Student UI: You're just short of 70%. Review the wrong answers and try again.
  ///
  /// In en, this message translates to:
  /// **'You\'re just short of 70%. Review the wrong answers and try again.'**
  String get studentQuizFeedbackAlmostDesc;

  /// Student UI: Below the academic requirement
  ///
  /// In en, this message translates to:
  /// **'Below the academic requirement'**
  String get studentQuizFeedbackFailedTitle;

  /// Student UI: Take a few minutes to review the lecture before retaking.
  ///
  /// In en, this message translates to:
  /// **'Take a few minutes to review the lecture before retaking.'**
  String get studentQuizFeedbackFailedDesc;

  /// Student UI: Pass rate: {percent}%
  ///
  /// In en, this message translates to:
  /// **'Pass rate: {percent}%'**
  String studentQuizPassRate(int percent);

  /// Student UI: Passing (≥{percent}%)
  ///
  /// In en, this message translates to:
  /// **'Passing (≥{percent}%)'**
  String studentQuizBenchmarkLabel(int percent);

  /// Student UI: +{percent}% above standard
  ///
  /// In en, this message translates to:
  /// **'+{percent}% above standard'**
  String studentQuizBenchmarkAbove(int percent);

  /// Student UI: {percent}% short
  ///
  /// In en, this message translates to:
  /// **'{percent}% short'**
  String studentQuizBenchmarkBelow(int percent);

  /// Student UI: NEXT LESSON UNLOCKED
  ///
  /// In en, this message translates to:
  /// **'NEXT LESSON UNLOCKED'**
  String get studentQuizNextUnlocked;

  /// Student UI: Ready to move on to the next lesson in your path
  ///
  /// In en, this message translates to:
  /// **'Ready to move on to the next lesson in your path'**
  String get studentQuizNextUnlockedDesc;

  /// Student UI: NEXT LESSON LOCKED (NEED ≥ 70%)
  ///
  /// In en, this message translates to:
  /// **'NEXT LESSON LOCKED (NEED ≥ 70%)'**
  String get studentQuizNextLocked;

  /// Student UI: You have {count} retakes left • Review the lecture and try again to unlock
  ///
  /// In en, this message translates to:
  /// **'You have {count, plural, =1{1 retake} other{{count} retakes}} left • Review the lecture and try again to unlock'**
  String studentQuizNextLockedDesc(int count);

  /// Student UI: PROGRESS: {answered}/{total} QUESTIONS
  ///
  /// In en, this message translates to:
  /// **'PROGRESS: {answered}/{total} QUESTIONS'**
  String studentQuizProgressLabel(int answered, int total);

  /// Student UI: Grid
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get studentQuizPaletteButton;

  /// Student UI: QUESTION GRID ({answered}/{total})
  ///
  /// In en, this message translates to:
  /// **'QUESTION GRID ({answered}/{total})'**
  String studentQuizPaletteTitle(int answered, int total);

  /// Student UI: Current
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get studentQuizLegendCurrent;

  /// Student UI: Answered
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get studentQuizLegendAnswered;

  /// Student UI: Flagged ({count})
  ///
  /// In en, this message translates to:
  /// **'Flagged ({count})'**
  String studentQuizLegendFlagged(int count);

  /// Student UI: Submit ({count} unanswered)
  ///
  /// In en, this message translates to:
  /// **'Submit ({count} unanswered)'**
  String studentQuizSubmitWithUnanswered(int count);

  /// Student UI: Submit quiz now
  ///
  /// In en, this message translates to:
  /// **'Submit quiz now'**
  String get studentQuizSubmitQuizNow;

  /// Student UI: Out of attempts
  ///
  /// In en, this message translates to:
  /// **'Out of attempts'**
  String get studentQuizOutOfAttempts;

  /// Student UI: Unable to load quiz
  ///
  /// In en, this message translates to:
  /// **'Unable to load quiz'**
  String get studentQuizCannotLoad;

  /// Student UI: Each quiz is limited to 5 attempts
  ///
  /// In en, this message translates to:
  /// **'Each quiz is limited to 5 attempts'**
  String get studentQuizAttemptLimitNote;

  /// Student UI: Total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get studentQuizFilterTotal;

  /// Student UI: Correct
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studentQuizFilterCorrect;

  /// Student UI: Wrong
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get studentQuizFilterWrong;

  /// Student UI: Question {current} / {total}
  ///
  /// In en, this message translates to:
  /// **'Question {current} / {total}'**
  String studentQuizQuestionOf(int current, int total);

  /// Student UI: Multiple answers
  ///
  /// In en, this message translates to:
  /// **'Multiple answers'**
  String get studentQuizMultiSelectBadge;

  /// Student UI: Flagged
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get studentQuizFlagged;

  /// Student UI: Review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studentQuizMarkReview;

  /// Student UI: You can choose more than one correct answer
  ///
  /// In en, this message translates to:
  /// **'You can choose more than one correct answer'**
  String get studentQuizMultiSelectHint;

  /// Student UI: ~20s/question
  ///
  /// In en, this message translates to:
  /// **'~20s/question'**
  String get studentQuizPaceDefault;

  /// Student UI: {seconds}s/question
  ///
  /// In en, this message translates to:
  /// **'{seconds}s/question'**
  String studentQuizPacePerQuestion(int seconds);

  /// Student UI: Steady pace
  ///
  /// In en, this message translates to:
  /// **'Steady pace'**
  String get studentQuizPaceOk;

  /// Student UI: Fast pace
  ///
  /// In en, this message translates to:
  /// **'Fast pace'**
  String get studentQuizPaceFast;

  /// Student UI: Standard pace
  ///
  /// In en, this message translates to:
  /// **'Standard pace'**
  String get studentQuizPaceStandard;

  /// Student UI: Careful
  ///
  /// In en, this message translates to:
  /// **'Careful'**
  String get studentQuizPaceCareful;

  /// Student UI: TIME
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get studentQuizMetricTime;

  /// Student UI: {minutes}m max
  ///
  /// In en, this message translates to:
  /// **'{minutes}m max'**
  String studentQuizMetricTimeLimit(int minutes);

  /// Student UI: SPEED
  ///
  /// In en, this message translates to:
  /// **'SPEED'**
  String get studentQuizMetricSpeed;

  /// Student UI: ACCURACY
  ///
  /// In en, this message translates to:
  /// **'ACCURACY'**
  String get studentQuizMetricAccuracy;

  /// Student UI: {percent}% correct
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String studentQuizMetricCorrectPercent(int percent);

  /// Student UI: REWARD
  ///
  /// In en, this message translates to:
  /// **'REWARD'**
  String get studentQuizMetricReward;

  /// Student UI: 🔥 {days}-day streak
  ///
  /// In en, this message translates to:
  /// **'🔥 {days}-day streak'**
  String studentQuizMetricStreak(int days);

  /// Student UI: Score
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get studentQuizScoreLabel;

  /// Student UI: Course content
  ///
  /// In en, this message translates to:
  /// **'Course content'**
  String get studentCourseTabContent;

  /// teacherContactTitle
  ///
  /// In en, this message translates to:
  /// **'Message a student'**
  String get teacherContactTitle;

  /// teacherContactByClass
  ///
  /// In en, this message translates to:
  /// **'By class'**
  String get teacherContactByClass;

  /// teacherContactByCourse
  ///
  /// In en, this message translates to:
  /// **'Personal courses'**
  String get teacherContactByCourse;

  /// teacherContactClassLabel
  ///
  /// In en, this message translates to:
  /// **'Choose a class you teach'**
  String get teacherContactClassLabel;

  /// teacherContactChooseClass
  ///
  /// In en, this message translates to:
  /// **'Choose a class to find students.'**
  String get teacherContactChooseClass;

  /// teacherContactEmpty
  ///
  /// In en, this message translates to:
  /// **'No students to contact yet.'**
  String get teacherContactEmpty;

  /// teacherConversationOffline
  ///
  /// In en, this message translates to:
  /// **'Not connected live. You can reload messages.'**
  String get teacherConversationOffline;

  /// teacherConversationBlocked
  ///
  /// In en, this message translates to:
  /// **'This conversation is blocked. Messages can\'t be sent.'**
  String get teacherConversationBlocked;

  /// teacherConversationAttachment
  ///
  /// In en, this message translates to:
  /// **'[Attachment]'**
  String get teacherConversationAttachment;

  /// teacherConversationNewer
  ///
  /// In en, this message translates to:
  /// **'Newer'**
  String get teacherConversationNewer;

  /// teacherConversationOlder
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get teacherConversationOlder;

  /// teacherConversationHint
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get teacherConversationHint;

  /// teacherSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get teacherSend;

  /// Insight streak badge
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String parentInsightsStreakDays(int days);

  /// Child name fallback
  ///
  /// In en, this message translates to:
  /// **'No name yet'**
  String get parentChildNoName;

  /// Add another child
  ///
  /// In en, this message translates to:
  /// **'Link another child profile'**
  String get parentChildLinkMore;

  /// Children empty title
  ///
  /// In en, this message translates to:
  /// **'No child profiles yet'**
  String get parentChildrenEmptyTitle;

  /// Children empty body
  ///
  /// In en, this message translates to:
  /// **'Link a child profile to track learning progress'**
  String get parentChildrenEmptyBody;

  /// teacherDiscussionCreateTitle
  ///
  /// In en, this message translates to:
  /// **'Create discussion'**
  String get teacherDiscussionCreateTitle;

  /// teacherDiscussionTitleLabel
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get teacherDiscussionTitleLabel;

  /// teacherDiscussionContentLabel
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get teacherDiscussionContentLabel;

  /// teacherDiscussionInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a title of at least 3 characters and some content.'**
  String get teacherDiscussionInvalid;

  /// teacherDiscussionPosting
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get teacherDiscussionPosting;

  /// teacherDiscussionPost
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get teacherDiscussionPost;

  /// teacherDiscussionAsk
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get teacherDiscussionAsk;

  /// teacherDiscussionEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Discuss lessons together'**
  String get teacherDiscussionEmptyTitle;

  /// teacherDiscussionEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Ask questions and share learning tips with the community.'**
  String get teacherDiscussionEmptyMessage;

  /// teacherDiscussionReplies
  ///
  /// In en, this message translates to:
  /// **'{author} · {count, plural, =1{1 reply} other{{count} replies}}'**
  String teacherDiscussionReplies(String author, int count);

  /// teacherDiscussionDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Discussion details'**
  String get teacherDiscussionDetailTitle;

  /// teacherDiscussionRepliesSection
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get teacherDiscussionRepliesSection;

  /// teacherDiscussionReplyLabel
  ///
  /// In en, this message translates to:
  /// **'Write a reply'**
  String get teacherDiscussionReplyLabel;

  /// teacherDiscussionSendReply
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get teacherDiscussionSendReply;

  /// teacherVideoTitle
  ///
  /// In en, this message translates to:
  /// **'Upload lecture video'**
  String get teacherVideoTitle;

  /// teacherVideoIntro
  ///
  /// In en, this message translates to:
  /// **'Videos belong to personal courses. Interrupted sessions can be resumed with the exact original file.'**
  String get teacherVideoIntro;

  /// teacherVideoCourseLabel
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get teacherVideoCourseLabel;

  /// teacherVideoPick
  ///
  /// In en, this message translates to:
  /// **'Choose video'**
  String get teacherVideoPick;

  /// teacherVideoProgress
  ///
  /// In en, this message translates to:
  /// **'{percent}% uploaded'**
  String teacherVideoProgress(String percent);

  /// teacherVideoReady
  ///
  /// In en, this message translates to:
  /// **'The video is ready.'**
  String get teacherVideoReady;

  /// teacherVideoFailed
  ///
  /// In en, this message translates to:
  /// **'Video processing failed. You can request reprocessing.'**
  String get teacherVideoFailed;

  /// teacherVideoProcessing
  ///
  /// In en, this message translates to:
  /// **'Upload complete; the server is processing it. It can only be played once processing finishes.'**
  String get teacherVideoProcessing;

  /// teacherVideoCheckStatus
  ///
  /// In en, this message translates to:
  /// **'Check processing'**
  String get teacherVideoCheckStatus;

  /// teacherVideoUseThis
  ///
  /// In en, this message translates to:
  /// **'Use this video'**
  String get teacherVideoUseThis;

  /// teacherVideoReprocess
  ///
  /// In en, this message translates to:
  /// **'Request reprocessing'**
  String get teacherVideoReprocess;

  /// teacherVideoResume
  ///
  /// In en, this message translates to:
  /// **'Resume upload'**
  String get teacherVideoResume;

  /// teacherVideoStart
  ///
  /// In en, this message translates to:
  /// **'Start upload'**
  String get teacherVideoStart;

  /// teacherVideoPause
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get teacherVideoPause;

  /// teacherVideoCancelSession
  ///
  /// In en, this message translates to:
  /// **'Cancel upload session'**
  String get teacherVideoCancelSession;

  /// teacherVideoIncomplete
  ///
  /// In en, this message translates to:
  /// **'Incomplete upload sessions'**
  String get teacherVideoIncomplete;

  /// teacherVideoNoIncomplete
  ///
  /// In en, this message translates to:
  /// **'No unfinished upload sessions.'**
  String get teacherVideoNoIncomplete;

  /// teacherLiveCreateTitle
  ///
  /// In en, this message translates to:
  /// **'Create classroom'**
  String get teacherLiveCreateTitle;

  /// teacherLiveSessionNameLabel
  ///
  /// In en, this message translates to:
  /// **'Session name'**
  String get teacherLiveSessionNameLabel;

  /// teacherLiveClassLabel
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get teacherLiveClassLabel;

  /// teacherLiveCreateNote
  ///
  /// In en, this message translates to:
  /// **'The room is created in waiting status. It only starts when you\'re ready.'**
  String get teacherLiveCreateNote;

  /// teacherLiveCreateInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a name of at least 3 characters and choose a class.'**
  String get teacherLiveCreateInvalid;

  /// teacherLiveCreating
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get teacherLiveCreating;

  /// teacherLiveCreateRoom
  ///
  /// In en, this message translates to:
  /// **'Create room'**
  String get teacherLiveCreateRoom;

  /// teacherLiveEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No online sessions on this page'**
  String get teacherLiveEmptyTitle;

  /// teacherLiveEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Create a room for your class or view the other pages.'**
  String get teacherLiveEmptyMessage;

  /// teacherLiveStatusLive
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get teacherLiveStatusLive;

  /// teacherLiveStatusEnded
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get teacherLiveStatusEnded;

  /// teacherLiveStatusOverdue
  ///
  /// In en, this message translates to:
  /// **'Not started · Overdue'**
  String get teacherLiveStatusOverdue;

  /// teacherLiveStatusScheduled
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get teacherLiveStatusScheduled;

  /// teacherLiveStatusUpdating
  ///
  /// In en, this message translates to:
  /// **'Updating status'**
  String get teacherLiveStatusUpdating;

  /// teacherLiveEndTitle
  ///
  /// In en, this message translates to:
  /// **'End session?'**
  String get teacherLiveEndTitle;

  /// teacherLiveDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete classroom?'**
  String get teacherLiveDeleteTitle;

  /// teacherLiveEndMessage
  ///
  /// In en, this message translates to:
  /// **'All participants will leave the room.'**
  String get teacherLiveEndMessage;

  /// teacherLiveDeleteMessage
  ///
  /// In en, this message translates to:
  /// **'The classroom that hasn\'t started will be deleted.'**
  String get teacherLiveDeleteMessage;

  /// teacherLiveJoinMissing
  ///
  /// In en, this message translates to:
  /// **'Classroom details weren\'t received.'**
  String get teacherLiveJoinMissing;

  /// teacherLiveSessionTitle
  ///
  /// In en, this message translates to:
  /// **'Online session'**
  String get teacherLiveSessionTitle;

  /// teacherLiveScheduledAt
  ///
  /// In en, this message translates to:
  /// **'Scheduled: {time}'**
  String teacherLiveScheduledAt(String time);

  /// teacherLiveJoin
  ///
  /// In en, this message translates to:
  /// **'Enter classroom'**
  String get teacherLiveJoin;

  /// teacherLiveStart
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get teacherLiveStart;

  /// teacherLiveDeleteUnstarted
  ///
  /// In en, this message translates to:
  /// **'Delete unstarted room'**
  String get teacherLiveDeleteUnstarted;

  /// teacherLiveEnd
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get teacherLiveEnd;

  /// teacherLiveEnded
  ///
  /// In en, this message translates to:
  /// **'The session has ended.'**
  String get teacherLiveEnded;

  /// teacherLiveDeviceFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t turn on the device. Check camera/microphone permissions. {error}'**
  String teacherLiveDeviceFailed(String error);

  /// teacherLiveRoomTitle
  ///
  /// In en, this message translates to:
  /// **'Classroom'**
  String get teacherLiveRoomTitle;

  /// teacherLiveTabVideo
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get teacherLiveTabVideo;

  /// teacherLiveTabChat
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get teacherLiveTabChat;

  /// teacherLiveTabWhiteboard
  ///
  /// In en, this message translates to:
  /// **'Whiteboard'**
  String get teacherLiveTabWhiteboard;

  /// teacherLiveReconnectingKeepOpen
  ///
  /// In en, this message translates to:
  /// **'Reconnecting. Please keep the screen open.'**
  String get teacherLiveReconnectingKeepOpen;

  /// teacherLiveConnecting
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get teacherLiveConnecting;

  /// teacherLiveMediaOffNote
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone are off by default. Turn them on after joining.'**
  String get teacherLiveMediaOffNote;

  /// teacherLiveReconnecting
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get teacherLiveReconnecting;

  /// teacherLiveConnect
  ///
  /// In en, this message translates to:
  /// **'Connect to classroom'**
  String get teacherLiveConnect;

  /// teacherLiveNoVideo
  ///
  /// In en, this message translates to:
  /// **'No video yet. Turn on the camera to start.'**
  String get teacherLiveNoVideo;

  /// teacherLiveMicOff
  ///
  /// In en, this message translates to:
  /// **'Turn off microphone'**
  String get teacherLiveMicOff;

  /// teacherLiveMicOn
  ///
  /// In en, this message translates to:
  /// **'Turn on microphone'**
  String get teacherLiveMicOn;

  /// teacherLiveCameraOff
  ///
  /// In en, this message translates to:
  /// **'Turn off camera'**
  String get teacherLiveCameraOff;

  /// teacherLiveCameraOn
  ///
  /// In en, this message translates to:
  /// **'Turn on camera'**
  String get teacherLiveCameraOn;

  /// teacherLiveMembers
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get teacherLiveMembers;

  /// teacherLiveLeave
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get teacherLiveLeave;

  /// teacherLiveKickConfirm
  ///
  /// In en, this message translates to:
  /// **'Ask this person to leave the room?'**
  String get teacherLiveKickConfirm;

  /// teacherLiveMuteConfirm
  ///
  /// In en, this message translates to:
  /// **'Mute this person?'**
  String get teacherLiveMuteConfirm;

  /// teacherLiveParticipantsTitle
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get teacherLiveParticipantsTitle;

  /// teacherLiveKick
  ///
  /// In en, this message translates to:
  /// **'Ask to leave'**
  String get teacherLiveKick;

  /// teacherLiveChatEmpty
  ///
  /// In en, this message translates to:
  /// **'No messages in this session yet.'**
  String get teacherLiveChatEmpty;

  /// teacherLiveUnpin
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get teacherLiveUnpin;

  /// teacherLivePin
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get teacherLivePin;

  /// teacherLiveDeleteMessage2
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get teacherLiveDeleteMessage2;

  /// teacherLiveChatHint
  ///
  /// In en, this message translates to:
  /// **'Message the class…'**
  String get teacherLiveChatHint;

  /// teacherBoardConflict
  ///
  /// In en, this message translates to:
  /// **'The board was changed by someone else. Reload before drawing again.'**
  String get teacherBoardConflict;

  /// teacherBoardLocked
  ///
  /// In en, this message translates to:
  /// **'Student drawing is locked.'**
  String get teacherBoardLocked;

  /// teacherBoardUnlocked
  ///
  /// In en, this message translates to:
  /// **'Student drawing is unlocked.'**
  String get teacherBoardUnlocked;

  /// teacherBoardSave
  ///
  /// In en, this message translates to:
  /// **'Save board'**
  String get teacherBoardSave;

  /// teacherBoardLock
  ///
  /// In en, this message translates to:
  /// **'Lock student drawing'**
  String get teacherBoardLock;

  /// teacherBoardUnlock
  ///
  /// In en, this message translates to:
  /// **'Allow drawing'**
  String get teacherBoardUnlock;

  /// teacherBoardUnsaved
  ///
  /// In en, this message translates to:
  /// **'There are unsaved strokes.'**
  String get teacherBoardUnsaved;

  /// teacherBoardNote
  ///
  /// In en, this message translates to:
  /// **'Freehand strokes are shown in the app. Other content types are kept when saving.'**
  String get teacherBoardNote;

  /// Parent load error: timeout
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please check your network and try again.'**
  String get parentLoadErrorTimeout;

  /// Parent load error: failure without message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get parentLoadErrorGeneric;

  /// Parent load error: network
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Please check your network.'**
  String get parentLoadErrorNetwork;

  /// Parent load error: unauthorized
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get parentLoadErrorUnauthorized;

  /// Parent home load error fallback
  ///
  /// In en, this message translates to:
  /// **'Unable to load data right now.'**
  String get parentLoadErrorHomeUnknown;

  /// Parent schedule load error fallback
  ///
  /// In en, this message translates to:
  /// **'Unable to load the schedule. Please tap \"Try again\".'**
  String get parentLoadErrorScheduleUnknown;

  /// Manage children generic error
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String parentManageChildrenError(String error);

  /// Student UI: {count} min
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String studentNotifMinutesAgo(int count);

  /// Student UI: {count} h
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String studentNotifHoursAgo(int count);

  /// Student UI: {count} d
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String studentNotifDaysAgo(int count);

  /// Student UI: Mark all read
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get studentNotifMarkAllRead;

  /// Student UI: Earlier
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get studentNotifEarlier;

  /// Student UI: No notifications
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get studentNotifEmptyTitle;

  /// Student UI: You'll be notified when there are new updates on courses, assignments or events.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified when there are new updates on courses, assignments or events.'**
  String get studentNotifEmptySubtitle;

  /// Student UI: Unable to load notifications
  ///
  /// In en, this message translates to:
  /// **'Unable to load notifications'**
  String get studentNotifLoadError;

  /// Student UI: Family link
  ///
  /// In en, this message translates to:
  /// **'Family link'**
  String get studentFamilyTitle;

  /// Student UI: Link requests
  ///
  /// In en, this message translates to:
  /// **'Link requests'**
  String get studentFamilyRequestsTitle;

  /// Student UI: Linked parents
  ///
  /// In en, this message translates to:
  /// **'Linked parents'**
  String get studentFamilyLinkedParentsTitle;

  /// Student UI: No parents are linked with you yet.
  ///
  /// In en, this message translates to:
  /// **'No parents are linked with you yet.'**
  String get studentFamilyNoLinkedParents;

  /// Student UI: No links yet
  ///
  /// In en, this message translates to:
  /// **'No links yet'**
  String get studentFamilyEmptyTitle;

  /// Student UI: Parents can send a link request from their app to follow your learning progress.
  ///
  /// In en, this message translates to:
  /// **'Parents can send a link request from their app to follow your learning progress.'**
  String get studentFamilyEmptySubtitle;

  /// Student UI: Unlink?
  ///
  /// In en, this message translates to:
  /// **'Unlink?'**
  String get studentFamilyUnlinkConfirmTitle;

  /// Student UI: Are you sure you want to unlink from {name}? The parent will no longer be able to follow your learning progress.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unlink from {name}? The parent will no longer be able to follow your learning progress.'**
  String studentFamilyUnlinkConfirmMessage(String name);

  /// Student UI: Trending searches
  ///
  /// In en, this message translates to:
  /// **'Trending searches'**
  String get studentSearchTrendingTitle;

  /// Student UI: Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get studentTopBarMenuTooltip;

  /// Student UI: Filter
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get studentAchievementFilterLabel;

  /// Student UI: {minutes}m
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String studentExerciseTimeLimitShort(int minutes);

  /// Student UI: {points} pts
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String studentExercisePointsShort(int points);

  /// Lesson topic fallback from subject
  ///
  /// In en, this message translates to:
  /// **'Topic: {subject}'**
  String parentScheduleTopicFallback(String subject);

  /// Teacher schedule editor weekday: Monday
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get teacherScheduleMonday;

  /// Teacher schedule editor weekday: Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get teacherScheduleTuesday;

  /// Teacher schedule editor weekday: Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get teacherScheduleWednesday;

  /// Teacher schedule editor weekday: Thursday
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get teacherScheduleThursday;

  /// Teacher schedule editor weekday: Friday
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get teacherScheduleFriday;

  /// Teacher schedule editor weekday: Saturday
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get teacherScheduleSaturday;

  /// Title of the 7-day study minutes bar chart on a public profile
  ///
  /// In en, this message translates to:
  /// **'Study minutes, last 7 days'**
  String get studentPublicProfileWeeklyMinutes;

  /// Sum of the 7-day study minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min total'**
  String studentPublicProfileWeeklyMinutesTotal(int minutes);

  /// Tooltip/semantics for one day bar
  ///
  /// In en, this message translates to:
  /// **'{day}: {minutes} min'**
  String studentPublicProfileWeeklyMinutesBar(String day, int minutes);

  /// Label for today in the weekly study chart
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get studentPublicProfileToday;

  /// Level with percent progress inside the level
  ///
  /// In en, this message translates to:
  /// **'{level} ({progress}%)'**
  String studentPublicProfileLevelValue(int level, int progress);

  /// Semantics hint for tapping a contest leaderboard row
  ///
  /// In en, this message translates to:
  /// **'View {name}\'s profile'**
  String studentContestLeaderboardOpenProfile(String name);

  /// Chat composer attach button tooltip
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get studentMsgAttach;

  /// Attach sheet option: pick images
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get studentMsgAttachImage;

  /// Attach sheet option: pick files
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get studentMsgAttachFile;

  /// Remove pending attachment
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String studentMsgAttachRemove(String name);

  /// Pending attachment uploading
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get studentMsgAttachUploading;

  /// ATTACHMENT_TOO_LARGE
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 4 MB.'**
  String get studentMsgAttachTooLarge;

  /// ATTACHMENT_TYPE_NOT_ALLOWED
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type. You can send images, PDF, Word, Excel, PowerPoint, ZIP or TXT.'**
  String get studentMsgAttachTypeNotAllowed;

  /// ATTACHMENT_FILE_REQUIRED / picker error
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file.'**
  String get studentMsgAttachUnreadable;

  /// ATTACHMENT_NOT_FOUND
  ///
  /// In en, this message translates to:
  /// **'The attachment is no longer available. Please choose it again.'**
  String get studentMsgAttachGone;

  /// ATTACHMENT_ALREADY_USED
  ///
  /// In en, this message translates to:
  /// **'This file was already sent. Please choose it again.'**
  String get studentMsgAttachUsed;

  /// TOO_MANY_ATTACHMENTS
  ///
  /// In en, this message translates to:
  /// **'You can send up to 10 files per message.'**
  String get studentMsgAttachTooMany;

  /// ATTACHMENTS_UNAVAILABLE
  ///
  /// In en, this message translates to:
  /// **'Attachments are temporarily unavailable.'**
  String get studentMsgAttachUnavailable;

  /// Open attachment failed
  ///
  /// In en, this message translates to:
  /// **'Could not open the file. Please try again.'**
  String get studentMsgAttachOpenFailed;

  /// Conversation list preview for image-only message
  ///
  /// In en, this message translates to:
  /// **'[Photo]'**
  String get studentMsgPreviewImage;

  /// Conversation list preview for file-only message
  ///
  /// In en, this message translates to:
  /// **'[File]'**
  String get studentMsgPreviewFile;

  /// Join livestream 409 SESSION_CANCELLED
  ///
  /// In en, this message translates to:
  /// **'This class has been cancelled.'**
  String get studentLiveErrorCancelled;

  /// Quiz 403 QUIZ_LOCKED_BY_CONTEST
  ///
  /// In en, this message translates to:
  /// **'This quiz is being used in a contest. Please take it from the Contests section.'**
  String get studentQuizLockedByContest;

  /// Badge delivery_mode=self_paced
  ///
  /// In en, this message translates to:
  /// **'Self-paced'**
  String get courseDeliverySelfPaced;

  /// Badge delivery_mode=cohort
  ///
  /// In en, this message translates to:
  /// **'Class-based'**
  String get courseDeliveryCohort;

  /// Course access card headline when cohort course has no open class
  ///
  /// In en, this message translates to:
  /// **'No open class yet'**
  String get courseNoOpenClassHeadline;

  /// Course access card subtitle when no open class
  ///
  /// In en, this message translates to:
  /// **'This class-based course has no class with open seats yet.'**
  String get courseNoOpenClassSubtitle;

  /// Snackbar when free enroll returns 409 COURSE_NO_OPEN_CLASS
  ///
  /// In en, this message translates to:
  /// **'This course has no open class yet. Turn on \"Notify me when a class opens\" to get notified.'**
  String get courseEnrollNoOpenClass;

  /// Intake subscription toggle label
  ///
  /// In en, this message translates to:
  /// **'Notify me when a class opens'**
  String get courseIntakeNotifyTitle;

  /// Snackbar after subscribing intake
  ///
  /// In en, this message translates to:
  /// **'You will be notified when a class opens'**
  String get courseIntakeSubscribed;

  /// Snackbar after unsubscribing intake
  ///
  /// In en, this message translates to:
  /// **'Class opening notifications turned off'**
  String get courseIntakeUnsubscribed;

  /// Intake error COURSE_HAS_OPEN_CLASS
  ///
  /// In en, this message translates to:
  /// **'A class is now open, you can enroll now'**
  String get courseIntakeHasOpenClass;

  /// Intake error ALREADY_ENROLLED
  ///
  /// In en, this message translates to:
  /// **'You are already enrolled in this course'**
  String get courseIntakeAlreadyEnrolled;

  /// Intake error COURSE_NOT_COHORT
  ///
  /// In en, this message translates to:
  /// **'This course is not class-based'**
  String get courseIntakeNotCohort;

  /// Intake error 404
  ///
  /// In en, this message translates to:
  /// **'This course is no longer available'**
  String get courseIntakeCourseUnavailable;

  /// Intake generic toggle error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update class opening notifications, please try again'**
  String get courseIntakeUpdateFailed;

  /// Intake load error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load class opening notification status'**
  String get courseIntakeLoadFailed;

  /// Certificate PDF url missing
  ///
  /// In en, this message translates to:
  /// **'The certificate PDF is being prepared, please try again in a few minutes'**
  String get certificatePdfPreparing;

  /// Certificate refetch failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the certificate file, please try again'**
  String get certificatePdfLoadFailed;

  /// studentGroupCancelRequest
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get studentGroupCancelRequest;

  /// studentGroupCancelRequestTitle
  ///
  /// In en, this message translates to:
  /// **'Cancel join request?'**
  String get studentGroupCancelRequestTitle;

  /// studentGroupCancelRequestMessage
  ///
  /// In en, this message translates to:
  /// **'Your request to join \"{name}\" will be withdrawn. You can send a new one later.'**
  String studentGroupCancelRequestMessage(String name);

  /// studentGroupRequestCancelledToast
  ///
  /// In en, this message translates to:
  /// **'Join request cancelled'**
  String get studentGroupRequestCancelledToast;

  /// studentGroupErrorRequestNotFound
  ///
  /// In en, this message translates to:
  /// **'This join request no longer exists.'**
  String get studentGroupErrorRequestNotFound;

  /// studentGroupErrorMemberNotBanned
  ///
  /// In en, this message translates to:
  /// **'This person is not banned.'**
  String get studentGroupErrorMemberNotBanned;

  /// studentReviewOwnCourse
  ///
  /// In en, this message translates to:
  /// **'You cannot review your own course.'**
  String get studentReviewOwnCourse;

  /// studentReviewNeedEnrollment
  ///
  /// In en, this message translates to:
  /// **'You need to enroll in this course to review it.'**
  String get studentReviewNeedEnrollment;

  /// studentSearchLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more results'**
  String get studentSearchLoadMore;

  /// studentSearchKeywordInvalid
  ///
  /// In en, this message translates to:
  /// **'Keywords must be 1 to 100 characters.'**
  String get studentSearchKeywordInvalid;

  /// studentSearchPartialFailed
  ///
  /// In en, this message translates to:
  /// **'Some results could not be loaded.'**
  String get studentSearchPartialFailed;

  /// studentSearchInCourse
  ///
  /// In en, this message translates to:
  /// **'In {course}'**
  String studentSearchInCourse(String course);

  /// studentInstructorReviewsEmpty
  ///
  /// In en, this message translates to:
  /// **'This instructor has no reviews yet.'**
  String get studentInstructorReviewsEmpty;

  /// studentInstructorReviewsLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews.'**
  String get studentInstructorReviewsLoadFailed;

  /// studentInstructorReviewsLoadMore
  ///
  /// In en, this message translates to:
  /// **'Show more reviews'**
  String get studentInstructorReviewsLoadMore;

  /// studentInstructorReviewCourse
  ///
  /// In en, this message translates to:
  /// **'Course: {course}'**
  String studentInstructorReviewCourse(String course);

  /// studentDiscussionYouUpvoted
  ///
  /// In en, this message translates to:
  /// **'You upvoted'**
  String get studentDiscussionYouUpvoted;

  /// studentDiscussionYouDownvoted
  ///
  /// In en, this message translates to:
  /// **'You downvoted'**
  String get studentDiscussionYouDownvoted;

  /// Explore course card when course has no ratings
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get studentExploreNoRating;

  /// studentSearchSeeAllLessons
  ///
  /// In en, this message translates to:
  /// **'See all {count} lessons'**
  String studentSearchSeeAllLessons(int count);

  /// studentSearchSeeAllQuizzes
  ///
  /// In en, this message translates to:
  /// **'See all {count} quizzes'**
  String studentSearchSeeAllQuizzes(int count);

  /// studentSearchQuizInLesson
  ///
  /// In en, this message translates to:
  /// **'Opens the lesson containing it · {course}'**
  String studentSearchQuizInLesson(String course);

  /// Switch: push_course_updates
  ///
  /// In en, this message translates to:
  /// **'Course updates and new lessons'**
  String get settingsNotifCourseUpdates;

  /// Switch: push_quiz_reminders
  ///
  /// In en, this message translates to:
  /// **'Quiz reminders'**
  String get settingsNotifQuizReminders;

  /// Switch: push_promotions
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get settingsNotifPromotions;

  /// Switch: push_achievements
  ///
  /// In en, this message translates to:
  /// **'Achievements, certificates and points'**
  String get settingsNotifAchievements;

  /// Switch: push_streak_reminders
  ///
  /// In en, this message translates to:
  /// **'Streak reminders'**
  String get settingsNotifStreakReminders;

  /// Note under notification switches
  ///
  /// In en, this message translates to:
  /// **'Turning an item off stops instant alerts for it, but those notifications still appear in your notification list. Account, payment, security and schedule reminder notifications are always sent.'**
  String get settingsNotifNote;

  /// Snackbar when PUT notification settings fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save notification settings. The previous value was restored.'**
  String get settingsNotifSaveFailed;

  /// Inline error when GET notification settings fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notification settings. {reason}'**
  String settingsNotifLoadFailed(String reason);

  /// Recordings section on ended live class
  ///
  /// In en, this message translates to:
  /// **'Class recordings'**
  String get studentLiveRecordingsTitle;

  /// No recordings for ended live class
  ///
  /// In en, this message translates to:
  /// **'No recordings yet'**
  String get studentLiveRecordingsEmpty;

  /// Recordings list failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load recordings.'**
  String get studentLiveRecordingsLoadFailed;

  /// Recording status active
  ///
  /// In en, this message translates to:
  /// **'Recording is processing'**
  String get studentLiveRecordingProcessing;

  /// Recording status failed
  ///
  /// In en, this message translates to:
  /// **'Recording failed'**
  String get studentLiveRecordingFailed;

  /// Recording no longer playable
  ///
  /// In en, this message translates to:
  /// **'This recording can\'t be played right now.'**
  String get studentLiveRecordingUnavailable;

  /// Recording list item title
  ///
  /// In en, this message translates to:
  /// **'Recording {time}'**
  String studentLiveRecordingItem(String time);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Elevating education'**
  String get splashTagline;

  /// No description provided for @onboardingAiEngine.
  ///
  /// In en, this message translates to:
  /// **'AI Engine'**
  String get onboardingAiEngine;

  /// No description provided for @onboardingAiEngineActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get onboardingAiEngineActive;

  /// No description provided for @onboardingMentorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Expert mentors'**
  String get onboardingMentorsLabel;

  /// No description provided for @onboardingLearnersLabel.
  ///
  /// In en, this message translates to:
  /// **'Active learners'**
  String get onboardingLearnersLabel;

  /// No description provided for @authSelectRoleListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use ForteX?'**
  String get authSelectRoleListSubtitle;

  /// No description provided for @drawerGroupStudy.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get drawerGroupStudy;

  /// No description provided for @drawerGroupCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get drawerGroupCommunity;

  /// No description provided for @drawerGroupCompete.
  ///
  /// In en, this message translates to:
  /// **'Compete'**
  String get drawerGroupCompete;

  /// No description provided for @drawerGroupWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get drawerGroupWallet;

  /// No description provided for @drawerGroupOther.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get drawerGroupOther;

  /// studentHeaderNotificationsUnread
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String studentHeaderNotificationsUnread(int count);

  /// No description provided for @studentLearningStatInProgress.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get studentLearningStatInProgress;

  /// No description provided for @studentLearningStatCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get studentLearningStatCompleted;

  /// No description provided for @studentLearningStatLessonsDone.
  ///
  /// In en, this message translates to:
  /// **'lessons done'**
  String get studentLearningStatLessonsDone;

  /// No description provided for @studentLearningShortcutExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get studentLearningShortcutExplore;

  /// No description provided for @studentLearningShortcutSearch.
  ///
  /// In en, this message translates to:
  /// **'Find courses'**
  String get studentLearningShortcutSearch;

  /// No description provided for @studentAllCoursesStatAvgProgress.
  ///
  /// In en, this message translates to:
  /// **'Avg. progress'**
  String get studentAllCoursesStatAvgProgress;

  /// No description provided for @studentBookmarkSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to remove'**
  String get studentBookmarkSwipeHint;

  /// Home greeting title
  ///
  /// In en, this message translates to:
  /// **'Keep learning, {name}!'**
  String studentHomeGreetingTitle(String name);

  /// Home next session eyebrow
  ///
  /// In en, this message translates to:
  /// **'Next session · {time}'**
  String studentHomeNextSessionEyebrow(String time);

  /// No description provided for @studentHomeSessionDetails.
  ///
  /// In en, this message translates to:
  /// **'View session details'**
  String get studentHomeSessionDetails;

  /// No description provided for @studentHomeDueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get studentHomeDueSoonTitle;

  /// Grades: open one class grades
  ///
  /// In en, this message translates to:
  /// **'View class'**
  String get studentGradesViewClass;

  /// Schedule header strip: month label
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get studentScheduleStripMonth;

  /// Schedule header strip: event days label
  ///
  /// In en, this message translates to:
  /// **'days with classes'**
  String get studentScheduleStripEventDays;

  /// Schedule header strip: selected day activity count label
  ///
  /// In en, this message translates to:
  /// **'activities that day'**
  String get studentScheduleStripDayActivities;

  /// studentPortfolioHideSection
  ///
  /// In en, this message translates to:
  /// **'Hide {section}'**
  String studentPortfolioHideSection(String section);

  /// studentPortfolioShowSection
  ///
  /// In en, this message translates to:
  /// **'Show {section}'**
  String studentPortfolioShowSection(String section);

  /// studentPortfolioRemoveItem
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String studentPortfolioRemoveItem(String name);

  /// No description provided for @studentGroupRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get studentGroupRoleLabel;

  /// Achievement tab shortcut section title
  ///
  /// In en, this message translates to:
  /// **'Compete & Wallet'**
  String get studentAchievementCompeteWalletTitle;

  /// Achievement shortcut to coins
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get studentAchievementShortcutCoins;

  /// Achievement shortcut to vouchers
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get studentAchievementShortcutVouchers;

  /// Short rank label in my-rank bar
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get studentLeaderboardRankShort;

  /// Account community row subtitle
  ///
  /// In en, this message translates to:
  /// **'Friends and friend requests'**
  String get accountCommunityFriendsHint;

  /// Account community row subtitle
  ///
  /// In en, this message translates to:
  /// **'Study groups with friends'**
  String get accountCommunityGroupsHint;

  /// Account community row subtitle
  ///
  /// In en, this message translates to:
  /// **'Q&A and discussions'**
  String get accountCommunityForumHint;

  /// Account community row subtitle
  ///
  /// In en, this message translates to:
  /// **'Check a certificate number'**
  String get accountCommunityCertHint;

  /// No description provided for @studentCourseBuyOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Buy on the web'**
  String get studentCourseBuyOnWeb;

  /// No description provided for @studentAttendanceByClass.
  ///
  /// In en, this message translates to:
  /// **'By class'**
  String get studentAttendanceByClass;

  /// No description provided for @studentAttendanceRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get studentAttendanceRecent;

  /// No description provided for @studentAttendanceClassCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String studentAttendanceClassCount(int count);

  /// No description provided for @studentGradesLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get studentGradesLatest;

  /// Account row opening own public profile
  ///
  /// In en, this message translates to:
  /// **'View public profile'**
  String get studentViewPublicProfile;

  /// Account row subtitle for own public profile
  ///
  /// In en, this message translates to:
  /// **'See what others see'**
  String get studentViewPublicProfileHint;

  /// Inline level stat on a public profile
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String studentPublicProfileStatLevel(int level);

  /// Inline points stat; points is pre-formatted
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String studentPublicProfileStatPoints(String points);

  /// Inline daily streak stat
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String studentPublicProfileStatStreak(int days);

  /// Inline completed courses stat
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String studentPublicProfileStatCourses(int count);

  /// Caption next to the level progress bar
  ///
  /// In en, this message translates to:
  /// **'{progress}% to level {next}'**
  String studentPublicProfileLevelNext(int progress, int next);

  /// Public profile tab: achievements
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get studentPublicProfileTabAchievements;

  /// Public profile tab: completed courses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studentPublicProfileTabCourses;

  /// Public profile tab: activity
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get studentPublicProfileTabActivity;

  /// Caption of the daily activity grid on a public profile
  ///
  /// In en, this message translates to:
  /// **'Daily activity'**
  String get studentPublicProfileDailyActivity;

  /// Parent bottom nav tab: account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get parentNavAccount;

  /// Semantics hint of the parent child picker row
  ///
  /// In en, this message translates to:
  /// **'Change child'**
  String get parentChildBarHint;

  /// Title of the parent child picker sheet
  ///
  /// In en, this message translates to:
  /// **'Viewing'**
  String get parentChildPickerTitle;

  /// Child picker option to view every linked child (home only)
  ///
  /// In en, this message translates to:
  /// **'All {count} children'**
  String parentChildAll(int count);

  /// Subtitle of the all-children option
  ///
  /// In en, this message translates to:
  /// **'Home only'**
  String get parentChildAllHomeOnly;

  /// Parent drawer group: child tracking
  ///
  /// In en, this message translates to:
  /// **'Your child'**
  String get parentDrawerGroupTrack;

  /// Parent drawer group: messaging
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get parentDrawerGroupContact;

  /// Parent drawer group: tuition
  ///
  /// In en, this message translates to:
  /// **'Tuition'**
  String get parentDrawerGroupTuition;

  /// Parent drawer item: attendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentDrawerAttendance;

  /// Parent drawer item: absence requests
  ///
  /// In en, this message translates to:
  /// **'Request absence'**
  String get parentDrawerAbsence;

  /// Parent drawer item: insights
  ///
  /// In en, this message translates to:
  /// **'Insights & feedback'**
  String get parentDrawerInsights;

  /// Parent drawer item: teacher contacts
  ///
  /// In en, this message translates to:
  /// **'Your child\'s teachers'**
  String get parentDrawerTeachers;

  /// Parent drawer item: tuition tab
  ///
  /// In en, this message translates to:
  /// **'Orders & tuition'**
  String get parentDrawerOrders;

  /// Parent drawer item: payment history
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get parentDrawerPaymentHistory;

  /// Settings row for parents to manage linked children
  ///
  /// In en, this message translates to:
  /// **'Link children'**
  String get settingsLinkChildren;

  /// parentPaySectionPending
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get parentPaySectionPending;

  /// parentPaySectionRecent
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get parentPaySectionRecent;

  /// parentPayHistory
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get parentPayHistory;

  /// parentPayFilterPending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get parentPayFilterPending;

  /// parentPayCreatedBy
  ///
  /// In en, this message translates to:
  /// **'Created by {name} · {date}'**
  String parentPayCreatedBy(String name, String date);

  /// Parent tuition: order subtitle, child placed the order
  ///
  /// In en, this message translates to:
  /// **'Ordered by child · {date}'**
  String parentPayOrderedByChild(String date);

  /// Parent tuition: segmented filter, orders awaiting payment
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get parentPaySegmentPending;

  /// Parent tuition: segmented filter, paid or closed orders
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get parentPaySegmentDone;

  /// parentPayOnBehalf
  ///
  /// In en, this message translates to:
  /// **'Pay for child'**
  String get parentPayOnBehalf;

  /// parentPayHoldToday
  ///
  /// In en, this message translates to:
  /// **'Held until today'**
  String get parentPayHoldToday;

  /// parentPayHoldUntil
  ///
  /// In en, this message translates to:
  /// **'Held until {time}'**
  String parentPayHoldUntil(String time);

  /// parentPayReconciling
  ///
  /// In en, this message translates to:
  /// **'Reconciling'**
  String get parentPayReconciling;

  /// parentPayEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get parentPayEmptyTitle;

  /// parentPayEmptyText
  ///
  /// In en, this message translates to:
  /// **'Orders your child creates will appear here.'**
  String get parentPayEmptyText;

  /// parentPayDeniedTitle
  ///
  /// In en, this message translates to:
  /// **'No permission yet'**
  String get parentPayDeniedTitle;

  /// parentPayDeniedText
  ///
  /// In en, this message translates to:
  /// **'Ask your child to turn on Tuition access.'**
  String get parentPayDeniedText;

  /// parentPayDeniedChild
  ///
  /// In en, this message translates to:
  /// **'{name} has not turned on Tuition access.'**
  String parentPayDeniedChild(String name);

  /// parentPayDemoLabel
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get parentPayDemoLabel;

  /// parentPayCourses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get parentPayCourses;

  /// parentPayTransferNote
  ///
  /// In en, this message translates to:
  /// **'Already transferred? Don\'t transfer again.'**
  String get parentPayTransferNote;

  /// parentPayLateNote
  ///
  /// In en, this message translates to:
  /// **'Payment received after the deadline, it will be refunded.'**
  String get parentPayLateNote;

  /// parentPayAmountButton
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String parentPayAmountButton(String amount);

  /// parentPayReopenQr
  ///
  /// In en, this message translates to:
  /// **'Reopen QR code'**
  String get parentPayReopenQr;

  /// parentPayDownloadReceipt
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get parentPayDownloadReceipt;

  /// No description provided for @parentPayReceiptNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The receipt is available once the order is fully paid.'**
  String get parentPayReceiptNotAvailable;

  /// parentPayReceiptFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the receipt.'**
  String get parentPayReceiptFailed;

  /// parentPayQrTitle
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get parentPayQrTitle;

  /// parentPayQrExpiresIn
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String parentPayQrExpiresIn(String time);

  /// parentPayQrScanHint
  ///
  /// In en, this message translates to:
  /// **'Scan with your banking app'**
  String get parentPayQrScanHint;

  /// parentPayQrNoQr
  ///
  /// In en, this message translates to:
  /// **'Transfer using the details below.'**
  String get parentPayQrNoQr;

  /// parentPayQrSemantics
  ///
  /// In en, this message translates to:
  /// **'VietQR code'**
  String get parentPayQrSemantics;

  /// parentPayQrWaiting
  ///
  /// In en, this message translates to:
  /// **'When done, tap the button below.'**
  String get parentPayQrWaiting;

  /// parentPayQrChecking
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get parentPayQrChecking;

  /// parentPayQrNotFound
  ///
  /// In en, this message translates to:
  /// **'No transfer yet. The app will check again in {seconds} s.'**
  String parentPayQrNotFound(int seconds);

  /// parentPayQrExhausted
  ///
  /// In en, this message translates to:
  /// **'No transfer yet. We keep reconciling in the background.'**
  String get parentPayQrExhausted;

  /// parentPayQrAccount
  ///
  /// In en, this message translates to:
  /// **'Account no.'**
  String get parentPayQrAccount;

  /// parentPayQrAmount
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get parentPayQrAmount;

  /// parentPayQrContent
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get parentPayQrContent;

  /// parentPayQrCopy
  ///
  /// In en, this message translates to:
  /// **'Copy {label}'**
  String parentPayQrCopy(String label);

  /// parentPayQrCopied
  ///
  /// In en, this message translates to:
  /// **'{label} copied'**
  String parentPayQrCopied(String label);

  /// parentPayQrConfirm
  ///
  /// In en, this message translates to:
  /// **'I\'ve transferred'**
  String get parentPayQrConfirm;

  /// parentPayQrRecheck
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get parentPayQrRecheck;

  /// parentPayQrCreateFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the payment code'**
  String get parentPayQrCreateFailed;

  /// parentPayQrNotPayable
  ///
  /// In en, this message translates to:
  /// **'This order can no longer be paid.'**
  String get parentPayQrNotPayable;

  /// parentPayResultSuccessText
  ///
  /// In en, this message translates to:
  /// **'The course is now in your child\'s account.'**
  String get parentPayResultSuccessText;

  /// parentPayResultOrderCode
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get parentPayResultOrderCode;

  /// parentPayBackToTuition
  ///
  /// In en, this message translates to:
  /// **'Back to Tuition'**
  String get parentPayBackToTuition;

  /// parentPayResultExpiredTitle
  ///
  /// In en, this message translates to:
  /// **'QR code expired'**
  String get parentPayResultExpiredTitle;

  /// parentPayViewOrder
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get parentPayViewOrder;

  /// parentPayResultErrorTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check yet'**
  String get parentPayResultErrorTitle;

  /// parentPayResultErrorText
  ///
  /// In en, this message translates to:
  /// **'Money you sent is safe. Try again in a few minutes.'**
  String get parentPayResultErrorText;

  /// parentPayHistoryTitle
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get parentPayHistoryTitle;

  /// parentPayHistoryEmpty
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get parentPayHistoryEmpty;

  /// parentPayMonth
  ///
  /// In en, this message translates to:
  /// **'Month {month}'**
  String parentPayMonth(int month);

  /// parentPayMonthShort
  ///
  /// In en, this message translates to:
  /// **'M{month}'**
  String parentPayMonthShort(int month);

  /// parentPayRefundedSuffix
  ///
  /// In en, this message translates to:
  /// **'refunded'**
  String get parentPayRefundedSuffix;

  /// Parent tuition hero: amount paid this calendar year
  ///
  /// In en, this message translates to:
  /// **'Paid this year'**
  String get parentPayHeroPaidYear;

  /// Parent tuition hero: number of orders waiting for payment
  ///
  /// In en, this message translates to:
  /// **'Pending orders'**
  String get parentPayHeroPendingCount;

  /// Short money amount in thousands
  ///
  /// In en, this message translates to:
  /// **'{value}k'**
  String parentPayAmountThousands(String value);

  /// Short money amount in millions
  ///
  /// In en, this message translates to:
  /// **'{value}M'**
  String parentPayAmountMillions(String value);

  /// Short money amount in billions
  ///
  /// In en, this message translates to:
  /// **'{value}B'**
  String parentPayAmountBillions(String value);

  /// Parent home: section of items needing action
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get parentHomeTodoTitle;

  /// Parent home: today's classes section
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get parentHomeTodayTitle;

  /// Parent home: no class today
  ///
  /// In en, this message translates to:
  /// **'No classes today'**
  String get parentHomeTodayEmpty;

  /// Parent home: link to schedule tab
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get parentHomeViewSchedule;

  /// Parent home: weekly summary section
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get parentHomeWeekTitle;

  /// Parent home: link to insights
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get parentHomeViewInsights;

  /// Parent home: label after average score value
  ///
  /// In en, this message translates to:
  /// **'avg score'**
  String get parentHomeAvgScoreLabel;

  /// Parent home: label after graded class count
  ///
  /// In en, this message translates to:
  /// **'graded classes'**
  String get parentHomeGradedClassesLabel;

  /// Parent home: full-screen error title
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get parentHomeLoadFailedTitle;

  /// Parent home: empty state title
  ///
  /// In en, this message translates to:
  /// **'No child linked'**
  String get parentHomeNoChildTitle;

  /// Parent home: empty state body
  ///
  /// In en, this message translates to:
  /// **'Link your child to follow their learning.'**
  String get parentHomeNoChildBody;

  /// Parent home: empty state button
  ///
  /// In en, this message translates to:
  /// **'Link child'**
  String get parentHomeNoChildAction;

  /// Parent insights tab: monthly/weekly report
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get parentInsightsTabReport;

  /// Parent insights tab: weekly notes
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get parentInsightsTabWeekly;

  /// Parent insights tab: scores
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get parentInsightsTabScores;

  /// Parent insights tab: study time
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get parentInsightsTabTime;

  /// Parent insights report: criteria section
  ///
  /// In en, this message translates to:
  /// **'Criteria'**
  String get parentInsightsCriteria;

  /// Parent insights report: summary section
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get parentInsightsSummary;

  /// Parent insights scores: series section
  ///
  /// In en, this message translates to:
  /// **'During the period'**
  String get parentInsightsSeries;

  /// Parent insights scores: notes section
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get parentInsightsNotes;

  /// Parent insights time: per-bucket section
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get parentInsightsByBucket;

  /// Parent account: children section title
  ///
  /// In en, this message translates to:
  /// **'Your children'**
  String get parentAccountChildrenTitle;

  /// Parent account hero: number of linked children
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No linked children} =1{1 linked child} other{{count} linked children}}'**
  String parentAccountLinkedChildren(int count);

  /// Parent home: section with the latest feedback
  ///
  /// In en, this message translates to:
  /// **'New feedback'**
  String get parentHomeLatestComment;

  /// Parent account: link to manage children
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get parentAccountManage;

  /// Manage children: linked children section
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get parentChildrenLinkedTitle;

  /// Manage children: pending sent requests section
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get parentChildrenPendingTitle;

  /// Link child: helper under email field
  ///
  /// In en, this message translates to:
  /// **'Your child confirms in the app.'**
  String get parentLinkEmailHelper;

  /// Teacher contacts: short message action
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get parentTeacherMessageShort;

  /// Learning tab: classes section
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get parentLearnSectionClasses;

  /// Learning tab: homework section
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get parentLearnSectionHomework;

  /// Learning tab: online courses section
  ///
  /// In en, this message translates to:
  /// **'Online courses'**
  String get parentLearnSectionCourses;

  /// Learning tab: insights section
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get parentLearnSectionInsights;

  /// Learning tab: suggestions section
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get parentLearnSectionSuggestions;

  /// Learning tab: see more action
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get parentLearnSeeMore;

  /// Learning: open suggested courses
  ///
  /// In en, this message translates to:
  /// **'View suggested courses'**
  String get parentLearnViewSuggested;

  /// Insights shortcut: report tab
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get parentLearnTabReport;

  /// Insights shortcut: weekly tab
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get parentLearnTabWeekly;

  /// Insights shortcut: scores tab
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get parentLearnTabScores;

  /// Insights shortcut: time tab
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get parentLearnTabTime;

  /// Learning tab: homework to submit
  ///
  /// In en, this message translates to:
  /// **'{count} to submit'**
  String parentLearnHomeworkToSubmit(int count);

  /// Learning tab: overdue homework count
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String parentLearnHomeworkOverdue(int count);

  /// Learning tab: homework not yet submitted (incl. overdue)
  ///
  /// In en, this message translates to:
  /// **'{count} not submitted'**
  String parentLearnHomeworkNotSubmitted(int count);

  /// Learning tab: submitted homework awaiting grade or not passed
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting review'**
  String parentLearnHomeworkAwaitingReview(int count);

  /// Learning tab: subtitle of awaiting review homework row
  ///
  /// In en, this message translates to:
  /// **'Submitted, awaiting grade or not passed'**
  String get parentLearnHomeworkAwaitingReviewHint;

  /// Class detail: sessions stat label
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get parentLearnStatSessions;

  /// Class detail: sessions section
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get parentLearnSectionSessions;

  /// Homework filter: not submitted yet
  ///
  /// In en, this message translates to:
  /// **'To submit'**
  String get parentLearnFilterToSubmit;

  /// Homework detail: due label
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get parentLearnDueLabel;

  /// Homework detail: submission label
  ///
  /// In en, this message translates to:
  /// **'Submission'**
  String get parentLearnSubmissionLabel;

  /// Homework detail: requirements section
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get parentLearnSectionRequirements;

  /// Homework detail: child submission section
  ///
  /// In en, this message translates to:
  /// **'Child\'s work'**
  String get parentLearnSectionChildWork;

  /// Homework detail: copy reminder for child
  ///
  /// In en, this message translates to:
  /// **'Remind child'**
  String get parentLearnRemindChild;

  /// Progress: average stat label
  ///
  /// In en, this message translates to:
  /// **'avg. progress'**
  String get parentLearnStatAverage;

  /// Progress: enrolled stat label
  ///
  /// In en, this message translates to:
  /// **'enrolled courses'**
  String get parentLearnStatEnrolled;

  /// Learning tab hero: count of homework not submitted yet
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get parentLearnHeroNotSubmitted;

  /// Progress: homeroom note section
  ///
  /// In en, this message translates to:
  /// **'Homeroom teacher note'**
  String get parentLearnHomeroomNote;

  /// Recommended courses title
  ///
  /// In en, this message translates to:
  /// **'Suggested courses'**
  String get parentLearnRecommendedTitle;

  /// Schedule tab quick link to attendance with rate
  ///
  /// In en, this message translates to:
  /// **'Attendance {rate}%'**
  String parentScheduleQuickAttendance(int rate);

  /// Schedule tab: no sessions for the rest of the week
  ///
  /// In en, this message translates to:
  /// **'No classes'**
  String get parentScheduleEmptyWeekTitle;

  /// Schedule tab empty week body
  ///
  /// In en, this message translates to:
  /// **'No more classes this week.'**
  String get parentScheduleEmptyWeekBody;

  /// Tooltip: go to previous week
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get parentSchedulePrevWeek;

  /// Tooltip: go to next week
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get parentScheduleNextWeek;

  /// Day header for today in schedule list
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get parentScheduleDayToday;

  /// Day header: weekday + dd/MM
  ///
  /// In en, this message translates to:
  /// **'{weekday} {date}'**
  String parentScheduleDayHeader(String weekday, String date);

  /// Parent session detail app bar title
  ///
  /// In en, this message translates to:
  /// **'Class session'**
  String get parentSessionDetailTitle;

  /// Session status: upcoming
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get parentSessionStatusUpcoming;

  /// Session status: in progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get parentSessionStatusLive;

  /// Session status: cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentSessionStatusCancelled;

  /// Session status when an absence request is pending
  ///
  /// In en, this message translates to:
  /// **'Leave pending'**
  String get parentSessionLeavePending;

  /// Session status when an absence request is approved
  ///
  /// In en, this message translates to:
  /// **'Leave approved'**
  String get parentSessionLeaveApproved;

  /// Session detail label: time
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get parentSessionKvTime;

  /// Session detail label: room or platform
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get parentSessionKvRoom;

  /// Session detail label: teacher
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get parentSessionKvTeacher;

  /// Session detail label: child
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get parentSessionKvChild;

  /// Session detail label: quiz score
  ///
  /// In en, this message translates to:
  /// **'Quick quiz'**
  String get parentSessionKvQuiz;

  /// Session detail label: reschedule/cancel note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get parentSessionKvNote;

  /// Session detail section: content
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get parentSessionContentTitle;

  /// Session detail section: teacher comment
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s comment'**
  String get parentSessionCommentTitle;

  /// Session detail footer: request absence
  ///
  /// In en, this message translates to:
  /// **'Request leave for this class'**
  String get parentSessionRequestLeave;

  /// Session detail footer: view absence request
  ///
  /// In en, this message translates to:
  /// **'View request'**
  String get parentSessionViewRequest;

  /// Session detail footer: message teacher
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String parentSessionMessageNamed(String name);

  /// Attendance inline stat unit after x/y
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get parentAttendanceSessionsUnit;

  /// Attendance inline stat unit after percent
  ///
  /// In en, this message translates to:
  /// **'attendance'**
  String get parentAttendanceRateUnit;

  /// Attendance popover: absent without request
  ///
  /// In en, this message translates to:
  /// **'No request sent'**
  String get parentAttendanceNotExcused;

  /// Attendance popover link to absence form
  ///
  /// In en, this message translates to:
  /// **'Send a late request'**
  String get parentAttendanceRequestLate;

  /// Attendance link to absence list with count
  ///
  /// In en, this message translates to:
  /// **'Sent requests ({count})'**
  String parentAttendanceSentRequests(int count);

  /// Attendance link to absence list
  ///
  /// In en, this message translates to:
  /// **'Sent requests'**
  String get parentAttendanceSentRequestsPlain;

  /// Semantics label for one attendance cell
  ///
  /// In en, this message translates to:
  /// **'{status}, {date}'**
  String parentAttendanceCellLabel(String status, String date);

  /// Absence request list title
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get parentAbsenceListTitle;

  /// Absence form field label: session
  ///
  /// In en, this message translates to:
  /// **'Class to miss'**
  String get parentAbsenceFormSessionLabel;

  /// Absence form field label: note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get parentAbsenceFormNoteLabel;

  /// Absence reason chip
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get parentAbsenceReasonSick;

  /// Absence reason chip
  ///
  /// In en, this message translates to:
  /// **'Family matters'**
  String get parentAbsenceReasonFamily;

  /// Absence reason chip
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get parentAbsenceReasonExam;

  /// Absence reason chip
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get parentAbsenceReasonOther;

  /// Search field hint on parent search
  ///
  /// In en, this message translates to:
  /// **'Search classes, homework, courses, orders'**
  String get parentSearchHint;

  /// Recent searches header
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get parentSearchRecent;

  /// Clear recent searches
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get parentSearchClearRecent;

  /// Tooltip: clear the search field
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get parentSearchClearQuery;

  /// Filter chip
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get parentSearchFilterAll;

  /// Filter chip / group header
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get parentSearchFilterClasses;

  /// Filter chip / group header
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get parentSearchFilterHomework;

  /// Filter chip / group header
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get parentSearchFilterCourses;

  /// Filter chip / group header
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get parentSearchFilterOrders;

  /// Empty search result
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get parentSearchNoResults;

  /// Search data load error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your children\'s data'**
  String get parentSearchLoadFailed;

  /// Some search sources failed
  ///
  /// In en, this message translates to:
  /// **'Some data couldn\'t be loaded'**
  String get parentSearchPartialFailed;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get parentSearchRetry;

  /// Parent course detail: child owns the course, with progress
  ///
  /// In en, this message translates to:
  /// **'{name} is learning · {percent}%'**
  String parentCourseChildLearning(String name, String percent);

  /// Parent course detail: child has a pending order for this course
  ///
  /// In en, this message translates to:
  /// **'{name} has an order awaiting payment.'**
  String parentCoursePendingOrder(String name);

  /// Parent course detail: lesson open for trial
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get parentCourseTrialLesson;

  /// Parent home: label of the next class session block
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get parentHomeNextSession;

  /// Parent home: link opening the full to-do sheet
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String parentHomeViewAllCount(String count);

  /// Parent home: title of the full to-do sheet
  ///
  /// In en, this message translates to:
  /// **'To do ({count})'**
  String parentHomeTodoAllTitle(String count);

  /// Parent home: to-do row for an unexcused absence
  ///
  /// In en, this message translates to:
  /// **'Absent: {className}'**
  String parentHomeAbsentClass(String className);

  /// Parent home: to-do row for an order awaiting payment
  ///
  /// In en, this message translates to:
  /// **'Tuition {amount}'**
  String parentHomeTuitionAmount(String amount);

  /// Parent schedule hero stat: number of sessions this week
  ///
  /// In en, this message translates to:
  /// **'Sessions left this week'**
  String get parentScheduleStatWeekSessions;

  /// Parent schedule/attendance stat: absences without approved leave
  ///
  /// In en, this message translates to:
  /// **'Unexcused absences'**
  String get parentScheduleStatUnexcused;

  /// Parent attendance summary stat: total sessions
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get parentAttendanceStatSessions;

  /// Parent attendance summary subtitle
  ///
  /// In en, this message translates to:
  /// **'{attended}/{total} sessions attended'**
  String parentAttendanceSummarySub(int attended, int total);

  /// Session detail key-value label: class
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get parentSessionKvClass;

  /// Parent home shortcut: open the leave request form
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get parentHomeShortcutAbsence;

  /// Parent home shortcut: open the child's homework list
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get parentHomeShortcutHomework;

  /// Parent home shortcut: open the child's teachers to message
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get parentHomeShortcutMessage;

  /// Parent home: shown in the to-do section when there is nothing to handle
  ///
  /// In en, this message translates to:
  /// **'All good, nothing to do'**
  String get parentHomeAllClear;

  /// Parent home: section title of the weekly attendance strip
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get parentHomeThisWeek;

  /// Parent home: link with sessions held / total sessions this week
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sessions'**
  String parentHomeWeekSessions(int done, int total);

  /// Parent home week strip: accessibility label of a day with an upcoming session
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get parentHomeWeekUpcoming;

  /// Parent home week strip: accessibility label of a day without sessions
  ///
  /// In en, this message translates to:
  /// **'No session'**
  String get parentHomeWeekNoSession;

  /// No description provided for @teacherCreateShort.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get teacherCreateShort;

  /// No description provided for @teacherMoneyShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get teacherMoneyShow;

  /// No description provided for @teacherMoneyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get teacherMoneyHide;

  /// No description provided for @teacherRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherRequestPending;

  /// No description provided for @teacherRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get teacherRequestApproved;

  /// No description provided for @teacherRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherRequestRejected;

  /// No description provided for @teacherRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherRequestCancelled;

  /// No description provided for @teacherAbsenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get teacherAbsenceTitle;

  /// No description provided for @teacherAbsenceTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherAbsenceTabPending;

  /// No description provided for @teacherAbsenceTabDone.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get teacherAbsenceTabDone;

  /// No description provided for @teacherAbsenceAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get teacherAbsenceAllClasses;

  /// No description provided for @teacherAbsenceEmptyPending.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get teacherAbsenceEmptyPending;

  /// No description provided for @teacherAbsenceEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'No processed requests yet'**
  String get teacherAbsenceEmptyDone;

  /// No description provided for @teacherAbsenceApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve request?'**
  String get teacherAbsenceApproveTitle;

  /// No description provided for @teacherAbsenceApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will be marked excused for {date}.'**
  String teacherAbsenceApproveMessage(String name, String date);

  /// No description provided for @teacherAbsenceRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject request?'**
  String get teacherAbsenceRejectTitle;

  /// No description provided for @teacherAbsenceRejectMessage.
  ///
  /// In en, this message translates to:
  /// **'The parent will see your reason.'**
  String get teacherAbsenceRejectMessage;

  /// No description provided for @teacherAbsenceApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get teacherAbsenceApprove;

  /// No description provided for @teacherAbsenceReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get teacherAbsenceReject;

  /// No description provided for @teacherAbsenceNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get teacherAbsenceNoteOptional;

  /// No description provided for @teacherAbsenceRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get teacherAbsenceRejectReason;

  /// No description provided for @teacherAbsenceApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get teacherAbsenceApproved;

  /// No description provided for @teacherAbsenceRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get teacherAbsenceRejected;

  /// No description provided for @teacherAbsenceSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get teacherAbsenceSession;

  /// No description provided for @teacherAbsenceParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get teacherAbsenceParent;

  /// No description provided for @teacherAbsenceSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get teacherAbsenceSentAt;

  /// No description provided for @teacherAbsenceReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get teacherAbsenceReason;

  /// No description provided for @teacherAbsenceYourNote.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get teacherAbsenceYourNote;

  /// No description provided for @teacherClassSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'{className} · Session {number}'**
  String teacherClassSessionLabel(String className, String number);

  /// No description provided for @teacherStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherStudentsTitle;

  /// No description provided for @teacherStudentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No students yet'**
  String get teacherStudentsEmpty;

  /// No description provided for @teacherStudentsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search students'**
  String get teacherStudentsSearch;

  /// No description provided for @teacherStudentsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching students'**
  String get teacherStudentsNoMatch;

  /// No description provided for @teacherFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teacherFilterAll;

  /// No description provided for @teacherStudentActive.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get teacherStudentActive;

  /// No description provided for @teacherStudentGraduated.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get teacherStudentGraduated;

  /// No description provided for @teacherStudentClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get teacherStudentClasses;

  /// No description provided for @teacherStudentParent.
  ///
  /// In en, this message translates to:
  /// **'Parent contact'**
  String get teacherStudentParent;

  /// No description provided for @teacherStudentMessage.
  ///
  /// In en, this message translates to:
  /// **'Message student'**
  String get teacherStudentMessage;

  /// No description provided for @teacherAssignmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get teacherAssignmentsTitle;

  /// No description provided for @teacherAssignmentsPickClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get teacherAssignmentsPickClass;

  /// No description provided for @teacherAssignmentsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get teacherAssignmentsOpen;

  /// No description provided for @teacherAssignmentsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get teacherAssignmentsClosed;

  /// No description provided for @teacherAssignmentsDue.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String teacherAssignmentsDue(String date);

  /// No description provided for @teacherDrawerTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teacherDrawerTeaching;

  /// No description provided for @teacherDrawerStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherDrawerStudents;

  /// No description provided for @teacherDrawerReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get teacherDrawerReports;

  /// No description provided for @teacherDrawerAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get teacherDrawerAssignments;

  /// No description provided for @teacherDrawerLive.
  ///
  /// In en, this message translates to:
  /// **'Online classes'**
  String get teacherDrawerLive;

  /// No description provided for @teacherDrawerContests.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get teacherDrawerContests;

  /// No description provided for @teacherDrawerManageStudents.
  ///
  /// In en, this message translates to:
  /// **'Manage students'**
  String get teacherDrawerManageStudents;

  /// No description provided for @teacherDrawerAbsence.
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get teacherDrawerAbsence;

  /// No description provided for @teacherDrawerStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get teacherDrawerStats;

  /// No description provided for @teacherDrawerRole.
  ///
  /// In en, this message translates to:
  /// **'Teacher · {place}'**
  String teacherDrawerRole(String place);

  /// No description provided for @teacherHomeTodo.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get teacherHomeTodo;

  /// No description provided for @teacherHomeAbsenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} absence requests'**
  String teacherHomeAbsenceCount(int count);

  /// No description provided for @teacherHomeAttendanceFor.
  ///
  /// In en, this message translates to:
  /// **'Take attendance: {name}'**
  String teacherHomeAttendanceFor(String name);

  /// No description provided for @teacherHomeSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'{time} session is over'**
  String teacherHomeSessionEnded(String time);

  /// No description provided for @teacherHomeUnmarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get teacherHomeUnmarked;

  /// No description provided for @teacherHomeNoSessionToday.
  ///
  /// In en, this message translates to:
  /// **'No sessions today.'**
  String get teacherHomeNoSessionToday;

  /// No description provided for @teacherHomeSessionsWord.
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get teacherHomeSessionsWord;

  /// No description provided for @teacherHomeDoneWord.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get teacherHomeDoneWord;

  /// No description provided for @teacherHomeOverlap.
  ///
  /// In en, this message translates to:
  /// **'Overlaps'**
  String get teacherHomeOverlap;

  /// No description provided for @teacherHomeTeachingNow.
  ///
  /// In en, this message translates to:
  /// **'Teaching now'**
  String get teacherHomeTeachingNow;

  /// No description provided for @teacherHomeTakeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get teacherHomeTakeAttendance;

  /// No description provided for @teacherSchedNewLive.
  ///
  /// In en, this message translates to:
  /// **'Live session'**
  String get teacherSchedNewLive;

  /// No description provided for @teacherSchedConflict.
  ///
  /// In en, this message translates to:
  /// **'Overlap'**
  String get teacherSchedConflict;

  /// No description provided for @teacherSchedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions'**
  String get teacherSchedEmpty;

  /// No description provided for @teacherSchedSessionNo.
  ///
  /// In en, this message translates to:
  /// **'Session {n}'**
  String teacherSchedSessionNo(int n);

  /// No description provided for @teacherSchedOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get teacherSchedOnline;

  /// No description provided for @teacherSchedRoomValue.
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String teacherSchedRoomValue(String room);

  /// No description provided for @teacherSchedUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get teacherSchedUpcoming;

  /// No description provided for @teacherSchedInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get teacherSchedInProgress;

  /// No description provided for @teacherSchedDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get teacherSchedDone;

  /// No description provided for @teacherSchedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherSchedCancelled;

  /// No description provided for @teacherSchedProjected.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get teacherSchedProjected;

  /// No description provided for @teacherSchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get teacherSchedTitle;

  /// No description provided for @teacherSchedTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get teacherSchedTime;

  /// No description provided for @teacherSchedRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get teacherSchedRoom;

  /// No description provided for @teacherSchedClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get teacherSchedClass;

  /// No description provided for @teacherSchedHeadcount.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherSchedHeadcount;

  /// No description provided for @teacherSchedAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherSchedAttendance;

  /// No description provided for @teacherSchedReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get teacherSchedReason;

  /// No description provided for @teacherSchedContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get teacherSchedContent;

  /// No description provided for @teacherSchedAbsence.
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get teacherSchedAbsence;

  /// No description provided for @teacherSchedLiveOfClass.
  ///
  /// In en, this message translates to:
  /// **'Class live session'**
  String get teacherSchedLiveOfClass;

  /// No description provided for @teacherSchedLiveNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get teacherSchedLiveNotStarted;

  /// No description provided for @teacherSchedLiveBtn.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get teacherSchedLiveBtn;

  /// No description provided for @teacherSchedEditAttendance.
  ///
  /// In en, this message translates to:
  /// **'Edit attendance'**
  String get teacherSchedEditAttendance;

  /// No description provided for @teacherSchedEditSession.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get teacherSchedEditSession;

  /// No description provided for @teacherSchedRequestLeave.
  ///
  /// In en, this message translates to:
  /// **'Request leave for this session'**
  String get teacherSchedRequestLeave;

  /// No description provided for @teacherSchedCancelSession.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get teacherSchedCancelSession;

  /// No description provided for @teacherSchedCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this session?'**
  String get teacherSchedCancelTitle;

  /// No description provided for @teacherSchedCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'Students and parents will see the session as cancelled.'**
  String get teacherSchedCancelMessage;

  /// No description provided for @teacherSchedKeepSession.
  ///
  /// In en, this message translates to:
  /// **'Keep session'**
  String get teacherSchedKeepSession;

  /// No description provided for @teacherSchedMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get teacherSchedMore;

  /// No description provided for @teacherSchedCreateLive.
  ///
  /// In en, this message translates to:
  /// **'Schedule a live session'**
  String get teacherSchedCreateLive;

  /// No description provided for @teacherSchedClassLives.
  ///
  /// In en, this message translates to:
  /// **'Class live sessions'**
  String get teacherSchedClassLives;

  /// No description provided for @teacherSchedOpenLive.
  ///
  /// In en, this message translates to:
  /// **'Open live session'**
  String get teacherSchedOpenLive;

  /// No description provided for @teacherAttCountPresent.
  ///
  /// In en, this message translates to:
  /// **'{count} present'**
  String teacherAttCountPresent(int count);

  /// No description provided for @teacherAttCountLate.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String teacherAttCountLate(int count);

  /// No description provided for @teacherAttCountAbsent.
  ///
  /// In en, this message translates to:
  /// **'{count} absent'**
  String teacherAttCountAbsent(int count);

  /// No description provided for @teacherAttCountExcused.
  ///
  /// In en, this message translates to:
  /// **'{count} excused'**
  String teacherAttCountExcused(int count);

  /// No description provided for @teacherAttLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teacherAttLate;

  /// No description provided for @teacherAttUnmarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get teacherAttUnmarked;

  /// No description provided for @teacherAttSearch.
  ///
  /// In en, this message translates to:
  /// **'Search students'**
  String get teacherAttSearch;

  /// No description provided for @teacherAttAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String teacherAttAll(int count);

  /// No description provided for @teacherAttExceptions.
  ///
  /// In en, this message translates to:
  /// **'Exceptions {count}'**
  String teacherAttExceptions(int count);

  /// No description provided for @teacherAttAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Whole class present'**
  String get teacherAttAllPresent;

  /// No description provided for @teacherAttAllPresentHint.
  ///
  /// In en, this message translates to:
  /// **'Then tap absent or late students to change them.'**
  String get teacherAttAllPresentHint;

  /// No description provided for @teacherAttAllPresentDone.
  ///
  /// In en, this message translates to:
  /// **'Marked {count} students: Present'**
  String teacherAttAllPresentDone(int count);

  /// No description provided for @teacherAttRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} students not marked'**
  String teacherAttRemaining(int count);

  /// No description provided for @teacherAttSetAll.
  ///
  /// In en, this message translates to:
  /// **'Set whole class'**
  String get teacherAttSetAll;

  /// No description provided for @teacherAttSetAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Applies to all {count} students. Saved only when you tap Save.'**
  String teacherAttSetAllMessage(int count);

  /// No description provided for @teacherAttNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get teacherAttNoteOptional;

  /// No description provided for @teacherAttRowHint.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}. Tap to change'**
  String teacherAttRowHint(String name, String status);

  /// No description provided for @teacherAttExcusedByRequest.
  ///
  /// In en, this message translates to:
  /// **'Approved absence request'**
  String get teacherAttExcusedByRequest;

  /// No description provided for @teacherAttOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline · you can keep marking, saved on this device'**
  String get teacherAttOfflineBanner;

  /// No description provided for @teacherAttSaveWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'Save when online'**
  String get teacherAttSaveWhenOnline;

  /// No description provided for @teacherAttPendingBanner.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device · sends automatically when online'**
  String get teacherAttPendingBanner;

  /// No description provided for @teacherAttPendingButton.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send…'**
  String get teacherAttPendingButton;

  /// No description provided for @teacherAttLocalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get teacherAttLocalSaved;

  /// No description provided for @teacherAttFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send · data is kept on this device'**
  String get teacherAttFailedBanner;

  /// No description provided for @teacherAttRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry sending'**
  String get teacherAttRetry;

  /// No description provided for @teacherAttConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance already saved'**
  String get teacherAttConflictTitle;

  /// No description provided for @teacherAttConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone else just saved this session. Load the latest, then change only the students you need.'**
  String get teacherAttConflictMessage;

  /// No description provided for @teacherAttConflictLoad.
  ///
  /// In en, this message translates to:
  /// **'Load latest'**
  String get teacherAttConflictLoad;

  /// No description provided for @teacherAttNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Attendance opens when the session starts ({time})'**
  String teacherAttNotStarted(String time);

  /// No description provided for @teacherAttNoStudents.
  ///
  /// In en, this message translates to:
  /// **'This class has no students yet'**
  String get teacherAttNoStudents;

  /// No description provided for @teacherAttStay.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get teacherAttStay;

  /// No description provided for @teacherLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get teacherLeaveTitle;

  /// No description provided for @teacherLeaveNew.
  ///
  /// In en, this message translates to:
  /// **'Request leave'**
  String get teacherLeaveNew;

  /// No description provided for @teacherLeaveAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teacherLeaveAll;

  /// No description provided for @teacherLeavePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherLeavePending;

  /// No description provided for @teacherLeaveApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get teacherLeaveApproved;

  /// No description provided for @teacherLeaveRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherLeaveRejected;

  /// No description provided for @teacherLeaveCancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherLeaveCancelledStatus;

  /// No description provided for @teacherLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get teacherLeaveEmpty;

  /// No description provided for @teacherLeaveSubstituteSub.
  ///
  /// In en, this message translates to:
  /// **'{reason} · substitute: {name}'**
  String teacherLeaveSubstituteSub(String reason, String name);

  /// No description provided for @teacherLeaveCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get teacherLeaveCancel;

  /// No description provided for @teacherLeaveCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this leave request?'**
  String get teacherLeaveCancelTitle;

  /// No description provided for @teacherLeaveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get teacherLeaveKeep;

  /// No description provided for @teacherLeaveCancelDone.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get teacherLeaveCancelDone;

  /// No description provided for @teacherLeaveSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get teacherLeaveSession;

  /// No description provided for @teacherLeaveSessionHint.
  ///
  /// In en, this message translates to:
  /// **'Only your upcoming sessions can be chosen'**
  String get teacherLeaveSessionHint;

  /// No description provided for @teacherLeavePickSession.
  ///
  /// In en, this message translates to:
  /// **'Choose a session'**
  String get teacherLeavePickSession;

  /// No description provided for @teacherLeaveNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No upcoming sessions'**
  String get teacherLeaveNoSessions;

  /// No description provided for @teacherLeaveReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get teacherLeaveReason;

  /// No description provided for @teacherLeaveReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason'**
  String get teacherLeaveReasonRequired;

  /// No description provided for @teacherLeaveSubstitute.
  ///
  /// In en, this message translates to:
  /// **'Substitute teacher (optional)'**
  String get teacherLeaveSubstitute;

  /// No description provided for @teacherLeaveNoSubstitute.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get teacherLeaveNoSubstitute;

  /// No description provided for @teacherLeaveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get teacherLeaveSubmit;

  /// No description provided for @teacherLeaveSent.
  ///
  /// In en, this message translates to:
  /// **'Leave request sent'**
  String get teacherLeaveSent;

  /// No description provided for @teacherSchedLiveNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New live session'**
  String get teacherSchedLiveNewTitle;

  /// No description provided for @teacherSchedLiveTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get teacherSchedLiveTitleField;

  /// No description provided for @teacherSchedDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get teacherSchedDate;

  /// No description provided for @teacherSchedStartTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get teacherSchedStartTime;

  /// No description provided for @teacherSchedEndTime.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get teacherSchedEndTime;

  /// No description provided for @teacherSchedLocation.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get teacherSchedLocation;

  /// No description provided for @teacherSchedStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get teacherSchedStartNow;

  /// No description provided for @teacherSchedSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get teacherSchedSchedule;

  /// No description provided for @teacherSchedLiveScheduled.
  ///
  /// In en, this message translates to:
  /// **'Live session scheduled'**
  String get teacherSchedLiveScheduled;

  /// No description provided for @teacherSchedTitleInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 3 characters'**
  String get teacherSchedTitleInvalid;

  /// No description provided for @teacherSchedEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after the start time.'**
  String get teacherSchedEndAfterStart;

  /// No description provided for @teacherSchedFutureOnly.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future.'**
  String get teacherSchedFutureOnly;

  /// No description provided for @teacherSchedPickClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get teacherSchedPickClass;

  /// No description provided for @teacherSchedRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Repeats weekly'**
  String get teacherSchedRepeatWeekly;

  /// No description provided for @teacherSchedDeleteRecurring.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring schedule'**
  String get teacherSchedDeleteRecurring;

  /// No description provided for @teacherSchedDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this recurring schedule?'**
  String get teacherSchedDeleteTitle;

  /// No description provided for @teacherSchedDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'New sessions won\'t be created from this schedule any more.'**
  String get teacherSchedDeleteMessage;

  /// No description provided for @teacherSchedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get teacherSchedDelete;

  /// No description provided for @teacherSchedSaved.
  ///
  /// In en, this message translates to:
  /// **'Schedule saved'**
  String get teacherSchedSaved;

  /// No description provided for @teacherSchedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get teacherSchedSave;

  /// No description provided for @teacherClassStudentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String teacherClassStudentsCount(int count);

  /// No description provided for @teacherClassPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'{count} requests'**
  String teacherClassPendingRequests(int count);

  /// No description provided for @teacherClassesEmptyNewTitle.
  ///
  /// In en, this message translates to:
  /// **'No classes yet'**
  String get teacherClassesEmptyNewTitle;

  /// No description provided for @teacherClassesEmptyNewText.
  ///
  /// In en, this message translates to:
  /// **'Create a personal class to teach on your own, or wait for your workplace to assign you.'**
  String get teacherClassesEmptyNewText;

  /// No description provided for @teacherClassesEmptyAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'No classes assigned'**
  String get teacherClassesEmptyAssignedTitle;

  /// No description provided for @teacherClassTitle.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get teacherClassTitle;

  /// No description provided for @teacherClassTabSessionsShort.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get teacherClassTabSessionsShort;

  /// No description provided for @teacherClassTabStudentsShort.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherClassTabStudentsShort;

  /// No description provided for @teacherClassStatStudents.
  ///
  /// In en, this message translates to:
  /// **'students'**
  String get teacherClassStatStudents;

  /// No description provided for @teacherClassStatTaught.
  ///
  /// In en, this message translates to:
  /// **'sessions taught'**
  String get teacherClassStatTaught;

  /// No description provided for @teacherClassStatAssignments.
  ///
  /// In en, this message translates to:
  /// **'assignments'**
  String get teacherClassStatAssignments;

  /// No description provided for @teacherClassTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get teacherClassTodo;

  /// No description provided for @teacherClassAbsencePending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String teacherClassAbsencePending(int count);

  /// No description provided for @teacherClassNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get teacherClassNew;

  /// No description provided for @teacherClassNextSession.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get teacherClassNextSession;

  /// No description provided for @teacherClassTrack.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get teacherClassTrack;

  /// No description provided for @teacherClassGradebookRow.
  ///
  /// In en, this message translates to:
  /// **'Gradebook'**
  String get teacherClassGradebookRow;

  /// No description provided for @teacherClassGradebookSub.
  ///
  /// In en, this message translates to:
  /// **'{count} columns'**
  String teacherClassGradebookSub(int count);

  /// No description provided for @teacherClassAttendanceRow.
  ///
  /// In en, this message translates to:
  /// **'Term attendance'**
  String get teacherClassAttendanceRow;

  /// No description provided for @teacherClassAddTeacher.
  ///
  /// In en, this message translates to:
  /// **'Add teacher'**
  String get teacherClassAddTeacher;

  /// No description provided for @teacherClassAddStudent.
  ///
  /// In en, this message translates to:
  /// **'Add student'**
  String get teacherClassAddStudent;

  /// No description provided for @teacherClassYou.
  ///
  /// In en, this message translates to:
  /// **'{role} · you'**
  String teacherClassYou(String role);

  /// No description provided for @teacherClassUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get teacherClassUpcoming;

  /// No description provided for @teacherClassPast.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get teacherClassPast;

  /// No description provided for @teacherClassFixedSchedule.
  ///
  /// In en, this message translates to:
  /// **'Fixed schedule'**
  String get teacherClassFixedSchedule;

  /// No description provided for @teacherClassAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get teacherClassAdd;

  /// No description provided for @teacherClassAddSession.
  ///
  /// In en, this message translates to:
  /// **'+ Session'**
  String get teacherClassAddSession;

  /// No description provided for @teacherClassSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String teacherClassSessionTitle(String number);

  /// No description provided for @teacherClassToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get teacherClassToday;

  /// No description provided for @teacherClassJoinedOn.
  ///
  /// In en, this message translates to:
  /// **'joined {date}'**
  String teacherClassJoinedOn(String date);

  /// No description provided for @teacherClassMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get teacherClassMoreActions;

  /// No description provided for @teacherClassRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the class?'**
  String teacherClassRemoveTitle(String name);

  /// No description provided for @teacherClassRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'You can add them again later.'**
  String get teacherClassRemoveMessage;

  /// No description provided for @teacherClassSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get teacherClassSearchPeople;

  /// No description provided for @teacherClassAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to class'**
  String get teacherClassAdded;

  /// No description provided for @teacherClassRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from class'**
  String get teacherClassRemoved;

  /// No description provided for @teacherClassArchivedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Class archived, view only.'**
  String get teacherClassArchivedReadOnly;

  /// No description provided for @teacherClassAssignmentDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String teacherClassAssignmentDue(String date);

  /// No description provided for @teacherClassDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'End date must not be before the start date.'**
  String get teacherClassDateInvalid;

  /// No description provided for @teacherClassSaved.
  ///
  /// In en, this message translates to:
  /// **'Class saved'**
  String get teacherClassSaved;

  /// No description provided for @teacherClassEditShort.
  ///
  /// In en, this message translates to:
  /// **'Edit class'**
  String get teacherClassEditShort;

  /// No description provided for @teacherClassAttTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance · {name}'**
  String teacherClassAttTitle(String name);

  /// No description provided for @teacherClassAttTitleShort.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherClassAttTitleShort;

  /// No description provided for @teacherClassAttPresent.
  ///
  /// In en, this message translates to:
  /// **'present'**
  String get teacherClassAttPresent;

  /// No description provided for @teacherClassAttSessions.
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get teacherClassAttSessions;

  /// No description provided for @teacherClassAttAttention.
  ///
  /// In en, this message translates to:
  /// **'need attention'**
  String get teacherClassAttAttention;

  /// No description provided for @teacherClassAttByStudent.
  ///
  /// In en, this message translates to:
  /// **'By student'**
  String get teacherClassAttByStudent;

  /// No description provided for @teacherClassAttBySession.
  ///
  /// In en, this message translates to:
  /// **'By session'**
  String get teacherClassAttBySession;

  /// No description provided for @teacherClassAttAttentionChip.
  ///
  /// In en, this message translates to:
  /// **'Needs attention {count}'**
  String teacherClassAttAttentionChip(int count);

  /// No description provided for @teacherClassAttAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent {count}'**
  String teacherClassAttAbsent(int count);

  /// No description provided for @teacherClassAttLate.
  ///
  /// In en, this message translates to:
  /// **'Late {count}'**
  String teacherClassAttLate(int count);

  /// No description provided for @teacherClassAttExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused {count}'**
  String teacherClassAttExcused(int count);

  /// No description provided for @teacherClassAttFull.
  ///
  /// In en, this message translates to:
  /// **'Full attendance'**
  String get teacherClassAttFull;

  /// No description provided for @teacherClassAttNoData.
  ///
  /// In en, this message translates to:
  /// **'Not marked yet'**
  String get teacherClassAttNoData;

  /// No description provided for @teacherClassAttSessionSummary.
  ///
  /// In en, this message translates to:
  /// **'{present}/{total} present'**
  String teacherClassAttSessionSummary(String present, int total);

  /// No description provided for @teacherClassAttAbsentLower.
  ///
  /// In en, this message translates to:
  /// **'{count} absent'**
  String teacherClassAttAbsentLower(int count);

  /// No description provided for @teacherClassAttLateLower.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String teacherClassAttLateLower(int count);

  /// No description provided for @teacherClassAttExcusedLower.
  ///
  /// In en, this message translates to:
  /// **'{count} excused'**
  String teacherClassAttExcusedLower(int count);

  /// No description provided for @teacherClassAttMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing {count}'**
  String teacherClassAttMissing(int count);

  /// No description provided for @teacherClassAttStudentSummary.
  ///
  /// In en, this message translates to:
  /// **'absent {absent}/{total} sessions'**
  String teacherClassAttStudentSummary(String absent, int total);

  /// No description provided for @teacherClassAttEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions held yet'**
  String get teacherClassAttEmpty;

  /// No description provided for @teacherClassAttNoAttention.
  ///
  /// In en, this message translates to:
  /// **'Everyone is above 90%'**
  String get teacherClassAttNoAttention;

  /// No description provided for @teacherGradebookShort.
  ///
  /// In en, this message translates to:
  /// **'Gradebook'**
  String get teacherGradebookShort;

  /// No description provided for @teacherGradeClassAvg.
  ///
  /// In en, this message translates to:
  /// **'class avg'**
  String get teacherGradeClassAvg;

  /// No description provided for @teacherGradeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'columns incomplete'**
  String get teacherGradeIncomplete;

  /// No description provided for @teacherGradeByColumn.
  ///
  /// In en, this message translates to:
  /// **'By column'**
  String get teacherGradeByColumn;

  /// No description provided for @teacherGradeByStudent.
  ///
  /// In en, this message translates to:
  /// **'By student'**
  String get teacherGradeByStudent;

  /// No description provided for @teacherGradeColumnSub.
  ///
  /// In en, this message translates to:
  /// **'{type} · weight {weight}'**
  String teacherGradeColumnSub(String type, String weight);

  /// No description provided for @teacherGradeNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get teacherGradeNotEntered;

  /// No description provided for @teacherGradeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get teacherGradeMore;

  /// No description provided for @teacherGradeFinalizeAction.
  ///
  /// In en, this message translates to:
  /// **'Calculate and finalize'**
  String get teacherGradeFinalizeAction;

  /// No description provided for @teacherGradeFinalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculate and finalize final grades?'**
  String get teacherGradeFinalizeTitle;

  /// No description provided for @teacherGradeFinalizeMessage.
  ///
  /// In en, this message translates to:
  /// **'Final grades are recalculated from saved scores. You can still edit or recalculate them afterwards.'**
  String get teacherGradeFinalizeMessage;

  /// No description provided for @teacherGradeFinalizeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'{count} columns are not fully entered.'**
  String teacherGradeFinalizeIncomplete(int count);

  /// No description provided for @teacherGradeFinalizeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Calculate and finalize'**
  String get teacherGradeFinalizeConfirm;

  /// No description provided for @teacherGradeFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get teacherGradeFinalized;

  /// No description provided for @teacherGradeFinalizedDone.
  ///
  /// In en, this message translates to:
  /// **'Final grades finalized'**
  String get teacherGradeFinalizedDone;

  /// No description provided for @teacherGradeNoColumns.
  ///
  /// In en, this message translates to:
  /// **'No grade columns yet'**
  String get teacherGradeNoColumns;

  /// No description provided for @teacherGradeAddColumn.
  ///
  /// In en, this message translates to:
  /// **'Add column'**
  String get teacherGradeAddColumn;

  /// No description provided for @teacherGradeStudentCol.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherGradeStudentCol;

  /// No description provided for @teacherGradeAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get teacherGradeAvg;

  /// No description provided for @teacherGradeWeightShort.
  ///
  /// In en, this message translates to:
  /// **'weight {weight}'**
  String teacherGradeWeightShort(String weight);

  /// No description provided for @teacherGradeTableHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a column to enter · \"–\" not entered'**
  String get teacherGradeTableHint;

  /// No description provided for @teacherGradeEntryWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get teacherGradeEntryWeight;

  /// No description provided for @teacherGradeEntryScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get teacherGradeEntryScale;

  /// No description provided for @teacherGradeEntryEntered.
  ///
  /// In en, this message translates to:
  /// **'entered'**
  String get teacherGradeEntryEntered;

  /// No description provided for @teacherGradeMax.
  ///
  /// In en, this message translates to:
  /// **'Max {max}'**
  String teacherGradeMax(String max);

  /// No description provided for @teacherGradeSave.
  ///
  /// In en, this message translates to:
  /// **'Save grades'**
  String get teacherGradeSave;

  /// No description provided for @teacherGradeSaveErrors.
  ///
  /// In en, this message translates to:
  /// **'Save grades ({count} errors)'**
  String teacherGradeSaveErrors(int count);

  /// No description provided for @teacherGradeSaved.
  ///
  /// In en, this message translates to:
  /// **'Grades saved'**
  String get teacherGradeSaved;

  /// No description provided for @teacherGradeLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Grades not saved'**
  String get teacherGradeLeaveTitle;

  /// No description provided for @teacherGradeSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get teacherGradeSummary;

  /// No description provided for @teacherGradeFinalRow.
  ///
  /// In en, this message translates to:
  /// **'Final grades'**
  String get teacherGradeFinalRow;

  /// No description provided for @teacherGradeFinalRowSub.
  ///
  /// In en, this message translates to:
  /// **'Calculated from weights'**
  String get teacherGradeFinalRowSub;

  /// No description provided for @teacherGradeEntryReadOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get teacherGradeEntryReadOnly;

  /// No description provided for @teacherAssignmentLate.
  ///
  /// In en, this message translates to:
  /// **'Late submission'**
  String get teacherAssignmentLate;

  /// No description provided for @teacherAssignmentLateValue.
  ///
  /// In en, this message translates to:
  /// **'Allowed · −{percent}%/day'**
  String teacherAssignmentLateValue(String percent);

  /// No description provided for @teacherAssignmentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get teacherAssignmentLanguage;

  /// No description provided for @teacherAssignmentStatement.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get teacherAssignmentStatement;

  /// No description provided for @teacherAssignmentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'submitted'**
  String get teacherAssignmentSubmitted;

  /// No description provided for @teacherAssignmentAvgScore.
  ///
  /// In en, this message translates to:
  /// **'avg score'**
  String get teacherAssignmentAvgScore;

  /// No description provided for @teacherAssignmentViewSubmissions.
  ///
  /// In en, this message translates to:
  /// **'View submissions ({count})'**
  String teacherAssignmentViewSubmissions(int count);

  /// No description provided for @teacherAssignmentUnpublishAction.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get teacherAssignmentUnpublishAction;

  /// No description provided for @teacherAssignmentUnpublishMessage.
  ///
  /// In en, this message translates to:
  /// **'Students will no longer see this assignment. Submissions are kept.'**
  String get teacherAssignmentUnpublishMessage;

  /// No description provided for @teacherAssignmentPublishedToast.
  ///
  /// In en, this message translates to:
  /// **'Assignment published'**
  String get teacherAssignmentPublishedToast;

  /// No description provided for @teacherAssignmentStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get teacherAssignmentStartDate;

  /// No description provided for @teacherAssignmentTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get teacherAssignmentTime;

  /// No description provided for @teacherAssignmentLateSummary.
  ///
  /// In en, this message translates to:
  /// **'−{percent}%/day · max {days} days'**
  String teacherAssignmentLateSummary(String percent, String days);

  /// No description provided for @teacherAssignmentSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get teacherAssignmentSaveDraft;

  /// No description provided for @teacherAssignmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get teacherAssignmentSaved;

  /// No description provided for @teacherAssignmentPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get teacherAssignmentPickDate;

  /// No description provided for @teacherSubmissionLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teacherSubmissionLate;

  /// No description provided for @teacherSubmissionUngraded.
  ///
  /// In en, this message translates to:
  /// **'Ungraded'**
  String get teacherSubmissionUngraded;

  /// No description provided for @teacherSubmissionPerAttempt.
  ///
  /// In en, this message translates to:
  /// **'Each row is one attempt.'**
  String get teacherSubmissionPerAttempt;

  /// No description provided for @teacherSubmissionAttempt.
  ///
  /// In en, this message translates to:
  /// **'attempt {count}'**
  String teacherSubmissionAttempt(int count);

  /// No description provided for @teacherSubmissionGrading.
  ///
  /// In en, this message translates to:
  /// **'Grading'**
  String get teacherSubmissionGrading;

  /// No description provided for @teacherSubmissionHeader.
  ///
  /// In en, this message translates to:
  /// **'Attempt {count} · {date} · {language}'**
  String teacherSubmissionHeader(int count, String date, String language);

  /// No description provided for @teacherSubmissionScoreUnit.
  ///
  /// In en, this message translates to:
  /// **'/100 points'**
  String get teacherSubmissionScoreUnit;

  /// No description provided for @teacherSubmissionCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get teacherSubmissionCode;

  /// No description provided for @teacherSubmissionHiddenTest.
  ///
  /// In en, this message translates to:
  /// **'(hidden)'**
  String get teacherSubmissionHiddenTest;

  /// No description provided for @teacherSubmissionTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get teacherSubmissionTestPassed;

  /// No description provided for @teacherSubmissionTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get teacherSubmissionTestFailed;

  /// No description provided for @teacherSubmissionTestError.
  ///
  /// In en, this message translates to:
  /// **'Runtime error'**
  String get teacherSubmissionTestError;

  /// No description provided for @teacherSubmissionTestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get teacherSubmissionTestTimeout;

  /// No description provided for @teacherSubmissionTestRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get teacherSubmissionTestRunning;

  /// No description provided for @teacherSubmissionTestSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not run'**
  String get teacherSubmissionTestSkipped;

  /// No description provided for @teacherSubmissionGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get teacherSubmissionGraded;

  /// No description provided for @teacherSubmissionRunning.
  ///
  /// In en, this message translates to:
  /// **'Running testcases'**
  String get teacherSubmissionRunning;

  /// No description provided for @teacherSubmissionNoTests.
  ///
  /// In en, this message translates to:
  /// **'No testcase results yet.'**
  String get teacherSubmissionNoTests;

  /// No description provided for @teacherSubmissionCompile.
  ///
  /// In en, this message translates to:
  /// **'Compile error'**
  String get teacherSubmissionCompile;

  /// No description provided for @teacherSubmissionLateBy.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get teacherSubmissionLateBy;

  /// No description provided for @teacherLeaveMonthShort.
  ///
  /// In en, this message translates to:
  /// **'M{month}'**
  String teacherLeaveMonthShort(String month);

  /// No description provided for @teacherClassMonthShort.
  ///
  /// In en, this message translates to:
  /// **'M{month}'**
  String teacherClassMonthShort(String month);

  /// No description provided for @teacherLessonAddContent.
  ///
  /// In en, this message translates to:
  /// **'Add content'**
  String get teacherLessonAddContent;

  /// No description provided for @teacherCourseUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get teacherCourseUnanswered;

  /// No description provided for @teacherCourseReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get teacherCourseReviews;

  /// No description provided for @teacherCourseReviewCount.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get teacherCourseReviewCount;

  /// No description provided for @teacherCourseReviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get teacherCourseReviewEmpty;

  /// No description provided for @teacherCourseMembersSearch.
  ///
  /// In en, this message translates to:
  /// **'Find learner'**
  String get teacherCourseMembersSearch;

  /// No description provided for @teacherCourseLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get teacherCourseLearning;

  /// No description provided for @teacherCourseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get teacherCourseCompleted;

  /// No description provided for @teacherCourseResults.
  ///
  /// In en, this message translates to:
  /// **'Results & ranking'**
  String get teacherCourseResults;

  /// No description provided for @teacherCourseResultsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No submissions yet'**
  String get teacherCourseResultsEmpty;

  /// No description provided for @teacherCourseResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Ranking updates as submissions arrive, including during the contest.'**
  String get teacherCourseResultsHint;

  /// No description provided for @teacherCourseAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get teacherCourseAverage;

  /// No description provided for @teacherCourseHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get teacherCourseHighest;

  /// No description provided for @teacherCourseParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get teacherCourseParticipants;

  /// No description provided for @teacherContestPhaseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get teacherContestPhaseUpcoming;

  /// No description provided for @teacherContestPhaseActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get teacherContestPhaseActive;

  /// No description provided for @teacherContestPhaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get teacherContestPhaseEnded;

  /// No description provided for @teacherContestPhaseFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get teacherContestPhaseFinalized;

  /// No description provided for @teacherCourseRatingFilter.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get teacherCourseRatingFilter;

  /// No description provided for @teacherAccountTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teacherAccountTeaching;

  /// No description provided for @teacherAccountProfessional.
  ///
  /// In en, this message translates to:
  /// **'Teaching profile'**
  String get teacherAccountProfessional;

  /// No description provided for @teacherAccountPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get teacherAccountPublicProfile;

  /// No description provided for @teacherAccountPublicProfileSub.
  ///
  /// In en, this message translates to:
  /// **'What students see'**
  String get teacherAccountPublicProfileSub;

  /// No description provided for @teacherAccountEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get teacherAccountEarnings;

  /// No description provided for @teacherProfessionalNeedsInfo.
  ///
  /// In en, this message translates to:
  /// **'Needs more information'**
  String get teacherProfessionalNeedsInfo;

  /// No description provided for @teacherApplicantStatusNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get teacherApplicantStatusNotSent;

  /// No description provided for @teacherApplicantCertificateLabel.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get teacherApplicantCertificateLabel;

  /// No description provided for @teacherApplicantYears.
  ///
  /// In en, this message translates to:
  /// **'{n} years'**
  String teacherApplicantYears(int n);

  /// No description provided for @teacherApplicantReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get teacherApplicantReasonTitle;

  /// No description provided for @teacherEarningsMinShort.
  ///
  /// In en, this message translates to:
  /// **'Minimum withdrawal {amount}'**
  String teacherEarningsMinShort(String amount);

  /// No description provided for @teacherEarningsTotalIn.
  ///
  /// In en, this message translates to:
  /// **'total earned'**
  String get teacherEarningsTotalIn;

  /// No description provided for @teacherEarningsPaidOut.
  ///
  /// In en, this message translates to:
  /// **'paid out'**
  String get teacherEarningsPaidOut;

  /// No description provided for @teacherEarningsWithdrawRow.
  ///
  /// In en, this message translates to:
  /// **'Withdraw {amount}'**
  String teacherEarningsWithdrawRow(String amount);

  /// No description provided for @teacherEarningsSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String teacherEarningsSentOn(String date);

  /// No description provided for @teacherEarningsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get teacherEarningsRecent;

  /// No description provided for @teacherEarningsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teacherEarningsAll;

  /// No description provided for @teacherEarningsOpenRequest.
  ///
  /// In en, this message translates to:
  /// **'Request in progress'**
  String get teacherEarningsOpenRequest;

  /// No description provided for @teacherWalletWithdrawTo.
  ///
  /// In en, this message translates to:
  /// **'Withdraw to {bank}'**
  String teacherWalletWithdrawTo(String bank);

  /// No description provided for @teacherWalletOrderOn.
  ///
  /// In en, this message translates to:
  /// **'Order {order} · {date}'**
  String teacherWalletOrderOn(String order, String date);

  /// No description provided for @teacherWalletHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get teacherWalletHistoryTitle;

  /// No description provided for @teacherWalletTabTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get teacherWalletTabTransactions;

  /// No description provided for @teacherWalletTabWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals'**
  String get teacherWalletTabWithdrawals;

  /// No description provided for @teacherWalletIncomeKind.
  ///
  /// In en, this message translates to:
  /// **'Course income'**
  String get teacherWalletIncomeKind;

  /// No description provided for @teacherWalletWithdrawalKind.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get teacherWalletWithdrawalKind;

  /// No description provided for @teacherWalletTransferIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer ID'**
  String get teacherWalletTransferIdLabel;

  /// No description provided for @teacherWalletSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent at'**
  String get teacherWalletSentAt;

  /// No description provided for @teacherWalletProcessedAt.
  ///
  /// In en, this message translates to:
  /// **'Processed at'**
  String get teacherWalletProcessedAt;

  /// No description provided for @teacherWalletCourseLabel.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get teacherWalletCourseLabel;

  /// No description provided for @teacherWalletOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get teacherWalletOrderLabel;

  /// No description provided for @teacherWalletBuyerLabel.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get teacherWalletBuyerLabel;

  /// No description provided for @teacherWalletReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get teacherWalletReasonLabel;

  /// No description provided for @teacherWalletTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get teacherWalletTimeLabel;

  /// No description provided for @teacherWalletCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get teacherWalletCancelRequest;

  /// No description provided for @teacherWalletCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get teacherWalletCancelled;

  /// No description provided for @teacherWalletKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get teacherWalletKeep;

  /// No description provided for @teacherPublicYears.
  ///
  /// In en, this message translates to:
  /// **'{n} years of experience'**
  String teacherPublicYears(int n);

  /// No description provided for @teacherPublicStudents.
  ///
  /// In en, this message translates to:
  /// **'students'**
  String get teacherPublicStudents;

  /// No description provided for @teacherPublicCourses.
  ///
  /// In en, this message translates to:
  /// **'courses'**
  String get teacherPublicCourses;

  /// No description provided for @teacherPublicReviews.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get teacherPublicReviews;

  /// No description provided for @teacherPublicAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get teacherPublicAbout;

  /// No description provided for @teacherPublicCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get teacherPublicCoursesTitle;

  /// No description provided for @teacherPublicReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get teacherPublicReviewsTitle;

  /// No description provided for @teacherPublicHidden.
  ///
  /// In en, this message translates to:
  /// **'Your profile is hidden: students only see your name and published courses.'**
  String get teacherPublicHidden;

  /// No description provided for @teacherPublicEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit teaching profile'**
  String get teacherPublicEdit;

  /// No description provided for @teacherPublicCourseSub.
  ///
  /// In en, this message translates to:
  /// **'{rating} ★ · {count} students'**
  String teacherPublicCourseSub(String rating, int count);

  /// No description provided for @teacherPublicFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get teacherPublicFree;

  /// No description provided for @teacherPublicNoCourses.
  ///
  /// In en, this message translates to:
  /// **'No published courses yet'**
  String get teacherPublicNoCourses;

  /// No description provided for @teacherPublicNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get teacherPublicNoReviews;

  /// No description provided for @teacherStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get teacherStatsTitle;

  /// No description provided for @teacherStatsTabLive.
  ///
  /// In en, this message translates to:
  /// **'Live sessions'**
  String get teacherStatsTabLive;

  /// No description provided for @teacherStatsTabQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get teacherStatsTabQuiz;

  /// No description provided for @teacherStatsTabVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get teacherStatsTabVideo;

  /// No description provided for @teacherStatsPick.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get teacherStatsPick;

  /// No description provided for @teacherStatsPickCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get teacherStatsPickCourse;

  /// No description provided for @teacherStatsPickLesson.
  ///
  /// In en, this message translates to:
  /// **'Choose a lesson'**
  String get teacherStatsPickLesson;

  /// No description provided for @teacherStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get teacherStatsEmpty;

  /// No description provided for @teacherStatsNoLive.
  ///
  /// In en, this message translates to:
  /// **'No live sessions yet'**
  String get teacherStatsNoLive;

  /// No description provided for @teacherStatsNoQuiz.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet'**
  String get teacherStatsNoQuiz;

  /// No description provided for @teacherStatsNoCourse.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get teacherStatsNoCourse;

  /// No description provided for @teacherStatsNoLesson.
  ///
  /// In en, this message translates to:
  /// **'This course has no lessons'**
  String get teacherStatsNoLesson;

  /// No description provided for @teacherStatsJoined.
  ///
  /// In en, this message translates to:
  /// **'joined'**
  String get teacherStatsJoined;

  /// No description provided for @teacherStatsPeak.
  ///
  /// In en, this message translates to:
  /// **'at peak'**
  String get teacherStatsPeak;

  /// No description provided for @teacherStatsAvgMinutes.
  ///
  /// In en, this message translates to:
  /// **'min avg'**
  String get teacherStatsAvgMinutes;

  /// No description provided for @teacherStatsMessages.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get teacherStatsMessages;

  /// No description provided for @teacherStatsAttempts.
  ///
  /// In en, this message translates to:
  /// **'attempts'**
  String get teacherStatsAttempts;

  /// No description provided for @teacherStatsAvgScore.
  ///
  /// In en, this message translates to:
  /// **'avg score'**
  String get teacherStatsAvgScore;

  /// No description provided for @teacherStatsPassed.
  ///
  /// In en, this message translates to:
  /// **'passed'**
  String get teacherStatsPassed;

  /// No description provided for @teacherStatsMostWrong.
  ///
  /// In en, this message translates to:
  /// **'Most missed'**
  String get teacherStatsMostWrong;

  /// No description provided for @teacherStatsAllQuestions.
  ///
  /// In en, this message translates to:
  /// **'All questions'**
  String get teacherStatsAllQuestions;

  /// No description provided for @teacherStatsQuestionN.
  ///
  /// In en, this message translates to:
  /// **'Question {n}'**
  String teacherStatsQuestionN(int n);

  /// No description provided for @teacherStatsWrongPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% wrong'**
  String teacherStatsWrongPct(String pct);

  /// No description provided for @teacherStatsFirstTry.
  ///
  /// In en, this message translates to:
  /// **'{pct}% right first try'**
  String teacherStatsFirstTry(String pct);

  /// No description provided for @teacherStatsNoMistakes.
  ///
  /// In en, this message translates to:
  /// **'No frequently missed questions'**
  String get teacherStatsNoMistakes;

  /// No description provided for @teacherStatsQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Question statistics'**
  String get teacherStatsQuizTitle;

  /// No description provided for @teacherStatsQuestionAttempts.
  ///
  /// In en, this message translates to:
  /// **'{n} answers'**
  String teacherStatsQuestionAttempts(int n);

  /// No description provided for @teacherStatsRewindTitle.
  ///
  /// In en, this message translates to:
  /// **'Most rewound'**
  String get teacherStatsRewindTitle;

  /// No description provided for @teacherStatsRewinds.
  ///
  /// In en, this message translates to:
  /// **'rewinds'**
  String get teacherStatsRewinds;

  /// No description provided for @teacherStatsRewindTop.
  ///
  /// In en, this message translates to:
  /// **'Rewound the most'**
  String get teacherStatsRewindTop;

  /// No description provided for @teacherStatsRewindHint.
  ///
  /// In en, this message translates to:
  /// **'Explain more'**
  String get teacherStatsRewindHint;

  /// No description provided for @teacherLiveCameraOffNote.
  ///
  /// In en, this message translates to:
  /// **'Camera is off'**
  String get teacherLiveCameraOffNote;

  /// No description provided for @teacherLiveEmptyShort.
  ///
  /// In en, this message translates to:
  /// **'No live sessions yet'**
  String get teacherLiveEmptyShort;

  /// No description provided for @teacherLiveEndShort.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get teacherLiveEndShort;

  /// No description provided for @teacherLiveInRoom.
  ///
  /// In en, this message translates to:
  /// **'in the room'**
  String get teacherLiveInRoom;

  /// No description provided for @teacherLiveListTitle.
  ///
  /// In en, this message translates to:
  /// **'Live · {name}'**
  String teacherLiveListTitle(String name);

  /// No description provided for @teacherLiveMore.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get teacherLiveMore;

  /// No description provided for @teacherLiveOnAir.
  ///
  /// In en, this message translates to:
  /// **'On air'**
  String get teacherLiveOnAir;

  /// No description provided for @teacherLiveRecActive.
  ///
  /// In en, this message translates to:
  /// **'Recording · {time}'**
  String teacherLiveRecActive(String time);

  /// No description provided for @teacherLiveRecActiveNoTime.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get teacherLiveRecActiveNoTime;

  /// No description provided for @teacherLiveRecAlreadyOn.
  ///
  /// In en, this message translates to:
  /// **'This session is already being recorded.'**
  String get teacherLiveRecAlreadyOn;

  /// No description provided for @teacherLiveRecDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get teacherLiveRecDate;

  /// No description provided for @teacherLiveRecDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get teacherLiveRecDuration;

  /// No description provided for @teacherLiveRecExternal.
  ///
  /// In en, this message translates to:
  /// **'External link'**
  String get teacherLiveRecExternal;

  /// No description provided for @teacherLiveRecFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get teacherLiveRecFailed;

  /// No description provided for @teacherLiveRecJoined.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get teacherLiveRecJoined;

  /// No description provided for @teacherLiveRecNone.
  ///
  /// In en, this message translates to:
  /// **'No recording for this session'**
  String get teacherLiveRecNone;

  /// No description provided for @teacherLiveRecOn.
  ///
  /// In en, this message translates to:
  /// **'REC'**
  String get teacherLiveRecOn;

  /// No description provided for @teacherLiveRecOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the recording link.'**
  String get teacherLiveRecOpenFailed;

  /// No description provided for @teacherLiveRecPart.
  ///
  /// In en, this message translates to:
  /// **'Part {n}'**
  String teacherLiveRecPart(int n);

  /// No description provided for @teacherLiveRecProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get teacherLiveRecProcessing;

  /// No description provided for @teacherLiveRecShort.
  ///
  /// In en, this message translates to:
  /// **'Rec'**
  String get teacherLiveRecShort;

  /// No description provided for @teacherLiveRecStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get teacherLiveRecStart;

  /// No description provided for @teacherLiveRecStarted.
  ///
  /// In en, this message translates to:
  /// **'Recording started'**
  String get teacherLiveRecStarted;

  /// No description provided for @teacherLiveRecStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get teacherLiveRecStop;

  /// No description provided for @teacherLiveRecStopped.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped'**
  String get teacherLiveRecStopped;

  /// No description provided for @teacherLiveRecUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recording isn\'t available on this server yet.'**
  String get teacherLiveRecUnavailable;

  /// No description provided for @teacherLiveReconnectingShort.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get teacherLiveReconnectingShort;

  /// No description provided for @teacherLiveRecordingLink.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get teacherLiveRecordingLink;

  /// No description provided for @teacherLiveSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get teacherLiveSearchHint;

  /// No description provided for @teacherLiveStartMessage.
  ///
  /// In en, this message translates to:
  /// **'Students in the class can join right away.'**
  String get teacherLiveStartMessage;

  /// No description provided for @teacherLiveStartShort.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get teacherLiveStartShort;

  /// No description provided for @teacherLiveStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start this live session?'**
  String get teacherLiveStartTitle;

  /// No description provided for @teacherLiveStatsAvg.
  ///
  /// In en, this message translates to:
  /// **'avg. watch'**
  String get teacherLiveStatsAvg;

  /// No description provided for @teacherLiveStatsMessages.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get teacherLiveStatsMessages;

  /// No description provided for @teacherLiveStatsPeak.
  ///
  /// In en, this message translates to:
  /// **'peak viewers'**
  String get teacherLiveStatsPeak;

  /// No description provided for @teacherLiveStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'This session\'s stats'**
  String get teacherLiveStatsTitle;

  /// No description provided for @teacherLiveWatching.
  ///
  /// In en, this message translates to:
  /// **'watching'**
  String get teacherLiveWatching;

  /// No description provided for @teacherLiveYourCamera.
  ///
  /// In en, this message translates to:
  /// **'Your camera'**
  String get teacherLiveYourCamera;

  /// No description provided for @teacherMessagesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get teacherMessagesSearch;

  /// No description provided for @teacherContactSearch.
  ///
  /// In en, this message translates to:
  /// **'Student or parent name'**
  String get teacherContactSearch;

  /// No description provided for @teacherContactParentOf.
  ///
  /// In en, this message translates to:
  /// **'Parent · {name}'**
  String teacherContactParentOf(String name);

  /// No description provided for @teacherContactAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get teacherContactAllClasses;

  /// No description provided for @teacherContactBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get teacherContactBlocked;

  /// No description provided for @teacherSettingsCourseReview.
  ///
  /// In en, this message translates to:
  /// **'Course review results'**
  String get teacherSettingsCourseReview;

  /// No description provided for @teacherCourseQuizTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get teacherCourseQuizTime;

  /// No description provided for @teacherCourseQuizPass.
  ///
  /// In en, this message translates to:
  /// **'Passing score'**
  String get teacherCourseQuizPass;

  /// No description provided for @teacherCourseQuizAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get teacherCourseQuizAttempts;

  /// No description provided for @teacherCourseExerciseStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get teacherCourseExerciseStatement;

  /// No description provided for @teacherCourseSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get teacherCourseSettings;

  /// teacherAttNoPermission
  ///
  /// In en, this message translates to:
  /// **'You can only view attendance for this session.'**
  String get teacherAttNoPermission;

  /// teacherLeaveReviewNote
  ///
  /// In en, this message translates to:
  /// **'Reviewer note: {note}'**
  String teacherLeaveReviewNote(String note);

  /// teacherLeaveReviewedAt
  ///
  /// In en, this message translates to:
  /// **'Reviewed at {time}'**
  String teacherLeaveReviewedAt(String time);

  /// teacherReminderPickBefore
  ///
  /// In en, this message translates to:
  /// **'Remind before'**
  String get teacherReminderPickBefore;

  /// teacherErrorPlatformFeeExpired
  ///
  /// In en, this message translates to:
  /// **'Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.'**
  String get teacherErrorPlatformFeeExpired;

  /// teacherErrorClassArchived
  ///
  /// In en, this message translates to:
  /// **'This class is archived and read-only. Reopen the class to make changes.'**
  String get teacherErrorClassArchived;

  /// teacherErrorLiveStateConflict
  ///
  /// In en, this message translates to:
  /// **'The live session has already started or ended. Reload to see its latest status.'**
  String get teacherErrorLiveStateConflict;

  /// teacherErrorValidation
  ///
  /// In en, this message translates to:
  /// **'Some information is invalid. Please check and try again.'**
  String get teacherErrorValidation;

  /// teacherErrorValidationField
  ///
  /// In en, this message translates to:
  /// **'The field \"{field}\" is invalid. Please check and try again.'**
  String teacherErrorValidationField(String field);

  /// teacherWalletOrderNotCompleted
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get teacherWalletOrderNotCompleted;

  /// teacherWalletGrossPrice
  ///
  /// In en, this message translates to:
  /// **'Sale price (before platform fee)'**
  String get teacherWalletGrossPrice;

  /// teacherWalletGrossNote
  ///
  /// In en, this message translates to:
  /// **'Amounts are sale prices before the platform fee; your balance is net of the fee.'**
  String get teacherWalletGrossNote;

  /// teacherWalletCancelShort
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get teacherWalletCancelShort;

  /// Course delivery_mode field label
  ///
  /// In en, this message translates to:
  /// **'Delivery mode'**
  String get teacherCourseFieldDeliveryMode;

  /// Helper under delivery mode field
  ///
  /// In en, this message translates to:
  /// **'Only class-based courses can have classes. Self-paced: students start right after buying.'**
  String get teacherCourseDeliveryModeHint;

  /// Incomplete upload status initialized
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get teacherVideoStatusInitialized;

  /// Incomplete upload status uploading
  ///
  /// In en, this message translates to:
  /// **'Paused at {percent}%'**
  String teacherVideoStatusUploading(String percent);

  /// Exercise time limit range
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from {min} to {max} seconds'**
  String teacherExerciseTimeLimitRange(int min, int max);

  /// Exercise memory limit range
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from {min} to {max} MB'**
  String teacherExerciseMemoryLimitRange(int min, int max);

  /// Explanation on class final grades screen
  ///
  /// In en, this message translates to:
  /// **'Calculate: takes each student\'s weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.'**
  String get teacherFinalExplain;

  /// Final grades disabled because no grade columns
  ///
  /// In en, this message translates to:
  /// **'The gradebook has no columns yet. Add columns and enter scores before calculating.'**
  String get teacherFinalNeedColumns;

  /// Subtitle of disabled finalize menu item
  ///
  /// In en, this message translates to:
  /// **'Needs at least one grade column'**
  String get teacherGradeFinalizeNeedColumns;

  /// Gradebook stat: students with at least one score, shown as N/M
  ///
  /// In en, this message translates to:
  /// **'graded students'**
  String get teacherGradeGradedStudents;

  /// Grade entry: bulk insert ok, later update failed
  ///
  /// In en, this message translates to:
  /// **'New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.'**
  String get teacherGradePartialSave;

  /// Number of attempts by one student
  ///
  /// In en, this message translates to:
  /// **'{count} attempts'**
  String teacherSubmissionAttemptCount(int count);

  /// Best score across attempts
  ///
  /// In en, this message translates to:
  /// **'best {score}'**
  String teacherSubmissionBestScore(String score);

  /// Assignment stat label: students without submission
  ///
  /// In en, this message translates to:
  /// **'not submitted'**
  String get teacherAssignmentNotSubmitted;

  /// Status/filter for students without submission
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get teacherAssignmentNotSubmittedLabel;

  /// Submissions list hint without roster
  ///
  /// In en, this message translates to:
  /// **'One row per student, showing the latest attempt. {count} students submitted.'**
  String teacherSubmissionPerStudent(int count);

  /// Submissions list hint with class roster
  ///
  /// In en, this message translates to:
  /// **'One row per student, showing the latest attempt. {submitted}/{total} students submitted.'**
  String teacherSubmissionPerStudentOf(int submitted, int total);

  /// Upload status aborted
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherVideoStatusAborted;

  /// Student detail screen title
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherStudentDetailTitle;

  /// Student detail: weighted average from the class gradebook
  ///
  /// In en, this message translates to:
  /// **'Gradebook average'**
  String get teacherStudentGradeAverage;

  /// Student detail: date joined the class
  ///
  /// In en, this message translates to:
  /// **'Joined class'**
  String get teacherStudentJoinedClass;

  /// Report entry tooltip/menu
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get studentReportAction;

  /// Report sheet title
  ///
  /// In en, this message translates to:
  /// **'Report course'**
  String get studentReportTitleCourse;

  /// Report sheet title
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get studentReportTitleReview;

  /// Report sheet title
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get studentReportTitleDiscussion;

  /// Report sheet title
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get studentReportTitleUser;

  /// Report sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'Moderators will review it. The reported person won\'t know it was you.'**
  String get studentReportSubtitle;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get studentReportReasonSpam;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get studentReportReasonInappropriate;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Copyright violation'**
  String get studentReportReasonCopyright;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Harassment or abuse'**
  String get studentReportReasonHarassment;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get studentReportReasonOther;

  /// Report description field label
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get studentReportDescriptionLabel;

  /// Report description hint
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get studentReportDescriptionHint;

  /// Report submit button
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get studentReportSubmit;

  /// Report sent toast
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get studentReportSent;

  /// Duplicate report notice
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reported this. Track it in Settings → My reports.'**
  String get studentReportDuplicate;

  /// Report submit failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report'**
  String get studentReportFailed;

  /// My reports screen title / settings entry
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get studentMyReportsTitle;

  /// My reports empty
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any reports'**
  String get studentMyReportsEmpty;

  /// My reports load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reports'**
  String get studentMyReportsLoadFailed;

  /// Reported type
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get studentReportTypeCourse;

  /// Reported type
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studentReportTypeReview;

  /// Reported type
  ///
  /// In en, this message translates to:
  /// **'Forum post'**
  String get studentReportTypeDiscussion;

  /// Reported type
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get studentReportTypeUser;

  /// Reported type unknown
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get studentReportTypeUnknown;

  /// Report status
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get studentReportStatusPending;

  /// Report status
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get studentReportStatusReviewing;

  /// Report status
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get studentReportStatusResolved;

  /// Report status
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get studentReportStatusDismissed;

  /// Report status
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get studentReportStatusUnknown;

  /// Report detail title
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get studentReportDetailTitle;

  /// Report detail header
  ///
  /// In en, this message translates to:
  /// **'{type} · sent {date}'**
  String studentReportSentOn(String type, String date);

  /// Report detail label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get studentReportReasonLabel;

  /// Report detail label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get studentReportDescriptionShort;

  /// Report detail section
  ///
  /// In en, this message translates to:
  /// **'Moderator response'**
  String get studentReportAdminReply;

  /// Report detail admin note date
  ///
  /// In en, this message translates to:
  /// **'Handled on {date}'**
  String studentReportHandledOn(String date);

  /// studentEvalTitle
  ///
  /// In en, this message translates to:
  /// **'Session reviews'**
  String get studentEvalTitle;

  /// studentEvalEntryHint
  ///
  /// In en, this message translates to:
  /// **'AI feedback after each session'**
  String get studentEvalEntryHint;

  /// studentEvalAvgScore
  ///
  /// In en, this message translates to:
  /// **'Avg score'**
  String get studentEvalAvgScore;

  /// studentEvalCount
  ///
  /// In en, this message translates to:
  /// **'Sessions reviewed'**
  String get studentEvalCount;

  /// studentEvalEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get studentEvalEmptyTitle;

  /// studentEvalEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Reviews appear after you finish a video or livestream session.'**
  String get studentEvalEmptyMessage;

  /// studentEvalSourceVideo
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get studentEvalSourceVideo;

  /// studentEvalSourceLive
  ///
  /// In en, this message translates to:
  /// **'Livestream'**
  String get studentEvalSourceLive;

  /// studentEvalMinutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String studentEvalMinutes(int count);

  /// studentEvalBandExcellent
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get studentEvalBandExcellent;

  /// studentEvalBandGood
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get studentEvalBandGood;

  /// studentEvalBandAverage
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get studentEvalBandAverage;

  /// studentEvalBandNeedsAttention
  ///
  /// In en, this message translates to:
  /// **'Needs effort'**
  String get studentEvalBandNeedsAttention;

  /// studentEvalDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Session review'**
  String get studentEvalDetailTitle;

  /// studentEvalOverall
  ///
  /// In en, this message translates to:
  /// **'Overall score'**
  String get studentEvalOverall;

  /// studentEvalComponents
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get studentEvalComponents;

  /// studentEvalFocus
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get studentEvalFocus;

  /// studentEvalEngagement
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get studentEvalEngagement;

  /// studentEvalComprehension
  ///
  /// In en, this message translates to:
  /// **'Understanding'**
  String get studentEvalComprehension;

  /// studentEvalDiscipline
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get studentEvalDiscipline;

  /// studentEvalNoScore
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get studentEvalNoScore;

  /// studentEvalFeedback
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get studentEvalFeedback;

  /// studentEvalMetrics
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get studentEvalMetrics;

  /// studentEvalActiveTime
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get studentEvalActiveTime;

  /// studentEvalMinutesOf
  ///
  /// In en, this message translates to:
  /// **'{active}/{total} min'**
  String studentEvalMinutesOf(int active, int total);

  /// studentEvalRewinds
  ///
  /// In en, this message translates to:
  /// **'Rewinds'**
  String get studentEvalRewinds;

  /// studentEvalLateEarly
  ///
  /// In en, this message translates to:
  /// **'Late / left early'**
  String get studentEvalLateEarly;

  /// studentEvalLateEarlyValue
  ///
  /// In en, this message translates to:
  /// **'{late} min / {early} min'**
  String studentEvalLateEarlyValue(int late, int early);

  /// studentEvalChatMessages
  ///
  /// In en, this message translates to:
  /// **'Chat messages'**
  String get studentEvalChatMessages;

  /// studentEvalNotFound
  ///
  /// In en, this message translates to:
  /// **'Review not found'**
  String get studentEvalNotFound;

  /// studentStreakTitle
  ///
  /// In en, this message translates to:
  /// **'Learning streak'**
  String get studentStreakTitle;

  /// studentStreakOpen
  ///
  /// In en, this message translates to:
  /// **'Open learning streak'**
  String get studentStreakOpen;

  /// studentStreakDaysUnit
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get studentStreakDaysUnit;

  /// studentStreakLongest
  ///
  /// In en, this message translates to:
  /// **'Current streak · longest {days} days'**
  String studentStreakLongest(int days);

  /// studentStreakFreezes
  ///
  /// In en, this message translates to:
  /// **'Streak freezes'**
  String get studentStreakFreezes;

  /// studentStreakPrice
  ///
  /// In en, this message translates to:
  /// **'Price per freeze'**
  String get studentStreakPrice;

  /// studentStreakBalance
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get studentStreakBalance;

  /// studentStreakFreezeHint
  ///
  /// In en, this message translates to:
  /// **'A freeze keeps your streak when you skip one day.'**
  String get studentStreakFreezeHint;

  /// studentStreakBuy
  ///
  /// In en, this message translates to:
  /// **'Buy 1 freeze · {price}'**
  String studentStreakBuy(String price);

  /// studentStreakBought
  ///
  /// In en, this message translates to:
  /// **'Bought 1 streak freeze'**
  String get studentStreakBought;

  /// studentStreakPurchasePending
  ///
  /// In en, this message translates to:
  /// **'Your previous purchase is processing. Try again shortly.'**
  String get studentStreakPurchasePending;

  /// studentPayOrderLabel
  ///
  /// In en, this message translates to:
  /// **'Order {code}'**
  String studentPayOrderLabel(String code);

  /// studentPayCoinLabel
  ///
  /// In en, this message translates to:
  /// **'Buy {coins} coins'**
  String studentPayCoinLabel(String coins);

  /// studentPayManualNote
  ///
  /// In en, this message translates to:
  /// **'Use the exact transfer note so the system can match it.'**
  String get studentPayManualNote;

  /// studentPayBank
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get studentPayBank;

  /// studentPayAccountName
  ///
  /// In en, this message translates to:
  /// **'Holder'**
  String get studentPayAccountName;

  /// studentPayMore
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get studentPayMore;

  /// studentPaySaveQr
  ///
  /// In en, this message translates to:
  /// **'Save QR code'**
  String get studentPaySaveQr;

  /// studentPaySaveQrFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the QR code'**
  String get studentPaySaveQrFailed;

  /// studentPayCancelOrder
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get studentPayCancelOrder;

  /// studentPayCancelTitle
  ///
  /// In en, this message translates to:
  /// **'Cancel order {code}?'**
  String studentPayCancelTitle(String code);

  /// studentPayCancelText
  ///
  /// In en, this message translates to:
  /// **'If you already paid, don\'t cancel. Tap \"I\'ve transferred\" instead.'**
  String get studentPayCancelText;

  /// studentPayKeepOrder
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get studentPayKeepOrder;

  /// studentPayVerifying
  ///
  /// In en, this message translates to:
  /// **'This order is being reconciled. Try again later.'**
  String get studentPayVerifying;

  /// studentPayNotForSale
  ///
  /// In en, this message translates to:
  /// **'This course is no longer for sale.'**
  String get studentPayNotForSale;

  /// studentPayVoucherFirstOrder
  ///
  /// In en, this message translates to:
  /// **'This voucher only works on your first order.'**
  String get studentPayVoucherFirstOrder;

  /// studentPayParentOrder
  ///
  /// In en, this message translates to:
  /// **'Your parent created this order, so only they can cancel it.'**
  String get studentPayParentOrder;

  /// studentPayResultSuccessTitle
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get studentPayResultSuccessTitle;

  /// studentPayResultUnlocked
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get studentPayResultUnlocked;

  /// studentPayResultStartLearning
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get studentPayResultStartLearning;

  /// studentPayResultViewOrder
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get studentPayResultViewOrder;

  /// studentPayResultProcessingTitle
  ///
  /// In en, this message translates to:
  /// **'Confirming payment'**
  String get studentPayResultProcessingTitle;

  /// studentPayResultProcessingText
  ///
  /// In en, this message translates to:
  /// **'This usually takes a few minutes. You\'ll be notified when it\'s done.'**
  String get studentPayResultProcessingText;

  /// studentPayResultHome
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get studentPayResultHome;

  /// studentPayResultExpiredText
  ///
  /// In en, this message translates to:
  /// **'If you already paid, don\'t pay again. Open the order to check.'**
  String get studentPayResultExpiredText;

  /// studentPayResultLateText
  ///
  /// In en, this message translates to:
  /// **'Your payment arrived late. Support will refund you.'**
  String get studentPayResultLateText;

  /// studentPayResultNewCode
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get studentPayResultNewCode;

  /// studentPayResultCancelledTitle
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get studentPayResultCancelledTitle;

  /// studentPayResultCancelledText
  ///
  /// In en, this message translates to:
  /// **'You can order the course again any time.'**
  String get studentPayResultCancelledText;

  /// studentPayResultFailedTitle
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get studentPayResultFailedTitle;

  /// studentPayResultFailedText
  ///
  /// In en, this message translates to:
  /// **'If you already paid, contact support with the order code.'**
  String get studentPayResultFailedText;

  /// studentPayResultCoinsText
  ///
  /// In en, this message translates to:
  /// **'{coins} coins added to your wallet.'**
  String studentPayResultCoinsText(String coins);

  /// studentOrdersTitle
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get studentOrdersTitle;

  /// studentOrdersHint
  ///
  /// In en, this message translates to:
  /// **'Course orders and payment status'**
  String get studentOrdersHint;

  /// studentOrdersAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentOrdersAll;

  /// studentOrdersAwaiting
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get studentOrdersAwaiting;

  /// studentOrdersCompleted
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studentOrdersCompleted;

  /// studentOrdersCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get studentOrdersCancelled;

  /// studentOrdersRefunded
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get studentOrdersRefunded;

  /// studentOrderStatusExpired
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get studentOrderStatusExpired;

  /// studentOrderStatusFailed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get studentOrderStatusFailed;

  /// studentOrdersItemsMore
  ///
  /// In en, this message translates to:
  /// **'{first} + {count} more'**
  String studentOrdersItemsMore(String first, String count);

  /// studentOrdersEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get studentOrdersEmptyTitle;

  /// studentOrdersEmptyText
  ///
  /// In en, this message translates to:
  /// **'Your course orders will show up here.'**
  String get studentOrdersEmptyText;

  /// studentOrdersLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load orders'**
  String get studentOrdersLoadFailed;

  /// studentOrderDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get studentOrderDetailTitle;

  /// studentOrderCopyCode
  ///
  /// In en, this message translates to:
  /// **'Copy order code'**
  String get studentOrderCopyCode;

  /// studentOrderCodeLabel
  ///
  /// In en, this message translates to:
  /// **'Order code'**
  String get studentOrderCodeLabel;

  /// studentOrderCourses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studentOrderCourses;

  /// studentOrderPayment
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get studentOrderPayment;

  /// studentOrderTimeline
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get studentOrderTimeline;

  /// studentOrderSubtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get studentOrderSubtotal;

  /// studentOrderDiscount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get studentOrderDiscount;

  /// studentOrderFee
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get studentOrderFee;

  /// studentOrderMethod
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get studentOrderMethod;

  /// studentOrderMethodQr
  ///
  /// In en, this message translates to:
  /// **'VietQR'**
  String get studentOrderMethodQr;

  /// studentOrderMethodBank
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get studentOrderMethodBank;

  /// studentOrderSelfStudy
  ///
  /// In en, this message translates to:
  /// **'Self-paced'**
  String get studentOrderSelfStudy;

  /// studentOrderCreated
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get studentOrderCreated;

  /// studentOrderPaid
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get studentOrderPaid;

  /// studentOrderPayBy
  ///
  /// In en, this message translates to:
  /// **'Pay by'**
  String get studentOrderPayBy;

  /// studentOrderCancelledEvent
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get studentOrderCancelledEvent;

  /// studentOrderContinuePay
  ///
  /// In en, this message translates to:
  /// **'Continue payment'**
  String get studentOrderContinuePay;

  /// studentOrderRefundNeeded
  ///
  /// In en, this message translates to:
  /// **'Payment arrived late. Support will refund you.'**
  String get studentOrderRefundNeeded;

  /// studentOrderParentNote
  ///
  /// In en, this message translates to:
  /// **'Created by your parent'**
  String get studentOrderParentNote;

  /// studentOrderNotFound
  ///
  /// In en, this message translates to:
  /// **'Order not found'**
  String get studentOrderNotFound;

  /// studentOrderCancelDone
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get studentOrderCancelDone;

  /// studentCoinBuyTitle
  ///
  /// In en, this message translates to:
  /// **'Buy coins'**
  String get studentCoinBuyTitle;

  /// studentCoinBuyHistory
  ///
  /// In en, this message translates to:
  /// **'Coin purchases'**
  String get studentCoinBuyHistory;

  /// studentCoinBalanceLabel
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get studentCoinBalanceLabel;

  /// studentCoinPickPackage
  ///
  /// In en, this message translates to:
  /// **'Choose a package'**
  String get studentCoinPickPackage;

  /// studentCoinBonus
  ///
  /// In en, this message translates to:
  /// **'+{amount} bonus coins'**
  String studentCoinBonus(String amount);

  /// studentCoinFeatured
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get studentCoinFeatured;

  /// studentCoinDiscount
  ///
  /// In en, this message translates to:
  /// **'−{percent}%'**
  String studentCoinDiscount(String percent);

  /// studentCoinPay
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get studentCoinPay;

  /// studentCoinPackagesFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load coin packages'**
  String get studentCoinPackagesFailed;

  /// studentCoinPackagesEmpty
  ///
  /// In en, this message translates to:
  /// **'No coin packages yet'**
  String get studentCoinPackagesEmpty;

  /// studentCoinPurchaseFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the purchase'**
  String get studentCoinPurchaseFailed;

  /// studentCoinStatusCredited
  ///
  /// In en, this message translates to:
  /// **'Credited'**
  String get studentCoinStatusCredited;

  /// studentCoinHistoryEmpty
  ///
  /// In en, this message translates to:
  /// **'No coin purchases yet'**
  String get studentCoinHistoryEmpty;

  /// studentCoinHistoryFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load coin purchases'**
  String get studentCoinHistoryFailed;

  /// studentCoinHistoryTotal
  ///
  /// In en, this message translates to:
  /// **'{coins} + {bonus} coins'**
  String studentCoinHistoryTotal(String coins, String bonus);

  /// studentCoinGiftTitle
  ///
  /// In en, this message translates to:
  /// **'Gift coins'**
  String get studentCoinGiftTitle;

  /// studentCoinGiftReceiver
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get studentCoinGiftReceiver;

  /// studentCoinGiftPick
  ///
  /// In en, this message translates to:
  /// **'Choose recipient'**
  String get studentCoinGiftPick;

  /// studentCoinGiftChange
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get studentCoinGiftChange;

  /// studentCoinGiftFriend
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get studentCoinGiftFriend;

  /// studentCoinGiftAmount
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get studentCoinGiftAmount;

  /// studentCoinGiftRemaining
  ///
  /// In en, this message translates to:
  /// **'Balance {balance} · {left} left after gifting'**
  String studentCoinGiftRemaining(String balance, String left);

  /// studentCoinGiftInsufficient
  ///
  /// In en, this message translates to:
  /// **'Not enough coins, balance {balance}'**
  String studentCoinGiftInsufficient(String balance);

  /// studentCoinGiftMessage
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get studentCoinGiftMessage;

  /// studentCoinGiftSubmit
  ///
  /// In en, this message translates to:
  /// **'Gift {amount} coins'**
  String studentCoinGiftSubmit(String amount);

  /// studentCoinGiftConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Gift {amount} coins to {name}?'**
  String studentCoinGiftConfirmTitle(String amount, String name);

  /// studentCoinGiftConfirmText
  ///
  /// In en, this message translates to:
  /// **'Gifts can\'t be undone.'**
  String get studentCoinGiftConfirmText;

  /// studentCoinGiftConfirm
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get studentCoinGiftConfirm;

  /// studentCoinGiftDoneTitle
  ///
  /// In en, this message translates to:
  /// **'Gifted {amount} coins'**
  String studentCoinGiftDoneTitle(String amount);

  /// studentCoinGiftDoneText
  ///
  /// In en, this message translates to:
  /// **'{name} has received the coins.'**
  String studentCoinGiftDoneText(String name);

  /// studentCoinGiftNewBalance
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get studentCoinGiftNewBalance;

  /// studentCoinGiftFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the gift'**
  String get studentCoinGiftFailed;

  /// studentCoinGiftFriendsEmpty
  ///
  /// In en, this message translates to:
  /// **'No friends to gift yet'**
  String get studentCoinGiftFriendsEmpty;

  /// studentCoinGiftFriendsFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load friends'**
  String get studentCoinGiftFriendsFailed;

  /// No description provided for @accountDeleteRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently disable this account'**
  String get accountDeleteRowSubtitle;

  /// No description provided for @accountDeleteHeading.
  ///
  /// In en, this message translates to:
  /// **'Delete account permanently'**
  String get accountDeleteHeading;

  /// No description provided for @accountDeleteEffectsTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get accountDeleteEffectsTitle;

  /// No description provided for @accountDeleteEffectDisabled.
  ///
  /// In en, this message translates to:
  /// **'The account is disabled and can no longer sign in.'**
  String get accountDeleteEffectDisabled;

  /// No description provided for @accountDeleteEffectSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You are signed out on every device.'**
  String get accountDeleteEffectSignedOut;

  /// No description provided for @accountDeleteEffectContent.
  ///
  /// In en, this message translates to:
  /// **'Purchased courses, coins and certificates can no longer be accessed.'**
  String get accountDeleteEffectContent;

  /// No description provided for @accountDeleteEffectTeacherBalance.
  ///
  /// In en, this message translates to:
  /// **'Teachers must withdraw their whole wallet balance and wait for pending withdrawals first.'**
  String get accountDeleteEffectTeacherBalance;

  /// No description provided for @accountDeletePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get accountDeletePasswordLabel;

  /// No description provided for @accountDeleteSubmit.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get accountDeleteSubmit;

  /// No description provided for @accountDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account now?'**
  String get accountDeleteConfirmTitle;

  /// No description provided for @accountDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You cannot restore this account yourself.'**
  String get accountDeleteConfirmBody;

  /// No description provided for @accountDeleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get accountDeleteKeep;

  /// No description provided for @accountDeleteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDeleteConfirmAction;

  /// No description provided for @accountDeleteWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get accountDeleteWrongPassword;

  /// No description provided for @accountDeleteHasBalance.
  ///
  /// In en, this message translates to:
  /// **'Your wallet still has a balance or a pending withdrawal. Withdraw everything before deleting.'**
  String get accountDeleteHasBalance;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Please try again.'**
  String get accountDeleteFailed;

  /// No description provided for @privacyRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who sees your profile and leaderboard name'**
  String get privacyRowSubtitle;

  /// No description provided for @privacyProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Who can see your profile'**
  String get privacyProfileSection;

  /// No description provided for @privacyProfilePublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get privacyProfilePublic;

  /// No description provided for @privacyProfilePublicHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees your full profile'**
  String get privacyProfilePublicHint;

  /// No description provided for @privacyProfileFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get privacyProfileFriends;

  /// No description provided for @privacyProfileFriendsHint.
  ///
  /// In en, this message translates to:
  /// **'Only friends see everything; others see name and photo'**
  String get privacyProfileFriendsHint;

  /// No description provided for @privacyProfilePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privacyProfilePrivate;

  /// No description provided for @privacyProfilePrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Others only see your name and photo'**
  String get privacyProfilePrivateHint;

  /// No description provided for @privacyProfileHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get privacyProfileHidden;

  /// No description provided for @privacyProfileHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Others cannot open your profile'**
  String get privacyProfileHiddenHint;

  /// No description provided for @privacyActivitySection.
  ///
  /// In en, this message translates to:
  /// **'Activity status'**
  String get privacyActivitySection;

  /// No description provided for @privacyActivityEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get privacyActivityEveryone;

  /// No description provided for @privacyActivityFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends only'**
  String get privacyActivityFriends;

  /// No description provided for @privacyActivityNone.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get privacyActivityNone;

  /// No description provided for @privacyLeaderboardSection.
  ///
  /// In en, this message translates to:
  /// **'Name on leaderboards'**
  String get privacyLeaderboardSection;

  /// No description provided for @privacyLeaderboardName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get privacyLeaderboardName;

  /// No description provided for @privacyLeaderboardUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get privacyLeaderboardUsername;

  /// No description provided for @privacyLeaderboardAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get privacyLeaderboardAnonymous;

  /// No description provided for @privacyLeaderboardAnonymousHint.
  ///
  /// In en, this message translates to:
  /// **'Shown as “Anonymous learner”'**
  String get privacyLeaderboardAnonymousHint;

  /// No description provided for @privacySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get privacySaved;

  /// No description provided for @privacySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save, your previous choice was restored'**
  String get privacySaveFailed;

  /// No description provided for @privacyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load privacy settings'**
  String get privacyLoadFailed;

  /// No description provided for @lessonResumeFrom.
  ///
  /// In en, this message translates to:
  /// **'Resume from {time}'**
  String lessonResumeFrom(String time);

  /// No description provided for @lessonWatchedPercent.
  ///
  /// In en, this message translates to:
  /// **'Watched {percent}%'**
  String lessonWatchedPercent(int percent);

  /// No description provided for @quizNoTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'No time limit'**
  String get quizNoTimeLimit;

  /// No description provided for @quizAnswersHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your teacher hid the answers'**
  String get quizAnswersHiddenTitle;

  /// No description provided for @quizAnswersHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'You can only see the score of this attempt.'**
  String get quizAnswersHiddenBody;

  /// No description provided for @quizReviewAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get quizReviewAnswered;

  /// No description provided for @quizReviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get quizReviewSkipped;

  /// No description provided for @scheduleSessionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get scheduleSessionCancelled;

  /// No description provided for @scheduleSessionExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get scheduleSessionExtra;

  /// No description provided for @sessionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Class session'**
  String get sessionDetailTitle;

  /// No description provided for @sessionDetailClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get sessionDetailClass;

  /// No description provided for @sessionDetailTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get sessionDetailTeacher;

  /// No description provided for @sessionDetailRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get sessionDetailRoom;

  /// No description provided for @sessionDetailTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get sessionDetailTopic;

  /// No description provided for @sessionDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sessionDetailNotes;

  /// No description provided for @sessionDetailAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get sessionDetailAttendance;

  /// No description provided for @sessionDetailNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in'**
  String get sessionDetailNotCheckedIn;

  /// No description provided for @sessionDetailCheckedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time}'**
  String sessionDetailCheckedInAt(String time);

  /// No description provided for @sessionDetailAttendedRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String sessionDetailAttendedRange(String start, String end);

  /// No description provided for @sessionDetailCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get sessionDetailCheckIn;

  /// No description provided for @sessionDetailCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get sessionDetailCheckOut;

  /// No description provided for @sessionDetailOpenCourse.
  ///
  /// In en, this message translates to:
  /// **'Open course'**
  String get sessionDetailOpenCourse;

  /// No description provided for @sessionDetailCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record attendance. Please try again.'**
  String get sessionDetailCheckFailed;

  /// No description provided for @sessionDetailCheckClosed.
  ///
  /// In en, this message translates to:
  /// **'Attendance for this session is closed'**
  String get sessionDetailCheckClosed;

  /// No description provided for @sessionDetailCheckOtherDay.
  ///
  /// In en, this message translates to:
  /// **'You can only check in on the session day'**
  String get sessionDetailCheckOtherDay;

  /// No description provided for @accountPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accountPasswordShow;

  /// No description provided for @accountPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get accountPasswordHide;

  /// Cart screen title
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get studentCartTitle;

  /// Cart title with item count
  ///
  /// In en, this message translates to:
  /// **'Cart ({count})'**
  String studentCartTitleCount(int count);

  /// Cart: clear all icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get studentCartClearTooltip;

  /// Cart row remove tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get studentCartRemoveTooltip;

  /// Cart row: change class link
  ///
  /// In en, this message translates to:
  /// **'Change class'**
  String get studentCartChangeClass;

  /// Cart row: choose class link
  ///
  /// In en, this message translates to:
  /// **'Choose class'**
  String get studentCartPickClass;

  /// Cart row: cohort course without class
  ///
  /// In en, this message translates to:
  /// **'No class chosen'**
  String get studentCartNoClass;

  /// Cart row: self paced course
  ///
  /// In en, this message translates to:
  /// **'Self-paced'**
  String get studentCartSelfPaced;

  /// Cart footer label
  ///
  /// In en, this message translates to:
  /// **'Total · {count} courses'**
  String studentCartTotalCount(int count);

  /// Cart footer when classes missing
  ///
  /// In en, this message translates to:
  /// **'Choose a class for {count} course(s)'**
  String studentCartNeedClass(int count);

  /// Cart checkout button
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get studentCartCheckout;

  /// Clear cart confirm title
  ///
  /// In en, this message translates to:
  /// **'Clear the cart?'**
  String get studentCartClearTitle;

  /// Clear cart confirm body
  ///
  /// In en, this message translates to:
  /// **'{count} courses will be removed from the cart.'**
  String studentCartClearBody(int count);

  /// Clear cart confirm button
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get studentCartClearConfirm;

  /// Cart empty title
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get studentCartEmptyTitle;

  /// Cart empty body
  ///
  /// In en, this message translates to:
  /// **'Add courses to pay for them at once.'**
  String get studentCartEmptyBody;

  /// Cart load error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cart'**
  String get studentCartLoadError;

  /// Snackbar after removing
  ///
  /// In en, this message translates to:
  /// **'Removed from cart'**
  String get studentCartRemoved;

  /// Cart mutation error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the cart. Try again.'**
  String get studentCartActionFailed;

  /// Snackbar after adding to cart
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get studentCartAdded;

  /// Snackbar action: open cart
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get studentCartView;

  /// Add to cart: already enrolled
  ///
  /// In en, this message translates to:
  /// **'You\'re already enrolled in this course'**
  String get studentCartAlreadyEnrolled;

  /// ERR_PARENT_CANNOT_PURCHASE
  ///
  /// In en, this message translates to:
  /// **'Parent accounts can\'t buy here'**
  String get studentCartParentBlocked;

  /// Cart icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get studentCartTooltip;

  /// Cart icon semantics with count
  ///
  /// In en, this message translates to:
  /// **'Cart, {count} courses'**
  String studentCartTooltipCount(int count);

  /// Course detail add to cart
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get studentCourseAddToCart;

  /// Course detail buy now
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get studentCourseBuyNow;

  /// Course detail more menu: report
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get studentCourseReport;

  /// Class picker sheet title
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get studentClassPickerTitle;

  /// Class picker subtitle
  ///
  /// In en, this message translates to:
  /// **'{course} · {count} open classes'**
  String studentClassPickerSubtitle(String course, int count);

  /// Class seats left
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String studentClassPickerSeats(int count);

  /// Class without seat limit
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get studentClassPickerOpen;

  /// Class full
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get studentClassPickerFull;

  /// Viewer already in class
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get studentClassPickerJoined;

  /// Class start date
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String studentClassPickerFrom(String date);

  /// Class picker buy-now button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studentClassPickerContinue;

  /// Class picker empty
  ///
  /// In en, this message translates to:
  /// **'No open classes'**
  String get studentClassPickerEmptyTitle;

  /// Class picker empty body
  ///
  /// In en, this message translates to:
  /// **'This course isn\'t taking sign-ups right now.'**
  String get studentClassPickerEmptyBody;

  /// Class picker error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load classes'**
  String get studentClassPickerLoadError;

  /// CLASS_FULL
  ///
  /// In en, this message translates to:
  /// **'That class is full. Pick another one.'**
  String get studentClassFull;

  /// CLASS_NOT_OPEN
  ///
  /// In en, this message translates to:
  /// **'That class is no longer open. Pick another one.'**
  String get studentClassNotOpen;

  /// Checkout title
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get studentCheckoutTitle;

  /// Checkout section courses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studentCheckoutCourses;

  /// Checkout: back to cart
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get studentCheckoutEdit;

  /// Checkout line class
  ///
  /// In en, this message translates to:
  /// **'Class {name}'**
  String studentCheckoutClass(String name);

  /// Voucher field label
  ///
  /// In en, this message translates to:
  /// **'Discount code'**
  String get studentCheckoutVoucherLabel;

  /// Voucher field hint
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get studentCheckoutVoucherHint;

  /// Apply voucher
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get studentCheckoutVoucherApply;

  /// Remove applied voucher
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get studentCheckoutVoucherRemove;

  /// Open voucher hub
  ///
  /// In en, this message translates to:
  /// **'Choose from your vouchers'**
  String get studentCheckoutVoucherPick;

  /// Voucher applied hint
  ///
  /// In en, this message translates to:
  /// **'Applied: {amount} off'**
  String studentCheckoutVoucherApplied(String amount);

  /// Voucher 404
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t exist'**
  String get studentCheckoutVoucherNotFound;

  /// Voucher expired
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get studentCheckoutVoucherExpired;

  /// Voucher not started
  ///
  /// In en, this message translates to:
  /// **'This code isn\'t active yet'**
  String get studentCheckoutVoucherNotStarted;

  /// Voucher inactive
  ///
  /// In en, this message translates to:
  /// **'This code is turned off'**
  String get studentCheckoutVoucherInactive;

  /// Voucher POINT unit
  ///
  /// In en, this message translates to:
  /// **'Point vouchers can\'t be used for courses'**
  String get studentCheckoutVoucherPoints;

  /// Voucher min purchase
  ///
  /// In en, this message translates to:
  /// **'Minimum order {amount}'**
  String studentCheckoutVoucherMin(String amount);

  /// Voucher usage limit reached
  ///
  /// In en, this message translates to:
  /// **'This code has run out'**
  String get studentCheckoutVoucherUsedUp;

  /// VOUCHER_FIRST_ORDER_ONLY
  ///
  /// In en, this message translates to:
  /// **'This code is only for your first order'**
  String get studentCheckoutVoucherFirstOrder;

  /// Order note label
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get studentCheckoutNote;

  /// Order note hint
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get studentCheckoutNoteHint;

  /// Payment method section
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get studentCheckoutPayWith;

  /// Payment method QR
  ///
  /// In en, this message translates to:
  /// **'Scan VietQR'**
  String get studentCheckoutQr;

  /// Payment method QR subtitle
  ///
  /// In en, this message translates to:
  /// **'Open your bank app and scan'**
  String get studentCheckoutQrSub;

  /// Payment method bank
  ///
  /// In en, this message translates to:
  /// **'Manual bank transfer'**
  String get studentCheckoutBank;

  /// Payment method bank subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter the account number and message'**
  String get studentCheckoutBankSub;

  /// Checkout subtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get studentCheckoutSubtotal;

  /// Checkout discount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get studentCheckoutDiscount;

  /// Checkout total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get studentCheckoutTotal;

  /// Checkout footer label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get studentCheckoutTotalShort;

  /// Place order button
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get studentCheckoutPlace;

  /// Place order in progress
  ///
  /// In en, this message translates to:
  /// **'Creating order'**
  String get studentCheckoutPlacing;

  /// ERR_ORDER_IN_PROGRESS
  ///
  /// In en, this message translates to:
  /// **'You already have an unpaid order for this course. Open it in My orders.'**
  String get studentCheckoutInProgress;

  /// ERR_PAYMENT_VERIFYING
  ///
  /// In en, this message translates to:
  /// **'A previous payment is still being checked. Try again later.'**
  String get studentCheckoutVerifying;

  /// COURSE_NOT_FOR_SALE
  ///
  /// In en, this message translates to:
  /// **'A course in this order is no longer for sale'**
  String get studentCheckoutNotForSale;

  /// Generic create order error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the order. Try again.'**
  String get studentCheckoutFailed;

  /// Voucher hub title
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get studentVoucherHubTitle;

  /// Voucher hub tab
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get studentVoucherHubPublic;

  /// Voucher hub tab
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get studentVoucherHubSaved;

  /// Voucher hub tab with count
  ///
  /// In en, this message translates to:
  /// **'Saved ({count})'**
  String studentVoucherHubSavedCount(int count);

  /// Save voucher
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get studentVoucherHubSave;

  /// Voucher saved state
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get studentVoucherHubSavedChip;

  /// Unsave voucher tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get studentVoucherHubUnsaveTooltip;

  /// Use voucher
  ///
  /// In en, this message translates to:
  /// **'Use now'**
  String get studentVoucherHubUse;

  /// Percent voucher cap
  ///
  /// In en, this message translates to:
  /// **'max {amount}'**
  String studentVoucherHubMax(String amount);

  /// Fixed voucher unit
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get studentVoucherHubOff;

  /// Point voucher unit
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get studentVoucherHubPointsUnit;

  /// Voucher condition none
  ///
  /// In en, this message translates to:
  /// **'Any order'**
  String get studentVoucherHubAnyOrder;

  /// Voucher min condition
  ///
  /// In en, this message translates to:
  /// **'Orders from {amount}'**
  String studentVoucherHubMinOrder(String amount);

  /// Voucher first order condition
  ///
  /// In en, this message translates to:
  /// **'First order only'**
  String get studentVoucherHubFirstOrder;

  /// Voucher remaining uses
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String studentVoucherHubLeft(int count);

  /// Voucher end date
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String studentVoucherHubEnds(String date);

  /// Saved voucher deleted
  ///
  /// In en, this message translates to:
  /// **'Voucher no longer exists'**
  String get studentVoucherHubRemoved;

  /// Public tab empty
  ///
  /// In en, this message translates to:
  /// **'No public vouchers right now'**
  String get studentVoucherHubPublicEmpty;

  /// Saved tab empty
  ///
  /// In en, this message translates to:
  /// **'No saved vouchers'**
  String get studentVoucherHubSavedEmpty;

  /// Saved tab empty body
  ///
  /// In en, this message translates to:
  /// **'Save vouchers in the Public tab to use when buying.'**
  String get studentVoucherHubSavedEmptyBody;

  /// Voucher hub error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load vouchers'**
  String get studentVoucherHubLoadError;

  /// Snackbar save
  ///
  /// In en, this message translates to:
  /// **'Voucher saved'**
  String get studentVoucherHubSavedDone;

  /// Snackbar unsave
  ///
  /// In en, this message translates to:
  /// **'Voucher removed'**
  String get studentVoucherHubUnsavedDone;

  /// VOUCHER_HOLDERS_ONLY_NOT_REMOVABLE
  ///
  /// In en, this message translates to:
  /// **'This voucher was given to you, so it can\'t be removed.'**
  String get studentVoucherHubNotRemovable;

  /// Voucher save error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the voucher. Try again.'**
  String get studentVoucherHubActionFailed;

  /// Preview lesson chip
  ///
  /// In en, this message translates to:
  /// **'Free preview'**
  String get studentLessonTrial;

  /// lock_reason not_enrolled
  ///
  /// In en, this message translates to:
  /// **'Enroll to unlock'**
  String get studentLessonLockNotEnrolled;

  /// lock_reason previous_incomplete
  ///
  /// In en, this message translates to:
  /// **'Finish the previous lesson to unlock'**
  String get studentLessonLockPrevious;

  /// Preview viewer note
  ///
  /// In en, this message translates to:
  /// **'Preview mode: progress isn\'t saved.'**
  String get studentLessonPreviewNote;

  /// Preview viewer empty
  ///
  /// In en, this message translates to:
  /// **'This lesson has no preview content.'**
  String get studentLessonPreviewEmpty;

  /// No description provided for @studentCodeTabProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get studentCodeTabProblem;

  /// No description provided for @studentCodeTabCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get studentCodeTabCode;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Saved {time}'**
  String studentCodeAutoSaved(String time);

  /// No description provided for @studentCodeFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get studentCodeFontSize;

  /// No description provided for @studentCodeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get studentCodeLanguage;

  /// No description provided for @studentCodeRunSamples.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get studentCodeRunSamples;

  /// No description provided for @studentCodeRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get studentCodeRunning;

  /// No description provided for @studentCodeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get studentCodeSubmit;

  /// No description provided for @studentCodeCustomInput.
  ///
  /// In en, this message translates to:
  /// **'Run with custom input'**
  String get studentCodeCustomInput;

  /// No description provided for @studentCodeCustomInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type input…'**
  String get studentCodeCustomInputHint;

  /// No description provided for @studentCodeRunCustom.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get studentCodeRunCustom;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Run · {passed}/{total} samples correct'**
  String studentCodeSampleSummary(int passed, int total);

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Sample {n}'**
  String studentCodeSampleLabel(int n);

  /// No description provided for @studentCodeTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get studentCodeTime;

  /// No description provided for @studentCodeMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get studentCodeMemory;

  /// No description provided for @studentCodeInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get studentCodeInput;

  /// No description provided for @studentCodeExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get studentCodeExpected;

  /// No description provided for @studentCodeActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get studentCodeActual;

  /// No description provided for @studentCodeOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get studentCodeOutput;

  /// No description provided for @studentCodeOutputEmpty.
  ///
  /// In en, this message translates to:
  /// **'(no output)'**
  String get studentCodeOutputEmpty;

  /// No description provided for @studentCodeCompileError.
  ///
  /// In en, this message translates to:
  /// **'Compilation error'**
  String get studentCodeCompileError;

  /// No description provided for @studentCodeLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without submitting?'**
  String get studentCodeLeaveTitle;

  /// No description provided for @studentCodeLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Your code is saved on this device but not graded.'**
  String get studentCodeLeaveMessage;

  /// No description provided for @studentCodeLeaveStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get studentCodeLeaveStay;

  /// No description provided for @studentCodeLeaveExit.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get studentCodeLeaveExit;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Limit {time} s · {memory} MB'**
  String studentCodeLimits(int time, int memory);

  /// No description provided for @studentCodeExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get studentCodeExamples;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String studentCodeDueAt(String time);

  /// No description provided for @studentCodeStartWork.
  ///
  /// In en, this message translates to:
  /// **'Solve'**
  String get studentCodeStartWork;

  /// No description provided for @studentCodeNoLanguage.
  ///
  /// In en, this message translates to:
  /// **'This exercise has no auto-graded language.'**
  String get studentCodeNoLanguage;

  /// No description provided for @studentCodeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the problem'**
  String get studentCodeLoadFailed;

  /// No description provided for @studentCodeLastResult.
  ///
  /// In en, this message translates to:
  /// **'View last submission'**
  String get studentCodeLastResult;

  /// No description provided for @studentCodeErrJudgeBusy.
  ///
  /// In en, this message translates to:
  /// **'Your previous submission is still being graded. Try again shortly.'**
  String get studentCodeErrJudgeBusy;

  /// No description provided for @studentCodeErrJudgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The judge is unavailable. Nothing was counted, try again later.'**
  String get studentCodeErrJudgeUnavailable;

  /// No description provided for @studentCodeErrDeadline.
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed.'**
  String get studentCodeErrDeadline;

  /// No description provided for @studentCodeErrLateClosed.
  ///
  /// In en, this message translates to:
  /// **'The late submission window has closed.'**
  String get studentCodeErrLateClosed;

  /// No description provided for @studentCodeErrLanguage.
  ///
  /// In en, this message translates to:
  /// **'This language isn\'t allowed for this exercise.'**
  String get studentCodeErrLanguage;

  /// No description provided for @studentCodeErrNoTests.
  ///
  /// In en, this message translates to:
  /// **'This exercise has no tests yet. Tell your teacher.'**
  String get studentCodeErrNoTests;

  /// No description provided for @studentCodeErrInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Code is empty or too long.'**
  String get studentCodeErrInvalidCode;

  /// No description provided for @studentCodeErrArchived.
  ///
  /// In en, this message translates to:
  /// **'The class is archived. No more submissions.'**
  String get studentCodeErrArchived;

  /// No description provided for @studentCodeErrPartnerLocked.
  ///
  /// In en, this message translates to:
  /// **'This content is temporarily locked.'**
  String get studentCodeErrPartnerLocked;

  /// No description provided for @studentCodeErrLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this exercise yet.'**
  String get studentCodeErrLessonLocked;

  /// No description provided for @studentCodeErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exercise not found.'**
  String get studentCodeErrNotFound;

  /// No description provided for @studentCodeErrContestEnded.
  ///
  /// In en, this message translates to:
  /// **'Time is up for this contest.'**
  String get studentCodeErrContestEnded;

  /// No description provided for @studentCodeErrContestNotJoined.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined this contest.'**
  String get studentCodeErrContestNotJoined;

  /// No description provided for @studentCodeErrContestNotActive.
  ///
  /// In en, this message translates to:
  /// **'The contest isn\'t open right now.'**
  String get studentCodeErrContestNotActive;

  /// No description provided for @studentCodeErrRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too fast. Wait a moment.'**
  String get studentCodeErrRateLimited;

  /// No description provided for @studentCodeErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get studentCodeErrNetwork;

  /// No description provided for @studentCodeErrSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired.'**
  String get studentCodeErrSession;

  /// No description provided for @studentCodeErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again later.'**
  String get studentCodeErrUnknown;

  /// No description provided for @studentCodeVerdictAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get studentCodeVerdictAccepted;

  /// No description provided for @studentCodeVerdictWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Wrong Answer'**
  String get studentCodeVerdictWrongAnswer;

  /// No description provided for @studentCodeVerdictTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time Limit Exceeded'**
  String get studentCodeVerdictTimeLimit;

  /// No description provided for @studentCodeVerdictMemoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Memory Limit Exceeded'**
  String get studentCodeVerdictMemoryLimit;

  /// No description provided for @studentCodeVerdictRuntimeError.
  ///
  /// In en, this message translates to:
  /// **'Runtime Error'**
  String get studentCodeVerdictRuntimeError;

  /// No description provided for @studentCodeVerdictCompilationError.
  ///
  /// In en, this message translates to:
  /// **'Compilation Error'**
  String get studentCodeVerdictCompilationError;

  /// No description provided for @studentCodeVerdictPending.
  ///
  /// In en, this message translates to:
  /// **'Judging'**
  String get studentCodeVerdictPending;

  /// No description provided for @studentCodeVerdictJudgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Judge error'**
  String get studentCodeVerdictJudgeUnavailable;

  /// No description provided for @studentCodeVerdictNoTests.
  ///
  /// In en, this message translates to:
  /// **'No tests'**
  String get studentCodeVerdictNoTests;

  /// No description provided for @studentCodeVerdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get studentCodeVerdictUnknown;

  /// No description provided for @studentCodeTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studentCodeTestPassed;

  /// No description provided for @studentCodeTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get studentCodeTestFailed;

  /// No description provided for @studentCodeTestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Too slow'**
  String get studentCodeTestTimeout;

  /// No description provided for @studentCodeTestMemory.
  ///
  /// In en, this message translates to:
  /// **'Out of memory'**
  String get studentCodeTestMemory;

  /// No description provided for @studentCodeTestRuntime.
  ///
  /// In en, this message translates to:
  /// **'Crashed'**
  String get studentCodeTestRuntime;

  /// No description provided for @studentCodeTestCompile.
  ///
  /// In en, this message translates to:
  /// **'Not compiled'**
  String get studentCodeTestCompile;

  /// No description provided for @studentCodeTestNotRun.
  ///
  /// In en, this message translates to:
  /// **'Not run'**
  String get studentCodeTestNotRun;

  /// No description provided for @studentCodeResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Submission result'**
  String get studentCodeResultTitle;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{language} · submitted {time}'**
  String studentCodeResultSubtitle(String language, String time);

  /// No description provided for @studentCodeStatScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get studentCodeStatScore;

  /// No description provided for @studentCodeStatPassed.
  ///
  /// In en, this message translates to:
  /// **'Tests passed'**
  String get studentCodeStatPassed;

  /// No description provided for @studentCodeStatSlowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get studentCodeStatSlowest;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Late −{percent}%'**
  String studentCodeLatePenalty(int percent);

  /// No description provided for @studentCodeTestcases.
  ///
  /// In en, this message translates to:
  /// **'Test cases'**
  String get studentCodeTestcases;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Test {n}'**
  String studentCodeTestTitle(int n);

  /// No description provided for @studentCodeTestHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden test'**
  String get studentCodeTestHidden;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String studentCodeMs(int ms);

  /// No description provided for @studentCodeCompileOutput.
  ///
  /// In en, this message translates to:
  /// **'Compiler output'**
  String get studentCodeCompileOutput;

  /// No description provided for @studentCodeCompileNote.
  ///
  /// In en, this message translates to:
  /// **'Not graded. Fix the error and submit again.'**
  String get studentCodeCompileNote;

  /// No description provided for @studentCodeJudging.
  ///
  /// In en, this message translates to:
  /// **'Judging…'**
  String get studentCodeJudging;

  /// No description provided for @studentCodeJudgingHint.
  ///
  /// In en, this message translates to:
  /// **'Usually done within 10 seconds.'**
  String get studentCodeJudgingHint;

  /// No description provided for @studentCodeJudgingSlow.
  ///
  /// In en, this message translates to:
  /// **'No result yet. Check your submission history in a few minutes.'**
  String get studentCodeJudgingSlow;

  /// No description provided for @studentCodeJudgeUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'The judge failed. This submission wasn\'t counted, submit again later.'**
  String get studentCodeJudgeUnavailableNote;

  /// No description provided for @studentCodeEditCode.
  ///
  /// In en, this message translates to:
  /// **'Edit code'**
  String get studentCodeEditCode;

  /// No description provided for @studentCodeLessonPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studentCodeLessonPassed;

  /// No description provided for @studentCodeLessonNotPassed.
  ///
  /// In en, this message translates to:
  /// **'Not passed yet'**
  String get studentCodeLessonNotPassed;

  /// No description provided for @studentCodeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Submission history'**
  String get studentCodeHistoryTitle;

  /// No description provided for @studentCodeHistoryBest.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get studentCodeHistoryBest;

  /// No description provided for @studentCodeHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get studentCodeHistoryCount;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} tests'**
  String studentCodeHistoryTests(int passed, int total);

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'late −{percent}%'**
  String studentCodeHistoryLate(int percent);

  /// No description provided for @studentCodeHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No submissions yet'**
  String get studentCodeHistoryEmpty;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Submission {time}'**
  String studentCodeHistoryItemTitle(String time);

  /// No description provided for @studentCodeViewResult.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get studentCodeViewResult;

  /// No description provided for @studentCodeOpenInEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in editor'**
  String get studentCodeOpenInEditor;

  /// No description provided for @studentCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get studentCodeCopy;

  /// No description provided for @studentCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get studentCodeCopied;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{score} pts'**
  String studentCodePoints(int score);

  /// No description provided for @studentCodeRoomDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get studentCodeRoomDuration;

  /// No description provided for @studentCodeRoomMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get studentCodeRoomMinutes;

  /// No description provided for @studentCodeRoomProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get studentCodeRoomProblems;

  /// No description provided for @studentCodeRoomMaxScore.
  ///
  /// In en, this message translates to:
  /// **'Max score'**
  String get studentCodeRoomMaxScore;

  /// No description provided for @studentCodeRoomRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get studentCodeRoomRules;

  /// No description provided for @studentCodeRoomRule1.
  ///
  /// In en, this message translates to:
  /// **'The clock starts when you tap Start and never pauses.'**
  String get studentCodeRoomRule1;

  /// No description provided for @studentCodeRoomRule2.
  ///
  /// In en, this message translates to:
  /// **'Submit as often as you like; your best score per problem counts.'**
  String get studentCodeRoomRule2;

  /// No description provided for @studentCodeRoomRule3.
  ///
  /// In en, this message translates to:
  /// **'When time is up the attempt ends automatically.'**
  String get studentCodeRoomRule3;

  /// No description provided for @studentCodeRoomStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get studentCodeRoomStart;

  /// No description provided for @studentCodeRoomTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get studentCodeRoomTimeLeft;

  /// No description provided for @studentCodeRoomScore.
  ///
  /// In en, this message translates to:
  /// **'Current score'**
  String get studentCodeRoomScore;

  /// No description provided for @studentCodeRoomProblemList.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get studentCodeRoomProblemList;

  /// No description provided for @studentCodeRoomSolved.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get studentCodeRoomSolved;

  /// No description provided for @studentCodeRoomNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get studentCodeRoomNotSubmitted;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{difficulty} · {points} pts · {time} s · {memory} MB'**
  String studentCodeRoomProblemMeta(
    String difficulty,
    int points,
    int time,
    int memory,
  );

  /// No description provided for @studentCodeDifficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get studentCodeDifficultyEasy;

  /// No description provided for @studentCodeDifficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get studentCodeDifficultyMedium;

  /// No description provided for @studentCodeDifficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get studentCodeDifficultyHard;

  /// No description provided for @studentCodeRoomFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish contest'**
  String get studentCodeRoomFinish;

  /// No description provided for @studentCodeRoomFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the contest?'**
  String get studentCodeRoomFinishTitle;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{time} left and {count} problems not submitted. You can\'t submit after finishing.'**
  String studentCodeRoomFinishMessage(String time, int count);

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'{time} left. You can\'t submit after finishing.'**
  String studentCodeRoomFinishMessageAll(String time);

  /// No description provided for @studentCodeRoomContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get studentCodeRoomContinue;

  /// No description provided for @studentCodeRoomFinishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get studentCodeRoomFinishConfirm;

  /// No description provided for @studentCodeRoomTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get studentCodeRoomTimeUp;

  /// No description provided for @studentCodeRoomFinished.
  ///
  /// In en, this message translates to:
  /// **'You have finished this contest'**
  String get studentCodeRoomFinished;

  /// No description provided for @studentCodeRoomEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter contest room'**
  String get studentCodeRoomEnter;

  /// No description provided for @studentCodeAssignmentNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted yet'**
  String get studentCodeAssignmentNotSubmitted;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Submitted at {time}'**
  String studentCodeAssignmentSubmittedAt(String time);

  /// No description provided for @studentCodeQuickKeys.
  ///
  /// In en, this message translates to:
  /// **'Quick keys'**
  String get studentCodeQuickKeys;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Insert {key}'**
  String studentCodeInsertKey(String key);

  /// No description provided for @studentCodeOutputCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get studentCodeOutputCollapse;

  /// No description provided for @studentCodeOutputExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get studentCodeOutputExpand;

  /// No description provided for @studentCodeOutputClose.
  ///
  /// In en, this message translates to:
  /// **'Close output'**
  String get studentCodeOutputClose;

  /// No description provided for @teacherArticleBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get teacherArticleBold;

  /// No description provided for @teacherArticleItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get teacherArticleItalic;

  /// No description provided for @teacherArticleHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get teacherArticleHeading;

  /// No description provided for @teacherArticleBullets.
  ///
  /// In en, this message translates to:
  /// **'Bulleted list'**
  String get teacherArticleBullets;

  /// No description provided for @teacherArticleNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get teacherArticleNumbers;

  /// No description provided for @teacherArticleLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get teacherArticleLink;

  /// No description provided for @teacherArticleImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get teacherArticleImage;

  /// No description provided for @teacherArticleCode.
  ///
  /// In en, this message translates to:
  /// **'Code block'**
  String get teacherArticleCode;

  /// No description provided for @teacherArticleCompose.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get teacherArticleCompose;

  /// No description provided for @teacherArticlePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get teacherArticlePreview;

  /// No description provided for @teacherArticleHelper.
  ///
  /// In en, this message translates to:
  /// **'Select text, then tap a format button'**
  String get teacherArticleHelper;

  /// No description provided for @teacherArticleInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get teacherArticleInsert;

  /// No description provided for @teacherArticleUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an http(s) link'**
  String get teacherArticleUrlInvalid;

  /// No description provided for @teacherArticleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No content yet.'**
  String get teacherArticleEmpty;

  /// No description provided for @teacherArticleImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Image can\'t be shown'**
  String get teacherArticleImageFailed;

  /// No description provided for @teacherContentArticleHint.
  ///
  /// In en, this message translates to:
  /// **'Text with images and code'**
  String get teacherContentArticleHint;

  /// No description provided for @teacherContentVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a video or paste a link'**
  String get teacherContentVideoHint;

  /// No description provided for @teacherContentQuizHint.
  ///
  /// In en, this message translates to:
  /// **'Multiple-choice questions'**
  String get teacherContentQuizHint;

  /// No description provided for @teacherContentExerciseHint.
  ///
  /// In en, this message translates to:
  /// **'Coding or written task'**
  String get teacherContentExerciseHint;

  /// No description provided for @teacherContentLivestreamHint.
  ///
  /// In en, this message translates to:
  /// **'Live class'**
  String get teacherContentLivestreamHint;

  /// No description provided for @teacherAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get teacherAttachTitle;

  /// No description provided for @teacherAttachTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Materials ({count})'**
  String teacherAttachTitleCount(int count);

  /// No description provided for @teacherAttachEmpty.
  ///
  /// In en, this message translates to:
  /// **'No materials yet.'**
  String get teacherAttachEmpty;

  /// No description provided for @teacherAttachUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload material'**
  String get teacherAttachUpload;

  /// No description provided for @teacherAttachUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get teacherAttachUploading;

  /// No description provided for @teacherAttachActions.
  ///
  /// In en, this message translates to:
  /// **'Material actions'**
  String get teacherAttachActions;

  /// No description provided for @teacherAttachOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get teacherAttachOpen;

  /// No description provided for @teacherAttachOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file'**
  String get teacherAttachOpenFailed;

  /// No description provided for @teacherAttachPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the file'**
  String get teacherAttachPickFailed;

  /// No description provided for @teacherAttachDismiss.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teacherAttachDismiss;

  /// No description provided for @teacherAttachDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete material?'**
  String get teacherAttachDeleteTitle;

  /// No description provided for @teacherAttachDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from the lesson.'**
  String teacherAttachDeleteBody(String name);

  /// No description provided for @teacherAttachTypeError.
  ///
  /// In en, this message translates to:
  /// **'Only PDF, docx, xlsx, pptx, zip, txt, png, jpg'**
  String get teacherAttachTypeError;

  /// No description provided for @teacherAttachSizeError.
  ///
  /// In en, this message translates to:
  /// **'File is larger than 4 MB'**
  String get teacherAttachSizeError;

  /// No description provided for @teacherAttachNotOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the course owner can change materials'**
  String get teacherAttachNotOwner;

  /// No description provided for @teacherEvalTitle.
  ///
  /// In en, this message translates to:
  /// **'AI review'**
  String get teacherEvalTitle;

  /// No description provided for @teacherEvalIntro.
  ///
  /// In en, this message translates to:
  /// **'Scores each student\'s focus and engagement and alerts parents on risk.'**
  String get teacherEvalIntro;

  /// No description provided for @teacherEvalRun.
  ///
  /// In en, this message translates to:
  /// **'Review session'**
  String get teacherEvalRun;

  /// No description provided for @teacherEvalRunning.
  ///
  /// In en, this message translates to:
  /// **'Reviewing students…'**
  String get teacherEvalRunning;

  /// No description provided for @teacherEvalRunningHint.
  ///
  /// In en, this message translates to:
  /// **'This can take a minute.'**
  String get teacherEvalRunningHint;

  /// No description provided for @teacherEvalNone.
  ///
  /// In en, this message translates to:
  /// **'No student stayed long enough to review.'**
  String get teacherEvalNone;

  /// No description provided for @teacherEvalStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherEvalStudents;

  /// No description provided for @teacherEvalSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String teacherEvalSeeAll(int count);

  /// No description provided for @teacherEvalAvg.
  ///
  /// In en, this message translates to:
  /// **'avg score'**
  String get teacherEvalAvg;

  /// No description provided for @teacherEvalHighRisk.
  ///
  /// In en, this message translates to:
  /// **'high risk'**
  String get teacherEvalHighRisk;

  /// No description provided for @teacherEvalNotified.
  ///
  /// In en, this message translates to:
  /// **'parents alerted'**
  String get teacherEvalNotified;

  /// No description provided for @teacherEvalParentsNotified.
  ///
  /// In en, this message translates to:
  /// **'{count} parent(s) alerted'**
  String teacherEvalParentsNotified(int count);

  /// No description provided for @teacherEvalRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get teacherEvalRiskHigh;

  /// No description provided for @teacherEvalRiskMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get teacherEvalRiskMedium;

  /// No description provided for @teacherEvalRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get teacherEvalRiskLow;

  /// No description provided for @teacherEvalScore.
  ///
  /// In en, this message translates to:
  /// **'{score} pts'**
  String teacherEvalScore(int score);

  /// No description provided for @teacherEvalStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get teacherEvalStrengths;

  /// No description provided for @teacherEvalImprove.
  ///
  /// In en, this message translates to:
  /// **'To improve'**
  String get teacherEvalImprove;

  /// No description provided for @teacherEvalNotEnded.
  ///
  /// In en, this message translates to:
  /// **'The session hasn\'t ended yet'**
  String get teacherEvalNotEnded;

  /// No description provided for @teacherErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests, try again shortly'**
  String get teacherErrorRateLimited;

  /// No description provided for @teacherLiveRecSection.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get teacherLiveRecSection;

  /// No description provided for @teacherLiveRecAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get teacherLiveRecAuto;

  /// No description provided for @teacherLiveRecActions.
  ///
  /// In en, this message translates to:
  /// **'Recording actions'**
  String get teacherLiveRecActions;

  /// No description provided for @teacherLiveRecImport.
  ///
  /// In en, this message translates to:
  /// **'Save to storage'**
  String get teacherLiveRecImport;

  /// No description provided for @teacherLiveRecImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing'**
  String get teacherLiveRecImporting;

  /// No description provided for @teacherLiveRecImportDone.
  ///
  /// In en, this message translates to:
  /// **'In storage'**
  String get teacherLiveRecImportDone;

  /// No description provided for @teacherLiveRecImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get teacherLiveRecImportFailed;

  /// No description provided for @teacherLiveRecImportStarted.
  ///
  /// In en, this message translates to:
  /// **'Importing in the background'**
  String get teacherLiveRecImportStarted;

  /// No description provided for @teacherLiveRecImported.
  ///
  /// In en, this message translates to:
  /// **'Already in storage'**
  String get teacherLiveRecImported;

  /// No description provided for @teacherLiveRecImportBusy.
  ///
  /// In en, this message translates to:
  /// **'Too many imports running, try later'**
  String get teacherLiveRecImportBusy;

  /// No description provided for @teacherLiveRecImportPendingError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t delete while importing'**
  String get teacherLiveRecImportPendingError;

  /// No description provided for @teacherLiveRecLimit.
  ///
  /// In en, this message translates to:
  /// **'Recording limit reached for this session'**
  String get teacherLiveRecLimit;

  /// No description provided for @teacherLiveRecAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add external link'**
  String get teacherLiveRecAddLink;

  /// No description provided for @teacherLiveRecAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add external recording'**
  String get teacherLiveRecAddTitle;

  /// No description provided for @teacherLiveRecUrl.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get teacherLiveRecUrl;

  /// No description provided for @teacherLiveRecPartField.
  ///
  /// In en, this message translates to:
  /// **'Part (optional)'**
  String get teacherLiveRecPartField;

  /// No description provided for @teacherLiveRecPartError.
  ///
  /// In en, this message translates to:
  /// **'Part must be 1–100'**
  String get teacherLiveRecPartError;

  /// No description provided for @teacherLiveRecAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get teacherLiveRecAddAction;

  /// No description provided for @teacherLiveRecDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recording?'**
  String get teacherLiveRecDeleteTitle;

  /// No description provided for @teacherLiveRecDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from this session.'**
  String teacherLiveRecDeleteBody(String name);

  /// No description provided for @teacherGradeLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Grades finalized'**
  String get teacherGradeLockedTitle;

  /// No description provided for @teacherGradeLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Grades and columns can\'t be edited.'**
  String get teacherGradeLockedHint;

  /// No description provided for @teacherGradeLockedAt.
  ///
  /// In en, this message translates to:
  /// **'{time} · can\'t be edited'**
  String teacherGradeLockedAt(String time);

  /// No description provided for @teacherGradeLockedError.
  ///
  /// In en, this message translates to:
  /// **'Gradebook is finalized and can\'t be edited'**
  String get teacherGradeLockedError;

  /// No description provided for @teacherClassSubstitute.
  ///
  /// In en, this message translates to:
  /// **'Substitute'**
  String get teacherClassSubstitute;

  /// No description provided for @teacherClassSubstituteSection.
  ///
  /// In en, this message translates to:
  /// **'Substitute teaching'**
  String get teacherClassSubstituteSection;

  /// No description provided for @teacherClassOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at {time}'**
  String teacherClassOpensAt(String time);

  /// No description provided for @teacherWalletTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teacherWalletTabPending;

  /// No description provided for @teacherWalletTabPendingCount.
  ///
  /// In en, this message translates to:
  /// **'Pending ({count})'**
  String teacherWalletTabPendingCount(int count);

  /// No description provided for @teacherWalletNoPending.
  ///
  /// In en, this message translates to:
  /// **'No pending orders'**
  String get teacherWalletNoPending;

  /// No description provided for @teacherWalletNoPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Orders not yet paid show here.'**
  String get teacherWalletNoPendingMessage;

  /// No description provided for @teacherWalletPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Not yet added to your balance.'**
  String get teacherWalletPendingNote;

  /// No description provided for @teacherWalletStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get teacherWalletStatusProcessing;

  /// No description provided for @teacherWalletDirIn.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get teacherWalletDirIn;

  /// No description provided for @teacherWalletFeeLine.
  ///
  /// In en, this message translates to:
  /// **'fee {amount}'**
  String teacherWalletFeeLine(String amount);

  /// No description provided for @teacherWalletFeeBackLine.
  ///
  /// In en, this message translates to:
  /// **'fee returned {amount}'**
  String teacherWalletFeeBackLine(String amount);

  /// studentPayOrderCourses
  ///
  /// In en, this message translates to:
  /// **'{count} courses'**
  String studentPayOrderCourses(String count);

  /// No description provided for @parentBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy courses for child'**
  String get parentBuyTitle;

  /// No description provided for @parentBuyForChildCta.
  ///
  /// In en, this message translates to:
  /// **'Buy for child'**
  String get parentBuyForChildCta;

  /// No description provided for @parentBuyFor.
  ///
  /// In en, this message translates to:
  /// **'Buying for {name}'**
  String parentBuyFor(String name);

  /// No description provided for @parentBuyPickChild.
  ///
  /// In en, this message translates to:
  /// **'Choose a child'**
  String get parentBuyPickChild;

  /// No description provided for @parentBuyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get parentBuyChange;

  /// No description provided for @parentBuySelectedCourses.
  ///
  /// In en, this message translates to:
  /// **'Selected courses ({count}/{max})'**
  String parentBuySelectedCourses(int count, int max);

  /// No description provided for @parentBuyNoCourse.
  ///
  /// In en, this message translates to:
  /// **'No course selected yet.'**
  String get parentBuyNoCourse;

  /// No description provided for @parentBuyAddCourse.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get parentBuyAddCourse;

  /// No description provided for @parentBuyAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get parentBuyAlreadyAdded;

  /// No description provided for @parentBuySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search course name'**
  String get parentBuySearchHint;

  /// No description provided for @parentBuySearchIdle.
  ///
  /// In en, this message translates to:
  /// **'Type to search courses'**
  String get parentBuySearchIdle;

  /// No description provided for @parentBuySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching course'**
  String get parentBuySearchEmpty;

  /// No description provided for @parentBuyRemoveCourse.
  ///
  /// In en, this message translates to:
  /// **'Remove course'**
  String get parentBuyRemoveCourse;

  /// No description provided for @parentBuySelfPaced.
  ///
  /// In en, this message translates to:
  /// **'Self-paced'**
  String get parentBuySelfPaced;

  /// No description provided for @parentBuyClassMissing.
  ///
  /// In en, this message translates to:
  /// **'Class not chosen'**
  String get parentBuyClassMissing;

  /// No description provided for @parentBuyPickClass.
  ///
  /// In en, this message translates to:
  /// **'Choose class'**
  String get parentBuyPickClass;

  /// No description provided for @parentBuyChangeClass.
  ///
  /// In en, this message translates to:
  /// **'Change class'**
  String get parentBuyChangeClass;

  /// No description provided for @parentBuyPickClassTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get parentBuyPickClassTitle;

  /// No description provided for @parentBuyPickClassConfirm.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get parentBuyPickClassConfirm;

  /// No description provided for @parentBuyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get parentBuyClose;

  /// No description provided for @parentBuyNoOpenClass.
  ///
  /// In en, this message translates to:
  /// **'No open class'**
  String get parentBuyNoOpenClass;

  /// No description provided for @parentBuyNoOpenClassHint.
  ///
  /// In en, this message translates to:
  /// **'This course is not taking enrolments right now.'**
  String get parentBuyNoOpenClassHint;

  /// No description provided for @parentBuyClassFrom.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String parentBuyClassFrom(String date);

  /// No description provided for @parentBuyClassFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get parentBuyClassFull;

  /// No description provided for @parentBuyClassSeats.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String parentBuyClassSeats(int count);

  /// No description provided for @parentBuyCouponLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount code'**
  String get parentBuyCouponLabel;

  /// No description provided for @parentBuyCouponPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get parentBuyCouponPlaceholder;

  /// No description provided for @parentBuyCouponApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get parentBuyCouponApply;

  /// No description provided for @parentBuyCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String parentBuyCouponApplied(String code);

  /// No description provided for @parentBuyCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Checked against your child\'s account when ordering'**
  String get parentBuyCouponHint;

  /// No description provided for @parentBuyCouponRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get parentBuyCouponRemove;

  /// No description provided for @parentBuyDiscountAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Applied when ordering'**
  String get parentBuyDiscountAtCheckout;

  /// No description provided for @parentBuyNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get parentBuyNoteLabel;

  /// No description provided for @parentBuyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get parentBuyNoteHint;

  /// No description provided for @parentBuyMissingClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class for {count} course(s)'**
  String parentBuyMissingClass(int count);

  /// No description provided for @parentBuyTotalCourses.
  ///
  /// In en, this message translates to:
  /// **'Total of {count} course(s)'**
  String parentBuyTotalCourses(int count);

  /// No description provided for @parentBuyCreateOrder.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get parentBuyCreateOrder;

  /// No description provided for @parentBuyEnrolledFree.
  ///
  /// In en, this message translates to:
  /// **'Your child has been enrolled.'**
  String get parentBuyEnrolledFree;

  /// No description provided for @parentBuyCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get parentBuyCancelOrder;

  /// No description provided for @parentBuyCancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get parentBuyCancelOrderTitle;

  /// No description provided for @parentBuyCancelOrderContent.
  ///
  /// In en, this message translates to:
  /// **'Order {orderNumber} will be cancelled. You can buy again later.'**
  String parentBuyCancelOrderContent(String orderNumber);

  /// No description provided for @parentBuyOrderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get parentBuyOrderCancelled;

  /// No description provided for @parentBuyOrderedByParent.
  ///
  /// In en, this message translates to:
  /// **'Ordered by parent · {date}'**
  String parentBuyOrderedByParent(String date);

  /// No description provided for @parentBuyErrorNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Your child has not allowed you to pay. Ask them to turn on \"Payment\" for parents.'**
  String get parentBuyErrorNoPermission;

  /// No description provided for @parentBuyErrorEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Your child already takes this course.'**
  String get parentBuyErrorEnrolled;

  /// No description provided for @parentBuyErrorOrderOpen.
  ///
  /// In en, this message translates to:
  /// **'Your child already has an unpaid order for this course. Pay it in the Tuition tab.'**
  String get parentBuyErrorOrderOpen;

  /// No description provided for @parentBuyErrorClassRequired.
  ///
  /// In en, this message translates to:
  /// **'This course is class-based. Choose a class for your child.'**
  String get parentBuyErrorClassRequired;

  /// No description provided for @parentBuyErrorClassFull.
  ///
  /// In en, this message translates to:
  /// **'The chosen class just filled up. Choose another class.'**
  String get parentBuyErrorClassFull;

  /// No description provided for @parentBuyErrorClassNotOpen.
  ///
  /// In en, this message translates to:
  /// **'The chosen class is no longer open. Choose another class.'**
  String get parentBuyErrorClassNotOpen;

  /// No description provided for @parentBuyErrorScheduleConflict.
  ///
  /// In en, this message translates to:
  /// **'This class clashes with your child\'s schedule. Choose another class.'**
  String get parentBuyErrorScheduleConflict;

  /// No description provided for @parentBuyErrorCoupon.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid or your child cannot use it.'**
  String get parentBuyErrorCoupon;

  /// No description provided for @parentBuyErrorCouponUsed.
  ///
  /// In en, this message translates to:
  /// **'Your child has used up this code.'**
  String get parentBuyErrorCouponUsed;

  /// No description provided for @parentBuyErrorCouponFirstOrder.
  ///
  /// In en, this message translates to:
  /// **'This code is only for your child\'s first order.'**
  String get parentBuyErrorCouponFirstOrder;

  /// No description provided for @parentBuyErrorNotForSale.
  ///
  /// In en, this message translates to:
  /// **'A course in the order is no longer for sale.'**
  String get parentBuyErrorNotForSale;

  /// No description provided for @parentBuyErrorInProgress.
  ///
  /// In en, this message translates to:
  /// **'The previous order is still being created. Please wait a moment.'**
  String get parentBuyErrorInProgress;

  /// No description provided for @parentBuyErrorIdempotencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'This request conflicts with an earlier one. Reload and place the order again.'**
  String get parentBuyErrorIdempotencyMismatch;

  /// No description provided for @parentBuyErrorVerifying.
  ///
  /// In en, this message translates to:
  /// **'A payment is being verified with the bank. Please check again in a few minutes.'**
  String get parentBuyErrorVerifying;

  /// No description provided for @parentBuyErrorNotPurchaser.
  ///
  /// In en, this message translates to:
  /// **'You can only cancel orders you bought for your child.'**
  String get parentBuyErrorNotPurchaser;

  /// No description provided for @parentBuyErrorNotCancellable.
  ///
  /// In en, this message translates to:
  /// **'This order can no longer be cancelled.'**
  String get parentBuyErrorNotCancellable;

  /// No description provided for @parentBuyErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Choose 1 to 10 valid courses.'**
  String get parentBuyErrorValidation;

  /// No description provided for @parentBuyErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the order. Please try again.'**
  String get parentBuyErrorGeneric;

  /// No description provided for @parentChildrenRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get parentChildrenRequestsTitle;

  /// No description provided for @parentLinkPendingSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date} · waiting for your child'**
  String parentLinkPendingSentOn(String date);

  /// No description provided for @parentLinkRejectedOn.
  ///
  /// In en, this message translates to:
  /// **'Declined {date}'**
  String parentLinkRejectedOn(String date);

  /// No description provided for @parentLinkCancelledOn.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {date}'**
  String parentLinkCancelledOn(String date);

  /// No description provided for @parentLinkStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get parentLinkStatusRejected;

  /// No description provided for @parentLinkStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentLinkStatusCancelled;

  /// No description provided for @parentLinkResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get parentLinkResend;

  /// No description provided for @parentLearnSessionEvalsHint.
  ///
  /// In en, this message translates to:
  /// **'AI review after each lesson'**
  String get parentLearnSessionEvalsHint;

  /// No description provided for @parentLearnLiveHint.
  ///
  /// In en, this message translates to:
  /// **'Live, upcoming and past'**
  String get parentLearnLiveHint;

  /// No description provided for @parentEvalListTitle.
  ///
  /// In en, this message translates to:
  /// **'Session reviews'**
  String get parentEvalListTitle;

  /// No description provided for @parentEvalDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Session review'**
  String get parentEvalDetailTitle;

  /// No description provided for @parentEvalTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions reviewed'**
  String parentEvalTotal(int count);

  /// No description provided for @parentEvalAverage.
  ///
  /// In en, this message translates to:
  /// **'Avg score'**
  String get parentEvalAverage;

  /// No description provided for @parentEvalNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get parentEvalNeedsAttention;

  /// No description provided for @parentEvalUnread.
  ///
  /// In en, this message translates to:
  /// **'Not viewed'**
  String get parentEvalUnread;

  /// No description provided for @parentEvalRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get parentEvalRecent;

  /// No description provided for @parentEvalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. A review appears after your child finishes a video or live session.'**
  String get parentEvalEmpty;

  /// No description provided for @parentEvalLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get parentEvalLoadMore;

  /// No description provided for @parentEvalUntitled.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get parentEvalUntitled;

  /// No description provided for @parentEvalSourceVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get parentEvalSourceVideo;

  /// No description provided for @parentEvalSourceLive.
  ///
  /// In en, this message translates to:
  /// **'Livestream'**
  String get parentEvalSourceLive;

  /// No description provided for @parentEvalRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get parentEvalRiskHigh;

  /// No description provided for @parentEvalRiskMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get parentEvalRiskMedium;

  /// No description provided for @parentEvalRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get parentEvalRiskLow;

  /// No description provided for @parentEvalRiskShortHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get parentEvalRiskShortHigh;

  /// No description provided for @parentEvalRiskShortMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get parentEvalRiskShortMedium;

  /// No description provided for @parentEvalOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get parentEvalOverall;

  /// No description provided for @parentEvalRisk.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get parentEvalRisk;

  /// No description provided for @parentEvalMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active min'**
  String get parentEvalMinutes;

  /// No description provided for @parentEvalComponents.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get parentEvalComponents;

  /// No description provided for @parentEvalFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get parentEvalFocus;

  /// No description provided for @parentEvalEngagement.
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get parentEvalEngagement;

  /// No description provided for @parentEvalComprehension.
  ///
  /// In en, this message translates to:
  /// **'Understanding'**
  String get parentEvalComprehension;

  /// No description provided for @parentEvalDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get parentEvalDiscipline;

  /// No description provided for @parentEvalHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get parentEvalHidden;

  /// No description provided for @parentEvalComment.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get parentEvalComment;

  /// No description provided for @parentEvalParentActions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions for you'**
  String get parentEvalParentActions;

  /// No description provided for @parentEvalMetrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get parentEvalMetrics;

  /// No description provided for @parentEvalLateEarly.
  ///
  /// In en, this message translates to:
  /// **'Late / left early'**
  String get parentEvalLateEarly;

  /// No description provided for @parentEvalLateEarlyValue.
  ///
  /// In en, this message translates to:
  /// **'{late} / {early} min'**
  String parentEvalLateEarlyValue(int late, int early);

  /// No description provided for @parentEvalChatMessages.
  ///
  /// In en, this message translates to:
  /// **'Chat messages'**
  String get parentEvalChatMessages;

  /// No description provided for @parentEvalRewinds.
  ///
  /// In en, this message translates to:
  /// **'Rewinds'**
  String get parentEvalRewinds;

  /// No description provided for @parentEvalPauses.
  ///
  /// In en, this message translates to:
  /// **'Pauses'**
  String get parentEvalPauses;

  /// No description provided for @parentEvalTabSwitches.
  ///
  /// In en, this message translates to:
  /// **'Tab switches'**
  String get parentEvalTabSwitches;

  /// No description provided for @parentEvalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to your child'**
  String get parentEvalNoteLabel;

  /// No description provided for @parentEvalNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Encourage or remind your child'**
  String get parentEvalNotePlaceholder;

  /// No description provided for @parentEvalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Your child is notified when you save'**
  String get parentEvalNoteHint;

  /// No description provided for @parentEvalNoteSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get parentEvalNoteSaving;

  /// No description provided for @parentEvalNoteSavedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved {time}'**
  String parentEvalNoteSavedAt(String time);

  /// No description provided for @parentEvalNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message is at most {max} characters.'**
  String parentEvalNoteTooLong(int max);

  /// No description provided for @parentEvalRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate review'**
  String get parentEvalRegenerate;

  /// No description provided for @parentEvalRegenerateLimitedButton.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get parentEvalRegenerateLimitedButton;

  /// No description provided for @parentEvalRegenerateLimited.
  ///
  /// In en, this message translates to:
  /// **'This review was just regenerated. Please wait a few minutes.'**
  String get parentEvalRegenerateLimited;

  /// No description provided for @parentEvalRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Review regenerated.'**
  String get parentEvalRegenerated;

  /// No description provided for @parentEvalNotFound.
  ///
  /// In en, this message translates to:
  /// **'This review was not found.'**
  String get parentEvalNotFound;

  /// No description provided for @parentLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live sessions'**
  String get parentLiveTitle;

  /// No description provided for @parentLiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your child has no live sessions yet.'**
  String get parentLiveEmpty;

  /// No description provided for @parentLiveSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} recent sessions'**
  String parentLiveSummarySubtitle(int count);

  /// No description provided for @parentLiveStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get parentLiveStatusLive;

  /// No description provided for @parentLiveStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get parentLiveStatusUpcoming;

  /// No description provided for @parentLiveStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get parentLiveStatusDone;

  /// No description provided for @parentLiveStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get parentLiveStatusEnded;

  /// No description provided for @parentLiveStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentLiveStatusCancelled;

  /// No description provided for @parentLiveViewEval.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get parentLiveViewEval;

  /// No description provided for @parentLiveSectionNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get parentLiveSectionNow;

  /// No description provided for @parentLiveSectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get parentLiveSectionUpcoming;

  /// No description provided for @parentLiveSectionEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get parentLiveSectionEnded;

  /// No description provided for @parentLiveHasEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get parentLiveHasEvaluation;

  /// No description provided for @parentLiveHasRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get parentLiveHasRecording;

  /// No description provided for @parentLiveUntitled.
  ///
  /// In en, this message translates to:
  /// **'Live session'**
  String get parentLiveUntitled;

  /// Portfolio empty
  ///
  /// In en, this message translates to:
  /// **'No portfolio yet'**
  String get studentPortfolioEmptyTitle;

  /// Portfolio empty hint
  ///
  /// In en, this message translates to:
  /// **'Build one from your courses and coding work.'**
  String get studentPortfolioEmptyMessage;

  /// Portfolio create button
  ///
  /// In en, this message translates to:
  /// **'Create portfolio'**
  String get studentPortfolioCreate;

  /// Portfolio edit title/tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit portfolio'**
  String get studentPortfolioEdit;

  /// Portfolio load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load portfolio'**
  String get studentPortfolioLoadFailed;

  /// Portfolio section
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get studentPortfolioSectionSummary;

  /// Portfolio section
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get studentPortfolioSectionContact;

  /// Portfolio section/tab
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get studentPortfolioSectionProjects;

  /// Portfolio section/tab
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get studentPortfolioSectionSkills;

  /// Portfolio section/tab
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get studentPortfolioSectionExperience;

  /// Portfolio section
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studentPortfolioSectionCourses;

  /// Portfolio section
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get studentPortfolioSectionCertificates;

  /// Portfolio updated date
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String studentPortfolioUpdatedAt(String date);

  /// Portfolio edit tab
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get studentPortfolioTabInfo;

  /// Portfolio field
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get studentPortfolioFieldHeadline;

  /// Portfolio field
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get studentPortfolioFieldSummary;

  /// Portfolio field
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get studentPortfolioFieldFullName;

  /// Portfolio field
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get studentPortfolioFieldEmail;

  /// Portfolio field
  ///
  /// In en, this message translates to:
  /// **'Links (one per line)'**
  String get studentPortfolioFieldLinks;

  /// Field error
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get studentPortfolioFieldRequired;

  /// Field error
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters'**
  String studentPortfolioFieldTooLong(String max);

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get studentPortfolioOptional;

  /// Portfolio add project
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get studentPortfolioAddProject;

  /// Portfolio edit project
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get studentPortfolioEditProject;

  /// Project field
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get studentPortfolioProjectTitle;

  /// Project field
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get studentPortfolioProjectRole;

  /// Project field
  ///
  /// In en, this message translates to:
  /// **'Tech stack (comma separated)'**
  String get studentPortfolioProjectTech;

  /// Project field
  ///
  /// In en, this message translates to:
  /// **'Highlights (one per line)'**
  String get studentPortfolioProjectHighlights;

  /// Skill field label
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get studentPortfolioAddSkill;

  /// Skill field hint
  ///
  /// In en, this message translates to:
  /// **'e.g. SQL'**
  String get studentPortfolioSkillHint;

  /// Add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get studentPortfolioAdd;

  /// Default skill group name saved in CV
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get studentPortfolioSkillsDefaultGroup;

  /// Portfolio add experience
  ///
  /// In en, this message translates to:
  /// **'Add experience'**
  String get studentPortfolioAddExperience;

  /// Portfolio edit experience
  ///
  /// In en, this message translates to:
  /// **'Edit experience'**
  String get studentPortfolioEditExperience;

  /// Experience field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get studentPortfolioExperienceTitle;

  /// Experience field
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get studentPortfolioExperienceDetail;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get studentPortfolioEmptyProjects;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'No skills yet'**
  String get studentPortfolioEmptySkills;

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'No experience yet'**
  String get studentPortfolioEmptyExperience;

  /// List limit
  ///
  /// In en, this message translates to:
  /// **'Limit of {max} reached'**
  String studentPortfolioLimitReached(String max);

  /// Row menu
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get studentPortfolioItemEdit;

  /// Row menu
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get studentPortfolioItemDelete;

  /// Saved toast
  ///
  /// In en, this message translates to:
  /// **'Portfolio saved'**
  String get studentPortfolioSaved;

  /// Save failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save portfolio'**
  String get studentPortfolioSaveFailed;

  /// Validation toast
  ///
  /// In en, this message translates to:
  /// **'Fill in headline, about and full name'**
  String get studentPortfolioFixErrors;

  /// Leave dialog title
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get studentPortfolioDiscardTitle;

  /// Leave dialog message
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes will be lost.'**
  String get studentPortfolioDiscardMessage;

  /// Leave dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get studentPortfolioDiscard;

  /// Leave dialog cancel
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get studentPortfolioKeepEditing;

  /// Assistant title
  ///
  /// In en, this message translates to:
  /// **'Portfolio assistant'**
  String get studentPortfolioAssistantTitle;

  /// Assistant tooltip
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get studentPortfolioAssistantOpen;

  /// Assistant empty title
  ///
  /// In en, this message translates to:
  /// **'Portfolio writing assistant'**
  String get studentPortfolioAssistantIntroTitle;

  /// Assistant empty text
  ///
  /// In en, this message translates to:
  /// **'Ask for help with your intro, projects and skills.'**
  String get studentPortfolioAssistantIntroText;

  /// Assistant quick prompt
  ///
  /// In en, this message translates to:
  /// **'Write my intro'**
  String get studentPortfolioAssistantPromptIntro;

  /// Assistant quick prompt
  ///
  /// In en, this message translates to:
  /// **'Describe my projects'**
  String get studentPortfolioAssistantPromptProjects;

  /// Assistant quick prompt
  ///
  /// In en, this message translates to:
  /// **'Suggest skills'**
  String get studentPortfolioAssistantPromptSkills;

  /// Assistant input hint
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant…'**
  String get studentPortfolioAssistantInputHint;

  /// Assistant send tooltip
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentPortfolioAssistantSend;

  /// Apply suggestion
  ///
  /// In en, this message translates to:
  /// **'Apply to draft'**
  String get studentPortfolioAssistantApply;

  /// Suggestion label
  ///
  /// In en, this message translates to:
  /// **'Suggested portfolio'**
  String get studentPortfolioAssistantSuggestion;

  /// Quota banner
  ///
  /// In en, this message translates to:
  /// **'{remaining}/{limit} requests left'**
  String studentPortfolioAssistantQuota(String remaining, String limit);

  /// Quota reset
  ///
  /// In en, this message translates to:
  /// **'Resets at {time}'**
  String studentPortfolioAssistantResetAt(String time);

  /// Quota exhausted
  ///
  /// In en, this message translates to:
  /// **'Out of requests'**
  String get studentPortfolioAssistantLimited;

  /// Quota exhausted until
  ///
  /// In en, this message translates to:
  /// **'Available again at {time}'**
  String studentPortfolioAssistantLimitedUntil(String time);

  /// AI unavailable
  ///
  /// In en, this message translates to:
  /// **'AI assistant is unavailable right now'**
  String get studentPortfolioAssistantUnavailable;

  /// Chat failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send, try again'**
  String get studentPortfolioAssistantFailed;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'Run limit reached. Try again in {seconds} s.'**
  String studentCodeErrRateLimitedWait(int seconds);

  /// No description provided for @studentCodeReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current code?'**
  String get studentCodeReplaceTitle;

  /// No description provided for @studentCodeReplaceMessage.
  ///
  /// In en, this message translates to:
  /// **'The code in the editor will be replaced by this submission.'**
  String get studentCodeReplaceMessage;

  /// No description provided for @studentCodeReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get studentCodeReplaceConfirm;

  /// Student code editor
  ///
  /// In en, this message translates to:
  /// **'This exercise no longer allows {language}.'**
  String studentCodeLanguageUnavailable(String language);

  /// studentPayRecheckIn
  ///
  /// In en, this message translates to:
  /// **'Check again in {time}'**
  String studentPayRecheckIn(String time);

  /// studentCoinGiftUncertain
  ///
  /// In en, this message translates to:
  /// **'Not sure the gift went through. Check your balance before sending again.'**
  String get studentCoinGiftUncertain;

  /// studentAiActionSentTo
  ///
  /// In en, this message translates to:
  /// **'Messaged {name}'**
  String studentAiActionSentTo(String name);

  /// studentAiActionSent
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get studentAiActionSent;

  /// studentAiActionSentToast
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get studentAiActionSentToast;

  /// studentAiActionSendFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Try again.'**
  String get studentAiActionSendFailed;

  /// studentAiActionDraftHint
  ///
  /// In en, this message translates to:
  /// **'Drafted by the assistant. You can edit it before sending.'**
  String get studentAiActionDraftHint;

  /// studentAiActionMessageLabel
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get studentAiActionMessageLabel;

  /// studentAiActionSendVia
  ///
  /// In en, this message translates to:
  /// **'Sent as a direct message to the teacher'**
  String get studentAiActionSendVia;

  /// studentAiActionSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentAiActionSend;

  /// studentAiActionSending
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get studentAiActionSending;

  /// studentAiActionOpenDenied
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this yet'**
  String get studentAiActionOpenDenied;

  /// studentAiActionOpenNotFound
  ///
  /// In en, this message translates to:
  /// **'This content is no longer available'**
  String get studentAiActionOpenNotFound;

  /// studentAiActionOpenFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open it. Try again.'**
  String get studentAiActionOpenFailed;

  /// teacherGradeLeftClass
  ///
  /// In en, this message translates to:
  /// **'Left class'**
  String get teacherGradeLeftClass;

  /// teacherCoursesEditOnWeb
  ///
  /// In en, this message translates to:
  /// **'Create and edit courses on the web.'**
  String get teacherCoursesEditOnWeb;

  /// Student/account: studentLessonPreviewFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the preview content.'**
  String get studentLessonPreviewFailed;

  /// Student/account: studentCheckoutVoucherMinNotMet
  ///
  /// In en, this message translates to:
  /// **'The order is below this code\'s minimum'**
  String get studentCheckoutVoucherMinNotMet;

  /// Student/account: studentCheckoutVoucherPaymentMethod
  ///
  /// In en, this message translates to:
  /// **'This code can\'t be used with this payment method'**
  String get studentCheckoutVoucherPaymentMethod;

  /// Student/account: studentCheckoutVoucherUserLimit
  ///
  /// In en, this message translates to:
  /// **'You\'ve used up this code'**
  String get studentCheckoutVoucherUserLimit;

  /// Student/account: studentCheckoutVoucherNotApplicable
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t apply to this order'**
  String get studentCheckoutVoucherNotApplicable;

  /// Student/account: studentCheckoutVoucherInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid discount code'**
  String get studentCheckoutVoucherInvalid;

  /// Student/account: studentCoinGiftSelf
  ///
  /// In en, this message translates to:
  /// **'You can\'t gift coins to yourself'**
  String get studentCoinGiftSelf;

  /// Student/account: studentCoinGiftInvalidAmount
  ///
  /// In en, this message translates to:
  /// **'The gift amount must be greater than 0'**
  String get studentCoinGiftInvalidAmount;

  /// Student/account: studentCoinGiftNotEnough
  ///
  /// In en, this message translates to:
  /// **'Not enough coins to gift'**
  String get studentCoinGiftNotEnough;

  /// Student/account: studentCoinGiftReceiverNotFound
  ///
  /// In en, this message translates to:
  /// **'Recipient not found or the account is locked'**
  String get studentCoinGiftReceiverNotFound;

  /// Student/account: studentQuizAttemptsLeft
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt left} other{{count} attempts left}}'**
  String studentQuizAttemptsLeft(int count);

  /// Student/account: studentQuizAttemptsUnlimited
  ///
  /// In en, this message translates to:
  /// **'Unlimited attempts'**
  String get studentQuizAttemptsUnlimited;

  /// Student/account: accountDeleteOtpHint
  ///
  /// In en, this message translates to:
  /// **'This Google/Facebook account has no password. Send a confirmation code to your email, then enter the 6 digits.'**
  String get accountDeleteOtpHint;

  /// Student/account: accountDeleteOtpSend
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get accountDeleteOtpSend;

  /// Student/account: accountDeleteOtpResend
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get accountDeleteOtpResend;

  /// Student/account: accountDeleteOtpSent
  ///
  /// In en, this message translates to:
  /// **'Code sent to your email, valid for {minutes} min.'**
  String accountDeleteOtpSent(int minutes);

  /// Student/account: accountDeleteOtpLabel
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get accountDeleteOtpLabel;

  /// Student/account: accountDeleteOtpInvalid
  ///
  /// In en, this message translates to:
  /// **'Incorrect code'**
  String get accountDeleteOtpInvalid;

  /// Student/account: accountDeleteOtpExpired
  ///
  /// In en, this message translates to:
  /// **'The code expired or was not sent. Get a new code.'**
  String get accountDeleteOtpExpired;

  /// Student/account: accountDeleteOtpTooManyAttempts
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Get a new code.'**
  String get accountDeleteOtpTooManyAttempts;

  /// Student/account: accountDeleteOtpRateLimited
  ///
  /// In en, this message translates to:
  /// **'You requested too many codes. Try again in a few minutes.'**
  String get accountDeleteOtpRateLimited;

  /// Student/account: accountDeleteOtpUnavailable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the code. Please try again later.'**
  String get accountDeleteOtpUnavailable;

  /// Student/account: accountDeleteUsePassword
  ///
  /// In en, this message translates to:
  /// **'This account has a password: confirm with your password.'**
  String get accountDeleteUsePassword;

  /// Student/account: accountDeleteUseOtp
  ///
  /// In en, this message translates to:
  /// **'This account has no password: confirm with the code sent to your email.'**
  String get accountDeleteUseOtp;

  /// teacherReminderGroupBeforeStart
  ///
  /// In en, this message translates to:
  /// **'Remind before start time'**
  String get teacherReminderGroupBeforeStart;

  /// teacherReminderGroupNotSent
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get teacherReminderGroupNotSent;

  /// teacherReminderNotSentHint
  ///
  /// In en, this message translates to:
  /// **'Settings are saved, but the system doesn\'t send this reminder yet'**
  String get teacherReminderNotSentHint;

  /// teacherReminderOff
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get teacherReminderOff;

  /// teacherReminderBeforeList
  ///
  /// In en, this message translates to:
  /// **'{offsets} before'**
  String teacherReminderBeforeList(String offsets);

  /// teacherReminderOffsetMinutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String teacherReminderOffsetMinutes(int count);

  /// teacherReminderOffsetHours
  ///
  /// In en, this message translates to:
  /// **'{count} hr'**
  String teacherReminderOffsetHours(int count);

  /// teacherReminderOffsetDays
  ///
  /// In en, this message translates to:
  /// **'{count} day'**
  String teacherReminderOffsetDays(int count);

  /// teacherReminderSheetClass
  ///
  /// In en, this message translates to:
  /// **'Class session reminders'**
  String get teacherReminderSheetClass;

  /// teacherReminderSheetLivestream
  ///
  /// In en, this message translates to:
  /// **'Livestream reminders'**
  String get teacherReminderSheetLivestream;

  /// teacherReminderSheetHint
  ///
  /// In en, this message translates to:
  /// **'Choose one or more times'**
  String get teacherReminderSheetHint;

  /// teacherReminderSave
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get teacherReminderSave;

  /// teacherReminderSaveFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save, previous settings restored'**
  String get teacherReminderSaveFailed;

  /// teacherReminderFooter
  ///
  /// In en, this message translates to:
  /// **'Reminders appear in the app\'s notification inbox. New times take effect in about 1 minute.'**
  String get teacherReminderFooter;

  /// studentAbsenceTitle
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get studentAbsenceTitle;

  /// studentAbsenceAccountHint
  ///
  /// In en, this message translates to:
  /// **'Requests sent by you or your parents'**
  String get studentAbsenceAccountHint;

  /// studentAbsenceRequestAction
  ///
  /// In en, this message translates to:
  /// **'Request absence'**
  String get studentAbsenceRequestAction;

  /// studentAbsenceSection
  ///
  /// In en, this message translates to:
  /// **'Absence request'**
  String get studentAbsenceSection;

  /// studentAbsenceRowTitle
  ///
  /// In en, this message translates to:
  /// **'Absence request'**
  String get studentAbsenceRowTitle;

  /// studentAbsenceSessionLabel
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get studentAbsenceSessionLabel;

  /// studentAbsenceTimeLabel
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get studentAbsenceTimeLabel;

  /// studentAbsenceReasonLabel
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get studentAbsenceReasonLabel;

  /// studentAbsenceReasonHint
  ///
  /// In en, this message translates to:
  /// **'E.g. I have a fever and can\'t attend this session'**
  String get studentAbsenceReasonHint;

  /// studentAbsenceReasonRequired
  ///
  /// In en, this message translates to:
  /// **'Enter a reason'**
  String get studentAbsenceReasonRequired;

  /// studentAbsenceReasonTooLong
  ///
  /// In en, this message translates to:
  /// **'Reason can be at most {max} characters'**
  String studentAbsenceReasonTooLong(int max);

  /// studentAbsenceParentNotified
  ///
  /// In en, this message translates to:
  /// **'Linked parents will be notified about this request.'**
  String get studentAbsenceParentNotified;

  /// studentAbsenceSubmit
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get studentAbsenceSubmit;

  /// studentAbsenceSubmitAnyway
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get studentAbsenceSubmitAnyway;

  /// studentAbsenceCreatedNotice
  ///
  /// In en, this message translates to:
  /// **'Request sent, waiting for the teacher to review'**
  String get studentAbsenceCreatedNotice;

  /// studentAbsenceFiledByParent
  ///
  /// In en, this message translates to:
  /// **'Sent by parent'**
  String get studentAbsenceFiledByParent;

  /// studentAbsenceDetailTitle
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get studentAbsenceDetailTitle;

  /// studentAbsenceRequesterLabel
  ///
  /// In en, this message translates to:
  /// **'Sent by'**
  String get studentAbsenceRequesterLabel;

  /// studentAbsenceRequesterSelf
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get studentAbsenceRequesterSelf;

  /// studentAbsenceRequesterParent
  ///
  /// In en, this message translates to:
  /// **'Parent ({name})'**
  String studentAbsenceRequesterParent(String name);

  /// studentAbsenceStatusLabel
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get studentAbsenceStatusLabel;

  /// studentAbsenceReviewNoteLabel
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s note'**
  String get studentAbsenceReviewNoteLabel;

  /// studentAbsenceParentOnlyCancel
  ///
  /// In en, this message translates to:
  /// **'This request was sent by your parent. Only they can cancel it.'**
  String get studentAbsenceParentOnlyCancel;

  /// studentAbsenceCancelConfirmBody
  ///
  /// In en, this message translates to:
  /// **'{session}. The teacher will no longer see this request.'**
  String studentAbsenceCancelConfirmBody(String session);

  /// studentAbsenceEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get studentAbsenceEmptyTitle;

  /// studentAbsenceEmptyBody
  ///
  /// In en, this message translates to:
  /// **'To skip a session, open it in your schedule and tap \"Request absence\".'**
  String get studentAbsenceEmptyBody;

  /// studentAbsenceErrorNotRequester
  ///
  /// In en, this message translates to:
  /// **'This request was sent by your parent, only they can cancel it.'**
  String get studentAbsenceErrorNotRequester;

  /// studentAbsenceErrorConfirmRequired
  ///
  /// In en, this message translates to:
  /// **'Your absence numbers just changed. Review the warning, then tap \"Send anyway\".'**
  String get studentAbsenceErrorConfirmRequired;

  /// studentAbsenceErrorNotStudent
  ///
  /// In en, this message translates to:
  /// **'This feature is only for students.'**
  String get studentAbsenceErrorNotStudent;

  /// studentAbsenceErrorDuplicate
  ///
  /// In en, this message translates to:
  /// **'You already have a pending request for this session.'**
  String get studentAbsenceErrorDuplicate;

  /// studentAbsenceErrorSessionNotFound
  ///
  /// In en, this message translates to:
  /// **'This session isn\'t in any of your classes.'**
  String get studentAbsenceErrorSessionNotFound;

  /// absenceWarningTitleSelf
  ///
  /// In en, this message translates to:
  /// **'You\'ve missed quite a few sessions'**
  String get absenceWarningTitleSelf;

  /// absenceWarningTitleChild
  ///
  /// In en, this message translates to:
  /// **'{name} has missed quite a few sessions'**
  String absenceWarningTitleChild(String name);

  /// absenceWarningTitleChildGeneric
  ///
  /// In en, this message translates to:
  /// **'Your child has missed quite a few sessions'**
  String get absenceWarningTitleChildGeneric;

  /// absenceWarningMonthly
  ///
  /// In en, this message translates to:
  /// **'Month {month}: this will be absence number {count}'**
  String absenceWarningMonthly(int month, int count);

  /// absenceWarningClassRate
  ///
  /// In en, this message translates to:
  /// **'This class: {absences}/{sessions} sessions missed ({percent}%)'**
  String absenceWarningClassRate(int absences, int sessions, int percent);

  /// absenceWarningConsecutive
  ///
  /// In en, this message translates to:
  /// **'This class: {count} absences in a row'**
  String absenceWarningConsecutive(int count);

  /// absenceWarningFooter
  ///
  /// In en, this message translates to:
  /// **'You can still send it; the teacher will see these numbers.'**
  String get absenceWarningFooter;

  /// teacherStartNowAction
  ///
  /// In en, this message translates to:
  /// **'Teach now'**
  String get teacherStartNowAction;

  /// teacherStartNowOpenRoom
  ///
  /// In en, this message translates to:
  /// **'Join open room'**
  String get teacherStartNowOpenRoom;

  /// teacherStartNowSubtitle
  ///
  /// In en, this message translates to:
  /// **'Create a session that starts now and open the class live room.'**
  String get teacherStartNowSubtitle;

  /// teacherStartNowDuration
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get teacherStartNowDuration;

  /// teacherStartNowMinutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String teacherStartNowMinutes(int count);

  /// teacherStartNowHours
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String teacherStartNowHours(int count);

  /// teacherStartNowTopic
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get teacherStartNowTopic;

  /// teacherStartNowWindow
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end} today. Students are notified when the room opens.'**
  String teacherStartNowWindow(String start, String end);

  /// teacherStartNowSubmit
  ///
  /// In en, this message translates to:
  /// **'Start and join room'**
  String get teacherStartNowSubmit;

  /// teacherStartNowRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get teacherStartNowRetry;

  /// teacherStartNowOverlapTitle
  ///
  /// In en, this message translates to:
  /// **'Schedule conflict'**
  String get teacherStartNowOverlapTitle;

  /// teacherStartNowRoomNotOpenTitle
  ///
  /// In en, this message translates to:
  /// **'Room not open yet'**
  String get teacherStartNowRoomNotOpenTitle;

  /// teacherStartNowRoomNotOpen
  ///
  /// In en, this message translates to:
  /// **'The session was created. Try again in a few seconds.'**
  String get teacherStartNowRoomNotOpen;

  /// teacherStartNowTooLate
  ///
  /// In en, this message translates to:
  /// **'It is too close to midnight to start a session now. Schedule it for tomorrow.'**
  String get teacherStartNowTooLate;

  /// teacherStartNowClassNotActive
  ///
  /// In en, this message translates to:
  /// **'This class is not active yet, so the room cannot be opened.'**
  String get teacherStartNowClassNotActive;

  /// teacherStartNowNoTeacher
  ///
  /// In en, this message translates to:
  /// **'This class has no teacher yet, so the room cannot be opened. Assign a teacher to the class.'**
  String get teacherStartNowNoTeacher;

  /// teacherTodoTitle
  ///
  /// In en, this message translates to:
  /// **'Assignment to-do'**
  String get teacherTodoTitle;

  /// teacherTodoScopeMe
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get teacherTodoScopeMe;

  /// teacherTodoScopeOrg
  ///
  /// In en, this message translates to:
  /// **'Whole organization'**
  String get teacherTodoScopeOrg;

  /// teacherTodoExtensions
  ///
  /// In en, this message translates to:
  /// **'Extension requests'**
  String get teacherTodoExtensions;

  /// teacherTodoAwaiting
  ///
  /// In en, this message translates to:
  /// **'Awaiting finalization'**
  String get teacherTodoAwaiting;

  /// teacherTodoOverdue
  ///
  /// In en, this message translates to:
  /// **'Overdue with missing work'**
  String get teacherTodoOverdue;

  /// teacherTodoDueSoon
  ///
  /// In en, this message translates to:
  /// **'Due within 48 hours'**
  String get teacherTodoDueSoon;

  /// teacherTodoStuck
  ///
  /// In en, this message translates to:
  /// **'Stuck or failed grading'**
  String get teacherTodoStuck;

  /// teacherTodoUnpublished
  ///
  /// In en, this message translates to:
  /// **'Drafts and scheduled'**
  String get teacherTodoUnpublished;

  /// teacherTodoMore
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String teacherTodoMore(int count);

  /// teacherTodoEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Nothing left to do'**
  String get teacherTodoEmptyTitle;

  /// teacherTodoEmptyText
  ///
  /// In en, this message translates to:
  /// **'Assignments in your classes are graded, finalized and on schedule.'**
  String get teacherTodoEmptyText;

  /// teacherTodoExtensionTitle
  ///
  /// In en, this message translates to:
  /// **'{name} asks until {date}'**
  String teacherTodoExtensionTitle(String name, String date);

  /// teacherTodoAwaitingSub
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting finalization'**
  String teacherTodoAwaitingSub(int count);

  /// teacherTodoManualSub
  ///
  /// In en, this message translates to:
  /// **'{count} need manual grading'**
  String teacherTodoManualSub(int count);

  /// teacherTodoDue
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String teacherTodoDue(String date);

  /// teacherTodoMissingSub
  ///
  /// In en, this message translates to:
  /// **'{count} not submitted'**
  String teacherTodoMissingSub(int count);

  /// teacherTodoSubmittedSub
  ///
  /// In en, this message translates to:
  /// **'{submitted}/{total} submitted'**
  String teacherTodoSubmittedSub(int submitted, int total);

  /// teacherTodoStuckSub
  ///
  /// In en, this message translates to:
  /// **'{count} pending too long'**
  String teacherTodoStuckSub(int count);

  /// teacherTodoJudgeErrorSub
  ///
  /// In en, this message translates to:
  /// **'{count} grading errors'**
  String teacherTodoJudgeErrorSub(int count);

  /// teacherTodoDraft
  ///
  /// In en, this message translates to:
  /// **'draft, not published'**
  String get teacherTodoDraft;

  /// teacherTodoScheduled
  ///
  /// In en, this message translates to:
  /// **'scheduled for {date}'**
  String teacherTodoScheduled(String date);

  /// teacherTodoActionView
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get teacherTodoActionView;

  /// teacherTodoActionFinalize
  ///
  /// In en, this message translates to:
  /// **'Finalize'**
  String get teacherTodoActionFinalize;

  /// teacherTodoActionHandle
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get teacherTodoActionHandle;

  /// teacherTodoActionRemind
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get teacherTodoActionRemind;

  /// teacherTodoActionRegrade
  ///
  /// In en, this message translates to:
  /// **'Regrade'**
  String get teacherTodoActionRegrade;

  /// teacherTodoExtSheetTitle
  ///
  /// In en, this message translates to:
  /// **'Extension request'**
  String get teacherTodoExtSheetTitle;

  /// teacherTodoExtSheetMessage
  ///
  /// In en, this message translates to:
  /// **'{name} asks to extend {assignment} until {date}.'**
  String teacherTodoExtSheetMessage(
    String name,
    String assignment,
    String date,
  );

  /// teacherTodoExtReason
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String teacherTodoExtReason(String reason);

  /// teacherTodoExtNote
  ///
  /// In en, this message translates to:
  /// **'Note to the student (optional)'**
  String get teacherTodoExtNote;

  /// teacherTodoExtApprove
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get teacherTodoExtApprove;

  /// teacherTodoExtReject
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get teacherTodoExtReject;

  /// teacherTodoExtApproved
  ///
  /// In en, this message translates to:
  /// **'Extension approved'**
  String get teacherTodoExtApproved;

  /// teacherTodoExtRejected
  ///
  /// In en, this message translates to:
  /// **'Extension rejected'**
  String get teacherTodoExtRejected;

  /// teacherTodoFinalizeTitle
  ///
  /// In en, this message translates to:
  /// **'Finalize grades'**
  String get teacherTodoFinalizeTitle;

  /// teacherTodoFinalizeModeAccepted
  ///
  /// In en, this message translates to:
  /// **'Fully passed'**
  String get teacherTodoFinalizeModeAccepted;

  /// teacherTodoFinalizeModeAuto
  ///
  /// In en, this message translates to:
  /// **'All auto-graded'**
  String get teacherTodoFinalizeModeAuto;

  /// teacherTodoFinalizePreview
  ///
  /// In en, this message translates to:
  /// **'{count} students will be finalized'**
  String teacherTodoFinalizePreview(int count);

  /// teacherTodoFinalizeKept
  ///
  /// In en, this message translates to:
  /// **'{count} keep the manually entered grade'**
  String teacherTodoFinalizeKept(int count);

  /// teacherTodoFinalizeSkipped
  ///
  /// In en, this message translates to:
  /// **'{count} skipped (manual grading, not graded yet, not passed or already final)'**
  String teacherTodoFinalizeSkipped(int count);

  /// teacherTodoFinalizeNone
  ///
  /// In en, this message translates to:
  /// **'Nothing can be finalized in this mode.'**
  String get teacherTodoFinalizeNone;

  /// teacherTodoFinalizeConfirm
  ///
  /// In en, this message translates to:
  /// **'Finalize'**
  String get teacherTodoFinalizeConfirm;

  /// teacherTodoFinalizeDone
  ///
  /// In en, this message translates to:
  /// **'Finalized grades for {count} students'**
  String teacherTodoFinalizeDone(int count);

  /// teacherTodoRemindDone
  ///
  /// In en, this message translates to:
  /// **'Reminded {count} students'**
  String teacherTodoRemindDone(int count);

  /// teacherTodoRemindSkipped
  ///
  /// In en, this message translates to:
  /// **'{count} skipped, reminded recently'**
  String teacherTodoRemindSkipped(int count);

  /// teacherTodoRegradeDone
  ///
  /// In en, this message translates to:
  /// **'Queued {count} submissions for regrading.'**
  String teacherTodoRegradeDone(int count);

  /// teacherTodoRegradeQueued
  ///
  /// In en, this message translates to:
  /// **'Grading will run in a few minutes.'**
  String get teacherTodoRegradeQueued;

  /// teacherTodoRegradeFinalized
  ///
  /// In en, this message translates to:
  /// **'{count} finalized grades will not change; review them.'**
  String teacherTodoRegradeFinalized(int count);

  /// teacherTodoSumExtensions
  ///
  /// In en, this message translates to:
  /// **'{count} extension requests'**
  String teacherTodoSumExtensions(int count);

  /// teacherTodoSumOverdue
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String teacherTodoSumOverdue(int count);

  /// teacherTodoSumAwaiting
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting finalization'**
  String teacherTodoSumAwaiting(int count);

  /// teacherTodoSumStuck
  ///
  /// In en, this message translates to:
  /// **'{count} stuck grading'**
  String teacherTodoSumStuck(int count);

  /// parentLinkDobLabel
  ///
  /// In en, this message translates to:
  /// **'Child\'s date of birth'**
  String get parentLinkDobLabel;

  /// parentLinkDobHint
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a date'**
  String get parentLinkDobHint;

  /// parentLinkDobHelper
  ///
  /// In en, this message translates to:
  /// **'Replaces the date on your child\'s profile when they accept. Children under 18 can\'t turn off your access or unlink on their own.'**
  String get parentLinkDobHelper;

  /// parentLinkDobRequired
  ///
  /// In en, this message translates to:
  /// **'Please choose your child\'s date of birth.'**
  String get parentLinkDobRequired;

  /// parentLinkResendNeedsDob
  ///
  /// In en, this message translates to:
  /// **'This old request has no date of birth. Send a new request with your child\'s date of birth.'**
  String get parentLinkResendNeedsDob;

  /// studentFamilyRequestDob
  ///
  /// In en, this message translates to:
  /// **'Date of birth your parent entered: {date}. Accepting replaces the date on your profile; if it\'s wrong, decline.'**
  String studentFamilyRequestDob(String date);

  /// studentFamilyManagedByParent
  ///
  /// In en, this message translates to:
  /// **'You\'re under 18, so only your parent can unlink.'**
  String get studentFamilyManagedByParent;

  /// studentFamilyErrorMinorCannotUnlink
  ///
  /// In en, this message translates to:
  /// **'You\'re under 18, so you can\'t unlink yourself. Talk to your parent so they can unlink.'**
  String get studentFamilyErrorMinorCannotUnlink;

  /// studentFamilyErrorMinorPermissionsLocked
  ///
  /// In en, this message translates to:
  /// **'You\'re under 18, so you can\'t turn off your parent\'s access.'**
  String get studentFamilyErrorMinorPermissionsLocked;

  /// studentFamilyErrorInvalidStudentDob
  ///
  /// In en, this message translates to:
  /// **'Invalid date of birth: your child must be 3 to 30 years old.'**
  String get studentFamilyErrorInvalidStudentDob;

  /// profileDobLockedHelper
  ///
  /// In en, this message translates to:
  /// **'You\'re linked with a parent, so you can\'t change your date of birth. If it\'s wrong, ask your parent or an admin.'**
  String get profileDobLockedHelper;

  /// studentLearningStreakDaysInRow
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get studentLearningStreakDaysInRow;

  /// studentLearningStreakLongest
  ///
  /// In en, this message translates to:
  /// **'Longest {count}'**
  String studentLearningStreakLongest(int count);

  /// studentLearningStreakSemantics
  ///
  /// In en, this message translates to:
  /// **'{current} days in a row, longest {longest}'**
  String studentLearningStreakSemantics(int current, int longest);

  /// studentLearningStreakToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get studentLearningStreakToday;

  /// studentLearningStreakWeekdayPattern
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get studentLearningStreakWeekdayPattern;

  /// studentLearningStreakDayActive
  ///
  /// In en, this message translates to:
  /// **'{day}: studied'**
  String studentLearningStreakDayActive(String day);

  /// studentLearningStreakDayInactive
  ///
  /// In en, this message translates to:
  /// **'{day}: not studied'**
  String studentLearningStreakDayInactive(String day);

  /// studentLearningStreakWhatCounts
  ///
  /// In en, this message translates to:
  /// **'What counts as a study day?'**
  String get studentLearningStreakWhatCounts;

  /// studentLearningStreakWhatCountsBody
  ///
  /// In en, this message translates to:
  /// **'Any of these: {activities}. One is enough for the day.'**
  String studentLearningStreakWhatCountsBody(String activities);

  /// studentLearningStreakActivityLesson
  ///
  /// In en, this message translates to:
  /// **'work on a lesson or watch its video'**
  String get studentLearningStreakActivityLesson;

  /// studentLearningStreakActivitySession
  ///
  /// In en, this message translates to:
  /// **'open the lesson player'**
  String get studentLearningStreakActivitySession;

  /// studentLearningStreakActivitySubmission
  ///
  /// In en, this message translates to:
  /// **'submit an assignment'**
  String get studentLearningStreakActivitySubmission;

  /// studentLearningStreakActivityLive
  ///
  /// In en, this message translates to:
  /// **'join a live session'**
  String get studentLearningStreakActivityLive;

  /// studentLearningStreakActivityAttendance
  ///
  /// In en, this message translates to:
  /// **'attend a class session'**
  String get studentLearningStreakActivityAttendance;

  /// studentLearningStreakAtRiskTitle
  ///
  /// In en, this message translates to:
  /// **'You haven\'t studied today'**
  String get studentLearningStreakAtRiskTitle;

  /// studentLearningStreakAtRiskBody
  ///
  /// In en, this message translates to:
  /// **'Do any one activity before midnight to keep your {count, plural, =1{1-day} other{{count}-day}} streak.'**
  String studentLearningStreakAtRiskBody(int count);

  /// studentLearningStreakGentle
  ///
  /// In en, this message translates to:
  /// **'You\'ve been away for {count, plural, =1{1 day} other{{count} days}}. A short lesson today starts a new streak.'**
  String studentLearningStreakGentle(int count);

  /// studentLearningStreakStrongTitle
  ///
  /// In en, this message translates to:
  /// **'Long time no see'**
  String get studentLearningStreakStrongTitle;

  /// studentLearningStreakStrongBody
  ///
  /// In en, this message translates to:
  /// **'It\'s been {count, plural, =1{1 day} other{{count} days}} since you last studied. Pick up where you left off, 10 minutes is enough.'**
  String studentLearningStreakStrongBody(int count);

  /// studentLearningStreakStudyNow
  ///
  /// In en, this message translates to:
  /// **'Study now'**
  String get studentLearningStreakStudyNow;

  /// studentLearningStreakHomeAtRiskTitle
  ///
  /// In en, this message translates to:
  /// **'Your {count, plural, =1{1-day} other{{count}-day}} streak is about to break'**
  String studentLearningStreakHomeAtRiskTitle(int count);

  /// studentLearningStreakHomeAtRiskSubtitle
  ///
  /// In en, this message translates to:
  /// **'Study one lesson before midnight to keep it'**
  String get studentLearningStreakHomeAtRiskSubtitle;

  /// Student/quiz history: studentQuizHistoryTitle
  ///
  /// In en, this message translates to:
  /// **'Quiz history'**
  String get studentQuizHistoryTitle;

  /// Student/quiz history: studentQuizHistoryAccountHint
  ///
  /// In en, this message translates to:
  /// **'Scores and results of your quiz attempts'**
  String get studentQuizHistoryAccountHint;

  /// Student/quiz history: studentQuizHistoryFilterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentQuizHistoryFilterAll;

  /// Student/quiz history: studentQuizHistoryFilterOfficial
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get studentQuizHistoryFilterOfficial;

  /// Student/quiz history: studentQuizHistoryFilterPractice
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get studentQuizHistoryFilterPractice;

  /// Student/quiz history: studentQuizHistoryPassed
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studentQuizHistoryPassed;

  /// Student/quiz history: studentQuizHistoryFailed
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get studentQuizHistoryFailed;

  /// Student/quiz history: studentQuizHistoryInProgress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentQuizHistoryInProgress;

  /// Student/quiz history: studentQuizHistoryStandalone
  ///
  /// In en, this message translates to:
  /// **'Standalone quiz'**
  String get studentQuizHistoryStandalone;

  /// Student/quiz history: studentQuizHistoryToday
  ///
  /// In en, this message translates to:
  /// **'today {time}'**
  String studentQuizHistoryToday(String time);

  /// Student/quiz history: studentQuizHistoryMinutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String studentQuizHistoryMinutes(int minutes);

  /// Student/quiz history: studentQuizHistorySeconds
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String studentQuizHistorySeconds(int seconds);

  /// Student/quiz history: studentQuizHistoryEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet'**
  String get studentQuizHistoryEmptyTitle;

  /// Student/quiz history: studentQuizHistoryEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Quizzes in your lessons will show up here after you take them.'**
  String get studentQuizHistoryEmptyBody;

  /// Student/quiz history: studentQuizHistoryEmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No attempts match this filter yet.'**
  String get studentQuizHistoryEmptyFiltered;

  /// Student/quiz history: studentQuizHistoryErrorTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your history'**
  String get studentQuizHistoryErrorTitle;

  /// Student/quiz history: studentQuizHistoryErrorBody
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get studentQuizHistoryErrorBody;

  /// Student/quiz history: studentQuizHistoryRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get studentQuizHistoryRetry;

  /// Student/quiz history: studentQuizHistoryLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentQuizHistoryLoadMore;

  /// Student/quiz history: studentQuizHistoryLoadMoreFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more. Tap to retry'**
  String get studentQuizHistoryLoadMoreFailed;

  /// studentLearningStreakFreezeScope
  ///
  /// In en, this message translates to:
  /// **'Streak freezes apply to your coin-reward streak (currently {count} days), not to the learning streak above.'**
  String studentLearningStreakFreezeScope(int count);

  /// parentAiTitle
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get parentAiTitle;

  /// parentAiOpen
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant'**
  String get parentAiOpen;

  /// parentAiEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Ask about {name}\'s learning'**
  String parentAiEmptyTitle(String name);

  /// parentAiEmptyBody
  ///
  /// In en, this message translates to:
  /// **'The assistant only sees what your child allows you to view: schedule, scores, attendance, homework, tuition.'**
  String get parentAiEmptyBody;

  /// parentAiSuggestWeek
  ///
  /// In en, this message translates to:
  /// **'How is my child doing this week?'**
  String get parentAiSuggestWeek;

  /// parentAiSuggestHomework
  ///
  /// In en, this message translates to:
  /// **'Any homework not submitted yet?'**
  String get parentAiSuggestHomework;

  /// parentAiSuggestFeedback
  ///
  /// In en, this message translates to:
  /// **'What did the teacher say about the latest session?'**
  String get parentAiSuggestFeedback;

  /// parentAiSuggestTuition
  ///
  /// In en, this message translates to:
  /// **'Any tuition due this month?'**
  String get parentAiSuggestTuition;

  /// parentAiAskingAbout
  ///
  /// In en, this message translates to:
  /// **'Asking about {name}'**
  String parentAiAskingAbout(String name);

  /// parentAiChangeChild
  ///
  /// In en, this message translates to:
  /// **'Change child'**
  String get parentAiChangeChild;

  /// parentAiInputHint
  ///
  /// In en, this message translates to:
  /// **'Ask about your child\'s learning…'**
  String get parentAiInputHint;

  /// parentAiThinking
  ///
  /// In en, this message translates to:
  /// **'Checking {name}\'s scores and homework…'**
  String parentAiThinking(String name);

  /// parentAiPickChildTitle
  ///
  /// In en, this message translates to:
  /// **'Which child?'**
  String get parentAiPickChildTitle;

  /// parentAiPickChildSubtitle
  ///
  /// In en, this message translates to:
  /// **'Switching child starts a new conversation.'**
  String get parentAiPickChildSubtitle;

  /// parentAiPickChildConfirm
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get parentAiPickChildConfirm;

  /// parentAiEntryTitle
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant about {name}'**
  String parentAiEntryTitle(String name);

  /// parentAiEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Weekly summary, missing homework, feedback, tuition'**
  String get parentAiEntrySubtitle;

  /// parentAiActionSentNote
  ///
  /// In en, this message translates to:
  /// **'Note sent'**
  String get parentAiActionSentNote;

  /// parentAiActionSentEvent
  ///
  /// In en, this message translates to:
  /// **'Added to calendar'**
  String get parentAiActionSentEvent;

  /// parentAiActionNoteToast
  ///
  /// In en, this message translates to:
  /// **'Note sent to the teacher'**
  String get parentAiActionNoteToast;

  /// parentAiActionEventToast
  ///
  /// In en, this message translates to:
  /// **'Added to your calendar'**
  String get parentAiActionEventToast;

  /// parentAiActionContentLabel
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get parentAiActionContentLabel;

  /// parentAiActionSendToChild
  ///
  /// In en, this message translates to:
  /// **'Sent as a message to your child'**
  String get parentAiActionSendToChild;

  /// parentAiActionSendToTeacher
  ///
  /// In en, this message translates to:
  /// **'Sent as a message to the teacher'**
  String get parentAiActionSendToTeacher;

  /// parentAiActionNoteTitle
  ///
  /// In en, this message translates to:
  /// **'Note for the teacher'**
  String get parentAiActionNoteTitle;

  /// parentAiActionNoteMax
  ///
  /// In en, this message translates to:
  /// **'Up to {max} characters'**
  String parentAiActionNoteMax(int max);

  /// parentAiActionEventTitle
  ///
  /// In en, this message translates to:
  /// **'Add to personal calendar'**
  String get parentAiActionEventTitle;

  /// parentAiActionEventSubtitle
  ///
  /// In en, this message translates to:
  /// **'Only you can see this event.'**
  String get parentAiActionEventSubtitle;

  /// parentAiActionEventName
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get parentAiActionEventName;

  /// parentAiActionEventDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get parentAiActionEventDate;

  /// parentAiActionEventFrom
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get parentAiActionEventFrom;

  /// parentAiActionEventTo
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get parentAiActionEventTo;

  /// parentAiActionEventNote
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get parentAiActionEventNote;

  /// parentAiActionEventAdd
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get parentAiActionEventAdd;

  /// parentAiActionEventInvalidTime
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time'**
  String get parentAiActionEventInvalidTime;

  /// parentAiActionDenied
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this'**
  String get parentAiActionDenied;

  /// parentAiActionProgressRevoked
  ///
  /// In en, this message translates to:
  /// **'Your child has turned off progress sharing'**
  String get parentAiActionProgressRevoked;

  /// teacherLeaveTabReview
  ///
  /// In en, this message translates to:
  /// **'To review ({count})'**
  String teacherLeaveTabReview(int count);

  /// teacherLeaveTabMine
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get teacherLeaveTabMine;

  /// teacherLeaveReviewEmpty
  ///
  /// In en, this message translates to:
  /// **'No requests to review'**
  String get teacherLeaveReviewEmpty;

  /// teacherLeaveReviewUnknownTeacher
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacherLeaveReviewUnknownTeacher;

  /// teacherLeaveReviewSubstituteShort
  ///
  /// In en, this message translates to:
  /// **'substitute: {name}'**
  String teacherLeaveReviewSubstituteShort(String name);

  /// teacherLeaveReviewYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get teacherLeaveReviewYou;

  /// teacherLeaveReviewNoSubstitute
  ///
  /// In en, this message translates to:
  /// **'No substitute'**
  String get teacherLeaveReviewNoSubstitute;

  /// teacherLeaveReviewProposedSub
  ///
  /// In en, this message translates to:
  /// **'Suggested by the requester'**
  String get teacherLeaveReviewProposedSub;

  /// teacherLeaveReviewProposed
  ///
  /// In en, this message translates to:
  /// **'Suggested substitute'**
  String get teacherLeaveReviewProposed;

  /// teacherLeaveReviewSubstituteTitle
  ///
  /// In en, this message translates to:
  /// **'Substitute'**
  String get teacherLeaveReviewSubstituteTitle;

  /// teacherLeaveReviewSentAt
  ///
  /// In en, this message translates to:
  /// **'Sent at'**
  String get teacherLeaveReviewSentAt;

  /// teacherLeaveReviewApprove
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get teacherLeaveReviewApprove;

  /// teacherLeaveReviewApproveTitle
  ///
  /// In en, this message translates to:
  /// **'Approve this leave request?'**
  String get teacherLeaveReviewApproveTitle;

  /// teacherLeaveReviewApproveWith
  ///
  /// In en, this message translates to:
  /// **'Substitute: {name}'**
  String teacherLeaveReviewApproveWith(String name);

  /// teacherLeaveReviewApproveWithout
  ///
  /// In en, this message translates to:
  /// **'No substitute; the session stays with the class\'s other teachers.'**
  String get teacherLeaveReviewApproveWithout;

  /// teacherLeaveReviewNoteOptional
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get teacherLeaveReviewNoteOptional;

  /// teacherLeaveReviewApproved
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get teacherLeaveReviewApproved;

  /// teacherLeaveReviewReject
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get teacherLeaveReviewReject;

  /// teacherLeaveReviewRejectTitle
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get teacherLeaveReviewRejectTitle;

  /// teacherLeaveReviewRejectSub
  ///
  /// In en, this message translates to:
  /// **'The teacher will see this note'**
  String get teacherLeaveReviewRejectSub;

  /// teacherLeaveReviewRejectNote
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get teacherLeaveReviewRejectNote;

  /// teacherLeaveReviewRejectNoteRequired
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for rejecting'**
  String get teacherLeaveReviewRejectNoteRequired;

  /// teacherLeaveReviewRejected
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get teacherLeaveReviewRejected;

  /// teacherLeaveReviewNoteTitle
  ///
  /// In en, this message translates to:
  /// **'Reviewer note'**
  String get teacherLeaveReviewNoteTitle;

  /// teacherLeaveReviewSelf
  ///
  /// In en, this message translates to:
  /// **'You can\'t review your own leave request.'**
  String get teacherLeaveReviewSelf;

  /// teacherLeaveReviewErrForbidden
  ///
  /// In en, this message translates to:
  /// **'Only the class owner, primary teacher or organization admin can review this request.'**
  String get teacherLeaveReviewErrForbidden;

  /// teacherLeaveReviewErrNotFound
  ///
  /// In en, this message translates to:
  /// **'Leave request not found.'**
  String get teacherLeaveReviewErrNotFound;

  /// teacherLeaveReviewErrNotPending
  ///
  /// In en, this message translates to:
  /// **'This request was already handled or withdrawn. Refresh to see its status.'**
  String get teacherLeaveReviewErrNotPending;

  /// teacherLeaveReviewErrClassArchived
  ///
  /// In en, this message translates to:
  /// **'The class is archived, so the request can\'t be approved. You can still reject it.'**
  String get teacherLeaveReviewErrClassArchived;

  /// teacherLeaveReviewErrSessionCancelled
  ///
  /// In en, this message translates to:
  /// **'The session was cancelled, so the request can\'t be approved. Reject it instead.'**
  String get teacherLeaveReviewErrSessionCancelled;

  /// teacherLeaveReviewErrSessionEnded
  ///
  /// In en, this message translates to:
  /// **'The session has ended, so the request can\'t be approved. Reject it instead.'**
  String get teacherLeaveReviewErrSessionEnded;

  /// teacherLeaveReviewErrHasSubstitute
  ///
  /// In en, this message translates to:
  /// **'Someone else is already substituting this session. Change the session\'s substitute first.'**
  String get teacherLeaveReviewErrHasSubstitute;

  /// teacherLeaveReviewErrSubstituteBusy
  ///
  /// In en, this message translates to:
  /// **'The substitute has another session at this time. Choose someone else.'**
  String get teacherLeaveReviewErrSubstituteBusy;

  /// teacherLeaveReviewErrInvalidSubstitute
  ///
  /// In en, this message translates to:
  /// **'The substitute must be another teacher in the class\'s organization.'**
  String get teacherLeaveReviewErrInvalidSubstitute;

  /// teacherInsightTabAttention
  ///
  /// In en, this message translates to:
  /// **'Needs attention ({count})'**
  String teacherInsightTabAttention(int count);

  /// teacherInsightTabAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teacherInsightTabAll;

  /// teacherInsightAllClasses
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get teacherInsightAllClasses;

  /// teacherInsightNoAlerts
  ///
  /// In en, this message translates to:
  /// **'No students need attention'**
  String get teacherInsightNoAlerts;

  /// teacherInsightLevelHigh
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get teacherInsightLevelHigh;

  /// teacherInsightLevelMedium
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get teacherInsightLevelMedium;

  /// teacherInsightLevelNone
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get teacherInsightLevelNone;

  /// teacherInsightGroupHigh
  ///
  /// In en, this message translates to:
  /// **'High level'**
  String get teacherInsightGroupHigh;

  /// teacherInsightGroupMedium
  ///
  /// In en, this message translates to:
  /// **'Medium level'**
  String get teacherInsightGroupMedium;

  /// teacherInsightSignalAbsent
  ///
  /// In en, this message translates to:
  /// **'Repeated absences'**
  String get teacherInsightSignalAbsent;

  /// teacherInsightSignalMissed
  ///
  /// In en, this message translates to:
  /// **'Missed assignments'**
  String get teacherInsightSignalMissed;

  /// teacherInsightSignalScoreDrop
  ///
  /// In en, this message translates to:
  /// **'Score drop'**
  String get teacherInsightSignalScoreDrop;

  /// teacherInsightSignalInactive
  ///
  /// In en, this message translates to:
  /// **'Not studying'**
  String get teacherInsightSignalInactive;

  /// teacherInsightSignalAi
  ///
  /// In en, this message translates to:
  /// **'AI: needs attention'**
  String get teacherInsightSignalAi;

  /// teacherInsightSignalNoParent
  ///
  /// In en, this message translates to:
  /// **'No parent linked'**
  String get teacherInsightSignalNoParent;

  /// teacherInsightRowMetrics
  ///
  /// In en, this message translates to:
  /// **'attendance {attendance} · submitted {submission} · avg {score}'**
  String teacherInsightRowMetrics(
    String attendance,
    String submission,
    String score,
  );

  /// teacherInsightAttendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherInsightAttendance;

  /// teacherInsightSubmission
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get teacherInsightSubmission;

  /// teacherInsightAvgScore
  ///
  /// In en, this message translates to:
  /// **'Avg score'**
  String get teacherInsightAvgScore;

  /// teacherInsightStreak
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get teacherInsightStreak;

  /// teacherInsightTabAlerts
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get teacherInsightTabAlerts;

  /// teacherInsightTabAssignments
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get teacherInsightTabAssignments;

  /// teacherInsightTabAttendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get teacherInsightTabAttendance;

  /// teacherInsightTabGrades
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get teacherInsightTabGrades;

  /// teacherInsightTabAi
  ///
  /// In en, this message translates to:
  /// **'AI evaluations'**
  String get teacherInsightTabAi;

  /// teacherInsightJoined
  ///
  /// In en, this message translates to:
  /// **'joined {date}'**
  String teacherInsightJoined(String date);

  /// teacherInsightLastActive
  ///
  /// In en, this message translates to:
  /// **'last studied {date}'**
  String teacherInsightLastActive(String date);

  /// teacherInsightHasParent
  ///
  /// In en, this message translates to:
  /// **'parent linked'**
  String get teacherInsightHasParent;

  /// teacherInsightNoParent
  ///
  /// In en, this message translates to:
  /// **'no parent linked'**
  String get teacherInsightNoParent;

  /// teacherInsightDismiss
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get teacherInsightDismiss;

  /// teacherInsightDismissed
  ///
  /// In en, this message translates to:
  /// **'Alert dismissed'**
  String get teacherInsightDismissed;

  /// teacherInsightAlertClosed
  ///
  /// In en, this message translates to:
  /// **'This alert is already closed.'**
  String get teacherInsightAlertClosed;

  /// teacherInsightNoOpenAlerts
  ///
  /// In en, this message translates to:
  /// **'No open alerts'**
  String get teacherInsightNoOpenAlerts;

  /// teacherInsightEmptyTab
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get teacherInsightEmptyTab;

  /// teacherInsightAsgSubmitted
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get teacherInsightAsgSubmitted;

  /// teacherInsightAsgLate
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teacherInsightAsgLate;

  /// teacherInsightAsgMissed
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get teacherInsightAsgMissed;

  /// teacherInsightAsgPending
  ///
  /// In en, this message translates to:
  /// **'Not due'**
  String get teacherInsightAsgPending;

  /// teacherInsightAsgNotRequired
  ///
  /// In en, this message translates to:
  /// **'Not required'**
  String get teacherInsightAsgNotRequired;

  /// teacherInsightDeadline
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String teacherInsightDeadline(String date);

  /// teacherInsightSession
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String teacherInsightSession(int number);

  /// teacherInsightNotRecorded
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get teacherInsightNotRecorded;

  /// teacherInsightCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get teacherInsightCancelled;

  /// teacherInsightFinalAverage
  ///
  /// In en, this message translates to:
  /// **'Weighted average {value}'**
  String teacherInsightFinalAverage(String value);

  /// teacherInsightBandExcellent
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get teacherInsightBandExcellent;

  /// teacherInsightBandGood
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get teacherInsightBandGood;

  /// teacherInsightBandAverage
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get teacherInsightBandAverage;

  /// teacherInsightBandNeedsAttention
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get teacherInsightBandNeedsAttention;

  /// teacherInsightMessageStudent
  ///
  /// In en, this message translates to:
  /// **'Message student'**
  String get teacherInsightMessageStudent;

  /// teacherInsightMessageParent
  ///
  /// In en, this message translates to:
  /// **'Message parent'**
  String get teacherInsightMessageParent;

  /// teacherInsightPickParent
  ///
  /// In en, this message translates to:
  /// **'Choose a parent'**
  String get teacherInsightPickParent;

  /// teacherThresholdsTitle
  ///
  /// In en, this message translates to:
  /// **'Alert thresholds'**
  String get teacherThresholdsTitle;

  /// teacherThresholdsMine
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get teacherThresholdsMine;

  /// teacherThresholdsClass
  ///
  /// In en, this message translates to:
  /// **'By class'**
  String get teacherThresholdsClass;

  /// teacherThresholdsStudent
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherThresholdsStudent;

  /// teacherThresholdAbsent
  ///
  /// In en, this message translates to:
  /// **'Consecutive absences'**
  String get teacherThresholdAbsent;

  /// teacherThresholdMissed
  ///
  /// In en, this message translates to:
  /// **'Consecutive missed assignments'**
  String get teacherThresholdMissed;

  /// teacherThresholdScoreDrop
  ///
  /// In en, this message translates to:
  /// **'Score drop'**
  String get teacherThresholdScoreDrop;

  /// teacherThresholdInactive
  ///
  /// In en, this message translates to:
  /// **'Not studying'**
  String get teacherThresholdInactive;

  /// teacherThresholdAi
  ///
  /// In en, this message translates to:
  /// **'AI flags needs attention'**
  String get teacherThresholdAi;

  /// teacherThresholdNoParent
  ///
  /// In en, this message translates to:
  /// **'No parent linked'**
  String get teacherThresholdNoParent;

  /// teacherThresholdAbsentValue
  ///
  /// In en, this message translates to:
  /// **'From {count} sessions'**
  String teacherThresholdAbsentValue(int count);

  /// teacherThresholdMissedValue
  ///
  /// In en, this message translates to:
  /// **'From {count} assignments'**
  String teacherThresholdMissedValue(int count);

  /// teacherThresholdScoreDropValue
  ///
  /// In en, this message translates to:
  /// **'{percent}% over the last {window} assignments'**
  String teacherThresholdScoreDropValue(int percent, int window);

  /// teacherThresholdInactiveValue
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String teacherThresholdInactiveValue(int days);

  /// teacherThresholdAiHint
  ///
  /// In en, this message translates to:
  /// **'Based on session evaluations'**
  String get teacherThresholdAiHint;

  /// teacherThresholdNoParentHint
  ///
  /// In en, this message translates to:
  /// **'Remind to link a parent'**
  String get teacherThresholdNoParentHint;

  /// teacherThresholdFieldAbsent
  ///
  /// In en, this message translates to:
  /// **'Consecutive absent sessions'**
  String get teacherThresholdFieldAbsent;

  /// teacherThresholdFieldMissed
  ///
  /// In en, this message translates to:
  /// **'Consecutive missed assignments'**
  String get teacherThresholdFieldMissed;

  /// teacherThresholdFieldPercent
  ///
  /// In en, this message translates to:
  /// **'Drop (%)'**
  String get teacherThresholdFieldPercent;

  /// teacherThresholdFieldWindow
  ///
  /// In en, this message translates to:
  /// **'Recent assignments'**
  String get teacherThresholdFieldWindow;

  /// teacherThresholdFieldDays
  ///
  /// In en, this message translates to:
  /// **'Days without studying'**
  String get teacherThresholdFieldDays;

  /// teacherThresholdRange
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String teacherThresholdRange(int min, int max);

  /// teacherThresholdInvalid
  ///
  /// In en, this message translates to:
  /// **'Value must be between {min} and {max}.'**
  String teacherThresholdInvalid(int min, int max);

  /// teacherThresholdOwnClass
  ///
  /// In en, this message translates to:
  /// **'this class only'**
  String get teacherThresholdOwnClass;

  /// teacherThresholdOwnStudent
  ///
  /// In en, this message translates to:
  /// **'this student only'**
  String get teacherThresholdOwnStudent;

  /// teacherThresholdInherited
  ///
  /// In en, this message translates to:
  /// **'inherited'**
  String get teacherThresholdInherited;

  /// teacherThresholdHintTeacher
  ///
  /// In en, this message translates to:
  /// **'Applies to every class you teach, except classes with their own settings.'**
  String get teacherThresholdHintTeacher;

  /// teacherThresholdHintClass
  ///
  /// In en, this message translates to:
  /// **'Items without a class setting follow your defaults. \"Reset to default\" removes this class\'s settings.'**
  String get teacherThresholdHintClass;

  /// teacherThresholdHintStudent
  ///
  /// In en, this message translates to:
  /// **'Items without a student setting follow the class. \"Reset to default\" removes this student\'s settings.'**
  String get teacherThresholdHintStudent;

  /// teacherThresholdReset
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get teacherThresholdReset;

  /// teacherThresholdPickStudent
  ///
  /// In en, this message translates to:
  /// **'Choose a student'**
  String get teacherThresholdPickStudent;

  /// teacherThresholdNoClasses
  ///
  /// In en, this message translates to:
  /// **'You don\'t manage any class yet'**
  String get teacherThresholdNoClasses;

  /// teacherThresholdSave
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get teacherThresholdSave;

  /// teacherManageTabStudents
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherManageTabStudents;

  /// teacherManageTabStats
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get teacherManageTabStats;

  /// teacherManageTabExtensions
  ///
  /// In en, this message translates to:
  /// **'Extensions'**
  String get teacherManageTabExtensions;

  /// teacherManageAwaiting
  ///
  /// In en, this message translates to:
  /// **'to finalize'**
  String get teacherManageAwaiting;

  /// teacherManageExtensionCount
  ///
  /// In en, this message translates to:
  /// **'extension requests'**
  String get teacherManageExtensionCount;

  /// teacherManageKindCode
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get teacherManageKindCode;

  /// teacherManageKindQuiz
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get teacherManageKindQuiz;

  /// teacherManageKindEssay
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get teacherManageKindEssay;

  /// teacherManageStatusScheduled
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get teacherManageStatusScheduled;

  /// teacherManageStatusPastDue
  ///
  /// In en, this message translates to:
  /// **'Past due'**
  String get teacherManageStatusPastDue;

  /// teacherManageTests
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} tests'**
  String teacherManageTests(int passed, int total);

  /// teacherManageSubmittedOn
  ///
  /// In en, this message translates to:
  /// **'submitted {date}'**
  String teacherManageSubmittedOn(String date);

  /// teacherManageAttempts
  ///
  /// In en, this message translates to:
  /// **'{count} attempts'**
  String teacherManageAttempts(int count);

  /// teacherManageLate
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get teacherManageLate;

  /// teacherManageStateFinalized
  ///
  /// In en, this message translates to:
  /// **'finalized'**
  String get teacherManageStateFinalized;

  /// teacherManageStateManual
  ///
  /// In en, this message translates to:
  /// **'Needs manual grading'**
  String get teacherManageStateManual;

  /// teacherManageStateJudging
  ///
  /// In en, this message translates to:
  /// **'Judging'**
  String get teacherManageStateJudging;

  /// teacherManageStateStuck
  ///
  /// In en, this message translates to:
  /// **'Stuck in judging'**
  String get teacherManageStateStuck;

  /// teacherManageStateJudgeError
  ///
  /// In en, this message translates to:
  /// **'Judge error'**
  String get teacherManageStateJudgeError;

  /// teacherManageRegrading
  ///
  /// In en, this message translates to:
  /// **'Regrading after test cases changed'**
  String get teacherManageRegrading;

  /// teacherManageRemindedOn
  ///
  /// In en, this message translates to:
  /// **'reminded {date}'**
  String teacherManageRemindedOn(String date);

  /// teacherManageRemindAgainAt
  ///
  /// In en, this message translates to:
  /// **'Can remind again after {time}'**
  String teacherManageRemindAgainAt(String time);

  /// teacherManageRemind
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get teacherManageRemind;

  /// teacherManageAutoZero
  ///
  /// In en, this message translates to:
  /// **'Auto zero'**
  String get teacherManageAutoZero;

  /// teacherManageUndoZero
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get teacherManageUndoZero;

  /// teacherManageExtensionPending
  ///
  /// In en, this message translates to:
  /// **'Extension requested until {date} · pending'**
  String teacherManageExtensionPending(String date);

  /// teacherManageExtensionActive
  ///
  /// In en, this message translates to:
  /// **'Extended until {date}'**
  String teacherManageExtensionActive(String date);

  /// teacherManageView
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get teacherManageView;

  /// teacherManageRemindAll
  ///
  /// In en, this message translates to:
  /// **'Remind {count}'**
  String teacherManageRemindAll(int count);

  /// teacherManageFinalizeCount
  ///
  /// In en, this message translates to:
  /// **'Finalize {count}'**
  String teacherManageFinalizeCount(int count);

  /// teacherManageRemindedToast
  ///
  /// In en, this message translates to:
  /// **'Reminded {count} students'**
  String teacherManageRemindedToast(int count);

  /// teacherManageRemindSkipped
  ///
  /// In en, this message translates to:
  /// **'{count} students were just reminded; remind again after {time}'**
  String teacherManageRemindSkipped(int count, String time);

  /// teacherManageFinalizeTitle
  ///
  /// In en, this message translates to:
  /// **'Finalize {count} grades'**
  String teacherManageFinalizeTitle(int count);

  /// teacherManageFinalizePreview
  ///
  /// In en, this message translates to:
  /// **'Preview only, nothing has changed yet'**
  String get teacherManageFinalizePreview;

  /// teacherManageFinalizeCreate
  ///
  /// In en, this message translates to:
  /// **'Finalize with the judge score'**
  String get teacherManageFinalizeCreate;

  /// teacherManageFinalizeKeep
  ///
  /// In en, this message translates to:
  /// **'Keep manual grades'**
  String get teacherManageFinalizeKeep;

  /// teacherManageFinalizeReplace
  ///
  /// In en, this message translates to:
  /// **'Replace auto zeros'**
  String get teacherManageFinalizeReplace;

  /// teacherManageFinalizeSkipped
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get teacherManageFinalizeSkipped;

  /// teacherManageFinalizeNote
  ///
  /// In en, this message translates to:
  /// **'Finalized grades are not regraded when test cases change.'**
  String get teacherManageFinalizeNote;

  /// teacherManageFinalizeAcceptedOnly
  ///
  /// In en, this message translates to:
  /// **'Only submissions passing every test'**
  String get teacherManageFinalizeAcceptedOnly;

  /// teacherManageFinalizeNothing
  ///
  /// In en, this message translates to:
  /// **'Nothing to finalize.'**
  String get teacherManageFinalizeNothing;

  /// teacherManageFinalizedToast
  ///
  /// In en, this message translates to:
  /// **'Finalized {count} grades'**
  String teacherManageFinalizedToast(int count);

  /// teacherManageMenuTitle
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get teacherManageMenuTitle;

  /// teacherManageExtendAll
  ///
  /// In en, this message translates to:
  /// **'Extend deadline'**
  String get teacherManageExtendAll;

  /// teacherManageExtendAllHint
  ///
  /// In en, this message translates to:
  /// **'Move the deadline for the whole class'**
  String get teacherManageExtendAllHint;

  /// teacherManageClose
  ///
  /// In en, this message translates to:
  /// **'Close submissions'**
  String get teacherManageClose;

  /// teacherManageCloseHint
  ///
  /// In en, this message translates to:
  /// **'Stop accepting now; submissions being judged still finish'**
  String get teacherManageCloseHint;

  /// teacherManageReopen
  ///
  /// In en, this message translates to:
  /// **'Reopen submissions'**
  String get teacherManageReopen;

  /// teacherManageReopenHint
  ///
  /// In en, this message translates to:
  /// **'Students can submit again until the deadline'**
  String get teacherManageReopenHint;

  /// teacherManageRegrade
  ///
  /// In en, this message translates to:
  /// **'Regrade'**
  String get teacherManageRegrade;

  /// teacherManageRegradeHint
  ///
  /// In en, this message translates to:
  /// **'Regrade unfinalized submissions with the current test cases'**
  String get teacherManageRegradeHint;

  /// teacherManageDuplicate
  ///
  /// In en, this message translates to:
  /// **'Duplicate to another class'**
  String get teacherManageDuplicate;

  /// teacherManageDuplicateHint
  ///
  /// In en, this message translates to:
  /// **'Copies the statement and test cases, not submissions'**
  String get teacherManageDuplicateHint;

  /// teacherManageZero
  ///
  /// In en, this message translates to:
  /// **'Give zero to missing students'**
  String get teacherManageZero;

  /// teacherManageZeroHint
  ///
  /// In en, this message translates to:
  /// **'Only after the deadline'**
  String get teacherManageZeroHint;

  /// teacherManageExtendTitle
  ///
  /// In en, this message translates to:
  /// **'Extend deadline'**
  String get teacherManageExtendTitle;

  /// teacherManageNewDeadline
  ///
  /// In en, this message translates to:
  /// **'New deadline'**
  String get teacherManageNewDeadline;

  /// teacherManageNewDeadlineRequired
  ///
  /// In en, this message translates to:
  /// **'Pick a new deadline.'**
  String get teacherManageNewDeadlineRequired;

  /// teacherManageExtendedToast
  ///
  /// In en, this message translates to:
  /// **'Extended until {date}'**
  String teacherManageExtendedToast(String date);

  /// teacherManageCloseConfirm
  ///
  /// In en, this message translates to:
  /// **'Close submissions?'**
  String get teacherManageCloseConfirm;

  /// teacherManageCloseMessage
  ///
  /// In en, this message translates to:
  /// **'Students can no longer submit, except those with an active personal extension.'**
  String get teacherManageCloseMessage;

  /// teacherManageClosedToast
  ///
  /// In en, this message translates to:
  /// **'Submissions closed'**
  String get teacherManageClosedToast;

  /// teacherManageReopenedToast
  ///
  /// In en, this message translates to:
  /// **'Submissions reopened'**
  String get teacherManageReopenedToast;

  /// teacherManageRegradeConfirm
  ///
  /// In en, this message translates to:
  /// **'Regrade submissions?'**
  String get teacherManageRegradeConfirm;

  /// teacherManageRegradeToast
  ///
  /// In en, this message translates to:
  /// **'Queued {count} submissions for regrading'**
  String teacherManageRegradeToast(int count);

  /// teacherManageRegradeFinalized
  ///
  /// In en, this message translates to:
  /// **'{count} finalized grades are not updated automatically; please review them.'**
  String teacherManageRegradeFinalized(int count);

  /// teacherManageDuplicateTitle
  ///
  /// In en, this message translates to:
  /// **'Duplicate assignment'**
  String get teacherManageDuplicateTitle;

  /// teacherManageTargetClass
  ///
  /// In en, this message translates to:
  /// **'Target class'**
  String get teacherManageTargetClass;

  /// teacherManageCopyTitle
  ///
  /// In en, this message translates to:
  /// **'Copy title'**
  String get teacherManageCopyTitle;

  /// teacherManageNoTargetClass
  ///
  /// In en, this message translates to:
  /// **'You do not manage any other class.'**
  String get teacherManageNoTargetClass;

  /// teacherManageDuplicatedToast
  ///
  /// In en, this message translates to:
  /// **'Draft created with {count} test cases'**
  String teacherManageDuplicatedToast(int count);

  /// teacherManageZeroConfirm
  ///
  /// In en, this message translates to:
  /// **'Give zero to {count} students?'**
  String teacherManageZeroConfirm(int count);

  /// teacherManageZeroMessage
  ///
  /// In en, this message translates to:
  /// **'Students who did not submit get zero. You can undo each one from the list.'**
  String get teacherManageZeroMessage;

  /// teacherManageZeroAction
  ///
  /// In en, this message translates to:
  /// **'Give zero'**
  String get teacherManageZeroAction;

  /// teacherManageZeroToast
  ///
  /// In en, this message translates to:
  /// **'Gave zero to {count} students'**
  String teacherManageZeroToast(int count);

  /// teacherManageUndoZeroToast
  ///
  /// In en, this message translates to:
  /// **'Zero grade removed'**
  String get teacherManageUndoZeroToast;

  /// teacherManageScoreDistribution
  ///
  /// In en, this message translates to:
  /// **'Score distribution'**
  String get teacherManageScoreDistribution;

  /// teacherManageFailedTests
  ///
  /// In en, this message translates to:
  /// **'Most failed tests'**
  String get teacherManageFailedTests;

  /// teacherManageTestNumber
  ///
  /// In en, this message translates to:
  /// **'Test {number}'**
  String teacherManageTestNumber(int number);

  /// teacherManageTestHidden
  ///
  /// In en, this message translates to:
  /// **'hidden'**
  String get teacherManageTestHidden;

  /// teacherManageTestFailed
  ///
  /// In en, this message translates to:
  /// **'Failed {failed}/{run} runs'**
  String teacherManageTestFailed(int failed, int run);

  /// teacherManageNotSubmittedSection
  ///
  /// In en, this message translates to:
  /// **'Not submitted ({count})'**
  String teacherManageNotSubmittedSection(int count);

  /// teacherManageAcceptedRate
  ///
  /// In en, this message translates to:
  /// **'all tests passed'**
  String get teacherManageAcceptedRate;

  /// teacherManageLateCount
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get teacherManageLateCount;

  /// teacherManageNoGraded
  ///
  /// In en, this message translates to:
  /// **'No graded submissions yet.'**
  String get teacherManageNoGraded;

  /// teacherManageQualityTitle
  ///
  /// In en, this message translates to:
  /// **'Review the assignment'**
  String get teacherManageQualityTitle;

  /// teacherManageQualityLowAccepted
  ///
  /// In en, this message translates to:
  /// **'Low pass rate ({value}%).'**
  String teacherManageQualityLowAccepted(String value);

  /// teacherManageQualityHotspot
  ///
  /// In en, this message translates to:
  /// **'Test {number} fails in {value}% of runs.'**
  String teacherManageQualityHotspot(int number, String value);

  /// teacherManageQualityCompile
  ///
  /// In en, this message translates to:
  /// **'Many compile errors ({value}%).'**
  String teacherManageQualityCompile(String value);

  /// teacherManageExtPending
  ///
  /// In en, this message translates to:
  /// **'Pending ({count})'**
  String teacherManageExtPending(int count);

  /// teacherManageExtDone
  ///
  /// In en, this message translates to:
  /// **'Handled'**
  String get teacherManageExtDone;

  /// teacherManageExtRow
  ///
  /// In en, this message translates to:
  /// **'{name} · until {date}'**
  String teacherManageExtRow(String name, String date);

  /// teacherManageExtSent
  ///
  /// In en, this message translates to:
  /// **'sent {date}'**
  String teacherManageExtSent(String date);

  /// teacherManageExtHandle
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get teacherManageExtHandle;

  /// teacherManageExtApproved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get teacherManageExtApproved;

  /// teacherManageExtRejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get teacherManageExtRejected;

  /// teacherManageExtEmpty
  ///
  /// In en, this message translates to:
  /// **'No extension requests yet.'**
  String get teacherManageExtEmpty;

  /// teacherManageExtSheetTitle
  ///
  /// In en, this message translates to:
  /// **'{name} requests an extension'**
  String teacherManageExtSheetTitle(String name);

  /// teacherManageExtUntil
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get teacherManageExtUntil;

  /// teacherManageExtUntilHint
  ///
  /// In en, this message translates to:
  /// **'You can change it, up to 30 days after the deadline'**
  String get teacherManageExtUntilHint;

  /// teacherManageExtNote
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get teacherManageExtNote;

  /// teacherManageExtApprove
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get teacherManageExtApprove;

  /// teacherManageExtReject
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get teacherManageExtReject;

  /// teacherManageExtApprovedToast
  ///
  /// In en, this message translates to:
  /// **'Extension approved'**
  String get teacherManageExtApprovedToast;

  /// teacherManageExtRejectedToast
  ///
  /// In en, this message translates to:
  /// **'Extension rejected'**
  String get teacherManageExtRejectedToast;

  /// teacherManageRosterEmpty
  ///
  /// In en, this message translates to:
  /// **'The class has no students yet.'**
  String get teacherManageRosterEmpty;

  /// teacherManageReadOnly
  ///
  /// In en, this message translates to:
  /// **'You can only view this assignment.'**
  String get teacherManageReadOnly;

  /// teacherManageErrNotPublished
  ///
  /// In en, this message translates to:
  /// **'The assignment is not published.'**
  String get teacherManageErrNotPublished;

  /// teacherManageErrNoClass
  ///
  /// In en, this message translates to:
  /// **'This assignment is not linked to a class, so it has no student list.'**
  String get teacherManageErrNoClass;

  /// teacherManageErrAlreadyClosed
  ///
  /// In en, this message translates to:
  /// **'Submissions are already closed.'**
  String get teacherManageErrAlreadyClosed;

  /// teacherManageErrNotClosed
  ///
  /// In en, this message translates to:
  /// **'Submissions are already open.'**
  String get teacherManageErrNotClosed;

  /// teacherManageErrNotOverdue
  ///
  /// In en, this message translates to:
  /// **'Zero grades are only allowed after the submission window (including grace and late days) ends or the assignment is closed.'**
  String get teacherManageErrNotOverdue;

  /// teacherManageErrNoDeadline
  ///
  /// In en, this message translates to:
  /// **'The assignment has no deadline, so no extension is needed.'**
  String get teacherManageErrNoDeadline;

  /// teacherManageErrNotAutoJudged
  ///
  /// In en, this message translates to:
  /// **'Only test-judged coding assignments can be regraded.'**
  String get teacherManageErrNotAutoJudged;

  /// teacherManageErrNoTestCases
  ///
  /// In en, this message translates to:
  /// **'A coding assignment needs at least one test case.'**
  String get teacherManageErrNoTestCases;

  /// teacherManageErrClosed
  ///
  /// In en, this message translates to:
  /// **'The assignment is closed to new submissions.'**
  String get teacherManageErrClosed;

  /// teacherManageErrDeadlinePassed
  ///
  /// In en, this message translates to:
  /// **'The deadline has passed.'**
  String get teacherManageErrDeadlinePassed;

  /// teacherManageErrReminderCooldown
  ///
  /// In en, this message translates to:
  /// **'The student was just reminded; you can remind again after 24 hours.'**
  String get teacherManageErrReminderCooldown;

  /// teacherManageErrNothingToRemind
  ///
  /// In en, this message translates to:
  /// **'No students left to remind.'**
  String get teacherManageErrNothingToRemind;

  /// teacherManageErrStudentNotInClass
  ///
  /// In en, this message translates to:
  /// **'The student is not in this assignment\'s class.'**
  String get teacherManageErrStudentNotInClass;

  /// teacherManageErrExtendNotLater
  ///
  /// In en, this message translates to:
  /// **'The new deadline must be after the current one.'**
  String get teacherManageErrExtendNotLater;

  /// teacherManageErrExtensionExists
  ///
  /// In en, this message translates to:
  /// **'An extension request is already pending.'**
  String get teacherManageErrExtensionExists;

  /// teacherManageErrExtensionNotPending
  ///
  /// In en, this message translates to:
  /// **'The extension request was already handled.'**
  String get teacherManageErrExtensionNotPending;

  /// teacherManageErrExtensionUntil
  ///
  /// In en, this message translates to:
  /// **'The new date must be after the current deadline and in the future.'**
  String get teacherManageErrExtensionUntil;

  /// teacherManageErrExtensionTooLong
  ///
  /// In en, this message translates to:
  /// **'Extensions are limited to 30 days after the deadline.'**
  String get teacherManageErrExtensionTooLong;

  /// teacherManageErrDueInPast
  ///
  /// In en, this message translates to:
  /// **'The deadline must be in the future.'**
  String get teacherManageErrDueInPast;

  /// teacherFinalOverrideAvgShort
  ///
  /// In en, this message translates to:
  /// **'Avg {value}'**
  String teacherFinalOverrideAvgShort(String value);

  /// teacherFinalOverrideGpaShort
  ///
  /// In en, this message translates to:
  /// **'GPA {value}'**
  String teacherFinalOverrideGpaShort(String value);

  /// teacherFinalOverrideManual
  ///
  /// In en, this message translates to:
  /// **'edited manually'**
  String get teacherFinalOverrideManual;

  /// teacherFinalOverrideAverage
  ///
  /// In en, this message translates to:
  /// **'Weighted average: {value} (calculated, not editable)'**
  String teacherFinalOverrideAverage(String value);

  /// teacherFinalOverrideLetter
  ///
  /// In en, this message translates to:
  /// **'Letter grade'**
  String get teacherFinalOverrideLetter;

  /// teacherFinalOverrideGpa
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get teacherFinalOverrideGpa;

  /// teacherFinalOverrideNotes
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get teacherFinalOverrideNotes;

  /// teacherFinalOverrideHintAuto
  ///
  /// In en, this message translates to:
  /// **'From the calculated score'**
  String get teacherFinalOverrideHintAuto;

  /// teacherFinalOverrideHintManual
  ///
  /// In en, this message translates to:
  /// **'Edited manually · calculated: {value}'**
  String teacherFinalOverrideHintManual(String value);

  /// teacherFinalOverrideGpaRange
  ///
  /// In en, this message translates to:
  /// **'From 0 to 4'**
  String get teacherFinalOverrideGpaRange;

  /// teacherFinalOverrideGpaInvalid
  ///
  /// In en, this message translates to:
  /// **'GPA must be between 0 and 4'**
  String get teacherFinalOverrideGpaInvalid;

  /// teacherFinalOverrideInvalid
  ///
  /// In en, this message translates to:
  /// **'The letter grade must have 1–5 characters and the GPA must be between 0 and 4.'**
  String get teacherFinalOverrideInvalid;

  /// teacherFinalOverrideReset
  ///
  /// In en, this message translates to:
  /// **'Use the calculated grade'**
  String get teacherFinalOverrideReset;

  /// teacherFinalOverrideLocked
  ///
  /// In en, this message translates to:
  /// **'Grades are finalized and can no longer be edited.'**
  String get teacherFinalOverrideLocked;

  /// parentRecordingChip
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get parentRecordingChip;

  /// parentRecordingInfoClass
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get parentRecordingInfoClass;

  /// parentRecordingInfoTime
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get parentRecordingInfoTime;

  /// parentRecordingSection
  ///
  /// In en, this message translates to:
  /// **'Session recording'**
  String get parentRecordingSection;

  /// parentRecordingItem
  ///
  /// In en, this message translates to:
  /// **'Session recording'**
  String get parentRecordingItem;

  /// No description provided for @parentRecordingPart.
  ///
  /// In en, this message translates to:
  /// **'Part {part}'**
  String parentRecordingPart(int part);

  /// parentRecordingProcessing
  ///
  /// In en, this message translates to:
  /// **'Processing, check back in a few minutes'**
  String get parentRecordingProcessing;

  /// parentRecordingFailed
  ///
  /// In en, this message translates to:
  /// **'This recording failed and can\'t be played'**
  String get parentRecordingFailed;

  /// parentRecordingUnavailable
  ///
  /// In en, this message translates to:
  /// **'This recording can\'t be played yet'**
  String get parentRecordingUnavailable;

  /// parentRecordingEmpty
  ///
  /// In en, this message translates to:
  /// **'This session has no recording.'**
  String get parentRecordingEmpty;

  /// parentRecordingLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the recordings.'**
  String get parentRecordingLoadFailed;

  /// parentRecordingForbiddenTitle
  ///
  /// In en, this message translates to:
  /// **'Can\'t view this recording'**
  String get parentRecordingForbiddenTitle;

  /// parentRecordingForbiddenText
  ///
  /// In en, this message translates to:
  /// **'Your child is no longer in this session, so its recording can\'t be opened.'**
  String get parentRecordingForbiddenText;

  /// No description provided for @parentRecordingForbiddenTextNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer in this session, so its recording can\'t be opened.'**
  String parentRecordingForbiddenTextNamed(String name);

  /// parentRecordingEvalSection
  ///
  /// In en, this message translates to:
  /// **'Evaluation'**
  String get parentRecordingEvalSection;

  /// parentRecordingEvalRow
  ///
  /// In en, this message translates to:
  /// **'Session evaluation'**
  String get parentRecordingEvalRow;

  /// parentRecordingEvalSub
  ///
  /// In en, this message translates to:
  /// **'Teacher feedback and focus score'**
  String get parentRecordingEvalSub;

  /// No description provided for @parentRecordingDurationHm.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String parentRecordingDurationHm(int hours, int minutes);

  /// No description provided for @parentRecordingDurationM.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String parentRecordingDurationM(int minutes);

  /// No description provided for @studentCodeHintButton.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get studentCodeHintButton;

  /// No description provided for @studentCodeHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get studentCodeHintTitle;

  /// No description provided for @studentCodeHintLastSubmission.
  ///
  /// In en, this message translates to:
  /// **'Last submission: '**
  String get studentCodeHintLastSubmission;

  /// No description provided for @studentCodeHintLevelLight.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get studentCodeHintLevelLight;

  /// No description provided for @studentCodeHintLevelSpecific.
  ///
  /// In en, this message translates to:
  /// **'More specific'**
  String get studentCodeHintLevelSpecific;

  /// No description provided for @studentCodeHintLevelClose.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get studentCodeHintLevelClose;

  /// No description provided for @studentCodeHintThinking.
  ///
  /// In en, this message translates to:
  /// **'Looking at your code…'**
  String get studentCodeHintThinking;

  /// No description provided for @studentCodeHintMore.
  ///
  /// In en, this message translates to:
  /// **'More detail'**
  String get studentCodeHintMore;

  /// No description provided for @studentCodeHintClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get studentCodeHintClose;

  /// No description provided for @studentCodeHintCategorySyntax.
  ///
  /// In en, this message translates to:
  /// **'Syntax error'**
  String get studentCodeHintCategorySyntax;

  /// No description provided for @studentCodeHintCategoryRuntime.
  ///
  /// In en, this message translates to:
  /// **'Runtime error'**
  String get studentCodeHintCategoryRuntime;

  /// No description provided for @studentCodeHintCategoryTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time limit exceeded'**
  String get studentCodeHintCategoryTimeLimit;

  /// No description provided for @studentCodeHintCategoryMemoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Memory limit exceeded'**
  String get studentCodeHintCategoryMemoryLimit;

  /// No description provided for @studentCodeHintCategoryWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer'**
  String get studentCodeHintCategoryWrongAnswer;

  /// No description provided for @studentCodeHintRateLimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re asking a bit fast'**
  String get studentCodeHintRateLimitedTitle;

  /// No description provided for @studentCodeHintRateLimitedMessage.
  ///
  /// In en, this message translates to:
  /// **'Wait about a minute, then ask again.'**
  String get studentCodeHintRateLimitedMessage;

  /// No description provided for @studentCodeHintBusyTitle.
  ///
  /// In en, this message translates to:
  /// **'The assistant is busy'**
  String get studentCodeHintBusyTitle;

  /// No description provided for @studentCodeHintBusyMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get studentCodeHintBusyMessage;

  /// No description provided for @studentCodeHintFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get a hint'**
  String get studentCodeHintFailedTitle;

  /// No description provided for @studentCodeHintEmptyCode.
  ///
  /// In en, this message translates to:
  /// **'Write a few lines of code first, then ask for a hint.'**
  String get studentCodeHintEmptyCode;

  /// No description provided for @studentCodeHintTooLong.
  ///
  /// In en, this message translates to:
  /// **'Your code is over 20,000 characters. Shorten it and ask again.'**
  String get studentCodeHintTooLong;

  /// Teacher AI assistant title
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get teacherAiTitle;

  /// Open teacher AI assistant
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant'**
  String get teacherAiOpen;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'Teaching assistant'**
  String get teacherAiEmptyTitle;

  /// Empty state body
  ///
  /// In en, this message translates to:
  /// **'See your classes, schedule, assignments and absence requests, and get suggestions. The assistant only suggests; nothing happens until you confirm.'**
  String get teacherAiEmptyBody;

  /// Suggestion
  ///
  /// In en, this message translates to:
  /// **'Which classes do I teach today?'**
  String get teacherAiSuggestToday;

  /// Suggestion
  ///
  /// In en, this message translates to:
  /// **'Which classes have students to watch?'**
  String get teacherAiSuggestStudents;

  /// Suggestion
  ///
  /// In en, this message translates to:
  /// **'Any absence requests waiting for review?'**
  String get teacherAiSuggestAbsences;

  /// Suggestion
  ///
  /// In en, this message translates to:
  /// **'Which assignments are due soon with many missing submissions?'**
  String get teacherAiSuggestDeadlines;

  /// Composer hint
  ///
  /// In en, this message translates to:
  /// **'Ask about classes, schedule, assignments…'**
  String get teacherAiInputHint;

  /// Thinking
  ///
  /// In en, this message translates to:
  /// **'Checking your classes and schedule…'**
  String get teacherAiThinking;

  /// Class chip fallback
  ///
  /// In en, this message translates to:
  /// **'This class'**
  String get teacherAiThisClass;

  /// Remove class context
  ///
  /// In en, this message translates to:
  /// **'Ask in general instead'**
  String get teacherAiRemoveClass;

  /// Class screen entry
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant about this class'**
  String get teacherAiEntryTitle;

  /// Class screen entry subtitle
  ///
  /// In en, this message translates to:
  /// **'Students to watch, absence requests, missing work'**
  String get teacherAiEntrySubtitle;

  /// Message sheet helper
  ///
  /// In en, this message translates to:
  /// **'Sent as a direct message to the student'**
  String get teacherAiSendToStudent;

  /// Message sheet helper
  ///
  /// In en, this message translates to:
  /// **'Sent as a direct message to the parent'**
  String get teacherAiSendToParent;

  /// Approve sheet title
  ///
  /// In en, this message translates to:
  /// **'Approve absence request'**
  String get teacherAiApproveTitle;

  /// Reject sheet title
  ///
  /// In en, this message translates to:
  /// **'Reject absence request'**
  String get teacherAiRejectTitle;

  /// Extend sheet title
  ///
  /// In en, this message translates to:
  /// **'Extend the deadline'**
  String get teacherAiExtendTitle;

  /// Extend field
  ///
  /// In en, this message translates to:
  /// **'New deadline'**
  String get teacherAiExtendNewDeadline;

  /// Extend confirm
  ///
  /// In en, this message translates to:
  /// **'Extend'**
  String get teacherAiExtendConfirm;

  /// Extend error
  ///
  /// In en, this message translates to:
  /// **'The new deadline must be in the future'**
  String get teacherAiExtendPast;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Deadline extended'**
  String get teacherAiExtendedToast;

  /// Session sheet title
  ///
  /// In en, this message translates to:
  /// **'Create a class session'**
  String get teacherAiSessionCreateTitle;

  /// Session sheet title
  ///
  /// In en, this message translates to:
  /// **'Reschedule session'**
  String get teacherAiSessionRescheduleTitle;

  /// Session field
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get teacherAiSessionDate;

  /// Session field
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get teacherAiSessionFrom;

  /// Session field
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get teacherAiSessionTo;

  /// Session field
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get teacherAiSessionTopic;

  /// Session confirm
  ///
  /// In en, this message translates to:
  /// **'Create session'**
  String get teacherAiSessionCreate;

  /// Session confirm
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get teacherAiSessionReschedule;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Session created'**
  String get teacherAiSessionCreatedToast;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Session rescheduled'**
  String get teacherAiSessionRescheduledToast;

  /// Cancel sheet title
  ///
  /// In en, this message translates to:
  /// **'Cancel this session?'**
  String get teacherAiCancelTitle;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Session cancelled'**
  String get teacherAiCancelledToast;

  /// Open failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this item'**
  String get teacherAiOpenFailed;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Absence request approved'**
  String get teacherAiSentApproved;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Absence request rejected'**
  String get teacherAiSentRejected;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Deadline extended'**
  String get teacherAiSentExtended;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Leave request sent'**
  String get teacherAiSentLeave;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Session created'**
  String get teacherAiSentSessionCreated;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Session rescheduled'**
  String get teacherAiSentRescheduled;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Session cancelled'**
  String get teacherAiSentCancelled;

  /// Done card label
  ///
  /// In en, this message translates to:
  /// **'Live class started'**
  String get teacherAiSentStarted;

  /// Live session detail: edit button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get teacherLiveEditAction;

  /// Live session detail: edit button once started/ended
  ///
  /// In en, this message translates to:
  /// **'Edit title, description'**
  String get teacherLiveEditTextOnly;

  /// Live session form title in edit mode
  ///
  /// In en, this message translates to:
  /// **'Edit live session'**
  String get teacherLiveEditTitle;

  /// Live edit form note when time is locked
  ///
  /// In en, this message translates to:
  /// **'This session has started or ended: only the title and description can be changed'**
  String get teacherLiveEditLockedNote;

  /// Live edit form description field
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get teacherLiveEditDescription;

  /// Live edit success snackbar
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get teacherLiveEditSaved;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Your submissions for this exercise will show up here.'**
  String get lessonCodeHistoryEmptyText;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'passes at {percent}% of tests'**
  String lessonCodeHistoryPassRule(int percent);

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get lessonCodeHistoryResult;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'{verdict} · {passed}/{total} tests ({percent}%)'**
  String lessonCodeHistoryResultValue(
    String verdict,
    int passed,
    int total,
    int percent,
  );

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Run time'**
  String get lessonCodeHistoryRunTime;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get lessonCodeHistorySubmittedAt;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get lessonCodeHistoryError;

  /// Lesson code submission history
  ///
  /// In en, this message translates to:
  /// **'Reopen this code in the editor'**
  String get lessonCodeHistoryReopen;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get liveAiTab;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get liveAiHostTab;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Following {count} lecture segments (up to {time})'**
  String liveAiFollowing(int count, String time);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'with materials'**
  String get liveAiWithMaterials;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Teacher materials are available'**
  String get liveAiMaterialsOnly;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Waiting for the teacher to turn on transcription…'**
  String get liveAiWaiting;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Refresh lecture content'**
  String get liveAiRefresh;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'This session is about'**
  String get liveAiSummaryTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get liveAiSuggestionsTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Quickly summarize what the teacher just covered'**
  String get liveAiSuggestion1;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Explain the last main point again with an example'**
  String get liveAiSuggestion2;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Any common mistakes in the part just covered?'**
  String get liveAiSuggestion3;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Ask about what the teacher just covered. AI follows this session\'s lecture and materials.'**
  String get liveAiEmptyHint;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Ask about the lecture…'**
  String get liveAiInputHint;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Reading the live lecture…'**
  String get liveAiReading;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Questions must be 1 to 2000 characters.'**
  String get liveAiQuestionInvalid;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Only the room host can update AI content.'**
  String get liveAiHostOnly;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'AI is busy with this session. Try again in a few minutes.'**
  String get liveAiBusy;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Content AI is using'**
  String get liveAiContextTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Lecture'**
  String get liveAiTranscriptLabel;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'{count} segments (up to {time})'**
  String liveAiTranscriptValue(int count, String time);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'None yet (mic transcription is web only)'**
  String get liveAiTranscriptNone;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get liveAiMaterialsLabel;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'{name} · {count} characters'**
  String liveAiMaterialsValue(String name, String count);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get liveAiMaterialsSet;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get liveAiMaterialsNone;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'No materials yet. Add an outline or document so AI answers students closer to the lesson.'**
  String get liveAiMaterialsEmpty;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Given to AI · {count} characters'**
  String liveAiMaterialsGiven(String count);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Materials added earlier'**
  String get liveAiMaterialsEarlier;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'New materials replace the old ones.'**
  String get liveAiMaterialsReplaceHint;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Pasted content'**
  String get liveAiPastedName;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get liveAiUpload;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Paste content'**
  String get liveAiPaste;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Text PDF, DOCX, PPTX, TXT, MD · up to 3 MB'**
  String get liveAiFileHint;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 3 MB.'**
  String get liveAiFileTooLarge;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Only PDF, DOCX, PPTX, TXT or MD files.'**
  String get liveAiFileType;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read text in the file'**
  String get liveAiFileUnreadableTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'{name} has no readable text. Use a text PDF, DOCX or paste the content.'**
  String liveAiFileUnreadable(String name);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'The file has no text.'**
  String get liveAiFileEmpty;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Long document: AI only uses the first 12,000 characters.'**
  String get liveAiTruncated;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Materials given to AI'**
  String get liveAiSaved;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Giving to AI…'**
  String get liveAiSaving;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Paste content for AI'**
  String get liveAiPasteTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Outline, lecture notes, exercises…'**
  String get liveAiPasteSubtitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get liveAiPasteLabel;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'{count} / 12,000 characters'**
  String liveAiPasteCounter(String count);

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Up to 12,000 characters.'**
  String get liveAiPasteTooLong;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Give to AI'**
  String get liveAiPasteSubmit;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get liveAiCancel;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Web only'**
  String get liveAiWebOnlyTitle;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Mic transcription, preparing review questions and viewing quiz results.'**
  String get liveAiWebOnlyBody;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load AI status.'**
  String get liveAiLoadFailed;

  /// Live AI Q&A
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get liveAiRetry;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personalEventLabel;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Personal · only you can see it'**
  String get personalEventOnlyYou;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Add personal event'**
  String get personalEventAddTitle;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Edit personal event'**
  String get personalEventEditTitle;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get personalEventFieldTitle;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get personalEventFieldDate;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get personalEventAllDay;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get personalEventFieldStart;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get personalEventFieldEnd;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get personalEventFieldLocation;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Remind before'**
  String get personalEventFieldReminder;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get personalEventFieldNote;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get personalEventFieldTime;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get personalEventReminderNone;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String personalEventReminderMinutes(int count);

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String personalEventReminderHours(int count);

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String personalEventReminderDays(int count);

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'reminder {value} before'**
  String personalEventRemindBefore(String value);

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get personalEventTitleRequired;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Must be after the start time'**
  String get personalEventEndBeforeStart;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get personalEventSave;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get personalEventCancel;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get personalEventDelete;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get personalEventEditAction;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String personalEventDeleteTitle(String title);

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'This personal event will be removed from your calendar.'**
  String get personalEventDeleteMessage;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Personal event saved'**
  String get personalEventSavedMessage;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Personal event deleted'**
  String get personalEventDeletedMessage;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the personal event. Please try again.'**
  String get personalEventSaveError;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the personal event. Please try again.'**
  String get personalEventDeleteError;

  /// Personal events in student/teacher schedules
  ///
  /// In en, this message translates to:
  /// **'This personal event no longer exists.'**
  String get personalEventGone;

  /// Teacher quiz/exercise manage: teacherQuizManageMore
  ///
  /// In en, this message translates to:
  /// **'Quiz actions'**
  String get teacherQuizManageMore;

  /// Teacher quiz/exercise manage: teacherQuizManageDuplicate
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get teacherQuizManageDuplicate;

  /// Teacher quiz/exercise manage: teacherQuizManageDuplicateHint
  ///
  /// In en, this message translates to:
  /// **'Create a copy to edit separately'**
  String get teacherQuizManageDuplicateHint;

  /// Teacher quiz/exercise manage: teacherQuizManageDelete
  ///
  /// In en, this message translates to:
  /// **'Delete quiz'**
  String get teacherQuizManageDelete;

  /// Teacher quiz/exercise manage: teacherQuizManageDeleteHint
  ///
  /// In en, this message translates to:
  /// **'Removes it from lessons, attempts are lost'**
  String get teacherQuizManageDeleteHint;

  /// Teacher quiz/exercise manage: teacherQuizManageDuplicated
  ///
  /// In en, this message translates to:
  /// **'Copy created. You are now editing the copy.'**
  String get teacherQuizManageDuplicated;

  /// Teacher quiz/exercise manage: teacherQuizManageDuplicateFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t duplicate'**
  String get teacherQuizManageDuplicateFailed;

  /// Teacher quiz/exercise manage: teacherQuizManageDeleteFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete'**
  String get teacherQuizManageDeleteFailed;

  /// Teacher quiz/exercise manage: teacherQuizManageDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String teacherQuizManageDeleteTitle(String title);

  /// Teacher quiz/exercise manage: teacherQuizManageDeleteBody
  ///
  /// In en, this message translates to:
  /// **'The quiz will be removed from the lessons using it. This can\'t be undone.'**
  String get teacherQuizManageDeleteBody;

  /// Teacher quiz/exercise manage: teacherQuizManageDeleteBodyAttempts
  ///
  /// In en, this message translates to:
  /// **'The quiz will be removed from the lessons using it and students won\'t be able to review {count} attempts anymore.'**
  String teacherQuizManageDeleteBodyAttempts(int count);

  /// Teacher quiz/exercise manage: teacherQuizManageErrPendingReview
  ///
  /// In en, this message translates to:
  /// **'The course is pending review. Withdraw the review request on the web and try again.'**
  String get teacherQuizManageErrPendingReview;

  /// Teacher quiz/exercise manage: teacherQuizManageErrContest
  ///
  /// In en, this message translates to:
  /// **'This quiz is used by a contest that is pending review, published or cancelled.'**
  String get teacherQuizManageErrContest;

  /// Teacher quiz/exercise manage: teacherQuizManageErrForbidden
  ///
  /// In en, this message translates to:
  /// **'Only the quiz creator, the course instructor or an admin can do this.'**
  String get teacherQuizManageErrForbidden;

  /// Teacher quiz/exercise manage: teacherQuizManageErrLessonLocked
  ///
  /// In en, this message translates to:
  /// **'The lesson is locked, so the quiz can\'t be changed yet.'**
  String get teacherQuizManageErrLessonLocked;

  /// Teacher quiz/exercise manage: teacherExerciseManageMore
  ///
  /// In en, this message translates to:
  /// **'Exercise actions'**
  String get teacherExerciseManageMore;

  /// Teacher quiz/exercise manage: teacherExerciseManageDelete
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get teacherExerciseManageDelete;

  /// Teacher quiz/exercise manage: teacherExerciseManageDeleteHint
  ///
  /// In en, this message translates to:
  /// **'Students can no longer open it'**
  String get teacherExerciseManageDeleteHint;

  /// Teacher quiz/exercise manage: teacherExerciseManageDeleteTitle
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String teacherExerciseManageDeleteTitle(String title);

  /// Teacher quiz/exercise manage: teacherExerciseManageDeleteBody
  ///
  /// In en, this message translates to:
  /// **'Students won\'t be able to open this exercise in the lessons using it. Submissions are kept on the system.'**
  String get teacherExerciseManageDeleteBody;

  /// Teacher quiz/exercise manage: teacherExerciseManageDeleteFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the exercise'**
  String get teacherExerciseManageDeleteFailed;

  /// Teacher quiz/exercise manage: teacherExerciseManageEditTest
  ///
  /// In en, this message translates to:
  /// **'Edit test {number}'**
  String teacherExerciseManageEditTest(int number);

  /// Teacher quiz/exercise manage: teacherExerciseManageRegradeNote
  ///
  /// In en, this message translates to:
  /// **'Editing a test regrades submitted work.'**
  String get teacherExerciseManageRegradeNote;

  /// Teacher quiz/exercise manage: teacherExerciseManageSubmissionsTab
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get teacherExerciseManageSubmissionsTab;

  /// Teacher quiz/exercise manage: teacherExerciseManageNoSubmissions
  ///
  /// In en, this message translates to:
  /// **'No student has submitted this exercise yet.'**
  String get teacherExerciseManageNoSubmissions;

  /// Teacher quiz/exercise manage: teacherExerciseManageSubmissionCount
  ///
  /// In en, this message translates to:
  /// **'{count} submissions · newest first'**
  String teacherExerciseManageSubmissionCount(int count);

  /// Teacher quiz/exercise manage: teacherExerciseManageTests
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} tests'**
  String teacherExerciseManageTests(int passed, int total);

  /// Teacher quiz/exercise manage: teacherExerciseManageSubmissionTitle
  ///
  /// In en, this message translates to:
  /// **'Submission · {name}'**
  String teacherExerciseManageSubmissionTitle(String name);

  /// Teacher quiz/exercise manage: teacherExerciseManageStudent
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teacherExerciseManageStudent;

  /// Teacher quiz/exercise manage: teacherExerciseManageResult
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get teacherExerciseManageResult;

  /// Teacher quiz/exercise manage: teacherExerciseManageRun
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get teacherExerciseManageRun;

  /// Teacher quiz/exercise manage: teacherExerciseManageLanguage
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get teacherExerciseManageLanguage;

  /// Teacher quiz/exercise manage: teacherExerciseManageSubmittedAt
  ///
  /// In en, this message translates to:
  /// **'Submitted at'**
  String get teacherExerciseManageSubmittedAt;

  /// Teacher quiz/exercise manage: teacherExerciseManageErrorOutput
  ///
  /// In en, this message translates to:
  /// **'Error message'**
  String get teacherExerciseManageErrorOutput;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictAccepted
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get teacherExerciseManageVerdictAccepted;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictWrong
  ///
  /// In en, this message translates to:
  /// **'Wrong answer'**
  String get teacherExerciseManageVerdictWrong;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictTime
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get teacherExerciseManageVerdictTime;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictMemory
  ///
  /// In en, this message translates to:
  /// **'Memory limit'**
  String get teacherExerciseManageVerdictMemory;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictCompile
  ///
  /// In en, this message translates to:
  /// **'Compile error'**
  String get teacherExerciseManageVerdictCompile;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictRuntime
  ///
  /// In en, this message translates to:
  /// **'Runtime error'**
  String get teacherExerciseManageVerdictRuntime;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictPending
  ///
  /// In en, this message translates to:
  /// **'Grading'**
  String get teacherExerciseManageVerdictPending;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictSystem
  ///
  /// In en, this message translates to:
  /// **'Judge unavailable'**
  String get teacherExerciseManageVerdictSystem;

  /// Teacher quiz/exercise manage: teacherExerciseManageVerdictOther
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get teacherExerciseManageVerdictOther;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Request extension'**
  String get studentExtensionRequestButton;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Request an extension'**
  String get studentExtensionSheetTitle;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Current due date: {date}'**
  String studentExtensionCurrentDue(String date);

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extend until'**
  String get studentExtensionUntilLabel;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Up to 30 days after the current due date'**
  String get studentExtensionUntilHint;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get studentExtensionReasonLabel;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for the extension'**
  String get studentExtensionReasonRequired;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Your teacher reviews it in their to-do list. You\'ll be notified of the result.'**
  String get studentExtensionReviewNote;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get studentExtensionSend;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extension request sent'**
  String get studentExtensionSent;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extension pending review'**
  String get studentExtensionPendingTitle;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Until {until} · sent {sent}'**
  String studentExtensionPendingDetail(String until, String sent);

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extension approved'**
  String get studentExtensionApprovedTitle;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Approved until {date}'**
  String studentExtensionApprovedDetail(String date);

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extension declined'**
  String get studentExtensionRejectedTitle;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'\"{note}\" · You can request again.'**
  String studentExtensionRejectedNote(String note);

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'No note from your teacher. You can request again.'**
  String get studentExtensionRejectedNoNote;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Extended'**
  String get studentExtensionExtendedChip;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'You can extend at most 30 days after the current due date'**
  String get studentExtensionErrorTooLong;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'The new date must be after the current due date and in the future'**
  String get studentExtensionErrorUntil;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'You already have a pending request for this assignment'**
  String get studentExtensionErrorExists;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'This assignment has no due date, so no extension is needed'**
  String get studentExtensionErrorNoDeadline;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'The class is archived, so requests are closed'**
  String get studentExtensionErrorArchived;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Only students in this class can request an extension'**
  String get studentExtensionErrorForbidden;

  /// Student assignment extension
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the request. Try again later.'**
  String get studentExtensionErrorGeneric;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'can see {items}'**
  String parentPermSummary(String items);

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'can\'t see your data'**
  String get parentPermSummaryNone;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'progress'**
  String get parentPermItemProgress;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'grades'**
  String get parentPermItemGrades;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'attendance'**
  String get parentPermItemAttendance;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'linked since {date}'**
  String parentPermLinkedSince(String date);

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'See learning progress'**
  String get parentPermProgressTitle;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Lessons completed, streak, study time'**
  String get parentPermProgressSub;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'See grades'**
  String get parentPermGradesTitle;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Assignment, quiz and final grades'**
  String get parentPermGradesSub;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'See attendance'**
  String get parentPermAttendanceTitle;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Present, absent or late in each class'**
  String get parentPermAttendanceSub;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Your parent manages this account'**
  String get parentPermMinorTitle;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'You\'re under 18, so you can only turn permissions on, not off.'**
  String get parentPermMinorText;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Parent\'s access saved.'**
  String get parentPermSaved;

  /// Student parent permissions
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the permissions. Try again later.'**
  String get parentPermSaveFailed;

  /// Leave review: substitute search hint
  ///
  /// In en, this message translates to:
  /// **'Search teachers'**
  String get teacherSubstituteSearchHint;

  /// Leave review: candidate has another session at the same time
  ///
  /// In en, this message translates to:
  /// **'Busy at this time'**
  String get teacherSubstituteBusy;

  /// Leave review: substitute search empty
  ///
  /// In en, this message translates to:
  /// **'No matching teachers'**
  String get teacherSubstituteNoResults;

  /// Class teachers menu: promote assistant
  ///
  /// In en, this message translates to:
  /// **'Make primary teacher'**
  String get teacherRoleMakePrimary;

  /// Class teachers menu: subtitle naming the current primary teacher
  ///
  /// In en, this message translates to:
  /// **'{name} will become an assistant'**
  String teacherRoleMakePrimaryHint(String name);

  /// Class teachers menu: remove teacher
  ///
  /// In en, this message translates to:
  /// **'Remove from class'**
  String get teacherRoleRemove;

  /// Confirm promoting a teacher
  ///
  /// In en, this message translates to:
  /// **'Make {name} the primary teacher?'**
  String teacherRoleConfirmTitle(String name);

  /// Confirm promoting a teacher: body
  ///
  /// In en, this message translates to:
  /// **'{name} will become an assistant of {className}.'**
  String teacherRoleConfirmMessage(String name, String className);

  /// Confirm promoting when class has no primary teacher
  ///
  /// In en, this message translates to:
  /// **'This teacher will become the primary teacher of {className}.'**
  String teacherRoleConfirmNoPrimary(String className);

  /// Confirm promoting a teacher: button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get teacherRoleConfirm;

  /// Snackbar after promoting
  ///
  /// In en, this message translates to:
  /// **'Primary teacher updated'**
  String get teacherRolePromoted;

  /// Error PRIMARY_TEACHER_FORBIDDEN
  ///
  /// In en, this message translates to:
  /// **'Only organization admins can change the primary teacher.'**
  String get teacherRoleForbidden;

  /// Error PERSONAL_CLASS_ASSISTANT_ONLY
  ///
  /// In en, this message translates to:
  /// **'Personal classes cannot change the primary teacher.'**
  String get teacherRolePersonalOnly;

  /// Nonblocking recommendation to use a larger screen for code exercises
  ///
  /// In en, this message translates to:
  /// **'For a more comfortable coding experience on a larger screen, use the web version.'**
  String get codeWebRecommendation;

  /// No description provided for @teacherRoomNone.
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get teacherRoomNone;

  /// No description provided for @teacherRoomInherited.
  ///
  /// In en, this message translates to:
  /// **'Use class room'**
  String get teacherRoomInherited;

  /// No description provided for @teacherRoomChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose room'**
  String get teacherRoomChoose;

  /// No description provided for @teacherRoomLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load rooms'**
  String get teacherRoomLoadFailed;

  /// No description provided for @teacherRoomUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Current room unavailable'**
  String get teacherRoomUnavailable;

  /// No description provided for @teacherGenerateSummary.
  ///
  /// In en, this message translates to:
  /// **'Created {created} sessions; skipped {skipped}'**
  String teacherGenerateSummary(int created, int skipped);

  /// No description provided for @teacherGenerateSkippedRoomBusy.
  ///
  /// In en, this message translates to:
  /// **'Room already booked'**
  String get teacherGenerateSkippedRoomBusy;

  /// No description provided for @teacherGenerateSkippedOverlap.
  ///
  /// In en, this message translates to:
  /// **'Schedule overlap'**
  String get teacherGenerateSkippedOverlap;

  /// No description provided for @teacherGenerateSkippedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Session already exists'**
  String get teacherGenerateSkippedDuplicate;

  /// No description provided for @teacherGenerateSkippedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled'**
  String get teacherGenerateSkippedCancelled;

  /// No description provided for @teacherGenerateSkippedUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not generate session'**
  String get teacherGenerateSkippedUnknown;

  /// No description provided for @studentLiveAssignmentsMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentLiveAssignmentsMore;

  /// No description provided for @teacherLiveRoomCloseWarning.
  ///
  /// In en, this message translates to:
  /// **'Session ended, but some participants may still be connected.'**
  String get teacherLiveRoomCloseWarning;

  /// No description provided for @teacherStartNowSessionGone.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer running. Close this sheet and start a new session.'**
  String get teacherStartNowSessionGone;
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
      <String>['de', 'en', 'pt', 'uk', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
