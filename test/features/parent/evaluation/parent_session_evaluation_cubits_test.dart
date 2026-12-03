import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/evaluation/parent_child_live_sessions_cubit.dart';
import 'package:study/features/parent/bloc/evaluation/parent_session_evaluation_detail_cubit.dart';
import 'package:study/features/parent/bloc/evaluation/parent_session_evaluations_cubit.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';

class _Repo extends Mock implements ParentChildSessionsRepository {}

ParentSessionEvaluation _eval(String id, {String? note, String session = ''}) =>
    ParentSessionEvaluation(
      id: id,
      source: ParentEvalSource.live,
      sourceSessionId: session,
      sessionTitle: 'Buổi $id',
      overallScore: 70,
      risk: ParentEvalRisk.low,
      sessionEndedAt: DateTime(2026, 12, 1),
      parentNote: note,
    );

ParentEvalPage _page(List<String> ids, {int page = 1, int total = 2}) =>
    ParentEvalPage(
      items: [for (final id in ids) _eval(id)],
      summary: ParentEvalSummary(total: total, unreadCount: ids.length),
      total: total,
      page: page,
      pageSize: 1,
    );

void main() {
  setUpAll(() => registerFallbackValue(ParentEvalSource.live));

  group('ParentSessionEvaluationsCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should load first page then append next page', () async {
      when(
        () => repo.listEvaluations('c1', pageSize: 1),
      ).thenAnswer((_) async => Result.success(_page(['a'])));
      when(
        () => repo.listEvaluations('c1', page: 2, pageSize: 1),
      ).thenAnswer((_) async => Result.success(_page(['b'], page: 2)));
      final cubit = ParentSessionEvaluationsCubit(
        repo,
        childId: 'c1',
        pageSize: 1,
      );

      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();

      expect(cubit.state.items.map((e) => e.id), ['a', 'b']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.close();
    });

    test('should clear unread dot and decrement count when viewed', () async {
      when(
        () => repo.listEvaluations('c1', pageSize: 20),
      ).thenAnswer((_) async => Result.success(_page(['a'], total: 1)));
      final cubit = ParentSessionEvaluationsCubit(repo, childId: 'c1');
      await cubit.load();

      cubit.evaluationViewed('a', at: DateTime(2026, 12, 3));

      expect(cubit.state.items.single.isUnread, isFalse);
      expect(cubit.state.summary.unreadCount, 0);
      await cubit.close();
    });

    test('should show failure only when there is no data', () async {
      when(
        () => repo.listEvaluations('c1', pageSize: 20),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ParentSessionEvaluationsCubit(repo, childId: 'c1');

      await cubit.load();

      expect(cubit.state.status, ParentSessionEvaluationsStatus.failure);
      await cubit.close();
    });
  });

  group('ParentSessionEvaluationDetailCubit', () {
    late _Repo repo;
    late ParentSessionEvaluationDetailCubit cubit;

    setUp(() async {
      repo = _Repo();
      when(() => repo.getEvaluation('c1', 'e1')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'cũ')),
        ),
      );
      cubit = ParentSessionEvaluationDetailCubit(
        repo,
        childId: 'c1',
        evaluationId: 'e1',
      );
      await cubit.load();
    });

    tearDown(() => cubit.close());

    test('should not call API when note is unchanged after trim', () async {
      await cubit.saveNote('  cũ ');

      verifyNever(() => repo.saveNote(any(), any(), any()));
    });

    test('should save trimmed note and keep returned detail', () async {
      when(() => repo.saveNote('c1', 'e1', 'mới')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'mới')),
        ),
      );

      await cubit.saveNote(' mới ');

      expect(cubit.state.noteStatus, ParentEvalNoteStatus.saved);
      expect(cubit.state.detail!.evaluation.parentNote, 'mới');
    });

    test(
      'should reject note longer than 500 chars without calling API',
      () async {
        await cubit.saveNote('x' * 501);

        expect(cubit.state.noteStatus, ParentEvalNoteStatus.failure);
        verifyNever(() => repo.saveNote(any(), any(), any()));
      },
    );

    test('should lock regenerate after cooldown error', () async {
      when(() => repo.regenerate('c1', 'e1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'EVAL_REGENERATE_COOLDOWN', statusCode: 409),
        ),
      );

      await cubit.regenerate();
      await cubit.regenerate();

      expect(cubit.state.regenerateLimited, isTrue);
      verify(() => repo.regenerate('c1', 'e1')).called(1);
    });

    test('should count successful regenerate', () async {
      when(() => repo.regenerate('c1', 'e1')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1')),
        ),
      );

      await cubit.regenerate();

      expect(cubit.state.regenerateSucceeded, 1);
      expect(cubit.state.regenerating, isFalse);
    });
  });

  group('ParentChildLiveSessionsCubit', () {
    test('should link ended live session to its evaluation', () async {
      final repo = _Repo();
      when(() => repo.listLiveSessions('c1')).thenAnswer(
        (_) async => const Result.success([
          ParentChildLiveSession(
            id: 'l1',
            title: 'Buổi 1',
            status: ParentLiveStatus.ended,
          ),
        ]),
      );
      when(
        () => repo.listEvaluations(
          'c1',
          pageSize: 50,
          source: ParentEvalSource.live,
        ),
      ).thenAnswer(
        (_) async => Result.success(
          ParentEvalPage(
            items: [_eval('e1', session: 'l1')],
            summary: const ParentEvalSummary(),
            total: 1,
            page: 1,
            pageSize: 50,
          ),
        ),
      );
      final cubit = ParentChildLiveSessionsCubit(repo, childId: 'c1');

      await cubit.load();

      expect(cubit.state.status, ParentChildLiveStatus.success);
      expect(cubit.state.evaluationBySession, {'l1': 'e1'});
      await cubit.close();
    });

    test('should still list sessions when evaluations fail', () async {
      final repo = _Repo();
      when(() => repo.listLiveSessions('c1')).thenAnswer(
        (_) async => const Result.success([
          ParentChildLiveSession(
            id: 'l1',
            title: 'Buổi 1',
            status: ParentLiveStatus.scheduled,
          ),
        ]),
      );
      when(
        () => repo.listEvaluations(
          'c1',
          pageSize: 50,
          source: ParentEvalSource.live,
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ParentChildLiveSessionsCubit(repo, childId: 'c1');

      await cubit.load();

      expect(cubit.state.sessions, hasLength(1));
      expect(cubit.state.evaluationBySession, isEmpty);
      await cubit.close();
    });
  });
}
