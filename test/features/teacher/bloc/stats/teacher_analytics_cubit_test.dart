import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/stats/teacher_analytics_cubit.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository.dart';

class _Stats extends Mock implements TeacherStatsRepository {}

void main() {
  late _Stats stats;

  setUp(() {
    stats = _Stats();
    when(() => stats.liveSessions()).thenAnswer(
      (_) async => const Result.success([TeacherStatsOption('l1', 'Live')]),
    );
    when(
      () => stats.courses(),
    ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  });

  group('TeacherAnalyticsCubit', () {
    test('loadTab should load once unless forced', () async {
      final cubit = TeacherAnalyticsCubit(stats: stats);
      await cubit.loadTab(TeacherStatsTab.live);
      await cubit.loadTab(TeacherStatsTab.live);
      expect(cubit.state.live.data!.single.id, 'l1');
      verify(() => stats.liveSessions()).called(1);
      await cubit.loadTab(TeacherStatsTab.live, force: true);
      verify(() => stats.liveSessions()).called(1);
      verifyNever(() => stats.quizzes());
      await cubit.close();
    });

    test('failure should be kept per tab', () async {
      final cubit = TeacherAnalyticsCubit(stats: stats);
      await cubit.loadTab(TeacherStatsTab.video);
      expect(cubit.state.courses.status, TeacherLoadStatus.failure);
      expect(cubit.state.live.status, TeacherLoadStatus.initial);
      await cubit.close();
    });

    test('selectCourse should drop the selected lesson', () async {
      final cubit = TeacherAnalyticsCubit(stats: stats)
        ..selectCourse('k1')
        ..selectLesson('x');
      expect(cubit.state.lessonId, 'x');
      cubit.selectCourse('k2');
      expect(cubit.state.courseId, 'k2');
      expect(cubit.state.lessonId, isNull);
      cubit
        ..selectLive('l2')
        ..selectQuiz('q2');
      expect((cubit.state.liveId, cubit.state.quizId), ('l2', 'q2'));
      await cubit.close();
    });
  });
}
