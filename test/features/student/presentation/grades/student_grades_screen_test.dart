import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/presentation/grades/student_grades_screen.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repository extends Mock implements StudentRecordsRepository {}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository,
  StudentGradesCubit cubit,
  String locale,
) => tester.pumpWidget(
  MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RepositoryProvider<StudentRecordsRepository>.value(
      value: repository,
      child: BlocProvider.value(
        value: cubit,
        child: const StudentGradesScreen(),
      ),
    ),
  ),
);

void main() {
  group('StudentGradesScreen', () {
    for (final locale in ['vi', 'en']) {
      testWidgets('should render $locale empty state and refresh', (
        tester,
      ) async {
        final repository = _Repository();
        when(
          repository.getMyGrades,
        ).thenAnswer((_) async => const Result.success(<StudentGrade>[]));
        final cubit = StudentGradesCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(
          find.text(locale == 'vi' ? 'Điểm của tôi' : 'My grades'),
          findsOneWidget,
        );
        expect(
          find.text(
            locale == 'vi'
                ? 'Chưa có điểm. Điểm sẽ hiện sau khi giảng viên chấm bài.'
                : 'No grades yet. Grades appear after '
                      'your teacher marks your work.',
          ),
          findsOneWidget,
        );
        await tester.drag(find.byType(ListView), const Offset(0, 400));
        await tester.pumpAndSettle();
        verify(repository.getMyGrades).called(2);
      });
      testWidgets('should render $locale failure and retry', (tester) async {
        final repository = _Repository();
        var calls = 0;
        when(repository.getMyGrades).thenAnswer(
          (_) async => ++calls == 1
              ? const Result.failure(
                  UnauthorizedFailure('secret backend error'),
                )
              : const Result.success(<StudentGrade>[]),
        );
        final cubit = StudentGradesCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(find.text('secret backend error'), findsNothing);
        expect(cubit.state.status, StudentGradesStatus.failure);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(StudentGradesScreen)),
        )!;
        expect(find.text(l10n.studentSessionExpired), findsOneWidget);
        await tester.tap(find.text(l10n.tryAgainButton));
        await tester.pumpAndSettle();
        expect(cubit.state.status, StudentGradesStatus.success);
        expect(
          find.text(
            locale == 'vi'
                ? 'Chưa có điểm. Điểm sẽ hiện sau khi giảng viên chấm bài.'
                : 'No grades yet. Grades appear after '
                      'your teacher marks your work.',
          ),
          findsOneWidget,
        );
      });
      testWidgets('should render $locale server records', (tester) async {
        final repository = _Repository();
        when(repository.getMyGrades).thenAnswer(
          (_) async => const Result.success([
            StudentGrade(
              id: 'g',
              classId: 'c',
              className: 'Math',
              title: 'Quiz',
              score: 8,
              maxScore: 10,
              feedback: 'Good',
            ),
          ]),
        );
        final cubit = StudentGradesCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(find.text('Math'), findsOneWidget);
        expect(find.text('Quiz'), findsOneWidget);
        expect(find.text('8/10'), findsOneWidget);
        expect(find.text('Good'), findsOneWidget);
        when(
          () => repository.getMyGrades(classId: 'c'),
        ).thenAnswer((_) async => const Result.success([]));
        await tester.tap(find.text('Math'));
        await tester.pumpAndSettle();
        verify(() => repository.getMyGrades(classId: 'c')).called(1);
      });
    }
  });
}
