import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

/// Người dùng đóng trình duyệt/huỷ phiên xác thực.
class OAuthBrowserCancelled implements Exception {
  const OAuthBrowserCancelled();
}

/// Không mở được trình duyệt hệ thống (không có trình duyệt, lỗi native).
class OAuthBrowserUnavailable implements Exception {
  const OAuthBrowserUnavailable();
}

/// Lớp bọc trình duyệt xác thực để mock trong test.
abstract interface class OAuthBrowser {
  /// Mở [url] trong trình duyệt hệ thống, trả về URL deep link đầu tiên có
  /// scheme [callbackScheme]. Huỷ → [OAuthBrowserCancelled].
  Future<String> authenticate({
    required Uri url,
    required String callbackScheme,
  });
}

/// Custom Tabs/Auth Tab (Android) và ASWebAuthenticationSession (iOS),
/// không dùng WebView nhúng (RFC 8252 §8.12).
class FlutterWebAuth2Browser implements OAuthBrowser {
  const FlutterWebAuth2Browser();

  @override
  Future<String> authenticate({
    required Uri url,
    required String callbackScheme,
  }) async {
    try {
      return await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: callbackScheme,
        // Quay lại app mà chưa có deep link = huỷ, không treo Future
        options: const FlutterWebAuth2Options(cancelOnResume: true),
      );
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') throw const OAuthBrowserCancelled();
      throw const OAuthBrowserUnavailable();
    }
  }
}
