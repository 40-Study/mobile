import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contest_detail_cubit.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contest_editor_cubit.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contests_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';

class _Contests extends Mock implements TeacherContestRepository {}

const _boom = ServerFailure(statusCode: 500);
final _input = TeacherContestInput(
  title: 'A',
  description: '',
  quizId: 'q',
  start: DateTime.utc(2026),
  end: DateTime.utc(2026, 1, 2),
  durationMinutes: 30,
  maxParticipants: 10,
  isPublic: true,
);

ApiResult<TeacherContestPage> _page(String id, int total) => Result.success(
  TeacherContestPage([
    {'id': id},
  ], total),
);

void main() {
  late _Contests contests;
  setUpAll(() => registerFallbackValue(_input));
  setUp(() => contests = _Contests());

  group('TeacherContestsCubit', () {
    test('goTo loads the page and keeps data while loading', () async {
      when(
        () => contests.contests(page: 1),
      ).thenAnswer((_) async => _page('a', 41));
      final pending = Completer<ApiResult<TeacherContestPage>>();
      when(() => contests.contests(page: 2)).thenAnswer((_) => pending.future);
      final c = TeacherContestsCubit(contests: contests);
      await c.load();
      expect(c.state.load.data!.total, 41);
      final going = c.goTo(2);
      expect(c.state.page, 2);
      expect(c.state.load.isRefreshing, isTrue);
      expect(c.state.load.data!.items.single['id'], 'a');
      pending.complete(_page('b', 41));
      await going;
      expect(c.state.load.data!.items.single['id'], 'b');
      await c.close();
    });

    test('a stale page response is dropped', () async {
      final slow = Completer<ApiResult<TeacherContestPage>>();
      when(() => contests.contests(page: 1)).thenAnswer((_) => slow.future);
      when(
        () => contests.contests(page: 2),
      ).thenAnswer((_) async => _page('b', 30));
      final c = TeacherContestsCubit(contests: contests);
      final first = c.load();
      await c.goTo(2);
      slow.complete(_page('a', 30));
      await first;
      expect(c.state.load.data!.items.single['id'], 'b');
      await c.close();
    });
  });

  test('participants cubit pages by contest id', () async {
    when(
      () => contests.participants('k1', page: 1),
    ).thenAnswer((_) async => _page('p', 1));
    final c = TeacherContestParticipantsCubit(
      contests: contests,
      contestId: 'k1',
    );
    await c.load();
    expect(c.state.load.data!.items.single['id'], 'p');
    await c.close();
  });

  group('TeacherContestEditorCubit', () {
    test('blocks a double submit and reports success', () async {
      final pending = Completer<ApiResult<void>>();
      when(() => contests.save(any())).thenAnswer((_) => pending.future);
      final c = TeacherContestEditorCubit(contests: contests);
      final first = c.save(_input);
      expect(await c.save(_input), isFalse);
      pending.complete(const Result.success(null));
      expect(await first, isTrue);
      expect(c.state.isSuccess, isTrue);
      verify(() => contests.save(_input)).called(1);
      await c.close();
    });

    test('keeps the failure for the form', () async {
      when(
        () => contests.save(any()),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = TeacherContestEditorCubit(contests: contests);
      expect(await c.save(_input), isFalse);
      expect(c.state.failure, _boom);
      await c.close();
    });
  });

  group('TeacherContestDetailCubit', () {
    setUp(() {
      when(() => contests.contest('k1')).thenAnswer(
        (_) async => const Result.success({'id': 'k1', 'status': 'draft'}),
      );
    });

    test('submitReview reloads the detail', () async {
      when(
        () => contests.submitReview('k1'),
      ).thenAnswer((_) async => const Result.success(null));
      final c = TeacherContestDetailCubit(contests: contests, contestId: 'k1');
      await c.load();
      expect((await c.submitReview())!.isSuccess, isTrue);
      verify(() => contests.contest('k1')).called(2);
      await c.close();
    });

    test('delete does not reload', () async {
      when(
        () => contests.delete('k1'),
      ).thenAnswer((_) async => const Result.success(null));
      final c = TeacherContestDetailCubit(contests: contests, contestId: 'k1');
      await c.load();
      await c.delete();
      verify(() => contests.contest('k1')).called(1);
      await c.close();
    });
  });
}
