import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/course/data/note_api_client.dart';

abstract class NoteRepository {
  Future<ApiResult<List<LessonNote>>> getLessonNotes(String lessonId);

  Future<ApiResult<LessonNote>> createNote(
    String lessonId, {
    required String content,
    int timestampSeconds = 0,
  });

  Future<ApiResult<LessonNote>> updateNote(
    String id, {
    required String content,
  });

  Future<ApiResult<void>> deleteNote(String id);
}

class NoteRepositoryImpl implements NoteRepository {
  const NoteRepositoryImpl(this._api);

  final NoteApiClient _api;

  @override
  Future<ApiResult<List<LessonNote>>> getLessonNotes(String lessonId) =>
      _guard(() async {
        final response = await _api.getLessonNotes(lessonId);
        final items = _data(response.data);
        if (items is! List) throw const FormatException('notes');
        return items
            .whereType<Map<String, dynamic>>()
            .map(LessonNote.fromJson)
            .toList(growable: false);
      });

  @override
  Future<ApiResult<LessonNote>> createNote(
    String lessonId, {
    required String content,
    int timestampSeconds = 0,
  }) => _guard(() async {
    final response = await _api.createNote(lessonId, {
      // Backend không nhận null, bài không video gửi 0
      'timestamp_seconds': timestampSeconds < 0 ? 0 : timestampSeconds,
      'content': content,
    });
    return _note(response.data);
  });

  @override
  Future<ApiResult<LessonNote>> updateNote(
    String id, {
    required String content,
  }) => _guard(() async {
    final response = await _api.updateNote(id, {'content': content});
    return _note(response.data);
  });

  @override
  Future<ApiResult<void>> deleteNote(String id) => _guard(() async {
    await _api.deleteNote(id);
  });

  static Object? _data(Object? body) =>
      body is Map<String, dynamic> ? body['data'] : null;

  static LessonNote _note(Object? body) {
    final data = _data(body);
    if (data is! Map<String, dynamic>) throw const FormatException('note');
    return LessonNote.fromJson(data);
  }

  static Future<ApiResult<T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Result.success(await run());
    } on DioException catch (error) {
      return Result.failure(DioErrorMapper.map(error));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }
}
