import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export 'teacher_submit_state.dart';

@immutable
class TeacherLiveSessionFormState extends Equatable {
  const TeacherLiveSessionFormState({
    this.classes = const TeacherLoadState<List<TeacherClassData>>(),
    this.submit = const TeacherSubmitState<String?>(),
  });

  /// Lớp chọn được (quản lý được + trong scope); sửa buổi thì rỗng.
  final TeacherLoadState<List<TeacherClassData>> classes;

  /// Kết quả tạo = id buổi live (có thể null nếu BE không trả).
  final TeacherSubmitState<String?> submit;

  TeacherLiveSessionFormState copyWith({
    TeacherLoadState<List<TeacherClassData>>? classes,
    TeacherSubmitState<String?>? submit,
  }) => TeacherLiveSessionFormState(
    classes: classes ?? this.classes,
    submit: submit ?? this.submit,
  );

  @override
  List<Object?> get props => [classes, submit];
}

/// Form tạo/sửa buổi live: tải lớp chọn được, gửi POST/PUT /livestream.
class TeacherLiveSessionFormCubit extends Cubit<TeacherLiveSessionFormState> {
  TeacherLiveSessionFormCubit({
    required TeacherClassRepository classes,
    required TeacherScheduleRepository schedule,
    required String? organizationId,
    required bool editing,
  }) : _classes = classes,
       _schedule = schedule,
       _organizationId = organizationId,
       _editing = editing,
       super(const TeacherLiveSessionFormState());

  final TeacherClassRepository _classes;
  final TeacherScheduleRepository _schedule;
  final String? _organizationId;
  final bool _editing;

  Future<void> loadClasses() async {
    if (isClosed) return;
    if (_editing) {
      emit(state.copyWith(classes: _loaded(const [])));
      return;
    }
    emit(
      state.copyWith(
        classes: const TeacherLoadState<List<TeacherClassData>>(
          status: TeacherLoadStatus.loading,
        ),
      ),
    );
    final result = await _classes.assignedClasses();
    if (isClosed) return;
    emit(
      state.copyWith(
        classes: result.when(
          success: (all) => _loaded([
            for (final c in all)
              if (c.canManage && c.inScope(_organizationId)) c,
          ]),
          failure: (failure) => TeacherLoadState<List<TeacherClassData>>(
            status: TeacherLoadStatus.failure,
            failure: failure,
          ),
        ),
      ),
    );
  }

  /// Tạo buổi live; thành công thì `submit.result` = id.
  Future<void> create(TeacherLiveSessionInput input) =>
      _run(() => _schedule.createLive(input));

  /// Sửa buổi live [id] (chỉ trường khác null).
  Future<void> update(String id, TeacherLiveSessionInput input) => _run(
    () async => (await _schedule.updateLive(id, input)).map((_) => null),
  );

  /// Bỏ lỗi gửi cũ (khi form báo lỗi validate mới).
  void clearFailure() {
    if (isClosed || state.submit.failure == null) return;
    emit(state.copyWith(submit: const TeacherSubmitState<String?>()));
  }

  Future<void> _run(Future<ApiResult<String?>> Function() call) async {
    if (isClosed || state.submit.isSubmitting) return;
    emit(state.copyWith(submit: TeacherSubmitState.submitting<String?>()));
    final result = await call();
    if (isClosed) return;
    emit(
      state.copyWith(
        submit: result.when(
          success: (id) => TeacherSubmitState<String?>(
            status: TeacherSubmitStatus.success,
            result: id,
          ),
          failure: (failure) => TeacherSubmitState<String?>(
            status: TeacherSubmitStatus.failure,
            failure: failure,
          ),
        ),
      ),
    );
  }

  static TeacherLoadState<List<TeacherClassData>> _loaded(
    List<TeacherClassData> classes,
  ) => TeacherLoadState<List<TeacherClassData>>(
    status: TeacherLoadStatus.success,
    data: classes,
    hasData: true,
  );
}
