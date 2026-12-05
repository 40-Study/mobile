import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/personal_event/data/personal_event.dart';

/// CRUD lịch riêng `/api/me/events` (personal_event_routes.go), dùng chung
/// cho học viên và giáo viên.
class PersonalEventRepository {
  PersonalEventRepository(this._dio);

  final Dio _dio;

  static const _path = '/api/me/events';

  /// Sự kiện giao khoảng [from, to) (giờ máy); BE bắt buộc start & end RFC3339.
  Future<ApiResult<List<PersonalEvent>>> list(DateTime from, DateTime to) =>
      _run(() async {
        final res = await _dio.get<Object?>(
          _path,
          queryParameters: {
            'start': PersonalEventDraft.rfc3339(from),
            'end': PersonalEventDraft.rfc3339(to),
          },
        );
        final body = res.data;
        final data = body is Map ? body['data'] : null;
        if (data == null) return const <PersonalEvent>[];
        if (data is! List) throw const FormatException('unexpected envelope');
        return [
          for (final item in data)
            if (item is Map) PersonalEvent.fromJson(item),
        ]..sort(compareEvents);
      });

  Future<ApiResult<PersonalEvent>> create(PersonalEventDraft draft) =>
      _run(() async {
        final res = await _dio.post<Object?>(_path, data: draft.toCreateJson());
        return _event(res.data);
      });

  /// Không có trường nào đổi thì không gọi BE, trả lại [old].
  Future<ApiResult<PersonalEvent>> update(
    PersonalEvent old,
    PersonalEventDraft draft,
  ) => _run(() async {
    final changes = draft.toUpdateJson(old);
    if (changes.isEmpty) return old;
    final res = await _dio.put<Object?>('$_path/${old.id}', data: changes);
    return _event(res.data);
  });

  Future<ApiResult<void>> delete(String id) => _run(() async {
    await _dio.delete<Object?>('$_path/$id');
  });

  /// Cả ngày lên trước, sau đó theo giờ bắt đầu.
  static int compareEvents(PersonalEvent a, PersonalEvent b) {
    if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
    return a.start.compareTo(b.start);
  }

  static PersonalEvent _event(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('unexpected envelope');
    return PersonalEvent.fromJson(data);
  }

  static Future<ApiResult<T>> _run<T>(Future<T> Function() work) async {
    try {
      return Result.success(await work());
    } on DioException catch (e) {
      return Result.failure(
        e.error is Failure ? e.error! as Failure : DioErrorMapper.map(e),
      );
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }
}
