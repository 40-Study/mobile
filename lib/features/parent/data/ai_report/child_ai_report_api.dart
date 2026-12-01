import 'package:dio/dio.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

/// Data provider cho `GET /api/parent/children/:id/ai-report`.
class ChildAiReportApi {
  ChildAiReportApi(this._dio);

  final Dio _dio;

  Future<Object?> fetchReport(String childId, ChildReportPeriod period) async =>
      (await _dio.get<Object?>(
        '/api/parent/children/${Uri.encodeComponent(childId)}/ai-report',
        queryParameters: {'period': period.apiValue},
      )).data;
}
