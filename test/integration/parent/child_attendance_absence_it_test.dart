// IT điểm danh + xin phép vắng của con: Retrofit + repository + cubit + widget
// thật, chỉ giả backend ở tầng HTTP.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart';
import 'package:study/features/parent/data/attendance/parent_attendance_api_client.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository_impl.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository_impl.dart';

import '../student/support/student_it_harness.dart';

const _child = 'c1';
const _base = '/api/parent/children/:id';

// 05/12/2026 08:30 giờ VN
DateTime _clock() => DateTime.utc(2026, 12, 5, 1, 30);

Map<String, Object?> _record(String id, String status, {int late = 0}) => {
  'id': id,
  'class_id': 'k1',
  'class_name': 'Toán 6A',
  'session_number': 3,
  'date': '2026-11-20T00:00:00Z',
  'status': status,
  'check_in_time': status == 'absent' ? null : '08:05',
  'late_minutes': late,
};

Map<String, Object?> _attendance(
  int page,
  List<Map<String, Object?>> records,
) => ok({
  'records': records,
  'stats': {
    'total_sessions': 6,
    'present_count': 3,
    'absent_count': 1,
    'late_count': 2,
    'excused_count': 0,
    'attendance_rate': 83.33,
  },
  'total': 21,
  'page': page,
  'page_size': 20,
});

Map<String, Object?> _request(
  String id,
  String status, {
  String session = 's2',
}) => {
  'id': id,
  'session_id': session,
  'class_name': 'Toán 6A',
  'session_number': 4,
  'session_date': '2026-12-06',
  'start_time': '08:00',
  'end_time': '09:30',
  'reason': 'Con bị sốt',
  'status': status,
  'created_at': '2026-12-04T03:00:00Z',
};

Map<String, Object?> _schedule() => ok({
  'weekly_schedule': <Object>[],
  'upcoming_sessions': [
    {
      'id': 's-started',
      'class_name': 'Văn 6A',
      'session_number': 1,
      'date': '2026-12-05T00:00:00Z',
      'start_time': '08:00:00',
      'end_time': '09:00:00',
    },
    {
      'id': 's2',
      'class_name': 'Toán 6A',
      'session_number': 4,
      'date': '2026-12-06T00:00:00Z',
      'start_time': '08:00:00',
      'end_time': '09:30:00',
    },
  ],
});

Map<String, Object?> _timetable() => ok({
  'week': '2026-W49',
  'entries': [
    {
      'session_id': 's-week',
      'class_name': 'Anh 6A',
      'date': '2026-12-03',
      'start_time': '18:00',
      'end_time': '19:00',
      'status': 'completed',
    },
    {
      'session_id': 's-cancelled',
      'class_name': 'Sử 6A',
      'date': '2026-12-06',
      'start_time': '10:00',
      'end_time': '11:00',
      'status': 'cancelled',
    },
    // Trùng /schedule → không lặp
    {
      'session_id': 's2',
      'class_name': 'Toán 6A',
      'date': '2026-12-06',
      'start_time': '08:00',
      'end_time': '09:30',
      'status': 'scheduled',
    },
  ],
});

// Mở sheet chọn buổi của form
Future<void> _openSessions(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('absence_session_field')));
  await tester.pumpAndSettle();
}

// Chạm dòng đơn → sheet chi tiết → "Huỷ đơn"
Future<void> _openCancel(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('absence_request_r1')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('absence_cancel')));
  await tester.pumpAndSettle();
}

// Form dài hơn viewport test → cuộn tới rồi mới tap
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(finder);
}

