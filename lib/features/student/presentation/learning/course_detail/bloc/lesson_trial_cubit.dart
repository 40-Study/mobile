import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/repository/course_repository.dart';

enum LessonTrialStatus { loading, success, failure }

@immutable
class LessonTrialState extends Equatable {
  const LessonTrialState({
    this.status = LessonTrialStatus.loading,
    this.contents = const [],
    this.failure,
  });

  final LessonTrialStatus status;
  final List<LessonContentModel> contents;
  final Failure? failure;

  @override
  List<Object?> get props => [status, List.of(contents), failure];
}

/// Tải nội dung bài xem thử qua endpoint public preview-lessons; GET /courses/:id
/// không trả nội dung bài cho người chưa ghi danh.
class LessonTrialCubit extends Cubit<LessonTrialState> {
  LessonTrialCubit(
    this._repository, {
    required String? courseSlug,
    required LessonModel lesson,
  }) : _slug = courseSlug?.trim() ?? '',
       _lesson = lesson,
       super(const LessonTrialState());

  final CourseRepository? _repository;
  final String _slug;
  final LessonModel _lesson;
  int _revision = 0;

  Future<void> load() async {
    final revision = ++_revision;
    final repository = _repository;
    // Không có slug: dùng nội dung đã nhúng sẵn trong lesson (nếu có)
    if (_slug.isEmpty || repository == null) {
      emit(
        LessonTrialState(
          status: LessonTrialStatus.success,
          contents: List.unmodifiable(_lesson.contents ?? const []),
        ),
      );
      return;
    }
    emit(const LessonTrialState());
    final result = await repository.getPreviewLessonContents(_slug, _lesson.id);
    if (isClosed || revision != _revision) return;
    result.when(
      success: (items) => emit(
        LessonTrialState(
          status: LessonTrialStatus.success,
          contents: List.unmodifiable(items),
        ),
      ),
      failure: (failure) => emit(
        LessonTrialState(status: LessonTrialStatus.failure, failure: failure),
      ),
    );
  }
}
