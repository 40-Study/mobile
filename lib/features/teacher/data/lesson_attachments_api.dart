import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Whitelist đuôi file của BE (lesson_attachment_file_type.go).
const teacherAttachmentExtensions = [
  'pdf',
  'docx',
  'xlsx',
  'pptx',
  'zip',
  'txt',
  'png',
  'jpg',
  'jpeg',
];

/// BE + Fiber BodyLimit chặn ở 4 MiB.
const teacherAttachmentMaxBytes = 4 << 20;

/// Một tài liệu đính kèm (dto.LessonAttachmentDTO).
class TeacherLessonAttachment {
  TeacherLessonAttachment(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get fileName => '${json['file_name'] ?? ''}';
  int get fileSize => (json['file_size'] as num?)?.toInt() ?? 0;
  String get mimeType => '${json['mime_type'] ?? ''}';

  /// Link presigned 15 phút; hết hạn thì GET lại danh sách.
  String? get url {
    final value = json['url'];
    return value is String && value.isNotEmpty ? value : null;
  }

  DateTime? get createdAt => DateTime.tryParse('${json['created_at']}');
  String get extension => teacherFileExtension(fileName);
}

String teacherFileExtension(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

enum TeacherAttachmentIssue { type, size }

/// Kiểm trước khi gửi để báo lỗi ngay trong dòng (BE vẫn sniff lại nội dung).
TeacherAttachmentIssue? teacherAttachmentPrecheck(String name, int size) {
  if (!teacherAttachmentExtensions.contains(teacherFileExtension(name))) {
    return TeacherAttachmentIssue.type;
  }
  if (size <= 0 || size > teacherAttachmentMaxBytes) {
    return TeacherAttachmentIssue.size;
  }
  return null;
}

/// Dung lượng gọn: 180 KB, 2,4 MB.
String teacherFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = (bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
  return '$mb MB';
}

Future<List<TeacherLessonAttachment>> teacherLessonAttachments(
  TeacherApi api,
  String lessonId,
) async {
  final raw = await api.get('/lessons/$lessonId/attachments');
  return teacherList(
    raw,
    keys: const ['items'],
  ).map(TeacherLessonAttachment.new).toList();
}

/// POST multipart field `file`; trả bản ghi BE vừa tạo.
Future<TeacherLessonAttachment> teacherUploadLessonAttachment(
  TeacherApi api,
  String lessonId, {
  required String path,
  required String fileName,
  ProgressCallback? onProgress,
  CancelToken? cancelToken,
}) async {
  final form = FormData.fromMap({
    'file': await MultipartFile.fromFile(path, filename: fileName),
  });
  final raw = await api.upload(
    '/lessons/$lessonId/attachments',
    form,
    onSendProgress: onProgress,
    cancelToken: cancelToken,
  );
  return TeacherLessonAttachment(teacherMap(raw));
}

Future<void> teacherDeleteLessonAttachment(
  TeacherApi api,
  String lessonId,
  String attachmentId,
) => api.delete('/lessons/$lessonId/attachments/$attachmentId');
