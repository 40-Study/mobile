import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

@immutable
class TeacherExerciseSubmissionsState extends Equatable {
  const TeacherExerciseSubmissionsState({
    this.items = const [],
    this.page = 0,
    this.total,
    this.loading = false,
    this.failure,
  });

  /// Bài nộp đã tải (mới nhất trước, không trùng id).
  final List<Map<String, dynamic>> items;

  /// Trang cuối đã tải thành công (0 = chưa tải trang nào).
  final int page;

  /// null = chưa biết tổng (chưa tải xong trang đầu).
  final int? total;
  final bool loading;
  final Failure? failure;

  bool get hasMore => total == null || items.length < total!;

  TeacherExerciseSubmissionsState copyWith({
    List<Map<String, dynamic>>? items,
    int? page,
    int? Function()? total,
    bool? loading,
    Failure? Function()? failure,
  }) => TeacherExerciseSubmissionsState(
    items: items ?? this.items,
    page: page ?? this.page,
    total: total == null ? this.total : total(),
    loading: loading ?? this.loading,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [items, page, total, loading, failure];
}

/// Tab "Bài nộp" bài code: [pageSize] lượt/trang, cuộn gần cuối thì [next].
/// Chỉ một request trang chạy một lúc; lỗi giữ nguyên trang để thử lại đúng
/// trang đó (không mất trang); lượt trùng id giữa hai trang (BE chèn bài mới
/// vào đầu) bị bỏ.
class TeacherExerciseSubmissionsCubit
    extends Cubit<TeacherExerciseSubmissionsState> {
  TeacherExerciseSubmissionsCubit({
    required TeacherCourseContentRepository content,
    required this.exerciseId,
  }) : _repo = content,
       super(const TeacherExerciseSubmissionsState());

  static const pageSize = 20;

  final TeacherCourseContentRepository _repo;
  final String exerciseId;

  /// Tải trang kế tiếp; đang tải hoặc đã hết thì bỏ qua.
  Future<void> next() async {
    if (isClosed || state.loading || !state.hasMore) return;
    emit(state.copyWith(loading: true, failure: () => null));
    final page = state.page + 1;
    final result = await _repo.exerciseSubmissions(
      exerciseId,
      page: page,
      pageSize: pageSize,
    );
    if (isClosed) return;
    result.when(
      success: (data) {
        final seen = {
          for (final item in state.items)
            if (item['id'] != null) '${item['id']}',
        };
        final items = [
          ...state.items,
          for (final row in data.rows)
            if (row['id'] == null || seen.add('${row['id']}')) row,
        ];
        emit(
          state.copyWith(
            items: items,
            page: page,
            // Trang rỗng mà total còn lớn hơn → dừng, tránh gọi lặp.
            total: () =>
                data.rows.isEmpty ? items.length : data.total ?? items.length,
            loading: false,
          ),
        );
      },
      failure: (failure) =>
          emit(state.copyWith(loading: false, failure: () => failure)),
    );
  }
}
