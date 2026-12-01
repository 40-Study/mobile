import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

import 'student_live_fakes.dart';

StudentLiveSession _s(String id) =>
    StudentLiveSession(id: id, title: id, status: 'live');

void main() {
  group('StudentLiveSessionsCubit', () {
    late FakeStudentLiveRepository repository;
    setUp(() => repository = FakeStudentLiveRepository());

    blocTest<StudentLiveSessionsCubit, StudentLiveSessionsState>(
      'should load all pages until total reached',
      setUp: () {
        repository.pages[1] = Result.success(
          StudentLiveSessionPage(
            items: [_s('a'), _s('b')],
            total: 3,
            page: 1,
            pageSize: 2,
          ),
        );
        repository.pages[2] = Result.success(
          StudentLiveSessionPage(
            items: [_s('c')],
            total: 3,
            page: 2,
            pageSize: 2,
          ),
        );
      },
      build: () => StudentLiveSessionsCubit(repository),
      act: (c) => c.load(),
      expect: () => [
        const StudentLiveSessionsState(
          status: StudentLiveSessionsStatus.loading,
        ),
        StudentLiveSessionsState(
          status: StudentLiveSessionsStatus.success,
          sessions: [_s('a'), _s('b'), _s('c')],
        ),
      ],
      verify: (_) => expect(repository.pageCalls, [1, 2]),
    );

    blocTest<StudentLiveSessionsCubit, StudentLiveSessionsState>(
      'should stop at max pages when backend total is huge',
      setUp: () {
        for (var p = 1; p <= 10; p++) {
          repository.pages[p] = Result.success(
            StudentLiveSessionPage(
              items: [_s('s$p')],
              total: 1000,
              page: p,
              pageSize: 1,
            ),
          );
        }
      },
      build: () => StudentLiveSessionsCubit(repository),
      act: (c) => c.load(),
      verify: (c) {
        expect(repository.pageCalls.length, StudentLiveSessionsCubit.maxPages);
        expect(c.state.sessions.length, StudentLiveSessionsCubit.maxPages);
      },
    );

    blocTest<StudentLiveSessionsCubit, StudentLiveSessionsState>(
      'should emit failure with Failure from repository',
      build: () => StudentLiveSessionsCubit(repository),
      act: (c) => c.load(),
      skip: 1,
      expect: () => [
        const StudentLiveSessionsState(
          status: StudentLiveSessionsStatus.failure,
          failure: ServerFailure(statusCode: 500),
        ),
      ],
    );
  });
}
