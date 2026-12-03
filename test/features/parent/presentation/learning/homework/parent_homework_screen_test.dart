import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_child_api_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Repo extends Mock implements ParentLearningRepository {}

const _childId = 'child-1';

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: child,
);

ParentHomeworkListData _complete(List<ParentHomeworkItem> items) =>
    ParentHomeworkListData(items: items, totalCount: items.length);

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(ChoiceChip, label));
  await tester.pumpAndSettle();
}

Future<void> _openOverdueTab(WidgetTester tester) =>
    _openTab(tester, 'Quá hạn');

void main() {
  final now = DateTime.now();
  final first = ParentHomeworkMapper.fromAssignmentJson({
    'id': 'asg-1',
    'title': 'Bài tập Python 1',
    'status': 'not_started',
    'due_date': now.add(const Duration(days: 4)).toIso8601String(),
    'submission_count': 0,
  }, now: now);
  final second = ParentHomeworkMapper.fromAssignmentJson({
    'id': 'asg-2',
    'title': 'Đồ án cuối kỳ',
    'status': 'in_progress',
    'class_name': 'Lớp Lập trình',
    'submission_count': 3,
    'best_verdict': 'wrong_answer',
  }, now: now);

  // Detail thật lấy từ /assignments/:id (đề, GV, bài nộp mới nhất)
  final firstDetail = ParentChildApiMapper.assignmentDetail({
    'id': 'asg-1',
    'title': 'Bài tập Python 1',
    'status': 'not_started',
    'due_date': now.add(const Duration(days: 4)).toIso8601String(),
    'description': 'In ra bảng cửu chương',
    'teacher_name': 'Thầy Nam',
    'attachments': const <Object>[],
    'submission': null,
  }, now: now);
  final secondDetail = ParentChildApiMapper.assignmentDetail({
    'id': 'asg-2',
    'title': 'Đồ án cuối kỳ',
    'status': 'in_progress',
    'class_name': 'Lớp Lập trình',
    'teacher_name': 'Cô Hoa',
    'description': 'Viết ứng dụng ghi chú',
    'attachments': const <Object>[],
    'submission': {
      'status': 'wrong_answer',
      'submitted_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
      'score': null,
      'max_score': null,
      'feedback': null,
      'graded_at': null,
    },
  }, now: now);

  late _Repo repo;

  setUp(() {
    repo = _Repo();
    when(() => repo.getChildren()).thenAnswer(
      (_) async => [FamilyScopeChild.sample(id: _childId, name: 'An')],
    );
    when(() => repo.getGradedSummary(_childId)).thenAnswer((_) async => null);
    when(
      () => repo.getHomeworkDetail('asg-1', childId: _childId),
    ).thenAnswer((_) async => firstDetail);
    when(
      () => repo.getHomeworkDetail('asg-2', childId: _childId),
    ).thenAnswer((_) async => secondDetail);
  });

  group('ParentHomeworkScreen', () {
    testWidgets('should show real due labels and filter items to submit', (
      tester,
    ) async {
      final urgent = ParentHomeworkMapper.fromAssignmentJson({
        'id': 'asg-urgent',
        'title': 'Bài gấp',
        'status': 'not_started',
        'due_date': now
            .add(const Duration(hours: 5, minutes: 30))
            .toIso8601String(),
        'submission_count': 0,
      }, now: now);
      final overdue = ParentHomeworkMapper.fromAssignmentJson({
        'id': 'asg-late',
        'title': 'Bài trễ',
        'status': 'overdue',
        'due_date': now
            .subtract(const Duration(days: 2, hours: 1))
            .toIso8601String(),
        'submission_count': 0,
      }, now: now);
      when(
        () => repo.getHomeworkList(_childId),
      ).thenAnswer((_) async => _complete([first, second, urgent, overdue]));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      // Hạn theo due_date thật, bài không hạn ghi rõ (nhãn đuôi kèm "›")
      expect(find.textContaining('Còn 5 giờ'), findsWidgets);
      expect(find.textContaining('Chưa có hạn nộp'), findsWidgets);
      expect(find.textContaining('Còn 4 ngày'), findsWidgets);

      // "Cần nộp" = chưa nộp và chưa quá hạn (gồm bài sắp hạn)
      await _openTab(tester, 'Cần nộp');

      expect(find.text('Bài gấp'), findsOneWidget);
      expect(find.text('Bài tập Python 1'), findsOneWidget);
      expect(find.text('Bài trễ'), findsNothing);
      expect(find.text('Đồ án cuối kỳ'), findsNothing);

      // "Đã nộp" = có bài nộp
      await _openTab(tester, 'Đã nộp');
      expect(find.text('Đồ án cuối kỳ'), findsOneWidget);
      expect(find.text('Bài gấp'), findsNothing);

      // Tab quá hạn hiện số ngày quá hạn thật
      await _openOverdueTab(tester);
      expect(find.text('Bài trễ'), findsOneWidget);
      expect(find.textContaining('Quá hạn 2 ngày'), findsOneWidget);
      expect(find.text('Bài tập Python 1'), findsNothing);
      expect(find.text('Đồ án cuối kỳ'), findsNothing);
    });

    testWidgets('should open detail of tapped item with its own data', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkList(_childId),
      ).thenAnswer((_) async => _complete([first, second]));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      expect(find.text('Nhắc con'), findsNothing);
      expect(find.textContaining('Giáo viên'), findsNothing);

      await tester.tap(find.text('Đồ án cuối kỳ'));
      await tester.pumpAndSettle();

      final detail = tester.widget<ParentHomeworkDetailScreen>(
        find.byType(ParentHomeworkDetailScreen),
      );
      expect(detail.homeworkId, 'asg-2');
      expect(find.text('Đồ án cuối kỳ'), findsOneWidget);
      expect(find.text('Đã nộp, chưa đạt'), findsOneWidget);
      // Đề + GV chỉ có ở route detail, không có trong list
      expect(find.text('Viết ứng dụng ghi chú'), findsOneWidget);
      expect(find.textContaining('Cô Hoa'), findsOneWidget);
      // Đáy: nhắc con (sao chép lời nhắn thật) + nhắn giáo viên (danh bạ GV)
      expect(find.byKey(const Key('parent_homework_remind')), findsOneWidget);
      expect(
        find.byKey(const Key('parent_homework_message_teacher')),
        findsOneWidget,
      );
      // Detail gọi route /assignments/:id, không tìm lại trong list
      verify(
        () => repo.getHomeworkDetail('asg-2', childId: _childId),
      ).called(1);
    });

    testWidgets('should open each item with its own id, title and status', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkList(_childId),
      ).thenAnswer((_) async => _complete([first, second]));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      // Bài đầu: phải mở đúng asg-1, không lẫn dữ liệu bài 2
      await tester.tap(find.text('Bài tập Python 1'));
      await tester.pumpAndSettle();
      var detail = tester.widget<ParentHomeworkDetailScreen>(
        find.byType(ParentHomeworkDetailScreen),
      );
      expect(detail.homeworkId, 'asg-1');
      expect(find.text('Bài tập Python 1'), findsOneWidget);
      expect(find.text('Đồ án cuối kỳ'), findsNothing);
      expect(find.text('Chưa nộp'), findsWidgets);
      expect(find.text('Đã nộp, chưa đạt'), findsNothing);
      expect(find.text('In ra bảng cửu chương'), findsOneWidget);
      expect(find.text('Con chưa nộp bài'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Bài thứ hai
      await tester.tap(find.text('Đồ án cuối kỳ'));
      await tester.pumpAndSettle();
      detail = tester.widget<ParentHomeworkDetailScreen>(
        find.byType(ParentHomeworkDetailScreen),
      );
      expect(detail.homeworkId, 'asg-2');
      expect(find.text('Đồ án cuối kỳ'), findsOneWidget);
      expect(find.text('Bài tập Python 1'), findsNothing);
      expect(find.text('Đã nộp, chưa đạt'), findsOneWidget);
      expect(find.text('Viết ứng dụng ghi chú'), findsOneWidget);
      expect(find.text('In ra bảng cửu chương'), findsNothing);
    });

    testWidgets('should render list and detail in English for en locale', (
      tester,
    ) async {
      when(() => repo.getHomeworkList(_childId)).thenAnswer(
        (_) async => ParentHomeworkListData(
          items: [first, second],
          totalCount: 10001,
          isComplete: false,
        ),
      );

      await tester.pumpWidget(
        _app(
          ParentHomeworkScreen(repository: repo),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Homework'), findsOneWidget);
      // Trạng thái nộp nằm ở dòng phụ "lớp · trạng thái"
      expect(find.text('Not submitted'), findsOneWidget);
      expect(
        find.text('Lớp Lập trình · Submitted, not passed'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Showing 2/10001 assignments.'),
        findsOneWidget,
      );
      expect(find.textContaining('Đang hiển thị'), findsNothing);
      expect(find.text('Chưa nộp'), findsNothing);

      await tester.tap(find.text('Đồ án cuối kỳ'));
      await tester.pumpAndSettle();

      expect(find.text('Assignment details'), findsOneWidget);
      expect(find.text('Submitted, not passed'), findsOneWidget);
      expect(find.text('Chi tiết bài tập'), findsNothing);
    });

    testWidgets('should show loaded/total notice when list is partial', (
      tester,
    ) async {
      when(() => repo.getHomeworkList(_childId)).thenAnswer(
        (_) async => ParentHomeworkListData(
          items: [first, second],
          totalCount: 10001,
          isComplete: false,
        ),
      );

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homework-partial-notice')), findsOneWidget);
      expect(
        find.textContaining('Đang hiển thị 2/10001 bài tập.'),
        findsOneWidget,
      );
      expect(find.textContaining('chưa tải đủ'), findsOneWidget);
    });

    testWidgets(
      'should not show all-clear on overdue tab when list is partial',
      (tester) async {
        when(() => repo.getHomeworkList(_childId)).thenAnswer(
          (_) async => ParentHomeworkListData(
            items: [first, second],
            totalCount: 10001,
            isComplete: false,
          ),
        );

        await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
        await tester.pumpAndSettle();
        await _openOverdueTab(tester);

        expect(find.text('Không có bài tập nào quá hạn'), findsNothing);
        expect(
          find.text('Chưa thấy bài quá hạn trong phần đã tải'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('homework-partial-notice')),
          findsOneWidget,
        );
      },
    );

    testWidgets('should show all-clear on overdue tab when list is complete', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkList(_childId),
      ).thenAnswer((_) async => _complete([first, second]));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();
      await _openOverdueTab(tester);

      expect(find.text('Không có bài tập nào quá hạn'), findsOneWidget);
      expect(
        find.text('Chưa thấy bài quá hạn trong phần đã tải'),
        findsNothing,
      );
    });

    testWidgets('should not show partial notice for complete list', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkList(_childId),
      ).thenAnswer((_) async => _complete([first, second]));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homework-partial-notice')), findsNothing);
    });

    testWidgets('should show error state instead of sample on API error', (
      tester,
    ) async {
      when(() => repo.getHomeworkList(_childId)).thenThrow(Exception('500'));

      await tester.pumpWidget(_app(ParentHomeworkScreen(repository: repo)));
      await tester.pumpAndSettle();

      expect(find.text('Không tải được danh sách bài tập'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.textContaining('Vật lý'), findsNothing);
    });
  });

  group('ParentHomeworkDetailScreen', () {
    testWidgets('should show error state when detail lookup fails', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkDetail('asg-9', childId: _childId),
      ).thenThrow(Exception('403'));

      await tester.pumpWidget(
        _app(
          ParentHomeworkDetailScreen(
            homeworkId: 'asg-9',
            childId: _childId,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tải được thông tin bài tập'), findsOneWidget);
      expect(find.textContaining('gia tốc'), findsNothing);
    });

    testWidgets('should show not found when id is not in child list', (
      tester,
    ) async {
      when(
        () => repo.getHomeworkDetail('asg-9', childId: _childId),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        _app(
          ParentHomeworkDetailScreen(
            homeworkId: 'asg-9',
            childId: _childId,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy thông tin bài tập'), findsOneWidget);
    });
  });
}
