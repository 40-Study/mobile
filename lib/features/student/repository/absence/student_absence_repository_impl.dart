import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository_impl.dart'
    show absenceSubmitErrorOf;
import 'package:study/features/parent/repository/attendance/child_attendance_repository_impl.dart'
    show mapParentFailure;
import 'package:study/features/student/data/absence/student_absence_api_client.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

class StudentAbsenceRepositoryImpl implements StudentAbsenceRepository {
  StudentAbsenceRepositoryImpl(this._api);

  final StudentAbsenceApiClient _api;

  @override
  Future<ApiResult<AbsencePreview>> preview(String sessionId) async {
    try {
      final response = await _api.previewAbsenceRequest(sessionId);
      final preview = AbsencePreview.tryParse(_data(response.data));
      return preview == null
          ? const Result.failure(UnknownFailure())
          : Result.success(preview);
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  @override
  Future<AbsenceSubmitResult> createRequest({
    required String sessionId,
    required String reason,
    required bool confirmWarnings,
  }) async {
    try {
      final response = await _api.createAbsenceRequest({
        'session_id': sessionId,
        'reason': reason.trim(),
        'confirm_warnings': confirmWarnings,
      });
      final item = AbsenceRequest.tryParse(_data(response.data));
      return item == null
          ? const Result.failure(AbsenceSubmitError(UnknownFailure()))
          : Result.success(item);
    } catch (error) {
      return Result.failure(absenceSubmitErrorOf(error));
    }
  }

  @override
  Future<ApiResult<AbsenceRequestPage>> getRequests({
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  }) async {
    try {
      final response = await _api.getAbsenceRequests(
        page: page,
        pageSize: pageSize,
        status: status?.apiValue,
      );
      final data = _data(response.data);
      if (data is! Map || data['items'] is! List) {
        return const Result.failure(UnknownFailure());
      }
      final items = <AbsenceRequest>[
        for (final raw in data['items'] as List) ?AbsenceRequest.tryParse(raw),
      ];
      final total = data['total'];
      final size = data['page_size'];
      return Result.success(
        AbsenceRequestPage(
          items: items,
          total: total is num ? total.toInt() : items.length,
          page: page,
          // Server kẹp page_size (tối đa 50) → tính hasMore theo số thật
          pageSize: size is num && size > 0 ? size.toInt() : pageSize,
        ),
      );
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  @override
  Future<ApiResult<AbsenceRequest>> cancelRequest(String requestId) async {
    try {
      final response = await _api.cancelAbsenceRequest(requestId);
      final item = AbsenceRequest.tryParse(_data(response.data));
      return item == null
          ? const Result.failure(UnknownFailure())
          : Result.success(item);
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }

  Object? _data(Object? body) => body is Map ? body['data'] : null;
}
