import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_attendance_state.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export 'teacher_attendance_state.dart';

/// Tạo Timer (test truyền bản giả để chạy callback bằng tay).
typedef TeacherTimerFactory =
    Timer Function(Duration duration, void Function() callback);

/// Điểm danh một buổi: nháp trên máy, gửi bulk/PUT, lưu tạm + tự gửi lại khi
/// mất mạng, conflict (409) và buổi chưa tới giờ (422).
class TeacherAttendanceCubit extends Cubit<TeacherAttendanceState> {
  TeacherAttendanceCubit({
    required TeacherScheduleRepository repository,
    required this.classId,
    required this.sessionId,
    TeacherAttendanceDraftStore draftStore =
        const TeacherAttendanceDraftStore(),
    Duration retryEvery = const Duration(seconds: 30),
    DateTime Function() now = DateTime.now,
    TeacherTimerFactory timer = Timer.new,
  }) : _repository = repository,
       _draftStore = draftStore,
       _retryEvery = retryEvery,
       _now = now,
       _timer = timer,
       super(const TeacherAttendanceState());

  final TeacherScheduleRepository _repository;
  final String classId;
  final String sessionId;
  final TeacherAttendanceDraftStore _draftStore;
  final Duration _retryEvery;
  final DateTime Function() _now;
  final TeacherTimerFactory _timer;
  Timer? _retry;
  int _loadSeq = 0;

  // Có bản nháp trên máy → cần xoá sau khi gửi xong
  bool _hasLocal = false;

