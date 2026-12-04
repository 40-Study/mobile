import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/students/teacher_alert_thresholds_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_student_insight_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';

/// Fake API theo "METHOD path"; handler trả data hoặc ném lỗi. Ghi lại mọi lời gọi.
class _Api extends TeacherApi {
  _Api(this.routes) : super(dio: Dio());
  final Map<String, dynamic Function(dynamic body)> routes;
  final calls = <String>[];
  final queries = <String, Map<String, dynamic>?>{};
  final bodies = <String, dynamic>{};

  Future<dynamic> _call(String method, String path, [dynamic body]) async {
    final key = '$method $path';
    calls.add(key);
    bodies[key] = body;
    final handler = routes[key];
    if (handler == null) return {'data': <dynamic>[]};
    return {'data': handler(body)};
  }

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    queries['GET $path'] = query;
    return _call('GET', path);
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) =>
      _call('POST', path, data);
  @override
  Future<dynamic> put(String path, {dynamic data}) => _call('PUT', path, data);
  @override
  Future<dynamic> delete(String path, {dynamic data}) =>
      _call('DELETE', path, data);
}

DioException _error(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

const _student = {'id': 's1', 'name': 'Trần Hải Long', 'user_name': 'long'};
const _student2 = {'id': 's2', 'name': 'Mai Phương Linh', 'user_name': 'linh'};
const _class = {'id': 'c1', 'name': 'K12-A'};

Map<String, dynamic> _alert(
  String id,
  String signal, {
  Map<String, dynamic> student = _student,
  String level = 'high',
}) => {
  'id': id,
  'signal': signal,
  'student_alert_level': level,
  'student_open_alerts': level == 'high' ? 2 : 1,
  'status': 'open',
  'reason': 'Lý do $signal',
  'detected_at': '2026-12-03T00:00:00Z',
  'student': student,
  'class': _class,
  'parents': <dynamic>[],
};

Map<String, dynamic> _alertsPage() => {
  'items': [
    _alert('a3', 'score_drop', student: _student2, level: 'medium'),
    _alert('a1', 'absent_streak'),
    _alert('a2', 'missed_assignments'),
  ],
  'total': 3,
  'page': 1,
  'page_size': 100,
  'by_signal': {'absent_streak': 1, 'missed_assignments': 1, 'score_drop': 1},
  'by_level': {'high': 2, 'medium': 1},
};

Map<String, dynamic> _insightsPage() => {
  'items': [
    {
      'student': _student,
      'class': _class,
      'enrolled_at': '2026-09-02T00:00:00Z',
      'metrics': {
        'attendance_rate': 62.5,
        'submission_rate': 40.0,
        'avg_score': 51.0,
      },
      'alert_level': 'high',
      'open_alerts': 2,
      'signals': ['absent_streak', 'missed_assignments'],
      'current_streak': 0,
      'has_parent': false,
    },
    {
      'student': _student2,
      'class': _class,
      'metrics': {
        'attendance_rate': null,
        'submission_rate': null,
        'avg_score': null,
      },
      'alert_level': 'medium',
      'open_alerts': 1,
      'signals': ['score_drop'],
      'current_streak': 4,
      'has_parent': true,
    },
  ],
  'total': 2,
};

const _effective = {
  'absent_enabled': true,
  'absent_consecutive': 2,
  'missed_enabled': true,
  'missed_consecutive': 2,
  'score_drop_enabled': true,
  'score_drop_percent': 20,
  'score_window': 3,
  'inactive_enabled': true,
  'inactive_days': 7,
  'ai_needs_attention_enabled': true,
  'no_parent_enabled': true,
};

Map<String, dynamic> _thresholds(
  String scope, {
  Map<String, dynamic> values = const {},
}) => {
  'scope': scope,
  'values': {for (final k in _effective.keys) k: values[k]},
  'inherited': _effective,
  'effective': {..._effective, ...values},
  'defaults': _effective,
  'sources': {
    for (final k in _effective.keys) k: values[k] != null ? scope : 'default',
  },
};

void main() {
  group('parse', () {
    test(
      'alerts are paged, grouped by student+class, high level first',
      () async {
        final api = _Api({
          'GET /teachers/me/student-alerts': (_) => _alertsPage(),
        });
        final list = await teacherStudentAlerts(api, classId: 'c1');
        expect(api.queries['GET /teachers/me/student-alerts'], {
          'class_id': 'c1',
          'status': 'open',
          'page': 1,
          'page_size': 100,
        });
        expect(list.items, hasLength(3));
        expect(list.bySignal['absent_streak'], 1);
        expect(list.byLevel, {'high': 2, 'medium': 1});
        final groups = teacherGroupAlerts(list.items);
        expect(groups, hasLength(2));
        expect(groups.first.first.student.name, 'Trần Hải Long');
        expect(groups.first.high, isTrue);
        expect(groups.first.signals, ['absent_streak', 'missed_assignments']);
        expect(groups.last.high, isFalse);
      },
    );

    test('insight rows parse metrics, level and signals', () async {
      final api = _Api({
        'GET /teachers/me/student-insights': (_) => _insightsPage(),
      });
      final rows = await teacherStudentInsights(api);
      expect(rows.first.metrics.attendanceRate, 62.5);
      expect(rows.first.metrics.avgScore, 51.0);
      expect(rows.first.alertLevel, 'high');
      expect(rows.first.signals, contains('missed_assignments'));
      expect(rows.last.metrics.submissionRate, isNull);
      expect(rows.last.currentStreak, 4);
    });

    test('profile parses classes, open alerts, streak and parents', () {
      final profile = TeacherInsightProfile({
        'student': _student,
        'classes': [
          {
            'class': _class,
            'class_status': 'archived',
            'enrolled_at': '2026-09-02T00:00:00Z',
            'metrics': {'attendance_rate': 90},
            'alert_level': 'medium',
            'open_alerts': [_alert('a1', 'inactive')],
          },
        ],
        'streak': {'current_streak': 5, 'last_active_date': '2026-11-26'},
        'parents': [
          {'id': 'p1', 'name': 'Lan', 'relationship': 'mother'},
        ],
        'has_parent': true,
      });
      expect(profile.classes.single.archived, isTrue);
      expect(profile.classes.single.metrics.attendanceRate, 90);
      expect(profile.classes.single.openAlerts.single.signal, 'inactive');
      expect(profile.currentStreak, 5);
      expect(profile.parents.single.id, 'p1');
      expect(profile.hasParent, isTrue);
    });

    test('thresholds: effective, sources, overrides and local edit', () {
      final t = TeacherAlertThresholds(
        _thresholds('class', values: {'inactive_days': 5}),
      );
      final inactive = teacherThresholdItems.firstWhere(
        (i) => i.signal == 'inactive',
      );
      final absent = teacherThresholdItems.first;
      expect(t.number('inactive_days'), 5);
      expect(t.inheritedNumber('inactive_days'), 7);
      expect(t.source('inactive_days'), 'class');
      expect(t.overrides(inactive), isTrue);
      expect(t.overrides(absent), isFalse);
      final edited = t.withValue('absent_enabled', false);
      expect(edited.enabled('absent_enabled'), isFalse);
      expect(edited.values['absent_enabled'], false);
      expect(edited.overrides(absent), isTrue);
      // Bản gốc không đổi (để rollback)
      expect(t.enabled('absent_enabled'), isTrue);
    });

    test('threshold paths per scope', () {
      expect(
        teacherThresholdPath(TeacherThresholdScope.teacher),
        '/teachers/me/alert-thresholds',
      );
      expect(
        teacherThresholdPath(TeacherThresholdScope.classScope, classId: 'c1'),
        '/teachers/me/alert-thresholds/classes/c1',
      );
      expect(
        teacherThresholdPath(
          TeacherThresholdScope.student,
          classId: 'c1',
          studentId: 's1',
        ),
        '/teachers/me/alert-thresholds/classes/c1/students/s1',
      );
    });

    test('INVALID_ALERT_THRESHOLD body exposes field/min/max', () {
      final error = _error(400, {
        'code': 'INVALID_ALERT_THRESHOLD',
        'message': 'Giá trị inactive_days phải trong khoảng 2-60.',
        'field': 'inactive_days',
        'min': 2,
        'max': 60,
      });
      expect(teacherInvalidThreshold(error), ('inactive_days', 2, 60));
      expect(teacherInvalidThreshold(_error(409, {'code': 'X_Y'})), isNull);
    });

    test('dismiss posts note and recompute sends class_id', () async {
      final api = _Api({
        'POST /teachers/me/student-alerts/a1/dismiss': (_) => {
          ..._alert('a1', 'absent_streak'),
          'status': 'dismissed',
        },
      });
      final alert = await teacherDismissAlert(api, 'a1', note: ' đã gọi ');
      expect(alert.status, 'dismissed');
      expect(api.bodies['POST /teachers/me/student-alerts/a1/dismiss'], {
        'note': 'đã gọi',
      });
      await teacherRecomputeAlerts(api, 'c1');
      expect(
        api.calls,
        contains('POST /teachers/me/student-alerts/recompute?class_id=c1'),
      );
    });
  });

  group('TeacherStudentsScreen', () {
    _Api api({DioException? recomputeError}) => _Api({
      'GET /classes/me': (_) => {
        'classes': [
          {'id': 'c1', 'name': 'K12-A', 'status': 'active'},
          {'id': 'old', 'name': 'Lớp cũ', 'status': 'archived'},
        ],
      },
      'GET /teachers/me/student-alerts': (_) => _alertsPage(),
      'GET /teachers/me/student-insights': (_) => _insightsPage(),
      'POST /teachers/me/student-alerts/recompute?class_id=c1': (_) {
        if (recomputeError != null) throw recomputeError;
        return {'class_id': 'c1', 'opened': 0, 'updated': 0, 'closed': 0};
      },
    });

    testWidgets('attention tab shows grouped rows with signal labels', (
      tester,
    ) async {
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: api())));
      await tester.pumpAndSettle();
      expect(find.text('Cần chú ý (2)'), findsOneWidget);
      expect(find.text('Mức cao'), findsOneWidget);
      expect(find.text('Mức vừa'), findsOneWidget);
      expect(find.text('Vắng liên tục'), findsOneWidget);
      expect(find.text('Bỏ bài tập'), findsOneWidget);
      expect(find.text('Điểm giảm'), findsOneWidget);
      // Lớp lưu trữ không có trong chips
      expect(find.text('Lớp cũ'), findsNothing);
    });

    testWidgets('all tab lists metrics and filters by search', (tester) async {
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: api())));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_students_tab_all')));
      await tester.pumpAndSettle();
      expect(
        find.text('K12-A · chuyên cần 63% · nộp bài 40% · TB 5,1'),
        findsOneWidget,
      );
      expect(find.text('Cao'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('teacher_students_search')),
        'linh',
      );
      await tester.pump();
      expect(find.text('Trần Hải Long'), findsNothing);
      expect(find.text('Mai Phương Linh'), findsOneWidget);
    });

    testWidgets('class chip filters requests by class_id', (tester) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: fake)));
      await tester.pumpAndSettle();
      expect(
        fake.queries['GET /teachers/me/student-alerts']!.containsKey(
          'class_id',
        ),
        isFalse,
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'K12-A'));
      await tester.pumpAndSettle();
      expect(
        fake.queries['GET /teachers/me/student-alerts']!['class_id'],
        'c1',
      );
      expect(
        fake.queries['GET /teachers/me/student-insights']!['class_id'],
        'c1',
      );
    });

    Future<void> pull(WidgetTester tester) async {
      await tester.fling(
        find.byKey(const Key('teacher_students_attention')),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
    }

    int count(_Api fake, String key) =>
        fake.calls.where((c) => c == key).length;

    testWidgets('pull without a class only reloads (no recompute)', (
      tester,
    ) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: fake)));
      await tester.pumpAndSettle();
      await pull(tester);
      expect(fake.calls.where((c) => c.contains('recompute')), isEmpty);
      expect(count(fake, 'GET /teachers/me/student-alerts'), 2);
    });

    testWidgets('pull with a class recomputes then reloads', (tester) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'K12-A'));
      await tester.pumpAndSettle();
      await pull(tester);
      final recompute = fake.calls.indexOf(
        'POST /teachers/me/student-alerts/recompute?class_id=c1',
      );
      expect(recompute, isNonNegative);
      expect(
        fake.calls.lastIndexOf('GET /teachers/me/student-alerts'),
        greaterThan(recompute),
      );
    });

    testWidgets('429 on recompute is silent and still reloads', (tester) async {
      final fake = api(
        recomputeError: _error(429, {
          'code': 'ERR_RATE_LIMITED',
          'message': 'Lớp này vừa được tính lại, vui lòng thử lại sau 1 phút.',
        }),
      );
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'K12-A'));
      await tester.pumpAndSettle();
      final before = count(fake, 'GET /teachers/me/student-alerts');
      await pull(tester);
      expect(find.byType(SnackBar), findsNothing);
      expect(count(fake, 'GET /teachers/me/student-alerts'), before + 1);
    });

    testWidgets('other recompute errors are shown', (tester) async {
      final fake = api(
        recomputeError: _error(409, {
          'code': 'CLASS_ARCHIVED',
          'message': 'Lớp đã lưu trữ, chỉ được xem.',
        }),
      );
      await tester.pumpWidget(_app(TeacherStudentsScreen(api: fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'K12-A'));
      await tester.pumpAndSettle();
      await pull(tester);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('TeacherStudentInsightScreen', () {
    _Api api({List<dynamic> parents = const [], DioException? dismissError}) =>
        _Api({
          'GET /teachers/me/student-insights/s1': (_) => {
            'student': _student,
            'classes': [
              {
                'class': _class,
                'class_status': 'active',
                'enrolled_at': '2026-09-02T00:00:00Z',
                'metrics': {
                  'attendance_rate': 62,
                  'submission_rate': 40,
                  'avg_score': 51,
                },
                'alert_level': 'high',
                'open_alerts': [
                  _alert('a1', 'absent_streak'),
                  _alert('a2', 'missed_assignments'),
                ],
              },
            ],
            'streak': {'current_streak': 3, 'last_active_date': '2026-11-26'},
            'parents': parents,
            'has_parent': parents.isNotEmpty,
          },
          'GET /teachers/me/student-insights/s1/assignments': (_) => {
            'items': [
              {
                'assignment_id': 'x',
                'title': 'Đệ quy cơ bản',
                'status': 'missed',
                'deadline': '2026-12-02T16:59:00Z',
                'submissions': 0,
                'best_score': null,
              },
            ],
            'total': 1,
          },
          'POST /teachers/me/student-alerts/a1/dismiss': (_) {
            if (dismissError != null) throw dismissError;
            return {..._alert('a1', 'absent_streak'), 'status': 'dismissed'};
          },
        });

    Widget screen(_Api fake) => _app(
      TeacherStudentInsightScreen(api: fake, studentId: 's1', classId: 'c1'),
    );

    testWidgets(
      'shows 4 stats, 5 tabs and hides parent button without parent',
      (tester) async {
        final fake = api();
        await tester.pumpWidget(screen(fake));
        await tester.pumpAndSettle();
        expect(fake.queries['GET /teachers/me/student-insights/s1'], {
          'class_id': 'c1',
        });
        for (final text in ['62%', '40%', '5,1', '3']) {
          expect(find.text(text), findsOneWidget);
        }
        for (final text in [
          'Cảnh báo',
          'Bài tập',
          'Điểm danh',
          'Điểm',
          'Đánh giá AI',
        ]) {
          expect(find.widgetWithText(Tab, text), findsOneWidget);
        }
        expect(
          find.byKey(const Key('teacher_insight_message_student')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('teacher_insight_message_parent')),
          findsNothing,
        );
      },
    );

    testWidgets('parent button shown when a parent is linked', (tester) async {
      await tester.pumpWidget(
        screen(
          api(
            parents: [
              {'id': 'p1', 'name': 'Lan', 'relationship': 'mother'},
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('teacher_insight_message_parent')),
        findsOneWidget,
      );
    });

    testWidgets('dismiss removes the alert', (tester) async {
      final fake = api();
      await tester.pumpWidget(screen(fake));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_insight_dismiss_a1')));
      await tester.pumpAndSettle();
      expect(
        fake.calls,
        contains('POST /teachers/me/student-alerts/a1/dismiss'),
      );
      expect(find.byKey(const Key('teacher_insight_alert_a1')), findsNothing);
      expect(find.byKey(const Key('teacher_insight_alert_a2')), findsOneWidget);
      expect(find.text('Đã bỏ qua cảnh báo'), findsOneWidget);
    });

    testWidgets('409 STUDENT_ALERT_NOT_OPEN hides alert with message', (
      tester,
    ) async {
      await tester.pumpWidget(
        screen(
          api(
            dismissError: _error(409, {
              'code': 'STUDENT_ALERT_NOT_OPEN',
              'message': 'Cảnh báo này đã đóng.',
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_insight_dismiss_a1')));
      await tester.pumpAndSettle();
      expect(find.text('Cảnh báo này đã đóng.'), findsOneWidget);
      expect(find.byKey(const Key('teacher_insight_alert_a1')), findsNothing);
    });

    testWidgets('assignments tab loads lazily', (tester) async {
      final fake = api();
      await tester.pumpWidget(screen(fake));
      await tester.pumpAndSettle();
      expect(
        fake.calls,
        isNot(contains('GET /teachers/me/student-insights/s1/assignments')),
      );
      await tester.tap(find.widgetWithText(Tab, 'Bài tập'));
      await tester.pumpAndSettle();
      expect(
        fake.queries['GET /teachers/me/student-insights/s1/assignments']!['class_id'],
        'c1',
      );
      expect(find.text('Đệ quy cơ bản'), findsOneWidget);
      expect(find.text('Thiếu'), findsOneWidget);
    });
  });

  group('TeacherAlertThresholdsScreen', () {
    const mine = '/teachers/me/alert-thresholds';
    const klass = '/teachers/me/alert-thresholds/classes/c1';

    _Api api({DioException? putError}) => _Api({
      'GET /classes/me': (_) => {
        'classes': [
          {'id': 'c1', 'name': 'K12-A', 'status': 'active'},
        ],
      },
      'GET $mine': (_) => _thresholds('teacher'),
      'PUT $mine': (body) {
        if (putError != null) throw putError;
        return _thresholds('teacher', values: Map.from(body as Map));
      },
      'GET $klass': (_) => _thresholds('class', values: {'inactive_days': 5}),
      'PUT $klass': (body) =>
          _thresholds('class', values: Map.from(body as Map)),
      'DELETE $klass': (_) => _thresholds('class'),
    });

    Switch switchOf(WidgetTester tester, String signal) => tester
        .widget<Switch>(find.byKey(Key('teacher_threshold_switch_$signal')));

    testWidgets('toggle PUTs the full row of the level', (tester) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherAlertThresholdsScreen(api: fake)));
      await tester.pumpAndSettle();
      expect(find.text('Từ 2 buổi'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('teacher_threshold_switch_absent_streak')),
      );
      await tester.pumpAndSettle();
      final body = fake.bodies['PUT $mine'] as Map;
      expect(body['absent_enabled'], false);
      // Ghi thay cả dòng: các trường khác gửi kèm (null = kế thừa)
      expect(body.containsKey('inactive_days'), isTrue);
      expect(body['inactive_days'], isNull);
      expect(switchOf(tester, 'absent_streak').value, isFalse);
    });

    testWidgets('INVALID_ALERT_THRESHOLD rolls back and shows range', (
      tester,
    ) async {
      final fake = api(
        putError: _error(400, {
          'code': 'INVALID_ALERT_THRESHOLD',
          'message': 'Giá trị inactive_days phải trong khoảng 2-60.',
          'field': 'inactive_days',
          'min': 2,
          'max': 60,
        }),
      );
      await tester.pumpWidget(_app(TeacherAlertThresholdsScreen(api: fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_threshold_inactive')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_threshold_field_inactive_days')),
        '10',
      );
      await tester.tap(find.byKey(const Key('teacher_threshold_save')));
      await tester.pumpAndSettle();
      expect((fake.bodies['PUT $mine'] as Map)['inactive_days'], 10);
      expect(find.text('Giá trị phải trong khoảng 2–60.'), findsOneWidget);
      // Rollback về giá trị cũ
      expect(find.text('7 ngày'), findsOneWidget);
    });

    testWidgets('sheet rejects out-of-range input without calling API', (
      tester,
    ) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherAlertThresholdsScreen(api: fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_threshold_inactive')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_threshold_field_inactive_days')),
        '99',
      );
      await tester.tap(find.byKey(const Key('teacher_threshold_save')));
      await tester.pumpAndSettle();
      expect(find.text('Giá trị phải trong khoảng 2–60.'), findsOneWidget);
      expect(fake.calls.where((c) => c.startsWith('PUT')), isEmpty);
    });

    testWidgets('class level shows source and resets with DELETE', (
      tester,
    ) async {
      final fake = api();
      await tester.pumpWidget(_app(TeacherAlertThresholdsScreen(api: fake)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_thresholds_reset')), findsNothing);
      await tester.tap(find.text('Theo lớp'));
      await tester.pumpAndSettle();
      // Chưa chọn lớp → chưa gọi ngưỡng lớp
      expect(fake.calls, isNot(contains('GET $klass')));
      await tester.tap(find.widgetWithText(ChoiceChip, 'K12-A'));
      await tester.pumpAndSettle();
      expect(find.text('5 ngày · riêng lớp này'), findsOneWidget);
      expect(find.text('Từ 2 buổi · kế thừa'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teacher_thresholds_reset')));
      await tester.pumpAndSettle();
      expect(fake.calls, contains('DELETE $klass'));
      expect(find.text('7 ngày · kế thừa'), findsOneWidget);
    });
  });
}
