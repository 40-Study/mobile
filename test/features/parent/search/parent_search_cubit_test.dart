import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/search/parent_search_cubit.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/student/data/search_history_storage.dart';

import 'parent_search_test_data.dart';

void main() {
  group('ParentSearchCubit', () {
    late MockParentLearningRepository learning;
    late MockParentPaymentRepository payment;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      learning = MockParentLearningRepository();
      payment = MockParentPaymentRepository();
      stubParentData(learning, payment);
    });

    ParentSearchCubit build({Duration debounce = Duration.zero}) =>
        ParentSearchCubit(
          learning: learning,
          payment: payment,
          children: [minh, huy],
          userId: 'parent-1',
          history: SearchHistoryStorage(prefs),
          debounce: debounce,
        );

    List<String> ids(ParentSearchState s) => [for (final h in s.hits) h.id];

    test('should start empty with no filter', () {
      final cubit = build();
      expect(cubit.state, const ParentSearchState());
      cubit.close();
    });

    blocTest<ParentSearchCubit, ParentSearchState>(
      'should match classes, homework, courses and orders without accents',
      build: build,
      act: (c) => c.submitted('toan'),
      verify: (c) {
        expect(c.state.status, ParentSearchStatus.success);
        // Khoá gợi ý cho cả 2 con chỉ còn 1 dòng
        expect(ids(c.state), ['k1', 'h1', 'p1']);
        expect(c.state.groups.keys, [
          ParentSearchKind.classes,
          ParentSearchKind.homework,
          ParentSearchKind.courses,
        ]);
        expect(c.state.hits.first.childName, 'Minh Anh');
      },
    );

    blocTest<ParentSearchCubit, ParentSearchState>(
      'should find orders by code and homework by title',
      build: build,
      act: (c) async {
        await c.submitted('DH2412');
        expect(ids(c.state), ['o1']);
        await c.submitted('hình học');
      },
      verify: (c) => expect(ids(c.state), ['h1']),
    );

    blocTest<ParentSearchCubit, ParentSearchState>(
      'should load children data only once across queries',
      build: build,
      act: (c) async {
        await c.submitted('toán');
        await c.submitted('anh');
      },
      verify: (c) {
        expect(ids(c.state), ['k2']);
        verify(learning.getAllLearningHubData).called(1);
        verify(() => learning.getHomeworkList('c1')).called(1);
      },
    );

    blocTest<ParentSearchCubit, ParentSearchState>(
      'should filter groups by selected chip',
      build: build,
      act: (c) async {
        await c.submitted('toan');
        c.filterChanged(ParentSearchKind.courses);
      },
      verify: (c) => expect(c.state.groups.keys, [ParentSearchKind.courses]),
    );

    test('should debounce typing and search only the last query', () async {
      final cubit = build(debounce: const Duration(milliseconds: 300))
        ..queryChanged('t')
        ..queryChanged('to')
        ..queryChanged('tiếng');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(cubit.state.status, ParentSearchStatus.initial);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(cubit.state.query, 'tiếng');
      expect(ids(cubit.state), ['k2']);
      await cubit.close();
    });

    test(
      'should drop stale results when query changes while loading',
      () async {
        final hubs = Completer<Map<String, ParentLearningHubData>>();
        when(learning.getAllLearningHubData).thenAnswer((_) => hubs.future);
        final cubit = build();
        final first = cubit.submitted('toán');
        final second = cubit.submitted('anh');
        hubs.complete({});
        await Future.wait([first, second]);
        expect(cubit.state.query, 'anh');
        expect(cubit.state.status, ParentSearchStatus.success);
        expect(ids(cubit.state), isEmpty);
        await cubit.close();
      },
    );

    test('should go back to recent list when query is cleared', () async {
      final cubit = build();
      await cubit.submitted('toán');
      cubit.queryChanged('  ');
      expect(cubit.state.status, ParentSearchStatus.initial);
      expect(cubit.state.hits, isEmpty);
      await cubit.close();
    });

    test('should mark partial when some sources fail', () async {
      when(
        () => payment.getChildOrders('c1', childName: any(named: 'childName')),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      final cubit = build();
      await cubit.submitted('toán');
      expect(cubit.state.status, ParentSearchStatus.success);
      expect(cubit.state.partial, isTrue);
      expect(ids(cubit.state), ['k1', 'h1', 'p1']);
      await cubit.close();
    });

    test('should fail when every source fails then reload on retry', () async {
      when(learning.getAllLearningHubData).thenThrow(const NetworkFailure());
      when(() => learning.getHomeworkList(any())).thenThrow(Exception('x'));
      when(
        () => learning.getRecommendedCourses(any()),
      ).thenThrow(Exception('x'));
      when(
        () => payment.getChildOrders(any(), childName: any(named: 'childName')),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      final cubit = build();
      await cubit.submitted('toán');
      expect(cubit.state.status, ParentSearchStatus.failure);
      expect(cubit.state.failure, const NetworkFailure());

      stubParentData(learning, payment);
      await cubit.retried();
      expect(cubit.state.status, ParentSearchStatus.success);
      expect(ids(cubit.state), ['k1', 'h1', 'p1']);
      await cubit.close();
    });

    test('should return no hits without linked children', () async {
      final cubit = ParentSearchCubit(
        learning: learning,
        payment: payment,
        children: const [],
        history: SearchHistoryStorage(prefs),
        debounce: Duration.zero,
      );
      await cubit.submitted('toán');
      expect(cubit.state.status, ParentSearchStatus.success);
      expect(cubit.state.hits, isEmpty);
      verifyNever(learning.getAllLearningHubData);
      await cubit.close();
    });

    test('should save recent searches per user and clear them', () async {
      final cubit = build();
      await cubit.submitted('Toán 9A');
      await cubit.submitted('DH24120017');
      await cubit.submitted('toán 9a');
      expect(cubit.state.recent, ['toán 9a', 'DH24120017']);
      await cubit.close();

      final again = build();
      await again.started();
      expect(again.state.recent, ['toán 9a', 'DH24120017']);
      await again.recentCleared();
      expect(again.state.recent, isEmpty);
      expect(
        (await SearchHistoryStorage(prefs).load('parent-1')).valueOrNull,
        isEmpty,
      );
      await again.close();
    });

    test('should remember query when a result is opened', () async {
      final cubit = build()..queryChanged('hình');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await cubit.resultOpened();
      expect(cubit.state.recent, ['hình']);
      await cubit.close();
    });
  });
}
