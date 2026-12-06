import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

export '../schedule/teacher_submit_state.dart';

@immutable
class TeacherClassEditorState extends Equatable {
  const TeacherClassEditorState({
    this.submit = const TeacherSubmitState<bool>(),
    this.noPermission = false,
  });

  final TeacherSubmitState<bool> submit;

  /// Lỗi: không còn quyền sửa lớp (GET lớp trả can_manage=false).
  final bool noPermission;

  bool get saving => submit.isSubmitting;

  @override
  List<Object?> get props => [submit, noPermission];
}

/// Tạo lớp cá nhân / sửa lớp; khi sửa thì kiểm can_manage ngay trước khi ghi.
class TeacherClassEditorCubit extends Cubit<TeacherClassEditorState> {
  TeacherClassEditorCubit({
    required TeacherClassRepository classes,
    this.classId,
  }) : _classes = classes,
       super(const TeacherClassEditorState());

  final TeacherClassRepository _classes;

  /// null = tạo lớp mới.
  final String? classId;

  Future<void> save(TeacherClassInput input) async {
    if (isClosed || state.saving) return;
    emit(
      TeacherClassEditorState(submit: TeacherSubmitState.submitting<bool>()),
    );
    final id = classId;
    if (id == null) return _finish(await _classes.createClass(input));
    final detail = await _classes.classDetail(id);
    if (isClosed) return;
    final data = detail.valueOrNull;
    if (data == null) return _finish(Result.failure(detail.errorOrNull!));
    if (!data.canManage) {
      emit(
        const TeacherClassEditorState(
          submit: TeacherSubmitState<bool>(status: TeacherSubmitStatus.failure),
          noPermission: true,
        ),
      );
      return;
    }
    _finish(await _classes.updateClass(data.id, input));
  }

  void _finish(ApiResult<void> result) {
    if (isClosed) return;
    emit(
      TeacherClassEditorState(
        submit: result.when(
          success: (_) => const TeacherSubmitState<bool>(
            status: TeacherSubmitStatus.success,
            result: true,
          ),
          failure: (Failure failure) => TeacherSubmitState<bool>(
            status: TeacherSubmitStatus.failure,
            failure: failure,
          ),
        ),
      ),
    );
  }
}
