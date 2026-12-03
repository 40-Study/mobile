import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Repo extends Mock implements ParentLearningRepository {}

ParentCourseProgressItem _course(String name, double progress) =>
    ParentCourseProgressItem(
      courseId: name,
      courseName: name,
      subjectCode: name[0],
      subjectColor: const Color(0xFF2563EB),
      subjectBgColor: const Color(0xFFEFF6FF),
      teacherName: 'GV',
      locationText: '',
      statusLabel: 'Đang học',
      statusTextColor: const Color(0xFF2563EB),
      statusBgColor: const Color(0xFFEFF6FF),
      progressPercent: progress,
      progressColor: const Color(0xFF2563EB),
    );

// Màn mở từ shell: con lấy từ ParentChildScopeCubit, đổi con → tải lại
Future<ParentChildScopeCubit> pumpScoped(
  WidgetTester tester,
  ParentLearningRepository repo, {
  bool settle = true,
}) async {
  final scope = ParentChildScopeCubit()
    ..childrenLoaded(await repo.getChildren())
    ..childSelected('c1');
  addTearDown(scope.close);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: BlocProvider.value(
        value: scope,
        child: ParentProgressScreen(repository: repo),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return scope;
}

void main() {
  group('ParentProgressScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(repo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ],
      );
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentProgressScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show values from response for many courses', (
      tester,
    ) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 2,
            studyingCourseCount: 1,
            completedCourseCount: 1,
            averageProgressPercent: 0.55,
            progressStatusText: 'Trung bình 2 khóa học',
          ),
          courses: [_course('Toán', 0.3), _course('Văn', 0.8)],
          totalCourseCount: 2,
        ),
      );

      await pump(tester);

      expect(find.text('55%'), findsOneWidget);
      expect(find.text('1 đang học · 1 hoàn thành'), findsOneWidget);
      expect(find.text('30%'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.textContaining('DỮ LIỆU DEMO'), findsNothing);
    });

    testWidgets('should label count scope when courses are partial', (
      tester,
    ) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 20000,
            studyingCourseCount: 9999,
            completedCourseCount: 1,
            averageProgressPercent: 0.5,
            loadedCourseCount: 10000,
          ),
          courses: [_course('Toán', 0.5)],
          totalCourseCount: 20000,
        ),
      );

      await pump(tester);

      expect(
        find.text(
          'Trong 10000/20000 khóa đã tải: 9999 đang học · 1 hoàn thành',
        ),
        findsOneWidget,
      );
      expect(find.text('9999 đang học · 1 hoàn thành'), findsNothing);
    });

    testWidgets('should show 0% as valid progress', (tester) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 1,
            studyingCourseCount: 1,
            completedCourseCount: 0,
            averageProgressPercent: 0,
          ),
          courses: [_course('Toán', 0)],
        ),
      );

      await pump(tester);

      expect(find.text('0%'), findsNWidgets(2));
      expect(find.text('—'), findsNothing);
    });

    testWidgets('should show no-data dash when average is unknown', (
      tester,
    ) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => const ParentProgressScreenData(
          overview: ParentProgressOverviewModel(
            activeCourseCount: 0,
            studyingCourseCount: 0,
            completedCourseCount: 0,
            averageProgressPercent: null,
            progressStatusText: 'Chưa có dữ liệu tiến độ',
          ),
          courses: [],
        ),
      );

      await pump(tester);

      expect(find.text('—'), findsOneWidget);
      expect(find.text('0%'), findsNothing);
    });

    testWidgets('should show error instead of zero overview on API failure', (
      tester,
    ) async {
      when(
        () => repo.getProgressOverview('c1'),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      await pump(tester);

      expect(find.text('Không tải được tiến độ'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('0%'), findsNothing);
      expect(find.text('khoá đã ghi danh'), findsNothing);
    });

    testWidgets('should show not-linked state when parent has no child', (
      tester,
    ) async {
      when(repo.getChildren).thenAnswer((_) async => []);

      await pump(tester);

      expect(find.text('Chưa có con được liên kết'), findsOneWidget);
      verifyNever(() => repo.getProgressOverview(any()));
    });

    testWidgets('should label enrolled course KPI, not studying courses', (
      tester,
    ) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 3,
            studyingCourseCount: 2,
            completedCourseCount: 1,
            averageProgressPercent: 0.5,
          ),
          courses: [_course('Toán', 0.5)],
          totalCourseCount: 3,
        ),
      );

      await pump(tester);

      expect(find.text('khoá đã ghi danh'), findsOneWidget);
      expect(find.text('khoá đang học'), findsNothing);
    });

    testWidgets('should keep latest child data when older response '
        'arrives last', (tester) async {
      when(repo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
          FamilyScopeChild.sample(id: 'c2', name: 'Bình', className: '7A'),
          FamilyScopeChild.sample(id: 'c3', name: 'Chi', className: '8A'),
        ],
      );
      ParentProgressScreenData dataOf(String course) =>
          ParentProgressScreenData(
            overview: const ParentProgressOverviewModel(
              activeCourseCount: 1,
              studyingCourseCount: 1,
              completedCourseCount: 0,
              averageProgressPercent: 0.5,
            ),
            courses: [_course(course, 0.5)],
          );
      final slowB = Completer<ParentProgressScreenData?>();
      final fastC = Completer<ParentProgressScreenData?>();
      when(
        () => repo.getProgressOverview('c1'),
      ).thenAnswer((_) async => dataOf('Khóa An'));
      when(
        () => repo.getProgressOverview('c2'),
      ).thenAnswer((_) => slowB.future);
      when(
        () => repo.getProgressOverview('c3'),
      ).thenAnswer((_) => fastC.future);

      final scope = await pumpScoped(tester, repo);
      scope.childSelected('c2');
      await tester.pump();
      scope.childSelected('c3');
      await tester.pump();

      // Response con mới về trước, response con cũ về sau
      fastC.complete(dataOf('Khóa Chi'));
      await tester.pumpAndSettle();
      slowB.complete(dataOf('Khóa Bình'));
      await tester.pumpAndSettle();

      expect(find.text('Khóa Chi'), findsOneWidget);
      expect(find.text('Khóa Bình'), findsNothing);
      expect(find.text('Khóa An'), findsNothing);
    });

    testWidgets('should ignore older error after switching child', (
      tester,
    ) async {
      when(repo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
          FamilyScopeChild.sample(id: 'c2', name: 'Bình', className: '7A'),
        ],
      );
      final slowA = Completer<ParentProgressScreenData?>();
      when(
        () => repo.getProgressOverview('c1'),
      ).thenAnswer((_) => slowA.future);
      when(() => repo.getProgressOverview('c2')).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 1,
            studyingCourseCount: 1,
            completedCourseCount: 0,
            averageProgressPercent: 0.5,
          ),
          courses: [_course('Khóa Bình', 0.5)],
        ),
      );

      final scope = await pumpScoped(tester, repo, settle: false);
      scope.childSelected('c2');
      await tester.pumpAndSettle();
      slowA.completeError(DioException(requestOptions: RequestOptions()));
      await tester.pumpAndSettle();

      expect(find.text('Khóa Bình'), findsOneWidget);
      expect(find.text('Không tải được tiến độ'), findsNothing);
    });

    testWidgets('should label preview data as demo', (tester) async {
      when(() => repo.getProgressOverview('c1')).thenAnswer(
        (_) async => const ParentProgressScreenData(
          overview: ParentProgressOverviewModel(
            activeCourseCount: 0,
            studyingCourseCount: 0,
            completedCourseCount: 0,
            averageProgressPercent: null,
          ),
          courses: [],
          isPreview: true,
        ),
      );

      await pump(tester);

      expect(find.textContaining('DỮ LIỆU DEMO'), findsOneWidget);
    });
  });
}
