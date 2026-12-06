import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

export '../common/teacher_load_state.dart';

/// Danh sách khoá học: bộ lọc (status, từ khoá), trang hiện tại, dữ liệu trang.
@immutable
class TeacherCoursesState extends Equatable {
  const TeacherCoursesState({
    this.status = '',
    this.keyword = '',
    this.page = 1,
    this.load = const TeacherLoadState(),
  });

  /// '' = mọi trạng thái.
  final String status;
  final String keyword;
  final int page;
  final TeacherLoadState<TeacherCoursePage> load;

  static const pageSize = TeacherCourseRepository.pageSize;

  bool get filtered => status.isNotEmpty || keyword.isNotEmpty;
  int get total => load.data?.total ?? 0;
  int get pageCount => (total / pageSize).ceil();
  bool get hasPrevious => page > 1;
  bool get hasNext => page * pageSize < total;

  TeacherCoursesState copyWith({
    String? status,
    String? keyword,
    int? page,
    TeacherLoadState<TeacherCoursePage>? load,
  }) => TeacherCoursesState(
    status: status ?? this.status,
    keyword: keyword ?? this.keyword,
    page: page ?? this.page,
    load: load ?? this.load,
  );

  @override
  List<Object?> get props => [status, keyword, page, load];
}

/// Khoá học của tôi (GET /courses/mine) theo trang + bộ lọc.
///
/// Mỗi lần đổi bộ lọc/trang là một "thế hệ" mới: response của thế hệ cũ về
/// muộn bị bỏ, không ghi đè danh sách của bộ lọc mới. Trong lúc tải vẫn giữ
/// danh sách đang hiện (thanh tiến độ trên nội dung cũ).
class TeacherCoursesCubit extends Cubit<TeacherCoursesState> {
  TeacherCoursesCubit({required TeacherCourseRepository courses})
    : _repo = courses,
      super(const TeacherCoursesState());

  final TeacherCourseRepository _repo;
  int _generation = 0;

  Future<void> load() => _fetch(keepData: false);

  /// Tải lại trang hiện tại (quay về từ màn con, nút làm mới).
  Future<void> refresh() => _fetch(keepData: true);

  /// Lọc theo trạng thái → về trang 1.
  Future<void> setStatus(String status) =>
      _query(state.copyWith(status: status, page: 1));

  /// Tìm theo từ khoá (đã trim) → về trang 1.
  Future<void> search(String keyword) =>
      _query(state.copyWith(keyword: keyword.trim(), page: 1));

  Future<void> clearFilters() =>
      _query(state.copyWith(status: '', keyword: '', page: 1));

  Future<void> nextPage() async {
    if (state.hasNext) await _query(state.copyWith(page: state.page + 1));
  }

  Future<void> previousPage() async {
    if (state.hasPrevious) await _query(state.copyWith(page: state.page - 1));
  }

  Future<void> _query(TeacherCoursesState next) {
    if (isClosed) return Future.value();
    emit(next);

    return _fetch(keepData: true);
  }

  Future<void> _fetch({required bool keepData}) async {
    if (isClosed) return;
    final generation = ++_generation;
    final query = state;
    emit(state.copyWith(load: state.load.loading(keepData: keepData)));
    final result = await _repo.myCourses(
      status: query.status,
      keyword: query.keyword,
      page: query.page,
    );
    // Bộ lọc/trang đã đổi trong lúc chờ → bỏ response cũ
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }
}
