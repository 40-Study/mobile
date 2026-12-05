// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'ForteX';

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
    return 'Resend in $seconds';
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
  String get parentLearning => 'Learning';

  @override
  String get parentHome => 'Home';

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
  String parentLinkCooldownUntil(String time) {
    return 'Your child recently declined or removed the link. You can send a new request after $time.';
  }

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
  String get parentLinkEmailLabel => 'Child\'s email';

  @override
  String get parentLinkEmailHint => 'e.g. child@example.com';

  @override
  String get parentLinkRelationshipLabel => 'You are';

  @override
  String get parentLinkMessageLabel => 'Message to your child (optional)';

  @override
  String get parentLinkStatusPending => 'Waiting for your child to confirm';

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
  String get parentHomeChildrenSyncFailed =>
      'The children list may not be up to date.';

  @override
  String get parentDemoDataBadge => 'Demo data';

  @override
  String get parentPleaseTryAgain => 'Please try again.';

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
  String parentLabelUnavailable(String label) {
    return '$label (unavailable)';
  }

  @override
  String get parentMessageTeacher => 'Message';

  @override
  String get parentCourseLoadFailed =>
      'Couldn\'t load course information. Please try again.';

  @override
  String get parentInsightsNoDataMessage =>
      'The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.';

  @override
  String parentRecommendedEmptyTitle(String name) {
    return 'No course recommendations for $name yet';
  }

  @override
  String get parentRecommendedEmptyMessage =>
      'The system has no per-child course recommendations yet.';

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
  String get parentHomeworkGradedResult => 'GRADED RESULT';

  @override
  String get parentHomeworkNoRequirements =>
      'No assignment description available for parents yet.';

  @override
  String parentHomeworkSubmissionCount(int count) {
    return 'Submissions: $count';
  }

  @override
  String get parentHomeworkFilterAll => 'All';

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
  String parentProgressStudyingCompleted(int studying, int completed) {
    return '$studying in progress · $completed completed';
  }

  @override
  String get parentCourseProgressLabel => 'Course progress';

  @override
  String get parentPreviewDataDefault =>
      'DEMO DATA — figures are for preview only, not real learning results.';

  @override
  String get parentPaymentLoadFailed => 'Couldn\'t load tuition data.';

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
  String parentMaterialNoLink(String name) {
    return 'Material $name has no download link yet (unavailable).';
  }

  @override
  String get parentCourseDefaultName => 'Course';

  @override
  String get parentCourseStudying => 'In progress';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String get parentLearningNoClasses => 'No classes yet';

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
  String get parentClassMetricAttendance => 'Attendance';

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
  String get parentInsightsAverageScore => 'Average score';

  @override
  String get parentInsightsAttendanceRate => 'Attendance';

  @override
  String get parentInsightsSubmitted => 'Submitted';

  @override
  String get parentInsightsOverdue => 'Overdue';

  @override
  String get parentInsightsNoNotes => 'No warnings in this period.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get parentRecommendedFree => 'Free';

  @override
  String get parentRecommendedRuleSubtitle =>
      'Based on the courses your child is taking';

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
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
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
  String get studentContestNowMarker => 'NOW';

  @override
  String get studentContestEnter => 'Enter';

  @override
  String studentContestUntil(String date) {
    return 'until $date';
  }

  @override
  String studentContestAgendaToday(String date) {
    return 'Today · $date';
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
  String studentCourseHeroStudents(int count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label students',
      one: '1 student',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'You\'re sending too fast. Try again in $_temp0.';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'The group already has $_temp0';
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
  String get parentP3NoScore => 'No score';

  @override
  String get parentP3PeriodLabel => 'Period';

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
  String get parentP4HeaderTitle => 'Tuition';

  @override
  String get parentP4EmptyFiltered => 'No orders with this status.';

  @override
  String get parentP4StatePending => 'Unpaid';

  @override
  String get parentP4StateSuccess => 'Paid';

  @override
  String get parentP4StateFailed => 'Unsuccessful';

  @override
  String get parentP4StateUnknown => 'Reconciling';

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
  String get parentP2ErrorClassArchived =>
      'This class is archived, absence requests are closed.';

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
  String get parentP2ErrorSessionStarted =>
      'This session has already started. Requests must be sent before it begins.';

  @override
  String get parentP2ErrorNotRequester =>
      'Your child sent this request, so only they can cancel it. The class teacher will review it.';

  @override
  String get parentP2ErrorConfirmRequired =>
      'Your child has missed several sessions. Please confirm before sending, then try again.';

  @override
  String get parentAbsenceFiledByChild => 'Sent by your child';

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
      'Cancelled sessions and sessions with a request can\'t be chosen. The class teacher will review it.';

  @override
  String get parentP5MessageTeacher => 'Message a teacher';

  @override
  String get parentP5TeacherContactsTitle => 'Your children\'s teachers';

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
  String get parentP4LoadMore => 'Load more';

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
  String get parentP1UpcomingLoadFailed =>
      'Couldn\'t load the schedule right now';

  @override
  String get parentP1TimetableLiveTitle => 'Upcoming online sessions';

  @override
  String get parentP1TimetableNotLinked =>
      'This child isn\'t linked or the link isn\'t active yet';

  @override
  String get teacherErrorTimeout =>
      'The connection timed out. Check saved data before trying again.';

  @override
  String get teacherErrorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get teacherErrorForbidden => 'You don\'t have permission to do this.';

  @override
  String get teacherErrorNotFound =>
      'This content is no longer available or you don\'t have access.';

  @override
  String get teacherErrorConflict =>
      'The status has changed. Reload the data before continuing.';

  @override
  String get teacherErrorServerUnavailable =>
      'Couldn\'t connect to the server. Please try again.';

  @override
  String get teacherErrorGeneric =>
      'Couldn\'t complete the action. Please try again.';

  @override
  String get teacherErrorWorkplaceInactiveMember =>
      'You\'re no longer an active member of the selected workplace. Choose a workplace again or sign in again.';

  @override
  String get teacherErrorWorkplaceUnavailable =>
      'This workplace is no longer available.';

  @override
  String get teacherErrorNoNewSession =>
      'No new session was received. Please sign in again.';

  @override
  String get teacherErrorVideoMismatch =>
      'Select the exact original video again (name and size must match).';

  @override
  String get teacherErrorUploadSessionInvalid =>
      'Invalid video upload session.';

  @override
  String get teacherErrorStorageUrlInvalid => 'Invalid storage address.';

  @override
  String get teacherErrorChunkUnconfirmed =>
      'The storage server hasn\'t confirmed this part of the video. You can resume this session.';

  @override
  String get teacherCoursePriceInvalid => 'Enter a valid, non-negative amount';

  @override
  String get teacherCourseDiscountInvalid =>
      'The discount price must be greater than 0 and less than the original price';

  @override
  String get teacherCourseStatusDraft => 'Draft';

  @override
  String get teacherCourseStatusPendingReview => 'Pending review';

  @override
  String get teacherCourseStatusPublished => 'Published';

  @override
  String get teacherCourseStatusRejected => 'Rejected';

  @override
  String get teacherCourseStatusArchived => 'Archived';

  @override
  String get teacherWithdrawOpenRequest =>
      'A request is being processed. Check your history.';

  @override
  String get teacherWithdrawBankIncomplete =>
      'Please complete your bank account details.';

  @override
  String get teacherWithdrawAmountInvalid =>
      'Enter a whole amount greater than 0.';

  @override
  String get teacherWithdrawBelowMinimum =>
      'The amount is below the minimum withdrawal.';

  @override
  String get teacherWithdrawInsufficient => 'Insufficient available balance.';

  @override
  String teacherScoreRange(String max) {
    return 'Score must be between 0 and $max.';
  }

  @override
  String get teacherStatusScheduled => 'Scheduled';

  @override
  String get teacherStatusInProgress => 'In progress';

  @override
  String get teacherStatusCompleted => 'Completed';

  @override
  String get teacherStatusCancelled => 'Cancelled';

  @override
  String get teacherStatusDraft => 'Draft';

  @override
  String get teacherStatusActive => 'Active';

  @override
  String get teacherStatusArchived => 'Archived';

  @override
  String get teacherStatusPending => 'Pending';

  @override
  String get teacherStatusApproved => 'Approved';

  @override
  String get teacherStatusRejected => 'Rejected';

  @override
  String get parentNavSchedule => 'Schedule';

  @override
  String get parentHomeActionLoadFailed => 'Unable to load action items';

  @override
  String get parentHomeAnalyticsLoadFailed =>
      'Unable to load learning analytics';

  @override
  String parentHomeGreetingFamily(String greeting) {
    return '$greeting, Family!';
  }

  @override
  String parentHomeGreetingName(String greeting, String name) {
    return '$greeting, $name!';
  }

  @override
  String get studentHomeScheduleTodayTitle => 'Today\'s schedule';

  @override
  String studentScheduleTeacherShort(String name) {
    return 'Teacher: $name';
  }

  @override
  String get studentScheduleSelfStudyOnline => 'Online self-study';

  @override
  String get studentGoalsTodayTitle => 'Today\'s goals';

  @override
  String get studentHomeWeeklyAchievementsTitle => 'This week\'s achievements';

  @override
  String get studentHomeGreetingFallbackName => 'there';

  @override
  String get studentScheduleTypeLive => 'Live';

  @override
  String get studentScheduleTypeVideo => 'Video';

  @override
  String get studentScheduleTypeQuiz => 'Quiz';

  @override
  String get studentScheduleTypeDeadline => 'Deadline';

  @override
  String get studentHomeExploreTitle => 'Start learning now!';

  @override
  String get studentHomeExploreSubtitle => 'Discover courses & lessons for you';

  @override
  String get studentHomeAchievementPlaceholderTitle => 'Hall of achievements';

  @override
  String get studentHomeAchievementPlaceholderSubtitle =>
      'See your badges and reward points';

  @override
  String studentHomeTodaySessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions today',
      one: '1 session today',
    );
    return '$_temp0';
  }

  @override
  String studentHomeTodayAssignments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0 to do';
  }

  @override
  String get studentHomeNextLessonGoalTitle => 'Complete the next lesson';

  @override
  String studentHomeNextLessonGoalDesc(int lesson) {
    return 'Continue lesson $lesson in the course you\'re following.';
  }

  @override
  String get studentHomeGoalsAllDone => 'All goals completed!';

  @override
  String studentHomeGoalsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals',
      one: '1 goal',
    );
    return '$_temp0 left today';
  }

  @override
  String get studentHomeGoalsDoneFallback => 'Great! You\'re all done.';

  @override
  String get studentHomeGoalsSetTitle => 'Set today\'s goals';

  @override
  String get studentHomeGoalsSetSubtitle =>
      'Build 1-2 study habits to level up';

  @override
  String get studentHomeNoSessionTitle => 'No sessions today';

  @override
  String get studentHomeNoSessionSubtitle =>
      'You can review on your own or rest to recharge!';

  @override
  String get studentHomeQuoteTitle => 'Today\'s quote';

  @override
  String get studentScheduleCategoryLabel => 'TIMETABLE';

  @override
  String get studentScheduleTitle => 'Schedule';

  @override
  String get studentScheduleLoadError => 'Unable to load schedule';

  @override
  String get studentScheduleClassCourseNotFound =>
      'This class\'s course is no longer available';

  @override
  String get studentScheduleClassCourseNotEnrolled =>
      'You are not enrolled in this class\'s course';

  @override
  String studentGoalsDayTitle(int day, int month) {
    return 'Goals for $day/$month';
  }

  @override
  String studentGoalsCompletedCount(int done, int total) {
    return 'Completed $done/$total';
  }

  @override
  String get studentGoalsAddHint => 'Add a new goal...';

  @override
  String get studentGoalsEmptyTitle => 'No goals yet';

  @override
  String get studentGoalsEmptySubtitle => 'Add a goal to start your day!';

  @override
  String get studentGoalCategoryExercise => 'Exercise';

  @override
  String get studentGoalCategoryReview => 'Review';

  @override
  String get studentGoalCategoryCourse => 'Course';

  @override
  String get studentGoalCategoryStudy => 'Study';

  @override
  String get studentGoalCategoryOther => 'Other';

  @override
  String get studentGoalDelete => 'Delete goal';

  @override
  String get studentGoalStatusDone => 'Completed';

  @override
  String get studentGoalStatusInProgress => 'In progress';

  @override
  String get studentGoalsQuoteEmpty =>
      'Set clear study goals to make today a breakthrough!';

  @override
  String get studentGoalsQuoteAllDone =>
      'Awesome! You\'ve completed 100% of today\'s goals 🎉';

  @override
  String get studentGoalsQuoteHalf =>
      'Keep going, you\'re almost done for the day!';

  @override
  String get studentGoalsQuoteStarted =>
      'Great start! Keep up the study energy 💪';

  @override
  String get studentGoalsQuoteNone =>
      'Kick off your day with your first goal 🚀';

  @override
  String get studentGoalsZeroBadge => '0 goals';

  @override
  String studentGoalsDoneBadge(int done, int total) {
    return 'Done $done/$total';
  }

  @override
  String get studentGoalsNewHint => 'Enter a new study goal...';

  @override
  String get studentGoalsCategoryPrompt => 'Category:';

  @override
  String get studentGoalsCustomCategoryHint =>
      'Enter a custom category (e.g. Reading, Project...)';

  @override
  String get studentGoalsSuggestionPrompt => 'Suggestions:';

  @override
  String get studentGoalsSuggestLesson => '📖 Learn 1 new lesson';

  @override
  String get studentGoalsSuggestQuiz => '✍️ Take a quiz';

  @override
  String get studentGoalsSuggestReview => '⏱ Review for 30 minutes';

  @override
  String get studentGoalsAddButton => 'Add goal';

  @override
  String get studentGoalsAddForToday => 'Add a new goal for today';

  @override
  String get studentGoalsEmptyDayTitle => 'No goals for this day';

  @override
  String get studentGoalsEmptyDaySubtitle =>
      'Setting goals helps you focus and study more effectively!';

  @override
  String get studentGoalsAddFirst => 'Add your first goal';

  @override
  String get studentScheduleFreeDayTitle => 'No sessions';

  @override
  String get studentScheduleFreeDaySubtitle =>
      'You have no classes today. Review on your own or take a rest!';

  @override
  String get studentScheduleDayTitle => 'Today\'s agenda';

  @override
  String get studentScheduleTodayBadge => 'Today';

  @override
  String studentScheduleActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get studentWeekdayMonday => 'Monday';

  @override
  String get studentWeekdayTuesday => 'Tuesday';

  @override
  String get studentWeekdayWednesday => 'Wednesday';

  @override
  String get studentWeekdayThursday => 'Thursday';

  @override
  String get studentWeekdayFriday => 'Friday';

  @override
  String get studentWeekdaySaturday => 'Saturday';

  @override
  String get studentWeekdaySunday => 'Sunday';

  @override
  String studentScheduleMonthYear(int month, int year) {
    return 'Month $month/$year';
  }

  @override
  String studentScheduleMonthEventDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 with classes';
  }

  @override
  String get studentCalendarPrevMonth => 'Previous month';

  @override
  String get studentCalendarNextMonth => 'Next month';

  @override
  String get studentMonthJanuary => 'January';

  @override
  String get studentMonthFebruary => 'February';

  @override
  String get studentMonthMarch => 'March';

  @override
  String get studentMonthApril => 'April';

  @override
  String get studentMonthMay => 'May';

  @override
  String get studentMonthJune => 'June';

  @override
  String get studentMonthJuly => 'July';

  @override
  String get studentMonthAugust => 'August';

  @override
  String get studentMonthSeptember => 'September';

  @override
  String get studentMonthOctober => 'October';

  @override
  String get studentMonthNovember => 'November';

  @override
  String get studentMonthDecember => 'December';

  @override
  String get teacherWalletNoAccountNumber => 'No account number yet';

  @override
  String get teacherWalletAvailableBalance => 'Available balance';

  @override
  String get teacherWalletNoBank => 'No bank yet';

  @override
  String get teacherWalletUpdateBank => 'Update bank';

  @override
  String get teacherWalletBankChangeNote =>
      'Changing your bank doesn\'t change the payout details of requests already sent.';

  @override
  String get teacherWalletTotalEarnings => 'Total earnings';

  @override
  String get teacherWalletTotalPaidOut => 'Paid out';

  @override
  String get teacherWalletPendingWithdrawal => 'Processing';

  @override
  String get teacherWithdrawTitle => 'Withdrawal request';

  @override
  String get teacherWithdrawReviewSend => 'Review and send';

  @override
  String get teacherWithdrawAmountLabel => 'Amount (VND)';

  @override
  String get teacherWithdrawUncertainResend =>
      'The previous submission result is unclear. Close the form and check your history; don\'t resend.';

  @override
  String teacherWithdrawConfirm(
    String amount,
    String bank,
    String account,
    String holder,
  ) {
    return 'Withdraw $amount to $bank · $account\nAccount holder: $holder?';
  }

  @override
  String get teacherWithdrawNotConfirmed => 'Submission not confirmed.';

  @override
  String get teacherWithdrawUncertain =>
      'It\'s unclear whether the request was recorded. Check your history and balance; don\'t resend the request in this session.';

  @override
  String get teacherWalletBankTitle => 'Bank account';

  @override
  String get teacherWalletBankName => 'Bank';

  @override
  String get teacherWalletAccountNumber => 'Account number';

  @override
  String get teacherWalletAccountHolder => 'Account holder name';

  @override
  String get teacherWalletBankFillAll => 'Fill in all bank details.';

  @override
  String get teacherEarningsTitle => 'Personal earnings';

  @override
  String get teacherEarningsRefresh => 'Refresh balance';

  @override
  String get teacherEarningsIntro =>
      'Your course revenue, always in your personal account.';

  @override
  String get teacherEarningsPayoutAccount => 'Payout account';

  @override
  String teacherEarningsMinWithdrawal(String amount) {
    return 'Minimum withdrawal: $amount';
  }

  @override
  String get teacherEarningsSending => 'Sending…';

  @override
  String get teacherEarningsWithdraw => 'Withdraw';

  @override
  String get teacherEarningsOverview => 'Earnings overview';

  @override
  String get teacherEarningsHistory => 'Transaction history';

  @override
  String get teacherEarningsHistorySubtitle => 'Track revenue and payouts';

  @override
  String get teacherEarningsWithdrawSubtitle => 'Request status and history';

  @override
  String get teacherWalletStatusPending => 'Pending';

  @override
  String get teacherWalletStatusApproved => 'Approved';

  @override
  String get teacherWalletStatusCompleted => 'Transferred';

  @override
  String get teacherWalletStatusRejected => 'Rejected';

  @override
  String get teacherWalletStatusCancelled => 'Cancelled';

  @override
  String get teacherWalletTransactionsTitle => 'Personal transactions';

  @override
  String get teacherWalletNoWithdrawals => 'No withdrawal requests yet';

  @override
  String get teacherWalletNoTransactions => 'No transactions yet';

  @override
  String get teacherWalletNoWithdrawalsMessage =>
      'Withdrawal requests and their progress will appear here.';

  @override
  String get teacherWalletNoTransactionsMessage =>
      'Course transactions will be updated as they occur.';

  @override
  String get teacherWalletDetailTitle => 'Details';

  @override
  String teacherWalletDetailAmount(String value) {
    return 'Amount: $value';
  }

  @override
  String teacherWalletDetailStatus(String value) {
    return 'Status: $value';
  }

  @override
  String teacherWalletDetailTime(String value) {
    return 'Time: $value';
  }

  @override
  String teacherWalletDetailBank(String value) {
    return 'Bank: $value';
  }

  @override
  String teacherWalletDetailHolder(String value) {
    return 'Account holder: $value';
  }

  @override
  String teacherWalletDetailAccount(String digits) {
    return 'Account number: ••••$digits';
  }

  @override
  String teacherWalletDetailReason(String value) {
    return 'Rejection reason: $value';
  }

  @override
  String teacherWalletDetailTransferId(String value) {
    return 'Transfer ID: $value';
  }

  @override
  String teacherWalletDetailCourse(String value) {
    return 'Course: $value';
  }

  @override
  String teacherWalletDetailOrder(String value) {
    return 'Order: $value';
  }

  @override
  String teacherWalletDetailBuyer(String value) {
    return 'Buyer: $value';
  }

  @override
  String teacherWalletCancelConfirm(String amount) {
    return 'Cancel the $amount withdrawal request?';
  }

  @override
  String teacherWalletCancelFailed(String error) {
    return 'Couldn\'t cancel: $error';
  }

  @override
  String get teacherPreviousPage => 'Previous page';

  @override
  String get teacherNextPage => 'Next page';

  @override
  String teacherPageOf(String page, String total) {
    return 'Page $page / $total';
  }

  @override
  String get teacherDiscardChangesPrompt => 'Discard changes and go back?';

  @override
  String get teacherKeepEditing => 'Keep editing';

  @override
  String get teacherDiscardChanges => 'Discard changes';

  @override
  String get teacherSaving => 'Saving…';

  @override
  String teacherSaveFailed(String error) {
    return 'Couldn\'t save. $error';
  }

  @override
  String get teacherStudentFallbackName => 'Student';

  @override
  String get teacherTeacherFallbackName => 'Teacher';

  @override
  String get teacherRolePrimary => 'Lead teacher';

  @override
  String get teacherRoleAssistant => 'Teaching assistant';

  @override
  String teacherDeleteFailed(String error) {
    return 'Couldn\'t delete: $error';
  }

  @override
  String get teacherApplicantTitle => 'Teaching application';

  @override
  String get teacherApplicantCheckUpdates => 'Check for updates';

  @override
  String get teacherApplicantCompleteTitle => 'Complete your teacher profile';

  @override
  String get teacherApplicantPendingMessage =>
      'Your profile is under review. You can view what you submitted and check for updates.';

  @override
  String get teacherApplicantRejectedCanResubmit =>
      'Update your information based on the feedback, save your profile, then resubmit.';

  @override
  String get teacherApplicantRejectedNoResubmit =>
      'Your profile has no resubmissions left. You can still view your information and use other roles.';

  @override
  String get teacherApplicantApprovedMessage =>
      'Your profile has been approved. Refresh your session to start teaching.';

  @override
  String get teacherApplicantDefaultMessage =>
      'Provide your specialization, education, experience and certificates to submit for review.';

  @override
  String teacherApplicantRejectionReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String teacherApplicantResubmissionCount(String count, String max) {
    return 'Resubmitted $count/$max times';
  }

  @override
  String teacherApplicantCertificate(String info) {
    return 'Certificates: $info';
  }

  @override
  String get teacherApplicantCompleteProfile => 'Complete profile';

  @override
  String get teacherApplicantEditProfile => 'Edit profile';

  @override
  String get teacherApplicantSending => 'Submitting…';

  @override
  String get teacherApplicantResubmit => 'Resubmit profile';

  @override
  String get teacherApplicantUpdating => 'Updating…';

  @override
  String get teacherApplicantStartTeaching => 'Start teaching';

  @override
  String get teacherApplicantOtherRoles => 'Other roles';

  @override
  String get teacherApplicantRoleNotReady =>
      'Your teacher access hasn\'t been updated yet. Please try again or sign in again.';

  @override
  String get teacherFieldSpecialization => 'Specialization';

  @override
  String get teacherFieldEducationLevel => 'Education level';

  @override
  String get teacherFieldExperienceYears => 'Years of experience';

  @override
  String get teacherFieldDepartment => 'Department';

  @override
  String get teacherFieldCertificateInfo => 'Certificate information';

  @override
  String get teacherProfessionalUnsavedTitle => 'Unsaved profile';

  @override
  String get teacherProfessionalTitle => 'Professional profile';

  @override
  String get teacherProfessionalIntro =>
      'Complete your professional information to submit your teacher application for review.';

  @override
  String get teacherProfessionalExperienceInvalid =>
      'Enter a whole number from 0.';

  @override
  String get teacherProfessionalFieldRequired =>
      'Please fill in this information.';

  @override
  String get teacherProfessionalSubmit => 'Submit profile';

  @override
  String get teacherProfessionalSave => 'Save profile';

  @override
  String get teacherProfessionalRejectedNote =>
      'Saving changes doesn\'t resubmit your profile. Go back to the status page to submit for review.';

  @override
  String get teacherRemindersTitle => 'Schedule reminders';

  @override
  String get teacherRemindersEmpty =>
      'No reminder settings from the server yet.';

  @override
  String get teacherReminderEventClass => 'Class session';

  @override
  String get teacherReminderEventLivestream => 'Livestream';

  @override
  String get teacherReminderEventAssignment => 'Assignment';

  @override
  String get teacherReminderEventQuiz => 'Quiz';

  @override
  String teacherRoleSwitcherRetry(String message) {
    return '$message · Try again';
  }

  @override
  String get teacherClassNoEditPermission =>
      'You don\'t have permission to edit this class.';

  @override
  String get teacherClassEditorUnsavedTitle => 'Unsaved class information';

  @override
  String get teacherClassCreatePersonal => 'Create personal class';

  @override
  String get teacherClassEditTitle => 'Edit class';

  @override
  String get teacherClassEditorDraftNote =>
      'New classes start as drafts. After creating one, assign teachers so the class appears in schedules and assignment lists.';

  @override
  String get teacherClassFieldName => 'Class name';

  @override
  String get teacherClassFieldNameInvalid => 'Enter at least 2 characters.';

  @override
  String get teacherClassFieldDescription => 'Description';

  @override
  String get teacherClassFieldMaxStudents => 'Maximum students (optional)';

  @override
  String get teacherClassFieldMaxStudentsInvalid =>
      'Enter a positive whole number.';

  @override
  String get teacherClassArchiveNote =>
      'Archiving makes class operations read-only.';

  @override
  String get teacherClassSave => 'Save class';

  @override
  String get teacherClassesTitle => 'Classes';

  @override
  String get teacherClassesAssigned => 'Assigned';

  @override
  String get teacherClassesAccessible => 'With access';

  @override
  String get teacherClassesSearch => 'Search classes';

  @override
  String get teacherClassesFilterActive => 'Teaching';

  @override
  String get teacherClassesFilterDraft => 'Draft';

  @override
  String get teacherClassesFilterArchived => 'Archived';

  @override
  String get teacherClassesNotFoundTitle => 'No classes found';

  @override
  String get teacherClassesEmptyTitle => 'Classes will appear here';

  @override
  String get teacherClassesNotFoundMessage =>
      'Try another keyword or clear filters to see more classes.';

  @override
  String teacherClassesEmptyAssigned(String workplace) {
    return 'You have no assigned classes at $workplace.';
  }

  @override
  String teacherClassesEmptyAccessible(String workplace) {
    return 'You have no accessible classes at $workplace.';
  }

  @override
  String get teacherClassesClearFilters => 'Clear filters';

  @override
  String get teacherClassDetailTitle => 'Class details';

  @override
  String get teacherClassTabSessions => 'Sessions';

  @override
  String get teacherClassTabStudents => 'Students';

  @override
  String get teacherClassTabAssignments => 'Assignments';

  @override
  String get teacherClassTabGradebook => 'Gradebook';

  @override
  String get teacherClassManageStudents => 'Manage students';

  @override
  String get teacherClassDeleteScheduleTitle => 'Delete recurring schedule?';

  @override
  String get teacherClassDeleteScheduleMessage =>
      'Sessions already created are managed separately. Review and cancel each session if needed.';

  @override
  String get teacherClassDeleteSchedule => 'Delete schedule';

  @override
  String get teacherClassStudentsInClass => 'Students in class';

  @override
  String teacherClassEnrollmentStatus(String status) {
    return 'Enrollment status: $status';
  }

  @override
  String teacherClassEnrolledDate(String date) {
    return 'Enrollment date: $date';
  }

  @override
  String get teacherClassViewGradebook => 'View class gradebook';

  @override
  String teacherClassCardStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get teacherClassCardView => 'View class';

  @override
  String get teacherClassReadOnly => 'View only';

  @override
  String get teacherClassArchivedNote =>
      'This class is archived. You can look up information but can\'t make changes.';

  @override
  String get teacherClassTeachersInClass => 'Teachers in class';

  @override
  String get teacherClassGeneralInfo => 'General information';

  @override
  String get teacherClassSummaryTeachers => 'Teachers';

  @override
  String get teacherClassStart => 'Starts';

  @override
  String get teacherClassEnd => 'Ends';

  @override
  String get teacherClassAssignedTeachers => 'Assigned teachers';

  @override
  String get teacherClassRecurringSchedules => 'Recurring schedule';

  @override
  String get teacherClassAddSchedule => 'Add schedule';

  @override
  String get teacherClassNoSchedules => 'No recurring schedule yet.';

  @override
  String get teacherWeekdaySunday => 'Sunday';

  @override
  String teacherWeekdayNumber(String number) {
    return 'Weekday $number';
  }

  @override
  String get teacherClassScheduleInactive => 'Inactive';

  @override
  String get teacherClassScheduleActive => 'Active';

  @override
  String get teacherClassScheduleActions => 'Schedule actions';

  @override
  String get teacherClassDeleteRecurring => 'Delete recurring schedule';

  @override
  String get teacherClassGenerateSessions => 'Generate sessions from schedule';

  @override
  String get teacherClassCreateSession => 'Create session';

  @override
  String get teacherClassNoSessions => 'No sessions yet.';

  @override
  String get teacherClassSessionFallback => 'Session';

  @override
  String get teacherClassNoStudents => 'This class has no students yet.';

  @override
  String get teacherClassStudentActive => 'Studying';

  @override
  String teacherClassStudentJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get teacherClassNoTeachers =>
      'No teachers assigned to this class yet.';

  @override
  String get teacherAssignmentNoDeadline => 'No deadline set';

  @override
  String teacherAssignmentDeadline(String date) {
    return 'Due $date';
  }

  @override
  String get teacherDifficultyEasy => 'Easy';

  @override
  String get teacherDifficultyMedium => 'Medium';

  @override
  String get teacherDifficultyHard => 'Hard';

  @override
  String get teacherAssignmentPublishConfirm =>
      'Publish this assignment to students?';

  @override
  String get teacherAssignmentUnpublishConfirm => 'Unpublish this assignment?';

  @override
  String get teacherAssignmentDetailTitle => 'Assignment details';

  @override
  String get teacherAssignmentPublished => 'Published';

  @override
  String get teacherAssignmentDraft => 'Draft';

  @override
  String teacherAssignmentLanguages(String languages) {
    return 'Languages: $languages';
  }

  @override
  String get teacherAssignmentUnpublish => 'Unpublish';

  @override
  String get teacherAssignmentPublish => 'Publish';

  @override
  String get teacherAssignmentEditTitle => 'Edit assignment content';

  @override
  String get teacherAssignmentFieldTitle => 'Title';

  @override
  String get teacherAssignmentFieldContent => 'Problem statement';

  @override
  String get teacherAssignmentFieldStarterCode => 'Starter code';

  @override
  String get teacherAssignmentEditInvalid =>
      'Fill in both the title and content.';

  @override
  String get teacherAssignmentEdit => 'Edit';

  @override
  String get teacherAssignmentTestcases => 'Testcases';

  @override
  String get teacherAssignmentSubmissions => 'Submissions';

  @override
  String get teacherAssignmentSubmissionsHint =>
      'Each row is one submission, not one student.';

  @override
  String get teacherAssignmentNewTitle => 'New coding assignment';

  @override
  String get teacherAssignmentFieldDifficulty => 'Difficulty';

  @override
  String get teacherAssignmentFieldType => 'Assignment type';

  @override
  String get teacherAssignmentTypeHomework => 'Homework';

  @override
  String get teacherAssignmentTypeProject => 'Project';

  @override
  String get teacherAssignmentFieldAllowLate => 'Allow late submissions';

  @override
  String get teacherAssignmentAllow => 'Allow';

  @override
  String get teacherAssignmentDisallow => 'Don\'t allow';

  @override
  String get teacherAssignmentFieldStart => 'Start';

  @override
  String get teacherAssignmentFieldDeadline => 'Deadline';

  @override
  String get teacherAssignmentFieldLanguages => 'Languages (comma-separated)';

  @override
  String get teacherAssignmentFieldLatePenalty => 'Late penalty (%)';

  @override
  String get teacherAssignmentFieldMaxLateDays => 'Maximum late days';

  @override
  String get teacherAssignmentFieldGracePeriod => 'Grace period (minutes)';

  @override
  String get teacherAssignmentCreateInvalidTitle =>
      'Enter a title of at least 3 characters and the problem statement.';

  @override
  String get teacherAssignmentInvalidDifficulty => 'Invalid difficulty.';

  @override
  String get teacherAssignmentLanguageRequired =>
      'Choose at least one language.';

  @override
  String get teacherAssignmentInvalidTimes =>
      'Please choose the start time and deadline again.';

  @override
  String get teacherAssignmentDeadlineAfterStart =>
      'The deadline must be after the start time.';

  @override
  String get teacherAssignmentAllowLateInvalid =>
      'Allow late submissions accepts true or false.';

  @override
  String teacherFieldInvalid(String field) {
    return '$field is invalid.';
  }

  @override
  String get teacherAssignmentListTitle => 'Coding assignments';

  @override
  String get teacherAssignmentCreate => 'Create assignment';

  @override
  String get teacherAssignmentEmpty => 'No coding assignments yet.';

  @override
  String get teacherAssignmentSubmissionList => 'Submissions';

  @override
  String get teacherTestcaseAdd => 'Add testcase';

  @override
  String get teacherTestcaseNew => 'New testcase';

  @override
  String get teacherTestcaseFieldHidden => 'Hidden from students';

  @override
  String get teacherTestcaseHidden => 'Hidden';

  @override
  String get teacherTestcasePublic => 'Public';

  @override
  String get teacherTestcaseFieldInput => 'Input';

  @override
  String get teacherTestcaseFieldExpectedOutput => 'Expected output';

  @override
  String get teacherTestcaseInvalid =>
      'Fill in Input/Output and choose true or false for hidden testcase.';

  @override
  String get teacherTestcaseEmpty => 'No testcases yet.';

  @override
  String get teacherSubmissionEmpty => 'No submissions yet.';

  @override
  String teacherTestcaseTitle(int number) {
    return 'Testcase $number';
  }

  @override
  String teacherTestcaseInputOutput(String input, String output) {
    return 'Input: $input\nOutput: $output';
  }

  @override
  String get teacherTestcaseOutputNotProvided => 'Not provided';

  @override
  String teacherSubmissionSummary(
    String language,
    String passed,
    String total,
    String createdAt,
  ) {
    return '$language · $passed/$total testcase\n$createdAt';
  }

  @override
  String get teacherSubmissionReadOnlyTitle => 'Submission · Read only';

  @override
  String teacherSubmissionDetail(
    String verdict,
    String score,
    String time,
    String memory,
  ) {
    return 'Result: $verdict\nScore: $score\nTime: $time · Memory: $memory';
  }

  @override
  String get teacherTestcaseDelete => 'Delete testcase';

  @override
  String get teacherTestcaseDeleteConfirm => 'Delete this testcase?';

  @override
  String get teacherToolClearTime => 'Clear time';

  @override
  String get teacherClassToolsTitle => 'Class tools';

  @override
  String get teacherClassToolsArchived => 'Class archived · View only';

  @override
  String get teacherClassFallbackName => 'Class';

  @override
  String get teacherClassToolsPermissionNote =>
      'Permissions follow your assignment.';

  @override
  String get teacherClassToolsAssignmentsSubtitle =>
      'Assignments, testcases and submissions';

  @override
  String get teacherClassToolsGradebook => 'Gradebook and final results';

  @override
  String get teacherPeopleFindTeacher => 'Find teachers by name';

  @override
  String get teacherPeopleFindStudent => 'Find students by name';

  @override
  String get teacherPeopleFieldRole => 'Role';

  @override
  String get teacherPeopleFieldKeyword => 'Keyword';

  @override
  String get teacherPeopleKeywordRequired => 'Enter a name to search.';

  @override
  String get teacherPeopleRoleInvalid => 'Role must be primary or assistant.';

  @override
  String get teacherPeopleChoose => 'Choose a match';

  @override
  String get teacherPeopleNoMatch => 'No one found who can be added.';

  @override
  String get teacherPeopleNotChosen => 'No one selected.';

  @override
  String get teacherPeopleAddMember => 'Add member';

  @override
  String get teacherPeopleEmpty => 'No members yet.';

  @override
  String get teacherPeopleMemberFallback => 'Member';

  @override
  String get teacherPeopleRemove => 'Remove from class';

  @override
  String get teacherPeopleRemoveConfirm => 'Remove this person from the class?';

  @override
  String get teacherGradeColumnAdd => 'Add grade column';

  @override
  String get teacherGradeColumnEditTitle => 'Edit grade column';

  @override
  String get teacherGradeFieldType => 'Grade type';

  @override
  String get teacherGradeTypeAssignment => 'Assignment';

  @override
  String get teacherGradeTypeQuiz => 'Quick quiz';

  @override
  String get teacherGradeTypeMidterm => 'Midterm';

  @override
  String get teacherGradeTypeFinal => 'Final';

  @override
  String get teacherGradeTypeAttendance => 'Attendance';

  @override
  String get teacherGradeTypeParticipation => 'Participation';

  @override
  String get teacherGradeTypeProject => 'Project';

  @override
  String get teacherGradeTypeOther => 'Other';

  @override
  String get teacherGradeFieldColumnName => 'Column name';

  @override
  String get teacherGradeFieldMaxScore => 'Max score';

  @override
  String get teacherGradeFieldWeight => 'Weight (0–1)';

  @override
  String get teacherGradeColumnNameInvalid =>
      'Column name must be 1–100 characters.';

  @override
  String teacherGradeTypeInvalid(String types) {
    return 'Valid types: $types';
  }

  @override
  String get teacherGradeScaleInvalid =>
      'Max score must be greater than 0; weight within (0, 1].';

  @override
  String teacherGradeColumnDeleteConfirm(String name) {
    return 'Delete the configuration of column “$name”? Students\' saved grades are kept. This doesn\'t delete grades or recalculate final results.';
  }

  @override
  String get teacherGradeColumnUpdated => 'Grade column updated.';

  @override
  String get teacherGradeColumnsTitle => 'Grade columns';

  @override
  String get teacherGradeColumnsIntro =>
      'Set the name, max score and weight before entering grades. Changing the configuration doesn\'t modify saved grades.';

  @override
  String get teacherGradeColumnsEmpty =>
      'No grade columns yet. Add a column to get started.';

  @override
  String teacherGradeColumnSubtitle(String max, String weight) {
    return 'Max score $max · Weight $weight';
  }

  @override
  String teacherGradeColumnActions(String name) {
    return 'Actions for column $name';
  }

  @override
  String get teacherGradeColumnEdit => 'Edit column';

  @override
  String get teacherGradeColumnMoveUp => 'Move up';

  @override
  String get teacherGradeColumnMoveDown => 'Move down';

  @override
  String get teacherGradeColumnDelete => 'Delete column configuration';

  @override
  String teacherGradeStudentError(String id, String error) {
    return 'Student $id: $error';
  }

  @override
  String get teacherGradeUncertainSave =>
      'It\'s unclear whether the grade batch was saved. Your drafts are kept. Go back and check the gradebook before entering more; don\'t resubmit.';

  @override
  String get teacherGradeFieldScore => 'Score';

  @override
  String get teacherGradeFieldFeedback => 'Feedback';

  @override
  String get teacherGradeDiscardDrafts => 'Discard unsaved grade drafts?';

  @override
  String get teacherGradebookTitle => 'Class gradebook';

  @override
  String get teacherGradeManageColumns => 'Manage grade columns';

  @override
  String get teacherGradeFinal => 'Final results';

  @override
  String get teacherGradebookEmpty => 'No students in the gradebook yet.';

  @override
  String get teacherFinalRecalculateConfirm =>
      'Recalculate final grades from saved grades?';

  @override
  String get teacherFinalFinalizeConfirm =>
      'Finalize the whole class\'s results? Review each student before confirming.';

  @override
  String get teacherFinalTitle => 'Class final results';

  @override
  String get teacherFinalCalculate => 'Calculate results';

  @override
  String get teacherFinalFinalize => 'Finalize results';

  @override
  String get teacherFinalEmpty => 'Final results not calculated yet.';

  @override
  String teacherFinalRank(String rank) {
    return 'Rank $rank';
  }

  @override
  String get teacherFinalNotFinalized => 'Not finalized';

  @override
  String teacherFinalFinalizedAt(String date) {
    return 'Finalized: $date';
  }

  @override
  String get teacherFinalEditNote => 'Edit final comment';

  @override
  String get teacherFinalNoteTitle => 'Final comment';

  @override
  String get teacherGradeColumnForEntry => 'Grade column for new entries';

  @override
  String teacherGradeColumnOption(String name, String max, String weight) {
    return '$name · /$max · weight $weight';
  }

  @override
  String get teacherGradeColumnConfigEdit => 'Edit column configuration';

  @override
  String get teacherGradeEntryHint =>
      'Empty cells mean no grade yet. Existing grades are edited individually; final results use each saved grade\'s weight.';

  @override
  String teacherGradeSaveNew(int count) {
    return 'Save $count new grades';
  }

  @override
  String teacherGradeSavedCount(int count) {
    return '$count saved grades';
  }

  @override
  String teacherGradeItemSubtitle(
    String feedback,
    String weight,
    String gradedBy,
    String gradedAt,
  ) {
    return '$feedback\nWeight $weight · $gradedBy · $gradedAt';
  }

  @override
  String get teacherGradeEdit => 'Edit grade';

  @override
  String teacherGradeInputLabel(String name, String max) {
    return '$name · max $max';
  }

  @override
  String get teacherGradeInputHelper => 'Leave empty if not graded';

  @override
  String get authErrorTryAgain => 'Something went wrong. Please try again.';

  @override
  String get authWrongOldPassword => 'Current password is incorrect';

  @override
  String get authLoginFailedGeneric => 'Something went wrong while signing in';

  @override
  String get authSelectRoleProfileMismatch =>
      'Couldn\'t determine the profile for the selected role, please sign in again';

  @override
  String get authSwitchRoleMissingInfo =>
      'Can\'t switch role: missing role information';

  @override
  String get accountRetryRoles => 'Retry loading roles';

  @override
  String get authAddProfileLoadFailed =>
      'Couldn\'t load data. Please try again.';

  @override
  String get authAddProfileAllRolesTitle => 'You already have all roles';

  @override
  String get authAddProfileAllRolesMessage =>
      'There are no other roles to add to your account';

  @override
  String get authAddProfileHeaderTitle => 'Choose a role to add';

  @override
  String get authAddProfileHeaderSubtitle =>
      'The new role will be added to your account';

  @override
  String get authAddProfileAvailableSection => 'AVAILABLE ROLES';

  @override
  String get authAddProfileExistingSection => 'YOUR ROLES';

  @override
  String get authFullNameTooShort => 'Full name must be at least 2 characters';

  @override
  String get authPhoneInvalidLength => 'Phone number must have 10-11 digits';

  @override
  String authOtpExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String authOAuthProductionOnly(String provider) {
    return 'Signing in with $provider is only available in production';
  }

  @override
  String authOAuthFailed(String provider) {
    return 'Couldn\'t sign in with $provider';
  }

  @override
  String get authOAuthErrorAccessDenied => 'Sign-in was cancelled.';

  @override
  String get authOAuthErrorInvalidRequest =>
      'The sign-in request was invalid. Please try again.';

  @override
  String get authOAuthErrorLinkUnsupported =>
      'Linking accounts this way isn\'t supported yet.';

  @override
  String get authOAuthErrorUnsupportedProvider =>
      'This sign-in method isn\'t supported.';

  @override
  String get authOAuthErrorInvalidState =>
      'Your sign-in session expired. Please try again.';

  @override
  String get authOAuthErrorProvider =>
      'We couldn\'t reach the sign-in provider. Please try again later.';

  @override
  String get authOAuthErrorAccountNotVerified =>
      'This email already has an account that isn\'t verified. Please sign in with your password first.';

  @override
  String get authOAuthErrorEmailRequired =>
      'Your social account has no email address. Please use another sign-in method.';

  @override
  String get authOAuthErrorEmailUnverified =>
      'The email on your social account isn\'t verified yet.';

  @override
  String get authOAuthErrorAccountDisabled =>
      'This account has been disabled. Please contact support.';

  @override
  String get authOAuthErrorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get authOAuthErrorInvalidGrant =>
      'This sign-in attempt has expired. Please sign in again.';

  @override
  String get authOAuthErrorAccountLocked => 'This account has been locked.';

  @override
  String get authOAuthErrorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authOAuthErrorBrowserUnavailable =>
      'Couldn\'t open the browser to sign in.';

  @override
  String get authOAuthErrorGeneric =>
      'Couldn\'t sign in with your social account. Please try again.';

  @override
  String get authRoleOrgOwner => 'Organization owner';

  @override
  String get authRoleAdmin => 'Administrator';

  @override
  String get authRoleOrgAdmin => 'Organization admin';

  @override
  String get authRoleOrgAcademic => 'Academic staff';

  @override
  String get authRoleOrgAccountant => 'Accountant';

  @override
  String get authRoleStudentDescription =>
      'Study, practice tests and track progress';

  @override
  String get authRoleTeacherDescription => 'Create courses, manage students';

  @override
  String get authRoleParentDescription =>
      'Follow your child\'s learning results';

  @override
  String get authRoleOrgOwnerDescription =>
      'Manage your education organization';

  @override
  String get authRoleAdminDescription => 'System administration';

  @override
  String get authRoleOrgAdminDescription =>
      'Run the organization alongside the owner';

  @override
  String get authRoleOrgAcademicDescription =>
      'Courses, classes, schedules and students of the organization';

  @override
  String get authRoleOrgAccountantDescription =>
      'The organization\'s finance, platform fees and reports';

  @override
  String get authValidatorEmailRequired => 'Please enter your email';

  @override
  String get authValidatorPasswordRequired => 'Please enter your password';

  @override
  String get authValidatorPasswordMinLength =>
      'Password must be at least 8 characters';

  @override
  String get authValidatorUsernameRequired => 'Please enter a username';

  @override
  String get authValidatorUsernameMinLength =>
      'Username must be at least 3 characters';

  @override
  String get authValidatorOtpRequired => 'Please enter the OTP code';

  @override
  String get authValidatorOtpLength => 'OTP code must be 6 digits';

  @override
  String authValidatorFieldRequired(String field) {
    return 'Please enter $field';
  }

  @override
  String get authValidatorDefaultField => 'the information';

  @override
  String get authCapStudentAnywhere => 'Learn anytime, anywhere';

  @override
  String get authCapStudentTests => 'Do exercises and tests';

  @override
  String get authCapStudentProgress => 'Track your own progress';

  @override
  String get authCapParentProgress => 'Follow learning progress';

  @override
  String get authCapParentReports => 'Get notifications and reports';

  @override
  String get authCapParentTeachers => 'Connect with teachers';

  @override
  String get authCapTeacherClasses => 'Manage classes easily';

  @override
  String get authCapTeacherLessons => 'Create and assign lessons';

  @override
  String get authCapTeacherResults => 'Track student results';

  @override
  String get authCapOrgManage => 'Manage the organization';

  @override
  String get authCapOrgStaff => 'Manage staff';

  @override
  String get authCapOrgReports => 'Reports and statistics';

  @override
  String get authCapOrgClasses => 'Manage courses, classes and schedules';

  @override
  String get authCapOrgStudents => 'Manage students, approve absences';

  @override
  String get authCapOrgFinance => 'Track finance and platform fees';

  @override
  String get authCapOrgContracts => 'Contracts and timesheets';

  @override
  String get authCapDefaultWorkspace => 'Your own workspace';

  @override
  String get authCapDefaultAccess => 'Appropriate access rights';

  @override
  String get authDeviceNoInfo => 'No information';

  @override
  String get authDeviceJustNow => 'Just now';

  @override
  String authDeviceMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String authDeviceHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get authDeviceYesterday => 'Yesterday';

  @override
  String authDeviceDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 ago';
  }

  @override
  String get authLinkedAccountLinked => 'Linked';

  @override
  String get authLinkedAccountNotLinked => 'Not linked';

  @override
  String get authLinkedAccountUnlink => 'Unlink';

  @override
  String get authLinkedAccountLink => 'Link';

  @override
  String get authInvalidSessionRole =>
      'Couldn\'t determine the account\'s role.';

  @override
  String get onboardingPage1Title => 'Master every skill';

  @override
  String get onboardingPage1Subtitle =>
      'Follow the right path and progress at your own pace.';

  @override
  String get onboardingPage1Highlight => 'every skill';

  @override
  String get onboardingPage2Title => 'Learn by doing';

  @override
  String get onboardingPage2Subtitle =>
      'Turn knowledge into skills with exercises and real projects.';

  @override
  String get onboardingPage2Highlight => 'doing';

  @override
  String get onboardingPage3Title => 'Grow together';

  @override
  String get onboardingPage3Subtitle =>
      'Connect with a community of learners and instructors.';

  @override
  String get onboardingPage3Highlight => 'together';

  @override
  String get onboardingStartLearning => 'Start learning';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get commonNoData => 'No data';

  @override
  String get commonDefaultUserName => 'You';

  @override
  String get teacherNavToday => 'Today';

  @override
  String get teacherNavSchedule => 'Schedule';

  @override
  String get teacherNavClasses => 'Classes';

  @override
  String get teacherNavCourses => 'Courses';

  @override
  String get teacherNavAccount => 'Account';

  @override
  String get teacherWorkplaceTitle => 'Workplace';

  @override
  String get teacherWorkplaceScopeHint =>
      'Classes and schedules follow your workplace. Courses and earnings always stay personal.';

  @override
  String get teacherWorkplaceSearchLabel => 'Search organizations';

  @override
  String get teacherWorkplacePersonal => 'Personal';

  @override
  String teacherWorkplaceSwitchFailed(String error) {
    return 'Couldn\'t switch workplace. $error';
  }

  @override
  String get teacherWorkplaceLoadFailed => 'Couldn\'t load workplace.';

  @override
  String get teacherWorkplaceReselect => 'Choose workplace again';

  @override
  String get teacherWorkplaceErrorHint =>
      'You can still manage your personal info, switch roles or sign out in Account.';

  @override
  String teacherHomeGreetingName(String name) {
    return 'Hi $name';
  }

  @override
  String get teacherHomeInbox => 'Inbox';

  @override
  String teacherHomeSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String teacherHomeCompletedCount(int count) {
    return '$count completed';
  }

  @override
  String get teacherHomeNextSession => 'Next session';

  @override
  String get teacherHomeOverlapWarning =>
      'Some sessions overlap. Check your schedule before starting.';

  @override
  String get teacherHomeTodaySchedule => 'Today\'s schedule';

  @override
  String get teacherHomeViewSchedule => 'View schedule';

  @override
  String get teacherHomeEmptyTitle => 'You have no sessions today.';

  @override
  String get teacherHomeEmptyMessage =>
      'You can check upcoming sessions or keep preparing materials.';

  @override
  String get teacherHomeEmptyAction => 'View teaching schedule';

  @override
  String get teacherHomeTeachingWork => 'Teaching tasks';

  @override
  String get teacherTeachingProfile => 'Teaching profile';

  @override
  String get teacherHomeProfileSubtitle =>
      'Expertise, experience and certificates';

  @override
  String get teacherHomeToolsTitle => 'Teaching tools';

  @override
  String get teacherHomeToolsSubtitle => 'Classrooms, messaging and materials';

  @override
  String get teacherHomeMyClasses => 'My classes';

  @override
  String get teacherHomeMyClassesSubtitle => 'Students & assignments';

  @override
  String get teacherHomeAuthorCourses => 'Build courses';

  @override
  String get teacherHomeAuthorCoursesSubtitle => 'Your content';

  @override
  String get teacherHomeProjectedSession => 'Planned · session not created yet';

  @override
  String get teacherHomeViewSession => 'View session';

  @override
  String get teacherLoadingContent => 'Loading content';

  @override
  String get teacherCoursesTitle => 'Personal courses';

  @override
  String get teacherCoursesManageMenu => 'Teaching management';

  @override
  String get teacherCoursesVideoUploads => 'Video uploads';

  @override
  String get teacherCoursesMyContests => 'My contests';

  @override
  String get teacherCoursesCreate => 'Create course';

  @override
  String get teacherCoursesTagline => 'Share your knowledge, your way.';

  @override
  String get teacherCoursesEarningsTitle => 'Personal earnings';

  @override
  String get teacherCoursesEarningsSubtitle =>
      'Course revenue and payout account';

  @override
  String get teacherCoursesSearchLabel => 'Search my courses';

  @override
  String get teacherCoursesEmptyFilteredTitle => 'No courses match the filters';

  @override
  String get teacherCoursesEmptyTitle => 'Your first course';

  @override
  String get teacherCoursesEmptyFilteredMessage =>
      'Try another keyword or clear the filters to see other courses.';

  @override
  String get teacherCoursesEmptyMessage =>
      'Start with a topic you want to share. Courses always belong to your personal account, even when you work for an organization.';

  @override
  String get teacherCoursesClearFilters => 'Clear filters';

  @override
  String get teacherCoursesCreateFirst => 'Create your first course';

  @override
  String teacherCoursesTotalPersonal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0 · Personal';
  }

  @override
  String teacherCoursesPageSummary(int page, int total) {
    return 'Page $page · $total courses';
  }

  @override
  String teacherPageNumber(int page) {
    return 'Page $page';
  }

  @override
  String get teacherCourseOutlineNotReady => 'Curriculum not ready';

  @override
  String get teacherCourseNeedLesson =>
      'Add at least one lesson before submitting for review.';

  @override
  String teacherCourseEmptyLessons(String lessons) {
    return 'Lessons without content:\n$lessons';
  }

  @override
  String get teacherCourseOpenOutline => 'Open curriculum';

  @override
  String get teacherCourseWithdrawTitle => 'Withdraw review request?';

  @override
  String get teacherCourseSubmitTitle => 'Submit course for review?';

  @override
  String get teacherCourseWithdrawBody =>
      'The course returns to draft so you can keep editing.';

  @override
  String get teacherCourseSubmitBody =>
      'The curriculum has content. It will be checked again before acceptance. You can\'t edit while it\'s pending review.';

  @override
  String get teacherCourseDetailTitle => 'Manage personal course';

  @override
  String get teacherFormDiscardTitle => 'Discard changes?';

  @override
  String get teacherFormDiscardBody => 'Unsaved content will be lost.';

  @override
  String get teacherFormDiscardConfirm => 'Discard changes';

  @override
  String get teacherFormUnsaved => 'You have unsaved changes';

  @override
  String get teacherFormSaving => 'Saving…';

  @override
  String teacherFormFieldRequired(String field) {
    return 'Please enter $field';
  }

  @override
  String get teacherOutlineDeleteSectionTitle => 'Delete chapter?';

  @override
  String get teacherOutlineDeleteLessonTitle => 'Delete lesson?';

  @override
  String teacherOutlineDeleteSectionBody(String name) {
    return 'Delete “$name” along with all its lessons and content. This can\'t be undone.';
  }

  @override
  String teacherOutlineDeleteLessonBody(String name) {
    return 'Delete “$name” along with all its content. This can\'t be undone.';
  }

  @override
  String get teacherDelete => 'Delete';

  @override
  String get teacherOutlineActions => 'Actions';

  @override
  String get teacherOutlineEditInfo => 'Edit details';

  @override
  String get teacherMoveUp => 'Move up';

  @override
  String get teacherMoveDown => 'Move down';

  @override
  String get teacherCourseOutline => 'Curriculum';

  @override
  String get teacherOutlineReadOnlyTitle => 'View-only curriculum';

  @override
  String get teacherOutlineReadOnlyBody =>
      'The curriculum is read-only due to the course\'s current status.';

  @override
  String teacherOutlineSummary(int sections, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections chapters',
      one: '1 chapter',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons lessons',
      one: '1 lesson',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get teacherOutlineHintWritable =>
      'Organize knowledge by chapter. Open a lesson to write its content.';

  @override
  String get teacherOutlineHintReadOnly =>
      'Open each chapter to see its lessons and materials.';

  @override
  String get teacherOutlineEmpty =>
      'No chapters yet. Add the first chapter to start building the curriculum.';

  @override
  String get teacherOutlineAddSection => 'Add chapter';

  @override
  String get teacherOutlineEditSection => 'Edit chapter';

  @override
  String get teacherOutlineAddLesson => 'Add lesson';

  @override
  String get teacherOutlineEditLesson => 'Edit lesson';

  @override
  String get teacherOutlineAddLessonToSection => 'Add lesson to chapter';

  @override
  String get teacherLessonContentsReadOnly =>
      'Read-only: the course status doesn\'t allow editing.';

  @override
  String get teacherLessonContentsEmpty =>
      'No content yet. Add an article, video, quiz or coding exercise.';

  @override
  String get teacherContentArticle => 'Article';

  @override
  String get teacherContentVideo => 'Video';

  @override
  String get teacherContentQuiz => 'Quiz';

  @override
  String get teacherContentExercise => 'Coding exercise';

  @override
  String get teacherContentLivestream => 'Livestream';

  @override
  String get teacherLessonContentsActions => 'Content actions';

  @override
  String get teacherLessonContentsDelete => 'Delete content';

  @override
  String get teacherLessonContentsDeleteTitle => 'Delete content?';

  @override
  String get teacherLessonContentsDeleteBody =>
      'Remove the content from the lesson. Linked quizzes/coding exercises are kept.';

  @override
  String get teacherCourseTagPick => 'Choose course tags';

  @override
  String get teacherTagSearch => 'Search tags';

  @override
  String teacherTagSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0 selected';
  }

  @override
  String get teacherTagEmpty => 'No matching tags found.';

  @override
  String get teacherExerciseDeleteTestcaseTitle => 'Delete test case?';

  @override
  String get teacherExerciseDeleteTestcaseBody =>
      'The test case will be permanently deleted.';

  @override
  String get teacherExercisePick => 'Choose this exercise';

  @override
  String get teacherExerciseIntro =>
      'Write the problem, then add sample and hidden test cases. The exercise is only attached to the lesson after you save the content on the previous screen.';

  @override
  String get teacherExerciseCreate => 'Create coding exercise';

  @override
  String teacherExerciseLimits(
    String languages,
    String seconds,
    String memory,
  ) {
    return '$languages · $seconds s/test case · $memory MB';
  }

  @override
  String get teacherExerciseEditSettings => 'Edit problem and settings';

  @override
  String get teacherTestcase => 'Test cases';

  @override
  String get teacherExerciseNoTestcases =>
      'No test cases yet; the exercise can\'t be auto-graded.';

  @override
  String teacherExerciseTestcaseTitle(int index, String visibility) {
    return 'Test case $index · $visibility';
  }

  @override
  String get teacherTestcaseHiddenFromStudents => 'Hidden from students';

  @override
  String get teacherTestcasePublicSample => 'Public sample';

  @override
  String teacherExerciseDeleteTestcaseTooltip(int index) {
    return 'Delete test case $index';
  }

  @override
  String get teacherTestcaseInput => 'Input';

  @override
  String get teacherTestcaseExpected => 'Expected output';

  @override
  String get teacherTestcaseImportMany => 'Import test cases';

  @override
  String get teacherCourseUrlInvalid => 'Enter a valid http/https URL';

  @override
  String get teacherCourseCreateTitle => 'Create personal course';

  @override
  String get teacherCourseEditTitle => 'Edit course details';

  @override
  String get teacherCourseSectionContent => 'Content';

  @override
  String get teacherCourseFieldTitle => 'Course name';

  @override
  String get teacherCourseTitleLength => 'Name must be 2 to 255 characters';

  @override
  String get teacherCourseFieldShortDescription => 'Short description';

  @override
  String get teacherCourseFieldDescription => 'Full description';

  @override
  String get teacherCourseFieldObjectives => 'Objectives';

  @override
  String get teacherCourseFieldRequirements => 'Requirements';

  @override
  String get teacherCourseFieldAudience => 'Target audience';

  @override
  String get teacherCourseOnePerLine => 'One item per line';

  @override
  String get teacherCourseFieldLevel => 'Level';

  @override
  String get teacherCourseLevelBeginner => 'Beginner';

  @override
  String get teacherCourseLevelIntermediate => 'Intermediate';

  @override
  String get teacherCourseLevelAdvanced => 'Advanced';

  @override
  String get teacherCourseLevelAll => 'All levels';

  @override
  String get teacherCourseFieldLanguage => 'Language';

  @override
  String get teacherCourseLanguageLength =>
      'Language code must be 1 to 10 characters';

  @override
  String get teacherCourseFieldCategory => 'Category (optional)';

  @override
  String get teacherCourseSectionMedia => 'Images and introduction';

  @override
  String get teacherCourseFieldThumbnail => 'Cover image URL';

  @override
  String get teacherCourseFieldPreviewVideo => 'Intro video URL';

  @override
  String get teacherCourseSectionPrice => 'Price';

  @override
  String get teacherCourseFieldFree => 'Free course';

  @override
  String get teacherCourseFieldPrice => 'Original price (VND)';

  @override
  String get teacherCourseFieldDiscountPrice => 'Discount price (optional)';

  @override
  String get teacherCourseDiscountPriceHelper =>
      'Leave empty to remove the current discount';

  @override
  String get teacherCourseFieldDiscountEnd => 'Discount ends (optional)';

  @override
  String get teacherCourseDiscountEndHelper =>
      'Uses device time. The end date is removed when the discount is removed.';

  @override
  String get teacherCoursePickDateTime => 'Choose date and time';

  @override
  String get teacherCourseSectionLearning => 'Learning mode';

  @override
  String get teacherCourseFieldSequential => 'Learn in order';

  @override
  String get teacherCourseSequentialHint =>
      'Students finish a lesson before the next one unlocks.';

  @override
  String get teacherCourseFieldMinVideo => 'Minimum video watch rate (%)';

  @override
  String get teacherCourseMinVideoRange => 'Enter a number from 1 to 100';

  @override
  String get teacherCourseSaveNote =>
      'Saving details doesn\'t submit for review. You can build the curriculum, then submit from the course management page.';

  @override
  String get teacherQuizEditorTitle => 'Build quiz';

  @override
  String get teacherQuizPick => 'Choose this quiz';

  @override
  String get teacherQuizIntro =>
      'Create the settings first, then add questions. The quiz is only attached to the lesson content after you save on the previous screen.';

  @override
  String get teacherQuizCreate => 'Create quiz';

  @override
  String teacherQuizSummary(String pass, String attempts) {
    return 'Pass: $pass% · Up to $attempts attempts';
  }

  @override
  String get teacherQuizUnlimited => 'unlimited';

  @override
  String get teacherQuizEditSettings => 'Edit quiz settings';

  @override
  String get teacherQuizNoQuestions =>
      'No questions yet. Students can\'t take this quiz.';

  @override
  String teacherQuizQuestionMeta(String points, String type) {
    return '$points points · $type';
  }

  @override
  String get teacherQuizQuestionActions => 'Question actions';

  @override
  String get teacherQuizEditQuestion => 'Edit question';

  @override
  String get teacherQuizDeleteQuestion => 'Delete question';

  @override
  String get teacherQuizDeleteQuestionTitle => 'Delete question?';

  @override
  String get teacherQuizDeleteQuestionBody =>
      'The question and its answers will be removed from the quiz.';

  @override
  String teacherQuizExplanation(String text) {
    return 'Explanation: $text';
  }

  @override
  String get teacherQuizAddQuestion => 'Add question';

  @override
  String get teacherQuestionTypeSingle => 'Single answer';

  @override
  String get teacherQuestionTypeMultiple => 'Multiple answers';

  @override
  String get teacherQuestionTypeTrueFalse => 'True / False';

  @override
  String get teacherQuestionTypeFillBlank => 'Fill in the blank';

  @override
  String get teacherQuestionTypeEssay => 'Essay';

  @override
  String get teacherQuestionAnswersRequired => 'Fill in all answers';

  @override
  String get teacherQuestionExactlyOneCorrect =>
      'Select exactly one correct answer';

  @override
  String get teacherQuestionTrueFalseTwo =>
      'True/false questions need two answers';

  @override
  String get teacherQuestionAtLeastOneCorrect =>
      'Select at least one correct answer';

  @override
  String get teacherQuestionField => 'Question';

  @override
  String get teacherQuestionTypeField => 'Question type';

  @override
  String get teacherQuestionPoints => 'Points';

  @override
  String get teacherQuestionPointsPositive => 'Points must be greater than 0';

  @override
  String get teacherQuestionEssayNote =>
      'The backend doesn\'t support manual grading of essay questions in quizzes yet. Don\'t use this to promise manual grading.';

  @override
  String get teacherQuestionAcceptedAnswers => 'Accepted answers';

  @override
  String get teacherQuestionMarkCorrect => 'Mark the correct answers';

  @override
  String teacherQuestionAnswer(int index) {
    return 'Answer $index';
  }

  @override
  String teacherQuestionDeleteAnswer(int index) {
    return 'Delete answer $index';
  }

  @override
  String get teacherQuestionAddAnswer => 'Add answer';

  @override
  String get teacherQuestionExplanation => 'Answer explanation';

  @override
  String get teacherExercisePositiveInt =>
      'Enter a whole number greater than 0';

  @override
  String get teacherExerciseSettingsTitle => 'Coding problem';

  @override
  String get teacherExerciseFieldTitle => 'Problem name';

  @override
  String get teacherNameLength3 => 'Name must be 3 to 255 characters';

  @override
  String get teacherExerciseFieldDescription => 'Problem description';

  @override
  String get teacherExerciseFieldDifficulty => 'Difficulty';

  @override
  String get teacherExerciseFieldLanguages => 'Programming languages';

  @override
  String get teacherExerciseLanguagesHelper =>
      'Comma-separated language codes: python, go, javascript';

  @override
  String get teacherExerciseLanguagesError =>
      'Enter at least one language code; no blanks between commas';

  @override
  String get teacherExerciseFieldStarter => 'Starter code';

  @override
  String get teacherExerciseFieldTimeLimit =>
      'Time limit per test case (seconds)';

  @override
  String get teacherExerciseFieldMemory => 'Memory limit (MB)';

  @override
  String get teacherExerciseFieldPass => 'Test cases required to pass (%)';

  @override
  String get teacherRange1To100 => 'Enter 1 to 100';

  @override
  String get teacherRange0To100 => 'Enter 0 to 100';

  @override
  String get teacherFieldTitle => 'Title';

  @override
  String get teacherTitleLength2 => 'Enter 2 to 255 characters';

  @override
  String get teacherFieldDescription => 'Description';

  @override
  String get teacherLessonFieldMinutes => 'Duration (minutes)';

  @override
  String get teacherLessonMinutesError =>
      'Enter a non-negative number of minutes';

  @override
  String get teacherLessonFieldPreview => 'Allow preview';

  @override
  String get teacherLessonFieldMandatory => 'Required lesson';

  @override
  String get teacherQuizSettingsTitle => 'Quiz settings';

  @override
  String get teacherQuizFieldTitle => 'Quiz name';

  @override
  String get teacherQuizFieldPass => 'Passing score (%)';

  @override
  String get teacherQuizFieldAttempts => 'Maximum attempts';

  @override
  String get teacherQuizFieldTimeLimit => 'Time limit (minutes, optional)';

  @override
  String get teacherQuizMinutesError => 'Enter minutes greater than 0';

  @override
  String get teacherQuizShuffleQuestions => 'Shuffle questions';

  @override
  String get teacherQuizShuffleAnswers => 'Shuffle answers';

  @override
  String get teacherQuizShowCorrect => 'Show answers after submission';

  @override
  String get teacherTestcaseImportTitle => 'Import test cases (JSON)';

  @override
  String get teacherTestcaseJsonField => 'Test case JSON array';

  @override
  String get teacherTestcaseJsonInvalid =>
      'Invalid JSON; check input, expected_output, is_hidden and display_order';

  @override
  String get teacherTestcaseHideField => 'Hide test case from students';

  @override
  String get teacherTestcaseHideHint =>
      'Hidden test cases are still used for grading.';

  @override
  String get teacherArticlePreviewNote =>
      'Text preview · HTML formatting is kept when saved';

  @override
  String get teacherResourceQuizTitle => 'Quizzes in lesson';

  @override
  String get teacherResourceExerciseTitle => 'Coding exercise library';

  @override
  String get teacherResourceEmpty =>
      'No matching content. Go back to create new content.';

  @override
  String teacherResourceQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String teacherContentAddTitle(String type) {
    return 'Add $type';
  }

  @override
  String teacherContentEditTitle(String type) {
    return 'Edit $type';
  }

  @override
  String get teacherContentFieldTitle => 'Content title';

  @override
  String get teacherContentFieldArticle => 'Article content (HTML)';

  @override
  String get teacherContentArticleRequired => 'Enter the article content';

  @override
  String get teacherContentArticleMax => 'Up to 200,000 characters';

  @override
  String get teacherContentArticleHelper =>
      'HTML supported; e.g. <h2>Title</h2><p>Content</p>';

  @override
  String get teacherContentClosePreview => 'Close preview';

  @override
  String get teacherContentPreviewArticle => 'Preview article';

  @override
  String get teacherContentUploadVideo => 'Upload video from device';

  @override
  String get teacherContentFieldVideoUrl => 'Uploaded video URL';

  @override
  String get teacherContentVideoUrlHelper =>
      'Use a URL owned by your account. The server checks ownership.';

  @override
  String get teacherContentFieldSubtitle => 'VTT subtitle URL (optional)';

  @override
  String get teacherContentSubtitleHelper => 'Leave empty to remove subtitles';

  @override
  String get teacherContentFieldDuration => 'Duration (seconds)';

  @override
  String get teacherContentDurationError =>
      'Enter a non-negative number of seconds';

  @override
  String get teacherContentResourceRequired => 'Choose content before saving';

  @override
  String get teacherContentResourceNone => 'No content selected';

  @override
  String get teacherContentResourceSelected => 'Linked content selected';

  @override
  String get teacherContentPickLibrary => 'Choose from library';

  @override
  String get teacherContentAuthorNew => 'Create new content';

  @override
  String get teacherContentEditSelected => 'Edit selected content';

  @override
  String get teacherContentAttachNote =>
      'Content is attached to the lesson only when you tap Save.';

  @override
  String get teacherContentLivestreamNote =>
      'Livestream content is created in the curriculum. Class links and schedules are managed under classes; saving this content doesn\'t create a session.';

  @override
  String get teacherContentFieldMandatory => 'Required content';

  @override
  String teacherCourseLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String teacherCourseStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get teacherEnrollmentsTitle => 'Course students';

  @override
  String get teacherEnrollmentsEmpty =>
      'No students have enrolled in this course yet.';

  @override
  String teacherEnrollmentsSubtitle(String progress, String date) {
    return 'Progress $progress%\nEnrolled: $date';
  }

  @override
  String teacherEnrollmentsPageSummary(int page, int total) {
    return 'Page $page · $total students';
  }

  @override
  String teacherLessonMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get teacherLessonPreview => 'Preview';

  @override
  String get teacherLessonOpenContent => 'Open lesson content';

  @override
  String get teacherCourseManage => 'Manage course';

  @override
  String get teacherCourseInfoAndPrice => 'Details and price';

  @override
  String get teacherCourseInfoWritable =>
      'Course name, objectives, cover image and fee';

  @override
  String get teacherCourseReadOnlyByStatus =>
      'Read-only due to the course\'s current status';

  @override
  String get teacherCourseEnrolledTitle => 'Enrolled students';

  @override
  String get teacherCourseEnrolledSubtitle =>
      'Track students and learning progress';

  @override
  String get teacherCourseOutlineWritable =>
      'Build each chapter, lesson and material for your course.';

  @override
  String get teacherCourseOutlineReadOnly =>
      'View existing chapters, lessons and content.';

  @override
  String get teacherReviewTitle => 'Review status';

  @override
  String teacherReviewRejectionReason(String reason) {
    return 'Rejection reason: $reason';
  }

  @override
  String get teacherReviewPendingHint =>
      'The course is pending review. Withdraw the request if you need to edit.';

  @override
  String get teacherReviewArchivedHint =>
      'The course is archived; content is read-only.';

  @override
  String get teacherReviewDraftHint =>
      'Complete the details and curriculum before submitting. The course is published only after approval.';

  @override
  String get teacherProcessing => 'Processing…';

  @override
  String get teacherReviewWithdraw => 'Withdraw review request';

  @override
  String get teacherReviewSubmit => 'Check and submit for review';

  @override
  String get teacherCourseContinueEditing => 'Continue editing';

  @override
  String get teacherSessionOverdue => 'Overdue · Not started';

  @override
  String get teacherSessionProjected => 'Planned · session not created';

  @override
  String get teacherScheduleFilterTitle => 'Filter by class';

  @override
  String get teacherScheduleAllClasses => 'All classes';

  @override
  String get teacherScheduleSelectedClass => 'Selected class';

  @override
  String get teacherScheduleWeek => 'Week';

  @override
  String get teacherScheduleMonth => 'Month';

  @override
  String get teacherScheduleOptions => 'Schedule options';

  @override
  String get teacherScheduleReminders => 'Reminders';

  @override
  String get teacherScheduleReload => 'Reload';

  @override
  String get teacherSchedulePrevious => 'Previous period';

  @override
  String get teacherScheduleNext => 'Next period';

  @override
  String get teacherScheduleToday => 'Today';

  @override
  String get teacherScheduleWeekdayMon => 'Mon';

  @override
  String get teacherScheduleWeekdayTue => 'Tue';

  @override
  String get teacherScheduleWeekdayWed => 'Wed';

  @override
  String get teacherScheduleWeekdayThu => 'Thu';

  @override
  String get teacherScheduleWeekdayFri => 'Fri';

  @override
  String get teacherScheduleWeekdaySat => 'Sat';

  @override
  String get teacherScheduleWeekdaySun => 'Sun';

  @override
  String teacherScheduleSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String teacherScheduleDaySummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teaching sessions',
      one: '1 teaching session',
    );
    return '$_temp0 · $date';
  }

  @override
  String get teacherScheduleEmptyDay =>
      'No matching teaching sessions on this day.';

  @override
  String get parentScheduleTitle => 'Your child\'s schedule';

  @override
  String get parentSessionShareMenu => 'Share session';

  @override
  String get parentSessionMessageTeacher => 'Message teacher';

  @override
  String get parentSessionStatusEnded => 'Ended';

  @override
  String get parentSessionStatusRescheduled => 'Rescheduled';

  @override
  String get teacherScheduleCheckRange => 'Check the end time and date range.';

  @override
  String get teacherScheduleReadOnly =>
      'This class is read-only or you don\'t have permission to edit the schedule.';

  @override
  String get teacherScheduleUnsavedTitle => 'Unsaved schedule';

  @override
  String get teacherScheduleUnsavedMessage => 'Discard changes and go back?';

  @override
  String get teacherScheduleKeepEditing => 'Keep editing';

  @override
  String get teacherScheduleDiscard => 'Discard changes';

  @override
  String get teacherScheduleGenerateTitle =>
      'Generate sessions from recurring schedule';

  @override
  String get teacherScheduleRecurringTitle => 'Recurring teaching schedule';

  @override
  String get teacherScheduleSessionInfoTitle => 'Session details';

  @override
  String get teacherScheduleWeekdayLabel => 'Day of week';

  @override
  String get teacherScheduleSunday => 'Sunday';

  @override
  String get teacherScheduleFromDate => 'From date';

  @override
  String get teacherScheduleSessionDate => 'Session date';

  @override
  String get teacherScheduleToDate => 'To date';

  @override
  String get teacherScheduleRequired => 'Required';

  @override
  String get teacherScheduleNoLimit => 'No limit';

  @override
  String get teacherScheduleStart => 'Start';

  @override
  String get teacherScheduleEnd => 'End';

  @override
  String get teacherScheduleRoom => 'Room';

  @override
  String get teacherScheduleTopic => 'Topic';

  @override
  String get teacherScheduleNotes => 'Notes';

  @override
  String teacherScheduleSaveFailed(String error) {
    return 'Couldn\'t save. $error';
  }

  @override
  String get teacherScheduleGenerate => 'Generate sessions';

  @override
  String get teacherScheduleSave => 'Save schedule';

  @override
  String studentAllCoursesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String get studentAllCoursesSortRecent => 'Recently studied';

  @override
  String get studentAllCoursesSortProgress => 'Highest progress';

  @override
  String get studentAllCoursesSortTitle => 'Name A - Z';

  @override
  String get studentAllCoursesOverviewLabel => 'OVERALL LEARNING PROGRESS';

  @override
  String get studentAllCoursesStatTotal => 'Total';

  @override
  String get studentAllCoursesSearchHint =>
      'Search by course or instructor name...';

  @override
  String studentAllCoursesFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String studentAllCoursesFilterInProgress(int count) {
    return 'In progress ($count)';
  }

  @override
  String studentAllCoursesFilterCompleted(int count) {
    return 'Completed ($count)';
  }

  @override
  String get studentCoursesNoMatchTitle => 'No matching courses found';

  @override
  String get studentAllCoursesNoMatchSubtitle =>
      'Try changing the keyword or status filter.';

  @override
  String get studentAllCoursesEmptyTitle => 'No courses yet';

  @override
  String get studentAllCoursesEmptySubtitle =>
      'You haven\'t enrolled in any courses. Explore the course library to start your learning journey!';

  @override
  String get studentExploreSortPopular => 'Most popular';

  @override
  String get studentExploreSortNewest => 'Newest';

  @override
  String get studentExploreSortRating => 'Top rated';

  @override
  String get studentExploreSortPriceLow => 'Price: Low to High';

  @override
  String get studentExploreSortPriceHigh => 'Price: High to Low';

  @override
  String get studentExplorePriceFree => '🎁 Free';

  @override
  String get studentExplorePricePaid => '💳 Paid';

  @override
  String get studentExploreLoadError => 'Unable to load courses';

  @override
  String get studentExploreSearchHint =>
      'Search courses, instructors, skills...';

  @override
  String get studentExploreFeaturedBadge => 'FEATURED COURSE';

  @override
  String studentLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get studentExploreNoMatchSubtitle =>
      'Try another keyword or remove some of the current filters.';

  @override
  String get studentExploreResetFilters => 'Reset filters';

  @override
  String get studentExploreLevelAll => 'All levels';

  @override
  String studentLessonCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get teacherSessionCancelTitle => 'Cancel session?';

  @override
  String get teacherSessionCancelReason => 'Cancellation reason';

  @override
  String get teacherSessionCancel => 'Cancel session';

  @override
  String get teacherSessionDetailTitle => 'Session details';

  @override
  String get teacherSessionProjectedSchedule =>
      'Planned schedule · session not created';

  @override
  String get teacherSessionContent => 'Session content';

  @override
  String teacherSessionRoom(String room) {
    return 'Room: $room';
  }

  @override
  String teacherSessionCancelledReason(String reason) {
    return 'Cancellation reason: $reason';
  }

  @override
  String get teacherSessionNoReason => 'None';

  @override
  String get teacherSessionArchived =>
      'This class is archived and is view-only.';

  @override
  String get teacherSessionAttendance => 'Attendance';

  @override
  String get teacherSessionCreateForAttendance =>
      'Create session to take attendance';

  @override
  String get teacherSessionViewClass => 'View class and students';

  @override
  String get teacherSessionManage => 'Manage session';

  @override
  String get teacherSessionEdit => 'Edit session';

  @override
  String get teacherSessionUpdating => 'Updating…';

  @override
  String get teacherSessionViewLiveRoom => 'View online classroom';

  @override
  String get teacherSessionClassLiveSessions => 'Class online sessions';

  @override
  String teacherSessionUpdateFailed(String error) {
    return 'Couldn\'t update: $error';
  }

  @override
  String get teacherAttendancePresent => 'Present';

  @override
  String get teacherAttendanceAbsent => 'Absent';

  @override
  String get teacherAttendanceLate => 'Late';

  @override
  String get teacherAttendanceExcused => 'Excused';

  @override
  String get teacherAttendanceSaved => 'Attendance saved.';

  @override
  String get teacherAttendanceUnsavedTitle => 'Unsaved attendance';

  @override
  String get teacherAttendanceUnsavedMessage =>
      'Save attendance before leaving the session?';

  @override
  String get teacherAttendanceSaveAndBack => 'Save and go back';

  @override
  String get teacherAttendanceOverwriteTitle =>
      'Overwrite selected attendance?';

  @override
  String get teacherAttendanceOverwriteMessage =>
      'Marked statuses will change to Present. Changes are only recorded when you tap Save.';

  @override
  String get teacherAttendanceMarkAll => 'Mark all';

  @override
  String teacherAttendanceNoteTitle(String name) {
    return 'Note · $name';
  }

  @override
  String get teacherAttendanceNoteLabel => 'Attendance note';

  @override
  String get teacherAttendanceApply => 'Apply';

  @override
  String get teacherAttendanceSelectStatusFirst =>
      'Select a status before adding a note.';

  @override
  String teacherAttendanceSummary(int students, int marked) {
    return '$students students · $marked with status';
  }

  @override
  String get teacherAttendanceUnsavedSuffix => ' · Unsaved';

  @override
  String get teacherAttendanceSearch => 'Search students';

  @override
  String get teacherAttendanceMarkAllPresent => 'Mark all present';

  @override
  String teacherAttendanceSaveUncertain(String error) {
    return 'Couldn\'t confirm the save. Your edits are kept.\n$error';
  }

  @override
  String get teacherAttendanceNoStudents => 'This class has no students yet.';

  @override
  String get teacherStudentFallback => 'Student';

  @override
  String get teacherAttendanceAddNote => 'Add note';

  @override
  String get teacherAttendanceNotMarked => 'Not marked';

  @override
  String get teacherAttendanceSave => 'Save attendance';

  @override
  String get parentLearningTitle => 'Your child\'s learning';

  @override
  String parentLearningNewInsights(int count) {
    return '$count new comments this week';
  }

  @override
  String get parentLearningNoPendingHomework => 'No homework to submit';

  @override
  String parentLearningOverdueSoon(int count) {
    return '$count nearly overdue';
  }

  @override
  String get parentLearningNoCourseProgress => 'No course progress yet';

  @override
  String get parentLearningNoSuggestedTopic => 'No new suggested topics';

  @override
  String get parentProgressTitle => 'Learning progress';

  @override
  String get parentProgressNoCourses => 'No courses yet';

  @override
  String parentProgressNoCoursesBody(String name) {
    return '$name isn\'t tracking any courses yet.';
  }

  @override
  String get parentRecommendedSkillSubtitle =>
      'Based on learning skill analysis';

  @override
  String get parentHomeworkNoOverdue => 'No overdue homework';

  @override
  String parentHomeworkAllClearBody(String name) {
    return '$name is finishing homework on time. Great job!';
  }

  @override
  String parentClassQuizScore(String score) {
    return 'Quiz score: $score';
  }

  @override
  String get parentClassHasRecording => 'Replay video available';

  @override
  String get teacherContestStatusDraft => 'Draft';

  @override
  String get teacherContestStatusPendingReview => 'Under review';

  @override
  String get teacherContestStatusPublished => 'Published';

  @override
  String get teacherContestStatusRejected => 'Needs changes';

  @override
  String get teacherContestStatusCancelled => 'Cancelled';

  @override
  String get teacherAdvancedTitle => 'Teaching tools';

  @override
  String get teacherAdvancedIntro =>
      'Choose tools for your sessions and content.';

  @override
  String get teacherAdvancedIntroClass =>
      'Tools for the class you\'re viewing.';

  @override
  String get teacherAdvancedTeachingSection => 'Teaching and communication';

  @override
  String get teacherAdvancedLiveTitle => 'Online classroom';

  @override
  String get teacherAdvancedLiveSubtitle => 'Live schedule and classrooms';

  @override
  String get teacherAdvancedMessagesTitle => 'Messages';

  @override
  String get teacherAdvancedMessagesSubtitle => 'Chat with students';

  @override
  String get teacherAdvancedDiscussionsTitle => 'Discussions & Q&A';

  @override
  String get teacherAdvancedDiscussionsSubtitle =>
      'Questions and learning discussions';

  @override
  String get teacherAdvancedMaterialsSection => 'Personal materials';

  @override
  String get teacherAdvancedVideoTitle => 'Lecture videos';

  @override
  String get teacherAdvancedVideoSubtitle =>
      'Upload videos and resume unfinished sessions';

  @override
  String get teacherAdvancedContestsTitle => 'My contests';

  @override
  String get teacherAdvancedContestsSubtitle =>
      'Create contests from question sets and submit for review';

  @override
  String get teacherContestsCreate => 'Create contest';

  @override
  String get teacherContestsEmpty =>
      'No contests yet. Create one from your question sets.';

  @override
  String teacherContestsSubtitle(String status, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$status · $_temp0';
  }

  @override
  String get teacherPrevious => 'Previous';

  @override
  String get teacherNext => 'Next';

  @override
  String teacherPage(String page) {
    return 'Page $page';
  }

  @override
  String get teacherMessagesNew => 'New message';

  @override
  String get teacherMessagesEmptyTitle => 'Start a conversation';

  @override
  String get teacherMessagesEmptyMessage =>
      'Choose a student in a class or course to discuss lessons.';

  @override
  String get teacherMessagesChooseStudent => 'Choose student';

  @override
  String get teacherMessagesConversation => 'Conversation';

  @override
  String get teacherMessagesNoMessages => 'No messages yet';

  @override
  String get teacherContestDeleteTitle => 'Delete draft?';

  @override
  String get teacherContestSubmitTitle => 'Submit contest for review?';

  @override
  String get teacherContestDeleteMessage => 'This contest will be deleted.';

  @override
  String get teacherContestSubmitMessage =>
      'After submitting, the content will be locked during review.';

  @override
  String get teacherContestDetailTitle => 'Contest details';

  @override
  String teacherContestQuestionsDuration(String questions, String minutes) {
    return '$questions questions · $minutes minutes';
  }

  @override
  String teacherContestStart(String time) {
    return 'Start: $time';
  }

  @override
  String teacherContestEnd(String time) {
    return 'End: $time';
  }

  @override
  String teacherContestRejectReason(String reason) {
    return 'Changes needed: $reason';
  }

  @override
  String get teacherContestSubmit => 'Submit for review';

  @override
  String get teacherContestDeleteDraft => 'Delete draft';

  @override
  String get teacherContestParticipants => 'Participants';

  @override
  String get teacherContestNoParticipants => 'No participants yet.';

  @override
  String get teacherContestNoScore => 'No score yet';

  @override
  String teacherContestScore(String score) {
    return '$score points';
  }

  @override
  String get teacherContestEditorTimeInvalid =>
      'Choose a question set and a time window long enough for the duration.';

  @override
  String get teacherContestEditTitle => 'Edit contest';

  @override
  String get teacherContestNameLabel => 'Contest name';

  @override
  String get teacherMinTwoChars => 'Enter at least 2 characters';

  @override
  String get teacherContestDescriptionLabel => 'Description';

  @override
  String get teacherContestQuizLabel => 'Your question set';

  @override
  String teacherContestQuizOption(String title, String count) {
    return '$title ($count questions)';
  }

  @override
  String get teacherContestDurationLabel => 'Duration (minutes)';

  @override
  String get teacherContestDurationRange => '1 to 600 minutes';

  @override
  String get teacherContestCapacityLabel => 'Max participants (0: unlimited)';

  @override
  String get teacherContestCapacityRange => '0 to 100,000';

  @override
  String get teacherContestPublic => 'Show publicly';

  @override
  String get teacherContestSaveDraft => 'Save draft';

  @override
  String get studentQuizResultReviewLoadFailed =>
      'Unable to load attempt details';

  @override
  String get studentQuizResultReviewError =>
      'An error occurred while loading the attempt';

  @override
  String get studentQuizResultShareSnack =>
      'Academic transcript snapshot created for sharing!';

  @override
  String get studentQuizResultTitle => 'Quiz result';

  @override
  String get studentQuizResultShareTooltip => 'Share achievement';

  @override
  String get studentQuizResultAnalysisLabel => 'DETAILED ATTEMPT ANALYSIS';

  @override
  String get studentQuizResultRetake => 'Retake quiz';

  @override
  String get studentQuizResultBackToLesson => 'Back to lesson';

  @override
  String get studentQuizResultEmptyCorrect => 'No correct answers';

  @override
  String get studentQuizResultEmptyWrong =>
      'Great! You didn\'t get any question wrong 🎉';

  @override
  String get studentQuizResultEmptyAll => 'No questions in the list';

  @override
  String get studentExerciseAllDone => 'Excellent! All done';

  @override
  String get studentExerciseProgress => 'Exercise progress';

  @override
  String studentExerciseListTitle(int count) {
    return 'Exercises ($count)';
  }

  @override
  String get studentExercisePassHint => 'Minimum 70% to pass';

  @override
  String studentExerciseIndexLabel(String index) {
    return 'EX $index';
  }

  @override
  String get studentQuizNotAttempted => 'Not attempted';

  @override
  String get studentCourseIntroTitle => 'Course introduction';

  @override
  String get studentCourseIntroFallback =>
      'This course helps you master essential knowledge and skills.';

  @override
  String get studentCourseStatLessons => 'Lessons';

  @override
  String get studentCourseStatLevel => 'Level';

  @override
  String get studentCourseStatCertificateYes => 'Yes';

  @override
  String get studentCourseObjectivesTitle => 'What you\'ll learn';

  @override
  String get studentCourseContentTitle => 'Course content';

  @override
  String get studentCourseCompletedBadge => 'EXCELLENTLY COMPLETED';

  @override
  String get studentCourseCertificateTitle => 'Course completion certificate';

  @override
  String get studentCourseCertificateDesc =>
      'You\'ve completed every lesson and are eligible for the completion certificate.';

  @override
  String studentCourseContentSummary(int lessons, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections sections',
      one: '1 section',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons lessons',
      one: '1 lesson',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String get studentCourseCollapseAll => 'Collapse all';

  @override
  String get studentCourseDone => 'Completed';

  @override
  String studentLessonsProgressShort(int done, int total) {
    return '$done/$total lessons';
  }

  @override
  String studentCourseCategoryInstructor(String category, String instructor) {
    return '$category • $instructor';
  }

  @override
  String studentSectionTitle(int index, String title) {
    return 'Section $index: $title';
  }

  @override
  String studentSectionSummary(int lessons, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons lessons',
      one: '1 lesson',
    );
    return '$_temp0 • $minutes min';
  }

  @override
  String studentLessonIndexedTitle(int index, String title) {
    return 'Lesson $index. $title';
  }

  @override
  String studentLessonSubContents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sub-lessons',
      one: '1 sub-lesson',
    );
    return '$_temp0';
  }

  @override
  String studentMinutes(int count) {
    return '$count min';
  }

  @override
  String studentSessionNumber(int number) {
    return 'Session $number';
  }

  @override
  String get studentLessonItemCurrent => 'Studying';

  @override
  String get studentQuizReviewCorrect => 'Correct';

  @override
  String get studentQuizReviewIncorrect => 'Incorrect';

  @override
  String studentQuizQuestionIndex(int index) {
    return 'Question $index';
  }

  @override
  String get studentQuizMultiSelectTag => 'Multi-select';

  @override
  String get studentQuizMultiSelectNote =>
      '• Question with more than one correct answer';

  @override
  String get studentQuizReviewYouChoseCorrect => 'You chose correctly';

  @override
  String get studentQuizReviewCorrectNotChosen => 'Correct answer (Not chosen)';

  @override
  String get studentQuizReviewCorrectAnswer => 'Correct answer';

  @override
  String get studentQuizReviewYouChose => '(Your choice)';

  @override
  String get studentQuizReviewExplanation => 'Explanation';

  @override
  String get studentQuizStampMastery => '★ CERTIFIED EXCELLENT ★';

  @override
  String get studentQuizStampPassed => '✓ MEETS THE STANDARD';

  @override
  String get studentQuizStampNeedsWork => '⚑ NEEDS MORE STUDY';

  @override
  String get studentQuizFeedbackPerfectTitle =>
      'A perfect 100%! Flawless mastery';

  @override
  String get studentQuizFeedbackPerfectDesc =>
      'You\'ve fully mastered all the in-depth knowledge of this module.';

  @override
  String get studentQuizFeedbackExcellentTitle =>
      'Excellent! Very solid knowledge';

  @override
  String get studentQuizFeedbackExcellentDesc =>
      'You show outstanding academic thinking and are ready for the next lesson.';

  @override
  String get studentQuizFeedbackPassedTitle =>
      'Congratulations, you passed! 👏';

  @override
  String get studentQuizFeedbackPassedDesc =>
      'You\'ve met the academic standard for this lesson\'s fundamentals.';

  @override
  String get studentQuizFeedbackAlmostTitle => 'Just a little more effort!';

  @override
  String get studentQuizFeedbackAlmostDesc =>
      'You\'re just short of 70%. Review the wrong answers and try again.';

  @override
  String get studentQuizFeedbackFailedTitle => 'Below the academic requirement';

  @override
  String get studentQuizFeedbackFailedDesc =>
      'Take a few minutes to review the lecture before retaking.';

  @override
  String studentQuizPassRate(int percent) {
    return 'Pass rate: $percent%';
  }

  @override
  String studentQuizBenchmarkLabel(int percent) {
    return 'Passing (≥$percent%)';
  }

  @override
  String studentQuizBenchmarkAbove(int percent) {
    return '+$percent% above standard';
  }

  @override
  String studentQuizBenchmarkBelow(int percent) {
    return '$percent% short';
  }

  @override
  String get studentQuizNextUnlocked => 'NEXT LESSON UNLOCKED';

  @override
  String get studentQuizNextUnlockedDesc =>
      'Ready to move on to the next lesson in your path';

  @override
  String get studentQuizNextLocked => 'NEXT LESSON LOCKED (NEED ≥ 70%)';

  @override
  String studentQuizNextLockedDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retakes',
      one: '1 retake',
    );
    return 'You have $_temp0 left • Review the lecture and try again to unlock';
  }

  @override
  String studentQuizProgressLabel(int answered, int total) {
    return 'PROGRESS: $answered/$total QUESTIONS';
  }

  @override
  String get studentQuizPaletteButton => 'Grid';

  @override
  String studentQuizPaletteTitle(int answered, int total) {
    return 'QUESTION GRID ($answered/$total)';
  }

  @override
  String get studentQuizLegendCurrent => 'Current';

  @override
  String get studentQuizLegendAnswered => 'Answered';

  @override
  String studentQuizLegendFlagged(int count) {
    return 'Flagged ($count)';
  }

  @override
  String studentQuizSubmitWithUnanswered(int count) {
    return 'Submit ($count unanswered)';
  }

  @override
  String get studentQuizSubmitQuizNow => 'Submit quiz now';

  @override
  String get studentQuizOutOfAttempts => 'Out of attempts';

  @override
  String get studentQuizCannotLoad => 'Unable to load quiz';

  @override
  String get studentQuizAttemptLimitNote =>
      'Each quiz is limited to 5 attempts';

  @override
  String get studentQuizFilterTotal => 'Total';

  @override
  String get studentQuizFilterCorrect => 'Correct';

  @override
  String get studentQuizFilterWrong => 'Wrong';

  @override
  String studentQuizQuestionOf(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String get studentQuizMultiSelectBadge => 'Multiple answers';

  @override
  String get studentQuizFlagged => 'Flagged';

  @override
  String get studentQuizMarkReview => 'Review';

  @override
  String get studentQuizMultiSelectHint =>
      'You can choose more than one correct answer';

  @override
  String get studentQuizPaceDefault => '~20s/question';

  @override
  String studentQuizPacePerQuestion(int seconds) {
    return '${seconds}s/question';
  }

  @override
  String get studentQuizPaceOk => 'Steady pace';

  @override
  String get studentQuizPaceFast => 'Fast pace';

  @override
  String get studentQuizPaceStandard => 'Standard pace';

  @override
  String get studentQuizPaceCareful => 'Careful';

  @override
  String get studentQuizMetricTime => 'TIME';

  @override
  String studentQuizMetricTimeLimit(int minutes) {
    return '${minutes}m max';
  }

  @override
  String get studentQuizMetricSpeed => 'SPEED';

  @override
  String get studentQuizMetricAccuracy => 'ACCURACY';

  @override
  String studentQuizMetricCorrectPercent(int percent) {
    return '$percent% correct';
  }

  @override
  String get studentQuizMetricReward => 'REWARD';

  @override
  String studentQuizMetricStreak(int days) {
    return '🔥 $days-day streak';
  }

  @override
  String get studentQuizScoreLabel => 'Score';

  @override
  String get studentCourseTabContent => 'Course content';

  @override
  String get teacherContactTitle => 'Message a student';

  @override
  String get teacherContactByClass => 'By class';

  @override
  String get teacherContactByCourse => 'Personal courses';

  @override
  String get teacherContactClassLabel => 'Choose a class you teach';

  @override
  String get teacherContactChooseClass => 'Choose a class to find students.';

  @override
  String get teacherContactEmpty => 'No students to contact yet.';

  @override
  String get teacherConversationOffline =>
      'Not connected live. You can reload messages.';

  @override
  String get teacherConversationBlocked =>
      'This conversation is blocked. Messages can\'t be sent.';

  @override
  String get teacherConversationAttachment => '[Attachment]';

  @override
  String get teacherConversationNewer => 'Newer';

  @override
  String get teacherConversationOlder => 'Older';

  @override
  String get teacherConversationHint => 'Write a message…';

  @override
  String get teacherSend => 'Send';

  @override
  String parentInsightsStreakDays(int days) {
    return '$days-day streak';
  }

  @override
  String get parentChildNoName => 'No name yet';

  @override
  String get parentChildLinkMore => 'Link another child profile';

  @override
  String get parentChildrenEmptyTitle => 'No child profiles yet';

  @override
  String get parentChildrenEmptyBody =>
      'Link a child profile to track learning progress';

  @override
  String get teacherDiscussionCreateTitle => 'Create discussion';

  @override
  String get teacherDiscussionTitleLabel => 'Title';

  @override
  String get teacherDiscussionContentLabel => 'Content';

  @override
  String get teacherDiscussionInvalid =>
      'Enter a title of at least 3 characters and some content.';

  @override
  String get teacherDiscussionPosting => 'Posting…';

  @override
  String get teacherDiscussionPost => 'Post';

  @override
  String get teacherDiscussionAsk => 'Ask a question';

  @override
  String get teacherDiscussionEmptyTitle => 'Discuss lessons together';

  @override
  String get teacherDiscussionEmptyMessage =>
      'Ask questions and share learning tips with the community.';

  @override
  String teacherDiscussionReplies(String author, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
    );
    return '$author · $_temp0';
  }

  @override
  String get teacherDiscussionDetailTitle => 'Discussion details';

  @override
  String get teacherDiscussionRepliesSection => 'Replies';

  @override
  String get teacherDiscussionReplyLabel => 'Write a reply';

  @override
  String get teacherDiscussionSendReply => 'Send reply';

  @override
  String get teacherVideoTitle => 'Upload lecture video';

  @override
  String get teacherVideoIntro =>
      'Videos belong to personal courses. Interrupted sessions can be resumed with the exact original file.';

  @override
  String get teacherVideoCourseLabel => 'Course';

  @override
  String get teacherVideoPick => 'Choose video';

  @override
  String teacherVideoProgress(String percent) {
    return '$percent% uploaded';
  }

  @override
  String get teacherVideoReady => 'The video is ready.';

  @override
  String get teacherVideoFailed =>
      'Video processing failed. You can request reprocessing.';

  @override
  String get teacherVideoProcessing =>
      'Upload complete; the server is processing it. It can only be played once processing finishes.';

  @override
  String get teacherVideoCheckStatus => 'Check processing';

  @override
  String get teacherVideoUseThis => 'Use this video';

  @override
  String get teacherVideoReprocess => 'Request reprocessing';

  @override
  String get teacherVideoResume => 'Resume upload';

  @override
  String get teacherVideoStart => 'Start upload';

  @override
  String get teacherVideoPause => 'Pause';

  @override
  String get teacherVideoCancelSession => 'Cancel upload session';

  @override
  String get teacherVideoIncomplete => 'Incomplete upload sessions';

  @override
  String get teacherVideoNoIncomplete => 'No unfinished upload sessions.';

  @override
  String get teacherLiveCreateTitle => 'Create classroom';

  @override
  String get teacherLiveSessionNameLabel => 'Session name';

  @override
  String get teacherLiveClassLabel => 'Class';

  @override
  String get teacherLiveCreateNote =>
      'The room is created in waiting status. It only starts when you\'re ready.';

  @override
  String get teacherLiveCreateInvalid =>
      'Enter a name of at least 3 characters and choose a class.';

  @override
  String get teacherLiveCreating => 'Creating…';

  @override
  String get teacherLiveCreateRoom => 'Create room';

  @override
  String get teacherLiveEmptyTitle => 'No online sessions on this page';

  @override
  String get teacherLiveEmptyMessage =>
      'Create a room for your class or view the other pages.';

  @override
  String get teacherLiveStatusLive => 'In progress';

  @override
  String get teacherLiveStatusEnded => 'Ended';

  @override
  String get teacherLiveStatusOverdue => 'Not started · Overdue';

  @override
  String get teacherLiveStatusScheduled => 'Not started';

  @override
  String get teacherLiveStatusUpdating => 'Updating status';

  @override
  String get teacherLiveEndTitle => 'End session?';

  @override
  String get teacherLiveDeleteTitle => 'Delete classroom?';

  @override
  String get teacherLiveEndMessage => 'All participants will leave the room.';

  @override
  String get teacherLiveDeleteMessage =>
      'The classroom that hasn\'t started will be deleted.';

  @override
  String get teacherLiveJoinMissing => 'Classroom details weren\'t received.';

  @override
  String get teacherLiveSessionTitle => 'Online session';

  @override
  String teacherLiveScheduledAt(String time) {
    return 'Scheduled: $time';
  }

  @override
  String get teacherLiveJoin => 'Enter classroom';

  @override
  String get teacherLiveStart => 'Start session';

  @override
  String get teacherLiveDeleteUnstarted => 'Delete unstarted room';

  @override
  String get teacherLiveEnd => 'End session';

  @override
  String get teacherLiveEnded => 'The session has ended.';

  @override
  String teacherLiveDeviceFailed(String error) {
    return 'Couldn\'t turn on the device. Check camera/microphone permissions. $error';
  }

  @override
  String get teacherLiveRoomTitle => 'Classroom';

  @override
  String get teacherLiveTabVideo => 'Video';

  @override
  String get teacherLiveTabChat => 'Chat';

  @override
  String get teacherLiveTabWhiteboard => 'Whiteboard';

  @override
  String get teacherLiveReconnectingKeepOpen =>
      'Reconnecting. Please keep the screen open.';

  @override
  String get teacherLiveConnecting => 'Connecting…';

  @override
  String get teacherLiveMediaOffNote =>
      'Camera and microphone are off by default. Turn them on after joining.';

  @override
  String get teacherLiveReconnecting => 'Reconnecting…';

  @override
  String get teacherLiveConnect => 'Connect to classroom';

  @override
  String get teacherLiveNoVideo => 'No video yet. Turn on the camera to start.';

  @override
  String get teacherLiveMicOff => 'Turn off microphone';

  @override
  String get teacherLiveMicOn => 'Turn on microphone';

  @override
  String get teacherLiveCameraOff => 'Turn off camera';

  @override
  String get teacherLiveCameraOn => 'Turn on camera';

  @override
  String get teacherLiveMembers => 'Members';

  @override
  String get teacherLiveLeave => 'Leave room';

  @override
  String get teacherLiveKickConfirm => 'Ask this person to leave the room?';

  @override
  String get teacherLiveMuteConfirm => 'Mute this person?';

  @override
  String get teacherLiveParticipantsTitle => 'Participants';

  @override
  String get teacherLiveKick => 'Ask to leave';

  @override
  String get teacherLiveChatEmpty => 'No messages in this session yet.';

  @override
  String get teacherLiveUnpin => 'Unpin';

  @override
  String get teacherLivePin => 'Pin';

  @override
  String get teacherLiveDeleteMessage2 => 'Delete message';

  @override
  String get teacherLiveChatHint => 'Message the class…';

  @override
  String get teacherBoardConflict =>
      'The board was changed by someone else. Reload before drawing again.';

  @override
  String get teacherBoardLocked => 'Student drawing is locked.';

  @override
  String get teacherBoardUnlocked => 'Student drawing is unlocked.';

  @override
  String get teacherBoardSave => 'Save board';

  @override
  String get teacherBoardLock => 'Lock student drawing';

  @override
  String get teacherBoardUnlock => 'Allow drawing';

  @override
  String get teacherBoardUnsaved => 'There are unsaved strokes.';

  @override
  String get teacherBoardNote =>
      'Freehand strokes are shown in the app. Other content types are kept when saving.';

  @override
  String get parentLoadErrorTimeout =>
      'Connection timed out. Please check your network and try again.';

  @override
  String get parentLoadErrorGeneric =>
      'Something went wrong. Please try again.';

  @override
  String get parentLoadErrorNetwork =>
      'Unable to connect to the server. Please check your network.';

  @override
  String get parentLoadErrorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get parentLoadErrorHomeUnknown => 'Unable to load data right now.';

  @override
  String get parentLoadErrorScheduleUnknown =>
      'Unable to load the schedule. Please tap \"Try again\".';

  @override
  String parentManageChildrenError(String error) {
    return 'Error: $error';
  }

  @override
  String studentNotifMinutesAgo(int count) {
    return '$count min';
  }

  @override
  String studentNotifHoursAgo(int count) {
    return '$count h';
  }

  @override
  String studentNotifDaysAgo(int count) {
    return '$count d';
  }

  @override
  String get studentNotifMarkAllRead => 'Mark all read';

  @override
  String get studentNotifEarlier => 'Earlier';

  @override
  String get studentNotifEmptyTitle => 'No notifications';

  @override
  String get studentNotifEmptySubtitle =>
      'You\'ll be notified when there are new updates on courses, assignments or events.';

  @override
  String get studentNotifLoadError => 'Unable to load notifications';

  @override
  String get studentFamilyTitle => 'Family link';

  @override
  String get studentFamilyRequestsTitle => 'Link requests';

  @override
  String get studentFamilyLinkedParentsTitle => 'Linked parents';

  @override
  String get studentFamilyNoLinkedParents =>
      'No parents are linked with you yet.';

  @override
  String get studentFamilyEmptyTitle => 'No links yet';

  @override
  String get studentFamilyEmptySubtitle =>
      'Parents can send a link request from their app to follow your learning progress.';

  @override
  String get studentFamilyUnlinkConfirmTitle => 'Unlink?';

  @override
  String studentFamilyUnlinkConfirmMessage(String name) {
    return 'Are you sure you want to unlink from $name? The parent will no longer be able to follow your learning progress.';
  }

  @override
  String get studentSearchTrendingTitle => 'Trending searches';

  @override
  String get studentTopBarMenuTooltip => 'Menu';

  @override
  String get studentAchievementFilterLabel => 'Filter';

  @override
  String studentExerciseTimeLimitShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String studentExercisePointsShort(int points) {
    return '$points pts';
  }

  @override
  String parentScheduleTopicFallback(String subject) {
    return 'Topic: $subject';
  }

  @override
  String get teacherScheduleMonday => 'Monday';

  @override
  String get teacherScheduleTuesday => 'Tuesday';

  @override
  String get teacherScheduleWednesday => 'Wednesday';

  @override
  String get teacherScheduleThursday => 'Thursday';

  @override
  String get teacherScheduleFriday => 'Friday';

  @override
  String get teacherScheduleSaturday => 'Saturday';

  @override
  String get studentPublicProfileWeeklyMinutes => 'Study minutes, last 7 days';

  @override
  String studentPublicProfileWeeklyMinutesTotal(int minutes) {
    return '$minutes min total';
  }

  @override
  String studentPublicProfileWeeklyMinutesBar(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String get studentPublicProfileToday => 'Today';

  @override
  String studentPublicProfileLevelValue(int level, int progress) {
    return '$level ($progress%)';
  }

  @override
  String studentContestLeaderboardOpenProfile(String name) {
    return 'View $name\'s profile';
  }

  @override
  String get studentMsgAttach => 'Attach';

  @override
  String get studentMsgAttachImage => 'Photo';

  @override
  String get studentMsgAttachFile => 'File';

  @override
  String studentMsgAttachRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get studentMsgAttachUploading => 'Uploading…';

  @override
  String get studentMsgAttachTooLarge => 'The file is larger than 4 MB.';

  @override
  String get studentMsgAttachTypeNotAllowed =>
      'Unsupported file type. You can send images, PDF, Word, Excel, PowerPoint, ZIP or TXT.';

  @override
  String get studentMsgAttachUnreadable => 'Could not read the selected file.';

  @override
  String get studentMsgAttachGone =>
      'The attachment is no longer available. Please choose it again.';

  @override
  String get studentMsgAttachUsed =>
      'This file was already sent. Please choose it again.';

  @override
  String get studentMsgAttachTooMany =>
      'You can send up to 10 files per message.';

  @override
  String get studentMsgAttachUnavailable =>
      'Attachments are temporarily unavailable.';

  @override
  String get studentMsgAttachOpenFailed =>
      'Could not open the file. Please try again.';

  @override
  String get studentMsgPreviewImage => '[Photo]';

  @override
  String get studentMsgPreviewFile => '[File]';

  @override
  String get studentLiveErrorCancelled => 'This class has been cancelled.';

  @override
  String get studentQuizLockedByContest =>
      'This quiz is being used in a contest. Please take it from the Contests section.';

  @override
  String get courseDeliverySelfPaced => 'Self-paced';

  @override
  String get courseDeliveryCohort => 'Class-based';

  @override
  String get courseNoOpenClassHeadline => 'No open class yet';

  @override
  String get courseNoOpenClassSubtitle =>
      'This class-based course has no class with open seats yet.';

  @override
  String get courseEnrollNoOpenClass =>
      'This course has no open class yet. Turn on \"Notify me when a class opens\" to get notified.';

  @override
  String get courseIntakeNotifyTitle => 'Notify me when a class opens';

  @override
  String get courseIntakeSubscribed =>
      'You will be notified when a class opens';

  @override
  String get courseIntakeUnsubscribed =>
      'Class opening notifications turned off';

  @override
  String get courseIntakeHasOpenClass =>
      'A class is now open, you can enroll now';

  @override
  String get courseIntakeAlreadyEnrolled =>
      'You are already enrolled in this course';

  @override
  String get courseIntakeNotCohort => 'This course is not class-based';

  @override
  String get courseIntakeCourseUnavailable =>
      'This course is no longer available';

  @override
  String get courseIntakeUpdateFailed =>
      'Couldn\'t update class opening notifications, please try again';

  @override
  String get courseIntakeLoadFailed =>
      'Couldn\'t load class opening notification status';

  @override
  String get certificatePdfPreparing =>
      'The certificate PDF is being prepared, please try again in a few minutes';

  @override
  String get certificatePdfLoadFailed =>
      'Couldn\'t get the certificate file, please try again';

  @override
  String get studentGroupCancelRequest => 'Cancel request';

  @override
  String get studentGroupCancelRequestTitle => 'Cancel join request?';

  @override
  String studentGroupCancelRequestMessage(String name) {
    return 'Your request to join \"$name\" will be withdrawn. You can send a new one later.';
  }

  @override
  String get studentGroupRequestCancelledToast => 'Join request cancelled';

  @override
  String get studentGroupErrorRequestNotFound =>
      'This join request no longer exists.';

  @override
  String get studentGroupErrorMemberNotBanned => 'This person is not banned.';

  @override
  String get studentReviewOwnCourse => 'You cannot review your own course.';

  @override
  String get studentReviewNeedEnrollment =>
      'You need to enroll in this course to review it.';

  @override
  String get studentSearchLoadMore => 'Load more results';

  @override
  String get studentSearchKeywordInvalid =>
      'Keywords must be 1 to 100 characters.';

  @override
  String get studentSearchPartialFailed => 'Some results could not be loaded.';

  @override
  String studentSearchInCourse(String course) {
    return 'In $course';
  }

  @override
  String get studentInstructorReviewsEmpty =>
      'This instructor has no reviews yet.';

  @override
  String get studentInstructorReviewsLoadFailed => 'Could not load reviews.';

  @override
  String get studentInstructorReviewsLoadMore => 'Show more reviews';

  @override
  String studentInstructorReviewCourse(String course) {
    return 'Course: $course';
  }

  @override
  String get studentDiscussionYouUpvoted => 'You upvoted';

  @override
  String get studentDiscussionYouDownvoted => 'You downvoted';

  @override
  String get studentExploreNoRating => 'No ratings yet';

  @override
  String studentSearchSeeAllLessons(int count) {
    return 'See all $count lessons';
  }

  @override
  String studentSearchSeeAllQuizzes(int count) {
    return 'See all $count quizzes';
  }

  @override
  String studentSearchQuizInLesson(String course) {
    return 'Opens the lesson containing it · $course';
  }

  @override
  String get settingsNotifCourseUpdates => 'Course updates and new lessons';

  @override
  String get settingsNotifQuizReminders => 'Quiz reminders';

  @override
  String get settingsNotifPromotions => 'Promotions';

  @override
  String get settingsNotifAchievements =>
      'Achievements, certificates and points';

  @override
  String get settingsNotifStreakReminders => 'Streak reminders';

  @override
  String get settingsNotifNote =>
      'Turning an item off stops instant alerts for it, but those notifications still appear in your notification list. Account, payment, security and schedule reminder notifications are always sent.';

  @override
  String get settingsNotifSaveFailed =>
      'Couldn\'t save notification settings. The previous value was restored.';

  @override
  String settingsNotifLoadFailed(String reason) {
    return 'Couldn\'t load notification settings. $reason';
  }

  @override
  String get studentLiveRecordingsTitle => 'Class recordings';

  @override
  String get studentLiveRecordingsEmpty => 'No recordings yet';

  @override
  String get studentLiveRecordingsLoadFailed => 'Couldn\'t load recordings.';

  @override
  String get studentLiveRecordingProcessing => 'Recording is processing';

  @override
  String get studentLiveRecordingFailed => 'Recording failed';

  @override
  String get studentLiveRecordingUnavailable =>
      'This recording can\'t be played right now.';

  @override
  String studentLiveRecordingItem(String time) {
    return 'Recording $time';
  }

  @override
  String get splashTagline => 'Elevating education';

  @override
  String get onboardingAiEngine => 'AI Engine';

  @override
  String get onboardingAiEngineActive => 'Active';

  @override
  String get onboardingMentorsLabel => 'Expert mentors';

  @override
  String get onboardingLearnersLabel => 'Active learners';

  @override
  String get authSelectRoleListSubtitle => 'How will you use ForteX?';

  @override
  String get drawerGroupStudy => 'Learning';

  @override
  String get drawerGroupCommunity => 'Community';

  @override
  String get drawerGroupCompete => 'Compete';

  @override
  String get drawerGroupWallet => 'Wallet';

  @override
  String get drawerGroupOther => 'More';

  @override
  String studentHeaderNotificationsUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get studentLearningStatInProgress => 'in progress';

  @override
  String get studentLearningStatCompleted => 'completed';

  @override
  String get studentLearningStatLessonsDone => 'lessons done';

  @override
  String get studentLearningShortcutExplore => 'Explore';

  @override
  String get studentLearningShortcutSearch => 'Find courses';

  @override
  String get studentAllCoursesStatAvgProgress => 'Avg. progress';

  @override
  String get studentBookmarkSwipeHint => 'Swipe left to remove';

  @override
  String studentHomeGreetingTitle(String name) {
    return 'Keep learning, $name!';
  }

  @override
  String studentHomeNextSessionEyebrow(String time) {
    return 'Next session · $time';
  }

  @override
  String get studentHomeSessionDetails => 'View session details';

  @override
  String get studentHomeDueSoonTitle => 'Due soon';

  @override
  String get studentGradesViewClass => 'View class';

  @override
  String get studentScheduleStripMonth => 'Month';

  @override
  String get studentScheduleStripEventDays => 'days with classes';

  @override
  String get studentScheduleStripDayActivities => 'activities that day';

  @override
  String studentPortfolioHideSection(String section) {
    return 'Hide $section';
  }

  @override
  String studentPortfolioShowSection(String section) {
    return 'Show $section';
  }

  @override
  String studentPortfolioRemoveItem(String name) {
    return 'Remove $name';
  }

  @override
  String get studentGroupRoleLabel => 'Role';

  @override
  String get studentAchievementCompeteWalletTitle => 'Compete & Wallet';

  @override
  String get studentAchievementShortcutCoins => 'Coins';

  @override
  String get studentAchievementShortcutVouchers => 'Vouchers';

  @override
  String get studentLeaderboardRankShort => 'Rank';

  @override
  String get accountCommunityFriendsHint => 'Friends and friend requests';

  @override
  String get accountCommunityGroupsHint => 'Study groups with friends';

  @override
  String get accountCommunityForumHint => 'Q&A and discussions';

  @override
  String get accountCommunityCertHint => 'Check a certificate number';

  @override
  String get studentCourseBuyOnWeb => 'Buy on the web';

  @override
  String get studentAttendanceByClass => 'By class';

  @override
  String get studentAttendanceRecent => 'Recent sessions';

  @override
  String studentAttendanceClassCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get studentGradesLatest => 'Latest';

  @override
  String get studentViewPublicProfile => 'View public profile';

  @override
  String get studentViewPublicProfileHint => 'See what others see';

  @override
  String studentPublicProfileStatLevel(int level) {
    return 'Level $level';
  }

  @override
  String studentPublicProfileStatPoints(String points) {
    return '$points points';
  }

  @override
  String studentPublicProfileStatStreak(int days) {
    return '$days-day streak';
  }

  @override
  String studentPublicProfileStatCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String studentPublicProfileLevelNext(int progress, int next) {
    return '$progress% to level $next';
  }

  @override
  String get studentPublicProfileTabAchievements => 'Achievements';

  @override
  String get studentPublicProfileTabCourses => 'Courses';

  @override
  String get studentPublicProfileTabActivity => 'Activity';

  @override
  String get studentPublicProfileDailyActivity => 'Daily activity';

  @override
  String get parentNavAccount => 'Account';

  @override
  String get parentChildBarHint => 'Change child';

  @override
  String get parentChildPickerTitle => 'Viewing';

  @override
  String parentChildAll(int count) {
    return 'All $count children';
  }

  @override
  String get parentChildAllHomeOnly => 'Home only';

  @override
  String get parentDrawerGroupTrack => 'Your child';

  @override
  String get parentDrawerGroupContact => 'Contact';

  @override
  String get parentDrawerGroupTuition => 'Tuition';

  @override
  String get parentDrawerAttendance => 'Attendance';

  @override
  String get parentDrawerAbsence => 'Request absence';

  @override
  String get parentDrawerInsights => 'Insights & feedback';

  @override
  String get parentDrawerTeachers => 'Your child\'s teachers';

  @override
  String get parentDrawerOrders => 'Orders & tuition';

  @override
  String get parentDrawerPaymentHistory => 'Transaction history';

  @override
  String get settingsLinkChildren => 'Link children';

  @override
  String get parentPaySectionPending => 'Awaiting payment';

  @override
  String get parentPaySectionRecent => 'Recent orders';

  @override
  String get parentPayHistory => 'History';

  @override
  String get parentPayFilterPending => 'Pending';

  @override
  String parentPayCreatedBy(String name, String date) {
    return 'Created by $name · $date';
  }

  @override
  String parentPayOrderedByChild(String date) {
    return 'Ordered by child · $date';
  }

  @override
  String get parentPaySegmentPending => 'To pay';

  @override
  String get parentPaySegmentDone => 'Done';

  @override
  String get parentPayOnBehalf => 'Pay for child';

  @override
  String get parentPayHoldToday => 'Held until today';

  @override
  String parentPayHoldUntil(String time) {
    return 'Held until $time';
  }

  @override
  String get parentPayReconciling => 'Reconciling';

  @override
  String get parentPayEmptyTitle => 'No orders yet';

  @override
  String get parentPayEmptyText =>
      'Orders your child creates will appear here.';

  @override
  String get parentPayDeniedTitle => 'No permission yet';

  @override
  String get parentPayDeniedText => 'Ask your child to turn on Tuition access.';

  @override
  String parentPayDeniedChild(String name) {
    return '$name has not turned on Tuition access.';
  }

  @override
  String get parentPayDemoLabel => 'Sample data';

  @override
  String get parentPayCourses => 'Courses';

  @override
  String get parentPayTransferNote =>
      'Already transferred? Don\'t transfer again.';

  @override
  String get parentPayLateNote =>
      'Payment received after the deadline, it will be refunded.';

  @override
  String parentPayAmountButton(String amount) {
    return 'Pay $amount';
  }

  @override
  String get parentPayReopenQr => 'Reopen QR code';

  @override
  String get parentPayDownloadReceipt => 'Download receipt';

  @override
  String get parentPayReceiptNotAvailable =>
      'The receipt is available once the order is fully paid.';

  @override
  String get parentPayReceiptFailed => 'Couldn\'t download the receipt.';

  @override
  String get parentPayQrTitle => 'Payment';

  @override
  String parentPayQrExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get parentPayQrScanHint => 'Scan with your banking app';

  @override
  String get parentPayQrNoQr => 'Transfer using the details below.';

  @override
  String get parentPayQrSemantics => 'VietQR code';

  @override
  String get parentPayQrWaiting => 'When done, tap the button below.';

  @override
  String get parentPayQrChecking => 'Checking…';

  @override
  String parentPayQrNotFound(int seconds) {
    return 'No transfer yet. The app will check again in $seconds s.';
  }

  @override
  String get parentPayQrExhausted =>
      'No transfer yet. We keep reconciling in the background.';

  @override
  String get parentPayQrAccount => 'Account no.';

  @override
  String get parentPayQrAmount => 'Amount';

  @override
  String get parentPayQrContent => 'Description';

  @override
  String parentPayQrCopy(String label) {
    return 'Copy $label';
  }

  @override
  String parentPayQrCopied(String label) {
    return '$label copied';
  }

  @override
  String get parentPayQrConfirm => 'I\'ve transferred';

  @override
  String get parentPayQrRecheck => 'Check again';

  @override
  String get parentPayQrCreateFailed => 'Couldn\'t create the payment code';

  @override
  String get parentPayQrNotPayable => 'This order can no longer be paid.';

  @override
  String get parentPayResultSuccessText =>
      'The course is now in your child\'s account.';

  @override
  String get parentPayResultOrderCode => 'Order';

  @override
  String get parentPayBackToTuition => 'Back to Tuition';

  @override
  String get parentPayResultExpiredTitle => 'QR code expired';

  @override
  String get parentPayViewOrder => 'View order';

  @override
  String get parentPayResultErrorTitle => 'Couldn\'t check yet';

  @override
  String get parentPayResultErrorText =>
      'Money you sent is safe. Try again in a few minutes.';

  @override
  String get parentPayHistoryTitle => 'Transaction history';

  @override
  String get parentPayHistoryEmpty => 'No transactions';

  @override
  String parentPayMonth(int month) {
    return 'Month $month';
  }

  @override
  String parentPayMonthShort(int month) {
    return 'M$month';
  }

  @override
  String get parentPayRefundedSuffix => 'refunded';

  @override
  String get parentPayHeroPaidYear => 'Paid this year';

  @override
  String get parentPayHeroPendingCount => 'Pending orders';

  @override
  String parentPayAmountThousands(String value) {
    return '${value}k';
  }

  @override
  String parentPayAmountMillions(String value) {
    return '${value}M';
  }

  @override
  String parentPayAmountBillions(String value) {
    return '${value}B';
  }

  @override
  String get parentHomeTodoTitle => 'To do';

  @override
  String get parentHomeTodayTitle => 'Today';

  @override
  String get parentHomeTodayEmpty => 'No classes today';

  @override
  String get parentHomeViewSchedule => 'View schedule';

  @override
  String get parentHomeWeekTitle => 'This week';

  @override
  String get parentHomeViewInsights => 'Insights';

  @override
  String get parentHomeAvgScoreLabel => 'avg score';

  @override
  String get parentHomeGradedClassesLabel => 'graded classes';

  @override
  String get parentHomeLoadFailedTitle => 'Couldn\'t load';

  @override
  String get parentHomeNoChildTitle => 'No child linked';

  @override
  String get parentHomeNoChildBody =>
      'Link your child to follow their learning.';

  @override
  String get parentHomeNoChildAction => 'Link child';

  @override
  String get parentInsightsTabReport => 'Report';

  @override
  String get parentInsightsTabWeekly => 'Weekly';

  @override
  String get parentInsightsTabScores => 'Scores';

  @override
  String get parentInsightsTabTime => 'Time';

  @override
  String get parentInsightsCriteria => 'Criteria';

  @override
  String get parentInsightsSummary => 'Summary';

  @override
  String get parentInsightsSeries => 'During the period';

  @override
  String get parentInsightsNotes => 'Notes';

  @override
  String get parentInsightsByBucket => 'Details';

  @override
  String get parentAccountChildrenTitle => 'Your children';

  @override
  String parentAccountLinkedChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked children',
      one: '1 linked child',
      zero: 'No linked children',
    );
    return '$_temp0';
  }

  @override
  String get parentHomeLatestComment => 'New feedback';

  @override
  String get parentAccountManage => 'Manage';

  @override
  String get parentChildrenLinkedTitle => 'Linked';

  @override
  String get parentChildrenPendingTitle => 'Pending';

  @override
  String get parentLinkEmailHelper => 'Your child confirms in the app.';

  @override
  String get parentTeacherMessageShort => 'Message';

  @override
  String get parentLearnSectionClasses => 'Classes';

  @override
  String get parentLearnSectionHomework => 'Homework';

  @override
  String get parentLearnSectionCourses => 'Online courses';

  @override
  String get parentLearnSectionInsights => 'Insights';

  @override
  String get parentLearnSectionSuggestions => 'Suggestions';

  @override
  String get parentLearnSeeMore => 'See more';

  @override
  String get parentLearnViewSuggested => 'View suggested courses';

  @override
  String get parentLearnTabReport => 'Feedback';

  @override
  String get parentLearnTabWeekly => 'Weekly';

  @override
  String get parentLearnTabScores => 'Scores';

  @override
  String get parentLearnTabTime => 'Time';

  @override
  String parentLearnHomeworkToSubmit(int count) {
    return '$count to submit';
  }

  @override
  String parentLearnHomeworkOverdue(int count) {
    return '$count overdue';
  }

  @override
  String parentLearnHomeworkNotSubmitted(int count) {
    return '$count not submitted';
  }

  @override
  String parentLearnHomeworkAwaitingReview(int count) {
    return '$count awaiting review';
  }

  @override
  String get parentLearnHomeworkAwaitingReviewHint =>
      'Submitted, awaiting grade or not passed';

  @override
  String get parentLearnStatSessions => 'sessions';

  @override
  String get parentLearnSectionSessions => 'Sessions';

  @override
  String get parentLearnFilterToSubmit => 'To submit';

  @override
  String get parentLearnDueLabel => 'Due';

  @override
  String get parentLearnSubmissionLabel => 'Submission';

  @override
  String get parentLearnSectionRequirements => 'Assignment';

  @override
  String get parentLearnSectionChildWork => 'Child\'s work';

  @override
  String get parentLearnRemindChild => 'Remind child';

  @override
  String get parentLearnStatAverage => 'avg. progress';

  @override
  String get parentLearnStatEnrolled => 'enrolled courses';

  @override
  String get parentLearnHeroNotSubmitted => 'Not submitted';

  @override
  String get parentLearnHomeroomNote => 'Homeroom teacher note';

  @override
  String get parentLearnRecommendedTitle => 'Suggested courses';

  @override
  String parentScheduleQuickAttendance(int rate) {
    return 'Attendance $rate%';
  }

  @override
  String get parentScheduleEmptyWeekTitle => 'No classes';

  @override
  String get parentScheduleEmptyWeekBody => 'No more classes this week.';

  @override
  String get parentSchedulePrevWeek => 'Previous week';

  @override
  String get parentScheduleNextWeek => 'Next week';

  @override
  String get parentScheduleDayToday => 'Today';

  @override
  String parentScheduleDayHeader(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String get parentSessionDetailTitle => 'Class session';

  @override
  String get parentSessionStatusUpcoming => 'Upcoming';

  @override
  String get parentSessionStatusLive => 'In progress';

  @override
  String get parentSessionStatusCancelled => 'Cancelled';

  @override
  String get parentSessionLeavePending => 'Leave pending';

  @override
  String get parentSessionLeaveApproved => 'Leave approved';

  @override
  String get parentSessionKvTime => 'Time';

  @override
  String get parentSessionKvRoom => 'Room';

  @override
  String get parentSessionKvTeacher => 'Teacher';

  @override
  String get parentSessionKvChild => 'Child';

  @override
  String get parentSessionKvQuiz => 'Quick quiz';

  @override
  String get parentSessionKvNote => 'Note';

  @override
  String get parentSessionContentTitle => 'Content';

  @override
  String get parentSessionCommentTitle => 'Teacher\'s comment';

  @override
  String get parentSessionRequestLeave => 'Request leave for this class';

  @override
  String get parentSessionViewRequest => 'View request';

  @override
  String parentSessionMessageNamed(String name) {
    return 'Message $name';
  }

  @override
  String get parentAttendanceSessionsUnit => 'sessions';

  @override
  String get parentAttendanceRateUnit => 'attendance';

  @override
  String get parentAttendanceNotExcused => 'No request sent';

  @override
  String get parentAttendanceRequestLate => 'Send a late request';

  @override
  String parentAttendanceSentRequests(int count) {
    return 'Sent requests ($count)';
  }

  @override
  String get parentAttendanceSentRequestsPlain => 'Sent requests';

  @override
  String parentAttendanceCellLabel(String status, String date) {
    return '$status, $date';
  }

  @override
  String get parentAbsenceListTitle => 'Absence requests';

  @override
  String get parentAbsenceFormSessionLabel => 'Class to miss';

  @override
  String get parentAbsenceFormNoteLabel => 'Note';

  @override
  String get parentAbsenceReasonSick => 'Sick';

  @override
  String get parentAbsenceReasonFamily => 'Family matters';

  @override
  String get parentAbsenceReasonExam => 'Exams';

  @override
  String get parentAbsenceReasonOther => 'Other';

  @override
  String get parentSearchHint => 'Search classes, homework, courses, orders';

  @override
  String get parentSearchRecent => 'Recent';

  @override
  String get parentSearchClearRecent => 'Clear';

  @override
  String get parentSearchClearQuery => 'Clear search';

  @override
  String get parentSearchFilterAll => 'All';

  @override
  String get parentSearchFilterClasses => 'Classes';

  @override
  String get parentSearchFilterHomework => 'Homework';

  @override
  String get parentSearchFilterCourses => 'Courses';

  @override
  String get parentSearchFilterOrders => 'Orders';

  @override
  String get parentSearchNoResults => 'No results';

  @override
  String get parentSearchLoadFailed => 'Couldn\'t load your children\'s data';

  @override
  String get parentSearchPartialFailed => 'Some data couldn\'t be loaded';

  @override
  String get parentSearchRetry => 'Try again';

  @override
  String parentCourseChildLearning(String name, String percent) {
    return '$name is learning · $percent%';
  }

  @override
  String parentCoursePendingOrder(String name) {
    return '$name has an order awaiting payment.';
  }

  @override
  String get parentCourseTrialLesson => 'Trial';

  @override
  String get parentHomeNextSession => 'Next session';

  @override
  String parentHomeViewAllCount(String count) {
    return 'See all ($count)';
  }

  @override
  String parentHomeTodoAllTitle(String count) {
    return 'To do ($count)';
  }

  @override
  String parentHomeAbsentClass(String className) {
    return 'Absent: $className';
  }

  @override
  String parentHomeTuitionAmount(String amount) {
    return 'Tuition $amount';
  }

  @override
  String get parentScheduleStatWeekSessions => 'Sessions left this week';

  @override
  String get parentScheduleStatUnexcused => 'Unexcused absences';

  @override
  String get parentAttendanceStatSessions => 'Sessions';

  @override
  String parentAttendanceSummarySub(int attended, int total) {
    return '$attended/$total sessions attended';
  }

  @override
  String get parentSessionKvClass => 'Class';

  @override
  String get parentHomeShortcutAbsence => 'Leave';

  @override
  String get parentHomeShortcutHomework => 'Homework';

  @override
  String get parentHomeShortcutMessage => 'Message';

  @override
  String get parentHomeAllClear => 'All good, nothing to do';

  @override
  String get parentHomeThisWeek => 'This week';

  @override
  String parentHomeWeekSessions(int done, int total) {
    return '$done/$total sessions';
  }

  @override
  String get parentHomeWeekUpcoming => 'Upcoming';

  @override
  String get parentHomeWeekNoSession => 'No session';

  @override
  String get teacherCreateShort => 'Create';

  @override
  String get teacherMoneyShow => 'Show amounts';

  @override
  String get teacherMoneyHide => 'Hide amounts';

  @override
  String get teacherRequestPending => 'Pending';

  @override
  String get teacherRequestApproved => 'Approved';

  @override
  String get teacherRequestRejected => 'Rejected';

  @override
  String get teacherRequestCancelled => 'Cancelled';

  @override
  String get teacherAbsenceTitle => 'Absence requests';

  @override
  String get teacherAbsenceTabPending => 'Pending';

  @override
  String get teacherAbsenceTabDone => 'Processed';

  @override
  String get teacherAbsenceAllClasses => 'All classes';

  @override
  String get teacherAbsenceEmptyPending => 'No pending requests';

  @override
  String get teacherAbsenceEmptyDone => 'No processed requests yet';

  @override
  String get teacherAbsenceApproveTitle => 'Approve request?';

  @override
  String teacherAbsenceApproveMessage(String name, String date) {
    return '$name will be marked excused for $date.';
  }

  @override
  String get teacherAbsenceRejectTitle => 'Reject request?';

  @override
  String get teacherAbsenceRejectMessage => 'The parent will see your reason.';

  @override
  String get teacherAbsenceApprove => 'Approve';

  @override
  String get teacherAbsenceReject => 'Reject';

  @override
  String get teacherAbsenceNoteOptional => 'Note (optional)';

  @override
  String get teacherAbsenceRejectReason => 'Rejection reason';

  @override
  String get teacherAbsenceApproved => 'Request approved';

  @override
  String get teacherAbsenceRejected => 'Request rejected';

  @override
  String get teacherAbsenceSession => 'Session';

  @override
  String get teacherAbsenceParent => 'Parent';

  @override
  String get teacherAbsenceSentAt => 'Sent';

  @override
  String get teacherAbsenceReason => 'Reason';

  @override
  String get teacherAbsenceYourNote => 'Your note';

  @override
  String teacherClassSessionLabel(String className, String number) {
    return '$className · Session $number';
  }

  @override
  String get teacherStudentsTitle => 'Students';

  @override
  String get teacherStudentsEmpty => 'No students yet';

  @override
  String get teacherStudentsSearch => 'Search students';

  @override
  String get teacherStudentsNoMatch => 'No matching students';

  @override
  String get teacherFilterAll => 'All';

  @override
  String get teacherStudentActive => 'Studying';

  @override
  String get teacherStudentGraduated => 'Completed';

  @override
  String get teacherStudentClasses => 'Classes';

  @override
  String get teacherStudentParent => 'Parent contact';

  @override
  String get teacherStudentMessage => 'Message student';

  @override
  String get teacherAssignmentsTitle => 'Assignments';

  @override
  String get teacherAssignmentsPickClass => 'Choose a class';

  @override
  String get teacherAssignmentsOpen => 'Open';

  @override
  String get teacherAssignmentsClosed => 'Closed';

  @override
  String teacherAssignmentsDue(String date) {
    return 'due $date';
  }

  @override
  String get teacherDrawerTeaching => 'Teaching';

  @override
  String get teacherDrawerStudents => 'Students';

  @override
  String get teacherDrawerReports => 'Reports';

  @override
  String get teacherDrawerAssignments => 'Assignments';

  @override
  String get teacherDrawerLive => 'Online classes';

  @override
  String get teacherDrawerContests => 'Contests';

  @override
  String get teacherDrawerManageStudents => 'Manage students';

  @override
  String get teacherDrawerAbsence => 'Absence requests';

  @override
  String get teacherDrawerStats => 'Statistics';

  @override
  String teacherDrawerRole(String place) {
    return 'Teacher · $place';
  }

  @override
  String get teacherHomeTodo => 'Needs attention';

  @override
  String teacherHomeAbsenceCount(int count) {
    return '$count absence requests';
  }

  @override
  String teacherHomeAttendanceFor(String name) {
    return 'Take attendance: $name';
  }

  @override
  String teacherHomeSessionEnded(String time) {
    return '$time session is over';
  }

  @override
  String get teacherHomeUnmarked => 'Not marked';

  @override
  String get teacherHomeNoSessionToday => 'No sessions today.';

  @override
  String get teacherHomeSessionsWord => 'sessions';

  @override
  String get teacherHomeDoneWord => 'done';

  @override
  String get teacherHomeOverlap => 'Overlaps';

  @override
  String get teacherHomeTeachingNow => 'Teaching now';

  @override
  String get teacherHomeTakeAttendance => 'Take attendance';

  @override
  String get teacherSchedNewLive => 'Live session';

  @override
  String get teacherSchedConflict => 'Overlap';

  @override
  String get teacherSchedEmpty => 'No sessions';

  @override
  String teacherSchedSessionNo(int n) {
    return 'Session $n';
  }

  @override
  String get teacherSchedOnline => 'Online';

  @override
  String teacherSchedRoomValue(String room) {
    return 'Room $room';
  }

  @override
  String get teacherSchedUpcoming => 'Upcoming';

  @override
  String get teacherSchedInProgress => 'In progress';

  @override
  String get teacherSchedDone => 'Done';

  @override
  String get teacherSchedCancelled => 'Cancelled';

  @override
  String get teacherSchedProjected => 'Planned';

  @override
  String get teacherSchedTitle => 'Session';

  @override
  String get teacherSchedTime => 'Time';

  @override
  String get teacherSchedRoom => 'Room';

  @override
  String get teacherSchedClass => 'Class';

  @override
  String get teacherSchedHeadcount => 'Students';

  @override
  String get teacherSchedAttendance => 'Attendance';

  @override
  String get teacherSchedReason => 'Reason';

  @override
  String get teacherSchedContent => 'Content';

  @override
  String get teacherSchedAbsence => 'Absence requests';

  @override
  String get teacherSchedLiveOfClass => 'Class live session';

  @override
  String get teacherSchedLiveNotStarted => 'Not started';

  @override
  String get teacherSchedLiveBtn => 'Live';

  @override
  String get teacherSchedEditAttendance => 'Edit attendance';

  @override
  String get teacherSchedEditSession => 'Edit session';

  @override
  String get teacherSchedRequestLeave => 'Request leave for this session';

  @override
  String get teacherSchedCancelSession => 'Cancel session';

  @override
  String get teacherSchedCancelTitle => 'Cancel this session?';

  @override
  String get teacherSchedCancelMessage =>
      'Students and parents will see the session as cancelled.';

  @override
  String get teacherSchedKeepSession => 'Keep session';

  @override
  String get teacherSchedMore => 'More';

  @override
  String get teacherSchedCreateLive => 'Schedule a live session';

  @override
  String get teacherSchedClassLives => 'Class live sessions';

  @override
  String get teacherSchedOpenLive => 'Open live session';

  @override
  String teacherAttCountPresent(int count) {
    return '$count present';
  }

  @override
  String teacherAttCountLate(int count) {
    return '$count late';
  }

  @override
  String teacherAttCountAbsent(int count) {
    return '$count absent';
  }

  @override
  String teacherAttCountExcused(int count) {
    return '$count excused';
  }

  @override
  String get teacherAttLate => 'Late';

  @override
  String get teacherAttUnmarked => 'Not marked';

  @override
  String get teacherAttSearch => 'Search students';

  @override
  String teacherAttAll(int count) {
    return 'All $count';
  }

  @override
  String teacherAttExceptions(int count) {
    return 'Exceptions $count';
  }

  @override
  String get teacherAttAllPresent => 'Whole class present';

  @override
  String get teacherAttAllPresentHint =>
      'Then tap absent or late students to change them.';

  @override
  String teacherAttAllPresentDone(int count) {
    return 'Marked $count students: Present';
  }

  @override
  String teacherAttRemaining(int count) {
    return '$count students not marked';
  }

  @override
  String get teacherAttSetAll => 'Set whole class';

  @override
  String teacherAttSetAllMessage(int count) {
    return 'Applies to all $count students. Saved only when you tap Save.';
  }

  @override
  String get teacherAttNoteOptional => 'Note (optional)';

  @override
  String teacherAttRowHint(String name, String status) {
    return '$name: $status. Tap to change';
  }

  @override
  String get teacherAttExcusedByRequest => 'Approved absence request';

  @override
  String get teacherAttOfflineBanner =>
      'Offline · you can keep marking, saved on this device';

  @override
  String get teacherAttSaveWhenOnline => 'Save when online';

  @override
  String get teacherAttPendingBanner =>
      'Saved on this device · sends automatically when online';

  @override
  String get teacherAttPendingButton => 'Waiting to send…';

  @override
  String get teacherAttLocalSaved => 'Saved on this device';

  @override
  String get teacherAttFailedBanner =>
      'Couldn\'t send · data is kept on this device';

  @override
  String get teacherAttRetry => 'Retry sending';

  @override
  String get teacherAttConflictTitle => 'Attendance already saved';

  @override
  String get teacherAttConflictMessage =>
      'Someone else just saved this session. Load the latest, then change only the students you need.';

  @override
  String get teacherAttConflictLoad => 'Load latest';

  @override
  String teacherAttNotStarted(String time) {
    return 'Attendance opens when the session starts ($time)';
  }

  @override
  String get teacherAttNoStudents => 'This class has no students yet';

  @override
  String get teacherAttStay => 'Keep editing';

  @override
  String get teacherLeaveTitle => 'Leave requests';

  @override
  String get teacherLeaveNew => 'Request leave';

  @override
  String get teacherLeaveAll => 'All';

  @override
  String get teacherLeavePending => 'Pending';

  @override
  String get teacherLeaveApproved => 'Approved';

  @override
  String get teacherLeaveRejected => 'Rejected';

  @override
  String get teacherLeaveCancelledStatus => 'Cancelled';

  @override
  String get teacherLeaveEmpty => 'No requests yet';

  @override
  String teacherLeaveSubstituteSub(String reason, String name) {
    return '$reason · substitute: $name';
  }

  @override
  String get teacherLeaveCancel => 'Cancel request';

  @override
  String get teacherLeaveCancelTitle => 'Cancel this leave request?';

  @override
  String get teacherLeaveKeep => 'Keep request';

  @override
  String get teacherLeaveCancelDone => 'Request cancelled';

  @override
  String get teacherLeaveSession => 'Session';

  @override
  String get teacherLeaveSessionHint =>
      'Only your upcoming sessions can be chosen';

  @override
  String get teacherLeavePickSession => 'Choose a session';

  @override
  String get teacherLeaveNoSessions => 'No upcoming sessions';

  @override
  String get teacherLeaveReason => 'Reason';

  @override
  String get teacherLeaveReasonRequired => 'Enter a reason';

  @override
  String get teacherLeaveSubstitute => 'Substitute teacher (optional)';

  @override
  String get teacherLeaveNoSubstitute => 'None';

  @override
  String get teacherLeaveSubmit => 'Send request';

  @override
  String get teacherLeaveSent => 'Leave request sent';

  @override
  String get teacherSchedLiveNewTitle => 'New live session';

  @override
  String get teacherSchedLiveTitleField => 'Title';

  @override
  String get teacherSchedDate => 'Date';

  @override
  String get teacherSchedStartTime => 'Time';

  @override
  String get teacherSchedEndTime => 'End';

  @override
  String get teacherSchedLocation => 'Location (optional)';

  @override
  String get teacherSchedStartNow => 'Start now';

  @override
  String get teacherSchedSchedule => 'Schedule';

  @override
  String get teacherSchedLiveScheduled => 'Live session scheduled';

  @override
  String get teacherSchedTitleInvalid => 'Enter at least 3 characters';

  @override
  String get teacherSchedEndAfterStart =>
      'End time must be after the start time.';

  @override
  String get teacherSchedFutureOnly => 'Pick a time in the future.';

  @override
  String get teacherSchedPickClass => 'Choose a class';

  @override
  String get teacherSchedRepeatWeekly => 'Repeats weekly';

  @override
  String get teacherSchedDeleteRecurring => 'Delete recurring schedule';

  @override
  String get teacherSchedDeleteTitle => 'Delete this recurring schedule?';

  @override
  String get teacherSchedDeleteMessage =>
      'New sessions won\'t be created from this schedule any more.';

  @override
  String get teacherSchedDelete => 'Delete';

  @override
  String get teacherSchedSaved => 'Schedule saved';

  @override
  String get teacherSchedSave => 'Save';

  @override
  String teacherClassStudentsCount(int count) {
    return '$count students';
  }

  @override
  String teacherClassPendingRequests(int count) {
    return '$count requests';
  }

  @override
  String get teacherClassesEmptyNewTitle => 'No classes yet';

  @override
  String get teacherClassesEmptyNewText =>
      'Create a personal class to teach on your own, or wait for your workplace to assign you.';

  @override
  String get teacherClassesEmptyAssignedTitle => 'No classes assigned';

  @override
  String get teacherClassTitle => 'Class';

  @override
  String get teacherClassTabSessionsShort => 'Sessions';

  @override
  String get teacherClassTabStudentsShort => 'Students';

  @override
  String get teacherClassStatStudents => 'students';

  @override
  String get teacherClassStatTaught => 'sessions taught';

  @override
  String get teacherClassStatAssignments => 'assignments';

  @override
  String get teacherClassTodo => 'To do';

  @override
  String teacherClassAbsencePending(int count) {
    return '$count pending';
  }

  @override
  String get teacherClassNew => 'New';

  @override
  String get teacherClassNextSession => 'Next session';

  @override
  String get teacherClassTrack => 'Tracking';

  @override
  String get teacherClassGradebookRow => 'Gradebook';

  @override
  String teacherClassGradebookSub(int count) {
    return '$count columns';
  }

  @override
  String get teacherClassAttendanceRow => 'Term attendance';

  @override
  String get teacherClassAddTeacher => 'Add teacher';

  @override
  String get teacherClassAddStudent => 'Add student';

  @override
  String teacherClassYou(String role) {
    return '$role · you';
  }

  @override
  String get teacherClassUpcoming => 'Upcoming';

  @override
  String get teacherClassPast => 'Held';

  @override
  String get teacherClassFixedSchedule => 'Fixed schedule';

  @override
  String get teacherClassAdd => 'Add';

  @override
  String get teacherClassAddSession => '+ Session';

  @override
  String teacherClassSessionTitle(String number) {
    return 'Session $number';
  }

  @override
  String get teacherClassToday => 'Today';

  @override
  String teacherClassJoinedOn(String date) {
    return 'joined $date';
  }

  @override
  String get teacherClassMoreActions => 'More actions';

  @override
  String teacherClassRemoveTitle(String name) {
    return 'Remove $name from the class?';
  }

  @override
  String get teacherClassRemoveMessage => 'You can add them again later.';

  @override
  String get teacherClassSearchPeople => 'Search by name';

  @override
  String get teacherClassAdded => 'Added to class';

  @override
  String get teacherClassRemoved => 'Removed from class';

  @override
  String get teacherClassArchivedReadOnly => 'Class archived, view only.';

  @override
  String teacherClassAssignmentDue(String date) {
    return 'Due $date';
  }

  @override
  String get teacherClassDateInvalid =>
      'End date must not be before the start date.';

  @override
  String get teacherClassSaved => 'Class saved';

  @override
  String get teacherClassEditShort => 'Edit class';

  @override
  String teacherClassAttTitle(String name) {
    return 'Attendance · $name';
  }

  @override
  String get teacherClassAttTitleShort => 'Attendance';

  @override
  String get teacherClassAttPresent => 'present';

  @override
  String get teacherClassAttSessions => 'sessions';

  @override
  String get teacherClassAttAttention => 'need attention';

  @override
  String get teacherClassAttByStudent => 'By student';

  @override
  String get teacherClassAttBySession => 'By session';

  @override
  String teacherClassAttAttentionChip(int count) {
    return 'Needs attention $count';
  }

  @override
  String teacherClassAttAbsent(int count) {
    return 'Absent $count';
  }

  @override
  String teacherClassAttLate(int count) {
    return 'Late $count';
  }

  @override
  String teacherClassAttExcused(int count) {
    return 'Excused $count';
  }

  @override
  String get teacherClassAttFull => 'Full attendance';

  @override
  String get teacherClassAttNoData => 'Not marked yet';

  @override
  String teacherClassAttSessionSummary(String present, int total) {
    return '$present/$total present';
  }

  @override
  String teacherClassAttAbsentLower(int count) {
    return '$count absent';
  }

  @override
  String teacherClassAttLateLower(int count) {
    return '$count late';
  }

  @override
  String teacherClassAttExcusedLower(int count) {
    return '$count excused';
  }

  @override
  String teacherClassAttMissing(int count) {
    return 'Missing $count';
  }

  @override
  String teacherClassAttStudentSummary(String absent, int total) {
    return 'absent $absent/$total sessions';
  }

  @override
  String get teacherClassAttEmpty => 'No sessions held yet';

  @override
  String get teacherClassAttNoAttention => 'Everyone is above 90%';

  @override
  String get teacherGradebookShort => 'Gradebook';

  @override
  String get teacherGradeClassAvg => 'class avg';

  @override
  String get teacherGradeIncomplete => 'columns incomplete';

  @override
  String get teacherGradeByColumn => 'By column';

  @override
  String get teacherGradeByStudent => 'By student';

  @override
  String teacherGradeColumnSub(String type, String weight) {
    return '$type · weight $weight';
  }

  @override
  String get teacherGradeNotEntered => 'Not entered';

  @override
  String get teacherGradeMore => 'More';

  @override
  String get teacherGradeFinalizeAction => 'Calculate and finalize';

  @override
  String get teacherGradeFinalizeTitle =>
      'Calculate and finalize final grades?';

  @override
  String get teacherGradeFinalizeMessage =>
      'Final grades are recalculated from saved scores. You can still edit or recalculate them afterwards.';

  @override
  String teacherGradeFinalizeIncomplete(int count) {
    return '$count columns are not fully entered.';
  }

  @override
  String get teacherGradeFinalizeConfirm => 'Calculate and finalize';

  @override
  String get teacherGradeFinalized => 'Finalized';

  @override
  String get teacherGradeFinalizedDone => 'Final grades finalized';

  @override
  String get teacherGradeNoColumns => 'No grade columns yet';

  @override
  String get teacherGradeAddColumn => 'Add column';

  @override
  String get teacherGradeStudentCol => 'Student';

  @override
  String get teacherGradeAvg => 'Avg';

  @override
  String teacherGradeWeightShort(String weight) {
    return 'weight $weight';
  }

  @override
  String get teacherGradeTableHint =>
      'Tap a column to enter · \"–\" not entered';

  @override
  String get teacherGradeEntryWeight => 'Weight';

  @override
  String get teacherGradeEntryScale => 'Scale';

  @override
  String get teacherGradeEntryEntered => 'entered';

  @override
  String teacherGradeMax(String max) {
    return 'Max $max';
  }

  @override
  String get teacherGradeSave => 'Save grades';

  @override
  String teacherGradeSaveErrors(int count) {
    return 'Save grades ($count errors)';
  }

  @override
  String get teacherGradeSaved => 'Grades saved';

  @override
  String get teacherGradeLeaveTitle => 'Grades not saved';

  @override
  String get teacherGradeSummary => 'Summary';

  @override
  String get teacherGradeFinalRow => 'Final grades';

  @override
  String get teacherGradeFinalRowSub => 'Calculated from weights';

  @override
  String get teacherGradeEntryReadOnly => 'View only';

  @override
  String get teacherAssignmentLate => 'Late submission';

  @override
  String teacherAssignmentLateValue(String percent) {
    return 'Allowed · −$percent%/day';
  }

  @override
  String get teacherAssignmentLanguage => 'Languages';

  @override
  String get teacherAssignmentStatement => 'Problem';

  @override
  String get teacherAssignmentSubmitted => 'submitted';

  @override
  String get teacherAssignmentAvgScore => 'avg score';

  @override
  String teacherAssignmentViewSubmissions(int count) {
    return 'View submissions ($count)';
  }

  @override
  String get teacherAssignmentUnpublishAction => 'Unpublish';

  @override
  String get teacherAssignmentUnpublishMessage =>
      'Students will no longer see this assignment. Submissions are kept.';

  @override
  String get teacherAssignmentPublishedToast => 'Assignment published';

  @override
  String get teacherAssignmentStartDate => 'Start date';

  @override
  String get teacherAssignmentTime => 'Time';

  @override
  String teacherAssignmentLateSummary(String percent, String days) {
    return '−$percent%/day · max $days days';
  }

  @override
  String get teacherAssignmentSaveDraft => 'Save draft';

  @override
  String get teacherAssignmentSaved => 'Saved';

  @override
  String get teacherAssignmentPickDate => 'Pick date';

  @override
  String get teacherSubmissionLate => 'Late';

  @override
  String get teacherSubmissionUngraded => 'Ungraded';

  @override
  String get teacherSubmissionPerAttempt => 'Each row is one attempt.';

  @override
  String teacherSubmissionAttempt(int count) {
    return 'attempt $count';
  }

  @override
  String get teacherSubmissionGrading => 'Grading';

  @override
  String teacherSubmissionHeader(int count, String date, String language) {
    return 'Attempt $count · $date · $language';
  }

  @override
  String get teacherSubmissionScoreUnit => '/100 points';

  @override
  String get teacherSubmissionCode => 'Code';

  @override
  String get teacherSubmissionHiddenTest => '(hidden)';

  @override
  String get teacherSubmissionTestPassed => 'Passed';

  @override
  String get teacherSubmissionTestFailed => 'Wrong';

  @override
  String get teacherSubmissionTestError => 'Runtime error';

  @override
  String get teacherSubmissionTestTimeout => 'Time limit';

  @override
  String get teacherSubmissionTestRunning => 'Running';

  @override
  String get teacherSubmissionTestSkipped => 'Not run';

  @override
  String get teacherSubmissionGraded => 'Graded';

  @override
  String get teacherSubmissionRunning => 'Running testcases';

  @override
  String get teacherSubmissionNoTests => 'No testcase results yet.';

  @override
  String get teacherSubmissionCompile => 'Compile error';

  @override
  String get teacherSubmissionLateBy => 'late';

  @override
  String teacherLeaveMonthShort(String month) {
    return 'M$month';
  }

  @override
  String teacherClassMonthShort(String month) {
    return 'M$month';
  }

  @override
  String get teacherLessonAddContent => 'Add content';

  @override
  String get teacherCourseUnanswered => 'Unanswered';

  @override
  String get teacherCourseReviews => 'Reviews';

  @override
  String get teacherCourseReviewCount => 'Reviews';

  @override
  String get teacherCourseReviewEmpty => 'No reviews yet';

  @override
  String get teacherCourseMembersSearch => 'Find learner';

  @override
  String get teacherCourseLearning => 'Learning';

  @override
  String get teacherCourseCompleted => 'Completed';

  @override
  String get teacherCourseResults => 'Results & ranking';

  @override
  String get teacherCourseResultsEmpty => 'No submissions yet';

  @override
  String get teacherCourseResultsHint =>
      'Ranking updates as submissions arrive, including during the contest.';

  @override
  String get teacherCourseAverage => 'Average';

  @override
  String get teacherCourseHighest => 'Highest';

  @override
  String get teacherCourseParticipants => 'Participants';

  @override
  String get teacherContestPhaseUpcoming => 'Upcoming';

  @override
  String get teacherContestPhaseActive => 'In progress';

  @override
  String get teacherContestPhaseEnded => 'Ended';

  @override
  String get teacherContestPhaseFinalized => 'Finalized';

  @override
  String get teacherCourseRatingFilter => 'Rating';

  @override
  String get teacherAccountTeaching => 'Teaching';

  @override
  String get teacherAccountProfessional => 'Teaching profile';

  @override
  String get teacherAccountPublicProfile => 'Public profile';

  @override
  String get teacherAccountPublicProfileSub => 'What students see';

  @override
  String get teacherAccountEarnings => 'Earnings';

  @override
  String get teacherProfessionalNeedsInfo => 'Needs more information';

  @override
  String get teacherApplicantStatusNotSent => 'Not submitted';

  @override
  String get teacherApplicantCertificateLabel => 'Certificates';

  @override
  String teacherApplicantYears(int n) {
    return '$n years';
  }

  @override
  String get teacherApplicantReasonTitle => 'Reason';

  @override
  String teacherEarningsMinShort(String amount) {
    return 'Minimum withdrawal $amount';
  }

  @override
  String get teacherEarningsTotalIn => 'total earned';

  @override
  String get teacherEarningsPaidOut => 'paid out';

  @override
  String teacherEarningsWithdrawRow(String amount) {
    return 'Withdraw $amount';
  }

  @override
  String teacherEarningsSentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get teacherEarningsRecent => 'Recent transactions';

  @override
  String get teacherEarningsAll => 'All';

  @override
  String get teacherEarningsOpenRequest => 'Request in progress';

  @override
  String teacherWalletWithdrawTo(String bank) {
    return 'Withdraw to $bank';
  }

  @override
  String teacherWalletOrderOn(String order, String date) {
    return 'Order $order · $date';
  }

  @override
  String get teacherWalletHistoryTitle => 'History';

  @override
  String get teacherWalletTabTransactions => 'Transactions';

  @override
  String get teacherWalletTabWithdrawals => 'Withdrawals';

  @override
  String get teacherWalletIncomeKind => 'Course income';

  @override
  String get teacherWalletWithdrawalKind => 'Withdrawal';

  @override
  String get teacherWalletTransferIdLabel => 'Transfer ID';

  @override
  String get teacherWalletSentAt => 'Sent at';

  @override
  String get teacherWalletProcessedAt => 'Processed at';

  @override
  String get teacherWalletCourseLabel => 'Course';

  @override
  String get teacherWalletOrderLabel => 'Order';

  @override
  String get teacherWalletBuyerLabel => 'Buyer';

  @override
  String get teacherWalletReasonLabel => 'Rejection reason';

  @override
  String get teacherWalletTimeLabel => 'Time';

  @override
  String get teacherWalletCancelRequest => 'Cancel request';

  @override
  String get teacherWalletCancelled => 'Request cancelled';

  @override
  String get teacherWalletKeep => 'Keep';

  @override
  String teacherPublicYears(int n) {
    return '$n years of experience';
  }

  @override
  String get teacherPublicStudents => 'students';

  @override
  String get teacherPublicCourses => 'courses';

  @override
  String get teacherPublicReviews => 'reviews';

  @override
  String get teacherPublicAbout => 'About';

  @override
  String get teacherPublicCoursesTitle => 'Courses';

  @override
  String get teacherPublicReviewsTitle => 'Reviews';

  @override
  String get teacherPublicHidden =>
      'Your profile is hidden: students only see your name and published courses.';

  @override
  String get teacherPublicEdit => 'Edit teaching profile';

  @override
  String teacherPublicCourseSub(String rating, int count) {
    return '$rating ★ · $count students';
  }

  @override
  String get teacherPublicFree => 'Free';

  @override
  String get teacherPublicNoCourses => 'No published courses yet';

  @override
  String get teacherPublicNoReviews => 'No reviews yet';

  @override
  String get teacherStatsTitle => 'Statistics';

  @override
  String get teacherStatsTabLive => 'Live sessions';

  @override
  String get teacherStatsTabQuiz => 'Quizzes';

  @override
  String get teacherStatsTabVideo => 'Video';

  @override
  String get teacherStatsPick => 'Choose';

  @override
  String get teacherStatsPickCourse => 'Choose a course';

  @override
  String get teacherStatsPickLesson => 'Choose a lesson';

  @override
  String get teacherStatsEmpty => 'No statistics yet';

  @override
  String get teacherStatsNoLive => 'No live sessions yet';

  @override
  String get teacherStatsNoQuiz => 'No quizzes yet';

  @override
  String get teacherStatsNoCourse => 'No courses yet';

  @override
  String get teacherStatsNoLesson => 'This course has no lessons';

  @override
  String get teacherStatsJoined => 'joined';

  @override
  String get teacherStatsPeak => 'at peak';

  @override
  String get teacherStatsAvgMinutes => 'min avg';

  @override
  String get teacherStatsMessages => 'messages';

  @override
  String get teacherStatsAttempts => 'attempts';

  @override
  String get teacherStatsAvgScore => 'avg score';

  @override
  String get teacherStatsPassed => 'passed';

  @override
  String get teacherStatsMostWrong => 'Most missed';

  @override
  String get teacherStatsAllQuestions => 'All questions';

  @override
  String teacherStatsQuestionN(int n) {
    return 'Question $n';
  }

  @override
  String teacherStatsWrongPct(String pct) {
    return '$pct% wrong';
  }

  @override
  String teacherStatsFirstTry(String pct) {
    return '$pct% right first try';
  }

  @override
  String get teacherStatsNoMistakes => 'No frequently missed questions';

  @override
  String get teacherStatsQuizTitle => 'Question statistics';

  @override
  String teacherStatsQuestionAttempts(int n) {
    return '$n answers';
  }

  @override
  String get teacherStatsRewindTitle => 'Most rewound';

  @override
  String get teacherStatsRewinds => 'rewinds';

  @override
  String get teacherStatsRewindTop => 'Rewound the most';

  @override
  String get teacherStatsRewindHint => 'Explain more';

  @override
  String get teacherLiveCameraOffNote => 'Camera is off';

  @override
  String get teacherLiveEmptyShort => 'No live sessions yet';

  @override
  String get teacherLiveEndShort => 'End';

  @override
  String get teacherLiveInRoom => 'in the room';

  @override
  String teacherLiveListTitle(String name) {
    return 'Live · $name';
  }

  @override
  String get teacherLiveMore => 'More actions';

  @override
  String get teacherLiveOnAir => 'On air';

  @override
  String teacherLiveRecActive(String time) {
    return 'Recording · $time';
  }

  @override
  String get teacherLiveRecActiveNoTime => 'Recording';

  @override
  String get teacherLiveRecAlreadyOn =>
      'This session is already being recorded.';

  @override
  String get teacherLiveRecDate => 'Date';

  @override
  String get teacherLiveRecDuration => 'Duration';

  @override
  String get teacherLiveRecExternal => 'External link';

  @override
  String get teacherLiveRecFailed => 'Failed';

  @override
  String get teacherLiveRecJoined => 'Attended';

  @override
  String get teacherLiveRecNone => 'No recording for this session';

  @override
  String get teacherLiveRecOn => 'REC';

  @override
  String get teacherLiveRecOpenFailed => 'Couldn\'t open the recording link.';

  @override
  String teacherLiveRecPart(int n) {
    return 'Part $n';
  }

  @override
  String get teacherLiveRecProcessing => 'Processing';

  @override
  String get teacherLiveRecShort => 'Rec';

  @override
  String get teacherLiveRecStart => 'Start recording';

  @override
  String get teacherLiveRecStarted => 'Recording started';

  @override
  String get teacherLiveRecStop => 'Stop recording';

  @override
  String get teacherLiveRecStopped => 'Recording stopped';

  @override
  String get teacherLiveRecUnavailable =>
      'Recording isn\'t available on this server yet.';

  @override
  String get teacherLiveReconnectingShort => 'Reconnecting';

  @override
  String get teacherLiveRecordingLink => 'Recording';

  @override
  String get teacherLiveSearchHint => 'Search';

  @override
  String get teacherLiveStartMessage =>
      'Students in the class can join right away.';

  @override
  String get teacherLiveStartShort => 'Start';

  @override
  String get teacherLiveStartTitle => 'Start this live session?';

  @override
  String get teacherLiveStatsAvg => 'avg. watch';

  @override
  String get teacherLiveStatsMessages => 'messages';

  @override
  String get teacherLiveStatsPeak => 'peak viewers';

  @override
  String get teacherLiveStatsTitle => 'This session\'s stats';

  @override
  String get teacherLiveWatching => 'watching';

  @override
  String get teacherLiveYourCamera => 'Your camera';

  @override
  String get teacherMessagesSearch => 'Search conversations';

  @override
  String get teacherContactSearch => 'Student or parent name';

  @override
  String teacherContactParentOf(String name) {
    return 'Parent · $name';
  }

  @override
  String get teacherContactAllClasses => 'All classes';

  @override
  String get teacherContactBlocked => 'Blocked';

  @override
  String get teacherSettingsCourseReview => 'Course review results';

  @override
  String get teacherCourseQuizTime => 'Time';

  @override
  String get teacherCourseQuizPass => 'Passing score';

  @override
  String get teacherCourseQuizAttempts => 'Attempts';

  @override
  String get teacherCourseExerciseStatement => 'Statement';

  @override
  String get teacherCourseSettings => 'Settings';

  @override
  String get teacherAttNoPermission =>
      'You can only view attendance for this session.';

  @override
  String teacherLeaveReviewNote(String note) {
    return 'Reviewer note: $note';
  }

  @override
  String teacherLeaveReviewedAt(String time) {
    return 'Reviewed at $time';
  }

  @override
  String get teacherReminderPickBefore => 'Remind before';

  @override
  String get teacherErrorPlatformFeeExpired =>
      'Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.';

  @override
  String get teacherErrorClassArchived =>
      'This class is archived and read-only. Reopen the class to make changes.';

  @override
  String get teacherErrorLiveStateConflict =>
      'The live session has already started or ended. Reload to see its latest status.';

  @override
  String get teacherErrorValidation =>
      'Some information is invalid. Please check and try again.';

  @override
  String teacherErrorValidationField(String field) {
    return 'The field \"$field\" is invalid. Please check and try again.';
  }

  @override
  String get teacherWalletOrderNotCompleted => 'Not completed';

  @override
  String get teacherWalletGrossPrice => 'Sale price (before platform fee)';

  @override
  String get teacherWalletGrossNote =>
      'Amounts are sale prices before the platform fee; your balance is net of the fee.';

  @override
  String get teacherWalletCancelShort => 'Cancel';

  @override
  String get teacherCourseFieldDeliveryMode => 'Delivery mode';

  @override
  String get teacherCourseDeliveryModeHint =>
      'Only class-based courses can have classes. Self-paced: students start right after buying.';

  @override
  String get teacherVideoStatusInitialized => 'Not started';

  @override
  String teacherVideoStatusUploading(String percent) {
    return 'Paused at $percent%';
  }

  @override
  String teacherExerciseTimeLimitRange(int min, int max) {
    return 'Enter a whole number from $min to $max seconds';
  }

  @override
  String teacherExerciseMemoryLimitRange(int min, int max) {
    return 'Enter a whole number from $min to $max MB';
  }

  @override
  String get teacherFinalExplain =>
      'Calculate: takes each student\'s weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.';

  @override
  String get teacherFinalNeedColumns =>
      'The gradebook has no columns yet. Add columns and enter scores before calculating.';

  @override
  String get teacherGradeFinalizeNeedColumns =>
      'Needs at least one grade column';

  @override
  String get teacherGradeGradedStudents => 'graded students';

  @override
  String get teacherGradePartialSave =>
      'New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.';

  @override
  String teacherSubmissionAttemptCount(int count) {
    return '$count attempts';
  }

  @override
  String teacherSubmissionBestScore(String score) {
    return 'best $score';
  }

  @override
  String get teacherAssignmentNotSubmitted => 'not submitted';

  @override
  String get teacherAssignmentNotSubmittedLabel => 'Not submitted';

  @override
  String teacherSubmissionPerStudent(int count) {
    return 'One row per student, showing the latest attempt. $count students submitted.';
  }

  @override
  String teacherSubmissionPerStudentOf(int submitted, int total) {
    return 'One row per student, showing the latest attempt. $submitted/$total students submitted.';
  }

  @override
  String get teacherVideoStatusAborted => 'Cancelled';

  @override
  String get teacherStudentDetailTitle => 'Student';

  @override
  String get teacherStudentGradeAverage => 'Gradebook average';

  @override
  String get teacherStudentJoinedClass => 'Joined class';

  @override
  String get studentReportAction => 'Report';

  @override
  String get studentReportTitleCourse => 'Report course';

  @override
  String get studentReportTitleReview => 'Report review';

  @override
  String get studentReportTitleDiscussion => 'Report post';

  @override
  String get studentReportTitleUser => 'Report user';

  @override
  String get studentReportSubtitle =>
      'Moderators will review it. The reported person won\'t know it was you.';

  @override
  String get studentReportReasonSpam => 'Spam or advertising';

  @override
  String get studentReportReasonInappropriate => 'Inappropriate content';

  @override
  String get studentReportReasonCopyright => 'Copyright violation';

  @override
  String get studentReportReasonHarassment => 'Harassment or abuse';

  @override
  String get studentReportReasonOther => 'Other reason';

  @override
  String get studentReportDescriptionLabel => 'More details';

  @override
  String get studentReportDescriptionHint => 'Optional';

  @override
  String get studentReportSubmit => 'Send report';

  @override
  String get studentReportSent => 'Report sent';

  @override
  String get studentReportDuplicate =>
      'You\'ve already reported this. Track it in Settings → My reports.';

  @override
  String get studentReportFailed => 'Couldn\'t send the report';

  @override
  String get studentMyReportsTitle => 'My reports';

  @override
  String get studentMyReportsEmpty => 'You haven\'t sent any reports';

  @override
  String get studentMyReportsLoadFailed => 'Couldn\'t load reports';

  @override
  String get studentReportTypeCourse => 'Course';

  @override
  String get studentReportTypeReview => 'Review';

  @override
  String get studentReportTypeDiscussion => 'Forum post';

  @override
  String get studentReportTypeUser => 'User';

  @override
  String get studentReportTypeUnknown => 'Content';

  @override
  String get studentReportStatusPending => 'Pending';

  @override
  String get studentReportStatusReviewing => 'In review';

  @override
  String get studentReportStatusResolved => 'Resolved';

  @override
  String get studentReportStatusDismissed => 'Dismissed';

  @override
  String get studentReportStatusUnknown => 'Unknown';

  @override
  String get studentReportDetailTitle => 'Report';

  @override
  String studentReportSentOn(String type, String date) {
    return '$type · sent $date';
  }

  @override
  String get studentReportReasonLabel => 'Reason';

  @override
  String get studentReportDescriptionShort => 'Description';

  @override
  String get studentReportAdminReply => 'Moderator response';

  @override
  String studentReportHandledOn(String date) {
    return 'Handled on $date';
  }

  @override
  String get studentEvalTitle => 'Session reviews';

  @override
  String get studentEvalEntryHint => 'AI feedback after each session';

  @override
  String get studentEvalAvgScore => 'Avg score';

  @override
  String get studentEvalCount => 'Sessions reviewed';

  @override
  String get studentEvalEmptyTitle => 'No reviews yet';

  @override
  String get studentEvalEmptyMessage =>
      'Reviews appear after you finish a video or livestream session.';

  @override
  String get studentEvalSourceVideo => 'Video';

  @override
  String get studentEvalSourceLive => 'Livestream';

  @override
  String studentEvalMinutes(int count) {
    return '$count min';
  }

  @override
  String get studentEvalBandExcellent => 'Excellent';

  @override
  String get studentEvalBandGood => 'Good';

  @override
  String get studentEvalBandAverage => 'Fair';

  @override
  String get studentEvalBandNeedsAttention => 'Needs effort';

  @override
  String get studentEvalDetailTitle => 'Session review';

  @override
  String get studentEvalOverall => 'Overall score';

  @override
  String get studentEvalComponents => 'Breakdown';

  @override
  String get studentEvalFocus => 'Focus';

  @override
  String get studentEvalEngagement => 'Engagement';

  @override
  String get studentEvalComprehension => 'Understanding';

  @override
  String get studentEvalDiscipline => 'Discipline';

  @override
  String get studentEvalNoScore => 'N/A';

  @override
  String get studentEvalFeedback => 'Feedback';

  @override
  String get studentEvalMetrics => 'Metrics';

  @override
  String get studentEvalActiveTime => 'Active time';

  @override
  String studentEvalMinutesOf(int active, int total) {
    return '$active/$total min';
  }

  @override
  String get studentEvalRewinds => 'Rewinds';

  @override
  String get studentEvalLateEarly => 'Late / left early';

  @override
  String studentEvalLateEarlyValue(int late, int early) {
    return '$late min / $early min';
  }

  @override
  String get studentEvalChatMessages => 'Chat messages';

  @override
  String get studentEvalNotFound => 'Review not found';

  @override
  String get studentStreakTitle => 'Learning streak';

  @override
  String get studentStreakOpen => 'Open learning streak';

  @override
  String get studentStreakDaysUnit => 'days';

  @override
  String studentStreakLongest(int days) {
    return 'Current streak · longest $days days';
  }

  @override
  String get studentStreakFreezes => 'Streak freezes';

  @override
  String get studentStreakPrice => 'Price per freeze';

  @override
  String get studentStreakBalance => 'Balance';

  @override
  String get studentStreakFreezeHint =>
      'A freeze keeps your streak when you skip one day.';

  @override
  String studentStreakBuy(String price) {
    return 'Buy 1 freeze · $price';
  }

  @override
  String get studentStreakBought => 'Bought 1 streak freeze';

  @override
  String get studentStreakPurchasePending =>
      'Your previous purchase is processing. Try again shortly.';

  @override
  String studentPayOrderLabel(String code) {
    return 'Order $code';
  }

  @override
  String studentPayCoinLabel(String coins) {
    return 'Buy $coins coins';
  }

  @override
  String get studentPayManualNote =>
      'Use the exact transfer note so the system can match it.';

  @override
  String get studentPayBank => 'Bank';

  @override
  String get studentPayAccountName => 'Holder';

  @override
  String get studentPayMore => 'More options';

  @override
  String get studentPaySaveQr => 'Save QR code';

  @override
  String get studentPaySaveQrFailed => 'Couldn\'t save the QR code';

  @override
  String get studentPayCancelOrder => 'Cancel order';

  @override
  String studentPayCancelTitle(String code) {
    return 'Cancel order $code?';
  }

  @override
  String get studentPayCancelText =>
      'If you already paid, don\'t cancel. Tap \"I\'ve transferred\" instead.';

  @override
  String get studentPayKeepOrder => 'Keep order';

  @override
  String get studentPayVerifying =>
      'This order is being reconciled. Try again later.';

  @override
  String get studentPayNotForSale => 'This course is no longer for sale.';

  @override
  String get studentPayVoucherFirstOrder =>
      'This voucher only works on your first order.';

  @override
  String get studentPayParentOrder =>
      'Your parent created this order, so only they can cancel it.';

  @override
  String get studentPayResultSuccessTitle => 'Payment successful';

  @override
  String get studentPayResultUnlocked => 'Unlocked';

  @override
  String get studentPayResultStartLearning => 'Start learning';

  @override
  String get studentPayResultViewOrder => 'View order';

  @override
  String get studentPayResultProcessingTitle => 'Confirming payment';

  @override
  String get studentPayResultProcessingText =>
      'This usually takes a few minutes. You\'ll be notified when it\'s done.';

  @override
  String get studentPayResultHome => 'Back to home';

  @override
  String get studentPayResultExpiredText =>
      'If you already paid, don\'t pay again. Open the order to check.';

  @override
  String get studentPayResultLateText =>
      'Your payment arrived late. Support will refund you.';

  @override
  String get studentPayResultNewCode => 'New code';

  @override
  String get studentPayResultCancelledTitle => 'Order cancelled';

  @override
  String get studentPayResultCancelledText =>
      'You can order the course again any time.';

  @override
  String get studentPayResultFailedTitle => 'Payment not completed';

  @override
  String get studentPayResultFailedText =>
      'If you already paid, contact support with the order code.';

  @override
  String studentPayResultCoinsText(String coins) {
    return '$coins coins added to your wallet.';
  }

  @override
  String get studentOrdersTitle => 'My orders';

  @override
  String get studentOrdersHint => 'Course orders and payment status';

  @override
  String get studentOrdersAll => 'All';

  @override
  String get studentOrdersAwaiting => 'Awaiting payment';

  @override
  String get studentOrdersCompleted => 'Completed';

  @override
  String get studentOrdersCancelled => 'Cancelled';

  @override
  String get studentOrdersRefunded => 'Refunded';

  @override
  String get studentOrderStatusExpired => 'Expired';

  @override
  String get studentOrderStatusFailed => 'Failed';

  @override
  String studentOrdersItemsMore(String first, String count) {
    return '$first + $count more';
  }

  @override
  String get studentOrdersEmptyTitle => 'No orders yet';

  @override
  String get studentOrdersEmptyText => 'Your course orders will show up here.';

  @override
  String get studentOrdersLoadFailed => 'Couldn\'t load orders';

  @override
  String get studentOrderDetailTitle => 'Order details';

  @override
  String get studentOrderCopyCode => 'Copy order code';

  @override
  String get studentOrderCodeLabel => 'Order code';

  @override
  String get studentOrderCourses => 'Courses';

  @override
  String get studentOrderPayment => 'Payment';

  @override
  String get studentOrderTimeline => 'Timeline';

  @override
  String get studentOrderSubtotal => 'Subtotal';

  @override
  String get studentOrderDiscount => 'Discount';

  @override
  String get studentOrderFee => 'Fee';

  @override
  String get studentOrderMethod => 'Method';

  @override
  String get studentOrderMethodQr => 'VietQR';

  @override
  String get studentOrderMethodBank => 'Bank transfer';

  @override
  String get studentOrderSelfStudy => 'Self-paced';

  @override
  String get studentOrderCreated => 'Order placed';

  @override
  String get studentOrderPaid => 'Payment received';

  @override
  String get studentOrderPayBy => 'Pay by';

  @override
  String get studentOrderCancelledEvent => 'Order cancelled';

  @override
  String get studentOrderContinuePay => 'Continue payment';

  @override
  String get studentOrderRefundNeeded =>
      'Payment arrived late. Support will refund you.';

  @override
  String get studentOrderParentNote => 'Created by your parent';

  @override
  String get studentOrderNotFound => 'Order not found';

  @override
  String get studentOrderCancelDone => 'Order cancelled';

  @override
  String get studentCoinBuyTitle => 'Buy coins';

  @override
  String get studentCoinBuyHistory => 'Coin purchases';

  @override
  String get studentCoinBalanceLabel => 'Current balance';

  @override
  String get studentCoinPickPackage => 'Choose a package';

  @override
  String studentCoinBonus(String amount) {
    return '+$amount bonus coins';
  }

  @override
  String get studentCoinFeatured => 'Popular';

  @override
  String studentCoinDiscount(String percent) {
    return '−$percent%';
  }

  @override
  String get studentCoinPay => 'Pay';

  @override
  String get studentCoinPackagesFailed => 'Couldn\'t load coin packages';

  @override
  String get studentCoinPackagesEmpty => 'No coin packages yet';

  @override
  String get studentCoinPurchaseFailed => 'Couldn\'t start the purchase';

  @override
  String get studentCoinStatusCredited => 'Credited';

  @override
  String get studentCoinHistoryEmpty => 'No coin purchases yet';

  @override
  String get studentCoinHistoryFailed => 'Couldn\'t load coin purchases';

  @override
  String studentCoinHistoryTotal(String coins, String bonus) {
    return '$coins + $bonus coins';
  }

  @override
  String get studentCoinGiftTitle => 'Gift coins';

  @override
  String get studentCoinGiftReceiver => 'Recipient';

  @override
  String get studentCoinGiftPick => 'Choose recipient';

  @override
  String get studentCoinGiftChange => 'Change';

  @override
  String get studentCoinGiftFriend => 'friend';

  @override
  String get studentCoinGiftAmount => 'Coins';

  @override
  String studentCoinGiftRemaining(String balance, String left) {
    return 'Balance $balance · $left left after gifting';
  }

  @override
  String studentCoinGiftInsufficient(String balance) {
    return 'Not enough coins, balance $balance';
  }

  @override
  String get studentCoinGiftMessage => 'Message';

  @override
  String studentCoinGiftSubmit(String amount) {
    return 'Gift $amount coins';
  }

  @override
  String studentCoinGiftConfirmTitle(String amount, String name) {
    return 'Gift $amount coins to $name?';
  }

  @override
  String get studentCoinGiftConfirmText => 'Gifts can\'t be undone.';

  @override
  String get studentCoinGiftConfirm => 'Gift';

  @override
  String studentCoinGiftDoneTitle(String amount) {
    return 'Gifted $amount coins';
  }

  @override
  String studentCoinGiftDoneText(String name) {
    return '$name has received the coins.';
  }

  @override
  String get studentCoinGiftNewBalance => 'New balance';

  @override
  String get studentCoinGiftFailed => 'Couldn\'t send the gift';

  @override
  String get studentCoinGiftFriendsEmpty => 'No friends to gift yet';

  @override
  String get studentCoinGiftFriendsFailed => 'Couldn\'t load friends';

  @override
  String get accountDeleteRowSubtitle => 'Permanently disable this account';

  @override
  String get accountDeleteHeading => 'Delete account permanently';

  @override
  String get accountDeleteEffectsTitle => 'What happens';

  @override
  String get accountDeleteEffectDisabled =>
      'The account is disabled and can no longer sign in.';

  @override
  String get accountDeleteEffectSignedOut =>
      'You are signed out on every device.';

  @override
  String get accountDeleteEffectContent =>
      'Purchased courses, coins and certificates can no longer be accessed.';

  @override
  String get accountDeleteEffectTeacherBalance =>
      'Teachers must withdraw their whole wallet balance and wait for pending withdrawals first.';

  @override
  String get accountDeletePasswordLabel => 'Enter your password to confirm';

  @override
  String get accountDeleteSubmit => 'Delete permanently';

  @override
  String get accountDeleteConfirmTitle => 'Delete account now?';

  @override
  String get accountDeleteConfirmBody =>
      'You cannot restore this account yourself.';

  @override
  String get accountDeleteKeep => 'Keep account';

  @override
  String get accountDeleteConfirmAction => 'Delete';

  @override
  String get accountDeleteWrongPassword => 'Incorrect password';

  @override
  String get accountDeleteHasBalance =>
      'Your wallet still has a balance or a pending withdrawal. Withdraw everything before deleting.';

  @override
  String get accountDeleteFailed =>
      'Could not delete the account. Please try again.';

  @override
  String get privacyRowSubtitle => 'Who sees your profile and leaderboard name';

  @override
  String get privacyProfileSection => 'Who can see your profile';

  @override
  String get privacyProfilePublic => 'Public';

  @override
  String get privacyProfilePublicHint => 'Everyone sees your full profile';

  @override
  String get privacyProfileFriends => 'Friends';

  @override
  String get privacyProfileFriendsHint =>
      'Only friends see everything; others see name and photo';

  @override
  String get privacyProfilePrivate => 'Private';

  @override
  String get privacyProfilePrivateHint => 'Others only see your name and photo';

  @override
  String get privacyProfileHidden => 'Hidden';

  @override
  String get privacyProfileHiddenHint => 'Others cannot open your profile';

  @override
  String get privacyActivitySection => 'Activity status';

  @override
  String get privacyActivityEveryone => 'Everyone';

  @override
  String get privacyActivityFriends => 'Friends only';

  @override
  String get privacyActivityNone => 'No one';

  @override
  String get privacyLeaderboardSection => 'Name on leaderboards';

  @override
  String get privacyLeaderboardName => 'Full name';

  @override
  String get privacyLeaderboardUsername => 'Username';

  @override
  String get privacyLeaderboardAnonymous => 'Anonymous';

  @override
  String get privacyLeaderboardAnonymousHint => 'Shown as “Anonymous learner”';

  @override
  String get privacySaved => 'Saved';

  @override
  String get privacySaveFailed =>
      'Could not save, your previous choice was restored';

  @override
  String get privacyLoadFailed => 'Could not load privacy settings';

  @override
  String lessonResumeFrom(String time) {
    return 'Resume from $time';
  }

  @override
  String lessonWatchedPercent(int percent) {
    return 'Watched $percent%';
  }

  @override
  String get quizNoTimeLimit => 'No time limit';

  @override
  String get quizAnswersHiddenTitle => 'Your teacher hid the answers';

  @override
  String get quizAnswersHiddenBody =>
      'You can only see the score of this attempt.';

  @override
  String get quizReviewAnswered => 'Answered';

  @override
  String get quizReviewSkipped => 'Skipped';

  @override
  String get scheduleSessionCancelled => 'Cancelled';

  @override
  String get scheduleSessionExtra => 'Extra';

  @override
  String get sessionDetailTitle => 'Class session';

  @override
  String get sessionDetailClass => 'Class';

  @override
  String get sessionDetailTeacher => 'Teacher';

  @override
  String get sessionDetailRoom => 'Room';

  @override
  String get sessionDetailTopic => 'Topic';

  @override
  String get sessionDetailNotes => 'Notes';

  @override
  String get sessionDetailAttendance => 'Attendance';

  @override
  String get sessionDetailNotCheckedIn => 'Not checked in';

  @override
  String sessionDetailCheckedInAt(String time) {
    return 'Checked in $time';
  }

  @override
  String sessionDetailAttendedRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sessionDetailCheckIn => 'Check in';

  @override
  String get sessionDetailCheckOut => 'Check out';

  @override
  String get sessionDetailOpenCourse => 'Open course';

  @override
  String get sessionDetailCheckFailed =>
      'Could not record attendance. Please try again.';

  @override
  String get sessionDetailCheckClosed =>
      'Attendance for this session is closed';

  @override
  String get sessionDetailCheckOtherDay =>
      'You can only check in on the session day';

  @override
  String get accountPasswordShow => 'Show password';

  @override
  String get accountPasswordHide => 'Hide password';

  @override
  String get studentCartTitle => 'Cart';

  @override
  String studentCartTitleCount(int count) {
    return 'Cart ($count)';
  }

  @override
  String get studentCartClearTooltip => 'Clear cart';

  @override
  String get studentCartRemoveTooltip => 'Remove from cart';

  @override
  String get studentCartChangeClass => 'Change class';

  @override
  String get studentCartPickClass => 'Choose class';

  @override
  String get studentCartNoClass => 'No class chosen';

  @override
  String get studentCartSelfPaced => 'Self-paced';

  @override
  String studentCartTotalCount(int count) {
    return 'Total · $count courses';
  }

  @override
  String studentCartNeedClass(int count) {
    return 'Choose a class for $count course(s)';
  }

  @override
  String get studentCartCheckout => 'Checkout';

  @override
  String get studentCartClearTitle => 'Clear the cart?';

  @override
  String studentCartClearBody(int count) {
    return '$count courses will be removed from the cart.';
  }

  @override
  String get studentCartClearConfirm => 'Clear all';

  @override
  String get studentCartEmptyTitle => 'Your cart is empty';

  @override
  String get studentCartEmptyBody => 'Add courses to pay for them at once.';

  @override
  String get studentCartLoadError => 'Couldn\'t load the cart';

  @override
  String get studentCartRemoved => 'Removed from cart';

  @override
  String get studentCartActionFailed => 'Couldn\'t update the cart. Try again.';

  @override
  String get studentCartAdded => 'Added to cart';

  @override
  String get studentCartView => 'View cart';

  @override
  String get studentCartAlreadyEnrolled =>
      'You\'re already enrolled in this course';

  @override
  String get studentCartParentBlocked => 'Parent accounts can\'t buy here';

  @override
  String get studentCartTooltip => 'Cart';

  @override
  String studentCartTooltipCount(int count) {
    return 'Cart, $count courses';
  }

  @override
  String get studentCourseAddToCart => 'Add to cart';

  @override
  String get studentCourseBuyNow => 'Buy now';

  @override
  String get studentCourseReport => 'Report';

  @override
  String get studentClassPickerTitle => 'Choose a class';

  @override
  String studentClassPickerSubtitle(String course, int count) {
    return '$course · $count open classes';
  }

  @override
  String studentClassPickerSeats(int count) {
    return '$count seats left';
  }

  @override
  String get studentClassPickerOpen => 'Open';

  @override
  String get studentClassPickerFull => 'Full';

  @override
  String get studentClassPickerJoined => 'Joined';

  @override
  String studentClassPickerFrom(String date) {
    return 'from $date';
  }

  @override
  String get studentClassPickerContinue => 'Continue';

  @override
  String get studentClassPickerEmptyTitle => 'No open classes';

  @override
  String get studentClassPickerEmptyBody =>
      'This course isn\'t taking sign-ups right now.';

  @override
  String get studentClassPickerLoadError => 'Couldn\'t load classes';

  @override
  String get studentClassFull => 'That class is full. Pick another one.';

  @override
  String get studentClassNotOpen =>
      'That class is no longer open. Pick another one.';

  @override
  String get studentCheckoutTitle => 'Confirm order';

  @override
  String get studentCheckoutCourses => 'Courses';

  @override
  String get studentCheckoutEdit => 'Edit';

  @override
  String studentCheckoutClass(String name) {
    return 'Class $name';
  }

  @override
  String get studentCheckoutVoucherLabel => 'Discount code';

  @override
  String get studentCheckoutVoucherHint => 'Enter code';

  @override
  String get studentCheckoutVoucherApply => 'Apply';

  @override
  String get studentCheckoutVoucherRemove => 'Remove';

  @override
  String get studentCheckoutVoucherPick => 'Choose from your vouchers';

  @override
  String studentCheckoutVoucherApplied(String amount) {
    return 'Applied: $amount off';
  }

  @override
  String get studentCheckoutVoucherNotFound => 'This code doesn\'t exist';

  @override
  String get studentCheckoutVoucherExpired => 'This code has expired';

  @override
  String get studentCheckoutVoucherNotStarted => 'This code isn\'t active yet';

  @override
  String get studentCheckoutVoucherInactive => 'This code is turned off';

  @override
  String get studentCheckoutVoucherPoints =>
      'Point vouchers can\'t be used for courses';

  @override
  String studentCheckoutVoucherMin(String amount) {
    return 'Minimum order $amount';
  }

  @override
  String get studentCheckoutVoucherUsedUp => 'This code has run out';

  @override
  String get studentCheckoutVoucherFirstOrder =>
      'This code is only for your first order';

  @override
  String get studentCheckoutNote => 'Note';

  @override
  String get studentCheckoutNoteHint => 'Optional';

  @override
  String get studentCheckoutPayWith => 'Pay with';

  @override
  String get studentCheckoutQr => 'Scan VietQR';

  @override
  String get studentCheckoutQrSub => 'Open your bank app and scan';

  @override
  String get studentCheckoutBank => 'Manual bank transfer';

  @override
  String get studentCheckoutBankSub => 'Enter the account number and message';

  @override
  String get studentCheckoutSubtotal => 'Subtotal';

  @override
  String get studentCheckoutDiscount => 'Discount';

  @override
  String get studentCheckoutTotal => 'Total';

  @override
  String get studentCheckoutTotalShort => 'Total';

  @override
  String get studentCheckoutPlace => 'Place order';

  @override
  String get studentCheckoutPlacing => 'Creating order';

  @override
  String get studentCheckoutInProgress =>
      'You already have an unpaid order for this course. Open it in My orders.';

  @override
  String get studentCheckoutVerifying =>
      'A previous payment is still being checked. Try again later.';

  @override
  String get studentCheckoutNotForSale =>
      'A course in this order is no longer for sale';

  @override
  String get studentCheckoutFailed => 'Couldn\'t create the order. Try again.';

  @override
  String get studentVoucherHubTitle => 'Vouchers';

  @override
  String get studentVoucherHubPublic => 'Public';

  @override
  String get studentVoucherHubSaved => 'Saved';

  @override
  String studentVoucherHubSavedCount(int count) {
    return 'Saved ($count)';
  }

  @override
  String get studentVoucherHubSave => 'Save';

  @override
  String get studentVoucherHubSavedChip => 'Saved';

  @override
  String get studentVoucherHubUnsaveTooltip => 'Remove from saved';

  @override
  String get studentVoucherHubUse => 'Use now';

  @override
  String studentVoucherHubMax(String amount) {
    return 'max $amount';
  }

  @override
  String get studentVoucherHubOff => 'off';

  @override
  String get studentVoucherHubPointsUnit => 'points';

  @override
  String get studentVoucherHubAnyOrder => 'Any order';

  @override
  String studentVoucherHubMinOrder(String amount) {
    return 'Orders from $amount';
  }

  @override
  String get studentVoucherHubFirstOrder => 'First order only';

  @override
  String studentVoucherHubLeft(int count) {
    return '$count left';
  }

  @override
  String studentVoucherHubEnds(String date) {
    return 'Ends $date';
  }

  @override
  String get studentVoucherHubRemoved => 'Voucher no longer exists';

  @override
  String get studentVoucherHubPublicEmpty => 'No public vouchers right now';

  @override
  String get studentVoucherHubSavedEmpty => 'No saved vouchers';

  @override
  String get studentVoucherHubSavedEmptyBody =>
      'Save vouchers in the Public tab to use when buying.';

  @override
  String get studentVoucherHubLoadError => 'Couldn\'t load vouchers';

  @override
  String get studentVoucherHubSavedDone => 'Voucher saved';

  @override
  String get studentVoucherHubUnsavedDone => 'Voucher removed';

  @override
  String get studentVoucherHubNotRemovable =>
      'This voucher was given to you, so it can\'t be removed.';

  @override
  String get studentVoucherHubActionFailed =>
      'Couldn\'t update the voucher. Try again.';

  @override
  String get studentLessonTrial => 'Free preview';

  @override
  String get studentLessonLockNotEnrolled => 'Enroll to unlock';

  @override
  String get studentLessonLockPrevious =>
      'Finish the previous lesson to unlock';

  @override
  String get studentLessonPreviewNote => 'Preview mode: progress isn\'t saved.';

  @override
  String get studentLessonPreviewEmpty => 'This lesson has no preview content.';

  @override
  String get studentCodeTabProblem => 'Problem';

  @override
  String get studentCodeTabCode => 'Code';

  @override
  String studentCodeAutoSaved(String time) {
    return 'Saved $time';
  }

  @override
  String get studentCodeFontSize => 'Font size';

  @override
  String get studentCodeLanguage => 'Language';

  @override
  String get studentCodeRunSamples => 'Run';

  @override
  String get studentCodeRunning => 'Running';

  @override
  String get studentCodeSubmit => 'Submit';

  @override
  String get studentCodeCustomInput => 'Run with custom input';

  @override
  String get studentCodeCustomInputHint => 'Type input…';

  @override
  String get studentCodeRunCustom => 'Run';

  @override
  String studentCodeSampleSummary(int passed, int total) {
    return 'Run · $passed/$total samples correct';
  }

  @override
  String studentCodeSampleLabel(int n) {
    return 'Sample $n';
  }

  @override
  String get studentCodeTime => 'Time';

  @override
  String get studentCodeMemory => 'Memory';

  @override
  String get studentCodeInput => 'Input';

  @override
  String get studentCodeExpected => 'Expected';

  @override
  String get studentCodeActual => 'Actual';

  @override
  String get studentCodeOutput => 'Output';

  @override
  String get studentCodeOutputEmpty => '(no output)';

  @override
  String get studentCodeCompileError => 'Compilation error';

  @override
  String get studentCodeLeaveTitle => 'Leave without submitting?';

  @override
  String get studentCodeLeaveMessage =>
      'Your code is saved on this device but not graded.';

  @override
  String get studentCodeLeaveStay => 'Stay';

  @override
  String get studentCodeLeaveExit => 'Leave';

  @override
  String studentCodeLimits(int time, int memory) {
    return 'Limit $time s · $memory MB';
  }

  @override
  String get studentCodeExamples => 'Examples';

  @override
  String studentCodeDueAt(String time) {
    return 'Due $time';
  }

  @override
  String get studentCodeStartWork => 'Solve';

  @override
  String get studentCodeNoLanguage =>
      'This exercise has no auto-graded language.';

  @override
  String get studentCodeLoadFailed => 'Couldn\'t load the problem';

  @override
  String get studentCodeLastResult => 'View last submission';

  @override
  String get studentCodeErrJudgeBusy =>
      'Your previous submission is still being graded. Try again shortly.';

  @override
  String get studentCodeErrJudgeUnavailable =>
      'The judge is unavailable. Nothing was counted, try again later.';

  @override
  String get studentCodeErrDeadline => 'The deadline has passed.';

  @override
  String get studentCodeErrLateClosed =>
      'The late submission window has closed.';

  @override
  String get studentCodeErrLanguage =>
      'This language isn\'t allowed for this exercise.';

  @override
  String get studentCodeErrNoTests =>
      'This exercise has no tests yet. Tell your teacher.';

  @override
  String get studentCodeErrInvalidCode => 'Code is empty or too long.';

  @override
  String get studentCodeErrArchived =>
      'The class is archived. No more submissions.';

  @override
  String get studentCodeErrPartnerLocked =>
      'This content is temporarily locked.';

  @override
  String get studentCodeErrLessonLocked => 'You can\'t do this exercise yet.';

  @override
  String get studentCodeErrNotFound => 'Exercise not found.';

  @override
  String get studentCodeErrContestEnded => 'Time is up for this contest.';

  @override
  String get studentCodeErrContestNotJoined =>
      'You haven\'t joined this contest.';

  @override
  String get studentCodeErrContestNotActive =>
      'The contest isn\'t open right now.';

  @override
  String get studentCodeErrRateLimited => 'Too fast. Wait a moment.';

  @override
  String get studentCodeErrNetwork =>
      'No connection. Check your network and try again.';

  @override
  String get studentCodeErrSession => 'Your session has expired.';

  @override
  String get studentCodeErrUnknown => 'Something went wrong. Try again later.';

  @override
  String get studentCodeVerdictAccepted => 'Accepted';

  @override
  String get studentCodeVerdictWrongAnswer => 'Wrong Answer';

  @override
  String get studentCodeVerdictTimeLimit => 'Time Limit Exceeded';

  @override
  String get studentCodeVerdictMemoryLimit => 'Memory Limit Exceeded';

  @override
  String get studentCodeVerdictRuntimeError => 'Runtime Error';

  @override
  String get studentCodeVerdictCompilationError => 'Compilation Error';

  @override
  String get studentCodeVerdictPending => 'Judging';

  @override
  String get studentCodeVerdictJudgeUnavailable => 'Judge error';

  @override
  String get studentCodeVerdictNoTests => 'No tests';

  @override
  String get studentCodeVerdictUnknown => 'Unknown';

  @override
  String get studentCodeTestPassed => 'Passed';

  @override
  String get studentCodeTestFailed => 'Wrong';

  @override
  String get studentCodeTestTimeout => 'Too slow';

  @override
  String get studentCodeTestMemory => 'Out of memory';

  @override
  String get studentCodeTestRuntime => 'Crashed';

  @override
  String get studentCodeTestCompile => 'Not compiled';

  @override
  String get studentCodeTestNotRun => 'Not run';

  @override
  String get studentCodeResultTitle => 'Submission result';

  @override
  String studentCodeResultSubtitle(String language, String time) {
    return '$language · submitted $time';
  }

  @override
  String get studentCodeStatScore => 'Score';

  @override
  String get studentCodeStatPassed => 'Tests passed';

  @override
  String get studentCodeStatSlowest => 'Slowest';

  @override
  String studentCodeLatePenalty(int percent) {
    return 'Late −$percent%';
  }

  @override
  String get studentCodeTestcases => 'Test cases';

  @override
  String studentCodeTestTitle(int n) {
    return 'Test $n';
  }

  @override
  String get studentCodeTestHidden => 'Hidden test';

  @override
  String studentCodeMs(int ms) {
    return '$ms ms';
  }

  @override
  String get studentCodeCompileOutput => 'Compiler output';

  @override
  String get studentCodeCompileNote =>
      'Not graded. Fix the error and submit again.';

  @override
  String get studentCodeJudging => 'Judging…';

  @override
  String get studentCodeJudgingHint => 'Usually done within 10 seconds.';

  @override
  String get studentCodeJudgingSlow =>
      'No result yet. Check your submission history in a few minutes.';

  @override
  String get studentCodeJudgeUnavailableNote =>
      'The judge failed. This submission wasn\'t counted, submit again later.';

  @override
  String get studentCodeEditCode => 'Edit code';

  @override
  String get studentCodeLessonPassed => 'Passed';

  @override
  String get studentCodeLessonNotPassed => 'Not passed yet';

  @override
  String get studentCodeHistoryTitle => 'Submission history';

  @override
  String get studentCodeHistoryBest => 'Best score';

  @override
  String get studentCodeHistoryCount => 'Submissions';

  @override
  String studentCodeHistoryTests(int passed, int total) {
    return '$passed/$total tests';
  }

  @override
  String studentCodeHistoryLate(int percent) {
    return 'late −$percent%';
  }

  @override
  String get studentCodeHistoryEmpty => 'No submissions yet';

  @override
  String studentCodeHistoryItemTitle(String time) {
    return 'Submission $time';
  }

  @override
  String get studentCodeViewResult => 'View result';

  @override
  String get studentCodeOpenInEditor => 'Open in editor';

  @override
  String get studentCodeCopy => 'Copy code';

  @override
  String get studentCodeCopied => 'Copied';

  @override
  String studentCodePoints(int score) {
    return '$score pts';
  }

  @override
  String get studentCodeRoomDuration => 'Duration';

  @override
  String get studentCodeRoomMinutes => 'min';

  @override
  String get studentCodeRoomProblems => 'Problems';

  @override
  String get studentCodeRoomMaxScore => 'Max score';

  @override
  String get studentCodeRoomRules => 'Rules';

  @override
  String get studentCodeRoomRule1 =>
      'The clock starts when you tap Start and never pauses.';

  @override
  String get studentCodeRoomRule2 =>
      'Submit as often as you like; your best score per problem counts.';

  @override
  String get studentCodeRoomRule3 =>
      'When time is up the attempt ends automatically.';

  @override
  String get studentCodeRoomStart => 'Start';

  @override
  String get studentCodeRoomTimeLeft => 'Time left';

  @override
  String get studentCodeRoomScore => 'Current score';

  @override
  String get studentCodeRoomProblemList => 'Problems';

  @override
  String get studentCodeRoomSolved => 'Solved';

  @override
  String get studentCodeRoomNotSubmitted => 'Not submitted';

  @override
  String studentCodeRoomProblemMeta(
    String difficulty,
    int points,
    int time,
    int memory,
  ) {
    return '$difficulty · $points pts · $time s · $memory MB';
  }

  @override
  String get studentCodeDifficultyEasy => 'Easy';

  @override
  String get studentCodeDifficultyMedium => 'Medium';

  @override
  String get studentCodeDifficultyHard => 'Hard';

  @override
  String get studentCodeRoomFinish => 'Finish contest';

  @override
  String get studentCodeRoomFinishTitle => 'Finish the contest?';

  @override
  String studentCodeRoomFinishMessage(String time, int count) {
    return '$time left and $count problems not submitted. You can\'t submit after finishing.';
  }

  @override
  String studentCodeRoomFinishMessageAll(String time) {
    return '$time left. You can\'t submit after finishing.';
  }

  @override
  String get studentCodeRoomContinue => 'Keep going';

  @override
  String get studentCodeRoomFinishConfirm => 'Finish';

  @override
  String get studentCodeRoomTimeUp => 'Time is up';

  @override
  String get studentCodeRoomFinished => 'You have finished this contest';

  @override
  String get studentCodeRoomEnter => 'Enter contest room';

  @override
  String get studentCodeAssignmentNotSubmitted => 'Not submitted yet';

  @override
  String studentCodeAssignmentSubmittedAt(String time) {
    return 'Submitted at $time';
  }

  @override
  String get studentCodeQuickKeys => 'Quick keys';

  @override
  String studentCodeInsertKey(String key) {
    return 'Insert $key';
  }

  @override
  String get studentCodeOutputCollapse => 'Collapse';

  @override
  String get studentCodeOutputExpand => 'Expand';

  @override
  String get studentCodeOutputClose => 'Close output';

  @override
  String get teacherArticleBold => 'Bold';

  @override
  String get teacherArticleItalic => 'Italic';

  @override
  String get teacherArticleHeading => 'Heading';

  @override
  String get teacherArticleBullets => 'Bulleted list';

  @override
  String get teacherArticleNumbers => 'Numbered list';

  @override
  String get teacherArticleLink => 'Link';

  @override
  String get teacherArticleImage => 'Image';

  @override
  String get teacherArticleCode => 'Code block';

  @override
  String get teacherArticleCompose => 'Write';

  @override
  String get teacherArticlePreview => 'Preview';

  @override
  String get teacherArticleHelper => 'Select text, then tap a format button';

  @override
  String get teacherArticleInsert => 'Insert';

  @override
  String get teacherArticleUrlInvalid => 'Enter an http(s) link';

  @override
  String get teacherArticleEmpty => 'No content yet.';

  @override
  String get teacherArticleImageFailed => 'Image can\'t be shown';

  @override
  String get teacherContentArticleHint => 'Text with images and code';

  @override
  String get teacherContentVideoHint => 'Upload a video or paste a link';

  @override
  String get teacherContentQuizHint => 'Multiple-choice questions';

  @override
  String get teacherContentExerciseHint => 'Coding or written task';

  @override
  String get teacherContentLivestreamHint => 'Live class';

  @override
  String get teacherAttachTitle => 'Materials';

  @override
  String teacherAttachTitleCount(int count) {
    return 'Materials ($count)';
  }

  @override
  String get teacherAttachEmpty => 'No materials yet.';

  @override
  String get teacherAttachUpload => 'Upload material';

  @override
  String get teacherAttachUploading => 'Uploading…';

  @override
  String get teacherAttachActions => 'Material actions';

  @override
  String get teacherAttachOpen => 'Open';

  @override
  String get teacherAttachOpenFailed => 'Couldn\'t open the file';

  @override
  String get teacherAttachPickFailed => 'Couldn\'t read the file';

  @override
  String get teacherAttachDismiss => 'Remove';

  @override
  String get teacherAttachDeleteTitle => 'Delete material?';

  @override
  String teacherAttachDeleteBody(String name) {
    return '\"$name\" will be removed from the lesson.';
  }

  @override
  String get teacherAttachTypeError =>
      'Only PDF, docx, xlsx, pptx, zip, txt, png, jpg';

  @override
  String get teacherAttachSizeError => 'File is larger than 4 MB';

  @override
  String get teacherAttachNotOwner =>
      'Only the course owner can change materials';

  @override
  String get teacherEvalTitle => 'AI review';

  @override
  String get teacherEvalIntro =>
      'Scores each student\'s focus and engagement and alerts parents on risk.';

  @override
  String get teacherEvalRun => 'Review session';

  @override
  String get teacherEvalRunning => 'Reviewing students…';

  @override
  String get teacherEvalRunningHint => 'This can take a minute.';

  @override
  String get teacherEvalNone => 'No student stayed long enough to review.';

  @override
  String get teacherEvalStudents => 'Students';

  @override
  String teacherEvalSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String get teacherEvalAvg => 'avg score';

  @override
  String get teacherEvalHighRisk => 'high risk';

  @override
  String get teacherEvalNotified => 'parents alerted';

  @override
  String teacherEvalParentsNotified(int count) {
    return '$count parent(s) alerted';
  }

  @override
  String get teacherEvalRiskHigh => 'High risk';

  @override
  String get teacherEvalRiskMedium => 'Medium';

  @override
  String get teacherEvalRiskLow => 'Low';

  @override
  String teacherEvalScore(int score) {
    return '$score pts';
  }

  @override
  String get teacherEvalStrengths => 'Strengths';

  @override
  String get teacherEvalImprove => 'To improve';

  @override
  String get teacherEvalNotEnded => 'The session hasn\'t ended yet';

  @override
  String get teacherErrorRateLimited => 'Too many requests, try again shortly';

  @override
  String get teacherLiveRecSection => 'Recordings';

  @override
  String get teacherLiveRecAuto => 'Automatic';

  @override
  String get teacherLiveRecActions => 'Recording actions';

  @override
  String get teacherLiveRecImport => 'Save to storage';

  @override
  String get teacherLiveRecImporting => 'Importing';

  @override
  String get teacherLiveRecImportDone => 'In storage';

  @override
  String get teacherLiveRecImportFailed => 'Import failed';

  @override
  String get teacherLiveRecImportStarted => 'Importing in the background';

  @override
  String get teacherLiveRecImported => 'Already in storage';

  @override
  String get teacherLiveRecImportBusy => 'Too many imports running, try later';

  @override
  String get teacherLiveRecImportPendingError =>
      'Can\'t delete while importing';

  @override
  String get teacherLiveRecLimit => 'Recording limit reached for this session';

  @override
  String get teacherLiveRecAddLink => 'Add external link';

  @override
  String get teacherLiveRecAddTitle => 'Add external recording';

  @override
  String get teacherLiveRecUrl => 'Video link';

  @override
  String get teacherLiveRecPartField => 'Part (optional)';

  @override
  String get teacherLiveRecPartError => 'Part must be 1–100';

  @override
  String get teacherLiveRecAddAction => 'Add';

  @override
  String get teacherLiveRecDeleteTitle => 'Delete recording?';

  @override
  String teacherLiveRecDeleteBody(String name) {
    return '\"$name\" will be removed from this session.';
  }

  @override
  String get teacherGradeLockedTitle => 'Grades finalized';

  @override
  String get teacherGradeLockedHint => 'Grades and columns can\'t be edited.';

  @override
  String teacherGradeLockedAt(String time) {
    return '$time · can\'t be edited';
  }

  @override
  String get teacherGradeLockedError =>
      'Gradebook is finalized and can\'t be edited';

  @override
  String get teacherClassSubstitute => 'Substitute';

  @override
  String get teacherClassSubstituteSection => 'Substitute teaching';

  @override
  String teacherClassOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String get teacherWalletTabPending => 'Pending';

  @override
  String teacherWalletTabPendingCount(int count) {
    return 'Pending ($count)';
  }

  @override
  String get teacherWalletNoPending => 'No pending orders';

  @override
  String get teacherWalletNoPendingMessage => 'Orders not yet paid show here.';

  @override
  String get teacherWalletPendingNote => 'Not yet added to your balance.';

  @override
  String get teacherWalletStatusProcessing => 'Verifying';

  @override
  String get teacherWalletDirIn => 'Income';

  @override
  String teacherWalletFeeLine(String amount) {
    return 'fee $amount';
  }

  @override
  String teacherWalletFeeBackLine(String amount) {
    return 'fee returned $amount';
  }

  @override
  String studentPayOrderCourses(String count) {
    return '$count courses';
  }

  @override
  String get parentBuyTitle => 'Buy courses for child';

  @override
  String get parentBuyForChildCta => 'Buy for child';

  @override
  String parentBuyFor(String name) {
    return 'Buying for $name';
  }

  @override
  String get parentBuyPickChild => 'Choose a child';

  @override
  String get parentBuyChange => 'Change';

  @override
  String parentBuySelectedCourses(int count, int max) {
    return 'Selected courses ($count/$max)';
  }

  @override
  String get parentBuyNoCourse => 'No course selected yet.';

  @override
  String get parentBuyAddCourse => 'Add course';

  @override
  String get parentBuyAlreadyAdded => 'Already added';

  @override
  String get parentBuySearchHint => 'Search course name';

  @override
  String get parentBuySearchIdle => 'Type to search courses';

  @override
  String get parentBuySearchEmpty => 'No matching course';

  @override
  String get parentBuyRemoveCourse => 'Remove course';

  @override
  String get parentBuySelfPaced => 'Self-paced';

  @override
  String get parentBuyClassMissing => 'Class not chosen';

  @override
  String get parentBuyPickClass => 'Choose class';

  @override
  String get parentBuyChangeClass => 'Change class';

  @override
  String get parentBuyPickClassTitle => 'Choose a class';

  @override
  String get parentBuyPickClassConfirm => 'Choose';

  @override
  String get parentBuyClose => 'Close';

  @override
  String get parentBuyNoOpenClass => 'No open class';

  @override
  String get parentBuyNoOpenClassHint =>
      'This course is not taking enrolments right now.';

  @override
  String parentBuyClassFrom(String date) {
    return 'from $date';
  }

  @override
  String get parentBuyClassFull => 'Full';

  @override
  String parentBuyClassSeats(int count) {
    return '$count seats left';
  }

  @override
  String get parentBuyCouponLabel => 'Discount code';

  @override
  String get parentBuyCouponPlaceholder => 'Enter code';

  @override
  String get parentBuyCouponApply => 'Apply';

  @override
  String parentBuyCouponApplied(String code) {
    return 'Code $code';
  }

  @override
  String get parentBuyCouponHint =>
      'Checked against your child\'s account when ordering';

  @override
  String get parentBuyCouponRemove => 'Remove';

  @override
  String get parentBuyDiscountAtCheckout => 'Applied when ordering';

  @override
  String get parentBuyNoteLabel => 'Note';

  @override
  String get parentBuyNoteHint => 'Optional';

  @override
  String parentBuyMissingClass(int count) {
    return 'Choose a class for $count course(s)';
  }

  @override
  String parentBuyTotalCourses(int count) {
    return 'Total of $count course(s)';
  }

  @override
  String get parentBuyCreateOrder => 'Create order';

  @override
  String get parentBuyEnrolledFree => 'Your child has been enrolled.';

  @override
  String get parentBuyCancelOrder => 'Cancel order';

  @override
  String get parentBuyCancelOrderTitle => 'Cancel this order?';

  @override
  String parentBuyCancelOrderContent(String orderNumber) {
    return 'Order $orderNumber will be cancelled. You can buy again later.';
  }

  @override
  String get parentBuyOrderCancelled => 'Order cancelled.';

  @override
  String parentBuyOrderedByParent(String date) {
    return 'Ordered by parent · $date';
  }

  @override
  String get parentBuyErrorNoPermission =>
      'Your child has not allowed you to pay. Ask them to turn on \"Payment\" for parents.';

  @override
  String get parentBuyErrorEnrolled => 'Your child already takes this course.';

  @override
  String get parentBuyErrorOrderOpen =>
      'Your child already has an unpaid order for this course. Pay it in the Tuition tab.';

  @override
  String get parentBuyErrorClassRequired =>
      'This course is class-based. Choose a class for your child.';

  @override
  String get parentBuyErrorClassFull =>
      'The chosen class just filled up. Choose another class.';

  @override
  String get parentBuyErrorClassNotOpen =>
      'The chosen class is no longer open. Choose another class.';

  @override
  String get parentBuyErrorScheduleConflict =>
      'This class clashes with your child\'s schedule. Choose another class.';

  @override
  String get parentBuyErrorCoupon =>
      'The code is invalid or your child cannot use it.';

  @override
  String get parentBuyErrorCouponUsed => 'Your child has used up this code.';

  @override
  String get parentBuyErrorCouponFirstOrder =>
      'This code is only for your child\'s first order.';

  @override
  String get parentBuyErrorNotForSale =>
      'A course in the order is no longer for sale.';

  @override
  String get parentBuyErrorInProgress =>
      'The previous order is still being created. Please wait a moment.';

  @override
  String get parentBuyErrorIdempotencyMismatch =>
      'This request conflicts with an earlier one. Reload and place the order again.';

  @override
  String get parentBuyErrorVerifying =>
      'A payment is being verified with the bank. Please check again in a few minutes.';

  @override
  String get parentBuyErrorNotPurchaser =>
      'You can only cancel orders you bought for your child.';

  @override
  String get parentBuyErrorNotCancellable =>
      'This order can no longer be cancelled.';

  @override
  String get parentBuyErrorValidation => 'Choose 1 to 10 valid courses.';

  @override
  String get parentBuyErrorGeneric =>
      'Could not complete the order. Please try again.';

  @override
  String get parentChildrenRequestsTitle => 'Requests';

  @override
  String parentLinkPendingSentOn(String date) {
    return 'Sent $date · waiting for your child';
  }

  @override
  String parentLinkRejectedOn(String date) {
    return 'Declined $date';
  }

  @override
  String parentLinkCancelledOn(String date) {
    return 'Cancelled $date';
  }

  @override
  String get parentLinkStatusRejected => 'Declined';

  @override
  String get parentLinkStatusCancelled => 'Cancelled';

  @override
  String get parentLinkResend => 'Resend';

  @override
  String get parentLearnSessionEvalsHint => 'AI review after each lesson';

  @override
  String get parentLearnLiveHint => 'Live, upcoming and past';

  @override
  String get parentEvalListTitle => 'Session reviews';

  @override
  String get parentEvalDetailTitle => 'Session review';

  @override
  String parentEvalTotal(int count) {
    return '$count sessions reviewed';
  }

  @override
  String get parentEvalAverage => 'Avg score';

  @override
  String get parentEvalNeedsAttention => 'High risk';

  @override
  String get parentEvalUnread => 'Not viewed';

  @override
  String get parentEvalRecent => 'Recent';

  @override
  String get parentEvalEmpty =>
      'No reviews yet. A review appears after your child finishes a video or live session.';

  @override
  String get parentEvalLoadMore => 'Load more';

  @override
  String get parentEvalUntitled => 'Session';

  @override
  String get parentEvalSourceVideo => 'Video';

  @override
  String get parentEvalSourceLive => 'Livestream';

  @override
  String get parentEvalRiskHigh => 'High risk';

  @override
  String get parentEvalRiskMedium => 'Medium';

  @override
  String get parentEvalRiskLow => 'Low';

  @override
  String get parentEvalRiskShortHigh => 'High';

  @override
  String get parentEvalRiskShortMedium => 'Medium';

  @override
  String get parentEvalOverall => 'Overall';

  @override
  String get parentEvalRisk => 'Risk';

  @override
  String get parentEvalMinutes => 'Active min';

  @override
  String get parentEvalComponents => 'Breakdown';

  @override
  String get parentEvalFocus => 'Focus';

  @override
  String get parentEvalEngagement => 'Engagement';

  @override
  String get parentEvalComprehension => 'Understanding';

  @override
  String get parentEvalDiscipline => 'Discipline';

  @override
  String get parentEvalHidden => 'Hidden';

  @override
  String get parentEvalComment => 'Comments';

  @override
  String get parentEvalParentActions => 'Suggestions for you';

  @override
  String get parentEvalMetrics => 'Metrics';

  @override
  String get parentEvalLateEarly => 'Late / left early';

  @override
  String parentEvalLateEarlyValue(int late, int early) {
    return '$late / $early min';
  }

  @override
  String get parentEvalChatMessages => 'Chat messages';

  @override
  String get parentEvalRewinds => 'Rewinds';

  @override
  String get parentEvalPauses => 'Pauses';

  @override
  String get parentEvalTabSwitches => 'Tab switches';

  @override
  String get parentEvalNoteLabel => 'Message to your child';

  @override
  String get parentEvalNotePlaceholder => 'Encourage or remind your child';

  @override
  String get parentEvalNoteHint => 'Your child is notified when you save';

  @override
  String get parentEvalNoteSaving => 'Saving…';

  @override
  String parentEvalNoteSavedAt(String time) {
    return 'Saved $time';
  }

  @override
  String parentEvalNoteTooLong(int max) {
    return 'Message is at most $max characters.';
  }

  @override
  String get parentEvalRegenerate => 'Regenerate review';

  @override
  String get parentEvalRegenerateLimitedButton => 'Try again later';

  @override
  String get parentEvalRegenerateLimited =>
      'This review was just regenerated. Please wait a few minutes.';

  @override
  String get parentEvalRegenerated => 'Review regenerated.';

  @override
  String get parentEvalNotFound => 'This review was not found.';

  @override
  String get parentLiveTitle => 'Live sessions';

  @override
  String get parentLiveEmpty => 'Your child has no live sessions yet.';

  @override
  String parentLiveSummarySubtitle(int count) {
    return '$count recent sessions';
  }

  @override
  String get parentLiveStatusLive => 'Live now';

  @override
  String get parentLiveStatusUpcoming => 'Upcoming';

  @override
  String get parentLiveStatusDone => 'Attended';

  @override
  String get parentLiveStatusEnded => 'Ended';

  @override
  String get parentLiveStatusCancelled => 'Cancelled';

  @override
  String get parentLiveViewEval => 'View';

  @override
  String get parentLiveSectionNow => 'Now';

  @override
  String get parentLiveSectionUpcoming => 'Upcoming';

  @override
  String get parentLiveSectionEnded => 'Ended';

  @override
  String get parentLiveHasEvaluation => 'Reviewed';

  @override
  String get parentLiveHasRecording => 'Recording';

  @override
  String get parentLiveUntitled => 'Live session';

  @override
  String get studentPortfolioEmptyTitle => 'No portfolio yet';

  @override
  String get studentPortfolioEmptyMessage =>
      'Build one from your courses and coding work.';

  @override
  String get studentPortfolioCreate => 'Create portfolio';

  @override
  String get studentPortfolioEdit => 'Edit portfolio';

  @override
  String get studentPortfolioLoadFailed => 'Couldn\'t load portfolio';

  @override
  String get studentPortfolioSectionSummary => 'About';

  @override
  String get studentPortfolioSectionContact => 'Contact';

  @override
  String get studentPortfolioSectionProjects => 'Projects';

  @override
  String get studentPortfolioSectionSkills => 'Skills';

  @override
  String get studentPortfolioSectionExperience => 'Experience';

  @override
  String get studentPortfolioSectionCourses => 'Courses';

  @override
  String get studentPortfolioSectionCertificates => 'Certificates';

  @override
  String studentPortfolioUpdatedAt(String date) {
    return 'Updated $date';
  }

  @override
  String get studentPortfolioTabInfo => 'Info';

  @override
  String get studentPortfolioFieldHeadline => 'Headline';

  @override
  String get studentPortfolioFieldSummary => 'About you';

  @override
  String get studentPortfolioFieldFullName => 'Full name';

  @override
  String get studentPortfolioFieldEmail => 'Contact email';

  @override
  String get studentPortfolioFieldLinks => 'Links (one per line)';

  @override
  String get studentPortfolioFieldRequired => 'Required';

  @override
  String studentPortfolioFieldTooLong(String max) {
    return 'At most $max characters';
  }

  @override
  String get studentPortfolioOptional => 'Optional';

  @override
  String get studentPortfolioAddProject => 'Add project';

  @override
  String get studentPortfolioEditProject => 'Edit project';

  @override
  String get studentPortfolioProjectTitle => 'Project name';

  @override
  String get studentPortfolioProjectRole => 'Role';

  @override
  String get studentPortfolioProjectTech => 'Tech stack (comma separated)';

  @override
  String get studentPortfolioProjectHighlights => 'Highlights (one per line)';

  @override
  String get studentPortfolioAddSkill => 'Add skill';

  @override
  String get studentPortfolioSkillHint => 'e.g. SQL';

  @override
  String get studentPortfolioAdd => 'Add';

  @override
  String get studentPortfolioSkillsDefaultGroup => 'Skills';

  @override
  String get studentPortfolioAddExperience => 'Add experience';

  @override
  String get studentPortfolioEditExperience => 'Edit experience';

  @override
  String get studentPortfolioExperienceTitle => 'Title';

  @override
  String get studentPortfolioExperienceDetail => 'Details';

  @override
  String get studentPortfolioEmptyProjects => 'No projects yet';

  @override
  String get studentPortfolioEmptySkills => 'No skills yet';

  @override
  String get studentPortfolioEmptyExperience => 'No experience yet';

  @override
  String studentPortfolioLimitReached(String max) {
    return 'Limit of $max reached';
  }

  @override
  String get studentPortfolioItemEdit => 'Edit';

  @override
  String get studentPortfolioItemDelete => 'Delete';

  @override
  String get studentPortfolioSaved => 'Portfolio saved';

  @override
  String get studentPortfolioSaveFailed => 'Couldn\'t save portfolio';

  @override
  String get studentPortfolioFixErrors =>
      'Fill in headline, about and full name';

  @override
  String get studentPortfolioDiscardTitle => 'Discard changes?';

  @override
  String get studentPortfolioDiscardMessage => 'Unsaved changes will be lost.';

  @override
  String get studentPortfolioDiscard => 'Discard';

  @override
  String get studentPortfolioKeepEditing => 'Keep editing';

  @override
  String get studentPortfolioAssistantTitle => 'Portfolio assistant';

  @override
  String get studentPortfolioAssistantOpen => 'AI assistant';

  @override
  String get studentPortfolioAssistantIntroTitle =>
      'Portfolio writing assistant';

  @override
  String get studentPortfolioAssistantIntroText =>
      'Ask for help with your intro, projects and skills.';

  @override
  String get studentPortfolioAssistantPromptIntro => 'Write my intro';

  @override
  String get studentPortfolioAssistantPromptProjects => 'Describe my projects';

  @override
  String get studentPortfolioAssistantPromptSkills => 'Suggest skills';

  @override
  String get studentPortfolioAssistantInputHint => 'Ask the assistant…';

  @override
  String get studentPortfolioAssistantSend => 'Send';

  @override
  String get studentPortfolioAssistantApply => 'Apply to draft';

  @override
  String get studentPortfolioAssistantSuggestion => 'Suggested portfolio';

  @override
  String studentPortfolioAssistantQuota(String remaining, String limit) {
    return '$remaining/$limit requests left';
  }

  @override
  String studentPortfolioAssistantResetAt(String time) {
    return 'Resets at $time';
  }

  @override
  String get studentPortfolioAssistantLimited => 'Out of requests';

  @override
  String studentPortfolioAssistantLimitedUntil(String time) {
    return 'Available again at $time';
  }

  @override
  String get studentPortfolioAssistantUnavailable =>
      'AI assistant is unavailable right now';

  @override
  String get studentPortfolioAssistantFailed => 'Couldn\'t send, try again';

  @override
  String studentCodeErrRateLimitedWait(int seconds) {
    return 'Run limit reached. Try again in $seconds s.';
  }

  @override
  String get studentCodeReplaceTitle => 'Replace current code?';

  @override
  String get studentCodeReplaceMessage =>
      'The code in the editor will be replaced by this submission.';

  @override
  String get studentCodeReplaceConfirm => 'Replace';

  @override
  String studentCodeLanguageUnavailable(String language) {
    return 'This exercise no longer allows $language.';
  }

  @override
  String studentPayRecheckIn(String time) {
    return 'Check again in $time';
  }

  @override
  String get studentCoinGiftUncertain =>
      'Not sure the gift went through. Check your balance before sending again.';

  @override
  String studentAiActionSentTo(String name) {
    return 'Messaged $name';
  }

  @override
  String get studentAiActionSent => 'Message sent';

  @override
  String get studentAiActionSentToast => 'Message sent';

  @override
  String get studentAiActionSendFailed => 'Couldn\'t send. Try again.';

  @override
  String get studentAiActionDraftHint =>
      'Drafted by the assistant. You can edit it before sending.';

  @override
  String get studentAiActionMessageLabel => 'Message';

  @override
  String get studentAiActionSendVia =>
      'Sent as a direct message to the teacher';

  @override
  String get studentAiActionSend => 'Send';

  @override
  String get studentAiActionSending => 'Sending';

  @override
  String get studentAiActionOpenDenied => 'You don\'t have access to this yet';

  @override
  String get studentAiActionOpenNotFound =>
      'This content is no longer available';

  @override
  String get studentAiActionOpenFailed => 'Couldn\'t open it. Try again.';

  @override
  String get teacherGradeLeftClass => 'Left class';

  @override
  String get teacherCoursesEditOnWeb => 'Create and edit courses on the web.';

  @override
  String get studentLessonPreviewFailed =>
      'Couldn\'t load the preview content.';

  @override
  String get studentCheckoutVoucherMinNotMet =>
      'The order is below this code\'s minimum';

  @override
  String get studentCheckoutVoucherPaymentMethod =>
      'This code can\'t be used with this payment method';

  @override
  String get studentCheckoutVoucherUserLimit => 'You\'ve used up this code';

  @override
  String get studentCheckoutVoucherNotApplicable =>
      'This code doesn\'t apply to this order';

  @override
  String get studentCheckoutVoucherInvalid => 'Invalid discount code';

  @override
  String get studentCoinGiftSelf => 'You can\'t gift coins to yourself';

  @override
  String get studentCoinGiftInvalidAmount =>
      'The gift amount must be greater than 0';

  @override
  String get studentCoinGiftNotEnough => 'Not enough coins to gift';

  @override
  String get studentCoinGiftReceiverNotFound =>
      'Recipient not found or the account is locked';

  @override
  String studentQuizAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left',
      one: '1 attempt left',
    );
    return '$_temp0';
  }

  @override
  String get studentQuizAttemptsUnlimited => 'Unlimited attempts';

  @override
  String get accountDeleteOtpHint =>
      'This Google/Facebook account has no password. Send a confirmation code to your email, then enter the 6 digits.';

  @override
  String get accountDeleteOtpSend => 'Send code';

  @override
  String get accountDeleteOtpResend => 'Resend code';

  @override
  String accountDeleteOtpSent(int minutes) {
    return 'Code sent to your email, valid for $minutes min.';
  }

  @override
  String get accountDeleteOtpLabel => '6-digit code';

  @override
  String get accountDeleteOtpInvalid => 'Incorrect code';

  @override
  String get accountDeleteOtpExpired =>
      'The code expired or was not sent. Get a new code.';

  @override
  String get accountDeleteOtpTooManyAttempts =>
      'Too many wrong tries. Get a new code.';

  @override
  String get accountDeleteOtpRateLimited =>
      'You requested too many codes. Try again in a few minutes.';

  @override
  String get accountDeleteOtpUnavailable =>
      'Couldn\'t send the code. Please try again later.';

  @override
  String get accountDeleteUsePassword =>
      'This account has a password: confirm with your password.';

  @override
  String get accountDeleteUseOtp =>
      'This account has no password: confirm with the code sent to your email.';

  @override
  String get teacherReminderGroupBeforeStart => 'Remind before start time';

  @override
  String get teacherReminderGroupNotSent => 'Not sent yet';

  @override
  String get teacherReminderNotSentHint =>
      'Settings are saved, but the system doesn\'t send this reminder yet';

  @override
  String get teacherReminderOff => 'Off';

  @override
  String teacherReminderBeforeList(String offsets) {
    return '$offsets before';
  }

  @override
  String teacherReminderOffsetMinutes(int count) {
    return '$count min';
  }

  @override
  String teacherReminderOffsetHours(int count) {
    return '$count hr';
  }

  @override
  String teacherReminderOffsetDays(int count) {
    return '$count day';
  }

  @override
  String get teacherReminderSheetClass => 'Class session reminders';

  @override
  String get teacherReminderSheetLivestream => 'Livestream reminders';

  @override
  String get teacherReminderSheetHint => 'Choose one or more times';

  @override
  String get teacherReminderSave => 'Save';

  @override
  String get teacherReminderSaveFailed =>
      'Couldn\'t save, previous settings restored';

  @override
  String get teacherReminderFooter =>
      'Reminders appear in the app\'s notification inbox. New times take effect in about 1 minute.';

  @override
  String get studentAbsenceTitle => 'Absence requests';

  @override
  String get studentAbsenceAccountHint =>
      'Requests sent by you or your parents';

  @override
  String get studentAbsenceRequestAction => 'Request absence';

  @override
  String get studentAbsenceSection => 'Absence request';

  @override
  String get studentAbsenceRowTitle => 'Absence request';

  @override
  String get studentAbsenceSessionLabel => 'Session';

  @override
  String get studentAbsenceTimeLabel => 'Time';

  @override
  String get studentAbsenceReasonLabel => 'Reason';

  @override
  String get studentAbsenceReasonHint =>
      'E.g. I have a fever and can\'t attend this session';

  @override
  String get studentAbsenceReasonRequired => 'Enter a reason';

  @override
  String studentAbsenceReasonTooLong(int max) {
    return 'Reason can be at most $max characters';
  }

  @override
  String get studentAbsenceParentNotified =>
      'Linked parents will be notified about this request.';

  @override
  String get studentAbsenceSubmit => 'Send request';

  @override
  String get studentAbsenceSubmitAnyway => 'Send anyway';

  @override
  String get studentAbsenceCreatedNotice =>
      'Request sent, waiting for the teacher to review';

  @override
  String get studentAbsenceFiledByParent => 'Sent by parent';

  @override
  String get studentAbsenceDetailTitle => 'Request details';

  @override
  String get studentAbsenceRequesterLabel => 'Sent by';

  @override
  String get studentAbsenceRequesterSelf => 'You';

  @override
  String studentAbsenceRequesterParent(String name) {
    return 'Parent ($name)';
  }

  @override
  String get studentAbsenceStatusLabel => 'Status';

  @override
  String get studentAbsenceReviewNoteLabel => 'Teacher\'s note';

  @override
  String get studentAbsenceParentOnlyCancel =>
      'This request was sent by your parent. Only they can cancel it.';

  @override
  String studentAbsenceCancelConfirmBody(String session) {
    return '$session. The teacher will no longer see this request.';
  }

  @override
  String get studentAbsenceEmptyTitle => 'No requests yet';

  @override
  String get studentAbsenceEmptyBody =>
      'To skip a session, open it in your schedule and tap \"Request absence\".';

  @override
  String get studentAbsenceErrorNotRequester =>
      'This request was sent by your parent, only they can cancel it.';

  @override
  String get studentAbsenceErrorConfirmRequired =>
      'Your absence numbers just changed. Review the warning, then tap \"Send anyway\".';

  @override
  String get studentAbsenceErrorNotStudent =>
      'This feature is only for students.';

  @override
  String get studentAbsenceErrorDuplicate =>
      'You already have a pending request for this session.';

  @override
  String get studentAbsenceErrorSessionNotFound =>
      'This session isn\'t in any of your classes.';

  @override
  String get absenceWarningTitleSelf => 'You\'ve missed quite a few sessions';

  @override
  String absenceWarningTitleChild(String name) {
    return '$name has missed quite a few sessions';
  }

  @override
  String get absenceWarningTitleChildGeneric =>
      'Your child has missed quite a few sessions';

  @override
  String absenceWarningMonthly(int month, int count) {
    return 'Month $month: this will be absence number $count';
  }

  @override
  String absenceWarningClassRate(int absences, int sessions, int percent) {
    return 'This class: $absences/$sessions sessions missed ($percent%)';
  }

  @override
  String absenceWarningConsecutive(int count) {
    return 'This class: $count absences in a row';
  }

  @override
  String get absenceWarningFooter =>
      'You can still send it; the teacher will see these numbers.';

  @override
  String get teacherStartNowAction => 'Teach now';

  @override
  String get teacherStartNowOpenRoom => 'Join open room';

  @override
  String get teacherStartNowSubtitle =>
      'Create a session that starts now and open the class live room.';

  @override
  String get teacherStartNowDuration => 'Duration';

  @override
  String teacherStartNowMinutes(int count) {
    return '$count min';
  }

  @override
  String teacherStartNowHours(int count) {
    return '$count h';
  }

  @override
  String get teacherStartNowTopic => 'Topic (optional)';

  @override
  String teacherStartNowWindow(String start, String end) {
    return 'From $start to $end today. Students are notified when the room opens.';
  }

  @override
  String get teacherStartNowSubmit => 'Start and join room';

  @override
  String get teacherStartNowRetry => 'Try again';

  @override
  String get teacherStartNowOverlapTitle => 'Schedule conflict';

  @override
  String get teacherStartNowRoomNotOpenTitle => 'Room not open yet';

  @override
  String get teacherStartNowRoomNotOpen =>
      'The session was created. Try again in a few seconds.';

  @override
  String get teacherStartNowTooLate =>
      'It is too close to midnight to start a session now. Schedule it for tomorrow.';

  @override
  String get teacherStartNowClassNotActive =>
      'This class is not active yet, so the room cannot be opened.';

  @override
  String get teacherStartNowNoTeacher =>
      'This class has no teacher yet, so the room cannot be opened. Assign a teacher to the class.';

  @override
  String get teacherTodoTitle => 'Assignment to-do';

  @override
  String get teacherTodoScopeMe => 'Mine';

  @override
  String get teacherTodoScopeOrg => 'Whole organization';

  @override
  String get teacherTodoExtensions => 'Extension requests';

  @override
  String get teacherTodoAwaiting => 'Awaiting finalization';

  @override
  String get teacherTodoOverdue => 'Overdue with missing work';

  @override
  String get teacherTodoDueSoon => 'Due within 48 hours';

  @override
  String get teacherTodoStuck => 'Stuck or failed grading';

  @override
  String get teacherTodoUnpublished => 'Drafts and scheduled';

  @override
  String teacherTodoMore(int count) {
    return '$count more';
  }

  @override
  String get teacherTodoEmptyTitle => 'Nothing left to do';

  @override
  String get teacherTodoEmptyText =>
      'Assignments in your classes are graded, finalized and on schedule.';

  @override
  String teacherTodoExtensionTitle(String name, String date) {
    return '$name asks until $date';
  }

  @override
  String teacherTodoAwaitingSub(int count) {
    return '$count awaiting finalization';
  }

  @override
  String teacherTodoManualSub(int count) {
    return '$count need manual grading';
  }

  @override
  String teacherTodoDue(String date) {
    return 'due $date';
  }

  @override
  String teacherTodoMissingSub(int count) {
    return '$count not submitted';
  }

  @override
  String teacherTodoSubmittedSub(int submitted, int total) {
    return '$submitted/$total submitted';
  }

  @override
  String teacherTodoStuckSub(int count) {
    return '$count pending too long';
  }

  @override
  String teacherTodoJudgeErrorSub(int count) {
    return '$count grading errors';
  }

  @override
  String get teacherTodoDraft => 'draft, not published';

  @override
  String teacherTodoScheduled(String date) {
    return 'scheduled for $date';
  }

  @override
  String get teacherTodoActionView => 'View';

  @override
  String get teacherTodoActionFinalize => 'Finalize';

  @override
  String get teacherTodoActionHandle => 'Handle';

  @override
  String get teacherTodoActionRemind => 'Remind';

  @override
  String get teacherTodoActionRegrade => 'Regrade';

  @override
  String get teacherTodoExtSheetTitle => 'Extension request';

  @override
  String teacherTodoExtSheetMessage(
    String name,
    String assignment,
    String date,
  ) {
    return '$name asks to extend $assignment until $date.';
  }

  @override
  String teacherTodoExtReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get teacherTodoExtNote => 'Note to the student (optional)';

  @override
  String get teacherTodoExtApprove => 'Approve';

  @override
  String get teacherTodoExtReject => 'Reject';

  @override
  String get teacherTodoExtApproved => 'Extension approved';

  @override
  String get teacherTodoExtRejected => 'Extension rejected';

  @override
  String get teacherTodoFinalizeTitle => 'Finalize grades';

  @override
  String get teacherTodoFinalizeModeAccepted => 'Fully passed';

  @override
  String get teacherTodoFinalizeModeAuto => 'All auto-graded';

  @override
  String teacherTodoFinalizePreview(int count) {
    return '$count students will be finalized';
  }

  @override
  String teacherTodoFinalizeKept(int count) {
    return '$count keep the manually entered grade';
  }

  @override
  String teacherTodoFinalizeSkipped(int count) {
    return '$count skipped (manual grading, not graded yet, not passed or already final)';
  }

  @override
  String get teacherTodoFinalizeNone =>
      'Nothing can be finalized in this mode.';

  @override
  String get teacherTodoFinalizeConfirm => 'Finalize';

  @override
  String teacherTodoFinalizeDone(int count) {
    return 'Finalized grades for $count students';
  }

  @override
  String teacherTodoRemindDone(int count) {
    return 'Reminded $count students';
  }

  @override
  String teacherTodoRemindSkipped(int count) {
    return '$count skipped, reminded recently';
  }

  @override
  String teacherTodoRegradeDone(int count) {
    return 'Queued $count submissions for regrading.';
  }

  @override
  String get teacherTodoRegradeQueued => 'Grading will run in a few minutes.';

  @override
  String teacherTodoRegradeFinalized(int count) {
    return '$count finalized grades will not change; review them.';
  }

  @override
  String teacherTodoSumExtensions(int count) {
    return '$count extension requests';
  }

  @override
  String teacherTodoSumOverdue(int count) {
    return '$count overdue';
  }

  @override
  String teacherTodoSumAwaiting(int count) {
    return '$count awaiting finalization';
  }

  @override
  String teacherTodoSumStuck(int count) {
    return '$count stuck grading';
  }

  @override
  String get parentLinkDobLabel => 'Child\'s date of birth';

  @override
  String get parentLinkDobHint => 'Tap to choose a date';

  @override
  String get parentLinkDobHelper =>
      'Replaces the date on your child\'s profile when they accept. Children under 18 can\'t turn off your access or unlink on their own.';

  @override
  String get parentLinkDobRequired =>
      'Please choose your child\'s date of birth.';

  @override
  String get parentLinkResendNeedsDob =>
      'This old request has no date of birth. Send a new request with your child\'s date of birth.';

  @override
  String studentFamilyRequestDob(String date) {
    return 'Date of birth your parent entered: $date. Accepting replaces the date on your profile; if it\'s wrong, decline.';
  }

  @override
  String get studentFamilyManagedByParent =>
      'You\'re under 18, so only your parent can unlink.';

  @override
  String get studentFamilyErrorMinorCannotUnlink =>
      'You\'re under 18, so you can\'t unlink yourself. Talk to your parent so they can unlink.';

  @override
  String get studentFamilyErrorMinorPermissionsLocked =>
      'You\'re under 18, so you can\'t turn off your parent\'s access.';

  @override
  String get studentFamilyErrorInvalidStudentDob =>
      'Invalid date of birth: your child must be 3 to 30 years old.';

  @override
  String get profileDobLockedHelper =>
      'You\'re linked with a parent, so you can\'t change your date of birth. If it\'s wrong, ask your parent or an admin.';

  @override
  String get studentLearningStreakDaysInRow => 'days in a row';

  @override
  String studentLearningStreakLongest(int count) {
    return 'Longest $count';
  }

  @override
  String studentLearningStreakSemantics(int current, int longest) {
    return '$current days in a row, longest $longest';
  }

  @override
  String get studentLearningStreakToday => 'Today';

  @override
  String get studentLearningStreakWeekdayPattern => 'E';

  @override
  String studentLearningStreakDayActive(String day) {
    return '$day: studied';
  }

  @override
  String studentLearningStreakDayInactive(String day) {
    return '$day: not studied';
  }

  @override
  String get studentLearningStreakWhatCounts => 'What counts as a study day?';

  @override
  String studentLearningStreakWhatCountsBody(String activities) {
    return 'Any of these: $activities. One is enough for the day.';
  }

  @override
  String get studentLearningStreakActivityLesson =>
      'work on a lesson or watch its video';

  @override
  String get studentLearningStreakActivitySession => 'open the lesson player';

  @override
  String get studentLearningStreakActivitySubmission => 'submit an assignment';

  @override
  String get studentLearningStreakActivityLive => 'join a live session';

  @override
  String get studentLearningStreakActivityAttendance =>
      'attend a class session';

  @override
  String get studentLearningStreakAtRiskTitle => 'You haven\'t studied today';

  @override
  String studentLearningStreakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day',
      one: '1-day',
    );
    return 'Do any one activity before midnight to keep your $_temp0 streak.';
  }

  @override
  String studentLearningStreakGentle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'You\'ve been away for $_temp0. A short lesson today starts a new streak.';
  }

  @override
  String get studentLearningStreakStrongTitle => 'Long time no see';

  @override
  String studentLearningStreakStrongBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'It\'s been $_temp0 since you last studied. Pick up where you left off, 10 minutes is enough.';
  }

  @override
  String get studentLearningStreakStudyNow => 'Study now';

  @override
  String studentLearningStreakHomeAtRiskTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day',
      one: '1-day',
    );
    return 'Your $_temp0 streak is about to break';
  }

  @override
  String get studentLearningStreakHomeAtRiskSubtitle =>
      'Study one lesson before midnight to keep it';

  @override
  String get studentQuizHistoryTitle => 'Quiz history';

  @override
  String get studentQuizHistoryAccountHint =>
      'Scores and results of your quiz attempts';

  @override
  String get studentQuizHistoryFilterAll => 'All';

  @override
  String get studentQuizHistoryFilterOfficial => 'Official';

  @override
  String get studentQuizHistoryFilterPractice => 'Practice';

  @override
  String get studentQuizHistoryPassed => 'Passed';

  @override
  String get studentQuizHistoryFailed => 'Not passed';

  @override
  String get studentQuizHistoryInProgress => 'In progress';

  @override
  String get studentQuizHistoryStandalone => 'Standalone quiz';

  @override
  String studentQuizHistoryToday(String time) {
    return 'today $time';
  }

  @override
  String studentQuizHistoryMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String studentQuizHistorySeconds(int seconds) {
    return '$seconds sec';
  }

  @override
  String get studentQuizHistoryEmptyTitle => 'No quizzes yet';

  @override
  String get studentQuizHistoryEmptyBody =>
      'Quizzes in your lessons will show up here after you take them.';

  @override
  String get studentQuizHistoryEmptyFiltered =>
      'No attempts match this filter yet.';

  @override
  String get studentQuizHistoryErrorTitle => 'Couldn\'t load your history';

  @override
  String get studentQuizHistoryErrorBody =>
      'Check your connection and try again.';

  @override
  String get studentQuizHistoryRetry => 'Try again';

  @override
  String get studentQuizHistoryLoadMore => 'Load more';

  @override
  String get studentQuizHistoryLoadMoreFailed =>
      'Couldn\'t load more. Tap to retry';

  @override
  String studentLearningStreakFreezeScope(int count) {
    return 'Streak freezes apply to your coin-reward streak (currently $count days), not to the learning streak above.';
  }

  @override
  String get parentAiTitle => 'Assistant';

  @override
  String get parentAiOpen => 'Ask the assistant';

  @override
  String parentAiEmptyTitle(String name) {
    return 'Ask about $name\'s learning';
  }

  @override
  String get parentAiEmptyBody =>
      'The assistant only sees what your child allows you to view: schedule, scores, attendance, homework, tuition.';

  @override
  String get parentAiSuggestWeek => 'How is my child doing this week?';

  @override
  String get parentAiSuggestHomework => 'Any homework not submitted yet?';

  @override
  String get parentAiSuggestFeedback =>
      'What did the teacher say about the latest session?';

  @override
  String get parentAiSuggestTuition => 'Any tuition due this month?';

  @override
  String parentAiAskingAbout(String name) {
    return 'Asking about $name';
  }

  @override
  String get parentAiChangeChild => 'Change child';

  @override
  String get parentAiInputHint => 'Ask about your child\'s learning…';

  @override
  String parentAiThinking(String name) {
    return 'Checking $name\'s scores and homework…';
  }

  @override
  String get parentAiPickChildTitle => 'Which child?';

  @override
  String get parentAiPickChildSubtitle =>
      'Switching child starts a new conversation.';

  @override
  String get parentAiPickChildConfirm => 'Select';

  @override
  String parentAiEntryTitle(String name) {
    return 'Ask the assistant about $name';
  }

  @override
  String get parentAiEntrySubtitle =>
      'Weekly summary, missing homework, feedback, tuition';

  @override
  String get parentAiActionSentNote => 'Note sent';

  @override
  String get parentAiActionSentEvent => 'Added to calendar';

  @override
  String get parentAiActionNoteToast => 'Note sent to the teacher';

  @override
  String get parentAiActionEventToast => 'Added to your calendar';

  @override
  String get parentAiActionContentLabel => 'Message';

  @override
  String get parentAiActionSendToChild => 'Sent as a message to your child';

  @override
  String get parentAiActionSendToTeacher => 'Sent as a message to the teacher';

  @override
  String get parentAiActionNoteTitle => 'Note for the teacher';

  @override
  String parentAiActionNoteMax(int max) {
    return 'Up to $max characters';
  }

  @override
  String get parentAiActionEventTitle => 'Add to personal calendar';

  @override
  String get parentAiActionEventSubtitle => 'Only you can see this event.';

  @override
  String get parentAiActionEventName => 'Title';

  @override
  String get parentAiActionEventDate => 'Date';

  @override
  String get parentAiActionEventFrom => 'From';

  @override
  String get parentAiActionEventTo => 'To';

  @override
  String get parentAiActionEventNote => 'Note';

  @override
  String get parentAiActionEventAdd => 'Add';

  @override
  String get parentAiActionEventInvalidTime =>
      'End time must be after start time';

  @override
  String get parentAiActionDenied => 'You no longer have access to this';

  @override
  String get parentAiActionProgressRevoked =>
      'Your child has turned off progress sharing';

  @override
  String teacherLeaveTabReview(int count) {
    return 'To review ($count)';
  }

  @override
  String get teacherLeaveTabMine => 'Mine';

  @override
  String get teacherLeaveReviewEmpty => 'No requests to review';

  @override
  String get teacherLeaveReviewUnknownTeacher => 'Teacher';

  @override
  String teacherLeaveReviewSubstituteShort(String name) {
    return 'substitute: $name';
  }

  @override
  String get teacherLeaveReviewYou => 'You';

  @override
  String get teacherLeaveReviewNoSubstitute => 'No substitute';

  @override
  String get teacherLeaveReviewProposedSub => 'Suggested by the requester';

  @override
  String get teacherLeaveReviewProposed => 'Suggested substitute';

  @override
  String get teacherLeaveReviewSubstituteTitle => 'Substitute';

  @override
  String get teacherLeaveReviewSentAt => 'Sent at';

  @override
  String get teacherLeaveReviewApprove => 'Approve';

  @override
  String get teacherLeaveReviewApproveTitle => 'Approve this leave request?';

  @override
  String teacherLeaveReviewApproveWith(String name) {
    return 'Substitute: $name';
  }

  @override
  String get teacherLeaveReviewApproveWithout =>
      'No substitute; the session stays with the class\'s other teachers.';

  @override
  String get teacherLeaveReviewNoteOptional => 'Note (optional)';

  @override
  String get teacherLeaveReviewApproved => 'Request approved';

  @override
  String get teacherLeaveReviewReject => 'Reject';

  @override
  String get teacherLeaveReviewRejectTitle => 'Reject request';

  @override
  String get teacherLeaveReviewRejectSub => 'The teacher will see this note';

  @override
  String get teacherLeaveReviewRejectNote => 'Note';

  @override
  String get teacherLeaveReviewRejectNoteRequired =>
      'Enter a reason for rejecting';

  @override
  String get teacherLeaveReviewRejected => 'Request rejected';

  @override
  String get teacherLeaveReviewNoteTitle => 'Reviewer note';

  @override
  String get teacherLeaveReviewSelf =>
      'You can\'t review your own leave request.';

  @override
  String get teacherLeaveReviewErrForbidden =>
      'Only the class owner, primary teacher or organization admin can review this request.';

  @override
  String get teacherLeaveReviewErrNotFound => 'Leave request not found.';

  @override
  String get teacherLeaveReviewErrNotPending =>
      'This request was already handled or withdrawn. Refresh to see its status.';

  @override
  String get teacherLeaveReviewErrClassArchived =>
      'The class is archived, so the request can\'t be approved. You can still reject it.';

  @override
  String get teacherLeaveReviewErrSessionCancelled =>
      'The session was cancelled, so the request can\'t be approved. Reject it instead.';

  @override
  String get teacherLeaveReviewErrSessionEnded =>
      'The session has ended, so the request can\'t be approved. Reject it instead.';

  @override
  String get teacherLeaveReviewErrHasSubstitute =>
      'Someone else is already substituting this session. Change the session\'s substitute first.';

  @override
  String get teacherLeaveReviewErrSubstituteBusy =>
      'The substitute has another session at this time. Choose someone else.';

  @override
  String get teacherLeaveReviewErrInvalidSubstitute =>
      'The substitute must be another teacher in the class\'s organization.';

  @override
  String teacherInsightTabAttention(int count) {
    return 'Needs attention ($count)';
  }

  @override
  String get teacherInsightTabAll => 'All';

  @override
  String get teacherInsightAllClasses => 'All classes';

  @override
  String get teacherInsightNoAlerts => 'No students need attention';

  @override
  String get teacherInsightLevelHigh => 'High';

  @override
  String get teacherInsightLevelMedium => 'Medium';

  @override
  String get teacherInsightLevelNone => 'OK';

  @override
  String get teacherInsightGroupHigh => 'High level';

  @override
  String get teacherInsightGroupMedium => 'Medium level';

  @override
  String get teacherInsightSignalAbsent => 'Repeated absences';

  @override
  String get teacherInsightSignalMissed => 'Missed assignments';

  @override
  String get teacherInsightSignalScoreDrop => 'Score drop';

  @override
  String get teacherInsightSignalInactive => 'Not studying';

  @override
  String get teacherInsightSignalAi => 'AI: needs attention';

  @override
  String get teacherInsightSignalNoParent => 'No parent linked';

  @override
  String teacherInsightRowMetrics(
    String attendance,
    String submission,
    String score,
  ) {
    return 'attendance $attendance · submitted $submission · avg $score';
  }

  @override
  String get teacherInsightAttendance => 'Attendance';

  @override
  String get teacherInsightSubmission => 'Submitted';

  @override
  String get teacherInsightAvgScore => 'Avg score';

  @override
  String get teacherInsightStreak => 'Day streak';

  @override
  String get teacherInsightTabAlerts => 'Alerts';

  @override
  String get teacherInsightTabAssignments => 'Assignments';

  @override
  String get teacherInsightTabAttendance => 'Attendance';

  @override
  String get teacherInsightTabGrades => 'Grades';

  @override
  String get teacherInsightTabAi => 'AI evaluations';

  @override
  String teacherInsightJoined(String date) {
    return 'joined $date';
  }

  @override
  String teacherInsightLastActive(String date) {
    return 'last studied $date';
  }

  @override
  String get teacherInsightHasParent => 'parent linked';

  @override
  String get teacherInsightNoParent => 'no parent linked';

  @override
  String get teacherInsightDismiss => 'Dismiss';

  @override
  String get teacherInsightDismissed => 'Alert dismissed';

  @override
  String get teacherInsightAlertClosed => 'This alert is already closed.';

  @override
  String get teacherInsightNoOpenAlerts => 'No open alerts';

  @override
  String get teacherInsightEmptyTab => 'No data yet';

  @override
  String get teacherInsightAsgSubmitted => 'Submitted';

  @override
  String get teacherInsightAsgLate => 'Late';

  @override
  String get teacherInsightAsgMissed => 'Missing';

  @override
  String get teacherInsightAsgPending => 'Not due';

  @override
  String get teacherInsightAsgNotRequired => 'Not required';

  @override
  String teacherInsightDeadline(String date) {
    return 'Due $date';
  }

  @override
  String teacherInsightSession(int number) {
    return 'Session $number';
  }

  @override
  String get teacherInsightNotRecorded => 'Not recorded';

  @override
  String get teacherInsightCancelled => 'Cancelled';

  @override
  String teacherInsightFinalAverage(String value) {
    return 'Weighted average $value';
  }

  @override
  String get teacherInsightBandExcellent => 'Excellent';

  @override
  String get teacherInsightBandGood => 'Good';

  @override
  String get teacherInsightBandAverage => 'Average';

  @override
  String get teacherInsightBandNeedsAttention => 'Needs attention';

  @override
  String get teacherInsightMessageStudent => 'Message student';

  @override
  String get teacherInsightMessageParent => 'Message parent';

  @override
  String get teacherInsightPickParent => 'Choose a parent';

  @override
  String get teacherThresholdsTitle => 'Alert thresholds';

  @override
  String get teacherThresholdsMine => 'Mine';

  @override
  String get teacherThresholdsClass => 'By class';

  @override
  String get teacherThresholdsStudent => 'Student';

  @override
  String get teacherThresholdAbsent => 'Consecutive absences';

  @override
  String get teacherThresholdMissed => 'Consecutive missed assignments';

  @override
  String get teacherThresholdScoreDrop => 'Score drop';

  @override
  String get teacherThresholdInactive => 'Not studying';

  @override
  String get teacherThresholdAi => 'AI flags needs attention';

  @override
  String get teacherThresholdNoParent => 'No parent linked';

  @override
  String teacherThresholdAbsentValue(int count) {
    return 'From $count sessions';
  }

  @override
  String teacherThresholdMissedValue(int count) {
    return 'From $count assignments';
  }

  @override
  String teacherThresholdScoreDropValue(int percent, int window) {
    return '$percent% over the last $window assignments';
  }

  @override
  String teacherThresholdInactiveValue(int days) {
    return '$days days';
  }

  @override
  String get teacherThresholdAiHint => 'Based on session evaluations';

  @override
  String get teacherThresholdNoParentHint => 'Remind to link a parent';

  @override
  String get teacherThresholdFieldAbsent => 'Consecutive absent sessions';

  @override
  String get teacherThresholdFieldMissed => 'Consecutive missed assignments';

  @override
  String get teacherThresholdFieldPercent => 'Drop (%)';

  @override
  String get teacherThresholdFieldWindow => 'Recent assignments';

  @override
  String get teacherThresholdFieldDays => 'Days without studying';

  @override
  String teacherThresholdRange(int min, int max) {
    return 'From $min to $max';
  }

  @override
  String teacherThresholdInvalid(int min, int max) {
    return 'Value must be between $min and $max.';
  }

  @override
  String get teacherThresholdOwnClass => 'this class only';

  @override
  String get teacherThresholdOwnStudent => 'this student only';

  @override
  String get teacherThresholdInherited => 'inherited';

  @override
  String get teacherThresholdHintTeacher =>
      'Applies to every class you teach, except classes with their own settings.';

  @override
  String get teacherThresholdHintClass =>
      'Items without a class setting follow your defaults. \"Reset to default\" removes this class\'s settings.';

  @override
  String get teacherThresholdHintStudent =>
      'Items without a student setting follow the class. \"Reset to default\" removes this student\'s settings.';

  @override
  String get teacherThresholdReset => 'Reset to default';

  @override
  String get teacherThresholdPickStudent => 'Choose a student';

  @override
  String get teacherThresholdNoClasses => 'You don\'t manage any class yet';

  @override
  String get teacherThresholdSave => 'Save';

  @override
  String get teacherManageTabStudents => 'Students';

  @override
  String get teacherManageTabStats => 'Statistics';

  @override
  String get teacherManageTabExtensions => 'Extensions';

  @override
  String get teacherManageAwaiting => 'to finalize';

  @override
  String get teacherManageExtensionCount => 'extension requests';

  @override
  String get teacherManageKindCode => 'Code';

  @override
  String get teacherManageKindQuiz => 'Multiple choice';

  @override
  String get teacherManageKindEssay => 'Essay';

  @override
  String get teacherManageStatusScheduled => 'Scheduled';

  @override
  String get teacherManageStatusPastDue => 'Past due';

  @override
  String teacherManageTests(int passed, int total) {
    return '$passed/$total tests';
  }

  @override
  String teacherManageSubmittedOn(String date) {
    return 'submitted $date';
  }

  @override
  String teacherManageAttempts(int count) {
    return '$count attempts';
  }

  @override
  String get teacherManageLate => 'late';

  @override
  String get teacherManageStateFinalized => 'finalized';

  @override
  String get teacherManageStateManual => 'Needs manual grading';

  @override
  String get teacherManageStateJudging => 'Judging';

  @override
  String get teacherManageStateStuck => 'Stuck in judging';

  @override
  String get teacherManageStateJudgeError => 'Judge error';

  @override
  String get teacherManageRegrading => 'Regrading after test cases changed';

  @override
  String teacherManageRemindedOn(String date) {
    return 'reminded $date';
  }

  @override
  String teacherManageRemindAgainAt(String time) {
    return 'Can remind again after $time';
  }

  @override
  String get teacherManageRemind => 'Remind';

  @override
  String get teacherManageAutoZero => 'Auto zero';

  @override
  String get teacherManageUndoZero => 'Undo';

  @override
  String teacherManageExtensionPending(String date) {
    return 'Extension requested until $date · pending';
  }

  @override
  String teacherManageExtensionActive(String date) {
    return 'Extended until $date';
  }

  @override
  String get teacherManageView => 'View';

  @override
  String teacherManageRemindAll(int count) {
    return 'Remind $count';
  }

  @override
  String teacherManageFinalizeCount(int count) {
    return 'Finalize $count';
  }

  @override
  String teacherManageRemindedToast(int count) {
    return 'Reminded $count students';
  }

  @override
  String teacherManageRemindSkipped(int count, String time) {
    return '$count students were just reminded; remind again after $time';
  }

  @override
  String teacherManageFinalizeTitle(int count) {
    return 'Finalize $count grades';
  }

  @override
  String get teacherManageFinalizePreview =>
      'Preview only, nothing has changed yet';

  @override
  String get teacherManageFinalizeCreate => 'Finalize with the judge score';

  @override
  String get teacherManageFinalizeKeep => 'Keep manual grades';

  @override
  String get teacherManageFinalizeReplace => 'Replace auto zeros';

  @override
  String get teacherManageFinalizeSkipped => 'Skipped';

  @override
  String get teacherManageFinalizeNote =>
      'Finalized grades are not regraded when test cases change.';

  @override
  String get teacherManageFinalizeAcceptedOnly =>
      'Only submissions passing every test';

  @override
  String get teacherManageFinalizeNothing => 'Nothing to finalize.';

  @override
  String teacherManageFinalizedToast(int count) {
    return 'Finalized $count grades';
  }

  @override
  String get teacherManageMenuTitle => 'Assignment';

  @override
  String get teacherManageExtendAll => 'Extend deadline';

  @override
  String get teacherManageExtendAllHint =>
      'Move the deadline for the whole class';

  @override
  String get teacherManageClose => 'Close submissions';

  @override
  String get teacherManageCloseHint =>
      'Stop accepting now; submissions being judged still finish';

  @override
  String get teacherManageReopen => 'Reopen submissions';

  @override
  String get teacherManageReopenHint =>
      'Students can submit again until the deadline';

  @override
  String get teacherManageRegrade => 'Regrade';

  @override
  String get teacherManageRegradeHint =>
      'Regrade unfinalized submissions with the current test cases';

  @override
  String get teacherManageDuplicate => 'Duplicate to another class';

  @override
  String get teacherManageDuplicateHint =>
      'Copies the statement and test cases, not submissions';

  @override
  String get teacherManageZero => 'Give zero to missing students';

  @override
  String get teacherManageZeroHint => 'Only after the deadline';

  @override
  String get teacherManageExtendTitle => 'Extend deadline';

  @override
  String get teacherManageNewDeadline => 'New deadline';

  @override
  String get teacherManageNewDeadlineRequired => 'Pick a new deadline.';

  @override
  String teacherManageExtendedToast(String date) {
    return 'Extended until $date';
  }

  @override
  String get teacherManageCloseConfirm => 'Close submissions?';

  @override
  String get teacherManageCloseMessage =>
      'Students can no longer submit, except those with an active personal extension.';

  @override
  String get teacherManageClosedToast => 'Submissions closed';

  @override
  String get teacherManageReopenedToast => 'Submissions reopened';

  @override
  String get teacherManageRegradeConfirm => 'Regrade submissions?';

  @override
  String teacherManageRegradeToast(int count) {
    return 'Queued $count submissions for regrading';
  }

  @override
  String teacherManageRegradeFinalized(int count) {
    return '$count finalized grades are not updated automatically; please review them.';
  }

  @override
  String get teacherManageDuplicateTitle => 'Duplicate assignment';

  @override
  String get teacherManageTargetClass => 'Target class';

  @override
  String get teacherManageCopyTitle => 'Copy title';

  @override
  String get teacherManageNoTargetClass => 'You do not manage any other class.';

  @override
  String teacherManageDuplicatedToast(int count) {
    return 'Draft created with $count test cases';
  }

  @override
  String teacherManageZeroConfirm(int count) {
    return 'Give zero to $count students?';
  }

  @override
  String get teacherManageZeroMessage =>
      'Students who did not submit get zero. You can undo each one from the list.';

  @override
  String get teacherManageZeroAction => 'Give zero';

  @override
  String teacherManageZeroToast(int count) {
    return 'Gave zero to $count students';
  }

  @override
  String get teacherManageUndoZeroToast => 'Zero grade removed';

  @override
  String get teacherManageScoreDistribution => 'Score distribution';

  @override
  String get teacherManageFailedTests => 'Most failed tests';

  @override
  String teacherManageTestNumber(int number) {
    return 'Test $number';
  }

  @override
  String get teacherManageTestHidden => 'hidden';

  @override
  String teacherManageTestFailed(int failed, int run) {
    return 'Failed $failed/$run runs';
  }

  @override
  String teacherManageNotSubmittedSection(int count) {
    return 'Not submitted ($count)';
  }

  @override
  String get teacherManageAcceptedRate => 'all tests passed';

  @override
  String get teacherManageLateCount => 'late';

  @override
  String get teacherManageNoGraded => 'No graded submissions yet.';

  @override
  String get teacherManageQualityTitle => 'Review the assignment';

  @override
  String teacherManageQualityLowAccepted(String value) {
    return 'Low pass rate ($value%).';
  }

  @override
  String teacherManageQualityHotspot(int number, String value) {
    return 'Test $number fails in $value% of runs.';
  }

  @override
  String teacherManageQualityCompile(String value) {
    return 'Many compile errors ($value%).';
  }

  @override
  String teacherManageExtPending(int count) {
    return 'Pending ($count)';
  }

  @override
  String get teacherManageExtDone => 'Handled';

  @override
  String teacherManageExtRow(String name, String date) {
    return '$name · until $date';
  }

  @override
  String teacherManageExtSent(String date) {
    return 'sent $date';
  }

  @override
  String get teacherManageExtHandle => 'Review';

  @override
  String get teacherManageExtApproved => 'Approved';

  @override
  String get teacherManageExtRejected => 'Rejected';

  @override
  String get teacherManageExtEmpty => 'No extension requests yet.';

  @override
  String teacherManageExtSheetTitle(String name) {
    return '$name requests an extension';
  }

  @override
  String get teacherManageExtUntil => 'Until';

  @override
  String get teacherManageExtUntilHint =>
      'You can change it, up to 30 days after the deadline';

  @override
  String get teacherManageExtNote => 'Note (optional)';

  @override
  String get teacherManageExtApprove => 'Approve';

  @override
  String get teacherManageExtReject => 'Reject';

  @override
  String get teacherManageExtApprovedToast => 'Extension approved';

  @override
  String get teacherManageExtRejectedToast => 'Extension rejected';

  @override
  String get teacherManageRosterEmpty => 'The class has no students yet.';

  @override
  String get teacherManageReadOnly => 'You can only view this assignment.';

  @override
  String get teacherManageErrNotPublished => 'The assignment is not published.';

  @override
  String get teacherManageErrNoClass =>
      'This assignment is not linked to a class, so it has no student list.';

  @override
  String get teacherManageErrAlreadyClosed => 'Submissions are already closed.';

  @override
  String get teacherManageErrNotClosed => 'Submissions are already open.';

  @override
  String get teacherManageErrNotOverdue =>
      'Zero grades are only allowed after the submission window (including grace and late days) ends or the assignment is closed.';

  @override
  String get teacherManageErrNoDeadline =>
      'The assignment has no deadline, so no extension is needed.';

  @override
  String get teacherManageErrNotAutoJudged =>
      'Only test-judged coding assignments can be regraded.';

  @override
  String get teacherManageErrNoTestCases =>
      'A coding assignment needs at least one test case.';

  @override
  String get teacherManageErrClosed =>
      'The assignment is closed to new submissions.';

  @override
  String get teacherManageErrDeadlinePassed => 'The deadline has passed.';

  @override
  String get teacherManageErrReminderCooldown =>
      'The student was just reminded; you can remind again after 24 hours.';

  @override
  String get teacherManageErrNothingToRemind => 'No students left to remind.';

  @override
  String get teacherManageErrStudentNotInClass =>
      'The student is not in this assignment\'s class.';

  @override
  String get teacherManageErrExtendNotLater =>
      'The new deadline must be after the current one.';

  @override
  String get teacherManageErrExtensionExists =>
      'An extension request is already pending.';

  @override
  String get teacherManageErrExtensionNotPending =>
      'The extension request was already handled.';

  @override
  String get teacherManageErrExtensionUntil =>
      'The new date must be after the current deadline and in the future.';

  @override
  String get teacherManageErrExtensionTooLong =>
      'Extensions are limited to 30 days after the deadline.';

  @override
  String get teacherManageErrDueInPast => 'The deadline must be in the future.';

  @override
  String teacherFinalOverrideAvgShort(String value) {
    return 'Avg $value';
  }

  @override
  String teacherFinalOverrideGpaShort(String value) {
    return 'GPA $value';
  }

  @override
  String get teacherFinalOverrideManual => 'edited manually';

  @override
  String teacherFinalOverrideAverage(String value) {
    return 'Weighted average: $value (calculated, not editable)';
  }

  @override
  String get teacherFinalOverrideLetter => 'Letter grade';

  @override
  String get teacherFinalOverrideGpa => 'GPA';

  @override
  String get teacherFinalOverrideNotes => 'Notes';

  @override
  String get teacherFinalOverrideHintAuto => 'From the calculated score';

  @override
  String teacherFinalOverrideHintManual(String value) {
    return 'Edited manually · calculated: $value';
  }

  @override
  String get teacherFinalOverrideGpaRange => 'From 0 to 4';

  @override
  String get teacherFinalOverrideGpaInvalid => 'GPA must be between 0 and 4';

  @override
  String get teacherFinalOverrideInvalid =>
      'The letter grade must have 1–5 characters and the GPA must be between 0 and 4.';

  @override
  String get teacherFinalOverrideReset => 'Use the calculated grade';

  @override
  String get teacherFinalOverrideLocked =>
      'Grades are finalized and can no longer be edited.';

  @override
  String get parentRecordingChip => 'Recording';

  @override
  String get parentRecordingInfoClass => 'Class';

  @override
  String get parentRecordingInfoTime => 'Time';

  @override
  String get parentRecordingSection => 'Session recording';

  @override
  String get parentRecordingItem => 'Session recording';

  @override
  String parentRecordingPart(int part) {
    return 'Part $part';
  }

  @override
  String get parentRecordingProcessing =>
      'Processing, check back in a few minutes';

  @override
  String get parentRecordingFailed =>
      'This recording failed and can\'t be played';

  @override
  String get parentRecordingUnavailable =>
      'This recording can\'t be played yet';

  @override
  String get parentRecordingEmpty => 'This session has no recording.';

  @override
  String get parentRecordingLoadFailed => 'Couldn\'t load the recordings.';

  @override
  String get parentRecordingForbiddenTitle => 'Can\'t view this recording';

  @override
  String get parentRecordingForbiddenText =>
      'Your child is no longer in this session, so its recording can\'t be opened.';

  @override
  String parentRecordingForbiddenTextNamed(String name) {
    return '$name is no longer in this session, so its recording can\'t be opened.';
  }

  @override
  String get parentRecordingEvalSection => 'Evaluation';

  @override
  String get parentRecordingEvalRow => 'Session evaluation';

  @override
  String get parentRecordingEvalSub => 'Teacher feedback and focus score';

  @override
  String parentRecordingDurationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String parentRecordingDurationM(int minutes) {
    return '$minutes min';
  }

  @override
  String get studentCodeHintButton => 'Hint';

  @override
  String get studentCodeHintTitle => 'Hint';

  @override
  String get studentCodeHintLastSubmission => 'Last submission: ';

  @override
  String get studentCodeHintLevelLight => 'Gentle';

  @override
  String get studentCodeHintLevelSpecific => 'More specific';

  @override
  String get studentCodeHintLevelClose => 'Almost there';

  @override
  String get studentCodeHintThinking => 'Looking at your code…';

  @override
  String get studentCodeHintMore => 'More detail';

  @override
  String get studentCodeHintClose => 'Close';

  @override
  String get studentCodeHintCategorySyntax => 'Syntax error';

  @override
  String get studentCodeHintCategoryRuntime => 'Runtime error';

  @override
  String get studentCodeHintCategoryTimeLimit => 'Time limit exceeded';

  @override
  String get studentCodeHintCategoryMemoryLimit => 'Memory limit exceeded';

  @override
  String get studentCodeHintCategoryWrongAnswer => 'Wrong answer';

  @override
  String get studentCodeHintRateLimitedTitle => 'You\'re asking a bit fast';

  @override
  String get studentCodeHintRateLimitedMessage =>
      'Wait about a minute, then ask again.';

  @override
  String get studentCodeHintBusyTitle => 'The assistant is busy';

  @override
  String get studentCodeHintBusyMessage => 'Please try again later.';

  @override
  String get studentCodeHintFailedTitle => 'Couldn\'t get a hint';

  @override
  String get studentCodeHintEmptyCode =>
      'Write a few lines of code first, then ask for a hint.';

  @override
  String get studentCodeHintTooLong =>
      'Your code is over 20,000 characters. Shorten it and ask again.';

  @override
  String get teacherAiTitle => 'Assistant';

  @override
  String get teacherAiOpen => 'Ask the assistant';

  @override
  String get teacherAiEmptyTitle => 'Teaching assistant';

  @override
  String get teacherAiEmptyBody =>
      'See your classes, schedule, assignments and absence requests, and get suggestions. The assistant only suggests; nothing happens until you confirm.';

  @override
  String get teacherAiSuggestToday => 'Which classes do I teach today?';

  @override
  String get teacherAiSuggestStudents =>
      'Which classes have students to watch?';

  @override
  String get teacherAiSuggestAbsences =>
      'Any absence requests waiting for review?';

  @override
  String get teacherAiSuggestDeadlines =>
      'Which assignments are due soon with many missing submissions?';

  @override
  String get teacherAiInputHint => 'Ask about classes, schedule, assignments…';

  @override
  String get teacherAiThinking => 'Checking your classes and schedule…';

  @override
  String get teacherAiThisClass => 'This class';

  @override
  String get teacherAiRemoveClass => 'Ask in general instead';

  @override
  String get teacherAiEntryTitle => 'Ask the assistant about this class';

  @override
  String get teacherAiEntrySubtitle =>
      'Students to watch, absence requests, missing work';

  @override
  String get teacherAiSendToStudent =>
      'Sent as a direct message to the student';

  @override
  String get teacherAiSendToParent => 'Sent as a direct message to the parent';

  @override
  String get teacherAiApproveTitle => 'Approve absence request';

  @override
  String get teacherAiRejectTitle => 'Reject absence request';

  @override
  String get teacherAiExtendTitle => 'Extend the deadline';

  @override
  String get teacherAiExtendNewDeadline => 'New deadline';

  @override
  String get teacherAiExtendConfirm => 'Extend';

  @override
  String get teacherAiExtendPast => 'The new deadline must be in the future';

  @override
  String get teacherAiExtendedToast => 'Deadline extended';

  @override
  String get teacherAiSessionCreateTitle => 'Create a class session';

  @override
  String get teacherAiSessionRescheduleTitle => 'Reschedule session';

  @override
  String get teacherAiSessionDate => 'Date';

  @override
  String get teacherAiSessionFrom => 'From';

  @override
  String get teacherAiSessionTo => 'To';

  @override
  String get teacherAiSessionTopic => 'Topic';

  @override
  String get teacherAiSessionCreate => 'Create session';

  @override
  String get teacherAiSessionReschedule => 'Reschedule';

  @override
  String get teacherAiSessionCreatedToast => 'Session created';

  @override
  String get teacherAiSessionRescheduledToast => 'Session rescheduled';

  @override
  String get teacherAiCancelTitle => 'Cancel this session?';

  @override
  String get teacherAiCancelledToast => 'Session cancelled';

  @override
  String get teacherAiOpenFailed => 'Couldn\'t open this item';

  @override
  String get teacherAiSentApproved => 'Absence request approved';

  @override
  String get teacherAiSentRejected => 'Absence request rejected';

  @override
  String get teacherAiSentExtended => 'Deadline extended';

  @override
  String get teacherAiSentLeave => 'Leave request sent';

  @override
  String get teacherAiSentSessionCreated => 'Session created';

  @override
  String get teacherAiSentRescheduled => 'Session rescheduled';

  @override
  String get teacherAiSentCancelled => 'Session cancelled';

  @override
  String get teacherAiSentStarted => 'Live class started';

  @override
  String get teacherLiveEditAction => 'Edit';

  @override
  String get teacherLiveEditTextOnly => 'Edit title, description';

  @override
  String get teacherLiveEditTitle => 'Edit live session';

  @override
  String get teacherLiveEditLockedNote =>
      'This session has started or ended: only the title and description can be changed';

  @override
  String get teacherLiveEditDescription => 'Description';

  @override
  String get teacherLiveEditSaved => 'Changes saved';

  @override
  String get lessonCodeHistoryEmptyText =>
      'Your submissions for this exercise will show up here.';

  @override
  String lessonCodeHistoryPassRule(int percent) {
    return 'passes at $percent% of tests';
  }

  @override
  String get lessonCodeHistoryResult => 'Result';

  @override
  String lessonCodeHistoryResultValue(
    String verdict,
    int passed,
    int total,
    int percent,
  ) {
    return '$verdict · $passed/$total tests ($percent%)';
  }

  @override
  String get lessonCodeHistoryRunTime => 'Run time';

  @override
  String get lessonCodeHistorySubmittedAt => 'Submitted';

  @override
  String get lessonCodeHistoryError => 'Error';

  @override
  String get lessonCodeHistoryReopen => 'Reopen this code in the editor';

  @override
  String get liveAiTab => 'Ask AI';

  @override
  String get liveAiHostTab => 'AI';

  @override
  String liveAiFollowing(int count, String time) {
    return 'Following $count lecture segments (up to $time)';
  }

  @override
  String get liveAiWithMaterials => 'with materials';

  @override
  String get liveAiMaterialsOnly => 'Teacher materials are available';

  @override
  String get liveAiWaiting =>
      'Waiting for the teacher to turn on transcription…';

  @override
  String get liveAiRefresh => 'Refresh lecture content';

  @override
  String get liveAiSummaryTitle => 'This session is about';

  @override
  String get liveAiSuggestionsTitle => 'Suggested questions';

  @override
  String get liveAiSuggestion1 =>
      'Quickly summarize what the teacher just covered';

  @override
  String get liveAiSuggestion2 =>
      'Explain the last main point again with an example';

  @override
  String get liveAiSuggestion3 =>
      'Any common mistakes in the part just covered?';

  @override
  String get liveAiEmptyHint =>
      'Ask about what the teacher just covered. AI follows this session\'s lecture and materials.';

  @override
  String get liveAiInputHint => 'Ask about the lecture…';

  @override
  String get liveAiReading => 'Reading the live lecture…';

  @override
  String get liveAiQuestionInvalid => 'Questions must be 1 to 2000 characters.';

  @override
  String get liveAiHostOnly => 'Only the room host can update AI content.';

  @override
  String get liveAiBusy =>
      'AI is busy with this session. Try again in a few minutes.';

  @override
  String get liveAiContextTitle => 'Content AI is using';

  @override
  String get liveAiTranscriptLabel => 'Lecture';

  @override
  String liveAiTranscriptValue(int count, String time) {
    return '$count segments (up to $time)';
  }

  @override
  String get liveAiTranscriptNone => 'None yet (mic transcription is web only)';

  @override
  String get liveAiMaterialsLabel => 'Materials';

  @override
  String liveAiMaterialsValue(String name, String count) {
    return '$name · $count characters';
  }

  @override
  String get liveAiMaterialsSet => 'Added';

  @override
  String get liveAiMaterialsNone => 'None yet';

  @override
  String get liveAiMaterialsEmpty =>
      'No materials yet. Add an outline or document so AI answers students closer to the lesson.';

  @override
  String liveAiMaterialsGiven(String count) {
    return 'Given to AI · $count characters';
  }

  @override
  String get liveAiMaterialsEarlier => 'Materials added earlier';

  @override
  String get liveAiMaterialsReplaceHint =>
      'New materials replace the old ones.';

  @override
  String get liveAiPastedName => 'Pasted content';

  @override
  String get liveAiUpload => 'Upload file';

  @override
  String get liveAiPaste => 'Paste content';

  @override
  String get liveAiFileHint => 'Text PDF, DOCX, PPTX, TXT, MD · up to 3 MB';

  @override
  String get liveAiFileTooLarge => 'The file is larger than 3 MB.';

  @override
  String get liveAiFileType => 'Only PDF, DOCX, PPTX, TXT or MD files.';

  @override
  String get liveAiFileUnreadableTitle => 'Couldn\'t read text in the file';

  @override
  String liveAiFileUnreadable(String name) {
    return '$name has no readable text. Use a text PDF, DOCX or paste the content.';
  }

  @override
  String get liveAiFileEmpty => 'The file has no text.';

  @override
  String get liveAiTruncated =>
      'Long document: AI only uses the first 12,000 characters.';

  @override
  String get liveAiSaved => 'Materials given to AI';

  @override
  String get liveAiSaving => 'Giving to AI…';

  @override
  String get liveAiPasteTitle => 'Paste content for AI';

  @override
  String get liveAiPasteSubtitle => 'Outline, lecture notes, exercises…';

  @override
  String get liveAiPasteLabel => 'Content';

  @override
  String liveAiPasteCounter(String count) {
    return '$count / 12,000 characters';
  }

  @override
  String get liveAiPasteTooLong => 'Up to 12,000 characters.';

  @override
  String get liveAiPasteSubmit => 'Give to AI';

  @override
  String get liveAiCancel => 'Cancel';

  @override
  String get liveAiWebOnlyTitle => 'Web only';

  @override
  String get liveAiWebOnlyBody =>
      'Mic transcription, preparing review questions and viewing quiz results.';

  @override
  String get liveAiLoadFailed => 'Couldn\'t load AI status.';

  @override
  String get liveAiRetry => 'Retry';

  @override
  String get personalEventLabel => 'Personal';

  @override
  String get personalEventOnlyYou => 'Personal · only you can see it';

  @override
  String get personalEventAddTitle => 'Add personal event';

  @override
  String get personalEventEditTitle => 'Edit personal event';

  @override
  String get personalEventFieldTitle => 'Title';

  @override
  String get personalEventFieldDate => 'Date';

  @override
  String get personalEventAllDay => 'All day';

  @override
  String get personalEventFieldStart => 'Starts';

  @override
  String get personalEventFieldEnd => 'Ends';

  @override
  String get personalEventFieldLocation => 'Location';

  @override
  String get personalEventFieldReminder => 'Remind before';

  @override
  String get personalEventFieldNote => 'Note';

  @override
  String get personalEventFieldTime => 'Time';

  @override
  String get personalEventReminderNone => 'No reminder';

  @override
  String personalEventReminderMinutes(int count) {
    return '$count min';
  }

  @override
  String personalEventReminderHours(int count) {
    return '$count h';
  }

  @override
  String personalEventReminderDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String personalEventRemindBefore(String value) {
    return 'reminder $value before';
  }

  @override
  String get personalEventTitleRequired => 'Enter a title';

  @override
  String get personalEventEndBeforeStart => 'Must be after the start time';

  @override
  String get personalEventSave => 'Save';

  @override
  String get personalEventCancel => 'Cancel';

  @override
  String get personalEventDelete => 'Delete';

  @override
  String get personalEventEditAction => 'Edit';

  @override
  String personalEventDeleteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get personalEventDeleteMessage =>
      'This personal event will be removed from your calendar.';

  @override
  String get personalEventSavedMessage => 'Personal event saved';

  @override
  String get personalEventDeletedMessage => 'Personal event deleted';

  @override
  String get personalEventSaveError =>
      'Couldn\'t save the personal event. Please try again.';

  @override
  String get personalEventDeleteError =>
      'Couldn\'t delete the personal event. Please try again.';

  @override
  String get personalEventGone => 'This personal event no longer exists.';

  @override
  String get teacherQuizManageMore => 'Quiz actions';

  @override
  String get teacherQuizManageDuplicate => 'Duplicate';

  @override
  String get teacherQuizManageDuplicateHint =>
      'Create a copy to edit separately';

  @override
  String get teacherQuizManageDelete => 'Delete quiz';

  @override
  String get teacherQuizManageDeleteHint =>
      'Removes it from lessons, attempts are lost';

  @override
  String get teacherQuizManageDuplicated =>
      'Copy created. You are now editing the copy.';

  @override
  String get teacherQuizManageDuplicateFailed => 'Couldn\'t duplicate';

  @override
  String get teacherQuizManageDeleteFailed => 'Couldn\'t delete';

  @override
  String teacherQuizManageDeleteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get teacherQuizManageDeleteBody =>
      'The quiz will be removed from the lessons using it. This can\'t be undone.';

  @override
  String teacherQuizManageDeleteBodyAttempts(int count) {
    return 'The quiz will be removed from the lessons using it and students won\'t be able to review $count attempts anymore.';
  }

  @override
  String get teacherQuizManageErrPendingReview =>
      'The course is pending review. Withdraw the review request on the web and try again.';

  @override
  String get teacherQuizManageErrContest =>
      'This quiz is used by a contest that is pending review, published or cancelled.';

  @override
  String get teacherQuizManageErrForbidden =>
      'Only the quiz creator, the course instructor or an admin can do this.';

  @override
  String get teacherQuizManageErrLessonLocked =>
      'The lesson is locked, so the quiz can\'t be changed yet.';

  @override
  String get teacherExerciseManageMore => 'Exercise actions';

  @override
  String get teacherExerciseManageDelete => 'Delete exercise';

  @override
  String get teacherExerciseManageDeleteHint =>
      'Students can no longer open it';

  @override
  String teacherExerciseManageDeleteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get teacherExerciseManageDeleteBody =>
      'Students won\'t be able to open this exercise in the lessons using it. Submissions are kept on the system.';

  @override
  String get teacherExerciseManageDeleteFailed =>
      'Couldn\'t delete the exercise';

  @override
  String teacherExerciseManageEditTest(int number) {
    return 'Edit test $number';
  }

  @override
  String get teacherExerciseManageRegradeNote =>
      'Editing a test regrades submitted work.';

  @override
  String get teacherExerciseManageSubmissionsTab => 'Submissions';

  @override
  String get teacherExerciseManageNoSubmissions =>
      'No student has submitted this exercise yet.';

  @override
  String teacherExerciseManageSubmissionCount(int count) {
    return '$count submissions · newest first';
  }

  @override
  String teacherExerciseManageTests(int passed, int total) {
    return '$passed/$total tests';
  }

  @override
  String teacherExerciseManageSubmissionTitle(String name) {
    return 'Submission · $name';
  }

  @override
  String get teacherExerciseManageStudent => 'Student';

  @override
  String get teacherExerciseManageResult => 'Result';

  @override
  String get teacherExerciseManageRun => 'Run';

  @override
  String get teacherExerciseManageLanguage => 'Language';

  @override
  String get teacherExerciseManageSubmittedAt => 'Submitted at';

  @override
  String get teacherExerciseManageErrorOutput => 'Error message';

  @override
  String get teacherExerciseManageVerdictAccepted => 'Accepted';

  @override
  String get teacherExerciseManageVerdictWrong => 'Wrong answer';

  @override
  String get teacherExerciseManageVerdictTime => 'Time limit';

  @override
  String get teacherExerciseManageVerdictMemory => 'Memory limit';

  @override
  String get teacherExerciseManageVerdictCompile => 'Compile error';

  @override
  String get teacherExerciseManageVerdictRuntime => 'Runtime error';

  @override
  String get teacherExerciseManageVerdictPending => 'Grading';

  @override
  String get teacherExerciseManageVerdictSystem => 'Judge unavailable';

  @override
  String get teacherExerciseManageVerdictOther => 'Unknown';

  @override
  String get studentExtensionRequestButton => 'Request extension';

  @override
  String get studentExtensionSheetTitle => 'Request an extension';

  @override
  String studentExtensionCurrentDue(String date) {
    return 'Current due date: $date';
  }

  @override
  String get studentExtensionUntilLabel => 'Extend until';

  @override
  String get studentExtensionUntilHint =>
      'Up to 30 days after the current due date';

  @override
  String get studentExtensionReasonLabel => 'Reason';

  @override
  String get studentExtensionReasonRequired =>
      'Enter a reason for the extension';

  @override
  String get studentExtensionReviewNote =>
      'Your teacher reviews it in their to-do list. You\'ll be notified of the result.';

  @override
  String get studentExtensionSend => 'Send';

  @override
  String get studentExtensionSent => 'Extension request sent';

  @override
  String get studentExtensionPendingTitle => 'Extension pending review';

  @override
  String studentExtensionPendingDetail(String until, String sent) {
    return 'Until $until · sent $sent';
  }

  @override
  String get studentExtensionApprovedTitle => 'Extension approved';

  @override
  String studentExtensionApprovedDetail(String date) {
    return 'Approved until $date';
  }

  @override
  String get studentExtensionRejectedTitle => 'Extension declined';

  @override
  String studentExtensionRejectedNote(String note) {
    return '\"$note\" · You can request again.';
  }

  @override
  String get studentExtensionRejectedNoNote =>
      'No note from your teacher. You can request again.';

  @override
  String get studentExtensionExtendedChip => 'Extended';

  @override
  String get studentExtensionErrorTooLong =>
      'You can extend at most 30 days after the current due date';

  @override
  String get studentExtensionErrorUntil =>
      'The new date must be after the current due date and in the future';

  @override
  String get studentExtensionErrorExists =>
      'You already have a pending request for this assignment';

  @override
  String get studentExtensionErrorNoDeadline =>
      'This assignment has no due date, so no extension is needed';

  @override
  String get studentExtensionErrorArchived =>
      'The class is archived, so requests are closed';

  @override
  String get studentExtensionErrorForbidden =>
      'Only students in this class can request an extension';

  @override
  String get studentExtensionErrorGeneric =>
      'Couldn\'t send the request. Try again later.';

  @override
  String parentPermSummary(String items) {
    return 'can see $items';
  }

  @override
  String get parentPermSummaryNone => 'can\'t see your data';

  @override
  String get parentPermItemProgress => 'progress';

  @override
  String get parentPermItemGrades => 'grades';

  @override
  String get parentPermItemAttendance => 'attendance';

  @override
  String parentPermLinkedSince(String date) {
    return 'linked since $date';
  }

  @override
  String get parentPermProgressTitle => 'See learning progress';

  @override
  String get parentPermProgressSub => 'Lessons completed, streak, study time';

  @override
  String get parentPermGradesTitle => 'See grades';

  @override
  String get parentPermGradesSub => 'Assignment, quiz and final grades';

  @override
  String get parentPermAttendanceTitle => 'See attendance';

  @override
  String get parentPermAttendanceSub => 'Present, absent or late in each class';

  @override
  String get parentPermMinorTitle => 'Your parent manages this account';

  @override
  String get parentPermMinorText =>
      'You\'re under 18, so you can only turn permissions on, not off.';

  @override
  String get parentPermSaved => 'Parent\'s access saved.';

  @override
  String get parentPermSaveFailed =>
      'Couldn\'t save the permissions. Try again later.';

  @override
  String get teacherSubstituteSearchHint => 'Search teachers';

  @override
  String get teacherSubstituteBusy => 'Busy at this time';

  @override
  String get teacherSubstituteNoResults => 'No matching teachers';

  @override
  String get teacherRoleMakePrimary => 'Make primary teacher';

  @override
  String teacherRoleMakePrimaryHint(String name) {
    return '$name will become an assistant';
  }

  @override
  String get teacherRoleRemove => 'Remove from class';

  @override
  String teacherRoleConfirmTitle(String name) {
    return 'Make $name the primary teacher?';
  }

  @override
  String teacherRoleConfirmMessage(String name, String className) {
    return '$name will become an assistant of $className.';
  }

  @override
  String teacherRoleConfirmNoPrimary(String className) {
    return 'This teacher will become the primary teacher of $className.';
  }

  @override
  String get teacherRoleConfirm => 'Confirm';

  @override
  String get teacherRolePromoted => 'Primary teacher updated';

  @override
  String get teacherRoleForbidden =>
      'Only organization admins can change the primary teacher.';

  @override
  String get teacherRolePersonalOnly =>
      'Personal classes cannot change the primary teacher.';

  @override
  String get codeWebRecommendation =>
      'Para trabalhar com exercícios de programação com mais conforto em uma tela maior, use a versão web.';

  @override
  String get teacherRoomNone => 'Sem sala';

  @override
  String get teacherRoomInherited => 'Usar sala da turma';

  @override
  String get teacherRoomChoose => 'Escolher sala';

  @override
  String get teacherRoomLoadFailed => 'Não foi possível carregar as salas';

  @override
  String get teacherRoomUnavailable => 'Sala atual indisponível';

  @override
  String teacherGenerateSummary(int created, int skipped) {
    return '$created sessões criadas; $skipped ignoradas';
  }

  @override
  String get teacherGenerateSkippedRoomBusy => 'Sala já reservada';

  @override
  String get teacherGenerateSkippedOverlap => 'Conflito de horário';

  @override
  String get teacherGenerateSkippedDuplicate => 'A sessão já existe';

  @override
  String get teacherGenerateSkippedCancelled => 'Sessão cancelada';

  @override
  String get teacherGenerateSkippedUnknown => 'Não foi possível criar a sessão';

  @override
  String get studentLiveAssignmentsMore => 'Carregar mais';

  @override
  String get teacherLiveRoomCloseWarning =>
      'A sessão terminou, mas alguns participantes ainda podem estar conectados.';

  @override
  String get teacherStartNowSessionGone =>
      'Esta sessão já não está em curso. Feche este painel e inicie uma nova sessão.';
}
