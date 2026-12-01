// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => '40Study';

  @override
  String get itemsTitle => 'Sample Items';

  @override
  String get emailsTitle => 'Emails';

  @override
  String get launchesTitle => 'Launches';

  @override
  String itemTitle(Object id) {
    return 'Sample Item $id';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get appearanceTitle => 'Giao diện';

  @override
  String get dynamicColorSettingsItemTitle => 'Use dynamic colors';

  @override
  String get dynamicColorSettingsItemDescription =>
      'Adapt app colors to your wallpaper';

  @override
  String get darkThemeSettingsItemTitle => 'Chế độ tối';

  @override
  String get darkThemeOnSettingsItemTitle => 'Tối';

  @override
  String get darkThemeOffSettingsItemTitle => 'Sáng';

  @override
  String get darkThemeFollowSystemSettingsItemTitle => 'Theo hệ thống';

  @override
  String get tryAgainButton => 'Thử lại';

  @override
  String get appearanceSettingsItem => 'Appearance';

  @override
  String get appearanceSettingsItemDescription =>
      'Dark theme dynamic color, languages';

  @override
  String get aboutSettingsItem => 'Thông tin';

  @override
  String get aboutSettingsItemDescription => 'Version, links, feedback';

  @override
  String missionTitle(Object mission) {
    return 'Mission: $mission';
  }

  @override
  String launchedAt(Object launchedAt) {
    return 'Launched at: $launchedAt';
  }

  @override
  String rocket(Object rocketName, Object rocketType) {
    return 'Rocket: $rocketName ($rocketType)';
  }

  @override
  String daysSinceTodayTitle(Object days) {
    return '$days days ago';
  }

  @override
  String daysFromTodayTitle(Object days) {
    return 'In $days days';
  }

  @override
  String get themeTitle => 'Theme';

  @override
  String get systemThemeTitle => 'System Theme';

  @override
  String get lightThemeTitle => 'Light Theme';

  @override
  String get darkThemeTitle => 'Dark Theme';

  @override
  String get lightGoldThemeTitle => 'Light Gold';

  @override
  String get darkGoldThemeTitle => 'Dark Gold';

  @override
  String get lightMintThemeTitle => 'Light Mint';

  @override
  String get darkMintThemeTitle => 'Dark Mint';

  @override
  String get experimentalThemeTitle => 'Experimental Theme';

  @override
  String get itemDetailsTitle => 'Item Details';

  @override
  String get error => 'Lỗi';

  @override
  String get emptyList => 'Danh sách trống';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSettings => 'Settings';

  @override
  String get newsScreen => 'News';

  @override
  String get disabledButtonTitle => 'Disabled';

  @override
  String get disabledRoundedButtonTitle => 'Disabled Rounded';

  @override
  String get disabledWithIconButtonTitle => 'Disabled With Icon';

  @override
  String get enabledButtonTitle => 'Enabled';

  @override
  String get borderRadiusButtonTitle => 'BorderRadius';

  @override
  String get borderSideButtonTitle => 'BorderSide';

  @override
  String get iconButtonTitle => 'With Icon';

  @override
  String get iconAndPaddingButtonTitle => 'With Icon Padding';

  @override
  String get transparentButtonTitle => 'Transparent';

  @override
  String get missionTimeline => 'Mission Timeline';

  @override
  String get staticFireTest => 'Static Fire Test';

  @override
  String get launch => 'Launch';

  @override
  String get missionSuccess => 'Mission Success';

  @override
  String get objectivesCompleted => 'Objectives Completed';

  @override
  String get missionSuccessful => 'Mission Successful';

  @override
  String get missionFailed => 'Mission Failed';

  @override
  String get allObjectivesCompleted => 'All objectives completed';

  @override
  String get objectivesNotMet => 'Mission objectives not met';

  @override
  String get rocketTitle => 'Rocket';

  @override
  String get payload => 'Payload';

  @override
  String get orbit => 'Orbit';

  @override
  String get rocketDetails => 'Rocket Details';

  @override
  String get rocketName => 'Rocket Name';

  @override
  String get rocketType => 'Type';

  @override
  String get rocketBlock => 'Block';

  @override
  String get firstStage => '🚀 First Stage';

  @override
  String get coreSerial => 'Core Serial';

  @override
  String get flight => 'Flight';

  @override
  String get landing => 'Landing';

  @override
  String get landingSuccess => 'Landing Success';

  @override
  String get gridFins => 'Grid Fins';

  @override
  String get landingLegs => 'Landing Legs';

  @override
  String get reused => 'Reused';

  @override
  String get notAvailable => 'N/A';

  @override
  String get recoveryShips => 'Recovery Ships';

  @override
  String get payloadTitle => 'Payload';

  @override
  String get id => 'ID';

  @override
  String get type => 'Type';

  @override
  String get mass => 'Mass';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get nationality => 'Nationality';

  @override
  String get customers => 'Customers';

  @override
  String get missionOverview => 'Mission Overview';

  @override
  String get noDetails => 'No details available';

  @override
  String get linksResources => 'Links & Resources';

  @override
  String get watchVideo => 'Watch Video';

  @override
  String get wikipedia => 'Wikipedia';

  @override
  String get article => 'Article';

  @override
  String get reddit => 'Reddit';

  @override
  String get pressKit => 'Press Kit';

  @override
  String get launchSite => 'Launch Site';

  @override
  String get siteIdLabel => 'Site ID:';

  @override
  String flightNumber(Object number) {
    return 'Flight #$number';
  }

  @override
  String get rocketsTab => 'Rockets';

  @override
  String get activeStatus => 'Active';

  @override
  String get retiredStatus => 'Retired';

  @override
  String successRate(Object percentage) {
    return '$percentage% success';
  }

  @override
  String get rocketsTitle => 'Rockets';

  @override
  String get overview => 'Tổng quan';

  @override
  String get specifications => 'Specifications';

  @override
  String get payloadCapacity => 'Payload Capacity';

  @override
  String get engineDetails => 'Engine Details';

  @override
  String get heightLabel => 'Height';

  @override
  String get diameterLabel => 'Diameter';

  @override
  String get massLabel => 'Mass';

  @override
  String get stagesLabel => 'Stages';

  @override
  String get typeLabel => 'Type';

  @override
  String get versionLabel => 'Version';

  @override
  String get numberLabel => 'Number';

  @override
  String get propellant1Label => 'Propellant 1';

  @override
  String get propellant2Label => 'Propellant 2';

  @override
  String get thrustSeaLevelLabel => 'Thrust (Sea Level)';

  @override
  String get tons => 'tons';

  @override
  String get learnMore => 'Learn More';

  @override
  String get launchInformation => 'Launch Information';

  @override
  String get launchMass => 'Launch Mass';

  @override
  String get launchVehicle => 'Launch Vehicle';

  @override
  String get orbitalParameters => 'Orbital Parameters';

  @override
  String get millionKm => 'million km';

  @override
  String get missionDetails => 'Mission Details';

  @override
  String get trackLive => 'Track Live';

  @override
  String get marsDistance => 'Mars Distance';

  @override
  String get earthDistance => 'Earth Distance';

  @override
  String get currentSpeed => 'Current Speed';

  @override
  String get orbitalPeriod => 'Orbital Period';

  @override
  String get unitDays => 'days';

  @override
  String get unitKph => 'km/h';

  @override
  String launched(Object date) {
    return 'Launched: $date';
  }

  @override
  String get roadsterTitle => 'Roadster';

  @override
  String get roadsterDescription => 'Elon Musk\'s Tesla Roadster';

  @override
  String get apoapsis => 'Apoapsis';

  @override
  String get periapsis => 'Periapsis';

  @override
  String get semiMajorAxis => 'Semi-major axis';

  @override
  String get eccentricity => 'Eccentricity';

  @override
  String get inclination => 'Inclination';

  @override
  String get longitude => 'Longitude';

  @override
  String get core_status_active => 'active';

  @override
  String get core_status_lost => 'lost';

  @override
  String get core_status_inactive => 'inactive';

  @override
  String get core_status_unknown => 'unknown';

  @override
  String get errorLoadingCores => 'Error loading cores';

  @override
  String get retry => 'Retry';

  @override
  String get firstLaunch => 'First Launch';

  @override
  String missions(Object count) {
    return '$count missions';
  }

  @override
  String reuses(Object count) {
    return '$count reuses';
  }

  @override
  String get unknown => 'Unknown';

  @override
  String get na => 'N/A';

  @override
  String get core_filter_status_all => 'All';

  @override
  String get core_filter_status_active => 'Active';

  @override
  String get core_filter_status_lost => 'Lost';

  @override
  String get core_filter_status_inactive => 'Inactive';

  @override
  String get core_filter_status_unknown => 'Unknown';

  @override
  String get core_filter_search_hint => 'Search cores or missions...';

  @override
  String noCoresFound(Object query) {
    return 'No cores found for \"$query\"';
  }

  @override
  String blockLabel(Object blockNumber) {
    return 'Block $blockNumber';
  }

  @override
  String get spaceXCoresTitle => 'SpaceX Falcon Cores';

  @override
  String get coresLabel => 'Cores';

  @override
  String get selectRoleTitle => 'Chọn vai trò';

  @override
  String get selectRoleSubtitle => 'Vuốt để khám phá';

  @override
  String continueWithRole(Object role) {
    return 'Tiếp tục với $role';
  }

  @override
  String get tapToSelect => 'Nhấn để chọn';

  @override
  String get alreadyHaveAccount => 'Đã có tài khoản?';

  @override
  String get login => 'Đăng nhập';

  @override
  String get register => 'Đăng ký';

  @override
  String get roleStudent => 'Học sinh';

  @override
  String get roleTeacher => 'Giáo viên';

  @override
  String get roleParent => 'Phụ huynh';

  @override
  String get roleOrganization => 'Tổ chức';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginSubtitle => 'Chào mừng bạn quay lại';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Nhập email của bạn';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get passwordHint => 'Nhập mật khẩu';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get loginButton => 'Đăng nhập';

  @override
  String get orContinueWith => 'Hoặc tiếp tục với';

  @override
  String get dontHaveAccount => 'Chưa có tài khoản?';

  @override
  String get registerTitle => 'Tạo tài khoản';

  @override
  String get registerSubtitle => 'Bắt đầu hành trình học tập';

  @override
  String get fullNameLabel => 'Họ và tên';

  @override
  String get fullNameHint => 'Nhập họ và tên';

  @override
  String get usernameLabel => 'Tên đăng nhập';

  @override
  String get usernameHint => 'Nhập tên đăng nhập';

  @override
  String get confirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get confirmPasswordHint => 'Nhập lại mật khẩu';

  @override
  String get registerButton => 'Đăng ký';

  @override
  String get agreeToTerms => 'Tôi đồng ý với';

  @override
  String get termsOfService => 'Điều khoản dịch vụ';

  @override
  String get and => 'và';

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get otpTitle => 'Xác thực OTP';

  @override
  String otpSubtitle(Object email) {
    return 'Nhập mã OTP đã gửi đến $email';
  }

  @override
  String get resendOtp => 'Gửi lại mã';

  @override
  String resendOtpIn(Object seconds) {
    return 'Gửi lại sau ${seconds}s';
  }

  @override
  String get verifyButton => 'Xác nhận';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu';

  @override
  String get forgotPasswordSubtitle => 'Nhập email để nhận mã khôi phục';

  @override
  String get sendResetCode => 'Gửi mã khôi phục';

  @override
  String get resetPasswordTitle => 'Đặt lại mật khẩu';

  @override
  String get newPasswordLabel => 'Mật khẩu mới';

  @override
  String get newPasswordHint => 'Nhập mật khẩu mới';

  @override
  String get resetPasswordButton => 'Đặt lại mật khẩu';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String get editProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get phoneLabel => 'Số điện thoại';

  @override
  String get dateOfBirthLabel => 'Ngày sinh';

  @override
  String get bioLabel => 'Giới thiệu';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get changePasswordTitle => 'Đổi mật khẩu';

  @override
  String get currentPasswordLabel => 'Mật khẩu hiện tại';

  @override
  String get changePasswordButton => 'Đổi mật khẩu';

  @override
  String get securityTitle => 'Bảo mật';

  @override
  String get linkedAccounts => 'Tài khoản liên kết';

  @override
  String get devices => 'Thiết bị đăng nhập';

  @override
  String get logoutAllDevices => 'Đăng xuất tất cả thiết bị';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get logoutConfirm => 'Bạn có chắc muốn đăng xuất?';

  @override
  String get cancel => 'Hủy';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get errorRequired => 'Trường này là bắt buộc';

  @override
  String get errorInvalidEmail => 'Email không hợp lệ';

  @override
  String get errorPasswordTooShort => 'Mật khẩu phải có ít nhất 8 ký tự';

  @override
  String get errorPasswordMismatch => 'Mật khẩu không khớp';

  @override
  String get errorInvalidOtp => 'Mã OTP không hợp lệ';

  @override
  String get errorNetworkError => 'Lỗi kết nối mạng';

  @override
  String get errorNetworkTimeout => 'Kết nối quá chậm, vui lòng thử lại';

  @override
  String get errorNetworkBadCertificate => 'Chứng chỉ kết nối không hợp lệ';

  @override
  String get errorUnknown => 'Đã có lỗi xảy ra';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get students => 'Học viên';

  @override
  String get courses => 'Khóa học';

  @override
  String get rating => 'Đánh giá';

  @override
  String get viewAll => 'Xem tất cả';

  @override
  String get featuredCourses => 'Khóa học nổi bật';

  @override
  String get editCover => 'Sửa ảnh bìa';

  @override
  String get xpPoints => 'Điểm XP';

  @override
  String get streak => 'Streak';

  @override
  String get tabOverview => 'Tổng quan';

  @override
  String get tabAchievements => 'Thành tích';

  @override
  String get tabChildren => 'Con em';

  @override
  String get tabNotifications => 'Thông báo';

  @override
  String joinedOn(Object date) {
    return 'Tham gia từ $date';
  }

  @override
  String get accountInfo => 'Thông tin tài khoản';

  @override
  String get notUpdated => 'Chưa cập nhật';

  @override
  String get joinedDate => 'Ngày tham gia';

  @override
  String get options => 'Tùy chọn';

  @override
  String get switchRole => 'Chuyển đổi vai trò';

  @override
  String get skills => 'Kỹ năng';

  @override
  String get interests => 'Đang quan tâm';

  @override
  String get achievements => 'Thành tựu nổi bật';

  @override
  String get contact => 'Liên hệ';

  @override
  String get totalEarnings => 'Tổng thu nhập';

  @override
  String get thisMonth => 'tháng này';

  @override
  String get parentOverview => 'Tổng quan phụ huynh';

  @override
  String get children => 'Con em';

  @override
  String get notifications => 'Thông báo';

  @override
  String get classes => 'Lớp học';

  @override
  String get passwordAndSecurity => 'Mật khẩu & Bảo mật';

  @override
  String get loginSection => 'Đăng nhập';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get changePasswordHint =>
      'Nên sử dụng mật khẩu mạnh mà bạn không dùng ở nơi khác';

  @override
  String get passwordChangedSuccess => 'Đổi mật khẩu thành công';

  @override
  String get loggedOutAllDevices => 'Đã đăng xuất tất cả thiết bị';

  @override
  String unlinkedAccount(Object provider) {
    return 'Đã hủy liên kết $provider';
  }

  @override
  String get whereYouLoggedIn => 'Nơi bạn đã đăng nhập';

  @override
  String get logoutAll => 'Đăng xuất tất cả';

  @override
  String get advanced => 'Nâng cao';

  @override
  String get securityEmails => 'Email thông báo bảo mật';

  @override
  String get securityEmailsHint =>
      'Xem danh sách các email chính thức từ chúng tôi';

  @override
  String get activityHistory => 'Lịch sử hoạt động';

  @override
  String get activityHistoryHint =>
      'Xem tất cả các hành động liên quan đến tài khoản';

  @override
  String accountId(Object id) {
    return 'ID tài khoản: $id';
  }

  @override
  String get logoutAllDevicesTitle => 'Đăng xuất tất cả thiết bị';

  @override
  String get logoutAllDevicesContent =>
      'Bạn sẽ bị đăng xuất khỏi tất cả thiết bị, bao gồm cả thiết bị hiện tại. Bạn sẽ cần đăng nhập lại.';

  @override
  String unlinkAccount(Object provider) {
    return 'Hủy liên kết $provider';
  }

  @override
  String unlinkAccountContent(Object provider) {
    return 'Bạn sẽ không thể đăng nhập bằng $provider sau khi hủy liên kết. Bạn có chắc chắn?';
  }

  @override
  String get unlink => 'Hủy liên kết';

  @override
  String linkOnlyProduction(Object provider) {
    return 'Liên kết $provider chỉ khả dụng trên môi trường production';
  }

  @override
  String get serverNotConfigured => 'Server chưa được cấu hình';

  @override
  String get cannotOpenBrowser => 'Không thể mở trình duyệt';

  @override
  String cannotLink(Object provider) {
    return 'Không thể liên kết với $provider';
  }

  @override
  String get noDevices => 'Không có thiết bị nào';

  @override
  String get reload => 'Tải lại';

  @override
  String get thisDevice => 'Thiết bị này';

  @override
  String get unknownDevice => 'Thiết bị không xác định';

  @override
  String linkWith(Object provider) {
    return 'Liên kết với $provider';
  }

  @override
  String get loginWithThisProfile => 'Đăng nhập với profile này';

  @override
  String get swipeToChangeProfile => 'Lướt để đổi profile';

  @override
  String get organizationProfile => 'Profile tổ chức';

  @override
  String get systemProfile => 'Profile hệ thống';

  @override
  String get chooseProfileTitle => 'Chọn profile';

  @override
  String get chooseProfileSubtitle =>
      'Bạn có nhiều profile. Chọn một để tiếp tục.';

  @override
  String get achievementTitle => 'Thành tích';

  @override
  String get allBadges => 'Tất cả huy hiệu';

  @override
  String badgesEarned(Object earned, Object total) {
    return '$earned / $total huy hiệu đã đạt được';
  }

  @override
  String get overallProgress => 'Tiến độ chung';

  @override
  String get earned => 'Đã đạt được';

  @override
  String get inProgress => 'Đang tiến hành';

  @override
  String get notEarned => 'Chưa đạt';

  @override
  String get filter => 'Bộ lọc';

  @override
  String get all => 'Tất cả';

  @override
  String get learning => 'Học tập';

  @override
  String get habit => 'Thói quen';

  @override
  String get achievement => 'Thành tích';

  @override
  String get status => 'Trạng thái';

  @override
  String get category => 'Danh mục';

  @override
  String get apply => 'Áp dụng';

  @override
  String get close => 'Đóng';

  @override
  String get newBadge => 'MỚI';

  @override
  String get certificate => 'Chứng chỉ';

  @override
  String get yourCertificates => 'Chứng chỉ của bạn';

  @override
  String certificatesEarned(Object count) {
    return '$count chứng chỉ đã đạt được';
  }

  @override
  String get completed => 'Đã hoàn thành';

  @override
  String get studying => 'Đang học';

  @override
  String get design => 'Thiết kế';

  @override
  String get programming => 'Lập trình';

  @override
  String get business => 'Kinh doanh';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get lessons => 'bài học';

  @override
  String get certificateDetail => 'Chi tiết chứng chỉ';

  @override
  String get certificateConfirm =>
      'Chứng chỉ xác nhận bạn đã hoàn thành khóa học và nắm vững các kiến thức nền tảng.';

  @override
  String get download => 'Tải xuống';

  @override
  String get share => 'Chia sẻ';

  @override
  String get addToLinkedIn => 'Thêm vào\nLinkedIn';

  @override
  String get printCertificate => 'In chứng chỉ';

  @override
  String get courseInfo => 'Thông tin khóa học';

  @override
  String get course => 'Khóa học';

  @override
  String get completionDate => 'Ngày hoàn thành';

  @override
  String get duration => 'Thời lượng';

  @override
  String get instructor => 'Giảng viên';

  @override
  String get level => 'Trình độ';

  @override
  String get basic => 'Cơ bản';

  @override
  String get skillsEarned => 'Kỹ năng đạt được';

  @override
  String get downloadPdf => 'Tải xuống PDF';

  @override
  String get copyLink => 'Sao chép liên kết';

  @override
  String get showQrCode => 'Hiển thị mã QR';

  @override
  String get reportIssue => 'Báo cáo vấn đề';

  @override
  String get viewCertificate => 'Xem chứng chỉ';

  @override
  String get continueLearning => 'Tiếp tục học';

  @override
  String get recentBadges => 'Huy hiệu gần đây';

  @override
  String get learningActivity => 'Hoạt động học tập';

  @override
  String daysLearned(Object count) {
    return '$count ngày học';
  }

  @override
  String get less => 'Ít';

  @override
  String get more => 'Nhiều';

  @override
  String get learningTrend => 'Xu hướng học tập';

  @override
  String get last7Days => '7 ngày qua';

  @override
  String get minutes => 'phút';

  @override
  String get studyHours => 'Giờ học';

  @override
  String get completedLessons => 'Bài học hoàn thành';

  @override
  String get badges => 'Huy hiệu';

  @override
  String get goodMorning => 'Chào buổi sáng';

  @override
  String get goodAfternoon => 'Chào buổi chiều';

  @override
  String get goodEvening => 'Chào buổi tối';

  @override
  String get yourAccount => 'Tài khoản của bạn';

  @override
  String get switchProfile => 'Chuyển hồ sơ';

  @override
  String get addProfile => 'Thêm hồ sơ';

  @override
  String get updatePersonalDetails => 'Cập nhật thông tin cá nhân';

  @override
  String get passwordSecurityHint => 'Mật khẩu, 2FA, thiết bị đăng nhập';

  @override
  String get subscription => 'Gói đăng ký';

  @override
  String get managePlanBilling => 'Quản lý gói và thanh toán';

  @override
  String get customizeNotifications => 'Tùy chỉnh thông báo';

  @override
  String get privacy => 'Quyền riêng tư';

  @override
  String get managePrivacySettings => 'Quản lý cài đặt quyền riêng tư';

  @override
  String get general => 'Chung';

  @override
  String get helpCenter => 'Trung tâm hỗ trợ';

  @override
  String get faqAndSupport => 'Câu hỏi thường gặp và hỗ trợ';

  @override
  String version(Object version) {
    return 'Phiên bản $version';
  }

  @override
  String get signOutHint => 'Đăng xuất khỏi tài khoản hiện tại';

  @override
  String get premium => 'Cao cấp';

  @override
  String get student => 'Học sinh';

  @override
  String get changePhoto => 'Đổi ảnh';

  @override
  String get bioHint => 'Giới thiệu về bản thân...';

  @override
  String get verified => 'Đã xác minh';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get myPortfolio => 'Portfolio của tôi';

  @override
  String get editPortfolio => 'Chỉnh sửa';

  @override
  String get previewPortfolio => 'Xem trước';

  @override
  String get introduction => 'Giới thiệu';

  @override
  String get featuredProjects => 'Dự án nổi bật';

  @override
  String get experience => 'Kinh nghiệm';

  @override
  String get education => 'Học vấn';

  @override
  String get yearsExperience => 'Năm kinh nghiệm';

  @override
  String get projectsCompleted => 'Dự án hoàn thành';

  @override
  String get followers => 'Người theo dõi';

  @override
  String get addProject => 'Thêm dự án';

  @override
  String get addExperience => 'Thêm kinh nghiệm';

  @override
  String get addEducation => 'Thêm học vấn';

  @override
  String get addSkill => 'Thêm kỹ năng';

  @override
  String get present => 'Hiện tại';

  @override
  String get customizePortfolio => 'Tùy chỉnh portfolio';

  @override
  String get manageLayout => 'Quản lý bố cục';

  @override
  String get toggleVisibility => 'Bật/tắt hiển thị';

  @override
  String get publicPortfolio => 'Công khai';

  @override
  String get privatePortfolio => 'Chỉ mình tôi';

  @override
  String get linkOnlyPortfolio => 'Người có liên kết';

  @override
  String get saved => 'Đã lưu';

  @override
  String get saving => 'Đang lưu...';

  @override
  String get viewPortfolio => 'Xem Portfolio';

  @override
  String get projectName => 'Tên dự án';

  @override
  String get projectNameHint => 'VD: EduFlow';

  @override
  String get shortDescription => 'Mô tả ngắn';

  @override
  String get shortDescriptionHint => 'VD: Hệ thống quản lý học tập';

  @override
  String get details => 'Chi tiết';

  @override
  String get categoryLabel => 'Danh mục';

  @override
  String get add => 'Thêm';

  @override
  String get save => 'Lưu';

  @override
  String get done => 'Xong';

  @override
  String get skillName => 'Tên kỹ năng';

  @override
  String get skillNameHint => 'VD: UI Design, Figma, React...';

  @override
  String get proficiencyLevel => 'Mức độ thành thạo';

  @override
  String get position => 'Vị trí';

  @override
  String get positionHint => 'VD: UI/UX Designer';

  @override
  String get company => 'Công ty';

  @override
  String get companyHint => 'VD: Google, Vela Studio...';

  @override
  String get jobDescription => 'Mô tả công việc';

  @override
  String get editIntroduction => 'Chỉnh sửa giới thiệu';

  @override
  String get fullName => 'Họ tên';

  @override
  String get jobTitle => 'Chức danh';

  @override
  String get jobTitleHint => 'VD: UI/UX Designer';

  @override
  String get locationLabel => 'Vị trí';

  @override
  String get locationHint => 'VD: Hà Nội, Việt Nam';

  @override
  String get websiteLabel => 'Website';

  @override
  String get websiteHint => 'VD: yourname.design';

  @override
  String get aboutYourself => 'Giới thiệu bản thân';

  @override
  String get aboutYourselfHint => 'Viết vài dòng về bạn...';

  @override
  String get dragToReorder => 'Kéo để sắp xếp thứ tự hiển thị';

  @override
  String get privacySettings => 'Quyền riêng tư';

  @override
  String get everyoneCanView => 'Mọi người có thể xem';

  @override
  String get onlyYouCanView => 'Chỉ mình bạn xem được';

  @override
  String get onlyWithLink => 'Chỉ người có liên kết mới xem được';

  @override
  String get linkCopiedToShare => 'Đã sao chép liên kết để chia sẻ';

  @override
  String get linkCopied => 'Đã sao chép liên kết';

  @override
  String get creatingPdf => 'Đang tạo PDF...';

  @override
  String get viewAsOthers => 'Xem portfolio như người khác nhìn thấy';

  @override
  String get shareOnSocial => 'Chia sẻ portfolio qua mạng xã hội';

  @override
  String get copyPortfolioLink => 'Sao chép liên kết portfolio';

  @override
  String get downloadPortfolioPdf => 'Tải portfolio dạng PDF';

  @override
  String get addItem => 'Thêm mục';

  @override
  String get courseLoadError => 'Không thể tải khóa học';

  @override
  String get lessonUnlockError =>
      'Bạn cần hoàn thành bài học trước để mở khoá bài này';

  @override
  String certificateIssueError(Object error) {
    return 'Lỗi cấp chứng chỉ: $error';
  }

  @override
  String get courseUnsaved => 'Đã bỏ lưu khóa học';

  @override
  String get courseSaved => 'Đã lưu khóa học';

  @override
  String get enrollmentDeveloping => 'Chức năng đăng ký đang phát triển';

  @override
  String get enrollNow => 'Đăng ký ngay';

  @override
  String get viewCertificateButton => 'Xem chứng chỉ';

  @override
  String get progress => 'Tiến độ';

  @override
  String lessonsCompleted(Object completed, Object total) {
    return 'Bạn đã hoàn thành $completed / $total bài học';
  }

  @override
  String get freeCourse => 'Miễn phí';

  @override
  String lessonCount(Object count) {
    return '$count bài học';
  }

  @override
  String minuteCount(Object count) {
    return '$count phút';
  }

  @override
  String get downloadCourseMaterial => 'Tải tài liệu khóa học';

  @override
  String get openAll => 'Mở tất cả';

  @override
  String get viewInstructorPage => 'Xem trang giảng viên';

  @override
  String coursesAndStudents(Object courses, Object students) {
    return '$courses khóa học • $students học viên';
  }

  @override
  String get messageInstructor => 'Nhắn tin cho cô';

  @override
  String get lessonCompleted => 'Hoàn thành';

  @override
  String get lessonInProgress => 'Đang học';

  @override
  String get lessonLocked => 'Chưa mở khóa';

  @override
  String get lessonNotStarted => 'Chưa học';

  @override
  String get lessonWatched => 'Đã xem';

  @override
  String get lessonProgress => 'Tiến độ bài học';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsLearning => 'Học tập';

  @override
  String get settingsOther => 'Khác';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageVietnamese => 'Tiếng Việt';

  @override
  String get settingsPushNotifications => 'Thông báo đẩy';

  @override
  String get settingsEmailNotifications => 'Thông báo email';

  @override
  String get settingsScheduleReminders => 'Nhắc lịch học';

  @override
  String get settingsAutoplayVideo => 'Tự động phát video';

  @override
  String get settingsPlaybackSpeed => 'Tốc độ phát mặc định';

  @override
  String get settingsWifiDownload => 'Tải xuống qua Wi-Fi';

  @override
  String get settingsClearCache => 'Xóa bộ nhớ đệm';

  @override
  String get settingsCacheCleared => 'Đã xóa bộ nhớ đệm';

  @override
  String get settingsVersion => 'Phiên bản';

  @override
  String get settingsDarkTheme => 'Giao diện tối';

  @override
  String get helpCenterTitle => 'Trung tâm hỗ trợ';

  @override
  String get helpCenterQuestion => 'Chúng tôi có thể giúp gì cho bạn?';

  @override
  String get helpContactSupport => 'Liên hệ hỗ trợ';

  @override
  String get helpEmail => 'Email';

  @override
  String get helpHotline => 'Hotline';

  @override
  String get helpLiveChat => 'Chat trực tuyến';

  @override
  String get helpLiveChatResponse => 'Phản hồi trong vài phút';

  @override
  String get helpFaq => 'Câu hỏi thường gặp';

  @override
  String get helpFaqPasswordChange => 'Làm sao để đổi mật khẩu?';

  @override
  String get helpFaqPasswordChangeAnswer =>
      'Vào Tài khoản > Mật khẩu & Bảo mật > Đổi mật khẩu để thay đổi mật khẩu của bạn.';

  @override
  String get helpFaqForgotPassword => 'Tôi quên mật khẩu, phải làm sao?';

  @override
  String get helpFaqForgotPasswordAnswer =>
      'Tại màn hình đăng nhập, nhấn \"Quên mật khẩu\" và làm theo hướng dẫn để đặt lại mật khẩu qua email.';

  @override
  String get helpFaqViewCertificate => 'Làm sao để xem chứng chỉ đã nhận?';

  @override
  String get helpFaqViewCertificateAnswer =>
      'Vào tab Thành tích để xem tất cả chứng chỉ bạn đã đạt được.';

  @override
  String get helpFaqRefund => 'Tôi muốn hoàn tiền khóa học?';

  @override
  String get helpFaqRefundAnswer =>
      'Liên hệ với chúng tôi qua email hoặc hotline trong vòng 7 ngày kể từ ngày mua để được hỗ trợ hoàn tiền.';

  @override
  String get scheduleErrorLoadData => 'Không thể tải dữ liệu';

  @override
  String scheduleOpenItem(Object title) {
    return 'Mở: $title';
  }

  @override
  String get scheduleCourseNotFound => 'Không tìm thấy khóa học';

  @override
  String get scheduleNotEnrolled => 'Bạn chưa đăng ký khóa học này';

  @override
  String get quizExitTitle => 'Thoát bài kiểm tra?';

  @override
  String get quizExitContent => 'Tiến độ làm bài của bạn sẽ không được lưu.';

  @override
  String get quizContinue => 'Tiếp tục làm';

  @override
  String get quizExit => 'Thoát';

  @override
  String get quizPrevious => 'Trước';

  @override
  String get quizNext => 'Tiếp';

  @override
  String get quizSubmit => 'Nộp bài';

  @override
  String get quizBackToLesson => 'Quay lại bài học';

  @override
  String get quizRetry => 'Làm lại';

  @override
  String exerciseMinutes(Object duration) {
    return '$duration phút';
  }

  @override
  String exercisePoints(Object points) {
    return '$points điểm';
  }

  @override
  String exerciseCompletion(Object rate) {
    return '$rate% hoàn thành';
  }

  @override
  String get exerciseDoOnWeb => 'Làm bài trên web';

  @override
  String get exerciseViewScore => 'Xem điểm';

  @override
  String get exerciseDoExercise => 'Làm bài';

  @override
  String get exerciseUnlimited => 'Không giới hạn';

  @override
  String get exerciseSubmit => 'Nộp bài';

  @override
  String errorGeneric(Object message) {
    return 'Lỗi: $message';
  }

  @override
  String get videoLoadError => 'Không thể tải video';

  @override
  String get removeFromSaved => 'Đã xóa khỏi danh sách lưu';

  @override
  String get openMenu => 'Mở menu';

  @override
  String get accountLabel => 'Tài khoản';

  @override
  String get notificationLabel => 'Thông báo';

  @override
  String get notificationSessionExpired => 'Phiên đăng nhập hết hạn';

  @override
  String get notificationNotFound => 'Thông báo không còn tồn tại';

  @override
  String get notificationMarkReadFailed => 'Không thể đánh dấu đã đọc';

  @override
  String get notificationMarkAllReadFailed =>
      'Không thể đánh dấu tất cả đã đọc';

  @override
  String get notificationDeleteFailed => 'Không thể xóa thông báo';

  @override
  String get featureDeveloping => 'Tính năng đang phát triển';

  @override
  String get goBack => 'Quay lại';

  @override
  String get contactSupport => 'Liên hệ hỗ trợ';

  @override
  String get takePhoto => 'Chụp ảnh';

  @override
  String get chooseFromGallery => 'Chọn từ thư viện';

  @override
  String get updateSuccess => 'Cập nhật thành công';

  @override
  String addRoleSuccess(Object role) {
    return 'Đã thêm vai trò $role';
  }

  @override
  String get addRoleError => 'Lỗi: Không thể thêm vai trò';

  @override
  String get noRoleError => 'Bạn chưa có vai trò, vui lòng đăng ký';

  @override
  String cannotLoginWith(Object provider) {
    return 'Không thể đăng nhập bằng $provider';
  }

  @override
  String get pleaseSelectRole => 'Vui lòng quay lại chọn vai trò';

  @override
  String get parentLinkChild => 'Liên kết hồ sơ con';

  @override
  String get parentManageChildren => 'Quản lý con';

  @override
  String get parentPayment => 'Thanh toán';

  @override
  String get parentLearning => 'Học tập';

  @override
  String get parentHome => 'Trang chủ';

  @override
  String get parentSchedule => 'Lịch học';

  @override
  String get parentConfirmLink => 'Xác nhận liên kết';

  @override
  String get parentEditInfo => 'Sửa';

  @override
  String get parentEditComingSoon => 'Sửa thông tin - Coming soon';

  @override
  String get parentContactSupport => 'Liên hệ hỗ trợ';

  @override
  String get addButton => 'Thêm';

  @override
  String get authOrgRoleUnsupported =>
      'Vai trò tổ chức chưa được hỗ trợ trên ứng dụng di động. Vui lòng dùng phiên bản web hoặc đăng nhập lại để chọn vai trò khác.';

  @override
  String get authRoleSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để chọn vai trò.';

  @override
  String get authRoleLoadFailed => 'Không tải được danh sách vai trò';

  @override
  String get authRoleSelectFailed => 'Chọn vai trò thất bại, vui lòng thử lại';

  @override
  String get authLoginIncomplete =>
      'Không hoàn tất được đăng nhập, vui lòng thử lại';

  @override
  String get authRoleRegistrationTitle => 'Chọn vai trò của bạn';

  @override
  String get authRoleRegistrationSubtitle =>
      'Tài khoản chưa có vai trò. Chọn vai trò để bắt đầu.';

  @override
  String get authRoleRegistrationEmpty =>
      'Không tìm thấy vai trò nào có thể đăng ký.';

  @override
  String get authSignInWithAnotherAccount => 'Đăng nhập tài khoản khác';

  @override
  String authRoleAdded(String role) {
    return 'Đã thêm vai trò $role';
  }

  @override
  String get authContinue => 'Tiếp tục';

  @override
  String get authTeacherApplicantLabel => 'Đăng ký làm giáo viên';

  @override
  String get authTeacherApplicantDescription =>
      'Gửi hồ sơ giáo viên, chờ quản trị viên duyệt';

  @override
  String get authFullNameRequired => 'Vui lòng nhập họ tên';

  @override
  String get teacherPreviewBanner => 'Dữ liệu mẫu · Chỉ xem giao diện';

  @override
  String get teacherCategoryLabel => 'GIÁO VIÊN 40STUDY';

  @override
  String teacherWorkplaceWithLabel(String label) {
    return 'Nơi làm việc · $label';
  }

  @override
  String get teacherEditOnWeb => 'Sửa trên web';

  @override
  String get teacherEditOnWebCodingContest =>
      'Cuộc thi lập trình cần sửa đề bài và testcase trên web 40Study (Giáo viên → Cuộc thi). Ứng dụng chỉ sửa được cuộc thi trắc nghiệm.';

  @override
  String get teacherGotIt => 'Đã hiểu';

  @override
  String get teacherEdit => 'Chỉnh sửa';

  @override
  String get teacherWalletFilterAll => 'Tất cả';

  @override
  String get teacherWalletFilterIncome => 'Thu nhập';

  @override
  String get teacherWalletRefund => 'Hoàn tiền';

  @override
  String get studentSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get studentQuizNoQuestions => 'Không có câu hỏi';

  @override
  String get studentQuizMaxAttempts => 'Bạn đã hết lượt làm bài kiểm tra này';

  @override
  String get studentQuizForbidden =>
      'Bạn chưa ghi danh hoặc bài kiểm tra đang bị khóa.';

  @override
  String get studentQuizNotFound => 'Không tìm thấy bài kiểm tra.';

  @override
  String get studentQuizSubmitForbidden =>
      'Không thể nộp bài: bạn chưa ghi danh hoặc bài kiểm tra đã bị khóa.';

  @override
  String get studentQuizSubmitNotFound =>
      'Không tìm thấy lượt làm bài để nộp. Vui lòng làm lại bài kiểm tra.';

  @override
  String get studentQuizSubmitFailed => 'Không thể nộp bài. Vui lòng thử lại.';

  @override
  String get studentQuizLoadFailed =>
      'Không thể tải bài kiểm tra. Vui lòng thử lại.';

  @override
  String get studentWishlistNetworkError =>
      'Không có kết nối mạng. Vui lòng thử lại.';

  @override
  String get studentWishlistCourseUnavailable =>
      'Khóa học không còn khả dụng để lưu.';

  @override
  String get studentWishlistUpdateFailed =>
      'Không cập nhật được danh sách lưu. Vui lòng thử lại.';

  @override
  String get studentBookmarkTitle => 'Đã lưu';

  @override
  String get studentBookmarkEmptyTitle => 'Chưa có khóa học đã lưu';

  @override
  String get studentBookmarkEmptySubtitle => 'Lưu khóa học để xem lại sau';

  @override
  String get studentBookmarkUntitledCourse => 'Khóa học';

  @override
  String get studentBookmarkRemoveTooltip => 'Bỏ lưu';

  @override
  String get studentCourseUnsaveTooltip => 'Bỏ lưu khóa học';

  @override
  String get studentCourseSaveTooltip => 'Lưu khóa học';

  @override
  String get studentCourseMaterialsUnavailable =>
      'Tài liệu khóa học chưa khả dụng';

  @override
  String get studentCourseNotForSaleHeadline => 'Khóa học đã ngừng bán';

  @override
  String get studentCourseUnavailableHeadline => 'Khóa học không khả dụng';

  @override
  String get studentCourseNotEligibleHeadline => 'Không thể đăng ký';

  @override
  String get studentCoursePaidSubtitle =>
      'Khóa trả phí: mua trên web, chưa hỗ trợ thanh toán trên app.';

  @override
  String get studentCourseNotForSaleSubtitle =>
      'Khóa học không nhận đăng ký mới.';

  @override
  String get studentCourseUnavailableSubtitle =>
      'Khóa học không tồn tại hoặc chưa được xuất bản.';

  @override
  String get studentCourseNotEligibleSubtitle =>
      'Tài khoản hiện tại không được đăng ký khóa học.';

  @override
  String get studentLessonCongratsTitle => 'Chúc mừng!';

  @override
  String get studentLessonCourseCompleted => 'Bạn đã hoàn thành khóa học!';

  @override
  String get studentLessonCourseCompletedWithCertificate =>
      'Bạn đã hoàn thành khóa học!\n\nNhấn \"Xem chứng chỉ\" để nhận chứng chỉ từ hệ thống.';

  @override
  String get studentLessonCloseButton => 'Đóng';

  @override
  String get studentLessonVideoUnwatchedTitle => 'Chưa xem hết video';

  @override
  String get studentLessonVideoUnwatchedMessage =>
      'Bạn chưa xem hết video theo yêu cầu của khóa học.\n\nBạn có chắc chắn muốn chuyển sang bài tiếp theo?';

  @override
  String get studentLessonKeepWatching => 'Xem tiếp';

  @override
  String get studentLessonSkip => 'Bỏ qua';

  @override
  String get studentLessonQuizIncompleteTitle => 'Chưa hoàn thành bài tập';

  @override
  String studentLessonQuizIncompleteMessage(int count) {
    return 'Bạn còn $count bài tập chưa hoàn thành.\n\nBạn có chắc chắn muốn chuyển sang bài tiếp theo?';
  }

  @override
  String get studentLessonDoExercises => 'Làm bài tập';

  @override
  String get studentLessonNotCompleted =>
      'Bài học chưa hoàn thành. Hãy xem đủ video và hoàn thành các bài kiểm tra theo yêu cầu của khóa học.';

  @override
  String get studentLessonTabContent => 'Nội dung';

  @override
  String get studentLessonTabDocuments => 'Tài liệu';

  @override
  String get studentLessonTabExercises => 'Bài tập';

  @override
  String get studentLessonTabNotes => 'Ghi chú';

  @override
  String get studentLessonDocumentsEmptyTitle =>
      'Chưa có tài liệu cho bài học này';

  @override
  String get studentLessonDocumentsEmptySubtitle =>
      'Tài liệu đính kèm bài học hiện chưa khả dụng trên ứng dụng.';

  @override
  String get studentLessonDocumentsPreviewBanner =>
      'Dữ liệu mẫu (demo) – không có tệp thật, chưa hỗ trợ tải.';

  @override
  String get studentLessonDocumentDownloadUnavailable =>
      'Tải tài liệu chưa khả dụng';

  @override
  String get studentExerciseNoRequired =>
      'Bài học này không có bài tập bắt buộc';

  @override
  String studentExercisePassedCount(int completed, int total) {
    return '$completed/$total bài đã đạt';
  }

  @override
  String get studentQuizStatusNotSynced => 'Chưa đồng bộ';

  @override
  String get studentQuizStatusPassed => 'Đạt';

  @override
  String get studentQuizStatusPractice => 'Luyện tập';

  @override
  String get studentQuizStatusFailed => 'Chưa đạt';

  @override
  String get studentQuizDifficultyEasy => 'Dễ';

  @override
  String get studentQuizDifficultyMedium => 'Trung bình';

  @override
  String get studentQuizDifficultyAdvanced => 'Nâng cao';

  @override
  String studentQuizQuestionCount(int count) {
    return '$count câu';
  }

  @override
  String get studentQuizSyncWarning =>
      'Không tải được kết quả từ máy chủ. Điểm hiển thị (nếu có) là bản lưu trên máy, chưa được tính hoàn thành.';

  @override
  String get studentQuizModeOfficial => 'Chính thức';

  @override
  String get studentQuizModePractice => 'Luyện tập';

  @override
  String get studentQuizModeContest => 'Cuộc thi';

  @override
  String get studentQuizModeOther => 'Khác';

  @override
  String get studentExerciseLoadFailedTitle => 'Không tải được bài tập';

  @override
  String get studentExerciseEmptyTitle => 'Chưa có bài tập';

  @override
  String get studentExerciseLoadFailedSubtitle =>
      'Kiểm tra kết nối rồi mở lại bài học';

  @override
  String get studentExerciseEmptySubtitle =>
      'Bài học này hiện chưa có bài tập hoặc câu hỏi trắc nghiệm';

  @override
  String studentQuizScore(int percent) {
    return 'Điểm: $percent%';
  }

  @override
  String studentQuizScoreUnsynced(int percent) {
    return 'Điểm: $percent% • chưa đồng bộ';
  }

  @override
  String get studentCertificateCourseUnknown =>
      'Không xác định được khóa học. Hãy mở chứng chỉ từ trang khóa học.';

  @override
  String get studentDefaultUserName => 'Bạn';

  @override
  String get studentNavHome => 'Trang chủ';

  @override
  String get studentNavLearning => 'Học tập';

  @override
  String get studentNavSchedule => 'Lịch học';

  @override
  String get studentNavAchievements => 'Thành tích';

  @override
  String get studentNavAccount => 'Tài khoản';

  @override
  String get studentFamilyRespondFailed =>
      'Không xử lý được yêu cầu, vui lòng thử lại.';

  @override
  String get studentFamilyAccepted => 'Đã xác nhận liên kết với phụ huynh.';

  @override
  String get studentFamilyRejected => 'Đã từ chối yêu cầu liên kết.';

  @override
  String get studentFamilyUnlinkFailed =>
      'Không huỷ được liên kết, vui lòng thử lại.';

  @override
  String get studentFamilyUnlinked => 'Đã huỷ liên kết với phụ huynh.';

  @override
  String get studentFamilyLoadFailed =>
      'Không thể tải dữ liệu liên kết gia đình.';

  @override
  String get studentFamilyRequestsLoadFailed =>
      'Không tải được yêu cầu liên kết.';

  @override
  String get studentFamilyParentsLoadFailed =>
      'Không tải được danh sách phụ huynh.';

  @override
  String get studentFamilyUnlinkTooltip => 'Hủy liên kết';

  @override
  String get studentFamilyRelationshipParent => 'Bố/Mẹ';

  @override
  String get studentFamilyRelationshipGuardian => 'Người giám hộ';

  @override
  String get studentFamilyRelationshipGrandparent => 'Ông/Bà';

  @override
  String get studentFamilyRelationshipOther => 'Người thân';

  @override
  String get studentFamilySessionExpired =>
      'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại.';

  @override
  String get studentFamilyForbidden =>
      'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get studentFamilyRateLimited =>
      'Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút.';

  @override
  String get studentFamilyErrorStudentNotFound =>
      'Không tìm thấy tài khoản học sinh với email này. Hãy kiểm tra lại email hoặc nhờ con đăng ký trước.';

  @override
  String get studentFamilyErrorPendingExists =>
      'Bạn đã gửi yêu cầu tới email này, vui lòng chờ con xác nhận.';

  @override
  String get studentFamilyErrorAlreadyActive =>
      'Bạn đã liên kết với học sinh này.';

  @override
  String get studentFamilyErrorCooldown =>
      'Con đã từ chối hoặc huỷ liên kết gần đây. Vui lòng thử lại sau.';

  @override
  String get studentFamilyErrorDailyLimit =>
      'Bạn đã gửi tối đa số yêu cầu liên kết trong 24 giờ. Vui lòng thử lại sau.';

  @override
  String get studentFamilyErrorLinkSelf =>
      'Bạn không thể gửi yêu cầu liên kết cho chính mình.';

  @override
  String get studentFamilyErrorParentRoleRequired =>
      'Chỉ tài khoản phụ huynh mới gửi được yêu cầu liên kết.';

  @override
  String get studentFamilyErrorValidationFailed =>
      'Vui lòng nhập email học sinh hợp lệ và chọn mối quan hệ.';

  @override
  String get studentFamilyErrorCircular =>
      'Tài khoản này đang là phụ huynh của bạn, không thể liên kết ngược lại.';

  @override
  String get studentFamilyErrorParentRoleRevoked =>
      'Tài khoản gửi yêu cầu không còn là tài khoản phụ huynh, không thể xác nhận.';

  @override
  String get studentFamilyErrorRequestNotFound =>
      'Không tìm thấy yêu cầu liên kết.';

  @override
  String get studentFamilyErrorRequestNotPending =>
      'Yêu cầu này đã được xử lý trước đó.';

  @override
  String get studentFamilyErrorLinkNotFound =>
      'Không tìm thấy liên kết đang hoạt động.';

  @override
  String get parentLinkLoadSentFailed => 'Không tải được yêu cầu đã gửi.';

  @override
  String get parentLinkSendFailed =>
      'Không gửi được yêu cầu, vui lòng thử lại.';

  @override
  String get parentLinkSendRateLimited =>
      'Bạn đã gửi quá nhiều yêu cầu liên kết. Vui lòng thử lại sau.';

  @override
  String get parentLinkRequestSent =>
      'Đã gửi yêu cầu liên kết. Con cần đăng nhập và xác nhận.';

  @override
  String get parentLinkRequestCancelled => 'Đã huỷ yêu cầu liên kết.';

  @override
  String get parentLinkCancelFailed =>
      'Không huỷ được yêu cầu, vui lòng thử lại.';

  @override
  String get parentLinkChildUnlinked => 'Đã huỷ liên kết với con.';

  @override
  String get parentLinkUnlinkFailed =>
      'Không huỷ được liên kết, vui lòng thử lại.';

  @override
  String get parentLinkEmailRequired =>
      'Vui lòng nhập email tài khoản học sinh của con.';

  @override
  String get parentLinkEmailInvalid =>
      'Vui lòng nhập đúng email tài khoản học sinh của con.';

  @override
  String get parentLinkRelationshipRequired =>
      'Vui lòng chọn mối quan hệ với con.';

  @override
  String parentLinkMessageTooLong(int max) {
    return 'Lời nhắn tối đa $max ký tự.';
  }

  @override
  String get parentLinkSendTitle => 'Gửi yêu cầu liên kết';

  @override
  String get parentLinkFormDescription =>
      'Nhập email tài khoản học sinh của con. Con cần đăng nhập và xác nhận thì bạn mới xem được tiến độ học tập.';

  @override
  String get parentLinkEmailLabel => 'Email của con';

  @override
  String get parentLinkEmailHint => 'vd: con@example.com';

  @override
  String get parentLinkRelationshipLabel => 'Bạn là';

  @override
  String get parentLinkMessageLabel => 'Lời nhắn cho con (không bắt buộc)';

  @override
  String get parentLinkNoSentRequests => 'Bạn chưa gửi yêu cầu liên kết nào.';

  @override
  String get parentLinkSentRequestsTitle => 'Yêu cầu đã gửi';

  @override
  String get parentLinkStatusPending => 'Đang chờ con xác nhận';

  @override
  String get parentLinkStatusAccepted => 'Con đã xác nhận';

  @override
  String get parentLinkStatusRejected => 'Con đã từ chối';

  @override
  String get parentLinkStatusCancelled => 'Đã huỷ';

  @override
  String parentLinkStatusWithDate(String status, String date) {
    return '$status ngày $date';
  }

  @override
  String parentLinkSentOn(String date) {
    return 'gửi $date';
  }

  @override
  String get parentLinkCancelRequest => 'Huỷ yêu cầu';

  @override
  String get parentLinkCancelRequestTitle => 'Huỷ yêu cầu liên kết?';

  @override
  String parentLinkCancelRequestContent(String email) {
    return 'Yêu cầu gửi tới $email sẽ bị huỷ.';
  }

  @override
  String get parentNo => 'Không';

  @override
  String get parentChildFallbackName => 'con';

  @override
  String get parentUnlinkChildTitle => 'Huỷ liên kết với con?';

  @override
  String parentUnlinkChildContent(String name) {
    return 'Bạn sẽ không còn theo dõi lịch học, tiến độ và học phí của $name. Muốn liên kết lại cần gửi yêu cầu mới và con xác nhận.';
  }

  @override
  String get parentUnlinkChild => 'Huỷ liên kết';

  @override
  String get parentLearningLoadFailed =>
      'Không thể tải dữ liệu học tập. Vui lòng thử lại.';

  @override
  String parentLearningEnrolledCourses(int count) {
    return '$count khóa đã ghi danh';
  }

  @override
  String get parentLearningFollowEnrolled =>
      'Theo dõi các khóa học con đã ghi danh';

  @override
  String get parentLearningNoEnrolled => 'Chưa ghi danh khóa học nào';

  @override
  String parentLearningAverageProgress(int percent) {
    return 'Tiến độ trung bình $percent% các khóa học';
  }

  @override
  String get parentHomeChildrenSyncFailed =>
      'Danh sách con có thể chưa được cập nhật.';

  @override
  String get parentAnalyticsNoFinalScoreTitle =>
      'Chưa có dữ liệu điểm tổng kết';

  @override
  String get parentAnalyticsNoFinalScoreMessage =>
      'Điểm trung bình sẽ hiển thị khi giáo viên nhập điểm tổng kết cho lớp của con.';

  @override
  String get parentAnalyticsNoReportLabel => 'Chưa có nhãn báo cáo';

  @override
  String parentAnalyticsNoAutoInsight(String name) {
    return 'Chưa có nhận xét tự động cho $name.';
  }

  @override
  String get parentDemoDataBadge => 'Dữ liệu demo';

  @override
  String get parentAnalyticsFinalScore => 'Điểm tổng kết';

  @override
  String get parentNoData => 'Chưa có dữ liệu';

  @override
  String get parentAnalyticsAverageScorePrefix => 'Điểm TB: ';

  @override
  String get parentPleaseTryAgain => 'Vui lòng thử lại.';

  @override
  String get parentInboxPraiseUnavailable =>
      'Tính năng gửi lời khen chưa khả dụng.';

  @override
  String get parentInboxPraiseSimulationFailed =>
      'Không thể mô phỏng lời khen.';

  @override
  String get parentInboxPraiseSimulated => 'Đã mô phỏng lời khen';

  @override
  String get parentNetworkErrorRetry => 'Kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get parentSessionExpired => 'Phiên đăng nhập hết hạn.';

  @override
  String get parentAnalyticsLoadFailed => 'Không thể tải phân tích học tập';

  @override
  String get parentInboxRefreshFailed =>
      'Không thể làm mới hộp thư. Vui lòng thử lại.';

  @override
  String get parentInboxEmptyTitle => 'Chưa có dữ liệu phân tích cho con';

  @override
  String get parentInboxEmptyMessage =>
      'Hệ thống chưa cung cấp nhận xét và báo cáo tuần theo từng con.';

  @override
  String get parentInsightBreakthrough => 'Tiến bộ vượt bậc';

  @override
  String get parentInsightAttention => 'Cần chú ý';

  @override
  String get parentInsightReward => 'Khen thưởng';

  @override
  String get parentInsightEncouragementSent => 'Đã gửi lời khích lệ';

  @override
  String get parentInsightSimulatingPraise => 'Đang mô phỏng lời khen...';

  @override
  String parentInsightSendPraise(String name) {
    return 'Gửi lời khen $name';
  }

  @override
  String parentInsightSimulatePraise(String name) {
    return 'Mô phỏng lời khen cho $name';
  }

  @override
  String parentLabelUnavailable(String label) {
    return '$label (Chưa khả dụng)';
  }

  @override
  String get parentUnavailable => 'Chưa khả dụng';

  @override
  String get parentClassNoData => 'Chưa có dữ liệu lớp học';

  @override
  String get parentClassShare => 'Chia sẻ lớp học';

  @override
  String get parentClassRules => 'Quy chế lớp học';

  @override
  String get parentClassNoDetailTitle => 'Chưa có dữ liệu chi tiết lớp học';

  @override
  String parentClassNoDetailMessage(String name) {
    return 'Hệ thống chưa cung cấp lịch buổi học, chuyên cần và điểm theo lớp của $name cho phụ huynh.';
  }

  @override
  String get parentClassViewLesson => 'Xem bài học';

  @override
  String get parentMessageTeacher => 'Nhắn tin';

  @override
  String get parentCourseLoadFailed =>
      'Không thể tải thông tin khóa học. Vui lòng thử lại.';

  @override
  String get parentCourseShare => 'Chia sẻ khóa học';

  @override
  String get parentCourseSave => 'Lưu khóa học';

  @override
  String get parentCourseNoRecommendation =>
      'Chưa có dữ liệu khóa học gợi ý cho con.';

  @override
  String get parentCourseRegister => 'Đăng ký';

  @override
  String get parentCourseRefundGuarantee => 'Đảm bảo hoàn học phí';

  @override
  String get parentCourseConsultation => 'Tư vấn 1-1';

  @override
  String get parentReportShare => 'Chia sẻ báo cáo';

  @override
  String get parentReportDownloadPdf => 'Tải báo cáo PDF';

  @override
  String parentInsightsNoDataTitle(String name) {
    return 'Chưa có dữ liệu phân tích cho $name';
  }

  @override
  String get parentInsightsNoDataMessage =>
      'Hệ thống chưa cung cấp báo cáo tuần, xu hướng và nhận xét chuyên sâu cho phụ huynh. Xem điểm và tiến độ khóa học ở các mục khác.';

  @override
  String get parentInsightsRequestPractice => 'Xin bài tập củng cố cá nhân hoá';

  @override
  String get parentInsightsBookMeeting => 'Hẹn trao đổi trực tiếp 15 phút';

  @override
  String get parentInsightsMeetingSubtitle => 'Qua Google Meet vào cuối tuần';

  @override
  String get parentAdvancedFilter => 'Bộ lọc nâng cao';

  @override
  String parentRecommendedEmptyTitle(String name) {
    return 'Chưa có gợi ý khóa học cho $name';
  }

  @override
  String get parentRecommendedEmptyMessage =>
      'Hệ thống chưa có dữ liệu gợi ý khóa học theo từng con.';

  @override
  String get parentRoadmapConsultShort => 'Tư vấn lộ trình';

  @override
  String get parentRoadmapConsult => 'Tư vấn lộ trình học cho con';

  @override
  String get parentCallHotline => 'Gọi Hotline';

  @override
  String get parentHomeworkUntitled => 'Bài tập chưa có tiêu đề';

  @override
  String get parentHomeworkStatusCompleted => 'Hoàn thành';

  @override
  String get parentHomeworkStatusAwaitingGrade => 'Đã nộp, chờ chấm';

  @override
  String get parentHomeworkStatusGradingError => 'Lỗi chấm, đang xử lý lại';

  @override
  String get parentHomeworkStatusNotPassed => 'Đã nộp, chưa đạt';

  @override
  String get parentHomeworkStatusOverdueNotSubmitted => 'Quá hạn, chưa nộp';

  @override
  String get parentHomeworkStatusNotSubmitted => 'Chưa nộp';

  @override
  String get parentHomeworkTagCompleted => 'HOÀN THÀNH';

  @override
  String get parentHomeworkTagOverdue => 'QUÁ HẠN';

  @override
  String get parentHomeworkTagUrgent => 'CẦN NỘP GẤP';

  @override
  String get parentHomeworkTagNoDue => 'KHÔNG CÓ HẠN';

  @override
  String get parentHomeworkTagExpired => 'ĐÃ HẾT HẠN';

  @override
  String parentHomeworkTagDueOn(String date) {
    return 'HẠN $date';
  }

  @override
  String get parentHomeworkNoDueDate => 'Chưa có hạn nộp';

  @override
  String parentHomeworkDueAt(String date) {
    return 'Hạn $date';
  }

  @override
  String parentHomeworkExpiredAt(String date) {
    return 'Hết hạn $date';
  }

  @override
  String parentHomeworkOverdueDays(int count) {
    return 'Quá hạn $count ngày';
  }

  @override
  String get parentHomeworkOverdueUnderOneDay => 'Quá hạn dưới 1 ngày';

  @override
  String get parentHomeworkUnderOneHourLeft => 'Còn dưới 1 giờ';

  @override
  String parentHomeworkHoursLeft(int count) {
    return 'Còn $count giờ';
  }

  @override
  String parentHomeworkDaysLeft(int count) {
    return 'Còn $count ngày';
  }

  @override
  String parentHomeworkLastSubmitted(String date) {
    return 'Nộp lần cuối $date';
  }

  @override
  String parentHomeworkTestCasesPassed(int passed, int total) {
    return '$passed/$total test case đạt';
  }

  @override
  String get parentHomeworkDetailTitle => 'Chi tiết bài tập';

  @override
  String get parentHomeworkDetailLoadFailed =>
      'Không tải được thông tin bài tập';

  @override
  String get parentHomeworkDetailNotFound => 'Không tìm thấy thông tin bài tập';

  @override
  String get parentHomeworkDemoBanner =>
      'DỮ LIỆU DEMO – không phải bài tập thật của con';

  @override
  String parentHomeworkDueDateLabel(String date) {
    return 'Hạn nộp: $date';
  }

  @override
  String get parentHomeworkGradedResult => 'KẾT QUẢ ĐÃ CHẤM';

  @override
  String get parentHomeworkTeacherFeedback => 'Lời phê của giáo viên:';

  @override
  String get parentHomeworkRequirements => 'YÊU CẦU ĐỀ BÀI';

  @override
  String get parentHomeworkNoRequirements =>
      'Chưa có dữ liệu đề bài cho phụ huynh.';

  @override
  String get parentHomeworkTeacherAttachments =>
      'Tài liệu đính kèm từ giáo viên:';

  @override
  String get parentHomeworkChildSubmission => 'BÀI NỘP CỦA CON';

  @override
  String parentHomeworkClassLabel(String name) {
    return 'Lớp: $name';
  }

  @override
  String parentHomeworkTeacherShort(String name) {
    return 'GV: $name';
  }

  @override
  String parentHomeworkSubmissionCount(int count) {
    return 'Số lần nộp: $count';
  }

  @override
  String get parentHomeworkSubmissionStatus => 'TÌNH HÌNH NỘP BÀI';

  @override
  String parentHomeworkTeacherLabel(String name) {
    return 'Giáo viên: $name';
  }

  @override
  String get parentHomeworkFilterAll => 'Tất cả';

  @override
  String get parentHomeworkFilterUrgent => 'Cần nộp gấp';

  @override
  String get parentHomeworkFilterSubmitted => 'Đã nộp';

  @override
  String get parentHomeworkFilterOverdue => 'Quá hạn';

  @override
  String get parentChildDefaultName => 'Con';

  @override
  String get parentHomeworkTitle => 'Bài tập về nhà';

  @override
  String get parentHomeworkEmptyAllTitle => 'Chưa có bài tập nào';

  @override
  String get parentHomeworkEmptyOverdueTitle =>
      'Chưa thấy bài quá hạn trong phần đã tải';

  @override
  String get parentHomeworkEmptyFilterTitle => 'Không có bài tập trong mục này';

  @override
  String parentHomeworkEmptyAllMessage(String name) {
    return '$name hiện chưa có bài tập về nhà nào cần hoàn thành.';
  }

  @override
  String get parentHomeworkEmptyOverdueMessage =>
      'Danh sách chưa tải đủ nên có thể vẫn còn bài quá hạn chưa hiển thị.';

  @override
  String get parentHomeworkEmptyFilterMessage =>
      'Hiện không có bài tập nào phù hợp với bộ lọc đã chọn.';

  @override
  String parentHomeworkShowingOf(int loaded, int total) {
    return 'Đang hiển thị $loaded/$total bài tập.';
  }

  @override
  String parentHomeworkShowingFirst(int count) {
    return 'Đang hiển thị $count bài tập đầu tiên.';
  }

  @override
  String parentHomeworkPartialNotice(String scope) {
    return '$scope Danh sách chưa tải đủ, số liệu bộ lọc chỉ tính trên bài đã tải.';
  }

  @override
  String get parentHomeworkListLoadFailed => 'Không tải được danh sách bài tập';

  @override
  String get parentHomeworkListLoadFailedMessage =>
      'Vui lòng kiểm tra kết nối hoặc quyền xem của phụ huynh rồi thử lại.';

  @override
  String get parentDetails => 'Chi tiết';

  @override
  String get parentProgressTimeout =>
      'Kết nối quá thời gian. Vui lòng thử lại.';

  @override
  String get parentProgressForbidden =>
      'Bạn chưa được cấp quyền xem tiến độ học tập của con.';

  @override
  String get parentProgressChildNotFound => 'Không tìm thấy thông tin của con.';

  @override
  String get parentProgressLoadFailed =>
      'Không thể tải tiến độ học tập. Vui lòng thử lại.';

  @override
  String get parentProgressLoadFailedTitle => 'Không tải được tiến độ';

  @override
  String get parentProgressNoChildTitle => 'Chưa có con được liên kết';

  @override
  String get parentProgressNoChildMessage =>
      'Liên kết tài khoản của con để theo dõi tiến độ học tập.';

  @override
  String get parentProgressNoData => 'Chưa có dữ liệu tiến độ';

  @override
  String get parentProgressNoDataMessage =>
      'Hệ thống chưa có dữ liệu tiến độ cho con.';

  @override
  String parentProgressShowingCourses(int loaded, int total) {
    return 'Đang hiển thị $loaded/$total khóa học.';
  }

  @override
  String parentProgressLoadedScope(int loaded, int total) {
    return 'Trong $loaded/$total khóa đã tải: ';
  }

  @override
  String get parentProgressEnrolledCourses => 'KHÓA ĐÃ GHI DANH';

  @override
  String parentProgressStudyingCompleted(int studying, int completed) {
    return '$studying đang học · $completed hoàn thành';
  }

  @override
  String get parentCourseProgressLabel => 'Tiến độ khóa học';

  @override
  String parentCourseSessions(int done, int total) {
    return '$done/$total buổi';
  }

  @override
  String get parentPreviewDataDefault =>
      'DỮ LIỆU DEMO — số liệu chỉ để xem thử, không phải kết quả học tập thật.';

  @override
  String get parentPaymentSimulate => 'Mô phỏng thanh toán';

  @override
  String get parentPaymentCheckoutDemoBanner =>
      'DEMO — thanh toán chỉ mô phỏng, không tạo giao dịch thật.';

  @override
  String get parentPaymentUnavailable => 'Thanh toán trực tuyến chưa khả dụng.';

  @override
  String get parentPaymentMethodsDemo => 'PHƯƠNG THỨC MÔ PHỎNG';

  @override
  String get parentPaymentMethods => 'PHƯƠNG THỨC THANH TOÁN';

  @override
  String get parentPaymentVietQrDemo => 'VietQR mô phỏng';

  @override
  String get parentPaymentHistoryDemoBanner =>
      'DỮ LIỆU DEMO — giao dịch chỉ để xem thử, không phải thanh toán thật.';

  @override
  String parentPaymentHistoryEmptyForChild(String name, String year) {
    return 'Chưa có giao dịch nào cho $name trong năm $year';
  }

  @override
  String parentPaymentHistoryEmpty(String year) {
    return 'Chưa có giao dịch nào trong năm $year';
  }

  @override
  String get parentPaymentReceiptPdf => 'Biên lai PDF';

  @override
  String parentPaymentInvoiceCodeCopied(String code) {
    return 'Đã sao chép mã hóa đơn: $code';
  }

  @override
  String get parentPaymentInvoiceCodeCopyFailed =>
      'Không sao chép được mã hóa đơn.';

  @override
  String get parentPaymentSupportTitle => 'Hỗ trợ Thu học phí & Kế toán';

  @override
  String get parentPaymentSupportMessage =>
      'Phụ huynh vui lòng liên hệ phòng Tài chính - Kế toán theo các kênh sau:';

  @override
  String get parentPaymentAccountingHotline => 'Hotline Kế toán';

  @override
  String get parentPaymentAccountingHotlineHours =>
      '1900 6868 (Phím 2) — 08:00 - 18:00';

  @override
  String get parentPaymentModeOffline => 'Đang chế độ: Ngoại tuyến (Offline)';

  @override
  String get parentPaymentModeOnline => 'Đang chế độ: Trực tuyến (Online)';

  @override
  String get parentPaymentShareTuition => 'Chia sẻ thông tin học phí';

  @override
  String get parentPaymentInvoiceDemoBanner =>
      'DỮ LIỆU DEMO — hóa đơn chỉ để xem thử, không phải khoản thu thật.';

  @override
  String get parentPaymentReceipt => 'Biên lai';

  @override
  String get parentPaymentReceiptOfPayment => 'Biên lai thu tiền';

  @override
  String get parentPaymentViewDownload => 'Xem/Tải';

  @override
  String get parentPaymentLoadFailed => 'Không tải được dữ liệu học phí.';

  @override
  String get parentPaymentUnavailableMessage =>
      'Ứng dụng chưa hỗ trợ tra cứu và thanh toán học phí. Vui lòng liên hệ nhà trường để biết tình trạng học phí của con.';

  @override
  String get parentPaymentPayUnavailable => 'Thanh toán (chưa khả dụng)';

  @override
  String get parentPaymentDemoBanner =>
      'DỮ LIỆU DEMO — hóa đơn và giao dịch chỉ để xem thử, không phải học phí thật.';

  @override
  String get parentPaymentViewEReceipt => 'Xem biên lai điện tử (PDF)';

  @override
  String get parentPaymentResultDemoBanner =>
      'KẾT QUẢ DEMO — không có giao dịch thật, không có tiền được ghi nhận.';

  @override
  String get parentCopied => 'Đã sao chép.';

  @override
  String get parentCopyFailed => 'Không sao chép được.';

  @override
  String get parentPaymentVatInvoiceTaxCode => 'Hóa đơn VAT (MST)';

  @override
  String parentReminderMessage(String name, String homework) {
    return '$name ơi, con nhớ hoàn thành $homework nhé!';
  }

  @override
  String get parentReminderCopied =>
      'Đã sao chép lời nhắn! Phụ huynh có thể dán vào Zalo/SMS để gửi cho con.';

  @override
  String get parentReminderCopyFailed =>
      'Không sao chép được lời nhắn, vui lòng thử lại.';

  @override
  String get parentSendNotice => 'Gửi thông báo';

  @override
  String get parentChat => 'Trò chuyện';

  @override
  String get parentSendReview => 'Gửi đánh giá';

  @override
  String parentSessionShareSummary(
    String name,
    String subject,
    String time,
    String date,
    String room,
    String teacher,
  ) {
    return 'Lịch học của $name:\n• Môn: $subject\n• Giờ: $time ngày $date\n• Phòng: $room\n• Giáo viên: $teacher';
  }

  @override
  String get parentShareSessionTitle => 'CHIA SẺ THÔNG TIN CA HỌC';

  @override
  String get parentCopySummary => 'Sao chép tóm tắt';

  @override
  String get parentOnline => 'Trực tuyến';

  @override
  String get parentSummaryCopied => 'Đã sao chép tóm tắt vào bộ nhớ tạm.';

  @override
  String get parentSummaryCopyFailed =>
      'Không sao chép được tóm tắt, vui lòng thử lại.';

  @override
  String get parentAddToCalendar => 'Thêm vào lịch';

  @override
  String get parentSyllabusDetails => 'Chi tiết giáo trình';

  @override
  String get parentReportQuestion => 'Báo cáo thắc mắc';

  @override
  String parentMaterialNoLink(String name) {
    return 'Tài liệu $name chưa có link tải (Chưa khả dụng).';
  }

  @override
  String parentProgressAverageOf(int count) {
    return 'Trung bình $count khóa học';
  }

  @override
  String parentProgressAverageOfLoaded(int loaded, int total) {
    return 'Trung bình $loaded/$total khóa đã tải';
  }

  @override
  String get parentCourseDefaultName => 'Khóa học';

  @override
  String get parentNoInstructor => 'Chưa có giảng viên';

  @override
  String get parentCourseStudying => 'Đang học';

  @override
  String parentAnalyticsFinalScoreClasses(int count) {
    return 'Điểm tổng kết · $count lớp';
  }

  @override
  String parentAnalyticsGradedClasses(int count) {
    return 'Điểm đã chấm · $count lớp';
  }

  @override
  String get parentClassDefaultName => 'Lớp học';

  @override
  String parentAlertPartialFirst(int count) {
    return '$count bài đầu tiên';
  }

  @override
  String get parentAlertHomework => 'Bài tập';

  @override
  String parentAlertPartialDetail(String scope) {
    return 'Chỉ kiểm tra được $scope bài tập, có thể còn bài quá hạn chưa hiển thị';
  }

  @override
  String get parentAlertPartialMeta => 'Danh sách bài tập chưa tải đủ';

  @override
  String get parentAlertPartialTag => 'Chưa đủ dữ liệu';

  @override
  String get studentAttachmentsEmpty => 'Chưa có tài liệu';

  @override
  String get studentAttachmentsLocked =>
      'Hãy hoàn thành bài học bắt buộc hoặc ghi danh để xem tài liệu.';

  @override
  String get studentAttachmentsForbidden =>
      'Bạn không có quyền xem tài liệu này.';

  @override
  String get studentAttachmentsUnavailable =>
      'Tài liệu chưa khả dụng. Vui lòng thử lại sau.';

  @override
  String get studentAttachmentsOpenFailed =>
      'Không mở được tệp. Hãy tải lại danh sách và thử lại.';

  @override
  String get studentAttachmentsOpen => 'Mở tài liệu';

  @override
  String get studentAttachmentsRefresh => 'Tải lại tài liệu';

  @override
  String get studentCertificateNotEligible =>
      'Hãy hoàn thành khóa học trước khi nhận chứng chỉ.';

  @override
  String get studentCertificateEnrollmentMissing =>
      'Không tìm thấy ghi danh hợp lệ để cấp chứng chỉ.';

  @override
  String get parentApiForbidden =>
      'Bạn chưa được cấp quyền xem thông tin này của con.';

  @override
  String get parentApiNotLinked =>
      'Tài khoản chưa liên kết (hoặc liên kết chưa kích hoạt) với con này.';

  @override
  String get parentApiLoadFailed => 'Không tải được dữ liệu. Vui lòng thử lại.';

  @override
  String parentLearningClassCount(int count) {
    return '$count lớp';
  }

  @override
  String get parentLearningFollowClasses => 'Theo dõi các lớp con đang học';

  @override
  String get parentLearningNoClasses => 'Chưa có lớp học nào';

  @override
  String get parentLearningPickClass => 'Chọn lớp học';

  @override
  String parentClassNoClassesMessage(String name) {
    return '$name chưa tham gia lớp học nào.';
  }

  @override
  String get parentClassNotFound => 'Không tìm thấy lớp học';

  @override
  String get parentClassNotFoundMessage =>
      'Lớp này không thuộc về con hoặc không còn khả dụng.';

  @override
  String get parentClassNoTeacher => 'Chưa có giáo viên phụ trách';

  @override
  String get parentClassTeaching => 'Đang giảng dạy';

  @override
  String get parentClassScheduleLabel => 'Lịch học cố định';

  @override
  String get parentClassNoSchedule => 'Chưa có lịch cố định';

  @override
  String get parentClassProgressTitle => 'TIẾN ĐỘ & KẾT QUẢ HỌC TẬP';

  @override
  String parentClassMetricSessions(int percent) {
    return 'Buổi ($percent% xong)';
  }

  @override
  String get parentClassMetricAttendance => 'Chuyên cần';

  @override
  String get parentClassMetricAverage => 'Điểm trung bình';

  @override
  String get parentClassSessionsTitle => 'LỘ TRÌNH & DANH SÁCH BUỔI HỌC';

  @override
  String parentClassSessionCount(int count) {
    return '$count buổi';
  }

  @override
  String get parentClassNoSessions => 'Lớp chưa có buổi học nào.';

  @override
  String get parentClassSessionToday => 'Vừa hoàn thành';

  @override
  String get parentClassSessionCompleted => 'Đã học';

  @override
  String get parentClassSessionInProgress => 'Đang diễn ra';

  @override
  String get parentClassSessionUpcoming => 'Sắp diễn ra';

  @override
  String get parentClassSessionCancelled => 'Đã hủy';

  @override
  String get parentClassAttendancePresent => 'Có mặt';

  @override
  String get parentClassAttendanceAbsent => 'Vắng';

  @override
  String get parentClassAttendanceLate => 'Đi muộn';

  @override
  String get parentClassAttendanceExcused => 'Vắng có phép';

  @override
  String get parentHomeworkNoSubmission => 'Con chưa nộp bài';

  @override
  String get parentInsightsPeriodWeek => '7 ngày gần nhất';

  @override
  String get parentInsightsPeriodMonth => '4 tuần gần nhất';

  @override
  String get parentInsightsNoPeriod => 'Chưa có dữ liệu kỳ học';

  @override
  String get parentInsightsAverageScore => 'Điểm TB';

  @override
  String get parentInsightsAttendanceRate => 'Chuyên cần';

  @override
  String get parentInsightsSubmitted => 'Bài đã nộp';

  @override
  String get parentInsightsOverdue => 'Bài quá hạn';

  @override
  String get parentInsightsNotesTitle => 'GHI CHÚ';

  @override
  String get parentInsightsNoNotes => 'Không có cảnh báo nào trong kỳ này.';

  @override
  String get parentInsightsSeriesTitle => 'DIỄN BIẾN TRONG KỲ';

  @override
  String parentInsightsSubmittedCount(int count) {
    return '$count bài nộp';
  }

  @override
  String parentInsightsPrevious(String value) {
    return 'Kỳ trước: $value';
  }

  @override
  String get parentInsightsRuleBased =>
      'Số liệu tính theo luật từ điểm, bài nộp và điểm danh (không dùng AI).';

  @override
  String parentRecommendedLessons(int count) {
    return '$count bài học';
  }

  @override
  String get parentRecommendedFree => 'Miễn phí';

  @override
  String get parentRecommendedRuleSubtitle => 'Dựa trên các khóa con đang học';

  @override
  String parentCourseReviews(int count) {
    return '$count đánh giá';
  }

  @override
  String parentCourseStudents(int count) {
    return '$count học viên';
  }

  @override
  String get parentCourseObjectives => 'MỤC TIÊU KHÓA HỌC';

  @override
  String get parentCourseSpecLevel => 'Trình độ';

  @override
  String get parentCourseSpecLessons => 'Số bài học';

  @override
  String get parentCourseSpecDuration => 'Thời lượng';

  @override
  String parentCourseDurationMinutes(int count) {
    return '$count phút';
  }

  @override
  String get parentCourseLevelBeginner => 'Cơ bản';

  @override
  String get parentCourseLevelIntermediate => 'Trung cấp';

  @override
  String get parentCourseLevelAdvanced => 'Nâng cao';

  @override
  String get parentCourseLevelAll => 'Mọi trình độ';

  @override
  String get studentLessonPrevious => 'Bài trước';

  @override
  String get studentLessonPreviousLesson => 'Bài học trước';

  @override
  String get studentLessonCourseStart => 'Đầu khóa';

  @override
  String get studentLessonCounterLabel => 'Bài học';

  @override
  String get studentLessonNextLesson => 'Bài tiếp theo';

  @override
  String get studentLessonFinish => 'Hoàn thành';

  @override
  String get studentCourseShareUnavailable =>
      'Chia sẻ khóa học chưa khả dụng trên ứng dụng';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSystem => 'Theo ngôn ngữ máy';

  @override
  String get settingsFamily => 'Gia đình';

  @override
  String get settingsFamilyLink => 'Liên kết phụ huynh';

  @override
  String get studentAssignmentsTitle => 'Bài tập';

  @override
  String get studentAssignmentsHomeTitle => 'Bài tập cần hoàn thành';

  @override
  String get studentAssignmentsSeeAll => 'Xem tất cả';

  @override
  String studentAssignmentsTabLabel(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get studentAssignmentStatusTodo => 'Cần làm';

  @override
  String get studentAssignmentStatusOverdue => 'Quá hạn';

  @override
  String get studentAssignmentStatusSubmitted => 'Đã nộp';

  @override
  String get studentAssignmentStatusGraded => 'Đã chấm';

  @override
  String get studentAssignmentAwaitingGrade => 'Chờ chấm';

  @override
  String studentAssignmentDaysLeft(int count) {
    return 'Còn $count ngày';
  }

  @override
  String get studentAssignmentDueToday => 'Hạn hôm nay';

  @override
  String get studentAssignmentNoDue => 'Chưa có hạn nộp';

  @override
  String studentAssignmentDueAt(String date) {
    return 'Hạn nộp: $date';
  }

  @override
  String studentAssignmentScore(String score, String max) {
    return 'Điểm $score/$max';
  }

  @override
  String studentAssignmentSubmittedAt(String time) {
    return 'Đã nộp trên web lúc $time';
  }

  @override
  String get studentAssignmentSubmittedOnWeb => 'Đã nộp trên web';

  @override
  String get studentAssignmentWaitingGrade => 'Giáo viên chưa chấm bài này.';

  @override
  String get studentAssignmentGradedMessage => 'Giáo viên đã chấm bài này.';

  @override
  String get studentAssignmentSubmitOnWeb =>
      'Bài tập này nộp trên web 40Study. Ứng dụng chưa hỗ trợ nộp bài.';

  @override
  String get studentAssignmentLateAllowed =>
      'Đã quá hạn nhưng vẫn được nộp muộn.';

  @override
  String get studentAssignmentLateClosed => 'Đã quá hạn nộp.';

  @override
  String get studentAssignmentTypeHomework => 'Bài tập về nhà';

  @override
  String get studentAssignmentTypeProject => 'Dự án';

  @override
  String get studentAssignmentTypeLiveCoding => 'Lập trình trực tiếp';

  @override
  String get studentAssignmentDescription => 'Đề bài';

  @override
  String get studentAssignmentNoDescription => 'Chưa có đề bài.';

  @override
  String get studentAssignmentOpenCourse => 'Mở khoá học';

  @override
  String get studentAssignmentDetailTitle => 'Chi tiết bài tập';

  @override
  String get studentAssignmentsEmptyTab => 'Không có bài tập nào';

  @override
  String get studentAssignmentsEmptyHomeTitle => 'Không còn bài tập tồn đọng';

  @override
  String get studentAssignmentsEmptyHomeMessage =>
      'Tuyệt vời! Bạn đã hoàn thành tất cả nhiệm vụ được giao.';

  @override
  String get studentAssignmentsLoadFailed => 'Không tải được bài tập';

  @override
  String get studentAssignmentCourseFallback => 'Bài tập lớp';

  @override
  String get studentSearchHint => 'Tìm kiếm khóa học, bài học...';

  @override
  String get studentSearchRecent => 'Tìm kiếm gần đây';

  @override
  String get studentSearchClearAll => 'Xóa tất cả';

  @override
  String get studentSearchRecommended => 'Gợi ý riêng cho bạn';

  @override
  String get studentSearchPersonalized => 'Cá nhân hóa';

  @override
  String get studentSearchNoRecommendations => 'Chưa có gợi ý khóa học';

  @override
  String get studentSearchNoResults => 'Không tìm thấy kết quả';

  @override
  String studentSearchEmptyQuery(String query) {
    return 'Không có kết quả cho \"$query\". Thử từ khóa khác.';
  }

  @override
  String studentSearchResultCount(int count) {
    return '$count kết quả';
  }

  @override
  String studentSearchLessons(int count) {
    return '$count bài';
  }

  @override
  String get studentSearchAll => 'Tất cả';

  @override
  String get studentSearchCourse => 'Khóa học';

  @override
  String get studentSearchLesson => 'Bài học';

  @override
  String get studentSearchQuiz => 'Trắc nghiệm';

  @override
  String get studentSearchHistoryReason => 'Liên quan đến tìm kiếm của bạn';

  @override
  String get studentSearchLearningReason => 'Liên quan đến khóa học đang học';

  @override
  String studentSearchRatingReason(String rating) {
    return 'Học viên đánh giá: $rating';
  }

  @override
  String get studentSearchDiscoverReason => 'Khám phá khóa học này';

  @override
  String get studentHelpUnavailable => 'Trò chuyện trực tiếp (Chưa khả dụng)';

  @override
  String get studentHelpUnavailableDescription => 'Tính năng này chưa khả dụng';

  @override
  String get studentHelpEmailAddress => 'support@fortex.edu.vn';

  @override
  String get studentPortfolioDemo => 'DEMO — Dữ liệu portfolio mẫu';

  @override
  String get studentPortfolioUnavailable => 'Portfolio chưa khả dụng';

  @override
  String get studentPortfolioAccountCategory => 'TÀI KHOẢN HỌC VIÊN';

  @override
  String get studentPortfolioProfileTitle => 'Thông tin cá nhân';

  @override
  String get studentGradesTitle => 'Điểm của tôi';

  @override
  String get studentGradesEmpty =>
      'Chưa có điểm. Điểm sẽ hiện sau khi giảng viên chấm bài.';

  @override
  String get studentGradesNoData => 'Chưa có dữ liệu';

  @override
  String studentGradesGradedBy(String name) {
    return 'Chấm bởi $name';
  }

  @override
  String studentGradesScore(String score, String maxScore) {
    return '$score/$maxScore';
  }

  @override
  String get studentAttendanceTitle => 'Chuyên cần';

  @override
  String get studentAttendanceEmpty => 'Chưa có buổi học nào được điểm danh.';

  @override
  String get studentAttendancePresent => 'Có mặt';

  @override
  String get studentAttendanceAbsent => 'Vắng';

  @override
  String get studentAttendanceLate => 'Muộn';

  @override
  String get studentAttendanceExcused => 'Có phép';

  @override
  String get studentAttendanceUnknown => 'Chưa có dữ liệu';

  @override
  String get studentAttendanceLoadMore => 'Xem thêm';

  @override
  String studentAttendanceLateMinutes(int count) {
    return 'Muộn $count phút';
  }

  @override
  String studentLessonContentSectionLessonBadge(int section, int lesson) {
    return 'Buổi $section • Bài $lesson';
  }

  @override
  String get studentLessonContentStatusCompleted => 'Đã hoàn thành';

  @override
  String get studentLessonContentStatusInProgress => 'Đang học';

  @override
  String studentLessonContentProgressLabel(int percent) {
    return 'Tiến độ bài học: $percent%';
  }

  @override
  String studentLessonContentTotalDuration(String duration) {
    return 'Tổng thời lượng: $duration';
  }

  @override
  String get studentLessonContentDescriptionTitle => 'Giới thiệu bài học';

  @override
  String get studentLessonContentOutlineTitle => 'Lộ trình chi tiết';

  @override
  String studentLessonContentPartCount(int count) {
    return '$count phần học';
  }

  @override
  String get studentLessonContentEmpty => 'Bài học chưa có nội dung';

  @override
  String get studentLessonContentTypeVideo => 'Video';

  @override
  String get studentLessonContentTypeArticle => 'Bài viết';

  @override
  String get studentLessonContentTypeExercise => 'Bài tập';

  @override
  String get studentLessonContentTypeQuiz => 'Quiz';

  @override
  String get studentLessonContentTypeLivestream => 'Trực tiếp';

  @override
  String get studentLessonContentTypeOther => 'Nội dung';

  @override
  String get studentLessonContentViewed => 'Đã xem';

  @override
  String get studentAchievementTrendNoData => 'Chưa có dữ liệu học theo tuần';

  @override
  String studentAchievementTotalStudyMinutes(int minutes) {
    return 'Tổng thời gian học: $minutes phút';
  }

  @override
  String get studentAchievementWeekdayMon => 'T2';

  @override
  String get studentAchievementWeekdayTue => 'T3';

  @override
  String get studentAchievementWeekdayWed => 'T4';

  @override
  String get studentAchievementWeekdayThu => 'T5';

  @override
  String get studentAchievementWeekdayFri => 'T6';

  @override
  String get studentAchievementWeekdaySat => 'T7';

  @override
  String get studentAchievementWeekdaySun => 'CN';

  @override
  String studentAchievementLevelBadge(int level) {
    return 'CẤP ĐỘ $level';
  }

  @override
  String studentAchievementLevelLabel(int level) {
    return 'Cấp độ $level';
  }

  @override
  String studentAchievementLevelProgressTo(int level) {
    return 'Tiến độ lên cấp $level';
  }

  @override
  String studentAchievementLevelProgressHint(int percent, int level) {
    return 'Đã hoàn thành $percent% cấp $level';
  }

  @override
  String get studentAchievementLevelProgressComplete =>
      'Đã hoàn thành mốc mục tiêu của cấp độ hiện tại!';

  @override
  String studentAchievementXpValue(String xp) {
    return '$xp XP';
  }

  @override
  String studentAchievementXpEarned(String xp) {
    return '$xp XP tích lũy';
  }

  @override
  String studentAchievementBadgeCount(int count) {
    return '$count huy hiệu';
  }

  @override
  String studentAchievementBadgesUnlocked(int count) {
    return '$count huy hiệu đã mở khóa';
  }

  @override
  String studentAchievementStreakTitle(int count) {
    return 'Chuỗi học $count ngày';
  }

  @override
  String studentAchievementPodStreakValue(int count) {
    return '$count Ngày';
  }

  @override
  String get studentAchievementPodStreakLabel => 'Chuỗi kỷ luật';

  @override
  String studentAchievementPodHoursValue(String hours) {
    return '$hours Giờ';
  }

  @override
  String get studentAchievementPodHoursLabel => 'Tích lũy học';

  @override
  String studentAchievementPodLessonsValue(int count) {
    return '$count Bài';
  }

  @override
  String get studentAchievementPodLessonsLabel => 'Đã hoàn thành';

  @override
  String get studentAchievementHeroStreakLabel => 'ngày liên tục';

  @override
  String get studentAchievementHeroCoursesLabel => 'khóa hoàn tất';

  @override
  String get studentAchievementHeroStudiedLabel => 'đã học';

  @override
  String get studentAchievementLevelProgress => 'Tiến trình thăng cấp';

  @override
  String get studentAchievementContinueTag => 'TIẾP TỤC HỌC';

  @override
  String get studentAchievementContinueCourseFallback => 'Khóa học của bạn';

  @override
  String studentAchievementContinueLesson(int number) {
    return 'Bài $number';
  }

  @override
  String get studentCertificateSectionIssued => 'Chứng chỉ đã cấp';

  @override
  String get studentCertificateEmptyCategory =>
      'Chưa có chứng chỉ nào trong danh mục này';

  @override
  String get studentCertificateCourseFallback => 'Khóa học';

  @override
  String studentCertificateIssuedCount(int count) {
    return '$count chứng chỉ đã cấp';
  }

  @override
  String get studentCertificateHeroOverline => 'HỒ SƠ NĂNG LỰC HỌC THUẬT';

  @override
  String get studentCertificateHeroTitle => 'Chứng chỉ & Văn bằng';

  @override
  String get studentCertificateHeroVerifyNote =>
      'Mỗi chứng chỉ có mã số để tra cứu xác thực';

  @override
  String get studentCertificateCardTag => 'CHỨNG CHỈ HOÀN THÀNH';

  @override
  String get studentCertificateValidBadge => 'CÒN HIỆU LỰC';

  @override
  String get studentCertificateInvalidBadge => 'HẾT HIỆU LỰC';

  @override
  String studentCertificateInstructor(String name) {
    return 'Giảng viên: $name';
  }

  @override
  String get studentInstructorProfileTitle => 'Hồ sơ giảng viên';

  @override
  String get studentInstructorFallbackName => 'Giảng viên';

  @override
  String get studentInstructorVerified => 'Đã xác minh';

  @override
  String studentInstructorJoinedSince(String date) {
    return 'Tham gia từ $date';
  }

  @override
  String get studentInstructorProfileHidden =>
      'Giảng viên đã ẩn thông tin cá nhân. Bạn vẫn có thể xem các khoá học của họ.';

  @override
  String get studentInstructorStatCourses => 'Khoá học';

  @override
  String get studentInstructorStatStudents => 'Học viên';

  @override
  String get studentInstructorStatReviews => 'Lượt đánh giá';

  @override
  String get studentInstructorStatRating => 'Điểm TB';

  @override
  String get studentInstructorNoRating => 'Chưa có';

  @override
  String get studentInstructorAbout => 'Giới thiệu';

  @override
  String get studentInstructorSpecialization => 'Chuyên môn';

  @override
  String get studentInstructorEducation => 'Học vấn';

  @override
  String get studentInstructorExperience => 'Kinh nghiệm';

  @override
  String studentInstructorExperienceYears(int count) {
    return '$count năm kinh nghiệm';
  }

  @override
  String get studentInstructorDepartment => 'Đơn vị';

  @override
  String studentInstructorCoursesOf(String name) {
    return 'Khoá học của $name';
  }

  @override
  String get studentInstructorCoursesTitle => 'Khoá học của giảng viên';

  @override
  String get studentInstructorSeeAll => 'Xem tất cả';

  @override
  String get studentInstructorNoCourses =>
      'Giảng viên này chưa có khoá học nào được xuất bản.';

  @override
  String get studentInstructorLoadFailed => 'Không tải được hồ sơ giảng viên';

  @override
  String get studentInstructorNotFound => 'Không tìm thấy giảng viên này.';

  @override
  String studentInstructorLessons(int count) {
    return '$count bài';
  }

  @override
  String studentInstructorCourseCount(int count) {
    return '$count khoá học';
  }

  @override
  String studentInstructorStudentCount(int count) {
    return '$count học viên';
  }

  @override
  String studentInstructorDurationHoursMinutes(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String studentInstructorDurationMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String get studentInstructorFree => 'Miễn phí';

  @override
  String studentInstructorPrice(String amount) {
    return '$amount ₫';
  }

  @override
  String get studentInstructorLevelBeginner => 'Cơ bản';

  @override
  String get studentInstructorLevelIntermediate => 'Trung cấp';

  @override
  String get studentInstructorLevelAdvanced => 'Nâng cao';

  @override
  String get studentInstructorViewPage => 'Xem trang giảng viên';

  @override
  String get studentInstructorReviewsTitle => 'Đánh giá từ học viên';

  @override
  String get studentInstructorReviewsNoData =>
      'Chưa có dữ liệu. Đánh giá được hiển thị trong trang của từng khoá học.';

  @override
  String studentInstructorReviewCount(int count) {
    return '($count đánh giá)';
  }

  @override
  String get studentNotesComposerHint => 'Ghi lại điều bạn vừa học...';

  @override
  String studentNotesAtTimestamp(String time) {
    return 'Tại $time';
  }

  @override
  String get studentNotesSaveButton => 'Lưu ghi chú';

  @override
  String get studentNotesSaving => 'Đang lưu...';

  @override
  String studentNotesHeader(int count) {
    return 'Ghi chú của bạn ($count)';
  }

  @override
  String get studentNotesSyncedBadge => 'Đồng bộ với web';

  @override
  String get studentNotesEmptyTitle => 'Chưa có ghi chú nào';

  @override
  String get studentNotesEmptyMessage =>
      'Hãy ghi chép để nhớ những gì bạn đã học!';

  @override
  String get studentNotesLoadFailed => 'Không tải được ghi chú.';

  @override
  String get studentNotesCreated => 'Đã lưu ghi chú';

  @override
  String get studentNotesUpdated => 'Đã cập nhật ghi chú';

  @override
  String get studentNotesDeleted => 'Đã xoá ghi chú';

  @override
  String get studentNotesCopied => 'Đã sao chép ghi chú vào bộ nhớ tạm';

  @override
  String get studentNotesCopyTooltip => 'Sao chép ghi chú';

  @override
  String get studentNotesEditTooltip => 'Sửa ghi chú';

  @override
  String get studentNotesDeleteTooltip => 'Xoá ghi chú';

  @override
  String get studentNotesDeleteConfirmTitle => 'Xoá ghi chú này?';

  @override
  String get studentNotesDeleteConfirmMessage =>
      'Ghi chú này sẽ bị xoá vĩnh viễn.';

  @override
  String get studentNotesDeleteButton => 'Xoá';

  @override
  String get studentNotesForbidden =>
      'Bạn cần ghi danh khoá học để dùng ghi chú.';

  @override
  String get studentNotesSaveFailed =>
      'Không lưu được ghi chú. Nội dung bạn gõ vẫn được giữ lại.';

  @override
  String get studentNotesDeleteFailed => 'Không xoá được ghi chú.';

  @override
  String get studentNotesJustNow => 'Vừa xong';

  @override
  String studentNotesMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String studentNotesHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String studentNotesDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String studentReviewCount(int count) {
    return '$count đánh giá';
  }

  @override
  String get studentReviewEmpty => 'Khoá học chưa có đánh giá nào.';

  @override
  String get studentReviewLoadFailed => 'Không tải được đánh giá.';

  @override
  String get studentReviewLoadMore => 'Xem thêm đánh giá';

  @override
  String get studentReviewWriteTitle => 'Viết đánh giá của bạn';

  @override
  String get studentReviewEditTitle => 'Sửa đánh giá của bạn';

  @override
  String get studentReviewYourReview => 'Đánh giá của bạn';

  @override
  String get studentReviewCommentHint =>
      'Chia sẻ cảm nhận của bạn về khoá học (không bắt buộc)';

  @override
  String get studentReviewSubmit => 'Gửi đánh giá';

  @override
  String get studentReviewUpdate => 'Cập nhật đánh giá';

  @override
  String get studentReviewCancel => 'Huỷ';

  @override
  String get studentReviewEdit => 'Sửa';

  @override
  String get studentReviewDelete => 'Xoá';

  @override
  String get studentReviewDeleteConfirmTitle => 'Xoá đánh giá của bạn?';

  @override
  String get studentReviewDeleteConfirmMessage =>
      'Đánh giá của bạn sẽ bị gỡ khỏi khoá học.';

  @override
  String studentReviewStarLabel(int count) {
    return '$count sao';
  }

  @override
  String get studentReviewRatingRequired => 'Chọn số sao để gửi đánh giá.';

  @override
  String studentReviewHelpful(int count) {
    return 'Hữu ích ($count)';
  }

  @override
  String get studentReviewAnonymous => 'Học viên';

  @override
  String get studentReviewCreated => 'Đã gửi đánh giá. Cảm ơn bạn!';

  @override
  String get studentReviewUpdated => 'Đã cập nhật đánh giá';

  @override
  String get studentReviewDeleted => 'Đã xoá đánh giá';

  @override
  String get studentReviewNotEnrolled =>
      'Chỉ học viên đã ghi danh (không phải giảng viên của khoá) mới đánh giá được.';

  @override
  String get studentReviewAlreadyReviewed =>
      'Bạn đã đánh giá khoá học này rồi.';

  @override
  String get studentReviewNotFound => 'Đánh giá này không còn tồn tại.';

  @override
  String get studentReviewActionFailed =>
      'Không thực hiện được. Vui lòng thử lại.';

  @override
  String get studentReviewEnrollToWrite =>
      'Ghi danh khoá học để viết đánh giá.';

  @override
  String get studentNotesVideoDemoBadge => 'VIDEO MẪU (DEMO)';

  @override
  String studentNotesTooLong(int max) {
    return 'Ghi chú tối đa $max ký tự.';
  }

  @override
  String studentNotesCharCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String studentHelpEmailOpenFailed(String email) {
    return 'Không mở được ứng dụng email. Vui lòng gửi thư tới $email.';
  }

  @override
  String get studentCoinsTitle => 'Xu của tôi';

  @override
  String studentCoinsBalance(String amount) {
    return 'Số dư: $amount xu';
  }

  @override
  String get studentCoinsHistory => 'Lịch sử giao dịch';

  @override
  String get studentCoinsTransaction => 'Giao dịch xu';

  @override
  String get studentCoinsEmpty => 'Chưa có giao dịch';

  @override
  String get studentCoinsRewards => 'Quà đổi xu';

  @override
  String get studentCoinsRewardsEmpty => 'Chưa có quà đổi xu';

  @override
  String studentCoinsCost(String amount) {
    return '$amount xu';
  }

  @override
  String get studentCoinsRedeem => 'Đổi quà';

  @override
  String studentCoinsConfirm(String title, String amount) {
    return 'Đổi $title với $amount xu?';
  }

  @override
  String get studentCoinsCancel => 'Huỷ';

  @override
  String get studentCoinsSuccess => 'Đã đổi quà. Xem trong Voucher của tôi.';

  @override
  String get studentCoinsInsufficient => 'Không đủ xu';

  @override
  String get studentCoinsOutOfStock => 'Hết quà';

  @override
  String get studentCoinsOwned => 'Bạn đã có voucher này';

  @override
  String get studentCoinsUnavailable => 'Quà hiện chưa đổi được';

  @override
  String get studentCoinsMore => 'Tải thêm';

  @override
  String get studentVoucherTitle => 'Voucher của tôi';

  @override
  String get studentVoucherEmpty => 'Chưa có voucher';

  @override
  String get studentVoucherWeb => 'Dùng khi mua khoá học trên web.';

  @override
  String get studentVoucherActive => 'Có thể sử dụng';

  @override
  String get studentVoucherInactive => 'Không hoạt động';

  @override
  String get studentVoucherExpired => 'Hết hạn';

  @override
  String get studentVoucherUnavailable => 'Hiện chưa dùng được';

  @override
  String get studentVoucherUsageNote =>
      'Chưa có lịch sử sử dụng cá nhân. Máy chủ kiểm tra điều kiện sử dụng.';

  @override
  String studentVoucherDiscount(String amount) {
    return 'Giảm $amount';
  }

  @override
  String studentVoucherPoints(String amount) {
    return '$amount điểm';
  }

  @override
  String get studentVoucherNoData => 'Chưa có thông tin giảm giá';

  @override
  String studentVoucherExpiry(String date) {
    return 'Hạn dùng: $date';
  }

  @override
  String get studentVoucherNoExpiry => 'Không có hạn dùng';

  @override
  String get studentVoucherCopy => 'Sao chép mã';

  @override
  String get studentVoucherCopied => 'Đã sao chép mã';

  @override
  String get studentVoucherCopyFailed =>
      'Chưa sao chép được. Hãy chọn mã để sao chép thủ công.';

  @override
  String get studentLeaderboardTitle => 'Bảng xếp hạng';

  @override
  String get studentLeaderboardScope => 'Phạm vi';

  @override
  String get studentLeaderboardGlobal => 'Toàn hệ thống';

  @override
  String get studentLeaderboardWeekly => 'Tuần';

  @override
  String get studentLeaderboardMonthly => 'Tháng';

  @override
  String get studentLeaderboardAllTime => 'Toàn thời gian';

  @override
  String get studentLeaderboardMyRank => 'Hạng của tôi';

  @override
  String get studentLeaderboardUnranked =>
      'Chưa có dữ liệu thứ hạng trong kỳ này.';

  @override
  String get studentLeaderboardClassUnranked =>
      'Chưa có thứ hạng của bạn trong 100 người đầu của lớp.';

  @override
  String get studentLeaderboardEmpty => 'Chưa có học viên trên bảng xếp hạng.';

  @override
  String get studentLeaderboardAnonymous => 'Học viên ẩn danh';

  @override
  String get studentLeaderboardTopLimit => 'Hiển thị tối đa 100 học viên.';

  @override
  String get studentLeaderboardClassesError => 'Không tải được danh sách lớp.';

  @override
  String get studentLeaderboardMyRankError => 'Không tải được hạng của bạn.';

  @override
  String get studentLeaderboardUnavailable =>
      'Bảng xếp hạng không còn khả dụng hoặc bạn không có quyền xem.';

  @override
  String studentLeaderboardPoints(int points) {
    return '$points điểm';
  }

  @override
  String studentLeaderboardRank(int rank) {
    return 'Hạng $rank';
  }

  @override
  String studentLeaderboardPointsCount(int points) {
    return '$points điểm';
  }

  @override
  String get studentPublicProfileTitle => 'Hồ sơ công khai';

  @override
  String get studentPublicProfilePrivate => 'Hồ sơ này ở chế độ riêng tư.';

  @override
  String get studentPublicProfileNotFound => 'Không tìm thấy hồ sơ.';

  @override
  String studentPublicProfileJoined(String date) {
    return 'Ngày tham gia: $date';
  }

  @override
  String get studentPublicProfileLevel => 'Cấp độ';

  @override
  String get studentPublicProfilePoints => 'Điểm';

  @override
  String get studentPublicProfileStreak => 'Chuỗi ngày học';

  @override
  String get studentPublicProfileCourseCount => 'Số khoá hoàn thành';

  @override
  String get studentPublicProfileAchievements => 'Thành tích nổi bật';

  @override
  String get studentPublicProfileCourses => 'Khoá học đã hoàn thành';

  @override
  String get studentPublicProfileActivity => 'Hoạt động học tập';

  @override
  String studentPublicProfileActivityCount(int count) {
    return '$count hoạt động';
  }

  @override
  String get studentPublicProfileEmpty => 'Chưa có dữ liệu.';

  @override
  String get studentCertVerifyTitle => 'Xác thực chứng chỉ';

  @override
  String get studentCertVerifyNumber => 'Số chứng chỉ';

  @override
  String get studentCertVerifySubmit => 'Xác thực';

  @override
  String get studentCertVerifyRequired => 'Vui lòng nhập số chứng chỉ.';

  @override
  String get studentCertVerifyValid => 'Chứng chỉ hợp lệ';

  @override
  String get studentCertVerifyInvalid =>
      'Chứng chỉ không hợp lệ hoặc không tìm thấy.';

  @override
  String get studentCertVerifyRevoked => 'Chứng chỉ này đã bị thu hồi.';

  @override
  String get studentCertVerifyName => 'Người học';

  @override
  String get studentCertVerifyCourse => 'Khoá học';

  @override
  String studentCertVerifyIssued(String date) {
    return 'Ngày cấp: $date';
  }

  @override
  String get studentDiscussionForumTitle => 'Diễn đàn thảo luận';

  @override
  String get studentDiscussionDetailTitle => 'Thảo luận';

  @override
  String get studentDiscussionLessonTab => 'Hỏi đáp';

  @override
  String get studentDiscussionCategoryAll => 'Tất cả';

  @override
  String get studentDiscussionCategoryProgramming => 'Lập trình';

  @override
  String get studentDiscussionCategoryDesign => 'Thiết kế';

  @override
  String get studentDiscussionCategoryLearningTips => 'Mẹo học';

  @override
  String get studentDiscussionCategoryProject => 'Dự án';

  @override
  String get studentDiscussionCategoryQna => 'Hỏi đáp';

  @override
  String get studentDiscussionCategoryGeneral => 'Chung';

  @override
  String get studentDiscussionForumEmpty => 'Chưa có bài viết nào.';

  @override
  String get studentDiscussionLessonEmpty =>
      'Chưa có câu hỏi nào cho bài này. Hãy đặt câu hỏi đầu tiên!';

  @override
  String get studentDiscussionNewPost => 'Tạo bài viết';

  @override
  String get studentDiscussionAskQuestion => 'Đặt câu hỏi';

  @override
  String get studentDiscussionTitleLabel => 'Tiêu đề';

  @override
  String get studentDiscussionContentLabel => 'Nội dung';

  @override
  String get studentDiscussionCategoryLabel => 'Chủ đề';

  @override
  String studentDiscussionTitleTooShort(int min) {
    return 'Tiêu đề cần ít nhất $min ký tự';
  }

  @override
  String studentDiscussionTitleTooLong(int max) {
    return 'Tiêu đề tối đa $max ký tự';
  }

  @override
  String get studentDiscussionContentRequired => 'Vui lòng nhập nội dung';

  @override
  String get studentDiscussionSubmit => 'Đăng';

  @override
  String get studentDiscussionPosted => 'Đã đăng';

  @override
  String get studentDiscussionSubmitFailed =>
      'Chưa đăng được. Vui lòng thử lại.';

  @override
  String studentDiscussionReplyCount(int count) {
    return '$count bình luận';
  }

  @override
  String get studentDiscussionUpvote => 'Đánh dấu hữu ích';

  @override
  String get studentDiscussionRemoveUpvote => 'Bỏ đánh dấu hữu ích';

  @override
  String get studentDiscussionAuthorUnknown => 'Người dùng';

  @override
  String studentDiscussionCommentsTitle(int count) {
    return 'Bình luận ($count)';
  }

  @override
  String get studentDiscussionCommentsEmpty => 'Chưa có bình luận nào.';

  @override
  String get studentDiscussionCommentHint => 'Viết bình luận...';

  @override
  String get studentDiscussionCommentSend => 'Gửi bình luận';

  @override
  String get studentDiscussionCommentFailed =>
      'Chưa gửi được bình luận. Vui lòng thử lại.';

  @override
  String get studentDiscussionDelete => 'Xoá';

  @override
  String get studentDiscussionDeletePostTitle => 'Xoá bài viết này?';

  @override
  String get studentDiscussionDeletePostMessage =>
      'Bài viết và các bình luận sẽ bị xoá. Không thể hoàn tác.';

  @override
  String get studentDiscussionDeleteCommentTitle => 'Xoá bình luận này?';

  @override
  String get studentDiscussionDeleteCommentMessage => 'Không thể hoàn tác.';

  @override
  String get studentDiscussionDeleted => 'Đã xoá';

  @override
  String get studentDiscussionForbidden =>
      'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get studentDiscussionNotEnrolled =>
      'Bạn cần đăng ký khoá học để xem và đặt câu hỏi.';

  @override
  String get studentDiscussionNotFound =>
      'Bài viết không tồn tại hoặc đã bị gỡ.';

  @override
  String get studentDiscussionLessonNotFound => 'Không tìm thấy bài học.';

  @override
  String get studentDiscussionLoadMore => 'Xem thêm';

  @override
  String get studentDiscussionLoadMoreFailed => 'Không tải thêm được.';

  @override
  String get studentDiscussionActionFailed =>
      'Chưa cập nhật được. Vui lòng thử lại.';

  @override
  String get studentDiscussionRefreshFailed =>
      'Không làm mới được, đang hiển thị dữ liệu cũ.';

  @override
  String get studentDiscussionOpenDetail => 'Xem thảo luận';

  @override
  String get studentCoinsPending =>
      'Lần đổi quà trước đang xử lý. Hãy thử lại sau ít phút.';

  @override
  String get studentLiveRoomTitle => 'Lớp học trực tiếp';

  @override
  String get studentLiveLoading => 'Đang vào lớp…';

  @override
  String get studentLiveConnecting => 'Đang kết nối phòng học…';

  @override
  String get studentLiveReconnecting => 'Mất kết nối, đang kết nối lại…';

  @override
  String get studentLiveDisconnected => 'Bạn đã mất kết nối với phòng học.';

  @override
  String get studentLiveReconnectButton => 'Kết nối lại';

  @override
  String get studentLiveWaitingTeacher =>
      'Giáo viên chưa bật camera hoặc chia sẻ màn hình.';

  @override
  String get studentLiveAudioActive => 'Đang phát âm thanh của giáo viên';

  @override
  String studentLiveScreenShareLabel(String name) {
    return '$name · Màn hình';
  }

  @override
  String get studentLiveViewOnlyHint =>
      'Bạn đang xem và nghe. Micro và camera của bạn luôn tắt.';

  @override
  String studentLiveParticipantCount(int count) {
    return '$count người khác trong phòng';
  }

  @override
  String get studentLiveLeaveButton => 'Rời lớp';

  @override
  String get studentLiveBackButton => 'Quay lại';

  @override
  String get studentLiveErrorNotStarted =>
      'Buổi học chưa bắt đầu. Vui lòng quay lại khi giáo viên bắt đầu buổi học.';

  @override
  String get studentLiveErrorEnded => 'Buổi học đã kết thúc.';

  @override
  String get studentLiveErrorNotMember =>
      'Bạn không thuộc lớp của buổi học này.';

  @override
  String get studentLiveErrorKicked =>
      'Giáo viên đã mời bạn ra khỏi buổi học này.';

  @override
  String get studentLiveErrorFull =>
      'Phòng học đã đủ người. Vui lòng thử lại sau.';

  @override
  String get studentLiveErrorNotFound => 'Không tìm thấy buổi học.';

  @override
  String get studentLiveErrorUnavailable =>
      'Dịch vụ học trực tuyến hiện chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get studentLiveErrorConnectFailed =>
      'Không kết nối được phòng học. Kiểm tra mạng rồi thử lại.';

  @override
  String get studentLiveErrorDuplicate =>
      'Bạn đã vào buổi học này trên thiết bị khác.';

  @override
  String get studentLiveJoinButton => 'Vào lớp trực tiếp';

  @override
  String get studentLiveNowTitle => 'Đang diễn ra';

  @override
  String get studentLiveSessionsError => 'Không tải được buổi học trực tiếp.';

  @override
  String get studentLiveUntitled => 'Buổi học trực tiếp';

  @override
  String get studentContestsTitle => 'Cuộc thi';

  @override
  String get studentContestTabAll => 'Tất cả';

  @override
  String get studentContestTabActive => 'Đang diễn ra';

  @override
  String get studentContestTabUpcoming => 'Sắp diễn ra';

  @override
  String get studentContestTabEnded => 'Đã kết thúc';

  @override
  String get studentContestTabFinalized => 'Đã có kết quả';

  @override
  String get studentContestTabMine => 'Cuộc thi của tôi';

  @override
  String get studentContestEmpty => 'Chưa có cuộc thi nào';

  @override
  String get studentContestEmptyMine => 'Bạn chưa đăng ký cuộc thi nào';

  @override
  String get studentContestEmptyFiltered => 'Không có cuộc thi nào ở mục này';

  @override
  String get studentContestLoadFailed => 'Không tải được cuộc thi';

  @override
  String get studentContestLoadMore => 'Tải thêm';

  @override
  String get studentContestTypeQuiz => 'Trắc nghiệm';

  @override
  String get studentContestTypeCoding => 'Lập trình';

  @override
  String get studentContestPhaseUpcoming => 'Sắp diễn ra';

  @override
  String get studentContestPhaseActive => 'Đang diễn ra';

  @override
  String get studentContestPhaseEnded => 'Đã kết thúc';

  @override
  String get studentContestPhaseFinalized => 'Đã có kết quả';

  @override
  String get studentContestPhaseOther => 'Không khả dụng';

  @override
  String studentContestStartsAt(String time) {
    return 'Bắt đầu: $time';
  }

  @override
  String studentContestEndsAt(String time) {
    return 'Kết thúc: $time';
  }

  @override
  String studentContestDuration(int minutes) {
    return '$minutes phút';
  }

  @override
  String studentContestQuestionCount(int count) {
    return '$count câu hỏi';
  }

  @override
  String studentContestParticipants(int count) {
    return '$count người tham gia';
  }

  @override
  String studentContestParticipantsMax(int count, int max) {
    return '$count/$max người tham gia';
  }

  @override
  String studentContestCourse(String title) {
    return 'Khoá học: $title';
  }

  @override
  String get studentContestDetailTitle => 'Cuộc thi';

  @override
  String get studentContestDescription => 'Mô tả';

  @override
  String get studentContestSchedule => 'Thời gian';

  @override
  String get studentContestPrizes => 'Giải thưởng';

  @override
  String studentContestPrizeRank(int rank) {
    return 'Hạng $rank';
  }

  @override
  String studentContestPrizeRankRange(int from, int to) {
    return 'Hạng $from–$to';
  }

  @override
  String get studentContestPrizeCertificate => 'Chứng nhận';

  @override
  String studentContestPrizeVoucher(String name) {
    return 'Phiếu giảm giá: $name';
  }

  @override
  String studentContestCertificateMin(String percent) {
    return 'Chứng nhận cho bài đạt từ $percent';
  }

  @override
  String get studentContestCodingOnWeb =>
      'Cuộc thi lập trình làm trên web 40Study.';

  @override
  String get studentContestJoin => 'Đăng ký tham gia';

  @override
  String get studentContestStart => 'Bắt đầu làm bài';

  @override
  String get studentContestContinue => 'Tiếp tục làm bài';

  @override
  String get studentContestViewResult => 'Xem kết quả';

  @override
  String get studentContestViewCertificate => 'Xem chứng nhận';

  @override
  String get studentContestViewLeaderboard => 'Bảng xếp hạng';

  @override
  String studentContestRegisteredUpcoming(String time) {
    return 'Bạn đã đăng ký. Cuộc thi bắt đầu lúc $time.';
  }

  @override
  String get studentContestRegisteredMissed =>
      'Bạn đã đăng ký nhưng không làm bài trong thời gian thi.';

  @override
  String get studentContestExpiredInfo =>
      'Bạn đã hết giờ, bài không được tính.';

  @override
  String get studentContestBlockLogin => 'Đăng nhập để tham gia cuộc thi.';

  @override
  String get studentContestBlockRole => 'Chỉ học viên được tham gia cuộc thi.';

  @override
  String get studentContestBlockOwner =>
      'Bạn là người tạo cuộc thi này nên không thể tham gia.';

  @override
  String get studentContestBlockCourse =>
      'Cuộc thi chỉ dành cho học viên của khoá học liên kết.';

  @override
  String get studentContestBlockFull => 'Cuộc thi đã đủ số người tham gia.';

  @override
  String get studentContestBlockClosed => 'Cuộc thi đã đóng đăng ký.';

  @override
  String get studentContestBlockUnknown =>
      'Hiện chưa thể tham gia cuộc thi này.';

  @override
  String studentContestJoinFailed(String reason) {
    return 'Không đăng ký được: $reason';
  }

  @override
  String get studentContestNotFound => 'Không tìm thấy cuộc thi.';

  @override
  String get studentContestErrorNotActive =>
      'Cuộc thi không trong thời gian làm bài.';

  @override
  String get studentContestErrorNotJoined => 'Bạn chưa đăng ký cuộc thi này.';

  @override
  String get studentContestErrorAlreadySubmitted => 'Bạn đã nộp bài.';

  @override
  String get studentContestErrorDeadline => 'Đã hết thời gian làm bài.';

  @override
  String get studentContestErrorRateLimited =>
      'Thao tác quá nhanh, vui lòng đợi một lát.';

  @override
  String get studentContestReadyTitle => 'Sẵn sàng làm bài?';

  @override
  String get studentContestReadyBody =>
      'Đồng hồ chạy khi bạn bấm Bắt đầu và tính theo giờ máy chủ. Hết giờ bài tự nộp. Mỗi thí sinh chỉ nộp một lần.';

  @override
  String get studentContestPreparing => 'Đang chuẩn bị đề thi…';

  @override
  String get studentContestStartFailed => 'Không thể bắt đầu làm bài';

  @override
  String studentContestAnswered(int answered, int total) {
    return 'Đã trả lời $answered/$total câu';
  }

  @override
  String get studentContestTimeLeft => 'Thời gian còn lại';

  @override
  String get studentContestSubmit => 'Nộp bài';

  @override
  String get studentContestSubmitting => 'Đang nộp…';

  @override
  String get studentContestSubmitConfirmTitle => 'Nộp bài thi?';

  @override
  String studentContestSubmitConfirmBody(int answered, int total) {
    return 'Bạn đã trả lời $answered/$total câu. Sau khi nộp không thể sửa.';
  }

  @override
  String get studentContestKeepWorking => 'Làm tiếp';

  @override
  String studentContestSubmitFailed(String reason) {
    return 'Nộp bài chưa thành công, đáp án vẫn được giữ. $reason';
  }

  @override
  String get studentContestRetrySubmit => 'Nộp lại';

  @override
  String get studentContestTimeUp => 'Hết giờ. Đang tự nộp bài…';

  @override
  String get studentContestTimeUpRetry =>
      'Hết giờ. Hãy nộp lại ngay trước khi hết thời gian ân hạn.';

  @override
  String studentContestQuestionLabel(int index) {
    return 'Câu $index';
  }

  @override
  String studentContestPoints(String points) {
    return '$points điểm';
  }

  @override
  String get studentContestHintSingle => 'Chọn một đáp án';

  @override
  String get studentContestHintMultiple => 'Chọn tất cả đáp án đúng';

  @override
  String get studentContestHintTrueFalse => 'Đúng hay sai';

  @override
  String get studentContestHintFill => 'Điền câu trả lời';

  @override
  String get studentContestHintUnsupported =>
      'Loại câu hỏi này chưa hỗ trợ trên app, sẽ để trống.';

  @override
  String get studentContestNoQuestions => 'Đề thi chưa có câu hỏi.';

  @override
  String get studentContestAnswerPlaceholder => 'Nhập câu trả lời…';

  @override
  String get studentContestLeaveTitle => 'Rời màn làm bài?';

  @override
  String get studentContestLeaveBody =>
      'Đồng hồ vẫn chạy ở máy chủ. Bạn có thể quay lại khi còn giờ.';

  @override
  String get studentContestLeave => 'Rời đi';

  @override
  String get studentContestSubmittedTitle => 'Đã nộp bài';

  @override
  String get studentContestAutoSubmittedTitle =>
      'Hết giờ, hệ thống đã tự nộp bài';

  @override
  String studentContestServerScore(String score, String total) {
    return 'Điểm máy chủ chấm: $score/$total';
  }

  @override
  String get studentContestAlreadySubmittedBody =>
      'Mỗi thí sinh chỉ nộp một lần.';

  @override
  String get studentContestExpiredTitle => 'Đã hết giờ làm bài';

  @override
  String get studentContestBackToContest => 'Về trang cuộc thi';

  @override
  String get studentContestResultTitle => 'Kết quả của bạn';

  @override
  String get studentContestResultScore => 'Điểm';

  @override
  String get studentContestResultPercent => 'Tỉ lệ';

  @override
  String get studentContestResultTime => 'Thời gian';

  @override
  String get studentContestResultRank => 'Hạng';

  @override
  String get studentContestRankPending => 'Chưa chốt';

  @override
  String studentContestSubmittedAt(String time) {
    return 'Nộp lúc $time';
  }

  @override
  String get studentContestNoResult => 'Bạn chưa nộp bài cuộc thi này.';

  @override
  String get studentContestResultLoadFailed => 'Không tải được kết quả';

  @override
  String get studentContestAwardTitle => 'Giải thưởng của bạn';

  @override
  String studentContestAwardCertificate(String number) {
    return 'Chứng nhận số $number';
  }

  @override
  String studentContestAwardVoucherCode(String code) {
    return 'Mã: $code';
  }

  @override
  String get studentContestNoAwardFinalized =>
      'Kết quả đã chốt. Lần này bạn chưa đạt giải.';

  @override
  String get studentContestAwardPending =>
      'Hạng và giải thưởng có sau khi chốt kết quả.';

  @override
  String get studentContestReviewTitle => 'Đáp án và giải thích';

  @override
  String studentContestAnswersAt(String time) {
    return 'Đáp án công bố lúc $time.';
  }

  @override
  String get studentContestAnswersPending =>
      'Đáp án công bố sau khi cuộc thi kết thúc.';

  @override
  String studentContestReviewYourAnswer(String answer) {
    return 'Bạn trả lời: $answer';
  }

  @override
  String get studentContestReviewNoAnswer => 'Không trả lời';

  @override
  String studentContestReviewAccepted(String answers) {
    return 'Đáp án chấp nhận: $answers';
  }

  @override
  String get studentContestReviewCorrect => 'Đúng';

  @override
  String get studentContestReviewWrong => 'Sai';

  @override
  String studentContestReviewExplanation(String text) {
    return 'Giải thích: $text';
  }

  @override
  String get studentContestReviewCorrectOption => 'Đáp án đúng';

  @override
  String get studentContestReviewYourOption => 'Bạn chọn';

  @override
  String get studentContestLeaderboardTitle => 'Bảng xếp hạng';

  @override
  String get studentContestLeaderboardEmpty =>
      'Chưa có thí sinh nào được xếp hạng';

  @override
  String get studentContestLeaderboardHidden =>
      'Bảng xếp hạng hiển thị sau khi cuộc thi kết thúc.';

  @override
  String get studentContestLeaderboardLive => 'Xếp hạng tạm thời, chưa chốt';

  @override
  String get studentContestLeaderboardFinal => 'Xếp hạng chính thức';

  @override
  String get studentContestLeaderboardLoadFailed =>
      'Không tải được bảng xếp hạng';

  @override
  String get studentContestYou => 'Bạn';

  @override
  String get studentContestCertificateTitle => 'Chứng nhận cuộc thi';

  @override
  String get studentContestCertificateNone =>
      'Bạn không có chứng nhận cho cuộc thi này.';

  @override
  String get studentContestCertificateLoadFailed => 'Không tải được chứng nhận';

  @override
  String get studentContestCertificateAwarded =>
      'được trao chứng nhận tại cuộc thi';

  @override
  String studentContestCertificateRank(int rank) {
    return 'Đạt hạng $rank';
  }

  @override
  String studentContestCertificateNumber(String number) {
    return 'Số chứng nhận: $number';
  }

  @override
  String studentContestCertificateIssued(String date) {
    return 'Ngày cấp: $date';
  }

  @override
  String get drawerNotifications => 'Thông báo';

  @override
  String get drawerBookmarks => 'Đã lưu';

  @override
  String get drawerSearch => 'Tìm kiếm';

  @override
  String get drawerSettings => 'Cài đặt';

  @override
  String get drawerHelp => 'Trợ giúp';

  @override
  String get drawerLogout => 'Đăng xuất';

  @override
  String get drawerStudyCommunitySection => 'Học tập & cộng đồng';

  @override
  String get studentQuizSkip => 'Bỏ qua';

  @override
  String get studentQuizContinue => 'Tiếp tục';

  @override
  String get studentQuizConfirmSubmitTitle => 'Xác nhận nộp bài';

  @override
  String studentQuizConfirmUnanswered(int count) {
    return 'Bạn còn $count câu chưa trả lời.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?';
  }

  @override
  String studentQuizConfirmUnansweredFlagged(int count, int flagged) {
    return 'Bạn còn $count câu chưa trả lời và $flagged câu đang đánh dấu xem lại.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?';
  }

  @override
  String studentQuizConfirmFlagged(int flagged) {
    return 'Bạn đang có $flagged câu đánh dấu xem lại.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?';
  }

  @override
  String get studentQuizKeepWorking => 'Làm tiếp';

  @override
  String get studentQuizSubmitNow => 'Nộp bài ngay';

  @override
  String studentQuizHeaderProgress(int current, int total, int answered) {
    return 'Câu $current/$total • Đã làm $answered/$total';
  }

  @override
  String get studentQuizQuestionPalette => 'Ma trận câu hỏi';

  @override
  String get studentLearningCategory => 'HỌC PHẦN & KHÓA HỌC';

  @override
  String get studentLearningTitle => 'Học tập của tôi';

  @override
  String get studentLearningLoadError => 'Không thể tải nội dung học tập';

  @override
  String get studentLearningRefreshFailed =>
      'Không thể làm mới. Đang hiển thị dữ liệu đã tải trước đó.';

  @override
  String get studentLearningMyCourses => 'Khóa học của tôi';

  @override
  String get studentLearningRecent => 'Gần đây';

  @override
  String get studentLearningRecommended => 'Gợi ý cho bạn';

  @override
  String get studentLearningEmptyTitle => 'Bạn chưa tham gia khóa học nào';

  @override
  String get studentLearningEmptyMessage =>
      'Khám phá các khóa học phù hợp với bạn.';

  @override
  String get studentLearningExploreCourses => 'Khám phá khóa học';

  @override
  String get studentLearningEmptyAll => 'Không có khóa học nào.';

  @override
  String get studentLearningEmptyInProgress =>
      'Không có khóa học nào đang học.';

  @override
  String get studentLearningEmptyCompleted =>
      'Bạn chưa hoàn thành khóa học nào.';

  @override
  String get studentLearningEmptyUpcoming => 'Không có khóa học nào sắp tới.';

  @override
  String get studentCourseHeroCompleted => 'Hoàn thành';

  @override
  String get studentCourseHeroInProgress => 'Đang học';

  @override
  String get studentCourseHeroNotStarted => 'Chưa bắt đầu';

  @override
  String studentCourseHeroStudents(String count) {
    return '$count học viên';
  }

  @override
  String get drawerCloseMenu => 'Đóng menu';

  @override
  String get studentAchievementBadgesLoadFailed =>
      'Không tải được huy hiệu. Vui lòng thử lại.';

  @override
  String get authChangePasswordRevokeOthers =>
      'Đăng xuất khỏi các thiết bị khác';

  @override
  String get authChangePasswordRevokeOthersHint =>
      'Tất cả các phiên đăng nhập khác sẽ bị đăng xuất';

  @override
  String get authEditProfileEmailVerified => 'Đã xác thực';

  @override
  String studentW1LessonHeaderTitle(int index, String title) {
    return 'Bài $index. $title';
  }

  @override
  String get studentW1LessonBookmarkCourse => 'Lưu khóa học';

  @override
  String get studentW1LessonUnbookmarkCourse => 'Bỏ lưu khóa học';

  @override
  String get studentW1ContinueCourseCompleted => 'Đã hoàn thành khóa học';

  @override
  String studentW1ContinueLessonMeta(int lesson, int minutes) {
    return 'Bài $lesson · $minutes phút';
  }

  @override
  String get studentW2CertificateLinkCopied =>
      'Đã sao chép liên kết xác thực chứng chỉ';

  @override
  String get studentW2CertificateCodeCopied => 'Đã sao chép mã chứng chỉ';

  @override
  String get studentW2CertificateOpenFailed => 'Không mở được liên kết';

  @override
  String get studentW2AcademicTitle1 => 'Tân Khoa Nhập Môn';

  @override
  String get studentW2AcademicTitle2 => 'Tân Khoa Tinh Thông';

  @override
  String get studentW2AcademicTitle3 => 'Học Giả Tiến Bộ';

  @override
  String get studentW2AcademicTitle4 => 'Học Giả Vững Vàng';

  @override
  String get studentW2AcademicTitle5 => 'Học Giả Tinh Hoa';

  @override
  String get studentW2AcademicTitle6 => 'Học Viện Danh Dự';

  @override
  String get studentW2AcademicTitle7 => 'Học Sĩ Uyên Bác';

  @override
  String get studentW2AcademicTitle8 => 'Học Sĩ Tinh Thông';

  @override
  String get studentW2AcademicTitle9 => 'Đại Học Sĩ ForteX';

  @override
  String get studentW2AcademicShort1 => 'Tân Khoa';

  @override
  String get studentW2AcademicShort2 => 'Tinh Thông';

  @override
  String get studentW2AcademicShort3 => 'Tiến Bộ';

  @override
  String get studentW2AcademicShort4 => 'Vững Vàng';

  @override
  String get studentW2AcademicShort5 => 'Tinh Hoa';

  @override
  String get studentW2AcademicShort6 => 'Danh Dự';

  @override
  String get studentW2AcademicShort7 => 'Uyên Bác';

  @override
  String get studentW2AcademicShort8 => 'Học Sĩ';

  @override
  String get studentW2AcademicJourneyLabel => 'HÀNH TRÌNH HỌC THUẬT';

  @override
  String get studentW2LevelRoadmapTitle => 'Bản Đồ Tiến Hóa Cấp Bậc';

  @override
  String get studentW2InProgress => 'Đang diễn ra';

  @override
  String get studentW2AchievementHeaderLabel => 'BẢNG VÀNG THÀNH TÍCH';

  @override
  String get studentW2AchievementHeaderTitle => 'Thành tích & Điểm thưởng';

  @override
  String get studentW2AchievementLoadFailed => 'Không thể tải thành tích';

  @override
  String get studentW2BadgeCategoryEmpty =>
      'Chưa có huy hiệu nào trong danh mục này';

  @override
  String get studentW2BadgeNoDescription => 'Chưa có mô tả';

  @override
  String get studentW2BadgeEarned => 'Đã đạt';

  @override
  String get studentW2BadgeLocked => 'Chưa mở khóa';

  @override
  String get studentW2RecentBadgesEmptyTitle => 'Chưa mở khóa huy hiệu nào';

  @override
  String get studentW2RecentBadgesEmptyHint =>
      'Hoàn thành bài học để rinh về huy hiệu đầu tiên!';

  @override
  String get studentW2HallOfFameLabel => 'PHÒNG TRUYỀN THỐNG';

  @override
  String get studentW2HallOfFameTitle => 'Bảng Vàng Danh Dự Học Viên';

  @override
  String studentW2BadgesUnlocked(int earned, int total) {
    return 'Đã mở khóa $earned/$total huy hiệu';
  }

  @override
  String studentW2PercentComplete(int percent) {
    return '$percent% hoàn thành';
  }

  @override
  String get studentW2BadgePillLearning => '📚 Học tập';

  @override
  String get studentW2BadgePillHabit => '⚡ Thói quen';

  @override
  String get studentW2BadgePillFeat => '⭐ Kỳ tích';

  @override
  String get studentW2TierPlatinum => 'Hạng Bạch Kim';

  @override
  String get studentW2TierGold => 'Hạng Vàng';

  @override
  String get studentW2TierSilver => 'Hạng Bạc';

  @override
  String get studentW2TierBronze => 'Hạng Đồng';

  @override
  String studentW2AppVersion(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get studentW2CopyCertificateCode => 'Sao chép mã chứng chỉ';

  @override
  String get studentW2CopyFailed => 'Không sao chép được, vui lòng thử lại';

  @override
  String get studentFriendsTitle => 'Bạn bè';

  @override
  String get studentFriendsTabFriends => 'Bạn bè';

  @override
  String studentFriendsTabFriendsCount(int count) {
    return 'Bạn bè ($count)';
  }

  @override
  String get studentFriendsTabRequests => 'Lời mời';

  @override
  String studentFriendsTabRequestsCount(int count) {
    return 'Lời mời ($count)';
  }

  @override
  String get studentFriendsTabSearch => 'Tìm người';

  @override
  String get studentFriendsTabBlocked => 'Đã chặn';

  @override
  String get studentFriendFilterHint => 'Tìm trong danh sách bạn';

  @override
  String get studentFriendEmpty =>
      'Bạn chưa có bạn bè nào. Hãy tìm và kết bạn với các bạn học.';

  @override
  String get studentFriendEmptyFiltered => 'Không có bạn nào khớp với từ khoá';

  @override
  String get studentFriendFindPeople => 'Tìm bạn';

  @override
  String get studentFriendRequestsIncoming => 'Đã nhận';

  @override
  String get studentFriendRequestsOutgoing => 'Đã gửi';

  @override
  String get studentFriendRequestsIncomingEmpty =>
      'Chưa có lời mời kết bạn nào';

  @override
  String get studentFriendRequestsOutgoingEmpty =>
      'Không có lời mời nào đang chờ phản hồi';

  @override
  String get studentFriendBlockedEmpty => 'Bạn chưa chặn ai';

  @override
  String get studentFriendSearchHint => 'Tìm theo tên học viên';

  @override
  String studentFriendSearchMinChars(int count) {
    return 'Nhập ít nhất $count ký tự để tìm học viên';
  }

  @override
  String get studentFriendSearchEmpty => 'Không tìm thấy học viên phù hợp';

  @override
  String get studentFriendAdd => 'Kết bạn';

  @override
  String get studentFriendCancelRequest => 'Đã gửi · Huỷ';

  @override
  String get studentFriendAccept => 'Chấp nhận';

  @override
  String get studentFriendDecline => 'Từ chối';

  @override
  String get studentFriendCancel => 'Huỷ lời mời';

  @override
  String get studentFriendFriends => 'Bạn bè';

  @override
  String get studentFriendMessage => 'Nhắn tin';

  @override
  String get studentFriendUnfriend => 'Huỷ kết bạn';

  @override
  String get studentFriendBlock => 'Chặn';

  @override
  String get studentFriendUnblock => 'Bỏ chặn';

  @override
  String get studentFriendMoreActions => 'Tuỳ chọn khác';

  @override
  String get studentFriendRetryStatus => 'Tải lại trạng thái kết bạn';

  @override
  String get studentFriendUnfriendTitle => 'Huỷ kết bạn?';

  @override
  String studentFriendUnfriendMessage(String name) {
    return 'Bạn và $name sẽ không còn là bạn bè.';
  }

  @override
  String get studentFriendBlockTitle => 'Chặn người dùng này?';

  @override
  String studentFriendBlockMessage(String name) {
    return '$name sẽ bị xoá khỏi danh sách bạn bè, không thể gửi lời mời cho bạn và không xuất hiện khi bạn tìm kiếm.';
  }

  @override
  String get studentFriendLoadMore => 'Xem thêm';

  @override
  String get studentFriendLoadMoreFailed => 'Không tải thêm được.';

  @override
  String get studentFriendRefreshFailed => 'Không làm mới được.';

  @override
  String get studentFriendErrorSelf =>
      'Bạn không thể tự kết bạn với chính mình';

  @override
  String get studentFriendErrorRole => 'Tính năng bạn bè chỉ dành cho học viên';

  @override
  String get studentFriendErrorNotAllowed =>
      'Bạn không thể gửi lời mời kết bạn cho người này';

  @override
  String get studentFriendErrorUserNotFound => 'Không tìm thấy người dùng';

  @override
  String get studentFriendErrorRequestGone =>
      'Lời mời này không còn chờ phản hồi';

  @override
  String get studentFriendErrorNotFriends => 'Hai bạn chưa là bạn bè';

  @override
  String get studentFriendErrorAlreadyFriends => 'Hai bạn đã là bạn bè';

  @override
  String get studentFriendErrorRequestExists =>
      'Bạn đã gửi lời mời cho người này, đang chờ phản hồi';

  @override
  String get studentFriendErrorCooldown =>
      'Chưa thể gửi lời mời cho người này lúc này, vui lòng thử lại sau';

  @override
  String get studentFriendErrorLimit =>
      'Một trong hai bạn đã đạt số lượng bạn bè tối đa';

  @override
  String get studentFriendErrorDailyLimit =>
      'Bạn đã gửi quá nhiều lời mời trong 24 giờ qua';

  @override
  String get studentFriendErrorPendingLimit =>
      'Bạn đang có quá nhiều lời mời chờ phản hồi';

  @override
  String get studentFriendErrorRateLimited =>
      'Bạn thao tác quá nhanh. Vui lòng đợi khoảng một phút rồi thử lại.';

  @override
  String get studentW1ArticleImage => '[Hình ảnh]';

  @override
  String studentW1ArticleImageAlt(String alt) {
    return '[Hình ảnh: $alt]';
  }

  @override
  String get studentAiTitle => 'Trợ lý AI';

  @override
  String get studentAiNewChat => 'Cuộc trò chuyện mới';

  @override
  String get studentAiEmptyTitle => 'Hỏi trợ lý AI về bài học của bạn';

  @override
  String get studentAiDisclaimer =>
      'Câu trả lời do AI tạo, có thể chưa chính xác. Hãy kiểm tra lại thông tin quan trọng.';

  @override
  String get studentAiInputHint => 'Nhập câu hỏi…';

  @override
  String get studentAiSend => 'Gửi';

  @override
  String get studentAiStop => 'Dừng trả lời';

  @override
  String get studentAiThinking => 'Đang trả lời…';

  @override
  String get studentAiStopped => 'Đã dừng';

  @override
  String get studentAiRetry => 'Thử lại';

  @override
  String studentAiAskingAbout(String title) {
    return 'Đang hỏi về: $title';
  }

  @override
  String get studentAiRemoveContext => 'Bỏ ngữ cảnh bài học';

  @override
  String studentAiRateLimited(int seconds) {
    return 'Bạn gửi quá nhanh. Thử lại sau $seconds giây.';
  }

  @override
  String get studentAiRateLimitedNoTime =>
      'Bạn gửi quá nhanh. Vui lòng thử lại sau ít phút.';

  @override
  String get studentAiUnavailable =>
      'Trợ lý AI tạm không khả dụng. Vui lòng thử lại sau.';

  @override
  String get studentAiInterrupted => 'Câu trả lời bị gián đoạn.';

  @override
  String get studentAiInvalidMessage => 'Câu hỏi phải từ 1 đến 4000 ký tự.';

  @override
  String get studentAiCopyCode => 'Sao chép mã';

  @override
  String get studentAiCopied => 'Đã sao chép';

  @override
  String get studentAiCode => 'Mã nguồn';

  @override
  String get studentAiYou => 'Bạn';

  @override
  String get studentAiOpenLinkFailed => 'Không mở được liên kết';

  @override
  String get studentFriendThisPerson => 'người này';

  @override
  String get studentMsgToday => 'Hôm nay';

  @override
  String get studentMsgYesterday => 'Hôm qua';

  @override
  String get studentMsgEdited => 'đã sửa';

  @override
  String get studentMsgSending => 'Đang gửi…';

  @override
  String get studentMsgSendFailed => 'Chưa gửi được. Chạm để gửi lại';

  @override
  String get studentMsgComposerHint => 'Nhập tin nhắn…';

  @override
  String get studentMsgSend => 'Gửi';

  @override
  String studentMsgTypingOne(String name) {
    return '$name đang nhập…';
  }

  @override
  String get studentMsgTypingMany => 'Nhiều người đang nhập…';

  @override
  String get studentMsgTypingSomeone => 'Có người đang nhập…';

  @override
  String get studentMsgPinned => 'Tin nhắn đã ghim';

  @override
  String get studentMsgEditing => 'Đang sửa tin nhắn';

  @override
  String get studentMsgCancelEdit => 'Huỷ sửa';

  @override
  String get studentMsgAttachment => 'Đã gửi một tệp đính kèm';

  @override
  String get studentMsgTitle => 'Tin nhắn';

  @override
  String get studentMsgSearchHint => 'Tìm cuộc trò chuyện, tin nhắn';

  @override
  String get studentMsgEmpty => 'Chưa có cuộc trò chuyện';

  @override
  String get studentMsgNoMatch => 'Không có cuộc trò chuyện phù hợp';

  @override
  String get studentMsgSearchMessagesSection => 'Tin nhắn khớp';

  @override
  String get studentMsgSearchConversationsSection => 'Cuộc trò chuyện';

  @override
  String get studentMsgSearchNoResult => 'Không tìm thấy tin nhắn';

  @override
  String get studentMsgNoMessagesYet => 'Chưa có tin nhắn';

  @override
  String get studentMsgPreviewFallback => 'Mở để xem tin nhắn';

  @override
  String studentMsgYou(String text) {
    return 'Bạn: $text';
  }

  @override
  String get studentMsgPin => 'Ghim';

  @override
  String get studentMsgUnpin => 'Bỏ ghim';

  @override
  String get studentMsgMute => 'Tắt thông báo';

  @override
  String get studentMsgUnmute => 'Bật thông báo';

  @override
  String get studentMsgMuted => 'Đã tắt thông báo';

  @override
  String get studentMsgPinnedConversation => 'Đã ghim';

  @override
  String get studentMsgGroup => 'Nhóm';

  @override
  String get studentMsgUnknownUser => 'Người dùng';

  @override
  String get studentMsgEdit => 'Sửa';

  @override
  String get studentMsgDelete => 'Xoá';

  @override
  String get studentMsgCopy => 'Sao chép';

  @override
  String get studentMsgCopied => 'Đã sao chép';

  @override
  String get studentMsgDeleteTitle => 'Xoá tin nhắn?';

  @override
  String get studentMsgDeleteMessage => 'Tin nhắn sẽ bị xoá với mọi người.';

  @override
  String get studentMsgDiscard => 'Bỏ tin';

  @override
  String get studentMsgRetry => 'Gửi lại';

  @override
  String get studentMsgBlocked =>
      'Bạn không thể gửi tin nhắn trong cuộc trò chuyện này.';

  @override
  String get studentMsgActionFailed => 'Không thực hiện được.';

  @override
  String get studentMsgNotFound =>
      'Không tìm thấy cuộc trò chuyện hoặc bạn không còn là thành viên.';

  @override
  String get studentMsgNotAllowed =>
      'Bạn chỉ có thể nhắn tin với giảng viên khoá đang học, phụ huynh đã liên kết, bạn bè hoặc quản trị viên.';

  @override
  String get studentMsgOnline => 'Đang hoạt động';

  @override
  String studentMsgMembers(int count) {
    return '$count thành viên';
  }

  @override
  String get studentMsgOpenFailed => 'Không mở được cuộc trò chuyện.';

  @override
  String studentMsgUnreadBadge(int count) {
    return 'Tin nhắn, $count chưa đọc';
  }

  @override
  String get studentMsgTooLong => 'Tin nhắn quá dài';

  @override
  String get studentMsgMore => 'Tuỳ chọn khác';

  @override
  String get studentLiveTabChat => 'Trò chuyện';

  @override
  String get studentLiveTabWhiteboard => 'Bảng trắng';

  @override
  String get studentLiveTabParticipants => 'Người tham gia';

  @override
  String get studentLiveChatEmpty => 'Chưa có tin nhắn. Hãy chào cả lớp!';

  @override
  String get studentLiveChatHint => 'Nhắn cho cả lớp…';

  @override
  String get studentLiveChatSend => 'Gửi';

  @override
  String get studentLiveChatLoadOlder => 'Xem tin cũ hơn';

  @override
  String get studentLiveChatLoadError => 'Không tải được trò chuyện.';

  @override
  String get studentLiveChatPinned => 'Tin đã ghim';

  @override
  String get studentLiveChatYou => 'Bạn';

  @override
  String get studentLiveChatUnknownSender => 'Thành viên lớp';

  @override
  String studentLiveChatTooLong(int max) {
    return 'Tin nhắn tối đa $max ký tự.';
  }

  @override
  String get studentLiveChatRepeated => 'Bạn vừa gửi tin này rồi.';

  @override
  String get studentLiveChatSending => 'Đang gửi…';

  @override
  String get studentLiveWhiteboardEmpty => 'Giáo viên chưa vẽ gì trên bảng.';

  @override
  String get studentLiveWhiteboardError => 'Không tải được bảng trắng.';

  @override
  String get studentLiveWhiteboardViewOnly =>
      'Chỉ xem · Chụm hai ngón để phóng to';

  @override
  String get studentLiveWhiteboardLocked => 'Giáo viên đã khoá bảng';

  @override
  String studentLiveParticipantsTitle(int count) {
    return '$count người trong phòng';
  }

  @override
  String studentLiveParticipantYou(String name) {
    return '$name (Bạn)';
  }

  @override
  String get studentLiveParticipantsRolesUnavailable =>
      'Không tải được vai trò, chỉ hiển thị tên.';

  @override
  String get studentLiveRoleTeacher => 'Giáo viên';

  @override
  String get studentLiveRoleAssistant => 'Trợ giảng';

  @override
  String get studentLiveSpeakerOff => 'Tắt loa';

  @override
  String get studentLiveSpeakerOn => 'Bật loa';

  @override
  String get studentLiveOpenChat => 'Mở trò chuyện';

  @override
  String get studentLiveCloseChat => 'Đóng trò chuyện';

  @override
  String get studentLiveEndedTitle => 'Buổi học đã kết thúc';

  @override
  String get studentLiveEndedBody =>
      'Cảm ơn bạn đã tham gia. Giáo viên đã kết thúc buổi học.';

  @override
  String get studentLiveKickedTitle => 'Bạn đã rời buổi học';

  @override
  String get studentLiveKickedConfirm => 'Đã hiểu';

  @override
  String studentFriendErrorCooldownAfter(String time) {
    return 'Chưa thể gửi lời mời cho người này lúc này, vui lòng thử lại sau $time';
  }

  @override
  String studentFriendDurationSeconds(int count) {
    return '$count giây';
  }

  @override
  String studentFriendDurationMinutes(int count) {
    return '$count phút';
  }

  @override
  String studentFriendDurationHours(int count) {
    return '$count giờ';
  }

  @override
  String studentFriendDurationDays(int count) {
    return '$count ngày';
  }

  @override
  String get studentGroupsTitle => 'Nhóm học tập';

  @override
  String get studentGroupTabDiscover => 'Khám phá';

  @override
  String get studentGroupTabMine => 'Nhóm của tôi';

  @override
  String get studentGroupMineJoined => 'Đã tham gia';

  @override
  String get studentGroupMineOwned => 'Tôi tạo';

  @override
  String get studentGroupSearchHint => 'Tìm nhóm theo tên hoặc mô tả';

  @override
  String get studentGroupFilterAll => 'Tất cả';

  @override
  String get studentGroupPrivacyPublic => 'Công khai';

  @override
  String get studentGroupPrivacyPrivate => 'Riêng tư';

  @override
  String get studentGroupPrivacySecret => 'Bí mật';

  @override
  String get studentGroupPrivacyPublicHint => 'Ai cũng có thể tham gia';

  @override
  String get studentGroupPrivacyPrivateHint => 'Cần được duyệt để tham gia';

  @override
  String get studentGroupPrivacySecretHint =>
      'Chỉ người được mời mới thấy nhóm';

  @override
  String get studentGroupTypeStudy => 'Nhóm học tập';

  @override
  String get studentGroupTypeClass => 'Nhóm lớp học';

  @override
  String get studentGroupTypeCourse => 'Nhóm khoá học';

  @override
  String get studentGroupTypeCustom => 'Nhóm tuỳ chọn';

  @override
  String get studentGroupRoleOwner => 'Trưởng nhóm';

  @override
  String get studentGroupRoleAdmin => 'Quản trị';

  @override
  String get studentGroupRoleModerator => 'Điều hành';

  @override
  String get studentGroupRoleMember => 'Thành viên';

  @override
  String get studentGroupEmptyDiscover => 'Chưa có nhóm nào';

  @override
  String get studentGroupEmptyFiltered => 'Không tìm thấy nhóm phù hợp';

  @override
  String get studentGroupEmptyJoined => 'Bạn chưa tham gia nhóm nào';

  @override
  String get studentGroupEmptyOwned => 'Bạn chưa tạo nhóm nào';

  @override
  String get studentGroupFindGroups => 'Khám phá nhóm';

  @override
  String get studentGroupLoadMore => 'Xem thêm';

  @override
  String get studentGroupLoadMoreFailed => 'Không tải thêm được.';

  @override
  String get studentGroupRefreshFailed => 'Không làm mới được.';

  @override
  String get studentGroupNoDescription => 'Nhóm chưa có mô tả.';

  @override
  String get studentGroupAbout => 'Giới thiệu';

  @override
  String get studentGroupJoin => 'Tham gia';

  @override
  String get studentGroupRequestJoin => 'Xin tham gia';

  @override
  String get studentGroupRequested => 'Đã gửi yêu cầu, đang chờ duyệt';

  @override
  String get studentGroupLeave => 'Rời nhóm';

  @override
  String get studentGroupLeaveTitle => 'Rời nhóm?';

  @override
  String get studentGroupOwnerNote =>
      'Bạn là trưởng nhóm. Trưởng nhóm không thể rời nhóm.';

  @override
  String get studentGroupFullNote => 'Nhóm đã đủ thành viên';

  @override
  String get studentGroupRequestTitle => 'Xin tham gia nhóm';

  @override
  String get studentGroupRequestMessageHint =>
      'Lời nhắn cho quản trị nhóm (không bắt buộc)';

  @override
  String get studentGroupRequestSend => 'Gửi yêu cầu';

  @override
  String get studentGroupJoinedToast => 'Đã tham gia nhóm';

  @override
  String get studentGroupRequestedToast => 'Đã gửi yêu cầu tham gia';

  @override
  String get studentGroupLeftToast => 'Đã rời nhóm';

  @override
  String get studentGroupChat => 'Chat nhóm';

  @override
  String get studentGroupMembers => 'Thành viên';

  @override
  String get studentGroupViewMembers => 'Xem thành viên';

  @override
  String get studentGroupMembersHidden =>
      'Chỉ thành viên mới xem được danh sách thành viên của nhóm riêng tư.';

  @override
  String get studentGroupMembersEmpty => 'Nhóm chưa có thành viên';

  @override
  String get studentGroupAnonymousMember => 'Học viên';

  @override
  String get studentGroupRequests => 'Yêu cầu tham gia';

  @override
  String get studentGroupRequestsEmpty => 'Không có yêu cầu nào đang chờ';

  @override
  String get studentGroupApprove => 'Duyệt';

  @override
  String get studentGroupReject => 'Từ chối';

  @override
  String get studentGroupApproveTitle => 'Duyệt yêu cầu?';

  @override
  String get studentGroupRejectTitle => 'Từ chối yêu cầu?';

  @override
  String get studentGroupRejectReasonHint => 'Lý do (không bắt buộc)';

  @override
  String get studentGroupRemove => 'Mời ra khỏi nhóm';

  @override
  String get studentGroupRemoveTitle => 'Mời thành viên ra khỏi nhóm?';

  @override
  String get studentGroupBan => 'Cấm khỏi nhóm';

  @override
  String get studentGroupBanTitle => 'Cấm thành viên?';

  @override
  String get studentGroupMemberActions => 'Thao tác thành viên';

  @override
  String get studentGroupApprovedToast => 'Đã duyệt yêu cầu';

  @override
  String get studentGroupRejectedToast => 'Đã từ chối yêu cầu';

  @override
  String get studentGroupRemovedToast => 'Đã mời thành viên ra khỏi nhóm';

  @override
  String get studentGroupBannedToast => 'Đã cấm thành viên';

  @override
  String get studentGroupNotFound =>
      'Nhóm không tồn tại hoặc bạn không có quyền xem.';

  @override
  String get studentGroupErrorForbidden =>
      'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get studentGroupErrorNotMember =>
      'Bạn không còn là thành viên của nhóm.';

  @override
  String get studentGroupErrorAlreadyMember =>
      'Bạn đã là thành viên của nhóm này.';

  @override
  String get studentGroupErrorBanned => 'Bạn đã bị cấm khỏi nhóm này.';

  @override
  String get studentGroupErrorFull => 'Nhóm đã đủ thành viên.';

  @override
  String get studentGroupErrorRequestExists =>
      'Bạn đã gửi yêu cầu tham gia nhóm này, đang chờ duyệt.';

  @override
  String get studentGroupErrorOwnerLeave => 'Trưởng nhóm không thể rời nhóm.';

  @override
  String get studentGroupErrorRequestGone => 'Yêu cầu này đã được xử lý.';

  @override
  String get studentGroupErrorMemberGone => 'Người này không còn trong nhóm.';

  @override
  String get studentGroupErrorOwnerTarget =>
      'Không thể thao tác với trưởng nhóm.';

  @override
  String studentGroupMemberCount(int count) {
    return '$count thành viên';
  }

  @override
  String studentGroupMemberCountMax(int count, int max) {
    return '$count/$max thành viên';
  }

  @override
  String studentGroupLeaveMessage(String name) {
    return 'Bạn sẽ không còn thấy tin nhắn và hoạt động của nhóm \"$name\".';
  }

  @override
  String studentGroupYourRole(String role) {
    return 'Vai trò của bạn: $role';
  }

  @override
  String studentGroupApproveMessage(String name) {
    return '$name sẽ trở thành thành viên của nhóm.';
  }

  @override
  String studentGroupRejectMessage(String name) {
    return 'Yêu cầu của $name sẽ bị từ chối.';
  }

  @override
  String studentGroupRemoveMessage(String name) {
    return '$name sẽ bị xoá khỏi nhóm và hội thoại nhóm.';
  }

  @override
  String studentGroupBanMessage(String name) {
    return '$name sẽ bị xoá khỏi nhóm và không thể tham gia lại.';
  }

  @override
  String studentGroupPrivacyLabel(String privacy) {
    return 'Quyền riêng tư: $privacy';
  }

  @override
  String get studentLiveWhiteboardFit => 'Vừa khung bảng';

  @override
  String get studentMsgEditTargetDeleted => 'Tin nhắn bạn đang sửa đã bị xoá.';

  @override
  String get studentLiveFullscreen => 'Toàn màn hình';

  @override
  String get studentLiveExitFullscreen => 'Thoát toàn màn hình';

  @override
  String get studentLiveWhiteboardFullscreen => 'Xem bảng trắng toàn màn hình';

  @override
  String get studentLiveCloseWhiteboard => 'Đóng bảng trắng';

  @override
  String get studentLiveMicTurnOn => 'Bật mic';

  @override
  String get studentLiveMicTurnOff => 'Tắt mic';

  @override
  String get studentLiveCameraTurnOn => 'Bật camera';

  @override
  String get studentLiveCameraTurnOff => 'Tắt camera';

  @override
  String get studentLivePublishGranted =>
      'Giáo viên đã cho phép. Bạn có thể bật mic.';

  @override
  String get studentLivePublishRevoked => 'Giáo viên đã tắt quyền phát.';

  @override
  String get studentLivePublishOsDenied =>
      'Ứng dụng chưa có quyền micro/camera. Hãy mở Cài đặt để cấp quyền.';

  @override
  String get studentLivePublishFailed =>
      'Không bật được thiết bị. Vui lòng thử lại.';

  @override
  String get studentLiveSelfPreview => 'Bạn';

  @override
  String studentFriendRequestsBadge(int count) {
    return '$count lời mời kết bạn';
  }

  @override
  String get studentGroupCreate => 'Tạo nhóm';

  @override
  String get studentGroupCreateTitle => 'Tạo nhóm mới';

  @override
  String get studentGroupEditTitle => 'Sửa nhóm';

  @override
  String get studentGroupEdit => 'Sửa thông tin nhóm';

  @override
  String get studentGroupSave => 'Lưu';

  @override
  String get studentGroupFieldName => 'Tên nhóm';

  @override
  String get studentGroupFieldDescription => 'Mô tả';

  @override
  String get studentGroupFieldPrivacy => 'Quyền riêng tư';

  @override
  String get studentGroupFieldType => 'Loại nhóm';

  @override
  String get studentGroupFieldMaxMembers => 'Sĩ số tối đa';

  @override
  String get studentGroupCreatedToast => 'Đã tạo nhóm';

  @override
  String get studentGroupUpdatedToast => 'Đã lưu thay đổi';

  @override
  String get studentGroupDelete => 'Xoá nhóm';

  @override
  String get studentGroupDeleteTitle => 'Xoá nhóm?';

  @override
  String get studentGroupDeleteMessage =>
      'Toàn bộ thành viên và cuộc trò chuyện của nhóm sẽ bị xoá vĩnh viễn. Thao tác này không hoàn tác được.';

  @override
  String get studentGroupDeleteContinue => 'Tiếp tục';

  @override
  String get studentGroupDeleteConfirmTitle => 'Xác nhận xoá nhóm';

  @override
  String get studentGroupDeletedToast => 'Đã xoá nhóm';

  @override
  String get studentGroupAdminMenu => 'Quản lý nhóm';

  @override
  String get studentGroupInvite => 'Mời bạn bè';

  @override
  String get studentGroupInviteSearchHint => 'Tìm trong danh sách bạn bè';

  @override
  String get studentGroupInviteEmpty => 'Bạn chưa có bạn bè để mời';

  @override
  String get studentGroupInviteEmptyFiltered => 'Không tìm thấy bạn phù hợp';

  @override
  String get studentGroupInviteResultTitle => 'Kết quả mời';

  @override
  String get studentGroupInviteDone => 'Xong';

  @override
  String get studentGroupRejectAlreadyMember => 'đã ở trong nhóm';

  @override
  String get studentGroupRejectBanned => 'đang bị cấm khỏi nhóm';

  @override
  String get studentGroupRejectFull => 'nhóm đã đủ thành viên';

  @override
  String get studentGroupRejectNotAllowed => 'chưa có quan hệ hợp lệ để mời';

  @override
  String get studentGroupRejectUnknown => 'không mời được';

  @override
  String get studentGroupChangeRole => 'Đổi vai';

  @override
  String get studentGroupChangeRoleTitle => 'Chọn vai';

  @override
  String get studentGroupRoleChangedToast => 'Đã đổi vai';

  @override
  String get studentGroupBanned => 'Thành viên bị cấm';

  @override
  String get studentGroupBannedEmpty => 'Không có ai bị cấm';

  @override
  String get studentGroupUnban => 'Bỏ cấm';

  @override
  String get studentGroupUnbanTitle => 'Bỏ cấm thành viên?';

  @override
  String get studentGroupUnbannedToast => 'Đã bỏ cấm';

  @override
  String get studentGroupErrorValidation =>
      'Thông tin chưa hợp lệ, vui lòng kiểm tra lại.';

  @override
  String get studentGroupErrorInviteNotAllowed =>
      'Bạn chỉ mời được người có quan hệ hợp lệ (bạn bè, học viên - giảng viên, phụ huynh - con).';

  @override
  String studentGroupNameError(int min, int max) {
    return 'Tên nhóm cần từ $min đến $max ký tự';
  }

  @override
  String studentGroupMaxMembersError(int min, int max) {
    return 'Sĩ số cần từ $min đến $max';
  }

  @override
  String studentGroupMaxMembersBelowCount(int count) {
    return 'Nhóm đang có $count thành viên, không được nhỏ hơn';
  }

  @override
  String studentGroupDeleteTypeName(String name) {
    return 'Nhập \"$name\" để xoá';
  }

  @override
  String studentGroupInviteSend(int count) {
    return 'Mời ($count)';
  }

  @override
  String studentGroupInviteLimit(int max) {
    return 'Tối đa $max người mỗi lần';
  }

  @override
  String studentGroupInvitedCount(int count) {
    return 'Đã thêm $count người vào nhóm';
  }

  @override
  String studentGroupInviteRejectedLine(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String studentGroupUnbanMessage(String name) {
    return '$name sẽ có thể tham gia lại nhóm.';
  }

  @override
  String get parentP3AnalyticsTitle => 'Phân tích học tập';

  @override
  String get parentP3AnalyticsEntrySubtitle =>
      'Thời gian học và mức tập trung theo kỳ';

  @override
  String get parentP3StudyMinutesTitle => 'Thời gian học (phút)';

  @override
  String get parentP3FocusScoreTitle => 'Điểm tập trung (0–100)';

  @override
  String get parentP3TotalMinutes => 'Tổng thời gian học';

  @override
  String get parentP3AverageFocus => 'TB điểm tập trung';

  @override
  String parentP3MinutesValue(int minutes) {
    return '$minutes phút';
  }

  @override
  String parentP3HoursMinutesValue(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String get parentP3NoData => 'Chưa có dữ liệu';

  @override
  String get parentP3NoFocusDataHint =>
      'Số liệu sẽ hiện khi con học bài video trên hệ thống.';

  @override
  String get parentP3NoFocusScore =>
      'Chưa có phiên học đủ dài trong kỳ này để tính mức tập trung.';

  @override
  String get parentP3FocusNote =>
      'Điểm 0–100 tính tự động theo quy tắc từ hành vi khi xem bài video (thời gian xem, chuyển tab, ngừng thao tác).';

  @override
  String get parentP3Unavailable =>
      'Tính năng này tạm thời chưa khả dụng. Vui lòng thử lại sau.';

  @override
  String get parentP3RateLimited =>
      'Bạn thao tác quá nhanh, vui lòng thử lại sau ít giây.';

  @override
  String get parentP3StaleData =>
      'Không cập nhật được số liệu mới, đang hiển thị dữ liệu trước đó.';

  @override
  String get parentP3ByBucketTitle => 'CHI TIẾT THEO MỐC';

  @override
  String get parentP3NoScore => 'Không có điểm';

  @override
  String get parentP3PeriodLabel => 'Kỳ thống kê';

  @override
  String get parentP3AiReportTitle => 'Báo cáo nhận xét';

  @override
  String get parentP3AiReportEntrySubtitle =>
      'Nhận xét tự động về chuyên cần, tập trung và tiến độ';

  @override
  String get parentP3AiReportRefresh => 'Làm mới';

  @override
  String get parentP3AiReportGenerating => 'Đang tổng hợp báo cáo…';

  @override
  String get parentP3AiReportUnavailable =>
      'Chưa có báo cáo nhận xét cho kỳ này. Báo cáo được tạo khi con có đủ dữ liệu học tập.';

  @override
  String parentP3AiReportUpdatedAt(String time) {
    return 'Cập nhật $time';
  }

  @override
  String get parentP3AiReportSourceRule =>
      'Tổng hợp tự động theo quy tắc cố định từ điểm số, điểm danh và thời gian học của con. Giảng viên không viết tay báo cáo này.';

  @override
  String parentP3AiReportSourceOther(String source) {
    return 'Nguồn: $source';
  }

  @override
  String get parentP3RiskLow => 'Nguy cơ bỏ dở: thấp';

  @override
  String get parentP3RiskMedium => 'Nguy cơ bỏ dở: trung bình';

  @override
  String get parentP3RiskHigh => 'Nguy cơ bỏ dở: cao';

  @override
  String get parentP3MetricAttendance => 'Chuyên cần';

  @override
  String get parentP3MetricAttitude => 'Thái độ học';

  @override
  String get parentP3MetricFocus => 'Mức tập trung';

  @override
  String get parentP3MetricProgress => 'Tiến độ so với mục tiêu';

  @override
  String parentP3FocusOutOf100(String value) {
    return '$value/100';
  }

  @override
  String get parentP1InsightsInboxSubtitle =>
      'Xu hướng học tập theo tuần của từng con';

  @override
  String get parentP1TimetableTitle => 'Thời khoá biểu hằng tuần';

  @override
  String get parentP1TimetableEmpty => 'Chưa có dữ liệu thời khoá biểu';

  @override
  String get parentP1TimetableDenied =>
      'Bạn chưa được cấp quyền xem lịch học của con';

  @override
  String get parentP1TimetableLoadFailed => 'Không tải được thời khoá biểu';

  @override
  String get parentP1TimetableRetry => 'Thử lại';

  @override
  String parentP1TimetableRoom(String room) {
    return 'Phòng $room';
  }

  @override
  String parentP1TimetableUntil(String date) {
    return 'Đến $date';
  }

  @override
  String parentP1TimetableFrom(String date) {
    return 'Từ $date';
  }

  @override
  String get parentP4HeaderCategory => 'HỌC VỤ & TÀI CHÍNH';

  @override
  String get parentP4HeaderTitle => 'Học phí';

  @override
  String get parentP4SummaryTitle => 'Tổng quan học phí';

  @override
  String get parentP4SummaryPaid => 'Đã thanh toán';

  @override
  String get parentP4SummaryPending => 'Chờ thanh toán';

  @override
  String get parentP4SummaryOverdue => 'Quá hạn';

  @override
  String get parentP4SummaryPartial =>
      'Chỉ tính các đơn gần nhất. Xem đầy đủ trên web.';

  @override
  String get parentP4SectionPending => 'ĐƠN CHỜ THANH TOÁN';

  @override
  String get parentP4SectionRecent => 'ĐƠN GẦN ĐÂY';

  @override
  String get parentP4AllOrders => 'Tất cả đơn';

  @override
  String get parentP4Empty => 'Con chưa có đơn khoá học nào.';

  @override
  String get parentP4EmptyFiltered => 'Không có đơn nào ở trạng thái này.';

  @override
  String get parentP4PayOnWeb => 'Thanh toán trên web';

  @override
  String get parentP4PayOnWebHint =>
      'Ứng dụng chỉ hiển thị học phí. Vui lòng đăng nhập 40Study trên web để thanh toán.';

  @override
  String get parentP4ReceiptOnWeb => 'Tải biên lai trên web';

  @override
  String get parentP4ReceiptHint =>
      'Biên lai PDF được tải trên web 40Study, mục Học phí của con.';

  @override
  String get parentP4OpenWebFailed => 'Không mở được trình duyệt.';

  @override
  String get parentP4StatePending => 'Chưa thanh toán';

  @override
  String get parentP4StateSuccess => 'Đã thanh toán';

  @override
  String get parentP4StateFailed => 'Không thành công';

  @override
  String get parentP4StateUnknown => 'Đang đối soát';

  @override
  String get parentP4HintPending =>
      'Đơn đang chờ thanh toán. Bạn có thể thanh toán hộ con trên web.';

  @override
  String get parentP4HintSuccess =>
      'Đơn đã được thanh toán và khoá học đã có trong tài khoản của con.';

  @override
  String get parentP4HintFailed =>
      'Đơn đã huỷ hoặc hết hạn. Con cần tạo đơn mới nếu vẫn muốn mua.';

  @override
  String get parentP4HintUnknown =>
      'Hệ thống đang đối chiếu với ngân hàng. Nếu đã chuyển khoản, đừng chuyển lại.';

  @override
  String get parentP4StatusPending => 'Chờ thanh toán';

  @override
  String get parentP4StatusProcessing => 'Đang chờ chuyển khoản';

  @override
  String get parentP4StatusCompleted => 'Hoàn tất';

  @override
  String get parentP4StatusCancelled => 'Đã huỷ';

  @override
  String get parentP4StatusRefunded => 'Đã hoàn tiền';

  @override
  String get parentP4StatusExpired => 'Hết hạn';

  @override
  String get parentP4StatusUnknown => 'Không rõ';

  @override
  String get parentP4FilterAll => 'Tất cả';

  @override
  String get parentP4OrderDetail => 'Chi tiết đơn';

  @override
  String get parentP4Detail => 'Chi tiết';

  @override
  String get parentP4Courses => 'KHOÁ HỌC';

  @override
  String get parentP4Class => 'Lớp';

  @override
  String get parentP4Subtotal => 'Tạm tính';

  @override
  String get parentP4Discount => 'Giảm giá';

  @override
  String get parentP4Total => 'Tổng cộng';

  @override
  String get parentP4PaidAt => 'Thanh toán lúc';

  @override
  String get parentP4HoldUntil => 'Hạn giữ chỗ';

  @override
  String get parentP4Reconciling =>
      'Hệ thống đang đối chiếu với ngân hàng. Nếu đã chuyển khoản, đừng chuyển lại.';

  @override
  String get parentP4LatePayment =>
      'Đã nhận tiền sau hạn. Bộ phận hỗ trợ sẽ hoàn tiền, không cần trả lại.';

  @override
  String get parentP4BankUnavailable =>
      'Chưa tra được ngân hàng, vui lòng kiểm tra lại sau.';

  @override
  String get parentP4StaleDetail =>
      'Chưa cập nhật được chi tiết đơn, đang hiển thị dữ liệu đã tải.';

  @override
  String get parentP4OrderNotFound => 'Không tìm thấy đơn hàng này của con.';

  @override
  String get parentP4NoData => 'Chưa có dữ liệu';

  @override
  String parentP4OrderNumber(String number) {
    return 'Đơn $number';
  }

  @override
  String parentP4CreatedAt(String time) {
    return 'Tạo lúc $time';
  }

  @override
  String parentP4OrderCount(int count) {
    return '$count đơn';
  }

  @override
  String parentP4PermissionDenied(String name) {
    return '$name chưa bật quyền \"Thanh toán\" cho phụ huynh nên chưa xem được học phí. Nhờ con bật trong mục Gia đình của tài khoản con.';
  }

  @override
  String get parentP2SectionTitle => 'Theo dõi học tập';

  @override
  String get parentP2AttendanceEntrySubtitle => 'Buổi học và tỉ lệ chuyên cần';

  @override
  String get parentP2AbsenceEntrySubtitle => 'Gửi và theo dõi đơn xin phép';

  @override
  String get parentP2AttendanceTitle => 'Điểm danh';

  @override
  String get parentP2AttendanceRate => 'Tỉ lệ chuyên cần';

  @override
  String get parentP2AttendanceTotal => 'Tổng buổi';

  @override
  String get parentP2AttendancePresent => 'Có mặt';

  @override
  String get parentP2AttendanceLate => 'Trễ';

  @override
  String get parentP2AttendanceAbsent => 'Vắng';

  @override
  String get parentP2AttendanceExcused => 'Có phép';

  @override
  String get parentP2AttendanceUnknown => 'Chưa rõ';

  @override
  String parentP2AttendanceLateMinutes(int minutes) {
    return 'Trễ $minutes phút';
  }

  @override
  String parentP2AttendanceCheckIn(String time) {
    return 'Vào lúc $time';
  }

  @override
  String parentP2SessionNumber(int number) {
    return 'Buổi $number';
  }

  @override
  String get parentP2AttendanceEmpty => 'Chưa có dữ liệu điểm danh.';

  @override
  String get parentP2NoData => 'Chưa có dữ liệu';

  @override
  String get parentP2LoadMore => 'Xem thêm';

  @override
  String parentP2ShowingCount(int shown, int total) {
    return 'Đang hiện $shown/$total buổi';
  }

  @override
  String get parentP2UnknownClass => 'Lớp học';

  @override
  String get parentP2ErrorNoPermission =>
      'Bạn chưa được cấp quyền xem mục này của con.';

  @override
  String get parentP2ErrorNotLinked =>
      'Liên kết với con chưa được kích hoạt hoặc đã bị huỷ.';

  @override
  String get parentP2ErrorLoad => 'Không tải được dữ liệu. Vui lòng thử lại.';

  @override
  String get parentP2ErrorSessionCancelled =>
      'Buổi học đã bị huỷ, không cần xin phép.';

  @override
  String get parentP2ErrorDuplicate => 'Đã có đơn đang chờ duyệt cho buổi này.';

  @override
  String get parentP2ErrorAlreadyApproved =>
      'Buổi này đã được giáo viên cho phép vắng.';

  @override
  String get parentP2ErrorNotPending => 'Đơn này đã được xử lý, không thể huỷ.';

  @override
  String get parentP2ErrorSessionNotFound =>
      'Không tìm thấy buổi học này của con.';

  @override
  String get parentP2ErrorRequestNotFound => 'Không tìm thấy đơn xin phép.';

  @override
  String get parentP2ErrorValidation =>
      'Thông tin chưa hợp lệ, vui lòng kiểm tra lại.';

  @override
  String get parentP2ErrorSubmit => 'Chưa gửi được đơn, vui lòng thử lại.';

  @override
  String get parentP2ErrorCancel => 'Chưa huỷ được đơn, vui lòng thử lại.';

  @override
  String get parentP2AbsenceTitle => 'Xin phép vắng';

  @override
  String get parentP2AbsenceCreate => 'Tạo đơn';

  @override
  String get parentP2AbsenceFilterAll => 'Tất cả';

  @override
  String get parentP2AbsencePending => 'Chờ duyệt';

  @override
  String get parentP2AbsenceApproved => 'Đã cho phép';

  @override
  String get parentP2AbsenceRejected => 'Bị từ chối';

  @override
  String get parentP2AbsenceCancelledStatus => 'Đã huỷ';

  @override
  String get parentP2AbsenceUnknownStatus => 'Không rõ';

  @override
  String get parentP2AbsenceEmpty => 'Chưa có đơn xin phép nào.';

  @override
  String get parentP2AbsenceEmptyFiltered =>
      'Không có đơn nào ở trạng thái này.';

  @override
  String parentP2AbsenceReason(String reason) {
    return 'Lý do: $reason';
  }

  @override
  String parentP2AbsenceReviewNote(String note) {
    return 'Giáo viên ghi chú: $note';
  }

  @override
  String parentP2AbsenceSentAt(String time) {
    return 'Gửi lúc $time';
  }

  @override
  String get parentP2AbsenceCancelAction => 'Huỷ đơn';

  @override
  String get parentP2AbsenceCancelConfirmTitle => 'Huỷ đơn xin phép?';

  @override
  String get parentP2AbsenceCancelConfirmBody =>
      'Giáo viên sẽ không duyệt đơn này nữa. Bạn có thể gửi đơn mới sau.';

  @override
  String get parentP2AbsenceKeep => 'Giữ lại';

  @override
  String get parentP2AbsenceCancelledNotice => 'Đã huỷ đơn xin phép.';

  @override
  String get parentP2AbsenceCreatedNotice => 'Đã gửi đơn xin phép.';

  @override
  String get parentP2FormTitle => 'Tạo đơn xin phép';

  @override
  String get parentP2FormSessionLabel => 'Chọn buổi học';

  @override
  String get parentP2FormNoSessions =>
      'Con chưa có buổi học nào sắp tới để xin phép.';

  @override
  String get parentP2FormSessionRequested => 'Đã có đơn cho buổi này';

  @override
  String get parentP2FormReasonLabel => 'Lý do';

  @override
  String get parentP2FormReasonHint => 'Ví dụ: Con bị sốt, xin nghỉ buổi này.';

  @override
  String get parentP2FormReasonRequired => 'Vui lòng nhập lý do.';

  @override
  String parentP2FormReasonTooLong(int max) {
    return 'Lý do tối đa $max ký tự.';
  }

  @override
  String get parentP2FormSessionRequired => 'Vui lòng chọn buổi học.';

  @override
  String get parentP2FormSubmit => 'Gửi đơn';

  @override
  String get parentP2FormHelper =>
      'Chỉ chọn được buổi chưa bắt đầu. Giáo viên của lớp sẽ duyệt đơn.';

  @override
  String get parentP5MessageTeacher => 'Nhắn giáo viên';

  @override
  String get parentP5TeacherContactsTitle => 'Giáo viên của con';

  @override
  String get parentP5TeacherContactsHint =>
      'Chọn giáo viên để bắt đầu trò chuyện.';

  @override
  String get parentP5TeacherContactsNoCourses =>
      'Con chưa tham gia khoá học nào nên chưa có giáo viên để nhắn.';

  @override
  String get parentP5TeacherContactsMissingInstructor =>
      'Các khoá học của con chưa có thông tin giáo viên.';

  @override
  String get parentP5TeacherContactsLoadFailed =>
      'Không tải được danh sách giáo viên.';

  @override
  String get parentP5TeacherFallbackName => 'Giáo viên';

  @override
  String parentP5TeacherContext(String course, String child) {
    return '$course (con: $child)';
  }

  @override
  String get parentP5Retry => 'Thử lại';

  @override
  String get parentP5InvitationsTitle => 'Lời mời từ con';

  @override
  String parentP5InvitationInvitesYou(String relationship) {
    return 'mời bạn làm $relationship';
  }

  @override
  String get parentP5InvitationUnknownChild => 'Học viên';

  @override
  String get parentP5InvitationAccept => 'Chấp nhận';

  @override
  String get parentP5InvitationReject => 'Từ chối';

  @override
  String get parentP5InvitationRejectTitle => 'Từ chối lời mời?';

  @override
  String parentP5InvitationRejectContent(String name) {
    return 'Từ chối lời mời của $name? Con có thể mời lại sau.';
  }

  @override
  String get parentP5InvitationAccepted =>
      'Đã chấp nhận lời mời. Con đã được liên kết.';

  @override
  String get parentP5InvitationRejected => 'Đã từ chối lời mời.';

  @override
  String get parentP5InvitationRespondFailed =>
      'Không phản hồi được lời mời. Vui lòng thử lại.';

  @override
  String get parentP5InvitationsLoadFailed => 'Không tải được lời mời từ con.';

  @override
  String get parentP5InvitationExpired => 'Đã hết hạn';

  @override
  String parentP5InvitationExpiresInDays(int count) {
    return 'Còn $count ngày';
  }

  @override
  String get parentP1ScheduleOngoing => 'Đang diễn ra';

  @override
  String parentP1ScheduleStartsInMinutes(int count) {
    return 'Bắt đầu sau $count phút';
  }

  @override
  String parentP1ScheduleStartsInHours(int count) {
    return 'Bắt đầu sau $count giờ';
  }

  @override
  String get parentP5MsgNotAllowed =>
      'Bạn chưa nhắn được giáo viên này. Kiểm tra con còn liên kết và liên kết cho phép liên hệ giáo viên.';

  @override
  String parentP5InvitationExpiresInHours(int count) {
    return 'Còn $count giờ';
  }

  @override
  String get parentP2StaleData => 'Chưa làm mới được, dữ liệu có thể đã cũ.';

  @override
  String get parentP2SessionPast => 'Đã diễn ra';

  @override
  String get parentP2MessageTeacherSubtitle =>
      'Trò chuyện với giáo viên của con';

  @override
  String get parentP4LoadMore => 'Xem thêm';

  @override
  String parentP4ReconcilingNote(int count) {
    return 'Có $count đơn đang đối soát với ngân hàng, đã tính vào Chờ thanh toán.';
  }

  @override
  String get parentP4Tax => 'Thuế';

  @override
  String get parentP1InsightGradesDenied => 'Bạn chưa được cấp quyền xem điểm';

  @override
  String get parentP1InsightAttendanceDenied =>
      'Bạn chưa được cấp quyền xem điểm danh';

  @override
  String parentP1ScheduleRoom(String room) {
    return 'Phòng học $room';
  }

  @override
  String get parentP1ScheduleAtCampus => 'Tại cơ sở';

  @override
  String get parentP1ScheduleOnline => 'Trực tuyến';

  @override
  String get parentP1UpcomingTitle => 'HÔM NAY / TIẾP THEO';

  @override
  String parentP1UpcomingSessionCount(int count) {
    return '$count ca học';
  }

  @override
  String get parentP1UpcomingLoadFailed => 'Không thể tải lịch học lúc này';

  @override
  String get parentP1UpcomingEmptyTitle => 'Chưa có buổi học sắp tới';

  @override
  String get parentP1UpcomingEmptyMessage =>
      'Khi lớp của con có lịch mới, buổi học sẽ hiện ở đây.';

  @override
  String get parentP1UpcomingViewFull => 'Xem lịch học đầy đủ';

  @override
  String get parentP1TimetableLiveTitle => 'Buổi trực tuyến sắp tới';

  @override
  String get parentP1TimetableNotLinked =>
      'Con chưa được liên kết hoặc liên kết chưa kích hoạt';
}
