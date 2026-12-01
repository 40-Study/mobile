import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';

/// Trạng thái đồng bộ attempt quiz với server.
enum LessonQuizProgressStatus { initial, loading, success, failure }

sealed class LessonState extends Equatable {
  const LessonState();

  @override
  List<Object?> get props => [];
}

final class LessonInitial extends LessonState {
  const LessonInitial();
}

final class LessonInProgress extends LessonState {
  const LessonInProgress();
}

final class LessonSuccess extends LessonState {
  const LessonSuccess({
    required this.lesson,
    this.selectedTab = LessonContentTab.video,
    this.isCompleted = false,
    this.quizzes = const [],
    this.courseCompleted = false,
    this.completionError,
    this.isCompleting = false,
    this.quizzesUnavailable = false,
    this.quizProgress = const {},
    this.quizProgressStatus = LessonQuizProgressStatus.initial,
  });

  final LessonModel lesson;
  final LessonContentTab selectedTab;
  final bool isCompleted;
  final List<QuizModel> quizzes;
  final bool courseCompleted;
  final Failure? completionError;
  final bool isCompleting;

  /// Không tải được danh sách quiz — khác với bài không có quiz.
  final bool quizzesUnavailable;

  /// quizId → lịch sử attempt; bản cache có isVerified = false.
  final Map<String, QuizProgress> quizProgress;
  final LessonQuizProgressStatus quizProgressStatus;

  /// Số quiz hoàn thành theo server (bỏ qua cache chưa xác thực).
  int get verifiedCompletedQuizCount =>
      quizzes.where((q) => quizProgress[q.id]?.isCompleted ?? false).length;

  String? get videoUrl {
    final videoContent = lesson.contents?.firstWhere(
      (c) => c.type == 'video',
      orElse: () => const LessonContentModel(id: '', type: '', title: ''),
    );
    // Ưu tiên HLS đã ký; video_url gốc chỉ trả cho chủ khoá/admin
    return videoContent?.videoHlsUrl ?? videoContent?.videoUrl;
  }

  double get progressPercentage => lesson.progress?.progressPercentage ?? 0;

  @override
  List<Object?> get props => [
    lesson,
    selectedTab,
    isCompleted,
    quizzes,
    courseCompleted,
    completionError,
    isCompleting,
    quizzesUnavailable,
    quizProgress,
    quizProgressStatus,
  ];

  LessonSuccess copyWith({
    LessonModel? lesson,
    LessonContentTab? selectedTab,
    bool? isCompleted,
    List<QuizModel>? quizzes,
    bool? courseCompleted,
    Failure? completionError,
    bool? isCompleting,
    bool? quizzesUnavailable,
    Map<String, QuizProgress>? quizProgress,
    LessonQuizProgressStatus? quizProgressStatus,
  }) {
    return LessonSuccess(
      lesson: lesson ?? this.lesson,
      selectedTab: selectedTab ?? this.selectedTab,
      isCompleted: isCompleted ?? this.isCompleted,
      quizzes: quizzes ?? this.quizzes,
      courseCompleted: courseCompleted ?? this.courseCompleted,
      // Không giữ lỗi cũ: error chỉ dùng cho 1 lần show SnackBar
      completionError: completionError,
      isCompleting: isCompleting ?? this.isCompleting,
      quizzesUnavailable: quizzesUnavailable ?? this.quizzesUnavailable,
      quizProgress: quizProgress != null
          ? Map.of(quizProgress)
          : this.quizProgress,
      quizProgressStatus: quizProgressStatus ?? this.quizProgressStatus,
    );
  }
}

final class LessonFailure extends LessonState {
  const LessonFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
