import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_list.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

final _now = DateTime(2026, 11, 30, 9);

final _todo = StudentAssignment(
  id: 'todo',
  title: 'Bài cần làm',
  description: 'In ra bảng cửu chương',
  dueDate: _now.add(const Duration(days: 3)),
  courseName: 'Flutter Mobile',
  className: 'Lớp 10A1',
);
final _overdueLate = StudentAssignment(
  id: 'overdue',
  title: 'Bài quá hạn',
  dueDate: _now.subtract(const Duration(days: 2)),
  allowLateSubmission: true,
);
final _submitted = StudentAssignment(
  id: 'submitted',
  title: 'Bài đã nộp',
  type: 'project',
  dueDate: _now.add(const Duration(days: 1)),
  submission: StudentAssignmentSubmission(
    id: 's1',
    isGraded: false,
    submittedAt: DateTime(2026, 11, 29, 23, 40),
  ),
);
final _graded = StudentAssignment(
  id: 'graded',
  title: 'Bài đã chấm',
  submission: StudentAssignmentSubmission(
    id: 's2',
    isGraded: true,
    score: 9.5,
    maxScore: 10,
    submittedAt: DateTime(2026, 11, 21, 20, 59),
  ),
);

Widget _app(Widget home, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  group('StudentAssignmentDetailScreen', () {
    Future<void> pump(
      WidgetTester tester,
      StudentAssignment a, {
      Locale locale = const Locale('vi'),
      VoidCallback? onOpenCourse,
    }) async {
      await tester.pumpWidget(
        _app(
          StudentAssignmentDetailScreen(
            assignment: a,
            now: _now,
            onOpenCourse: onOpenCourse,
          ),
          locale: locale,
        ),
      );
    }

    testWidgets('should tell the student a web submission is waiting', (
      tester,
    ) async {
      await pump(tester, _submitted);

      expect(find.text('Đã nộp'), findsOneWidget);
      expect(find.text('Đã nộp trên web lúc 23:40 29/11/2026'), findsOneWidget);
      expect(find.text('Giáo viên chưa chấm bài này.'), findsOneWidget);
      expect(find.text('Dự án'), findsOneWidget);
      // Đã nộp thì không còn nhắc nộp trên web
      expect(find.textContaining('Ứng dụng chưa hỗ trợ nộp bài'), findsNothing);
    });

    testWidgets('should show the graded score', (tester) async {
      await pump(tester, _graded);

      expect(find.text('Đã chấm'), findsOneWidget);
      expect(find.text('Điểm 9.5/10'), findsOneWidget);
      expect(find.text('Chưa có hạn nộp'), findsOneWidget);
      expect(find.byKey(const Key('assignment_detail_class')), findsNothing);
    });

    testWidgets('should explain submitting on the web when not submitted', (
      tester,
    ) async {
      var opened = 0;
      await pump(tester, _todo, onOpenCourse: () => opened++);

      expect(find.text('Cần làm'), findsOneWidget);
      expect(find.text('Lớp 10A1'), findsOneWidget);
      expect(
        find.text(
          'Bài tập này nộp trên web 40Study. Ứng dụng chưa hỗ trợ nộp bài.',
        ),
        findsOneWidget,
      );
      expect(find.text('In ra bảng cửu chương'), findsOneWidget);
      expect(find.text('Flutter Mobile'), findsOneWidget);

      await tester.tap(find.byKey(const Key('assignment_detail_open_course')));
      expect(opened, 1);
    });

    testWidgets('should say late submission is still open for overdue', (
      tester,
    ) async {
      await pump(tester, _overdueLate);

      expect(find.text('Quá hạn'), findsOneWidget);
      expect(find.text('Đã quá hạn nhưng vẫn được nộp muộn.'), findsOneWidget);
      expect(find.text('Chưa có đề bài.'), findsOneWidget);
      expect(
        find.byKey(const Key('assignment_detail_open_course')),
        findsNothing,
      );
    });

    testWidgets('should say closed once the late window has passed', (
      tester,
    ) async {
      await pump(
        tester,
        StudentAssignment(
          id: 'late-closed',
          title: 'Bài hết hạn nộp muộn',
          dueDate: _now.subtract(const Duration(days: 2)),
          allowLateSubmission: true,
          maxLateDays: 1,
        ),
      );

      expect(find.text('Đã quá hạn nộp.'), findsOneWidget);
      expect(find.text('Đã quá hạn nhưng vẫn được nộp muộn.'), findsNothing);
    });

    testWidgets('should render English on en', (tester) async {
      await pump(tester, _submitted, locale: const Locale('en'));

      expect(find.text('Assignment details'), findsOneWidget);
      expect(
        find.text('Submitted on the web at 23:40 29/11/2026'),
        findsOneWidget,
      );
      expect(find.text('Your teacher has not graded it yet.'), findsOneWidget);
      expect(find.text('Project'), findsOneWidget);
    });
  });

  group('AssignmentList', () {
    testWidgets('should show web submission and real badges', (tester) async {
      StudentAssignment? tapped;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: AssignmentList(
              assignments: [_overdueLate, _todo, _submitted],
              now: _now,
              onItemTap: (a) => tapped = a,
            ),
          ),
        ),
      );

      expect(find.text('Quá hạn'), findsOneWidget);
      expect(find.text('Còn 3 ngày'), findsOneWidget);
      expect(find.text('Chờ chấm'), findsOneWidget);
      expect(find.text('Đã nộp trên web · Dự án'), findsOneWidget);
      // Có tên lớp → "khoá · lớp"; không có thì như cũ (loại bài)
      expect(find.text('Flutter Mobile · Lớp 10A1'), findsOneWidget);

      await tester.tap(find.text('Bài đã nộp'));
      expect(tapped, _submitted);
    });

    testWidgets('should show localized empty state', (tester) async {
      await tester.pumpWidget(
        _app(
          const Scaffold(body: AssignmentList(assignments: [])),
          locale: const Locale('en'),
        ),
      );

      expect(find.text('No pending assignments'), findsOneWidget);
    });
  });

  group('StudentAssignmentsScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<StudentAssignmentsCubit> pump(
      WidgetTester tester, {
      void Function(BuildContext, StudentAssignment)? onOpen,
      String? initialAssignmentId,
    }) async {
      final cubit = StudentAssignmentsCubit(repo, clock: () => _now);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit..load(),
            child: StudentAssignmentsScreen(
              onOpenAssignment: onOpen,
              initialAssignmentId: initialAssignmentId,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return cubit;
    }

    testWidgets(
      'opens notified assignment once after loading and preserves list on refresh',
      (tester) async {
        when(
          () => repo.getMyAssignments(),
        ).thenAnswer((_) async => Result.success([_todo, _graded]));
        final opened = <StudentAssignment>[];
        final cubit = await pump(
          tester,
          initialAssignmentId: _graded.id,
          onOpen: (_, a) => opened.add(a),
        );
        expect(opened, [_graded]);
        await cubit.load();
        await tester.pumpAndSettle();
        expect(opened, [_graded]);
      },
    );

    testWidgets('should split assignments into status tabs with counts', (
      tester,
    ) async {
      when(() => repo.getMyAssignments()).thenAnswer(
        (_) async => Result.success([_graded, _submitted, _todo, _overdueLate]),
      );
      StudentAssignment? opened;
      await pump(tester, onOpen: (_, a) => opened = a);

      expect(find.text('Cần làm (1)'), findsOneWidget);
      expect(find.text('Quá hạn (1)'), findsOneWidget);
      expect(find.text('Đã nộp (1)'), findsOneWidget);
      expect(find.text('Đã chấm (1)'), findsOneWidget);
      expect(find.text('Bài cần làm'), findsOneWidget);
      expect(find.text('Bài đã nộp'), findsNothing);

      await tester.tap(find.byKey(const Key('assignments_tab_submitted')));
      await tester.pumpAndSettle();
      expect(find.text('Bài đã nộp'), findsOneWidget);
      await tester.tap(find.text('Bài đã nộp'));
      expect(opened, _submitted);

      await tester.tap(find.byKey(const Key('assignments_tab_graded')));
      await tester.pumpAndSettle();
      expect(find.text('Điểm 9.5/10'), findsOneWidget);
    });

    testWidgets('should show empty text for a tab without items', (
      tester,
    ) async {
      when(
        () => repo.getMyAssignments(),
      ).thenAnswer((_) async => Result.success([_graded]));
      await pump(tester);

      expect(find.text('Cần làm (0)'), findsOneWidget);
      expect(find.text('Không có bài tập nào'), findsOneWidget);
    });

    testWidgets('should show error with retry and recover', (tester) async {
      var calls = 0;
      when(() => repo.getMyAssignments()).thenAnswer(
        (_) async => calls++ == 0
            ? const Result.failure(NetworkFailure())
            : Result.success([_todo]),
      );
      await pump(tester);

      expect(find.text('Không tải được bài tập'), findsOneWidget);
      expect(find.text('Lỗi kết nối mạng'), findsOneWidget);
      await tester.tap(find.byKey(const Key('assignments_retry')));
      await tester.pumpAndSettle();

      expect(find.text('Bài cần làm'), findsOneWidget);
    });
  });
}
