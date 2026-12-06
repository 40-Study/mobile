import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';

export '../common/teacher_load_state.dart';

/// Dữ liệu màn Học viên: lớp (chip lọc), nhóm cảnh báo, chỉ số từng cặp.
@immutable
class TeacherStudentsData extends Equatable {
  const TeacherStudentsData({
    required this.classes,
    required this.groups,
    required this.insights,
  });

  final List<TeacherClassData> classes;
  final List<TeacherAlertGroup> groups;
  final List<TeacherStudentInsight> insights;

  @override
  List<Object?> get props => [classes, groups, insights];
}

@immutable
class TeacherStudentsState extends Equatable {
  const TeacherStudentsState({
    this.classId,
    this.load = const TeacherLoadState(),
  });

  /// Lớp đang lọc; null = mọi lớp.
  final String? classId;
  final TeacherLoadState<TeacherStudentsData> load;

  TeacherStudentsState copyWith({
    String? Function()? classId,
    TeacherLoadState<TeacherStudentsData>? load,
  }) => TeacherStudentsState(
    classId: classId == null ? this.classId : classId(),
    load: load ?? this.load,
  );

  @override
  List<Object?> get props => [classId, load];
}

/// Học viên (☰ › Học viên): cảnh báo đang mở + chỉ số, lọc theo lớp.
/// Đổi lớp/tải lại giữ dữ liệu đang hiện; response cũ về muộn bị bỏ.
class TeacherStudentsCubit extends Cubit<TeacherStudentsState> {
  TeacherStudentsCubit({required TeacherInsightsRepository insights})
    : _repo = insights,
      super(const TeacherStudentsState());

  final TeacherInsightsRepository _repo;
  int _seq = 0;

  // Lớp quản lý được, tải một lần; lỗi → không có chip lớp
  late final Future<List<TeacherClassData>> _classes = _repo
      .managedClasses()
      .then((r) => r.valueOrNull ?? const <TeacherClassData>[]);

  Future<void> load() => _fetch(keepData: false);

  /// Kéo xuống: đã chọn lớp và [recompute] thì tính lại cảnh báo trước.
  /// Trả lỗi tính lại để màn báo (429 = vừa tính, im lặng → null).
  Future<Failure?> refresh({bool recompute = false}) async {
    final classId = state.classId;
    Failure? failure;
    if (recompute && classId != null) {
      final result = await _repo.recomputeAlerts(classId);
      final error = result.errorOrNull;
      if (error != null && !teacherFailureRateLimited(error)) failure = error;
    }
    await _fetch(keepData: true);

    return failure;
  }

  Future<void> selectClass(String? classId) async {
    if (isClosed || classId == state.classId) return;
    emit(state.copyWith(classId: () => classId));
    await _fetch(keepData: true);
  }

  Future<void> _fetch({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final classId = state.classId;
    emit(state.copyWith(load: state.load.loading(keepData: keepData)));
    final (classes, alerts, insights) = await (
      _classes,
      _repo.studentAlerts(classId: classId),
      _repo.studentInsights(classId: classId),
    ).wait;
    // Lớp đã đổi trong lúc chờ → bỏ response cũ
    if (isClosed || seq != _seq) return;
    final failure = alerts.errorOrNull ?? insights.errorOrNull;
    final result = failure != null
        ? Result<TeacherStudentsData, Failure>.failure(failure)
        : Result<TeacherStudentsData, Failure>.success(
            TeacherStudentsData(
              classes: classes,
              groups: teacherGroupAlerts(alerts.valueOrNull!.items),
              insights: insights.valueOrNull!,
            ),
          );
    emit(state.copyWith(load: state.load.loaded(result)));
  }
}
