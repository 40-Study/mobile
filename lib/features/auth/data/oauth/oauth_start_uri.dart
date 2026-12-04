import 'dart:convert';

import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_callback.dart';
import 'package:study/features/auth/data/oauth/oauth_pkce.dart';

// Giới hạn của backend (validateMobileStart, so bằng số byte)
const _maxDeviceNameBytes = 100;
const _maxOsBytes = 50;
final _uuidRe = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// URL bắt đầu luồng OAuth mobile, mở trong trình duyệt hệ thống:
/// GET {baseUrl}/api/auth/oauth/{provider}?redirect_uri&code_challenge&...
Uri buildOAuthStartUri({
  required String baseUrl,
  required String provider,
  required String codeChallenge,
  required DeviceInfoModel deviceInfo,
}) {
  final base = Uri.parse(baseUrl);
  final basePath = base.path.endsWith('/')
      ? base.path.substring(0, base.path.length - 1)
      : base.path;
  return base.replace(
    path: '$basePath/api/auth/oauth/$provider',
    queryParameters: {
      'redirect_uri': OAuthMobileConfig.redirectUri,
      'code_challenge': codeChallenge,
      'code_challenge_method': PkcePair.method,
      // device_id sai dạng UUID làm backend trả invalid_request → bỏ hẳn
      if (_uuidRe.hasMatch(deviceInfo.deviceId))
        'device_id': deviceInfo.deviceId,
      'device_name': truncateUtf8(deviceInfo.deviceName, _maxDeviceNameBytes),
      'os': truncateUtf8(deviceInfo.os, _maxOsBytes),
    },
  );
}

/// Cắt chuỗi để độ dài UTF-8 ≤ [maxBytes], không cắt giữa ký tự.
String truncateUtf8(String value, int maxBytes) {
  if (utf8.encode(value).length <= maxBytes) return value;
  final buf = StringBuffer();
  var bytes = 0;
  for (final rune in value.runes) {
    final ch = String.fromCharCode(rune);
    final len = utf8.encode(ch).length;
    if (bytes + len > maxBytes) break;
    buf.write(ch);
    bytes += len;
  }
  return buf.toString();
}
