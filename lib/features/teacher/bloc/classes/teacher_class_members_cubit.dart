import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

@immutable
class TeacherClassMembersState extends Equatable {
  const TeacherClassMembersState({
    this.rows,
    this.busy = false,
    this.failure,
    this.added = false,
  });

  /// Kết quả tìm gần nhất; null = chưa tìm.
  final List<Map<String, dynamic>>? rows;
  final bool busy;
  final Failure? failure;

  /// Đã thêm thành viên → sheet đóng, trả true.
  final bool added;

  TeacherClassMembersState copyWith({
    List<Map<String, dynamic>>? rows,
    bool? busy,
    Failure? Function()? failure,
    bool? added,
  }) => TeacherClassMembersState(
    rows: rows ?? this.rows,
    busy: busy ?? this.busy,
    failure: failure == null ? this.failure : failure(),
    added: added ?? this.added,
  );

  @override
  List<Object?> get props => [rows, busy, failure, added];
}

/// Sheet thêm học sinh ([teachers] = false) / giáo viên vào lớp: tìm rồi thêm.
class TeacherClassMembersCubit extends Cubit<TeacherClassMembersState> {
  TeacherClassMembersCubit({
    required TeacherClassRepository classes,
    required this.classId,
    required this.teachers,
  }) : _classes = classes,
       super(const TeacherClassMembersState());

  final TeacherClassRepository _classes;
  final String classId;
  final bool teachers;

  Future<void> search(String keyword) async {
    final text = keyword.trim();
    if (isClosed || text.isEmpty || state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final result = await _classes.searchMembers(
      classId,
      teachers: teachers,
      keyword: text,
    );
    if (isClosed) return;
    result.when(
      success: (rows) => emit(state.copyWith(rows: rows, busy: false)),
      failure: (failure) =>
          emit(state.copyWith(busy: false, failure: () => failure)),
    );
  }

  // Chống bấm 2 lần khi đang ghi
  Future<void> add(Map<String, dynamic> person, {String? role}) async {
    if (isClosed || state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final result = await _classes.addMember(
      classId,
      teachers: teachers,
      personId: person['id'],
      role: role,
    );
    if (isClosed) return;
    final failure = result.errorOrNull;
    emit(
      failure == null
          ? state.copyWith(added: true)
          : state.copyWith(busy: false, failure: () => failure),
    );
  }
}
