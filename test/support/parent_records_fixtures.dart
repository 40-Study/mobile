import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
import 'package:study/features/parent/presentation/messages/parent_teacher_contacts_screen.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

/// Fixture màn hồ sơ con (điểm danh, đơn nghỉ, phân tích, báo cáo, danh bạ GV).
/// Repo fake trả dữ liệu hợp lệ cố định, không gọi mạng.
final _clock = DateTime(2026, 10, 6, 8);

final _absenceRepo = _FixtureAbsenceRepository();
final _attendanceRepo = _FixtureAttendanceRepository();

List<Widget> createParentRecordsFixtures() => [
  ChildAbsenceScreen(
    childId: 'child',
    childName: 'Minh',
    repository: _absenceRepo,
    clock: () => _clock,
  ),
  ChildAbsenceFormScreen(
    childId: 'child',
    repository: _absenceRepo,
    clock: () => _clock,
  ),
  ChildAttendanceScreen(
    childId: 'child',
    childName: 'Minh',
    repository: _attendanceRepo,
  ),
  const ParentInsightsScreen(childId: 'child', childName: 'Minh'),
  ParentTeacherContactsScreen(onContactTap: (_) {}),
];

/// Cubit màn Phân tích tạo qua `diContainer<...>(param1: childId)`.
void registerParentRecordsCubits(GetIt di) => di
  ..registerFactoryParam<ChildFocusCubit, String, dynamic>(
    (id, _) => ChildFocusCubit(_FixtureFocusRepository(), id),
  )
  ..registerFactoryParam<ChildAiReportCubit, String, dynamic>(
    (id, _) => ChildAiReportCubit(_FixtureAiReportRepository(), id),
  );

/// Cubit lấy từ context cho các màn được mở qua `open*` (bọc BlocProvider).
List<BlocProvider> createParentRecordsBlocProviders() => [
  BlocProvider<ChildFocusCubit>(
    create: (_) => ChildFocusCubit(_FixtureFocusRepository(), 'child')..load(),
  ),
  BlocProvider<ChildAiReportCubit>(
    create: (_) =>
        ChildAiReportCubit(_FixtureAiReportRepository(), 'child')..load(),
  ),
  BlocProvider<ParentTeacherContactsCubit>(
    create: (_) =>
        ParentTeacherContactsCubit(_FixtureTeacherContactsRepository())..load(),
  ),
];

class _FixtureAbsenceRepository implements ChildAbsenceRepository {
  final _request = AbsenceRequest(
    id: 'absence',
    sessionId: 'session',
    status: AbsenceRequestStatus.pending,
    className: 'Toán 10A1',
    sessionNumber: 3,
    sessionDate: DateTime(2026, 10, 8),
    startTime: '18:00',
    endTime: '19:30',
    reason: 'Con bị sốt',
    createdAt: DateTime(2026, 10, 5),
  );

  @override
  Future<ApiResult<AbsenceRequestPage>> getRequests(
    String childId, {
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  }) async => Result.success(
    AbsenceRequestPage(items: [_request], total: 1, page: 1, pageSize: 20),
  );

  @override
  Future<ApiResult<AbsencePreview>> preview(
    String childId,
    String sessionId,
  ) async => Result.success(
    AbsencePreview(sessionId: sessionId, stats: const AbsenceStats()),
  );

  @override
  Future<AbsenceSubmitResult> createRequest(
    String childId, {
    required String sessionId,
    required String reason,
    bool? confirmWarnings,
  }) async => Result.success(_request);

  @override
  Future<ApiResult<AbsenceRequest>> cancelRequest(
    String childId,
    String requestId,
  ) async => Result.success(_request);

  @override
  Future<ApiResult<List<AbsenceSessionOption>>> getSessionOptions(
    String childId,
  ) async => Result.success([
    AbsenceSessionOption(
      id: 'session',
      date: DateTime(2026, 10, 8),
      startTime: '18:00',
      endTime: '19:30',
      className: 'Toán 10A1',
      sessionNumber: 3,
      topic: 'Hàm số',
    ),
  ]);

  @override
  Future<ApiResult<List<AbsenceSessionOption>>> getClassSessions(
    String childId,
    String classId,
  ) async => const Result.success([]);
}

class _FixtureAttendanceRepository implements ChildAttendanceRepository {
  @override
  Future<ApiResult<ChildAttendancePage>> getAttendance(
    String childId, {
    int page = 1,
  }) async => Result.success(
    ChildAttendancePage(
      records: [
        ChildAttendanceRecord(
          id: 'attendance',
          status: ChildAttendanceStatus.present,
          classId: 'class',
          className: 'Toán 10A1',
          sessionNumber: 2,
          date: DateTime(2026, 10, 1),
          checkInTime: '17:58',
        ),
      ],
      stats: const ChildAttendanceStats(
        totalSessions: 1,
        presentCount: 1,
        attendanceRate: 100,
      ),
      total: 1,
      page: 1,
      pageSize: 20,
    ),
  );
}

class _FixtureFocusRepository implements ChildFocusRepository {
  @override
  Future<ApiResult<ChildFocusSeries>> fetchFocus(
    String childId,
    ChildReportPeriod period,
  ) async => Result.success(
    ChildFocusSeries(
      period: period,
      points: [
        for (var i = 0; i < 7; i++)
          ChildFocusPoint(
            bucketStart: DateTime(2026, 9, 30 + i),
            focusScore: 60.0 + i * 5,
            studyMinutes: 30 + i * 10,
          ),
      ],
    ),
  );
}

class _FixtureAiReportRepository implements ChildAiReportRepository {
  @override
  Future<ApiResult<ChildAiReport>> fetchReport(
    String childId,
    ChildReportPeriod period,
  ) async => Result.success(
    ChildAiReport(
      period: period,
      summary: 'Minh học đều và tập trung tốt trong tuần.',
      attendance: const ChildReportMetric(value: 95, text: 'Đi học đầy đủ'),
      attitude: const ChildReportMetric(value: 80, text: 'Tích cực'),
      focus: const ChildReportMetric(value: 75, text: 'Khá tập trung'),
      progressVsGoal: const ChildReportMetric(value: 70, text: 'Đúng tiến độ'),
      risk: ChildReportRisk.low,
      generatedAt: DateTime(2026, 10, 6),
      source: 'ai',
    ),
  );
}

class _FixtureTeacherContactsRepository
    implements ParentTeacherContactsRepository {
  @override
  Future<ApiResult<ParentTeacherContactsResult>> loadContacts() async =>
      const Result.success(
        ParentTeacherContactsResult(
          contacts: [
            ParentTeacherContact(
              id: '00000000-0000-4000-8000-000000000001',
              name: 'Cô Lan',
              contexts: [
                ParentTeacherContactContext(
                  courseName: 'Toán 10',
                  childName: 'Minh',
                ),
              ],
            ),
          ],
          totalCourses: 1,
        ),
      );
}
