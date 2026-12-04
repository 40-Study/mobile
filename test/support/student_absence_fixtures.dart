import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/presentation/absence/student_absence_form_screen.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

/// Màn đơn xin phép vắng của học viên (form có cảnh báo + danh sách).
List<Widget> createStudentAbsenceFixtures() {
  final repo = _FixtureStudentAbsenceRepository();
  return [
    StudentAbsenceFormScreen(
      repository: repo,
      session: StudentAbsenceSessionInfo(
        sessionId: 'session',
        className: 'Python cơ bản',
        sessionNumber: 9,
        date: DateTime(2026, 12, 6),
        startTime: '18:00',
        endTime: '19:30',
      ),
    ),
    StudentAbsenceRequestsScreen(repository: repo),
  ];
}

class _FixtureStudentAbsenceRepository implements StudentAbsenceRepository {
  static final _items = [
    AbsenceRequest(
      id: 'own',
      sessionId: 'session',
      status: AbsenceRequestStatus.pending,
      className: 'Python cơ bản',
      sessionNumber: 9,
      sessionDate: DateTime(2026, 12, 6),
      startTime: '18:00',
      reason: 'Em bị sốt',
      requesterRole: AbsenceRequesterRole.student,
    ),
    AbsenceRequest(
      id: 'parent',
      sessionId: 'session-2',
      status: AbsenceRequestStatus.approved,
      className: 'IELTS Foundation',
      sessionNumber: 4,
      sessionDate: DateTime(2026, 11, 30),
      startTime: '08:00',
      reason: 'Việc gia đình',
      requesterRole: AbsenceRequesterRole.parent,
      parentName: 'Nguyễn Văn Hùng',
    ),
  ];

  @override
  Future<ApiResult<AbsencePreview>> preview(String sessionId) async =>
      Result.success(
        AbsencePreview(
          sessionId: sessionId,
          stats: const AbsenceStats(
            month: '2026-12',
            monthAbsences: 3,
            classSessions: 8,
            classAbsences: 2,
            classAbsenceRate: 0.25,
            warnings: [
              AbsenceWarning(code: AbsenceWarningCode.monthly),
              AbsenceWarning(code: AbsenceWarningCode.classRate),
            ],
          ),
        ),
      );

  @override
  Future<AbsenceSubmitResult> createRequest({
    required String sessionId,
    required String reason,
    required bool confirmWarnings,
  }) async => Result.success(_items.first);

  @override
  Future<ApiResult<AbsenceRequestPage>> getRequests({
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  }) async => Result.success(
    AbsenceRequestPage(items: _items, total: 2, page: 1, pageSize: 20),
  );

  @override
  Future<ApiResult<AbsenceRequest>> cancelRequest(String requestId) async =>
      Result.success(_items.first);
}
