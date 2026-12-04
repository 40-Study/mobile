import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/bloc/session_detail/student_session_cubit.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/presentation/schedule/student_session_detail_screen.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';

class _CheckIn implements SessionCheckInRepository {
  @override
  Future<ApiResult<SessionAttendanceRecord?>> getMyAttendance(
    String sessionId, {
    DateTime? sessionDate,
  }) async => const Result.success(null);

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkIn(String sessionId) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkOut(String sessionId) =>
      throw UnimplementedError();
}

/// Repository giả: danh sách cố định, ghi lại lệnh gửi/huỷ.
class _Absence implements StudentAbsenceRepository {
  _Absence({
    this.items = const [],
    this.stats = const AbsenceStats(),
    this.createResults = const [],
  });

  List<AbsenceRequest> items;
  final AbsenceStats stats;
  final List<AbsenceSubmitResult> createResults;
  final List<bool> confirms = [];
  final List<String> cancels = [];
  int listCalls = 0;

  @override
  Future<ApiResult<AbsencePreview>> preview(String sessionId) async =>
      Result.success(AbsencePreview(sessionId: sessionId, stats: stats));

  @override
  Future<AbsenceSubmitResult> createRequest({
    required String sessionId,
    required String reason,
    required bool confirmWarnings,
  }) async {
    confirms.add(confirmWarnings);
    return createResults[confirms.length - 1];
  }

  @override
  Future<ApiResult<AbsenceRequestPage>> getRequests({
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  }) async {
    listCalls++;
    final filtered = [
      for (final r in items)
        if (status == null || r.status == status) r,
    ];
    return Result.success(
      AbsenceRequestPage(
        items: filtered,
        total: filtered.length,
        page: page,
        pageSize: pageSize,
      ),
    );
  }

  @override
  Future<ApiResult<AbsenceRequest>> cancelRequest(String requestId) async {
    cancels.add(requestId);
    final r = items.firstWhere((i) => i.id == requestId);
    return Result.success(
      AbsenceRequest(
        id: r.id,
        sessionId: r.sessionId,
        status: AbsenceRequestStatus.cancelled,
        requesterRole: r.requesterRole,
      ),
    );
  }
}

// Thứ Bảy 06/12/2026 18:00–19:30 giờ VN (giờ tường)
final _item = ScheduleItemModel(
  id: 's1',
  sessionId: 's1',
  title: 'Python cơ bản',
  type: 'class',
  startTime: DateTime(2026, 12, 6, 18),
  endTime: DateTime(2026, 12, 6, 19, 30),
);

// 17:00 VN (chưa bắt đầu) / 18:05 VN (đã bắt đầu)
final _before = DateTime.utc(2026, 12, 6, 10);
final _after = DateTime.utc(2026, 12, 6, 11, 5);

AbsenceRequest _request(
  String id, {
  AbsenceRequestStatus status = AbsenceRequestStatus.pending,
  AbsenceRequesterRole role = AbsenceRequesterRole.student,
  String session = 's1',
}) => AbsenceRequest(
  id: id,
  sessionId: session,
  status: status,
  className: 'Python cơ bản',
  sessionNumber: 9,
  sessionDate: DateTime(2026, 12, 6),
  startTime: '18:00',
  endTime: '19:30',
  reason: role == AbsenceRequesterRole.parent ? 'Việc gia đình' : 'Em bị sốt',
  requesterRole: role,
  parentName: role == AbsenceRequesterRole.parent ? 'Nguyễn Văn Hùng' : null,
  createdAt: DateTime.utc(2026, 12, 4, 13, 15),
);

