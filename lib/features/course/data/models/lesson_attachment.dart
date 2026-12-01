class LessonAttachment {
  const LessonAttachment({
    required this.id,
    required this.fileName,
    required this.mimeType,
    required this.url,
    this.fileSize,
    this.urlExpiresAt,
  });

  factory LessonAttachment.fromJson(Map<String, dynamic> json) =>
      LessonAttachment(
        id: json['id'] as String,
        fileName: json['file_name'] as String,
        mimeType: json['mime_type'] as String? ?? '',
        fileSize: (json['file_size'] as num?)?.toInt(),
        url: json['url'] as String,
        urlExpiresAt: DateTime.tryParse(
          json['url_expires_at'] as String? ?? '',
        ),
      );

  final String id;
  final String fileName;
  final String mimeType;
  final int? fileSize;
  final String url;
  final DateTime? urlExpiresAt;

  bool get isExpired =>
      urlExpiresAt == null ||
      !urlExpiresAt!.isAfter(
        DateTime.now().toUtc().add(const Duration(seconds: 15)),
      );

  // Redact signed URL để không lộ credential qua state/log.
  @override
  String toString() => 'LessonAttachment($id)';
}
