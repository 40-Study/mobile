import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements StudentRepository {}

class _Auth extends Mock implements AuthBloc {}

class _Content extends Mock implements ContentSearchRepository {}

const _course = SearchCourseRef(id: 'c1', title: 'Python cơ bản');

LessonSearchHit _lesson(String id) =>
    LessonSearchHit(lessonId: id, title: 'Bài $id', course: _course);

void main() {
  group('SearchScreen', () {
    late _Repo repo;
    late _Auth auth;
    late _Content content;
    late StreamController<AuthState> sessions;
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = _Repo();
      auth = _Auth();
      sessions = StreamController<AuthState>.broadcast(sync: true);
      when(
        () => auth.state,
      ).thenReturn(const AuthAuthenticated(user: UserModel(id: 'widget-user')));
      when(() => auth.stream).thenAnswer((_) => sessions.stream);
      content = _Content();
      GetIt.instance
        ..registerSingleton<StudentRepository>(repo)
        ..registerSingleton<ContentSearchRepository>(content);
      when(
        () => content.searchLessons(any(), page: any(named: 'page')),
      ).thenAnswer(
        (_) async => const ApiResult.success(
          SearchHitPage<LessonSearchHit>(
            items: [],
            total: 0,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      when(
        () => content.searchQuizzes(any(), page: any(named: 'page')),
      ).thenAnswer(
        (_) async => const ApiResult.success(
          SearchHitPage<QuizSearchHit>(
            items: [],
            total: 0,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      when(
        () => repo.getAllCourses(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => repo.getActiveEnrollments(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => repo.searchCourses(any()),
      ).thenAnswer((_) async => const ApiResult.success([]));
    });
    tearDown(() async {
      await GetIt.instance.reset();
      await sessions.close();
    });
    Future<AppLocalizations> pump(WidgetTester tester, String language) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const SearchScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.byType(SearchScreen)))!;
    }

    for (final language in ['vi', 'en']) {
      testWidgets(
        'should show honest empty recommendations and search in $language',
        (tester) async {
          final l10n = await pump(tester, language);
          expect(find.text('Flutter'), findsNothing);
          expect(find.text('React Native'), findsNothing);
          expect(
            find.text(l10n.studentSearchNoRecommendations),
            findsOneWidget,
          );
          expect(find.text(l10n.studentSearchRecent), findsNothing);
          await tester.enterText(find.byType(TextField), 'nothing');
          // Chờ hết debounce 350ms trước khi bloc gọi API
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentSearchNoResults), findsOneWidget);
          expect(
            find.text(l10n.studentSearchEmptyQuery('nothing')),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
      testWidgets(
        'should show failure and retry recommendations in $language',
        (tester) async {
          when(() => repo.getAllCourses()).thenAnswer(
            (_) async => const ApiResult.failure(UnauthorizedFailure()),
          );
          final l10n = await pump(tester, language);
          expect(find.text(l10n.studentSessionExpired), findsOneWidget);
          expect(find.text(l10n.studentSearchNoRecommendations), findsNothing);
          when(
            () => repo.getAllCourses(),
          ).thenAnswer((_) async => const ApiResult.success([]));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(
            find.text(l10n.studentSearchNoRecommendations),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
      testWidgets(
        'should retry failed query and clear stored history in $language',
        (tester) async {
          final l10n = await pump(tester, language);
          when(
            () => repo.searchCourses('retry'),
          ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
          await tester.enterText(find.byType(TextField), 'retry');
          // Enter = chốt từ khoá → tìm ngay và lưu lịch sử
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          expect(find.text(l10n.errorNetworkError), findsOneWidget);
          when(
            () => repo.searchCourses('retry'),
          ).thenAnswer((_) async => const ApiResult.success([]));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentSearchNoResults), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();
          expect(find.text('retry'), findsOneWidget);
          await tester.tap(find.text(l10n.studentSearchClearAll));
          await tester.pumpAndSettle();
          expect(find.text('retry'), findsNothing);
          expect(
            (await SearchHistoryStorage().load('widget-user')).valueOrNull,
            isEmpty,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
    }

    testWidgets('should show lesson tab with total and load more', (
      tester,
    ) async {
      when(() => content.searchLessons('py', page: 1)).thenAnswer(
        (_) async => ApiResult.success(
          SearchHitPage(
            items: [_lesson('l1'), _lesson('l2')],
            total: 3,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      when(() => content.searchLessons('py', page: 2)).thenAnswer(
        (_) async => ApiResult.success(
          SearchHitPage(
            items: [_lesson('l3')],
            total: 3,
            page: 2,
            pageSize: 20,
          ),
        ),
      );
      final l10n = await pump(tester, 'vi');
      await tester.enterText(find.byType(TextField), 'py');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Tab Tất cả hiện bài học cạnh khoá học, đếm theo total server
      expect(find.text('Bài l1'), findsOneWidget);
      expect(find.text(l10n.studentSearchResultCount(3)), findsOneWidget);
      // Lối "Xem tất cả" chuyển sang tab Bài học
      await tester.tap(find.byKey(const ValueKey('search-see-all-lesson')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentSearchResultCount(3)), findsOneWidget);
      expect(find.text('Bài l3'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('search-load-more')));
      await tester.pumpAndSettle();
      expect(find.text('Bài l3'), findsOneWidget);
      expect(find.byKey(const ValueKey('search-load-more')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should show empty quiz tab and cap keyword length', (
      tester,
    ) async {
      when(() => content.searchLessons('py', page: 1)).thenAnswer(
        (_) async => ApiResult.success(
          SearchHitPage(
            items: [_lesson('l1')],
            total: 1,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      final l10n = await pump(tester, 'vi');
      await tester.enterText(find.byType(TextField), 'py');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('search-filter-quiz')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentSearchNoResults), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'a' * 150);
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, searchKeywordMaxLength);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should label quiz results by where they open', (tester) async {
      when(() => content.searchQuizzes('qz', page: 1)).thenAnswer(
        (_) async => const ApiResult.success(
          SearchHitPage(
            items: [
              QuizSearchHit(
                quizId: 'q1',
                title: 'Quiz A',
                course: _course,
                lessonId: 'l1',
              ),
              QuizSearchHit(quizId: 'q2', title: 'Quiz B', course: _course),
            ],
            total: 2,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      final l10n = await pump(tester, 'vi');
      await tester.enterText(find.byType(TextField), 'qz');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(
        find.text(l10n.studentSearchQuizInLesson('Python cơ bản')),
        findsOneWidget,
      );
      expect(
        find.text(l10n.studentSearchInCourse('Python cơ bản')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('search-see-all-quiz')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should map ERR_VALIDATION to keyword message', (tester) async {
      const invalid = ApiResult<SearchHitPage<LessonSearchHit>>.failure(
        ServerFailure(statusCode: 400, code: 'ERR_VALIDATION'),
      );
      when(
        () => repo.searchCourses('bad'),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => content.searchLessons('bad', page: 1),
      ).thenAnswer((_) async => invalid);
      final l10n = await pump(tester, 'vi');
      await tester.enterText(find.byType(TextField), 'bad');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentSearchKeywordInvalid), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
