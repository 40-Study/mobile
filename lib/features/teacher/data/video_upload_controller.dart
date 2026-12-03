import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Storage requests deliberately use a separate client, without auth interceptors.
class TeacherVideoUploadController extends ChangeNotifier {
  TeacherVideoUploadController({required this.api, Dio? storageClient})
    : storageClient = storageClient ?? Dio();
  final TeacherApi api;
  final Dio storageClient;
  Map<String, dynamic>? session;
  Map<String, dynamic>? result;
  bool busy = false;
  double progress = 0;
  Object? error;
  CancelToken? _cancel;
  bool _disposed = false;
  // localhost/loopback hoặc IP LAN private (MinIO dev trên máy thật)
  static bool _isLocalHost(String host) {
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

  /// Upload id: DTO dùng `upload_id`, model (list incomplete) dùng `id`
  static String? uploadIdOf(Map<String, dynamic>? data) {
    final id = data?['upload_id'] ?? data?['id'];
    return id == null || '$id'.isEmpty ? null : '$id';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> upload({
    required File file,
    required String fileName,
    required String resourceId,
    String? resumeId,
  }) async {
    if (busy) return;
    busy = true;
    error = null;
    result = null;
    _cancel = CancelToken();
    _notify();
    try {
      final size = await file.length();
      final ext = fileName.split('.').last.toLowerCase();
      final contentType = switch (ext) {
        'mov' => 'video/quicktime',
        'webm' => 'video/webm',
        'm4v' => 'video/x-m4v',
        _ => 'video/mp4',
      };
      if (resumeId != null) {
        session = teacherMap(await api.get('/videos/upload/$resumeId/resume'));
        if (session!['can_resume'] != true ||
            session!['file_name'] != fileName ||
            session!['file_size'] != size) {
          throw TeacherFormatException(TeacherErrorCode.videoMismatch);
        }
      } else {
        session = teacherMap(
          await api.post(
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
      }
      final id = '${uploadIdOf(session)}';
      final chunkSize = (session!['chunk_size'] as num?)?.toInt() ?? 0;
      final total = (session!['total_chunks'] as num?)?.toInt() ?? 0;
      if (chunkSize <= 0 || total <= 0 || id == 'null')
        throw TeacherFormatException(TeacherErrorCode.uploadSessionInvalid);
      final completed = (session!['completed_chunks'] as List? ?? [])
          .whereType<num>()
          .map((e) => e.toInt())
          .toSet();
      for (var chunk = 1; chunk <= total; chunk++) {
        if (_cancel!.isCancelled) break;
        if (completed.contains(chunk)) continue;
        final urls = teacherMap(
          await api.post(
            '/videos/upload/presigned-urls',
            data: {
              'upload_id': id,
              'chunk_numbers': [chunk],
            },
          ),
        );
        final entry = teacherList(urls, keys: const ['urls']).first;
        final url = Uri.parse('${entry['url']}');
        // Chỉ upload qua HTTPS, http chỉ cho MinIO local/LAN ở build không phải release
        final isLocalDev =
            !kReleaseMode && url.scheme == 'http' && _isLocalHost(url.host);
        if (url.scheme != 'https' && !isLocalDev)
          throw TeacherFormatException(TeacherErrorCode.storageUrlInvalid);
        final start = (chunk - 1) * chunkSize;
        final end = (start + chunkSize).clamp(0, size);
        final response = await storageClient.put<dynamic>(
          url.toString(),
          data: file.openRead(start, end),
          cancelToken: _cancel,
          options: Options(
            headers: {
              HttpHeaders.contentLengthHeader: end - start,
              HttpHeaders.contentTypeHeader: contentType,
            },
          ),
          onSendProgress: (sent, _) {
            progress = ((completed.length + sent / (end - start)) / total)
                .clamp(0, 1);
            _notify();
          },
        );
        final etag = response.headers.value('etag');
        if (etag == null || etag.isEmpty)
          throw TeacherFormatException(TeacherErrorCode.chunkUnconfirmed);
        await api.post(
          '/videos/upload/chunk-complete',
          data: {
            'upload_id': id,
            'chunk_number': chunk,
            'etag': etag,
            'size': end - start,
          },
        );
        completed.add(chunk);
        progress = completed.length / total;
        _notify();
      }
      if (!_cancel!.isCancelled) {
        result = teacherMap(
          await api.post('/videos/upload/complete', data: {'upload_id': id}),
        );
      }
    } catch (e) {
      if (e is! DioException || e.type != DioExceptionType.cancel) error = e;
    } finally {
      busy = false;
      _notify();
    }
  }

  void pause() {
    _cancel?.cancel('paused');
  }

  Future<void> abort() async {
    pause();
    if (busy) return;
    final id = uploadIdOf(session);
    if (id == null) return;
    await api.delete('/videos/upload/$id');
    session = null;
    result = null;
    progress = 0;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    pause();
    storageClient.close();
    super.dispose();
  }
}
