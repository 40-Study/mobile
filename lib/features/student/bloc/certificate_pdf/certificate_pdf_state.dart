import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/certificate_model.dart';

enum CertificatePdfStatus {
  idle,
  loading,

  /// Có link PDF https còn hạn → UI mở `pdfUri`
  ready,

  /// Server chưa dựng/ký được PDF (`certificate_url` vắng) → thử lại sau
  preparing,
  failure,
}

/// Link PDF chứng chỉ (presigned ~15 phút); `revision` tăng mỗi lần có kết quả.
class CertificatePdfState extends Equatable {
  const CertificatePdfState({
    required this.certificate,
    this.status = CertificatePdfStatus.idle,
    this.pdfUri,
    this.failure,
    this.revision = 0,
  });

  final CertificateModel certificate;
  final CertificatePdfStatus status;
  final Uri? pdfUri;
  final Failure? failure;
  final int revision;

  CertificatePdfState copyWith({
    CertificateModel? certificate,
    CertificatePdfStatus? status,
    Uri? pdfUri,
    Failure? failure,
    int? revision,
  }) {
    return CertificatePdfState(
      certificate: certificate ?? this.certificate,
      status: status ?? this.status,
      pdfUri: pdfUri,
      failure: failure,
      revision: revision ?? this.revision,
    );
  }

  @override
  List<Object?> get props => [certificate, status, pdfUri, failure, revision];

  // Không log presigned URL qua BlocObserver
  @override
  String toString() =>
      'CertificatePdfState(id: ${certificate.id}, status: $status, '
      'revision: $revision, failure: $failure)';
}
