import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../home/t2_fixture.dart';
import '../support/student_it_harness.dart';

void main() {
  group('StudentAssignmentsScreen', () {
    late T2Fixture fixture;
    late StudentAssignmentsCubit cubit;
    setUp(() async {
      fixture = T2Fixture();
      await fixture.init();
      cubit = StudentAssignmentsCubit(fixture.repository);
    });
    tearDown(() => cubit.close());

    Future<void> mount(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(
        studentApp(
          BlocProvider.value(
            value: cubit,
            child: const StudentAssignmentsScreen(),
          ),
          locale: locale,
          themeMode: mode,
        ),
      );
    }

    for (final count in [0, 1, 100, 101, 1001]) {
      testWidgets(
        'should render HTTP assignments count $count and exact paging',
        (tester) async {
          fixture.assignments(count);
          await mount(tester);
          await tester.runAsync(cubit.load);
          await tester.pumpAndSettle();
          final calls = fixture.backend.callsTo('GET', '/api/me/assignments');
          final pages = count == 0 ? 1 : (count / 100).ceil();
          expect(calls, hasLength(pages));
          expect(
            calls.map((r) => r.queryParameters['page']),
            List.generate(pages, (i) => i + 1),
          );
          expect(
            calls.every((r) => r.queryParameters['page_size'] == 100),
            isTrue,
          );
          expect(cubit.state.items, hasLength(count));
          final l10n = lookupAppLocalizations(const Locale('vi'));
          expect(
            find.text(
              l10n.studentAssignmentsTabLabel(
                l10n.studentAssignmentStatusTodo,
                count,
              ),
            ),
            findsOneWidget,
          );
          if (count == 0) {
            expect(find.text(l10n.studentAssignmentsEmptyTab), findsWidgets);
          } else {
            expect(find.text('Bài 0000'), findsOneWidget);
          }
          expectNoRenderErrors(tester);
        },
      );
    }
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets('should recover assignments HTTP $status through retry', (
        tester,
      ) async {
        fixture.backend.reply(
          'GET',
          '/api/me/assignments',
          status,
          err('T2_ERROR', 'private-server-detail'),
        );
        await mount(tester);
        await tester.runAsync(cubit.load);
        await tester.pumpAndSettle();
        expect(cubit.state.status, StudentAssignmentsStatus.failure);
        expect(find.textContaining('private-server-detail'), findsNothing);
        expect(find.byKey(const Key('assignments_retry')), findsOneWidget);
        fixture.assignments(1);
        // Chờ request thật trong runAsync xong để spinner dừng trước pumpAndSettle
        await tester.runAsync(() async {
          final done = cubit.stream.firstWhere(
            (s) => s.status != StudentAssignmentsStatus.loading,
          );
          await tester.tap(find.byKey(const Key('assignments_retry')));
          await done;
        });
        await tester.pumpAndSettle();
        expect(find.text('Bài 0000'), findsOneWidget);
        expect(
          fixture.backend.callsTo('GET', '/api/me/assignments'),
          hasLength(2),
        );
        expectNoRenderErrors(tester);
      });
    }
    testWidgets('should retain HTTP assignments on failed pull refresh', (
      tester,
    ) async {
      fixture.assignments(1);
      await mount(tester);
      await tester.runAsync(cubit.load);
      await tester.pumpAndSettle();
      fixture.backend.failNetwork('GET', '/api/me/assignments');
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator).first,
      );
      await tester.runAsync(refresh.onRefresh);
      await tester.pumpAndSettle();
      expect(find.text('Bài 0000'), findsOneWidget);
      expect(find.byKey(const Key('assignments_refresh_error')), findsWidgets);
      expect(
        fixture.backend.callsTo('GET', '/api/me/assignments'),
        hasLength(2),
      );
    });
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          testWidgets('should fit assignments ${viewport.key} scale $scale '
              '${locale.languageCode} dark', (tester) async {
            setViewport(tester, viewport.value, textScale: scale);
            fixture.assignments(1);
            await mount(tester, locale: locale, mode: ThemeMode.dark);
            await tester.runAsync(cubit.load);
            await tester.pumpAndSettle();
            expect(
              find.text(lookupAppLocalizations(locale).studentAssignmentsTitle),
              findsOneWidget,
            );
            expect(find.text('Bài 0000'), findsOneWidget);
            expect(
              fixture.backend.callsTo('GET', '/api/me/assignments'),
              hasLength(1),
            );
            expectNoRenderErrors(tester);
          });
        }
      }
    }
  });
}
