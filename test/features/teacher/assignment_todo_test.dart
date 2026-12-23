import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_todo_screen.dart';
import 'package:study/features/teacher/presentation/home/teacher_home_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/teacher_shell.dart';
import 'package:study/widgets/widgets.dart';

import '../../support/screen_fixtures.dart';
import '../../support/teacher_screen_fixtures.dart';

DioException _error(int status, String code) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response<dynamic>(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: {'code': code, 'message': 'x'},
  ),
);

Map<String, dynamic> _item(
  String id,
  String title, [
  Map<String, dynamic>? x,
]) => {
  'id': id,
  'title': title,
  'class_name': 'PY-12',
  'status': 'open',
  'is_published': true,
  'can_write': true,
  'student_count': 28,
  'submitted_count': 9,
  ...?x,
};

Map<String, dynamic> _bucket(List<Map<String, dynamic>> items) => {
  'count': items.length,
  'items': items,
};

Map<String, dynamic> _empty() => _bucket(const []);

Map<String, dynamic> _todo({
  String scope = 'me',
  int badge = 3,
  int? orgBadge,
  Map<String, dynamic>? ext,
  Map<String, dynamic>? awaiting,
  Map<String, dynamic>? overdue,
  Map<String, dynamic>? dueSoon,
  Map<String, dynamic>? stuck,
  Map<String, dynamic>? unpublished,
}) => {
  'generated_at': '2026-12-04T10:00:00Z',
  'scope': scope,
  'badge_count': badge,
  'org_badge_count': orgBadge,
  'pending_extensions': ext ?? _empty(),
  'awaiting_finalization': awaiting ?? _empty(),
  'overdue_missing': overdue ?? _empty(),
  'due_soon': dueSoon ?? _empty(),
  'stuck_submissions': stuck ?? _empty(),
  'unpublished': unpublished ?? _empty(),
};

final _ext = _bucket([
  {
    'request_id': 'req-1',
    'assignment_id': 'a-ext',
    'assignment_title': 'Two Pointers cơ bản',
    'class_name': 'PY-12',
    'student_id': 's1',
    'student_name': 'Hải Long',
    'reason': 'Em ốm 2 hôm',
    'requested_days': 2,
    'requested_until': '2026-12-08T10:00:00Z',
    'created_at': '2026-12-03T10:00:00Z',
  },
]);

/// Server giả: GET trả theo path (+scope), POST ghi lại body và trả theo path.
class _Api extends TeacherApi {
  _Api({this.todo, this.orgTodo, this.orgCount}) : super(dio: Dio());
  Map<String, dynamic>? todo;
  Map<String, dynamic>? orgTodo;
  Map<String, dynamic>? count;

  /// null = scope=org trả 403 ERR_FORBIDDEN (không phải chủ tổ chức).
  Map<String, dynamic>? orgCount;
  Object? Function(String path, dynamic data)? postReply;
  final gets = <String>[];
  final posts = <(String, dynamic)>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final org = query?['scope'] == 'org';
    gets.add('$path${org ? '?org' : ''}');
    if (path == '/teacher/assignments/todo/count') {
      if (org) {
        if (orgCount == null) throw _error(403, 'ERR_FORBIDDEN');
        return {'data': orgCount};
      }
      if (count == null) throw _error(500, 'X');
      return {'data': count};
    }
    if (path == '/teacher/assignments/todo') {
      return {'data': org ? orgTodo : todo};
    }
    return {'data': <dynamic>[]};
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add((path, data));
    final reply = postReply?.call(path, data);
    if (reply is Exception) throw reply;
    return {'data': reply ?? <String, dynamic>{}};
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  group('TeacherAssignmentTodo parse', () {
    test('should parse buckets, counts and extension items', () {
      final todo = TeacherAssignmentTodo(
        _todo(
          badge: 4,
          ext: _ext,
          awaiting: {
            'count': 25,
            'items': [
              _item('a1', 'Hàm', {
                'awaiting_finalization_count': 24,
                'needs_manual_grading_count': 1,
              }),
            ],
          },
        ),
      );
      expect(todo.scope, TeacherTodoScope.me);
      expect(todo.badgeCount, 4);
      expect(todo.orgBadgeCount, isNull);
      expect(todo.extensions.count, 1);
      final e = todo.extensions.items.single;
      expect(e.requestId, 'req-1');
      expect(e.studentName, 'Hải Long');
      expect(e.assignmentTitle, 'Two Pointers cơ bản');
      expect(e.requestedUntil, DateTime.utc(2026, 12, 8, 10).toLocal());
      expect(todo.awaiting.count, 25);
      expect(todo.awaiting.items.single.awaitingCount, 24);
      expect(todo.awaiting.items.single.manualCount, 1);
      expect(todo.dueSoon.isEmpty, isTrue);
      expect(todo.isEmpty, isFalse);
      expect(todo.counts.extensions, 1);
      expect(todo.counts.awaiting, 25);
    });

    test('should read org_badge_count only in org scope', () {
      final todo = TeacherAssignmentTodo(
        _todo(scope: 'org', badge: 0, orgBadge: 7),
      );
      expect(todo.scope, TeacherTodoScope.org);
      expect(todo.orgBadgeCount, 7);
      expect(todo.isEmpty, isTrue);
      final count = TeacherTodoCount.fromJson({
        'scope': 'me',
        'badge_count': 5,
        'pending_extensions': 2,
        'overdue_missing': 2,
        'awaiting_finalization': 1,
      });
      expect(count.badgeCount, 5);
      expect(count.orgBadgeCount, isNull);
      expect(count.overdue, 2);
    });
  });