  /// Tải (lại) buổi; tải lại giữ nội dung cũ tới khi có kết quả.
  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_loadSeq;
    emit(state.copyWith(loadStatus: TeacherAttendanceLoadStatus.loading));
    final result = await _repository.attendanceSheet(
      classId: classId,
      sessionId: sessionId,
    );
    if (isClosed || seq != _loadSeq) return;
    final sheet = result.valueOrNull;
    if (sheet == null) {
      emit(
        state.copyWith(
          loadStatus: TeacherAttendanceLoadStatus.failure,
          loadFailure: () => result.errorOrNull,
          forbidden: false,
        ),
      );
      return;
    }
    // Giờ bắt đầu theo giờ VN; chi tiết buổi lỗi thì giữ banner cũ
    var startLabel = state.startLabel;
    var notStarted = state.notStarted;
    final session = sheet.session;
    if (session != null) {
      final date = DateTime.tryParse('${session['date']}');
      final start = teacherTime(session['start_time']);
      final startsAt = date == null || start.isEmpty
          ? null
          : teacherAt(date, start);
      startLabel = start;
      notStarted = startsAt != null && _now().isBefore(startsAt);
    }
    if (!sheet.canMark) {
      emit(
        state.copyWith(
          loadStatus: TeacherAttendanceLoadStatus.failure,
          loadFailure: () => null,
          forbidden: true,
          startLabel: startLabel,
          notStarted: notStarted,
        ),
      );
      return;
    }
    final draft = <String, TeacherAttendanceEntry>{
      for (final e in sheet.saved.entries)
        e.key: (status: e.value.status, note: e.value.note),
    };
    for (final s in sheet.students) {
      final id = TeacherAttendanceState.idOf(s);
      if (!draft.containsKey(id) && sheet.excused.contains(id)) {
        draft[id] = (status: 'excused', note: '');
      }
    }
    // Nháp lưu tạm từ lần mất mạng trước → khôi phục rồi gửi lại
    final local = await _draftStore.read(sessionId);
    if (isClosed || seq != _loadSeq) return;
    final restore = local != null && local.isNotEmpty;
    if (restore) {
      _hasLocal = true;
      draft.addAll(local);
    }
    emit(
      state.copyWith(
        loadStatus: TeacherAttendanceLoadStatus.ready,
        loaded: true,
        loadFailure: () => null,
        forbidden: false,
        students: sheet.students,
        saved: sheet.saved,
        draft: draft,
        excused: sheet.excused,
        startLabel: startLabel,
        notStarted: notStarted,
        sync: restore ? TeacherAttendanceSync.pending : null,
      ),
    );
    if (restore) _scheduleRetry(immediate: true);
  }

  /// Đặt trạng thái + ghi chú cho một HS.
  void mark(String id, String status, String note) {
    if (isClosed) return;
    emit(
      state.copyWith(
        draft: {...state.draft, id: (status: status, note: note)},
        touched: true,
      ),
    );
    if (state.sync == TeacherAttendanceSync.pending ||
        state.sync == TeacherAttendanceSync.failed) {
      // Sửa khi đang chờ gửi → cập nhật bản lưu tạm
      _hasLocal = true;
      unawaited(_draftStore.write(sessionId, state.changes));
    }
  }

  /// "Cả lớp có mặt": chỉ đặt cho HS chưa điểm; trả số HS được đặt.
  int markAllPresent() {
    if (isClosed) return 0;
    final targets = [
      for (final s in state.students)
        if (!state.draft.containsKey(TeacherAttendanceState.idOf(s)))
          TeacherAttendanceState.idOf(s),
    ];
    emit(
      state.copyWith(
        draft: {
          ...state.draft,
          for (final id in targets) id: (status: 'present', note: ''),
        },
        touched: true,
      ),
    );
    return targets.length;
  }

  /// Đặt cả lớp một trạng thái (giữ ghi chú).
  void markAll(String status) {
    if (isClosed) return;
    final draft = Map.of(state.draft);
    for (final s in state.students) {
      final id = TeacherAttendanceState.idOf(s);
      draft[id] = (status: status, note: draft[id]?.note ?? '');
    }
    emit(state.copyWith(draft: draft, touched: true));
  }

  /// Bỏ nháp, quay về bản đã lưu.
  void discardChanges() {
    if (isClosed) return;
    emit(
      state.copyWith(
        draft: {
          for (final e in state.saved.entries)
            e.key: (status: e.value.status, note: e.value.note),
        },
      ),
    );
  }

  /// Nút Lưu: ngoại tuyến thì lưu tạm trên máy và hẹn gửi lại.
  Future<void> save() async {
    if (isClosed) return;
    if (state.sync == TeacherAttendanceSync.offline) {
      final ok = await _draftStore.write(sessionId, state.changes);
      _hasLocal = _hasLocal || ok;
      if (isClosed) return;
      emit(
        state.copyWith(
          sync: TeacherAttendanceSync.pending,
          effect: ok ? TeacherAttendanceEffect.localSaved : null,
        ),
      );
      _scheduleRetry();
      return;
    }
    await _send();
  }

  /// Gửi lại (nút "Thử lại"): luôn đọc bản mới nhất trước.
  Future<void> retry() => _send(fromRetry: true);

  /// Sau conflict: bỏ nháp trên máy rồi tải bản mới nhất.
  Future<void> reloadAfterConflict() async {
    if (_hasLocal) {
      await _draftStore.clear(sessionId);
      _hasLocal = false;
    }
    if (isClosed) return;
    await load();
  }

  void _scheduleRetry({bool immediate = false}) {
    _retry?.cancel();
    if (isClosed) return;
    _retry = _timer(
      immediate ? Duration.zero : _retryEvery,
      () => unawaited(_send(fromRetry: true)),
    );
  }

  /// Tạo mới qua bulk, sửa qua PUT; retry luôn GET trước.
  Future<void> _send({bool fromRetry = false}) async {
    if (state.saving || isClosed) return;
    emit(state.copyWith(saving: true, saveFailure: () => null));
    if (fromRetry) {
      final fresh = await _repository.sessionAttendances(sessionId);
      if (isClosed) return;
      final failure = fresh.errorOrNull;
      if (failure != null) return _fail(failure);
      // Chỉ thay bản đã lưu; nháp đang nhập giữ nguyên
      emit(state.copyWith(saved: fresh.valueOrNull));
    }
    final saved = state.saved;
    final ids = state.students.map(TeacherAttendanceState.idOf).toSet();
    final changes = Map.of(state.changes)
      ..removeWhere((id, _) => !ids.contains(id));
    if (changes.isNotEmpty) {
      final result = await _repository.saveAttendances(
        sessionId,
        creates: {
          for (final e in changes.entries)
            if (saved[e.key] == null) e.key: e.value,
        },
        updates: {
          for (final e in changes.entries)
            if (saved[e.key]?.id != null)
              e.key: (id: saved[e.key]!.id!, entry: e.value),
        },
      );
      if (isClosed) return;
      final failure = result.errorOrNull;
      if (failure != null) return _fail(failure);
    }
    if (_hasLocal) {
      await _draftStore.clear(sessionId);
      _hasLocal = false;
    }
    // Luôn đọc lại từ server sau khi ghi, không tự suy ra kết quả
    final fresh = await _repository.sessionAttendances(sessionId);
    if (isClosed) return;
    final rows = fresh.valueOrNull;
    if (rows == null) return _fail(fresh.errorOrNull!);
    _retry?.cancel();
    emit(
      state.copyWith(
        saved: rows,
        draft: {
          ...state.draft,
          for (final e in rows.entries)
            e.key: (status: e.value.status, note: e.value.note),
        },
        sync: TeacherAttendanceSync.idle,
        touched: false,
        saving: false,
        effect: changes.isNotEmpty ? TeacherAttendanceEffect.saved : null,
      ),
    );
  }

  Future<void> _fail(Failure failure) async {
    if (teacherIsNetworkFailure(failure)) {
      // Mất mạng: lưu tạm trên máy, hẹn gửi lại
      final stored = await _draftStore.write(sessionId, state.changes);
      _hasLocal = _hasLocal || stored;
      if (isClosed) return;
      emit(
        state.copyWith(
          saving: false,
          sync: stored
              ? TeacherAttendanceSync.pending
              : TeacherAttendanceSync.offline,
          saveFailure: () => stored ? null : failure,
        ),
      );
      _scheduleRetry();
    } else if (teacherIsAttendanceConflictFailure(failure)) {
      // Người khác đã lưu: không ghi đè ngầm
      emit(
        state.copyWith(
          saving: false,
          sync: TeacherAttendanceSync.idle,
          effect: TeacherAttendanceEffect.conflict,
        ),
      );
    } else if (teacherIsSessionNotStartedFailure(failure)) {
      emit(
        state.copyWith(
          saving: false,
          notStarted: true,
          sync: TeacherAttendanceSync.idle,
        ),
      );
    } else {
      emit(
        state.copyWith(
          saving: false,
          saveFailure: () => failure,
          sync: state.sync == TeacherAttendanceSync.pending
              ? TeacherAttendanceSync.failed
              : null,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _retry?.cancel();
    return super.close();
  }
}
