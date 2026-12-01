import 'package:freezed_annotation/freezed_annotation.dart';

part 'certificate_model.freezed.dart';
part 'certificate_model.g.dart';

@freezed
abstract class CertificateModel with _$CertificateModel {
  const factory CertificateModel({
    required String id,
    @JsonKey(name: 'certificate_number') String? certificateNumber,
    @JsonKey(name: 'user_id') String? userId,
    @JsonKey(name: 'user_name') String? userName,
    @JsonKey(name: 'course_id') String? courseId,
    @JsonKey(name: 'course_name') String? courseTitle,
    @JsonKey(name: 'instructor_name') String? instructorName,
    @JsonKey(name: 'issued_at') DateTime? issueDate,
    @JsonKey(name: 'expiry_date') DateTime? expiryDate,
    // Presigned URL PDF (~15 phút); hết hạn thì đọc lại `/certificates/:id`
    @JsonKey(name: 'certificate_url') String? certificateUrl,
    @JsonKey(name: 'certificate_url_expires_at')
    DateTime? certificateUrlExpiresAt,
    @JsonKey(name: 'is_valid') @Default(true) bool isValid,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _CertificateModel;

  const CertificateModel._();

  factory CertificateModel.fromJson(Map<String, dynamic> json) =>
      _$CertificateModelFromJson(json);

  // Che presigned URL để BlocObserver/log không in link ký
  @override
  String toString() =>
      'CertificateModel(id: $id, certificateNumber: $certificateNumber, '
      'courseId: $courseId, courseTitle: $courseTitle, '
      'certificateUrl: ${certificateUrl == null ? null : '<redacted>'}, '
      'certificateUrlExpiresAt: $certificateUrlExpiresAt, '
      'issueDate: $issueDate, isValid: $isValid)';
}
