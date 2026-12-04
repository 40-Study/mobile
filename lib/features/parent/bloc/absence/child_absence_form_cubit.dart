import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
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
    this.initialClassId,
    this.initialDate,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const ChildAbsenceFormState());

  final ChildAbsenceRepository _repository;
  final String childId;

  /// Buổi chọn sẵn (mở từ chi tiết buổi học); bỏ qua nếu đã huỷ/đã có đơn.
  final String? initialSessionId;

  /// Gợi ý từ ô vắng ở Chuyên cần: lớp + ngày (điểm danh không có session_id).
  final String? initialClassId;
  final DateTime? initialDate;
  final DateTime Function() _clock;
  int _request = 0;
  int _preview = 0;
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
    final all = sessionsResult.valueOrNull;
    if (all == null) {
      emit(
        state.copyWith(
          status: ChildAbsenceFormStatus.failure,
          loadFailure: () => sessionsResult.errorOrNull,
        ),
      );
      return;
    }
    var options = all;
    var selected = state.selectedSessionId;
    // Chọn sẵn 1 lần ở lần load đầu
    if (selected == null && !_initialApplied) {
      var initial = initialSessionId;
      if (initial == null && initialClassId != null && initialDate != null) {
        final hinted = await _hintedSession(all);
        if (isClosed || request != _request) return;
        if (hinted != null) {
          initial = hinted.id;
          if (!all.any((s) => s.id == hinted.id)) {
            options = [...all, hinted]..sort(_byStart);
          }
        }
      }
      if (options.any(
        (s) => s.id == initial && !s.isCancelled && !requested.contains(s.id),
      )) {
        selected = initial;
      }
    }
    _initialApplied = true;
    final now = _clock();
    // Chỉ xin phép được trước giờ bắt đầu (backend 422)
    final sessions = [
      for (final s in options)
        if (!s.hasStarted(now)) s,
    ];
    final previous = state.selectedSessionId;
    emit(
      state.copyWith(
        status: ChildAbsenceFormStatus.ready,
        sessions: sessions,
        requestedSessionIds: requested,
        // Bỏ chọn nếu buổi đã chọn không còn hợp lệ
        selectedSessionId: () =>
            sessions.any((s) => s.id == selected && !s.isCancelled) &&
                !requested.contains(selected)
            ? selected
            : null,
      ),
    );
    if (state.selectedSessionId != previous) {
      await _loadPreview(state.selectedSessionId);
    }
  }

  /// Cảnh báo nghỉ nhiều của buổi vừa chọn; lỗi preview thì bỏ qua (gửi
  /// confirm_warnings=false, server trả 409 kèm số liệu nếu có cảnh báo).
  Future<void> _loadPreview(String? sessionId) async {
    final request = ++_preview;
    emit(state.copyWith(stats: () => null));
    if (sessionId == null) return;
    final result = await _repository.preview(childId, sessionId);
    if (isClosed ||
        request != _preview ||
        state.selectedSessionId != sessionId) {
      return;
    }
    emit(state.copyWith(stats: () => result.valueOrNull?.stats));
  }

  static int _byStart(AbsenceSessionOption a, AbsenceSessionOption b) =>
      '${a.date.toIso8601String()} ${a.startTime}'.compareTo(
        '${b.date.toIso8601String()} ${b.startTime}',
      );

  /// Buổi khớp lớp + ngày: tìm trong danh sách, không có thì đọc chi tiết lớp.
  Future<AbsenceSessionOption?> _hintedSession(
    List<AbsenceSessionOption> options,
  ) async {
    final day = initialDate!;
    AbsenceSessionOption? match(Iterable<AbsenceSessionOption> list) {
      final sameDay = list.where(
        (s) =>
            s.classId == initialClassId &&
            s.date.year == day.year &&
            s.date.month == day.month &&
            s.date.day == day.day,
      );
      // Ưu tiên buổi chưa huỷ
      return sameDay.where((s) => !s.isCancelled).firstOrNull ??
          sameDay.firstOrNull;
    }

    final local = match(options);
    if (local != null) return local;
    final remote = await _repository.getClassSessions(childId, initialClassId!);
    return match(remote.valueOrNull ?? const []);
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
    final now = _clock();
    // Chỉ buổi trong danh sách, chưa huỷ, chưa tới giờ (có thể vừa tới giờ
    // khi sheet còn mở); null = bỏ chọn
    final selectable =
        sessionId == null ||
        state.sessions.any(
          (s) => s.id == sessionId && !s.isCancelled && !s.hasStarted(now),
        );
    if (isClosed ||
        state.isSubmitting ||
        !selectable ||
        state.requestedSessionIds.contains(sessionId)) {
      return;
    }
    final changed = sessionId != state.selectedSessionId;
    emit(
      state.copyWith(
        selectedSessionId: () => sessionId,
        submitFailure: () => null,
        submitStatus: ChildAbsenceSubmitStatus.idle,
      ),
    );
    if (changed) _loadPreview(sessionId);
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
      // Gửi rõ để server báo 409 khi có cảnh báo người dùng chưa thấy
      confirmWarnings: state.showsWarnings,
    );
    if (isClosed) return;
    result.when(
      success: (created) => emit(
        state.copyWith(
          submitStatus: ChildAbsenceSubmitStatus.success,
          created: () => created,
        ),
      ),
      failure: (error) {
        final failure = error.failure;
        emit(
          state.copyWith(
            submitStatus: ChildAbsenceSubmitStatus.failure,
            submitFailure: () => failure,
            // 409: hiện cảnh báo mới, không tự gửi lại
            stats: error.confirmStats == null ? null : () => error.confirmStats,
          ),
        );
        // Buổi vừa bắt đầu: tải lại để bỏ khỏi danh sách, giữ câu báo lỗi
        if (failure is ServerFailure &&
            failure.code == kErrSessionAlreadyStarted) {
          loadSessions();
        }
      },
    );
  }
}
