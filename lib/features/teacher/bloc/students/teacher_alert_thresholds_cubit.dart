import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';

@immutable
class TeacherAlertThresholdsState extends Equatable {
  const TeacherAlertThresholdsState({
    this.scope = TeacherThresholdScope.teacher,
    this.classId,
    this.studentId,
    this.studentName = '',
    this.classes,
    this.data,
    this.failure,
    this.loading = false,
    this.saving = false,
  });

  final TeacherThresholdScope scope;
  final String? classId;
  final String? studentId;
  final String studentName;

  /// Lớp quản lý được; null = đang tải (lỗi coi như rỗng).
  final List<TeacherClassData>? classes;

  /// Ngưỡng của cấp đang chọn; null khi chưa đủ lớp/học viên hoặc lỗi.
  final TeacherAlertThresholds? data;

  /// Lỗi tải ngưỡng (hiện TeacherErrorView).
  final Failure? failure;
  final bool loading;
  final bool saving;

  /// Đủ tham số để gọi ngưỡng của cấp.
  bool get ready => switch (scope) {
    TeacherThresholdScope.teacher => true,
    TeacherThresholdScope.classScope => classId != null,
    TeacherThresholdScope.student => classId != null && studentId != null,
  };

  String get path =>
      teacherThresholdPath(scope, classId: classId, studentId: studentId);

  TeacherAlertThresholdsState copyWith({
    TeacherThresholdScope? scope,
    String? Function()? classId,
    String? Function()? studentId,
    String? studentName,
    List<TeacherClassData>? classes,
    TeacherAlertThresholds? Function()? data,
    Failure? Function()? failure,
    bool? loading,
    bool? saving,
  }) => TeacherAlertThresholdsState(
    scope: scope ?? this.scope,
    classId: classId == null ? this.classId : classId(),
    studentId: studentId == null ? this.studentId : studentId(),
    studentName: studentName ?? this.studentName,
    classes: classes ?? this.classes,
    data: data == null ? this.data : data(),
    failure: failure == null ? this.failure : failure(),
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
  );

  @override
  List<Object?> get props => [
    scope,
    classId,
    studentId,
    studentName,
    classes,
    data,
    failure,
    loading,
    saving,
  ];
}

/// Ngưỡng cảnh báo 3 cấp. Đổi là PUT ngay (ghi thay cả dòng của cấp), cập
/// nhật lạc quan, lỗi thì trả lại giá trị cũ.
class TeacherAlertThresholdsCubit extends Cubit<TeacherAlertThresholdsState> {
  TeacherAlertThresholdsCubit({
    required TeacherInsightsRepository insights,
    String? classId,
    String? studentId,
  }) : _repo = insights,
       super(
         TeacherAlertThresholdsState(
           scope: studentId != null && classId != null
               ? TeacherThresholdScope.student
               : TeacherThresholdScope.teacher,
           classId: classId,
           studentId: studentId,
         ),
       );

  final TeacherInsightsRepository _repo;
  final _students = <String, Future<ApiResult<List<TeacherStudentInsight>>>>{};
  int _request = 0;

  /// Tải lớp (một lần) + ngưỡng của cấp hiện tại.
  Future<void> start() async {
    await Future.wait([_loadClasses(), load()]);
  }

  Future<void> _loadClasses() async {
    final result = await _repo.managedClasses();
    if (isClosed) return;
    emit(
      state.copyWith(classes: result.valueOrNull ?? const <TeacherClassData>[]),
    );
  }

  /// Tải ngưỡng của cấp hiện tại; chưa đủ tham số thì xoá dữ liệu.
  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    if (!state.ready) {
      emit(
        state.copyWith(data: () => null, failure: () => null, loading: false),
      );
      return;
    }
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repo.thresholds(state.path);
    if (isClosed || request != _request) return;
    emit(
      result.when(
        success: (data) => state.copyWith(data: () => data, loading: false),
        failure: (failure) => state.copyWith(
          data: () => null,
          failure: () => failure,
          loading: false,
        ),
      ),
    );
  }

  Future<void> setScope(TeacherThresholdScope scope) {
    if (isClosed) return Future.value();
    emit(state.copyWith(scope: scope));

    return load();
  }

  Future<void> setClass(String classId) {
    if (isClosed || classId == state.classId) return Future.value();
    emit(
      state.copyWith(
        classId: () => classId,
        studentId: () => null,
        studentName: '',
      ),
    );

    return load();
  }

  Future<void> setStudent(String studentId, String name) {
    if (isClosed) return Future.value();
    emit(state.copyWith(studentId: () => studentId, studentName: name));

    return load();
  }

  /// Học viên của lớp cho ô chọn (cache theo lớp; lỗi thì bỏ cache để thử
  /// lại được).
  Future<ApiResult<List<TeacherStudentInsight>>> students(String classId) =>
      _students[classId] ??= _repo.studentInsights(classId: classId).then((r) {
        if (!r.isSuccess) _students.remove(classId);
        return r;
      });

  /// Cập nhật lạc quan rồi PUT đủ values của cấp; lỗi → trả lại giá trị cũ
  /// (chỉ khi vẫn ở cấp đó). Trả lỗi để màn báo; null khi thành công/bỏ qua.
  Future<Failure?> apply(Map<String, Object> changes) async {
    final old = state.data;
    if (isClosed || old == null || state.saving) return null;
    var next = old;
    for (final e in changes.entries) {
      next = next.withValue(e.key, e.value);
    }
    final path = state.path;
    emit(state.copyWith(data: () => next, saving: true));
    final result = await _repo.saveThresholds(path, next.values);
    if (isClosed) return result.errorOrNull;
    final same = path == state.path;
    emit(
      result.when(
        success: (saved) => same
            ? state.copyWith(data: () => saved, saving: false)
            : state.copyWith(saving: false),
        failure: (_) => same
            ? state.copyWith(data: () => old, saving: false)
            : state.copyWith(saving: false),
      ),
    );

    return result.errorOrNull;
  }

  /// "Về mặc định": DELETE dòng của cấp lớp/học viên.
  Future<Failure?> reset() async {
    if (isClosed || state.saving || state.data == null) return null;
    final path = state.path;
    emit(state.copyWith(saving: true));
    final result = await _repo.resetThresholds(path);
    if (isClosed) return result.errorOrNull;
    final saved = result.valueOrNull;
    emit(
      saved != null && path == state.path
          ? state.copyWith(data: () => saved, saving: false)
          : state.copyWith(saving: false),
    );

    return result.errorOrNull;
  }
}
