import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

export '../common/teacher_load_state.dart';
export '../schedule/teacher_submit_state.dart';

@immutable
class TeacherProfessionalProfileState extends Equatable {
  const TeacherProfessionalProfileState({
    this.application = const TeacherLoadState(),
    this.submit = const TeacherSubmitState<void>(),
  });

  /// Hồ sơ đang sửa; `{}` = chưa nộp.
  final TeacherLoadState<Map<String, dynamic>> application;
  final TeacherSubmitState<void> submit;

  bool get saving => submit.isSubmitting;

  TeacherProfessionalProfileState copyWith({
    TeacherLoadState<Map<String, dynamic>>? application,
    TeacherSubmitState<void>? submit,
  }) => TeacherProfessionalProfileState(
    application: application ?? this.application,
    submit: submit ?? this.submit,
  );

  @override
  List<Object?> get props => [application, submit];
}

/// Hồ sơ chuyên môn: tải `/teacher-profiles/me` (khi màn không truyền sẵn) và
/// lưu (POST khi chưa có hồ sơ, PUT khi đã có).
class TeacherProfessionalProfileCubit
    extends Cubit<TeacherProfessionalProfileState> {
  TeacherProfessionalProfileCubit({
    required TeacherAccountRepository account,
    Map<String, dynamic>? application,
  }) : _repo = account,
       super(
         TeacherProfessionalProfileState(
           application: application == null
               ? const TeacherLoadState()
               : TeacherLoadState(
                   status: TeacherLoadStatus.success,
                   data: application,
                   hasData: true,
                 ),
         ),
       );

  final TeacherAccountRepository _repo;

  Future<void> load() async {
    if (isClosed) return;
    emit(
      state.copyWith(application: state.application.loading(keepData: false)),
    );
    final result = await _repo.application();
    if (isClosed) return;
    emit(state.copyWith(application: state.application.loaded(result)));
  }

  /// Lưu hồ sơ; đang lưu thì bỏ qua.
  Future<void> save(Map<String, dynamic> data) async {
    if (isClosed || state.saving) return;
    emit(state.copyWith(submit: TeacherSubmitState.submitting<void>()));
    final result = await _repo.saveApplication(
      state.application.data?['id'],
      data,
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        submit: TeacherSubmitState<void>(
          status: result.isSuccess
              ? TeacherSubmitStatus.success
              : TeacherSubmitStatus.failure,
          failure: result.errorOrNull,
        ),
      ),
    );
  }
}