const _warn = AbsenceStats(
  month: '2026-12',
  monthAbsences: 3,
  classSessions: 8,
  classAbsences: 2,
  classAbsenceRate: 0.25,
  warnings: [
    AbsenceWarning(code: AbsenceWarningCode.monthly),
    AbsenceWarning(code: AbsenceWarningCode.classRate),
  ],
);

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  group('StudentSessionDetailScreen absence', () {
    Future<void> pump(
      WidgetTester tester,
      _Absence absence,
      DateTime now,
    ) async {
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => StudentSessionCubit(_CheckIn(), 's1')..load(),
            child: StudentSessionDetailScreen(
              item: _item,
              clock: () => now,
              absenceRepository: absence,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should offer request before start, hide after start', (
      tester,
    ) async {
      final before = _Absence();
      await pump(tester, before, _before);
      expect(find.byKey(const Key('session_request_absence')), findsOneWidget);
      expect(find.byKey(const Key('session_absence_status')), findsNothing);

      final after = _Absence(items: [_request('r1')]);
      await pump(tester, after, _after);
      expect(find.byKey(const Key('session_request_absence')), findsNothing);
      expect(find.byKey(const Key('session_absence_status')), findsNothing);
      // Đã bắt đầu → không gọi API đơn
      expect(after.listCalls, 0);
    });

    testWidgets('should show status row instead of button when requested', (
      tester,
    ) async {
      final absence = _Absence(
        items: [
          _request('other', session: 's2'),
          _request(
            'p1',
            status: AbsenceRequestStatus.approved,
            role: AbsenceRequesterRole.parent,
          ),
        ],
      );
      await pump(tester, absence, _before);
      expect(find.byKey(const Key('session_request_absence')), findsNothing);
      final row = find.byKey(const Key('session_absence_status'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('Đã cho phép')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.textContaining('Phụ huynh gửi'),
        ),
        findsOneWidget,
      );

      // Mở chi tiết: đơn phụ huynh gửi không có nút huỷ
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết đơn'), findsOneWidget);
      expect(find.text('Phụ huynh (Nguyễn Văn Hùng)'), findsOneWidget);
      expect(find.byKey(const Key('student_absence_cancel')), findsNothing);
    });

    testWidgets('should file request with warnings and show pending row', (
      tester,
    ) async {
      final absence = _Absence(
        stats: _warn,
        createResults: [Result.success(_request('new'))],
      );
      await pump(tester, absence, _before);
      await tester.tap(find.byKey(const Key('session_request_absence')));
      await tester.pumpAndSettle();

      // Form: buổi điền sẵn, khối cảnh báo, nút "Vẫn gửi đơn"
      expect(find.text('Python cơ bản'), findsWidgets);
      expect(find.byKey(const Key('absence_warning_block')), findsOneWidget);
      expect(find.text('Bạn vắng khá nhiều'), findsOneWidget);
      expect(find.text('Tháng 12: đây sẽ là buổi vắng thứ 3'), findsOneWidget);
      expect(find.text('Lớp này: vắng 2/8 buổi (25%)'), findsOneWidget);
      expect(
        find.text('Phụ huynh đã liên kết sẽ nhận thông báo về đơn này.'),
        findsOneWidget,
      );
      expect(find.text('Gửi đơn'), findsNothing);

      // Thiếu lý do → báo lỗi, không gửi
      await tester.tap(find.text('Vẫn gửi đơn'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập lý do'), findsOneWidget);
      expect(absence.confirms, isEmpty);

      await tester.enterText(
        find.byKey(const Key('student_absence_reason')),
        'Em bị sốt',
      );
      await tester.pump();
      expect(find.text('9/1000'), findsOneWidget);
      await tester.tap(find.text('Vẫn gửi đơn'));
      await tester.pumpAndSettle();

      expect(absence.confirms, [true]);
      expect(find.text('Đã gửi đơn, chờ giảng viên duyệt'), findsOneWidget);
      expect(find.byKey(const Key('session_absence_status')), findsOneWidget);
      expect(find.byKey(const Key('session_request_absence')), findsNothing);
    });

    testWidgets('should show 409 warnings on the form without resending', (
      tester,
    ) async {
      final absence = _Absence(
        createResults: [
          const Result.failure(
            AbsenceSubmitError(
              ServerFailure(code: kErrAbsenceConfirmRequired, statusCode: 409),
              stats: _warn,
            ),
          ),
        ],
      );
      await pump(tester, absence, _before);
      await tester.tap(find.byKey(const Key('session_request_absence')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_warning_block')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('student_absence_reason')),
        'Ốm',
      );
      await tester.tap(find.text('Gửi đơn'));
      await tester.pumpAndSettle();

      expect(absence.confirms, [false]);
      expect(find.byKey(const Key('absence_warning_block')), findsOneWidget);
      expect(find.text('Vẫn gửi đơn'), findsOneWidget);
      expect(find.textContaining('Số buổi vắng vừa thay đổi'), findsOneWidget);
    });

    testWidgets('should map 422 to l10n and lock submit', (tester) async {
      final absence = _Absence(
        createResults: [
          const Result.failure(
            AbsenceSubmitError(
              ServerFailure(code: kErrSessionAlreadyStarted, statusCode: 422),
            ),
          ),
        ],
      );
      await pump(tester, absence, _before);
      await tester.tap(find.byKey(const Key('session_request_absence')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('student_absence_reason')),
        'Ốm',
      );
      await tester.tap(find.text('Gửi đơn'));
      await tester.pumpAndSettle();
      expect(
        find.text('Buổi học đã bắt đầu, chỉ xin phép được trước giờ học.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('student_absence_submit')), findsNothing);
    });
  });

  group('StudentAbsenceRequestsScreen', () {
    testWidgets('should label parent requests and only cancel own pending', (
      tester,
    ) async {
      final absence = _Absence(
        items: [
          _request('own'),
          _request('par', role: AbsenceRequesterRole.parent, session: 's2'),
        ],
      );
      await tester.pumpWidget(
        _app(StudentAbsenceRequestsScreen(repository: absence)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đơn xin phép vắng'), findsOneWidget);
      expect(find.text('Phụ huynh gửi'), findsOneWidget);

      // Đơn phụ huynh: không có Huỷ
      await tester.tap(find.byKey(const Key('student_absence_request_par')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('student_absence_cancel')), findsNothing);
      expect(
        find.text('Đơn do phụ huynh gửi. Chỉ phụ huynh mới huỷ được.'),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.text('Chi tiết đơn'))).pop();
      await tester.pumpAndSettle();

      // Đơn của mình: Huỷ → xác nhận → gọi API
      await tester.tap(find.byKey(const Key('student_absence_request_own')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('student_absence_cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Huỷ đơn xin phép?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('student_absence_cancel_confirm')));
      await tester.pumpAndSettle();
      expect(absence.cancels, ['own']);
      expect(find.text('Đã huỷ đơn xin phép.'), findsOneWidget);
    });

    testWidgets('should show empty state and open notification request', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(StudentAbsenceRequestsScreen(repository: _Absence())),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('student_absence_empty')), findsOneWidget);
      expect(find.text('Chưa có đơn nào'), findsOneWidget);

      await tester.pumpWidget(
        _app(
          StudentAbsenceRequestsScreen(
            key: const Key('second'),
            repository: _Absence(
              items: [_request('r9', status: AbsenceRequestStatus.rejected)],
            ),
            initialRequestId: 'r9',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết đơn'), findsOneWidget);
      expect(
        find.byKey(const Key('student_absence_detail_status')),
        findsOneWidget,
      );
    });
  });
}
