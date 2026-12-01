import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/analytics/child_focus_api.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/analytics/parent_report_request.dart';

class ChildFocusRepository {
  ChildFocusRepository(this._api);

  final ChildFocusApi _api;

  Future<ApiResult<ChildFocusSeries>> fetchFocus(
    String childId,
    ChildReportPeriod period,
  ) => runParentReportRequest(() async {
    final data = parentReportData(await _api.fetchFocus(childId, period));
    final raw = data['series'];
    if (raw != null && raw is! List) throw const FormatException();
    final points = [
      for (final item in (raw as List?) ?? const [])
        ?ChildFocusPoint.tryParse(item),
    ]..sort((a, b) => a.bucketStart.compareTo(b.bucketStart));
    return ChildFocusSeries(period: period, points: points);
  });
}
