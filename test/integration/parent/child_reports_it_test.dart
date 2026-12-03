// IT: Dio thật + repository + cubit + màn hình; backend giả ở tầng HTTP.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_api.dart';
import 'package:study/features/parent/data/analytics/child_focus_api.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
import 'package:study/features/parent/presentation/insights/widgets/focus_charts.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';

import '../student/support/student_it_harness.dart';

const _focusPath = '/api/parent/children/:id/focus';
const _reportPath = '/api/parent/children/:id/ai-report';

Map<String, Object?> _focus(String period) => ok({
  'period': period,
  'series': [
    for (var d = 1; d <= 7; d++)
      {
        'bucket_start': '2026-11-0$d',
        'focus_score': d == 3 ? null : 50 + d * 5,
        'study_minutes': d * 15,
      },
  ],
});

Map<String, Object?> _report(String summary) => ok({
  'summary': summary,
  'attendance': {'value': 87.5, 'text': 'Đi học đều.'},
  'attitude': {'value': null, 'text': ''},
  'focus': {'value': 72, 'text': 'Tập trung khá.'},
  'progress_vs_goal': {'value': 40, 'text': 'Chưa đạt mục tiêu.'},
  'risk_level': 'high',
  'generated_at': '2026-11-30T03:00:00Z',
  'source': 'rule_based',
});

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    final dio = fakeDio(backend);
    diContainer
      ..registerFactoryParam<ChildFocusCubit, String, dynamic>(
        (id, _) =>
            ChildFocusCubit(ChildFocusRepository(ChildFocusApi(dio)), id),
      )
      ..registerFactoryParam<ChildAiReportCubit, String, dynamic>(
        (id, _) => ChildAiReportCubit(
          ChildAiReportRepository(ChildAiReportApi(dio)),
          id,
        ),
      );
  });

  tearDown(() async => diContainer.reset());

  Widget launcher({
    required bool report,
    Locale locale = const Locale('vi'),
    ThemeMode mode = ThemeMode.light,
  }) => studentApp(
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => openParentInsights(
              context,
              initialTab: report
                  ? ParentInsightsTab.report
                  : ParentInsightsTab.time,
              childId: 'kid-1',
              childName: 'Bé An',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
    locale: locale,
    themeMode: mode,
  );

  Future<void> open(WidgetTester tester, Widget app) async {
    await tester.pumpWidget(app);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  group('ParentInsightsScreen time tab', () {
    testWidgets('should show summary, charts and switch period', (t) async {
      backend.on(
        'GET',
        _focusPath,
        (r) => (200, _focus(r.queryParameters['period'] as String)),
      );
      await open(t, launcher(report: false));

      expect(find.text('Phân tích & nhận xét'), findsOneWidget);
      // 7 mốc × 15..105 phút = 420 phút
      expect(find.text('7 giờ 0 phút'), findsOneWidget);
      expect(find.text('Thời gian học (phút)'), findsOneWidget);
      expect(find.text('Không có điểm'), findsOneWidget);
      expect(
        backend.callsTo('GET', _focusPath).single.uri.path,
        '/api/parent/children/kid-1/focus',
      );

      await t.tap(find.text('4 tuần gần nhất'));
      await t.pumpAndSettle();
      expect(
        backend.callsTo('GET', _focusPath).last.queryParameters['period'],
        'month',
      );
      expectNoRenderErrors(t);
    });

    testWidgets('should show month data after switching period', (t) async {
      backend.on(
        'GET',
        _focusPath,
        (r) => r.queryParameters['period'] == 'month'
            ? (
                200,
                ok({
                  'period': 'month',
                  'series': [
                    {
                      'bucket_start': '2026-11-02',
                      'focus_score': 64,
                      'study_minutes': 90,
                    },
                  ],
                }),
              )
            : (200, _focus('week')),
      );
      await open(t, launcher(report: false));
      expect(find.text('7 giờ 0 phút'), findsOneWidget);

      await t.tap(find.text('4 tuần gần nhất'));
      await t.pumpAndSettle();

      expect(find.text('7 giờ 0 phút'), findsNothing);
      expect(find.text('1 giờ 30 phút'), findsNWidgets(2));
      expect(find.text('64/100'), findsNWidgets(2));
    });

    testWidgets('should show no-data state when focus route is 404', (t) async {
      backend.reply('GET', _focusPath, 404, err('NOT_FOUND'));
      await open(t, launcher(report: false));

      expect(find.text('Chưa có dữ liệu'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    });

    testWidgets('should show minutes but no-score note when scores are null', (
      t,
    ) async {
      backend.reply(
        'GET',
        _focusPath,
        200,
        ok({
          'period': 'week',
          'series': [
            {
              'bucket_start': '2026-11-01',
              'focus_score': null,
              'study_minutes': 20,
            },
          ],
        }),
      );
      await open(t, launcher(report: false));

      expect(find.byType(StudyMinutesBarChart), findsOneWidget);
      expect(find.byType(FocusScoreLineChart), findsNothing);
      expect(
        find.text(
          'Chưa có phiên học đủ dài trong kỳ này để tính mức tập trung.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should show no-data state when series is empty', (t) async {
      backend.reply(
        'GET',
        _focusPath,
        200,
        ok({'period': 'week', 'series': <Object>[]}),
      );
      await open(t, launcher(report: false));

      expect(find.text('Chưa có dữ liệu'), findsOneWidget);
      expect(find.byType(StudyMinutesBarChart), findsNothing);
    });

    testWidgets('should show error then recover on retry', (t) async {
      var fail = true;
      backend.on(
        'GET',
        _focusPath,
        (_) => fail ? (500, err('INTERNAL')) : (200, _focus('week')),
      );
      await open(t, launcher(report: false));

      expect(
        find.text('Không tải được dữ liệu. Vui lòng thử lại.'),
        findsOneWidget,
      );
      fail = false;
      await t.tap(find.text('Thử lại'));
      await t.pumpAndSettle();
      expect(find.text('7 giờ 0 phút'), findsOneWidget);
    });

    testWidgets('should show not-linked message on 403', (t) async {
      backend.reply('GET', _focusPath, 403, err('ERR_CHILD_NOT_LINKED'));
      await open(t, launcher(report: false));

      expect(find.textContaining('chưa liên kết'), findsOneWidget);
    });

    for (final size in const [Size(320, 568), Size(1024, 1366)]) {
      for (final scale in const [1.0, 2.0]) {
        for (final mode in ThemeMode.values.skip(1)) {
          for (final locale in const [Locale('vi'), Locale('en')]) {
            testWidgets('should render without overflow ${size.width} x$scale '
                '${mode.name} ${locale.languageCode}', (t) async {
              setViewport(t, size, textScale: scale);
              backend.reply('GET', _focusPath, 200, _focus('week'));
              await open(
                t,
                launcher(report: false, locale: locale, mode: mode),
              );
              await t.drag(find.byType(ListView), const Offset(0, -2000));
              await t.pumpAndSettle();
              expectNoRenderErrors(t);
            });
          }
        }
      }
    }
  });

  group('ParentInsightsScreen', () {
    testWidgets('should reload report for the newly selected child', (t) async {
      backend.on(
        'GET',
        _reportPath,
        (r) => (200, _report('Báo cáo ${r.uri.pathSegments[3]}')),
      );
      final scope = ParentChildScopeCubit()
        ..childrenLoaded([
          FamilyScopeChild.sample(id: 'kid-1', name: 'An'),
          FamilyScopeChild.sample(id: 'kid-2', name: 'Bình'),
        ])
        ..childSelected('kid-1');
      addTearDown(scope.close);
      await t.pumpWidget(
        studentApp(
          BlocProvider.value(value: scope, child: const ParentInsightsScreen()),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Báo cáo kid-1'), findsOneWidget);

      scope.childSelected('kid-2');
      await t.pumpAndSettle();

      expect(find.text('Báo cáo kid-2'), findsOneWidget);
      expect(find.text('Báo cáo kid-1'), findsNothing);
    });
  });

  group('ParentInsightsScreen report tab', () {
    testWidgets('should render report as plain text with risk and time', (
      t,
    ) async {
      backend.reply(
        'GET',
        _reportPath,
        200,
        _report('<b>Con</b> học tốt.\n- Ý 1\n- Ý 2'),
      );
      await open(t, launcher(report: true));

      expect(find.text('Phân tích & nhận xét'), findsOneWidget);
      // Không render HTML: thẻ hiện nguyên văn
      expect(find.text('<b>Con</b> học tốt.'), findsOneWidget);
      expect(find.text('Ý 1'), findsOneWidget);
      expect(find.text('Nguy cơ bỏ dở: cao'), findsOneWidget);
      expect(find.text('87,5%'), findsOneWidget);
      expect(find.text('72/100'), findsOneWidget);
      expect(find.textContaining('Cập nhật'), findsOneWidget);
    });

    testWidgets('should refetch when refresh is tapped', (t) async {
      var n = 0;
      backend.on('GET', _reportPath, (_) => (200, _report('Lần ${++n}')));
      await open(t, launcher(report: true));
      expect(find.text('Lần 1'), findsOneWidget);

      await t.tap(find.byTooltip('Làm mới'));
      await t.pumpAndSettle();
      expect(find.text('Lần 2'), findsOneWidget);
    });

    testWidgets('should show unavailable state on 503 (not red error)', (
      t,
    ) async {
      backend.reply('GET', _reportPath, 503, err('UNAVAILABLE'));
      await open(t, launcher(report: true));

      expect(find.textContaining('Chưa có báo cáo nhận xét'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    });

    testWidgets('should keep old report with stale banner on refresh error', (
      t,
    ) async {
      var fail = false;
      backend.on(
        'GET',
        _reportPath,
        (_) => fail ? (500, err('INTERNAL')) : (200, _report('Cũ')),
      );
      await open(t, launcher(report: true));
      fail = true;
      await t.tap(find.byTooltip('Làm mới'));
      await t.pumpAndSettle();

      expect(find.text('Cũ'), findsOneWidget);
      expect(find.textContaining('dữ liệu trước đó'), findsOneWidget);
    });

    for (final size in const [Size(320, 568), Size(1024, 1366)]) {
      for (final scale in const [1.0, 2.0]) {
        for (final mode in ThemeMode.values.skip(1)) {
          for (final locale in const [Locale('vi'), Locale('en')]) {
            testWidgets('should render without overflow ${size.width} x$scale '
                '${mode.name} ${locale.languageCode}', (t) async {
              setViewport(t, size, textScale: scale);
              backend.reply('GET', _reportPath, 200, _report('Tóm tắt.'));
              await open(t, launcher(report: true, locale: locale, mode: mode));
              await t.drag(find.byType(ListView), const Offset(0, -2000));
              await t.pumpAndSettle();
              expectNoRenderErrors(t);
            });
          }
        }
      }
    }
  });
}