  group('TeacherAssignmentTodoScreen', () {
    testWidgets('should hide empty buckets and show counts', (tester) async {
      final api = _Api(
        todo: _todo(
          ext: _ext,
          dueSoon: _bucket([
            _item('a2', 'Two Pointers cơ bản', {
              'end_time': '2026-12-05T15:00:00Z',
            }),
          ]),
        ),
      );
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_todo_extensions')), findsOneWidget);
      expect(find.byKey(const Key('teacher_todo_due_soon')), findsOneWidget);
      for (final key in ['awaiting', 'overdue', 'stuck', 'unpublished']) {
        expect(find.byKey(Key('teacher_todo_$key')), findsNothing);
      }
      expect(find.text('Hải Long xin tới 08/12'), findsOneWidget);
      expect(find.textContaining('9/28 đã nộp'), findsOneWidget);
      // Không có tổ chức → không hỏi scope=org, không có nút chọn phạm vi
      expect(find.byKey(const Key('teacher_todo_scope')), findsNothing);
      expect(api.gets.where((g) => g.endsWith('?org')), isEmpty);
    });

    testWidgets('should show empty state when every bucket is empty', (
      tester,
    ) async {
      final api = _Api(todo: _todo(badge: 0));
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_todo_empty')), findsOneWidget);
      expect(find.text('Không còn việc nào'), findsOneWidget);
    });

    testWidgets('should show error with retry', (tester) async {
      final api = _Api();
      var fail = true;
      api.postReply = null;
      final failing = _FailOnceApi(api, () => fail);
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: failing)));
      await tester.pumpAndSettle();
      expect(find.text('Thử lại'), findsOneWidget);
      fail = false;
      api.todo = _todo(ext: _ext);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_todo_extensions')), findsOneWidget);
    });

    testWidgets('should hide org scope when backend forbids it', (
      tester,
    ) async {
      final api = _Api(todo: _todo(ext: _ext));
      await tester.pumpWidget(
        _app(TeacherAssignmentTodoScreen(api: api, organizationId: 'org-1')),
      );
      await tester.pumpAndSettle();
      expect(api.gets, contains('/teacher/assignments/todo/count?org'));
      expect(find.byKey(const Key('teacher_todo_scope')), findsNothing);
    });

    testWidgets('should switch to org scope for org owners', (tester) async {
      final api = _Api(
        todo: _todo(ext: _ext),
        orgCount: {'scope': 'org', 'badge_count': 0, 'org_badge_count': 9},
        orgTodo: _todo(
          scope: 'org',
          badge: 0,
          orgBadge: 9,
          awaiting: _bucket([
            _item('a-org', 'Bài của tổ chức', {
              'awaiting_finalization_count': 3,
              'can_write': false,
            }),
          ]),
        ),
      );
      await tester.pumpWidget(
        _app(TeacherAssignmentTodoScreen(api: api, organizationId: 'org-1')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_todo_scope')), findsOneWidget);
      await tester.tap(find.text('Cả tổ chức'));
      await tester.pumpAndSettle();
      expect(api.gets.last, '/teacher/assignments/todo?org');
      expect(find.text('Bài của tổ chức'), findsOneWidget);
      // can_write=false → không có nút chốt nhanh
      expect(
        find.byKey(const Key('teacher_todo_finalize_a-org')),
        findsNothing,
      );
    });

    testWidgets('should approve extension with note and resync counts', (
      tester,
    ) async {
      final counts = <TeacherTodoCount>[];
      final api = _Api(todo: _todo(badge: 1, ext: _ext));
      api.postReply = (path, data) {
        api.todo = _todo(badge: 0);
        return {'id': 'req-1', 'status': 'approved'};
      };
      await tester.pumpWidget(
        _app(TeacherAssignmentTodoScreen(api: api, onCounts: counts.add)),
      );
      await tester.pumpAndSettle();
      expect(counts.last.badgeCount, 1);
      await tester.tap(find.byKey(const Key('teacher_todo_ext_action_req-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_todo_ext_note')),
        '  Nộp trước thứ Hai  ',
      );
      await tester.tap(find.byKey(const Key('teacher_todo_ext_approve')));
      await tester.pumpAndSettle();
      expect(api.posts.single.$1, '/extension-requests/req-1/approve');
      expect(api.posts.single.$2, {'note': 'Nộp trước thứ Hai'});
      expect(find.text('Đã duyệt gia hạn'), findsOneWidget);
      expect(counts.last.badgeCount, 0);
      expect(find.byKey(const Key('teacher_todo_empty')), findsOneWidget);
    });

    testWidgets('should reject extension and map not-pending error', (
      tester,
    ) async {
      final api = _Api(todo: _todo(ext: _ext));
      api.postReply = (_, _) => _error(409, 'EXTENSION_REQUEST_NOT_PENDING');
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_ext_action_req-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_ext_reject')));
      await tester.pumpAndSettle();
      expect(api.posts.single.$1, '/extension-requests/req-1/reject');
      expect(api.posts.single.$2, <String, dynamic>{});
      expect(find.text('Yêu cầu gia hạn đã được xử lý.'), findsOneWidget);
    });

    testWidgets('should preview finalize with dry run then confirm', (
      tester,
    ) async {
      final api = _Api(
        todo: _todo(
          awaiting: _bucket([
            _item('a1', 'Hàm và tham số', {'awaiting_finalization_count': 3}),
          ]),
        ),
      );
      api.postReply = (path, data) {
        final body = data as Map;
        if (body['dry_run'] == true) {
          final auto = body['mode'] == 'auto_graded';
          return {
            'dry_run': true,
            'items': [
              {'student_id': 's1', 'action': 'create'},
              {'student_id': 's2', 'action': 'keep_manual'},
              if (auto) {'student_id': 's3', 'action': 'create'},
            ],
            'finalized': 0,
            'skipped': [
              if (!auto) {'student_id': 's3', 'reason': 'not_accepted'},
            ],
          };
        }
        return {
          'dry_run': false,
          'items': const <dynamic>[],
          'finalized': 3,
          'skipped': const <dynamic>[],
        };
      };
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_finalize_a1')));
      await tester.pumpAndSettle();
      expect(api.posts.single.$2, {'mode': 'accepted', 'dry_run': true});
      expect(find.text('Sẽ chốt điểm 2 học viên'), findsOneWidget);
      expect(find.text('1 giữ điểm đã nhập tay'), findsOneWidget);
      await tester.tap(find.text('Mọi bài đã chấm'));
      await tester.pumpAndSettle();
      expect(api.posts.last.$2, {'mode': 'auto_graded', 'dry_run': true});
      expect(find.text('Sẽ chốt điểm 3 học viên'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teacher_todo_finalize_confirm')));
      await tester.pumpAndSettle();
      expect(api.posts.last.$1, '/assignments/a1/finalize-grades');
      expect(api.posts.last.$2, {
        'mode': 'auto_graded',
        'student_ids': ['s1', 's2', 's3'],
        'dry_run': false,
      });
      expect(find.text('Đã chốt điểm 3 học viên'), findsOneWidget);
    });

    testWidgets('should not finalize when preview is cancelled', (
      tester,
    ) async {
      final api = _Api(
        todo: _todo(
          awaiting: _bucket([
            _item('a1', 'Hàm', {'awaiting_finalization_count': 3}),
          ]),
        ),
      );
      api.postReply = (_, _) => {
        'dry_run': true,
        'items': const <dynamic>[],
        'finalized': 0,
        'skipped': const <dynamic>[],
      };
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_finalize_a1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('teacher_todo_finalize_none')),
        findsOneWidget,
      );
      final confirm = tester.widget<FilledButton>(
        find.byKey(const Key('teacher_todo_finalize_confirm')),
      );
      expect(confirm.onPressed, isNull);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(api.posts.length, 1);
    });

    testWidgets('should remind with empty body and toast counts', (
      tester,
    ) async {
      final api = _Api(
        todo: _todo(dueSoon: _bucket([_item('a2', 'Two Pointers')])),
      );
      api.postReply = (_, _) => {
        'reminded': ['s1', 's2'],
        'skipped': [
          {'student_id': 's3', 'reason': 'cooldown'},
        ],
        'cooldown_hours': 24,
      };
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_remind_a2')));
      await tester.pumpAndSettle();
      expect(api.posts.single.$1, '/assignments/a2/reminders');
      expect(api.posts.single.$2, <String, dynamic>{});
      expect(
        find.text('Đã nhắc 2 học viên · 1 bỏ qua vì vừa được nhắc'),
        findsOneWidget,
      );
    });

    testWidgets('should map reminder cooldown error', (tester) async {
      final api = _Api(
        todo: _todo(dueSoon: _bucket([_item('a2', 'Two Pointers')])),
      );
      api.postReply = (_, _) => _error(409, 'REMINDER_COOLDOWN');
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_remind_a2')));
      await tester.pumpAndSettle();
      expect(
        find.text('Học viên vừa được nhắc, chỉ nhắc lại được sau 24 giờ.'),
        findsOneWidget,
      );
    });

    testWidgets('should regrade stuck submissions and toast result', (
      tester,
    ) async {
      final api = _Api(
        todo: _todo(
          stuck: _bucket([
            _item('a3', 'Sắp xếp nổi bọt', {'stuck_pending_count': 3}),
          ]),
        ),
      );
      api.postReply = (_, _) => {
        'marked': 3,
        'started': true,
        'finalized_grades': 0,
      };
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_regrade_a3')));
      await tester.pumpAndSettle();
      expect(api.posts.single.$1, '/assignments/a3/regrade');
      expect(find.text('Đã đưa 3 bài vào chấm lại.'), findsOneWidget);
    });

    testWidgets('should map not-auto-judged regrade error', (tester) async {
      final api = _Api(
        todo: _todo(
          stuck: _bucket([
            _item('a3', 'Tự luận', {'judge_error_count': 1}),
          ]),
        ),
      );
      api.postReply = (_, _) => _error(400, 'ASSIGNMENT_NOT_AUTO_JUDGED');
      await tester.pumpWidget(_app(TeacherAssignmentTodoScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_todo_regrade_a3')));
      await tester.pumpAndSettle();
      expect(
        find.text('Chỉ bài lập trình chấm bằng test mới chấm lại được.'),
        findsOneWidget,
      );
    });
  });

  group('entry points', () {
    setUp(setUpScreenFixtures);
    tearDown(() async => GetIt.instance.reset());

    Widget home(TeacherApi api) => Scaffold(
      body: TeacherHomeScreen(
        api: api,
        organizationId: null,
        workplaceLabel: 'Cá nhân',
        onSchedule: () {},
        onClasses: () {},
        onCourses: () {},
      ),
    );

    testWidgets('urgent card is hidden when badge_count is 0', (tester) async {
      final api = _TodoFixtureApi({
        'scope': 'me',
        'badge_count': 0,
        'due_soon': 2,
      });
      await pumpScreenFixture(tester, home(api));
      expect(find.byKey(const Key('teacher_home_urgent')), findsNothing);
      await disposeScreenFixture(tester);
    });

    testWidgets('urgent card shows overdue first with rest summary', (
      tester,
    ) async {
      final api = _TodoFixtureApi({
        'scope': 'me',
        'badge_count': 6,
        'pending_extensions': 2,
        'overdue_missing': 2,
        'awaiting_finalization': 1,
        'stuck_submissions': 1,
      });
      await pumpScreenFixture(tester, home(api));
      final card = find.byKey(const Key('teacher_home_urgent'));
      expect(card, findsOneWidget);
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      expect(inCard('Cần xử lý'), findsNothing);
      expect(find.text('Cần xử lý'), findsOneWidget);
      expect(inCard('LÀM TRƯỚC · QUÁ HẠN'), findsOneWidget);
      expect(inCard('2 bài quá hạn'), findsOneWidget);
      expect(inCard('Học sinh chưa nộp, đã qua hạn'), findsOneWidget);
      expect(
        inCard(
          'Còn 4 việc: 2 gia hạn chờ duyệt, 1 bài treo chấm, 1 chờ chốt điểm',
        ),
        findsOneWidget,
      );
      await disposeScreenFixture(tester);
    });

    testWidgets('urgent card falls back to extension with warning label', (
      tester,
    ) async {
      final api = _TodoFixtureApi({
        'scope': 'me',
        'badge_count': 1,
        'pending_extensions': 1,
      });
      await pumpScreenFixture(tester, home(api));
      final card = find.byKey(const Key('teacher_home_urgent'));
      expect(
        find.descendant(of: card, matching: find.text('LÀM TRƯỚC')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('1 gia hạn chờ duyệt')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('urgent_task_rest')), findsNothing);
      await disposeScreenFixture(tester);
    });

    testWidgets('urgent action opens assignment todo like the old row', (
      tester,
    ) async {
      final api = _TodoFixtureApi({
        'scope': 'me',
        'badge_count': 2,
        'overdue_missing': 1,
        'stuck_submissions': 1,
      });
      await pumpScreenFixture(tester, home(api));
      await tester.tap(find.byKey(const Key('urgent_task_action')));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherAssignmentTodoScreen), findsOneWidget);
      await disposeScreenFixture(tester);
    });

    testWidgets('urgent rest summary opens the full todo list', (tester) async {
      final api = _TodoFixtureApi({
        'scope': 'me',
        'badge_count': 2,
        'overdue_missing': 1,
        'awaiting_finalization': 1,
      });
      await pumpScreenFixture(tester, home(api));
      await tester.tap(find.byKey(const Key('urgent_task_rest')));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherAssignmentTodoScreen), findsOneWidget);
      await disposeScreenFixture(tester);
    });

    testWidgets('timeline shows live card with attendance button', (
      tester,
    ) async {
      final api = _TimelineFixtureApi();
      await pumpScreenFixture(tester, home(api));
      expect(find.text('Hôm nay dạy 2 buổi'), findsOneWidget);
      expect(find.text('Xem lịch'), findsOneWidget);
      final timeline = find.byKey(const Key('teacher_home_timeline'));
      expect(timeline, findsOneWidget);
      final live = find.byKey(const Key('teacher_home_next'));
      expect(
        find.descendant(
          of: live,
          matching: find.text('ĐANG DIỄN RA · đến 23:59'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('day_timeline_live_action')),
          matching: find.text('Điểm danh'),
        ),
        findsOneWidget,
      );
      final doneRow = find.ancestor(
        of: find.textContaining('Buổi sáng'),
        matching: find.byType(DayTimelineRow),
      );
      expect(tester.widget<DayTimelineRow>(doneRow).muted, isTrue);
      // Khối "Đang dạy"/"Lịch hôm nay" cũ đã gộp vào dòng thời gian
      expect(find.text('Đang dạy'), findsNothing);
      expect(find.text('Lịch hôm nay'), findsNothing);
      await tester.tap(find.byKey(const Key('day_timeline_live_action')));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherAttendanceScreen), findsOneWidget);
      await disposeScreenFixture(tester);
    });

    testWidgets('drawer shows assignment badge from todo count', (
      tester,
    ) async {
      final api = _TodoFixtureApi({'scope': 'me', 'badge_count': 7});
      final workplace = TeacherFixtureWorkplace(api);
      await pumpScreenFixture(
        tester,
        TeacherShell(api: api, workplace: workplace),
      );
      tester.firstState<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('teacher_drawer_assignments')),
          matching: find.text('7'),
        ),
        findsOneWidget,
      );
      await disposeScreenFixture(tester);
    });
  });
}

