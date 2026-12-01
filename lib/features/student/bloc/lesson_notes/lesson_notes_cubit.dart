import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/course/repository/note_repository.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_state.dart';

export 'lesson_notes_state.dart';

/// Ghi chú của user trong một bài học (`/lessons/:id/notes`).
class LessonNotesCubit extends Cubit<LessonNotesState> {
  LessonNotesCubit(this._repository, this._lessonId)
    : super(const LessonNotesState());

  final NoteRepository _repository;
  final String _lessonId;
  int _loadToken = 0;

  /// Tăng mỗi lần ghi thành công; GET bắt đầu trước đó coi như cũ
  int _writeRevision = 0;

  Future<void> load() async {
    final token = ++_loadToken;
    final revision = _writeRevision;
    // Đã có list thì giữ nguyên khi reload sau khi ghi
    if (state.status != LessonNotesStatus.success) {
      emit(
        state.copyWith(status: LessonNotesStatus.loading, failure: () => null),
      );
    }
    final result = await _repository.getLessonNotes(_lessonId);
    // Bỏ response cũ khi đã reload
    if (isClosed || token != _loadToken) return;
    // Có ghi thành công trong lúc GET chạy → tải lại để không ghi đè
    if (revision != _writeRevision) return load();
    result.when(
      success: (notes) =>
          emit(state.copyWith(status: LessonNotesStatus.success, notes: notes)),
      failure: (failure) => emit(
        state.copyWith(
          status: LessonNotesStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> create(String content, {int? timestampSeconds}) async {
    final text = content.trim();
    if (state.isCreating || !_isValid(text)) return;
    emit(state.copyWith(isCreating: true));
    final result = await _repository.createNote(
      _lessonId,
      content: text,
      timestampSeconds: timestampSeconds ?? 0,
    );
    if (isClosed) return;
    result.when(
      success: (note) => _finish(
        LessonNotesAction.created,
        note.id,
        notes: [note, ...state.notes.where((n) => n.id != note.id)],
        clear: (s) => s.copyWith(isCreating: false),
      ),
      failure: (failure) => _finish(
        LessonNotesAction.created,
        null,
        failure: failure,
        clear: (s) => s.copyWith(isCreating: false),
      ),
    );
  }

  Future<void> update(String id, String content) async {
    final text = content.trim();
    if (state.savingId != null || state.deletingId == id || !_isValid(text)) {
      return;
    }
    emit(state.copyWith(savingId: () => id));
    final result = await _repository.updateNote(id, content: text);
    if (isClosed) return;
    result.when(
      success: (note) => _finish(
        LessonNotesAction.updated,
        id,
        notes: [for (final n in state.notes) n.id == id ? note : n],
        clear: (s) => s.copyWith(savingId: () => null),
      ),
      failure: (failure) => _finish(
        LessonNotesAction.updated,
        id,
        failure: failure,
        clear: (s) => s.copyWith(savingId: () => null),
      ),
    );
  }

  Future<void> delete(String id) async {
    if (state.deletingId != null || state.savingId == id) return;
    emit(state.copyWith(deletingId: () => id));
    final result = await _repository.deleteNote(id);
    if (isClosed) return;
    result.when(
      success: (_) => _finish(
        LessonNotesAction.deleted,
        id,
        notes: state.notes.where((n) => n.id != id).toList(),
        clear: (s) => s.copyWith(deletingId: () => null),
      ),
      failure: (failure) => _finish(
        LessonNotesAction.deleted,
        id,
        failure: failure,
        clear: (s) => s.copyWith(deletingId: () => null),
      ),
    );
  }

  bool _isValid(String text) => text.isNotEmpty && !isLessonNoteTooLong(text);

  void _finish(
    LessonNotesAction action,
    String? noteId, {
    required LessonNotesState Function(LessonNotesState) clear,
    List<LessonNote>? notes,
    Failure? failure,
  }) {
    if (failure == null) _writeRevision++;
    emit(
      clear(state).copyWith(
        notes: notes,
        actionSeq: state.actionSeq + 1,
        lastAction: () => action,
        lastActionNoteId: () => noteId,
        actionFailure: () => failure,
      ),
    );
  }
}
