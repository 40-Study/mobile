import 'dart:io';

import 'package:dio/dio.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/video_upload_rules.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart';

/// Storage requests deliberately use a separate client, without auth
/// interceptors (thêm Bearer sẽ hỏng chữ ký link).
class TeacherVideoUploadRepositoryImpl implements TeacherVideoUploadRepository {
  TeacherVideoUploadRepositoryImpl(this._api, {Dio? storageClient})
    : _storage = storageClient ?? Dio(),
      _ownsStorage = storageClient == null;

  final TeacherApi _api;
  final Dio _storage;

  /// Client kho do repo tự tạo → repo đóng; client truyền vào thì không.
  final bool _ownsStorage;

  /// Đóng client kho tự tạo. Chỉ nơi tạo repo (không phải bản DI dùng chung)
  /// mới gọi.
  void dispose() {
    if (_ownsStorage) _storage.close();
  }

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> myCourses() => teacherGuard(
    () async => teacherList(
      await _api.get('/courses/mine', query: {'page_size': 100}),
      keys: const ['courses'],
    ),
  );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> incomplete() => teacherGuard(
    () async => teacherList(await _api.get('/videos/upload/incomplete')),
  );

  @override
  Future<ApiResult<Map<String, dynamic>?>> upload({
    required File file,
    required String fileName,
    required String resourceId,
    String? resumeId,
    required CancelToken cancelToken,
    void Function(Map<String, dynamic> session)? onSession,
    void Function(double progress)? onProgress,
  }) => teacherGuard(() async {
    try {
      return await _upload(
        file: file,
        fileName: fileName,
        resourceId: resourceId,
        resumeId: resumeId,
        cancel: cancelToken,
        onSession: onSession,
        onProgress: onProgress,
      );
    } on DioException catch (e) {
      // Tạm dừng/huỷ: không phải lỗi
      if (e.type == DioExceptionType.cancel) return null;
      rethrow;
    }
  });

  Future<Map<String, dynamic>?> _upload({
    required File file,
    required String fileName,
    required String resourceId,
    required String? resumeId,
    required CancelToken cancel,
    required void Function(Map<String, dynamic> session)? onSession,
    required void Function(double progress)? onProgress,
  }) async {
    final size = await file.length();
    final contentType = teacherVideoContentType(fileName);
    final Map<String, dynamic> session;
    if (resumeId != null) {
      session = teacherMap(await _api.get('/videos/upload/$resumeId/resume'));
      onSession?.call(session);
      if (session['can_resume'] != true ||
          session['file_name'] != fileName ||
          session['file_size'] != size) {
        throw TeacherFormatException(TeacherErrorCode.videoMismatch);
      }
    } else {
      session = teacherMap(
        await _api.post(
          '/videos/upload/init',
          data: {
            'resource_id': resourceId,
            'resource_type': 'course',
            'original_file_name': fileName,
            'content_type': contentType,
            'file_size': size,
          },
        ),
      );
      onSession?.call(session);
    }
    final id = teacherVideoUploadId(session);
    final chunkSize = (session['chunk_size'] as num?)?.toInt() ?? 0;
    final total = (session['total_chunks'] as num?)?.toInt() ?? 0;
    if (chunkSize <= 0 || total <= 0 || id == null) {
      throw TeacherFormatException(TeacherErrorCode.uploadSessionInvalid);
    }
    final completed = (session['completed_chunks'] as List? ?? [])
        .whereType<num>()
        .map((e) => e.toInt())
        .toSet();
    for (var chunk = 1; chunk <= total; chunk++) {
      if (cancel.isCancelled) return null;
      if (completed.contains(chunk)) continue;
      final urls = teacherMap(
        await _api.post(
          '/videos/upload/presigned-urls',
          data: {
            'upload_id': id,
            'chunk_numbers': [chunk],
          },
        ),
      );
      final entry = teacherList(urls, keys: const ['urls']).first;
      final url = Uri.parse('${entry['url']}');
      if (!teacherVideoStorageUrlAllowed(url)) {
        throw TeacherFormatException(TeacherErrorCode.storageUrlInvalid);
      }
      final start = (chunk - 1) * chunkSize;
      final end = (start + chunkSize).clamp(0, size);
      final done = completed.length;
      final response = await _storage.put<dynamic>(
        url.toString(),
        data: file.openRead(start, end),
        cancelToken: cancel,
        options: Options(
          headers: {
            HttpHeaders.contentLengthHeader: end - start,
            HttpHeaders.contentTypeHeader: contentType,
          },
        ),
        onSendProgress: (sent, _) => onProgress?.call(
          ((done + sent / (end - start)) / total).clamp(0, 1).toDouble(),
        ),
      );
      final etag = response.headers.value('etag');
      if (etag == null || etag.isEmpty) {
        throw TeacherFormatException(TeacherErrorCode.chunkUnconfirmed);
      }
      await _api.post(
        '/videos/upload/chunk-complete',
        data: {
          'upload_id': id,
          'chunk_number': chunk,
          'etag': etag,
          'size': end - start,
        },
      );
      completed.add(chunk);
      onProgress?.call(completed.length / total);
    }
    if (cancel.isCancelled) return null;

    return teacherMap(
      await _api.post('/videos/upload/complete', data: {'upload_id': id}),
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> status(String uploadId) =>
      teacherGuard(
        () async =>
            teacherMap(await _api.get('/videos/upload/$uploadId/status')),
      );

  @override
  Future<ApiResult<void>> reprocess(String uploadId) =>
      teacherGuard(() => _api.post('/videos/upload/$uploadId/reprocess'));

  @override
  Future<ApiResult<void>> abort(String uploadId) =>
      teacherGuard(() => _api.delete('/videos/upload/$uploadId'));
}
