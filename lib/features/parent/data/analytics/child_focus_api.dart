import 'package:dio/dio.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

/// Data provider cho `GET /api/parent/children/:id/focus`.
class ChildFocusApi {
  ChildFocusApi(this._dio);

  final Dio _dio;

  Future<Object?> fetchFocus(String childId, ChildReportPeriod period) async =>
      (await _dio.get<Object?>(
        '/api/parent/children/${Uri.encodeComponent(childId)}/focus',
        queryParameters: {'period': period.apiValue},
      )).data;
}
