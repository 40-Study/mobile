import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:study/di/di_container.dart';
import 'package:study/l10n/app_localizations.dart';

const teacherDevSamplesEnabled =
    !kReleaseMode &&
    String.fromEnvironment('ENV', defaultValue: 'dev') == 'dev';

/// Reuses the application's authenticated Dio and token-refresh lifecycle.
class TeacherApi {
  TeacherApi({Dio? dio}) : dio = dio ?? diContainer<Dio>();
  final Dio dio;

  String _path(String path) => path.startsWith('/api/')
      ? path
      : '/api${path.startsWith('/') ? path : '/$path'}';

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      (await dio.get<dynamic>(_path(path), queryParameters: query)).data;
  Future<dynamic> post(String path, {dynamic data}) async =>
      (await dio.post<dynamic>(_path(path), data: data)).data;
  Future<dynamic> put(String path, {dynamic data}) async =>
      (await dio.put<dynamic>(_path(path), data: data)).data;
  Future<dynamic> patch(String path, {dynamic data}) async =>
      (await dio.patch<dynamic>(_path(path), data: data)).data;
  Future<dynamic> delete(String path, {dynamic data}) async =>
      (await dio.delete<dynamic>(_path(path), data: data)).data;
}

Map<String, dynamic> teacherMap(dynamic value) {
  if (value is! Map) return <String, dynamic>{};
  final map = Map<String, dynamic>.from(value);
  if (map['data'] is Map && !map.containsKey('id')) {
    return Map<String, dynamic>.from(map['data'] as Map);
  }
  return map;
}

List<Map<String, dynamic>> teacherList(
  dynamic value, {
  List<String> keys = const [],
}) {
  if (value is List)
    return value
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  if (value is! Map) return [];
  for (final key in [...keys, 'data', 'items']) {
    final child = value[key];
    if (child is List) return teacherList(child);
    if (child is Map) {
      final result = teacherList(child, keys: keys);
      if (result.isNotEmpty) return result;
    }
  }
  return [];
}

/// Fallback `vi` khi caller chưa truyền l10n (data layer không có context).
AppLocalizations teacherL10n([AppLocalizations? l10n]) =>
    l10n ?? lookupAppLocalizations(const Locale('vi'));

/// Mã lỗi nội bộ của teacher data layer, map ra text ở [teacherErrorMessage].
enum TeacherErrorCode {
  workplaceInactiveMember,
  workplaceUnavailable,
  noNewSession,
  videoMismatch,
  uploadSessionInvalid,
  storageUrlInvalid,
  chunkUnconfirmed;

  String text(AppLocalizations l10n) => switch (this) {
    workplaceInactiveMember => l10n.teacherErrorWorkplaceInactiveMember,
    workplaceUnavailable => l10n.teacherErrorWorkplaceUnavailable,
    noNewSession => l10n.teacherErrorNoNewSession,
    videoMismatch => l10n.teacherErrorVideoMismatch,
    uploadSessionInvalid => l10n.teacherErrorUploadSessionInvalid,
    storageUrlInvalid => l10n.teacherErrorStorageUrlInvalid,
    chunkUnconfirmed => l10n.teacherErrorChunkUnconfirmed,
  };
}

/// Giữ kiểu FormatException cho caller cũ; message mặc định là bản `vi`.
class TeacherFormatException extends FormatException {
  TeacherFormatException(this.code) : super(code.text(teacherL10n()));
  final TeacherErrorCode code;
}

String teacherErrorMessage(Object error, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);
  if (error is DioException) {
    final body = error.response?.data;
    if (body is Map) {
      final detail = body['error'];
      final message = body['message'];
      if (detail is String &&
          detail.isNotEmpty &&
          (error.response?.statusCode ?? 500) < 500)
        return detail;
      if (message is String &&
          message.isNotEmpty &&
          (error.response?.statusCode ?? 500) < 500)
        return message;
    }
    if ([
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ].contains(error.type)) {
      return t.teacherErrorTimeout;
    }
    return switch (error.response?.statusCode) {
      401 => t.teacherErrorSessionExpired,
      403 => t.teacherErrorForbidden,
      404 => t.teacherErrorNotFound,
      409 => t.teacherErrorConflict,
      _ => t.teacherErrorServerUnavailable,
    };
  }
  if (error is TeacherFormatException) return error.code.text(t);
  if (error is FormatException) return error.message;
  return t.teacherErrorGeneric;
}
