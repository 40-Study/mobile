import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository_impl.dart'
    show mapParentFailure;
import 'package:study/features/parent/repository/child_schedule_pages.dart';

class ChildAbsenceRepositoryImpl implements ChildAbsenceRepository {
  ChildAbsenceRepositoryImpl(this._api);

  final ParentAbsenceApiClient _api;

  static const pageSize = 20;

  @override
  Future<ApiResult<AbsenceRequestPage>> getRequests(
    String childId, {
    int page = 1,
    int pageSize = ChildAbsenceRepositoryImpl.pageSize,
    AbsenceRequestStatus? status,
  }) async {
    try {
      final response = await _api.getAbsenceRequests(
        childId,
        page: page,
        pageSize: pageSize,
        status: status?.apiValue,
      );
      final data = _data(response.data);
      if (data is! Map || data['items'] is! List) {
        return const Result.failure(UnknownFailure());
      }
      final items = <AbsenceRequest>[];
      for (final raw in data['items'] as List) {
        final item = AbsenceRequest.tryParse(raw);
        if (item != null) items.add(item);
      }
      final total = data['total'];
      return Result.success(
        AbsenceRequestPage(
          items: items,
          total: total is num ? total.toInt() : items.length,
          page: page,
          pageSize: pageSize,
        ),
      );
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  @override
  Future<ApiResult<AbsencePreview>> preview(
    String childId,
    String sessionId,
  ) async {
    try {
      final response = await _api.previewAbsenceRequest(childId, sessionId);
      final preview = AbsencePreview.tryParse(_data(response.data));
      return preview == null
          ? const Result.failure(UnknownFailure())
          : Result.success(preview);
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  @override
  Future<AbsenceSubmitResult> createRequest(
    String childId, {
    required String sessionId,
    required String reason,
    bool? confirmWarnings,
  }) async {
    try {
      final response = await _api.createAbsenceRequest(childId, {
        'session_id': sessionId,
        'reason': reason.trim(),
        'confirm_warnings': ?confirmWarnings,
      });
      return _single(response.data).mapFailure(AbsenceSubmitError.new);
    } catch (error) {
      return Result.failure(absenceSubmitErrorOf(error));
    }
  }

  @override
  Future<ApiResult<AbsenceRequest>> cancelRequest(
    String childId,
    String requestId,
  ) async {
    try {
      final response = await _api.cancelAbsenceRequest(childId, requestId);
      return _single(response.data);
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  @override
  Future<ApiResult<List<AbsenceSessionOption>>> getSessionOptions(
    String childId,
  ) async {
    final results = await Future.wait([
      _loadUpcoming(childId),
      _load(
        () => _api.getTimetable(childId),
        'entries',
        AbsenceSessionOption.tryParseTimetable,
      ),
    ]);
    final (upcoming, upcomingFailure) = results[0];
    final (week, weekFailure) = results[1];
    // Chỉ lỗi khi cả 2 nguồn lỗi (giống web)
    if (upcoming == null && week == null) {
      return Result.failure(upcomingFailure ?? weekFailure!);
    }
    // Ưu tiên bản từ /schedule (có session_number)
    final byId = <String, AbsenceSessionOption>{
      for (final o in week ?? const <AbsenceSessionOption>[]) o.id: o,
      for (final o in upcoming ?? const <AbsenceSessionOption>[]) o.id: o,
    };
    final options = byId.values.toList()
      ..sort(
        (a, b) => '${a.date.toIso8601String()} ${a.startTime}'.compareTo(
          '${b.date.toIso8601String()} ${b.startTime}',
        ),
      );
    return Result.success(List.unmodifiable(options));
  }

  @override
  Future<ApiResult<List<AbsenceSessionOption>>> getClassSessions(
    String childId,
    String classId,
  ) async {
    try {
      final data = _data((await _api.getClassDetail(childId, classId)).data);
      if (data is! Map) return const Result.failure(UnknownFailure());
      final className = data['name'] is String ? data['name'] as String : null;
      final raw = data['sessions'];
      return Result.success(
        List.unmodifiable(<AbsenceSessionOption>[
          if (raw is List)
            for (final item in raw)
              ?AbsenceSessionOption.tryParseClassSession(
                item,
                classId: classId,
                className: className,
              ),
        ]),
      );
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  // Mọi buổi sắp tới: lật trang theo upcoming_total (mặc định chỉ 20 buổi)
  Future<(List<AbsenceSessionOption>?, Failure?)> _loadUpcoming(
    String childId,
  ) async {
    try {
      final items = await fetchAllChildUpcomingSessions(
        (page, pageSize) =>
            _api.getSchedule(childId, page: page, pageSize: pageSize),
      );
      return (
        <AbsenceSessionOption>[
          for (final item in items) ?AbsenceSessionOption.tryParse(item),
        ],
        null,
      );
    } catch (error) {
      return (null, mapParentFailure(error));
    }
  }

  Future<(List<AbsenceSessionOption>?, Failure?)> _load(
    Future<HttpResponse<dynamic>> Function() call,
    String key,
    AbsenceSessionOption? Function(Object?) parse,
  ) async {
    try {
      final data = _data((await call()).data);
      if (data is! Map) return (null, const UnknownFailure());
      final raw = data[key];
      final options = <AbsenceSessionOption>[
        if (raw is List)
          for (final item in raw) ?parse(item),
      ];
      return (options, null);
    } catch (error) {
      return (null, mapParentFailure(error));
    }
  }

  Object? _data(Object? body) => body is Map ? body['data'] : null;

  ApiResult<AbsenceRequest> _single(Object? body) {
    final item = AbsenceRequest.tryParse(_data(body));
    return item == null
        ? const Result.failure(UnknownFailure())
        : Result.success(item);
  }
}

/// Lỗi gửi đơn; 409 ERR_ABSENCE_CONFIRM_REQUIRED kèm `absence_stats` ở gốc body
/// lỗi (`{code, message, absence_stats}`) để hiện cảnh báo mới.
AbsenceSubmitError absenceSubmitErrorOf(Object error) {
  final failure = mapParentFailure(error);
  if (failure.code != kErrAbsenceConfirmRequired || error is! DioException) {
    return AbsenceSubmitError(failure);
  }
  final body = error.response?.data;
  return AbsenceSubmitError(
    failure,
    stats: body is Map ? AbsenceStats.tryParse(body['absence_stats']) : null,
  );
}
