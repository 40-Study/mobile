import 'package:equatable/equatable.dart';

enum LessonContentTab { video, documents, quiz, notes }

enum LessonNavDirection { prev, next }

sealed class LessonEvent extends Equatable {
  const LessonEvent();

  @override
  List<Object?> get props => [];
}

final class LessonStarted extends LessonEvent {
  const LessonStarted(this.lessonId);

  final String lessonId;

  @override
  List<Object?> get props => [lessonId];
}

final class LessonContentTabChanged extends LessonEvent {
  const LessonContentTabChanged(this.tab);

  final LessonContentTab tab;

  @override
  List<Object?> get props => [tab];
}

final class LessonCompleted extends LessonEvent {
  const LessonCompleted({this.playedRanges, this.durationSeconds});

  final List<List<int>>? playedRanges;
  final int? durationSeconds;

  @override
  List<Object?> get props => [playedRanges, durationSeconds];
}

/// Tải lại lịch sử attempt từ server (vd. sau khi nộp quiz).
final class LessonQuizProgressRefreshed extends LessonEvent {
  const LessonQuizProgressRefreshed({this.completeIfAllPassed = false});

  /// Gửi LessonCompleted khi server xác nhận mọi quiz đã đạt.
  final bool completeIfAllPassed;

  @override
  List<Object?> get props => [completeIfAllPassed];
}

final class LessonSessionChanged extends LessonEvent {
  const LessonSessionChanged();
}
