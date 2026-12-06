import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/schedule_api.dart';

enum TeacherAttendanceLoadStatus { loading, ready, failure }

/// Trạng thái gửi: lưu tạm trên máy khi mất mạng, gửi lại sau.
enum TeacherAttendanceSync { idle, offline, pending, failed }

/// Việc một lần cho UI (snackbar / sheet), phát qua [TeacherAttendanceState.effectSeq].
enum TeacherAttendanceEffect {
  none,

  /// Đã lưu lên server (có thay đổi).
  saved,

  /// Đã lưu tạm trên máy khi ngoại tuyến.
  localSaved,

  /// Người khác vừa lưu → hỏi rồi gọi `reloadAfterConflict`.
  conflict,
}

/// State màn điểm danh: bản đã lưu, nháp đang nhập và trạng thái gửi.
@immutable
class TeacherAttendanceState extends Equatable {
  const TeacherAttendanceState({
    this.loadStatus = TeacherAttendanceLoadStatus.loading,
    this.loaded = false,
    this.loadFailure,
    this.forbidden = false,
    this.students = const [],
    this.saved = const {},
    this.draft = const {},
    this.excused = const {},
    this.saving = false,
    this.touched = false,
    this.sync = TeacherAttendanceSync.idle,
    this.notStarted = false,
    this.startLabel = '',
    this.saveFailure,
    this.effect = TeacherAttendanceEffect.none,
    this.effectSeq = 0,
  });

  final TeacherAttendanceLoadStatus loadStatus;

  /// Đã tải thành công ít nhất một lần (tải lại giữ nội dung cũ).
  final bool loaded;
  final Failure? loadFailure;

  /// Không có quyền ghi điểm danh buổi này.
  final bool forbidden;
  final List<Map<String, dynamic>> students;
  final Map<String, TeacherSavedAttendance> saved;
  final Map<String, TeacherAttendanceEntry> draft;

  /// HS có đơn xin vắng đã duyệt → gợi ý "Có phép".
  final Set<String> excused;
  final bool saving;

  /// GV đã tự đổi (bỏ qua gợi ý Có phép lúc mở) → mới hỏi "chưa lưu".
  final bool touched;
  final TeacherAttendanceSync sync;

  /// Buổi chưa tới giờ: khoá lưu + hiện banner.
  final bool notStarted;

  /// "HH:mm" giờ VN cho banner chưa tới giờ.
  final String startLabel;

  /// Lỗi lần gửi gần nhất (hiện "chưa chắc đã lưu").
  final Failure? saveFailure;
  final TeacherAttendanceEffect effect;
  final int effectSeq;

  static String idOf(Map<String, dynamic> student) =>
      '${student['student_id']}';

  /// Dòng khác bản đã lưu (cần gửi).
  Map<String, TeacherAttendanceEntry> get changes =>
      teacherAttendanceChanges(draft, saved);

  bool get dirty => changes.isNotEmpty;

  int get unmarked => students.where((s) => !draft.containsKey(idOf(s))).length;

  int count(String status) =>
      students.where((s) => draft[idOf(s)]?.status == status).length;

  /// Rời màn không cần hỏi.
  bool get canLeave =>
      !saving && (!touched || !dirty || sync != TeacherAttendanceSync.idle);

  TeacherAttendanceState copyWith({
    TeacherAttendanceLoadStatus? loadStatus,
    bool? loaded,
    Failure? Function()? loadFailure,
    bool? forbidden,
    List<Map<String, dynamic>>? students,
    Map<String, TeacherSavedAttendance>? saved,
    Map<String, TeacherAttendanceEntry>? draft,
    Set<String>? excused,
    bool? saving,
    bool? touched,
    TeacherAttendanceSync? sync,
    bool? notStarted,
    String? startLabel,
    Failure? Function()? saveFailure,
    TeacherAttendanceEffect? effect,
  }) => TeacherAttendanceState(
    loadStatus: loadStatus ?? this.loadStatus,
    loaded: loaded ?? this.loaded,
    loadFailure: loadFailure == null ? this.loadFailure : loadFailure(),
    forbidden: forbidden ?? this.forbidden,
    students: students ?? this.students,
    saved: saved == null ? this.saved : Map.unmodifiable(saved),
    draft: draft == null ? this.draft : Map.unmodifiable(draft),
    excused: excused == null ? this.excused : Set.unmodifiable(excused),
    saving: saving ?? this.saving,
    touched: touched ?? this.touched,
    sync: sync ?? this.sync,
    notStarted: notStarted ?? this.notStarted,
    startLabel: startLabel ?? this.startLabel,
    saveFailure: saveFailure == null ? this.saveFailure : saveFailure(),
    effect: effect ?? TeacherAttendanceEffect.none,
    effectSeq: effect == null || effect == TeacherAttendanceEffect.none
        ? effectSeq
        : effectSeq + 1,
  );

  @override
  List<Object?> get props => [
    loadStatus,
    loaded,
    loadFailure,
    forbidden,
    students,
    saved,
    draft,
    excused,
    saving,
    touched,
    sync,
    notStarted,
    startLabel,
    saveFailure,
    effect,
    effectSeq,
  ];
}

/// Dòng nháp khác bản đã lưu (status hoặc ghi chú).
Map<String, TeacherAttendanceEntry> teacherAttendanceChanges(
  Map<String, TeacherAttendanceEntry> draft,
  Map<String, TeacherSavedAttendance> saved,
) => {
  for (final e in draft.entries)
    if (saved[e.key]?.status != e.value.status ||
        (saved[e.key]?.note ?? '') != e.value.note)
      e.key: e.value,
};
