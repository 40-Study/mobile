import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/core/utils/server_file_url.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/certificate_pdf/certificate_pdf_state.dart';

/// Lấy link PDF chứng chỉ còn hạn; hết hạn/thiếu thì đọc lại `/certificates/:id`.
class CertificatePdfCubit extends Cubit<CertificatePdfState> {
  CertificatePdfCubit(
    this._repository,
    CertificateModel certificate, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(CertificatePdfState(certificate: certificate));

  final CourseRepository _repository;
  final DateTime Function() _now;

  /// Chừa thời gian mở trình duyệt trước khi link hết hạn
  static const _expiryMargin = Duration(seconds: 30);

  /// Bấm nhanh liên tiếp → không mở trình duyệt 2 lần
  static const _reopenGap = Duration(seconds: 2);
  DateTime? _lastReadyAt;

  Future<void> requested() async {
    // Prevent duplicate request
    if (state.status == CertificatePdfStatus.loading) return;
    final lastReady = _lastReadyAt;
    if (lastReady != null && _now().difference(lastReady) < _reopenGap) return;
    final current = state.certificate;
    final fresh = _usableUri(current, checkExpiry: true);
    if (fresh != null) {
      _emitResult(CertificatePdfStatus.ready, pdfUri: fresh);
      return;
    }
    if (current.id.isEmpty) {
      _emitResult(CertificatePdfStatus.preparing);
      return;
    }

    emit(state.copyWith(status: CertificatePdfStatus.loading));
    CertificateModel refreshed;
    try {
      refreshed = await _repository.getCertificate(current.id);
    } catch (error) {
      if (isClosed) return;
      _emitResult(CertificatePdfStatus.failure, failure: _failureOf(error));
      return;
    }
    if (isClosed) return;
    // Link vừa ký: bỏ qua check hạn để không kẹt khi đồng hồ máy lệch
    final uri = _usableUri(refreshed, checkExpiry: false);
    _emitResult(
      uri == null ? CertificatePdfStatus.preparing : CertificatePdfStatus.ready,
      certificate: refreshed,
      pdfUri: uri,
    );
  }

  void _emitResult(
    CertificatePdfStatus status, {
    CertificateModel? certificate,
    Uri? pdfUri,
    Failure? failure,
  }) {
    if (status == CertificatePdfStatus.ready) _lastReadyAt = _now();
    emit(
      state.copyWith(
        certificate: certificate,
        status: status,
        pdfUri: pdfUri,
        failure: failure,
        revision: state.revision + 1,
      ),
    );
  }

  Uri? _usableUri(CertificateModel cert, {required bool checkExpiry}) {
    final raw = cert.certificateUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    // Release chỉ https; dev cho thêm http (MinIO dev)
    final uri = safeServerFileUri(raw);
    if (uri == null) return null;
    final expiresAt = cert.certificateUrlExpiresAt;
    if (checkExpiry &&
        expiresAt != null &&
        !expiresAt.isAfter(_now().add(_expiryMargin))) {
      return null;
    }
    return uri;
  }

  Failure _failureOf(Object error) => switch (error) {
    Failure() => error,
    DioException(error: final Failure failure) => failure,
    DioException() => DioErrorMapper.map(error),
    _ => const UnknownFailure(),
  };
}
