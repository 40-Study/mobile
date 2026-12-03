import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';

enum ParentEvalDetailStatus { initial, loading, success, failure }

enum ParentEvalNoteStatus { idle, saving, saved, failure }

/// Backend chặn tạo lại: vừa phân tích xong (60s) hoặc vượt 15 lần/phút.
const kParentEvalRegenerateLimitCodes = {
  'EVAL_REGENERATE_COOLDOWN',
  'RATE_LIMITED',
};

/// Giới hạn ghi chú theo backend (`sessionEvalParentNoteMaxRunes`).
const kParentEvalNoteMaxLength = 500;

@immutable
class ParentEvalDetailState extends Equatable {
  const ParentEvalDetailState({
    this.status = ParentEvalDetailStatus.initial,
    this.detail,
    this.failure,
    this.noteStatus = ParentEvalNoteStatus.idle,
    this.noteFailure,
    this.regenerating = false,
    this.regenerateFailure,
    this.regenerateLimited = false,
    this.regenerateSucceeded = 0,
  });

  final ParentEvalDetailStatus status;
  final ParentSessionEvaluationDetail? detail;
  final Failure? failure;
  final ParentEvalNoteStatus noteStatus;
  final Failure? noteFailure;
  final bool regenerating;
  final Failure? regenerateFailure;

  /// Đã chạm giới hạn tạo lại → nút tắt tới khi mở lại màn.
  final bool regenerateLimited;

  /// Tăng mỗi lần tạo lại xong để UI báo một lần.
  final int regenerateSucceeded;

  ParentEvalDetailState copyWith({
    ParentEvalDetailStatus? status,
    ParentSessionEvaluationDetail? detail,
    Failure? Function()? failure,
    ParentEvalNoteStatus? noteStatus,
    Failure? Function()? noteFailure,
    bool? regenerating,
    Failure? Function()? regenerateFailure,
    bool? regenerateLimited,
    int? regenerateSucceeded,
  }) => ParentEvalDetailState(
    status: status ?? this.status,
    detail: detail ?? this.detail,
    failure: failure != null ? failure() : this.failure,
    noteStatus: noteStatus ?? this.noteStatus,
    noteFailure: noteFailure != null ? noteFailure() : this.noteFailure,
    regenerating: regenerating ?? this.regenerating,
    regenerateFailure: regenerateFailure != null
        ? regenerateFailure()
        : this.regenerateFailure,
    regenerateLimited: regenerateLimited ?? this.regenerateLimited,
    regenerateSucceeded: regenerateSucceeded ?? this.regenerateSucceeded,
  );

  @override
  List<Object?> get props => [
    status,
    detail,
    failure,
    noteStatus,
    noteFailure,
    regenerating,
    regenerateFailure,
    regenerateLimited,
    regenerateSucceeded,
  ];
}

/// Chi tiết phiếu đánh giá (màn 25): ghi chú phụ huynh + tạo lại bằng AI.
class ParentSessionEvaluationDetailCubit extends Cubit<ParentEvalDetailState> {
  ParentSessionEvaluationDetailCubit(
    this._repository, {
    required String childId,
    required String evaluationId,
  }) : _childId = childId,
       _evalId = evaluationId,
       super(const ParentEvalDetailState());

  final ParentChildSessionsRepository _repository;
  final String _childId;
  final String _evalId;
  int _loadId = 0;

  Future<void> load() async {
    final id = ++_loadId;
    emit(
      state.copyWith(
        status: state.detail == null
            ? ParentEvalDetailStatus.loading
            : state.status,
        failure: () => null,
      ),
    );
    final result = await _repository.getEvaluation(_childId, _evalId);
    if (isClosed || id != _loadId) return;
    result.when(
      success: (d) => emit(
        state.copyWith(status: ParentEvalDetailStatus.success, detail: d),
      ),
      failure: (f) => emit(
        state.copyWith(
          status: state.detail == null
              ? ParentEvalDetailStatus.failure
              : ParentEvalDetailStatus.success,
          failure: () => f,
        ),
      ),
    );
  }

  /// Bản ghi chú chờ lưu khi request trước chưa xong (chỉ giữ bản mới nhất).
  String? _queuedNote;
  bool _savingNote = false;

  /// Lưu khi rời ô; trùng ghi chú đang có thì bỏ qua. Đang lưu thì xếp hàng
  /// bản mới nhất, lưu tiếp khi lần trước xong (kể cả khi màn đã đóng).
  Future<void> saveNote(String raw) async {
    if (state.detail == null) return;
    if (_savingNote) {
      _queuedNote = raw;
      return;
    }
    _savingNote = true;
    try {
      String? next = raw;
      while (next != null) {
        final note = next.trim();
        next = null;
        await _saveOnce(note);
        next = _queuedNote;
        _queuedNote = null;
      }
    } finally {
      _savingNote = false;
    }
  }

  Future<void> _saveOnce(String note) async {
    final saved = state.detail?.evaluation.parentNote ?? '';
    if (note == saved) return;
    if (note.runes.length > kParentEvalNoteMaxLength) {
      if (!isClosed) {
        emit(
          state.copyWith(
            noteStatus: ParentEvalNoteStatus.failure,
            noteFailure: () => const ServerFailure(code: 'ERR_NOTE_TOO_LONG'),
          ),
        );
      }
      return;
    }
    // Màn đã đóng (lưu lúc dispose) → vẫn gửi, chỉ bỏ emit
    if (!isClosed) {
      emit(
        state.copyWith(
          noteStatus: ParentEvalNoteStatus.saving,
          noteFailure: () => null,
        ),
      );
    }
    final result = await _repository.saveNote(_childId, _evalId, note);
    if (isClosed) return;
    result.when(
      success: (d) => emit(
        state.copyWith(detail: d, noteStatus: ParentEvalNoteStatus.saved),
      ),
      failure: (f) => emit(
        state.copyWith(
          noteStatus: ParentEvalNoteStatus.failure,
          noteFailure: () => f,
        ),
      ),
    );
  }

  Future<void> regenerate() async {
    // Prevent duplicate request
    if (state.detail == null || state.regenerating || state.regenerateLimited) {
      return;
    }
    // Chặn load cũ ghi đè kết quả mới
    _loadId++;
    emit(state.copyWith(regenerating: true, regenerateFailure: () => null));
    final result = await _repository.regenerate(_childId, _evalId);
    if (isClosed) return;
    result.when(
      success: (d) => emit(
        state.copyWith(
          detail: d,
          regenerating: false,
          regenerateSucceeded: state.regenerateSucceeded + 1,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          regenerating: false,
          regenerateFailure: () => f,
          regenerateLimited:
              f is ServerFailure &&
              (kParentEvalRegenerateLimitCodes.contains(f.code) ||
                  f.statusCode == 429),
        ),
      ),
    );
  }
}
