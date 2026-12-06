import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/teacher_exercise_submissions_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

class _Repo extends Mock implements TeacherCourseContentRepository {}

List<Map<String, dynamic>> _rows(int from, int count) => [
  for (var i = from; i < from + count; i++) {'id': 's$i'},
];

ApiResult<TeacherExerciseSubmissionsPage> _page(
  List<Map<String, dynamic>> rows, {
  int? total,
}) => Result.success((rows: rows, total: total));

void main() {
  late _Repo repo;
  late TeacherExerciseSubmissionsCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = TeacherExerciseSubmissionsCubit(content: repo, exerciseId: 'e1');
  });

  tearDown(() => cubit.close());

  void stubPage(
    int page,
    Future<ApiResult<TeacherExerciseSubmissionsPage>> f,
  ) => when(
    () => repo.exerciseSubmissions('e1', page: page, pageSize: 20),
  ).thenAnswer((_) => f);

  test('appends pages in order until total is reached', () async {
    stubPage(1, Future.value(_page(_rows(0, 20), total: 25)));
    stubPage(2, Future.value(_page(_rows(20, 5), total: 25)));
    await cubit.next();
    expect(cubit.state.items, hasLength(20));
    expect(cubit.state.hasMore, isTrue);
    await cubit.next();
    expect(cubit.state.items.map((r) => r['id']), [
      for (var i = 0; i < 25; i++) 's$i',
    ]);
    expect(cubit.state.hasMore, isFalse);
    await cubit.next();
    verifyNever(() => repo.exerciseSubmissions('e1', page: 3, pageSize: 20));
  });

  test(
    'a second next() while a page is loading does not request again',
    () async {
      final gate = Completer<ApiResult<TeacherExerciseSubmissionsPage>>();
      stubPage(1, gate.future);
      final first = cubit.next();
      await cubit.next();
      await cubit.next();
      gate.complete(_page(_rows(0, 20), total: 40));
      await first;
      verify(
        () => repo.exerciseSubmissions('e1', page: 1, pageSize: 20),
      ).called(1);
      expect(cubit.state.page, 1);
    },
  );

  test('a failed page is retried as the same page (no page lost)', () async {
    stubPage(1, Future.value(_page(_rows(0, 20), total: 40)));
    await cubit.next();
    var calls = 0;
    when(
      () => repo.exerciseSubmissions('e1', page: 2, pageSize: 20),
    ).thenAnswer(
      (_) async => calls++ == 0
          ? const Result.failure(NetworkFailure())
          : _page(_rows(20, 20), total: 40),
    );
    await cubit.next();
    expect(cubit.state.failure, const NetworkFailure());
    expect(cubit.state.page, 1);
    expect(cubit.state.items, hasLength(20));
    await cubit.next();
    expect(cubit.state.failure, isNull);
    expect(cubit.state.page, 2);
    expect(cubit.state.items, hasLength(40));
    verify(
      () => repo.exerciseSubmissions('e1', page: 2, pageSize: 20),
    ).called(2);
  });

  test('rows shifted onto the next page are not duplicated', () async {
    // Có bài nộp mới chèn vào đầu → s19 bị đẩy sang trang 2
    stubPage(1, Future.value(_page(_rows(0, 20), total: 41)));
    stubPage(2, Future.value(_page(_rows(19, 20), total: 41)));
    await cubit.next();
    await cubit.next();
    final ids = cubit.state.items.map((r) => r['id']).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids, hasLength(39));
  });

  test('an empty page stops paging even if total is larger', () async {
    stubPage(1, Future.value(_page(_rows(0, 3), total: 50)));
    stubPage(2, Future.value(_page(const [], total: 50)));
    await cubit.next();
    await cubit.next();
    expect(cubit.state.total, 3);
    expect(cubit.state.hasMore, isFalse);
  });

  test('missing total falls back to the loaded count', () async {
    stubPage(1, Future.value(_page(_rows(0, 2))));
    await cubit.next();
    expect(cubit.state.total, 2);
    expect(cubit.state.hasMore, isFalse);
  });

  test('response after close is ignored', () async {
    final gate = Completer<ApiResult<TeacherExerciseSubmissionsPage>>();
    stubPage(1, gate.future);
    final pending = cubit.next();
    await cubit.close();
    gate.complete(_page(_rows(0, 1), total: 1));
    await pending;
    expect(cubit.state.items, isEmpty);
  });
}
