import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/home/teacher_home_data.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';

/// State tab Hôm nay: khối dữ liệu tải từ server + số việc bài tập mới nhất.
@immutable
class TeacherHomeState extends Equatable {
  const TeacherHomeState({
    this.load = const TeacherLoadState<TeacherHomeData>(),
    this.todoFresh,
  });

  final TeacherLoadState<TeacherHomeData> load;

  /// Số mới từ màn Việc bài tập (/todo không cache), ưu tiên hơn /todo/count
  /// (cache 30 giây) tới lần tải lại kế tiếp.
  final TeacherTodoCount? todoFresh;

  /// Số việc bài tập đang hiển thị.
  TeacherTodoCount? get todoCounts => todoFresh ?? load.data?.todo;

  TeacherHomeState copyWith({
    TeacherLoadState<TeacherHomeData>? load,
    TeacherTodoCount? Function()? todoFresh,
  }) => TeacherHomeState(
    load: load ?? this.load,
    todoFresh: todoFresh == null ? this.todoFresh : todoFresh(),
  );

  @override
  List<Object?> get props => [load, todoFresh];
}
