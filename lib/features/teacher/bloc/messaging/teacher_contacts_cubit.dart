import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

export '../common/teacher_load_state.dart';

@immutable
class TeacherContactsState extends Equatable {
  const TeacherContactsState({
    this.kind = 'all',
    this.classId,
    this.classes = const [],
    this.load = const TeacherLoadState(),
  });

  /// all | student | parent.
  final String kind;
  final String? classId;

  /// Lớp để lọc, giữ từ lần tải đầu có lớp (đổi lớp không làm mất bộ lọc).
  final List<Map<String, dynamic>> classes;

  /// Body danh bạ (contacts + filters).
  final TeacherLoadState<Map<String, dynamic>> load;

  TeacherContactsState copyWith({
    String? kind,
    String? Function()? classId,
    List<Map<String, dynamic>>? classes,
    TeacherLoadState<Map<String, dynamic>>? load,
  }) => TeacherContactsState(
    kind: kind ?? this.kind,
    classId: classId == null ? this.classId : classId(),
    classes: classes ?? this.classes,
    load: load ?? this.load,
  );

  @override
  List<Object?> get props => [kind, classId, classes, load];
}

/// Danh bạ nhắn tin (GET /teachers/me/contacts) lọc theo vai trò + lớp.
class TeacherContactsCubit extends Cubit<TeacherContactsState> {
  TeacherContactsCubit({required TeacherMessagingRepository messaging})
    : _repo = messaging,
      super(const TeacherContactsState());

  final TeacherMessagingRepository _repo;
  int _seq = 0;

  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: true)));
    final result = await _repo.contacts(
      kind: state.kind,
      classId: state.classId,
    );
    if (isClosed || seq != _seq) return;
    final found = teacherList(
      teacherMap(result.valueOrNull?['filters']),
      keys: const ['classes'],
    );
    emit(
      state.copyWith(
        load: state.load.loaded(result),
        classes: found.isNotEmpty && state.classes.isEmpty ? found : null,
      ),
    );
  }

  Future<void> setKind(String kind) async {
    if (isClosed || kind == state.kind) return;
    emit(state.copyWith(kind: kind));
    await load();
  }

  Future<void> setClass(String? classId) async {
    if (isClosed || classId == state.classId) return;
    emit(state.copyWith(classId: () => classId));
    await load();
  }
}
