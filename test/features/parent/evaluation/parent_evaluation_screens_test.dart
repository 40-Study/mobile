import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/presentation/evaluation/parent_child_live_sessions_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluations_screen.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';

import '../../../support/parent_sessions_fixtures.dart';
import '../../student/bloc/live/student_live_fakes.dart';

class _Repo extends Mock implements ParentChildSessionsRepository {}

const _childId = '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b';
const _evalId = '1b2c3d4e-5f60-4718-9a0b-1c2d3e4f5a6b';

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ParentSessionEvaluationsScreen', () {
    testWidgets('should show summary, risk label and open detail', (
      tester,
    ) async {
      await _pump(
        tester,
        ParentSessionEvaluationsScreen(
          childId: 'child',
          repository: FixtureParentChildSessionsRepository(),
        ),
      );

      expect(find.text('Python · Buổi 7: Điều kiện'), findsOneWidget);
      expect(find.text('Rủi ro cao'), findsWidgets);
      expect(find.text('54'), findsWidgets);

      await tester.tap(find.byKey(const Key('parent_eval_row_eval-1')));
      await tester.pumpAndSettle();

      expect(find.text('Đánh giá buổi'), findsOneWidget);
      expect(find.text('Rời buổi sớm, ít tương tác'), findsOneWidget);
    });

    testWidgets('should show empty state when child has no review', (
      tester,
    ) async {
      final repo = _Repo();
      when(() => repo.listEvaluations('child')).thenAnswer(
        (_) async => const Result.success(
          ParentEvalPage(
            items: [],
            summary: ParentEvalSummary(),
            total: 0,
            page: 1,
            pageSize: 20,
          ),
        ),
      );

      await _pump(
        tester,
        ParentSessionEvaluationsScreen(childId: 'child', repository: repo),
      );

      expect(find.byKey(const Key('parent_eval_empty')), findsOneWidget);
    });
  });

  group('ParentSessionEvaluationDetailScreen', () {
    testWidgets('should save note when field loses focus', (tester) async {
      final repo = _Repo();
      final detail = ParentSessionEvaluationDetail(
        evaluation: fixtureEvaluation,
      );
      when(
        () => repo.getEvaluation('child', 'eval-1'),
      ).thenAnswer((_) async => Result.success(detail));
      when(
        () => repo.saveNote('child', 'eval-1', 'Cố lên con'),
      ).thenAnswer((_) async => Result.success(detail));

      await _pump(
        tester,
        ParentSessionEvaluationDetailScreen(
          childId: 'child',
          evaluationId: 'eval-1',
          repository: repo,
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('parent_eval_note')),
        200,
      );
      await tester.enterText(
        find.byKey(const Key('parent_eval_note')),
        'Cố lên con',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      verify(() => repo.saveNote('child', 'eval-1', 'Cố lên con')).called(1);
    });

    testWidgets('should disable regenerate after rate limit', (tester) async {
      final repo = _Repo();
      when(() => repo.getEvaluation('child', 'eval-1')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: fixtureEvaluation),
        ),
      );
      when(() => repo.regenerate('child', 'eval-1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'RATE_LIMITED', statusCode: 429),
        ),
      );

      await _pump(
        tester,
        ParentSessionEvaluationDetailScreen(
          childId: 'child',
          evaluationId: 'eval-1',
          repository: repo,
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('parent_eval_regenerate')),
        200,
      );
      await tester.tap(find.byKey(const Key('parent_eval_regenerate')));
      await tester.pumpAndSettle();

      expect(find.text('Thử lại sau ít phút'), findsOneWidget);
    });
  });

  group('ParentChildLiveSessionsScreen', () {
    testWidgets('should group sessions by status', (tester) async {
      await _pump(
        tester,
        ParentChildLiveSessionsScreen(
          childId: 'child',
          repository: FixtureParentChildSessionsRepository(),
          recordingsRepository: FakeStudentLiveRepository(),
          clock: () => DateTime(2026, 12, 3, 9),
        ),
      );

      expect(find.text('Đang diễn ra'), findsOneWidget);
      expect(find.text('Python · Buổi 9'), findsOneWidget);
      expect(find.text('IELTS · Speaking'), findsOneWidget);
      // Buổi đã kết thúc → màn chi tiết buổi; phiếu live-1 mở từ mục Đánh giá
      await tester.scrollUntilVisible(find.text('Python · Buổi 7'), 200);
      await tester.tap(find.text('Python · Buổi 7'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('parent_recording_eval_row')));
      await tester.pumpAndSettle();
      expect(find.text('Đánh giá buổi'), findsOneWidget);
    });
  });

  group('resolveNotificationDestination (child_session_evaluated)', () {
    NotificationModel n({String? refId}) => NotificationModel(
      id: 'n1',
      title: 't',
      type: NotificationType.childSessionEvaluated,
      createdAt: DateTime(2026, 12, 3),
      referenceType: 'session_evaluation',
      referenceId: refId,
      data: const NotificationData(childId: _childId),
    );

    test('should open evaluation detail when ref id is present', () {
      expect(
        resolveNotificationDestination(n(refId: _evalId), role: 'PARENT'),
        const NotificationParentEvaluationDestination(_childId, _evalId),
      );
    });

    test('should fall back to progress without evaluation id', () {
      expect(
        resolveNotificationDestination(n(), role: 'PARENT'),
        const NotificationParentProgressDestination(_childId),
      );
    });
  });
}
