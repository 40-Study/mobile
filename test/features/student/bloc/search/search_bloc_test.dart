import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('SearchBloc', () {
    late _Repo repo;
    late SearchHistoryStorage history;
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      history = SearchHistoryStorage();
      repo = _Repo();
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

    blocTest<SearchBloc, SearchState>(
      'should start empty and never invent recommendations',
      build: () => SearchBloc(repo, historyStorage: history, userId: 'a'),
      act: (bloc) => bloc.add(const SearchInitRequested()),
      expect: () => [
        const SearchInitial(isLoadingRecommendations: true),
        const SearchInitial(),
      ],
    );

    for (final failure in <Failure>[
      const UnauthorizedFailure(),
      const ServerFailure(statusCode: 404),
      const NetworkFailure(),
    ]) {
      blocTest<SearchBloc, SearchState>(
        'should retain ${failure.runtimeType} for recommendation retry',
        build: () {
          when(
            () => repo.getAllCourses(),
          ).thenAnswer((_) async => ApiResult.failure(failure));
          return SearchBloc(repo, historyStorage: history, userId: 'a');
        },
        act: (bloc) => bloc.add(const SearchInitRequested()),
        expect: () => [
          const SearchInitial(isLoadingRecommendations: true),
          SearchInitial(failure: failure),
        ],
      );
    }

    blocTest<SearchBloc, SearchState>(
      'should emit search failure instead of empty for network error',
      build: () {
        when(
          () => repo.searchCourses('abc'),
        ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
        return SearchBloc(repo, historyStorage: history, userId: 'a');
      },
      act: (bloc) => bloc.add(const SearchQueryChanged('abc')),
      expect: () => [
        const SearchInProgress(query: 'abc', filter: SearchFilter.all),
        const SearchFailure(failure: NetworkFailure(), query: 'abc'),
      ],
    );

    test(
      'should persist ten MRU entries and support remove and clear',
      () async {
        final bloc = SearchBloc(repo, historyStorage: history, userId: 'a');
        addTearDown(bloc.close);
        for (var i = 0; i < 12; i++) {
          final done = bloc.stream.firstWhere(
            (s) => s is SearchEmpty && s.query == 'q$i',
          );
          bloc.add(SearchQueryChanged('q$i'));
          await done;
          bloc.add(SearchQuerySubmitted('q$i'));
          await pumpEventQueue();
        }
        var done = bloc.stream.firstWhere(
          (s) => s is SearchEmpty && s.query == 'Q5',
        );
        bloc.add(const SearchQueryChanged('Q5'));
        await done;
        bloc.add(const SearchQuerySubmitted('Q5'));
        await pumpEventQueue();
        final saved = (await history.load('a')).valueOrNull!;
        expect(saved.length, 10);
        expect(saved.first, 'Q5');
        expect(saved.where((s) => s.toLowerCase() == 'q5').length, 1);
        expect(saved, isNot(contains('q0')));
        done = bloc.stream.firstWhere((s) => s is SearchInitial);
        bloc.add(const SearchRecentRemoved('Q5'));
        await done;
        expect((await history.load('a')).valueOrNull, isNot(contains('Q5')));
        done = bloc.stream.firstWhere(
          (s) => s is SearchInitial && s.recentSearches.isEmpty,
        );
        bloc.add(const SearchRecentCleared());
        await done;
        expect((await history.load('a')).valueOrNull, isEmpty);
      },
    );

    test(
      'should load saved history before first query even without init',
      () async {
        await history.save('a', ['Existing']);
        final bloc = SearchBloc(repo, historyStorage: history, userId: 'a');
        addTearDown(bloc.close);
        final done = bloc.stream.firstWhere((s) => s is SearchEmpty);
        bloc.add(const SearchQueryChanged('New'));
        await done;
        bloc.add(const SearchQuerySubmitted('New'));
        await pumpEventQueue();
        expect((await history.load('a')).valueOrNull, ['New', 'Existing']);
        expect((await history.load('b')).valueOrNull, isEmpty);
        final reopened = SearchBloc(repo, historyStorage: history, userId: 'a');
        addTearDown(reopened.close);
        final loaded = reopened.stream.firstWhere(
          (s) => s is SearchInitial && !s.isLoadingRecommendations,
        );
        reopened.add(const SearchInitRequested());
        expect((await loaded as SearchInitial).recentSearches, [
          'New',
          'Existing',
        ]);
      },
    );

    test('should discard slow query after clear or newer query', () async {
      final slow = Completer<ApiResult<List<CourseModel>>>();
      when(() => repo.searchCourses('slow')).thenAnswer((_) => slow.future);
      final bloc = SearchBloc(repo, historyStorage: history, userId: 'a');
      addTearDown(bloc.close);
      final called = Completer<void>();
      when(() => repo.searchCourses('slow')).thenAnswer((_) {
        called.complete();
        return slow.future;
      });
      bloc.add(const SearchQueryChanged('slow'));
      await called.future;
      bloc.add(const SearchQueryChanged('slow'));
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.searchCourses('slow')).called(1);
      var done = bloc.stream.firstWhere(
        (s) => s is SearchEmpty && s.query == 'new',
      );
      bloc.add(const SearchQueryChanged('new'));
      await done;
      slow.complete(
        const ApiResult.success([CourseModel(id: 'stale', title: 'Stale')]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, const SearchEmpty(query: 'new'));
      done = bloc.stream.firstWhere((s) => s is SearchInitial);
      bloc.add(const SearchCleared());
      await done;
      expect(bloc.state, isA<SearchInitial>());
    });

    test('should not save history for every keystroke', () async {
      final bloc = SearchBloc(repo, historyStorage: history, userId: 'a');
      addTearDown(bloc.close);
      for (final q in ['fl', 'flu', 'flut']) {
        final done = bloc.stream.firstWhere(
          (s) => s is SearchEmpty && s.query == q,
        );
        bloc.add(SearchQueryChanged(q));
        await done;
      }
      expect((await history.load('a')).valueOrNull, isEmpty);

      bloc.add(const SearchQuerySubmitted('flutter'));
      await pumpEventQueue();
      expect((await history.load('a')).valueOrNull, ['flutter']);
    });

    test(
      'should load the new user history and reject late results on account switch',
      () async {
        await history.save('b', ['User B']);
        final slow = Completer<ApiResult<List<CourseModel>>>();
        final called = Completer<void>();
        when(() => repo.searchCourses('User A')).thenAnswer((_) {
          called.complete();
          return slow.future;
        });
        final bloc = SearchBloc(repo, historyStorage: history, userId: 'a');
        addTearDown(bloc.close);
        bloc.add(const SearchQueryChanged('User A'));
        await called.future;
        final changed = bloc.stream.firstWhere(
          (s) => s is SearchInitial && s.recentSearches.contains('User B'),
        );
        bloc.add(const SearchSessionChanged('b'));
        await changed;
        slow.complete(
          const ApiResult.success([
            CourseModel(id: 'a-course', title: 'Private A'),
          ]),
        );
        await Future<void>.delayed(Duration.zero);
        // Kết quả của user A về muộn không được hiện cho user B
        expect(bloc.state, isA<SearchInitial>());
        expect((bloc.state as SearchInitial).recentSearches, ['User B']);
      },
    );

    test('clearAll should wipe history of every user on logout', () async {
      await history.save('a', ['A1']);
      await history.save('b', ['B1']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('unrelated_key', 'keep');

      await SearchHistoryStorage.clearAll();

      expect((await history.load('a')).valueOrNull, isEmpty);
      expect((await history.load('b')).valueOrNull, isEmpty);
      expect(prefs.getString('unrelated_key'), 'keep');
    });
  });
}
