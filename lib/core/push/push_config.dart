import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Cấu hình Firebase đọc từ file `.env.*` (không cần `google-services.json` /
/// `GoogleService-Info.plist`). Thiếu khoá nào → `null` = tắt push, app vẫn
/// chạy bình thường (thông báo trong app + WebSocket như cũ).
///
/// Khoá cần có (Firebase Console > Project settings > Your apps):
/// - `FIREBASE_PROJECT_ID`
/// - `FIREBASE_MESSAGING_SENDER_ID` (Project number)
/// - `FIREBASE_ANDROID_API_KEY`, `FIREBASE_ANDROID_APP_ID` (app Android)
/// - `FIREBASE_IOS_API_KEY`, `FIREBASE_IOS_APP_ID`, `FIREBASE_IOS_BUNDLE_ID`
///   (app iOS)
FirebaseOptions? firebaseOptionsFromEnv() {
  if (kIsWeb) return null;
  String? read(String key) {
    final v = dotenv.maybeGet(key)?.trim();
    return (v == null || v.isEmpty) ? null : v;
  }

  final projectId = read('FIREBASE_PROJECT_ID');
  final senderId = read('FIREBASE_MESSAGING_SENDER_ID');
  if (projectId == null || senderId == null) return null;

  if (Platform.isAndroid) {
    final apiKey = read('FIREBASE_ANDROID_API_KEY');
    final appId = read('FIREBASE_ANDROID_APP_ID');
    if (apiKey == null || appId == null) return null;
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
    );
  }
  if (Platform.isIOS) {
    final apiKey = read('FIREBASE_IOS_API_KEY');
    final appId = read('FIREBASE_IOS_APP_ID');
    if (apiKey == null || appId == null) return null;
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      iosBundleId: read('FIREBASE_IOS_BUNDLE_ID'),
    );
  }
  return null;
}

/// Nền tảng gửi lên `POST /api/notifications/devices`.
String? pushPlatformName() {
  if (kIsWeb) return null;
  if (Platform.isAndroid) return 'android';
  if (Platform.isIOS) return 'ios';
  return null;
}
