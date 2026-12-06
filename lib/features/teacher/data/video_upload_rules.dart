import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;

/// Upload id: DTO dùng `upload_id`, model (list incomplete) dùng `id`.
String? teacherVideoUploadId(Map<String, dynamic>? data) {
  final id = data?['upload_id'] ?? data?['id'];
  return id == null || '$id'.isEmpty ? null : '$id';
}

/// localhost/loopback hoặc IP LAN private (MinIO dev trên máy thật).
bool teacherIsLocalStorageHost(String host) {
  if (host == 'localhost') return true;
  final ip = InternetAddress.tryParse(host);
  if (ip == null) return false;
  if (ip.isLoopback) return true;
  if (ip.type != InternetAddressType.IPv4) return false;
  final b = ip.rawAddress;
  return b[0] == 10 ||
      (b[0] == 192 && b[1] == 168) ||
      (b[0] == 172 && b[1] >= 16 && b[1] <= 31);
}

/// Link ký sẵn của kho: chỉ HTTPS; http chỉ cho MinIO local/LAN ở build
/// không phải release.
bool teacherVideoStorageUrlAllowed(Uri url, {bool release = kReleaseMode}) {
  if (url.scheme == 'https') return true;
  return !release &&
      url.scheme == 'http' &&
      teacherIsLocalStorageHost(url.host);
}

/// Content-Type theo đuôi file video (mặc định mp4).
String teacherVideoContentType(String fileName) =>
    switch (fileName.split('.').last.toLowerCase()) {
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'm4v' => 'video/x-m4v',
      _ => 'video/mp4',
    };
