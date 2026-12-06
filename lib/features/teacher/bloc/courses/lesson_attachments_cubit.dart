import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

/// Một lượt tải lên đang chạy hoặc đã lỗi (hiện thành dòng trong danh sách).
@immutable
class TeacherAttachmentUpload extends Equatable {
  const TeacherAttachmentUpload({
    required this.key,
    required this.fileName,
    required this.size,
    this.sent = 0,
    this.total = 0,
    this.issue,
    this.failure,
  });

  /// Khoá nội bộ của lượt tải (hai lượt cùng tên file vẫn phân biệt được).
  final int key;
  final String fileName;
  final int size;
  final int sent;
  final int total;

  /// Lỗi kiểm trước (đuôi / dung lượng) → không gọi BE.
  final TeacherAttachmentIssue? issue;
  final Failure? failure;

  bool get failed => issue != null || failure != null;
  double? get progress => total > 0 ? (sent / total).clamp(0, 1) : null;

  TeacherAttachmentUpload copyWith({int? sent, int? total, Failure? failure}) =>
      TeacherAttachmentUpload(
        key: key,
        fileName: fileName,
        size: size,
        sent: sent ?? this.sent,
        total: total ?? this.total,
        issue: issue,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [key, fileName, size, sent, total, issue, failure];
}

@immutable
class LessonAttachmentsState extends Equatable {
  const LessonAttachmentsState({
    this.items = const [],
    this.uploads = const [],
    this.loading = false,
    this.failure,
    this.deleting = const {},
  });

  final List<TeacherLessonAttachment> items;
  final List<TeacherAttachmentUpload> uploads;
  final bool loading;

  /// Lỗi tải danh sách.
  final Failure? failure;

  /// Id tài liệu đang xoá.
  final Set<String> deleting;

  int get count => items.length + uploads.length;

  LessonAttachmentsState copyWith({
    List<TeacherLessonAttachment>? items,
    List<TeacherAttachmentUpload>? uploads,
    bool? loading,
    Failure? Function()? failure,
    Set<String>? deleting,
  }) => LessonAttachmentsState(
    items: items ?? this.items,
    uploads: uploads ?? this.uploads,
    loading: loading ?? this.loading,
    failure: failure == null ? this.failure : failure(),
    deleting: deleting ?? this.deleting,
  );

  @override
  List<Object?> get props => [items, uploads, loading, failure, deleting];
}

/// Mục "Tài liệu" của trình soạn bài: sống theo màn (reload danh sách nội dung
/// không huỷ upload). Upload có tiến độ; [dismiss] huỷ thật request đang chạy
/// (CancelToken); đóng cubit khi đang upload thì huỷ mọi request còn chạy.
class LessonAttachmentsCubit extends Cubit<LessonAttachmentsState> {
  LessonAttachmentsCubit({
    required TeacherCourseContentRepository content,
    required this.lessonId,
  }) : _repo = content,
       super(const LessonAttachmentsState());

  final TeacherCourseContentRepository _repo;
  final String lessonId;
  final Map<int, CancelToken> _tokens = {};
  int _nextKey = 0;
  int _loadSeq = 0;

  /// File upload xong trong lúc lượt load (theo seq) đang chạy.
  final Map<int, List<TeacherLessonAttachment>> _uploadedDuringLoad = {};

  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_loadSeq;
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repo.attachments(lessonId);
    final uploaded = _uploadedDuringLoad.remove(seq) ?? const [];
    // Bỏ response cũ khi đã có lượt load mới hơn
    if (isClosed || seq != _loadSeq) return;
    result.when(
      success: (items) {
        final ids = {for (final a in items) a.id};
        emit(
          state.copyWith(
            items: [
              ...items,
              for (final a in uploaded)
                if (!ids.contains(a.id)) a,
            ],
            loading: false,
          ),
        );
      },
      failure: (failure) =>
          emit(state.copyWith(loading: false, failure: () => failure)),
    );
  }

  bool _active(int key) => state.uploads.any((u) => u.key == key);

  void _replace(
    int key,
    TeacherAttachmentUpload Function(TeacherAttachmentUpload) update,
  ) {
    if (isClosed || !_active(key)) return;
    emit(
      state.copyWith(
        uploads: [for (final u in state.uploads) u.key == key ? update(u) : u],
      ),
    );
  }

  Future<void> upload({
    required String path,
    required String fileName,
    required int size,
  }) async {
    if (isClosed) return;
    final key = _nextKey++;
    final issue = teacherAttachmentPrecheck(fileName, size);
    final job = TeacherAttachmentUpload(
      key: key,
      fileName: fileName,
      size: size,
      issue: issue,
    );
    emit(state.copyWith(uploads: [...state.uploads, job]));
    if (issue != null) return;
    final token = _tokens[key] = CancelToken();
    final result = await _repo.uploadAttachment(
      lessonId,
      path: path,
      fileName: fileName,
      cancelToken: token,
      onProgress: (sent, total) =>
          _replace(key, (u) => u.copyWith(sent: sent, total: total)),
    );
    _tokens.remove(key);
    // Đã huỷ (dòng đã bỏ) hoặc cubit đã đóng → không động vào state
    if (isClosed || token.isCancelled || !_active(key)) return;
    result.when(
      success: (created) {
        // Lượt load đang chạy có thể đã chụp danh sách trước khi file lên
        // xong → nhớ file để gộp lại khi response đó về
        if (state.loading) {
          (_uploadedDuringLoad[_loadSeq] ??= []).add(created);
        }
        emit(
          state.copyWith(
            uploads: state.uploads.where((u) => u.key != key).toList(),
            items: [...state.items, created],
          ),
        );
      },
      failure: (failure) => _replace(key, (u) => u.copyWith(failure: failure)),
    );
  }

  /// Huỷ lượt đang tải (dừng request) hoặc bỏ dòng lỗi.
  void dismiss(TeacherAttachmentUpload job) {
    final token = _tokens.remove(job.key);
    if (!job.failed) token?.cancel();
    if (isClosed) return;
    emit(
      state.copyWith(
        uploads: state.uploads.where((u) => u.key != job.key).toList(),
      ),
    );
  }

  /// Xoá tài liệu; trả lỗi (null = thành công hoặc đang xoá) để UI báo
  /// snackbar. Chỉ bỏ khỏi danh sách sau khi BE xoá xong.
  Future<Failure?> delete(TeacherLessonAttachment item) async {
    if (isClosed || state.deleting.contains(item.id)) return null;
    emit(state.copyWith(deleting: {...state.deleting, item.id}));
    final result = await _repo.deleteAttachment(lessonId, item.id);
    if (isClosed) return result.errorOrNull;
    emit(
      state.copyWith(
        items: result.isSuccess
            ? state.items.where((a) => a.id != item.id).toList()
            : null,
        deleting: {...state.deleting}..remove(item.id),
      ),
    );

    return result.errorOrNull;
  }

  @override
  Future<void> close() {
    for (final token in _tokens.values) {
      token.cancel();
    }
    _tokens.clear();

    return super.close();
  }
}
