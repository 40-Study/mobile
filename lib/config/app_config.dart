import 'package:study/config/env.dart';
import 'package:study/config/environment.dart';

/// Cấu hình app, mặc định lấy từ [Env] (dart-define lúc build). Test có thể
/// truyền giá trị riêng qua constructor.
class AppConfig {
  const AppConfig({
    this.baseUrl = Env.baseUrl,
    bool forceShowOnboarding = Env.forceShowOnboarding,
  }) : _forceShowOnboarding = forceShowOnboarding;

  final String baseUrl;
  final bool _forceShowOnboarding;

  String get url => baseUrl;

  bool get forceShowOnboarding {
    if (Environment<AppConfig>.instance().isRelease) {
      return false;
    }
    return _forceShowOnboarding;
  }
}

/// Có bắt buộc https cho BASE_URL không: build type release (ENV=prod) hoặc
/// flavor native `prod` ([flavor] lấy từ `appFlavor`).
bool requiresHttpsBaseUrl({
  required bool isReleaseBuildType,
  required String? flavor,
}) => isReleaseBuildType || flavor == 'prod';

/// Bản release bắt buộc gọi API qua https. Ném [StateError] nếu [url] không
/// parse được, có khoảng trắng, scheme khác `https` hoặc host rỗng. Dev/QA không bị chặn.
void validateReleaseBaseUrl(String url, {required bool isRelease}) {
  if (!isRelease) return;
  final value = url.trim();
  // Uri.tryParse nhận cả 'https:// x' (host "%20x") nên chặn khoảng trắng riêng.
  final uri = RegExp(r'\s').hasMatch(value) ? null : Uri.tryParse(value);
  final ok = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  if (!ok) {
    throw StateError(
      'BASE_URL của bản release phải là URL https:// có host '
      '(nhận được: "${value.isEmpty ? '<rỗng>' : value}"). '
      'Build bằng --dart-define-from-file=.env.prod với BASE_URL=https://...',
    );
  }
}