void main() {
  group('ChildAttendanceScreen IT', () {
    late FakeBackend backend;
    late ChildAttendanceRepository repo;

    setUp(() {
      backend = FakeBackend();
      repo = ChildAttendanceRepositoryImpl(
        ParentAttendanceApiClient(fakeDio(backend)),
      );
    });

    for (final locale in ['vi', 'en']) {
      testWidgets('should show stats, records and load more ($locale)', (
        tester,
      ) async {
        backend.on('GET', '$_base/attendance', (r) {
          final page = r.queryParameters['page'];
          return page == 2
              ? (200, _attendance(2, [_record('r21', 'excused')]))
              : (
                  200,
                  _attendance(1, [
                    for (var i = 0; i < 20; i++)
                      _record('r$i', i == 0 ? 'late' : 'present', late: 12),
                  ]),
                );
        });
        await tester.pumpWidget(
          studentApp(
            ChildAttendanceScreen(childId: _child, repository: repo),
            locale: Locale(locale),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('83%', findRichText: true), findsOneWidget);
        // Có mặt + trễ / tổng buổi
        expect(find.textContaining('5/6', findRichText: true), findsOneWidget);
        // Chạm ô buổi trễ → chi tiết ngay dưới dải ô
        await tester.tap(find.byKey(const Key('attendance_cell_r0')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(locale == 'vi' ? 'Trễ 12 phút' : '12 min late'),
          findsOneWidget,
        );
        final more = find.text(locale == 'vi' ? 'Xem thêm' : 'Load more');
        await tester.scrollUntilVisible(more, 300);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(backend.callsTo('GET', '$_base/attendance'), hasLength(2));
        expect(
          backend.requests.last.queryParameters,
          containsPair('page_size', 20),
        );
        // 21 buổi đã tải đều có ô trong dải
        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'attendance_cell_',
                ),
          ),
          findsNWidgets(21),
        );
        expect(
          find.text(locale == 'vi' ? 'Xem thêm' : 'Load more'),
          findsNothing,
        );
        expectNoRenderErrors(tester);
      });
    }

    testWidgets('should map permission error and not show fake data', (
      tester,
    ) async {
      backend.reply(
        'GET',
        '$_base/attendance',
        403,
        err('ERR_CHILD_PERMISSION_DENIED', 'raw backend text'),
      );
      await tester.pumpWidget(
        studentApp(ChildAttendanceScreen(childId: _child, repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Bạn chưa được cấp quyền xem mục này của con.'),
        findsOneWidget,
      );
      expect(find.text('raw backend text'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('should show stale banner when refresh fails', (tester) async {
      var calls = 0;
      backend.on(
        'GET',
        '$_base/attendance',
        (_) => ++calls == 1
            ? (200, _attendance(1, [_record('a', 'present')]))
            : (500, err('ERR_INTERNAL')),
      );
      await tester.pumpWidget(
        studentApp(ChildAttendanceScreen(childId: _child, repository: repo)),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(
        find.text('Chưa làm mới được, dữ liệu có thể đã cũ.'),
        findsOneWidget,
      );
      // Vẫn giữ dữ liệu cũ
      expect(find.text('Toán 6A'), findsOneWidget);
    });

    testWidgets('should show no-data rate when child has no sessions', (
      tester,
    ) async {
      backend.reply(
        'GET',
        '$_base/attendance',
        200,
        ok({
          'records': <Object>[],
          'stats': {'total_sessions': 0, 'attendance_rate': 0},
          'total': 0,
          'page': 1,
          'page_size': 20,
        }),
      );
      await tester.pumpWidget(
        studentApp(ChildAttendanceScreen(childId: _child, repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa có dữ liệu'), findsOneWidget);
      expect(find.text('Chưa có dữ liệu điểm danh.'), findsOneWidget);
      expect(find.byKey(const Key('absence_create')), findsNothing);
      expect(find.text('0%'), findsNothing);
    });
  });

  group('ChildAbsenceScreen IT', () {
    late FakeBackend backend;
    late ChildAbsenceRepository repo;

    setUp(() {
      backend = FakeBackend();
      repo = ChildAbsenceRepositoryImpl(
        ParentAbsenceApiClient(fakeDio(backend)),
      );
      backend
        ..reply('GET', '$_base/schedule', 200, _schedule())
        ..reply('GET', '$_base/timetable', 200, _timetable());
    });

    Future<void> pump(WidgetTester tester, {Locale? locale}) async {
      await tester.pumpWidget(
        studentApp(
          ChildAbsenceScreen(childId: _child, repository: repo, clock: _clock),
          locale: locale ?? const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should not offer late request for an absent cell', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/attendance',
          200,
          _attendance(1, [_record('abs', 'absent')]),
        )
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 50}),
        );
      final attendanceRepo = ChildAttendanceRepositoryImpl(
        ParentAttendanceApiClient(fakeDio(backend)),
      );
      await tester.pumpWidget(
        studentApp(
          ChildAttendanceScreen(
            childId: _child,
            repository: attendanceRepo,
            absenceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_cell_abs')));
      await tester.pumpAndSettle();
      // Buổi đã qua: backend 422 ERR_SESSION_ALREADY_STARTED → không có link
      expect(find.text('Chưa xin phép'), findsOneWidget);
      expect(find.byKey(const Key('attendance_request_late')), findsNothing);
    });

    testWidgets('should create request and hide started sessions', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        )
        ..reply(
          'POST',
          '$_base/absence-requests',
          201,
          ok(_request('new', 'pending')),
        );
      await pump(tester);
      expect(find.text('Chưa có đơn xin phép nào.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('absence_create')));
      await tester.pumpAndSettle();
      // Gửi khi chưa chọn buổi / chưa nhập lý do → báo lỗi, không gọi API
      await _tapVisible(tester, find.text('Gửi đơn'));
      await tester.pumpAndSettle();
      expect(find.text('Vui lòng chọn buổi học.'), findsOneWidget);
      expect(find.text('Vui lòng nhập lý do.'), findsOneWidget);

      await _openSessions(tester);
      // Buổi đã bắt đầu / đã qua trong tuần bị ẩn (backend 422); buổi huỷ bị khoá
      expect(find.byKey(const Key('absence_session_s-started')), findsNothing);
      expect(find.byKey(const Key('absence_session_s-week')), findsNothing);
      expect(find.text('Văn 6A'), findsNothing);
      expect(find.text('Anh 6A'), findsNothing);
      // v6: tiêu đề = lớp, số buổi ở dòng phụ
      expect(
        find.descendant(
          of: find.byKey(const Key('absence_session_s2')),
          matching: find.textContaining('Buổi 4'),
        ),
        findsOneWidget,
      );
      expect(find.text('Sử 6A'), findsOneWidget);
      expect(find.textContaining('Đã huỷ'), findsOneWidget);
      // Buổi huỷ không chọn được (sheet vẫn mở)
      await tester.tap(find.text('Sử 6A'));
      await tester.pumpAndSettle();
      expect(find.text('Sử 6A'), findsOneWidget);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '  Con bị sốt  ');
      await _tapVisible(tester, find.text('Gửi đơn'));
      await tester.pumpAndSettle();

      final posts = backend.callsTo('POST', '$_base/absence-requests');
      expect(posts, hasLength(1));
      // Preview lỗi (route chưa có) → chưa hiện cảnh báo → gửi rõ false
      expect(jsonDecode(jsonEncode(posts.single.data)), {
        'session_id': 's2',
        'reason': 'Con bị sốt',
        'confirm_warnings': false,
      });
      expect(find.text('Đã gửi đơn xin phép.'), findsOneWidget);
      expect(find.text('Chờ duyệt'), findsWidgets);
      expect(find.text('Con bị sốt'), findsOneWidget);
    });

    testWidgets('should warn about absences and send confirm_warnings', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        )
        ..reply(
          'GET',
          '$_base/absence-requests/preview',
          200,
          ok({
            'session_id': 's2',
            'absence_stats': {
              'month': '2026-12',
              'month_absences': 3,
              'class_sessions': 10,
              'class_absences': 3,
              'class_absence_rate': 0.3,
              'consecutive_absences': 3,
              'warnings': [
                {'code': 'MONTHLY_ABSENCES', 'message': 'x'},
                {'code': 'CONSECUTIVE_ABSENCES', 'message': 'y'},
              ],
            },
          }),
        )
        ..reply(
          'POST',
          '$_base/absence-requests',
          201,
          ok(_request('new', 'pending')),
        );
      await pump(tester);
      await tester.tap(find.byKey(const Key('absence_create')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_warning_block')), findsNothing);
      await _openSessions(tester);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();

      final previews = backend.callsTo(
        'GET',
        '$_base/absence-requests/preview',
      );
      expect(previews.single.queryParameters, {'session_id': 's2'});
      expect(find.byKey(const Key('absence_warning_block')), findsOneWidget);
      expect(find.text('Con vắng khá nhiều'), findsOneWidget);
      expect(find.text('Tháng 12: đây sẽ là buổi vắng thứ 3'), findsOneWidget);
      expect(find.text('Lớp này: 3 buổi vắng liên tiếp'), findsOneWidget);
      expect(find.text('Gửi đơn'), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'Con bị ốm');
      await _tapVisible(tester, find.text('Vẫn gửi đơn'));
      await tester.pumpAndSettle();
      final posts = backend.callsTo('POST', '$_base/absence-requests');
      expect(jsonDecode(jsonEncode(posts.single.data)), {
        'session_id': 's2',
        'reason': 'Con bị ốm',
        'confirm_warnings': true,
      });
    });

    testWidgets('should show new warnings from 409 without resending', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        )
        ..reply(
          'GET',
          '$_base/absence-requests/preview',
          200,
          ok({
            'session_id': 's2',
            'absence_stats': {'month': '2026-12', 'warnings': <Object>[]},
          }),
        )
        ..reply('POST', '$_base/absence-requests', 409, {
          'code': 'ERR_ABSENCE_CONFIRM_REQUIRED',
          'message': 'Học sinh đã nghỉ nhiều.',
          'absence_stats': {
            'month': '2026-12',
            'month_absences': 4,
            'warnings': [
              {'code': 'MONTHLY_ABSENCES', 'message': 'x'},
            ],
          },
        });
      await pump(tester);
      await tester.tap(find.byKey(const Key('absence_create')));
      await tester.pumpAndSettle();
      await _openSessions(tester);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_warning_block')), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'Ốm');
      await _tapVisible(tester, find.text('Gửi đơn'));
      await tester.pumpAndSettle();
      final posts = backend.callsTo('POST', '$_base/absence-requests');
      expect(posts, hasLength(1));
      expect((posts.single.data as Map)['confirm_warnings'], isFalse);
      expect(find.byKey(const Key('absence_warning_block')), findsOneWidget);
      expect(find.text('Tháng 12: đây sẽ là buổi vắng thứ 4'), findsOneWidget);
      expect(find.text('Vẫn gửi đơn'), findsOneWidget);
    });

    testWidgets('should lock session that already has a pending request', (
      tester,
    ) async {
      backend.on('GET', '$_base/absence-requests', (r) {
        final pending = r.queryParameters['status'] == 'pending';
        return (
          200,
          ok({
            'items': pending ? [_request('r1', 'pending')] : <Object>[],
            'total': pending ? 1 : 0,
            'page': 1,
            'page_size': 50,
          }),
        );
      });
      await pump(tester);
      final create = find.byKey(const Key('absence_create'));
      // Bấm nhanh 2 lần chỉ mở 1 form
      await tester.tap(create);
      await tester.tap(create, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_submit')), findsOneWidget);
      await _openSessions(tester);
      expect(find.textContaining('Đã có đơn cho buổi này'), findsOneWidget);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();
      // Buổi bị khoá → sheet không đóng; đóng tay
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Ốm');
      await _tapVisible(tester, find.text('Gửi đơn'));
      await tester.pumpAndSettle();
      expect(find.text('Vui lòng chọn buổi học.'), findsOneWidget);
      expect(backend.callsTo('POST', '$_base/absence-requests'), isEmpty);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_submit')), findsNothing);
    });

    testWidgets('should show l10n message for duplicate request', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        )
        ..reply(
          'POST',
          '$_base/absence-requests',
          409,
          err('ERR_ABSENCE_REQUEST_DUPLICATE', 'raw'),
        );
      await pump(tester, locale: const Locale('en'));
      await tester.tap(find.byKey(const Key('absence_create')));
      await tester.pumpAndSettle();
      await _openSessions(tester);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Sick');
      await _tapVisible(tester, find.text('Send request'));
      await tester.pumpAndSettle();
      expect(
        find.text('A pending request already exists for this session.'),
        findsOneWidget,
      );
      // Vẫn ở form để sửa
      expect(find.byKey(const Key('absence_submit')), findsOneWidget);
    });

    testWidgets('should show l10n message when session already started', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        )
        ..reply(
          'POST',
          '$_base/absence-requests',
          422,
          err('ERR_SESSION_ALREADY_STARTED', 'raw'),
        );
      await pump(tester);
      await tester.tap(find.byKey(const Key('absence_create')));
      await tester.pumpAndSettle();
      await _openSessions(tester);
      await tester.tap(find.byKey(const Key('absence_session_s2')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Ốm');
      await _tapVisible(tester, find.text('Gửi đơn'));
      await tester.pumpAndSettle();
      expect(
        find.text('Buổi học đã bắt đầu, chỉ xin phép được trước giờ học.'),
        findsOneWidget,
      );
      expect(find.text('raw'), findsNothing);
    });

    testWidgets('should label child-filed request and hide cancel', (
      tester,
    ) async {
      backend.reply(
        'GET',
        '$_base/absence-requests',
        200,
        ok({
          'items': [
            {
              ..._request('r1', 'pending'),
              'parent_name': '',
              'requester_id': 'c1',
              'requester_role': 'STUDENT',
              'requester_name': 'Minh',
            },
          ],
          'total': 1,
          'page': 1,
          'page_size': 20,
        }),
      );
      await pump(tester);
      final row = find.byKey(const Key('absence_request_r1'));
      expect(
        find.descendant(
          of: row,
          matching: find.text('Con tự gửi · Con bị sốt'),
        ),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Con tự gửi'), findsOneWidget);
      expect(find.byKey(const Key('absence_cancel')), findsNothing);
    });

    testWidgets('should cancel pending request after confirmation', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({
            'items': [_request('r1', 'pending')],
            'total': 1,
            'page': 1,
            'page_size': 20,
          }),
        )
        ..reply(
          'POST',
          '$_base/absence-requests/:rid/cancel',
          200,
          ok(_request('r1', 'cancelled')),
        );
      await pump(tester);
      final row = find.byKey(const Key('absence_request_r1'));
      // v7: nhãn đuôi dòng vạch màu kèm "›" (dòng chạm được)
      expect(
        find.descendant(of: row, matching: find.text('Chờ duyệt ›')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Con bị sốt')),
        findsOneWidget,
      );
      await _openCancel(tester);
      // Bấm "Giữ lại" → không gọi API
      await tester.tap(find.text('Giữ lại'));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('POST', '$_base/absence-requests/:rid/cancel'),
        isEmpty,
      );
      await _openCancel(tester);
      await tester.tap(find.byKey(const Key('absence_cancel_confirm')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('POST', '$_base/absence-requests/:rid/cancel'),
        hasLength(1),
      );
      expect(find.text('Đã huỷ đơn xin phép.'), findsOneWidget);
      // Đơn đã huỷ → sheet không còn nút huỷ
      await tester.tap(find.byKey(const Key('absence_request_r1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('absence_cancel')), findsNothing);
    });

    testWidgets('should send status filter to backend', (tester) async {
      backend.reply(
        'GET',
        '$_base/absence-requests',
        200,
        ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
      );
      await pump(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Đã cho phép'));
      await tester.pumpAndSettle();
      expect(
        backend.requests.last.queryParameters,
        containsPair('status', 'approved'),
      );
      expect(find.text('Không có đơn nào ở trạng thái này.'), findsOneWidget);
    });
  });

  group('ChildDetailScreen entries IT', () {
    tearDown(() async {
      await diContainer.reset(dispose: false);
    });

    testWidgets('should open attendance and absence from child detail', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..reply('GET', '$_base/attendance', 200, _attendance(1, []))
        ..reply(
          'GET',
          '$_base/absence-requests',
          200,
          ok({'items': <Object>[], 'total': 0, 'page': 1, 'page_size': 20}),
        );
      final dio = fakeDio(backend);
      diContainer
        ..registerSingleton<ChildAttendanceRepository>(
          ChildAttendanceRepositoryImpl(ParentAttendanceApiClient(dio)),
        )
        ..registerSingleton<ChildAbsenceRepository>(
          ChildAbsenceRepositoryImpl(ParentAbsenceApiClient(dio)),
        );
      await tester.pumpWidget(
        studentApp(
          const ChildDetailScreen(
            child: UserModel(id: _child, fullName: 'Minh'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Mục Theo dõi gộp theo thiết kế đợt 2
      for (final title in [
        'Chuyên cần',
        'Xin phép nghỉ',
        'Học tập',
        'Giáo viên của con',
      ]) {
        await tester.scrollUntilVisible(find.text(title), 200);
        expect(find.text(title), findsOneWidget);
      }
      await tester.scrollUntilVisible(find.text('Chuyên cần'), -200);
      await tester.tap(find.text('Chuyên cần'));
      await tester.pumpAndSettle();
      expect(find.byType(ChildAttendanceScreen), findsOneWidget);
      expect(backend.callsTo('GET', '$_base/attendance'), hasLength(1));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xin phép nghỉ'));
      await tester.pumpAndSettle();
      expect(find.byType(ChildAbsenceScreen), findsOneWidget);
    });
  });

  group('Child attendance/absence layout', () {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should render without overflow (${theme.name}, x$scale)', (
          tester,
        ) async {
          final backend = FakeBackend()
            ..on(
              'GET',
              '$_base/attendance',
              (_) => (
                200,
                _attendance(1, [
                  _record('a', 'late', late: 45),
                  _record('b', 'excused'),
                  _record('c', 'absent'),
                ]),
              ),
            )
            ..reply('GET', '$_base/schedule', 200, _schedule())
            ..reply('GET', '$_base/timetable', 200, _timetable())
            ..reply(
              'GET',
              '$_base/absence-requests',
              200,
              ok({
                'items': [
                  _request('r1', 'pending'),
                  {
                    ..._request('r2', 'rejected'),
                    'review_note': 'Buổi kiểm tra, không nghỉ được',
                  },
                ],
                'total': 2,
                'page': 1,
                'page_size': 20,
              }),
            );
          final dio = fakeDio(backend);
          final attendanceRepo = ChildAttendanceRepositoryImpl(
            ParentAttendanceApiClient(dio),
          );
          final absenceRepo = ChildAbsenceRepositoryImpl(
            ParentAbsenceApiClient(dio),
          );
          for (final size in kStudentViewports.values) {
            for (final locale in ['vi', 'en']) {
              setViewport(tester, size, textScale: scale);
              await tester.pumpWidget(
                studentApp(
                  ChildAttendanceScreen(
                    key: UniqueKey(),
                    childId: _child,
                    childName: 'Nguyễn Văn Minh',
                    repository: attendanceRepo,
                  ),
                  locale: Locale(locale),
                  themeMode: theme,
                ),
              );
              await tester.pumpAndSettle();
              // Chạm ô vắng → chi tiết ngay dưới dải ô
              await tester.tap(find.byKey(const Key('attendance_cell_c')));
              await tester.pumpAndSettle();
              expectNoRenderErrors(tester);
              await tester.pumpWidget(
                studentApp(
                  ChildAbsenceScreen(
                    key: UniqueKey(),
                    childId: _child,
                    childName: 'Nguyễn Văn Minh',
                    repository: absenceRepo,
                    clock: _clock,
                  ),
                  locale: Locale(locale),
                  themeMode: theme,
                ),
              );
              await tester.pumpAndSettle();
              expectNoRenderErrors(tester);
              await tester.tap(find.byKey(const Key('absence_create')));
              await tester.pumpAndSettle();
              expectNoRenderErrors(tester);
              tester.state<NavigatorState>(find.byType(Navigator).last).pop();
              await tester.pumpAndSettle();
            }
          }
        });
      }
    }
  });
}
