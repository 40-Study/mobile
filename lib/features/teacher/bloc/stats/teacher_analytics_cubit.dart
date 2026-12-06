import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository.dart';

export '../common/teacher_load_state.dart';

typedef TeacherStatsOptions = TeacherLoadState<List<TeacherStatsOption>>;

/// Danh sách đối tượng của 3 tab + lựa chọn đang xem (null = mục đầu tiên).
@immutable
class TeacherAnalyticsState extends Equatable {
  const TeacherAnalyticsState({
    this.live = const TeacherStatsOptions(),
    this.quizzes = const TeacherStatsOptions(),
    this.courses = const TeacherStatsOptions(),
    this.liveId,
    this.quizId,
    this.courseId,
    this.lessonId,
  });

  final TeacherStatsOptions live;
  final TeacherStatsOptions quizzes;
  final TeacherStatsOptions courses;
  final String? liveId;
  final String? quizId;
  final String? courseId;

  /// Bài đang chọn của khoá [courseId]; null = bài đầu tiên.
  final String? lessonId;

  TeacherAnalyticsState copyWith({
    TeacherStatsOptions? live,
    TeacherStatsOptions? quizzes,
    TeacherStatsOptions? courses,
    String? liveId,
    String? quizId,
    String? courseId,
    String? Function()? lessonId,
  }) => TeacherAnalyticsState(
    live: live ?? this.live,
    quizzes: quizzes ?? this.quizzes,
    courses: courses ?? this.courses,
    liveId: liveId ?? this.liveId,
    quizId: quizId ?? this.quizId,
    courseId: courseId ?? this.courseId,
    lessonId: lessonId == null ? this.lessonId : lessonId(),
  );

  @override
  List<Object?> get props => [
    live,
    quizzes,
    courses,
    liveId,
    quizId,
    courseId,
    lessonId,
  ];
}

enum TeacherStatsTab { live, quiz, video }

/// Thống kê (Buổi live · Bài kiểm tra · Video): tải danh sách đối tượng từng
/// tab khi mở tab lần đầu, giữ lựa chọn. Số liệu chi tiết tải theo lựa chọn
/// qua [repository].
class TeacherAnalyticsCubit extends Cubit<TeacherAnalyticsState> {
  TeacherAnalyticsCubit({required TeacherStatsRepository stats})
    : repository = stats,
      super(const TeacherAnalyticsState());

  final TeacherStatsRepository repository;

  /// Tải danh sách của [tab] (bỏ qua khi đã/đang tải, trừ [force]).
  Future<void> loadTab(TeacherStatsTab tab, {bool force = false}) async {
    if (isClosed) return;
    final current = _options(tab);
    if (!force && current.status != TeacherLoadStatus.initial) return;
    // Đang tải tab này thì bỏ qua (bấm Thử lại liên tiếp).
    if (current.status == TeacherLoadStatus.loading) return;
    emit(_withOptions(tab, current.loading(keepData: false)));
    final result = await switch (tab) {
      TeacherStatsTab.live => repository.liveSessions(),
      TeacherStatsTab.quiz => repository.quizzes(),
      TeacherStatsTab.video => repository.courses(),
    };
    if (isClosed) return;
    emit(_withOptions(tab, _options(tab).loaded(result)));
  }

  void selectLive(String id) {
    if (!isClosed) emit(state.copyWith(liveId: id));
  }

  void selectQuiz(String id) {
    if (!isClosed) emit(state.copyWith(quizId: id));
  }

  /// Đổi khoá → bỏ bài đang chọn.
  void selectCourse(String id) {
    if (!isClosed) emit(state.copyWith(courseId: id, lessonId: () => null));
  }

  void selectLesson(String id) {
    if (!isClosed) emit(state.copyWith(lessonId: () => id));
  }

  TeacherStatsOptions _options(TeacherStatsTab tab) => switch (tab) {
    TeacherStatsTab.live => state.live,
    TeacherStatsTab.quiz => state.quizzes,
    TeacherStatsTab.video => state.courses,
  };

  TeacherAnalyticsState _withOptions(
    TeacherStatsTab tab,
    TeacherStatsOptions value,
  ) => switch (tab) {
    TeacherStatsTab.live => state.copyWith(live: value),
    TeacherStatsTab.quiz => state.copyWith(quizzes: value),
    TeacherStatsTab.video => state.copyWith(courses: value),
  };
}
