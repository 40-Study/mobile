// IT đánh giá khoá: CourseApiClient thật → CourseRepositoryImpl →
// CourseReviewsCubit → CourseReviewsTab.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_reviews_tab.dart';

import '../course_detail/t3_fixtures.dart';
import '../support/student_it_harness.dart';

const _cid = 'course-r';

CourseDetailSuccess _detail({bool enrolled = true}) => CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: enrolled ? 'e-1' : '',
    courseId: _cid,
    status: enrolled ? 'active' : 'preview',
    course: const CourseModel(id: _cid, title: 'Khoá review'),
  ),
);

void main() {
  group('CourseReviewsTab', () {
    late FakeBackend backend;
    late T3Wiring wiring;

    setUp(() async {
      backend = FakeBackend();
      wiring = T3Wiring(fakeDio(backend), prefs: await freshPrefs());
    });

    void page(List<Map<String, Object?>> items, {int? total, num avg = 4.5}) =>
        backend.reply(
          'GET',
          '/api/courses/:id/reviews',
          200,
          ok(reviewPage(items, total: total, average: avg)),
        );

    Future<CourseReviewsCubit> pump(
      WidgetTester tester, {
      AuthState? auth,
      bool enrolled = true,
      Locale locale = const Locale('vi'),
      ThemeMode themeMode = ThemeMode.light,
    }) async {
      final session = auth ?? authAs('STUDENT');
      final cubit = CourseReviewsCubit(
        wiring.courseRepo,
        courseId: _cid,
        viewerId: session is AuthAuthenticated ? session.user.id : null,
      );
      unawaited(cubit.load());
      addTearDown(cubit.close);
      await tester.pumpWidget(
        studentApp(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc(session)),
              BlocProvider.value(value: cubit),
            ],
            child: Scaffold(
              body: CourseReviewsTab(state: _detail(enrolled: enrolled)),
            ),
          ),
          locale: locale,
          themeMode: themeMode,
        ),
      );
      await tester.pumpAndSettle();
      return cubit;
    }

    testWidgets('should GET page 1 without user_id and show average/total', (
      tester,
    ) async {
      page([reviewJson('r1', userName: 'Minh', comment: 'Rất hay')], avg: 4.2);
      await pump(tester);

      final call = backend.callsTo('GET', '/api/courses/:id/reviews').single;
      expect(call.uri.path, '/api/courses/$_cid/reviews');
      expect(call.queryParameters, {'page': 1, 'page_size': 10});
      expect(find.text('4.2'), findsOneWidget);
      expect(find.text(vi.studentReviewCount(1)), findsOneWidget);
      expect(find.text('Rất hay'), findsOneWidget);
    });

    testWidgets('should omit user_id and hide composer for guests', (
      tester,
    ) async {
      page([reviewJson('r1')]);
      await pump(tester, auth: AuthUnauthenticated());
      expect(
        backend
            .callsTo('GET', '/api/courses/:id/reviews')
            .single
            .queryParameters
            .containsKey('user_id'),
        isFalse,
      );
      expect(find.byKey(const Key('course_review_submit')), findsNothing);
      final helpful = tester.widget<TextButton>(
        find.byKey(const Key('course_review_helpful_r1')),
      );
      expect(helpful.onPressed, isNull);
    });

    testWidgets('should hide composer for parent', (tester) async {
      page([]);
      await pump(tester, auth: authAs('PARENT'));
      expect(find.byKey(const Key('course_review_submit')), findsNothing);
      expect(find.text(vi.studentReviewEnrollToWrite), findsNothing);
    });

    testWidgets('should show empty state and enroll hint when not enrolled', (
      tester,
    ) async {
      page([]);
      await pump(tester, enrolled: false);
      expect(find.text(vi.studentReviewEmpty), findsOneWidget);
      expect(find.text(vi.studentReviewEnrollToWrite), findsOneWidget);
      expect(find.byKey(const Key('course_review_submit')), findsNothing);
    });

    testWidgets('should load more pages and stop when all loaded', (
      tester,
    ) async {
      backend.on('GET', '/api/courses/:id/reviews', (r) {
        final p = r.queryParameters['page'] as int;
        final items = [
          for (var i = 0; i < (p == 3 ? 5 : 10); i++)
            reviewJson('p$p-$i', comment: 'Trang $p #$i'),
        ];
        return (200, ok(reviewPage(items, total: 25, page: p)));
      });
      final cubit = await pump(tester);
      for (var i = 0; i < 2; i++) {
        await tester.scrollUntilVisible(
          find.byKey(const Key('course_reviews_load_more')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('course_reviews_load_more')));
        await tester.pumpAndSettle();
      }
      expect(
        backend
            .callsTo('GET', '/api/courses/:id/reviews')
            .map((r) => r.queryParameters['page']),
        [1, 2, 3],
      );
      expect(cubit.state.reviews, hasLength(25));
      expect(find.byKey(const Key('course_reviews_load_more')), findsNothing);
    });

    testWidgets('should keep list and show error when load more fails', (
      tester,
    ) async {
      backend.on('GET', '/api/courses/:id/reviews', (r) {
        if (r.queryParameters['page'] == 2) return (500, err('X'));
        return (200, ok(reviewPage([reviewJson('a')], total: 2)));
      });
      await pump(tester);
      await tester.tap(find.byKey(const Key('course_reviews_load_more')));
      await tester.pumpAndSettle();
      expect(find.text('Hay'), findsOneWidget);
      expect(find.text(vi.studentReviewActionFailed), findsOneWidget);
    });

    testWidgets('should POST rating+comment, pin own review, then refresh', (
      tester,
    ) async {
      page([reviewJson('r1')]);
      backend.reply(
        'POST',
        '/api/courses/:id/reviews',
        201,
        ok(
          reviewJson(
            'mine',
            userId: studentId,
            userName: 'Tôi',
            rating: 4,
            comment: 'Khoá tốt 👍',
          ),
        ),
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('course_review_star_4')));
      await tester.enterText(
        find.byKey(const Key('course_review_comment')),
        '  Khoá tốt 👍  ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('course_review_submit')));
      await tester.pumpAndSettle();

      final post = backend.callsTo('POST', '/api/courses/:id/reviews').single;
      expect(post.data, {'rating': 4, 'comment': 'Khoá tốt 👍'});
      expect(find.text(vi.studentReviewCreated), findsOneWidget);
      expect(find.textContaining(vi.studentReviewYourReview), findsOneWidget);
      // Refresh ngầm lấy lại average/total
      expect(backend.callsTo('GET', '/api/courses/:id/reviews'), hasLength(2));
    });

    testWidgets('should omit comment when blank and block rating 0', (
      tester,
    ) async {
      page([]);
      backend.reply(
        'POST',
        '/api/courses/:id/reviews',
        201,
        ok(reviewJson('mine', userId: studentId, rating: 5, comment: null)),
      );
      await pump(tester);
      final submit = find.byKey(const Key('course_review_submit'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(find.text(vi.studentReviewRatingRequired), findsOneWidget);

      await tester.tap(find.byKey(const Key('course_review_star_5')));
      await tester.pump();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/courses/:id/reviews').single.data, {
        'rating': 5,
      });
    });

    for (final (status, code, message) in [
      (403, 'NOT_ENROLLED', () => vi.studentReviewNeedEnrollment),
      (403, 'OWN_COURSE', () => vi.studentReviewOwnCourse),
      (409, 'ALREADY_REVIEWED', () => vi.studentReviewAlreadyReviewed),
      (401, 'UNAUTHORIZED', () => vi.studentSessionExpired),
      (422, 'VALIDATION', () => vi.studentReviewActionFailed),
    ]) {
      testWidgets('should keep draft and show message on create $status', (
        tester,
      ) async {
        page([]);
        backend.reply('POST', '/api/courses/:id/reviews', status, err(code));
        await pump(tester);
        await tester.tap(find.byKey(const Key('course_review_star_3')));
        await tester.enterText(
          find.byKey(const Key('course_review_comment')),
          'Nháp',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('course_review_submit')));
        await tester.pumpAndSettle();

        expect(find.text(message()), findsOneWidget);
        expect(find.text('Nháp'), findsOneWidget);
        // 409 tải lại để khớp server
        expect(
          backend.callsTo('GET', '/api/courses/:id/reviews'),
          hasLength(status == 409 ? 2 : 1),
        );
      });
    }

    testWidgets('should PUT own review and DELETE after confirm', (
      tester,
    ) async {
      page([reviewJson('mine', userId: studentId, rating: 2, comment: 'Cũ')]);
      backend
        ..reply(
          'PUT',
          '/api/reviews/:id',
          200,
          ok(reviewJson('mine', userId: studentId, rating: 5, comment: 'Mới')),
        )
        ..reply('DELETE', '/api/reviews/:id', 200, ok(null));
      await pump(tester);

      await tester.tap(find.byKey(const Key('course_review_edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('course_review_star_5')));
      await tester.enterText(
        find.byKey(const Key('course_review_comment')),
        'Mới',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('course_review_submit')));
      await tester.pumpAndSettle();

      final put = backend.callsTo('PUT', '/api/reviews/:id').single;
      expect(put.uri.path, '/api/reviews/mine');
      expect(put.data, {'rating': 5, 'comment': 'Mới'});
      expect(find.text(vi.studentReviewUpdated), findsOneWidget);

      page([]);
      await tester.tap(find.byKey(const Key('course_review_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('course_review_delete_confirm')));
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/reviews/:id'), hasLength(1));
      expect(find.text(vi.studentReviewDeleted), findsOneWidget);
      expect(find.text('Mới'), findsNothing);
    });

    testWidgets('should not DELETE when delete dialog is cancelled', (
      tester,
    ) async {
      page([reviewJson('mine', userId: studentId)]);
      await pump(tester);
      await tester.tap(find.byKey(const Key('course_review_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(vi.cancel));
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/reviews/:id'), isEmpty);
    });

    testWidgets('should toggle helpful with POST then DELETE reaction', (
      tester,
    ) async {
      page([reviewJson('r1', helpful: 2)]);
      backend
        ..reply('POST', '/api/reviews/:id/reaction', 200, ok(null))
        ..reply('DELETE', '/api/reviews/:id/reaction', 200, ok(null));
      await pump(tester);

      final button = find.byKey(const Key('course_review_helpful_r1'));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/reviews/:id/reaction').single.data, {
        'reaction_type': 'helpful',
      });
      expect(find.text(vi.studentReviewHelpful(3)), findsOneWidget);

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('DELETE', '/api/reviews/:id/reaction'),
        hasLength(1),
      );
      expect(find.text(vi.studentReviewHelpful(2)), findsOneWidget);
    });

    testWidgets('should keep helpful count when reaction fails', (
      tester,
    ) async {
      page([reviewJson('r1', helpful: 2)]);
      backend.failNetwork('POST', '/api/reviews/:id/reaction');
      await pump(tester);
      await tester.tap(find.byKey(const Key('course_review_helpful_r1')));
      await tester.pumpAndSettle();
      expect(find.text(vi.studentReviewHelpful(2)), findsOneWidget);
    });

    for (final (label, setup, message) in [
      (
        '500',
        (FakeBackend b) =>
            b.reply('GET', '/api/courses/:id/reviews', 500, err('X')),
        () => vi.studentReviewLoadFailed,
      ),
      (
        'network',
        (FakeBackend b) => b.failNetwork('GET', '/api/courses/:id/reviews'),
        () => vi.errorNetworkError,
      ),
      (
        'malformed',
        (FakeBackend b) => b.reply(
          'GET',
          '/api/courses/:id/reviews',
          200,
          ok(
            reviewPage([
              {'id': 'x', 'rating': 'năm sao'},
            ]),
          ),
        ),
        () => vi.studentReviewLoadFailed,
      ),
    ]) {
      testWidgets('should show load error and retry ($label)', (tester) async {
        setup(backend);
        await pump(tester);
        expect(find.text(message()), findsOneWidget);
        expect(find.byKey(const Key('course_reviews_retry')), findsOneWidget);

        page([reviewJson('r1', comment: 'Đã tải')]);
        await tester.tap(find.byKey(const Key('course_reviews_retry')));
        await tester.pumpAndSettle();
        expect(find.text('Đã tải'), findsOneWidget);
      });
    }

    testWidgets('should render anonymous name, long/HTML comment, English', (
      tester,
    ) async {
      page([
        reviewJson('r1', userName: '   ', comment: '<script>x</script>'),
        reviewJson('r2', comment: 'Dài ${'chữ có dấu 😀 ' * 150}'),
      ]);
      await pump(tester, locale: const Locale('en'));
      expect(find.text(en.studentReviewAnonymous), findsOneWidget);
      expect(find.text('<script>x</script>'), findsOneWidget);
      expect(find.text(en.studentReviewWriteTitle), findsOneWidget);
      expect(find.text(vi.studentReviewWriteTitle), findsNothing);
    });

    testWidgets('should render at all viewports, scales and dark mode', (
      tester,
    ) async {
      page([
        for (var i = 0; i < 10; i++)
          reviewJson(
            'r$i',
            userName: 'Người dùng tên rất dài ${'A' * 80}',
            comment: 'Bình luận ${'x' * 300}',
            helpful: 999999,
          ),
      ], total: 100000);
      expect(
        await layoutIssues(tester, (mode) => pump(tester, themeMode: mode)),
        isEmpty,
      );
    });
  });
}
