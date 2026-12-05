import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/cubit/submission_history_cubit.dart';

import '../../../../support/code_submission_fixtures.dart';

class _ControlledHistoryRepository extends FakeCodeSubmissionRepository {
  final requests = <Completer<ApiResult<CodeHistoryPage>>>[];

  @override
  Future<ApiResult<CodeHistoryPage>> lessonHistory(
    String exerciseId, {
    int page = 1,
    int pageSize = lessonHistoryPageSize,
    int? passPercentage,
  }) {
    final request = Completer<ApiResult<CodeHistoryPage>>();
    requests.add(request);
    return request.future;
  }
}

CodeHistoryPage _page(int page, int total) => CodeHistoryPage(
  items: [sampleJudgeResult],
  total: total,
  page: page,
  pageSize: lessonHistoryPageSize,
);

void main() {
  late _ControlledHistoryRepository repository;
  late SubmissionHistoryCubit cubit;

  setUp(() {
    repository = _ControlledHistoryRepository();
    cubit = SubmissionHistoryCubit(
      repository,
      const LessonCodeTarget(lessonId: 'lesson', exerciseId: 'exercise'),
    );
  });
  tearDown(() => cubit.close());

  test(
    'newer refresh wins when first-page responses arrive out of order',
    () async {
      final older = cubit.load();
      final newer = cubit.load();
      repository.requests[1].complete(Result.success(_page(1, 1)));
      await newer;
      repository.requests[0].complete(Result.success(_page(1, 50)));
      await older;

      expect(cubit.state.page, 1);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.status, SubmissionHistoryStatus.success);
    },
  );

  for (final staleFirst in [true, false]) {
    for (final staleFails in [true, false]) {
      test('refresh ignores stale page completion '
          '(staleFirst=$staleFirst, staleFails=$staleFails)', () async {
        final initial = cubit.load();
        repository.requests[0].complete(Result.success(_page(1, 50)));
        await initial;

        final nextPage = cubit.loadMore();
        final refresh = cubit.load();
        final staleResult = staleFails
            ? const Result<CodeHistoryPage, Failure>.failure(NetworkFailure())
            : Result<CodeHistoryPage, Failure>.success(_page(2, 50));

        if (staleFirst) {
          repository.requests[1].complete(staleResult);
          await nextPage;
          expect(cubit.state.status, SubmissionHistoryStatus.loading);
          expect(cubit.state.moreFailure, isNull);
        }

        repository.requests[2].complete(Result.success(_page(1, 1)));
        await refresh;

        if (!staleFirst) {
          repository.requests[1].complete(staleResult);
          await nextPage;
        }

        expect(cubit.state.items, [sampleJudgeResult]);
        expect(cubit.state.page, 1);
        expect(cubit.state.hasMore, isFalse);
        expect(cubit.state.loadingMore, isFalse);
        expect(cubit.state.moreFailure, isNull);
        expect(cubit.state.status, SubmissionHistoryStatus.success);
      });
    }
  }
}
