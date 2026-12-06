import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/models/parent_tone.dart';
import 'package:study/features/parent/presentation/learning/homework/homework_l10n.dart';
import 'package:study/l10n/app_localizations.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  group('ParentHomeworkMapper', () {
    final now = DateTime.utc(2026, 11, 27, 8);

    Map<String, dynamic> json({
      String status = 'not_started',
      DateTime? due,
      int submissionCount = 0,
      String? verdict,
      String? className,
    }) => {
      'id': 'a-1',
      'title': 'Bài 1',
      'status': status,
      'due_date': due?.toIso8601String(),
      'submission_count': submissionCount,
      'best_verdict': verdict,
      'class_name': className,
    };

    test('should map not_started far deadline to notStarted, not urgent', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(due: now.add(const Duration(days: 3))),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.notStarted);
      expect(item.isUrgent, isFalse);
      expect(item.statusLabelKind, ParentHomeworkStatusLabel.notSubmitted);
      expect(
        item.timeRemaining,
        const ParentHomeworkTime(ParentHomeworkTimeKind.daysLeft, 3),
      );
      expect(item.dueTag, ParentHomeworkDueTag.dueOn);
      expect(item.dueTone, ParentItemTone.blue);
    });

    test('should mark not_started urgent only when due within 24h', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(due: now.add(const Duration(hours: 5))),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.notStarted);
      expect(item.isUrgent, isTrue);
      expect(item.dueTag, ParentHomeworkDueTag.urgent);
      expect(item.dueTone, ParentItemTone.red);
      expect(
        item.timeRemaining,
        const ParentHomeworkTime(ParentHomeworkTimeKind.hoursLeft, 5),
      );
    });

    test('should not mark urgent when there is no due_date', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(json(), now: now);
      expect(item.isUrgent, isFalse);
      expect(item.dueDate, isNull);
      expect(item.dueTag, ParentHomeworkDueTag.noDue);
      expect(item.dueTone, ParentItemTone.neutral);
      expect(
        item.timeRemaining,
        const ParentHomeworkTime(ParentHomeworkTimeKind.noDue),
      );
    });

    test('should map overdue status with real overdue days', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(status: 'overdue', due: now.subtract(const Duration(days: 2))),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.overdue);
      expect(item.isUrgent, isFalse);
      expect(item.dueTag, ParentHomeworkDueTag.overdue);
      expect(
        item.timeRemaining,
        const ParentHomeworkTime(ParentHomeworkTimeKind.overdueDays, 2),
      );
    });

    test('should map in_progress with pending verdict to awaiting grade', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(
          status: 'in_progress',
          submissionCount: 1,
          verdict: 'pending',
          due: now.add(const Duration(hours: 2)),
        ),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.inProgress);
      expect(item.statusLabelKind, ParentHomeworkStatusLabel.awaitingGrade);
      // Chờ GV chấm -> con không cần làm gì, không gấp
      expect(item.isUrgent, isFalse);
    });

    test('should not mark submitted homework overdue after deadline', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(
          status: 'in_progress',
          submissionCount: 2,
          verdict: 'wrong_answer',
          due: now.subtract(const Duration(days: 1)),
        ),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.inProgress);
      expect(item.statusLabelKind, ParentHomeworkStatusLabel.notPassed);
      expect(item.dueTag, ParentHomeworkDueTag.expired);
    });

    test('should map completed status to completed', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(status: 'completed', submissionCount: 1, verdict: 'accepted'),
        now: now,
      );
      expect(item.status, ParentHomeworkStatus.completed);
      expect(item.dueTag, ParentHomeworkDueTag.completed);
      expect(item.dueTone, ParentItemTone.green);
    });

    test('should keep class_name and teacher null when API omits them', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(json(), now: now);
      expect(item.subjectName, isNull);
      expect(item.teacherName, isNull);
    });

    test('should use real class_name when provided', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(className: 'Lớp Toán 10A'),
        now: now,
      );
      expect(item.subjectName, 'Lớp Toán 10A');
    });

    test('detailFromItem should keep same id and no fake description', () {
      final item = ParentHomeworkMapper.fromAssignmentJson({
        ...json(submissionCount: 1, status: 'in_progress'),
        'id': 'real-42',
        'title': 'Bài thật 42',
        'test_cases_passed': 3,
        'total_test_cases': 5,
      }, now: now);
      final detail = ParentHomeworkMapper.detailFromItem(item);
      expect(detail.id, 'real-42');
      expect(detail.title, 'Bài thật 42');
      expect(detail.description, isNull);
      expect(detail.attachments, isEmpty);
      expect(detail.isPreview, isFalse);
      expect(detail.submissionCount, 1);
      expect(detail.testCasesPassed, 3);
      expect(detail.totalTestCases, 5);
      // Text hiển thị do UI dựng theo locale
      expect(_vi.parentHomeworkDetailTestCases(detail), '3/5 test case đạt');
      expect(detail.testCasesText, isNull);
    });
    test('UI labels should follow locale for API items', () {
      final item = ParentHomeworkMapper.fromAssignmentJson(
        json(status: 'overdue', due: now.subtract(const Duration(days: 2))),
        now: now,
      );
      final en = lookupAppLocalizations(const Locale('en'));
      expect(_vi.parentHomeworkItemDueTag(item), 'QUÁ HẠN');
      expect(_vi.parentHomeworkItemTime(item), 'Quá hạn 2 ngày');
      expect(_vi.parentHomeworkItemStatus(item), 'Quá hạn, chưa nộp');
      expect(en.parentHomeworkItemDueTag(item), 'OVERDUE');
      expect(en.parentHomeworkItemTime(item), 'Overdue by 2 days');
      expect(en.parentHomeworkItemStatus(item), 'Overdue, not submitted');
    });
  });
}
