import 'package:dio/dio.dart';

/// Data provider: đánh giá buổi học + buổi live của con.
class ParentChildSessionsApi {
  ParentChildSessionsApi(this._dio);

  final Dio _dio;

  String _child(String childId) =>
      '/api/parent/children/${Uri.encodeComponent(childId)}';

  String _eval(String childId, String evalId) =>
      '${_child(childId)}/session-evaluations/${Uri.encodeComponent(evalId)}';

  /// `GET …/session-evaluations?page=&page_size=&source_type=`
  Future<Object?> listEvaluations(
    String childId, {
    int page = 1,
    int pageSize = 20,
    String? sourceType,
  }) async => (await _dio.get<Object?>(
    '${_child(childId)}/session-evaluations',
    queryParameters: {
      'page': page,
      'page_size': pageSize,
      'source_type': ?sourceType,
    },
  )).data;

  Future<Object?> getEvaluation(String childId, String evalId) async =>
      (await _dio.get<Object?>(_eval(childId, evalId))).data;

  Future<Object?> saveNote(String childId, String evalId, String note) async =>
      (await _dio.post<Object?>(
        '${_eval(childId, evalId)}/note',
        data: {'note': note},
      )).data;

  Future<Object?> regenerate(String childId, String evalId) async =>
      (await _dio.post<Object?>(
        '${_eval(childId, evalId)}/regenerate',
        data: const <String, dynamic>{},
      )).data;

  /// `GET …/live-sessions?page=&page_size=` — envelope `{data: [...], total}`.
  Future<Object?> listLiveSessions(
    String childId, {
    int page = 1,
    int pageSize = 50,
  }) async => (await _dio.get<Object?>(
    '${_child(childId)}/live-sessions',
    queryParameters: {'page': page, 'page_size': pageSize},
  )).data;
}
