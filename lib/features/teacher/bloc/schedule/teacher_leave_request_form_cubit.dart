import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_submit_state.dart';

@immutable
class TeacherLeaveRequestFormState extends Equatable {
  const TeacherLeaveRequestFormState({
    this.sessions = const TeacherLoadState<List<TeacherOccurrence>>(),
    this.sessionId,
    this.substituteId,
    this.teachers = const [],
    this.sessionMissing = false,
    this.reasonMissing = false,
    this.submit = const TeacherSubmitState<void>(),
  });

  /// Buổi thật sắp tới để chọn.
  final TeacherLoadState<List<TeacherOccurrence>> sessions;
  final String? sessionId;
  final String? substituteId;

  /// Ứng viên dạy thay của lớp đang chọn: (teacher_id, tên); lỗi → rỗng.
  final List<(String, String)> teachers;
  final bool sessionMissing;
  final bool reasonMissing;
  final TeacherSubmitState<void> submit;

  /// Buổi đang chọn (null khi chưa chọn / không còn trong danh sách).
  TeacherOccurrence? get selected =>
      sessions.data?.where((s) => s.sessionId == sessionId).firstOrNull;

  TeacherLeaveRequestFormState copyWith({
    TeacherLoadState<List<TeacherOccurrence>>? sessions,
    String? Function()? sessionId,
    String? Function()? substituteId,
    List<(String, String)>? teachers,
    bool? sessionMissing,
    bool? reasonMissing,
    TeacherSubmitState<void>? submit,
  }) => TeacherLeaveRequestFormState(
    sessions: sessions ?? this.sessions,
    sessionId: sessionId == null ? this.sessionId : sessionId(),
    substituteId: substituteId == null ? this.substituteId : substituteId(),
    teachers: teachers ?? this.teachers,
    sessionMissing: sessionMissing ?? this.sessionMissing,
    reasonMissing: reasonMissing ?? this.reasonMissing,
    submit: submit ?? this.submit,
  );

  @override
  List<Object?> get props => [
    sessions,
    sessionId,
    substituteId,
    teachers,
    sessionMissing,
    reasonMissing,
    submit,
  ];
}

/// Form xin nghỉ: chọn buổi sắp tới, người dạy thay (GV khác của lớp), gửi
/// POST /me/leave-requests.
class TeacherLeaveRequestFormCubit extends Cubit<TeacherLeaveRequestFormState> {
  TeacherLeaveRequestFormCubit({
    required TeacherScheduleRepository schedule,
    required TeacherRequestsRepository requests,
    required Future<String> Function() currentUserId,
    String? initialSessionId,
  }) : _schedule = schedule,
       _requests = requests,
       _currentUserId = currentUserId,
       super(TeacherLeaveRequestFormState(sessionId: initialSessionId));

  final TeacherScheduleRepository _schedule;
  final TeacherRequestsRepository _requests;
  final Future<String> Function() _currentUserId;
  String? _teachersClassId;
  int _teachersSeq = 0;

  Future<void> loadSessions() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        sessions: const TeacherLoadState<List<TeacherOccurrence>>(
          status: TeacherLoadStatus.loading,
        ),
      ),
    );
    final result = await _schedule.upcomingSessions();
    if (isClosed) return;
    final sessions = result.valueOrNull;
    if (sessions == null) {
      emit(
        state.copyWith(
          sessions: TeacherLoadState<List<TeacherOccurrence>>(
            status: TeacherLoadStatus.failure,
            failure: result.errorOrNull,
          ),
        ),
      );
      return;
    }
    // Buổi chọn sẵn không còn trong danh sách → bỏ chọn
    final keep = sessions.any((s) => s.sessionId == state.sessionId);
    emit(
      state.copyWith(
        sessions: TeacherLoadState<List<TeacherOccurrence>>(
          status: TeacherLoadStatus.success,
          data: sessions,
          hasData: true,
        ),
        sessionId: keep ? null : () => null,
      ),
    );
    await _loadTeachers();
  }

  void selectSession(String? id) {
    if (isClosed) return;
    emit(
      state.copyWith(
        sessionId: () => id,
        sessionMissing: false,
        substituteId: () => null,
      ),
    );
    _loadTeachers();
  }

  void selectSubstitute(String? id) {
    if (isClosed) return;
    emit(state.copyWith(substituteId: () => id));
  }

  /// GV sửa lý do → bỏ báo lỗi thiếu lý do.
  void reasonEdited() {
    if (isClosed || !state.reasonMissing) return;
    emit(state.copyWith(reasonMissing: false));
  }

  /// Gửi đơn; thiếu buổi/lý do thì chỉ đánh dấu lỗi.
  Future<void> submit(String reason) async {
    if (isClosed || state.submit.isSubmitting) return;
    final input = TeacherLeaveRequestInput(
      sessionId: state.sessionId,
      reason: reason.trim(),
      substituteTeacherId: state.substituteId,
    );
    if (!input.isValid) {
      emit(
        state.copyWith(
          reasonMissing: input.reasonMissing,
          sessionMissing: input.sessionMissing,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        reasonMissing: false,
        submit: TeacherSubmitState.submitting<void>(),
      ),
    );
    final result = await _requests.createLeaveRequest(
      sessionId: input.sessionId!,
      reason: input.reason,
      substituteTeacherId: input.substituteTeacherId,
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

  // Ứng viên dạy thay: GV khác của lớp, bỏ chính mình (BE từ chối)
  Future<void> _loadTeachers() async {
    final classId = state.selected?.classId;
    if (classId == null || classId == _teachersClassId) return;
    _teachersClassId = classId;
    final seq = ++_teachersSeq;
    emit(state.copyWith(teachers: const []));
    List<(String, String)> teachers;
    try {
      final self = await _currentUserId();
      teachers =
          (await _schedule.classTeachers(
            classId,
            excludeId: self.isEmpty ? null : self,
          )).valueOrNull ??
          const [];
    } catch (_) {
      teachers = const [];
    }
    if (isClosed || seq != _teachersSeq) return;
    emit(state.copyWith(teachers: teachers));
  }
}
