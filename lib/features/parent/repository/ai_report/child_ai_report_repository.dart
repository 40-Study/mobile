import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_api.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/analytics/parent_report_request.dart';

class ChildAiReportRepository {
  ChildAiReportRepository(this._api);

  final ChildAiReportApi _api;

  Future<ApiResult<ChildAiReport>> fetchReport(
    String childId,
    ChildReportPeriod period,
  ) => runParentReportRequest(() async {
    final data = parentReportData(await _api.fetchReport(childId, period));
    return ChildAiReport.parse(data, period);
  });
}