/// Lần đầu lỗi (500) rồi chuyển về [inner] khi [failing] trả false.
class _FailOnceApi extends TeacherApi {
  _FailOnceApi(this.inner, this.failing) : super(dio: Dio());
  final _Api inner;
  final bool Function() failing;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (failing()) throw _error(500, 'X');
    return inner.get(path, query: query);
  }
}

/// Hôm nay có một buổi đã xong và một buổi đang dạy.
class _TimelineFixtureApi extends _TodoFixtureApi {
  _TimelineFixtureApi() : super(const {'scope': 'me', 'badge_count': 0});
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/me/timetable') {
      final day = teacherDate(DateTime.now());
      return {
        'data': {
          'entries': [
            {
              'class_id': 'teacher-class',
              'session_id': 'done-session',
              'date': day,
              'start_time': '00:00',
              'end_time': '00:01',
              'status': 'completed',
              'attendance_complete': true,
              'topic': 'Buổi sáng',
            },
            {
              'class_id': 'teacher-class',
              'session_id': 'teacher-session',
              'date': day,
              'start_time': '00:02',
              'end_time': '23:59',
              'status': 'in_progress',
              'topic': 'Phân số và ứng dụng',
            },
          ],
          'cancelled_occurrences': <dynamic>[],
        },
      };
    }
    return super.get(path, query: query);
  }
}

/// Fixture API của màn giáo viên + số việc bài tập cố định.
class _TodoFixtureApi extends TeacherFixtureApi {
  _TodoFixtureApi(this.count);
  final Map<String, dynamic> count;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/teacher/assignments/todo/count') return {'data': count};
    return super.get(path, query: query);
  }
}
