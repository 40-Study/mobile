import 'package:bloc/bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/absence/child_absence_form_state.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';

export 'child_absence_form_state.dart';

class ChildAbsenceFormCubit extends Cubit<ChildAbsenceFormState> {
  ChildAbsenceFormCubit(
    this._repository, {
    required this.childId,
    this.initialSessionId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const ChildAbsenceFormState());

  final ChildAbsenceRepository _repository;
  final String childId;

  /// Buổi chọn sẵn (mở từ chi tiết buổi học); bỏ qua nếu đã qua/đã có đơn.
  final String? initialSessionId;
  final DateTime Function() _clock;
  int _request = 0;
  bool _initialApplied = false;

  Future<void> loadSessions() async {
    if (isClosed) return;
    final request = ++_request;
    emit(
      state.copyWith(
        status: ChildAbsenceFormStatus.loading,
        loadFailure: () => null,
      ),
    );
    final results = await Future.wait([
      _repository.getSessionOptions(childId),
      _activeSessionIds(),
    ]);
    if (isClosed || request != _request) return;
    final sessionsResult = results[0] as ApiResult<List<AbsenceSessionOption>>;
    final requested = results[1] as Set<String>;
    sessionsResult.when(
      success: (all) {
        final now = _clock();
        final sessions = [
          for (final s in all) s.copyWith(isPast: s.hasStarted(now)),
        ];
        var selected = state.selectedSessionId;
        // Chọn sẵn 1 lần ở lần load đầu, chỉ buổi chưa diễn ra
        if (selected == null && !_initialApplied) {
          final initial = initialSessionId;
          if (sessions.any((s) => s.id == initial && !s.isPast)) {
            selected = initial;
          }
        }
        _initialApplied = true;
        emit(
          state.copyWith(
            status: ChildAbsenceFormStatus.ready,
            sessions: sessions,
            requestedSessionIds: requested,
            // Bỏ chọn nếu buổi đã chọn không còn hợp lệ
            selectedSessionId: () =>
                sessions.any((s) => s.id == selected) &&
                    !requested.contains(selected)
                ? selected
                : null,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: ChildAbsenceFormStatus.failure,
          loadFailure: () => failure,
        ),
      ),
    );
  }

  /// Buổi đã có đơn pending/approved; lỗi thì bỏ qua (backend vẫn chặn 409).
  Future<Set<String>> _activeSessionIds() async {
    final results = await Future.wait([
      for (final status in const [
        AbsenceRequestStatus.pending,
        AbsenceRequestStatus.approved,
      ])
        _repository.getRequests(childId, pageSize: 50, status: status),
    ]);
    return {
      for (final result in results)
        ...?result.valueOrNull?.items.map((r) => r.sessionId),
    };
  }

  void selectSession(String? sessionId) {
    if (isClosed ||
        state.isSubmitting ||
        state.requestedSessionIds.contains(sessionId)) {
      return;
    }
    emit(
      state.copyWith(
        selectedSessionId: () => sessionId,
        submitFailure: () => null,
        submitStatus: ChildAbsenceSubmitStatus.idle,
      ),
    );
  }

  Future<void> submit(String reason) async {
    final sessionId = state.selectedSessionId;
    final trimmed = reason.trim();
    // Chống gửi lặp + input chưa hợp lệ
    if (isClosed ||
        state.isSubmitting ||
        state.submitStatus == ChildAbsenceSubmitStatus.success ||
        sessionId == null ||
        trimmed.isEmpty ||
        trimmed.length > kAbsenceReasonMaxLength) {
      return;
    }
    emit(
      state.copyWith(
        submitStatus: ChildAbsenceSubmitStatus.submitting,
        submitFailure: () => null,
      ),
    );
    final result = await _repository.createRequest(
      childId,
      sessionId: sessionId,
      reason: trimmed,
    );
    if (isClosed) return;
    result.when(
      success: (created) => emit(
        state.copyWith(
          submitStatus: ChildAbsenceSubmitStatus.success,
          created: () => created,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          submitStatus: ChildAbsenceSubmitStatus.failure,
          submitFailure: () => failure,
        ),
      ),
    );
  }
}
