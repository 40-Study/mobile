import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Một lượt tải lên đang chạy hoặc đã lỗi (hiện thành dòng trong danh sách).
class TeacherAttachmentUpload {
  TeacherAttachmentUpload({required this.fileName, required this.size});
  final String fileName;
  final int size;
  final CancelToken token = CancelToken();
  int sent = 0;
  int total = 0;
  TeacherAttachmentIssue? issue;
  Object? error;
  bool get failed => issue != null || error != null;
  double? get progress => total > 0 ? (sent / total).clamp(0, 1) : null;
}

/// State mục "Tài liệu" của trình soạn bài: sống theo màn, không mất khi
/// danh sách nội dung reload.
class TeacherAttachmentsController extends ChangeNotifier {
  TeacherAttachmentsController({required this.api, required this.lessonId});
  final TeacherApi api;
  final String lessonId;

  List<TeacherLessonAttachment> items = const [];
  final List<TeacherAttachmentUpload> uploads = [];
  bool loading = false;
  Object? error;
  final Set<String> deleting = {};
  int _loadToken = 0;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    final token = ++_loadToken;
    loading = true;
    error = null;
    _notify();
    try {
      final rows = await teacherLessonAttachments(api, lessonId);
      // Bỏ response cũ khi đã có lượt load mới hơn
      if (token != _loadToken) return;
      items = rows;
    } catch (e) {
      if (token != _loadToken) return;
      error = e;
    } finally {
      if (token == _loadToken) {
        loading = false;
        _notify();
      }
    }
  }

  Future<void> upload({
    required String path,
    required String fileName,
    required int size,
  }) async {
    final job = TeacherAttachmentUpload(fileName: fileName, size: size);
    uploads.add(job);
    job.issue = teacherAttachmentPrecheck(fileName, size);
    if (job.issue != null) {
      _notify();
      return;
    }
    _notify();
    try {
      final created = await teacherUploadLessonAttachment(
        api,
        lessonId,
        path: path,
        fileName: fileName,
        cancelToken: job.token,
        onProgress: (sent, total) {
          job
            ..sent = sent
            ..total = total;
          _notify();
        },
      );
      if (_disposed) return;
      uploads.remove(job);
      items = [...items, created];
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      job.error = e;
    } catch (e) {
      job.error = e;
    }
    _notify();
  }

  /// Huỷ lượt đang tải hoặc bỏ dòng lỗi.
  void dismiss(TeacherAttachmentUpload job) {
    if (!job.failed) job.token.cancel();
    uploads.remove(job);
    _notify();
  }

  /// Trả lỗi (null = thành công) để UI báo snackbar.
  Future<Object?> delete(TeacherLessonAttachment item) async {
    if (!deleting.add(item.id)) return null;
    _notify();
    try {
      await teacherDeleteLessonAttachment(api, lessonId, item.id);
      items = items.where((a) => a.id != item.id).toList();
      return null;
    } catch (e) {
      return e;
    } finally {
      deleting.remove(item.id);
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final job in uploads) {
      if (!job.failed) job.token.cancel();
    }
    super.dispose();
  }
}
