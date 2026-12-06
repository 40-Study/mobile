import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

export '../common/teacher_command_cubit.dart';

@immutable
class TeacherDiscussionsState extends Equatable {
  const TeacherDiscussionsState({
    this.unanswered = true,
    this.page = 1,
    this.load = const TeacherLoadState(),
  });

  /// Lọc "chưa trả lời" (mặc định bật).
  final bool unanswered;
  final int page;
  final TeacherLoadState<TeacherDiscussionList> load;

  TeacherDiscussionsState copyWith({
    bool? unanswered,
    int? page,
    TeacherLoadState<TeacherDiscussionList>? load,
  }) => TeacherDiscussionsState(
    unanswered: unanswered ?? this.unanswered,
    page: page ?? this.page,
    load: load ?? this.load,
  );

  @override
  List<Object?> get props => [unanswered, page, load];
}

/// Thảo luận chung / theo bài học / theo khoá học. Danh sách đã tải đủ
/// (lọc hoặc theo khoá) thì đổi trang không gọi lại BE.
class TeacherDiscussionsCubit extends Cubit<TeacherDiscussionsState> {
  TeacherDiscussionsCubit({
    required TeacherMessagingRepository messaging,
    this.lessonId,
    this.courseId,
  }) : _repo = messaging,
       super(const TeacherDiscussionsState());

  final TeacherMessagingRepository _repo;
  final String? lessonId;
  final String? courseId;
  int _seq = 0;

  /// Tải (lại) danh sách, giữ dữ liệu đang hiện.
  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: true)));
    final result = await _repo.discussions(
      lessonId: lessonId,
      courseId: courseId,
      unanswered: state.unanswered,
      page: state.page,
    );
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  Future<void> setUnanswered(bool unanswered) async {
    if (isClosed) return;
    emit(state.copyWith(unanswered: unanswered, page: 1));
    await load();
  }

  Future<void> goTo(int page) async {
    if (isClosed || page < 1) return;
    emit(state.copyWith(page: page));
    if (state.load.data?.local != true) await load();
  }
}

typedef TeacherDiscussionState = TeacherCommandState<Map<String, dynamic>>;

/// Một bài thảo luận + gửi trả lời (chặn gửi trùng, xong thì tải lại).
class TeacherDiscussionCubit extends TeacherCommandCubit<Map<String, dynamic>> {
  TeacherDiscussionCubit({
    required TeacherMessagingRepository messaging,
    required this.slug,
  }) : _repo = messaging,
       super(() => messaging.discussion(slug));

  final TeacherMessagingRepository _repo;
  final String slug;

  Future<ApiResult<void>?> reply(String content) =>
      run(() => _repo.replyDiscussion(slug, content));
}
