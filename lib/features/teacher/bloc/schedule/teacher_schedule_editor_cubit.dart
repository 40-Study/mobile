import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export 'teacher_submit_state.dart';

/// Kết quả khi đóng màn sửa lịch: id buổi mới tạo, `true` (đã lưu) hoặc
/// [teacherScheduleDeleted].
const teacherScheduleDeleted = 'deleted';

@immutable
class TeacherScheduleEditorState extends Equatable {
  const TeacherScheduleEditorState({
    this.organizationId,
    this.submit = const TeacherSubmitState<Object>(),
    this.readOnly = false,
    this.report,
  });

  /// Scope phòng học của lớp (buổi lẻ); null = chưa tải / lớp cá nhân.
  final String? organizationId;

  /// `result` = giá trị trả về khi đóng màn.
  final TeacherSubmitState<Object> submit;

  /// Lỗi: không còn quyền sửa lịch lớp này.
  final bool readOnly;

  /// Báo cáo sinh buổi (kể cả khi BE 409 kèm ngày bỏ qua).
  final TeacherGenerateReport? report;

  bool get saving => submit.isSubmitting;

  TeacherScheduleEditorState copyWith({
    String? organizationId,
    TeacherSubmitState<Object>? submit,
    bool? readOnly,
    TeacherGenerateReport? Function()? report,
  }) => TeacherScheduleEditorState(
    organizationId: organizationId ?? this.organizationId,
    submit: submit ?? this.submit,
    readOnly: readOnly ?? this.readOnly,
    report: report == null ? this.report : report(),
  );

  @override
  List<Object?> get props => [organizationId, submit, readOnly, report];
}

/// Sửa buổi lẻ / lịch cố định / sinh buổi: kiểm quyền sửa lịch ngay trước
/// khi ghi.
class TeacherScheduleEditorCubit extends Cubit<TeacherScheduleEditorState> {
  TeacherScheduleEditorCubit({
    required TeacherClassRepository classes,
    required TeacherScheduleRepository schedule,
    required this.classId,
  }) : _classes = classes,
       _schedule = schedule,
       super(const TeacherScheduleEditorState());

  final TeacherClassRepository _classes;
  final TeacherScheduleRepository _schedule;
  final String classId;

  /// Scope phòng của lớp; lỗi thì bỏ qua (lưu sẽ tải lại và báo lỗi).
  Future<void> loadOrganization() async {
    final detail = (await _classes.classDetail(classId)).valueOrNull;
    if (isClosed || detail == null) return;
    emit(state.copyWith(organizationId: detail.organizationId));
  }

  /// Tạo ([id] null) hoặc sửa buổi lẻ / lịch cố định.
  Future<void> save(TeacherScheduleInput input, {String? id}) => _write(
    () async => (await _schedule.saveSchedule(
      classId,
      input,
      id: id,
    )).map<Object>((created) => created ?? true),
  );

  /// Sinh buổi từ lịch cố định trong [from]..[until].
  Future<void> generate({required DateTime from, required DateTime until}) =>
      _write(() async {
        final result = await _schedule.generateSessions(
          classId,
          from: from,
          until: until,
        );
        final value = result.valueOrNull;
        if (value == null) return Result.failure(result.errorOrNull!);
        emit(state.copyWith(report: () => value.report));
        final failure = value.failure;
        return failure == null
            ? const Result<Object, Failure>.success(true)
            : Result.failure(failure);
      });

  /// Xoá lịch cố định [scheduleId].
  Future<void> delete(String scheduleId) async {
    if (isClosed || state.saving) return;
    emit(_submitting());
    final result = await _schedule.deleteSchedule(classId, scheduleId);
    if (isClosed) return;
    _finish(result.map<Object>((_) => teacherScheduleDeleted));
  }

  Future<void> _write(Future<ApiResult<Object>> Function() call) async {
    if (isClosed || state.saving) return;
    emit(_submitting());
    final detail = await _classes.classDetail(classId);
    if (isClosed) return;
    final classData = detail.valueOrNull;
    if (classData == null) return _finish(Result.failure(detail.errorOrNull!));
    final access = await _classes.scheduleWriteAccess(classData);
    if (isClosed) return;
    final accessFailure = access.errorOrNull;
    if (accessFailure != null) return _finish(Result.failure(accessFailure));
    if (access.valueOrNull != true) {
      emit(
        state.copyWith(
          readOnly: true,
          submit: const TeacherSubmitState<Object>(
            status: TeacherSubmitStatus.failure,
          ),
        ),
      );
      return;
    }
    final result = await call();
    if (isClosed) return;
    _finish(result);
  }

  TeacherScheduleEditorState _submitting() => state.copyWith(
    submit: TeacherSubmitState.submitting<Object>(),
    readOnly: false,
    report: () => null,
  );

  void _finish(ApiResult<Object> result) => emit(
    state.copyWith(
      submit: result.when(
        success: (value) => TeacherSubmitState<Object>(
          status: TeacherSubmitStatus.success,
          result: value,
        ),
        failure: (failure) => TeacherSubmitState<Object>(
          status: TeacherSubmitStatus.failure,
          failure: failure,
        ),
      ),
    ),
  );
}
