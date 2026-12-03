import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/presentation/report/my_reports_screen.dart';

final sampleStudentReport = StudentReport(
  id: 'report-1',
  type: ReportTargetType.review,
  reason: ReportReason.inappropriate,
  status: ReportStatus.resolved,
  description: 'Lời lẽ xúc phạm giáo viên',
  adminNotes: 'Đã ẩn đánh giá và cảnh cáo người viết.',
  resolvedAt: DateTime(2026, 11, 17),
  createdAt: DateTime(2026, 11, 15),
);

/// Repo giả cho màn báo cáo (không gọi mạng).
class FakeReportsRepository implements ReportsRepository {
  @override
  Future<ApiResult<void>> create({
    required ReportTargetType type,
    required String id,
    required ReportReason reason,
    String? description,
  }) async => const Result.success(null);

  @override
  Future<ApiResult<StudentReportPage>> myReports({int page = 1}) async =>
      Result.success(
        StudentReportPage(items: [sampleStudentReport], total: 1, page: page),
      );

  @override
  Future<ApiResult<StudentReport>> getReport(String id) async =>
      Result.success(sampleStudentReport);
}

List<Widget> createStudentReportsFixtures() => [
  const MyReportsScreen(),
  ReportDetailScreen(report: sampleStudentReport),
];
