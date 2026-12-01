import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

import '../../fixtures/contest_fixture.dart';
import 'fake_contest_repository.dart';

ContestPage<ContestSummary> _page(
  List<String> ids, {
  int page = 1,
  int totalPages = 1,
}) => ContestPage<ContestSummary>(
  items: [
    for (final id in ids)
      ContestSummary.tryParse(contestSummaryJson(id: id, slug: 's-$id'))!,
  ],
  page: page,
  totalPages: totalPages,
  totalCount: ids.length,
);

void main() {
  group('ContestListCubit', () {
    late FakeContestRepository repo;

    setUp(() => repo = FakeContestRepository());

    blocTest<ContestListCubit, ContestListState>(
      'should emit loading then success for selected tab',
      build: () => ContestListCubit(repo),
      act: (cubit) {
        final f = cubit.load(ContestListTab.upcoming);
        repo.listResponses.single.complete(Result.success(_page(['u'])));
        return f;
      },
      expect: () => [
        const ContestListState(
          tab: ContestListTab.upcoming,
          status: ContestListStatus.loading,
        ),
        isA<ContestListState>()
            .having((s) => s.status, 'status', ContestListStatus.success)
            .having((s) => s.items.single.id, 'id', 'u'),
      ],
    );

    test('should drop stale response when tab changes quickly', () async {
      final cubit = ContestListCubit(repo);
      final first = cubit.load(ContestListTab.all);
      final second = cubit.load(ContestListTab.mine);

      repo.listResponses[1].complete(Result.success(_page(['mine'])));
      await second;
      repo.listResponses[0].complete(Result.success(_page(['old'])));
      await first;

      expect(cubit.state.tab, ContestListTab.mine);
      expect(cubit.state.items.single.id, 'mine');
      await cubit.close();
    });

    test('should keep tab and failure on error then retry', () async {
      final cubit = ContestListCubit(repo);
      final f = cubit.load(ContestListTab.active);
      repo.listResponses.single.complete(
        const Result.failure(NetworkFailure()),
      );
      await f;
      expect(cubit.state.status, ContestListStatus.failure);
      expect(cubit.state.failure, isA<NetworkFailure>());

      final r = cubit.retry();
      expect(repo.listCalls.last, (ContestListTab.active, 1));
      repo.listResponses.last.complete(Result.success(_page(['a'])));
      await r;
      expect(cubit.state.status, ContestListStatus.success);
      await cubit.close();
    });

    test('should append next page, dedupe and stop at last page', () async {
      final cubit = ContestListCubit(repo);
      final f = cubit.load();
      repo.listResponses.single.complete(
        Result.success(_page(['a', 'b'], totalPages: 2)),
      );
      await f;
      expect(cubit.state.hasMore, isTrue);

      final more = cubit.loadMore();
      // Bấm lặp trong lúc đang tải thêm → bỏ qua
      await cubit.loadMore();
      expect(repo.listCalls, hasLength(2));
      expect(repo.listCalls.last.$2, 2);
      repo.listResponses.last.complete(
        Result.success(_page(['b', 'c'], page: 2, totalPages: 2)),
      );
      await more;

      expect(cubit.state.items.map((e) => e.id), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      expect(repo.listCalls, hasLength(2));
      await cubit.close();
    });
  });
}
