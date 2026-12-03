import 'package:dio/dio.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_child_sessions_api.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/analytics/parent_report_request.dart';

/// Đánh giá buổi học (AI) + buổi live của con, góc nhìn phụ huynh.
class ParentChildSessionsRepository {
  ParentChildSessionsRepository(this._api);

  /// Mặc định dựng từ Dio trong DI (chưa đăng ký module riêng).
  factory ParentChildSessionsRepository.fromDi() =>
      ParentChildSessionsRepository(ParentChildSessionsApi(diContainer<Dio>()));

  final ParentChildSessionsApi _api;

  Future<ApiResult<ParentEvalPage>> listEvaluations(
    String childId, {
    int page = 1,
    int pageSize = 20,
    ParentEvalSource? source,
  }) => runParentReportRequest(() async {
    final body = await _api.listEvaluations(
      childId,
      page: page,
      pageSize: pageSize,
      sourceType: source == null || source == ParentEvalSource.unknown
          ? null
          : source.name,
    );
    return ParentEvalPage.fromJson(parentReportData(body));
  });

  Future<ApiResult<ParentSessionEvaluationDetail>> getEvaluation(
    String childId,
    String evalId,
  ) => runParentReportRequest(
    () async => _detail(await _api.getEvaluation(childId, evalId)),
  );

  /// Note rỗng = xoá ghi chú (backend trim, tối đa 500 ký tự).
  Future<ApiResult<ParentSessionEvaluationDetail>> saveNote(
    String childId,
    String evalId,
    String note,
  ) => runParentReportRequest(
    () async => _detail(await _api.saveNote(childId, evalId, note)),
  );

  Future<ApiResult<ParentSessionEvaluationDetail>> regenerate(
    String childId,
    String evalId,
  ) => runParentReportRequest(
    () async => _detail(await _api.regenerate(childId, evalId)),
  );

  Future<ApiResult<ParentLiveSessionPage>> listLiveSessions(
    String childId, {
    int page = 1,
    int pageSize = 50,
  }) => runParentReportRequest(() async {
    final body = await _api.listLiveSessions(
      childId,
      page: page,
      pageSize: pageSize,
    );
    // Envelope riêng: list nằm thẳng ở `data`
    if (body is! Map || body['data'] is! List) {
      throw const FormatException('live-sessions shape');
    }
    final items = List<ParentChildLiveSession>.unmodifiable([
      for (final e in body['data'] as List) ?ParentChildLiveSession.tryParse(e),
    ]);
    int read(String key, int fallback) {
      final v = body[key];
      return v is num ? v.toInt() : fallback;
    }

    return ParentLiveSessionPage(
      items: items,
      total: read('total', items.length),
      page: read('page', page),
      pageSize: read('page_size', pageSize),
    );
  });

  ParentSessionEvaluationDetail _detail(Object? body) {
    final detail = ParentSessionEvaluationDetail.tryParse(
      parentReportData(body),
    );
    if (detail == null) throw const FormatException('evaluation shape');
    return detail;
  }
}
