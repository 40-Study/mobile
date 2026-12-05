import 'dart:async';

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

    test('should queue latest note while saving and save it after', () async {
      final first = Completer<ApiResult<ParentSessionEvaluationDetail>>();
      when(
        () => repo.saveNote('c1', 'e1', 'một'),
      ).thenAnswer((_) => first.future);
      when(() => repo.saveNote('c1', 'e1', 'ba')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'ba')),
        ),
      );

      final pending = cubit.saveNote('một');
      await cubit.saveNote('hai');
      await cubit.saveNote('ba');
      first.complete(
        Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'một')),
        ),
      );
      await pending;

      verify(() => repo.saveNote('c1', 'e1', 'một')).called(1);
      verifyNever(() => repo.saveNote('c1', 'e1', 'hai'));
      verify(() => repo.saveNote('c1', 'e1', 'ba')).called(1);
      expect(cubit.state.detail!.evaluation.parentNote, 'ba');
    });

    test('should still send queued note after screen closed', () async {
      final first = Completer<ApiResult<ParentSessionEvaluationDetail>>();
      when(
        () => repo.saveNote('c1', 'e1', 'một'),
      ).thenAnswer((_) => first.future);
      when(() => repo.saveNote('c1', 'e1', 'hai')).thenAnswer(
        (_) async => Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'hai')),
        ),
      );

      final pending = cubit.saveNote('một');
      await cubit.saveNote('hai');
      await cubit.close();
      first.complete(
        Result.success(
          ParentSessionEvaluationDetail(evaluation: _eval('e1', note: 'một')),
        ),
      );
      await pending;

      verify(() => repo.saveNote('c1', 'e1', 'hai')).called(1);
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
    late _Repo repo;

    ParentChildLiveSession live(String id, ParentLiveStatus st) =>
        ParentChildLiveSession(id: id, title: 'Buổi $id', status: st);

    void stubSessions(int page, List<ParentChildLiveSession> items) =>
        when(
          () => repo.listLiveSessions('c1', page: page, pageSize: 1),
        ).thenAnswer(
          (_) async => Result.success(
            ParentLiveSessionPage(
              items: items,
              total: 2,
              page: page,
              pageSize: 1,
            ),
          ),
        );

    void stubEvals(int page, ApiResult<ParentEvalPage> result) => when(
      () => repo.listEvaluations(
        'c1',
        page: page,
        pageSize: 1,
        source: ParentEvalSource.live,
      ),
    ).thenAnswer((_) async => result);

    ParentEvalPage evals(String evalId, String sessionId) => ParentEvalPage(
      items: [_eval(evalId, session: sessionId)],
      summary: const ParentEvalSummary(),
      total: 2,
      page: 1,
      pageSize: 1,
    );

    setUp(() => repo = _Repo());

    test('should page sessions by total and merge evaluation links', () async {
      stubSessions(1, [live('l1', ParentLiveStatus.ended)]);
      stubSessions(2, [live('l2', ParentLiveStatus.ended)]);
      stubEvals(1, Result.success(evals('e1', 'l1')));
      stubEvals(2, Result.success(evals('e2', 'l2')));
      final cubit = ParentChildLiveSessionsCubit(
        repo,
        childId: 'c1',
        pageSize: 1,
      );

      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();

      expect(cubit.state.sessions.map((s) => s.id), ['l1', 'l2']);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.evaluationBySession, {'l1': 'e1', 'l2': 'e2'});
      // Hết trang thì không gọi thêm
      await cubit.loadMore();
      verifyNever(() => repo.listLiveSessions('c1', page: 3, pageSize: 1));
      await cubit.close();
    });

    test(
      'finds evaluation on later independent page when live has one page',
      () async {
        when(
          () => repo.listLiveSessions('c1', page: 1, pageSize: 1),
        ).thenAnswer(
          (_) async => Result.success(
            ParentLiveSessionPage(
              items: [live('visible', ParentLiveStatus.ended)],
              total: 1,
              page: 1,
              pageSize: 1,
            ),
          ),
        );
        stubEvals(1, Result.success(evals('old-eval', 'hidden-class-session')));
        stubEvals(2, Result.success(evals('visible-eval', 'visible')));
        final cubit = ParentChildLiveSessionsCubit(
          repo,
          childId: 'c1',
          pageSize: 1,
        );
        await cubit.load();
        expect(cubit.state.hasMore, isFalse);
        expect(cubit.state.evaluationBySession['visible'], 'visible-eval');
        verifyNever(() => repo.listLiveSessions('c1', page: 2, pageSize: 1));
        await cubit.close();
      },
    );

    test('ignores late evaluation page after refresh starts', () async {
      stubSessions(1, [live('visible', ParentLiveStatus.ended)]);
      final old = Completer<ApiResult<ParentEvalPage>>();
      var calls = 0;
      when(
        () => repo.listEvaluations(
          'c1',
          page: 1,
          pageSize: 1,
          source: ParentEvalSource.live,
        ),
      ).thenAnswer((_) {
        calls++;
        return calls == 1
            ? old.future
            : Future.value(
                Result.success(
                  ParentEvalPage(
                    items: [_eval('new', session: 'visible')],
                    summary: const ParentEvalSummary(),
                    total: 1,
                    page: 1,
                    pageSize: 1,
                  ),
                ),
              );
      });
      final cubit = ParentChildLiveSessionsCubit(
        repo,
        childId: 'c1',
        pageSize: 1,
      );
      final first = cubit.load();
      await Future<void>.delayed(Duration.zero);
      await cubit.load();
      old.complete(Result.success(evals('stale', 'visible')));
      await first;
      expect(cubit.state.evaluationBySession['visible'], 'new');
      await cubit.close();
    });

    test(
      'bounds evaluation scan and resumes its own page on explicit load',
      () async {
        stubSessions(1, [live('visible', ParentLiveStatus.ended)]);
        for (var page = 1; page <= 6; page++) {
          stubEvals(
            page,
            Result.success(
              ParentEvalPage(
                items: [_eval('e$page', session: 's$page')],
                summary: const ParentEvalSummary(),
                total: 6,
                page: page,
                pageSize: 1,
              ),
            ),
          );
        }
        final cubit = ParentChildLiveSessionsCubit(
          repo,
          childId: 'c1',
          pageSize: 1,
        );
        await cubit.load();
        expect(cubit.state.evaluationPage, 5);
        expect(cubit.state.evaluationHasMore, isTrue);
        expect(cubit.state.loadingEvaluations, isFalse);
        verifyNever(
          () => repo.listEvaluations(
            'c1',
            page: 6,
            pageSize: 1,
            source: ParentEvalSource.live,
          ),
        );
        await cubit.loadMoreEvaluations();
        expect(cubit.state.evaluationBySession['s6'], 'e6');
        expect(cubit.state.evaluationHasMore, isFalse);
        await cubit.close();
        await cubit.load();
        await cubit.loadMore();
        await cubit.loadMoreEvaluations();
      },
    );

    test(
      'repeated evaluation page stops scan with visible failure state',
      () async {
        stubSessions(1, [live('visible', ParentLiveStatus.ended)]);
        stubEvals(1, Result.success(evals('same', 'visible')));
        stubEvals(2, Result.success(evals('same', 'visible')));
        final cubit = ParentChildLiveSessionsCubit(
          repo,
          childId: 'c1',
          pageSize: 1,
        );
        await cubit.load();
        expect(cubit.state.evaluationFailure, isA<ServerFailure>());
        expect(cubit.state.loadingEvaluations, isFalse);
        expect(cubit.state.evaluationHasMore, isFalse);
        verifyNever(
          () => repo.listEvaluations(
            'c1',
            page: 3,
            pageSize: 1,
            source: ParentEvalSource.live,
          ),
        );
        await cubit.close();
      },
    );

    test(
      'blocks evaluation paging during live refresh then restores retry after failure',
      () async {
        stubSessions(1, [live('visible', ParentLiveStatus.ended)]);
        for (var page = 1; page <= 5; page++) {
          stubEvals(
            page,
            Result.success(
              ParentEvalPage(
                items: [_eval('e$page', session: 's$page')],
                summary: const ParentEvalSummary(),
                total: 6,
                page: page,
                pageSize: 1,
              ),
            ),
          );
        }
        stubEvals(
          6,
          Result.success(
            ParentEvalPage(
              items: [_eval('e6', session: 'visible')],
              summary: const ParentEvalSummary(),
              total: 6,
              page: 6,
              pageSize: 1,
            ),
          ),
        );
        final cubit = ParentChildLiveSessionsCubit(
          repo,
          childId: 'c1',
          pageSize: 1,
        );
        await cubit.load();
        final pending = Completer<ApiResult<ParentLiveSessionPage>>();
        when(
          () => repo.listLiveSessions('c1', page: 1, pageSize: 1),
        ).thenAnswer((_) => pending.future);
        final refresh = cubit.load();
        await cubit.loadMoreEvaluations();
        verifyNever(
          () => repo.listEvaluations(
            'c1',
            page: 6,
            pageSize: 1,
            source: ParentEvalSource.live,
          ),
        );
        pending.complete(const Result.failure(NetworkFailure()));
        await refresh;
        expect(cubit.state.loadingEvaluations, isFalse);
        await cubit.loadMoreEvaluations();
        expect(cubit.state.evaluationBySession['visible'], 'e6');
        await cubit.close();
      },
    );

    test('should still list sessions when evaluations fail', () async {
      stubSessions(1, [live('l1', ParentLiveStatus.scheduled)]);
      stubEvals(1, const Result.failure(NetworkFailure()));
      final cubit = ParentChildLiveSessionsCubit(
        repo,
        childId: 'c1',
        pageSize: 1,
      );

      await cubit.load();

      expect(cubit.state.sessions, hasLength(1));
      expect(cubit.state.evaluationBySession, isEmpty);
      await cubit.close();
    });
  });
}
