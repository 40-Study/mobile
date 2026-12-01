import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

class _Content extends Mock implements ContentSearchRepository {}

const _c1 = SearchCourseRef(id: 'c1', title: 'Python');
const _c2 = SearchCourseRef(id: 'c2', title: 'Java');

SearchHitPage<T> _page<T>(List<T> items, {int? total, int page = 1}) =>
    SearchHitPage<T>(
      items: items,
      total: total ?? items.length,
      page: page,
      pageSize: 20,
    );

LessonSearchHit _lesson(
  String id, {
  SearchCourseRef course = _c1,
  bool preview = false,
}) => LessonSearchHit(
  lessonId: id,
  title: 'Bài $id',
  course: course,
  isPreview: preview,
  sectionTitle: 'Chương 1',
);

Future<SearchState> _settle(SearchBloc bloc, bool Function(SearchState) done) =>
    bloc.stream.firstWhere(done).timeout(const Duration(seconds: 2));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SearchBloc content search', () {
    late _Repo repo;
    late _Content content;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = _Repo();
      content = _Content();
      when(() => repo.getActiveEnrollments()).thenAnswer(
        (_) async => const ApiResult.success([
          EnrollmentModel(id: 'e1', courseId: 'c2'),
        ]),
      );
      when(
        () => repo.searchCourses(any()),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => content.searchLessons(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => ApiResult.success(_page<LessonSearchHit>([])));
      when(
        () => content.searchQuizzes(any(), page: any(named: 'page')),
      ).thenAnswer((_) async => ApiResult.success(_page<QuizSearchHit>([])));
    });

    SearchBloc build({String? userId = 'u1'}) => SearchBloc(
      repo,
      historyStorage: SearchHistoryStorage(),
      userId: userId,
      contentSearch: content,
    );

    test(
      'should merge courses, lessons, quizzes and decide lesson access',
      () async {
        when(() => repo.searchCourses('py')).thenAnswer(
          (_) async =>
              const ApiResult.success([CourseModel(id: 'c9', title: 'Khoá')]),
        );
        when(() => content.searchLessons('py', page: 1)).thenAnswer(
          (_) async => ApiResult.success(
            _page([
              _lesson('l1', preview: true),
              _lesson('l2'),
              _lesson('l3', course: _c2),
            ], total: 30),
          ),
        );
        when(() => content.searchQuizzes('py', page: 1)).thenAnswer(
          (_) async => ApiResult.success(
            _page(const [
              QuizSearchHit(
                quizId: 'q1',
                title: 'Q',
                course: _c2,
                lessonId: 'l3',
              ),
              QuizSearchHit(
                quizId: 'q2',
                title: 'Q',
                course: _c1,
                lessonId: 'l1',
              ),
              QuizSearchHit(quizId: 'q3', title: 'Q', course: _c2),
            ]),
          ),
        );
        final bloc = build();
        addTearDown(bloc.close);

        bloc.add(const SearchQueryChanged('py'));
        final state =
            await _settle(bloc, (s) => s is SearchSuccess) as SearchSuccess;

        expect(state.results.single.id, 'c9');
        expect(state.lessons.total, 30);
        expect(state.lessons.hasMore, isTrue);
        // Preview hoặc đã ghi danh (c2) → mở bài; còn lại → chi tiết khoá
        expect(state.lessons.items.map((r) => r.canOpenLesson), [
          true,
          false,
          true,
        ]);
        expect(state.lessons.items.first.subtitle, 'Python · Chương 1');
        expect(state.lessons.items.first.courseId, 'c1');
        // Quiz: chỉ mở bài khi có lesson_id và đã ghi danh
        expect(state.quizzes.items.map((r) => r.canOpenLesson), [
          true,
          false,
          false,
        ]);
        expect(state.filteredResults, hasLength(7));
        // Tab Tất cả đếm theo total server, khớp tab con
        expect(state.resultCount, 1 + 30 + 3);
        bloc.add(const SearchFilterChanged(SearchFilter.lesson));
        final lessonTab =
            await _settle(
                  bloc,
                  (s) => s is SearchSuccess && s.filter == SearchFilter.lesson,
                )
                as SearchSuccess;
        expect(lessonTab.filteredResults, hasLength(3));
        expect(lessonTab.resultCount, 30);
      },
    );

    test(
      'should treat guest as not enrolled without loading enrollments',
      () async {
        when(() => content.searchLessons('py', page: 1)).thenAnswer(
          (_) async => ApiResult.success(_page([_lesson('l3', course: _c2)])),
        );
        final bloc = build(userId: null);
        addTearDown(bloc.close);

        bloc.add(const SearchQueryChanged('py'));
        final state =
            await _settle(bloc, (s) => s is SearchSuccess) as SearchSuccess;

        expect(state.lessons.items.single.canOpenLesson, isFalse);
        verifyNever(() => repo.getActiveEnrollments());
      },
    );

    test('should keep other results when lesson search fails', () async {
      when(
        () => content.searchLessons('py', page: 1),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      when(() => content.searchQuizzes('py', page: 1)).thenAnswer(
        (_) async => ApiResult.success(
          _page(const [QuizSearchHit(quizId: 'q1', title: 'Q', course: _c1)]),
        ),
      );
      final bloc = build();
      addTearDown(bloc.close);

      bloc.add(const SearchQueryChanged('py'));
      final state =
          await _settle(bloc, (s) => s is SearchSuccess) as SearchSuccess;

      expect(state.lessons.failure, const NetworkFailure());
      expect(state.hasPartialFailure, isTrue);
      expect(state.quizzes.items, hasLength(1));

      // Retry chỉ tải lại tab bài học
      when(
        () => content.searchLessons('py', page: 1),
      ).thenAnswer((_) async => ApiResult.success(_page([_lesson('l1')])));
      bloc.add(const SearchSectionRetried(SearchFilter.lesson));
      final retried =
          await _settle(
                bloc,
                (s) =>
                    s is SearchSuccess &&
                    s.lessons.items.isNotEmpty &&
                    !s.lessons.isLoadingMore,
              )
              as SearchSuccess;
      expect(retried.lessons.failure, isNull);
      expect(retried.lessons.page, 1);
      verify(() => content.searchQuizzes('py', page: 1)).called(1);
    });

    test('should emit failure when every source fails or is empty', () async {
      when(
        () => repo.searchCourses('py'),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      when(
        () => content.searchLessons('py', page: 1),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      final bloc = build();
      addTearDown(bloc.close);

      bloc.add(const SearchQueryChanged('py'));
      final state = await _settle(bloc, (s) => s is SearchFailure);

      expect(
        state,
        const SearchFailure(failure: NetworkFailure(), query: 'py'),
      );
    });

    test('should emit empty when nothing matches anywhere', () async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const SearchQueryChanged('zzz'));
      expect(
        await _settle(bloc, (s) => s is SearchEmpty),
        const SearchEmpty(query: 'zzz'),
      );
    });

    test('should load next page once and dedupe', () async {
      when(() => content.searchLessons('py', page: 1)).thenAnswer(
        (_) async =>
            ApiResult.success(_page([_lesson('l1'), _lesson('l2')], total: 3)),
      );
      final pending = Completer<ApiResult<SearchHitPage<LessonSearchHit>>>();
      when(
        () => content.searchLessons('py', page: 2),
      ).thenAnswer((_) => pending.future);
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const SearchQueryChanged('py'));
      await _settle(bloc, (s) => s is SearchSuccess);

      bloc
        ..add(const SearchMoreRequested(SearchFilter.lesson))
        ..add(const SearchMoreRequested(SearchFilter.lesson));
      await _settle(bloc, (s) => s is SearchSuccess && s.lessons.isLoadingMore);
      pending.complete(
        ApiResult.success(
          _page([_lesson('l2'), _lesson('l3')], total: 3, page: 2),
        ),
      );
      final state =
          await _settle(
                bloc,
                (s) => s is SearchSuccess && !s.lessons.isLoadingMore,
              )
              as SearchSuccess;

      expect(state.lessons.items.map((r) => r.id), ['l1', 'l2', 'l3']);
      expect(state.lessons.page, 2);
      expect(state.lessons.hasMore, isFalse);
      verify(() => content.searchLessons('py', page: 2)).called(1);
    });

    test('should drop next page that returns after a new query', () async {
      when(() => content.searchLessons('py', page: 1)).thenAnswer(
        (_) async => ApiResult.success(_page([_lesson('l1')], total: 5)),
      );
      final pending = Completer<ApiResult<SearchHitPage<LessonSearchHit>>>();
      when(
        () => content.searchLessons('py', page: 2),
      ).thenAnswer((_) => pending.future);
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const SearchQueryChanged('py'));
      await _settle(bloc, (s) => s is SearchSuccess);
      bloc.add(const SearchMoreRequested(SearchFilter.lesson));
      await _settle(bloc, (s) => s is SearchSuccess && s.lessons.isLoadingMore);

      bloc.add(const SearchQueryChanged('java'));
      await _settle(bloc, (s) => s is SearchEmpty);
      pending.complete(
        ApiResult.success(_page([_lesson('old')], total: 5, page: 2)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state, const SearchEmpty(query: 'java'));
    });

    test('should keep load more failure separate from first page', () async {
      when(() => content.searchLessons('py', page: 1)).thenAnswer(
        (_) async => ApiResult.success(_page([_lesson('l1')], total: 5)),
      );
      when(() => content.searchLessons('py', page: 2)).thenAnswer(
        (_) async => const ApiResult.failure(ServerFailure(statusCode: 500)),
      );
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const SearchQueryChanged('py'));
      await _settle(bloc, (s) => s is SearchSuccess);
      bloc.add(const SearchMoreRequested(SearchFilter.lesson));
      final state =
          await _settle(
                bloc,
                (s) => s is SearchSuccess && s.lessons.loadMoreFailure != null,
              )
              as SearchSuccess;

      expect(state.lessons.items, hasLength(1));
      expect(state.lessons.failure, isNull);
      expect(state.lessons.isLoadingMore, isFalse);
    });

    test(
      'should refetch enrollments per query and keep only accessible ones',
      () async {
        var enrolled = <EnrollmentModel>[
          const EnrollmentModel(id: 'e0', courseId: 'c1', status: 'refunded'),
        ];
        when(
          () => repo.getActiveEnrollments(),
        ).thenAnswer((_) async => ApiResult.success(enrolled));
        when(
          () => content.searchLessons(any(), page: 1),
        ).thenAnswer((_) async => ApiResult.success(_page([_lesson('l1')])));
        final bloc = build();
        addTearDown(bloc.close);

        bloc.add(const SearchQueryChanged('a'));
        var state =
            await _settle(bloc, (s) => s is SearchSuccess) as SearchSuccess;
        expect(state.lessons.items.single.canOpenLesson, isFalse);

        // Vừa học xong khoá (completed) → lượt tìm mới phải thấy quyền
        enrolled = [
          const EnrollmentModel(id: 'e1', courseId: 'c1', status: 'completed'),
        ];
        bloc.add(const SearchQueryChanged('b'));
        state =
            await _settle(bloc, (s) => s is SearchSuccess && s.query == 'b')
                as SearchSuccess;
        expect(state.lessons.items.single.canOpenLesson, isTrue);
        verify(() => repo.getActiveEnrollments()).called(2);
      },
    );
  });
}
