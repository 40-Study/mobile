import 'dart:convert';

import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';

class TeacherLiveRepositoryImpl implements TeacherLiveRepository {
  TeacherLiveRepositoryImpl(this._api);

  final TeacherApi _api;

  String _path(String sessionId) => '/livestream/$sessionId';

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> sessions({String? classId}) =>
      teacherGuard(
        // BE sort theo created_at → tải hết rồi tự sắp theo giờ buổi
        () async => teacherSortLiveSessions(
          await teacherAllPages(
            _api,
            '/livestream',
            'data',
            query: {'class_id': ?classId},
          ),
        ),
      );

  @override
  Future<ApiResult<Map<String, dynamic>>> session(String sessionId) =>
      teacherGuard(() async => teacherMap(await _api.get(_path(sessionId))));

  @override
  Future<ApiResult<Set<String>>> liveClassIds() => teacherGuard(
    () async => {
      for (final c in await teacherAssignedClasses(_api))
        if (!c.archived) c.id,
    },
  );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> classOptions() => teacherGuard(
    () async => teacherList(
      await _api.get('/classes/me', query: {'page': 1, 'page_size': 100}),
      keys: const ['classes'],
    ),
  );

  @override
  Future<ApiResult<void>> createRoom({
    required String title,
    required String classId,
    required String scheduledAt,
  }) => teacherGuard(
    () => _api.post(
      '/livestream',
      data: {
        'title': title,
        'class_id': classId,
        'max_viewers': 100,
        'is_recorded': false,
        'scheduled_at': scheduledAt,
      },
    ),
  );

  @override
  Future<ApiResult<void>> start(String sessionId) =>
      teacherGuard(() => _api.post('${_path(sessionId)}/start'));

  @override
  Future<ApiResult<Map<String, dynamic>>> join(String sessionId, String name) =>
      teacherGuard(
        () async => teacherMap(
          await _api.post('${_path(sessionId)}/join', data: {'name': name}),
        ),
      );

  @override
  Future<ApiResult<dynamic>> end(String sessionId) =>
      teacherGuard<dynamic>(() => _api.post('${_path(sessionId)}/end'));

  @override
  Future<ApiResult<void>> leave(String sessionId) =>
      teacherGuard(() => _api.post('${_path(sessionId)}/leave'));

  @override
  Future<ApiResult<void>> delete(String sessionId) =>
      teacherGuard(() => _api.delete(_path(sessionId)));

  @override
  Future<ApiResult<TeacherLiveRecordings>> recordings(String sessionId) =>
      teacherGuard(() => teacherLiveRecordings(_api, sessionId));

  @override
  Future<ApiResult<void>> toggleRecording(
    String sessionId, {
    required bool start,
  }) => teacherGuard(
    () => teacherLiveRecordingToggle(_api, sessionId, start: start),
  );

  @override
  Future<ApiResult<void>> addExternalRecording(
    String sessionId, {
    required String url,
    int? part,
  }) => teacherGuard(
    () => teacherAddExternalRecording(_api, sessionId, url: url, part: part),
  );

  @override
  Future<ApiResult<String>> importRecording(
    String sessionId,
    String recordingId,
  ) => teacherGuard(() => teacherImportRecording(_api, sessionId, recordingId));

  @override
  Future<ApiResult<void>> deleteRecording(
    String sessionId,
    String recordingId,
  ) => teacherGuard(() => teacherDeleteRecording(_api, sessionId, recordingId));

  @override
  Future<ApiResult<List<TeacherSessionEvaluation>>> evaluate(
    String sessionId,
  ) => teacherGuard(() => teacherEvaluateLive(_api, sessionId));

  @override
  Future<ApiResult<TeacherLiveAnalytics>> analytics(String sessionId) =>
      teacherGuard(() => teacherLiveAnalytics(_api, sessionId));

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> participants(
    String sessionId,
  ) => teacherGuard(
    // BE mặc định 50 người/trang → tải hết các trang
    () => teacherAllPages(
      _api,
      '${_path(sessionId)}/participants',
      'participants',
    ),
  );

  @override
  Future<ApiResult<void>> moderate(
    String sessionId,
    Map<String, dynamic> person,
    String action,
  ) {
    final camera = action == 'mute_camera';

    return teacherGuard(
      () => _api.post(
        '${_path(sessionId)}/${camera ? 'mute' : action}',
        data: {
          'user_id': person['user_id'] ?? person['identity'],
          'action': camera ? 'mute' : action,
          if (action != 'kick') 'source': camera ? 'camera' : 'microphone',
        },
      ),
    );
  }

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> chatMessages(
    String sessionId, {
    required int page,
  }) => teacherGuard(
    () async => teacherList(
      await _api.get(
        '/chat/$sessionId/messages',
        query: {'page': page, 'page_size': 30},
      ),
      keys: const ['messages'],
    ),
  );

  @override
  Future<ApiResult<void>> sendChat(String sessionId, String message) =>
      teacherGuard(
        () => _api.post(
          '/chat/send',
          data: {'session_id': sessionId, 'message': message},
        ),
      );

  @override
  Future<ApiResult<void>> chatAction(String messageId, String action) =>
      teacherGuard(() => _api.post('/chat/$messageId/$action'));

  @override
  Future<ApiResult<void>> deleteChat(String messageId) =>
      teacherGuard(() => _api.delete('/chat/$messageId'));

  @override
  Future<ApiResult<Map<String, dynamic>>> whiteboard(String sessionId) =>
      teacherGuard(
        () async =>
            teacherMap(await _api.get('/whiteboard/$sessionId/snapshot')),
      );

  @override
  Future<ApiResult<Map<String, dynamic>>> saveWhiteboard(
    String sessionId, {
    required List<Map<String, dynamic>> elements,
    required Map<String, dynamic> appState,
    required Map<String, dynamic> files,
    required int version,
    required String conflictMessage,
  }) => teacherGuard(() async {
    // Check before saving because the backend accepts whole snapshots.
    final current = teacherMap(
      await _api.get('/whiteboard/$sessionId/snapshot'),
    );
    if (((current['version'] as num?)?.toInt() ?? 0) != version) {
      throw FormatException(conflictMessage);
    }
    // Giữ file mới từ server khi client khác lưu cùng version cũ.
    final merged = <String, dynamic>{
      ...files,
      if (current['files'] is Map)
        ...Map<String, dynamic>.from(current['files'] as Map),
    };
    await _api.post(
      '/whiteboard/$sessionId/snapshot',
      data: {
        'session_id': sessionId,
        'elements': elements,
        'app_state': appState,
        'files': merged,
        'version': version + 1,
      },
    );

    return merged;
  });

  @override
  Future<ApiResult<void>> broadcastWhiteboard(
    String sessionId,
    Map<String, dynamic> snapshot,
  ) => teacherGuard(
    // Cùng format web (`whiteboard_event`/`update`); kèm version để bên nhận
    // phát hiện lỡ cập nhật và tải lại snapshot
    () => _api.post(
      '/whiteboard/$sessionId/event',
      data: {
        'type': 'whiteboard_event',
        'action': 'update',
        'payload': jsonEncode(snapshot),
      },
    ),
  );

  @override
  Future<ApiResult<void>> lockWhiteboard(
    String sessionId, {
    required bool locked,
  }) => teacherGuard(
    () => _api.post(
      '${_path(sessionId)}/${locked ? 'lock' : 'unlock'}-whiteboard',
    ),
  );
}
