/// Cấu hình lúc build, truyền bằng `--dart-define-from-file=.env.<env>`
/// (file dạng `KEY=VALUE`, xem `.env.example`). Không đóng gói file .env vào
/// app: giá trị được biên dịch thẳng thành hằng số.
///
/// Không có define nào (vd `flutter test`, CI) thì mọi giá trị là rỗng/false.
abstract final class Env {
  /// `dev` | `qa` | `prod`. Đặt `ENV=` trong file .env hoặc `--dart-define`.
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// URL backend API.
  static const String baseUrl = String.fromEnvironment('BASE_URL');

  /// Certificate pinning cho host của [baseUrl]: danh sách SHA-256 (base64)
  /// của SPKI, phân tách dấu phẩy, nên có ≥ 2 pin (hiện tại + dự phòng) để
  /// xoay khoá. Rỗng ⇒ tắt pinning. Cách lấy pin: xem `.env.example`.
  static const String certPins = String.fromEnvironment('CERT_PINS');

  /// URL web public (https) cho link verify chứng chỉ.
  static const String webUrl = String.fromEnvironment('WEB_URL');

  /// Chỉ nhận đúng chữ `true` (viết thường).
  static const bool forceShowOnboarding = bool.fromEnvironment(
    'FORCE_SHOW_ONBOARDING',
  );

  // Firebase Cloud Messaging: thiếu khoá nào thì tắt push.
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String firebaseAndroidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const String firebaseAndroidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const String firebaseIosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
  );
  static const String firebaseIosAppId = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID',
  );
  static const String firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );
}
