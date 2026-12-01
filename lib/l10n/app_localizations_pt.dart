// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => '40Study';

  @override
  String get itemsTitle => 'Artigos de Exemplo';

  @override
  String get emailsTitle => 'E-mails';

  @override
  String get launchesTitle => 'Lançamentos';

  @override
  String itemTitle(Object id) {
    return 'Artigo de Exemplo $id';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get dynamicColorSettingsItemTitle => 'Usar cores dinâmicas';

  @override
  String get dynamicColorSettingsItemDescription =>
      'Adaptar as cores do app ao papel de parede';

  @override
  String get darkThemeSettingsItemTitle => 'Modo de tema';

  @override
  String get darkThemeOnSettingsItemTitle => 'Escuro';

  @override
  String get darkThemeOffSettingsItemTitle => 'Claro';

  @override
  String get darkThemeFollowSystemSettingsItemTitle => 'Padrão do sistema';

  @override
  String get tryAgainButton => 'Tentar novamente';

  @override
  String get appearanceSettingsItem => 'Appearance';

  @override
  String get appearanceSettingsItemDescription =>
      'Dark theme dynamic color, languages';

  @override
  String get aboutSettingsItem => 'About';

  @override
  String get aboutSettingsItemDescription => 'Version, links, feedback';

  @override
  String missionTitle(Object mission) {
    return 'Missão: $mission';
  }

  @override
  String launchedAt(Object launchedAt) {
    return 'Lançado em: $launchedAt';
  }

  @override
  String rocket(Object rocketName, Object rocketType) {
    return 'Foguete: $rocketName ($rocketType)';
  }

  @override
  String daysSinceTodayTitle(Object days) {
    return 'Há $days dias';
  }

  @override
  String daysFromTodayTitle(Object days) {
    return 'Em $days dias';
  }

  @override
  String get themeTitle => 'Tema';

  @override
  String get systemThemeTitle => 'Tema do Sistema';

  @override
  String get lightThemeTitle => 'Tema Claro';

  @override
  String get darkThemeTitle => 'Tema Escuro';

  @override
  String get lightGoldThemeTitle => 'Tema Dourado Claro';

  @override
  String get darkGoldThemeTitle => 'Tema Dourado Escuro';

  @override
  String get lightMintThemeTitle => 'Tema Menta Claro';

  @override
  String get darkMintThemeTitle => 'Tema Menta Escuro';

  @override
  String get experimentalThemeTitle => 'Experimental Theme';

  @override
  String get itemDetailsTitle => 'Detalhes do Artigo';

  @override
  String get error => 'Erro';

  @override
  String get emptyList => 'Lista Vazia';

  @override
  String get tabHome => 'Início';

  @override
  String get tabSettings => 'Configurações';

  @override
  String get newsScreen => 'Notícias';

  @override
  String get disabledButtonTitle => 'Desativado';

  @override
  String get disabledRoundedButtonTitle => 'Desativado com Bordas Arredondadas';

  @override
  String get disabledWithIconButtonTitle => 'Desativado com Ícone';

  @override
  String get enabledButtonTitle => 'Ativado';

  @override
  String get borderRadiusButtonTitle => 'Raio da Borda';

  @override
  String get borderSideButtonTitle => 'Lado da Borda';

  @override
  String get iconButtonTitle => 'Com Ícone';

  @override
  String get iconAndPaddingButtonTitle => 'Com Ícone e Espaçamento';

  @override
  String get transparentButtonTitle => 'Transparente';

  @override
  String get missionTimeline => 'Cronograma da Missão';

  @override
  String get staticFireTest => 'Teste de Fogo Estático';

  @override
  String get launch => 'Lançamento';

  @override
  String get missionSuccess => 'Sucesso da Missão';

  @override
  String get objectivesCompleted => 'Objetivos Concluídos';

  @override
  String get missionSuccessful => 'Missão bem-sucedida';

  @override
  String get missionFailed => 'Missão falhou';

  @override
  String get allObjectivesCompleted => 'Todos os objetivos concluídos';

  @override
  String get objectivesNotMet => 'Objetivos da missão não alcançados';

  @override
  String get rocketTitle => 'Foguete';

  @override
  String get payload => 'Carga útil';

  @override
  String get orbit => 'Órbita';

  @override
  String get rocketDetails => 'Detalhes do Foguete';

  @override
  String get rocketName => 'Nome do Foguete';

  @override
  String get rocketType => 'Tipo';

  @override
  String get rocketBlock => 'Bloco';

  @override
  String get firstStage => '🚀 Primeiro Estágio';

  @override
  String get coreSerial => 'Número de Série do Núcleo';

  @override
  String get flight => 'Voo';

  @override
  String get landing => 'Pouso';

  @override
  String get landingSuccess => 'Pouso bem-sucedido';

  @override
  String get gridFins => 'Aletas de grade';

  @override
  String get landingLegs => 'Pernas de pouso';

  @override
  String get reused => 'Reutilizado';

  @override
  String get notAvailable => 'N/D';

  @override
  String get recoveryShips => 'Navios de Recuperação';

  @override
  String get payloadTitle => 'Carga útil';

  @override
  String get id => 'ID';

  @override
  String get type => 'Tipo';

  @override
  String get mass => 'Massa';

  @override
  String get manufacturer => 'Fabricante';

  @override
  String get nationality => 'Nacionalidade';

  @override
  String get customers => 'Clientes';

  @override
  String get missionOverview => 'Visão geral da missão';

  @override
  String get noDetails => 'Nenhum detalhe disponível';

  @override
  String get linksResources => 'Links e Recursos';

  @override
  String get watchVideo => 'Assistir Vídeo';

  @override
  String get wikipedia => 'Wikipédia';

  @override
  String get article => 'Artigo';

  @override
  String get reddit => 'Reddit';

  @override
  String get pressKit => 'Kit de Imprensa';

  @override
  String get launchSite => 'Local de Lançamento';

  @override
  String get siteIdLabel => 'ID do Local:';

  @override
  String flightNumber(Object number) {
    return 'Voo #$number';
  }

  @override
  String get rocketsTab => 'Foguetes';

  @override
  String get activeStatus => 'Ativa';

  @override
  String get retiredStatus => 'Aposentada';

  @override
  String successRate(Object percentage) {
    return '$percentage% de sucesso';
  }

  @override
  String get rocketsTitle => 'Foguetes';

  @override
  String get overview => 'Visão Geral';

  @override
  String get specifications => 'Especificações';

  @override
  String get payloadCapacity => 'Capacidade de Carga';

  @override
  String get engineDetails => 'Detalhes do Motor';

  @override
  String get heightLabel => 'Altura';

  @override
  String get diameterLabel => 'Diâmetro';

  @override
  String get massLabel => 'Massa';

  @override
  String get stagesLabel => 'Estágios';

  @override
  String get typeLabel => 'Tipo';

  @override
  String get versionLabel => 'Versão';

  @override
  String get numberLabel => 'Número';

  @override
  String get propellant1Label => 'Propelente 1';

  @override
  String get propellant2Label => 'Propelente 2';

  @override
  String get thrustSeaLevelLabel => 'Empuxo (nível do mar)';

  @override
  String get tons => 'toneladas';

  @override
  String get learnMore => 'Saiba mais';

  @override
  String get launchInformation => 'Informações do lançamento';

  @override
  String get launchMass => 'Massa do lançamento';

  @override
  String get launchVehicle => 'Veículo de lançamento';

  @override
  String get orbitalParameters => 'Parâmetros orbitais';

  @override
  String get millionKm => 'milhões km';

  @override
  String get missionDetails => 'Detalhes da missão';

  @override
  String get trackLive => 'Acompanhar ao vivo';

  @override
  String get marsDistance => 'Distância a Marte';

  @override
  String get earthDistance => 'Distância à Terra';

  @override
  String get currentSpeed => 'Velocidade Atual';

  @override
  String get orbitalPeriod => 'Período Orbital';

  @override
  String get unitDays => 'dias';

  @override
  String get unitKph => 'km/h';

  @override
  String launched(Object date) {
    return 'Lançado: $date';
  }

  @override
  String get roadsterTitle => 'Roadster';

  @override
  String get roadsterDescription => 'Tesla Roadster de Elon Musk';

  @override
  String get apoapsis => 'Apoápse';

  @override
  String get periapsis => 'Periápse';

  @override
  String get semiMajorAxis => 'Eixo semi-maior';

  @override
  String get eccentricity => 'Excentricidade';

  @override
  String get inclination => 'Inclinação';

  @override
  String get longitude => 'Longitude';

  @override
  String get core_status_active => 'ativo';

  @override
  String get core_status_lost => 'perdido';

  @override
  String get core_status_inactive => 'inativo';

  @override
  String get core_status_unknown => 'desconhecido';

  @override
  String get errorLoadingCores => 'Erro ao carregar núcleos';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get firstLaunch => 'Primeiro lançamento';

  @override
  String missions(Object count) {
    return '$count missões';
  }

  @override
  String reuses(Object count) {
    return '$count reutilizações';
  }

  @override
  String get unknown => 'Desconhecido';

  @override
  String get na => 'N/D';

  @override
  String get core_filter_status_all => 'Todos';

  @override
  String get core_filter_status_active => 'Ativo';

  @override
  String get core_filter_status_lost => 'Perdido';

  @override
  String get core_filter_status_inactive => 'Inativo';

  @override
  String get core_filter_status_unknown => 'Desconhecido';

  @override
  String get core_filter_search_hint => 'Pesquisar núcleos ou missões...';

  @override
  String noCoresFound(Object query) {
    return 'Nenhum núcleo encontrado para \"$query\"';
  }

  @override
  String blockLabel(Object blockNumber) {
    return 'Bloco $blockNumber';
  }

  @override
  String get spaceXCoresTitle => 'Núcleos Falcon da SpaceX';

  @override
  String get coresLabel => 'Núcleos';

  @override
  String get selectRoleTitle => 'Select Role';

  @override
  String get selectRoleSubtitle => 'Swipe to explore';

  @override
  String continueWithRole(Object role) {
    return 'Continue with $role';
  }

  @override
  String get tapToSelect => 'Tap to select';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get roleStudent => 'Student';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleOrganization => 'Organization';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginSubtitle => 'Welcome back';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Login';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Start your learning journey';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'Enter username';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Re-enter password';

  @override
  String get registerButton => 'Register';

  @override
  String get agreeToTerms => 'I agree to the';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get and => 'and';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get otpTitle => 'OTP Verification';

  @override
  String otpSubtitle(Object email) {
    return 'Enter the OTP sent to $email';
  }

  @override
  String get resendOtp => 'Resend code';

  @override
  String resendOtpIn(Object seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verifyButton => 'Verify';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordSubtitle => 'Enter email to receive recovery code';

  @override
  String get sendResetCode => 'Send Recovery Code';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get newPasswordHint => 'Enter new password';

  @override
  String get resetPasswordButton => 'Reset Password';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get dateOfBirthLabel => 'Date of Birth';

  @override
  String get bioLabel => 'Bio';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get currentPasswordLabel => 'Current Password';

  @override
  String get changePasswordButton => 'Change Password';

  @override
  String get securityTitle => 'Security';

  @override
  String get linkedAccounts => 'Linked Accounts';

  @override
  String get devices => 'Logged In Devices';

  @override
  String get logoutAllDevices => 'Logout All Devices';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorInvalidEmail => 'Invalid email address';

  @override
  String get errorPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get errorPasswordMismatch => 'Passwords do not match';

  @override
  String get errorInvalidOtp => 'Invalid OTP code';

  @override
  String get errorNetworkError => 'Network connection error';

  @override
  String get errorNetworkTimeout =>
      'The connection is too slow, please try again.';

  @override
  String get errorNetworkBadCertificate =>
      'The connection certificate is invalid.';

  @override
  String get errorUnknown => 'An error occurred';

  @override
  String get languageTitle => 'Language';

  @override
  String get students => 'Students';

  @override
  String get courses => 'Courses';

  @override
  String get rating => 'Rating';

  @override
  String get viewAll => 'View All';

  @override
  String get featuredCourses => 'Featured Courses';

  @override
  String get editCover => 'Edit Cover';

  @override
  String get xpPoints => 'XP Points';

  @override
  String get streak => 'Streak';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabAchievements => 'Achievements';

  @override
  String get tabChildren => 'Children';

  @override
  String get tabNotifications => 'Notifications';

  @override
  String joinedOn(Object date) {
    return 'Joined $date';
  }

  @override
  String get accountInfo => 'Account Information';

  @override
  String get notUpdated => 'Not updated';

  @override
  String get joinedDate => 'Joined Date';

  @override
  String get options => 'Options';

  @override
  String get switchRole => 'Switch Role';

  @override
  String get skills => 'Skills';

  @override
  String get interests => 'Interests';

  @override
  String get achievements => 'Achievements';

  @override
  String get contact => 'Contact';

  @override
  String get totalEarnings => 'Total Earnings';

  @override
  String get thisMonth => 'this month';

  @override
  String get parentOverview => 'Parent Overview';

  @override
  String get children => 'Children';

  @override
  String get notifications => 'Notifications';

  @override
  String get classes => 'Classes';

  @override
  String get passwordAndSecurity => 'Password & Security';

  @override
  String get loginSection => 'Login';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changePasswordHint =>
      'Use a strong password you don\'t use elsewhere';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get loggedOutAllDevices => 'Logged out all devices';

  @override
  String unlinkedAccount(Object provider) {
    return 'Unlinked $provider';
  }

  @override
  String get whereYouLoggedIn => 'Where you\'re logged in';

  @override
  String get logoutAll => 'Logout All';

  @override
  String get advanced => 'Advanced';

  @override
  String get securityEmails => 'Security notification emails';

  @override
  String get securityEmailsHint => 'View official emails from us';

  @override
  String get activityHistory => 'Activity history';

  @override
  String get activityHistoryHint => 'View all account-related actions';

  @override
  String accountId(Object id) {
    return 'Account ID: $id';
  }

  @override
  String get logoutAllDevicesTitle => 'Logout all devices';

  @override
  String get logoutAllDevicesContent =>
      'You will be logged out of all devices, including this one. You will need to log in again.';

  @override
  String unlinkAccount(Object provider) {
    return 'Unlink $provider';
  }

  @override
  String unlinkAccountContent(Object provider) {
    return 'You will not be able to log in with $provider after unlinking. Are you sure?';
  }

  @override
  String get unlink => 'Unlink';

  @override
  String linkOnlyProduction(Object provider) {
    return 'Linking $provider is only available in production';
  }

  @override
  String get serverNotConfigured => 'Server not configured';

  @override
  String get cannotOpenBrowser => 'Cannot open browser';

  @override
  String cannotLink(Object provider) {
    return 'Cannot link with $provider';
  }

  @override
  String get noDevices => 'No devices found';

  @override
  String get reload => 'Reload';

  @override
  String get thisDevice => 'This device';

  @override
  String get unknownDevice => 'Unknown device';

  @override
  String linkWith(Object provider) {
    return 'Link with $provider';
  }

  @override
  String get loginWithThisProfile => 'Login with this profile';

  @override
  String get swipeToChangeProfile => 'Swipe to change profile';

  @override
  String get organizationProfile => 'Organization profile';

  @override
  String get systemProfile => 'System profile';

  @override
  String get chooseProfileTitle => 'Choose profile';

  @override
  String get chooseProfileSubtitle =>
      'You have multiple profiles. Choose one to continue.';

  @override
  String get achievementTitle => 'Achievement';

  @override
  String get allBadges => 'All Badges';

  @override
  String badgesEarned(Object earned, Object total) {
    return '$earned / $total badges earned';
  }

  @override
  String get overallProgress => 'Overall Progress';

  @override
  String get earned => 'Earned';

  @override
  String get inProgress => 'In Progress';

  @override
  String get notEarned => 'Not Earned';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get learning => 'Learning';

  @override
  String get habit => 'Habit';

  @override
  String get achievement => 'Achievement';

  @override
  String get status => 'Status';

  @override
  String get category => 'Category';

  @override
  String get apply => 'Apply';

  @override
  String get close => 'Close';

  @override
  String get newBadge => 'NEW';

  @override
  String get certificate => 'Certificate';

  @override
  String get yourCertificates => 'Your Certificates';

  @override
  String certificatesEarned(Object count) {
    return '$count certificates earned';
  }

  @override
  String get completed => 'Completed';

  @override
  String get studying => 'Studying';

  @override
  String get design => 'Design';

  @override
  String get programming => 'Programming';

  @override
  String get business => 'Business';

  @override
  String get language => 'Language';

  @override
  String get lessons => 'lessons';

  @override
  String get certificateDetail => 'Certificate Detail';

  @override
  String get certificateConfirm =>
      'This certificate confirms you have completed the course and mastered the fundamentals.';

  @override
  String get download => 'Download';

  @override
  String get share => 'Share';

  @override
  String get addToLinkedIn => 'Add to\nLinkedIn';

  @override
  String get printCertificate => 'Print';

  @override
  String get courseInfo => 'Course Information';

  @override
  String get course => 'Course';

  @override
  String get completionDate => 'Completion Date';

  @override
  String get duration => 'Duration';

  @override
  String get instructor => 'Instructor';

  @override
  String get level => 'Level';

  @override
  String get basic => 'Basic';

  @override
  String get skillsEarned => 'Skills Earned';

  @override
  String get downloadPdf => 'Download PDF';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get showQrCode => 'Show QR Code';

  @override
  String get reportIssue => 'Report Issue';

  @override
  String get viewCertificate => 'View Certificate';

  @override
  String get continueLearning => 'Continue Learning';

  @override
  String get recentBadges => 'Recent Badges';

  @override
  String get learningActivity => 'Learning Activity';

  @override
  String daysLearned(Object count) {
    return '$count days learned';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get learningTrend => 'Learning Trend';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get minutes => 'min';

  @override
  String get studyHours => 'Study Hours';

  @override
  String get completedLessons => 'Completed Lessons';

  @override
  String get badges => 'Badges';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get yourAccount => 'Your account';

  @override
  String get switchProfile => 'Switch profile';

  @override
  String get addProfile => 'Add profile';

  @override
  String get updatePersonalDetails => 'Update your personal details';

  @override
  String get passwordSecurityHint => 'Password, 2FA, login devices';

  @override
  String get subscription => 'Subscription';

  @override
  String get managePlanBilling => 'Manage your plan and billing';

  @override
  String get customizeNotifications => 'Customize your notifications';

  @override
  String get privacy => 'Privacy';

  @override
  String get managePrivacySettings => 'Manage your privacy settings';

  @override
  String get general => 'General';

  @override
  String get helpCenter => 'Help center';

  @override
  String get faqAndSupport => 'FAQ and support';

  @override
  String version(Object version) {
    return 'Version $version';
  }

  @override
  String get signOutHint => 'Sign out from your current account';

  @override
  String get premium => 'Premium';

  @override
  String get student => 'Student';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get bioHint => 'Tell us about yourself...';

  @override
  String get verified => 'Verified';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get myPortfolio => 'My Portfolio';

  @override
  String get editPortfolio => 'Edit';

  @override
  String get previewPortfolio => 'Preview';

  @override
  String get introduction => 'Introduction';

  @override
  String get featuredProjects => 'Featured Projects';

  @override
  String get experience => 'Experience';

  @override
  String get education => 'Education';

  @override
  String get yearsExperience => 'Years experience';

  @override
  String get projectsCompleted => 'Projects completed';

  @override
  String get followers => 'Followers';

  @override
  String get addProject => 'Add project';

  @override
  String get addExperience => 'Add experience';

  @override
  String get addEducation => 'Add education';

  @override
  String get addSkill => 'Add skill';

  @override
  String get present => 'Present';

  @override
  String get customizePortfolio => 'Customize portfolio';

  @override
  String get manageLayout => 'Manage layout';

  @override
  String get toggleVisibility => 'Toggle section visibility';

  @override
  String get publicPortfolio => 'Public';

  @override
  String get privatePortfolio => 'Only me';

  @override
  String get linkOnlyPortfolio => 'People with link';

  @override
  String get saved => 'Saved';

  @override
  String get saving => 'Saving...';

  @override
  String get viewPortfolio => 'View Portfolio';

  @override
  String get projectName => 'Project name';

  @override
  String get projectNameHint => 'E.g: EduFlow';

  @override
  String get shortDescription => 'Short description';

  @override
  String get shortDescriptionHint => 'E.g: Learning management system';

  @override
  String get details => 'Details';

  @override
  String get categoryLabel => 'Category';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get skillName => 'Skill name';

  @override
  String get skillNameHint => 'E.g: UI Design, Figma, React...';

  @override
  String get proficiencyLevel => 'Proficiency level';

  @override
  String get position => 'Position';

  @override
  String get positionHint => 'E.g: UI/UX Designer';

  @override
  String get company => 'Company';

  @override
  String get companyHint => 'E.g: Google, Vela Studio...';

  @override
  String get jobDescription => 'Job description';

  @override
  String get editIntroduction => 'Edit introduction';

  @override
  String get fullName => 'Full name';

  @override
  String get jobTitle => 'Job title';

  @override
  String get jobTitleHint => 'E.g: UI/UX Designer';

  @override
  String get locationLabel => 'Location';

  @override
  String get locationHint => 'E.g: Hanoi, Vietnam';

  @override
  String get websiteLabel => 'Website';

  @override
  String get websiteHint => 'E.g: yourname.design';

  @override
  String get aboutYourself => 'About yourself';

  @override
  String get aboutYourselfHint => 'Write a few lines about you...';

  @override
  String get dragToReorder => 'Drag to reorder sections';

  @override
  String get privacySettings => 'Privacy';

  @override
  String get everyoneCanView => 'Everyone can view';

  @override
  String get onlyYouCanView => 'Only you can view';

  @override
  String get onlyWithLink => 'Only people with link can view';

  @override
  String get linkCopiedToShare => 'Link copied for sharing';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get creatingPdf => 'Creating PDF...';

  @override
  String get viewAsOthers => 'View portfolio as others see it';

  @override
  String get shareOnSocial => 'Share portfolio on social media';

  @override
  String get copyPortfolioLink => 'Copy portfolio link';

  @override
  String get downloadPortfolioPdf => 'Download portfolio as PDF';

  @override
  String get addItem => 'Add item';

  @override
  String get courseLoadError => 'Cannot load course';

  @override
  String get lessonUnlockError =>
      'You need to complete the previous lesson to unlock this one';

  @override
  String certificateIssueError(Object error) {
    return 'Certificate issue error: $error';
  }

  @override
  String get courseUnsaved => 'Course removed from saved';

  @override
  String get courseSaved => 'Course saved';

  @override
  String get enrollmentDeveloping => 'Enrollment feature is under development';

  @override
  String get enrollNow => 'Enroll Now';

  @override
  String get viewCertificateButton => 'View Certificate';

  @override
  String get progress => 'Progress';

  @override
  String lessonsCompleted(Object completed, Object total) {
    return 'You have completed $completed / $total lessons';
  }

  @override
  String get freeCourse => 'Free';

  @override
  String lessonCount(Object count) {
    return '$count lessons';
  }

  @override
  String minuteCount(Object count) {
    return '$count minutes';
  }

  @override
  String get downloadCourseMaterial => 'Download course materials';

  @override
  String get openAll => 'Open all';

  @override
  String get viewInstructorPage => 'View instructor page';

  @override
  String coursesAndStudents(Object courses, Object students) {
    return '$courses courses • $students students';
  }

  @override
  String get messageInstructor => 'Message instructor';

  @override
  String get lessonCompleted => 'Completed';

  @override
  String get lessonInProgress => 'In Progress';

  @override
  String get lessonLocked => 'Locked';

  @override
  String get lessonNotStarted => 'Not Started';

  @override
  String get lessonWatched => 'Watched';

  @override
  String get lessonProgress => 'Lesson Progress';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsLearning => 'Learning';

  @override
  String get settingsOther => 'Other';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageVietnamese => 'Vietnamese';

  @override
  String get settingsPushNotifications => 'Push notifications';

  @override
  String get settingsEmailNotifications => 'Email notifications';

  @override
  String get settingsScheduleReminders => 'Schedule reminders';

  @override
  String get settingsAutoplayVideo => 'Autoplay video';

  @override
  String get settingsPlaybackSpeed => 'Default playback speed';

  @override
  String get settingsWifiDownload => 'Download over Wi-Fi only';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsDarkTheme => 'Dark theme';

  @override
  String get helpCenterTitle => 'Help center';

  @override
  String get helpCenterQuestion => 'How can we help you?';

  @override
  String get helpContactSupport => 'Contact support';

  @override
  String get helpEmail => 'Email';

  @override
  String get helpHotline => 'Hotline';

  @override
  String get helpLiveChat => 'Live chat';

  @override
  String get helpLiveChatResponse => 'Response within minutes';

  @override
  String get helpFaq => 'Frequently asked questions';

  @override
  String get helpFaqPasswordChange => 'How to change password?';

  @override
  String get helpFaqPasswordChangeAnswer =>
      'Go to Account > Password & Security > Change Password to update your password.';

  @override
  String get helpFaqForgotPassword => 'I forgot my password, what should I do?';

  @override
  String get helpFaqForgotPasswordAnswer =>
      'On the login screen, tap \'Forgot password\' and follow the instructions to reset your password via email.';

  @override
  String get helpFaqViewCertificate => 'How to view earned certificates?';

  @override
  String get helpFaqViewCertificateAnswer =>
      'Go to the Achievements tab to view all certificates you have earned.';

  @override
  String get helpFaqRefund => 'I want a refund for a course?';

  @override
  String get helpFaqRefundAnswer =>
      'Contact us via email or hotline within 7 days of purchase for refund support.';

  @override
  String get scheduleErrorLoadData => 'Cannot load data';

  @override
  String scheduleOpenItem(Object title) {
    return 'Open: $title';
  }

  @override
  String get scheduleCourseNotFound => 'Course not found';

  @override
  String get scheduleNotEnrolled => 'You are not enrolled in this course';

  @override
  String get quizExitTitle => 'Exit quiz?';

  @override
  String get quizExitContent => 'Your progress will not be saved.';

  @override
  String get quizContinue => 'Continue';

  @override
  String get quizExit => 'Exit';

  @override
  String get quizPrevious => 'Previous';

  @override
  String get quizNext => 'Next';

  @override
  String get quizSubmit => 'Submit';

  @override
  String get quizBackToLesson => 'Back to lesson';

  @override
  String get quizRetry => 'Retry';

  @override
  String exerciseMinutes(Object duration) {
    return '$duration minutes';
  }

  @override
  String exercisePoints(Object points) {
    return '$points points';
  }

  @override
  String exerciseCompletion(Object rate) {
    return '$rate% completed';
  }

  @override
  String get exerciseDoOnWeb => 'Do on web';

  @override
  String get exerciseViewScore => 'View score';

  @override
  String get exerciseDoExercise => 'Do exercise';

  @override
  String get exerciseUnlimited => 'Unlimited';

  @override
  String get exerciseSubmit => 'Submit';

  @override
  String errorGeneric(Object message) {
    return 'Error: $message';
  }

  @override
  String get videoLoadError => 'Cannot load video';

  @override
  String get removeFromSaved => 'Removed from saved list';

  @override
  String get openMenu => 'Open menu';

  @override
  String get accountLabel => 'Account';

  @override
  String get notificationLabel => 'Notifications';

  @override
  String get notificationSessionExpired => 'Your session has expired';

  @override
  String get notificationNotFound => 'This notification no longer exists';

  @override
  String get notificationMarkReadFailed => 'Could not mark as read';

  @override
  String get notificationMarkAllReadFailed => 'Could not mark all as read';

  @override
  String get notificationDeleteFailed => 'Could not delete notification';

  @override
  String get featureDeveloping => 'Feature is under development';

  @override
  String get goBack => 'Go back';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get updateSuccess => 'Updated successfully';

  @override
  String addRoleSuccess(Object role) {
    return 'Added role $role';
  }

  @override
  String get addRoleError => 'Error: Cannot add role';

  @override
  String get noRoleError => 'You don\'t have a role, please register';

  @override
  String cannotLoginWith(Object provider) {
    return 'Cannot login with $provider';
  }

  @override
  String get pleaseSelectRole => 'Please go back to select a role';

  @override
  String get parentLinkChild => 'Link child profile';

  @override
  String get parentManageChildren => 'Manage children';

  @override
  String get parentPayment => 'Payment';

  @override
  String get parentLearning => 'Learning';

  @override
  String get parentHome => 'Home';

  @override
  String get parentSchedule => 'Schedule';

  @override
  String get parentConfirmLink => 'Confirm link';

  @override
  String get parentEditInfo => 'Edit info';

  @override
  String get parentEditComingSoon => 'Edit info - Coming soon';

  @override
  String get parentContactSupport => 'Contact support';

  @override
  String get addButton => 'Add';

  @override
  String get authOrgRoleUnsupported =>
      'Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.';

  @override
  String get authRoleSessionExpired =>
      'Your session has expired. Please sign in again to choose a role.';

  @override
  String get authRoleLoadFailed => 'Couldn\'t load the list of roles';

  @override
  String get authRoleSelectFailed =>
      'Couldn\'t select the role, please try again';

  @override
  String get authLoginIncomplete =>
      'Couldn\'t complete sign-in, please try again';

  @override
  String get authRoleRegistrationTitle => 'Choose your role';

  @override
  String get authRoleRegistrationSubtitle =>
      'Your account doesn\'t have a role yet. Choose one to get started.';

  @override
  String get authRoleRegistrationEmpty => 'No roles are available to register.';

  @override
  String get authSignInWithAnotherAccount => 'Sign in with another account';

  @override
  String authRoleAdded(String role) {
    return 'Added role $role';
  }

  @override
  String get authContinue => 'Continue';

  @override
  String get authTeacherApplicantLabel => 'Apply to become a teacher';

  @override
  String get authTeacherApplicantDescription =>
      'Submit a teacher application and wait for admin approval';

  @override
  String get authFullNameRequired => 'Please enter your full name';

  @override
  String get teacherPreviewBanner => 'Sample data · UI preview only';

  @override
  String get teacherCategoryLabel => '40STUDY TEACHER';

  @override
  String teacherWorkplaceWithLabel(String label) {
    return 'Workplace · $label';
  }

  @override
  String get teacherEditOnWeb => 'Edit on web';

  @override
  String get teacherEditOnWebCodingContest =>
      'Coding contests need their problems and test cases edited on the 40Study website (Teacher → Contests). The app can only edit multiple-choice contests.';

  @override
  String get teacherGotIt => 'Got it';

  @override
  String get teacherEdit => 'Edit';

  @override
  String get teacherWalletFilterAll => 'All';

  @override
  String get teacherWalletFilterIncome => 'Income';

  @override
  String get teacherWalletRefund => 'Refunds';

  @override
  String get studentSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get studentQuizNoQuestions => 'This quiz has no questions';

  @override
  String get studentQuizMaxAttempts =>
      'You have used all attempts for this quiz';

  @override
  String get studentQuizForbidden =>
      'You are not enrolled or this quiz is locked.';

  @override
  String get studentQuizNotFound => 'Quiz not found.';

  @override
  String get studentQuizSubmitForbidden =>
      'Could not submit: you are not enrolled or this quiz has been locked.';

  @override
  String get studentQuizSubmitNotFound =>
      'This attempt could not be found, so it was not submitted. Please take the quiz again.';

  @override
  String get studentQuizSubmitFailed =>
      'Could not submit the quiz. Please try again.';

  @override
  String get studentQuizLoadFailed =>
      'Could not load the quiz. Please try again.';

  @override
  String get studentWishlistNetworkError =>
      'No network connection. Please try again.';

  @override
  String get studentWishlistCourseUnavailable =>
      'This course is no longer available to save.';

  @override
  String get studentWishlistUpdateFailed =>
      'Could not update your saved courses. Please try again.';

  @override
  String get studentBookmarkTitle => 'Saved';

  @override
  String get studentBookmarkEmptyTitle => 'No saved courses yet';

  @override
  String get studentBookmarkEmptySubtitle =>
      'Save courses to come back to them later';

  @override
  String get studentBookmarkUntitledCourse => 'Course';

  @override
  String get studentBookmarkRemoveTooltip => 'Remove from saved';

  @override
  String get studentCourseUnsaveTooltip => 'Remove course from saved';

  @override
  String get studentCourseSaveTooltip => 'Save course';

  @override
  String get studentCourseMaterialsUnavailable =>
      'Course materials not available yet';

  @override
  String get studentCourseNotForSaleHeadline => 'No longer for sale';

  @override
  String get studentCourseUnavailableHeadline => 'Course unavailable';

  @override
  String get studentCourseNotEligibleHeadline => 'Cannot enroll';

  @override
  String get studentCoursePaidSubtitle =>
      'Paid course: purchase it on the web. In-app payment is not supported yet.';

  @override
  String get studentCourseNotForSaleSubtitle =>
      'This course is not accepting new enrollments.';

  @override
  String get studentCourseUnavailableSubtitle =>
      'This course does not exist or has not been published.';

  @override
  String get studentCourseNotEligibleSubtitle =>
      'Your current account cannot enroll in this course.';

  @override
  String get studentLessonCongratsTitle => 'Congratulations!';

  @override
  String get studentLessonCourseCompleted => 'You have completed the course!';

  @override
  String get studentLessonCourseCompletedWithCertificate =>
      'You have completed the course!\n\nTap \"View Certificate\" to get your certificate.';

  @override
  String get studentLessonCloseButton => 'Close';

  @override
  String get studentLessonVideoUnwatchedTitle => 'Video not finished';

  @override
  String get studentLessonVideoUnwatchedMessage =>
      'You have not watched the video as required by the course.\n\nAre you sure you want to go to the next lesson?';

  @override
  String get studentLessonKeepWatching => 'Keep watching';

  @override
  String get studentLessonSkip => 'Skip';

  @override
  String get studentLessonQuizIncompleteTitle => 'Exercises not finished';

  @override
  String studentLessonQuizIncompleteMessage(int count) {
    return 'Unfinished exercises: $count.\n\nAre you sure you want to go to the next lesson?';
  }

  @override
  String get studentLessonDoExercises => 'Do exercises';

  @override
  String get studentLessonNotCompleted =>
      'Lesson not completed. Watch the full video and complete the quizzes required by the course.';

  @override
  String get studentLessonTabContent => 'Content';

  @override
  String get studentLessonTabDocuments => 'Documents';

  @override
  String get studentLessonTabExercises => 'Exercises';

  @override
  String get studentLessonTabNotes => 'Notes';

  @override
  String get studentLessonDocumentsEmptyTitle =>
      'No documents for this lesson yet';

  @override
  String get studentLessonDocumentsEmptySubtitle =>
      'Lesson attachments are not available in the app yet.';

  @override
  String get studentLessonDocumentsPreviewBanner =>
      'Sample data (demo): no real files, downloads are not supported.';

  @override
  String get studentLessonDocumentDownloadUnavailable =>
      'Download not available yet';

  @override
  String get studentExerciseNoRequired =>
      'This lesson has no required exercises';

  @override
  String studentExercisePassedCount(int completed, int total) {
    return '$completed/$total passed';
  }

  @override
  String get studentQuizStatusNotSynced => 'Not synced';

  @override
  String get studentQuizStatusPassed => 'Passed';

  @override
  String get studentQuizStatusPractice => 'Practice';

  @override
  String get studentQuizStatusFailed => 'Not passed';

  @override
  String get studentQuizDifficultyEasy => 'Easy';

  @override
  String get studentQuizDifficultyMedium => 'Medium';

  @override
  String get studentQuizDifficultyAdvanced => 'Advanced';

  @override
  String studentQuizQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get studentQuizSyncWarning =>
      'Could not load results from the server. Scores shown (if any) are saved on this device and do not count toward completion.';

  @override
  String get studentQuizModeOfficial => 'Official';

  @override
  String get studentQuizModePractice => 'Practice';

  @override
  String get studentQuizModeContest => 'Contest';

  @override
  String get studentQuizModeOther => 'Other';

  @override
  String get studentExerciseLoadFailedTitle => 'Could not load exercises';

  @override
  String get studentExerciseEmptyTitle => 'No exercises yet';

  @override
  String get studentExerciseLoadFailedSubtitle =>
      'Check your connection and reopen the lesson';

  @override
  String get studentExerciseEmptySubtitle =>
      'This lesson has no exercises or multiple-choice questions yet';

  @override
  String studentQuizScore(int percent) {
    return 'Score: $percent%';
  }

  @override
  String studentQuizScoreUnsynced(int percent) {
    return 'Score: $percent% • not synced';
  }

  @override
  String get studentCertificateCourseUnknown =>
      'Could not identify the course. Open the certificate from the course page.';

  @override
  String get studentDefaultUserName => 'You';

  @override
  String get studentNavHome => 'Home';

  @override
  String get studentNavLearning => 'Learning';

  @override
  String get studentNavSchedule => 'Schedule';

  @override
  String get studentNavAchievements => 'Achievements';

  @override
  String get studentNavAccount => 'Account';

  @override
  String get studentFamilyRespondFailed =>
      'Could not process the request. Please try again.';

  @override
  String get studentFamilyAccepted => 'Parent link confirmed.';

  @override
  String get studentFamilyRejected => 'Link request declined.';

  @override
  String get studentFamilyUnlinkFailed =>
      'Could not remove the link. Please try again.';

  @override
  String get studentFamilyUnlinked => 'Parent link removed.';

  @override
  String get studentFamilyLoadFailed => 'Could not load family link data.';

  @override
  String get studentFamilyRequestsLoadFailed => 'Could not load link requests.';

  @override
  String get studentFamilyParentsLoadFailed => 'Could not load linked parents.';

  @override
  String get studentFamilyUnlinkTooltip => 'Remove link';

  @override
  String get studentFamilyRelationshipParent => 'Parent';

  @override
  String get studentFamilyRelationshipGuardian => 'Guardian';

  @override
  String get studentFamilyRelationshipGrandparent => 'Grandparent';

  @override
  String get studentFamilyRelationshipOther => 'Relative';

  @override
  String get studentFamilySessionExpired =>
      'Your session has expired, please sign in again.';

  @override
  String get studentFamilyForbidden => 'You don\'t have permission to do this.';

  @override
  String get studentFamilyRateLimited =>
      'You\'re doing that too fast. Please try again in a few minutes.';

  @override
  String get studentFamilyErrorStudentNotFound =>
      'No student account found with this email. Check the email or ask your child to sign up first.';

  @override
  String get studentFamilyErrorPendingExists =>
      'You\'ve already sent a request to this email, please wait for your child to confirm.';

  @override
  String get studentFamilyErrorAlreadyActive =>
      'You\'re already linked with this student.';

  @override
  String get studentFamilyErrorCooldown =>
      'Your child recently declined or removed the link. Please try again later.';

  @override
  String get studentFamilyErrorDailyLimit =>
      'You\'ve reached the maximum number of link requests in 24 hours. Please try again later.';

  @override
  String get studentFamilyErrorLinkSelf =>
      'You can\'t send a link request to yourself.';

  @override
  String get studentFamilyErrorParentRoleRequired =>
      'Only parent accounts can send link requests.';

  @override
  String get studentFamilyErrorValidationFailed =>
      'Please enter a valid student email and choose a relationship.';

  @override
  String get studentFamilyErrorCircular =>
      'This account is already your parent, so it cannot be linked the other way.';

  @override
  String get studentFamilyErrorParentRoleRevoked =>
      'The requesting account is no longer a parent account, so it cannot be confirmed.';

  @override
  String get studentFamilyErrorRequestNotFound => 'Link request not found.';

  @override
  String get studentFamilyErrorRequestNotPending =>
      'This request has already been handled.';

  @override
  String get studentFamilyErrorLinkNotFound => 'No active link found.';

  @override
  String get parentLinkLoadSentFailed => 'Couldn\'t load sent requests.';

  @override
  String get parentLinkSendFailed =>
      'Couldn\'t send the request, please try again.';

  @override
  String get parentLinkSendRateLimited =>
      'You\'ve sent too many link requests. Please try again later.';

  @override
  String get parentLinkRequestSent =>
      'Link request sent. Your child needs to sign in and confirm.';

  @override
  String get parentLinkRequestCancelled => 'Link request cancelled.';

  @override
  String get parentLinkCancelFailed =>
      'Couldn\'t cancel the request, please try again.';

  @override
  String get parentLinkChildUnlinked => 'Unlinked from your child.';

  @override
  String get parentLinkUnlinkFailed => 'Couldn\'t unlink, please try again.';

  @override
  String get parentLinkEmailRequired =>
      'Please enter your child\'s student account email.';

  @override
  String get parentLinkEmailInvalid =>
      'Please enter a valid student account email.';

  @override
  String get parentLinkRelationshipRequired =>
      'Please choose your relationship to your child.';

  @override
  String parentLinkMessageTooLong(int max) {
    return 'Message can be at most $max characters.';
  }

  @override
  String get parentLinkSendTitle => 'Send link request';

  @override
  String get parentLinkFormDescription =>
      'Enter your child\'s student account email. Your child needs to sign in and confirm before you can see their learning progress.';

  @override
  String get parentLinkEmailLabel => 'Child\'s email';

  @override
  String get parentLinkEmailHint => 'e.g. child@example.com';

  @override
  String get parentLinkRelationshipLabel => 'You are';

  @override
  String get parentLinkMessageLabel => 'Message to your child (optional)';

  @override
  String get parentLinkNoSentRequests =>
      'You haven\'t sent any link requests yet.';

  @override
  String get parentLinkSentRequestsTitle => 'Sent requests';

  @override
  String get parentLinkStatusPending => 'Waiting for your child to confirm';

  @override
  String get parentLinkStatusAccepted => 'Your child confirmed';

  @override
  String get parentLinkStatusRejected => 'Your child declined';

  @override
  String get parentLinkStatusCancelled => 'Cancelled';

  @override
  String parentLinkStatusWithDate(String status, String date) {
    return '$status on $date';
  }

  @override
  String parentLinkSentOn(String date) {
    return 'sent $date';
  }

  @override
  String get parentLinkCancelRequest => 'Cancel request';

  @override
  String get parentLinkCancelRequestTitle => 'Cancel link request?';

  @override
  String parentLinkCancelRequestContent(String email) {
    return 'The request sent to $email will be cancelled.';
  }

  @override
  String get parentNo => 'No';

  @override
  String get parentChildFallbackName => 'your child';

  @override
  String get parentUnlinkChildTitle => 'Unlink from your child?';

  @override
  String parentUnlinkChildContent(String name) {
    return 'You will no longer follow $name\'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.';
  }

  @override
  String get parentUnlinkChild => 'Unlink';

  @override
  String get parentLearningLoadFailed =>
      'Couldn\'t load learning data. Please try again.';

  @override
  String parentLearningEnrolledCourses(int count) {
    return '$count enrolled courses';
  }

  @override
  String get parentLearningFollowEnrolled =>
      'Follow the courses your child is enrolled in';

  @override
  String get parentLearningNoEnrolled => 'Not enrolled in any course yet';

  @override
  String parentLearningAverageProgress(int percent) {
    return 'Average progress $percent% across courses';
  }

  @override
  String get parentHomeChildrenSyncFailed =>
      'The children list may not be up to date.';

  @override
  String get parentAnalyticsNoFinalScoreTitle => 'No final score data yet';

  @override
  String get parentAnalyticsNoFinalScoreMessage =>
      'The average score will appear once teachers enter final scores for your child\'s class.';

  @override
  String get parentAnalyticsNoReportLabel => 'No report label yet';

  @override
  String parentAnalyticsNoAutoInsight(String name) {
    return 'No automatic feedback for $name yet.';
  }

  @override
  String get parentDemoDataBadge => 'Demo data';

  @override
  String get parentAnalyticsFinalScore => 'Final score';

  @override
  String get parentNoData => 'No data yet';

  @override
  String get parentAnalyticsAverageScorePrefix => 'Avg: ';

  @override
  String get parentPleaseTryAgain => 'Please try again.';

  @override
  String get parentInboxPraiseUnavailable =>
      'Sending praise isn\'t available yet.';

  @override
  String get parentInboxPraiseSimulationFailed =>
      'Couldn\'t simulate the praise.';

  @override
  String get parentInboxPraiseSimulated => 'Praise simulated';

  @override
  String get parentNetworkErrorRetry =>
      'Check your network connection and try again.';

  @override
  String get parentSessionExpired => 'Your session has expired.';

  @override
  String get parentAnalyticsLoadFailed => 'Couldn\'t load learning analytics';

  @override
  String get parentInboxRefreshFailed =>
      'Couldn\'t refresh the inbox. Please try again.';

  @override
  String get parentInboxEmptyTitle => 'No analytics for your child yet';

  @override
  String get parentInboxEmptyMessage =>
      'The system doesn\'t provide per-child feedback and weekly reports yet.';

  @override
  String get parentInsightBreakthrough => 'Breakthrough progress';

  @override
  String get parentInsightAttention => 'Needs attention';

  @override
  String get parentInsightReward => 'Reward';

  @override
  String get parentInsightEncouragementSent => 'Encouragement sent';

  @override
  String get parentInsightSimulatingPraise => 'Simulating praise...';

  @override
  String parentInsightSendPraise(String name) {
    return 'Send praise to $name';
  }

  @override
  String parentInsightSimulatePraise(String name) {
    return 'Simulate praise for $name';
  }

  @override
  String parentLabelUnavailable(String label) {
    return '$label (unavailable)';
  }

  @override
  String get parentUnavailable => 'Unavailable';

  @override
  String get parentClassNoData => 'No class data yet';

  @override
  String get parentClassShare => 'Share class';

  @override
  String get parentClassRules => 'Class rules';

  @override
  String get parentClassNoDetailTitle => 'No class details yet';

  @override
  String parentClassNoDetailMessage(String name) {
    return 'The system doesn\'t provide $name\'s session schedule, attendance and class grades to parents yet.';
  }

  @override
  String get parentClassViewLesson => 'View lesson';

  @override
  String get parentMessageTeacher => 'Message';

  @override
  String get parentCourseLoadFailed =>
      'Couldn\'t load course information. Please try again.';

  @override
  String get parentCourseShare => 'Share course';

  @override
  String get parentCourseSave => 'Save course';

  @override
  String get parentCourseNoRecommendation =>
      'No recommended course data for your child yet.';

  @override
  String get parentCourseRegister => 'Register';

  @override
  String get parentCourseRefundGuarantee => 'Tuition refund guarantee';

  @override
  String get parentCourseConsultation => '1-on-1 consultation';

  @override
  String get parentReportShare => 'Share report';

  @override
  String get parentReportDownloadPdf => 'Download PDF report';

  @override
  String parentInsightsNoDataTitle(String name) {
    return 'No analytics for $name yet';
  }

  @override
  String get parentInsightsNoDataMessage =>
      'The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.';

  @override
  String get parentInsightsRequestPractice => 'Request personalized practice';

  @override
  String get parentInsightsBookMeeting => 'Book a 15-minute meeting';

  @override
  String get parentInsightsMeetingSubtitle => 'Via Google Meet on the weekend';

  @override
  String get parentAdvancedFilter => 'Advanced filters';

  @override
  String parentRecommendedEmptyTitle(String name) {
    return 'No course recommendations for $name yet';
  }

  @override
  String get parentRecommendedEmptyMessage =>
      'The system has no per-child course recommendations yet.';

  @override
  String get parentRoadmapConsultShort => 'Roadmap consultation';

  @override
  String get parentRoadmapConsult =>
      'Learning roadmap consultation for your child';

  @override
  String get parentCallHotline => 'Call hotline';

  @override
  String get parentHomeworkUntitled => 'Untitled assignment';

  @override
  String get parentHomeworkStatusCompleted => 'Completed';

  @override
  String get parentHomeworkStatusAwaitingGrade => 'Submitted, awaiting grading';

  @override
  String get parentHomeworkStatusGradingError => 'Grading error, reprocessing';

  @override
  String get parentHomeworkStatusNotPassed => 'Submitted, not passed';

  @override
  String get parentHomeworkStatusOverdueNotSubmitted =>
      'Overdue, not submitted';

  @override
  String get parentHomeworkStatusNotSubmitted => 'Not submitted';

  @override
  String get parentHomeworkTagCompleted => 'COMPLETED';

  @override
  String get parentHomeworkTagOverdue => 'OVERDUE';

  @override
  String get parentHomeworkTagUrgent => 'DUE SOON';

  @override
  String get parentHomeworkTagNoDue => 'NO DEADLINE';

  @override
  String get parentHomeworkTagExpired => 'EXPIRED';

  @override
  String parentHomeworkTagDueOn(String date) {
    return 'DUE $date';
  }

  @override
  String get parentHomeworkNoDueDate => 'No deadline yet';

  @override
  String parentHomeworkDueAt(String date) {
    return 'Due $date';
  }

  @override
  String parentHomeworkExpiredAt(String date) {
    return 'Expired $date';
  }

  @override
  String parentHomeworkOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String get parentHomeworkOverdueUnderOneDay => 'Overdue by less than 1 day';

  @override
  String get parentHomeworkUnderOneHourLeft => 'Less than 1 hour left';

  @override
  String parentHomeworkHoursLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String parentHomeworkDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String parentHomeworkLastSubmitted(String date) {
    return 'Last submitted $date';
  }

  @override
  String parentHomeworkTestCasesPassed(int passed, int total) {
    return '$passed/$total test cases passed';
  }

  @override
  String get parentHomeworkDetailTitle => 'Assignment details';

  @override
  String get parentHomeworkDetailLoadFailed =>
      'Couldn\'t load assignment information';

  @override
  String get parentHomeworkDetailNotFound => 'Assignment information not found';

  @override
  String get parentHomeworkDemoBanner =>
      'DEMO DATA – not your child\'s real assignment';

  @override
  String parentHomeworkDueDateLabel(String date) {
    return 'Due: $date';
  }

  @override
  String get parentHomeworkGradedResult => 'GRADED RESULT';

  @override
  String get parentHomeworkTeacherFeedback => 'Teacher\'s feedback:';

  @override
  String get parentHomeworkRequirements => 'ASSIGNMENT REQUIREMENTS';

  @override
  String get parentHomeworkNoRequirements =>
      'No assignment description available for parents yet.';

  @override
  String get parentHomeworkTeacherAttachments =>
      'Attachments from the teacher:';

  @override
  String get parentHomeworkChildSubmission => 'YOUR CHILD\'S SUBMISSION';

  @override
  String parentHomeworkClassLabel(String name) {
    return 'Class: $name';
  }

  @override
  String parentHomeworkTeacherShort(String name) {
    return 'Teacher: $name';
  }

  @override
  String parentHomeworkSubmissionCount(int count) {
    return 'Submissions: $count';
  }

  @override
  String get parentHomeworkSubmissionStatus => 'SUBMISSION STATUS';

  @override
  String parentHomeworkTeacherLabel(String name) {
    return 'Teacher: $name';
  }

  @override
  String get parentHomeworkFilterAll => 'All';

  @override
  String get parentHomeworkFilterUrgent => 'Due soon';

  @override
  String get parentHomeworkFilterSubmitted => 'Submitted';

  @override
  String get parentHomeworkFilterOverdue => 'Overdue';

  @override
  String get parentChildDefaultName => 'Child';

  @override
  String get parentHomeworkTitle => 'Homework';

  @override
  String get parentHomeworkEmptyAllTitle => 'No assignments yet';

  @override
  String get parentHomeworkEmptyOverdueTitle =>
      'No overdue assignments in the loaded list';

  @override
  String get parentHomeworkEmptyFilterTitle => 'No assignments in this section';

  @override
  String parentHomeworkEmptyAllMessage(String name) {
    return '$name currently has no homework to complete.';
  }

  @override
  String get parentHomeworkEmptyOverdueMessage =>
      'The list isn\'t fully loaded, so some overdue assignments may not be shown yet.';

  @override
  String get parentHomeworkEmptyFilterMessage =>
      'No assignments match the selected filter.';

  @override
  String parentHomeworkShowingOf(int loaded, int total) {
    return 'Showing $loaded/$total assignments.';
  }

  @override
  String parentHomeworkShowingFirst(int count) {
    return 'Showing the first $count assignments.';
  }

  @override
  String parentHomeworkPartialNotice(String scope) {
    return '$scope The list isn\'t fully loaded; filter counts only include loaded assignments.';
  }

  @override
  String get parentHomeworkListLoadFailed =>
      'Couldn\'t load the assignment list';

  @override
  String get parentHomeworkListLoadFailedMessage =>
      'Please check your connection or parent viewing permission and try again.';

  @override
  String get parentDetails => 'Details';

  @override
  String get parentProgressTimeout => 'Connection timed out. Please try again.';

  @override
  String get parentProgressForbidden =>
      'You don\'t have permission to view your child\'s learning progress.';

  @override
  String get parentProgressChildNotFound =>
      'Your child\'s information was not found.';

  @override
  String get parentProgressLoadFailed =>
      'Couldn\'t load learning progress. Please try again.';

  @override
  String get parentProgressLoadFailedTitle => 'Couldn\'t load progress';

  @override
  String get parentProgressNoChildTitle => 'No linked child yet';

  @override
  String get parentProgressNoChildMessage =>
      'Link your child\'s account to follow their learning progress.';

  @override
  String get parentProgressNoData => 'No progress data yet';

  @override
  String get parentProgressNoDataMessage =>
      'The system has no progress data for your child yet.';

  @override
  String parentProgressShowingCourses(int loaded, int total) {
    return 'Showing $loaded/$total courses.';
  }

  @override
  String parentProgressLoadedScope(int loaded, int total) {
    return 'Among $loaded/$total loaded courses: ';
  }

  @override
  String get parentProgressEnrolledCourses => 'ENROLLED COURSES';

  @override
  String parentProgressStudyingCompleted(int studying, int completed) {
    return '$studying in progress · $completed completed';
  }

  @override
  String get parentCourseProgressLabel => 'Course progress';

  @override
  String parentCourseSessions(int done, int total) {
    return '$done/$total sessions';
  }

  @override
  String get parentPreviewDataDefault =>
      'DEMO DATA — figures are for preview only, not real learning results.';

  @override
  String get parentPaymentSimulate => 'Simulate payment';

  @override
  String get parentPaymentCheckoutDemoBanner =>
      'DEMO — payment is simulated only, no real transaction is created.';

  @override
  String get parentPaymentUnavailable => 'Online payment isn\'t available yet.';

  @override
  String get parentPaymentMethodsDemo => 'SIMULATED METHODS';

  @override
  String get parentPaymentMethods => 'PAYMENT METHODS';

  @override
  String get parentPaymentVietQrDemo => 'Simulated VietQR';

  @override
  String get parentPaymentHistoryDemoBanner =>
      'DEMO DATA — transactions are for preview only, not real payments.';

  @override
  String parentPaymentHistoryEmptyForChild(String name, String year) {
    return 'No transactions for $name in $year';
  }

  @override
  String parentPaymentHistoryEmpty(String year) {
    return 'No transactions in $year';
  }

  @override
  String get parentPaymentReceiptPdf => 'PDF receipt';

  @override
  String parentPaymentInvoiceCodeCopied(String code) {
    return 'Invoice code copied: $code';
  }

  @override
  String get parentPaymentInvoiceCodeCopyFailed =>
      'Couldn\'t copy the invoice code.';

  @override
  String get parentPaymentSupportTitle => 'Tuition & accounting support';

  @override
  String get parentPaymentSupportMessage =>
      'Please contact the Finance & Accounting office via these channels:';

  @override
  String get parentPaymentAccountingHotline => 'Accounting hotline';

  @override
  String get parentPaymentAccountingHotlineHours =>
      '1900 6868 (Press 2) — 08:00 - 18:00';

  @override
  String get parentPaymentModeOffline => 'Mode: Offline';

  @override
  String get parentPaymentModeOnline => 'Mode: Online';

  @override
  String get parentPaymentShareTuition => 'Share tuition information';

  @override
  String get parentPaymentInvoiceDemoBanner =>
      'DEMO DATA — invoice is for preview only, not a real charge.';

  @override
  String get parentPaymentReceipt => 'Receipt';

  @override
  String get parentPaymentReceiptOfPayment => 'Payment receipt';

  @override
  String get parentPaymentViewDownload => 'View/Download';

  @override
  String get parentPaymentLoadFailed => 'Couldn\'t load tuition data.';

  @override
  String get parentPaymentUnavailableMessage =>
      'The app doesn\'t support looking up and paying tuition yet. Please contact the school for your child\'s tuition status.';

  @override
  String get parentPaymentPayUnavailable => 'Pay (unavailable)';

  @override
  String get parentPaymentDemoBanner =>
      'DEMO DATA — invoices and transactions are for preview only, not real tuition.';

  @override
  String get parentPaymentViewEReceipt => 'View e-receipt (PDF)';

  @override
  String get parentPaymentResultDemoBanner =>
      'DEMO RESULT — no real transaction, no money was recorded.';

  @override
  String get parentCopied => 'Copied.';

  @override
  String get parentCopyFailed => 'Couldn\'t copy.';

  @override
  String get parentPaymentVatInvoiceTaxCode => 'VAT invoice (Tax code)';

  @override
  String parentReminderMessage(String name, String homework) {
    return '$name, remember to finish $homework!';
  }

  @override
  String get parentReminderCopied =>
      'Message copied! You can paste it into Zalo/SMS to send to your child.';

  @override
  String get parentReminderCopyFailed =>
      'Couldn\'t copy the message, please try again.';

  @override
  String get parentSendNotice => 'Send notice';

  @override
  String get parentChat => 'Chat';

  @override
  String get parentSendReview => 'Send review';

  @override
  String parentSessionShareSummary(
    String name,
    String subject,
    String time,
    String date,
    String room,
    String teacher,
  ) {
    return '$name\'s schedule:\n• Subject: $subject\n• Time: $time on $date\n• Room: $room\n• Teacher: $teacher';
  }

  @override
  String get parentShareSessionTitle => 'SHARE SESSION INFO';

  @override
  String get parentCopySummary => 'Copy summary';

  @override
  String get parentOnline => 'Online';

  @override
  String get parentSummaryCopied => 'Summary copied to clipboard.';

  @override
  String get parentSummaryCopyFailed =>
      'Couldn\'t copy the summary, please try again.';

  @override
  String get parentAddToCalendar => 'Add to calendar';

  @override
  String get parentSyllabusDetails => 'Syllabus details';

  @override
  String get parentReportQuestion => 'Report a question';

  @override
  String parentMaterialNoLink(String name) {
    return 'Material $name has no download link yet (unavailable).';
  }

  @override
  String parentProgressAverageOf(int count) {
    return 'Average of $count courses';
  }

  @override
  String parentProgressAverageOfLoaded(int loaded, int total) {
    return 'Average of $loaded/$total loaded courses';
  }

  @override
  String get parentCourseDefaultName => 'Course';

  @override
  String get parentNoInstructor => 'No instructor yet';

  @override
  String get parentCourseStudying => 'In progress';

  @override
  String parentAnalyticsFinalScoreClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return 'Final scores · $_temp0';
  }

  @override
  String parentAnalyticsGradedClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return 'Graded scores · $_temp0';
  }

  @override
  String get parentClassDefaultName => 'Class';

  @override
  String parentAlertPartialFirst(int count) {
    return 'the first $count';
  }

  @override
  String get parentAlertHomework => 'Homework';

  @override
  String parentAlertPartialDetail(String scope) {
    return 'Only $scope assignments could be checked; there may be overdue ones not shown';
  }

  @override
  String get parentAlertPartialMeta =>
      'The assignment list isn\'t fully loaded';

  @override
  String get parentAlertPartialTag => 'Incomplete data';

  @override
  String get studentAttachmentsEmpty => 'No documents yet';

  @override
  String get studentAttachmentsLocked =>
      'Complete the required lessons or enroll to access these documents.';

  @override
  String get studentAttachmentsForbidden =>
      'You do not have permission to access these documents.';

  @override
  String get studentAttachmentsUnavailable =>
      'Documents are unavailable. Please try again later.';

  @override
  String get studentAttachmentsOpenFailed =>
      'Could not open this file. Refresh the list and try again.';

  @override
  String get studentAttachmentsOpen => 'Open document';

  @override
  String get studentAttachmentsRefresh => 'Refresh documents';

  @override
  String get studentCertificateNotEligible =>
      'Complete the course before requesting a certificate.';

  @override
  String get studentCertificateEnrollmentMissing =>
      'No valid enrollment was found for this certificate.';

  @override
  String get parentApiForbidden =>
      'You don\'t have permission to view this information for your child.';

  @override
  String get parentApiNotLinked =>
      'Your account is not linked (or the link is not active yet) with this child.';

  @override
  String get parentApiLoadFailed => 'Couldn\'t load data. Please try again.';

  @override
  String parentLearningClassCount(int count) {
    return '$count classes';
  }

  @override
  String get parentLearningFollowClasses =>
      'Follow the classes your child is taking';

  @override
  String get parentLearningNoClasses => 'No classes yet';

  @override
  String get parentLearningPickClass => 'Choose a class';

  @override
  String parentClassNoClassesMessage(String name) {
    return '$name hasn\'t joined any class yet.';
  }

  @override
  String get parentClassNotFound => 'Class not found';

  @override
  String get parentClassNotFoundMessage =>
      'This class doesn\'t belong to your child or is no longer available.';

  @override
  String get parentClassNoTeacher => 'No teacher assigned yet';

  @override
  String get parentClassTeaching => 'Teaching';

  @override
  String get parentClassScheduleLabel => 'Regular schedule';

  @override
  String get parentClassNoSchedule => 'No regular schedule';

  @override
  String get parentClassProgressTitle => 'PROGRESS & RESULTS';

  @override
  String parentClassMetricSessions(int percent) {
    return 'Sessions ($percent% done)';
  }

  @override
  String get parentClassMetricAttendance => 'Attendance';

  @override
  String get parentClassMetricAverage => 'Average score';

  @override
  String get parentClassSessionsTitle => 'SESSIONS';

  @override
  String parentClassSessionCount(int count) {
    return '$count sessions';
  }

  @override
  String get parentClassNoSessions => 'This class has no sessions yet.';

  @override
  String get parentClassSessionToday => 'Just finished';

  @override
  String get parentClassSessionCompleted => 'Completed';

  @override
  String get parentClassSessionInProgress => 'In progress';

  @override
  String get parentClassSessionUpcoming => 'Upcoming';

  @override
  String get parentClassSessionCancelled => 'Cancelled';

  @override
  String get parentClassAttendancePresent => 'Present';

  @override
  String get parentClassAttendanceAbsent => 'Absent';

  @override
  String get parentClassAttendanceLate => 'Late';

  @override
  String get parentClassAttendanceExcused => 'Excused';

  @override
  String get parentHomeworkNoSubmission => 'Your child hasn\'t submitted yet';

  @override
  String get parentInsightsPeriodWeek => 'Last 7 days';

  @override
  String get parentInsightsPeriodMonth => 'Last 4 weeks';

  @override
  String get parentInsightsNoPeriod => 'No period data yet';

  @override
  String get parentInsightsAverageScore => 'Average score';

  @override
  String get parentInsightsAttendanceRate => 'Attendance';

  @override
  String get parentInsightsSubmitted => 'Submitted';

  @override
  String get parentInsightsOverdue => 'Overdue';

  @override
  String get parentInsightsNotesTitle => 'NOTES';

  @override
  String get parentInsightsNoNotes => 'No warnings in this period.';

  @override
  String get parentInsightsSeriesTitle => 'OVER THE PERIOD';

  @override
  String parentInsightsSubmittedCount(int count) {
    return '$count submitted';
  }

  @override
  String parentInsightsPrevious(String value) {
    return 'Previous: $value';
  }

  @override
  String get parentInsightsRuleBased =>
      'Figures are computed by fixed rules from grades, submissions and attendance (no AI).';

  @override
  String parentRecommendedLessons(int count) {
    return '$count lessons';
  }

  @override
  String get parentRecommendedFree => 'Free';

  @override
  String get parentRecommendedRuleSubtitle =>
      'Based on the courses your child is taking';

  @override
  String parentCourseReviews(int count) {
    return '$count reviews';
  }

  @override
  String parentCourseStudents(int count) {
    return '$count students';
  }

  @override
  String get parentCourseObjectives => 'WHAT YOUR CHILD WILL LEARN';

  @override
  String get parentCourseSpecLevel => 'Level';

  @override
  String get parentCourseSpecLessons => 'Lessons';

  @override
  String get parentCourseSpecDuration => 'Duration';

  @override
  String parentCourseDurationMinutes(int count) {
    return '$count minutes';
  }

  @override
  String get parentCourseLevelBeginner => 'Beginner';

  @override
  String get parentCourseLevelIntermediate => 'Intermediate';

  @override
  String get parentCourseLevelAdvanced => 'Advanced';

  @override
  String get parentCourseLevelAll => 'All levels';

  @override
  String get studentLessonPrevious => 'Previous';

  @override
  String get studentLessonPreviousLesson => 'Previous lesson';

  @override
  String get studentLessonCourseStart => 'Course start';

  @override
  String get studentLessonCounterLabel => 'Lesson';

  @override
  String get studentLessonNextLesson => 'Next lesson';

  @override
  String get studentLessonFinish => 'Finish';

  @override
  String get studentCourseShareUnavailable =>
      'Sharing courses is not available in the app yet';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get settingsFamily => 'Family';

  @override
  String get settingsFamilyLink => 'Parent link';

  @override
  String get studentAssignmentsTitle => 'Assignments';

  @override
  String get studentAssignmentsHomeTitle => 'Assignments to complete';

  @override
  String get studentAssignmentsSeeAll => 'See all';

  @override
  String studentAssignmentsTabLabel(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get studentAssignmentStatusTodo => 'To do';

  @override
  String get studentAssignmentStatusOverdue => 'Overdue';

  @override
  String get studentAssignmentStatusSubmitted => 'Submitted';

  @override
  String get studentAssignmentStatusGraded => 'Graded';

  @override
  String get studentAssignmentAwaitingGrade => 'Awaiting grade';

  @override
  String studentAssignmentDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get studentAssignmentDueToday => 'Due today';

  @override
  String get studentAssignmentNoDue => 'No due date';

  @override
  String studentAssignmentDueAt(String date) {
    return 'Due $date';
  }

  @override
  String studentAssignmentScore(String score, String max) {
    return 'Score $score/$max';
  }

  @override
  String studentAssignmentSubmittedAt(String time) {
    return 'Submitted on the web at $time';
  }

  @override
  String get studentAssignmentSubmittedOnWeb => 'Submitted on the web';

  @override
  String get studentAssignmentWaitingGrade =>
      'Your teacher has not graded it yet.';

  @override
  String get studentAssignmentGradedMessage =>
      'Your teacher has graded this assignment.';

  @override
  String get studentAssignmentSubmitOnWeb =>
      'Submit this assignment on the 40Study website. The app does not support submitting yet.';

  @override
  String get studentAssignmentLateAllowed =>
      'The deadline has passed, but late submissions are still accepted.';

  @override
  String get studentAssignmentLateClosed => 'The deadline has passed.';

  @override
  String get studentAssignmentTypeHomework => 'Homework';

  @override
  String get studentAssignmentTypeProject => 'Project';

  @override
  String get studentAssignmentTypeLiveCoding => 'Live coding';

  @override
  String get studentAssignmentDescription => 'Description';

  @override
  String get studentAssignmentNoDescription => 'No description yet.';

  @override
  String get studentAssignmentOpenCourse => 'Open course';

  @override
  String get studentAssignmentDetailTitle => 'Assignment details';

  @override
  String get studentAssignmentsEmptyTab => 'No assignments here';

  @override
  String get studentAssignmentsEmptyHomeTitle => 'No pending assignments';

  @override
  String get studentAssignmentsEmptyHomeMessage =>
      'Great! You have completed all assigned tasks.';

  @override
  String get studentAssignmentsLoadFailed => 'Could not load assignments';

  @override
  String get studentAssignmentCourseFallback => 'Class assignment';

  @override
  String get studentSearchHint => 'Search courses, lessons...';

  @override
  String get studentSearchRecent => 'Recent searches';

  @override
  String get studentSearchClearAll => 'Clear all';

  @override
  String get studentSearchRecommended => 'Recommended for you';

  @override
  String get studentSearchPersonalized => 'Personalized';

  @override
  String get studentSearchNoRecommendations => 'No course recommendations yet';

  @override
  String get studentSearchNoResults => 'No results found';

  @override
  String studentSearchEmptyQuery(String query) {
    return 'No results for \"$query\". Try another keyword.';
  }

  @override
  String studentSearchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String studentSearchLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get studentSearchAll => 'All';

  @override
  String get studentSearchCourse => 'Course';

  @override
  String get studentSearchLesson => 'Lesson';

  @override
  String get studentSearchQuiz => 'Quiz';

  @override
  String get studentSearchHistoryReason => 'Related to your searches';

  @override
  String get studentSearchLearningReason => 'Related to your learning';

  @override
  String studentSearchRatingReason(String rating) {
    return 'Learner rating: $rating';
  }

  @override
  String get studentSearchDiscoverReason => 'Explore this course';

  @override
  String get studentHelpUnavailable => 'Live chat (Not available yet)';

  @override
  String get studentHelpUnavailableDescription =>
      'This feature is not available yet';

  @override
  String get studentHelpEmailAddress => 'support@fortex.edu.vn';

  @override
  String get studentPortfolioDemo => 'DEMO — Sample portfolio data';

  @override
  String get studentPortfolioUnavailable => 'Portfolio is not available yet';

  @override
  String get studentPortfolioAccountCategory => 'STUDENT ACCOUNT';

  @override
  String get studentPortfolioProfileTitle => 'Personal information';

  @override
  String get studentGradesTitle => 'My grades';

  @override
  String get studentGradesEmpty =>
      'No grades yet. Grades appear after your teacher marks your work.';

  @override
  String get studentGradesNoData => 'No data available';

  @override
  String studentGradesGradedBy(String name) {
    return 'Graded by $name';
  }

  @override
  String studentGradesScore(String score, String maxScore) {
    return '$score/$maxScore';
  }

  @override
  String get studentAttendanceTitle => 'Attendance';

  @override
  String get studentAttendanceEmpty => 'No attendance records yet.';

  @override
  String get studentAttendancePresent => 'Present';

  @override
  String get studentAttendanceAbsent => 'Absent';

  @override
  String get studentAttendanceLate => 'Late';

  @override
  String get studentAttendanceExcused => 'Excused';

  @override
  String get studentAttendanceUnknown => 'No data available';

  @override
  String get studentAttendanceLoadMore => 'Load more';

  @override
  String studentAttendanceLateMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes late',
      one: '1 minute late',
    );
    return '$_temp0';
  }

  @override
  String studentLessonContentSectionLessonBadge(int section, int lesson) {
    return 'Section $section • Lesson $lesson';
  }

  @override
  String get studentLessonContentStatusCompleted => 'Completed';

  @override
  String get studentLessonContentStatusInProgress => 'In progress';

  @override
  String studentLessonContentProgressLabel(int percent) {
    return 'Lesson progress: $percent%';
  }

  @override
  String studentLessonContentTotalDuration(String duration) {
    return 'Total duration: $duration';
  }

  @override
  String get studentLessonContentDescriptionTitle => 'About this lesson';

  @override
  String get studentLessonContentOutlineTitle => 'Lesson outline';

  @override
  String studentLessonContentPartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get studentLessonContentEmpty => 'This lesson has no content yet';

  @override
  String get studentLessonContentTypeVideo => 'Video';

  @override
  String get studentLessonContentTypeArticle => 'Article';

  @override
  String get studentLessonContentTypeExercise => 'Exercise';

  @override
  String get studentLessonContentTypeQuiz => 'Quiz';

  @override
  String get studentLessonContentTypeLivestream => 'Live';

  @override
  String get studentLessonContentTypeOther => 'Content';

  @override
  String get studentLessonContentViewed => 'Viewed';

  @override
  String get studentAchievementTrendNoData => 'No weekly study data yet';

  @override
  String studentAchievementTotalStudyMinutes(int minutes) {
    return 'Total study time: $minutes min';
  }

  @override
  String get studentAchievementWeekdayMon => 'Mon';

  @override
  String get studentAchievementWeekdayTue => 'Tue';

  @override
  String get studentAchievementWeekdayWed => 'Wed';

  @override
  String get studentAchievementWeekdayThu => 'Thu';

  @override
  String get studentAchievementWeekdayFri => 'Fri';

  @override
  String get studentAchievementWeekdaySat => 'Sat';

  @override
  String get studentAchievementWeekdaySun => 'Sun';

  @override
  String studentAchievementLevelBadge(int level) {
    return 'LEVEL $level';
  }

  @override
  String studentAchievementLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String studentAchievementLevelProgressTo(int level) {
    return 'Progress to level $level';
  }

  @override
  String studentAchievementLevelProgressHint(int percent, int level) {
    return '$percent% of level $level completed';
  }

  @override
  String get studentAchievementLevelProgressComplete =>
      'Current level goal completed!';

  @override
  String studentAchievementXpValue(String xp) {
    return '$xp XP';
  }

  @override
  String studentAchievementXpEarned(String xp) {
    return '$xp XP earned';
  }

  @override
  String studentAchievementBadgeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count badges',
      one: '1 badge',
    );
    return '$_temp0';
  }

  @override
  String studentAchievementBadgesUnlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count badges unlocked',
      one: '1 badge unlocked',
    );
    return '$_temp0';
  }

  @override
  String studentAchievementStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day learning streak',
      one: '1-day learning streak',
    );
    return '$_temp0';
  }

  @override
  String studentAchievementPodStreakValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get studentAchievementPodStreakLabel => 'Streak';

  @override
  String studentAchievementPodHoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get studentAchievementPodHoursLabel => 'Study time';

  @override
  String studentAchievementPodLessonsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get studentAchievementPodLessonsLabel => 'Completed';

  @override
  String get studentAchievementHeroStreakLabel => 'day streak';

  @override
  String get studentAchievementHeroCoursesLabel => 'courses completed';

  @override
  String get studentAchievementHeroStudiedLabel => 'studied';

  @override
  String get studentAchievementLevelProgress => 'Level progress';

  @override
  String get studentAchievementContinueTag => 'CONTINUE LEARNING';

  @override
  String get studentAchievementContinueCourseFallback => 'Your course';

  @override
  String studentAchievementContinueLesson(int number) {
    return 'Lesson $number';
  }

  @override
  String get studentCertificateSectionIssued => 'Issued certificates';

  @override
  String get studentCertificateEmptyCategory =>
      'No certificates in this category yet';

  @override
  String get studentCertificateCourseFallback => 'Course';

  @override
  String studentCertificateIssuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count certificates issued',
      one: '1 certificate issued',
    );
    return '$_temp0';
  }

  @override
  String get studentCertificateHeroOverline => 'ACADEMIC CREDENTIALS';

  @override
  String get studentCertificateHeroTitle => 'Certificates & Diplomas';

  @override
  String get studentCertificateHeroVerifyNote =>
      'Each certificate has a verifiable certificate number';

  @override
  String get studentCertificateCardTag => 'COMPLETION CERTIFICATE';

  @override
  String get studentCertificateValidBadge => 'VALID';

  @override
  String get studentCertificateInvalidBadge => 'NO LONGER VALID';

  @override
  String studentCertificateInstructor(String name) {
    return 'Instructor: $name';
  }

  @override
  String get studentInstructorProfileTitle => 'Instructor profile';

  @override
  String get studentInstructorFallbackName => 'Instructor';

  @override
  String get studentInstructorVerified => 'Verified';

  @override
  String studentInstructorJoinedSince(String date) {
    return 'Joined $date';
  }

  @override
  String get studentInstructorProfileHidden =>
      'This instructor has hidden their personal information. You can still view their courses.';

  @override
  String get studentInstructorStatCourses => 'Courses';

  @override
  String get studentInstructorStatStudents => 'Students';

  @override
  String get studentInstructorStatReviews => 'Reviews';

  @override
  String get studentInstructorStatRating => 'Avg. rating';

  @override
  String get studentInstructorNoRating => 'N/A';

  @override
  String get studentInstructorAbout => 'About';

  @override
  String get studentInstructorSpecialization => 'Specialization';

  @override
  String get studentInstructorEducation => 'Education';

  @override
  String get studentInstructorExperience => 'Experience';

  @override
  String studentInstructorExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years of experience',
      one: '1 year of experience',
    );
    return '$_temp0';
  }

  @override
  String get studentInstructorDepartment => 'Department';

  @override
  String studentInstructorCoursesOf(String name) {
    return 'Courses by $name';
  }

  @override
  String get studentInstructorCoursesTitle => 'Instructor\'s courses';

  @override
  String get studentInstructorSeeAll => 'See all';

  @override
  String get studentInstructorNoCourses =>
      'This instructor has no published courses yet.';

  @override
  String get studentInstructorLoadFailed =>
      'Couldn\'t load the instructor profile';

  @override
  String get studentInstructorNotFound => 'This instructor could not be found.';

  @override
  String studentInstructorLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String studentInstructorCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String studentInstructorStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String studentInstructorDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String studentInstructorDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get studentInstructorFree => 'Free';

  @override
  String studentInstructorPrice(String amount) {
    return '$amount ₫';
  }

  @override
  String get studentInstructorLevelBeginner => 'Beginner';

  @override
  String get studentInstructorLevelIntermediate => 'Intermediate';

  @override
  String get studentInstructorLevelAdvanced => 'Advanced';

  @override
  String get studentInstructorViewPage => 'View instructor page';

  @override
  String get studentInstructorReviewsTitle => 'Student reviews';

  @override
  String get studentInstructorReviewsNoData =>
      'No data yet. Reviews are shown on each course page.';

  @override
  String studentInstructorReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count reviews)',
      one: '(1 review)',
    );
    return '$_temp0';
  }

  @override
  String get studentNotesComposerHint => 'Write down what you just learned...';

  @override
  String studentNotesAtTimestamp(String time) {
    return 'At $time';
  }

  @override
  String get studentNotesSaveButton => 'Save note';

  @override
  String get studentNotesSaving => 'Saving...';

  @override
  String studentNotesHeader(int count) {
    return 'Your notes ($count)';
  }

  @override
  String get studentNotesSyncedBadge => 'Synced with web';

  @override
  String get studentNotesEmptyTitle => 'No notes yet';

  @override
  String get studentNotesEmptyMessage =>
      'Take notes to remember what you have learned!';

  @override
  String get studentNotesLoadFailed => 'Couldn\'t load your notes.';

  @override
  String get studentNotesCreated => 'Note saved';

  @override
  String get studentNotesUpdated => 'Note updated';

  @override
  String get studentNotesDeleted => 'Note deleted';

  @override
  String get studentNotesCopied => 'Note copied to clipboard';

  @override
  String get studentNotesCopyTooltip => 'Copy note';

  @override
  String get studentNotesEditTooltip => 'Edit note';

  @override
  String get studentNotesDeleteTooltip => 'Delete note';

  @override
  String get studentNotesDeleteConfirmTitle => 'Delete this note?';

  @override
  String get studentNotesDeleteConfirmMessage =>
      'This note will be permanently deleted.';

  @override
  String get studentNotesDeleteButton => 'Delete';

  @override
  String get studentNotesForbidden => 'Enroll in this course to use notes.';

  @override
  String get studentNotesSaveFailed =>
      'Couldn\'t save the note. Your text has been kept.';

  @override
  String get studentNotesDeleteFailed => 'Couldn\'t delete the note.';

  @override
  String get studentNotesJustNow => 'Just now';

  @override
  String studentNotesMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String studentNotesHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String studentNotesDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String studentReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get studentReviewEmpty => 'This course has no reviews yet.';

  @override
  String get studentReviewLoadFailed => 'Couldn\'t load reviews.';

  @override
  String get studentReviewLoadMore => 'Load more reviews';

  @override
  String get studentReviewWriteTitle => 'Write your review';

  @override
  String get studentReviewEditTitle => 'Edit your review';

  @override
  String get studentReviewYourReview => 'Your review';

  @override
  String get studentReviewCommentHint =>
      'Share your thoughts about the course (optional)';

  @override
  String get studentReviewSubmit => 'Submit review';

  @override
  String get studentReviewUpdate => 'Update review';

  @override
  String get studentReviewCancel => 'Cancel';

  @override
  String get studentReviewEdit => 'Edit';

  @override
  String get studentReviewDelete => 'Delete';

  @override
  String get studentReviewDeleteConfirmTitle => 'Delete your review?';

  @override
  String get studentReviewDeleteConfirmMessage =>
      'Your review will be removed from this course.';

  @override
  String studentReviewStarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get studentReviewRatingRequired => 'Pick a star rating to submit.';

  @override
  String studentReviewHelpful(int count) {
    return 'Helpful ($count)';
  }

  @override
  String get studentReviewAnonymous => 'Learner';

  @override
  String get studentReviewCreated => 'Review submitted. Thank you!';

  @override
  String get studentReviewUpdated => 'Review updated';

  @override
  String get studentReviewDeleted => 'Review deleted';

  @override
  String get studentReviewNotEnrolled =>
      'Only enrolled learners who don\'t teach this course can review it.';

  @override
  String get studentReviewAlreadyReviewed =>
      'You have already reviewed this course.';

  @override
  String get studentReviewNotFound => 'This review no longer exists.';

  @override
  String get studentReviewActionFailed =>
      'Something went wrong. Please try again.';

  @override
  String get studentReviewEnrollToWrite =>
      'Enroll in this course to write a review.';

  @override
  String get studentNotesVideoDemoBadge => 'SAMPLE VIDEO (DEMO)';

  @override
  String studentNotesTooLong(int max) {
    return 'Notes can be at most $max characters.';
  }

  @override
  String studentNotesCharCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String studentHelpEmailOpenFailed(String email) {
    return 'Could not open an email app. Please email $email.';
  }

  @override
  String get studentCoinsTitle => 'My coins';

  @override
  String studentCoinsBalance(String amount) {
    return 'Balance: $amount coins';
  }

  @override
  String get studentCoinsHistory => 'Transaction history';

  @override
  String get studentCoinsTransaction => 'Coin transaction';

  @override
  String get studentCoinsEmpty => 'No transactions yet';

  @override
  String get studentCoinsRewards => 'Coin rewards';

  @override
  String get studentCoinsRewardsEmpty => 'No rewards available';

  @override
  String studentCoinsCost(String amount) {
    return '$amount coins';
  }

  @override
  String get studentCoinsRedeem => 'Redeem';

  @override
  String studentCoinsConfirm(String title, String amount) {
    return 'Redeem $title for $amount coins?';
  }

  @override
  String get studentCoinsCancel => 'Cancel';

  @override
  String get studentCoinsSuccess => 'Reward redeemed. View it in My vouchers.';

  @override
  String get studentCoinsInsufficient => 'Not enough coins';

  @override
  String get studentCoinsOutOfStock => 'Out of stock';

  @override
  String get studentCoinsOwned => 'You already own this voucher';

  @override
  String get studentCoinsUnavailable => 'Reward unavailable';

  @override
  String get studentCoinsMore => 'Load more';

  @override
  String get studentVoucherTitle => 'My vouchers';

  @override
  String get studentVoucherEmpty => 'No vouchers yet';

  @override
  String get studentVoucherWeb => 'Use when buying courses on the web.';

  @override
  String get studentVoucherActive => 'Eligible to use';

  @override
  String get studentVoucherInactive => 'Inactive';

  @override
  String get studentVoucherExpired => 'Expired';

  @override
  String get studentVoucherUnavailable => 'Currently unavailable';

  @override
  String get studentVoucherUsageNote =>
      'Personal usage history is unavailable. Eligibility is checked by the server.';

  @override
  String studentVoucherDiscount(String amount) {
    return '$amount off';
  }

  @override
  String studentVoucherPoints(String amount) {
    return '$amount points';
  }

  @override
  String get studentVoucherNoData => 'Discount information unavailable';

  @override
  String studentVoucherExpiry(String date) {
    return 'Expires: $date';
  }

  @override
  String get studentVoucherNoExpiry => 'No expiry date';

  @override
  String get studentVoucherCopy => 'Copy code';

  @override
  String get studentVoucherCopied => 'Code copied';

  @override
  String get studentVoucherCopyFailed =>
      'Could not copy. Select the code to copy manually.';

  @override
  String get studentLeaderboardTitle => 'Leaderboard';

  @override
  String get studentLeaderboardScope => 'Scope';

  @override
  String get studentLeaderboardGlobal => 'All students';

  @override
  String get studentLeaderboardWeekly => 'Week';

  @override
  String get studentLeaderboardMonthly => 'Month';

  @override
  String get studentLeaderboardAllTime => 'All time';

  @override
  String get studentLeaderboardMyRank => 'My rank';

  @override
  String get studentLeaderboardUnranked => 'No rank data for this period.';

  @override
  String get studentLeaderboardClassUnranked =>
      'Your rank is unavailable in the top 100 for this class.';

  @override
  String get studentLeaderboardEmpty => 'No learners on this leaderboard yet.';

  @override
  String get studentLeaderboardAnonymous => 'Anonymous learner';

  @override
  String get studentLeaderboardTopLimit => 'Showing up to 100 learners.';

  @override
  String get studentLeaderboardClassesError => 'Could not load class choices.';

  @override
  String get studentLeaderboardMyRankError => 'Could not load your rank.';

  @override
  String get studentLeaderboardUnavailable =>
      'This leaderboard is unavailable or you no longer have access.';

  @override
  String studentLeaderboardPoints(int points) {
    return '$points points';
  }

  @override
  String studentLeaderboardRank(int rank) {
    return 'Rank $rank';
  }

  @override
  String studentLeaderboardPointsCount(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get studentPublicProfileTitle => 'Public profile';

  @override
  String get studentPublicProfilePrivate => 'This profile is private.';

  @override
  String get studentPublicProfileNotFound => 'Profile not found.';

  @override
  String studentPublicProfileJoined(String date) {
    return 'Joined: $date';
  }

  @override
  String get studentPublicProfileLevel => 'Level';

  @override
  String get studentPublicProfilePoints => 'Points';

  @override
  String get studentPublicProfileStreak => 'Daily streak';

  @override
  String get studentPublicProfileCourseCount => 'Courses completed';

  @override
  String get studentPublicProfileAchievements => 'Featured achievements';

  @override
  String get studentPublicProfileCourses => 'Completed courses';

  @override
  String get studentPublicProfileActivity => 'Learning activity';

  @override
  String studentPublicProfileActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get studentPublicProfileEmpty => 'No data yet.';

  @override
  String get studentCertVerifyTitle => 'Verify certificate';

  @override
  String get studentCertVerifyNumber => 'Certificate number';

  @override
  String get studentCertVerifySubmit => 'Verify';

  @override
  String get studentCertVerifyRequired => 'Enter a certificate number.';

  @override
  String get studentCertVerifyValid => 'Valid certificate';

  @override
  String get studentCertVerifyInvalid =>
      'Invalid certificate or certificate not found.';

  @override
  String get studentCertVerifyRevoked => 'This certificate has been revoked.';

  @override
  String get studentCertVerifyName => 'Learner';

  @override
  String get studentCertVerifyCourse => 'Course';

  @override
  String studentCertVerifyIssued(String date) {
    return 'Issued on: $date';
  }

  @override
  String get studentDiscussionForumTitle => 'Discussion forum';

  @override
  String get studentDiscussionDetailTitle => 'Discussion';

  @override
  String get studentDiscussionLessonTab => 'Q&A';

  @override
  String get studentDiscussionCategoryAll => 'All';

  @override
  String get studentDiscussionCategoryProgramming => 'Programming';

  @override
  String get studentDiscussionCategoryDesign => 'Design';

  @override
  String get studentDiscussionCategoryLearningTips => 'Learning tips';

  @override
  String get studentDiscussionCategoryProject => 'Projects';

  @override
  String get studentDiscussionCategoryQna => 'Q&A';

  @override
  String get studentDiscussionCategoryGeneral => 'General';

  @override
  String get studentDiscussionForumEmpty => 'No posts yet.';

  @override
  String get studentDiscussionLessonEmpty =>
      'No questions for this lesson yet. Ask the first one!';

  @override
  String get studentDiscussionNewPost => 'New post';

  @override
  String get studentDiscussionAskQuestion => 'Ask a question';

  @override
  String get studentDiscussionTitleLabel => 'Title';

  @override
  String get studentDiscussionContentLabel => 'Content';

  @override
  String get studentDiscussionCategoryLabel => 'Category';

  @override
  String studentDiscussionTitleTooShort(int min) {
    return 'Title must be at least $min characters';
  }

  @override
  String studentDiscussionTitleTooLong(int max) {
    return 'Title must be at most $max characters';
  }

  @override
  String get studentDiscussionContentRequired => 'Please enter content';

  @override
  String get studentDiscussionSubmit => 'Post';

  @override
  String get studentDiscussionPosted => 'Posted';

  @override
  String get studentDiscussionSubmitFailed =>
      'Could not post. Please try again.';

  @override
  String studentDiscussionReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get studentDiscussionUpvote => 'Mark as helpful';

  @override
  String get studentDiscussionRemoveUpvote => 'Remove helpful mark';

  @override
  String get studentDiscussionAuthorUnknown => 'User';

  @override
  String studentDiscussionCommentsTitle(int count) {
    return 'Comments ($count)';
  }

  @override
  String get studentDiscussionCommentsEmpty => 'No comments yet.';

  @override
  String get studentDiscussionCommentHint => 'Write a comment...';

  @override
  String get studentDiscussionCommentSend => 'Send comment';

  @override
  String get studentDiscussionCommentFailed =>
      'Could not send the comment. Please try again.';

  @override
  String get studentDiscussionDelete => 'Delete';

  @override
  String get studentDiscussionDeletePostTitle => 'Delete this post?';

  @override
  String get studentDiscussionDeletePostMessage =>
      'The post and its comments will be removed. This cannot be undone.';

  @override
  String get studentDiscussionDeleteCommentTitle => 'Delete this comment?';

  @override
  String get studentDiscussionDeleteCommentMessage => 'This cannot be undone.';

  @override
  String get studentDiscussionDeleted => 'Deleted';

  @override
  String get studentDiscussionForbidden =>
      'You don\'t have permission to do this.';

  @override
  String get studentDiscussionNotEnrolled =>
      'Enroll in the course to view and ask questions.';

  @override
  String get studentDiscussionNotFound =>
      'This post doesn\'t exist or has been removed.';

  @override
  String get studentDiscussionLessonNotFound => 'Lesson not found.';

  @override
  String get studentDiscussionLoadMore => 'Load more';

  @override
  String get studentDiscussionLoadMoreFailed => 'Could not load more.';

  @override
  String get studentDiscussionActionFailed =>
      'Could not update. Please try again.';

  @override
  String get studentDiscussionRefreshFailed =>
      'Could not refresh; showing previous data.';

  @override
  String get studentDiscussionOpenDetail => 'View discussion';

  @override
  String get studentCoinsPending =>
      'Your previous redemption is still processing. Try again shortly.';

  @override
  String get studentLiveRoomTitle => 'Live class';

  @override
  String get studentLiveLoading => 'Joining the class…';

  @override
  String get studentLiveConnecting => 'Connecting to the classroom…';

  @override
  String get studentLiveReconnecting => 'Connection lost, reconnecting…';

  @override
  String get studentLiveDisconnected =>
      'You were disconnected from the classroom.';

  @override
  String get studentLiveReconnectButton => 'Reconnect';

  @override
  String get studentLiveWaitingTeacher =>
      'The teacher hasn\'t turned on the camera or shared the screen yet.';

  @override
  String get studentLiveAudioActive => 'You can hear the teacher\'s audio';

  @override
  String studentLiveScreenShareLabel(String name) {
    return '$name · Screen';
  }

  @override
  String get studentLiveViewOnlyHint =>
      'You are watching and listening. Your mic and camera stay off.';

  @override
  String studentLiveParticipantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other people in the room',
      one: '1 other person in the room',
    );
    return '$_temp0';
  }

  @override
  String get studentLiveLeaveButton => 'Leave class';

  @override
  String get studentLiveBackButton => 'Go back';

  @override
  String get studentLiveErrorNotStarted =>
      'The class hasn\'t started yet. Come back when the teacher starts it.';

  @override
  String get studentLiveErrorEnded => 'This class has ended.';

  @override
  String get studentLiveErrorNotMember =>
      'You are not in the class for this session.';

  @override
  String get studentLiveErrorKicked =>
      'The teacher removed you from this class.';

  @override
  String get studentLiveErrorFull =>
      'The classroom is full. Please try again later.';

  @override
  String get studentLiveErrorNotFound => 'This class could not be found.';

  @override
  String get studentLiveErrorUnavailable =>
      'Live classes are not available right now. Please try again later.';

  @override
  String get studentLiveErrorConnectFailed =>
      'Couldn\'t connect to the classroom. Check your network and try again.';

  @override
  String get studentLiveErrorDuplicate =>
      'You joined this class on another device.';

  @override
  String get studentLiveJoinButton => 'Join live class';

  @override
  String get studentLiveNowTitle => 'Live now';

  @override
  String get studentLiveSessionsError => 'Couldn\'t load live classes.';

  @override
  String get studentLiveUntitled => 'Live session';

  @override
  String get studentContestsTitle => 'Contests';

  @override
  String get studentContestTabAll => 'All';

  @override
  String get studentContestTabActive => 'Ongoing';

  @override
  String get studentContestTabUpcoming => 'Upcoming';

  @override
  String get studentContestTabEnded => 'Ended';

  @override
  String get studentContestTabFinalized => 'Results out';

  @override
  String get studentContestTabMine => 'My contests';

  @override
  String get studentContestEmpty => 'No contests yet';

  @override
  String get studentContestEmptyMine => 'You have not joined any contest yet';

  @override
  String get studentContestEmptyFiltered => 'No contests in this tab';

  @override
  String get studentContestLoadFailed => 'Could not load contests';

  @override
  String get studentContestLoadMore => 'Load more';

  @override
  String get studentContestTypeQuiz => 'Quiz';

  @override
  String get studentContestTypeCoding => 'Coding';

  @override
  String get studentContestPhaseUpcoming => 'Upcoming';

  @override
  String get studentContestPhaseActive => 'Ongoing';

  @override
  String get studentContestPhaseEnded => 'Ended';

  @override
  String get studentContestPhaseFinalized => 'Results out';

  @override
  String get studentContestPhaseOther => 'Unavailable';

  @override
  String studentContestStartsAt(String time) {
    return 'Starts: $time';
  }

  @override
  String studentContestEndsAt(String time) {
    return 'Ends: $time';
  }

  @override
  String studentContestDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String studentContestQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String studentContestParticipants(int count) {
    return '$count participants';
  }

  @override
  String studentContestParticipantsMax(int count, int max) {
    return '$count/$max participants';
  }

  @override
  String studentContestCourse(String title) {
    return 'Course: $title';
  }

  @override
  String get studentContestDetailTitle => 'Contest';

  @override
  String get studentContestDescription => 'Description';

  @override
  String get studentContestSchedule => 'Schedule';

  @override
  String get studentContestPrizes => 'Prizes';

  @override
  String studentContestPrizeRank(int rank) {
    return 'Rank $rank';
  }

  @override
  String studentContestPrizeRankRange(int from, int to) {
    return 'Rank $from–$to';
  }

  @override
  String get studentContestPrizeCertificate => 'Certificate';

  @override
  String studentContestPrizeVoucher(String name) {
    return 'Voucher: $name';
  }

  @override
  String studentContestCertificateMin(String percent) {
    return 'Certificate for scores from $percent';
  }

  @override
  String get studentContestCodingOnWeb =>
      'Coding contests are done on the 40Study website.';

  @override
  String get studentContestJoin => 'Join contest';

  @override
  String get studentContestStart => 'Start';

  @override
  String get studentContestContinue => 'Continue';

  @override
  String get studentContestViewResult => 'View result';

  @override
  String get studentContestViewCertificate => 'View certificate';

  @override
  String get studentContestViewLeaderboard => 'Leaderboard';

  @override
  String studentContestRegisteredUpcoming(String time) {
    return 'You are registered. The contest starts at $time.';
  }

  @override
  String get studentContestRegisteredMissed =>
      'You registered but did not take the contest in time.';

  @override
  String get studentContestExpiredInfo =>
      'Your time ran out; this attempt was not counted.';

  @override
  String get studentContestBlockLogin => 'Sign in to join this contest.';

  @override
  String get studentContestBlockRole => 'Only students can join contests.';

  @override
  String get studentContestBlockOwner =>
      'You created this contest so you cannot join it.';

  @override
  String get studentContestBlockCourse =>
      'This contest is only for students of the linked course.';

  @override
  String get studentContestBlockFull => 'This contest is full.';

  @override
  String get studentContestBlockClosed => 'Registration is closed.';

  @override
  String get studentContestBlockUnknown =>
      'You cannot join this contest right now.';

  @override
  String studentContestJoinFailed(String reason) {
    return 'Could not join: $reason';
  }

  @override
  String get studentContestNotFound => 'Contest not found.';

  @override
  String get studentContestErrorNotActive =>
      'The contest is not open for taking right now.';

  @override
  String get studentContestErrorNotJoined =>
      'You have not registered for this contest.';

  @override
  String get studentContestErrorAlreadySubmitted =>
      'You have already submitted.';

  @override
  String get studentContestErrorDeadline => 'Time is up for this attempt.';

  @override
  String get studentContestErrorRateLimited =>
      'Too many requests. Please wait a moment.';

  @override
  String get studentContestReadyTitle => 'Ready to start?';

  @override
  String get studentContestReadyBody =>
      'The timer starts when you tap Start and the server keeps the time. When time runs out your answers are submitted automatically. You can submit only once.';

  @override
  String get studentContestPreparing => 'Preparing questions…';

  @override
  String get studentContestStartFailed => 'Could not start the contest';

  @override
  String studentContestAnswered(int answered, int total) {
    return 'Answered $answered/$total';
  }

  @override
  String get studentContestTimeLeft => 'Time left';

  @override
  String get studentContestSubmit => 'Submit';

  @override
  String get studentContestSubmitting => 'Submitting…';

  @override
  String get studentContestSubmitConfirmTitle => 'Submit your answers?';

  @override
  String studentContestSubmitConfirmBody(int answered, int total) {
    return 'You answered $answered/$total questions. You cannot change answers after submitting.';
  }

  @override
  String get studentContestKeepWorking => 'Keep working';

  @override
  String studentContestSubmitFailed(String reason) {
    return 'Submission failed, your answers are kept. $reason';
  }

  @override
  String get studentContestRetrySubmit => 'Submit again';

  @override
  String get studentContestTimeUp => 'Time is up. Submitting your answers…';

  @override
  String get studentContestTimeUpRetry =>
      'Time is up. Submit again before the grace period ends.';

  @override
  String studentContestQuestionLabel(int index) {
    return 'Question $index';
  }

  @override
  String studentContestPoints(String points) {
    return '$points pts';
  }

  @override
  String get studentContestHintSingle => 'Choose one answer';

  @override
  String get studentContestHintMultiple => 'Choose all correct answers';

  @override
  String get studentContestHintTrueFalse => 'True or false';

  @override
  String get studentContestHintFill => 'Type your answer';

  @override
  String get studentContestHintUnsupported =>
      'This question type is not supported in the app and will be left blank.';

  @override
  String get studentContestNoQuestions => 'This contest has no questions.';

  @override
  String get studentContestAnswerPlaceholder => 'Your answer…';

  @override
  String get studentContestLeaveTitle => 'Leave the contest?';

  @override
  String get studentContestLeaveBody =>
      'The timer keeps running on the server. You can come back while time remains.';

  @override
  String get studentContestLeave => 'Leave';

  @override
  String get studentContestSubmittedTitle => 'Submitted';

  @override
  String get studentContestAutoSubmittedTitle =>
      'Time is up, your answers were submitted';

  @override
  String studentContestServerScore(String score, String total) {
    return 'Score from server: $score/$total';
  }

  @override
  String get studentContestAlreadySubmittedBody =>
      'Each participant can submit only once.';

  @override
  String get studentContestExpiredTitle => 'Time is up';

  @override
  String get studentContestBackToContest => 'Back to contest';

  @override
  String get studentContestResultTitle => 'Your result';

  @override
  String get studentContestResultScore => 'Score';

  @override
  String get studentContestResultPercent => 'Percent';

  @override
  String get studentContestResultTime => 'Time';

  @override
  String get studentContestResultRank => 'Rank';

  @override
  String get studentContestRankPending => 'Pending';

  @override
  String studentContestSubmittedAt(String time) {
    return 'Submitted at $time';
  }

  @override
  String get studentContestNoResult =>
      'You have not submitted this contest yet.';

  @override
  String get studentContestResultLoadFailed => 'Could not load your result';

  @override
  String get studentContestAwardTitle => 'Your award';

  @override
  String studentContestAwardCertificate(String number) {
    return 'Certificate no. $number';
  }

  @override
  String studentContestAwardVoucherCode(String code) {
    return 'Code: $code';
  }

  @override
  String get studentContestNoAwardFinalized =>
      'Results are final. You did not win a prize this time.';

  @override
  String get studentContestAwardPending =>
      'Rank and prizes are available after results are finalized.';

  @override
  String get studentContestReviewTitle => 'Answers and explanations';

  @override
  String studentContestAnswersAt(String time) {
    return 'Answers will be published at $time.';
  }

  @override
  String get studentContestAnswersPending =>
      'Answers are published after the contest ends.';

  @override
  String studentContestReviewYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get studentContestReviewNoAnswer => 'No answer';

  @override
  String studentContestReviewAccepted(String answers) {
    return 'Accepted answers: $answers';
  }

  @override
  String get studentContestReviewCorrect => 'Correct';

  @override
  String get studentContestReviewWrong => 'Incorrect';

  @override
  String studentContestReviewExplanation(String text) {
    return 'Explanation: $text';
  }

  @override
  String get studentContestReviewCorrectOption => 'Correct answer';

  @override
  String get studentContestReviewYourOption => 'Your choice';

  @override
  String get studentContestLeaderboardTitle => 'Leaderboard';

  @override
  String get studentContestLeaderboardEmpty => 'No ranked participants yet';

  @override
  String get studentContestLeaderboardHidden =>
      'The leaderboard is shown after the contest ends.';

  @override
  String get studentContestLeaderboardLive => 'Live ranking, not final yet';

  @override
  String get studentContestLeaderboardFinal => 'Final ranking';

  @override
  String get studentContestLeaderboardLoadFailed =>
      'Could not load the leaderboard';

  @override
  String get studentContestYou => 'You';

  @override
  String get studentContestCertificateTitle => 'Contest certificate';

  @override
  String get studentContestCertificateNone =>
      'You have no certificate for this contest.';

  @override
  String get studentContestCertificateLoadFailed =>
      'Could not load the certificate';

  @override
  String get studentContestCertificateAwarded =>
      'is awarded this certificate for';

  @override
  String studentContestCertificateRank(int rank) {
    return 'Rank $rank';
  }

  @override
  String studentContestCertificateNumber(String number) {
    return 'Certificate no.: $number';
  }

  @override
  String studentContestCertificateIssued(String date) {
    return 'Issued: $date';
  }

  @override
  String get drawerNotifications => 'Notifications';

  @override
  String get drawerBookmarks => 'Saved';

  @override
  String get drawerSearch => 'Search';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerHelp => 'Help';

  @override
  String get drawerLogout => 'Sign out';

  @override
  String get drawerStudyCommunitySection => 'Study & community';

  @override
  String get studentQuizSkip => 'Skip';

  @override
  String get studentQuizContinue => 'Continue';

  @override
  String get studentQuizConfirmSubmitTitle => 'Submit quiz?';

  @override
  String studentQuizConfirmUnanswered(int count) {
    return 'You have $count unanswered question(s).\n\nAre you sure you want to submit now?';
  }

  @override
  String studentQuizConfirmUnansweredFlagged(int count, int flagged) {
    return 'You have $count unanswered question(s) and $flagged flagged for review.\n\nAre you sure you want to submit now?';
  }

  @override
  String studentQuizConfirmFlagged(int flagged) {
    return 'You have $flagged question(s) flagged for review.\n\nAre you sure you want to submit now?';
  }

  @override
  String get studentQuizKeepWorking => 'Keep working';

  @override
  String get studentQuizSubmitNow => 'Submit now';

  @override
  String studentQuizHeaderProgress(int current, int total, int answered) {
    return 'Question $current/$total • Answered $answered/$total';
  }

  @override
  String get studentQuizQuestionPalette => 'Question palette';

  @override
  String get studentLearningCategory => 'MODULES & COURSES';

  @override
  String get studentLearningTitle => 'My learning';

  @override
  String get studentLearningLoadError => 'Couldn\'t load your learning content';

  @override
  String get studentLearningRefreshFailed =>
      'Couldn\'t refresh. Showing previously loaded courses.';

  @override
  String get studentLearningMyCourses => 'My courses';

  @override
  String get studentLearningRecent => 'Recent';

  @override
  String get studentLearningRecommended => 'Recommended for you';

  @override
  String get studentLearningEmptyTitle => 'You haven\'t joined any courses yet';

  @override
  String get studentLearningEmptyMessage => 'Explore courses that suit you.';

  @override
  String get studentLearningExploreCourses => 'Explore courses';

  @override
  String get studentLearningEmptyAll => 'No courses.';

  @override
  String get studentLearningEmptyInProgress => 'No courses in progress.';

  @override
  String get studentLearningEmptyCompleted =>
      'You haven\'t completed any courses yet.';

  @override
  String get studentLearningEmptyUpcoming => 'No upcoming courses.';

  @override
  String get studentCourseHeroCompleted => 'Completed';

  @override
  String get studentCourseHeroInProgress => 'In progress';

  @override
  String get studentCourseHeroNotStarted => 'Not started';

  @override
  String studentCourseHeroStudents(String count) {
    return '$count students';
  }

  @override
  String get drawerCloseMenu => 'Close menu';

  @override
  String get studentAchievementBadgesLoadFailed =>
      'Couldn\'t load badges. Please try again.';

  @override
  String get authChangePasswordRevokeOthers => 'Sign out of other devices';

  @override
  String get authChangePasswordRevokeOthersHint =>
      'All other sign-in sessions will be signed out';

  @override
  String get authEditProfileEmailVerified => 'Verified';

  @override
  String studentW1LessonHeaderTitle(int index, String title) {
    return 'Lesson $index. $title';
  }

  @override
  String get studentW1LessonBookmarkCourse => 'Save course';

  @override
  String get studentW1LessonUnbookmarkCourse => 'Remove course from saved';

  @override
  String get studentW1ContinueCourseCompleted => 'Course completed';

  @override
  String studentW1ContinueLessonMeta(int lesson, int minutes) {
    return 'Lesson $lesson · $minutes min';
  }

  @override
  String get studentW2CertificateLinkCopied =>
      'Certificate verification link copied';

  @override
  String get studentW2CertificateCodeCopied => 'Certificate number copied';

  @override
  String get studentW2CertificateOpenFailed => 'Couldn\'t open the link';

  @override
  String get studentW2AcademicTitle1 => 'Novice Scholar';

  @override
  String get studentW2AcademicTitle2 => 'Proficient Novice';

  @override
  String get studentW2AcademicTitle3 => 'Rising Scholar';

  @override
  String get studentW2AcademicTitle4 => 'Steady Scholar';

  @override
  String get studentW2AcademicTitle5 => 'Elite Scholar';

  @override
  String get studentW2AcademicTitle6 => 'Honored Academician';

  @override
  String get studentW2AcademicTitle7 => 'Erudite Scholar';

  @override
  String get studentW2AcademicTitle8 => 'Master Scholar';

  @override
  String get studentW2AcademicTitle9 => 'ForteX Grand Scholar';

  @override
  String get studentW2AcademicShort1 => 'Novice';

  @override
  String get studentW2AcademicShort2 => 'Proficient';

  @override
  String get studentW2AcademicShort3 => 'Rising';

  @override
  String get studentW2AcademicShort4 => 'Steady';

  @override
  String get studentW2AcademicShort5 => 'Elite';

  @override
  String get studentW2AcademicShort6 => 'Honored';

  @override
  String get studentW2AcademicShort7 => 'Erudite';

  @override
  String get studentW2AcademicShort8 => 'Scholar';

  @override
  String get studentW2AcademicJourneyLabel => 'ACADEMIC JOURNEY';

  @override
  String get studentW2LevelRoadmapTitle => 'Level Progression Map';

  @override
  String get studentW2InProgress => 'In progress';

  @override
  String get studentW2AchievementHeaderLabel => 'HALL OF ACHIEVEMENTS';

  @override
  String get studentW2AchievementHeaderTitle => 'Achievements & Rewards';

  @override
  String get studentW2AchievementLoadFailed => 'Couldn\'t load achievements';

  @override
  String get studentW2BadgeCategoryEmpty => 'No badges in this category yet';

  @override
  String get studentW2BadgeNoDescription => 'No description yet';

  @override
  String get studentW2BadgeEarned => 'Earned';

  @override
  String get studentW2BadgeLocked => 'Locked';

  @override
  String get studentW2RecentBadgesEmptyTitle => 'No badges unlocked yet';

  @override
  String get studentW2RecentBadgesEmptyHint =>
      'Complete lessons to earn your first badge!';

  @override
  String get studentW2HallOfFameLabel => 'HALL OF FAME';

  @override
  String get studentW2HallOfFameTitle => 'Student Honor Board';

  @override
  String studentW2BadgesUnlocked(int earned, int total) {
    return 'Unlocked $earned/$total badges';
  }

  @override
  String studentW2PercentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get studentW2BadgePillLearning => '📚 Learning';

  @override
  String get studentW2BadgePillHabit => '⚡ Habits';

  @override
  String get studentW2BadgePillFeat => '⭐ Feats';

  @override
  String get studentW2TierPlatinum => 'Platinum tier';

  @override
  String get studentW2TierGold => 'Gold tier';

  @override
  String get studentW2TierSilver => 'Silver tier';

  @override
  String get studentW2TierBronze => 'Bronze tier';

  @override
  String studentW2AppVersion(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get studentW2CopyCertificateCode => 'Copy certificate number';

  @override
  String get studentW2CopyFailed => 'Couldn\'t copy, please try again';

  @override
  String get studentFriendsTitle => 'Friends';

  @override
  String get studentFriendsTabFriends => 'Friends';

  @override
  String studentFriendsTabFriendsCount(int count) {
    return 'Friends ($count)';
  }

  @override
  String get studentFriendsTabRequests => 'Requests';

  @override
  String studentFriendsTabRequestsCount(int count) {
    return 'Requests ($count)';
  }

  @override
  String get studentFriendsTabSearch => 'Find people';

  @override
  String get studentFriendsTabBlocked => 'Blocked';

  @override
  String get studentFriendFilterHint => 'Search your friends';

  @override
  String get studentFriendEmpty =>
      'You have no friends yet. Find classmates and send them a request.';

  @override
  String get studentFriendEmptyFiltered => 'No friends match your search';

  @override
  String get studentFriendFindPeople => 'Find friends';

  @override
  String get studentFriendRequestsIncoming => 'Received';

  @override
  String get studentFriendRequestsOutgoing => 'Sent';

  @override
  String get studentFriendRequestsIncomingEmpty => 'No friend requests yet';

  @override
  String get studentFriendRequestsOutgoingEmpty => 'No pending sent requests';

  @override
  String get studentFriendBlockedEmpty => 'You haven\'t blocked anyone';

  @override
  String get studentFriendSearchHint => 'Search students by name';

  @override
  String studentFriendSearchMinChars(int count) {
    return 'Type at least $count characters to search';
  }

  @override
  String get studentFriendSearchEmpty => 'No matching students found';

  @override
  String get studentFriendAdd => 'Add friend';

  @override
  String get studentFriendCancelRequest => 'Sent · Cancel';

  @override
  String get studentFriendAccept => 'Accept';

  @override
  String get studentFriendDecline => 'Decline';

  @override
  String get studentFriendCancel => 'Cancel request';

  @override
  String get studentFriendFriends => 'Friends';

  @override
  String get studentFriendMessage => 'Message';

  @override
  String get studentFriendUnfriend => 'Unfriend';

  @override
  String get studentFriendBlock => 'Block';

  @override
  String get studentFriendUnblock => 'Unblock';

  @override
  String get studentFriendMoreActions => 'More options';

  @override
  String get studentFriendRetryStatus => 'Reload friendship status';

  @override
  String get studentFriendUnfriendTitle => 'Unfriend?';

  @override
  String studentFriendUnfriendMessage(String name) {
    return 'You and $name will no longer be friends.';
  }

  @override
  String get studentFriendBlockTitle => 'Block this user?';

  @override
  String studentFriendBlockMessage(String name) {
    return '$name will be removed from your friends, can\'t send you requests and won\'t appear in your searches.';
  }

  @override
  String get studentFriendLoadMore => 'Load more';

  @override
  String get studentFriendLoadMoreFailed => 'Couldn\'t load more.';

  @override
  String get studentFriendRefreshFailed => 'Couldn\'t refresh.';

  @override
  String get studentFriendErrorSelf => 'You can\'t add yourself as a friend';

  @override
  String get studentFriendErrorRole =>
      'Friends are only available for students';

  @override
  String get studentFriendErrorNotAllowed =>
      'You can\'t send a friend request to this person';

  @override
  String get studentFriendErrorUserNotFound => 'User not found';

  @override
  String get studentFriendErrorRequestGone =>
      'This request is no longer pending';

  @override
  String get studentFriendErrorNotFriends => 'You are not friends';

  @override
  String get studentFriendErrorAlreadyFriends => 'You are already friends';

  @override
  String get studentFriendErrorRequestExists =>
      'You already sent this person a request';

  @override
  String get studentFriendErrorCooldown =>
      'You can\'t send this person a request right now. Please try again later';

  @override
  String get studentFriendErrorLimit =>
      'One of you has reached the maximum number of friends';

  @override
  String get studentFriendErrorDailyLimit =>
      'You\'ve sent too many requests in the last 24 hours';

  @override
  String get studentFriendErrorPendingLimit =>
      'You have too many pending requests';

  @override
  String get studentFriendErrorRateLimited =>
      'You\'re doing that too fast. Please wait about a minute and try again.';

  @override
  String get studentW1ArticleImage => '[Image]';

  @override
  String studentW1ArticleImageAlt(String alt) {
    return '[Image: $alt]';
  }

  @override
  String get studentAiTitle => 'AI assistant';

  @override
  String get studentAiNewChat => 'New conversation';

  @override
  String get studentAiEmptyTitle => 'Ask the AI assistant about your lessons';

  @override
  String get studentAiDisclaimer =>
      'Answers are AI-generated and may be inaccurate. Double-check important information.';

  @override
  String get studentAiInputHint => 'Type your question…';

  @override
  String get studentAiSend => 'Send';

  @override
  String get studentAiStop => 'Stop answering';

  @override
  String get studentAiThinking => 'Answering…';

  @override
  String get studentAiStopped => 'Stopped';

  @override
  String get studentAiRetry => 'Try again';

  @override
  String studentAiAskingAbout(String title) {
    return 'Asking about: $title';
  }

  @override
  String get studentAiRemoveContext => 'Remove lesson context';

  @override
  String studentAiRateLimited(int seconds) {
    return 'You\'re sending too fast. Try again in $seconds seconds.';
  }

  @override
  String get studentAiRateLimitedNoTime =>
      'You\'re sending too fast. Please try again in a few minutes.';

  @override
  String get studentAiUnavailable =>
      'The AI assistant is temporarily unavailable. Please try again later.';

  @override
  String get studentAiInterrupted => 'The answer was interrupted.';

  @override
  String get studentAiInvalidMessage =>
      'Questions must be 1 to 4000 characters.';

  @override
  String get studentAiCopyCode => 'Copy code';

  @override
  String get studentAiCopied => 'Copied';

  @override
  String get studentAiCode => 'Code';

  @override
  String get studentAiYou => 'You';

  @override
  String get studentAiOpenLinkFailed => 'Couldn\'t open the link';

  @override
  String get studentFriendThisPerson => 'this person';

  @override
  String get studentMsgToday => 'Today';

  @override
  String get studentMsgYesterday => 'Yesterday';

  @override
  String get studentMsgEdited => 'edited';

  @override
  String get studentMsgSending => 'Sending…';

  @override
  String get studentMsgSendFailed => 'Not sent. Tap to retry';

  @override
  String get studentMsgComposerHint => 'Type a message…';

  @override
  String get studentMsgSend => 'Send';

  @override
  String studentMsgTypingOne(String name) {
    return '$name is typing…';
  }

  @override
  String get studentMsgTypingMany => 'Several people are typing…';

  @override
  String get studentMsgTypingSomeone => 'Someone is typing…';

  @override
  String get studentMsgPinned => 'Pinned message';

  @override
  String get studentMsgEditing => 'Editing message';

  @override
  String get studentMsgCancelEdit => 'Cancel editing';

  @override
  String get studentMsgAttachment => 'Sent an attachment';

  @override
  String get studentMsgTitle => 'Messages';

  @override
  String get studentMsgSearchHint => 'Search conversations and messages';

  @override
  String get studentMsgEmpty => 'No conversations yet';

  @override
  String get studentMsgNoMatch => 'No matching conversations';

  @override
  String get studentMsgSearchMessagesSection => 'Matching messages';

  @override
  String get studentMsgSearchConversationsSection => 'Conversations';

  @override
  String get studentMsgSearchNoResult => 'No messages found';

  @override
  String get studentMsgNoMessagesYet => 'No messages yet';

  @override
  String get studentMsgPreviewFallback => 'Open to view messages';

  @override
  String studentMsgYou(String text) {
    return 'You: $text';
  }

  @override
  String get studentMsgPin => 'Pin';

  @override
  String get studentMsgUnpin => 'Unpin';

  @override
  String get studentMsgMute => 'Mute notifications';

  @override
  String get studentMsgUnmute => 'Unmute notifications';

  @override
  String get studentMsgMuted => 'Muted';

  @override
  String get studentMsgPinnedConversation => 'Pinned';

  @override
  String get studentMsgGroup => 'Group';

  @override
  String get studentMsgUnknownUser => 'User';

  @override
  String get studentMsgEdit => 'Edit';

  @override
  String get studentMsgDelete => 'Delete';

  @override
  String get studentMsgCopy => 'Copy';

  @override
  String get studentMsgCopied => 'Copied';

  @override
  String get studentMsgDeleteTitle => 'Delete message?';

  @override
  String get studentMsgDeleteMessage =>
      'This message will be removed for everyone.';

  @override
  String get studentMsgDiscard => 'Remove';

  @override
  String get studentMsgRetry => 'Send again';

  @override
  String get studentMsgBlocked =>
      'You can\'t send messages in this conversation.';

  @override
  String get studentMsgActionFailed => 'Action failed.';

  @override
  String get studentMsgNotFound =>
      'Conversation not found or you are no longer a member.';

  @override
  String get studentMsgNotAllowed =>
      'You can only message teachers of your courses, linked parents, friends or admins.';

  @override
  String get studentMsgOnline => 'Online';

  @override
  String studentMsgMembers(int count) {
    return '$count members';
  }

  @override
  String get studentMsgOpenFailed => 'Couldn\'t open the conversation.';

  @override
  String studentMsgUnreadBadge(int count) {
    return 'Messages, $count unread';
  }

  @override
  String get studentMsgTooLong => 'Message is too long';

  @override
  String get studentMsgMore => 'More options';

  @override
  String get studentLiveTabChat => 'Chat';

  @override
  String get studentLiveTabWhiteboard => 'Whiteboard';

  @override
  String get studentLiveTabParticipants => 'Participants';

  @override
  String get studentLiveChatEmpty => 'No messages yet. Say hi to the class!';

  @override
  String get studentLiveChatHint => 'Message the class…';

  @override
  String get studentLiveChatSend => 'Send';

  @override
  String get studentLiveChatLoadOlder => 'Load older messages';

  @override
  String get studentLiveChatLoadError => 'Couldn\'t load the chat.';

  @override
  String get studentLiveChatPinned => 'Pinned';

  @override
  String get studentLiveChatYou => 'You';

  @override
  String get studentLiveChatUnknownSender => 'Class member';

  @override
  String studentLiveChatTooLong(int max) {
    return 'Messages can be at most $max characters.';
  }

  @override
  String get studentLiveChatRepeated => 'You just sent this message.';

  @override
  String get studentLiveChatSending => 'Sending…';

  @override
  String get studentLiveWhiteboardEmpty =>
      'The teacher hasn\'t drawn anything yet.';

  @override
  String get studentLiveWhiteboardError => 'Couldn\'t load the whiteboard.';

  @override
  String get studentLiveWhiteboardViewOnly => 'View only · Pinch to zoom';

  @override
  String get studentLiveWhiteboardLocked => 'The teacher has locked the board';

  @override
  String studentLiveParticipantsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people in the room',
      one: '1 person in the room',
    );
    return '$_temp0';
  }

  @override
  String studentLiveParticipantYou(String name) {
    return '$name (you)';
  }

  @override
  String get studentLiveParticipantsRolesUnavailable =>
      'Couldn\'t load roles. Showing names only.';

  @override
  String get studentLiveRoleTeacher => 'Teacher';

  @override
  String get studentLiveRoleAssistant => 'Assistant';

  @override
  String get studentLiveSpeakerOff => 'Mute speaker';

  @override
  String get studentLiveSpeakerOn => 'Unmute speaker';

  @override
  String get studentLiveOpenChat => 'Open chat';

  @override
  String get studentLiveCloseChat => 'Close chat';

  @override
  String get studentLiveEndedTitle => 'The class has ended';

  @override
  String get studentLiveEndedBody =>
      'Thanks for joining. The teacher has ended this class.';

  @override
  String get studentLiveKickedTitle => 'You left the class';

  @override
  String get studentLiveKickedConfirm => 'OK';

  @override
  String studentFriendErrorCooldownAfter(String time) {
    return 'You can\'t send this person a request right now. Try again in $time';
  }

  @override
  String studentFriendDurationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String studentFriendDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String studentFriendDurationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String studentFriendDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get studentGroupsTitle => 'Study groups';

  @override
  String get studentGroupTabDiscover => 'Discover';

  @override
  String get studentGroupTabMine => 'My groups';

  @override
  String get studentGroupMineJoined => 'Joined';

  @override
  String get studentGroupMineOwned => 'Created by me';

  @override
  String get studentGroupSearchHint => 'Search groups by name or description';

  @override
  String get studentGroupFilterAll => 'All';

  @override
  String get studentGroupPrivacyPublic => 'Public';

  @override
  String get studentGroupPrivacyPrivate => 'Private';

  @override
  String get studentGroupPrivacySecret => 'Secret';

  @override
  String get studentGroupPrivacyPublicHint => 'Anyone can join';

  @override
  String get studentGroupPrivacyPrivateHint => 'Joining needs approval';

  @override
  String get studentGroupPrivacySecretHint =>
      'Only invited people can see this group';

  @override
  String get studentGroupTypeStudy => 'Study group';

  @override
  String get studentGroupTypeClass => 'Class group';

  @override
  String get studentGroupTypeCourse => 'Course group';

  @override
  String get studentGroupTypeCustom => 'Custom group';

  @override
  String get studentGroupRoleOwner => 'Owner';

  @override
  String get studentGroupRoleAdmin => 'Admin';

  @override
  String get studentGroupRoleModerator => 'Moderator';

  @override
  String get studentGroupRoleMember => 'Member';

  @override
  String get studentGroupEmptyDiscover => 'No groups yet';

  @override
  String get studentGroupEmptyFiltered => 'No matching groups';

  @override
  String get studentGroupEmptyJoined => 'You have not joined any group';

  @override
  String get studentGroupEmptyOwned => 'You have not created any group';

  @override
  String get studentGroupFindGroups => 'Discover groups';

  @override
  String get studentGroupLoadMore => 'Load more';

  @override
  String get studentGroupLoadMoreFailed => 'Could not load more.';

  @override
  String get studentGroupRefreshFailed => 'Could not refresh.';

  @override
  String get studentGroupNoDescription => 'This group has no description yet.';

  @override
  String get studentGroupAbout => 'About';

  @override
  String get studentGroupJoin => 'Join';

  @override
  String get studentGroupRequestJoin => 'Request to join';

  @override
  String get studentGroupRequested => 'Request sent, waiting for approval';

  @override
  String get studentGroupLeave => 'Leave group';

  @override
  String get studentGroupLeaveTitle => 'Leave group?';

  @override
  String get studentGroupOwnerNote =>
      'You are the owner. The owner cannot leave the group.';

  @override
  String get studentGroupFullNote => 'This group is full';

  @override
  String get studentGroupRequestTitle => 'Request to join';

  @override
  String get studentGroupRequestMessageHint =>
      'Message to the group admins (optional)';

  @override
  String get studentGroupRequestSend => 'Send request';

  @override
  String get studentGroupJoinedToast => 'You joined the group';

  @override
  String get studentGroupRequestedToast => 'Join request sent';

  @override
  String get studentGroupLeftToast => 'You left the group';

  @override
  String get studentGroupChat => 'Group chat';

  @override
  String get studentGroupMembers => 'Members';

  @override
  String get studentGroupViewMembers => 'View members';

  @override
  String get studentGroupMembersHidden =>
      'Only members can see the member list of a private group.';

  @override
  String get studentGroupMembersEmpty => 'This group has no members';

  @override
  String get studentGroupAnonymousMember => 'Student';

  @override
  String get studentGroupRequests => 'Join requests';

  @override
  String get studentGroupRequestsEmpty => 'No pending requests';

  @override
  String get studentGroupApprove => 'Approve';

  @override
  String get studentGroupReject => 'Reject';

  @override
  String get studentGroupApproveTitle => 'Approve request?';

  @override
  String get studentGroupRejectTitle => 'Reject request?';

  @override
  String get studentGroupRejectReasonHint => 'Reason (optional)';

  @override
  String get studentGroupRemove => 'Remove from group';

  @override
  String get studentGroupRemoveTitle => 'Remove member?';

  @override
  String get studentGroupBan => 'Ban from group';

  @override
  String get studentGroupBanTitle => 'Ban member?';

  @override
  String get studentGroupMemberActions => 'Member actions';

  @override
  String get studentGroupApprovedToast => 'Request approved';

  @override
  String get studentGroupRejectedToast => 'Request rejected';

  @override
  String get studentGroupRemovedToast => 'Member removed';

  @override
  String get studentGroupBannedToast => 'Member banned';

  @override
  String get studentGroupNotFound =>
      'This group does not exist or you cannot view it.';

  @override
  String get studentGroupErrorForbidden =>
      'You do not have permission to do this.';

  @override
  String get studentGroupErrorNotMember =>
      'You are no longer a member of this group.';

  @override
  String get studentGroupErrorAlreadyMember =>
      'You are already a member of this group.';

  @override
  String get studentGroupErrorBanned => 'You are banned from this group.';

  @override
  String get studentGroupErrorFull => 'This group is full.';

  @override
  String get studentGroupErrorRequestExists =>
      'You already sent a join request. It is waiting for approval.';

  @override
  String get studentGroupErrorOwnerLeave => 'The owner cannot leave the group.';

  @override
  String get studentGroupErrorRequestGone =>
      'This request has already been handled.';

  @override
  String get studentGroupErrorMemberGone =>
      'This person is no longer in the group.';

  @override
  String get studentGroupErrorOwnerTarget =>
      'You cannot do this to the group owner.';

  @override
  String studentGroupMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String studentGroupMemberCountMax(int count, int max) {
    return '$count/$max members';
  }

  @override
  String studentGroupLeaveMessage(String name) {
    return 'You will no longer see messages and activity of \"$name\".';
  }

  @override
  String studentGroupYourRole(String role) {
    return 'Your role: $role';
  }

  @override
  String studentGroupApproveMessage(String name) {
    return '$name will become a member of the group.';
  }

  @override
  String studentGroupRejectMessage(String name) {
    return 'The request from $name will be rejected.';
  }

  @override
  String studentGroupRemoveMessage(String name) {
    return '$name will be removed from the group and its chat.';
  }

  @override
  String studentGroupBanMessage(String name) {
    return '$name will be removed and cannot join again.';
  }

  @override
  String studentGroupPrivacyLabel(String privacy) {
    return 'Privacy: $privacy';
  }

  @override
  String get studentLiveWhiteboardFit => 'Fit board to screen';

  @override
  String get studentMsgEditTargetDeleted =>
      'The message you were editing was deleted.';

  @override
  String get studentLiveFullscreen => 'Full screen';

  @override
  String get studentLiveExitFullscreen => 'Exit full screen';

  @override
  String get studentLiveWhiteboardFullscreen => 'Open whiteboard full screen';

  @override
  String get studentLiveCloseWhiteboard => 'Close whiteboard';

  @override
  String get studentLiveMicTurnOn => 'Turn on microphone';

  @override
  String get studentLiveMicTurnOff => 'Turn off microphone';

  @override
  String get studentLiveCameraTurnOn => 'Turn on camera';

  @override
  String get studentLiveCameraTurnOff => 'Turn off camera';

  @override
  String get studentLivePublishGranted =>
      'The teacher allowed you to speak. You can turn on your microphone.';

  @override
  String get studentLivePublishRevoked =>
      'The teacher turned off your permission to broadcast.';

  @override
  String get studentLivePublishOsDenied =>
      'The app has no microphone/camera permission. Open Settings to allow it.';

  @override
  String get studentLivePublishFailed =>
      'Couldn\'t turn on the device. Please try again.';

  @override
  String get studentLiveSelfPreview => 'You';

  @override
  String studentFriendRequestsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friend requests',
      one: '1 friend request',
    );
    return '$_temp0';
  }

  @override
  String get studentGroupCreate => 'Create group';

  @override
  String get studentGroupCreateTitle => 'New group';

  @override
  String get studentGroupEditTitle => 'Edit group';

  @override
  String get studentGroupEdit => 'Edit group';

  @override
  String get studentGroupSave => 'Save';

  @override
  String get studentGroupFieldName => 'Group name';

  @override
  String get studentGroupFieldDescription => 'Description';

  @override
  String get studentGroupFieldPrivacy => 'Privacy';

  @override
  String get studentGroupFieldType => 'Group type';

  @override
  String get studentGroupFieldMaxMembers => 'Maximum members';

  @override
  String get studentGroupCreatedToast => 'Group created';

  @override
  String get studentGroupUpdatedToast => 'Group updated';

  @override
  String get studentGroupDelete => 'Delete group';

  @override
  String get studentGroupDeleteTitle => 'Delete group?';

  @override
  String get studentGroupDeleteMessage =>
      'All members and the group chat will be deleted permanently. This cannot be undone.';

  @override
  String get studentGroupDeleteContinue => 'Continue';

  @override
  String get studentGroupDeleteConfirmTitle => 'Confirm deletion';

  @override
  String get studentGroupDeletedToast => 'Group deleted';

  @override
  String get studentGroupAdminMenu => 'Manage group';

  @override
  String get studentGroupInvite => 'Invite friends';

  @override
  String get studentGroupInviteSearchHint => 'Search your friends';

  @override
  String get studentGroupInviteEmpty => 'You have no friends to invite yet';

  @override
  String get studentGroupInviteEmptyFiltered => 'No matching friends';

  @override
  String get studentGroupInviteResultTitle => 'Invite result';

  @override
  String get studentGroupInviteDone => 'Done';

  @override
  String get studentGroupRejectAlreadyMember => 'already in the group';

  @override
  String get studentGroupRejectBanned => 'is banned from the group';

  @override
  String get studentGroupRejectFull => 'group is full';

  @override
  String get studentGroupRejectNotAllowed => 'no valid relationship to invite';

  @override
  String get studentGroupRejectUnknown => 'could not be invited';

  @override
  String get studentGroupChangeRole => 'Change role';

  @override
  String get studentGroupChangeRoleTitle => 'Choose a role';

  @override
  String get studentGroupRoleChangedToast => 'Role updated';

  @override
  String get studentGroupBanned => 'Banned members';

  @override
  String get studentGroupBannedEmpty => 'No banned members';

  @override
  String get studentGroupUnban => 'Unban';

  @override
  String get studentGroupUnbanTitle => 'Unban member?';

  @override
  String get studentGroupUnbannedToast => 'Member unbanned';

  @override
  String get studentGroupErrorValidation =>
      'Some information is invalid. Please check again.';

  @override
  String get studentGroupErrorInviteNotAllowed =>
      'You can only invite people you have a valid relationship with.';

  @override
  String studentGroupNameError(int min, int max) {
    return 'Name must be $min–$max characters';
  }

  @override
  String studentGroupMaxMembersError(int min, int max) {
    return 'Must be between $min and $max';
  }

  @override
  String studentGroupMaxMembersBelowCount(int count) {
    return 'The group already has $count members';
  }

  @override
  String studentGroupDeleteTypeName(String name) {
    return 'Type \"$name\" to delete';
  }

  @override
  String studentGroupInviteSend(int count) {
    return 'Invite ($count)';
  }

  @override
  String studentGroupInviteLimit(int max) {
    return 'Up to $max people per invite';
  }

  @override
  String studentGroupInvitedCount(int count) {
    return 'Added $count to the group';
  }

  @override
  String studentGroupInviteRejectedLine(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String studentGroupUnbanMessage(String name) {
    return '$name will be able to join again.';
  }

  @override
  String get parentP3AnalyticsTitle => 'Learning analytics';

  @override
  String get parentP3AnalyticsEntrySubtitle => 'Study time and focus by period';

  @override
  String get parentP3StudyMinutesTitle => 'Study time (minutes)';

  @override
  String get parentP3FocusScoreTitle => 'Focus score (0–100)';

  @override
  String get parentP3TotalMinutes => 'Total study time';

  @override
  String get parentP3AverageFocus => 'Avg. focus score';

  @override
  String parentP3MinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String parentP3HoursMinutesValue(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get parentP3NoData => 'No data yet';

  @override
  String get parentP3NoFocusDataHint =>
      'Data appears once your child studies video lessons on the platform.';

  @override
  String get parentP3NoFocusScore =>
      'No study session in this period was long enough to compute focus.';

  @override
  String get parentP3FocusNote =>
      'The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).';

  @override
  String get parentP3Unavailable =>
      'This feature is temporarily unavailable. Please try again later.';

  @override
  String get parentP3RateLimited =>
      'Too many requests. Please try again in a few seconds.';

  @override
  String get parentP3StaleData => 'Couldn\'t refresh. Showing previous data.';

  @override
  String get parentP3ByBucketTitle => 'BREAKDOWN';

  @override
  String get parentP3NoScore => 'No score';

  @override
  String get parentP3PeriodLabel => 'Period';

  @override
  String get parentP3AiReportTitle => 'Progress report';

  @override
  String get parentP3AiReportEntrySubtitle =>
      'Automatic notes on attendance, focus and progress';

  @override
  String get parentP3AiReportRefresh => 'Refresh';

  @override
  String get parentP3AiReportGenerating => 'Preparing the report…';

  @override
  String get parentP3AiReportUnavailable =>
      'No report for this period yet. It is created once your child has enough learning data.';

  @override
  String parentP3AiReportUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get parentP3AiReportSourceRule =>
      'Generated automatically by fixed rules from your child\'s scores, attendance and study time. Not written by a teacher.';

  @override
  String parentP3AiReportSourceOther(String source) {
    return 'Source: $source';
  }

  @override
  String get parentP3RiskLow => 'Drop-off risk: low';

  @override
  String get parentP3RiskMedium => 'Drop-off risk: medium';

  @override
  String get parentP3RiskHigh => 'Drop-off risk: high';

  @override
  String get parentP3MetricAttendance => 'Attendance';

  @override
  String get parentP3MetricAttitude => 'Learning attitude';

  @override
  String get parentP3MetricFocus => 'Focus';

  @override
  String get parentP3MetricProgress => 'Progress vs. goal';

  @override
  String parentP3FocusOutOf100(String value) {
    return '$value/100';
  }

  @override
  String get parentP1InsightsInboxSubtitle =>
      'Weekly learning trends for each child';

  @override
  String get parentP1TimetableTitle => 'Weekly timetable';

  @override
  String get parentP1TimetableEmpty => 'No timetable data yet';

  @override
  String get parentP1TimetableDenied =>
      'You don\'t have permission to view this child\'s schedule';

  @override
  String get parentP1TimetableLoadFailed => 'Couldn\'t load the timetable';

  @override
  String get parentP1TimetableRetry => 'Retry';

  @override
  String parentP1TimetableRoom(String room) {
    return 'Room $room';
  }

  @override
  String parentP1TimetableUntil(String date) {
    return 'Until $date';
  }

  @override
  String parentP1TimetableFrom(String date) {
    return 'From $date';
  }

  @override
  String get parentP4HeaderCategory => 'ACADEMICS & FINANCE';

  @override
  String get parentP4HeaderTitle => 'Tuition';

  @override
  String get parentP4SummaryTitle => 'Tuition overview';

  @override
  String get parentP4SummaryPaid => 'Paid';

  @override
  String get parentP4SummaryPending => 'Awaiting payment';

  @override
  String get parentP4SummaryOverdue => 'Overdue';

  @override
  String get parentP4SummaryPartial =>
      'Only recent orders are counted. See the full list on the web.';

  @override
  String get parentP4SectionPending => 'ORDERS AWAITING PAYMENT';

  @override
  String get parentP4SectionRecent => 'RECENT ORDERS';

  @override
  String get parentP4AllOrders => 'All orders';

  @override
  String get parentP4Empty => 'No course orders yet.';

  @override
  String get parentP4EmptyFiltered => 'No orders with this status.';

  @override
  String get parentP4PayOnWeb => 'Pay on the web';

  @override
  String get parentP4PayOnWebHint =>
      'The app only shows tuition. Please sign in to 40Study on the web to pay.';

  @override
  String get parentP4ReceiptOnWeb => 'Download receipt on the web';

  @override
  String get parentP4ReceiptHint =>
      'The PDF receipt is available on the 40Study website, in your child\'s Tuition tab.';

  @override
  String get parentP4OpenWebFailed => 'Could not open the browser.';

  @override
  String get parentP4StatePending => 'Unpaid';

  @override
  String get parentP4StateSuccess => 'Paid';

  @override
  String get parentP4StateFailed => 'Unsuccessful';

  @override
  String get parentP4StateUnknown => 'Reconciling';

  @override
  String get parentP4HintPending =>
      'This order is awaiting payment. You can pay for your child on the web.';

  @override
  String get parentP4HintSuccess =>
      'This order is paid and the course is in your child\'s account.';

  @override
  String get parentP4HintFailed =>
      'This order was cancelled or expired. Your child needs to create a new order.';

  @override
  String get parentP4HintUnknown =>
      'We are reconciling with the bank. If you already transferred, do not transfer again.';

  @override
  String get parentP4StatusPending => 'Pending';

  @override
  String get parentP4StatusProcessing => 'Awaiting transfer';

  @override
  String get parentP4StatusCompleted => 'Completed';

  @override
  String get parentP4StatusCancelled => 'Cancelled';

  @override
  String get parentP4StatusRefunded => 'Refunded';

  @override
  String get parentP4StatusExpired => 'Expired';

  @override
  String get parentP4StatusUnknown => 'Unknown';

  @override
  String get parentP4FilterAll => 'All';

  @override
  String get parentP4OrderDetail => 'Order details';

  @override
  String get parentP4Detail => 'Details';

  @override
  String get parentP4Courses => 'COURSES';

  @override
  String get parentP4Class => 'Class';

  @override
  String get parentP4Subtotal => 'Subtotal';

  @override
  String get parentP4Discount => 'Discount';

  @override
  String get parentP4Total => 'Total';

  @override
  String get parentP4PaidAt => 'Paid at';

  @override
  String get parentP4HoldUntil => 'Hold until';

  @override
  String get parentP4Reconciling =>
      'Reconciling with the bank. If you already transferred, do not transfer again.';

  @override
  String get parentP4LatePayment =>
      'Payment arrived after the deadline. Support will refund it; do not pay again.';

  @override
  String get parentP4BankUnavailable =>
      'Could not reach the bank. Please check again later.';

  @override
  String get parentP4StaleDetail =>
      'Could not refresh the order; showing loaded data.';

  @override
  String get parentP4OrderNotFound => 'This order was not found.';

  @override
  String get parentP4NoData => 'No data yet';

  @override
  String parentP4OrderNumber(String number) {
    return 'Order $number';
  }

  @override
  String parentP4CreatedAt(String time) {
    return 'Created $time';
  }

  @override
  String parentP4OrderCount(int count) {
    return '$count orders';
  }

  @override
  String parentP4PermissionDenied(String name) {
    return '$name has not allowed parent payments yet, so tuition cannot be shown. Ask your child to enable \"Payments\" in the Family section of their account.';
  }

  @override
  String get parentP2SectionTitle => 'Learning tracking';

  @override
  String get parentP2AttendanceEntrySubtitle => 'Sessions and attendance rate';

  @override
  String get parentP2AbsenceEntrySubtitle => 'Send and track absence requests';

  @override
  String get parentP2AttendanceTitle => 'Attendance';

  @override
  String get parentP2AttendanceRate => 'Attendance rate';

  @override
  String get parentP2AttendanceTotal => 'Total sessions';

  @override
  String get parentP2AttendancePresent => 'Present';

  @override
  String get parentP2AttendanceLate => 'Late';

  @override
  String get parentP2AttendanceAbsent => 'Absent';

  @override
  String get parentP2AttendanceExcused => 'Excused';

  @override
  String get parentP2AttendanceUnknown => 'Unknown';

  @override
  String parentP2AttendanceLateMinutes(int minutes) {
    return '$minutes min late';
  }

  @override
  String parentP2AttendanceCheckIn(String time) {
    return 'Checked in at $time';
  }

  @override
  String parentP2SessionNumber(int number) {
    return 'Session $number';
  }

  @override
  String get parentP2AttendanceEmpty => 'No attendance data yet.';

  @override
  String get parentP2NoData => 'No data yet';

  @override
  String get parentP2LoadMore => 'Load more';

  @override
  String parentP2ShowingCount(int shown, int total) {
    return 'Showing $shown of $total sessions';
  }

  @override
  String get parentP2UnknownClass => 'Class';

  @override
  String get parentP2ErrorNoPermission =>
      'You don\'t have permission to view this for your child.';

  @override
  String get parentP2ErrorNotLinked =>
      'The link with this child is inactive or was removed.';

  @override
  String get parentP2ErrorLoad => 'Couldn\'t load data. Please try again.';

  @override
  String get parentP2ErrorSessionCancelled =>
      'This session was cancelled, no request needed.';

  @override
  String get parentP2ErrorDuplicate =>
      'A pending request already exists for this session.';

  @override
  String get parentP2ErrorAlreadyApproved =>
      'The teacher already approved an absence for this session.';

  @override
  String get parentP2ErrorNotPending =>
      'This request was already processed and can\'t be cancelled.';

  @override
  String get parentP2ErrorSessionNotFound =>
      'This session wasn\'t found for your child.';

  @override
  String get parentP2ErrorRequestNotFound => 'Absence request not found.';

  @override
  String get parentP2ErrorValidation =>
      'Some information is invalid, please check again.';

  @override
  String get parentP2ErrorSubmit =>
      'Couldn\'t send the request, please try again.';

  @override
  String get parentP2ErrorCancel =>
      'Couldn\'t cancel the request, please try again.';

  @override
  String get parentP2AbsenceTitle => 'Absence requests';

  @override
  String get parentP2AbsenceCreate => 'New request';

  @override
  String get parentP2AbsenceFilterAll => 'All';

  @override
  String get parentP2AbsencePending => 'Pending';

  @override
  String get parentP2AbsenceApproved => 'Approved';

  @override
  String get parentP2AbsenceRejected => 'Rejected';

  @override
  String get parentP2AbsenceCancelledStatus => 'Cancelled';

  @override
  String get parentP2AbsenceUnknownStatus => 'Unknown';

  @override
  String get parentP2AbsenceEmpty => 'No absence requests yet.';

  @override
  String get parentP2AbsenceEmptyFiltered => 'No requests with this status.';

  @override
  String parentP2AbsenceReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String parentP2AbsenceReviewNote(String note) {
    return 'Teacher\'s note: $note';
  }

  @override
  String parentP2AbsenceSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get parentP2AbsenceCancelAction => 'Cancel request';

  @override
  String get parentP2AbsenceCancelConfirmTitle => 'Cancel this request?';

  @override
  String get parentP2AbsenceCancelConfirmBody =>
      'The teacher won\'t review this request anymore. You can send a new one later.';

  @override
  String get parentP2AbsenceKeep => 'Keep';

  @override
  String get parentP2AbsenceCancelledNotice => 'Absence request cancelled.';

  @override
  String get parentP2AbsenceCreatedNotice => 'Absence request sent.';

  @override
  String get parentP2FormTitle => 'New absence request';

  @override
  String get parentP2FormSessionLabel => 'Choose a session';

  @override
  String get parentP2FormNoSessions =>
      'Your child has no upcoming sessions to request absence for.';

  @override
  String get parentP2FormSessionRequested => 'Already requested';

  @override
  String get parentP2FormReasonLabel => 'Reason';

  @override
  String get parentP2FormReasonHint =>
      'E.g. My child has a fever and will miss this session.';

  @override
  String get parentP2FormReasonRequired => 'Please enter a reason.';

  @override
  String parentP2FormReasonTooLong(int max) {
    return 'Reason must be at most $max characters.';
  }

  @override
  String get parentP2FormSessionRequired => 'Please choose a session.';

  @override
  String get parentP2FormSubmit => 'Send request';

  @override
  String get parentP2FormHelper =>
      'Only sessions that haven\'t started can be chosen. The class teacher will review it.';

  @override
  String get parentP5MessageTeacher => 'Message a teacher';

  @override
  String get parentP5TeacherContactsTitle => 'Your children\'s teachers';

  @override
  String get parentP5TeacherContactsHint =>
      'Choose a teacher to start a conversation.';

  @override
  String get parentP5TeacherContactsNoCourses =>
      'Your children have no courses yet, so there is no teacher to message.';

  @override
  String get parentP5TeacherContactsMissingInstructor =>
      'Your children\'s courses have no teacher information yet.';

  @override
  String get parentP5TeacherContactsLoadFailed =>
      'Could not load the teacher list.';

  @override
  String get parentP5TeacherFallbackName => 'Teacher';

  @override
  String parentP5TeacherContext(String course, String child) {
    return '$course (child: $child)';
  }

  @override
  String get parentP5Retry => 'Retry';

  @override
  String get parentP5InvitationsTitle => 'Invitations from your children';

  @override
  String parentP5InvitationInvitesYou(String relationship) {
    return 'invites you to be their $relationship';
  }

  @override
  String get parentP5InvitationUnknownChild => 'Student';

  @override
  String get parentP5InvitationAccept => 'Accept';

  @override
  String get parentP5InvitationReject => 'Decline';

  @override
  String get parentP5InvitationRejectTitle => 'Decline invitation?';

  @override
  String parentP5InvitationRejectContent(String name) {
    return 'Decline the invitation from $name? They can invite you again later.';
  }

  @override
  String get parentP5InvitationAccepted =>
      'Invitation accepted. Your child is now linked.';

  @override
  String get parentP5InvitationRejected => 'Invitation declined.';

  @override
  String get parentP5InvitationRespondFailed =>
      'Could not respond to the invitation. Please try again.';

  @override
  String get parentP5InvitationsLoadFailed =>
      'Could not load invitations from your children.';

  @override
  String get parentP5InvitationExpired => 'Expired';

  @override
  String parentP5InvitationExpiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get parentP1ScheduleOngoing => 'In progress';

  @override
  String parentP1ScheduleStartsInMinutes(int count) {
    return 'Starts in $count min';
  }

  @override
  String parentP1ScheduleStartsInHours(int count) {
    return 'Starts in $count h';
  }

  @override
  String get parentP5MsgNotAllowed =>
      'You can\'t message this teacher. Check that your child is still linked and that teacher contact is allowed for the link.';

  @override
  String parentP5InvitationExpiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String get parentP2StaleData => 'Couldn\'t refresh, data may be out of date.';

  @override
  String get parentP2SessionPast => 'Already held';

  @override
  String get parentP2MessageTeacherSubtitle =>
      'Chat with your child\'s teachers';

  @override
  String get parentP4LoadMore => 'Load more';

  @override
  String parentP4ReconcilingNote(int count) {
    return '$count orders are being reconciled with the bank and are counted as awaiting payment.';
  }

  @override
  String get parentP4Tax => 'Tax';

  @override
  String get parentP1InsightGradesDenied =>
      'You don\'t have permission to view grades';

  @override
  String get parentP1InsightAttendanceDenied =>
      'You don\'t have permission to view attendance';

  @override
  String parentP1ScheduleRoom(String room) {
    return 'Room $room';
  }

  @override
  String get parentP1ScheduleAtCampus => 'On campus';

  @override
  String get parentP1ScheduleOnline => 'Online';

  @override
  String get parentP1UpcomingTitle => 'TODAY / NEXT';

  @override
  String parentP1UpcomingSessionCount(int count) {
    return '$count sessions';
  }

  @override
  String get parentP1UpcomingLoadFailed =>
      'Couldn\'t load the schedule right now';

  @override
  String get parentP1UpcomingEmptyTitle => 'No upcoming sessions';

  @override
  String get parentP1UpcomingEmptyMessage =>
      'New sessions from your child\'s classes will appear here.';

  @override
  String get parentP1UpcomingViewFull => 'View full schedule';

  @override
  String get parentP1TimetableLiveTitle => 'Upcoming online sessions';

  @override
  String get parentP1TimetableNotLinked =>
      'This child isn\'t linked or the link isn\'t active yet';
}
