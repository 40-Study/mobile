import 'package:flutter/foundation.dart';

/// URL WebSocket từ base API: `https→wss`, `http→ws`, thêm `/api/ws`.
/// Base không hợp lệ hoặc scheme lạ → null (không nối).
/// Bản release chỉ cho `wss` (không gửi token qua kênh không mã hoá).
Uri? realtimeUrlFromApiBase(
  String apiBase, {
  bool allowInsecure = !kReleaseMode,
}) {
  final raw = apiBase.trim();
  if (raw.isEmpty) return null;
  final base = Uri.tryParse(raw);
  if (base == null || base.host.isEmpty) return null;
  final scheme = switch (base.scheme) {
    'https' => 'wss',
    'http' when allowInsecure => 'ws',
    _ => null,
  };
  if (scheme == null) return null;
  // Base có thể là `https://host` hoặc `https://host/api`
  var path = base.path.replaceAll(RegExp(r'/+$'), '');
  if (!path.endsWith('/api')) path = '$path/api';
  return Uri(
    scheme: scheme,
    host: base.host,
    port: base.hasPort ? base.port : null,
    path: '$path/ws',
  );
}
