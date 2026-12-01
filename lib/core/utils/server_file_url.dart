import 'package:flutter/foundation.dart';

/// URL file do server cấp (MinIO presigned: đính kèm, PDF, bản ghi, tài liệu).
/// Release chỉ nhận `https`; debug/profile nhận thêm `http` vì MinIO dev
/// không có TLS (`MINIO_PUBLIC_ENDPOINT=http://…`). Luôn cần host, cấm userinfo.
Uri? safeServerFileUri(String? raw, {bool allowInsecure = !kReleaseMode}) {
  final uri = Uri.tryParse(raw?.trim() ?? '');
  if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
  return switch (uri.scheme) {
    'https' => uri,
    'http' when allowInsecure => uri,
    _ => null,
  };
}
