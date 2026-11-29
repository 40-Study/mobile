import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/lesson_note.dart';

enum LessonNotesStatus { initial, loading, success, failure }

/// Thao tác ghi vừa kết thúc, UI nghe `actionSeq` để hiện snackbar/đóng form.
enum LessonNotesAction { created, updated, deleted }

@immutable
class LessonNotesState extends Equatable {
  const LessonNotesState({
    this.status = LessonNotesStatus.initial,
    this.notes = const [],
    this.failure,
    this.isCreating = false,
    this.savingId,
    this.deletingId,
    this.actionSeq = 0,
    this.lastAction,
    this.lastActionNoteId,
    this.actionFailure,
  });

  final LessonNotesStatus status;
  final List<LessonNote> notes;

  /// Lỗi tải list.
  final Failure? failure;
  final bool isCreating;

  /// Id ghi chú đang lưu sửa / đang xoá, chặn bấm lặp.
  final String? savingId;
  final String? deletingId;

  /// Tăng mỗi lần một thao tác ghi kết thúc (thành công hoặc lỗi).
  final int actionSeq;
  final LessonNotesAction? lastAction;
  final String? lastActionNoteId;

  /// Lỗi của thao tác ghi gần nhất, null nếu thành công.
  final Failure? actionFailure;

  bool get isBusy => isCreating || savingId != null || deletingId != null;

  LessonNotesState copyWith({
    LessonNotesStatus? status,
    List<LessonNote>? notes,
    Failure? Function()? failure,
    bool? isCreating,
    String? Function()? savingId,
    String? Function()? deletingId,
    int? actionSeq,
    LessonNotesAction? Function()? lastAction,
    String? Function()? lastActionNoteId,
    Failure? Function()? actionFailure,
  }) {
    return LessonNotesState(
      status: status ?? this.status,
      notes: notes != null ? List.unmodifiable(notes) : this.notes,
      failure: failure != null ? failure() : this.failure,
      isCreating: isCreating ?? this.isCreating,
      savingId: savingId != null ? savingId() : this.savingId,
      deletingId: deletingId != null ? deletingId() : this.deletingId,
      actionSeq: actionSeq ?? this.actionSeq,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
      lastActionNoteId: lastActionNoteId != null
          ? lastActionNoteId()
          : this.lastActionNoteId,
      actionFailure: actionFailure != null
          ? actionFailure()
          : this.actionFailure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    List.of(notes),
    failure,
    isCreating,
    savingId,
    deletingId,
    actionSeq,
    lastAction,
    lastActionNoteId,
    actionFailure,
  ];
}
