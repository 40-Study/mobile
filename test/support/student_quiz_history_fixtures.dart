import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_history/quiz_history_repository.dart';
import 'package:study/features/student/presentation/learning/quiz_history/student_quiz_history_screen.dart';

/// Lịch sử làm quiz của học viên: đủ trạng thái Đạt/Chưa đạt/Luyện tập/Đang
/// làm, quiz độc lập và còn trang sau.
List<Widget> createStudentQuizHistoryFixtures() => [
  StudentQuizHistoryScreen(
    repository: _FixtureQuizHistoryRepository(),
    clock: () => DateTime(2026, 12, 5, 21),
  ),
];

class _FixtureQuizHistoryRepository implements QuizHistoryRepository {
  static QuizHistoryItem _item(
    String id,
    String title, {
    QuizAttemptMode mode = QuizAttemptMode.official,
    double? percentage,
    bool? passed,
    DateTime? completedAt,
    String? course = 'Python cơ bản',
    String? lesson = 'Bài 9 · Vòng lặp while',
  }) => QuizHistoryItem(
    id: id,
    quizId: 'quiz-$id',
    mode: mode,
    quizTitle: title,
    startedAt: completedAt ?? DateTime(2026, 12, 5, 19, 2),
    completedAt: completedAt,
    percentage: percentage,
    isPassed: passed,
    timeSpentSeconds: completedAt == null ? null : 420,
    lessonTitle: lesson,
    courseTitle: course,
  );

  static final _items = [
    _item('doing', 'Kiểm tra hàm'),
    _item(
      'passed',
      'Quiz vòng lặp',
      percentage: 85,
      passed: true,
      completedAt: DateTime(2026, 12, 4, 20, 41),
    ),
    _item(
      'practice',
      'Quiz vòng lặp',
      mode: QuizAttemptMode.practice,
      percentage: 60,
      passed: false,
      completedAt: DateTime(2026, 12, 4, 20, 20),
    ),
    _item(
      'failed',
      'Từ vựng Unit 3 - Chủ đề gia đình và bạn bè thân thiết',
      percentage: 45,
      passed: false,
      completedAt: DateTime(2026, 12, 2, 8, 15),
      course: 'IELTS Foundation',
      lesson: 'Bài 5',
    ),
    _item(
      'standalone',
      'Quiz làm quen',
      percentage: 70,
      passed: true,
      completedAt: DateTime(2026, 11, 20, 9, 30),
      course: null,
      lesson: null,
    ),
  ];

  @override
  Future<ApiResult<QuizHistoryPage>> fetch({
    int page = 1,
    int pageSize = QuizHistoryRepository.defaultPageSize,
  }) async => Result.success(
    QuizHistoryPage(
      items: page == 1 ? _items : const [],
      total: 24,
      page: page,
      pageSize: pageSize,
    ),
  );
}
