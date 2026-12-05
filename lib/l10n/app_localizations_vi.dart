// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'ForteX';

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
    return 'Gửi lại sau $seconds';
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
  String get loginWithThisProfile => 'Đăng nhập với hồ sơ này';

  @override
  String get swipeToChangeProfile => 'Lướt để đổi hồ sơ';

  @override
  String get organizationProfile => 'Hồ sơ tổ chức';

  @override
  String get systemProfile => 'Hồ sơ hệ thống';

  @override
  String get chooseProfileTitle => 'Chọn hồ sơ';

  @override
  String get chooseProfileSubtitle =>
      'Bạn có nhiều hồ sơ. Chọn một để tiếp tục.';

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
  String get parentLearning => 'Học tập';

  @override
  String get parentHome => 'Trang chủ';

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
  String parentLinkCooldownUntil(String time) {
    return 'Con đã từ chối hoặc huỷ liên kết gần đây. Bạn có thể gửi lại yêu cầu sau $time.';
  }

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
  String get parentLinkEmailLabel => 'Email của con';

  @override
  String get parentLinkEmailHint => 'vd: con@example.com';

  @override
  String get parentLinkRelationshipLabel => 'Bạn là';

  @override
  String get parentLinkMessageLabel => 'Lời nhắn cho con (không bắt buộc)';

  @override
  String get parentLinkStatusPending => 'Đang chờ con xác nhận';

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
  String get parentHomeChildrenSyncFailed =>
      'Danh sách con có thể chưa được cập nhật.';

  @override
  String get parentDemoDataBadge => 'Dữ liệu demo';

  @override
  String get parentPleaseTryAgain => 'Vui lòng thử lại.';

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
  String parentLabelUnavailable(String label) {
    return '$label (Chưa khả dụng)';
  }

  @override
  String get parentMessageTeacher => 'Nhắn tin';

  @override
  String get parentCourseLoadFailed =>
      'Không thể tải thông tin khóa học. Vui lòng thử lại.';

  @override
  String get parentInsightsNoDataMessage =>
      'Hệ thống chưa cung cấp báo cáo tuần, xu hướng và nhận xét chuyên sâu cho phụ huynh. Xem điểm và tiến độ khóa học ở các mục khác.';

  @override
  String parentRecommendedEmptyTitle(String name) {
    return 'Chưa có gợi ý khóa học cho $name';
  }

  @override
  String get parentRecommendedEmptyMessage =>
      'Hệ thống chưa có dữ liệu gợi ý khóa học theo từng con.';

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
  String get parentHomeworkGradedResult => 'KẾT QUẢ ĐÃ CHẤM';

  @override
  String get parentHomeworkNoRequirements =>
      'Chưa có dữ liệu đề bài cho phụ huynh.';

  @override
  String parentHomeworkSubmissionCount(int count) {
    return 'Số lần nộp: $count';
  }

  @override
  String get parentHomeworkFilterAll => 'Tất cả';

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
  String parentProgressStudyingCompleted(int studying, int completed) {
    return '$studying đang học · $completed hoàn thành';
  }

  @override
  String get parentCourseProgressLabel => 'Tiến độ khóa học';

  @override
  String get parentPreviewDataDefault =>
      'DỮ LIỆU DEMO — số liệu chỉ để xem thử, không phải kết quả học tập thật.';

  @override
  String get parentPaymentLoadFailed => 'Không tải được dữ liệu học phí.';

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
  String parentMaterialNoLink(String name) {
    return 'Tài liệu $name chưa có link tải (Chưa khả dụng).';
  }

  @override
  String get parentCourseDefaultName => 'Khóa học';

  @override
  String get parentCourseStudying => 'Đang học';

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
  String get parentLearningNoClasses => 'Chưa có lớp học nào';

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
  String get parentClassMetricAttendance => 'Chuyên cần';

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
  String get parentInsightsAverageScore => 'Điểm TB';

  @override
  String get parentInsightsAttendanceRate => 'Chuyên cần';

  @override
  String get parentInsightsSubmitted => 'Bài đã nộp';

  @override
  String get parentInsightsOverdue => 'Bài quá hạn';

  @override
  String get parentInsightsNoNotes => 'Không có cảnh báo nào trong kỳ này.';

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
  String get studentContestNowMarker => 'BÂY GIỜ';

  @override
  String get studentContestEnter => 'Vào thi';

  @override
  String studentContestUntil(String date) {
    return 'đến $date';
  }

  @override
  String studentContestAgendaToday(String date) {
    return 'Hôm nay · $date';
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
  String studentCourseHeroStudents(int count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label học viên',
    );
    return '$_temp0';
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
  String get parentP3NoScore => 'Không có điểm';

  @override
  String get parentP3PeriodLabel => 'Kỳ thống kê';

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
  String get parentP4HeaderTitle => 'Học phí';

  @override
  String get parentP4EmptyFiltered => 'Không có đơn nào ở trạng thái này.';

  @override
  String get parentP4StatePending => 'Chưa thanh toán';

  @override
  String get parentP4StateSuccess => 'Đã thanh toán';

  @override
  String get parentP4StateFailed => 'Không thành công';

  @override
  String get parentP4StateUnknown => 'Đang đối soát';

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
  String get parentP2ErrorClassArchived =>
      'Lớp đã lưu trữ, không thể xin phép vắng.';

  @override
  String get parentP2ErrorSessionCancelled =>
      'Buổi học đã bị huỷ, không cần xin phép.';

  @override
  String get parentP2ErrorDuplicate => 'Đã có đơn đang chờ duyệt cho buổi này.';

  @override
  String get parentP2ErrorAlreadyApproved =>
      'Buổi này đã được giáo viên cho phép vắng.';

  @override
  String get parentP2ErrorSessionStarted =>
      'Buổi học đã bắt đầu, chỉ xin phép được trước giờ học.';

  @override
  String get parentP2ErrorNotRequester =>
      'Đơn này do con tự gửi nên chỉ con huỷ được, giảng viên lớp sẽ duyệt.';

  @override
  String get parentP2ErrorConfirmRequired =>
      'Con đã vắng nhiều buổi, cần xác nhận trước khi gửi đơn. Vui lòng thử lại.';

  @override
  String get parentAbsenceFiledByChild => 'Con tự gửi';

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
      'Buổi đã huỷ hoặc đã có đơn thì không chọn được. Giáo viên của lớp sẽ duyệt đơn.';

  @override
  String get parentP5MessageTeacher => 'Nhắn giáo viên';

  @override
  String get parentP5TeacherContactsTitle => 'Giáo viên của con';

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
  String get parentP4LoadMore => 'Xem thêm';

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
  String get parentP1UpcomingLoadFailed => 'Không thể tải lịch học lúc này';

  @override
  String get parentP1TimetableLiveTitle => 'Buổi trực tuyến sắp tới';

  @override
  String get parentP1TimetableNotLinked =>
      'Con chưa được liên kết hoặc liên kết chưa kích hoạt';

  @override
  String get teacherErrorTimeout =>
      'Kết nối quá thời gian. Kiểm tra dữ liệu đã lưu trước khi thử lại.';

  @override
  String get teacherErrorSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get teacherErrorForbidden =>
      'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get teacherErrorNotFound =>
      'Nội dung không còn khả dụng hoặc bạn không có quyền xem.';

  @override
  String get teacherErrorConflict =>
      'Trạng thái đã thay đổi. Tải lại dữ liệu trước khi tiếp tục.';

  @override
  String get teacherErrorServerUnavailable =>
      'Chưa kết nối được máy chủ. Vui lòng thử lại.';

  @override
  String get teacherErrorGeneric =>
      'Chưa thực hiện được thao tác. Vui lòng thử lại.';

  @override
  String get teacherErrorWorkplaceInactiveMember =>
      'Bạn không còn là thành viên đang hoạt động của nơi làm việc đã chọn. Chọn lại nơi làm việc hoặc đăng nhập lại.';

  @override
  String get teacherErrorWorkplaceUnavailable =>
      'Nơi làm việc này không còn khả dụng.';

  @override
  String get teacherErrorNoNewSession =>
      'Chưa nhận được phiên đăng nhập mới. Vui lòng đăng nhập lại.';

  @override
  String get teacherErrorVideoMismatch =>
      'Cần chọn lại đúng video gốc (tên và dung lượng trùng khớp).';

  @override
  String get teacherErrorUploadSessionInvalid =>
      'Phiên tải video không hợp lệ.';

  @override
  String get teacherErrorStorageUrlInvalid => 'Địa chỉ lưu trữ không hợp lệ.';

  @override
  String get teacherErrorChunkUnconfirmed =>
      'Máy chủ lưu trữ chưa xác nhận phần video. Có thể tiếp tục phiên này.';

  @override
  String get teacherCoursePriceInvalid => 'Nhập số tiền hợp lệ, không âm';

  @override
  String get teacherCourseDiscountInvalid =>
      'Giá giảm phải lớn hơn 0 và nhỏ hơn giá gốc';

  @override
  String get teacherCourseStatusDraft => 'Nháp';

  @override
  String get teacherCourseStatusPendingReview => 'Chờ duyệt';

  @override
  String get teacherCourseStatusPublished => 'Đã xuất bản';

  @override
  String get teacherCourseStatusRejected => 'Bị từ chối';

  @override
  String get teacherCourseStatusArchived => 'Lưu trữ';

  @override
  String get teacherWithdrawOpenRequest =>
      'Có yêu cầu đang xử lý. Hãy kiểm tra lịch sử.';

  @override
  String get teacherWithdrawBankIncomplete =>
      'Cần cập nhật đầy đủ tài khoản ngân hàng.';

  @override
  String get teacherWithdrawAmountInvalid => 'Nhập số tiền nguyên lớn hơn 0.';

  @override
  String get teacherWithdrawBelowMinimum =>
      'Số tiền thấp hơn mức rút tối thiểu.';

  @override
  String get teacherWithdrawInsufficient => 'Số dư khả dụng không đủ.';

  @override
  String teacherScoreRange(String max) {
    return 'Điểm phải từ 0 đến $max.';
  }

  @override
  String get teacherStatusScheduled => 'Đã lên lịch';

  @override
  String get teacherStatusInProgress => 'Đang diễn ra';

  @override
  String get teacherStatusCompleted => 'Hoàn thành';

  @override
  String get teacherStatusCancelled => 'Đã hủy';

  @override
  String get teacherStatusDraft => 'Nháp';

  @override
  String get teacherStatusActive => 'Đang hoạt động';

  @override
  String get teacherStatusArchived => 'Đã lưu trữ';

  @override
  String get teacherStatusPending => 'Chờ duyệt';

  @override
  String get teacherStatusApproved => 'Đã duyệt';

  @override
  String get teacherStatusRejected => 'Bị từ chối';

  @override
  String get parentNavSchedule => 'Lịch';

  @override
  String get parentHomeActionLoadFailed => 'Không thể tải danh sách cần xử lý';

  @override
  String get parentHomeAnalyticsLoadFailed => 'Không thể tải phân tích học tập';

  @override
  String parentHomeGreetingFamily(String greeting) {
    return '$greeting, Gia đình!';
  }

  @override
  String parentHomeGreetingName(String greeting, String name) {
    return '$greeting, $name!';
  }

  @override
  String get studentHomeScheduleTodayTitle => 'Lịch học hôm nay';

  @override
  String studentScheduleTeacherShort(String name) {
    return 'GV: $name';
  }

  @override
  String get studentScheduleSelfStudyOnline => 'Tự học trực tuyến';

  @override
  String get studentGoalsTodayTitle => 'Mục tiêu hôm nay';

  @override
  String get studentHomeWeeklyAchievementsTitle => 'Thành tựu tuần này';

  @override
  String get studentHomeGreetingFallbackName => 'bạn';

  @override
  String get studentScheduleTypeLive => 'Trực tuyến';

  @override
  String get studentScheduleTypeVideo => 'Video';

  @override
  String get studentScheduleTypeQuiz => 'Kiểm tra';

  @override
  String get studentScheduleTypeDeadline => 'Hạn nộp';

  @override
  String get studentHomeExploreTitle => 'Bắt đầu học ngay!';

  @override
  String get studentHomeExploreSubtitle =>
      'Khám phá khóa học & bài giảng dành cho bạn';

  @override
  String get studentHomeAchievementPlaceholderTitle => 'Bảng vàng thành tích';

  @override
  String get studentHomeAchievementPlaceholderSubtitle =>
      'Xem huy hiệu và điểm thưởng của bạn';

  @override
  String studentHomeTodaySessions(int count) {
    return '$count ca học hôm nay';
  }

  @override
  String studentHomeTodayAssignments(int count) {
    return '$count bài cần làm';
  }

  @override
  String get studentHomeNextLessonGoalTitle => 'Hoàn thành bài học tiếp theo';

  @override
  String studentHomeNextLessonGoalDesc(int lesson) {
    return 'Tiếp tục bài $lesson trong khóa học đang theo dõi.';
  }

  @override
  String get studentHomeGoalsAllDone => 'Hoàn thành tất cả mục tiêu!';

  @override
  String studentHomeGoalsRemaining(int count) {
    return 'Còn $count mục tiêu hôm nay';
  }

  @override
  String get studentHomeGoalsDoneFallback => 'Tuyệt vời! Bạn đã hoàn thành.';

  @override
  String get studentHomeGoalsSetTitle => 'Đặt mục tiêu hôm nay';

  @override
  String get studentHomeGoalsSetSubtitle =>
      'Tạo 1-2 thói quen học tập để bứt phá';

  @override
  String get studentHomeNoSessionTitle => 'Hôm nay không có ca học';

  @override
  String get studentHomeNoSessionSubtitle =>
      'Bạn có thể tự ôn tập hoặc nghỉ ngơi để nạp năng lượng!';

  @override
  String get studentHomeQuoteTitle => 'Quote hôm nay';

  @override
  String get studentScheduleCategoryLabel => 'THỜI KHÓA BIỂU';

  @override
  String get studentScheduleTitle => 'Lịch học';

  @override
  String get studentScheduleLoadError => 'Không thể tải lịch học';

  @override
  String get studentScheduleClassCourseNotFound =>
      'Khóa học của lớp này hiện không còn khả dụng';

  @override
  String get studentScheduleClassCourseNotEnrolled =>
      'Bạn chưa được ghi danh vào khóa học của lớp này';

  @override
  String studentGoalsDayTitle(int day, int month) {
    return 'Mục tiêu ngày $day/$month';
  }

  @override
  String studentGoalsCompletedCount(int done, int total) {
    return 'Hoàn thành $done/$total';
  }

  @override
  String get studentGoalsAddHint => 'Thêm mục tiêu mới...';

  @override
  String get studentGoalsEmptyTitle => 'Chưa có mục tiêu nào';

  @override
  String get studentGoalsEmptySubtitle => 'Thêm mục tiêu để bắt đầu ngày mới!';

  @override
  String get studentGoalCategoryExercise => 'Bài tập';

  @override
  String get studentGoalCategoryReview => 'Ôn tập';

  @override
  String get studentGoalCategoryCourse => 'Khóa học';

  @override
  String get studentGoalCategoryStudy => 'Học tập';

  @override
  String get studentGoalCategoryOther => 'Khác';

  @override
  String get studentGoalDelete => 'Xóa mục tiêu';

  @override
  String get studentGoalStatusDone => 'Đã hoàn thành';

  @override
  String get studentGoalStatusInProgress => 'Đang thực hiện';

  @override
  String get studentGoalsQuoteEmpty =>
      'Thiết lập các mục tiêu học tập rõ ràng để bứt phá ngày hôm nay!';

  @override
  String get studentGoalsQuoteAllDone =>
      'Tuyệt vời! Bạn đã hoàn thành 100% mục tiêu hôm nay 🎉';

  @override
  String get studentGoalsQuoteHalf =>
      'Cố gắng lên, chỉ còn một chút nữa để hoàn thành ngày!';

  @override
  String get studentGoalsQuoteStarted =>
      'Khởi đầu tuyệt vời! Hãy duy trì năng lượng học tập nhé 💪';

  @override
  String get studentGoalsQuoteNone =>
      'Bắt đầu ngày học đầy hứng khởi bằng mục tiêu đầu tiên nào 🚀';

  @override
  String get studentGoalsZeroBadge => '0 mục tiêu';

  @override
  String studentGoalsDoneBadge(int done, int total) {
    return 'Đã xong $done/$total';
  }

  @override
  String get studentGoalsNewHint => 'Nhập mục tiêu học tập mới...';

  @override
  String get studentGoalsCategoryPrompt => 'Phân loại:';

  @override
  String get studentGoalsCustomCategoryHint =>
      'Nhập tên phân loại riêng (VD: Đọc sách, Dự án...)';

  @override
  String get studentGoalsSuggestionPrompt => 'Gợi ý:';

  @override
  String get studentGoalsSuggestLesson => '📖 Học 1 bài mới';

  @override
  String get studentGoalsSuggestQuiz => '✍️ Làm trắc nghiệm';

  @override
  String get studentGoalsSuggestReview => '⏱ Ôn bài 30 phút';

  @override
  String get studentGoalsAddButton => 'Thêm mục tiêu';

  @override
  String get studentGoalsAddForToday => 'Thêm mục tiêu mới cho hôm nay';

  @override
  String get studentGoalsEmptyDayTitle => 'Chưa có mục tiêu cho ngày này';

  @override
  String get studentGoalsEmptyDaySubtitle =>
      'Đặt mục tiêu giúp bạn tập trung và học tập hiệu quả hơn!';

  @override
  String get studentGoalsAddFirst => 'Thêm mục tiêu đầu tiên';

  @override
  String get studentScheduleFreeDayTitle => 'Không có ca học nào';

  @override
  String get studentScheduleFreeDaySubtitle =>
      'Hôm nay bạn không có lịch học. Hãy tự ôn tập hoặc nghỉ ngơi nhé!';

  @override
  String get studentScheduleDayTitle => 'Lịch trong ngày';

  @override
  String get studentScheduleTodayBadge => 'Hôm nay';

  @override
  String studentScheduleActivityCount(int count) {
    return '$count hoạt động';
  }

  @override
  String get studentWeekdayMonday => 'Thứ Hai';

  @override
  String get studentWeekdayTuesday => 'Thứ Ba';

  @override
  String get studentWeekdayWednesday => 'Thứ Tư';

  @override
  String get studentWeekdayThursday => 'Thứ Năm';

  @override
  String get studentWeekdayFriday => 'Thứ Sáu';

  @override
  String get studentWeekdaySaturday => 'Thứ Bảy';

  @override
  String get studentWeekdaySunday => 'Chủ Nhật';

  @override
  String studentScheduleMonthYear(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String studentScheduleMonthEventDays(int count) {
    return '$count ngày có lịch học';
  }

  @override
  String get studentCalendarPrevMonth => 'Tháng trước';

  @override
  String get studentCalendarNextMonth => 'Tháng sau';

  @override
  String get studentMonthJanuary => 'Tháng Một';

  @override
  String get studentMonthFebruary => 'Tháng Hai';

  @override
  String get studentMonthMarch => 'Tháng Ba';

  @override
  String get studentMonthApril => 'Tháng Tư';

  @override
  String get studentMonthMay => 'Tháng Năm';

  @override
  String get studentMonthJune => 'Tháng Sáu';

  @override
  String get studentMonthJuly => 'Tháng Bảy';

  @override
  String get studentMonthAugust => 'Tháng Tám';

  @override
  String get studentMonthSeptember => 'Tháng Chín';

  @override
  String get studentMonthOctober => 'Tháng Mười';

  @override
  String get studentMonthNovember => 'Tháng 11';

  @override
  String get studentMonthDecember => 'Tháng 12';

  @override
  String get teacherWalletNoAccountNumber => 'Chưa có số tài khoản';

  @override
  String get teacherWalletAvailableBalance => 'Số dư khả dụng';

  @override
  String get teacherWalletNoBank => 'Chưa có ngân hàng';

  @override
  String get teacherWalletUpdateBank => 'Cập nhật ngân hàng';

  @override
  String get teacherWalletBankChangeNote =>
      'Đổi ngân hàng không thay đổi thông tin nhận tiền của yêu cầu đã gửi.';

  @override
  String get teacherWalletTotalEarnings => 'Tổng thu nhập';

  @override
  String get teacherWalletTotalPaidOut => 'Đã chi trả';

  @override
  String get teacherWalletPendingWithdrawal => 'Đang xử lý';

  @override
  String get teacherWithdrawTitle => 'Yêu cầu rút tiền';

  @override
  String get teacherWithdrawReviewSend => 'Xem lại và gửi';

  @override
  String get teacherWithdrawAmountLabel => 'Số tiền (VND)';

  @override
  String get teacherWithdrawUncertainResend =>
      'Kết quả gửi trước chưa rõ. Hãy đóng biểu mẫu và kiểm tra lịch sử; không gửi lại.';

  @override
  String teacherWithdrawConfirm(
    String amount,
    String bank,
    String account,
    String holder,
  ) {
    return 'Rút $amount về $bank · $account\nChủ tài khoản: $holder?';
  }

  @override
  String get teacherWithdrawNotConfirmed => 'Chưa xác nhận gửi.';

  @override
  String get teacherWithdrawUncertain =>
      'Chưa xác định yêu cầu đã được ghi nhận hay chưa. Kiểm tra lịch sử và số dư; không gửi lại yêu cầu trong phiên này.';

  @override
  String get teacherWalletBankTitle => 'Tài khoản ngân hàng';

  @override
  String get teacherWalletBankName => 'Ngân hàng';

  @override
  String get teacherWalletAccountNumber => 'Số tài khoản';

  @override
  String get teacherWalletAccountHolder => 'Tên chủ tài khoản';

  @override
  String get teacherWalletBankFillAll => 'Điền đầy đủ thông tin ngân hàng.';

  @override
  String get teacherEarningsTitle => 'Thu nhập cá nhân';

  @override
  String get teacherEarningsRefresh => 'Làm mới số dư';

  @override
  String get teacherEarningsIntro =>
      'Doanh thu khóa học của bạn, luôn thuộc tài khoản cá nhân.';

  @override
  String get teacherEarningsPayoutAccount => 'Tài khoản nhận tiền';

  @override
  String teacherEarningsMinWithdrawal(String amount) {
    return 'Mức rút tối thiểu: $amount';
  }

  @override
  String get teacherEarningsSending => 'Đang gửi…';

  @override
  String get teacherEarningsWithdraw => 'Rút tiền';

  @override
  String get teacherEarningsOverview => 'Tổng quan thu nhập';

  @override
  String get teacherEarningsHistory => 'Lịch sử giao dịch';

  @override
  String get teacherEarningsHistorySubtitle =>
      'Theo dõi doanh thu và các khoản chi trả';

  @override
  String get teacherEarningsWithdrawSubtitle => 'Trạng thái và lịch sử yêu cầu';

  @override
  String get teacherWalletStatusPending => 'Chờ xử lý';

  @override
  String get teacherWalletStatusApproved => 'Đã duyệt';

  @override
  String get teacherWalletStatusCompleted => 'Đã chuyển';

  @override
  String get teacherWalletStatusRejected => 'Bị từ chối';

  @override
  String get teacherWalletStatusCancelled => 'Đã huỷ';

  @override
  String get teacherWalletTransactionsTitle => 'Giao dịch cá nhân';

  @override
  String get teacherWalletNoWithdrawals => 'Chưa có yêu cầu rút tiền';

  @override
  String get teacherWalletNoTransactions => 'Chưa có giao dịch';

  @override
  String get teacherWalletNoWithdrawalsMessage =>
      'Yêu cầu rút và tiến độ xử lý sẽ xuất hiện tại đây.';

  @override
  String get teacherWalletNoTransactionsMessage =>
      'Giao dịch khóa học sẽ được cập nhật khi phát sinh.';

  @override
  String get teacherWalletDetailTitle => 'Chi tiết';

  @override
  String teacherWalletDetailAmount(String value) {
    return 'Số tiền: $value';
  }

  @override
  String teacherWalletDetailStatus(String value) {
    return 'Trạng thái: $value';
  }

  @override
  String teacherWalletDetailTime(String value) {
    return 'Thời gian: $value';
  }

  @override
  String teacherWalletDetailBank(String value) {
    return 'Ngân hàng: $value';
  }

  @override
  String teacherWalletDetailHolder(String value) {
    return 'Chủ tài khoản: $value';
  }

  @override
  String teacherWalletDetailAccount(String digits) {
    return 'Số tài khoản: ••••$digits';
  }

  @override
  String teacherWalletDetailReason(String value) {
    return 'Lý do từ chối: $value';
  }

  @override
  String teacherWalletDetailTransferId(String value) {
    return 'Mã chuyển khoản: $value';
  }

  @override
  String teacherWalletDetailCourse(String value) {
    return 'Khóa học: $value';
  }

  @override
  String teacherWalletDetailOrder(String value) {
    return 'Đơn hàng: $value';
  }

  @override
  String teacherWalletDetailBuyer(String value) {
    return 'Người mua: $value';
  }

  @override
  String teacherWalletCancelConfirm(String amount) {
    return 'Huỷ yêu cầu rút $amount?';
  }

  @override
  String teacherWalletCancelFailed(String error) {
    return 'Không huỷ được: $error';
  }

  @override
  String get teacherPreviousPage => 'Trang trước';

  @override
  String get teacherNextPage => 'Trang sau';

  @override
  String teacherPageOf(String page, String total) {
    return 'Trang $page / $total';
  }

  @override
  String get teacherDiscardChangesPrompt => 'Bỏ thay đổi và quay lại?';

  @override
  String get teacherKeepEditing => 'Tiếp tục chỉnh';

  @override
  String get teacherDiscardChanges => 'Bỏ thay đổi';

  @override
  String get teacherSaving => 'Đang lưu…';

  @override
  String teacherSaveFailed(String error) {
    return 'Chưa lưu được. $error';
  }

  @override
  String get teacherStudentFallbackName => 'Học sinh';

  @override
  String get teacherTeacherFallbackName => 'Giáo viên';

  @override
  String get teacherRolePrimary => 'Giáo viên chính';

  @override
  String get teacherRoleAssistant => 'Trợ giảng';

  @override
  String teacherDeleteFailed(String error) {
    return 'Không xóa được: $error';
  }

  @override
  String get teacherApplicantTitle => 'Đăng ký giảng dạy';

  @override
  String get teacherApplicantCheckUpdates => 'Kiểm tra cập nhật';

  @override
  String get teacherApplicantCompleteTitle => 'Hoàn thiện hồ sơ giáo viên';

  @override
  String get teacherApplicantPendingMessage =>
      'Hồ sơ đang được xét duyệt. Bạn có thể xem thông tin đã gửi và kiểm tra cập nhật.';

  @override
  String get teacherApplicantRejectedCanResubmit =>
      'Bổ sung thông tin theo phản hồi, lưu hồ sơ rồi nộp lại.';

  @override
  String get teacherApplicantRejectedNoResubmit =>
      'Hồ sơ đã hết lượt nộp lại. Bạn vẫn có thể xem thông tin và sử dụng vai trò khác.';

  @override
  String get teacherApplicantApprovedMessage =>
      'Hồ sơ đã được duyệt. Cập nhật phiên đăng nhập để bắt đầu giảng dạy.';

  @override
  String get teacherApplicantDefaultMessage =>
      'Cung cấp chuyên môn, học vấn, kinh nghiệm và chứng chỉ để gửi xét duyệt.';

  @override
  String teacherApplicantRejectionReason(String reason) {
    return 'Lý do: $reason';
  }

  @override
  String teacherApplicantResubmissionCount(String count, String max) {
    return 'Đã nộp lại $count/$max lần';
  }

  @override
  String teacherApplicantCertificate(String info) {
    return 'Chứng chỉ: $info';
  }

  @override
  String get teacherApplicantCompleteProfile => 'Hoàn thiện hồ sơ';

  @override
  String get teacherApplicantEditProfile => 'Sửa hồ sơ';

  @override
  String get teacherApplicantSending => 'Đang gửi…';

  @override
  String get teacherApplicantResubmit => 'Nộp lại hồ sơ';

  @override
  String get teacherApplicantUpdating => 'Đang cập nhật…';

  @override
  String get teacherApplicantStartTeaching => 'Bắt đầu giảng dạy';

  @override
  String get teacherApplicantOtherRoles => 'Vai trò khác';

  @override
  String get teacherApplicantRoleNotReady =>
      'Quyền giáo viên chưa được cập nhật. Vui lòng thử lại hoặc đăng nhập lại.';

  @override
  String get teacherFieldSpecialization => 'Chuyên môn';

  @override
  String get teacherFieldEducationLevel => 'Trình độ học vấn';

  @override
  String get teacherFieldExperienceYears => 'Số năm kinh nghiệm';

  @override
  String get teacherFieldDepartment => 'Bộ môn';

  @override
  String get teacherFieldCertificateInfo => 'Thông tin chứng chỉ';

  @override
  String get teacherProfessionalUnsavedTitle => 'Hồ sơ chưa lưu';

  @override
  String get teacherProfessionalTitle => 'Hồ sơ nghề nghiệp';

  @override
  String get teacherProfessionalIntro =>
      'Hoàn thiện thông tin chuyên môn để gửi hồ sơ xét duyệt giáo viên.';

  @override
  String get teacherProfessionalExperienceInvalid => 'Nhập số nguyên từ 0.';

  @override
  String get teacherProfessionalFieldRequired =>
      'Vui lòng bổ sung thông tin này.';

  @override
  String get teacherProfessionalSubmit => 'Gửi hồ sơ';

  @override
  String get teacherProfessionalSave => 'Lưu hồ sơ';

  @override
  String get teacherProfessionalRejectedNote =>
      'Lưu thay đổi chưa nộp lại hồ sơ. Quay lại trang trạng thái để gửi xét duyệt.';

  @override
  String get teacherRemindersTitle => 'Nhắc lịch';

  @override
  String get teacherRemindersEmpty => 'Chưa có cấu hình nhắc lịch từ máy chủ.';

  @override
  String get teacherReminderEventClass => 'Buổi học';

  @override
  String get teacherReminderEventLivestream => 'Livestream';

  @override
  String get teacherReminderEventAssignment => 'Bài tập';

  @override
  String get teacherReminderEventQuiz => 'Bài kiểm tra';

  @override
  String teacherRoleSwitcherRetry(String message) {
    return '$message · Thử lại';
  }

  @override
  String get teacherClassNoEditPermission => 'Bạn không có quyền sửa lớp này.';

  @override
  String get teacherClassEditorUnsavedTitle => 'Thông tin lớp chưa lưu';

  @override
  String get teacherClassCreatePersonal => 'Tạo lớp cá nhân';

  @override
  String get teacherClassEditTitle => 'Chỉnh sửa lớp';

  @override
  String get teacherClassEditorDraftNote =>
      'Lớp mới là bản nháp. Sau khi tạo, phân công giáo viên để lớp xuất hiện trong lịch và danh sách được phân công.';

  @override
  String get teacherClassFieldName => 'Tên lớp';

  @override
  String get teacherClassFieldNameInvalid => 'Nhập ít nhất 2 ký tự.';

  @override
  String get teacherClassFieldDescription => 'Mô tả';

  @override
  String get teacherClassFieldMaxStudents => 'Số học viên tối đa (tùy chọn)';

  @override
  String get teacherClassFieldMaxStudentsInvalid => 'Nhập số nguyên dương.';

  @override
  String get teacherClassArchiveNote =>
      'Lưu trữ chuyển các nghiệp vụ lớp sang chỉ đọc.';

  @override
  String get teacherClassSave => 'Lưu lớp';

  @override
  String get teacherClassesTitle => 'Danh sách lớp';

  @override
  String get teacherClassesAssigned => 'Được phân công';

  @override
  String get teacherClassesAccessible => 'Có quyền truy cập';

  @override
  String get teacherClassesSearch => 'Tìm lớp';

  @override
  String get teacherClassesFilterActive => 'Đang dạy';

  @override
  String get teacherClassesFilterDraft => 'Nháp';

  @override
  String get teacherClassesFilterArchived => 'Lưu trữ';

  @override
  String get teacherClassesNotFoundTitle => 'Chưa tìm thấy lớp';

  @override
  String get teacherClassesEmptyTitle => 'Lớp học sẽ xuất hiện ở đây';

  @override
  String get teacherClassesNotFoundMessage =>
      'Thử từ khóa khác hoặc xóa bộ lọc để xem thêm lớp.';

  @override
  String teacherClassesEmptyAssigned(String workplace) {
    return 'Bạn chưa có lớp được phân công tại $workplace.';
  }

  @override
  String teacherClassesEmptyAccessible(String workplace) {
    return 'Bạn chưa có lớp có quyền truy cập tại $workplace.';
  }

  @override
  String get teacherClassesClearFilters => 'Xóa bộ lọc';

  @override
  String get teacherClassDetailTitle => 'Chi tiết lớp';

  @override
  String get teacherClassTabSessions => 'Buổi học';

  @override
  String get teacherClassTabStudents => 'Học viên';

  @override
  String get teacherClassTabAssignments => 'Bài tập';

  @override
  String get teacherClassTabGradebook => 'Bảng điểm';

  @override
  String get teacherClassManageStudents => 'Quản lý học viên';

  @override
  String get teacherClassDeleteScheduleTitle => 'Xóa lịch lặp?';

  @override
  String get teacherClassDeleteScheduleMessage =>
      'Các buổi đã tạo được quản lý riêng. Kiểm tra và huỷ từng buổi nếu cần.';

  @override
  String get teacherClassDeleteSchedule => 'Xóa lịch';

  @override
  String get teacherClassStudentsInClass => 'Học viên trong lớp';

  @override
  String teacherClassEnrollmentStatus(String status) {
    return 'Trạng thái ghi danh: $status';
  }

  @override
  String teacherClassEnrolledDate(String date) {
    return 'Ngày ghi danh: $date';
  }

  @override
  String get teacherClassViewGradebook => 'Xem bảng điểm của lớp';

  @override
  String teacherClassCardStudentCount(int count) {
    return '$count học viên';
  }

  @override
  String get teacherClassCardView => 'Xem lớp';

  @override
  String get teacherClassReadOnly => 'Chỉ xem';

  @override
  String get teacherClassArchivedNote =>
      'Lớp đã lưu trữ. Bạn có thể tra cứu thông tin, không thể thay đổi.';

  @override
  String get teacherClassTeachersInClass => 'Giáo viên trong lớp';

  @override
  String get teacherClassGeneralInfo => 'Thông tin chung';

  @override
  String get teacherClassSummaryTeachers => 'Giáo viên';

  @override
  String get teacherClassStart => 'Bắt đầu';

  @override
  String get teacherClassEnd => 'Kết thúc';

  @override
  String get teacherClassAssignedTeachers => 'Giáo viên được phân công';

  @override
  String get teacherClassRecurringSchedules => 'Lịch dạy định kỳ';

  @override
  String get teacherClassAddSchedule => 'Thêm lịch';

  @override
  String get teacherClassNoSchedules => 'Chưa có lịch dạy định kỳ.';

  @override
  String get teacherWeekdaySunday => 'Chủ nhật';

  @override
  String teacherWeekdayNumber(String number) {
    return 'Thứ $number';
  }

  @override
  String get teacherClassScheduleInactive => 'Ngừng áp dụng';

  @override
  String get teacherClassScheduleActive => 'Đang áp dụng';

  @override
  String get teacherClassScheduleActions => 'Thao tác lịch dạy';

  @override
  String get teacherClassDeleteRecurring => 'Xóa lịch lặp';

  @override
  String get teacherClassGenerateSessions => 'Sinh buổi học từ lịch lặp';

  @override
  String get teacherClassCreateSession => 'Tạo buổi học';

  @override
  String get teacherClassNoSessions => 'Chưa có buổi học.';

  @override
  String get teacherClassSessionFallback => 'Buổi học';

  @override
  String get teacherClassNoStudents => 'Lớp chưa có học viên.';

  @override
  String get teacherClassStudentActive => 'Đang học';

  @override
  String teacherClassStudentJoined(String date) {
    return 'Tham gia $date';
  }

  @override
  String get teacherClassNoTeachers => 'Lớp chưa phân công giáo viên.';

  @override
  String get teacherAssignmentNoDeadline => 'Chưa đặt hạn nộp';

  @override
  String teacherAssignmentDeadline(String date) {
    return 'Hạn nộp $date';
  }

  @override
  String get teacherDifficultyEasy => 'Dễ';

  @override
  String get teacherDifficultyMedium => 'Trung bình';

  @override
  String get teacherDifficultyHard => 'Khó';

  @override
  String get teacherAssignmentPublishConfirm => 'Công bố bài tập cho học viên?';

  @override
  String get teacherAssignmentUnpublishConfirm => 'Thu hồi công bố bài tập?';

  @override
  String get teacherAssignmentDetailTitle => 'Chi tiết bài tập';

  @override
  String get teacherAssignmentPublished => 'Đã công bố';

  @override
  String get teacherAssignmentDraft => 'Bản nháp';

  @override
  String teacherAssignmentLanguages(String languages) {
    return 'Ngôn ngữ: $languages';
  }

  @override
  String get teacherAssignmentUnpublish => 'Thu hồi';

  @override
  String get teacherAssignmentPublish => 'Công bố';

  @override
  String get teacherAssignmentEditTitle => 'Sửa nội dung bài tập';

  @override
  String get teacherAssignmentFieldTitle => 'Tiêu đề';

  @override
  String get teacherAssignmentFieldContent => 'Nội dung đề';

  @override
  String get teacherAssignmentFieldStarterCode => 'Code mẫu';

  @override
  String get teacherAssignmentEditInvalid => 'Điền đủ tiêu đề và nội dung.';

  @override
  String get teacherAssignmentEdit => 'Sửa';

  @override
  String get teacherAssignmentTestcases => 'Testcase';

  @override
  String get teacherAssignmentSubmissions => 'Bài nộp';

  @override
  String get teacherAssignmentSubmissionsHint =>
      'Mỗi dòng là một lần nộp, không phải số học viên.';

  @override
  String get teacherAssignmentNewTitle => 'Bài tập lập trình mới';

  @override
  String get teacherAssignmentFieldDifficulty => 'Độ khó';

  @override
  String get teacherAssignmentFieldType => 'Loại bài tập';

  @override
  String get teacherAssignmentTypeHomework => 'Bài tập về nhà';

  @override
  String get teacherAssignmentTypeProject => 'Dự án';

  @override
  String get teacherAssignmentFieldAllowLate => 'Cho nộp muộn';

  @override
  String get teacherAssignmentAllow => 'Cho phép';

  @override
  String get teacherAssignmentDisallow => 'Không cho phép';

  @override
  String get teacherAssignmentFieldStart => 'Bắt đầu';

  @override
  String get teacherAssignmentFieldDeadline => 'Hạn nộp';

  @override
  String get teacherAssignmentFieldLanguages => 'Ngôn ngữ (phân cách dấu phẩy)';

  @override
  String get teacherAssignmentFieldLatePenalty => 'Trừ điểm muộn (%)';

  @override
  String get teacherAssignmentFieldMaxLateDays => 'Số ngày nộp muộn tối đa';

  @override
  String get teacherAssignmentFieldGracePeriod => 'Thời gian ân hạn (phút)';

  @override
  String get teacherAssignmentCreateInvalidTitle =>
      'Nhập tiêu đề ít nhất 3 ký tự và nội dung đề.';

  @override
  String get teacherAssignmentInvalidDifficulty => 'Độ khó không hợp lệ.';

  @override
  String get teacherAssignmentLanguageRequired => 'Chọn ít nhất một ngôn ngữ.';

  @override
  String get teacherAssignmentInvalidTimes =>
      'Vui lòng chọn lại thời gian bắt đầu và hạn nộp.';

  @override
  String get teacherAssignmentDeadlineAfterStart =>
      'Hạn nộp phải sau thời điểm bắt đầu.';

  @override
  String get teacherAssignmentAllowLateInvalid =>
      'Cho nộp muộn nhận true hoặc false.';

  @override
  String teacherFieldInvalid(String field) {
    return '$field không hợp lệ.';
  }

  @override
  String get teacherAssignmentListTitle => 'Bài tập lập trình';

  @override
  String get teacherAssignmentCreate => 'Tạo bài tập';

  @override
  String get teacherAssignmentEmpty => 'Chưa có bài tập lập trình.';

  @override
  String get teacherAssignmentSubmissionList => 'Các lần nộp';

  @override
  String get teacherTestcaseAdd => 'Thêm testcase';

  @override
  String get teacherTestcaseNew => 'Testcase mới';

  @override
  String get teacherTestcaseFieldHidden => 'Ẩn với học viên';

  @override
  String get teacherTestcaseHidden => 'Ẩn';

  @override
  String get teacherTestcasePublic => 'Công khai';

  @override
  String get teacherTestcaseFieldInput => 'Input';

  @override
  String get teacherTestcaseFieldExpectedOutput => 'Output mong đợi';

  @override
  String get teacherTestcaseInvalid =>
      'Điền đủ Input/Output, chọn true hoặc false cho testcase ẩn.';

  @override
  String get teacherTestcaseEmpty => 'Chưa có testcase.';

  @override
  String get teacherSubmissionEmpty => 'Chưa có bài nộp.';

  @override
  String teacherTestcaseTitle(int number) {
    return 'Testcase $number';
  }

  @override
  String teacherTestcaseInputOutput(String input, String output) {
    return 'Input: $input\nOutput: $output';
  }

  @override
  String get teacherTestcaseOutputNotProvided => 'Không được cung cấp';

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
  String get teacherSubmissionReadOnlyTitle => 'Bài nộp · Chỉ đọc';

  @override
  String teacherSubmissionDetail(
    String verdict,
    String score,
    String time,
    String memory,
  ) {
    return 'Kết quả: $verdict\nĐiểm: $score\nThời gian: $time · Bộ nhớ: $memory';
  }

  @override
  String get teacherTestcaseDelete => 'Xóa testcase';

  @override
  String get teacherTestcaseDeleteConfirm => 'Xóa testcase này?';

  @override
  String get teacherToolClearTime => 'Xóa thời điểm';

  @override
  String get teacherClassToolsTitle => 'Công cụ lớp học';

  @override
  String get teacherClassToolsArchived => 'Lớp đã lưu trữ · Chỉ xem';

  @override
  String get teacherClassFallbackName => 'Lớp học';

  @override
  String get teacherClassToolsPermissionNote =>
      'Quyền thao tác theo phân công của bạn.';

  @override
  String get teacherClassToolsAssignmentsSubtitle =>
      'Bài giao, testcase và bài nộp';

  @override
  String get teacherClassToolsGradebook => 'Bảng điểm và tổng kết';

  @override
  String get teacherPeopleFindTeacher => 'Tìm giáo viên theo tên';

  @override
  String get teacherPeopleFindStudent => 'Tìm học viên theo tên';

  @override
  String get teacherPeopleFieldRole => 'Vai trò';

  @override
  String get teacherPeopleFieldKeyword => 'Từ khóa';

  @override
  String get teacherPeopleKeywordRequired => 'Nhập tên cần tìm.';

  @override
  String get teacherPeopleRoleInvalid =>
      'Vai trò phải là primary hoặc assistant.';

  @override
  String get teacherPeopleChoose => 'Chọn người phù hợp';

  @override
  String get teacherPeopleNoMatch => 'Không tìm thấy người có thể thêm.';

  @override
  String get teacherPeopleNotChosen => 'Chưa chọn người.';

  @override
  String get teacherPeopleAddMember => 'Thêm thành viên';

  @override
  String get teacherPeopleEmpty => 'Chưa có thành viên.';

  @override
  String get teacherPeopleMemberFallback => 'Thành viên';

  @override
  String get teacherPeopleRemove => 'Xóa khỏi lớp';

  @override
  String get teacherPeopleRemoveConfirm => 'Xóa người này khỏi lớp?';

  @override
  String get teacherGradeColumnAdd => 'Thêm cột điểm';

  @override
  String get teacherGradeColumnEditTitle => 'Sửa cột điểm';

  @override
  String get teacherGradeFieldType => 'Loại điểm';

  @override
  String get teacherGradeTypeAssignment => 'Bài tập';

  @override
  String get teacherGradeTypeQuiz => 'Kiểm tra nhanh';

  @override
  String get teacherGradeTypeMidterm => 'Giữa kỳ';

  @override
  String get teacherGradeTypeFinal => 'Cuối kỳ';

  @override
  String get teacherGradeTypeAttendance => 'Chuyên cần';

  @override
  String get teacherGradeTypeParticipation => 'Tham gia';

  @override
  String get teacherGradeTypeProject => 'Dự án';

  @override
  String get teacherGradeTypeOther => 'Khác';

  @override
  String get teacherGradeFieldColumnName => 'Tên cột';

  @override
  String get teacherGradeFieldMaxScore => 'Thang điểm';

  @override
  String get teacherGradeFieldWeight => 'Trọng số (0–1)';

  @override
  String get teacherGradeColumnNameInvalid => 'Tên cột phải có 1–100 ký tự.';

  @override
  String teacherGradeTypeInvalid(String types) {
    return 'Loại hợp lệ: $types';
  }

  @override
  String get teacherGradeScaleInvalid =>
      'Thang điểm phải lớn hơn 0; trọng số trong (0, 1].';

  @override
  String teacherGradeColumnDeleteConfirm(String name) {
    return 'Xóa cấu hình cột “$name”? Điểm đã lưu của học viên vẫn được giữ. Thao tác này không xóa các điểm hoặc tính lại tổng kết.';
  }

  @override
  String get teacherGradeColumnUpdated => 'Đã cập nhật cột điểm.';

  @override
  String get teacherGradeColumnsTitle => 'Cột điểm';

  @override
  String get teacherGradeColumnsIntro =>
      'Cấu hình tên, thang điểm và trọng số trước khi nhập. Đổi cấu hình không sửa các điểm đã lưu.';

  @override
  String get teacherGradeColumnsEmpty =>
      'Chưa có cột điểm. Thêm cột để bắt đầu.';

  @override
  String teacherGradeColumnSubtitle(String max, String weight) {
    return 'Thang điểm $max · Trọng số $weight';
  }

  @override
  String teacherGradeColumnActions(String name) {
    return 'Thao tác cột $name';
  }

  @override
  String get teacherGradeColumnEdit => 'Sửa cột';

  @override
  String get teacherGradeColumnMoveUp => 'Di chuyển lên';

  @override
  String get teacherGradeColumnMoveDown => 'Di chuyển xuống';

  @override
  String get teacherGradeColumnDelete => 'Xóa cấu hình cột';

  @override
  String teacherGradeStudentError(String id, String error) {
    return 'Học viên $id: $error';
  }

  @override
  String get teacherGradeUncertainSave =>
      'Chưa xác định lô điểm đã lưu hay chưa. Bản nháp được giữ. Hãy quay lại kiểm tra bảng điểm trước khi nhập tiếp; không gửi lặp.';

  @override
  String get teacherGradeFieldScore => 'Điểm';

  @override
  String get teacherGradeFieldFeedback => 'Nhận xét';

  @override
  String get teacherGradeDiscardDrafts => 'Bỏ bản nháp điểm chưa lưu?';

  @override
  String get teacherGradebookTitle => 'Bảng điểm lớp';

  @override
  String get teacherGradeManageColumns => 'Quản lý cột điểm';

  @override
  String get teacherGradeFinal => 'Tổng kết';

  @override
  String get teacherGradebookEmpty => 'Chưa có học viên trong bảng điểm.';

  @override
  String get teacherFinalRecalculateConfirm =>
      'Tính lại điểm tổng kết từ các điểm đã lưu?';

  @override
  String get teacherFinalFinalizeConfirm =>
      'Chốt kết quả tổng kết của cả lớp? Hãy xem lại từng học viên trước khi xác nhận.';

  @override
  String get teacherFinalTitle => 'Tổng kết lớp';

  @override
  String get teacherFinalCalculate => 'Tính tổng kết';

  @override
  String get teacherFinalFinalize => 'Chốt kết quả';

  @override
  String get teacherFinalEmpty => 'Chưa tính tổng kết.';

  @override
  String teacherFinalRank(String rank) {
    return 'Hạng $rank';
  }

  @override
  String get teacherFinalNotFinalized => 'Chưa chốt';

  @override
  String teacherFinalFinalizedAt(String date) {
    return 'Đã chốt: $date';
  }

  @override
  String get teacherFinalEditNote => 'Sửa nhận xét tổng kết';

  @override
  String get teacherFinalNoteTitle => 'Nhận xét tổng kết';

  @override
  String get teacherGradeColumnForEntry => 'Cột điểm để nhập mới';

  @override
  String teacherGradeColumnOption(String name, String max, String weight) {
    return '$name · /$max · trọng số $weight';
  }

  @override
  String get teacherGradeColumnConfigEdit => 'Sửa cấu hình cột';

  @override
  String get teacherGradeEntryHint =>
      'Ô trống là chưa nhập điểm. Điểm đã có được sửa riêng; tổng kết dùng trọng số của từng điểm đã lưu.';

  @override
  String teacherGradeSaveNew(int count) {
    return 'Lưu $count điểm mới';
  }

  @override
  String teacherGradeSavedCount(int count) {
    return '$count điểm đã lưu';
  }

  @override
  String teacherGradeItemSubtitle(
    String feedback,
    String weight,
    String gradedBy,
    String gradedAt,
  ) {
    return '$feedback\nTrọng số $weight · $gradedBy · $gradedAt';
  }

  @override
  String get teacherGradeEdit => 'Sửa điểm';

  @override
  String teacherGradeInputLabel(String name, String max) {
    return '$name · tối đa $max';
  }

  @override
  String get teacherGradeInputHelper => 'Để trống nếu chưa chấm';

  @override
  String get authErrorTryAgain => 'Đã xảy ra lỗi. Vui lòng thử lại.';

  @override
  String get authWrongOldPassword => 'Mật khẩu cũ không đúng';

  @override
  String get authLoginFailedGeneric => 'Có lỗi xảy ra khi đăng nhập';

  @override
  String get authSelectRoleProfileMismatch =>
      'Không xác định được hồ sơ cho vai trò đã chọn, vui lòng đăng nhập lại';

  @override
  String get authSwitchRoleMissingInfo =>
      'Không thể chuyển vai trò: thiếu thông tin role';

  @override
  String get accountRetryRoles => 'Thử lại vai trò';

  @override
  String get authAddProfileLoadFailed =>
      'Không thể tải dữ liệu. Vui lòng thử lại.';

  @override
  String get authAddProfileAllRolesTitle => 'Bạn đã có tất cả vai trò';

  @override
  String get authAddProfileAllRolesMessage =>
      'Không có vai trò nào khác để thêm vào tài khoản của bạn';

  @override
  String get authAddProfileHeaderTitle => 'Chọn vai trò muốn thêm';

  @override
  String get authAddProfileHeaderSubtitle =>
      'Vai trò mới sẽ được thêm vào tài khoản của bạn';

  @override
  String get authAddProfileAvailableSection => 'CÁC VAI TRÒ CÓ SẴN';

  @override
  String get authAddProfileExistingSection => 'VAI TRÒ ĐÃ CÓ';

  @override
  String get authFullNameTooShort => 'Họ tên ít nhất 2 ký tự';

  @override
  String get authPhoneInvalidLength => 'Số điện thoại 10-11 số';

  @override
  String authOtpExpiresIn(String time) {
    return 'Hết hạn sau $time';
  }

  @override
  String authOAuthProductionOnly(String provider) {
    return 'Đăng nhập bằng $provider chỉ khả dụng trên môi trường production';
  }

  @override
  String authOAuthFailed(String provider) {
    return 'Không thể đăng nhập bằng $provider';
  }

  @override
  String get authOAuthErrorAccessDenied => 'Bạn đã huỷ đăng nhập.';

  @override
  String get authOAuthErrorInvalidRequest =>
      'Yêu cầu đăng nhập không hợp lệ. Vui lòng thử lại.';

  @override
  String get authOAuthErrorLinkUnsupported =>
      'Chưa hỗ trợ liên kết tài khoản theo cách này.';

  @override
  String get authOAuthErrorUnsupportedProvider =>
      'Phương thức đăng nhập này chưa được hỗ trợ.';

  @override
  String get authOAuthErrorInvalidState =>
      'Phiên đăng nhập đã hết hạn. Vui lòng thử lại.';

  @override
  String get authOAuthErrorProvider =>
      'Không kết nối được với dịch vụ đăng nhập. Vui lòng thử lại sau.';

  @override
  String get authOAuthErrorAccountNotVerified =>
      'Email này đã có tài khoản chưa xác thực. Hãy đăng nhập bằng mật khẩu trước.';

  @override
  String get authOAuthErrorEmailRequired =>
      'Tài khoản mạng xã hội của bạn không có email. Hãy dùng cách đăng nhập khác.';

  @override
  String get authOAuthErrorEmailUnverified =>
      'Email của tài khoản mạng xã hội chưa được xác thực.';

  @override
  String get authOAuthErrorAccountDisabled =>
      'Tài khoản đã bị vô hiệu hoá. Vui lòng liên hệ hỗ trợ.';

  @override
  String get authOAuthErrorServer =>
      'Hệ thống đang gặp sự cố. Vui lòng thử lại sau.';

  @override
  String get authOAuthErrorInvalidGrant =>
      'Lượt đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get authOAuthErrorAccountLocked => 'Tài khoản đã bị khoá.';

  @override
  String get authOAuthErrorRateLimited =>
      'Bạn thử quá nhiều lần. Vui lòng đợi một lát rồi thử lại.';

  @override
  String get authOAuthErrorBrowserUnavailable =>
      'Không mở được trình duyệt để đăng nhập.';

  @override
  String get authOAuthErrorGeneric =>
      'Không thể đăng nhập bằng tài khoản mạng xã hội. Vui lòng thử lại.';

  @override
  String get authRoleOrgOwner => 'Chủ tổ chức';

  @override
  String get authRoleAdmin => 'Quản trị viên';

  @override
  String get authRoleOrgAdmin => 'Quản trị tổ chức';

  @override
  String get authRoleOrgAcademic => 'Giáo vụ';

  @override
  String get authRoleOrgAccountant => 'Kế toán';

  @override
  String get authRoleStudentDescription =>
      'Học tập, luyện đề và theo dõi tiến độ';

  @override
  String get authRoleTeacherDescription => 'Tạo khóa học, quản lý học sinh';

  @override
  String get authRoleParentDescription => 'Theo dõi kết quả học tập của con em';

  @override
  String get authRoleOrgOwnerDescription => 'Quản lý tổ chức giáo dục của bạn';

  @override
  String get authRoleAdminDescription => 'Quản trị hệ thống';

  @override
  String get authRoleOrgAdminDescription => 'Quản trị tổ chức cùng chủ tổ chức';

  @override
  String get authRoleOrgAcademicDescription =>
      'Khoá học, lớp, lịch và học viên của tổ chức';

  @override
  String get authRoleOrgAccountantDescription =>
      'Tài chính, phí sàn và báo cáo của tổ chức';

  @override
  String get authValidatorEmailRequired => 'Vui lòng nhập email';

  @override
  String get authValidatorPasswordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get authValidatorPasswordMinLength => 'Mật khẩu tối thiểu 8 ký tự';

  @override
  String get authValidatorUsernameRequired => 'Vui lòng nhập tên đăng nhập';

  @override
  String get authValidatorUsernameMinLength =>
      'Tên đăng nhập tối thiểu 3 ký tự';

  @override
  String get authValidatorOtpRequired => 'Vui lòng nhập mã OTP';

  @override
  String get authValidatorOtpLength => 'Mã OTP phải có 6 chữ số';

  @override
  String authValidatorFieldRequired(String field) {
    return 'Vui lòng nhập $field';
  }

  @override
  String get authValidatorDefaultField => 'thông tin';

  @override
  String get authCapStudentAnywhere => 'Học tập mọi lúc mọi nơi';

  @override
  String get authCapStudentTests => 'Làm bài và kiểm tra';

  @override
  String get authCapStudentProgress => 'Theo dõi tiến độ cá nhân';

  @override
  String get authCapParentProgress => 'Theo dõi tiến độ học tập';

  @override
  String get authCapParentReports => 'Nhận thông báo, báo cáo';

  @override
  String get authCapParentTeachers => 'Kết nối với giáo viên';

  @override
  String get authCapTeacherClasses => 'Quản lý lớp học dễ dàng';

  @override
  String get authCapTeacherLessons => 'Tạo và giao bài giảng';

  @override
  String get authCapTeacherResults => 'Theo dõi kết quả học sinh';

  @override
  String get authCapOrgManage => 'Quản lý tổ chức';

  @override
  String get authCapOrgStaff => 'Quản lý nhân sự';

  @override
  String get authCapOrgReports => 'Báo cáo và thống kê';

  @override
  String get authCapOrgClasses => 'Quản lý khoá học, lớp và lịch';

  @override
  String get authCapOrgStudents => 'Quản lý học viên, duyệt nghỉ';

  @override
  String get authCapOrgFinance => 'Theo dõi tài chính, phí sàn';

  @override
  String get authCapOrgContracts => 'Hợp đồng và bảng công';

  @override
  String get authCapDefaultWorkspace => 'Không gian làm việc riêng';

  @override
  String get authCapDefaultAccess => 'Quyền truy cập phù hợp';

  @override
  String get authDeviceNoInfo => 'Không có thông tin';

  @override
  String get authDeviceJustNow => 'Vừa xong';

  @override
  String authDeviceMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String authDeviceHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String get authDeviceYesterday => 'Hôm qua';

  @override
  String authDeviceDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String get authLinkedAccountLinked => 'Đã liên kết';

  @override
  String get authLinkedAccountNotLinked => 'Chưa liên kết';

  @override
  String get authLinkedAccountUnlink => 'Hủy';

  @override
  String get authLinkedAccountLink => 'Liên kết';

  @override
  String get authInvalidSessionRole =>
      'Không xác định được vai trò của tài khoản.';

  @override
  String get onboardingPage1Title => 'Làm chủ mọi kỹ năng';

  @override
  String get onboardingPage1Subtitle =>
      'Học đúng lộ trình, tiến bộ theo nhịp độ của riêng bạn.';

  @override
  String get onboardingPage1Highlight => 'mọi kỹ năng';

  @override
  String get onboardingPage2Title => 'Học qua thực hành';

  @override
  String get onboardingPage2Subtitle =>
      'Biến kiến thức thành năng lực qua bài tập và dự án thực tế.';

  @override
  String get onboardingPage2Highlight => 'thực hành';

  @override
  String get onboardingPage3Title => 'Cùng nhau tiến bộ';

  @override
  String get onboardingPage3Subtitle =>
      'Kết nối với cộng đồng người học và đội ngũ giảng viên.';

  @override
  String get onboardingPage3Highlight => 'tiến bộ';

  @override
  String get onboardingStartLearning => 'Bắt đầu học';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get commonNoData => 'Không có dữ liệu';

  @override
  String get commonDefaultUserName => 'Bạn';

  @override
  String get teacherNavToday => 'Hôm nay';

  @override
  String get teacherNavSchedule => 'Lịch';

  @override
  String get teacherNavClasses => 'Lớp';

  @override
  String get teacherNavCourses => 'Khoá học';

  @override
  String get teacherNavAccount => 'Tài khoản';

  @override
  String get teacherWorkplaceTitle => 'Nơi làm việc';

  @override
  String get teacherWorkplaceScopeHint =>
      'Lớp và lịch dạy theo nơi làm việc. Khóa học và thu nhập luôn thuộc cá nhân.';

  @override
  String get teacherWorkplaceSearchLabel => 'Tìm tổ chức';

  @override
  String get teacherWorkplacePersonal => 'Cá nhân';

  @override
  String teacherWorkplaceSwitchFailed(String error) {
    return 'Chưa chuyển được nơi làm việc. $error';
  }

  @override
  String get teacherWorkplaceLoadFailed => 'Chưa tải được nơi làm việc.';

  @override
  String get teacherWorkplaceReselect => 'Chọn lại nơi làm việc';

  @override
  String get teacherWorkplaceErrorHint =>
      'Bạn vẫn có thể quản lý thông tin cá nhân, đổi vai trò hoặc đăng xuất trong Tài khoản.';

  @override
  String teacherHomeGreetingName(String name) {
    return 'Chào $name';
  }

  @override
  String get teacherHomeInbox => 'Hộp thư';

  @override
  String teacherHomeSessionCount(int count) {
    return '$count buổi dạy';
  }

  @override
  String teacherHomeCompletedCount(int count) {
    return '$count đã hoàn thành';
  }

  @override
  String get teacherHomeNextSession => 'Buổi tiếp theo';

  @override
  String get teacherHomeOverlapWarning =>
      'Có các buổi trùng giờ. Kiểm tra lịch trước khi bắt đầu.';

  @override
  String get teacherHomeTodaySchedule => 'Lịch hôm nay';

  @override
  String get teacherHomeViewSchedule => 'Xem lịch';

  @override
  String get teacherHomeEmptyTitle => 'Hôm nay bạn không có buổi dạy.';

  @override
  String get teacherHomeEmptyMessage =>
      'Bạn có thể xem lịch sắp tới hoặc tiếp tục chuẩn bị học liệu.';

  @override
  String get teacherHomeEmptyAction => 'Xem lịch dạy';

  @override
  String get teacherHomeTeachingWork => 'Công việc giảng dạy';

  @override
  String get teacherTeachingProfile => 'Hồ sơ giảng dạy';

  @override
  String get teacherHomeProfileSubtitle =>
      'Chuyên môn, kinh nghiệm và chứng chỉ';

  @override
  String get teacherHomeToolsTitle => 'Công cụ giảng dạy';

  @override
  String get teacherHomeToolsSubtitle => 'Phòng học, trao đổi và học liệu';

  @override
  String get teacherHomeMyClasses => 'Lớp của tôi';

  @override
  String get teacherHomeMyClassesSubtitle => 'Học viên & bài tập';

  @override
  String get teacherHomeAuthorCourses => 'Soạn khóa học';

  @override
  String get teacherHomeAuthorCoursesSubtitle => 'Nội dung của bạn';

  @override
  String get teacherHomeProjectedSession => 'Dự kiến · chưa tạo buổi học';

  @override
  String get teacherHomeViewSession => 'Xem buổi học';

  @override
  String get teacherLoadingContent => 'Đang tải nội dung';

  @override
  String get teacherCoursesTitle => 'Khóa học cá nhân';

  @override
  String get teacherCoursesManageMenu => 'Quản lý giảng dạy';

  @override
  String get teacherCoursesVideoUploads => 'Phiên tải video';

  @override
  String get teacherCoursesMyContests => 'Cuộc thi của tôi';

  @override
  String get teacherCoursesCreate => 'Tạo khóa học';

  @override
  String get teacherCoursesTagline => 'Chia sẻ kiến thức, theo cách của bạn.';

  @override
  String get teacherCoursesEarningsTitle => 'Thu nhập cá nhân';

  @override
  String get teacherCoursesEarningsSubtitle =>
      'Doanh thu khóa học và tài khoản nhận tiền';

  @override
  String get teacherCoursesSearchLabel => 'Tìm khóa học của tôi';

  @override
  String get teacherCoursesEmptyFilteredTitle => 'Không có khóa khớp bộ lọc';

  @override
  String get teacherCoursesEmptyTitle => 'Khóa học đầu tiên của bạn';

  @override
  String get teacherCoursesEmptyFilteredMessage =>
      'Thử từ khóa khác hoặc bỏ bộ lọc để xem các khóa còn lại.';

  @override
  String get teacherCoursesEmptyMessage =>
      'Bắt đầu từ một chủ đề bạn muốn chia sẻ. Khóa học luôn thuộc tài khoản cá nhân, kể cả khi bạn làm việc tại tổ chức.';

  @override
  String get teacherCoursesClearFilters => 'Xóa bộ lọc';

  @override
  String get teacherCoursesCreateFirst => 'Tạo khóa đầu tiên';

  @override
  String teacherCoursesTotalPersonal(int count) {
    return '$count khóa học · Cá nhân';
  }

  @override
  String teacherCoursesPageSummary(int page, int total) {
    return 'Trang $page · $total khóa';
  }

  @override
  String teacherPageNumber(int page) {
    return 'Trang $page';
  }

  @override
  String get teacherCourseOutlineNotReady => 'Giáo trình chưa sẵn sàng';

  @override
  String get teacherCourseNeedLesson =>
      'Thêm ít nhất một bài học trước khi gửi duyệt.';

  @override
  String teacherCourseEmptyLessons(String lessons) {
    return 'Các bài chưa có nội dung:\n$lessons';
  }

  @override
  String get teacherCourseOpenOutline => 'Mở giáo trình';

  @override
  String get teacherCourseWithdrawTitle => 'Rút yêu cầu duyệt?';

  @override
  String get teacherCourseSubmitTitle => 'Gửi khóa học để duyệt?';

  @override
  String get teacherCourseWithdrawBody =>
      'Khóa trở về nháp để bạn tiếp tục chỉnh sửa.';

  @override
  String get teacherCourseSubmitBody =>
      'Giáo trình đã có nội dung. Hệ thống sẽ kiểm tra lại trước khi tiếp nhận. Bạn không thể chỉnh sửa khi đang chờ duyệt.';

  @override
  String get teacherCourseDetailTitle => 'Quản lý khóa cá nhân';

  @override
  String get teacherFormDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get teacherFormDiscardBody => 'Các nội dung chưa lưu sẽ bị mất.';

  @override
  String get teacherFormDiscardConfirm => 'Bỏ thay đổi';

  @override
  String get teacherFormUnsaved => 'Có thay đổi chưa lưu';

  @override
  String get teacherFormSaving => 'Đang lưu…';

  @override
  String teacherFormFieldRequired(String field) {
    return 'Vui lòng nhập $field';
  }

  @override
  String get teacherOutlineDeleteSectionTitle => 'Xóa chương?';

  @override
  String get teacherOutlineDeleteLessonTitle => 'Xóa bài học?';

  @override
  String teacherOutlineDeleteSectionBody(String name) {
    return 'Xóa “$name” cùng toàn bộ bài học và nội dung bên trong. Thao tác không thể hoàn tác.';
  }

  @override
  String teacherOutlineDeleteLessonBody(String name) {
    return 'Xóa “$name” cùng toàn bộ nội dung bên trong. Thao tác không thể hoàn tác.';
  }

  @override
  String get teacherDelete => 'Xóa';

  @override
  String get teacherOutlineActions => 'Thao tác';

  @override
  String get teacherOutlineEditInfo => 'Sửa thông tin';

  @override
  String get teacherMoveUp => 'Di chuyển lên';

  @override
  String get teacherMoveDown => 'Di chuyển xuống';

  @override
  String get teacherCourseOutline => 'Giáo trình';

  @override
  String get teacherOutlineReadOnlyTitle => 'Chỉ xem giáo trình';

  @override
  String get teacherOutlineReadOnlyBody =>
      'Giáo trình chỉ đọc theo trạng thái hiện tại của khóa.';

  @override
  String teacherOutlineSummary(int sections, int lessons) {
    return '$sections chương · $lessons bài học';
  }

  @override
  String get teacherOutlineHintWritable =>
      'Sắp xếp kiến thức theo từng chương. Mở bài học để soạn nội dung.';

  @override
  String get teacherOutlineHintReadOnly =>
      'Mở từng chương để xem các bài học và học liệu.';

  @override
  String get teacherOutlineEmpty =>
      'Chưa có chương. Thêm chương đầu tiên để bắt đầu soạn giáo trình.';

  @override
  String get teacherOutlineAddSection => 'Thêm chương';

  @override
  String get teacherOutlineEditSection => 'Sửa chương';

  @override
  String get teacherOutlineAddLesson => 'Thêm bài học';

  @override
  String get teacherOutlineEditLesson => 'Sửa bài học';

  @override
  String get teacherOutlineAddLessonToSection => 'Thêm bài vào chương';

  @override
  String get teacherLessonContentsReadOnly =>
      'Chỉ đọc: trạng thái khóa không cho phép chỉnh sửa.';

  @override
  String get teacherLessonContentsEmpty =>
      'Chưa có nội dung. Thêm bài đọc, video, quiz hoặc bài lập trình.';

  @override
  String get teacherContentArticle => 'Bài viết';

  @override
  String get teacherContentVideo => 'Video';

  @override
  String get teacherContentQuiz => 'Quiz';

  @override
  String get teacherContentExercise => 'Bài lập trình';

  @override
  String get teacherContentLivestream => 'Livestream';

  @override
  String get teacherLessonContentsActions => 'Thao tác nội dung';

  @override
  String get teacherLessonContentsDelete => 'Xóa nội dung';

  @override
  String get teacherLessonContentsDeleteTitle => 'Xóa nội dung?';

  @override
  String get teacherLessonContentsDeleteBody =>
      'Gỡ nội dung khỏi bài học. Quiz/bài lập trình liên kết vẫn được giữ lại.';

  @override
  String get teacherCourseTagPick => 'Chọn tag khóa học';

  @override
  String get teacherTagSearch => 'Tìm tag';

  @override
  String teacherTagSelectedCount(int count) {
    return 'Đã chọn $count tag';
  }

  @override
  String get teacherTagEmpty => 'Không tìm thấy tag phù hợp.';

  @override
  String get teacherExerciseDeleteTestcaseTitle => 'Xóa testcase?';

  @override
  String get teacherExerciseDeleteTestcaseBody =>
      'Testcase sẽ bị xóa vĩnh viễn.';

  @override
  String get teacherExercisePick => 'Chọn bài này';

  @override
  String get teacherExerciseIntro =>
      'Soạn đề, sau đó thêm testcase mẫu và testcase ẩn. Bài lập trình chỉ gắn vào bài học sau khi lưu nội dung ở màn trước.';

  @override
  String get teacherExerciseCreate => 'Tạo bài lập trình';

  @override
  String teacherExerciseLimits(
    String languages,
    String seconds,
    String memory,
  ) {
    return '$languages · $seconds giây/testcase · $memory MB';
  }

  @override
  String get teacherExerciseEditSettings => 'Sửa đề và cấu hình';

  @override
  String get teacherTestcase => 'Testcase';

  @override
  String get teacherExerciseNoTestcases =>
      'Chưa có testcase; chưa thể chấm tự động bài lập trình.';

  @override
  String teacherExerciseTestcaseTitle(int index, String visibility) {
    return 'Testcase $index · $visibility';
  }

  @override
  String get teacherTestcaseHiddenFromStudents => 'Ẩn với học viên';

  @override
  String get teacherTestcasePublicSample => 'Mẫu công khai';

  @override
  String teacherExerciseDeleteTestcaseTooltip(int index) {
    return 'Xóa testcase $index';
  }

  @override
  String get teacherTestcaseInput => 'Đầu vào';

  @override
  String get teacherTestcaseExpected => 'Kết quả mong đợi';

  @override
  String get teacherTestcaseImportMany => 'Nhập nhiều testcase';

  @override
  String get teacherCourseUrlInvalid => 'Nhập URL http/https hợp lệ';

  @override
  String get teacherCourseCreateTitle => 'Tạo khóa học cá nhân';

  @override
  String get teacherCourseEditTitle => 'Sửa thông tin khóa học';

  @override
  String get teacherCourseSectionContent => 'Nội dung';

  @override
  String get teacherCourseFieldTitle => 'Tên khóa học';

  @override
  String get teacherCourseTitleLength => 'Tên từ 2 đến 255 ký tự';

  @override
  String get teacherCourseFieldShortDescription => 'Mô tả ngắn';

  @override
  String get teacherCourseFieldDescription => 'Mô tả đầy đủ';

  @override
  String get teacherCourseFieldObjectives => 'Mục tiêu';

  @override
  String get teacherCourseFieldRequirements => 'Yêu cầu';

  @override
  String get teacherCourseFieldAudience => 'Đối tượng';

  @override
  String get teacherCourseOnePerLine => 'Mỗi mục trên một dòng';

  @override
  String get teacherCourseFieldLevel => 'Cấp độ';

  @override
  String get teacherCourseLevelBeginner => 'Cơ bản';

  @override
  String get teacherCourseLevelIntermediate => 'Trung cấp';

  @override
  String get teacherCourseLevelAdvanced => 'Nâng cao';

  @override
  String get teacherCourseLevelAll => 'Mọi cấp độ';

  @override
  String get teacherCourseFieldLanguage => 'Ngôn ngữ';

  @override
  String get teacherCourseLanguageLength => 'Mã ngôn ngữ từ 1 đến 10 ký tự';

  @override
  String get teacherCourseFieldCategory => 'Danh mục (tùy chọn)';

  @override
  String get teacherCourseSectionMedia => 'Hình ảnh và giới thiệu';

  @override
  String get teacherCourseFieldThumbnail => 'URL ảnh bìa';

  @override
  String get teacherCourseFieldPreviewVideo => 'URL video giới thiệu';

  @override
  String get teacherCourseSectionPrice => 'Giá';

  @override
  String get teacherCourseFieldFree => 'Khóa miễn phí';

  @override
  String get teacherCourseFieldPrice => 'Giá gốc (VND)';

  @override
  String get teacherCourseFieldDiscountPrice => 'Giá giảm (tùy chọn)';

  @override
  String get teacherCourseDiscountPriceHelper =>
      'Để trống để gỡ giá giảm hiện tại';

  @override
  String get teacherCourseFieldDiscountEnd => 'Hạn giảm giá (tùy chọn)';

  @override
  String get teacherCourseDiscountEndHelper =>
      'Theo giờ thiết bị. Hạn được gỡ khi bỏ giá giảm.';

  @override
  String get teacherCoursePickDateTime => 'Chọn ngày và giờ';

  @override
  String get teacherCourseSectionLearning => 'Cách học';

  @override
  String get teacherCourseFieldSequential => 'Học theo thứ tự';

  @override
  String get teacherCourseSequentialHint =>
      'Học viên hoàn thành bài trước khi mở bài tiếp theo.';

  @override
  String get teacherCourseFieldMinVideo => 'Tỷ lệ xem video tối thiểu (%)';

  @override
  String get teacherCourseMinVideoRange => 'Nhập số từ 1 đến 100';

  @override
  String get teacherCourseSaveNote =>
      'Lưu thông tin không gửi duyệt. Bạn có thể soạn giáo trình rồi gửi duyệt từ trang quản lý khóa.';

  @override
  String get teacherQuizEditorTitle => 'Soạn quiz';

  @override
  String get teacherQuizPick => 'Chọn quiz này';

  @override
  String get teacherQuizIntro =>
      'Tạo cấu hình trước, sau đó thêm câu hỏi. Quiz chỉ gắn vào nội dung bài học sau khi bạn lưu tại màn trước.';

  @override
  String get teacherQuizCreate => 'Tạo quiz';

  @override
  String teacherQuizSummary(String pass, String attempts) {
    return 'Đạt: $pass% · Tối đa $attempts lượt';
  }

  @override
  String get teacherQuizUnlimited => 'không giới hạn';

  @override
  String get teacherQuizEditSettings => 'Sửa cấu hình quiz';

  @override
  String get teacherQuizNoQuestions =>
      'Chưa có câu hỏi. Học viên chưa thể làm quiz này.';

  @override
  String teacherQuizQuestionMeta(String points, String type) {
    return '$points điểm · $type';
  }

  @override
  String get teacherQuizQuestionActions => 'Thao tác câu hỏi';

  @override
  String get teacherQuizEditQuestion => 'Sửa câu hỏi';

  @override
  String get teacherQuizDeleteQuestion => 'Xóa câu hỏi';

  @override
  String get teacherQuizDeleteQuestionTitle => 'Xóa câu hỏi?';

  @override
  String get teacherQuizDeleteQuestionBody =>
      'Câu hỏi và đáp án sẽ bị xóa khỏi quiz.';

  @override
  String teacherQuizExplanation(String text) {
    return 'Giải thích: $text';
  }

  @override
  String get teacherQuizAddQuestion => 'Thêm câu hỏi';

  @override
  String get teacherQuestionTypeSingle => 'Một đáp án';

  @override
  String get teacherQuestionTypeMultiple => 'Nhiều đáp án';

  @override
  String get teacherQuestionTypeTrueFalse => 'Đúng / Sai';

  @override
  String get teacherQuestionTypeFillBlank => 'Điền chỗ trống';

  @override
  String get teacherQuestionTypeEssay => 'Tự luận';

  @override
  String get teacherQuestionAnswersRequired => 'Nhập nội dung tất cả đáp án';

  @override
  String get teacherQuestionExactlyOneCorrect => 'Chọn đúng một đáp án đúng';

  @override
  String get teacherQuestionTrueFalseTwo => 'Câu đúng/sai cần hai đáp án';

  @override
  String get teacherQuestionAtLeastOneCorrect => 'Chọn ít nhất một đáp án đúng';

  @override
  String get teacherQuestionField => 'Câu hỏi';

  @override
  String get teacherQuestionTypeField => 'Loại câu hỏi';

  @override
  String get teacherQuestionPoints => 'Điểm';

  @override
  String get teacherQuestionPointsPositive => 'Điểm phải lớn hơn 0';

  @override
  String get teacherQuestionEssayNote =>
      'Backend chưa hỗ trợ chấm thủ công câu tự luận trong quiz. Không dùng câu này để hứa hẹn luồng chấm tay.';

  @override
  String get teacherQuestionAcceptedAnswers => 'Các đáp án được chấp nhận';

  @override
  String get teacherQuestionMarkCorrect => 'Đánh dấu đáp án đúng';

  @override
  String teacherQuestionAnswer(int index) {
    return 'Đáp án $index';
  }

  @override
  String teacherQuestionDeleteAnswer(int index) {
    return 'Xóa đáp án $index';
  }

  @override
  String get teacherQuestionAddAnswer => 'Thêm đáp án';

  @override
  String get teacherQuestionExplanation => 'Giải thích đáp án';

  @override
  String get teacherExercisePositiveInt => 'Nhập số nguyên lớn hơn 0';

  @override
  String get teacherExerciseSettingsTitle => 'Đề bài lập trình';

  @override
  String get teacherExerciseFieldTitle => 'Tên đề';

  @override
  String get teacherNameLength3 => 'Tên từ 3 đến 255 ký tự';

  @override
  String get teacherExerciseFieldDescription => 'Mô tả đề';

  @override
  String get teacherExerciseFieldDifficulty => 'Độ khó';

  @override
  String get teacherExerciseFieldLanguages => 'Ngôn ngữ lập trình';

  @override
  String get teacherExerciseLanguagesHelper =>
      'Mã ngôn ngữ phân cách bằng dấu phẩy: python, go, javascript';

  @override
  String get teacherExerciseLanguagesError =>
      'Nhập ít nhất một mã ngôn ngữ; không để trống giữa các dấu phẩy';

  @override
  String get teacherExerciseFieldStarter => 'Mã khởi đầu';

  @override
  String get teacherExerciseFieldTimeLimit =>
      'Giới hạn thời gian / testcase (giây)';

  @override
  String get teacherExerciseFieldMemory => 'Giới hạn bộ nhớ (MB)';

  @override
  String get teacherExerciseFieldPass => 'Tỷ lệ testcase cần đạt (%)';

  @override
  String get teacherRange1To100 => 'Nhập từ 1 đến 100';

  @override
  String get teacherRange0To100 => 'Nhập từ 0 đến 100';

  @override
  String get teacherFieldTitle => 'Tiêu đề';

  @override
  String get teacherTitleLength2 => 'Nhập từ 2 đến 255 ký tự';

  @override
  String get teacherFieldDescription => 'Mô tả';

  @override
  String get teacherLessonFieldMinutes => 'Thời lượng (phút)';

  @override
  String get teacherLessonMinutesError => 'Nhập số phút không âm';

  @override
  String get teacherLessonFieldPreview => 'Cho phép xem trước';

  @override
  String get teacherLessonFieldMandatory => 'Bài học bắt buộc';

  @override
  String get teacherQuizSettingsTitle => 'Cấu hình quiz';

  @override
  String get teacherQuizFieldTitle => 'Tên quiz';

  @override
  String get teacherQuizFieldPass => 'Điểm đạt (%)';

  @override
  String get teacherQuizFieldAttempts => 'Số lượt làm tối đa';

  @override
  String get teacherQuizFieldTimeLimit => 'Giới hạn thời gian (phút, tùy chọn)';

  @override
  String get teacherQuizMinutesError => 'Nhập số phút lớn hơn 0';

  @override
  String get teacherQuizShuffleQuestions => 'Trộn câu hỏi';

  @override
  String get teacherQuizShuffleAnswers => 'Trộn đáp án';

  @override
  String get teacherQuizShowCorrect => 'Cho xem đáp án sau khi nộp';

  @override
  String get teacherTestcaseImportTitle => 'Nhập testcase JSON';

  @override
  String get teacherTestcaseJsonField => 'Mảng testcase JSON';

  @override
  String get teacherTestcaseJsonInvalid =>
      'JSON không hợp lệ; kiểm tra input, expected_output, is_hidden và display_order';

  @override
  String get teacherTestcaseHideField => 'Ẩn testcase với học viên';

  @override
  String get teacherTestcaseHideHint =>
      'Testcase ẩn vẫn được dùng để chấm bài.';

  @override
  String get teacherArticlePreviewNote =>
      'Xem trước văn bản · định dạng HTML được giữ khi lưu';

  @override
  String get teacherResourceQuizTitle => 'Quiz trong bài học';

  @override
  String get teacherResourceExerciseTitle => 'Thư viện bài lập trình';

  @override
  String get teacherResourceEmpty =>
      'Chưa có nội dung phù hợp. Quay lại để soạn nội dung mới.';

  @override
  String teacherResourceQuestionCount(int count) {
    return '$count câu hỏi';
  }

  @override
  String teacherContentAddTitle(String type) {
    return 'Thêm $type';
  }

  @override
  String teacherContentEditTitle(String type) {
    return 'Sửa $type';
  }

  @override
  String get teacherContentFieldTitle => 'Tiêu đề nội dung';

  @override
  String get teacherContentFieldArticle => 'Nội dung bài đọc (HTML)';

  @override
  String get teacherContentArticleRequired => 'Nhập nội dung bài đọc';

  @override
  String get teacherContentArticleMax => 'Tối đa 200.000 ký tự';

  @override
  String get teacherContentArticleHelper =>
      'Hỗ trợ HTML; ví dụ <h2>Tiêu đề</h2><p>Nội dung</p>';

  @override
  String get teacherContentClosePreview => 'Đóng xem trước';

  @override
  String get teacherContentPreviewArticle => 'Xem trước bài đọc';

  @override
  String get teacherContentUploadVideo => 'Tải video từ thiết bị';

  @override
  String get teacherContentFieldVideoUrl => 'URL video đã tải lên';

  @override
  String get teacherContentVideoUrlHelper =>
      'Dùng URL thuộc tài khoản của bạn. Máy chủ kiểm tra quyền sở hữu.';

  @override
  String get teacherContentFieldSubtitle => 'URL phụ đề VTT (tùy chọn)';

  @override
  String get teacherContentSubtitleHelper => 'Để trống để gỡ phụ đề';

  @override
  String get teacherContentFieldDuration => 'Thời lượng (giây)';

  @override
  String get teacherContentDurationError => 'Nhập số giây không âm';

  @override
  String get teacherContentResourceRequired => 'Chọn nội dung trước khi lưu';

  @override
  String get teacherContentResourceNone => 'Chưa chọn nội dung';

  @override
  String get teacherContentResourceSelected => 'Đã chọn nội dung liên kết';

  @override
  String get teacherContentPickLibrary => 'Chọn từ thư viện';

  @override
  String get teacherContentAuthorNew => 'Soạn nội dung mới';

  @override
  String get teacherContentEditSelected => 'Chỉnh sửa nội dung đã chọn';

  @override
  String get teacherContentAttachNote =>
      'Nội dung chỉ được gắn vào bài học khi bạn bấm Lưu.';

  @override
  String get teacherContentLivestreamNote =>
      'Nội dung livestream được tạo trong giáo trình. Liên kết lớp và lịch dạy được quản lý trong mục lớp học; không tự tạo một buổi học khi lưu nội dung này.';

  @override
  String get teacherContentFieldMandatory => 'Nội dung bắt buộc';

  @override
  String teacherCourseLessonCount(int count) {
    return '$count bài học';
  }

  @override
  String teacherCourseStudentCount(int count) {
    return '$count học viên';
  }

  @override
  String get teacherEnrollmentsTitle => 'Học viên khóa học';

  @override
  String get teacherEnrollmentsEmpty => 'Chưa có học viên đăng ký khóa này.';

  @override
  String teacherEnrollmentsSubtitle(String progress, String date) {
    return 'Tiến độ $progress%\nĐăng ký: $date';
  }

  @override
  String teacherEnrollmentsPageSummary(int page, int total) {
    return 'Trang $page · $total học viên';
  }

  @override
  String teacherLessonMinutes(String minutes) {
    return '$minutes phút';
  }

  @override
  String get teacherLessonPreview => 'Xem trước';

  @override
  String get teacherLessonOpenContent => 'Mở nội dung bài học';

  @override
  String get teacherCourseManage => 'Quản lý khóa học';

  @override
  String get teacherCourseInfoAndPrice => 'Thông tin và giá';

  @override
  String get teacherCourseInfoWritable =>
      'Tên khóa, mục tiêu, ảnh bìa và học phí';

  @override
  String get teacherCourseReadOnlyByStatus =>
      'Chỉ đọc theo trạng thái hiện tại của khóa';

  @override
  String get teacherCourseEnrolledTitle => 'Học viên đã đăng ký khóa';

  @override
  String get teacherCourseEnrolledSubtitle =>
      'Theo dõi học viên và tiến độ học tập';

  @override
  String get teacherCourseOutlineWritable =>
      'Xây dựng từng chương, bài học và học liệu cho khóa của bạn.';

  @override
  String get teacherCourseOutlineReadOnly =>
      'Xem các chương, bài học và nội dung hiện có.';

  @override
  String get teacherReviewTitle => 'Trạng thái xét duyệt';

  @override
  String teacherReviewRejectionReason(String reason) {
    return 'Lý do từ chối: $reason';
  }

  @override
  String get teacherReviewPendingHint =>
      'Khóa đang chờ duyệt. Rút yêu cầu nếu bạn cần chỉnh sửa.';

  @override
  String get teacherReviewArchivedHint => 'Khóa đã lưu trữ; nội dung chỉ đọc.';

  @override
  String get teacherReviewDraftHint =>
      'Hoàn thiện thông tin và giáo trình trước khi gửi duyệt. Khóa chỉ được xuất bản sau khi được duyệt.';

  @override
  String get teacherProcessing => 'Đang xử lý…';

  @override
  String get teacherReviewWithdraw => 'Rút yêu cầu duyệt';

  @override
  String get teacherReviewSubmit => 'Kiểm tra và gửi duyệt';

  @override
  String get teacherCourseContinueEditing => 'Tiếp tục soạn';

  @override
  String get teacherSessionOverdue => 'Quá giờ · Chưa bắt đầu';

  @override
  String get teacherSessionProjected => 'Dự kiến · chưa tạo buổi';

  @override
  String get teacherScheduleFilterTitle => 'Lọc theo lớp';

  @override
  String get teacherScheduleAllClasses => 'Tất cả lớp';

  @override
  String get teacherScheduleSelectedClass => 'Lớp đã chọn';

  @override
  String get teacherScheduleWeek => 'Tuần';

  @override
  String get teacherScheduleMonth => 'Tháng';

  @override
  String get teacherScheduleOptions => 'Tùy chọn lịch dạy';

  @override
  String get teacherScheduleReminders => 'Nhắc lịch';

  @override
  String get teacherScheduleReload => 'Tải lại';

  @override
  String get teacherSchedulePrevious => 'Kỳ trước';

  @override
  String get teacherScheduleNext => 'Kỳ sau';

  @override
  String get teacherScheduleToday => 'Hôm nay';

  @override
  String get teacherScheduleWeekdayMon => 'T2';

  @override
  String get teacherScheduleWeekdayTue => 'T3';

  @override
  String get teacherScheduleWeekdayWed => 'T4';

  @override
  String get teacherScheduleWeekdayThu => 'T5';

  @override
  String get teacherScheduleWeekdayFri => 'T6';

  @override
  String get teacherScheduleWeekdaySat => 'T7';

  @override
  String get teacherScheduleWeekdaySun => 'CN';

  @override
  String teacherScheduleSessionCount(int count) {
    return '$count buổi';
  }

  @override
  String teacherScheduleDaySummary(int count, String date) {
    return '$count buổi dạy · $date';
  }

  @override
  String get teacherScheduleEmptyDay =>
      'Không có buổi dạy phù hợp trong ngày này.';

  @override
  String get parentScheduleTitle => 'Lịch học của con';

  @override
  String get parentSessionShareMenu => 'Chia sẻ buổi học';

  @override
  String get parentSessionMessageTeacher => 'Nhắn tin giáo viên';

  @override
  String get parentSessionStatusEnded => 'Đã kết thúc';

  @override
  String get parentSessionStatusRescheduled => 'Đã đổi lịch';

  @override
  String get teacherScheduleCheckRange =>
      'Kiểm tra giờ kết thúc và khoảng ngày.';

  @override
  String get teacherScheduleReadOnly =>
      'Lớp chỉ đọc hoặc bạn không có quyền sửa lịch.';

  @override
  String get teacherScheduleUnsavedTitle => 'Lịch chưa lưu';

  @override
  String get teacherScheduleUnsavedMessage => 'Bỏ thay đổi và quay lại?';

  @override
  String get teacherScheduleKeepEditing => 'Tiếp tục chỉnh';

  @override
  String get teacherScheduleDiscard => 'Bỏ thay đổi';

  @override
  String get teacherScheduleGenerateTitle => 'Sinh buổi từ lịch lặp';

  @override
  String get teacherScheduleRecurringTitle => 'Lịch dạy định kỳ';

  @override
  String get teacherScheduleSessionInfoTitle => 'Thông tin buổi học';

  @override
  String get teacherScheduleWeekdayLabel => 'Ngày trong tuần';

  @override
  String get teacherScheduleSunday => 'Chủ nhật';

  @override
  String get teacherScheduleFromDate => 'Từ ngày';

  @override
  String get teacherScheduleSessionDate => 'Ngày học';

  @override
  String get teacherScheduleToDate => 'Đến ngày';

  @override
  String get teacherScheduleRequired => 'Bắt buộc chọn';

  @override
  String get teacherScheduleNoLimit => 'Không giới hạn';

  @override
  String get teacherScheduleStart => 'Bắt đầu';

  @override
  String get teacherScheduleEnd => 'Kết thúc';

  @override
  String get teacherScheduleRoom => 'Phòng học';

  @override
  String get teacherScheduleTopic => 'Chủ đề';

  @override
  String get teacherScheduleNotes => 'Ghi chú';

  @override
  String teacherScheduleSaveFailed(String error) {
    return 'Chưa lưu được. $error';
  }

  @override
  String get teacherScheduleGenerate => 'Sinh buổi học';

  @override
  String get teacherScheduleSave => 'Lưu lịch';

  @override
  String studentAllCoursesCount(int count) {
    return '$count khóa học';
  }

  @override
  String get studentAllCoursesSortRecent => 'Mới học gần đây';

  @override
  String get studentAllCoursesSortProgress => 'Tiến độ cao nhất';

  @override
  String get studentAllCoursesSortTitle => 'Tên A - Z';

  @override
  String get studentAllCoursesOverviewLabel => 'TIẾN TRÌNH HỌC TẬP TỔNG QUAN';

  @override
  String get studentAllCoursesStatTotal => 'Tổng số';

  @override
  String get studentAllCoursesSearchHint =>
      'Tìm kiếm theo tên khóa học hoặc giảng viên...';

  @override
  String studentAllCoursesFilterAll(int count) {
    return 'Tất cả ($count)';
  }

  @override
  String studentAllCoursesFilterInProgress(int count) {
    return 'Đang học ($count)';
  }

  @override
  String studentAllCoursesFilterCompleted(int count) {
    return 'Đã hoàn thành ($count)';
  }

  @override
  String get studentCoursesNoMatchTitle => 'Không tìm thấy khóa học phù hợp';

  @override
  String get studentAllCoursesNoMatchSubtitle =>
      'Hãy thử thay đổi từ khóa hoặc bộ lọc trạng thái.';

  @override
  String get studentAllCoursesEmptyTitle => 'Chưa có khóa học nào';

  @override
  String get studentAllCoursesEmptySubtitle =>
      'Bạn chưa đăng ký khóa học nào. Hãy khám phá thư viện khóa học để bắt đầu hành trình học tập!';

  @override
  String get studentExploreSortPopular => 'Phổ biến nhất';

  @override
  String get studentExploreSortNewest => 'Mới nhất';

  @override
  String get studentExploreSortRating => 'Đánh giá cao';

  @override
  String get studentExploreSortPriceLow => 'Giá: Thấp đến Cao';

  @override
  String get studentExploreSortPriceHigh => 'Giá: Cao đến Thấp';

  @override
  String get studentExplorePriceFree => '🎁 Miễn phí';

  @override
  String get studentExplorePricePaid => '💳 Có phí';

  @override
  String get studentExploreLoadError => 'Không thể tải danh sách khóa học';

  @override
  String get studentExploreSearchHint => 'Tìm khóa học, giảng viên, kỹ năng...';

  @override
  String get studentExploreFeaturedBadge => 'KHÓA HỌC NỔI BẬT';

  @override
  String studentLessonCount(int count) {
    return '$count bài học';
  }

  @override
  String get studentExploreNoMatchSubtitle =>
      'Thử tìm với từ khóa khác hoặc xóa bớt các bộ lọc hiện tại.';

  @override
  String get studentExploreResetFilters => 'Đặt lại bộ lọc';

  @override
  String get studentExploreLevelAll => 'Mọi trình độ';

  @override
  String studentLessonCountShort(int count) {
    return '$count bài';
  }

  @override
  String get teacherSessionCancelTitle => 'Hủy buổi học?';

  @override
  String get teacherSessionCancelReason => 'Lý do huỷ';

  @override
  String get teacherSessionCancel => 'Hủy buổi học';

  @override
  String get teacherSessionDetailTitle => 'Chi tiết buổi dạy';

  @override
  String get teacherSessionProjectedSchedule => 'Lịch dự kiến · chưa tạo buổi';

  @override
  String get teacherSessionContent => 'Nội dung buổi học';

  @override
  String teacherSessionRoom(String room) {
    return 'Phòng: $room';
  }

  @override
  String teacherSessionCancelledReason(String reason) {
    return 'Lý do hủy: $reason';
  }

  @override
  String get teacherSessionNoReason => 'Không có';

  @override
  String get teacherSessionArchived => 'Lớp đã lưu trữ, hiện chỉ được xem.';

  @override
  String get teacherSessionAttendance => 'Điểm danh';

  @override
  String get teacherSessionCreateForAttendance => 'Tạo buổi học để điểm danh';

  @override
  String get teacherSessionViewClass => 'Xem lớp và học viên';

  @override
  String get teacherSessionManage => 'Quản lý buổi học';

  @override
  String get teacherSessionEdit => 'Chỉnh sửa buổi học';

  @override
  String get teacherSessionUpdating => 'Đang cập nhật…';

  @override
  String get teacherSessionViewLiveRoom => 'Xem phòng dạy trực tuyến';

  @override
  String get teacherSessionClassLiveSessions => 'Các phiên trực tuyến của lớp';

  @override
  String teacherSessionUpdateFailed(String error) {
    return 'Chưa cập nhật được: $error';
  }

  @override
  String get teacherAttendancePresent => 'Có mặt';

  @override
  String get teacherAttendanceAbsent => 'Vắng';

  @override
  String get teacherAttendanceLate => 'Đi muộn';

  @override
  String get teacherAttendanceExcused => 'Có phép';

  @override
  String get teacherAttendanceSaved => 'Đã lưu điểm danh.';

  @override
  String get teacherAttendanceUnsavedTitle => 'Điểm danh chưa lưu';

  @override
  String get teacherAttendanceUnsavedMessage =>
      'Lưu điểm danh trước khi rời buổi học?';

  @override
  String get teacherAttendanceSaveAndBack => 'Lưu và quay lại';

  @override
  String get teacherAttendanceOverwriteTitle => 'Ghi đè điểm danh đã chọn?';

  @override
  String get teacherAttendanceOverwriteMessage =>
      'Các trạng thái đã đánh dấu sẽ chuyển thành Có mặt. Thay đổi chỉ được ghi nhận khi bạn bấm Lưu.';

  @override
  String get teacherAttendanceMarkAll => 'Đánh dấu tất cả';

  @override
  String teacherAttendanceNoteTitle(String name) {
    return 'Ghi chú · $name';
  }

  @override
  String get teacherAttendanceNoteLabel => 'Ghi chú điểm danh';

  @override
  String get teacherAttendanceApply => 'Áp dụng';

  @override
  String get teacherAttendanceSelectStatusFirst =>
      'Chọn trạng thái trước khi thêm ghi chú.';

  @override
  String teacherAttendanceSummary(int students, int marked) {
    return '$students học viên · $marked đã có trạng thái';
  }

  @override
  String get teacherAttendanceUnsavedSuffix => ' · Chưa lưu';

  @override
  String get teacherAttendanceSearch => 'Tìm học viên';

  @override
  String get teacherAttendanceMarkAllPresent => 'Đánh dấu tất cả có mặt';

  @override
  String teacherAttendanceSaveUncertain(String error) {
    return 'Chưa xác nhận lưu được. Bản sửa vẫn được giữ.\n$error';
  }

  @override
  String get teacherAttendanceNoStudents => 'Lớp chưa có học viên.';

  @override
  String get teacherStudentFallback => 'Học sinh';

  @override
  String get teacherAttendanceAddNote => 'Thêm ghi chú';

  @override
  String get teacherAttendanceNotMarked => 'Chưa điểm danh';

  @override
  String get teacherAttendanceSave => 'Lưu điểm danh';

  @override
  String get parentLearningTitle => 'Học tập của con';

  @override
  String parentLearningNewInsights(int count) {
    return '$count nhận xét mới tuần này';
  }

  @override
  String get parentLearningNoPendingHomework => 'Không có bài tập nào cần nộp';

  @override
  String parentLearningOverdueSoon(int count) {
    return '$count bài sắp quá hạn';
  }

  @override
  String get parentLearningNoCourseProgress => 'Chưa có tiến độ khóa học';

  @override
  String get parentLearningNoSuggestedTopic => 'Chưa có chuyên đề đề xuất mới';

  @override
  String get parentProgressTitle => 'Tiến độ học tập';

  @override
  String get parentProgressNoCourses => 'Chưa có khóa học nào';

  @override
  String parentProgressNoCoursesBody(String name) {
    return '$name hiện chưa đăng ký theo dõi khóa học nào.';
  }

  @override
  String get parentRecommendedSkillSubtitle =>
      'Dựa trên phân tích năng lực học tập';

  @override
  String get parentHomeworkNoOverdue => 'Không có bài tập nào quá hạn';

  @override
  String parentHomeworkAllClearBody(String name) {
    return '$name đang hoàn thành bài tập đúng hạn. Rất tuyệt vời!';
  }

  @override
  String parentClassQuizScore(String score) {
    return 'Điểm quiz: $score';
  }

  @override
  String get parentClassHasRecording => 'Có video xem lại';

  @override
  String get teacherContestStatusDraft => 'Bản nháp';

  @override
  String get teacherContestStatusPendingReview => 'Đang duyệt';

  @override
  String get teacherContestStatusPublished => 'Đã công bố';

  @override
  String get teacherContestStatusRejected => 'Cần chỉnh sửa';

  @override
  String get teacherContestStatusCancelled => 'Đã hủy';

  @override
  String get teacherAdvancedTitle => 'Công cụ giảng dạy';

  @override
  String get teacherAdvancedIntro =>
      'Chọn công cụ cho buổi dạy và nội dung của bạn.';

  @override
  String get teacherAdvancedIntroClass => 'Công cụ dành cho lớp đang xem.';

  @override
  String get teacherAdvancedTeachingSection => 'Dạy học và trao đổi';

  @override
  String get teacherAdvancedLiveTitle => 'Phòng học trực tuyến';

  @override
  String get teacherAdvancedLiveSubtitle => 'Lịch phát trực tiếp và phòng học';

  @override
  String get teacherAdvancedMessagesTitle => 'Tin nhắn';

  @override
  String get teacherAdvancedMessagesSubtitle => 'Trao đổi với học viên';

  @override
  String get teacherAdvancedDiscussionsTitle => 'Thảo luận & hỏi đáp';

  @override
  String get teacherAdvancedDiscussionsSubtitle =>
      'Câu hỏi và trao đổi học tập';

  @override
  String get teacherAdvancedMaterialsSection => 'Học liệu cá nhân';

  @override
  String get teacherAdvancedVideoTitle => 'Video bài giảng';

  @override
  String get teacherAdvancedVideoSubtitle =>
      'Tải video và tiếp tục phiên dang dở';

  @override
  String get teacherAdvancedContestsTitle => 'Cuộc thi của tôi';

  @override
  String get teacherAdvancedContestsSubtitle =>
      'Tạo cuộc thi từ bộ câu hỏi và gửi duyệt';

  @override
  String get teacherContestsCreate => 'Tạo cuộc thi';

  @override
  String get teacherContestsEmpty =>
      'Chưa có cuộc thi. Tạo từ một bộ câu hỏi của bạn.';

  @override
  String teacherContestsSubtitle(String status, int count) {
    return '$status · $count thí sinh';
  }

  @override
  String get teacherPrevious => 'Trước';

  @override
  String get teacherNext => 'Tiếp';

  @override
  String teacherPage(String page) {
    return 'Trang $page';
  }

  @override
  String get teacherMessagesNew => 'Tin nhắn mới';

  @override
  String get teacherMessagesEmptyTitle => 'Bắt đầu một cuộc trò chuyện';

  @override
  String get teacherMessagesEmptyMessage =>
      'Chọn học viên trong lớp hoặc khóa học để trao đổi bài học.';

  @override
  String get teacherMessagesChooseStudent => 'Chọn học viên';

  @override
  String get teacherMessagesConversation => 'Hội thoại';

  @override
  String get teacherMessagesNoMessages => 'Chưa có tin nhắn';

  @override
  String get teacherContestDeleteTitle => 'Xóa bản nháp?';

  @override
  String get teacherContestSubmitTitle => 'Gửi duyệt cuộc thi?';

  @override
  String get teacherContestDeleteMessage => 'Cuộc thi này sẽ bị xóa.';

  @override
  String get teacherContestSubmitMessage =>
      'Sau khi gửi, nội dung sẽ được khóa trong thời gian xét duyệt.';

  @override
  String get teacherContestDetailTitle => 'Chi tiết cuộc thi';

  @override
  String teacherContestQuestionsDuration(String questions, String minutes) {
    return '$questions câu · $minutes phút';
  }

  @override
  String teacherContestStart(String time) {
    return 'Bắt đầu: $time';
  }

  @override
  String teacherContestEnd(String time) {
    return 'Kết thúc: $time';
  }

  @override
  String teacherContestRejectReason(String reason) {
    return 'Lý do cần sửa: $reason';
  }

  @override
  String get teacherContestSubmit => 'Gửi duyệt';

  @override
  String get teacherContestDeleteDraft => 'Xóa bản nháp';

  @override
  String get teacherContestParticipants => 'Thí sinh';

  @override
  String get teacherContestNoParticipants => 'Chưa có thí sinh.';

  @override
  String get teacherContestNoScore => 'Chưa có điểm';

  @override
  String teacherContestScore(String score) {
    return '$score điểm';
  }

  @override
  String get teacherContestEditorTimeInvalid =>
      'Chọn bộ câu hỏi và khung thời gian đủ cho thời lượng làm bài.';

  @override
  String get teacherContestEditTitle => 'Sửa cuộc thi';

  @override
  String get teacherContestNameLabel => 'Tên cuộc thi';

  @override
  String get teacherMinTwoChars => 'Nhập ít nhất 2 ký tự';

  @override
  String get teacherContestDescriptionLabel => 'Giới thiệu';

  @override
  String get teacherContestQuizLabel => 'Bộ câu hỏi của bạn';

  @override
  String teacherContestQuizOption(String title, String count) {
    return '$title ($count câu)';
  }

  @override
  String get teacherContestDurationLabel => 'Thời lượng (phút)';

  @override
  String get teacherContestDurationRange => 'Từ 1 đến 600 phút';

  @override
  String get teacherContestCapacityLabel =>
      'Số thí sinh tối đa (0: không giới hạn)';

  @override
  String get teacherContestCapacityRange => 'Từ 0 đến 100.000';

  @override
  String get teacherContestPublic => 'Hiển thị công khai';

  @override
  String get teacherContestSaveDraft => 'Lưu bản nháp';

  @override
  String get studentQuizResultReviewLoadFailed =>
      'Không thể tải chi tiết bài làm';

  @override
  String get studentQuizResultReviewError => 'Đã có lỗi xảy ra khi tải bài làm';

  @override
  String get studentQuizResultShareSnack =>
      'Đã tạo bản chụp bảng điểm học thuật để chia sẻ!';

  @override
  String get studentQuizResultTitle => 'Kết quả bài kiểm tra';

  @override
  String get studentQuizResultShareTooltip => 'Khoe thành tích';

  @override
  String get studentQuizResultAnalysisLabel => 'PHÂN TÍCH CHI TIẾT BÀI LÀM';

  @override
  String get studentQuizResultRetake => 'Làm lại bài kiểm tra';

  @override
  String get studentQuizResultBackToLesson => 'Quay về bài học';

  @override
  String get studentQuizResultEmptyCorrect => 'Không có câu hỏi nào đúng';

  @override
  String get studentQuizResultEmptyWrong =>
      'Tuyệt vời! Bạn không làm sai câu nào cả 🎉';

  @override
  String get studentQuizResultEmptyAll =>
      'Không có câu hỏi nào trong danh sách';

  @override
  String get studentExerciseAllDone => 'Xuất sắc! Đã hoàn thành';

  @override
  String get studentExerciseProgress => 'Tiến độ làm bài tập';

  @override
  String studentExerciseListTitle(int count) {
    return 'Danh sách bài tập ($count)';
  }

  @override
  String get studentExercisePassHint => 'Tối thiểu 70% để đạt';

  @override
  String studentExerciseIndexLabel(String index) {
    return 'BÀI $index';
  }

  @override
  String get studentQuizNotAttempted => 'Chưa làm';

  @override
  String get studentCourseIntroTitle => 'Giới thiệu khóa học';

  @override
  String get studentCourseIntroFallback =>
      'Khóa học giúp bạn nắm vững kiến thức và kỹ năng cần thiết.';

  @override
  String get studentCourseStatLessons => 'Bài học';

  @override
  String get studentCourseStatLevel => 'Cấp độ';

  @override
  String get studentCourseStatCertificateYes => 'Có';

  @override
  String get studentCourseObjectivesTitle => 'Bạn sẽ học được';

  @override
  String get studentCourseContentTitle => 'Nội dung khóa học';

  @override
  String get studentCourseCompletedBadge => 'HOÀN THÀNH XUẤT SẮC';

  @override
  String get studentCourseCertificateTitle => 'Chứng chỉ hoàn thành khóa học';

  @override
  String get studentCourseCertificateDesc =>
      'Bạn đã hoàn thành trọn vẹn toàn bộ bài học và đủ điều kiện nhận chứng chỉ tốt nghiệp.';

  @override
  String studentCourseContentSummary(int lessons, int sections) {
    return '$sections buổi • $lessons bài học';
  }

  @override
  String get studentCourseCollapseAll => 'Thu gọn tất cả';

  @override
  String get studentCourseDone => 'Đã hoàn tất';

  @override
  String studentLessonsProgressShort(int done, int total) {
    return '$done/$total bài';
  }

  @override
  String studentCourseCategoryInstructor(String category, String instructor) {
    return '$category • $instructor';
  }

  @override
  String studentSectionTitle(int index, String title) {
    return 'Buổi $index: $title';
  }

  @override
  String studentSectionSummary(int lessons, int minutes) {
    return '$lessons bài • $minutes phút';
  }

  @override
  String studentLessonIndexedTitle(int index, String title) {
    return 'Bài $index. $title';
  }

  @override
  String studentLessonSubContents(int count) {
    return '$count bài học nhỏ';
  }

  @override
  String studentMinutes(int count) {
    return '$count phút';
  }

  @override
  String studentSessionNumber(int number) {
    return 'Buổi $number';
  }

  @override
  String get studentLessonItemCurrent => 'Đang học';

  @override
  String get studentQuizReviewCorrect => 'Chính xác';

  @override
  String get studentQuizReviewIncorrect => 'Chưa chính xác';

  @override
  String studentQuizQuestionIndex(int index) {
    return 'Câu $index';
  }

  @override
  String get studentQuizMultiSelectTag => 'Chọn nhiều';

  @override
  String get studentQuizMultiSelectNote =>
      '• Câu hỏi chọn nhiều hơn một đáp án';

  @override
  String get studentQuizReviewYouChoseCorrect => 'Bạn đã chọn đúng';

  @override
  String get studentQuizReviewCorrectNotChosen => 'Đáp án đúng (Chưa chọn)';

  @override
  String get studentQuizReviewCorrectAnswer => 'Đáp án đúng';

  @override
  String get studentQuizReviewYouChose => '(Bạn đã chọn)';

  @override
  String get studentQuizReviewExplanation => 'Giải thích kiến thức';

  @override
  String get studentQuizStampMastery => '★ CHỨNG NHẬN XUẤT SẮC ★';

  @override
  String get studentQuizStampPassed => '✓ ĐẠT YÊU CẦU CHUẨN';

  @override
  String get studentQuizStampNeedsWork => '⚑ CẦN BỔ SUNG KIẾN THỨC';

  @override
  String get studentQuizFeedbackPerfectTitle =>
      'Tuyệt đối 100%! Năng lực hoàn hảo';

  @override
  String get studentQuizFeedbackPerfectDesc =>
      'Bạn đã nắm trọn vẹn toàn bộ kiến thức chuyên sâu của học phần này.';

  @override
  String get studentQuizFeedbackExcellentTitle =>
      'Xuất sắc! Nắm rất vững kiến thức';

  @override
  String get studentQuizFeedbackExcellentDesc =>
      'Bạn thể hiện tư duy học thuật vượt trội và sẵn sàng cho bài tiếp theo.';

  @override
  String get studentQuizFeedbackPassedTitle => 'Chúc mừng bạn đã đạt! 👏';

  @override
  String get studentQuizFeedbackPassedDesc =>
      'Nền tảng kiến thức bài học được hoàn thành đạt chuẩn học vụ.';

  @override
  String get studentQuizFeedbackAlmostTitle => 'Cần cố gắng thêm một chút nữa!';

  @override
  String get studentQuizFeedbackAlmostDesc =>
      'Bạn chỉ còn thiếu một chút để đạt 70%. Hãy ôn lại câu sai và thử lại nhé.';

  @override
  String get studentQuizFeedbackFailedTitle => 'Chưa đạt yêu cầu học vụ';

  @override
  String get studentQuizFeedbackFailedDesc =>
      'Hãy dành ít phút xem lại bài giảng lý thuyết trước khi làm lại bài.';

  @override
  String studentQuizPassRate(int percent) {
    return 'Tỉ lệ đạt: $percent%';
  }

  @override
  String studentQuizBenchmarkLabel(int percent) {
    return 'Đạt yêu cầu (≥$percent%)';
  }

  @override
  String studentQuizBenchmarkAbove(int percent) {
    return '+$percent% vượt chuẩn';
  }

  @override
  String studentQuizBenchmarkBelow(int percent) {
    return '$percent% còn thiếu';
  }

  @override
  String get studentQuizNextUnlocked => 'BÀI HỌC KẾ TIẾP ĐÃ ĐƯỢC MỞ KHÓA';

  @override
  String get studentQuizNextUnlockedDesc =>
      'Sẵn sàng tiến tới bài học tiếp theo trong lộ trình';

  @override
  String get studentQuizNextLocked =>
      'BÀI HỌC KẾ TIẾP TẠM KHÓA (CẦN ĐẠT ≥ 70%)';

  @override
  String studentQuizNextLockedDesc(int count) {
    return 'Bạn còn $count lượt làm lại • Ôn lại bài giảng và thử lại để mở khóa';
  }

  @override
  String studentQuizProgressLabel(int answered, int total) {
    return 'TIẾN ĐỘ: $answered/$total CÂU';
  }

  @override
  String get studentQuizPaletteButton => 'Ma trận';

  @override
  String studentQuizPaletteTitle(int answered, int total) {
    return 'MA TRẬN CÂU HỎI ($answered/$total)';
  }

  @override
  String get studentQuizLegendCurrent => 'Đang làm';

  @override
  String get studentQuizLegendAnswered => 'Đã làm';

  @override
  String studentQuizLegendFlagged(int count) {
    return 'Đã ghim ($count)';
  }

  @override
  String studentQuizSubmitWithUnanswered(int count) {
    return 'Nộp bài (Còn $count câu chưa làm)';
  }

  @override
  String get studentQuizSubmitQuizNow => 'Nộp bài kiểm tra ngay';

  @override
  String get studentQuizOutOfAttempts => 'Đã hết lượt làm bài';

  @override
  String get studentQuizCannotLoad => 'Không thể tải bài kiểm tra';

  @override
  String get studentQuizAttemptLimitNote => 'Mỗi bài kiểm tra giới hạn 5 lượt';

  @override
  String get studentQuizFilterTotal => 'Tổng câu';

  @override
  String get studentQuizFilterCorrect => 'Câu đúng';

  @override
  String get studentQuizFilterWrong => 'Câu sai';

  @override
  String studentQuizQuestionOf(int current, int total) {
    return 'Câu $current / $total';
  }

  @override
  String get studentQuizMultiSelectBadge => 'Chọn nhiều đáp án';

  @override
  String get studentQuizFlagged => 'Đã ghim';

  @override
  String get studentQuizMarkReview => 'Xem lại';

  @override
  String get studentQuizMultiSelectHint =>
      'Có thể chọn nhiều hơn một đáp án đúng';

  @override
  String get studentQuizPaceDefault => '~20s/câu';

  @override
  String studentQuizPacePerQuestion(int seconds) {
    return '${seconds}s/câu';
  }

  @override
  String get studentQuizPaceOk => 'Nhịp độ ổn';

  @override
  String get studentQuizPaceFast => 'Tốc độ nhanh';

  @override
  String get studentQuizPaceStandard => 'Nhịp độ chuẩn';

  @override
  String get studentQuizPaceCareful => 'Cẩn trọng';

  @override
  String get studentQuizMetricTime => 'THỜI GIAN';

  @override
  String studentQuizMetricTimeLimit(int minutes) {
    return '${minutes}p tối đa';
  }

  @override
  String get studentQuizMetricSpeed => 'TỐC ĐỘ';

  @override
  String get studentQuizMetricAccuracy => 'CHÍNH XÁC';

  @override
  String studentQuizMetricCorrectPercent(int percent) {
    return 'Đúng $percent%';
  }

  @override
  String get studentQuizMetricReward => 'PHẦN THƯỞNG';

  @override
  String studentQuizMetricStreak(int days) {
    return '🔥 Chuỗi $days ngày';
  }

  @override
  String get studentQuizScoreLabel => 'Điểm số';

  @override
  String get studentCourseTabContent => 'Nội dung khóa học';

  @override
  String get teacherContactTitle => 'Nhắn tin cho học viên';

  @override
  String get teacherContactByClass => 'Theo lớp';

  @override
  String get teacherContactByCourse => 'Khóa học cá nhân';

  @override
  String get teacherContactClassLabel => 'Chọn lớp bạn đang dạy';

  @override
  String get teacherContactChooseClass => 'Chọn lớp để tìm học viên.';

  @override
  String get teacherContactEmpty => 'Chưa có học viên để liên hệ.';

  @override
  String get teacherConversationOffline =>
      'Chưa kết nối trực tiếp. Bạn có thể tải lại tin nhắn.';

  @override
  String get teacherConversationBlocked =>
      'Hội thoại đang bị chặn. Không thể gửi tin nhắn.';

  @override
  String get teacherConversationAttachment => '[Tệp đính kèm]';

  @override
  String get teacherConversationNewer => 'Mới hơn';

  @override
  String get teacherConversationOlder => 'Cũ hơn';

  @override
  String get teacherConversationHint => 'Viết tin nhắn…';

  @override
  String get teacherSend => 'Gửi';

  @override
  String parentInsightsStreakDays(int days) {
    return 'Chuỗi $days ngày';
  }

  @override
  String get parentChildNoName => 'Chưa có tên';

  @override
  String get parentChildLinkMore => 'Liên kết thêm hồ sơ con';

  @override
  String get parentChildrenEmptyTitle => 'Chưa có hồ sơ con nào';

  @override
  String get parentChildrenEmptyBody =>
      'Liên kết hồ sơ con để theo dõi tiến độ học tập';

  @override
  String get teacherDiscussionCreateTitle => 'Tạo thảo luận';

  @override
  String get teacherDiscussionTitleLabel => 'Tiêu đề';

  @override
  String get teacherDiscussionContentLabel => 'Nội dung';

  @override
  String get teacherDiscussionInvalid =>
      'Nhập tiêu đề ít nhất 3 ký tự và nội dung.';

  @override
  String get teacherDiscussionPosting => 'Đang đăng…';

  @override
  String get teacherDiscussionPost => 'Đăng';

  @override
  String get teacherDiscussionAsk => 'Đăng câu hỏi';

  @override
  String get teacherDiscussionEmptyTitle => 'Cùng trao đổi bài học';

  @override
  String get teacherDiscussionEmptyMessage =>
      'Đặt câu hỏi và chia sẻ cách học với cộng đồng.';

  @override
  String teacherDiscussionReplies(String author, int count) {
    return '$author · $count trả lời';
  }

  @override
  String get teacherDiscussionDetailTitle => 'Chi tiết thảo luận';

  @override
  String get teacherDiscussionRepliesSection => 'Trả lời';

  @override
  String get teacherDiscussionReplyLabel => 'Viết trả lời';

  @override
  String get teacherDiscussionSendReply => 'Gửi trả lời';

  @override
  String get teacherVideoTitle => 'Tải video bài giảng';

  @override
  String get teacherVideoIntro =>
      'Video thuộc khóa học cá nhân. Có thể tiếp tục phiên bị gián đoạn bằng đúng tệp gốc.';

  @override
  String get teacherVideoCourseLabel => 'Khóa học';

  @override
  String get teacherVideoPick => 'Chọn video';

  @override
  String teacherVideoProgress(String percent) {
    return '$percent% đã tải';
  }

  @override
  String get teacherVideoReady => 'Video đã sẵn sàng.';

  @override
  String get teacherVideoFailed =>
      'Xử lý video thất bại. Có thể yêu cầu xử lý lại.';

  @override
  String get teacherVideoProcessing =>
      'Video đã tải xong, máy chủ đang xử lý. Chỉ phát được khi xử lý hoàn tất.';

  @override
  String get teacherVideoCheckStatus => 'Kiểm tra xử lý';

  @override
  String get teacherVideoUseThis => 'Dùng video này';

  @override
  String get teacherVideoReprocess => 'Yêu cầu xử lý lại';

  @override
  String get teacherVideoResume => 'Tiếp tục tải';

  @override
  String get teacherVideoStart => 'Bắt đầu tải';

  @override
  String get teacherVideoPause => 'Tạm dừng';

  @override
  String get teacherVideoCancelSession => 'Hủy phiên tải';

  @override
  String get teacherVideoIncomplete => 'Phiên tải chưa hoàn tất';

  @override
  String get teacherVideoNoIncomplete => 'Không có phiên tải dang dở.';

  @override
  String get teacherLiveCreateTitle => 'Tạo phòng học';

  @override
  String get teacherLiveSessionNameLabel => 'Tên buổi học';

  @override
  String get teacherLiveClassLabel => 'Lớp học';

  @override
  String get teacherLiveCreateNote =>
      'Phòng được tạo ở trạng thái chờ. Chỉ bắt đầu khi bạn sẵn sàng.';

  @override
  String get teacherLiveCreateInvalid =>
      'Nhập tên ít nhất 3 ký tự và chọn lớp học.';

  @override
  String get teacherLiveCreating => 'Đang tạo…';

  @override
  String get teacherLiveCreateRoom => 'Tạo phòng';

  @override
  String get teacherLiveEmptyTitle => 'Chưa có buổi trực tuyến trong trang này';

  @override
  String get teacherLiveEmptyMessage =>
      'Tạo phòng cho lớp của bạn hoặc xem các trang còn lại.';

  @override
  String get teacherLiveStatusLive => 'Đang diễn ra';

  @override
  String get teacherLiveStatusEnded => 'Đã kết thúc';

  @override
  String get teacherLiveStatusOverdue => 'Chưa bắt đầu · Đã quá giờ';

  @override
  String get teacherLiveStatusScheduled => 'Chưa bắt đầu';

  @override
  String get teacherLiveStatusUpdating => 'Đang cập nhật trạng thái';

  @override
  String get teacherLiveEndTitle => 'Kết thúc buổi học?';

  @override
  String get teacherLiveDeleteTitle => 'Xóa phòng học?';

  @override
  String get teacherLiveEndMessage => 'Tất cả người tham gia sẽ rời phòng.';

  @override
  String get teacherLiveDeleteMessage => 'Phòng học chưa bắt đầu sẽ bị xóa.';

  @override
  String get teacherLiveJoinMissing => 'Chưa nhận được thông tin phòng học.';

  @override
  String get teacherLiveSessionTitle => 'Buổi học trực tuyến';

  @override
  String teacherLiveScheduledAt(String time) {
    return 'Lịch hẹn: $time';
  }

  @override
  String get teacherLiveJoin => 'Vào phòng học';

  @override
  String get teacherLiveStart => 'Bắt đầu buổi học';

  @override
  String get teacherLiveDeleteUnstarted => 'Xóa phòng chưa bắt đầu';

  @override
  String get teacherLiveEnd => 'Kết thúc buổi học';

  @override
  String get teacherLiveEnded => 'Buổi học đã kết thúc.';

  @override
  String teacherLiveDeviceFailed(String error) {
    return 'Không bật được thiết bị. Kiểm tra quyền camera/micro. $error';
  }

  @override
  String get teacherLiveRoomTitle => 'Phòng học';

  @override
  String get teacherLiveTabVideo => 'Video';

  @override
  String get teacherLiveTabChat => 'Trò chuyện';

  @override
  String get teacherLiveTabWhiteboard => 'Bảng trắng';

  @override
  String get teacherLiveReconnectingKeepOpen =>
      'Đang kết nối lại. Vui lòng giữ màn hình mở.';

  @override
  String get teacherLiveConnecting => 'Đang kết nối…';

  @override
  String get teacherLiveMediaOffNote =>
      'Camera và micro mặc định tắt. Bật sau khi vào phòng.';

  @override
  String get teacherLiveReconnecting => 'Đang kết nối lại…';

  @override
  String get teacherLiveConnect => 'Kết nối phòng học';

  @override
  String get teacherLiveNoVideo => 'Chưa có hình ảnh. Bật camera để bắt đầu.';

  @override
  String get teacherLiveMicOff => 'Tắt micro';

  @override
  String get teacherLiveMicOn => 'Bật micro';

  @override
  String get teacherLiveCameraOff => 'Tắt camera';

  @override
  String get teacherLiveCameraOn => 'Bật camera';

  @override
  String get teacherLiveMembers => 'Thành viên';

  @override
  String get teacherLiveLeave => 'Rời phòng';

  @override
  String get teacherLiveKickConfirm => 'Mời người này rời phòng?';

  @override
  String get teacherLiveMuteConfirm => 'Tắt micro người này?';

  @override
  String get teacherLiveParticipantsTitle => 'Người tham gia';

  @override
  String get teacherLiveKick => 'Mời rời phòng';

  @override
  String get teacherLiveChatEmpty => 'Chưa có tin nhắn trong buổi học.';

  @override
  String get teacherLiveUnpin => 'Bỏ ghim';

  @override
  String get teacherLivePin => 'Ghim';

  @override
  String get teacherLiveDeleteMessage2 => 'Xóa tin nhắn';

  @override
  String get teacherLiveChatHint => 'Nhắn trong lớp…';

  @override
  String get teacherBoardConflict =>
      'Bảng đã có thay đổi từ người khác. Tải lại trước khi vẽ tiếp.';

  @override
  String get teacherBoardLocked => 'Đã khóa quyền vẽ của học viên.';

  @override
  String get teacherBoardUnlocked => 'Đã mở quyền vẽ của học viên.';

  @override
  String get teacherBoardSave => 'Lưu bảng';

  @override
  String get teacherBoardLock => 'Khóa học viên vẽ';

  @override
  String get teacherBoardUnlock => 'Mở quyền vẽ';

  @override
  String get teacherBoardUnsaved => 'Có nét vẽ chưa lưu.';

  @override
  String get teacherBoardNote =>
      'Nét vẽ tay được hiển thị trong ứng dụng. Các loại nội dung khác được giữ khi lưu.';

  @override
  String get parentLoadErrorTimeout =>
      'Kết nối quá thời gian. Vui lòng kiểm tra lại mạng và thử lại.';

  @override
  String get parentLoadErrorGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get parentLoadErrorNetwork =>
      'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.';

  @override
  String get parentLoadErrorUnauthorized =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get parentLoadErrorHomeUnknown => 'Không thể tải dữ liệu lúc này.';

  @override
  String get parentLoadErrorScheduleUnknown =>
      'Không thể tải lịch học. Vui lòng bấm \"Thử lại\".';

  @override
  String parentManageChildrenError(String error) {
    return 'Lỗi: $error';
  }

  @override
  String studentNotifMinutesAgo(int count) {
    return '$count phút';
  }

  @override
  String studentNotifHoursAgo(int count) {
    return '$count giờ';
  }

  @override
  String studentNotifDaysAgo(int count) {
    return '$count ngày';
  }

  @override
  String get studentNotifMarkAllRead => 'Đọc tất cả';

  @override
  String get studentNotifEarlier => 'Trước đó';

  @override
  String get studentNotifEmptyTitle => 'Không có thông báo';

  @override
  String get studentNotifEmptySubtitle =>
      'Bạn sẽ nhận được thông báo khi có cập nhật mới về khóa học, bài tập hoặc sự kiện.';

  @override
  String get studentNotifLoadError => 'Không thể tải thông báo';

  @override
  String get studentFamilyTitle => 'Liên kết gia đình';

  @override
  String get studentFamilyRequestsTitle => 'Yêu cầu liên kết';

  @override
  String get studentFamilyLinkedParentsTitle => 'Phụ huynh đã liên kết';

  @override
  String get studentFamilyNoLinkedParents =>
      'Chưa có phụ huynh nào liên kết với bạn.';

  @override
  String get studentFamilyEmptyTitle => 'Chưa có liên kết';

  @override
  String get studentFamilyEmptySubtitle =>
      'Phụ huynh có thể gửi yêu cầu liên kết từ ứng dụng của họ để theo dõi tiến độ học tập của bạn.';

  @override
  String get studentFamilyUnlinkConfirmTitle => 'Hủy liên kết?';

  @override
  String studentFamilyUnlinkConfirmMessage(String name) {
    return 'Bạn có chắc muốn hủy liên kết với $name? Phụ huynh sẽ không thể theo dõi tiến độ học tập của bạn nữa.';
  }

  @override
  String get studentSearchTrendingTitle => 'Xu hướng tìm kiếm';

  @override
  String get studentTopBarMenuTooltip => 'Menu';

  @override
  String get studentAchievementFilterLabel => 'Bộ lọc';

  @override
  String studentExerciseTimeLimitShort(int minutes) {
    return '${minutes}p';
  }

  @override
  String studentExercisePointsShort(int points) {
    return '$pointsđ';
  }

  @override
  String parentScheduleTopicFallback(String subject) {
    return 'Chuyên đề: $subject';
  }

  @override
  String get teacherScheduleMonday => 'Thứ 2';

  @override
  String get teacherScheduleTuesday => 'Thứ 3';

  @override
  String get teacherScheduleWednesday => 'Thứ 4';

  @override
  String get teacherScheduleThursday => 'Thứ 5';

  @override
  String get teacherScheduleFriday => 'Thứ 6';

  @override
  String get teacherScheduleSaturday => 'Thứ 7';

  @override
  String get studentPublicProfileWeeklyMinutes => 'Phút học 7 ngày';

  @override
  String studentPublicProfileWeeklyMinutesTotal(int minutes) {
    return 'Tổng $minutes phút';
  }

  @override
  String studentPublicProfileWeeklyMinutesBar(String day, int minutes) {
    return '$day: $minutes phút';
  }

  @override
  String get studentPublicProfileToday => 'Hôm nay';

  @override
  String studentPublicProfileLevelValue(int level, int progress) {
    return '$level ($progress%)';
  }

  @override
  String studentContestLeaderboardOpenProfile(String name) {
    return 'Xem hồ sơ của $name';
  }

  @override
  String get studentMsgAttach => 'Đính kèm';

  @override
  String get studentMsgAttachImage => 'Ảnh';

  @override
  String get studentMsgAttachFile => 'Tệp';

  @override
  String studentMsgAttachRemove(String name) {
    return 'Bỏ tệp $name';
  }

  @override
  String get studentMsgAttachUploading => 'Đang tải lên…';

  @override
  String get studentMsgAttachTooLarge => 'Tệp vượt quá 4 MB.';

  @override
  String get studentMsgAttachTypeNotAllowed =>
      'Loại tệp không được hỗ trợ. Chỉ gửi được ảnh, PDF, Word, Excel, PowerPoint, ZIP hoặc TXT.';

  @override
  String get studentMsgAttachUnreadable => 'Không đọc được tệp đã chọn.';

  @override
  String get studentMsgAttachGone =>
      'Tệp đính kèm không còn. Vui lòng chọn lại.';

  @override
  String get studentMsgAttachUsed => 'Tệp này đã được gửi. Vui lòng chọn lại.';

  @override
  String get studentMsgAttachTooMany => 'Mỗi tin nhắn gửi tối đa 10 tệp.';

  @override
  String get studentMsgAttachUnavailable =>
      'Tạm thời chưa gửi được tệp đính kèm.';

  @override
  String get studentMsgAttachOpenFailed =>
      'Không mở được tệp. Vui lòng thử lại.';

  @override
  String get studentMsgPreviewImage => '[Ảnh]';

  @override
  String get studentMsgPreviewFile => '[Tệp]';

  @override
  String get studentLiveErrorCancelled => 'Buổi học này đã bị huỷ.';

  @override
  String get studentQuizLockedByContest =>
      'Bài kiểm tra này đang được dùng cho một cuộc thi. Hãy làm bài trong mục Cuộc thi.';

  @override
  String get courseDeliverySelfPaced => 'Tự học';

  @override
  String get courseDeliveryCohort => 'Học theo lớp';

  @override
  String get courseNoOpenClassHeadline => 'Chưa mở lớp';

  @override
  String get courseNoOpenClassSubtitle =>
      'Khoá học theo lớp hiện chưa có lớp còn chỗ.';

  @override
  String get courseEnrollNoOpenClass =>
      'Khoá học chưa mở lớp. Hãy bật \"Nhận thông báo khai giảng\" để được báo khi có lớp.';

  @override
  String get courseIntakeNotifyTitle => 'Nhận thông báo khai giảng';

  @override
  String get courseIntakeSubscribed =>
      'Bạn sẽ được thông báo khi khoá học mở lớp';

  @override
  String get courseIntakeUnsubscribed => 'Đã tắt thông báo khai giảng';

  @override
  String get courseIntakeHasOpenClass =>
      'Khoá học đã mở lớp, bạn có thể đăng ký ngay';

  @override
  String get courseIntakeAlreadyEnrolled => 'Bạn đã ghi danh khoá học này';

  @override
  String get courseIntakeNotCohort => 'Khoá học này không học theo lớp';

  @override
  String get courseIntakeCourseUnavailable => 'Khoá học không còn khả dụng';

  @override
  String get courseIntakeUpdateFailed =>
      'Không cập nhật được thông báo khai giảng, vui lòng thử lại';

  @override
  String get courseIntakeLoadFailed =>
      'Không tải được trạng thái thông báo khai giảng';

  @override
  String get certificatePdfPreparing =>
      'File PDF chứng chỉ đang được chuẩn bị, vui lòng thử lại sau ít phút';

  @override
  String get certificatePdfLoadFailed =>
      'Không lấy được file chứng chỉ, vui lòng thử lại';

  @override
  String get studentGroupCancelRequest => 'Huỷ yêu cầu';

  @override
  String get studentGroupCancelRequestTitle => 'Huỷ yêu cầu tham gia?';

  @override
  String studentGroupCancelRequestMessage(String name) {
    return 'Yêu cầu tham gia nhóm \"$name\" sẽ được rút lại. Bạn có thể gửi lại sau.';
  }

  @override
  String get studentGroupRequestCancelledToast => 'Đã huỷ yêu cầu tham gia';

  @override
  String get studentGroupErrorRequestNotFound =>
      'Yêu cầu tham gia không còn tồn tại.';

  @override
  String get studentGroupErrorMemberNotBanned => 'Người này hiện không bị cấm.';

  @override
  String get studentReviewOwnCourse =>
      'Bạn không thể đánh giá khoá học của chính mình.';

  @override
  String get studentReviewNeedEnrollment =>
      'Bạn cần ghi danh khoá học này mới đánh giá được.';

  @override
  String get studentSearchLoadMore => 'Xem thêm kết quả';

  @override
  String get studentSearchKeywordInvalid =>
      'Từ khoá phải dài từ 1 đến 100 ký tự.';

  @override
  String get studentSearchPartialFailed => 'Không tải được một phần kết quả.';

  @override
  String studentSearchInCourse(String course) {
    return 'Thuộc $course';
  }

  @override
  String get studentInstructorReviewsEmpty =>
      'Giảng viên chưa có đánh giá nào.';

  @override
  String get studentInstructorReviewsLoadFailed => 'Không tải được đánh giá.';

  @override
  String get studentInstructorReviewsLoadMore => 'Xem thêm đánh giá';

  @override
  String studentInstructorReviewCourse(String course) {
    return 'Khoá học: $course';
  }

  @override
  String get studentDiscussionYouUpvoted => 'Bạn đã đánh dấu hữu ích';

  @override
  String get studentDiscussionYouDownvoted => 'Bạn đã đánh dấu không hữu ích';

  @override
  String get studentExploreNoRating => 'Chưa có đánh giá';

  @override
  String studentSearchSeeAllLessons(int count) {
    return 'Xem tất cả $count bài học';
  }

  @override
  String studentSearchSeeAllQuizzes(int count) {
    return 'Xem tất cả $count bài trắc nghiệm';
  }

  @override
  String studentSearchQuizInLesson(String course) {
    return 'Mở bài học chứa quiz · $course';
  }

  @override
  String get settingsNotifCourseUpdates => 'Cập nhật khoá học và bài mới';

  @override
  String get settingsNotifQuizReminders => 'Nhắc làm bài kiểm tra';

  @override
  String get settingsNotifPromotions => 'Khuyến mãi';

  @override
  String get settingsNotifAchievements => 'Thành tích, chứng chỉ và điểm';

  @override
  String get settingsNotifStreakReminders => 'Nhắc giữ chuỗi ngày học';

  @override
  String get settingsNotifNote =>
      'Tắt một mục thì app không báo ngay khi có thông báo loại đó, nhưng thông báo vẫn có trong danh sách thông báo. Thông báo về tài khoản, giao dịch, bảo mật và nhắc lịch luôn được gửi.';

  @override
  String get settingsNotifSaveFailed =>
      'Không lưu được cài đặt thông báo, đã khôi phục giá trị cũ.';

  @override
  String settingsNotifLoadFailed(String reason) {
    return 'Không tải được cài đặt thông báo. $reason';
  }

  @override
  String get studentLiveRecordingsTitle => 'Xem lại buổi học';

  @override
  String get studentLiveRecordingsEmpty => 'Chưa có bản ghi';

  @override
  String get studentLiveRecordingsLoadFailed => 'Không tải được bản ghi.';

  @override
  String get studentLiveRecordingProcessing => 'Đang xử lý bản ghi';

  @override
  String get studentLiveRecordingFailed => 'Bản ghi bị lỗi';

  @override
  String get studentLiveRecordingUnavailable =>
      'Bản ghi này hiện không phát được.';

  @override
  String studentLiveRecordingItem(String time) {
    return 'Bản ghi $time';
  }

  @override
  String get splashTagline => 'Nâng tầm giáo dục';

  @override
  String get onboardingAiEngine => 'AI Engine';

  @override
  String get onboardingAiEngineActive => 'Đang chạy';

  @override
  String get onboardingMentorsLabel => 'Giảng viên tận tâm';

  @override
  String get onboardingLearnersLabel => 'Người học tích cực';

  @override
  String get authSelectRoleListSubtitle =>
      'Bạn sẽ dùng ForteX với vai trò nào?';

  @override
  String get drawerGroupStudy => 'Học tập';

  @override
  String get drawerGroupCommunity => 'Cộng đồng';

  @override
  String get drawerGroupCompete => 'Thi đua';

  @override
  String get drawerGroupWallet => 'Ví';

  @override
  String get drawerGroupOther => 'Khác';

  @override
  String studentHeaderNotificationsUnread(int count) {
    return 'Thông báo, $count chưa đọc';
  }

  @override
  String get studentLearningStatInProgress => 'đang học';

  @override
  String get studentLearningStatCompleted => 'hoàn thành';

  @override
  String get studentLearningStatLessonsDone => 'bài đã học';

  @override
  String get studentLearningShortcutExplore => 'Khám phá';

  @override
  String get studentLearningShortcutSearch => 'Tìm khoá học';

  @override
  String get studentAllCoursesStatAvgProgress => 'Tiến độ TB';

  @override
  String get studentBookmarkSwipeHint => 'Vuốt sang trái để bỏ lưu';

  @override
  String studentHomeGreetingTitle(String name) {
    return '$name ơi, học tiếp nhé!';
  }

  @override
  String studentHomeNextSessionEyebrow(String time) {
    return 'Buổi học kế tiếp · $time';
  }

  @override
  String get studentHomeSessionDetails => 'Xem chi tiết buổi học';

  @override
  String get studentHomeDueSoonTitle => 'Sắp đến hạn';

  @override
  String get studentGradesViewClass => 'Xem lớp';

  @override
  String get studentScheduleStripMonth => 'Tháng';

  @override
  String get studentScheduleStripEventDays => 'ngày có lịch học';

  @override
  String get studentScheduleStripDayActivities => 'hoạt động trong ngày';

  @override
  String studentPortfolioHideSection(String section) {
    return 'Ẩn mục $section';
  }

  @override
  String studentPortfolioShowSection(String section) {
    return 'Hiện mục $section';
  }

  @override
  String studentPortfolioRemoveItem(String name) {
    return 'Xoá $name';
  }

  @override
  String get studentGroupRoleLabel => 'Vai trò';

  @override
  String get studentAchievementCompeteWalletTitle => 'Thi đua & Ví';

  @override
  String get studentAchievementShortcutCoins => 'Xu';

  @override
  String get studentAchievementShortcutVouchers => 'Voucher';

  @override
  String get studentLeaderboardRankShort => 'Hạng';

  @override
  String get accountCommunityFriendsHint => 'Bạn bè và lời mời kết bạn';

  @override
  String get accountCommunityGroupsHint => 'Nhóm học cùng bạn bè';

  @override
  String get accountCommunityForumHint => 'Hỏi đáp, thảo luận';

  @override
  String get accountCommunityCertHint => 'Kiểm tra mã chứng chỉ';

  @override
  String get studentCourseBuyOnWeb => 'Mua trên web';

  @override
  String get studentAttendanceByClass => 'Theo lớp';

  @override
  String get studentAttendanceRecent => 'Các buổi gần đây';

  @override
  String studentAttendanceClassCount(int count) {
    return '$count buổi';
  }

  @override
  String get studentGradesLatest => 'Mới nhất';

  @override
  String get studentViewPublicProfile => 'Xem hồ sơ công khai';

  @override
  String get studentViewPublicProfileHint => 'Xem người khác thấy gì về bạn';

  @override
  String studentPublicProfileStatLevel(int level) {
    return 'Cấp $level';
  }

  @override
  String studentPublicProfileStatPoints(String points) {
    return '$points điểm';
  }

  @override
  String studentPublicProfileStatStreak(int days) {
    return '$days ngày liên tiếp';
  }

  @override
  String studentPublicProfileStatCourses(int count) {
    return '$count khoá học';
  }

  @override
  String studentPublicProfileLevelNext(int progress, int next) {
    return '$progress% tới cấp $next';
  }

  @override
  String get studentPublicProfileTabAchievements => 'Thành tích';

  @override
  String get studentPublicProfileTabCourses => 'Khoá học';

  @override
  String get studentPublicProfileTabActivity => 'Hoạt động';

  @override
  String get studentPublicProfileDailyActivity => 'Hoạt động theo ngày';

  @override
  String get parentNavAccount => 'Tài khoản';

  @override
  String get parentChildBarHint => 'Đổi con đang xem';

  @override
  String get parentChildPickerTitle => 'Đang xem';

  @override
  String parentChildAll(int count) {
    return 'Cả $count con';
  }

  @override
  String get parentChildAllHomeOnly => 'Chỉ ở Trang chủ';

  @override
  String get parentDrawerGroupTrack => 'Theo dõi con';

  @override
  String get parentDrawerGroupContact => 'Liên lạc';

  @override
  String get parentDrawerGroupTuition => 'Học phí';

  @override
  String get parentDrawerAttendance => 'Chuyên cần';

  @override
  String get parentDrawerAbsence => 'Xin phép nghỉ';

  @override
  String get parentDrawerInsights => 'Phân tích & nhận xét';

  @override
  String get parentDrawerTeachers => 'Giáo viên của con';

  @override
  String get parentDrawerOrders => 'Đơn & học phí';

  @override
  String get parentDrawerPaymentHistory => 'Lịch sử giao dịch';

  @override
  String get settingsLinkChildren => 'Liên kết con';

  @override
  String get parentPaySectionPending => 'Chờ thanh toán';

  @override
  String get parentPaySectionRecent => 'Đơn gần đây';

  @override
  String get parentPayHistory => 'Lịch sử';

  @override
  String get parentPayFilterPending => 'Chờ';

  @override
  String parentPayCreatedBy(String name, String date) {
    return '$name tạo · $date';
  }

  @override
  String parentPayOrderedByChild(String date) {
    return 'Con đặt · $date';
  }

  @override
  String get parentPaySegmentPending => 'Chờ trả';

  @override
  String get parentPaySegmentDone => 'Đã xong';

  @override
  String get parentPayOnBehalf => 'Thanh toán hộ';

  @override
  String get parentPayHoldToday => 'Giữ chỗ hôm nay';

  @override
  String parentPayHoldUntil(String time) {
    return 'Giữ chỗ đến $time';
  }

  @override
  String get parentPayReconciling => 'Đang đối soát';

  @override
  String get parentPayEmptyTitle => 'Chưa có đơn';

  @override
  String get parentPayEmptyText => 'Đơn con tạo sẽ hiện ở đây.';

  @override
  String get parentPayDeniedTitle => 'Chưa có quyền xem';

  @override
  String get parentPayDeniedText => 'Nhờ con bật quyền Học phí.';

  @override
  String parentPayDeniedChild(String name) {
    return '$name chưa bật quyền Học phí.';
  }

  @override
  String get parentPayDemoLabel => 'Dữ liệu mẫu';

  @override
  String get parentPayCourses => 'Khoá học';

  @override
  String get parentPayTransferNote => 'Đã chuyển thì đừng chuyển lại.';

  @override
  String get parentPayLateNote => 'Đã nhận tiền sau hạn, sẽ hoàn lại.';

  @override
  String parentPayAmountButton(String amount) {
    return 'Thanh toán hộ $amount';
  }

  @override
  String get parentPayReopenQr => 'Mở lại mã QR';

  @override
  String get parentPayDownloadReceipt => 'Tải biên lai';

  @override
  String get parentPayReceiptNotAvailable =>
      'Đơn chưa thanh toán xong nên chưa có biên lai.';

  @override
  String get parentPayReceiptFailed => 'Không tải được biên lai.';

  @override
  String get parentPayQrTitle => 'Thanh toán';

  @override
  String parentPayQrExpiresIn(String time) {
    return 'Hết hạn sau $time';
  }

  @override
  String get parentPayQrScanHint => 'Quét bằng app ngân hàng';

  @override
  String get parentPayQrNoQr => 'Chuyển khoản theo thông tin bên dưới.';

  @override
  String get parentPayQrSemantics => 'Mã VietQR';

  @override
  String get parentPayQrWaiting => 'Chuyển xong thì bấm nút bên dưới.';

  @override
  String get parentPayQrChecking => 'Đang kiểm tra…';

  @override
  String parentPayQrNotFound(int seconds) {
    return 'Chưa thấy giao dịch. App sẽ kiểm tra lại sau $seconds giây.';
  }

  @override
  String get parentPayQrExhausted =>
      'Chưa thấy giao dịch. Hệ thống vẫn tiếp tục đối soát.';

  @override
  String get parentPayQrAccount => 'Số TK';

  @override
  String get parentPayQrAmount => 'Số tiền';

  @override
  String get parentPayQrContent => 'Nội dung';

  @override
  String parentPayQrCopy(String label) {
    return 'Sao chép $label';
  }

  @override
  String parentPayQrCopied(String label) {
    return 'Đã sao chép $label';
  }

  @override
  String get parentPayQrConfirm => 'Tôi đã chuyển khoản';

  @override
  String get parentPayQrRecheck => 'Kiểm tra lại';

  @override
  String get parentPayQrCreateFailed => 'Không tạo được mã thanh toán';

  @override
  String get parentPayQrNotPayable => 'Đơn không còn thanh toán được.';

  @override
  String get parentPayResultSuccessText => 'Khoá học đã vào tài khoản của con.';

  @override
  String get parentPayResultOrderCode => 'Mã đơn';

  @override
  String get parentPayBackToTuition => 'Về Học phí';

  @override
  String get parentPayResultExpiredTitle => 'Mã QR đã hết hạn';

  @override
  String get parentPayViewOrder => 'Xem đơn';

  @override
  String get parentPayResultErrorTitle => 'Chưa kiểm tra được';

  @override
  String get parentPayResultErrorText =>
      'Tiền đã chuyển không mất. Thử lại sau ít phút.';

  @override
  String get parentPayHistoryTitle => 'Lịch sử giao dịch';

  @override
  String get parentPayHistoryEmpty => 'Chưa có giao dịch';

  @override
  String parentPayMonth(int month) {
    return 'Tháng $month';
  }

  @override
  String parentPayMonthShort(int month) {
    return 'Th$month';
  }

  @override
  String get parentPayRefundedSuffix => 'đã hoàn tiền';

  @override
  String get parentPayHeroPaidYear => 'Đã trả năm nay';

  @override
  String get parentPayHeroPendingCount => 'Đơn chờ';

  @override
  String parentPayAmountThousands(String value) {
    return '${value}k';
  }

  @override
  String parentPayAmountMillions(String value) {
    return '${value}tr';
  }

  @override
  String parentPayAmountBillions(String value) {
    return '$value tỷ';
  }

  @override
  String get parentHomeTodoTitle => 'Cần xử lý';

  @override
  String get parentHomeTodayTitle => 'Hôm nay';

  @override
  String get parentHomeTodayEmpty => 'Hôm nay không có buổi học';

  @override
  String get parentHomeViewSchedule => 'Xem lịch';

  @override
  String get parentHomeWeekTitle => 'Tuần này';

  @override
  String get parentHomeViewInsights => 'Phân tích';

  @override
  String get parentHomeAvgScoreLabel => 'điểm TB';

  @override
  String get parentHomeGradedClassesLabel => 'lớp có điểm';

  @override
  String get parentHomeLoadFailedTitle => 'Không tải được';

  @override
  String get parentHomeNoChildTitle => 'Chưa liên kết con';

  @override
  String get parentHomeNoChildBody => 'Liên kết để theo dõi việc học của con.';

  @override
  String get parentHomeNoChildAction => 'Liên kết con';

  @override
  String get parentInsightsTabReport => 'Nhận xét';

  @override
  String get parentInsightsTabWeekly => 'Theo tuần';

  @override
  String get parentInsightsTabScores => 'Điểm số';

  @override
  String get parentInsightsTabTime => 'Thời gian';

  @override
  String get parentInsightsCriteria => 'Tiêu chí';

  @override
  String get parentInsightsSummary => 'Nhận xét chung';

  @override
  String get parentInsightsSeries => 'Diễn biến trong kỳ';

  @override
  String get parentInsightsNotes => 'Ghi chú';

  @override
  String get parentInsightsByBucket => 'Chi tiết theo mốc';

  @override
  String get parentAccountChildrenTitle => 'Con của bạn';

  @override
  String parentAccountLinkedChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con đã liên kết',
      zero: 'Chưa liên kết con',
    );
    return '$_temp0';
  }

  @override
  String get parentHomeLatestComment => 'Nhận xét mới';

  @override
  String get parentAccountManage => 'Quản lý';

  @override
  String get parentChildrenLinkedTitle => 'Đã liên kết';

  @override
  String get parentChildrenPendingTitle => 'Đang chờ';

  @override
  String get parentLinkEmailHelper => 'Con cần xác nhận trong app.';

  @override
  String get parentTeacherMessageShort => 'Nhắn';

  @override
  String get parentLearnSectionClasses => 'Lớp đang học';

  @override
  String get parentLearnSectionHomework => 'Bài tập';

  @override
  String get parentLearnSectionCourses => 'Khoá trực tuyến';

  @override
  String get parentLearnSectionInsights => 'Phân tích';

  @override
  String get parentLearnSectionSuggestions => 'Gợi ý';

  @override
  String get parentLearnSeeMore => 'Xem thêm';

  @override
  String get parentLearnViewSuggested => 'Xem khoá gợi ý';

  @override
  String get parentLearnTabReport => 'Nhận xét';

  @override
  String get parentLearnTabWeekly => 'Theo tuần';

  @override
  String get parentLearnTabScores => 'Điểm số';

  @override
  String get parentLearnTabTime => 'Thời gian';

  @override
  String parentLearnHomeworkToSubmit(int count) {
    return '$count cần nộp';
  }

  @override
  String parentLearnHomeworkOverdue(int count) {
    return '$count quá hạn';
  }

  @override
  String parentLearnHomeworkNotSubmitted(int count) {
    return '$count chưa nộp';
  }

  @override
  String parentLearnHomeworkAwaitingReview(int count) {
    return '$count chờ chấm';
  }

  @override
  String get parentLearnHomeworkAwaitingReviewHint =>
      'Đã nộp, chờ chấm hoặc chưa đạt';

  @override
  String get parentLearnStatSessions => 'buổi';

  @override
  String get parentLearnSectionSessions => 'Buổi học';

  @override
  String get parentLearnFilterToSubmit => 'Cần nộp';

  @override
  String get parentLearnDueLabel => 'Hạn nộp';

  @override
  String get parentLearnSubmissionLabel => 'Nộp bài';

  @override
  String get parentLearnSectionRequirements => 'Đề bài';

  @override
  String get parentLearnSectionChildWork => 'Bài nộp của con';

  @override
  String get parentLearnRemindChild => 'Nhắc con';

  @override
  String get parentLearnStatAverage => 'tiến độ TB';

  @override
  String get parentLearnStatEnrolled => 'khoá đã ghi danh';

  @override
  String get parentLearnHeroNotSubmitted => 'Bài chưa nộp';

  @override
  String get parentLearnHomeroomNote => 'Chủ nhiệm nhận xét';

  @override
  String get parentLearnRecommendedTitle => 'Khoá học gợi ý';

  @override
  String parentScheduleQuickAttendance(int rate) {
    return 'Chuyên cần $rate%';
  }

  @override
  String get parentScheduleEmptyWeekTitle => 'Không có buổi học';

  @override
  String get parentScheduleEmptyWeekBody => 'Tuần này không còn lịch.';

  @override
  String get parentSchedulePrevWeek => 'Tuần trước';

  @override
  String get parentScheduleNextWeek => 'Tuần sau';

  @override
  String get parentScheduleDayToday => 'Hôm nay';

  @override
  String parentScheduleDayHeader(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String get parentSessionDetailTitle => 'Buổi học';

  @override
  String get parentSessionStatusUpcoming => 'Sắp học';

  @override
  String get parentSessionStatusLive => 'Đang học';

  @override
  String get parentSessionStatusCancelled => 'Đã huỷ';

  @override
  String get parentSessionLeavePending => 'Chờ duyệt nghỉ';

  @override
  String get parentSessionLeaveApproved => 'Đã duyệt nghỉ';

  @override
  String get parentSessionKvTime => 'Thời gian';

  @override
  String get parentSessionKvRoom => 'Phòng';

  @override
  String get parentSessionKvTeacher => 'Giáo viên';

  @override
  String get parentSessionKvChild => 'Con';

  @override
  String get parentSessionKvQuiz => 'Kiểm tra nhanh';

  @override
  String get parentSessionKvNote => 'Ghi chú';

  @override
  String get parentSessionContentTitle => 'Nội dung';

  @override
  String get parentSessionCommentTitle => 'Nhận xét';

  @override
  String get parentSessionRequestLeave => 'Xin nghỉ buổi này';

  @override
  String get parentSessionViewRequest => 'Xem đơn';

  @override
  String parentSessionMessageNamed(String name) {
    return 'Nhắn $name';
  }

  @override
  String get parentAttendanceSessionsUnit => 'buổi';

  @override
  String get parentAttendanceRateUnit => 'chuyên cần';

  @override
  String get parentAttendanceNotExcused => 'Chưa xin phép';

  @override
  String get parentAttendanceRequestLate => 'Xin phép bổ sung';

  @override
  String parentAttendanceSentRequests(int count) {
    return 'Đơn đã gửi ($count)';
  }

  @override
  String get parentAttendanceSentRequestsPlain => 'Đơn đã gửi';

  @override
  String parentAttendanceCellLabel(String status, String date) {
    return '$status, $date';
  }

  @override
  String get parentAbsenceListTitle => 'Đơn xin phép';

  @override
  String get parentAbsenceFormSessionLabel => 'Buổi nghỉ';

  @override
  String get parentAbsenceFormNoteLabel => 'Ghi chú';

  @override
  String get parentAbsenceReasonSick => 'Ốm';

  @override
  String get parentAbsenceReasonFamily => 'Việc gia đình';

  @override
  String get parentAbsenceReasonExam => 'Thi cử';

  @override
  String get parentAbsenceReasonOther => 'Khác';

  @override
  String get parentSearchHint => 'Tìm lớp, bài tập, khoá học, đơn';

  @override
  String get parentSearchRecent => 'Gần đây';

  @override
  String get parentSearchClearRecent => 'Xoá';

  @override
  String get parentSearchClearQuery => 'Xoá nội dung tìm';

  @override
  String get parentSearchFilterAll => 'Tất cả';

  @override
  String get parentSearchFilterClasses => 'Lớp';

  @override
  String get parentSearchFilterHomework => 'Bài tập';

  @override
  String get parentSearchFilterCourses => 'Khoá học';

  @override
  String get parentSearchFilterOrders => 'Đơn';

  @override
  String get parentSearchNoResults => 'Không có kết quả';

  @override
  String get parentSearchLoadFailed => 'Không tải được dữ liệu của con';

  @override
  String get parentSearchPartialFailed => 'Một phần dữ liệu chưa tải được';

  @override
  String get parentSearchRetry => 'Thử lại';

  @override
  String parentCourseChildLearning(String name, String percent) {
    return '$name đang học · $percent%';
  }

  @override
  String parentCoursePendingOrder(String name) {
    return '$name đã tạo đơn, chờ thanh toán.';
  }

  @override
  String get parentCourseTrialLesson => 'Học thử';

  @override
  String get parentHomeNextSession => 'Buổi tiếp theo';

  @override
  String parentHomeViewAllCount(String count) {
    return 'Xem tất cả ($count)';
  }

  @override
  String parentHomeTodoAllTitle(String count) {
    return 'Cần xử lý ($count)';
  }

  @override
  String parentHomeAbsentClass(String className) {
    return 'Vắng $className';
  }

  @override
  String parentHomeTuitionAmount(String amount) {
    return 'Học phí $amount';
  }

  @override
  String get parentScheduleStatWeekSessions => 'Buổi còn lại tuần này';

  @override
  String get parentScheduleStatUnexcused => 'Vắng chưa phép';

  @override
  String get parentAttendanceStatSessions => 'Số buổi';

  @override
  String parentAttendanceSummarySub(int attended, int total) {
    return '$attended/$total buổi có mặt';
  }

  @override
  String get parentSessionKvClass => 'Lớp';

  @override
  String get parentHomeShortcutAbsence => 'Xin phép';

  @override
  String get parentHomeShortcutHomework => 'Bài tập';

  @override
  String get parentHomeShortcutMessage => 'Nhắn GV';

  @override
  String get parentHomeAllClear => 'Mọi thứ ổn, không có việc cần làm';

  @override
  String get parentHomeThisWeek => 'Tuần này';

  @override
  String parentHomeWeekSessions(int done, int total) {
    return '$done/$total buổi';
  }

  @override
  String get parentHomeWeekUpcoming => 'Sắp học';

  @override
  String get parentHomeWeekNoSession => 'Không có buổi';

  @override
  String get teacherCreateShort => 'Tạo';

  @override
  String get teacherMoneyShow => 'Hiện số tiền';

  @override
  String get teacherMoneyHide => 'Ẩn số tiền';

  @override
  String get teacherRequestPending => 'Chờ duyệt';

  @override
  String get teacherRequestApproved => 'Đã duyệt';

  @override
  String get teacherRequestRejected => 'Từ chối';

  @override
  String get teacherRequestCancelled => 'Đã huỷ';

  @override
  String get teacherAbsenceTitle => 'Đơn xin vắng';

  @override
  String get teacherAbsenceTabPending => 'Chờ duyệt';

  @override
  String get teacherAbsenceTabDone => 'Đã xử lý';

  @override
  String get teacherAbsenceAllClasses => 'Tất cả lớp';

  @override
  String get teacherAbsenceEmptyPending => 'Không có đơn chờ duyệt';

  @override
  String get teacherAbsenceEmptyDone => 'Chưa có đơn đã xử lý';

  @override
  String get teacherAbsenceApproveTitle => 'Duyệt đơn?';

  @override
  String teacherAbsenceApproveMessage(String name, String date) {
    return '$name được tính vắng có phép buổi $date.';
  }

  @override
  String get teacherAbsenceRejectTitle => 'Từ chối đơn?';

  @override
  String get teacherAbsenceRejectMessage => 'Phụ huynh sẽ thấy lý do.';

  @override
  String get teacherAbsenceApprove => 'Duyệt';

  @override
  String get teacherAbsenceReject => 'Từ chối';

  @override
  String get teacherAbsenceNoteOptional => 'Ghi chú (tuỳ chọn)';

  @override
  String get teacherAbsenceRejectReason => 'Lý do từ chối';

  @override
  String get teacherAbsenceApproved => 'Đã duyệt đơn';

  @override
  String get teacherAbsenceRejected => 'Đã từ chối đơn';

  @override
  String get teacherAbsenceSession => 'Buổi';

  @override
  String get teacherAbsenceParent => 'Phụ huynh';

  @override
  String get teacherAbsenceSentAt => 'Gửi lúc';

  @override
  String get teacherAbsenceReason => 'Lý do';

  @override
  String get teacherAbsenceYourNote => 'Ghi chú của bạn';

  @override
  String teacherClassSessionLabel(String className, String number) {
    return '$className · Buổi $number';
  }

  @override
  String get teacherStudentsTitle => 'Học sinh';

  @override
  String get teacherStudentsEmpty => 'Chưa có học sinh';

  @override
  String get teacherStudentsSearch => 'Tìm học sinh';

  @override
  String get teacherStudentsNoMatch => 'Không tìm thấy học sinh';

  @override
  String get teacherFilterAll => 'Tất cả';

  @override
  String get teacherStudentActive => 'Đang học';

  @override
  String get teacherStudentGraduated => 'Hoàn thành';

  @override
  String get teacherStudentClasses => 'Lớp học';

  @override
  String get teacherStudentParent => 'Phụ huynh liên hệ';

  @override
  String get teacherStudentMessage => 'Nhắn học sinh';

  @override
  String get teacherAssignmentsTitle => 'Bài tập';

  @override
  String get teacherAssignmentsPickClass => 'Chọn lớp';

  @override
  String get teacherAssignmentsOpen => 'Đang mở';

  @override
  String get teacherAssignmentsClosed => 'Đã đóng';

  @override
  String teacherAssignmentsDue(String date) {
    return 'hạn $date';
  }

  @override
  String get teacherDrawerTeaching => 'Giảng dạy';

  @override
  String get teacherDrawerStudents => 'Học viên';

  @override
  String get teacherDrawerReports => 'Báo cáo';

  @override
  String get teacherDrawerAssignments => 'Bài tập';

  @override
  String get teacherDrawerLive => 'Học trực tuyến';

  @override
  String get teacherDrawerContests => 'Cuộc thi';

  @override
  String get teacherDrawerManageStudents => 'Quản lý học viên';

  @override
  String get teacherDrawerAbsence => 'Đơn xin vắng';

  @override
  String get teacherDrawerStats => 'Thống kê';

  @override
  String teacherDrawerRole(String place) {
    return 'Giáo viên · $place';
  }

  @override
  String get teacherHomeTodo => 'Cần xử lý';

  @override
  String teacherHomeAbsenceCount(int count) {
    return '$count đơn xin vắng';
  }

  @override
  String teacherHomeAttendanceFor(String name) {
    return 'Điểm danh $name';
  }

  @override
  String teacherHomeSessionEnded(String time) {
    return 'Buổi $time đã xong';
  }

  @override
  String get teacherHomeUnmarked => 'Chưa điểm';

  @override
  String get teacherHomeNoSessionToday => 'Hôm nay không có buổi nào.';

  @override
  String get teacherHomeSessionsWord => 'buổi';

  @override
  String get teacherHomeDoneWord => 'đã xong';

  @override
  String get teacherHomeOverlap => 'Trùng giờ';

  @override
  String get teacherHomeTeachingNow => 'Đang dạy';

  @override
  String get teacherHomeTakeAttendance => 'Điểm danh';

  @override
  String get teacherSchedNewLive => 'Buổi live';

  @override
  String get teacherSchedConflict => 'Trùng giờ';

  @override
  String get teacherSchedEmpty => 'Không có buổi';

  @override
  String teacherSchedSessionNo(int n) {
    return 'Buổi $n';
  }

  @override
  String get teacherSchedOnline => 'Trực tuyến';

  @override
  String teacherSchedRoomValue(String room) {
    return 'Phòng $room';
  }

  @override
  String get teacherSchedUpcoming => 'Sắp diễn ra';

  @override
  String get teacherSchedInProgress => 'Đang diễn ra';

  @override
  String get teacherSchedDone => 'Đã xong';

  @override
  String get teacherSchedCancelled => 'Đã huỷ';

  @override
  String get teacherSchedProjected => 'Dự kiến';

  @override
  String get teacherSchedTitle => 'Buổi học';

  @override
  String get teacherSchedTime => 'Thời gian';

  @override
  String get teacherSchedRoom => 'Phòng';

  @override
  String get teacherSchedClass => 'Lớp';

  @override
  String get teacherSchedHeadcount => 'Sĩ số';

  @override
  String get teacherSchedAttendance => 'Điểm danh';

  @override
  String get teacherSchedReason => 'Lý do';

  @override
  String get teacherSchedContent => 'Nội dung';

  @override
  String get teacherSchedAbsence => 'Xin vắng';

  @override
  String get teacherSchedLiveOfClass => 'Buổi live của lớp';

  @override
  String get teacherSchedLiveNotStarted => 'Chưa bắt đầu';

  @override
  String get teacherSchedLiveBtn => 'Live';

  @override
  String get teacherSchedEditAttendance => 'Sửa điểm danh';

  @override
  String get teacherSchedEditSession => 'Sửa buổi';

  @override
  String get teacherSchedRequestLeave => 'Xin nghỉ buổi này';

  @override
  String get teacherSchedCancelSession => 'Huỷ buổi';

  @override
  String get teacherSchedCancelTitle => 'Huỷ buổi học này?';

  @override
  String get teacherSchedCancelMessage =>
      'Học sinh và phụ huynh sẽ thấy buổi đã huỷ.';

  @override
  String get teacherSchedKeepSession => 'Giữ buổi';

  @override
  String get teacherSchedMore => 'Thêm';

  @override
  String get teacherSchedCreateLive => 'Lên lịch buổi live';

  @override
  String get teacherSchedClassLives => 'Các buổi live của lớp';

  @override
  String get teacherSchedOpenLive => 'Mở buổi live';

  @override
  String teacherAttCountPresent(int count) {
    return '$count có mặt';
  }

  @override
  String teacherAttCountLate(int count) {
    return '$count muộn';
  }

  @override
  String teacherAttCountAbsent(int count) {
    return '$count vắng';
  }

  @override
  String teacherAttCountExcused(int count) {
    return '$count phép';
  }

  @override
  String get teacherAttLate => 'Muộn';

  @override
  String get teacherAttUnmarked => 'Chưa điểm';

  @override
  String get teacherAttSearch => 'Tìm học sinh';

  @override
  String teacherAttAll(int count) {
    return 'Tất cả $count';
  }

  @override
  String teacherAttExceptions(int count) {
    return 'Ngoại lệ $count';
  }

  @override
  String get teacherAttAllPresent => 'Cả lớp có mặt';

  @override
  String get teacherAttAllPresentHint =>
      'Sau đó chạm học sinh vắng, muộn để đổi.';

  @override
  String teacherAttAllPresentDone(int count) {
    return 'Đã đặt $count học sinh: Có mặt';
  }

  @override
  String teacherAttRemaining(int count) {
    return 'Còn $count học sinh chưa điểm';
  }

  @override
  String get teacherAttSetAll => 'Đặt cả lớp';

  @override
  String teacherAttSetAllMessage(int count) {
    return 'Áp dụng cho cả $count học sinh. Chỉ ghi khi bạn bấm Lưu.';
  }

  @override
  String get teacherAttNoteOptional => 'Ghi chú (tuỳ chọn)';

  @override
  String teacherAttRowHint(String name, String status) {
    return '$name: $status. Chạm để đổi';
  }

  @override
  String get teacherAttExcusedByRequest => 'Đơn xin vắng đã duyệt';

  @override
  String get teacherAttOfflineBanner =>
      'Đang ngoại tuyến · vẫn chọn được, lưu trên máy';

  @override
  String get teacherAttSaveWhenOnline => 'Lưu khi có mạng';

  @override
  String get teacherAttPendingBanner =>
      'Đã lưu tạm trên máy · tự gửi khi có mạng';

  @override
  String get teacherAttPendingButton => 'Chờ gửi…';

  @override
  String get teacherAttLocalSaved => 'Đã lưu tạm trên máy';

  @override
  String get teacherAttFailedBanner =>
      'Gửi không được · dữ liệu vẫn giữ trên máy';

  @override
  String get teacherAttRetry => 'Thử gửi lại';

  @override
  String get teacherAttConflictTitle => 'Buổi đã được điểm danh';

  @override
  String get teacherAttConflictMessage =>
      'Người khác vừa lưu buổi này. Tải bản mới nhất rồi sửa những em cần đổi.';

  @override
  String get teacherAttConflictLoad => 'Tải bản mới nhất';

  @override
  String teacherAttNotStarted(String time) {
    return 'Chưa đến giờ điểm danh · buổi bắt đầu $time';
  }

  @override
  String get teacherAttNoStudents => 'Lớp chưa có học sinh';

  @override
  String get teacherAttStay => 'Ở lại';

  @override
  String get teacherLeaveTitle => 'Đơn xin nghỉ';

  @override
  String get teacherLeaveNew => 'Xin nghỉ';

  @override
  String get teacherLeaveAll => 'Tất cả';

  @override
  String get teacherLeavePending => 'Chờ duyệt';

  @override
  String get teacherLeaveApproved => 'Đã duyệt';

  @override
  String get teacherLeaveRejected => 'Từ chối';

  @override
  String get teacherLeaveCancelledStatus => 'Đã huỷ';

  @override
  String get teacherLeaveEmpty => 'Chưa có đơn';

  @override
  String teacherLeaveSubstituteSub(String reason, String name) {
    return '$reason · dạy thay: $name';
  }

  @override
  String get teacherLeaveCancel => 'Huỷ đơn';

  @override
  String get teacherLeaveCancelTitle => 'Huỷ đơn xin nghỉ này?';

  @override
  String get teacherLeaveKeep => 'Giữ đơn';

  @override
  String get teacherLeaveCancelDone => 'Đã huỷ đơn';

  @override
  String get teacherLeaveSession => 'Buổi';

  @override
  String get teacherLeaveSessionHint => 'Chỉ chọn được buổi sắp tới của bạn';

  @override
  String get teacherLeavePickSession => 'Chọn buổi';

  @override
  String get teacherLeaveNoSessions => 'Không có buổi sắp tới';

  @override
  String get teacherLeaveReason => 'Lý do';

  @override
  String get teacherLeaveReasonRequired => 'Nhập lý do';

  @override
  String get teacherLeaveSubstitute => 'Người dạy thay (tuỳ chọn)';

  @override
  String get teacherLeaveNoSubstitute => 'Không có';

  @override
  String get teacherLeaveSubmit => 'Gửi đơn';

  @override
  String get teacherLeaveSent => 'Đã gửi đơn xin nghỉ';

  @override
  String get teacherSchedLiveNewTitle => 'Buổi live mới';

  @override
  String get teacherSchedLiveTitleField => 'Tiêu đề';

  @override
  String get teacherSchedDate => 'Ngày';

  @override
  String get teacherSchedStartTime => 'Giờ';

  @override
  String get teacherSchedEndTime => 'Kết thúc';

  @override
  String get teacherSchedLocation => 'Địa điểm (tuỳ chọn)';

  @override
  String get teacherSchedStartNow => 'Bắt đầu ngay';

  @override
  String get teacherSchedSchedule => 'Lên lịch';

  @override
  String get teacherSchedLiveScheduled => 'Đã lên lịch buổi live';

  @override
  String get teacherSchedTitleInvalid => 'Nhập ít nhất 3 ký tự';

  @override
  String get teacherSchedEndAfterStart => 'Giờ kết thúc phải sau giờ bắt đầu.';

  @override
  String get teacherSchedFutureOnly => 'Chọn thời điểm trong tương lai.';

  @override
  String get teacherSchedPickClass => 'Chọn lớp';

  @override
  String get teacherSchedRepeatWeekly => 'Lặp hằng tuần';

  @override
  String get teacherSchedDeleteRecurring => 'Xoá lịch cố định';

  @override
  String get teacherSchedDeleteTitle => 'Xoá lịch cố định này?';

  @override
  String get teacherSchedDeleteMessage =>
      'Các buổi mới sẽ không còn được tạo từ lịch này.';

  @override
  String get teacherSchedDelete => 'Xoá';

  @override
  String get teacherSchedSaved => 'Đã lưu lịch';

  @override
  String get teacherSchedSave => 'Lưu';

  @override
  String teacherClassStudentsCount(int count) {
    return '$count học sinh';
  }

  @override
  String teacherClassPendingRequests(int count) {
    return '$count đơn';
  }

  @override
  String get teacherClassesEmptyNewTitle => 'Chưa có lớp';

  @override
  String get teacherClassesEmptyNewText =>
      'Tạo lớp cá nhân để tự dạy, hoặc chờ nơi làm việc phân công.';

  @override
  String get teacherClassesEmptyAssignedTitle => 'Chưa được phân công lớp';

  @override
  String get teacherClassTitle => 'Lớp';

  @override
  String get teacherClassTabSessionsShort => 'Buổi';

  @override
  String get teacherClassTabStudentsShort => 'Học sinh';

  @override
  String get teacherClassStatStudents => 'học sinh';

  @override
  String get teacherClassStatTaught => 'buổi đã dạy';

  @override
  String get teacherClassStatAssignments => 'bài tập';

  @override
  String get teacherClassTodo => 'Cần làm';

  @override
  String teacherClassAbsencePending(int count) {
    return '$count chờ duyệt';
  }

  @override
  String get teacherClassNew => 'Mới';

  @override
  String get teacherClassNextSession => 'Buổi tới';

  @override
  String get teacherClassTrack => 'Theo dõi';

  @override
  String get teacherClassGradebookRow => 'Sổ điểm';

  @override
  String teacherClassGradebookSub(int count) {
    return '$count cột';
  }

  @override
  String get teacherClassAttendanceRow => 'Chuyên cần cả kỳ';

  @override
  String get teacherClassAddTeacher => 'Thêm giáo viên';

  @override
  String get teacherClassAddStudent => 'Thêm học sinh';

  @override
  String teacherClassYou(String role) {
    return '$role · bạn';
  }

  @override
  String get teacherClassUpcoming => 'Sắp tới';

  @override
  String get teacherClassPast => 'Đã học';

  @override
  String get teacherClassFixedSchedule => 'Lịch cố định';

  @override
  String get teacherClassAdd => 'Thêm';

  @override
  String get teacherClassAddSession => '+ Buổi học';

  @override
  String teacherClassSessionTitle(String number) {
    return 'Buổi $number';
  }

  @override
  String get teacherClassToday => 'Hôm nay';

  @override
  String teacherClassJoinedOn(String date) {
    return 'vào lớp $date';
  }

  @override
  String get teacherClassMoreActions => 'Thao tác khác';

  @override
  String teacherClassRemoveTitle(String name) {
    return 'Xoá $name khỏi lớp?';
  }

  @override
  String get teacherClassRemoveMessage => 'Bạn có thể thêm lại sau.';

  @override
  String get teacherClassSearchPeople => 'Tìm theo tên';

  @override
  String get teacherClassAdded => 'Đã thêm vào lớp';

  @override
  String get teacherClassRemoved => 'Đã xoá khỏi lớp';

  @override
  String get teacherClassArchivedReadOnly => 'Lớp đã lưu trữ, chỉ xem.';

  @override
  String teacherClassAssignmentDue(String date) {
    return 'Hạn $date';
  }

  @override
  String get teacherClassDateInvalid =>
      'Ngày kết thúc không được trước ngày bắt đầu.';

  @override
  String get teacherClassSaved => 'Đã lưu lớp';

  @override
  String get teacherClassEditShort => 'Sửa lớp';

  @override
  String teacherClassAttTitle(String name) {
    return 'Chuyên cần · $name';
  }

  @override
  String get teacherClassAttTitleShort => 'Chuyên cần';

  @override
  String get teacherClassAttPresent => 'có mặt';

  @override
  String get teacherClassAttSessions => 'buổi';

  @override
  String get teacherClassAttAttention => 'học sinh cần chú ý';

  @override
  String get teacherClassAttByStudent => 'Theo học sinh';

  @override
  String get teacherClassAttBySession => 'Theo buổi';

  @override
  String teacherClassAttAttentionChip(int count) {
    return 'Cần chú ý $count';
  }

  @override
  String teacherClassAttAbsent(int count) {
    return 'Vắng $count';
  }

  @override
  String teacherClassAttLate(int count) {
    return 'Muộn $count';
  }

  @override
  String teacherClassAttExcused(int count) {
    return 'Có phép $count';
  }

  @override
  String get teacherClassAttFull => 'Đủ buổi';

  @override
  String get teacherClassAttNoData => 'Chưa điểm danh';

  @override
  String teacherClassAttSessionSummary(String present, int total) {
    return '$present/$total có mặt';
  }

  @override
  String teacherClassAttAbsentLower(int count) {
    return '$count vắng';
  }

  @override
  String teacherClassAttLateLower(int count) {
    return '$count muộn';
  }

  @override
  String teacherClassAttExcusedLower(int count) {
    return '$count phép';
  }

  @override
  String teacherClassAttMissing(int count) {
    return 'Thiếu $count';
  }

  @override
  String teacherClassAttStudentSummary(String absent, int total) {
    return 'vắng $absent/$total buổi';
  }

  @override
  String get teacherClassAttEmpty => 'Chưa có buổi nào đã học';

  @override
  String get teacherClassAttNoAttention => 'Mọi học sinh đều từ 90% trở lên';

  @override
  String get teacherGradebookShort => 'Sổ điểm';

  @override
  String get teacherGradeClassAvg => 'TB lớp';

  @override
  String get teacherGradeIncomplete => 'cột chưa nhập đủ';

  @override
  String get teacherGradeByColumn => 'Theo cột';

  @override
  String get teacherGradeByStudent => 'Theo học sinh';

  @override
  String teacherGradeColumnSub(String type, String weight) {
    return '$type · hệ số $weight';
  }

  @override
  String get teacherGradeNotEntered => 'Chưa nhập';

  @override
  String get teacherGradeMore => 'Thêm';

  @override
  String get teacherGradeFinalizeAction => 'Tính và chốt tổng kết';

  @override
  String get teacherGradeFinalizeTitle => 'Tính và chốt tổng kết?';

  @override
  String get teacherGradeFinalizeMessage =>
      'Điểm tổng kết được tính lại từ điểm đã lưu. Sau khi chốt vẫn sửa hoặc tính lại được.';

  @override
  String teacherGradeFinalizeIncomplete(int count) {
    return '$count cột chưa nhập đủ điểm.';
  }

  @override
  String get teacherGradeFinalizeConfirm => 'Tính và chốt';

  @override
  String get teacherGradeFinalized => 'Đã chốt';

  @override
  String get teacherGradeFinalizedDone => 'Đã chốt tổng kết';

  @override
  String get teacherGradeNoColumns => 'Chưa có cột điểm';

  @override
  String get teacherGradeAddColumn => 'Thêm cột';

  @override
  String get teacherGradeStudentCol => 'Học sinh';

  @override
  String get teacherGradeAvg => 'TB';

  @override
  String teacherGradeWeightShort(String weight) {
    return 'hệ số $weight';
  }

  @override
  String get teacherGradeTableHint => 'Chạm cột để nhập · \"–\" là chưa nhập';

  @override
  String get teacherGradeEntryWeight => 'Hệ số';

  @override
  String get teacherGradeEntryScale => 'Thang';

  @override
  String get teacherGradeEntryEntered => 'đã nhập';

  @override
  String teacherGradeMax(String max) {
    return 'Tối đa $max';
  }

  @override
  String get teacherGradeSave => 'Lưu điểm';

  @override
  String teacherGradeSaveErrors(int count) {
    return 'Lưu điểm ($count lỗi)';
  }

  @override
  String get teacherGradeSaved => 'Đã lưu điểm';

  @override
  String get teacherGradeLeaveTitle => 'Điểm chưa lưu';

  @override
  String get teacherGradeSummary => 'Tổng kết';

  @override
  String get teacherGradeFinalRow => 'Điểm tổng kết';

  @override
  String get teacherGradeFinalRowSub => 'Tự tính theo hệ số';

  @override
  String get teacherGradeEntryReadOnly => 'Chỉ xem';

  @override
  String get teacherAssignmentLate => 'Nộp muộn';

  @override
  String teacherAssignmentLateValue(String percent) {
    return 'Cho phép · trừ $percent%/ngày';
  }

  @override
  String get teacherAssignmentLanguage => 'Ngôn ngữ';

  @override
  String get teacherAssignmentStatement => 'Đề bài';

  @override
  String get teacherAssignmentSubmitted => 'đã nộp';

  @override
  String get teacherAssignmentAvgScore => 'điểm TB';

  @override
  String teacherAssignmentViewSubmissions(int count) {
    return 'Xem bài nộp ($count)';
  }

  @override
  String get teacherAssignmentUnpublishAction => 'Thu hồi công bố';

  @override
  String get teacherAssignmentUnpublishMessage =>
      'Học sinh sẽ không thấy bài này nữa. Bài đã nộp vẫn được giữ.';

  @override
  String get teacherAssignmentPublishedToast => 'Đã công bố bài tập';

  @override
  String get teacherAssignmentStartDate => 'Ngày bắt đầu';

  @override
  String get teacherAssignmentTime => 'Giờ';

  @override
  String teacherAssignmentLateSummary(String percent, String days) {
    return 'Trừ $percent%/ngày · tối đa $days ngày';
  }

  @override
  String get teacherAssignmentSaveDraft => 'Lưu nháp';

  @override
  String get teacherAssignmentSaved => 'Đã lưu';

  @override
  String get teacherAssignmentPickDate => 'Chọn ngày';

  @override
  String get teacherSubmissionLate => 'Muộn';

  @override
  String get teacherSubmissionUngraded => 'Chưa chấm';

  @override
  String get teacherSubmissionPerAttempt => 'Mỗi dòng là một lần nộp.';

  @override
  String teacherSubmissionAttempt(int count) {
    return 'lần $count';
  }

  @override
  String get teacherSubmissionGrading => 'Đang chấm';

  @override
  String teacherSubmissionHeader(int count, String date, String language) {
    return 'Lần $count · $date · $language';
  }

  @override
  String get teacherSubmissionScoreUnit => '/100 điểm';

  @override
  String get teacherSubmissionCode => 'Code';

  @override
  String get teacherSubmissionHiddenTest => '(ẩn)';

  @override
  String get teacherSubmissionTestPassed => 'Đúng';

  @override
  String get teacherSubmissionTestFailed => 'Sai';

  @override
  String get teacherSubmissionTestError => 'Lỗi chạy';

  @override
  String get teacherSubmissionTestTimeout => 'Quá thời gian';

  @override
  String get teacherSubmissionTestRunning => 'Đang chạy';

  @override
  String get teacherSubmissionTestSkipped => 'Chưa chạy';

  @override
  String get teacherSubmissionGraded => 'Đã chấm';

  @override
  String get teacherSubmissionRunning => 'Đang chạy testcase';

  @override
  String get teacherSubmissionNoTests => 'Chưa có kết quả testcase.';

  @override
  String get teacherSubmissionCompile => 'Lỗi biên dịch';

  @override
  String get teacherSubmissionLateBy => 'muộn';

  @override
  String teacherLeaveMonthShort(String month) {
    return 'Th$month';
  }

  @override
  String teacherClassMonthShort(String month) {
    return 'Th$month';
  }

  @override
  String get teacherLessonAddContent => 'Thêm nội dung';

  @override
  String get teacherCourseUnanswered => 'Chưa trả lời';

  @override
  String get teacherCourseReviews => 'Đánh giá';

  @override
  String get teacherCourseReviewCount => 'đánh giá';

  @override
  String get teacherCourseReviewEmpty => 'Chưa có đánh giá';

  @override
  String get teacherCourseMembersSearch => 'Tìm học viên';

  @override
  String get teacherCourseLearning => 'Đang học';

  @override
  String get teacherCourseCompleted => 'Hoàn thành';

  @override
  String get teacherCourseResults => 'Kết quả & xếp hạng';

  @override
  String get teacherCourseResultsEmpty => 'Chưa có ai nộp bài';

  @override
  String get teacherCourseResultsHint =>
      'Xếp hạng cập nhật khi có bài nộp, kể cả lúc đang thi.';

  @override
  String get teacherCourseAverage => 'Điểm TB';

  @override
  String get teacherCourseHighest => 'Cao nhất';

  @override
  String get teacherCourseParticipants => 'Tham gia';

  @override
  String get teacherContestPhaseUpcoming => 'Sắp diễn ra';

  @override
  String get teacherContestPhaseActive => 'Đang diễn ra';

  @override
  String get teacherContestPhaseEnded => 'Đã kết thúc';

  @override
  String get teacherContestPhaseFinalized => 'Đã chốt';

  @override
  String get teacherCourseRatingFilter => 'Số sao';

  @override
  String get teacherAccountTeaching => 'Giảng dạy';

  @override
  String get teacherAccountProfessional => 'Hồ sơ giảng dạy';

  @override
  String get teacherAccountPublicProfile => 'Hồ sơ công khai';

  @override
  String get teacherAccountPublicProfileSub => 'Học sinh thấy gì';

  @override
  String get teacherAccountEarnings => 'Thu nhập';

  @override
  String get teacherProfessionalNeedsInfo => 'Cần bổ sung';

  @override
  String get teacherApplicantStatusNotSent => 'Chưa gửi';

  @override
  String get teacherApplicantCertificateLabel => 'Chứng chỉ';

  @override
  String teacherApplicantYears(int n) {
    return '$n năm';
  }

  @override
  String get teacherApplicantReasonTitle => 'Lý do';

  @override
  String teacherEarningsMinShort(String amount) {
    return 'Tối thiểu rút $amount';
  }

  @override
  String get teacherEarningsTotalIn => 'tổng thu';

  @override
  String get teacherEarningsPaidOut => 'đã chi trả';

  @override
  String teacherEarningsWithdrawRow(String amount) {
    return 'Rút $amount';
  }

  @override
  String teacherEarningsSentOn(String date) {
    return 'Gửi $date';
  }

  @override
  String get teacherEarningsRecent => 'Giao dịch gần đây';

  @override
  String get teacherEarningsAll => 'Tất cả';

  @override
  String get teacherEarningsOpenRequest => 'Có yêu cầu đang xử lý';

  @override
  String teacherWalletWithdrawTo(String bank) {
    return 'Rút về $bank';
  }

  @override
  String teacherWalletOrderOn(String order, String date) {
    return 'Đơn $order · $date';
  }

  @override
  String get teacherWalletHistoryTitle => 'Lịch sử';

  @override
  String get teacherWalletTabTransactions => 'Giao dịch';

  @override
  String get teacherWalletTabWithdrawals => 'Rút tiền';

  @override
  String get teacherWalletIncomeKind => 'Thu nhập khoá học';

  @override
  String get teacherWalletWithdrawalKind => 'Rút tiền';

  @override
  String get teacherWalletTransferIdLabel => 'Mã chuyển khoản';

  @override
  String get teacherWalletSentAt => 'Gửi lúc';

  @override
  String get teacherWalletProcessedAt => 'Xử lý lúc';

  @override
  String get teacherWalletCourseLabel => 'Khoá học';

  @override
  String get teacherWalletOrderLabel => 'Đơn hàng';

  @override
  String get teacherWalletBuyerLabel => 'Người mua';

  @override
  String get teacherWalletReasonLabel => 'Lý do từ chối';

  @override
  String get teacherWalletTimeLabel => 'Thời gian';

  @override
  String get teacherWalletCancelRequest => 'Huỷ yêu cầu';

  @override
  String get teacherWalletCancelled => 'Đã huỷ yêu cầu';

  @override
  String get teacherWalletKeep => 'Giữ lại';

  @override
  String teacherPublicYears(int n) {
    return '$n năm kinh nghiệm';
  }

  @override
  String get teacherPublicStudents => 'học viên';

  @override
  String get teacherPublicCourses => 'khoá';

  @override
  String get teacherPublicReviews => 'đánh giá';

  @override
  String get teacherPublicAbout => 'Giới thiệu';

  @override
  String get teacherPublicCoursesTitle => 'Khoá học';

  @override
  String get teacherPublicReviewsTitle => 'Đánh giá';

  @override
  String get teacherPublicHidden =>
      'Hồ sơ đang ẩn: học viên chỉ thấy tên và khoá đã xuất bản.';

  @override
  String get teacherPublicEdit => 'Sửa hồ sơ giảng dạy';

  @override
  String teacherPublicCourseSub(String rating, int count) {
    return '$rating ★ · $count học viên';
  }

  @override
  String get teacherPublicFree => 'Miễn phí';

  @override
  String get teacherPublicNoCourses => 'Chưa có khoá đã xuất bản';

  @override
  String get teacherPublicNoReviews => 'Chưa có đánh giá';

  @override
  String get teacherStatsTitle => 'Thống kê';

  @override
  String get teacherStatsTabLive => 'Buổi live';

  @override
  String get teacherStatsTabQuiz => 'Bài kiểm tra';

  @override
  String get teacherStatsTabVideo => 'Video';

  @override
  String get teacherStatsPick => 'Chọn';

  @override
  String get teacherStatsPickCourse => 'Chọn khoá học';

  @override
  String get teacherStatsPickLesson => 'Chọn bài học';

  @override
  String get teacherStatsEmpty => 'Chưa có dữ liệu thống kê';

  @override
  String get teacherStatsNoLive => 'Chưa có buổi live';

  @override
  String get teacherStatsNoQuiz => 'Chưa có bài kiểm tra';

  @override
  String get teacherStatsNoCourse => 'Chưa có khoá học';

  @override
  String get teacherStatsNoLesson => 'Khoá chưa có bài học';

  @override
  String get teacherStatsJoined => 'đã vào';

  @override
  String get teacherStatsPeak => 'cao nhất';

  @override
  String get teacherStatsAvgMinutes => 'phút TB';

  @override
  String get teacherStatsMessages => 'tin nhắn';

  @override
  String get teacherStatsAttempts => 'lượt làm';

  @override
  String get teacherStatsAvgScore => 'điểm TB';

  @override
  String get teacherStatsPassed => 'đạt';

  @override
  String get teacherStatsMostWrong => 'Câu sai nhiều';

  @override
  String get teacherStatsAllQuestions => 'Tất cả câu';

  @override
  String teacherStatsQuestionN(int n) {
    return 'Câu $n';
  }

  @override
  String teacherStatsWrongPct(String pct) {
    return '$pct% sai';
  }

  @override
  String teacherStatsFirstTry(String pct) {
    return '$pct% đúng lần đầu';
  }

  @override
  String get teacherStatsNoMistakes => 'Chưa có câu sai nhiều';

  @override
  String get teacherStatsQuizTitle => 'Thống kê câu hỏi';

  @override
  String teacherStatsQuestionAttempts(int n) {
    return '$n lượt trả lời';
  }

  @override
  String get teacherStatsRewindTitle => 'Đoạn hay tua lại';

  @override
  String get teacherStatsRewinds => 'lượt tua lại';

  @override
  String get teacherStatsRewindTop => 'Tua lại nhiều nhất';

  @override
  String get teacherStatsRewindHint => 'Nên giải thích thêm';

  @override
  String get teacherLiveCameraOffNote => 'Camera đang tắt';

  @override
  String get teacherLiveEmptyShort => 'Chưa có buổi live';

  @override
  String get teacherLiveEndShort => 'Kết thúc';

  @override
  String get teacherLiveInRoom => 'đang trong phòng';

  @override
  String teacherLiveListTitle(String name) {
    return 'Live · $name';
  }

  @override
  String get teacherLiveMore => 'Thao tác khác';

  @override
  String get teacherLiveOnAir => 'Đang phát';

  @override
  String teacherLiveRecActive(String time) {
    return 'Đang ghi hình · $time';
  }

  @override
  String get teacherLiveRecActiveNoTime => 'Đang ghi hình';

  @override
  String get teacherLiveRecAlreadyOn => 'Buổi này đang được ghi hình.';

  @override
  String get teacherLiveRecDate => 'Ngày';

  @override
  String get teacherLiveRecDuration => 'Thời lượng';

  @override
  String get teacherLiveRecExternal => 'Liên kết ngoài';

  @override
  String get teacherLiveRecFailed => 'Ghi lỗi';

  @override
  String get teacherLiveRecJoined => 'Tham gia';

  @override
  String get teacherLiveRecNone => 'Buổi này chưa có bản ghi';

  @override
  String get teacherLiveRecOn => 'REC';

  @override
  String get teacherLiveRecOpenFailed => 'Không mở được liên kết bản ghi.';

  @override
  String teacherLiveRecPart(int n) {
    return 'Phần $n';
  }

  @override
  String get teacherLiveRecProcessing => 'Đang xử lý';

  @override
  String get teacherLiveRecShort => 'Ghi';

  @override
  String get teacherLiveRecStart => 'Bắt đầu ghi hình';

  @override
  String get teacherLiveRecStarted => 'Đã bắt đầu ghi hình';

  @override
  String get teacherLiveRecStop => 'Dừng ghi hình';

  @override
  String get teacherLiveRecStopped => 'Đã dừng ghi hình';

  @override
  String get teacherLiveRecUnavailable => 'Máy chủ chưa hỗ trợ ghi hình.';

  @override
  String get teacherLiveReconnectingShort => 'Đang kết nối lại';

  @override
  String get teacherLiveRecordingLink => 'Bản ghi';

  @override
  String get teacherLiveSearchHint => 'Tìm';

  @override
  String get teacherLiveStartMessage => 'Học sinh trong lớp có thể vào ngay.';

  @override
  String get teacherLiveStartShort => 'Bắt đầu';

  @override
  String get teacherLiveStartTitle => 'Bắt đầu buổi live?';

  @override
  String get teacherLiveStatsAvg => 'xem trung bình';

  @override
  String get teacherLiveStatsMessages => 'tin nhắn';

  @override
  String get teacherLiveStatsPeak => 'xem cùng lúc';

  @override
  String get teacherLiveStatsTitle => 'Thống kê buổi này';

  @override
  String get teacherLiveWatching => 'đang xem';

  @override
  String get teacherLiveYourCamera => 'Camera của bạn';

  @override
  String get teacherMessagesSearch => 'Tìm cuộc trò chuyện';

  @override
  String get teacherContactSearch => 'Tên học sinh, phụ huynh';

  @override
  String teacherContactParentOf(String name) {
    return 'Phụ huynh · $name';
  }

  @override
  String get teacherContactAllClasses => 'Tất cả lớp';

  @override
  String get teacherContactBlocked => 'Đã chặn';

  @override
  String get teacherSettingsCourseReview => 'Kết quả duyệt khoá học';

  @override
  String get teacherCourseQuizTime => 'Thời gian';

  @override
  String get teacherCourseQuizPass => 'Điểm đạt';

  @override
  String get teacherCourseQuizAttempts => 'Số lần làm';

  @override
  String get teacherCourseExerciseStatement => 'Đề bài';

  @override
  String get teacherCourseSettings => 'Cài đặt';

  @override
  String get teacherAttNoPermission =>
      'Bạn chỉ có quyền xem điểm danh của buổi này.';

  @override
  String teacherLeaveReviewNote(String note) {
    return 'Phản hồi: $note';
  }

  @override
  String teacherLeaveReviewedAt(String time) {
    return 'Duyệt lúc $time';
  }

  @override
  String get teacherReminderPickBefore => 'Nhắc trước';

  @override
  String get teacherErrorPlatformFeeExpired =>
      'Phí sàn đã hết hạn nên tài khoản tạm khoá. Vui lòng gia hạn phí sàn trên web để tiếp tục.';

  @override
  String get teacherErrorClassArchived =>
      'Lớp đã lưu trữ, chỉ được xem. Hãy mở lại lớp để thay đổi.';

  @override
  String get teacherErrorLiveStateConflict =>
      'Buổi live đã bắt đầu hoặc đã kết thúc. Tải lại để xem trạng thái mới.';

  @override
  String get teacherErrorValidation =>
      'Thông tin chưa hợp lệ. Vui lòng kiểm tra rồi thử lại.';

  @override
  String teacherErrorValidationField(String field) {
    return 'Trường \"$field\" chưa hợp lệ. Vui lòng kiểm tra rồi thử lại.';
  }

  @override
  String get teacherWalletOrderNotCompleted => 'Chưa hoàn tất';

  @override
  String get teacherWalletGrossPrice => 'Giá bán (chưa trừ phí sàn)';

  @override
  String get teacherWalletGrossNote =>
      'Số tiền là giá bán, chưa trừ phí sàn; số dư đã trừ phí.';

  @override
  String get teacherWalletCancelShort => 'Huỷ';

  @override
  String get teacherCourseFieldDeliveryMode => 'Hình thức học';

  @override
  String get teacherCourseDeliveryModeHint =>
      'Chỉ khoá học theo lớp mới tạo được lớp. Khoá tự học: học sinh mua là học ngay.';

  @override
  String get teacherVideoStatusInitialized => 'Chưa tải';

  @override
  String teacherVideoStatusUploading(String percent) {
    return 'Tải dở $percent%';
  }

  @override
  String teacherExerciseTimeLimitRange(int min, int max) {
    return 'Nhập số nguyên từ $min đến $max giây';
  }

  @override
  String teacherExerciseMemoryLimitRange(int min, int max) {
    return 'Nhập số nguyên từ $min đến $max MB';
  }

  @override
  String get teacherFinalExplain =>
      'Tính tổng kết: lấy trung bình có trọng số (thang 10) các điểm đã nhập của từng học sinh, rồi xếp hạng và xếp loại. Học sinh chưa có điểm nào chưa được tính. Chốt kết quả sẽ tính lại trước khi chốt.';

  @override
  String get teacherFinalNeedColumns =>
      'Sổ điểm chưa có cột điểm nào. Hãy thêm cột và nhập điểm trước khi tính tổng kết.';

  @override
  String get teacherGradeFinalizeNeedColumns => 'Cần ít nhất một cột điểm';

  @override
  String get teacherGradeGradedStudents => 'HS có điểm';

  @override
  String get teacherGradePartialSave =>
      'Đã lưu điểm mới nhưng một số điểm sửa chưa lưu được. Đã tải lại sổ điểm, bản nháp còn lại được giữ — hãy lưu lại.';

  @override
  String teacherSubmissionAttemptCount(int count) {
    return '$count lần nộp';
  }

  @override
  String teacherSubmissionBestScore(String score) {
    return 'cao nhất $score';
  }

  @override
  String get teacherAssignmentNotSubmitted => 'chưa nộp';

  @override
  String get teacherAssignmentNotSubmittedLabel => 'Chưa nộp';

  @override
  String teacherSubmissionPerStudent(int count) {
    return 'Mỗi dòng là một học sinh, hiện lần nộp mới nhất. $count học sinh đã nộp.';
  }

  @override
  String teacherSubmissionPerStudentOf(int submitted, int total) {
    return 'Mỗi dòng là một học sinh, hiện lần nộp mới nhất. $submitted/$total học sinh đã nộp.';
  }

  @override
  String get teacherVideoStatusAborted => 'Đã huỷ';

  @override
  String get teacherStudentDetailTitle => 'Học sinh';

  @override
  String get teacherStudentGradeAverage => 'Điểm TB trong sổ điểm';

  @override
  String get teacherStudentJoinedClass => 'Vào lớp';

  @override
  String get studentReportAction => 'Báo cáo';

  @override
  String get studentReportTitleCourse => 'Báo cáo khoá học';

  @override
  String get studentReportTitleReview => 'Báo cáo đánh giá';

  @override
  String get studentReportTitleDiscussion => 'Báo cáo bài viết';

  @override
  String get studentReportTitleUser => 'Báo cáo người dùng';

  @override
  String get studentReportSubtitle =>
      'Quản trị viên sẽ xem xét, người bị báo cáo không biết bạn là ai.';

  @override
  String get studentReportReasonSpam => 'Spam hoặc quảng cáo';

  @override
  String get studentReportReasonInappropriate => 'Nội dung không phù hợp';

  @override
  String get studentReportReasonCopyright => 'Vi phạm bản quyền';

  @override
  String get studentReportReasonHarassment => 'Quấy rối, xúc phạm';

  @override
  String get studentReportReasonOther => 'Lý do khác';

  @override
  String get studentReportDescriptionLabel => 'Mô tả thêm';

  @override
  String get studentReportDescriptionHint => 'Không bắt buộc';

  @override
  String get studentReportSubmit => 'Gửi báo cáo';

  @override
  String get studentReportSent => 'Đã gửi báo cáo';

  @override
  String get studentReportDuplicate =>
      'Bạn đã báo cáo nội dung này. Xem tiến độ ở Cài đặt → Báo cáo của tôi.';

  @override
  String get studentReportFailed => 'Không gửi được báo cáo';

  @override
  String get studentMyReportsTitle => 'Báo cáo của tôi';

  @override
  String get studentMyReportsEmpty => 'Bạn chưa gửi báo cáo nào';

  @override
  String get studentMyReportsLoadFailed => 'Không tải được báo cáo';

  @override
  String get studentReportTypeCourse => 'Khoá học';

  @override
  String get studentReportTypeReview => 'Đánh giá';

  @override
  String get studentReportTypeDiscussion => 'Bài diễn đàn';

  @override
  String get studentReportTypeUser => 'Người dùng';

  @override
  String get studentReportTypeUnknown => 'Nội dung';

  @override
  String get studentReportStatusPending => 'Chờ xem';

  @override
  String get studentReportStatusReviewing => 'Đang xem';

  @override
  String get studentReportStatusResolved => 'Đã xử lý';

  @override
  String get studentReportStatusDismissed => 'Bỏ qua';

  @override
  String get studentReportStatusUnknown => 'Không rõ';

  @override
  String get studentReportDetailTitle => 'Báo cáo';

  @override
  String studentReportSentOn(String type, String date) {
    return '$type · gửi $date';
  }

  @override
  String get studentReportReasonLabel => 'Lý do';

  @override
  String get studentReportDescriptionShort => 'Mô tả';

  @override
  String get studentReportAdminReply => 'Phản hồi của quản trị';

  @override
  String studentReportHandledOn(String date) {
    return 'Xử lý ngày $date';
  }

  @override
  String get studentEvalTitle => 'Đánh giá buổi học';

  @override
  String get studentEvalEntryHint => 'Nhận xét AI sau mỗi buổi học';

  @override
  String get studentEvalAvgScore => 'Điểm TB';

  @override
  String get studentEvalCount => 'Buổi đã đánh giá';

  @override
  String get studentEvalEmptyTitle => 'Chưa có đánh giá';

  @override
  String get studentEvalEmptyMessage =>
      'Đánh giá xuất hiện sau khi bạn học xong một buổi video hoặc livestream.';

  @override
  String get studentEvalSourceVideo => 'Video';

  @override
  String get studentEvalSourceLive => 'Livestream';

  @override
  String studentEvalMinutes(int count) {
    return '$count phút';
  }

  @override
  String get studentEvalBandExcellent => 'Xuất sắc';

  @override
  String get studentEvalBandGood => 'Tốt';

  @override
  String get studentEvalBandAverage => 'Khá';

  @override
  String get studentEvalBandNeedsAttention => 'Cần cố gắng';

  @override
  String get studentEvalDetailTitle => 'Đánh giá buổi';

  @override
  String get studentEvalOverall => 'Điểm tổng';

  @override
  String get studentEvalComponents => 'Thành phần';

  @override
  String get studentEvalFocus => 'Tập trung';

  @override
  String get studentEvalEngagement => 'Tương tác';

  @override
  String get studentEvalComprehension => 'Hiểu bài';

  @override
  String get studentEvalDiscipline => 'Kỷ luật';

  @override
  String get studentEvalNoScore => 'Chưa có';

  @override
  String get studentEvalFeedback => 'Nhận xét';

  @override
  String get studentEvalMetrics => 'Chỉ số';

  @override
  String get studentEvalActiveTime => 'Thời gian hoạt động';

  @override
  String studentEvalMinutesOf(int active, int total) {
    return '$active/$total phút';
  }

  @override
  String get studentEvalRewinds => 'Số lần tua';

  @override
  String get studentEvalLateEarly => 'Vào trễ / ra sớm';

  @override
  String studentEvalLateEarlyValue(int late, int early) {
    return '$late phút / $early phút';
  }

  @override
  String get studentEvalChatMessages => 'Tin nhắn chat';

  @override
  String get studentEvalNotFound => 'Không tìm thấy đánh giá';

  @override
  String get studentStreakTitle => 'Chuỗi ngày học';

  @override
  String get studentStreakOpen => 'Mở chuỗi ngày học';

  @override
  String get studentStreakDaysUnit => 'ngày';

  @override
  String studentStreakLongest(int days) {
    return 'Chuỗi hiện tại · dài nhất $days ngày';
  }

  @override
  String get studentStreakFreezes => 'Lượt đóng băng';

  @override
  String get studentStreakPrice => 'Giá 1 lượt';

  @override
  String get studentStreakBalance => 'Số dư';

  @override
  String get studentStreakFreezeHint =>
      'Lượt đóng băng giữ chuỗi khi bạn nghỉ một ngày.';

  @override
  String studentStreakBuy(String price) {
    return 'Mua 1 lượt · $price';
  }

  @override
  String get studentStreakBought => 'Đã mua 1 lượt đóng băng';

  @override
  String get studentStreakPurchasePending =>
      'Lượt mua trước đang xử lý. Thử lại sau ít phút.';

  @override
  String studentPayOrderLabel(String code) {
    return 'Đơn $code';
  }

  @override
  String studentPayCoinLabel(String coins) {
    return 'Mua $coins xu';
  }

  @override
  String get studentPayManualNote =>
      'Ghi đúng nội dung để hệ thống tự đối soát.';

  @override
  String get studentPayBank => 'Ngân hàng';

  @override
  String get studentPayAccountName => 'Chủ TK';

  @override
  String get studentPayMore => 'Tuỳ chọn khác';

  @override
  String get studentPaySaveQr => 'Lưu mã QR';

  @override
  String get studentPaySaveQrFailed => 'Chưa lưu được mã QR';

  @override
  String get studentPayCancelOrder => 'Huỷ đơn';

  @override
  String studentPayCancelTitle(String code) {
    return 'Huỷ đơn $code?';
  }

  @override
  String get studentPayCancelText =>
      'Đã chuyển tiền thì đừng huỷ, hãy bấm \"Tôi đã chuyển khoản\".';

  @override
  String get studentPayKeepOrder => 'Giữ đơn';

  @override
  String get studentPayVerifying => 'Đơn đang được đối soát, thử lại sau.';

  @override
  String get studentPayNotForSale => 'Khoá học đã ngừng bán.';

  @override
  String get studentPayVoucherFirstOrder =>
      'Voucher chỉ dùng cho đơn đầu tiên.';

  @override
  String get studentPayParentOrder =>
      'Đơn do phụ huynh tạo, phụ huynh mới huỷ được.';

  @override
  String get studentPayResultSuccessTitle => 'Thanh toán thành công';

  @override
  String get studentPayResultUnlocked => 'Đã mở khoá';

  @override
  String get studentPayResultStartLearning => 'Vào học';

  @override
  String get studentPayResultViewOrder => 'Xem đơn';

  @override
  String get studentPayResultProcessingTitle => 'Đang xác nhận thanh toán';

  @override
  String get studentPayResultProcessingText =>
      'Thường mất vài phút. Bạn sẽ nhận thông báo khi xong.';

  @override
  String get studentPayResultHome => 'Về trang chủ';

  @override
  String get studentPayResultExpiredText =>
      'Đã chuyển tiền thì đừng chuyển lại, hãy mở đơn để kiểm tra.';

  @override
  String get studentPayResultLateText =>
      'Tiền về sau hạn. Bộ phận hỗ trợ sẽ hoàn lại cho bạn.';

  @override
  String get studentPayResultNewCode => 'Tạo mã mới';

  @override
  String get studentPayResultCancelledTitle => 'Đơn đã huỷ';

  @override
  String get studentPayResultCancelledText =>
      'Bạn có thể đặt lại khoá học bất cứ lúc nào.';

  @override
  String get studentPayResultFailedTitle => 'Thanh toán chưa thành công';

  @override
  String get studentPayResultFailedText =>
      'Đã chuyển tiền thì liên hệ hỗ trợ kèm mã đơn.';

  @override
  String studentPayResultCoinsText(String coins) {
    return 'Đã cộng $coins xu vào ví.';
  }

  @override
  String get studentOrdersTitle => 'Đơn hàng của tôi';

  @override
  String get studentOrdersHint => 'Đơn mua khoá và trạng thái thanh toán';

  @override
  String get studentOrdersAll => 'Tất cả';

  @override
  String get studentOrdersAwaiting => 'Chờ thanh toán';

  @override
  String get studentOrdersCompleted => 'Hoàn tất';

  @override
  String get studentOrdersCancelled => 'Đã huỷ';

  @override
  String get studentOrdersRefunded => 'Hoàn tiền';

  @override
  String get studentOrderStatusExpired => 'Hết hạn';

  @override
  String get studentOrderStatusFailed => 'Thất bại';

  @override
  String studentOrdersItemsMore(String first, String count) {
    return '$first + $count khoá';
  }

  @override
  String get studentOrdersEmptyTitle => 'Chưa có đơn hàng';

  @override
  String get studentOrdersEmptyText => 'Đơn mua khoá sẽ hiện ở đây.';

  @override
  String get studentOrdersLoadFailed => 'Không tải được đơn hàng';

  @override
  String get studentOrderDetailTitle => 'Chi tiết đơn';

  @override
  String get studentOrderCopyCode => 'Sao chép mã đơn';

  @override
  String get studentOrderCodeLabel => 'Mã đơn';

  @override
  String get studentOrderCourses => 'Khoá học';

  @override
  String get studentOrderPayment => 'Thanh toán';

  @override
  String get studentOrderTimeline => 'Mốc thời gian';

  @override
  String get studentOrderSubtotal => 'Tạm tính';

  @override
  String get studentOrderDiscount => 'Giảm giá';

  @override
  String get studentOrderFee => 'Phí';

  @override
  String get studentOrderMethod => 'Phương thức';

  @override
  String get studentOrderMethodQr => 'VietQR';

  @override
  String get studentOrderMethodBank => 'Chuyển khoản';

  @override
  String get studentOrderSelfStudy => 'Tự học';

  @override
  String get studentOrderCreated => 'Tạo đơn';

  @override
  String get studentOrderPaid => 'Đã nhận tiền';

  @override
  String get studentOrderPayBy => 'Hạn thanh toán';

  @override
  String get studentOrderCancelledEvent => 'Huỷ đơn';

  @override
  String get studentOrderContinuePay => 'Thanh toán tiếp';

  @override
  String get studentOrderRefundNeeded =>
      'Tiền về sau hạn, hỗ trợ sẽ hoàn lại cho bạn.';

  @override
  String get studentOrderParentNote => 'Đơn do phụ huynh tạo';

  @override
  String get studentOrderNotFound => 'Không tìm thấy đơn';

  @override
  String get studentOrderCancelDone => 'Đã huỷ đơn';

  @override
  String get studentCoinBuyTitle => 'Mua xu';

  @override
  String get studentCoinBuyHistory => 'Lịch sử mua xu';

  @override
  String get studentCoinBalanceLabel => 'Số dư hiện tại';

  @override
  String get studentCoinPickPackage => 'Chọn gói';

  @override
  String studentCoinBonus(String amount) {
    return '+$amount xu thưởng';
  }

  @override
  String get studentCoinFeatured => 'Phổ biến';

  @override
  String studentCoinDiscount(String percent) {
    return '−$percent%';
  }

  @override
  String get studentCoinPay => 'Thanh toán';

  @override
  String get studentCoinPackagesFailed => 'Không tải được gói xu';

  @override
  String get studentCoinPackagesEmpty => 'Chưa có gói xu';

  @override
  String get studentCoinPurchaseFailed => 'Chưa tạo được lượt mua xu';

  @override
  String get studentCoinStatusCredited => 'Đã cộng';

  @override
  String get studentCoinHistoryEmpty => 'Chưa mua xu lần nào';

  @override
  String get studentCoinHistoryFailed => 'Không tải được lịch sử mua xu';

  @override
  String studentCoinHistoryTotal(String coins, String bonus) {
    return '$coins + $bonus xu';
  }

  @override
  String get studentCoinGiftTitle => 'Tặng xu';

  @override
  String get studentCoinGiftReceiver => 'Người nhận';

  @override
  String get studentCoinGiftPick => 'Chọn người nhận';

  @override
  String get studentCoinGiftChange => 'Đổi';

  @override
  String get studentCoinGiftFriend => 'bạn bè';

  @override
  String get studentCoinGiftAmount => 'Số xu';

  @override
  String studentCoinGiftRemaining(String balance, String left) {
    return 'Số dư $balance xu · còn lại sau khi tặng $left xu';
  }

  @override
  String studentCoinGiftInsufficient(String balance) {
    return 'Không đủ xu, số dư $balance xu';
  }

  @override
  String get studentCoinGiftMessage => 'Lời nhắn';

  @override
  String studentCoinGiftSubmit(String amount) {
    return 'Tặng $amount xu';
  }

  @override
  String studentCoinGiftConfirmTitle(String amount, String name) {
    return 'Tặng $amount xu cho $name?';
  }

  @override
  String get studentCoinGiftConfirmText => 'Không hoàn lại được sau khi tặng.';

  @override
  String get studentCoinGiftConfirm => 'Tặng';

  @override
  String studentCoinGiftDoneTitle(String amount) {
    return 'Đã tặng $amount xu';
  }

  @override
  String studentCoinGiftDoneText(String name) {
    return '$name đã nhận được xu.';
  }

  @override
  String get studentCoinGiftNewBalance => 'Số dư mới';

  @override
  String get studentCoinGiftFailed => 'Chưa tặng được xu';

  @override
  String get studentCoinGiftFriendsEmpty => 'Chưa có bạn bè để tặng';

  @override
  String get studentCoinGiftFriendsFailed => 'Không tải được danh sách bạn bè';

  @override
  String get accountDeleteRowSubtitle => 'Vô hiệu hoá vĩnh viễn tài khoản';

  @override
  String get accountDeleteHeading => 'Xoá tài khoản vĩnh viễn';

  @override
  String get accountDeleteEffectsTitle => 'Điều sẽ xảy ra';

  @override
  String get accountDeleteEffectDisabled =>
      'Tài khoản bị vô hiệu hoá, không đăng nhập lại được.';

  @override
  String get accountDeleteEffectSignedOut =>
      'Bạn bị đăng xuất khỏi mọi thiết bị.';

  @override
  String get accountDeleteEffectContent =>
      'Khoá học đã mua, xu và chứng chỉ không còn truy cập được.';

  @override
  String get accountDeleteEffectTeacherBalance =>
      'Giảng viên cần rút hết số dư ví và chờ yêu cầu rút hoàn tất trước khi xoá.';

  @override
  String get accountDeletePasswordLabel => 'Nhập mật khẩu để xác nhận';

  @override
  String get accountDeleteSubmit => 'Xoá vĩnh viễn';

  @override
  String get accountDeleteConfirmTitle => 'Xoá tài khoản ngay?';

  @override
  String get accountDeleteConfirmBody =>
      'Bạn không tự khôi phục được tài khoản này.';

  @override
  String get accountDeleteKeep => 'Giữ tài khoản';

  @override
  String get accountDeleteConfirmAction => 'Xoá';

  @override
  String get accountDeleteWrongPassword => 'Mật khẩu không đúng';

  @override
  String get accountDeleteHasBalance =>
      'Ví còn số dư hoặc yêu cầu rút tiền đang xử lý. Rút hết trước khi xoá.';

  @override
  String get accountDeleteFailed =>
      'Chưa xoá được tài khoản. Vui lòng thử lại.';

  @override
  String get privacyRowSubtitle => 'Ai xem hồ sơ, tên trên bảng xếp hạng';

  @override
  String get privacyProfileSection => 'Ai xem được hồ sơ';

  @override
  String get privacyProfilePublic => 'Công khai';

  @override
  String get privacyProfilePublicHint => 'Mọi người xem đầy đủ';

  @override
  String get privacyProfileFriends => 'Bạn bè';

  @override
  String get privacyProfileFriendsHint =>
      'Chỉ bạn bè xem đầy đủ, người khác thấy tên và ảnh';

  @override
  String get privacyProfilePrivate => 'Riêng tư';

  @override
  String get privacyProfilePrivateHint => 'Người khác chỉ thấy tên và ảnh';

  @override
  String get privacyProfileHidden => 'Ẩn hoàn toàn';

  @override
  String get privacyProfileHiddenHint => 'Người khác không mở được hồ sơ';

  @override
  String get privacyActivitySection => 'Trạng thái hoạt động';

  @override
  String get privacyActivityEveryone => 'Mọi người';

  @override
  String get privacyActivityFriends => 'Chỉ bạn bè';

  @override
  String get privacyActivityNone => 'Không ai';

  @override
  String get privacyLeaderboardSection => 'Tên trên bảng xếp hạng';

  @override
  String get privacyLeaderboardName => 'Họ tên';

  @override
  String get privacyLeaderboardUsername => 'Tên đăng nhập';

  @override
  String get privacyLeaderboardAnonymous => 'Ẩn danh';

  @override
  String get privacyLeaderboardAnonymousHint => 'Hiện là “Học viên ẩn danh”';

  @override
  String get privacySaved => 'Đã lưu';

  @override
  String get privacySaveFailed => 'Chưa lưu được, đã trả lại lựa chọn cũ';

  @override
  String get privacyLoadFailed => 'Không tải được cài đặt riêng tư';

  @override
  String lessonResumeFrom(String time) {
    return 'Xem tiếp từ $time';
  }

  @override
  String lessonWatchedPercent(int percent) {
    return 'Đã xem $percent%';
  }

  @override
  String get quizNoTimeLimit => 'Không giới hạn';

  @override
  String get quizAnswersHiddenTitle => 'Giáo viên đã ẩn đáp án';

  @override
  String get quizAnswersHiddenBody => 'Bạn chỉ xem được điểm của lần làm này.';

  @override
  String get quizReviewAnswered => 'Đã trả lời';

  @override
  String get quizReviewSkipped => 'Bỏ qua';

  @override
  String get scheduleSessionCancelled => 'Đã huỷ';

  @override
  String get scheduleSessionExtra => 'Đột xuất';

  @override
  String get sessionDetailTitle => 'Buổi học';

  @override
  String get sessionDetailClass => 'Lớp';

  @override
  String get sessionDetailTeacher => 'Giáo viên';

  @override
  String get sessionDetailRoom => 'Phòng';

  @override
  String get sessionDetailTopic => 'Nội dung';

  @override
  String get sessionDetailNotes => 'Ghi chú';

  @override
  String get sessionDetailAttendance => 'Điểm danh';

  @override
  String get sessionDetailNotCheckedIn => 'Chưa điểm danh';

  @override
  String sessionDetailCheckedInAt(String time) {
    return 'Đã check-in $time';
  }

  @override
  String sessionDetailAttendedRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sessionDetailCheckIn => 'Check-in';

  @override
  String get sessionDetailCheckOut => 'Check-out';

  @override
  String get sessionDetailOpenCourse => 'Mở khoá học';

  @override
  String get sessionDetailCheckFailed =>
      'Chưa điểm danh được. Vui lòng thử lại.';

  @override
  String get sessionDetailCheckClosed => 'Buổi này đã đóng điểm danh';

  @override
  String get sessionDetailCheckOtherDay => 'Chỉ điểm danh được trong ngày học';

  @override
  String get accountPasswordShow => 'Hiện mật khẩu';

  @override
  String get accountPasswordHide => 'Ẩn mật khẩu';

  @override
  String get studentCartTitle => 'Giỏ hàng';

  @override
  String studentCartTitleCount(int count) {
    return 'Giỏ hàng ($count)';
  }

  @override
  String get studentCartClearTooltip => 'Xoá hết';

  @override
  String get studentCartRemoveTooltip => 'Xoá khỏi giỏ';

  @override
  String get studentCartChangeClass => 'Đổi lớp';

  @override
  String get studentCartPickClass => 'Chọn lớp';

  @override
  String get studentCartNoClass => 'Chưa chọn lớp';

  @override
  String get studentCartSelfPaced => 'Tự học';

  @override
  String studentCartTotalCount(int count) {
    return 'Tổng $count khoá';
  }

  @override
  String studentCartNeedClass(int count) {
    return 'Chọn lớp cho $count khoá';
  }

  @override
  String get studentCartCheckout => 'Thanh toán';

  @override
  String get studentCartClearTitle => 'Xoá hết giỏ hàng?';

  @override
  String studentCartClearBody(int count) {
    return '$count khoá sẽ bị bỏ khỏi giỏ.';
  }

  @override
  String get studentCartClearConfirm => 'Xoá hết';

  @override
  String get studentCartEmptyTitle => 'Giỏ hàng trống';

  @override
  String get studentCartEmptyBody => 'Thêm khoá học để thanh toán một lần.';

  @override
  String get studentCartLoadError => 'Không tải được giỏ hàng';

  @override
  String get studentCartRemoved => 'Đã xoá khỏi giỏ';

  @override
  String get studentCartActionFailed =>
      'Chưa cập nhật được giỏ hàng. Thử lại nhé.';

  @override
  String get studentCartAdded => 'Đã thêm vào giỏ';

  @override
  String get studentCartView => 'Xem giỏ';

  @override
  String get studentCartAlreadyEnrolled => 'Bạn đã ghi danh khoá này';

  @override
  String get studentCartParentBlocked =>
      'Tài khoản phụ huynh không mua được ở đây';

  @override
  String get studentCartTooltip => 'Giỏ hàng';

  @override
  String studentCartTooltipCount(int count) {
    return 'Giỏ hàng, $count khoá';
  }

  @override
  String get studentCourseAddToCart => 'Thêm vào giỏ';

  @override
  String get studentCourseBuyNow => 'Mua ngay';

  @override
  String get studentCourseReport => 'Báo cáo';

  @override
  String get studentClassPickerTitle => 'Chọn lớp học';

  @override
  String studentClassPickerSubtitle(String course, int count) {
    return '$course · $count lớp đang mở';
  }

  @override
  String studentClassPickerSeats(int count) {
    return 'Còn $count chỗ';
  }

  @override
  String get studentClassPickerOpen => 'Còn chỗ';

  @override
  String get studentClassPickerFull => 'Hết chỗ';

  @override
  String get studentClassPickerJoined => 'Đã vào lớp';

  @override
  String studentClassPickerFrom(String date) {
    return 'từ $date';
  }

  @override
  String get studentClassPickerContinue => 'Tiếp tục';

  @override
  String get studentClassPickerEmptyTitle => 'Chưa có lớp đang mở';

  @override
  String get studentClassPickerEmptyBody => 'Khoá này hiện không nhận đăng ký.';

  @override
  String get studentClassPickerLoadError => 'Không tải được danh sách lớp';

  @override
  String get studentClassFull => 'Lớp đã hết chỗ. Hãy chọn lớp khác.';

  @override
  String get studentClassNotOpen => 'Lớp không còn mở. Hãy chọn lớp khác.';

  @override
  String get studentCheckoutTitle => 'Xác nhận đơn';

  @override
  String get studentCheckoutCourses => 'Khoá học';

  @override
  String get studentCheckoutEdit => 'Sửa';

  @override
  String studentCheckoutClass(String name) {
    return 'Lớp $name';
  }

  @override
  String get studentCheckoutVoucherLabel => 'Mã giảm giá';

  @override
  String get studentCheckoutVoucherHint => 'Nhập mã';

  @override
  String get studentCheckoutVoucherApply => 'Áp dụng';

  @override
  String get studentCheckoutVoucherRemove => 'Bỏ';

  @override
  String get studentCheckoutVoucherPick => 'Chọn từ kho voucher';

  @override
  String studentCheckoutVoucherApplied(String amount) {
    return 'Đã áp dụng: giảm $amount';
  }

  @override
  String get studentCheckoutVoucherNotFound => 'Mã không tồn tại';

  @override
  String get studentCheckoutVoucherExpired => 'Mã đã hết hạn';

  @override
  String get studentCheckoutVoucherNotStarted => 'Mã chưa đến ngày dùng';

  @override
  String get studentCheckoutVoucherInactive => 'Mã đang tạm tắt';

  @override
  String get studentCheckoutVoucherPoints =>
      'Mã đổi điểm không dùng khi mua khoá';

  @override
  String studentCheckoutVoucherMin(String amount) {
    return 'Đơn tối thiểu $amount';
  }

  @override
  String get studentCheckoutVoucherUsedUp => 'Mã đã hết lượt';

  @override
  String get studentCheckoutVoucherFirstOrder => 'Mã chỉ dùng cho đơn đầu tiên';

  @override
  String get studentCheckoutNote => 'Ghi chú';

  @override
  String get studentCheckoutNoteHint => 'Không bắt buộc';

  @override
  String get studentCheckoutPayWith => 'Thanh toán bằng';

  @override
  String get studentCheckoutQr => 'Quét mã VietQR';

  @override
  String get studentCheckoutQrSub => 'Mở app ngân hàng và quét';

  @override
  String get studentCheckoutBank => 'Chuyển khoản thủ công';

  @override
  String get studentCheckoutBankSub => 'Nhập số tài khoản và nội dung';

  @override
  String get studentCheckoutSubtotal => 'Tạm tính';

  @override
  String get studentCheckoutDiscount => 'Giảm giá';

  @override
  String get studentCheckoutTotal => 'Tổng thanh toán';

  @override
  String get studentCheckoutTotalShort => 'Tổng';

  @override
  String get studentCheckoutPlace => 'Đặt hàng';

  @override
  String get studentCheckoutPlacing => 'Đang tạo đơn';

  @override
  String get studentCheckoutInProgress =>
      'Bạn đang có đơn chờ thanh toán cho khoá này. Mở trong Đơn hàng của tôi.';

  @override
  String get studentCheckoutVerifying =>
      'Đơn trước đang được đối soát. Thử lại sau nhé.';

  @override
  String get studentCheckoutNotForSale => 'Có khoá trong đơn đã ngừng bán';

  @override
  String get studentCheckoutFailed => 'Chưa tạo được đơn. Thử lại nhé.';

  @override
  String get studentVoucherHubTitle => 'Voucher';

  @override
  String get studentVoucherHubPublic => 'Công khai';

  @override
  String get studentVoucherHubSaved => 'Đã lưu';

  @override
  String studentVoucherHubSavedCount(int count) {
    return 'Đã lưu ($count)';
  }

  @override
  String get studentVoucherHubSave => 'Lưu';

  @override
  String get studentVoucherHubSavedChip => 'Đã lưu';

  @override
  String get studentVoucherHubUnsaveTooltip => 'Bỏ lưu';

  @override
  String get studentVoucherHubUse => 'Dùng ngay';

  @override
  String studentVoucherHubMax(String amount) {
    return 'tối đa $amount';
  }

  @override
  String get studentVoucherHubOff => 'giảm';

  @override
  String get studentVoucherHubPointsUnit => 'điểm';

  @override
  String get studentVoucherHubAnyOrder => 'Mọi đơn';

  @override
  String studentVoucherHubMinOrder(String amount) {
    return 'Đơn từ $amount';
  }

  @override
  String get studentVoucherHubFirstOrder => 'Đơn đầu tiên';

  @override
  String studentVoucherHubLeft(int count) {
    return 'Còn $count lượt';
  }

  @override
  String studentVoucherHubEnds(String date) {
    return 'Hết hạn $date';
  }

  @override
  String get studentVoucherHubRemoved => 'Voucher không còn tồn tại';

  @override
  String get studentVoucherHubPublicEmpty => 'Chưa có voucher công khai';

  @override
  String get studentVoucherHubSavedEmpty => 'Chưa lưu voucher nào';

  @override
  String get studentVoucherHubSavedEmptyBody =>
      'Lưu voucher ở tab Công khai để dùng khi mua.';

  @override
  String get studentVoucherHubLoadError => 'Không tải được voucher';

  @override
  String get studentVoucherHubSavedDone => 'Đã lưu voucher';

  @override
  String get studentVoucherHubUnsavedDone => 'Đã bỏ lưu voucher';

  @override
  String get studentVoucherHubNotRemovable =>
      'Voucher được cấp riêng cho bạn nên không bỏ lưu được.';

  @override
  String get studentVoucherHubActionFailed =>
      'Chưa cập nhật được voucher. Thử lại nhé.';

  @override
  String get studentLessonTrial => 'Học thử';

  @override
  String get studentLessonLockNotEnrolled => 'Ghi danh để mở bài';

  @override
  String get studentLessonLockPrevious => 'Học xong bài trước để mở';

  @override
  String get studentLessonPreviewNote => 'Đang xem thử, không lưu tiến độ.';

  @override
  String get studentLessonPreviewEmpty => 'Bài này chưa có nội dung xem thử.';

  @override
  String get studentCodeTabProblem => 'Đề bài';

  @override
  String get studentCodeTabCode => 'Code';

  @override
  String studentCodeAutoSaved(String time) {
    return 'Tự lưu $time';
  }

  @override
  String get studentCodeFontSize => 'Cỡ chữ';

  @override
  String get studentCodeLanguage => 'Ngôn ngữ';

  @override
  String get studentCodeRunSamples => 'Chạy thử';

  @override
  String get studentCodeRunning => 'Đang chạy';

  @override
  String get studentCodeSubmit => 'Nộp bài';

  @override
  String get studentCodeCustomInput => 'Chạy với input riêng';

  @override
  String get studentCodeCustomInputHint => 'Nhập input…';

  @override
  String get studentCodeRunCustom => 'Chạy';

  @override
  String studentCodeSampleSummary(int passed, int total) {
    return 'Chạy thử · $passed/$total mẫu đúng';
  }

  @override
  String studentCodeSampleLabel(int n) {
    return 'Mẫu $n';
  }

  @override
  String get studentCodeTime => 'Thời gian';

  @override
  String get studentCodeMemory => 'Bộ nhớ';

  @override
  String get studentCodeInput => 'Input';

  @override
  String get studentCodeExpected => 'Mong đợi';

  @override
  String get studentCodeActual => 'Thực tế';

  @override
  String get studentCodeOutput => 'Output';

  @override
  String get studentCodeOutputEmpty => '(không có output)';

  @override
  String get studentCodeCompileError => 'Lỗi biên dịch';

  @override
  String get studentCodeLeaveTitle => 'Thoát khi chưa nộp?';

  @override
  String get studentCodeLeaveMessage =>
      'Code được lưu trên máy này, chưa được chấm.';

  @override
  String get studentCodeLeaveStay => 'Ở lại';

  @override
  String get studentCodeLeaveExit => 'Thoát';

  @override
  String studentCodeLimits(int time, int memory) {
    return 'Giới hạn $time giây · $memory MB';
  }

  @override
  String get studentCodeExamples => 'Ví dụ';

  @override
  String studentCodeDueAt(String time) {
    return 'Hạn $time';
  }

  @override
  String get studentCodeStartWork => 'Làm bài';

  @override
  String get studentCodeNoLanguage => 'Bài này không có ngôn ngữ chấm tự động.';

  @override
  String get studentCodeLoadFailed => 'Không tải được đề bài';

  @override
  String get studentCodeLastResult => 'Xem lần nộp gần nhất';

  @override
  String get studentCodeErrJudgeBusy =>
      'Bài trước đang được chấm, chờ chút rồi gửi lại.';

  @override
  String get studentCodeErrJudgeUnavailable =>
      'Máy chấm đang bận, bài chưa được tính. Thử lại sau.';

  @override
  String get studentCodeErrDeadline => 'Bài tập đã quá hạn nộp.';

  @override
  String get studentCodeErrLateClosed => 'Đã hết thời gian nộp muộn.';

  @override
  String get studentCodeErrLanguage =>
      'Ngôn ngữ này không được phép cho bài này.';

  @override
  String get studentCodeErrNoTests =>
      'Bài chưa có test để chấm, hãy báo giáo viên.';

  @override
  String get studentCodeErrInvalidCode => 'Code trống hoặc quá dài.';

  @override
  String get studentCodeErrArchived => 'Lớp đã lưu trữ, không nộp thêm được.';

  @override
  String get studentCodeErrPartnerLocked => 'Nội dung đang tạm khoá.';

  @override
  String get studentCodeErrLessonLocked => 'Bạn chưa được làm bài này.';

  @override
  String get studentCodeErrNotFound => 'Không tìm thấy bài.';

  @override
  String get studentCodeErrContestEnded => 'Đã hết thời gian làm bài.';

  @override
  String get studentCodeErrContestNotJoined => 'Bạn chưa đăng ký cuộc thi.';

  @override
  String get studentCodeErrContestNotActive =>
      'Cuộc thi không trong thời gian làm bài.';

  @override
  String get studentCodeErrRateLimited => 'Thao tác quá nhanh, chờ một lát.';

  @override
  String get studentCodeErrNetwork => 'Mất kết nối, kiểm tra mạng rồi thử lại.';

  @override
  String get studentCodeErrSession => 'Phiên đăng nhập hết hạn.';

  @override
  String get studentCodeErrUnknown => 'Có lỗi xảy ra, thử lại sau.';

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
  String get studentCodeVerdictPending => 'Đang chấm';

  @override
  String get studentCodeVerdictJudgeUnavailable => 'Máy chấm lỗi';

  @override
  String get studentCodeVerdictNoTests => 'Chưa có test';

  @override
  String get studentCodeVerdictUnknown => 'Không rõ';

  @override
  String get studentCodeTestPassed => 'Đạt';

  @override
  String get studentCodeTestFailed => 'Sai';

  @override
  String get studentCodeTestTimeout => 'Quá giờ';

  @override
  String get studentCodeTestMemory => 'Quá bộ nhớ';

  @override
  String get studentCodeTestRuntime => 'Lỗi chạy';

  @override
  String get studentCodeTestCompile => 'Lỗi biên dịch';

  @override
  String get studentCodeTestNotRun => 'Chưa chạy';

  @override
  String get studentCodeResultTitle => 'Kết quả nộp';

  @override
  String studentCodeResultSubtitle(String language, String time) {
    return '$language · nộp lúc $time';
  }

  @override
  String get studentCodeStatScore => 'Điểm';

  @override
  String get studentCodeStatPassed => 'Test đạt';

  @override
  String get studentCodeStatSlowest => 'Lâu nhất';

  @override
  String studentCodeLatePenalty(int percent) {
    return 'Nộp trễ −$percent%';
  }

  @override
  String get studentCodeTestcases => 'Testcase';

  @override
  String studentCodeTestTitle(int n) {
    return 'Test $n';
  }

  @override
  String get studentCodeTestHidden => 'Test ẩn';

  @override
  String studentCodeMs(int ms) {
    return '$ms ms';
  }

  @override
  String get studentCodeCompileOutput => 'Compile output';

  @override
  String get studentCodeCompileNote => 'Không chấm được, sửa lỗi rồi nộp lại.';

  @override
  String get studentCodeJudging => 'Đang chấm…';

  @override
  String get studentCodeJudgingHint => 'Thường xong dưới 10 giây.';

  @override
  String get studentCodeJudgingSlow =>
      'Chưa có kết quả. Xem lại trong lịch sử nộp sau ít phút.';

  @override
  String get studentCodeJudgeUnavailableNote =>
      'Máy chấm lỗi, bài chưa được tính. Nộp lại sau.';

  @override
  String get studentCodeEditCode => 'Sửa code';

  @override
  String get studentCodeLessonPassed => 'Đạt yêu cầu';

  @override
  String get studentCodeLessonNotPassed => 'Chưa đạt yêu cầu';

  @override
  String get studentCodeHistoryTitle => 'Lịch sử nộp';

  @override
  String get studentCodeHistoryBest => 'Điểm cao nhất';

  @override
  String get studentCodeHistoryCount => 'Lần nộp';

  @override
  String studentCodeHistoryTests(int passed, int total) {
    return '$passed/$total test';
  }

  @override
  String studentCodeHistoryLate(int percent) {
    return 'trễ −$percent%';
  }

  @override
  String get studentCodeHistoryEmpty => 'Chưa nộp lần nào';

  @override
  String studentCodeHistoryItemTitle(String time) {
    return 'Lần nộp $time';
  }

  @override
  String get studentCodeViewResult => 'Xem kết quả';

  @override
  String get studentCodeOpenInEditor => 'Mở trong editor';

  @override
  String get studentCodeCopy => 'Sao chép code';

  @override
  String get studentCodeCopied => 'Đã sao chép';

  @override
  String studentCodePoints(int score) {
    return '$score điểm';
  }

  @override
  String get studentCodeRoomDuration => 'Thời gian làm';

  @override
  String get studentCodeRoomMinutes => 'phút';

  @override
  String get studentCodeRoomProblems => 'Đề';

  @override
  String get studentCodeRoomMaxScore => 'Điểm tối đa';

  @override
  String get studentCodeRoomRules => 'Luật thi';

  @override
  String get studentCodeRoomRule1 =>
      'Đồng hồ chạy từ lúc bấm Bắt đầu, không tạm dừng.';

  @override
  String get studentCodeRoomRule2 =>
      'Nộp nhiều lần, lấy lần điểm cao nhất mỗi đề.';

  @override
  String get studentCodeRoomRule3 => 'Hết giờ thì bài tự kết thúc.';

  @override
  String get studentCodeRoomStart => 'Bắt đầu';

  @override
  String get studentCodeRoomTimeLeft => 'Thời gian còn lại';

  @override
  String get studentCodeRoomScore => 'Điểm hiện tại';

  @override
  String get studentCodeRoomProblemList => 'Đề thi';

  @override
  String get studentCodeRoomSolved => 'Đã đạt';

  @override
  String get studentCodeRoomNotSubmitted => 'Chưa nộp';

  @override
  String studentCodeRoomProblemMeta(
    String difficulty,
    int points,
    int time,
    int memory,
  ) {
    return '$difficulty · $points điểm · $time s · $memory MB';
  }

  @override
  String get studentCodeDifficultyEasy => 'Dễ';

  @override
  String get studentCodeDifficultyMedium => 'Trung bình';

  @override
  String get studentCodeDifficultyHard => 'Khó';

  @override
  String get studentCodeRoomFinish => 'Kết thúc bài thi';

  @override
  String get studentCodeRoomFinishTitle => 'Kết thúc bài thi?';

  @override
  String studentCodeRoomFinishMessage(String time, int count) {
    return 'Còn $time và $count đề chưa nộp. Sau khi kết thúc không nộp thêm được.';
  }

  @override
  String studentCodeRoomFinishMessageAll(String time) {
    return 'Còn $time. Sau khi kết thúc không nộp thêm được.';
  }

  @override
  String get studentCodeRoomContinue => 'Làm tiếp';

  @override
  String get studentCodeRoomFinishConfirm => 'Kết thúc';

  @override
  String get studentCodeRoomTimeUp => 'Hết giờ làm bài';

  @override
  String get studentCodeRoomFinished => 'Bạn đã kết thúc bài thi';

  @override
  String get studentCodeRoomEnter => 'Vào phòng thi';

  @override
  String get studentCodeAssignmentNotSubmitted => 'Chưa nộp bài';

  @override
  String studentCodeAssignmentSubmittedAt(String time) {
    return 'Đã nộp lúc $time';
  }

  @override
  String get studentCodeQuickKeys => 'Ký tự nhanh';

  @override
  String studentCodeInsertKey(String key) {
    return 'Chèn $key';
  }

  @override
  String get studentCodeOutputCollapse => 'Thu gọn';

  @override
  String get studentCodeOutputExpand => 'Mở rộng';

  @override
  String get studentCodeOutputClose => 'Đóng kết quả';

  @override
  String get teacherArticleBold => 'Đậm';

  @override
  String get teacherArticleItalic => 'Nghiêng';

  @override
  String get teacherArticleHeading => 'Tiêu đề';

  @override
  String get teacherArticleBullets => 'Danh sách';

  @override
  String get teacherArticleNumbers => 'Danh sách số';

  @override
  String get teacherArticleLink => 'Chèn link';

  @override
  String get teacherArticleImage => 'Chèn ảnh';

  @override
  String get teacherArticleCode => 'Khối code';

  @override
  String get teacherArticleCompose => 'Soạn';

  @override
  String get teacherArticlePreview => 'Xem trước';

  @override
  String get teacherArticleHelper => 'Chọn chữ rồi bấm nút định dạng';

  @override
  String get teacherArticleInsert => 'Chèn';

  @override
  String get teacherArticleUrlInvalid => 'Nhập link http(s)';

  @override
  String get teacherArticleEmpty => 'Chưa có nội dung.';

  @override
  String get teacherArticleImageFailed => 'Không hiển thị được ảnh';

  @override
  String get teacherContentArticleHint => 'Văn bản có ảnh, code';

  @override
  String get teacherContentVideoHint => 'Tải video hoặc dán link';

  @override
  String get teacherContentQuizHint => 'Câu hỏi trắc nghiệm';

  @override
  String get teacherContentExerciseHint => 'Bài code hoặc tự luận';

  @override
  String get teacherContentLivestreamHint => 'Buổi học trực tiếp';

  @override
  String get teacherAttachTitle => 'Tài liệu';

  @override
  String teacherAttachTitleCount(int count) {
    return 'Tài liệu ($count)';
  }

  @override
  String get teacherAttachEmpty => 'Chưa có tài liệu.';

  @override
  String get teacherAttachUpload => 'Tải lên tài liệu';

  @override
  String get teacherAttachUploading => 'Đang tải lên…';

  @override
  String get teacherAttachActions => 'Thao tác tài liệu';

  @override
  String get teacherAttachOpen => 'Mở';

  @override
  String get teacherAttachOpenFailed => 'Không mở được tệp';

  @override
  String get teacherAttachPickFailed => 'Không đọc được tệp';

  @override
  String get teacherAttachDismiss => 'Bỏ';

  @override
  String get teacherAttachDeleteTitle => 'Xoá tài liệu?';

  @override
  String teacherAttachDeleteBody(String name) {
    return '\"$name\" sẽ bị gỡ khỏi bài học.';
  }

  @override
  String get teacherAttachTypeError =>
      'Chỉ nhận PDF, docx, xlsx, pptx, zip, txt, png, jpg';

  @override
  String get teacherAttachSizeError => 'Tệp lớn hơn 4 MB';

  @override
  String get teacherAttachNotOwner => 'Chỉ chủ khoá học được sửa tài liệu';

  @override
  String get teacherEvalTitle => 'Đánh giá AI';

  @override
  String get teacherEvalIntro =>
      'Chấm mức tập trung, tương tác của từng học viên và báo phụ huynh khi có rủi ro.';

  @override
  String get teacherEvalRun => 'Đánh giá buổi học';

  @override
  String get teacherEvalRunning => 'Đang đánh giá học viên…';

  @override
  String get teacherEvalRunningHint => 'Có thể mất khoảng một phút.';

  @override
  String get teacherEvalNone => 'Không có học viên đủ thời gian để đánh giá.';

  @override
  String get teacherEvalStudents => 'Học viên';

  @override
  String teacherEvalSeeAll(int count) {
    return 'Xem tất cả $count';
  }

  @override
  String get teacherEvalAvg => 'điểm TB';

  @override
  String get teacherEvalHighRisk => 'rủi ro cao';

  @override
  String get teacherEvalNotified => 'PH đã báo';

  @override
  String teacherEvalParentsNotified(int count) {
    return 'Đã báo $count phụ huynh';
  }

  @override
  String get teacherEvalRiskHigh => 'Rủi ro cao';

  @override
  String get teacherEvalRiskMedium => 'Trung bình';

  @override
  String get teacherEvalRiskLow => 'Thấp';

  @override
  String teacherEvalScore(int score) {
    return '$score điểm';
  }

  @override
  String get teacherEvalStrengths => 'Điểm mạnh';

  @override
  String get teacherEvalImprove => 'Cần cải thiện';

  @override
  String get teacherEvalNotEnded => 'Buổi học chưa kết thúc';

  @override
  String get teacherErrorRateLimited =>
      'Thao tác quá nhanh, thử lại sau ít giây';

  @override
  String get teacherLiveRecSection => 'Bản ghi';

  @override
  String get teacherLiveRecAuto => 'Tự động';

  @override
  String get teacherLiveRecActions => 'Thao tác bản ghi';

  @override
  String get teacherLiveRecImport => 'Nhập về kho';

  @override
  String get teacherLiveRecImporting => 'Đang nhập';

  @override
  String get teacherLiveRecImportDone => 'Đã nhập kho';

  @override
  String get teacherLiveRecImportFailed => 'Nhập lỗi';

  @override
  String get teacherLiveRecImportStarted => 'Đang nhập về kho ở nền';

  @override
  String get teacherLiveRecImported => 'Bản ghi đã có trong kho';

  @override
  String get teacherLiveRecImportBusy =>
      'Đang nhập quá nhiều bản ghi, thử lại sau';

  @override
  String get teacherLiveRecImportPendingError => 'Không xoá được khi đang nhập';

  @override
  String get teacherLiveRecLimit => 'Buổi này đã đủ số bản ghi';

  @override
  String get teacherLiveRecAddLink => 'Thêm link ngoài';

  @override
  String get teacherLiveRecAddTitle => 'Thêm bản ghi ngoài';

  @override
  String get teacherLiveRecUrl => 'Link video';

  @override
  String get teacherLiveRecPartField => 'Phần (không bắt buộc)';

  @override
  String get teacherLiveRecPartError => 'Phần từ 1 đến 100';

  @override
  String get teacherLiveRecAddAction => 'Thêm';

  @override
  String get teacherLiveRecDeleteTitle => 'Xoá bản ghi?';

  @override
  String teacherLiveRecDeleteBody(String name) {
    return '\"$name\" sẽ bị gỡ khỏi buổi học.';
  }

  @override
  String get teacherGradeLockedTitle => 'Đã chốt điểm';

  @override
  String get teacherGradeLockedHint => 'Không sửa được điểm và cột.';

  @override
  String teacherGradeLockedAt(String time) {
    return '$time · không sửa được';
  }

  @override
  String get teacherGradeLockedError => 'Sổ điểm đã chốt, không sửa được';

  @override
  String get teacherClassSubstitute => 'Dạy thay';

  @override
  String get teacherClassSubstituteSection => 'Dạy thay';

  @override
  String teacherClassOpensAt(String time) {
    return 'Mở lúc $time';
  }

  @override
  String get teacherWalletTabPending => 'Đơn chờ';

  @override
  String teacherWalletTabPendingCount(int count) {
    return 'Đơn chờ ($count)';
  }

  @override
  String get teacherWalletNoPending => 'Không có đơn chờ';

  @override
  String get teacherWalletNoPendingMessage =>
      'Đơn đã đặt nhưng chưa thanh toán xong sẽ hiện ở đây.';

  @override
  String get teacherWalletPendingNote => 'Chưa cộng vào số dư.';

  @override
  String get teacherWalletStatusProcessing => 'Đối soát';

  @override
  String get teacherWalletDirIn => 'Tiền vào';

  @override
  String teacherWalletFeeLine(String amount) {
    return 'phí $amount';
  }

  @override
  String teacherWalletFeeBackLine(String amount) {
    return 'trả phí $amount';
  }

  @override
  String studentPayOrderCourses(String count) {
    return '$count khoá';
  }

  @override
  String get parentBuyTitle => 'Mua khoá cho con';

  @override
  String get parentBuyForChildCta => 'Mua cho con';

  @override
  String parentBuyFor(String name) {
    return 'Mua cho $name';
  }

  @override
  String get parentBuyPickChild => 'Mua cho con nào?';

  @override
  String get parentBuyChange => 'Đổi';

  @override
  String parentBuySelectedCourses(int count, int max) {
    return 'Khoá đã chọn ($count/$max)';
  }

  @override
  String get parentBuyNoCourse => 'Chưa chọn khoá nào.';

  @override
  String get parentBuyAddCourse => 'Thêm khoá';

  @override
  String get parentBuyAlreadyAdded => 'Đã thêm';

  @override
  String get parentBuySearchHint => 'Tìm tên khoá học';

  @override
  String get parentBuySearchIdle => 'Nhập tên khoá để tìm';

  @override
  String get parentBuySearchEmpty => 'Không có khoá phù hợp';

  @override
  String get parentBuyRemoveCourse => 'Bỏ khoá';

  @override
  String get parentBuySelfPaced => 'Tự học';

  @override
  String get parentBuyClassMissing => 'Chưa chọn lớp';

  @override
  String get parentBuyPickClass => 'Chọn lớp';

  @override
  String get parentBuyChangeClass => 'Đổi lớp';

  @override
  String get parentBuyPickClassTitle => 'Chọn lớp học';

  @override
  String get parentBuyPickClassConfirm => 'Chọn lớp';

  @override
  String get parentBuyClose => 'Đóng';

  @override
  String get parentBuyNoOpenClass => 'Chưa có lớp đang mở';

  @override
  String get parentBuyNoOpenClassHint => 'Khoá này hiện không nhận đăng ký.';

  @override
  String parentBuyClassFrom(String date) {
    return 'từ $date';
  }

  @override
  String get parentBuyClassFull => 'Hết chỗ';

  @override
  String parentBuyClassSeats(int count) {
    return 'Còn $count chỗ';
  }

  @override
  String get parentBuyCouponLabel => 'Mã giảm giá';

  @override
  String get parentBuyCouponPlaceholder => 'Nhập mã';

  @override
  String get parentBuyCouponApply => 'Áp dụng';

  @override
  String parentBuyCouponApplied(String code) {
    return 'Mã $code';
  }

  @override
  String get parentBuyCouponHint => 'Xét theo tài khoản của con khi tạo đơn';

  @override
  String get parentBuyCouponRemove => 'Bỏ';

  @override
  String get parentBuyDiscountAtCheckout => 'Tính khi tạo đơn';

  @override
  String get parentBuyNoteLabel => 'Ghi chú';

  @override
  String get parentBuyNoteHint => 'Không bắt buộc';

  @override
  String parentBuyMissingClass(int count) {
    return 'Chọn lớp cho $count khoá';
  }

  @override
  String parentBuyTotalCourses(int count) {
    return 'Tổng $count khoá';
  }

  @override
  String get parentBuyCreateOrder => 'Tạo đơn';

  @override
  String get parentBuyEnrolledFree => 'Đã đăng ký khoá cho con.';

  @override
  String get parentBuyCancelOrder => 'Huỷ đơn';

  @override
  String get parentBuyCancelOrderTitle => 'Huỷ đơn này?';

  @override
  String parentBuyCancelOrderContent(String orderNumber) {
    return 'Đơn $orderNumber sẽ bị huỷ. Bạn có thể mua lại sau.';
  }

  @override
  String get parentBuyOrderCancelled => 'Đã huỷ đơn.';

  @override
  String parentBuyOrderedByParent(String date) {
    return 'Phụ huynh đặt · $date';
  }

  @override
  String get parentBuyErrorNoPermission =>
      'Con chưa cho phép bạn thanh toán hộ. Nhờ con bật quyền \"Thanh toán\" cho phụ huynh.';

  @override
  String get parentBuyErrorEnrolled => 'Con đã học khoá này rồi.';

  @override
  String get parentBuyErrorOrderOpen =>
      'Con đang có đơn chưa thanh toán cho khoá này. Thanh toán đơn đó ở tab Học phí.';

  @override
  String get parentBuyErrorClassRequired =>
      'Khoá này học theo lớp. Hãy chọn lớp cho con.';

  @override
  String get parentBuyErrorClassFull =>
      'Lớp đã chọn vừa hết chỗ. Hãy chọn lớp khác.';

  @override
  String get parentBuyErrorClassNotOpen =>
      'Lớp đã chọn không còn mở đăng ký. Hãy chọn lớp khác.';

  @override
  String get parentBuyErrorScheduleConflict =>
      'Lớp này trùng giờ với lịch học của con. Hãy chọn lớp khác.';

  @override
  String get parentBuyErrorCoupon =>
      'Mã giảm giá không hợp lệ hoặc con không dùng được mã này.';

  @override
  String get parentBuyErrorCouponUsed =>
      'Mã giảm giá đã hết lượt dùng của con.';

  @override
  String get parentBuyErrorCouponFirstOrder =>
      'Mã này chỉ áp dụng cho đơn đầu tiên của con.';

  @override
  String get parentBuyErrorNotForSale => 'Có khoá trong đơn đã ngừng bán.';

  @override
  String get parentBuyErrorInProgress =>
      'Đơn trước vẫn đang được tạo. Vui lòng chờ giây lát.';

  @override
  String get parentBuyErrorIdempotencyMismatch =>
      'Yêu cầu trùng với lần gửi trước nhưng khác nội dung. Hãy tải lại rồi đặt đơn lần nữa.';

  @override
  String get parentBuyErrorVerifying =>
      'Đơn đang được đối chiếu với ngân hàng. Vui lòng kiểm tra lại sau ít phút.';

  @override
  String get parentBuyErrorNotPurchaser =>
      'Bạn chỉ huỷ được đơn do chính bạn mua cho con.';

  @override
  String get parentBuyErrorNotCancellable => 'Đơn này không còn huỷ được.';

  @override
  String get parentBuyErrorValidation => 'Hãy chọn từ 1 đến 10 khoá hợp lệ.';

  @override
  String get parentBuyErrorGeneric => 'Chưa xử lý được đơn, vui lòng thử lại.';

  @override
  String get parentChildrenRequestsTitle => 'Yêu cầu';

  @override
  String parentLinkPendingSentOn(String date) {
    return 'Gửi $date · chờ con xác nhận';
  }

  @override
  String parentLinkRejectedOn(String date) {
    return 'Bị từ chối $date';
  }

  @override
  String parentLinkCancelledOn(String date) {
    return 'Đã huỷ $date';
  }

  @override
  String get parentLinkStatusRejected => 'Bị từ chối';

  @override
  String get parentLinkStatusCancelled => 'Đã huỷ';

  @override
  String get parentLinkResend => 'Gửi lại';

  @override
  String get parentLearnSessionEvalsHint => 'Nhận xét AI sau mỗi buổi';

  @override
  String get parentLearnLiveHint => 'Đang phát, sắp tới, đã học';

  @override
  String get parentEvalListTitle => 'Đánh giá buổi học';

  @override
  String get parentEvalDetailTitle => 'Đánh giá buổi';

  @override
  String parentEvalTotal(int count) {
    return '$count buổi đã đánh giá';
  }

  @override
  String get parentEvalAverage => 'Điểm TB';

  @override
  String get parentEvalNeedsAttention => 'Rủi ro cao';

  @override
  String get parentEvalUnread => 'Chưa xem';

  @override
  String get parentEvalRecent => 'Gần đây';

  @override
  String get parentEvalEmpty =>
      'Chưa có đánh giá. Đánh giá có sau khi con học xong một buổi video hoặc livestream.';

  @override
  String get parentEvalLoadMore => 'Xem thêm';

  @override
  String get parentEvalUntitled => 'Buổi học';

  @override
  String get parentEvalSourceVideo => 'Video';

  @override
  String get parentEvalSourceLive => 'Livestream';

  @override
  String get parentEvalRiskHigh => 'Rủi ro cao';

  @override
  String get parentEvalRiskMedium => 'Trung bình';

  @override
  String get parentEvalRiskLow => 'Thấp';

  @override
  String get parentEvalRiskShortHigh => 'Cao';

  @override
  String get parentEvalRiskShortMedium => 'TB';

  @override
  String get parentEvalOverall => 'Điểm tổng';

  @override
  String get parentEvalRisk => 'Rủi ro';

  @override
  String get parentEvalMinutes => 'Phút học';

  @override
  String get parentEvalComponents => 'Thành phần';

  @override
  String get parentEvalFocus => 'Tập trung';

  @override
  String get parentEvalEngagement => 'Tương tác';

  @override
  String get parentEvalComprehension => 'Hiểu bài';

  @override
  String get parentEvalDiscipline => 'Kỷ luật';

  @override
  String get parentEvalHidden => 'Ẩn';

  @override
  String get parentEvalComment => 'Nhận xét';

  @override
  String get parentEvalParentActions => 'Gợi ý cho phụ huynh';

  @override
  String get parentEvalMetrics => 'Chỉ số';

  @override
  String get parentEvalLateEarly => 'Vào trễ / ra sớm';

  @override
  String parentEvalLateEarlyValue(int late, int early) {
    return '$late / $early phút';
  }

  @override
  String get parentEvalChatMessages => 'Tin nhắn chat';

  @override
  String get parentEvalRewinds => 'Số lần tua lại';

  @override
  String get parentEvalPauses => 'Số lần tạm dừng';

  @override
  String get parentEvalTabSwitches => 'Số lần rời tab';

  @override
  String get parentEvalNoteLabel => 'Lời nhắn cho con';

  @override
  String get parentEvalNotePlaceholder => 'Động viên hoặc nhắc con';

  @override
  String get parentEvalNoteHint => 'Con nhận được thông báo khi bạn lưu';

  @override
  String get parentEvalNoteSaving => 'Đang lưu…';

  @override
  String parentEvalNoteSavedAt(String time) {
    return 'Đã lưu $time';
  }

  @override
  String parentEvalNoteTooLong(int max) {
    return 'Lời nhắn tối đa $max ký tự.';
  }

  @override
  String get parentEvalRegenerate => 'Tạo lại đánh giá';

  @override
  String get parentEvalRegenerateLimitedButton => 'Thử lại sau ít phút';

  @override
  String get parentEvalRegenerateLimited =>
      'Đánh giá vừa được tạo lại. Vui lòng đợi ít phút.';

  @override
  String get parentEvalRegenerated => 'Đã tạo lại đánh giá.';

  @override
  String get parentEvalNotFound => 'Không tìm thấy đánh giá này.';

  @override
  String get parentLiveTitle => 'Buổi live';

  @override
  String get parentLiveEmpty => 'Con chưa có buổi live nào.';

  @override
  String parentLiveSummarySubtitle(int count) {
    return '$count buổi gần đây';
  }

  @override
  String get parentLiveStatusLive => 'Đang phát';

  @override
  String get parentLiveStatusUpcoming => 'Sắp tới';

  @override
  String get parentLiveStatusDone => 'Đã học';

  @override
  String get parentLiveStatusEnded => 'Đã kết thúc';

  @override
  String get parentLiveStatusCancelled => 'Đã huỷ';

  @override
  String get parentLiveViewEval => 'Xem';

  @override
  String get parentLiveSectionNow => 'Đang diễn ra';

  @override
  String get parentLiveSectionUpcoming => 'Sắp tới';

  @override
  String get parentLiveSectionEnded => 'Đã kết thúc';

  @override
  String get parentLiveHasEvaluation => 'Có đánh giá';

  @override
  String get parentLiveHasRecording => 'Có bản ghi';

  @override
  String get parentLiveUntitled => 'Buổi live';

  @override
  String get studentPortfolioEmptyTitle => 'Chưa có portfolio';

  @override
  String get studentPortfolioEmptyMessage =>
      'Tạo portfolio từ khoá học và bài tập bạn đã làm.';

  @override
  String get studentPortfolioCreate => 'Tạo portfolio';

  @override
  String get studentPortfolioEdit => 'Sửa portfolio';

  @override
  String get studentPortfolioLoadFailed => 'Không tải được portfolio';

  @override
  String get studentPortfolioSectionSummary => 'Giới thiệu';

  @override
  String get studentPortfolioSectionContact => 'Liên hệ';

  @override
  String get studentPortfolioSectionProjects => 'Dự án';

  @override
  String get studentPortfolioSectionSkills => 'Kỹ năng';

  @override
  String get studentPortfolioSectionExperience => 'Kinh nghiệm';

  @override
  String get studentPortfolioSectionCourses => 'Khoá học';

  @override
  String get studentPortfolioSectionCertificates => 'Chứng chỉ';

  @override
  String studentPortfolioUpdatedAt(String date) {
    return 'Cập nhật $date';
  }

  @override
  String get studentPortfolioTabInfo => 'Thông tin';

  @override
  String get studentPortfolioFieldHeadline => 'Tiêu đề';

  @override
  String get studentPortfolioFieldSummary => 'Giới thiệu';

  @override
  String get studentPortfolioFieldFullName => 'Họ tên';

  @override
  String get studentPortfolioFieldEmail => 'Email liên hệ';

  @override
  String get studentPortfolioFieldLinks => 'Liên kết (mỗi dòng một link)';

  @override
  String get studentPortfolioFieldRequired => 'Không được để trống';

  @override
  String studentPortfolioFieldTooLong(String max) {
    return 'Tối đa $max ký tự';
  }

  @override
  String get studentPortfolioOptional => 'Không bắt buộc';

  @override
  String get studentPortfolioAddProject => 'Thêm dự án';

  @override
  String get studentPortfolioEditProject => 'Sửa dự án';

  @override
  String get studentPortfolioProjectTitle => 'Tên dự án';

  @override
  String get studentPortfolioProjectRole => 'Vai trò';

  @override
  String get studentPortfolioProjectTech =>
      'Công nghệ (cách nhau bằng dấu phẩy)';

  @override
  String get studentPortfolioProjectHighlights =>
      'Điểm nổi bật (mỗi dòng một ý)';

  @override
  String get studentPortfolioAddSkill => 'Thêm kỹ năng';

  @override
  String get studentPortfolioSkillHint => 'Ví dụ: SQL';

  @override
  String get studentPortfolioAdd => 'Thêm';

  @override
  String get studentPortfolioSkillsDefaultGroup => 'Kỹ năng';

  @override
  String get studentPortfolioAddExperience => 'Thêm kinh nghiệm';

  @override
  String get studentPortfolioEditExperience => 'Sửa kinh nghiệm';

  @override
  String get studentPortfolioExperienceTitle => 'Tên hoạt động';

  @override
  String get studentPortfolioExperienceDetail => 'Mô tả';

  @override
  String get studentPortfolioEmptyProjects => 'Chưa có dự án';

  @override
  String get studentPortfolioEmptySkills => 'Chưa có kỹ năng';

  @override
  String get studentPortfolioEmptyExperience => 'Chưa có kinh nghiệm';

  @override
  String studentPortfolioLimitReached(String max) {
    return 'Đã đủ $max mục';
  }

  @override
  String get studentPortfolioItemEdit => 'Sửa';

  @override
  String get studentPortfolioItemDelete => 'Xoá';

  @override
  String get studentPortfolioSaved => 'Đã lưu portfolio';

  @override
  String get studentPortfolioSaveFailed => 'Không lưu được portfolio';

  @override
  String get studentPortfolioFixErrors =>
      'Điền đủ tiêu đề, giới thiệu và họ tên';

  @override
  String get studentPortfolioDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get studentPortfolioDiscardMessage => 'Thay đổi chưa lưu sẽ mất.';

  @override
  String get studentPortfolioDiscard => 'Bỏ';

  @override
  String get studentPortfolioKeepEditing => 'Ở lại';

  @override
  String get studentPortfolioAssistantTitle => 'Trợ lý portfolio';

  @override
  String get studentPortfolioAssistantOpen => 'Trợ lý AI';

  @override
  String get studentPortfolioAssistantIntroTitle => 'Trợ lý viết portfolio';

  @override
  String get studentPortfolioAssistantIntroText =>
      'Hỏi để được gợi ý giới thiệu, mô tả dự án, kỹ năng.';

  @override
  String get studentPortfolioAssistantPromptIntro => 'Viết phần giới thiệu';

  @override
  String get studentPortfolioAssistantPromptProjects => 'Mô tả dự án của mình';

  @override
  String get studentPortfolioAssistantPromptSkills => 'Gợi ý kỹ năng';

  @override
  String get studentPortfolioAssistantInputHint => 'Hỏi trợ lý…';

  @override
  String get studentPortfolioAssistantSend => 'Gửi';

  @override
  String get studentPortfolioAssistantApply => 'Áp vào bản nháp';

  @override
  String get studentPortfolioAssistantSuggestion => 'Gợi ý portfolio';

  @override
  String studentPortfolioAssistantQuota(String remaining, String limit) {
    return 'Còn $remaining/$limit lượt';
  }

  @override
  String studentPortfolioAssistantResetAt(String time) {
    return 'Làm mới lúc $time';
  }

  @override
  String get studentPortfolioAssistantLimited => 'Hết lượt';

  @override
  String studentPortfolioAssistantLimitedUntil(String time) {
    return 'Dùng tiếp lúc $time';
  }

  @override
  String get studentPortfolioAssistantUnavailable =>
      'Trợ lý AI tạm không khả dụng';

  @override
  String get studentPortfolioAssistantFailed => 'Không gửi được, thử lại';

  @override
  String studentCodeErrRateLimitedWait(int seconds) {
    return 'Chạm giới hạn chạy, thử lại sau $seconds giây.';
  }

  @override
  String get studentCodeReplaceTitle => 'Thay code đang làm?';

  @override
  String get studentCodeReplaceMessage =>
      'Code trong editor sẽ được thay bằng code của lần nộp này.';

  @override
  String get studentCodeReplaceConfirm => 'Thay';

  @override
  String studentCodeLanguageUnavailable(String language) {
    return 'Bài này không còn cho ngôn ngữ $language.';
  }

  @override
  String studentPayRecheckIn(String time) {
    return 'Kiểm tra lại sau $time';
  }

  @override
  String get studentCoinGiftUncertain =>
      'Không chắc đã tặng, kiểm tra số dư trước khi gửi lại.';

  @override
  String studentAiActionSentTo(String name) {
    return 'Đã nhắn $name';
  }

  @override
  String get studentAiActionSent => 'Đã nhắn';

  @override
  String get studentAiActionSentToast => 'Đã gửi tin nhắn';

  @override
  String get studentAiActionSendFailed => 'Chưa gửi được. Thử lại nhé.';

  @override
  String get studentAiActionDraftHint =>
      'Trợ lý soạn sẵn, bạn sửa được trước khi gửi.';

  @override
  String get studentAiActionMessageLabel => 'Tin nhắn';

  @override
  String get studentAiActionSendVia => 'Gửi qua tin nhắn với giáo viên';

  @override
  String get studentAiActionSend => 'Gửi';

  @override
  String get studentAiActionSending => 'Đang gửi';

  @override
  String get studentAiActionOpenDenied => 'Bạn chưa có quyền xem nội dung này';

  @override
  String get studentAiActionOpenNotFound => 'Nội dung này không còn nữa';

  @override
  String get studentAiActionOpenFailed => 'Chưa mở được. Thử lại nhé.';

  @override
  String get teacherGradeLeftClass => 'Đã rời lớp';

  @override
  String get teacherCoursesEditOnWeb => 'Soạn và chỉnh sửa khóa học trên web.';

  @override
  String get studentLessonPreviewFailed => 'Chưa tải được nội dung xem thử.';

  @override
  String get studentCheckoutVoucherMinNotMet =>
      'Đơn chưa đạt giá trị tối thiểu của mã';

  @override
  String get studentCheckoutVoucherPaymentMethod =>
      'Mã không dùng được với cách thanh toán này';

  @override
  String get studentCheckoutVoucherUserLimit =>
      'Bạn đã dùng hết lượt của mã này';

  @override
  String get studentCheckoutVoucherNotApplicable =>
      'Mã không áp dụng cho đơn này';

  @override
  String get studentCheckoutVoucherInvalid => 'Mã giảm giá không hợp lệ';

  @override
  String get studentCoinGiftSelf => 'Không thể tự tặng xu cho chính mình';

  @override
  String get studentCoinGiftInvalidAmount => 'Số xu tặng phải lớn hơn 0';

  @override
  String get studentCoinGiftNotEnough => 'Không đủ xu để tặng';

  @override
  String get studentCoinGiftReceiverNotFound =>
      'Không tìm thấy người nhận hoặc tài khoản đã bị khoá';

  @override
  String studentQuizAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count lượt',
    );
    return '$_temp0';
  }

  @override
  String get studentQuizAttemptsUnlimited => 'Không giới hạn lượt';

  @override
  String get accountDeleteOtpHint =>
      'Tài khoản đăng nhập bằng Google/Facebook chưa có mật khẩu. Gửi mã xác nhận tới email rồi nhập mã 6 số.';

  @override
  String get accountDeleteOtpSend => 'Gửi mã';

  @override
  String get accountDeleteOtpResend => 'Gửi lại mã';

  @override
  String accountDeleteOtpSent(int minutes) {
    return 'Đã gửi mã tới email, hiệu lực $minutes phút.';
  }

  @override
  String get accountDeleteOtpLabel => 'Mã xác nhận 6 số';

  @override
  String get accountDeleteOtpInvalid => 'Mã xác nhận không đúng';

  @override
  String get accountDeleteOtpExpired =>
      'Mã đã hết hạn hoặc chưa được gửi. Hãy lấy mã mới.';

  @override
  String get accountDeleteOtpTooManyAttempts =>
      'Nhập sai quá nhiều lần. Hãy lấy mã mới.';

  @override
  String get accountDeleteOtpRateLimited =>
      'Bạn đã xin mã quá nhiều lần. Thử lại sau ít phút.';

  @override
  String get accountDeleteOtpUnavailable =>
      'Chưa gửi được mã xác nhận, vui lòng thử lại sau.';

  @override
  String get accountDeleteUsePassword =>
      'Tài khoản có mật khẩu: hãy xác nhận xoá bằng mật khẩu.';

  @override
  String get accountDeleteUseOtp =>
      'Tài khoản chưa có mật khẩu: hãy xác nhận bằng mã gửi qua email.';

  @override
  String get teacherReminderGroupBeforeStart => 'Nhắc trước giờ bắt đầu';

  @override
  String get teacherReminderGroupNotSent => 'Chưa gửi nhắc';

  @override
  String get teacherReminderNotSentHint =>
      'Lưu cài đặt, hệ thống chưa gửi nhắc loại này';

  @override
  String get teacherReminderOff => 'Đang tắt';

  @override
  String teacherReminderBeforeList(String offsets) {
    return 'Trước $offsets';
  }

  @override
  String teacherReminderOffsetMinutes(int count) {
    return '$count phút';
  }

  @override
  String teacherReminderOffsetHours(int count) {
    return '$count giờ';
  }

  @override
  String teacherReminderOffsetDays(int count) {
    return '$count ngày';
  }

  @override
  String get teacherReminderSheetClass => 'Nhắc buổi học';

  @override
  String get teacherReminderSheetLivestream => 'Nhắc livestream';

  @override
  String get teacherReminderSheetHint => 'Chọn một hoặc nhiều mốc';

  @override
  String get teacherReminderSave => 'Lưu';

  @override
  String get teacherReminderSaveFailed =>
      'Không lưu được, đã trả về cài đặt cũ';

  @override
  String get teacherReminderFooter =>
      'Nhắc hiện trong hộp thông báo của app. Đổi mốc có hiệu lực sau khoảng 1 phút.';

  @override
  String get studentAbsenceTitle => 'Đơn xin phép vắng';

  @override
  String get studentAbsenceAccountHint => 'Đơn bạn và phụ huynh đã gửi';

  @override
  String get studentAbsenceRequestAction => 'Xin phép vắng';

  @override
  String get studentAbsenceSection => 'Xin phép vắng';

  @override
  String get studentAbsenceRowTitle => 'Đơn xin phép';

  @override
  String get studentAbsenceSessionLabel => 'Buổi';

  @override
  String get studentAbsenceTimeLabel => 'Thời gian';

  @override
  String get studentAbsenceReasonLabel => 'Lý do';

  @override
  String get studentAbsenceReasonHint =>
      'Ví dụ: Em bị sốt, xin phép nghỉ buổi này';

  @override
  String get studentAbsenceReasonRequired => 'Nhập lý do';

  @override
  String studentAbsenceReasonTooLong(int max) {
    return 'Lý do tối đa $max ký tự';
  }

  @override
  String get studentAbsenceParentNotified =>
      'Phụ huynh đã liên kết sẽ nhận thông báo về đơn này.';

  @override
  String get studentAbsenceSubmit => 'Gửi đơn';

  @override
  String get studentAbsenceSubmitAnyway => 'Vẫn gửi đơn';

  @override
  String get studentAbsenceCreatedNotice => 'Đã gửi đơn, chờ giảng viên duyệt';

  @override
  String get studentAbsenceFiledByParent => 'Phụ huynh gửi';

  @override
  String get studentAbsenceDetailTitle => 'Chi tiết đơn';

  @override
  String get studentAbsenceRequesterLabel => 'Người gửi';

  @override
  String get studentAbsenceRequesterSelf => 'Bạn';

  @override
  String studentAbsenceRequesterParent(String name) {
    return 'Phụ huynh ($name)';
  }

  @override
  String get studentAbsenceStatusLabel => 'Trạng thái';

  @override
  String get studentAbsenceReviewNoteLabel => 'Ghi chú của giảng viên';

  @override
  String get studentAbsenceParentOnlyCancel =>
      'Đơn do phụ huynh gửi. Chỉ phụ huynh mới huỷ được.';

  @override
  String studentAbsenceCancelConfirmBody(String session) {
    return '$session. Giảng viên sẽ không thấy đơn này nữa.';
  }

  @override
  String get studentAbsenceEmptyTitle => 'Chưa có đơn nào';

  @override
  String get studentAbsenceEmptyBody =>
      'Muốn nghỉ một buổi, mở buổi đó trong Lịch học rồi chọn \"Xin phép vắng\".';

  @override
  String get studentAbsenceErrorNotRequester =>
      'Đơn này do phụ huynh gửi, chỉ phụ huynh huỷ được.';

  @override
  String get studentAbsenceErrorConfirmRequired =>
      'Số buổi vắng vừa thay đổi. Xem lại cảnh báo rồi bấm \"Vẫn gửi đơn\".';

  @override
  String get studentAbsenceErrorNotStudent =>
      'Chức năng này chỉ dành cho học viên.';

  @override
  String get studentAbsenceErrorDuplicate =>
      'Bạn đã có đơn đang chờ duyệt cho buổi này.';

  @override
  String get studentAbsenceErrorSessionNotFound =>
      'Không tìm thấy buổi học này trong lớp của bạn.';

  @override
  String get absenceWarningTitleSelf => 'Bạn vắng khá nhiều';

  @override
  String absenceWarningTitleChild(String name) {
    return '$name vắng khá nhiều';
  }

  @override
  String get absenceWarningTitleChildGeneric => 'Con vắng khá nhiều';

  @override
  String absenceWarningMonthly(int month, int count) {
    return 'Tháng $month: đây sẽ là buổi vắng thứ $count';
  }

  @override
  String absenceWarningClassRate(int absences, int sessions, int percent) {
    return 'Lớp này: vắng $absences/$sessions buổi ($percent%)';
  }

  @override
  String absenceWarningConsecutive(int count) {
    return 'Lớp này: $count buổi vắng liên tiếp';
  }

  @override
  String get absenceWarningFooter =>
      'Đơn vẫn gửi được, giảng viên sẽ thấy các số này.';

  @override
  String get teacherStartNowAction => 'Dạy ngay';

  @override
  String get teacherStartNowOpenRoom => 'Vào phòng đang mở';

  @override
  String get teacherStartNowSubtitle =>
      'Tạo buổi học bắt đầu từ bây giờ và mở phòng live cho lớp.';

  @override
  String get teacherStartNowDuration => 'Thời lượng';

  @override
  String teacherStartNowMinutes(int count) {
    return '$count phút';
  }

  @override
  String teacherStartNowHours(int count) {
    return '$count giờ';
  }

  @override
  String get teacherStartNowTopic => 'Chủ đề (không bắt buộc)';

  @override
  String teacherStartNowWindow(String start, String end) {
    return 'Từ $start đến $end hôm nay. Học viên nhận thông báo phòng đã mở.';
  }

  @override
  String get teacherStartNowSubmit => 'Bắt đầu và vào phòng';

  @override
  String get teacherStartNowRetry => 'Thử lại';

  @override
  String get teacherStartNowOverlapTitle => 'Trùng lịch';

  @override
  String get teacherStartNowRoomNotOpenTitle => 'Chưa mở được phòng';

  @override
  String get teacherStartNowRoomNotOpen =>
      'Buổi học đã tạo. Thử lại sau vài giây.';

  @override
  String get teacherStartNowTooLate =>
      'Sát nửa đêm nên không mở được buổi học ngay. Hãy xếp lịch cho ngày mai.';

  @override
  String get teacherStartNowClassNotActive =>
      'Lớp chưa hoạt động nên chưa mở phòng được.';

  @override
  String get teacherStartNowNoTeacher =>
      'Lớp chưa có giảng viên dạy nên chưa mở phòng được. Hãy phân công giảng viên cho lớp.';

  @override
  String get teacherTodoTitle => 'Việc bài tập';

  @override
  String get teacherTodoScopeMe => 'Của tôi';

  @override
  String get teacherTodoScopeOrg => 'Cả tổ chức';

  @override
  String get teacherTodoExtensions => 'Gia hạn chờ duyệt';

  @override
  String get teacherTodoAwaiting => 'Chờ chốt điểm';

  @override
  String get teacherTodoOverdue => 'Quá hạn, còn học viên chưa nộp';

  @override
  String get teacherTodoDueSoon => 'Sắp hết hạn (48 giờ)';

  @override
  String get teacherTodoStuck => 'Bài nộp treo hoặc lỗi chấm';

  @override
  String get teacherTodoUnpublished => 'Nháp và hẹn giờ giao';

  @override
  String teacherTodoMore(int count) {
    return 'Còn $count mục khác';
  }

  @override
  String get teacherTodoEmptyTitle => 'Không còn việc nào';

  @override
  String get teacherTodoEmptyText =>
      'Bài tập của các lớp đều đã chấm, chốt và đúng hạn.';

  @override
  String teacherTodoExtensionTitle(String name, String date) {
    return '$name xin tới $date';
  }

  @override
  String teacherTodoAwaitingSub(int count) {
    return '$count bài chờ chốt';
  }

  @override
  String teacherTodoManualSub(int count) {
    return '$count cần chấm tay';
  }

  @override
  String teacherTodoDue(String date) {
    return 'hạn $date';
  }

  @override
  String teacherTodoMissingSub(int count) {
    return '$count chưa nộp';
  }

  @override
  String teacherTodoSubmittedSub(int submitted, int total) {
    return '$submitted/$total đã nộp';
  }

  @override
  String teacherTodoStuckSub(int count) {
    return '$count bài chờ chấm quá lâu';
  }

  @override
  String teacherTodoJudgeErrorSub(int count) {
    return '$count lỗi chấm';
  }

  @override
  String get teacherTodoDraft => 'nháp, chưa công bố';

  @override
  String teacherTodoScheduled(String date) {
    return 'hẹn giao $date';
  }

  @override
  String get teacherTodoActionView => 'Xem';

  @override
  String get teacherTodoActionFinalize => 'Chốt';

  @override
  String get teacherTodoActionHandle => 'Xử lý';

  @override
  String get teacherTodoActionRemind => 'Nhắc nộp';

  @override
  String get teacherTodoActionRegrade => 'Chấm lại';

  @override
  String get teacherTodoExtSheetTitle => 'Yêu cầu gia hạn';

  @override
  String teacherTodoExtSheetMessage(
    String name,
    String assignment,
    String date,
  ) {
    return '$name xin gia hạn bài $assignment tới $date.';
  }

  @override
  String teacherTodoExtReason(String reason) {
    return 'Lý do: $reason';
  }

  @override
  String get teacherTodoExtNote => 'Ghi chú cho học viên (không bắt buộc)';

  @override
  String get teacherTodoExtApprove => 'Duyệt';

  @override
  String get teacherTodoExtReject => 'Từ chối';

  @override
  String get teacherTodoExtApproved => 'Đã duyệt gia hạn';

  @override
  String get teacherTodoExtRejected => 'Đã từ chối gia hạn';

  @override
  String get teacherTodoFinalizeTitle => 'Chốt điểm';

  @override
  String get teacherTodoFinalizeModeAccepted => 'Bài đạt hết test';

  @override
  String get teacherTodoFinalizeModeAuto => 'Mọi bài đã chấm';

  @override
  String teacherTodoFinalizePreview(int count) {
    return 'Sẽ chốt điểm $count học viên';
  }

  @override
  String teacherTodoFinalizeKept(int count) {
    return '$count giữ điểm đã nhập tay';
  }

  @override
  String teacherTodoFinalizeSkipped(int count) {
    return '$count bỏ qua (cần chấm tay, chưa chấm xong, chưa đạt hoặc đã chốt)';
  }

  @override
  String get teacherTodoFinalizeNone =>
      'Không có bài nào chốt được ở chế độ này.';

  @override
  String get teacherTodoFinalizeConfirm => 'Chốt điểm';

  @override
  String teacherTodoFinalizeDone(int count) {
    return 'Đã chốt điểm $count học viên';
  }

  @override
  String teacherTodoRemindDone(int count) {
    return 'Đã nhắc $count học viên';
  }

  @override
  String teacherTodoRemindSkipped(int count) {
    return '$count bỏ qua vì vừa được nhắc';
  }

  @override
  String teacherTodoRegradeDone(int count) {
    return 'Đã đưa $count bài vào chấm lại.';
  }

  @override
  String get teacherTodoRegradeQueued => 'Hệ thống sẽ chấm trong ít phút.';

  @override
  String teacherTodoRegradeFinalized(int count) {
    return '$count điểm đã chốt không tự đổi, hãy xem lại.';
  }

  @override
  String teacherTodoSumExtensions(int count) {
    return '$count gia hạn chờ duyệt';
  }

  @override
  String teacherTodoSumOverdue(int count) {
    return '$count bài quá hạn';
  }

  @override
  String teacherTodoSumAwaiting(int count) {
    return '$count chờ chốt điểm';
  }

  @override
  String teacherTodoSumStuck(int count) {
    return '$count bài treo chấm';
  }

  @override
  String get parentLinkDobLabel => 'Ngày sinh của con';

  @override
  String get parentLinkDobHint => 'Chạm để chọn ngày';

  @override
  String get parentLinkDobHelper =>
      'Thay ngày sinh trong hồ sơ của con khi con xác nhận. Con dưới 18 tuổi không tự tắt quyền xem hay tự huỷ liên kết được.';

  @override
  String get parentLinkDobRequired => 'Vui lòng chọn ngày sinh của con.';

  @override
  String get parentLinkResendNeedsDob =>
      'Yêu cầu cũ chưa có ngày sinh của con. Hãy gửi yêu cầu mới và nhập ngày sinh.';

  @override
  String studentFamilyRequestDob(String date) {
    return 'Ngày sinh phụ huynh khai cho bạn: $date. Khi xác nhận, ngày này thay ngày sinh trong hồ sơ của bạn; nếu sai, hãy từ chối.';
  }

  @override
  String get studentFamilyManagedByParent =>
      'Bạn dưới 18 tuổi nên chỉ phụ huynh huỷ được liên kết.';

  @override
  String get studentFamilyErrorMinorCannotUnlink =>
      'Bạn chưa đủ 18 tuổi nên không thể tự huỷ liên kết. Hãy trao đổi với phụ huynh để phụ huynh huỷ.';

  @override
  String get studentFamilyErrorMinorPermissionsLocked =>
      'Bạn chưa đủ 18 tuổi nên không thể tắt quyền xem của phụ huynh.';

  @override
  String get studentFamilyErrorInvalidStudentDob =>
      'Ngày sinh của con không hợp lệ: con phải từ 3 đến 30 tuổi.';

  @override
  String get profileDobLockedHelper =>
      'Bạn đang liên kết với phụ huynh nên không thể tự sửa ngày sinh. Nếu sai, hãy nhờ phụ huynh hoặc quản trị viên hỗ trợ.';

  @override
  String get studentLearningStreakDaysInRow => 'ngày liên tiếp';

  @override
  String studentLearningStreakLongest(int count) {
    return 'Dài nhất $count';
  }

  @override
  String studentLearningStreakSemantics(int current, int longest) {
    return '$current ngày học liên tiếp, dài nhất $longest';
  }

  @override
  String get studentLearningStreakToday => 'Nay';

  @override
  String get studentLearningStreakWeekdayPattern => 'EEEEE';

  @override
  String studentLearningStreakDayActive(String day) {
    return '$day: đã học';
  }

  @override
  String studentLearningStreakDayInactive(String day) {
    return '$day: chưa học';
  }

  @override
  String get studentLearningStreakWhatCounts => 'Thế nào là một ngày học?';

  @override
  String studentLearningStreakWhatCountsBody(String activities) {
    return 'Một trong các việc: $activities. Chỉ cần một việc trong ngày.';
  }

  @override
  String get studentLearningStreakActivityLesson =>
      'học bài hoặc xem video bài giảng';

  @override
  String get studentLearningStreakActivitySession => 'mở trình học bài';

  @override
  String get studentLearningStreakActivitySubmission => 'nộp bài tập';

  @override
  String get studentLearningStreakActivityLive => 'vào buổi học trực tuyến';

  @override
  String get studentLearningStreakActivityAttendance =>
      'có mặt ở buổi học của lớp';

  @override
  String get studentLearningStreakAtRiskTitle => 'Hôm nay bạn chưa học';

  @override
  String studentLearningStreakAtRiskBody(int count) {
    return 'Học một việc bất kỳ trước 24:00 để giữ chuỗi $count ngày.';
  }

  @override
  String studentLearningStreakGentle(int count) {
    return 'Bạn nghỉ $count ngày rồi. Học một bài ngắn hôm nay để bắt đầu chuỗi mới nhé.';
  }

  @override
  String get studentLearningStreakStrongTitle => 'Lâu rồi chưa gặp bạn';

  @override
  String studentLearningStreakStrongBody(int count) {
    return 'Đã $count ngày bạn chưa học. Mở lại bài đang dở, chỉ cần 10 phút.';
  }

  @override
  String get studentLearningStreakStudyNow => 'Học ngay';

  @override
  String studentLearningStreakHomeAtRiskTitle(int count) {
    return 'Chuỗi $count ngày sắp đứt';
  }

  @override
  String get studentLearningStreakHomeAtRiskSubtitle =>
      'Học một bài trước 24:00 để giữ chuỗi';

  @override
  String get studentQuizHistoryTitle => 'Lịch sử làm quiz';

  @override
  String get studentQuizHistoryAccountHint =>
      'Điểm và kết quả các lượt làm quiz';

  @override
  String get studentQuizHistoryFilterAll => 'Tất cả';

  @override
  String get studentQuizHistoryFilterOfficial => 'Chính thức';

  @override
  String get studentQuizHistoryFilterPractice => 'Luyện tập';

  @override
  String get studentQuizHistoryPassed => 'Đạt';

  @override
  String get studentQuizHistoryFailed => 'Chưa đạt';

  @override
  String get studentQuizHistoryInProgress => 'Đang làm';

  @override
  String get studentQuizHistoryStandalone => 'Quiz độc lập';

  @override
  String studentQuizHistoryToday(String time) {
    return 'hôm nay $time';
  }

  @override
  String studentQuizHistoryMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String studentQuizHistorySeconds(int seconds) {
    return '$seconds giây';
  }

  @override
  String get studentQuizHistoryEmptyTitle => 'Chưa làm quiz nào';

  @override
  String get studentQuizHistoryEmptyBody =>
      'Quiz trong các bài học sẽ hiện ở đây sau khi bạn làm.';

  @override
  String get studentQuizHistoryEmptyFiltered =>
      'Chưa có lượt nào khớp bộ lọc này.';

  @override
  String get studentQuizHistoryErrorTitle => 'Không tải được lịch sử';

  @override
  String get studentQuizHistoryErrorBody => 'Kiểm tra mạng rồi thử lại.';

  @override
  String get studentQuizHistoryRetry => 'Thử lại';

  @override
  String get studentQuizHistoryLoadMore => 'Xem thêm';

  @override
  String get studentQuizHistoryLoadMoreFailed =>
      'Không tải thêm được. Chạm để thử lại';

  @override
  String studentLearningStreakFreezeScope(int count) {
    return 'Bảo vệ chuỗi áp dụng cho chuỗi thưởng xu (hiện $count ngày), không áp dụng cho chuỗi ngày học ở trên.';
  }

  @override
  String get parentAiTitle => 'Trợ lý';

  @override
  String get parentAiOpen => 'Hỏi trợ lý';

  @override
  String parentAiEmptyTitle(String name) {
    return 'Hỏi về việc học của $name';
  }

  @override
  String get parentAiEmptyBody =>
      'Trợ lý chỉ xem phần bạn được con cho phép: lịch, điểm, chuyên cần, bài tập, học phí.';

  @override
  String get parentAiSuggestWeek => 'Tuần này con học thế nào?';

  @override
  String get parentAiSuggestHomework => 'Con còn bài nào chưa nộp?';

  @override
  String get parentAiSuggestFeedback =>
      'Giảng viên nhận xét gì về buổi gần nhất?';

  @override
  String get parentAiSuggestTuition => 'Tháng này còn học phí nào cần đóng?';

  @override
  String parentAiAskingAbout(String name) {
    return 'Đang hỏi về $name';
  }

  @override
  String get parentAiChangeChild => 'Đổi con';

  @override
  String get parentAiInputHint => 'Hỏi về việc học của con…';

  @override
  String parentAiThinking(String name) {
    return 'Đang xem điểm và bài tập của $name…';
  }

  @override
  String get parentAiPickChildTitle => 'Hỏi về con nào?';

  @override
  String get parentAiPickChildSubtitle =>
      'Đổi con sẽ bắt đầu cuộc trò chuyện mới.';

  @override
  String get parentAiPickChildConfirm => 'Chọn';

  @override
  String parentAiEntryTitle(String name) {
    return 'Hỏi trợ lý về $name';
  }

  @override
  String get parentAiEntrySubtitle =>
      'Tóm tắt tuần, bài chưa nộp, nhận xét, học phí';

  @override
  String get parentAiActionSentNote => 'Đã gửi lời nhắn';

  @override
  String get parentAiActionSentEvent => 'Đã thêm vào lịch';

  @override
  String get parentAiActionNoteToast => 'Đã gửi lời nhắn cho giảng viên';

  @override
  String get parentAiActionEventToast => 'Đã thêm vào lịch cá nhân';

  @override
  String get parentAiActionContentLabel => 'Nội dung';

  @override
  String get parentAiActionSendToChild => 'Gửi qua tin nhắn với con';

  @override
  String get parentAiActionSendToTeacher => 'Gửi qua tin nhắn với giảng viên';

  @override
  String get parentAiActionNoteTitle => 'Lời nhắn cho giảng viên';

  @override
  String parentAiActionNoteMax(int max) {
    return 'Tối đa $max ký tự';
  }

  @override
  String get parentAiActionEventTitle => 'Thêm vào lịch cá nhân';

  @override
  String get parentAiActionEventSubtitle => 'Chỉ bạn thấy sự kiện này.';

  @override
  String get parentAiActionEventName => 'Tiêu đề';

  @override
  String get parentAiActionEventDate => 'Ngày';

  @override
  String get parentAiActionEventFrom => 'Từ';

  @override
  String get parentAiActionEventTo => 'Đến';

  @override
  String get parentAiActionEventNote => 'Ghi chú';

  @override
  String get parentAiActionEventAdd => 'Thêm';

  @override
  String get parentAiActionEventInvalidTime =>
      'Giờ kết thúc phải sau giờ bắt đầu';

  @override
  String get parentAiActionDenied => 'Bạn không còn quyền với nội dung này';

  @override
  String get parentAiActionProgressRevoked => 'Con đã tắt quyền xem tiến độ';

  @override
  String teacherLeaveTabReview(int count) {
    return 'Cần duyệt ($count)';
  }

  @override
  String get teacherLeaveTabMine => 'Của tôi';

  @override
  String get teacherLeaveReviewEmpty => 'Không có đơn cần duyệt';

  @override
  String get teacherLeaveReviewUnknownTeacher => 'Giảng viên';

  @override
  String teacherLeaveReviewSubstituteShort(String name) {
    return 'dạy thay: $name';
  }

  @override
  String get teacherLeaveReviewYou => 'Bạn';

  @override
  String get teacherLeaveReviewNoSubstitute => 'Không giao người dạy thay';

  @override
  String get teacherLeaveReviewProposedSub => 'Đề xuất của người xin nghỉ';

  @override
  String get teacherLeaveReviewProposed => 'Đề xuất dạy thay';

  @override
  String get teacherLeaveReviewSubstituteTitle => 'Người dạy thay';

  @override
  String get teacherLeaveReviewSentAt => 'Gửi lúc';

  @override
  String get teacherLeaveReviewApprove => 'Duyệt';

  @override
  String get teacherLeaveReviewApproveTitle => 'Duyệt đơn xin nghỉ?';

  @override
  String teacherLeaveReviewApproveWith(String name) {
    return 'Người dạy thay: $name';
  }

  @override
  String get teacherLeaveReviewApproveWithout =>
      'Không giao người dạy thay, buổi giữ các giảng viên còn lại của lớp.';

  @override
  String get teacherLeaveReviewNoteOptional => 'Ghi chú (tuỳ chọn)';

  @override
  String get teacherLeaveReviewApproved => 'Đã duyệt đơn';

  @override
  String get teacherLeaveReviewReject => 'Từ chối';

  @override
  String get teacherLeaveReviewRejectTitle => 'Từ chối đơn';

  @override
  String get teacherLeaveReviewRejectSub => 'Giảng viên sẽ thấy ghi chú này';

  @override
  String get teacherLeaveReviewRejectNote => 'Ghi chú';

  @override
  String get teacherLeaveReviewRejectNoteRequired => 'Nhập lý do từ chối';

  @override
  String get teacherLeaveReviewRejected => 'Đã từ chối đơn';

  @override
  String get teacherLeaveReviewNoteTitle => 'Ghi chú của người duyệt';

  @override
  String get teacherLeaveReviewSelf =>
      'Bạn không thể tự duyệt đơn xin nghỉ của chính mình.';

  @override
  String get teacherLeaveReviewErrForbidden =>
      'Chỉ chủ lớp, giảng viên chính hoặc quản trị tổ chức mới duyệt được đơn này.';

  @override
  String get teacherLeaveReviewErrNotFound => 'Không tìm thấy đơn xin nghỉ.';

  @override
  String get teacherLeaveReviewErrNotPending =>
      'Đơn đã được xử lý hoặc đã rút. Tải lại để xem trạng thái mới.';

  @override
  String get teacherLeaveReviewErrClassArchived =>
      'Lớp đã lưu trữ nên không duyệt được. Bạn vẫn có thể từ chối đơn.';

  @override
  String get teacherLeaveReviewErrSessionCancelled =>
      'Buổi học đã bị huỷ nên không duyệt được. Hãy từ chối đơn này.';

  @override
  String get teacherLeaveReviewErrSessionEnded =>
      'Buổi học đã kết thúc nên không duyệt được. Hãy từ chối đơn này.';

  @override
  String get teacherLeaveReviewErrHasSubstitute =>
      'Buổi này đã có người khác dạy thay. Hãy đổi người dạy thay của buổi trước.';

  @override
  String get teacherLeaveReviewErrSubstituteBusy =>
      'Người dạy thay đã có buổi dạy khác trùng giờ. Hãy chọn người khác.';

  @override
  String get teacherLeaveReviewErrInvalidSubstitute =>
      'Người dạy thay phải là giảng viên khác người xin nghỉ và thuộc tổ chức của lớp.';

  @override
  String teacherInsightTabAttention(int count) {
    return 'Cần chú ý ($count)';
  }

  @override
  String get teacherInsightTabAll => 'Tất cả';

  @override
  String get teacherInsightAllClasses => 'Tất cả lớp';

  @override
  String get teacherInsightNoAlerts => 'Không có học viên cần chú ý';

  @override
  String get teacherInsightLevelHigh => 'Cao';

  @override
  String get teacherInsightLevelMedium => 'Vừa';

  @override
  String get teacherInsightLevelNone => 'Ổn';

  @override
  String get teacherInsightGroupHigh => 'Mức cao';

  @override
  String get teacherInsightGroupMedium => 'Mức vừa';

  @override
  String get teacherInsightSignalAbsent => 'Vắng liên tục';

  @override
  String get teacherInsightSignalMissed => 'Bỏ bài tập';

  @override
  String get teacherInsightSignalScoreDrop => 'Điểm giảm';

  @override
  String get teacherInsightSignalInactive => 'Không học';

  @override
  String get teacherInsightSignalAi => 'AI cần chú ý';

  @override
  String get teacherInsightSignalNoParent => 'Chưa có phụ huynh';

  @override
  String teacherInsightRowMetrics(
    String attendance,
    String submission,
    String score,
  ) {
    return 'chuyên cần $attendance · nộp bài $submission · TB $score';
  }

  @override
  String get teacherInsightAttendance => 'Chuyên cần';

  @override
  String get teacherInsightSubmission => 'Nộp bài';

  @override
  String get teacherInsightAvgScore => 'Điểm TB';

  @override
  String get teacherInsightStreak => 'Chuỗi ngày';

  @override
  String get teacherInsightTabAlerts => 'Cảnh báo';

  @override
  String get teacherInsightTabAssignments => 'Bài tập';

  @override
  String get teacherInsightTabAttendance => 'Điểm danh';

  @override
  String get teacherInsightTabGrades => 'Điểm';

  @override
  String get teacherInsightTabAi => 'Đánh giá AI';

  @override
  String teacherInsightJoined(String date) {
    return 'vào lớp $date';
  }

  @override
  String teacherInsightLastActive(String date) {
    return 'lần học cuối $date';
  }

  @override
  String get teacherInsightHasParent => 'có phụ huynh liên kết';

  @override
  String get teacherInsightNoParent => 'chưa liên kết phụ huynh';

  @override
  String get teacherInsightDismiss => 'Bỏ qua';

  @override
  String get teacherInsightDismissed => 'Đã bỏ qua cảnh báo';

  @override
  String get teacherInsightAlertClosed => 'Cảnh báo này đã đóng.';

  @override
  String get teacherInsightNoOpenAlerts => 'Không có cảnh báo đang mở';

  @override
  String get teacherInsightEmptyTab => 'Chưa có dữ liệu';

  @override
  String get teacherInsightAsgSubmitted => 'Đã nộp';

  @override
  String get teacherInsightAsgLate => 'Nộp muộn';

  @override
  String get teacherInsightAsgMissed => 'Thiếu';

  @override
  String get teacherInsightAsgPending => 'Chưa tới hạn';

  @override
  String get teacherInsightAsgNotRequired => 'Không bắt buộc';

  @override
  String teacherInsightDeadline(String date) {
    return 'Hạn $date';
  }

  @override
  String teacherInsightSession(int number) {
    return 'Buổi $number';
  }

  @override
  String get teacherInsightNotRecorded => 'Chưa điểm danh';

  @override
  String get teacherInsightCancelled => 'Đã huỷ';

  @override
  String teacherInsightFinalAverage(String value) {
    return 'TB có trọng số $value';
  }

  @override
  String get teacherInsightBandExcellent => 'Xuất sắc';

  @override
  String get teacherInsightBandGood => 'Tốt';

  @override
  String get teacherInsightBandAverage => 'Trung bình';

  @override
  String get teacherInsightBandNeedsAttention => 'Cần chú ý';

  @override
  String get teacherInsightMessageStudent => 'Nhắn học viên';

  @override
  String get teacherInsightMessageParent => 'Nhắn phụ huynh';

  @override
  String get teacherInsightPickParent => 'Chọn phụ huynh';

  @override
  String get teacherThresholdsTitle => 'Ngưỡng cảnh báo';

  @override
  String get teacherThresholdsMine => 'Của tôi';

  @override
  String get teacherThresholdsClass => 'Theo lớp';

  @override
  String get teacherThresholdsStudent => 'Học viên';

  @override
  String get teacherThresholdAbsent => 'Vắng liên tiếp';

  @override
  String get teacherThresholdMissed => 'Bỏ bài tập liên tiếp';

  @override
  String get teacherThresholdScoreDrop => 'Điểm giảm';

  @override
  String get teacherThresholdInactive => 'Không học';

  @override
  String get teacherThresholdAi => 'AI đánh giá cần chú ý';

  @override
  String get teacherThresholdNoParent => 'Chưa có phụ huynh';

  @override
  String teacherThresholdAbsentValue(int count) {
    return 'Từ $count buổi';
  }

  @override
  String teacherThresholdMissedValue(int count) {
    return 'Từ $count bài';
  }

  @override
  String teacherThresholdScoreDropValue(int percent, int window) {
    return '$percent% trong $window bài gần nhất';
  }

  @override
  String teacherThresholdInactiveValue(int days) {
    return '$days ngày';
  }

  @override
  String get teacherThresholdAiHint => 'Theo đánh giá buổi học';

  @override
  String get teacherThresholdNoParentHint => 'Nhắc liên kết phụ huynh';

  @override
  String get teacherThresholdFieldAbsent => 'Số buổi vắng liên tiếp';

  @override
  String get teacherThresholdFieldMissed => 'Số bài bỏ liên tiếp';

  @override
  String get teacherThresholdFieldPercent => 'Mức giảm (%)';

  @override
  String get teacherThresholdFieldWindow => 'Số bài gần nhất';

  @override
  String get teacherThresholdFieldDays => 'Số ngày không học';

  @override
  String teacherThresholdRange(int min, int max) {
    return 'Từ $min đến $max';
  }

  @override
  String teacherThresholdInvalid(int min, int max) {
    return 'Giá trị phải trong khoảng $min–$max.';
  }

  @override
  String get teacherThresholdOwnClass => 'riêng lớp này';

  @override
  String get teacherThresholdOwnStudent => 'riêng học viên này';

  @override
  String get teacherThresholdInherited => 'kế thừa';

  @override
  String get teacherThresholdHintTeacher =>
      'Áp dụng cho mọi lớp bạn dạy, trừ lớp có cài đặt riêng.';

  @override
  String get teacherThresholdHintClass =>
      'Mục không đặt riêng sẽ theo mặc định của bạn. \"Về mặc định\" xoá cài đặt riêng của lớp.';

  @override
  String get teacherThresholdHintStudent =>
      'Mục không đặt riêng sẽ theo cài đặt của lớp. \"Về mặc định\" xoá cài đặt riêng của học viên.';

  @override
  String get teacherThresholdReset => 'Về mặc định';

  @override
  String get teacherThresholdPickStudent => 'Chọn học viên';

  @override
  String get teacherThresholdNoClasses => 'Bạn chưa quản lý lớp nào';

  @override
  String get teacherThresholdSave => 'Lưu';

  @override
  String get teacherManageTabStudents => 'Học viên';

  @override
  String get teacherManageTabStats => 'Thống kê';

  @override
  String get teacherManageTabExtensions => 'Gia hạn';

  @override
  String get teacherManageAwaiting => 'chờ chốt';

  @override
  String get teacherManageExtensionCount => 'xin gia hạn';

  @override
  String get teacherManageKindCode => 'Bài code';

  @override
  String get teacherManageKindQuiz => 'Trắc nghiệm';

  @override
  String get teacherManageKindEssay => 'Tự luận';

  @override
  String get teacherManageStatusScheduled => 'Chưa mở';

  @override
  String get teacherManageStatusPastDue => 'Quá hạn';

  @override
  String teacherManageTests(int passed, int total) {
    return '$passed/$total test';
  }

  @override
  String teacherManageSubmittedOn(String date) {
    return 'nộp $date';
  }

  @override
  String teacherManageAttempts(int count) {
    return '$count lần nộp';
  }

  @override
  String get teacherManageLate => 'muộn';

  @override
  String get teacherManageStateFinalized => 'đã chốt';

  @override
  String get teacherManageStateManual => 'Cần chấm tay';

  @override
  String get teacherManageStateJudging => 'Đang chấm';

  @override
  String get teacherManageStateStuck => 'Kẹt khi chấm';

  @override
  String get teacherManageStateJudgeError => 'Lỗi chấm';

  @override
  String get teacherManageRegrading => 'Đang chấm lại sau khi sửa test case';

  @override
  String teacherManageRemindedOn(String date) {
    return 'đã nhắc $date';
  }

  @override
  String teacherManageRemindAgainAt(String time) {
    return 'Nhắc lại được sau $time';
  }

  @override
  String get teacherManageRemind => 'Nhắc';

  @override
  String get teacherManageAutoZero => '0 điểm tự động';

  @override
  String get teacherManageUndoZero => 'Hoàn tác';

  @override
  String teacherManageExtensionPending(String date) {
    return 'Xin gia hạn đến $date · chờ duyệt';
  }

  @override
  String teacherManageExtensionActive(String date) {
    return 'Được gia hạn đến $date';
  }

  @override
  String get teacherManageView => 'Xem';

  @override
  String teacherManageRemindAll(int count) {
    return 'Nhắc $count HS';
  }

  @override
  String teacherManageFinalizeCount(int count) {
    return 'Chốt $count bài';
  }

  @override
  String teacherManageRemindedToast(int count) {
    return 'Đã nhắc $count học viên';
  }

  @override
  String teacherManageRemindSkipped(int count, String time) {
    return '$count học viên vừa được nhắc, nhắc lại được sau $time';
  }

  @override
  String teacherManageFinalizeTitle(int count) {
    return 'Chốt điểm $count bài';
  }

  @override
  String get teacherManageFinalizePreview => 'Xem trước, chưa có gì thay đổi';

  @override
  String get teacherManageFinalizeCreate => 'Sẽ chốt theo điểm máy chấm';

  @override
  String get teacherManageFinalizeKeep => 'Giữ điểm đã chấm tay';

  @override
  String get teacherManageFinalizeReplace => 'Thay điểm 0 tự động';

  @override
  String get teacherManageFinalizeSkipped => 'Bỏ qua';

  @override
  String get teacherManageFinalizeNote =>
      'Điểm đã chốt không bị chấm lại khi sửa test case.';

  @override
  String get teacherManageFinalizeAcceptedOnly =>
      'Chỉ chốt bài đạt toàn bộ test';

  @override
  String get teacherManageFinalizeNothing => 'Không có bài nào để chốt.';

  @override
  String teacherManageFinalizedToast(int count) {
    return 'Đã chốt $count bài';
  }

  @override
  String get teacherManageMenuTitle => 'Bài tập';

  @override
  String get teacherManageExtendAll => 'Gia hạn chung';

  @override
  String get teacherManageExtendAllHint => 'Dời hạn cho cả lớp';

  @override
  String get teacherManageClose => 'Đóng nhận bài';

  @override
  String get teacherManageCloseHint =>
      'Ngừng nhận bài ngay, bài đang chấm vẫn chấm tiếp';

  @override
  String get teacherManageReopen => 'Mở lại nhận bài';

  @override
  String get teacherManageReopenHint => 'Học viên nộp lại được tới hạn nộp';

  @override
  String get teacherManageRegrade => 'Chấm lại';

  @override
  String get teacherManageRegradeHint =>
      'Chấm lại bài chưa chốt theo test case hiện tại';

  @override
  String get teacherManageDuplicate => 'Nhân bản sang lớp khác';

  @override
  String get teacherManageDuplicateHint =>
      'Sao chép đề và test case, không sao chép bài nộp';

  @override
  String get teacherManageZero => 'Cho 0 điểm học viên chưa nộp';

  @override
  String get teacherManageZeroHint => 'Chỉ khi đã quá hạn';

  @override
  String get teacherManageExtendTitle => 'Gia hạn chung';

  @override
  String get teacherManageNewDeadline => 'Hạn mới';

  @override
  String get teacherManageNewDeadlineRequired => 'Chọn hạn mới.';

  @override
  String teacherManageExtendedToast(String date) {
    return 'Đã gia hạn đến $date';
  }

  @override
  String get teacherManageCloseConfirm => 'Đóng nhận bài?';

  @override
  String get teacherManageCloseMessage =>
      'Học viên không nộp thêm được, trừ người có gia hạn riêng còn hiệu lực.';

  @override
  String get teacherManageClosedToast => 'Đã đóng nhận bài';

  @override
  String get teacherManageReopenedToast => 'Đã mở lại nhận bài';

  @override
  String get teacherManageRegradeConfirm => 'Chấm lại bài nộp?';

  @override
  String teacherManageRegradeToast(int count) {
    return 'Đã xếp $count bài để chấm lại';
  }

  @override
  String teacherManageRegradeFinalized(int count) {
    return '$count điểm đã chốt không tự cập nhật, hãy xem lại.';
  }

  @override
  String get teacherManageDuplicateTitle => 'Nhân bản bài tập';

  @override
  String get teacherManageTargetClass => 'Lớp đích';

  @override
  String get teacherManageCopyTitle => 'Tên bản sao';

  @override
  String get teacherManageNoTargetClass => 'Bạn chưa quản lý lớp nào khác.';

  @override
  String teacherManageDuplicatedToast(int count) {
    return 'Đã tạo bản nháp, sao chép $count test case';
  }

  @override
  String teacherManageZeroConfirm(int count) {
    return 'Cho 0 điểm $count học viên?';
  }

  @override
  String get teacherManageZeroMessage =>
      'Học viên chưa nộp sau hạn nhận 0 điểm. Hoàn tác được từng người trong danh sách.';

  @override
  String get teacherManageZeroAction => 'Cho 0 điểm';

  @override
  String teacherManageZeroToast(int count) {
    return 'Đã cho 0 điểm $count học viên';
  }

  @override
  String get teacherManageUndoZeroToast => 'Đã gỡ điểm 0';

  @override
  String get teacherManageScoreDistribution => 'Phân bố điểm';

  @override
  String get teacherManageFailedTests => 'Test sai nhiều nhất';

  @override
  String teacherManageTestNumber(int number) {
    return 'Test $number';
  }

  @override
  String get teacherManageTestHidden => 'ẩn';

  @override
  String teacherManageTestFailed(int failed, int run) {
    return 'Sai ở $failed/$run lần chạy';
  }

  @override
  String teacherManageNotSubmittedSection(int count) {
    return 'Chưa nộp ($count)';
  }

  @override
  String get teacherManageAcceptedRate => 'đạt hết test';

  @override
  String get teacherManageLateCount => 'nộp muộn';

  @override
  String get teacherManageNoGraded => 'Chưa có bài nào được chấm.';

  @override
  String get teacherManageQualityTitle => 'Cần xem lại đề';

  @override
  String teacherManageQualityLowAccepted(String value) {
    return 'Tỉ lệ đạt hết test thấp ($value%).';
  }

  @override
  String teacherManageQualityHotspot(int number, String value) {
    return 'Test $number trượt ở $value% lần chạy.';
  }

  @override
  String teacherManageQualityCompile(String value) {
    return 'Nhiều lỗi biên dịch ($value%).';
  }

  @override
  String teacherManageExtPending(int count) {
    return 'Chờ duyệt ($count)';
  }

  @override
  String get teacherManageExtDone => 'Đã xử lý';

  @override
  String teacherManageExtRow(String name, String date) {
    return '$name · đến $date';
  }

  @override
  String teacherManageExtSent(String date) {
    return 'gửi $date';
  }

  @override
  String get teacherManageExtHandle => 'Xử lý';

  @override
  String get teacherManageExtApproved => 'Đã duyệt';

  @override
  String get teacherManageExtRejected => 'Từ chối';

  @override
  String get teacherManageExtEmpty => 'Chưa có yêu cầu gia hạn.';

  @override
  String teacherManageExtSheetTitle(String name) {
    return '$name xin gia hạn';
  }

  @override
  String get teacherManageExtUntil => 'Cho đến';

  @override
  String get teacherManageExtUntilHint => 'Có thể đổi, tối đa 30 ngày sau hạn';

  @override
  String get teacherManageExtNote => 'Ghi chú (không bắt buộc)';

  @override
  String get teacherManageExtApprove => 'Duyệt';

  @override
  String get teacherManageExtReject => 'Từ chối';

  @override
  String get teacherManageExtApprovedToast => 'Đã duyệt gia hạn';

  @override
  String get teacherManageExtRejectedToast => 'Đã từ chối gia hạn';

  @override
  String get teacherManageRosterEmpty => 'Lớp chưa có học viên.';

  @override
  String get teacherManageReadOnly => 'Bạn chỉ có quyền xem bài này.';

  @override
  String get teacherManageErrNotPublished => 'Bài tập chưa công bố.';

  @override
  String get teacherManageErrNoClass =>
      'Bài tập không gắn với lớp nào nên không có danh sách học viên.';

  @override
  String get teacherManageErrAlreadyClosed => 'Bài tập đã đóng nhận bài.';

  @override
  String get teacherManageErrNotClosed => 'Bài tập đang mở nhận bài.';

  @override
  String get teacherManageErrNotOverdue =>
      'Chỉ cho 0 điểm khi đã hết hạn nộp (kể cả ân hạn và thời gian nộp muộn) hoặc bài đã đóng.';

  @override
  String get teacherManageErrNoDeadline =>
      'Bài tập không có hạn nộp nên không cần gia hạn.';

  @override
  String get teacherManageErrNotAutoJudged =>
      'Chỉ bài lập trình chấm bằng test mới chấm lại được.';

  @override
  String get teacherManageErrNoTestCases =>
      'Bài lập trình cần ít nhất một test case.';

  @override
  String get teacherManageErrClosed =>
      'Bài tập đã đóng, không nhận bài nộp mới.';

  @override
  String get teacherManageErrDeadlinePassed => 'Bài tập đã quá hạn nộp.';

  @override
  String get teacherManageErrReminderCooldown =>
      'Học viên vừa được nhắc, chỉ nhắc lại được sau 24 giờ.';

  @override
  String get teacherManageErrNothingToRemind =>
      'Không còn học viên nào chưa nộp để nhắc.';

  @override
  String get teacherManageErrStudentNotInClass =>
      'Học viên không thuộc lớp của bài tập.';

  @override
  String get teacherManageErrExtendNotLater =>
      'Hạn mới phải sau hạn nộp hiện tại.';

  @override
  String get teacherManageErrExtensionExists =>
      'Đã có một yêu cầu gia hạn đang chờ duyệt.';

  @override
  String get teacherManageErrExtensionNotPending =>
      'Yêu cầu gia hạn đã được xử lý.';

  @override
  String get teacherManageErrExtensionUntil =>
      'Hạn mới phải sau hạn nộp hiện tại và ở tương lai.';

  @override
  String get teacherManageErrExtensionTooLong =>
      'Chỉ gia hạn tối đa 30 ngày sau hạn nộp.';

  @override
  String get teacherManageErrDueInPast => 'Hạn nộp phải ở tương lai.';

  @override
  String teacherFinalOverrideAvgShort(String value) {
    return 'TB $value';
  }

  @override
  String teacherFinalOverrideGpaShort(String value) {
    return 'GPA $value';
  }

  @override
  String get teacherFinalOverrideManual => 'đã sửa tay';

  @override
  String teacherFinalOverrideAverage(String value) {
    return 'Điểm trung bình có trọng số: $value (tự tính, không sửa được)';
  }

  @override
  String get teacherFinalOverrideLetter => 'Điểm chữ';

  @override
  String get teacherFinalOverrideGpa => 'GPA';

  @override
  String get teacherFinalOverrideNotes => 'Ghi chú';

  @override
  String get teacherFinalOverrideHintAuto => 'Theo điểm tự tính';

  @override
  String teacherFinalOverrideHintManual(String value) {
    return 'Đã sửa tay · tự tính là $value';
  }

  @override
  String get teacherFinalOverrideGpaRange => 'Từ 0 đến 4';

  @override
  String get teacherFinalOverrideGpaInvalid => 'GPA phải từ 0 đến 4';

  @override
  String get teacherFinalOverrideInvalid =>
      'Điểm chữ phải có 1–5 ký tự và GPA phải từ 0 đến 4.';

  @override
  String get teacherFinalOverrideReset => 'Dùng lại điểm tự tính';

  @override
  String get teacherFinalOverrideLocked => 'Điểm đã chốt, không sửa được nữa.';

  @override
  String get parentRecordingChip => 'Bản ghi';

  @override
  String get parentRecordingInfoClass => 'Lớp';

  @override
  String get parentRecordingInfoTime => 'Thời gian';

  @override
  String get parentRecordingSection => 'Bản ghi buổi học';

  @override
  String get parentRecordingItem => 'Bản ghi buổi học';

  @override
  String parentRecordingPart(int part) {
    return 'Phần $part';
  }

  @override
  String get parentRecordingProcessing => 'Đang xử lý, quay lại sau ít phút';

  @override
  String get parentRecordingFailed => 'Bản ghi bị lỗi, không phát được';

  @override
  String get parentRecordingUnavailable => 'Chưa phát được bản ghi này';

  @override
  String get parentRecordingEmpty => 'Buổi này không có bản ghi.';

  @override
  String get parentRecordingLoadFailed => 'Chưa tải được bản ghi.';

  @override
  String get parentRecordingForbiddenTitle => 'Không xem được bản ghi';

  @override
  String get parentRecordingForbiddenText =>
      'Con không còn trong buổi học này nên bản ghi không mở được.';

  @override
  String parentRecordingForbiddenTextNamed(String name) {
    return '$name không còn trong buổi học này nên bản ghi không mở được.';
  }

  @override
  String get parentRecordingEvalSection => 'Đánh giá';

  @override
  String get parentRecordingEvalRow => 'Phiếu đánh giá buổi';

  @override
  String get parentRecordingEvalSub => 'Nhận xét và điểm tập trung';

  @override
  String parentRecordingDurationHm(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String parentRecordingDurationM(int minutes) {
    return '$minutes phút';
  }

  @override
  String get studentCodeHintButton => 'Gợi ý';

  @override
  String get studentCodeHintTitle => 'Gợi ý';

  @override
  String get studentCodeHintLastSubmission => 'Lần nộp gần nhất: ';

  @override
  String get studentCodeHintLevelLight => 'Gợi ý nhẹ';

  @override
  String get studentCodeHintLevelSpecific => 'Cụ thể hơn';

  @override
  String get studentCodeHintLevelClose => 'Gần đáp án';

  @override
  String get studentCodeHintThinking => 'Đang xem code của bạn…';

  @override
  String get studentCodeHintMore => 'Gợi ý kỹ hơn';

  @override
  String get studentCodeHintClose => 'Đóng';

  @override
  String get studentCodeHintCategorySyntax => 'Lỗi cú pháp';

  @override
  String get studentCodeHintCategoryRuntime => 'Lỗi chạy';

  @override
  String get studentCodeHintCategoryTimeLimit => 'Quá thời gian';

  @override
  String get studentCodeHintCategoryMemoryLimit => 'Quá bộ nhớ';

  @override
  String get studentCodeHintCategoryWrongAnswer => 'Sai kết quả';

  @override
  String get studentCodeHintRateLimitedTitle => 'Bạn hỏi hơi nhanh';

  @override
  String get studentCodeHintRateLimitedMessage =>
      'Chờ khoảng một phút rồi hỏi tiếp nhé.';

  @override
  String get studentCodeHintBusyTitle => 'Trợ lý đang bận';

  @override
  String get studentCodeHintBusyMessage => 'Thử lại sau nhé.';

  @override
  String get studentCodeHintFailedTitle => 'Chưa lấy được gợi ý';

  @override
  String get studentCodeHintEmptyCode =>
      'Viết vài dòng code rồi hỏi gợi ý nhé.';

  @override
  String get studentCodeHintTooLong =>
      'Code dài quá 20.000 ký tự, rút gọn rồi hỏi lại nhé.';

  @override
  String get teacherAiTitle => 'Trợ lý';

  @override
  String get teacherAiOpen => 'Hỏi trợ lý';

  @override
  String get teacherAiEmptyTitle => 'Trợ lý giảng dạy';

  @override
  String get teacherAiEmptyBody =>
      'Xem lớp, lịch dạy, bài tập, đơn nghỉ và gợi ý việc cần làm. Trợ lý chỉ đề xuất, bạn bấm xác nhận mới thực hiện.';

  @override
  String get teacherAiSuggestToday => 'Hôm nay tôi dạy những lớp nào?';

  @override
  String get teacherAiSuggestStudents => 'Lớp nào có học viên đáng lo?';

  @override
  String get teacherAiSuggestAbsences => 'Còn đơn xin nghỉ nào chờ duyệt?';

  @override
  String get teacherAiSuggestDeadlines =>
      'Bài nào sắp hết hạn mà nhiều em chưa nộp?';

  @override
  String get teacherAiInputHint => 'Hỏi về lớp, lịch dạy, bài tập…';

  @override
  String get teacherAiThinking => 'Đang xem lớp và lịch dạy…';

  @override
  String get teacherAiThisClass => 'Lớp này';

  @override
  String get teacherAiRemoveClass => 'Bỏ lớp, hỏi chung';

  @override
  String get teacherAiEntryTitle => 'Hỏi trợ lý về lớp này';

  @override
  String get teacherAiEntrySubtitle =>
      'Học viên cần chú ý, đơn nghỉ, bài chưa nộp';

  @override
  String get teacherAiSendToStudent => 'Gửi qua tin nhắn với học viên';

  @override
  String get teacherAiSendToParent => 'Gửi qua tin nhắn với phụ huynh';

  @override
  String get teacherAiApproveTitle => 'Duyệt đơn xin nghỉ';

  @override
  String get teacherAiRejectTitle => 'Từ chối đơn xin nghỉ';

  @override
  String get teacherAiExtendTitle => 'Dời hạn nộp bài';

  @override
  String get teacherAiExtendNewDeadline => 'Hạn mới';

  @override
  String get teacherAiExtendConfirm => 'Dời hạn';

  @override
  String get teacherAiExtendPast => 'Hạn mới phải ở tương lai';

  @override
  String get teacherAiExtendedToast => 'Đã dời hạn nộp bài';

  @override
  String get teacherAiSessionCreateTitle => 'Tạo buổi học';

  @override
  String get teacherAiSessionRescheduleTitle => 'Dời buổi học';

  @override
  String get teacherAiSessionDate => 'Ngày';

  @override
  String get teacherAiSessionFrom => 'Từ';

  @override
  String get teacherAiSessionTo => 'Đến';

  @override
  String get teacherAiSessionTopic => 'Chủ đề';

  @override
  String get teacherAiSessionCreate => 'Tạo buổi';

  @override
  String get teacherAiSessionReschedule => 'Dời buổi';

  @override
  String get teacherAiSessionCreatedToast => 'Đã tạo buổi học';

  @override
  String get teacherAiSessionRescheduledToast => 'Đã dời buổi học';

  @override
  String get teacherAiCancelTitle => 'Huỷ buổi học?';

  @override
  String get teacherAiCancelledToast => 'Đã huỷ buổi học';

  @override
  String get teacherAiOpenFailed => 'Không mở được nội dung này';

  @override
  String get teacherAiSentApproved => 'Đã duyệt đơn nghỉ';

  @override
  String get teacherAiSentRejected => 'Đã từ chối đơn nghỉ';

  @override
  String get teacherAiSentExtended => 'Đã dời hạn nộp';

  @override
  String get teacherAiSentLeave => 'Đã gửi đơn xin nghỉ';

  @override
  String get teacherAiSentSessionCreated => 'Đã tạo buổi học';

  @override
  String get teacherAiSentRescheduled => 'Đã dời buổi học';

  @override
  String get teacherAiSentCancelled => 'Đã huỷ buổi học';

  @override
  String get teacherAiSentStarted => 'Đã mở buổi Dạy ngay';

  @override
  String get teacherLiveEditAction => 'Sửa';

  @override
  String get teacherLiveEditTextOnly => 'Sửa tên, mô tả';

  @override
  String get teacherLiveEditTitle => 'Sửa buổi live';

  @override
  String get teacherLiveEditLockedNote =>
      'Buổi đã bắt đầu hoặc kết thúc: chỉ sửa được tên và mô tả';

  @override
  String get teacherLiveEditDescription => 'Mô tả';

  @override
  String get teacherLiveEditSaved => 'Đã lưu thay đổi';

  @override
  String get lessonCodeHistoryEmptyText => 'Các lần nộp bài này sẽ hiện ở đây.';

  @override
  String lessonCodeHistoryPassRule(int percent) {
    return 'đạt khi đúng từ $percent% test';
  }

  @override
  String get lessonCodeHistoryResult => 'Kết quả';

  @override
  String lessonCodeHistoryResultValue(
    String verdict,
    int passed,
    int total,
    int percent,
  ) {
    return '$verdict · $passed/$total test ($percent%)';
  }

  @override
  String get lessonCodeHistoryRunTime => 'Thời gian chạy';

  @override
  String get lessonCodeHistorySubmittedAt => 'Nộp lúc';

  @override
  String get lessonCodeHistoryError => 'Lỗi';

  @override
  String get lessonCodeHistoryReopen => 'Mở lại code này trong editor';

  @override
  String get liveAiTab => 'Hỏi AI';

  @override
  String get liveAiHostTab => 'AI';

  @override
  String liveAiFollowing(int count, String time) {
    return 'Bám sát $count đoạn lời giảng (đến $time)';
  }

  @override
  String get liveAiWithMaterials => 'có học liệu';

  @override
  String get liveAiMaterialsOnly => 'Đã có học liệu của giáo viên';

  @override
  String get liveAiWaiting => 'Chờ giáo viên bật chép lời…';

  @override
  String get liveAiRefresh => 'Cập nhật nội dung bài giảng';

  @override
  String get liveAiSummaryTitle => 'Buổi này đang nói về';

  @override
  String get liveAiSuggestionsTitle => 'Gợi ý câu hỏi';

  @override
  String get liveAiSuggestion1 => 'Tóm tắt nhanh phần thầy/cô vừa giảng';

  @override
  String get liveAiSuggestion2 => 'Giải thích lại ý chính vừa rồi kèm ví dụ';

  @override
  String get liveAiSuggestion3 =>
      'Có lỗi nào dễ gặp trong đoạn vừa giảng không?';

  @override
  String get liveAiEmptyHint =>
      'Hỏi về đoạn thầy/cô vừa giảng. AI bám sát lời giảng và học liệu của buổi này.';

  @override
  String get liveAiInputHint => 'Hỏi về bài giảng…';

  @override
  String get liveAiReading => 'Đang đọc nội dung bài giảng live…';

  @override
  String get liveAiQuestionInvalid => 'Câu hỏi phải từ 1 đến 2000 ký tự.';

  @override
  String get liveAiHostOnly =>
      'Chỉ giáo viên chủ phòng được cập nhật nội dung cho AI.';

  @override
  String get liveAiBusy => 'AI đang bận với buổi này. Thử lại sau ít phút.';

  @override
  String get liveAiContextTitle => 'Nội dung AI đang dùng';

  @override
  String get liveAiTranscriptLabel => 'Lời giảng';

  @override
  String liveAiTranscriptValue(int count, String time) {
    return '$count đoạn (đến $time)';
  }

  @override
  String get liveAiTranscriptNone =>
      'Chưa có (chép lời bằng mic chỉ có trên web)';

  @override
  String get liveAiMaterialsLabel => 'Học liệu';

  @override
  String liveAiMaterialsValue(String name, String count) {
    return '$name · $count ký tự';
  }

  @override
  String get liveAiMaterialsSet => 'Đã có';

  @override
  String get liveAiMaterialsNone => 'Chưa có';

  @override
  String get liveAiMaterialsEmpty =>
      'Chưa có học liệu. Thêm dàn ý hoặc tài liệu để AI trả lời học viên sát bài hơn.';

  @override
  String liveAiMaterialsGiven(String count) {
    return 'Đã đưa cho AI · $count ký tự';
  }

  @override
  String get liveAiMaterialsEarlier => 'Học liệu đã đưa trước đó';

  @override
  String get liveAiMaterialsReplaceHint => 'Học liệu mới sẽ thay học liệu cũ.';

  @override
  String get liveAiPastedName => 'Nội dung đã dán';

  @override
  String get liveAiUpload => 'Tải tệp lên';

  @override
  String get liveAiPaste => 'Dán nội dung';

  @override
  String get liveAiFileHint => 'PDF có chữ, DOCX, PPTX, TXT, MD · tối đa 3 MB';

  @override
  String get liveAiFileTooLarge => 'Tệp vượt quá 3 MB.';

  @override
  String get liveAiFileType => 'Chỉ nhận PDF, DOCX, PPTX, TXT hoặc MD.';

  @override
  String get liveAiFileUnreadableTitle => 'Không đọc được chữ trong tệp';

  @override
  String liveAiFileUnreadable(String name) {
    return '$name không có chữ đọc được. Dùng PDF có chữ, DOCX hoặc dán nội dung.';
  }

  @override
  String get liveAiFileEmpty => 'Tệp không có nội dung chữ.';

  @override
  String get liveAiTruncated => 'Tài liệu dài, AI chỉ dùng 12.000 ký tự đầu.';

  @override
  String get liveAiSaved => 'Đã đưa học liệu cho AI';

  @override
  String get liveAiSaving => 'Đang đưa cho AI…';

  @override
  String get liveAiPasteTitle => 'Dán nội dung cho AI';

  @override
  String get liveAiPasteSubtitle => 'Dàn ý, ghi chú bài giảng, đề bài…';

  @override
  String get liveAiPasteLabel => 'Nội dung';

  @override
  String liveAiPasteCounter(String count) {
    return '$count / 12.000 ký tự';
  }

  @override
  String get liveAiPasteTooLong => 'Tối đa 12.000 ký tự.';

  @override
  String get liveAiPasteSubmit => 'Đưa cho AI';

  @override
  String get liveAiCancel => 'Huỷ';

  @override
  String get liveAiWebOnlyTitle => 'Chỉ có trên web';

  @override
  String get liveAiWebOnlyBody =>
      'Chép lời bằng mic, chuẩn bị câu hỏi ôn tập và xem kết quả quiz.';

  @override
  String get liveAiLoadFailed => 'Chưa tải được trạng thái AI.';

  @override
  String get liveAiRetry => 'Thử lại';

  @override
  String get personalEventLabel => 'Lịch riêng';

  @override
  String get personalEventOnlyYou => 'Lịch riêng · chỉ bạn thấy';

  @override
  String get personalEventAddTitle => 'Thêm lịch riêng';

  @override
  String get personalEventEditTitle => 'Sửa lịch riêng';

  @override
  String get personalEventFieldTitle => 'Tên';

  @override
  String get personalEventFieldDate => 'Ngày';

  @override
  String get personalEventAllDay => 'Cả ngày';

  @override
  String get personalEventFieldStart => 'Bắt đầu';

  @override
  String get personalEventFieldEnd => 'Kết thúc';

  @override
  String get personalEventFieldLocation => 'Địa điểm';

  @override
  String get personalEventFieldReminder => 'Nhắc trước';

  @override
  String get personalEventFieldNote => 'Ghi chú';

  @override
  String get personalEventFieldTime => 'Thời gian';

  @override
  String get personalEventReminderNone => 'Không nhắc';

  @override
  String personalEventReminderMinutes(int count) {
    return '$count phút';
  }

  @override
  String personalEventReminderHours(int count) {
    return '$count giờ';
  }

  @override
  String personalEventReminderDays(int count) {
    return '$count ngày';
  }

  @override
  String personalEventRemindBefore(String value) {
    return 'nhắc trước $value';
  }

  @override
  String get personalEventTitleRequired => 'Nhập tên lịch';

  @override
  String get personalEventEndBeforeStart => 'Phải sau giờ bắt đầu';

  @override
  String get personalEventSave => 'Lưu';

  @override
  String get personalEventCancel => 'Huỷ';

  @override
  String get personalEventDelete => 'Xoá';

  @override
  String get personalEventEditAction => 'Sửa';

  @override
  String personalEventDeleteTitle(String title) {
    return 'Xoá \"$title\"?';
  }

  @override
  String get personalEventDeleteMessage =>
      'Lịch riêng này sẽ bị xoá khỏi lịch của bạn.';

  @override
  String get personalEventSavedMessage => 'Đã lưu lịch riêng';

  @override
  String get personalEventDeletedMessage => 'Đã xoá lịch riêng';

  @override
  String get personalEventSaveError =>
      'Không lưu được lịch riêng. Vui lòng thử lại.';

  @override
  String get personalEventDeleteError =>
      'Không xoá được lịch riêng. Vui lòng thử lại.';

  @override
  String get personalEventGone => 'Lịch riêng này không còn nữa.';

  @override
  String get teacherQuizManageMore => 'Thao tác quiz';

  @override
  String get teacherQuizManageDuplicate => 'Nhân bản';

  @override
  String get teacherQuizManageDuplicateHint => 'Tạo bản sao để sửa riêng';

  @override
  String get teacherQuizManageDelete => 'Xoá quiz';

  @override
  String get teacherQuizManageDeleteHint => 'Gỡ khỏi bài học, mất các lượt làm';

  @override
  String get teacherQuizManageDuplicated =>
      'Đã tạo bản sao. Bạn đang sửa bản sao.';

  @override
  String get teacherQuizManageDuplicateFailed => 'Không nhân bản được';

  @override
  String get teacherQuizManageDeleteFailed => 'Không xoá được';

  @override
  String teacherQuizManageDeleteTitle(String title) {
    return 'Xoá \"$title\"?';
  }

  @override
  String get teacherQuizManageDeleteBody =>
      'Quiz sẽ bị gỡ khỏi các bài học đang dùng. Thao tác này không hoàn tác được.';

  @override
  String teacherQuizManageDeleteBodyAttempts(int count) {
    return 'Quiz sẽ bị gỡ khỏi các bài học đang dùng và $count lượt làm của học viên không xem lại được nữa.';
  }

  @override
  String get teacherQuizManageErrPendingReview =>
      'Khoá học đang chờ duyệt. Rút yêu cầu duyệt trên web rồi thử lại.';

  @override
  String get teacherQuizManageErrContest =>
      'Quiz đang được dùng cho một cuộc thi đang chờ duyệt, đã công bố hoặc đã huỷ.';

  @override
  String get teacherQuizManageErrForbidden =>
      'Chỉ người tạo quiz, giảng viên của khoá học hoặc admin được thao tác.';

  @override
  String get teacherQuizManageErrLessonLocked =>
      'Bài học đang bị khoá nên chưa thay đổi được quiz.';

  @override
  String get teacherExerciseManageMore => 'Thao tác bài code';

  @override
  String get teacherExerciseManageDelete => 'Xoá bài code';

  @override
  String get teacherExerciseManageDeleteHint =>
      'Học viên không mở được bài này nữa';

  @override
  String teacherExerciseManageDeleteTitle(String title) {
    return 'Xoá \"$title\"?';
  }

  @override
  String get teacherExerciseManageDeleteBody =>
      'Học viên sẽ không mở được bài code này trong các bài học đang dùng. Các lượt nộp vẫn được giữ trên hệ thống.';

  @override
  String get teacherExerciseManageDeleteFailed => 'Không xoá được bài code';

  @override
  String teacherExerciseManageEditTest(int number) {
    return 'Sửa test $number';
  }

  @override
  String get teacherExerciseManageRegradeNote =>
      'Sửa test sẽ chấm lại các bài đã nộp.';

  @override
  String get teacherExerciseManageSubmissionsTab => 'Bài nộp';

  @override
  String get teacherExerciseManageNoSubmissions =>
      'Chưa có học viên nào nộp bài này.';

  @override
  String teacherExerciseManageSubmissionCount(int count) {
    return '$count lượt nộp · mới nhất trước';
  }

  @override
  String teacherExerciseManageTests(int passed, int total) {
    return '$passed/$total test';
  }

  @override
  String teacherExerciseManageSubmissionTitle(String name) {
    return 'Lượt nộp · $name';
  }

  @override
  String get teacherExerciseManageStudent => 'Học viên';

  @override
  String get teacherExerciseManageResult => 'Kết quả';

  @override
  String get teacherExerciseManageRun => 'Chạy';

  @override
  String get teacherExerciseManageLanguage => 'Ngôn ngữ';

  @override
  String get teacherExerciseManageSubmittedAt => 'Nộp lúc';

  @override
  String get teacherExerciseManageErrorOutput => 'Thông báo lỗi';

  @override
  String get teacherExerciseManageVerdictAccepted => 'Đúng';

  @override
  String get teacherExerciseManageVerdictWrong => 'Sai kết quả';

  @override
  String get teacherExerciseManageVerdictTime => 'Quá thời gian';

  @override
  String get teacherExerciseManageVerdictMemory => 'Quá bộ nhớ';

  @override
  String get teacherExerciseManageVerdictCompile => 'Lỗi biên dịch';

  @override
  String get teacherExerciseManageVerdictRuntime => 'Lỗi khi chạy';

  @override
  String get teacherExerciseManageVerdictPending => 'Đang chấm';

  @override
  String get teacherExerciseManageVerdictSystem => 'Lỗi hệ thống chấm';

  @override
  String get teacherExerciseManageVerdictOther => 'Chưa rõ';

  @override
  String get studentExtensionRequestButton => 'Xin gia hạn';

  @override
  String get studentExtensionSheetTitle => 'Xin gia hạn';

  @override
  String studentExtensionCurrentDue(String date) {
    return 'Hạn hiện tại: $date';
  }

  @override
  String get studentExtensionUntilLabel => 'Gia hạn đến';

  @override
  String get studentExtensionUntilHint => 'Tối đa 30 ngày sau hạn hiện tại';

  @override
  String get studentExtensionReasonLabel => 'Lý do';

  @override
  String get studentExtensionReasonRequired => 'Nhập lý do xin gia hạn';

  @override
  String get studentExtensionReviewNote =>
      'Giáo viên sẽ duyệt trong mục việc cần làm. Bạn được báo khi có kết quả.';

  @override
  String get studentExtensionSend => 'Gửi';

  @override
  String get studentExtensionSent => 'Đã gửi yêu cầu gia hạn';

  @override
  String get studentExtensionPendingTitle => 'Đang chờ duyệt gia hạn';

  @override
  String studentExtensionPendingDetail(String until, String sent) {
    return 'Xin đến $until · gửi lúc $sent';
  }

  @override
  String get studentExtensionApprovedTitle => 'Đã được gia hạn';

  @override
  String studentExtensionApprovedDetail(String date) {
    return 'Được duyệt đến $date';
  }

  @override
  String get studentExtensionRejectedTitle => 'Không được gia hạn';

  @override
  String studentExtensionRejectedNote(String note) {
    return '\"$note\" · Bạn có thể gửi lại.';
  }

  @override
  String get studentExtensionRejectedNoNote =>
      'Giáo viên không ghi chú. Bạn có thể gửi lại.';

  @override
  String get studentExtensionExtendedChip => 'Đã gia hạn';

  @override
  String get studentExtensionErrorTooLong =>
      'Chỉ được gia hạn tối đa 30 ngày sau hạn hiện tại';

  @override
  String get studentExtensionErrorUntil =>
      'Hạn mới phải sau hạn hiện tại và ở tương lai';

  @override
  String get studentExtensionErrorExists =>
      'Bạn đã có một yêu cầu đang chờ duyệt cho bài này';

  @override
  String get studentExtensionErrorNoDeadline =>
      'Bài tập không có hạn nộp nên không cần gia hạn';

  @override
  String get studentExtensionErrorArchived =>
      'Lớp đã lưu trữ, không gửi được yêu cầu';

  @override
  String get studentExtensionErrorForbidden =>
      'Chỉ học viên đang học lớp mới xin gia hạn được';

  @override
  String get studentExtensionErrorGeneric =>
      'Không gửi được yêu cầu. Thử lại sau.';

  @override
  String parentPermSummary(String items) {
    return 'xem $items';
  }

  @override
  String get parentPermSummaryNone => 'không xem được gì';

  @override
  String get parentPermItemProgress => 'tiến độ';

  @override
  String get parentPermItemGrades => 'điểm';

  @override
  String get parentPermItemAttendance => 'điểm danh';

  @override
  String parentPermLinkedSince(String date) {
    return 'liên kết từ $date';
  }

  @override
  String get parentPermProgressTitle => 'Xem tiến độ học';

  @override
  String get parentPermProgressSub =>
      'Bài đã học, chuỗi ngày học, thời gian học';

  @override
  String get parentPermGradesTitle => 'Xem điểm';

  @override
  String get parentPermGradesSub => 'Điểm bài tập, quiz, điểm tổng kết';

  @override
  String get parentPermAttendanceTitle => 'Xem điểm danh';

  @override
  String get parentPermAttendanceSub => 'Có mặt, vắng, đi muộn ở các buổi học';

  @override
  String get parentPermMinorTitle => 'Phụ huynh đang quản lý tài khoản';

  @override
  String get parentPermMinorText =>
      'Bạn dưới 18 tuổi nên chỉ bật thêm được quyền, không tắt được.';

  @override
  String get parentPermSaved => 'Đã lưu quyền xem của phụ huynh.';

  @override
  String get parentPermSaveFailed => 'Không lưu được quyền xem. Thử lại sau.';

  @override
  String get teacherSubstituteSearchHint => 'Tìm giáo viên';

  @override
  String get teacherSubstituteBusy => 'Bận giờ này';

  @override
  String get teacherSubstituteNoResults => 'Không tìm thấy giáo viên phù hợp';

  @override
  String get teacherRoleMakePrimary => 'Đặt làm giáo viên chính';

  @override
  String teacherRoleMakePrimaryHint(String name) {
    return '$name sẽ thành trợ giảng';
  }

  @override
  String get teacherRoleRemove => 'Gỡ khỏi lớp';

  @override
  String teacherRoleConfirmTitle(String name) {
    return 'Đặt $name làm giáo viên chính?';
  }

  @override
  String teacherRoleConfirmMessage(String name, String className) {
    return '$name sẽ chuyển thành trợ giảng của lớp $className.';
  }

  @override
  String teacherRoleConfirmNoPrimary(String className) {
    return 'Giáo viên này sẽ thành giáo viên chính của lớp $className.';
  }

  @override
  String get teacherRoleConfirm => 'Đồng ý';

  @override
  String get teacherRolePromoted => 'Đã đổi giáo viên chính';

  @override
  String get teacherRoleForbidden =>
      'Chỉ quản trị tổ chức mới đổi được giáo viên chính.';

  @override
  String get teacherRolePersonalOnly =>
      'Lớp cá nhân không đổi được giáo viên chính.';

  @override
  String get codeWebRecommendation =>
      'Để làm việc với bài code thuận tiện hơn trên màn hình lớn, bạn nên dùng bản web.';

  @override
  String get teacherRoomNone => 'Không có phòng';

  @override
  String get teacherRoomInherited => 'Dùng phòng của lớp';

  @override
  String get teacherRoomChoose => 'Chọn phòng';

  @override
  String get teacherRoomLoadFailed => 'Không tải được phòng';

  @override
  String get teacherRoomUnavailable => 'Phòng hiện tại không khả dụng';

  @override
  String teacherGenerateSummary(int created, int skipped) {
    return 'Đã tạo $created buổi; bỏ qua $skipped buổi';
  }

  @override
  String get teacherGenerateSkippedRoomBusy => 'Phòng đã được đặt';

  @override
  String get teacherGenerateSkippedOverlap => 'Trùng lịch học';

  @override
  String get teacherGenerateSkippedDuplicate => 'Buổi học đã tồn tại';

  @override
  String get teacherGenerateSkippedCancelled => 'Buổi học đã hủy';

  @override
  String get teacherGenerateSkippedUnknown => 'Không tạo được buổi học';

  @override
  String get studentLiveAssignmentsMore => 'Tải thêm';

  @override
  String get teacherLiveRoomCloseWarning =>
      'Buổi học đã kết thúc nhưng một số người có thể vẫn còn kết nối.';

  @override
  String get teacherStartNowSessionGone =>
      'Buổi học này không còn diễn ra. Đóng bảng này rồi bắt đầu buổi mới.';
}
