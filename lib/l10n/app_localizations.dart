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
  /// **'40Study'**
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
  /// **'Resend in {seconds}s'**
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

  /// No description provided for @parentOverview.
  ///
  /// In en, this message translates to:
  /// **'Parent Overview'**
  String get parentOverview;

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

  /// No description provided for @parentPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get parentPayment;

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

  /// No description provided for @parentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get parentSchedule;

  /// No description provided for @parentConfirmLink.
  ///
  /// In en, this message translates to:
  /// **'Confirm link'**
  String get parentConfirmLink;

  /// No description provided for @parentEditInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit info'**
  String get parentEditInfo;

  /// No description provided for @parentEditComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Edit info - Coming soon'**
  String get parentEditComingSoon;

  /// No description provided for @parentContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get parentContactSupport;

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

  /// No description provided for @parentLinkFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your child\'s student account email. Your child needs to sign in and confirm before you can see their learning progress.'**
  String get parentLinkFormDescription;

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

  /// No description provided for @parentLinkNoSentRequests.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any link requests yet.'**
  String get parentLinkNoSentRequests;

  /// No description provided for @parentLinkSentRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent requests'**
  String get parentLinkSentRequestsTitle;

  /// No description provided for @parentLinkStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your child to confirm'**
  String get parentLinkStatusPending;

  /// No description provided for @parentLinkStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Your child confirmed'**
  String get parentLinkStatusAccepted;

  /// No description provided for @parentLinkStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Your child declined'**
  String get parentLinkStatusRejected;

  /// No description provided for @parentLinkStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get parentLinkStatusCancelled;

  /// No description provided for @parentLinkStatusWithDate.
  ///
  /// In en, this message translates to:
  /// **'{status} on {date}'**
  String parentLinkStatusWithDate(String status, String date);

  /// No description provided for @parentLinkSentOn.
  ///
  /// In en, this message translates to:
  /// **'sent {date}'**
  String parentLinkSentOn(String date);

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

  /// No description provided for @parentChildFallbackName.
  ///
  /// In en, this message translates to:
  /// **'your child'**
  String get parentChildFallbackName;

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

  /// No description provided for @parentLearningEnrolledCourses.
  ///
  /// In en, this message translates to:
  /// **'{count} enrolled courses'**
  String parentLearningEnrolledCourses(int count);

  /// No description provided for @parentLearningFollowEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Follow the courses your child is enrolled in'**
  String get parentLearningFollowEnrolled;

  /// No description provided for @parentLearningNoEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Not enrolled in any course yet'**
  String get parentLearningNoEnrolled;

  /// No description provided for @parentLearningAverageProgress.
  ///
  /// In en, this message translates to:
  /// **'Average progress {percent}% across courses'**
  String parentLearningAverageProgress(int percent);

  /// No description provided for @parentHomeChildrenSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'The children list may not be up to date.'**
  String get parentHomeChildrenSyncFailed;

  /// No description provided for @parentAnalyticsNoFinalScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'No final score data yet'**
  String get parentAnalyticsNoFinalScoreTitle;

  /// No description provided for @parentAnalyticsNoFinalScoreMessage.
  ///
  /// In en, this message translates to:
  /// **'The average score will appear once teachers enter final scores for your child\'s class.'**
  String get parentAnalyticsNoFinalScoreMessage;

  /// No description provided for @parentAnalyticsNoReportLabel.
  ///
  /// In en, this message translates to:
  /// **'No report label yet'**
  String get parentAnalyticsNoReportLabel;

  /// No description provided for @parentAnalyticsNoAutoInsight.
  ///
  /// In en, this message translates to:
  /// **'No automatic feedback for {name} yet.'**
  String parentAnalyticsNoAutoInsight(String name);

  /// No description provided for @parentDemoDataBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get parentDemoDataBadge;

  /// No description provided for @parentAnalyticsFinalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get parentAnalyticsFinalScore;

  /// No description provided for @parentNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get parentNoData;

  /// No description provided for @parentAnalyticsAverageScorePrefix.
  ///
  /// In en, this message translates to:
  /// **'Avg: '**
  String get parentAnalyticsAverageScorePrefix;

  /// No description provided for @parentPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get parentPleaseTryAgain;

  /// No description provided for @parentInboxPraiseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sending praise isn\'t available yet.'**
  String get parentInboxPraiseUnavailable;

  /// No description provided for @parentInboxPraiseSimulationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t simulate the praise.'**
  String get parentInboxPraiseSimulationFailed;

  /// No description provided for @parentInboxPraiseSimulated.
  ///
  /// In en, this message translates to:
  /// **'Praise simulated'**
  String get parentInboxPraiseSimulated;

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

  /// No description provided for @parentInsightEncouragementSent.
  ///
  /// In en, this message translates to:
  /// **'Encouragement sent'**
  String get parentInsightEncouragementSent;

  /// No description provided for @parentInsightSimulatingPraise.
  ///
  /// In en, this message translates to:
  /// **'Simulating praise...'**
  String get parentInsightSimulatingPraise;

  /// No description provided for @parentInsightSendPraise.
  ///
  /// In en, this message translates to:
  /// **'Send praise to {name}'**
  String parentInsightSendPraise(String name);

  /// No description provided for @parentInsightSimulatePraise.
  ///
  /// In en, this message translates to:
  /// **'Simulate praise for {name}'**
  String parentInsightSimulatePraise(String name);

  /// No description provided for @parentLabelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{label} (unavailable)'**
  String parentLabelUnavailable(String label);

  /// No description provided for @parentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get parentUnavailable;

  /// No description provided for @parentClassNoData.
  ///
  /// In en, this message translates to:
  /// **'No class data yet'**
  String get parentClassNoData;

  /// No description provided for @parentClassShare.
  ///
  /// In en, this message translates to:
  /// **'Share class'**
  String get parentClassShare;

  /// No description provided for @parentClassRules.
  ///
  /// In en, this message translates to:
  /// **'Class rules'**
  String get parentClassRules;

  /// No description provided for @parentClassNoDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'No class details yet'**
  String get parentClassNoDetailTitle;

  /// No description provided for @parentClassNoDetailMessage.
  ///
  /// In en, this message translates to:
  /// **'The system doesn\'t provide {name}\'s session schedule, attendance and class grades to parents yet.'**
  String parentClassNoDetailMessage(String name);

  /// No description provided for @parentClassViewLesson.
  ///
  /// In en, this message translates to:
  /// **'View lesson'**
  String get parentClassViewLesson;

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

  /// No description provided for @parentCourseShare.
  ///
  /// In en, this message translates to:
  /// **'Share course'**
  String get parentCourseShare;

  /// No description provided for @parentCourseSave.
  ///
  /// In en, this message translates to:
  /// **'Save course'**
  String get parentCourseSave;

  /// No description provided for @parentCourseNoRecommendation.
  ///
  /// In en, this message translates to:
  /// **'No recommended course data for your child yet.'**
  String get parentCourseNoRecommendation;

  /// No description provided for @parentCourseRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get parentCourseRegister;

  /// No description provided for @parentCourseRefundGuarantee.
  ///
  /// In en, this message translates to:
  /// **'Tuition refund guarantee'**
  String get parentCourseRefundGuarantee;

  /// No description provided for @parentCourseConsultation.
  ///
  /// In en, this message translates to:
  /// **'1-on-1 consultation'**
  String get parentCourseConsultation;

  /// No description provided for @parentReportShare.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get parentReportShare;

  /// No description provided for @parentReportDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF report'**
  String get parentReportDownloadPdf;

  /// No description provided for @parentInsightsNoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'No analytics for {name} yet'**
  String parentInsightsNoDataTitle(String name);

  /// No description provided for @parentInsightsNoDataMessage.
  ///
  /// In en, this message translates to:
  /// **'The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.'**
  String get parentInsightsNoDataMessage;

  /// No description provided for @parentInsightsRequestPractice.
  ///
  /// In en, this message translates to:
  /// **'Request personalized practice'**
  String get parentInsightsRequestPractice;

  /// No description provided for @parentInsightsBookMeeting.
  ///
  /// In en, this message translates to:
  /// **'Book a 15-minute meeting'**
  String get parentInsightsBookMeeting;

  /// No description provided for @parentInsightsMeetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Via Google Meet on the weekend'**
  String get parentInsightsMeetingSubtitle;

  /// No description provided for @parentAdvancedFilter.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get parentAdvancedFilter;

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

  /// No description provided for @parentRoadmapConsultShort.
  ///
  /// In en, this message translates to:
  /// **'Roadmap consultation'**
  String get parentRoadmapConsultShort;

  /// No description provided for @parentRoadmapConsult.
  ///
  /// In en, this message translates to:
  /// **'Learning roadmap consultation for your child'**
  String get parentRoadmapConsult;

  /// No description provided for @parentCallHotline.
  ///
  /// In en, this message translates to:
  /// **'Call hotline'**
  String get parentCallHotline;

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

  /// No description provided for @parentHomeworkDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA – not your child\'s real assignment'**
  String get parentHomeworkDemoBanner;

  /// No description provided for @parentHomeworkDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String parentHomeworkDueDateLabel(String date);

  /// No description provided for @parentHomeworkGradedResult.
  ///
  /// In en, this message translates to:
  /// **'GRADED RESULT'**
  String get parentHomeworkGradedResult;

  /// No description provided for @parentHomeworkTeacherFeedback.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s feedback:'**
  String get parentHomeworkTeacherFeedback;

  /// No description provided for @parentHomeworkRequirements.
  ///
  /// In en, this message translates to:
  /// **'ASSIGNMENT REQUIREMENTS'**
  String get parentHomeworkRequirements;

  /// No description provided for @parentHomeworkNoRequirements.
  ///
  /// In en, this message translates to:
  /// **'No assignment description available for parents yet.'**
  String get parentHomeworkNoRequirements;

  /// No description provided for @parentHomeworkTeacherAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments from the teacher:'**
  String get parentHomeworkTeacherAttachments;

  /// No description provided for @parentHomeworkChildSubmission.
  ///
  /// In en, this message translates to:
  /// **'YOUR CHILD\'S SUBMISSION'**
  String get parentHomeworkChildSubmission;

  /// No description provided for @parentHomeworkClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class: {name}'**
  String parentHomeworkClassLabel(String name);

  /// No description provided for @parentHomeworkTeacherShort.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {name}'**
  String parentHomeworkTeacherShort(String name);

  /// No description provided for @parentHomeworkSubmissionCount.
  ///
  /// In en, this message translates to:
  /// **'Submissions: {count}'**
  String parentHomeworkSubmissionCount(int count);

  /// No description provided for @parentHomeworkSubmissionStatus.
  ///
  /// In en, this message translates to:
  /// **'SUBMISSION STATUS'**
  String get parentHomeworkSubmissionStatus;

  /// No description provided for @parentHomeworkTeacherLabel.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {name}'**
  String parentHomeworkTeacherLabel(String name);

  /// No description provided for @parentHomeworkFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get parentHomeworkFilterAll;

  /// No description provided for @parentHomeworkFilterUrgent.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get parentHomeworkFilterUrgent;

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

  /// No description provided for @parentDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get parentDetails;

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

  /// No description provided for @parentProgressEnrolledCourses.
  ///
  /// In en, this message translates to:
  /// **'ENROLLED COURSES'**
  String get parentProgressEnrolledCourses;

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

  /// No description provided for @parentCourseSessions.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sessions'**
  String parentCourseSessions(int done, int total);

  /// No description provided for @parentPreviewDataDefault.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA — figures are for preview only, not real learning results.'**
  String get parentPreviewDataDefault;

  /// No description provided for @parentPaymentSimulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate payment'**
  String get parentPaymentSimulate;

  /// No description provided for @parentPaymentCheckoutDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO — payment is simulated only, no real transaction is created.'**
  String get parentPaymentCheckoutDemoBanner;

  /// No description provided for @parentPaymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Online payment isn\'t available yet.'**
  String get parentPaymentUnavailable;

  /// No description provided for @parentPaymentMethodsDemo.
  ///
  /// In en, this message translates to:
  /// **'SIMULATED METHODS'**
  String get parentPaymentMethodsDemo;

  /// No description provided for @parentPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT METHODS'**
  String get parentPaymentMethods;

  /// No description provided for @parentPaymentVietQrDemo.
  ///
  /// In en, this message translates to:
  /// **'Simulated VietQR'**
  String get parentPaymentVietQrDemo;

  /// No description provided for @parentPaymentHistoryDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA — transactions are for preview only, not real payments.'**
  String get parentPaymentHistoryDemoBanner;

  /// No description provided for @parentPaymentHistoryEmptyForChild.
  ///
  /// In en, this message translates to:
  /// **'No transactions for {name} in {year}'**
  String parentPaymentHistoryEmptyForChild(String name, String year);

  /// No description provided for @parentPaymentHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions in {year}'**
  String parentPaymentHistoryEmpty(String year);

  /// No description provided for @parentPaymentReceiptPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF receipt'**
  String get parentPaymentReceiptPdf;

  /// No description provided for @parentPaymentInvoiceCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invoice code copied: {code}'**
  String parentPaymentInvoiceCodeCopied(String code);

  /// No description provided for @parentPaymentInvoiceCodeCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the invoice code.'**
  String get parentPaymentInvoiceCodeCopyFailed;

  /// No description provided for @parentPaymentSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Tuition & accounting support'**
  String get parentPaymentSupportTitle;

  /// No description provided for @parentPaymentSupportMessage.
  ///
  /// In en, this message translates to:
  /// **'Please contact the Finance & Accounting office via these channels:'**
  String get parentPaymentSupportMessage;

  /// No description provided for @parentPaymentAccountingHotline.
  ///
  /// In en, this message translates to:
  /// **'Accounting hotline'**
  String get parentPaymentAccountingHotline;

  /// No description provided for @parentPaymentAccountingHotlineHours.
  ///
  /// In en, this message translates to:
  /// **'1900 6868 (Press 2) — 08:00 - 18:00'**
  String get parentPaymentAccountingHotlineHours;

  /// No description provided for @parentPaymentModeOffline.
  ///
  /// In en, this message translates to:
  /// **'Mode: Offline'**
  String get parentPaymentModeOffline;

  /// No description provided for @parentPaymentModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Mode: Online'**
  String get parentPaymentModeOnline;

  /// No description provided for @parentPaymentShareTuition.
  ///
  /// In en, this message translates to:
  /// **'Share tuition information'**
  String get parentPaymentShareTuition;

  /// No description provided for @parentPaymentInvoiceDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA — invoice is for preview only, not a real charge.'**
  String get parentPaymentInvoiceDemoBanner;

  /// No description provided for @parentPaymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get parentPaymentReceipt;

  /// No description provided for @parentPaymentReceiptOfPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get parentPaymentReceiptOfPayment;

  /// No description provided for @parentPaymentViewDownload.
  ///
  /// In en, this message translates to:
  /// **'View/Download'**
  String get parentPaymentViewDownload;

  /// No description provided for @parentPaymentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load tuition data.'**
  String get parentPaymentLoadFailed;

  /// No description provided for @parentPaymentUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The app doesn\'t support looking up and paying tuition yet. Please contact the school for your child\'s tuition status.'**
  String get parentPaymentUnavailableMessage;

  /// No description provided for @parentPaymentPayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Pay (unavailable)'**
  String get parentPaymentPayUnavailable;

  /// No description provided for @parentPaymentDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA — invoices and transactions are for preview only, not real tuition.'**
  String get parentPaymentDemoBanner;

  /// No description provided for @parentPaymentViewEReceipt.
  ///
  /// In en, this message translates to:
  /// **'View e-receipt (PDF)'**
  String get parentPaymentViewEReceipt;

  /// No description provided for @parentPaymentResultDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO RESULT — no real transaction, no money was recorded.'**
  String get parentPaymentResultDemoBanner;

  /// No description provided for @parentCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get parentCopied;

  /// No description provided for @parentCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy.'**
  String get parentCopyFailed;

  /// No description provided for @parentPaymentVatInvoiceTaxCode.
  ///
  /// In en, this message translates to:
  /// **'VAT invoice (Tax code)'**
  String get parentPaymentVatInvoiceTaxCode;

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

  /// No description provided for @parentSendNotice.
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get parentSendNotice;

  /// No description provided for @parentChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get parentChat;

  /// No description provided for @parentSendReview.
  ///
  /// In en, this message translates to:
  /// **'Send review'**
  String get parentSendReview;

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

  /// No description provided for @parentAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get parentAddToCalendar;

  /// No description provided for @parentSyllabusDetails.
  ///
  /// In en, this message translates to:
  /// **'Syllabus details'**
  String get parentSyllabusDetails;

  /// No description provided for @parentReportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Report a question'**
  String get parentReportQuestion;

  /// No description provided for @parentMaterialNoLink.
  ///
  /// In en, this message translates to:
  /// **'Material {name} has no download link yet (unavailable).'**
  String parentMaterialNoLink(String name);

  /// No description provided for @parentProgressAverageOf.
  ///
  /// In en, this message translates to:
  /// **'Average of {count} courses'**
  String parentProgressAverageOf(int count);

  /// No description provided for @parentProgressAverageOfLoaded.
  ///
  /// In en, this message translates to:
  /// **'Average of {loaded}/{total} loaded courses'**
  String parentProgressAverageOfLoaded(int loaded, int total);

  /// No description provided for @parentCourseDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get parentCourseDefaultName;

  /// No description provided for @parentNoInstructor.
  ///
  /// In en, this message translates to:
  /// **'No instructor yet'**
  String get parentNoInstructor;

  /// No description provided for @parentCourseStudying.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get parentCourseStudying;

  /// No description provided for @parentAnalyticsFinalScoreClasses.
  ///
  /// In en, this message translates to:
  /// **'Final scores · {count, plural, =1{1 class} other{{count} classes}}'**
  String parentAnalyticsFinalScoreClasses(int count);

  /// No description provided for @parentAnalyticsGradedClasses.
  ///
  /// In en, this message translates to:
  /// **'Graded scores · {count, plural, =1{1 class} other{{count} classes}}'**
  String parentAnalyticsGradedClasses(int count);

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

  /// No description provided for @parentAlertPartialMeta.
  ///
  /// In en, this message translates to:
  /// **'The assignment list isn\'t fully loaded'**
  String get parentAlertPartialMeta;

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
  /// **'{count} classes'**
  String parentLearningClassCount(int count);

  /// No description provided for @parentLearningFollowClasses.
  ///
  /// In en, this message translates to:
  /// **'Follow the classes your child is taking'**
  String get parentLearningFollowClasses;

  /// No description provided for @parentLearningNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes yet'**
  String get parentLearningNoClasses;

  /// No description provided for @parentLearningPickClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get parentLearningPickClass;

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

  /// No description provided for @parentClassTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get parentClassTeaching;

  /// No description provided for @parentClassScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Regular schedule'**
  String get parentClassScheduleLabel;

  /// No description provided for @parentClassNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No regular schedule'**
  String get parentClassNoSchedule;

  /// No description provided for @parentClassProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'PROGRESS & RESULTS'**
  String get parentClassProgressTitle;

  /// No description provided for @parentClassMetricSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions ({percent}% done)'**
  String parentClassMetricSessions(int percent);

  /// No description provided for @parentClassMetricAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentClassMetricAttendance;

  /// No description provided for @parentClassMetricAverage.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get parentClassMetricAverage;

  /// No description provided for @parentClassSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'SESSIONS'**
  String get parentClassSessionsTitle;

  /// No description provided for @parentClassSessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String parentClassSessionCount(int count);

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

  /// No description provided for @parentInsightsNoPeriod.
  ///
  /// In en, this message translates to:
  /// **'No period data yet'**
  String get parentInsightsNoPeriod;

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

  /// No description provided for @parentInsightsNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get parentInsightsNotesTitle;

  /// No description provided for @parentInsightsNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No warnings in this period.'**
  String get parentInsightsNoNotes;

  /// No description provided for @parentInsightsSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'OVER THE PERIOD'**
  String get parentInsightsSeriesTitle;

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
  /// **'{count} lessons'**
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

  /// No description provided for @parentCourseReviews.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String parentCourseReviews(int count);

  /// No description provided for @parentCourseStudents.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String parentCourseStudents(int count);

  /// No description provided for @parentCourseObjectives.
  ///
  /// In en, this message translates to:
  /// **'WHAT YOUR CHILD WILL LEARN'**
  String get parentCourseObjectives;

  /// No description provided for @parentCourseSpecLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get parentCourseSpecLevel;

  /// No description provided for @parentCourseSpecLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get parentCourseSpecLessons;

  /// No description provided for @parentCourseSpecDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get parentCourseSpecDuration;

  /// No description provided for @parentCourseDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String parentCourseDurationMinutes(int count);

  /// No description provided for @parentCourseLevelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get parentCourseLevelBeginner;

  /// No description provided for @parentCourseLevelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get parentCourseLevelIntermediate;

  /// No description provided for @parentCourseLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get parentCourseLevelAdvanced;

  /// No description provided for @parentCourseLevelAll.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get parentCourseLevelAll;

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
  /// **'{points} points'**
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
  /// **'{count} participants'**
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

  /// Drawer section title for student extra features
  ///
  /// In en, this message translates to:
  /// **'Study & community'**
  String get drawerStudyCommunitySection;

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

  /// studentCourseHeroStudents
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String studentCourseHeroStudents(String count);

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
  /// **'You\'re sending too fast. Try again in {seconds} seconds.'**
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
  /// **'{count} members'**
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
  /// **'The group already has {count} members'**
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

  /// parentP3AnalyticsTitle
  ///
  /// In en, this message translates to:
  /// **'Learning analytics'**
  String get parentP3AnalyticsTitle;

  /// parentP3AnalyticsEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Study time and focus by period'**
  String get parentP3AnalyticsEntrySubtitle;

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

  /// parentP3ByBucketTitle
  ///
  /// In en, this message translates to:
  /// **'BREAKDOWN'**
  String get parentP3ByBucketTitle;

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

  /// parentP3AiReportTitle
  ///
  /// In en, this message translates to:
  /// **'Progress report'**
  String get parentP3AiReportTitle;

  /// parentP3AiReportEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Automatic notes on attendance, focus and progress'**
  String get parentP3AiReportEntrySubtitle;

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

  /// Insights inbox subtitle
  ///
  /// In en, this message translates to:
  /// **'Weekly learning trends for each child'**
  String get parentP1InsightsInboxSubtitle;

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

  /// parentP4HeaderCategory
  ///
  /// In en, this message translates to:
  /// **'ACADEMICS & FINANCE'**
  String get parentP4HeaderCategory;

  /// parentP4HeaderTitle
  ///
  /// In en, this message translates to:
  /// **'Tuition'**
  String get parentP4HeaderTitle;

  /// parentP4SummaryTitle
  ///
  /// In en, this message translates to:
  /// **'Tuition overview'**
  String get parentP4SummaryTitle;

  /// parentP4SummaryPaid
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get parentP4SummaryPaid;

  /// parentP4SummaryPending
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get parentP4SummaryPending;

  /// parentP4SummaryOverdue
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get parentP4SummaryOverdue;

  /// parentP4SummaryPartial
  ///
  /// In en, this message translates to:
  /// **'Only recent orders are counted. See the full list on the web.'**
  String get parentP4SummaryPartial;

  /// parentP4SectionPending
  ///
  /// In en, this message translates to:
  /// **'ORDERS AWAITING PAYMENT'**
  String get parentP4SectionPending;

  /// parentP4SectionRecent
  ///
  /// In en, this message translates to:
  /// **'RECENT ORDERS'**
  String get parentP4SectionRecent;

  /// parentP4AllOrders
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get parentP4AllOrders;

  /// parentP4Empty
  ///
  /// In en, this message translates to:
  /// **'No course orders yet.'**
  String get parentP4Empty;

  /// parentP4EmptyFiltered
  ///
  /// In en, this message translates to:
  /// **'No orders with this status.'**
  String get parentP4EmptyFiltered;

  /// parentP4PayOnWeb
  ///
  /// In en, this message translates to:
  /// **'Pay on the web'**
  String get parentP4PayOnWeb;

  /// parentP4PayOnWebHint
  ///
  /// In en, this message translates to:
  /// **'The app only shows tuition. Please sign in to 40Study on the web to pay.'**
  String get parentP4PayOnWebHint;

  /// parentP4ReceiptOnWeb
  ///
  /// In en, this message translates to:
  /// **'Download receipt on the web'**
  String get parentP4ReceiptOnWeb;

  /// parentP4ReceiptHint
  ///
  /// In en, this message translates to:
  /// **'The PDF receipt is available on the 40Study website, in your child\'s Tuition tab.'**
  String get parentP4ReceiptHint;

  /// parentP4OpenWebFailed
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser.'**
  String get parentP4OpenWebFailed;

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

  /// parentP4HintPending
  ///
  /// In en, this message translates to:
  /// **'This order is awaiting payment. You can pay for your child on the web.'**
  String get parentP4HintPending;

  /// parentP4HintSuccess
  ///
  /// In en, this message translates to:
  /// **'This order is paid and the course is in your child\'s account.'**
  String get parentP4HintSuccess;

  /// parentP4HintFailed
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled or expired. Your child needs to create a new order.'**
  String get parentP4HintFailed;

  /// parentP4HintUnknown
  ///
  /// In en, this message translates to:
  /// **'We are reconciling with the bank. If you already transferred, do not transfer again.'**
  String get parentP4HintUnknown;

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

  /// parentP4Detail
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get parentP4Detail;

  /// parentP4Courses
  ///
  /// In en, this message translates to:
  /// **'COURSES'**
  String get parentP4Courses;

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

  /// parentP4HoldUntil
  ///
  /// In en, this message translates to:
  /// **'Hold until'**
  String get parentP4HoldUntil;

  /// parentP4Reconciling
  ///
  /// In en, this message translates to:
  /// **'Reconciling with the bank. If you already transferred, do not transfer again.'**
  String get parentP4Reconciling;

  /// parentP4LatePayment
  ///
  /// In en, this message translates to:
  /// **'Payment arrived after the deadline. Support will refund it; do not pay again.'**
  String get parentP4LatePayment;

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

  /// parentP4CreatedAt
  ///
  /// In en, this message translates to:
  /// **'Created {time}'**
  String parentP4CreatedAt(String time);

  /// parentP4OrderCount
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String parentP4OrderCount(int count);

  /// parentP4PermissionDenied
  ///
  /// In en, this message translates to:
  /// **'{name} has not allowed parent payments yet, so tuition cannot be shown. Ask your child to enable \"Payments\" in the Family section of their account.'**
  String parentP4PermissionDenied(String name);

  /// parentP2SectionTitle
  ///
  /// In en, this message translates to:
  /// **'Learning tracking'**
  String get parentP2SectionTitle;

  /// parentP2AttendanceEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Sessions and attendance rate'**
  String get parentP2AttendanceEntrySubtitle;

  /// parentP2AbsenceEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Send and track absence requests'**
  String get parentP2AbsenceEntrySubtitle;

  /// parentP2AttendanceTitle
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get parentP2AttendanceTitle;

  /// parentP2AttendanceRate
  ///
  /// In en, this message translates to:
  /// **'Attendance rate'**
  String get parentP2AttendanceRate;

  /// parentP2AttendanceTotal
  ///
  /// In en, this message translates to:
  /// **'Total sessions'**
  String get parentP2AttendanceTotal;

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

  /// parentP2ShowingCount
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} sessions'**
  String parentP2ShowingCount(int shown, int total);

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

  /// parentP2AbsenceTitle
  ///
  /// In en, this message translates to:
  /// **'Absence requests'**
  String get parentP2AbsenceTitle;

  /// parentP2AbsenceCreate
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get parentP2AbsenceCreate;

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

  /// parentP2FormTitle
  ///
  /// In en, this message translates to:
  /// **'New absence request'**
  String get parentP2FormTitle;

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
  /// **'Only sessions that haven\'t started can be chosen. The class teacher will review it.'**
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

  /// parentP5TeacherContactsHint
  ///
  /// In en, this message translates to:
  /// **'Choose a teacher to start a conversation.'**
  String get parentP5TeacherContactsHint;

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

  /// Starts in minutes
  ///
  /// In en, this message translates to:
  /// **'Starts in {count} min'**
  String parentP1ScheduleStartsInMinutes(int count);

  /// Starts in hours
  ///
  /// In en, this message translates to:
  /// **'Starts in {count} h'**
  String parentP1ScheduleStartsInHours(int count);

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

  /// parentP2MessageTeacherSubtitle
  ///
  /// In en, this message translates to:
  /// **'Chat with your child\'s teachers'**
  String get parentP2MessageTeacherSubtitle;

  /// parentP4LoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get parentP4LoadMore;

  /// parentP4ReconcilingNote
  ///
  /// In en, this message translates to:
  /// **'{count} orders are being reconciled with the bank and are counted as awaiting payment.'**
  String parentP4ReconcilingNote(int count);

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

  /// Home upcoming section title
  ///
  /// In en, this message translates to:
  /// **'TODAY / NEXT'**
  String get parentP1UpcomingTitle;

  /// Session count
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String parentP1UpcomingSessionCount(int count);

  /// Upcoming load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the schedule right now'**
  String get parentP1UpcomingLoadFailed;

  /// Upcoming empty title
  ///
  /// In en, this message translates to:
  /// **'No upcoming sessions'**
  String get parentP1UpcomingEmptyTitle;

  /// Upcoming empty message
  ///
  /// In en, this message translates to:
  /// **'New sessions from your child\'s classes will appear here.'**
  String get parentP1UpcomingEmptyMessage;

  /// View full schedule link
  ///
  /// In en, this message translates to:
  /// **'View full schedule'**
  String get parentP1UpcomingViewFull;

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
