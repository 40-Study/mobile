import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';

export '../common/teacher_load_state.dart';

/// Mã BE: cảnh báo đã đóng ở nơi khác.
const teacherAlertNotOpenCode = 'STUDENT_ALERT_NOT_OPEN';

@immutable
class TeacherStudentInsightState extends Equatable {
  const TeacherStudentInsightState({
    this.load = const TeacherLoadState(),
    this.closed = const {},
    this.busyAlert,
  });

  final TeacherLoadState<TeacherInsightProfile> load;

  /// Cảnh báo đã bỏ qua/đã đóng trong phiên này (ẩn khỏi tab).
  final Set<String> closed;

  /// Cảnh báo đang gửi bỏ qua (khoá các nút bỏ qua khác).
  final String? busyAlert;

  TeacherStudentInsightState copyWith({
    TeacherLoadState<TeacherInsightProfile>? load,
    Set<String>? closed,
    String? Function()? busyAlert,
  }) => TeacherStudentInsightState(
    load: load ?? this.load,
    closed: closed ?? this.closed,
    busyAlert: busyAlert == null ? this.busyAlert : busyAlert(),
  );

  @override
  List<Object?> get props => [load, closed, busyAlert];
}

/// Hồ sơ học tập một học viên: tải tổng quan + bỏ qua cảnh báo.
class TeacherStudentInsightCubit extends Cubit<TeacherStudentInsightState> {
  TeacherStudentInsightCubit({
    required TeacherInsightsRepository insights,
    required this.studentId,
    this.classId,
  }) : _repo = insights,
       super(const TeacherStudentInsightState());

  final TeacherInsightsRepository _repo;
  final String studentId;
  final String? classId;
  int _seq = 0;

  TeacherInsightsRepository get repository => _repo;

  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: false)));
    final result = await _repo.profile(studentId, classId: classId);
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  /// Bỏ qua cảnh báo; đang gửi cái khác thì bỏ qua (null).
  /// Thành công hoặc 409 STUDENT_ALERT_NOT_OPEN → ẩn cảnh báo.
  Future<ApiResult<void>?> dismiss(String alertId) async {
    if (isClosed || state.busyAlert != null) return null;
    emit(state.copyWith(busyAlert: () => alertId));
    final result = await _repo.dismissAlert(alertId);
    if (isClosed) return result;
    final failure = result.errorOrNull;
    final hide =
        failure == null ||
        (failure is ServerFailure && failure.code == teacherAlertNotOpenCode);
    emit(
      state.copyWith(
        busyAlert: () => null,
        closed: hide ? {...state.closed, alertId} : null,
      ),
    );

    return result;
  }
}
