import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/repository/student_records_repository.dart';

class _Repository extends Mock implements StudentRecordsRepository {}

const _grade = StudentGrade(
  id: 'g',
  classId: 'c',
  title: 'Quiz',
  score: 8,
  maxScore: 10,
);
void main() {
  group('StudentGradesCubit', () {
    late _Repository repository;
    setUp(() => repository = _Repository());
    blocTest<StudentGradesCubit, StudentGradesState>(
      'should load class detail',
      build: () {
        when(
          () => repository.getMyGrades(classId: 'c'),
        ).thenAnswer((_) async => const Result.success([_grade]));
        return StudentGradesCubit(repository, classId: 'c');
      },
      act: (c) => c.load(),
      expect: () => [
        const StudentGradesState(status: StudentGradesStatus.loading),
        const StudentGradesState(
          status: StudentGradesStatus.success,
          items: [_grade],
        ),
      ],
    );
    blocTest<StudentGradesCubit, StudentGradesState>(
      'should retain typed failure then retry',
      build: () {
        var calls = 0;
        when(() => repository.getMyGrades()).thenAnswer(
          (_) async => ++calls == 1
              ? const Result.failure(NetworkFailure())
              : const Result.success([]),
        );
        return StudentGradesCubit(repository);
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        const StudentGradesState(status: StudentGradesStatus.loading),
        const StudentGradesState(
          status: StudentGradesStatus.failure,
          failure: NetworkFailure(),
        ),
        const StudentGradesState(status: StudentGradesStatus.loading),
        const StudentGradesState(status: StudentGradesStatus.success),
      ],
    );
    test(
      'should discard old responses and ignore response after close',
      () async {
        final first = Completer<ApiResult<List<StudentGrade>>>();
        var calls = 0;
        when(() => repository.getMyGrades()).thenAnswer(
          (_) => ++calls == 1
              ? first.future
              : Future.value(const Result.success([_grade])),
        );
        final cubit = StudentGradesCubit(repository);
        final old = cubit.load();
        await cubit.load();
        first.complete(const Result.failure(NetworkFailure()));
        await old;
        expect(cubit.state.items, [_grade]);
        expect(cubit.state.failure, isNull);
        await cubit.close();
        final pending = Completer<ApiResult<List<StudentGrade>>>();
        when(() => repository.getMyGrades()).thenAnswer((_) => pending.future);
        final closed = StudentGradesCubit(repository);
        final load = closed.load();
        await closed.close();
        pending.complete(const Result.success([]));
        await load;
      },
    );
  });
}
