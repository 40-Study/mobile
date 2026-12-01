import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';

/// Quyền truy cập khóa theo dữ liệu server (enrollment, `price`, `status`).
enum CourseAccessStatus {
  /// Đã ghi danh, được vào học.
  enrolled,

  /// `price == 0`: enroll trực tiếp qua `POST /courses/:id/enroll`.
  free,

  /// `price > 0`: phải mua qua order/payment (chưa có trên app).
  paid,

  /// Khóa archived, server trả 409 COURSE_NOT_FOR_SALE.
  notForSale,

  /// Khoá `cohort` chưa có lớp còn chỗ, server trả 409 COURSE_NO_OPEN_CLASS.
  noOpenClass,

  /// Khóa không tồn tại/chưa xuất bản, server trả 404.
  unavailable,

  /// Vai trò hiện tại không được ghi danh (vd phụ huynh, server trả 403).
  notEligible,
}

/// Trạng thái lấy/cấp chứng chỉ của khóa đang xem.
enum CourseCertificateStatus { idle, inProgress, ready, notReady, failure }

sealed class CourseDetailState extends Equatable {
  const CourseDetailState();

  @override
  List<Object?> get props => [];
}

final class CourseDetailInitial extends CourseDetailState {
  const CourseDetailInitial();
}

final class CourseDetailInProgress extends CourseDetailState {
  const CourseDetailInProgress();
}

final class CourseDetailSuccess extends CourseDetailState {
  const CourseDetailSuccess({
    required this.enrollment,
    this.expandedSections = const {},
    this.isBookmarked = false,
    this.isBookmarkKnown = true,
    this.bookmarkLookupFailure,
    this.isBookmarkUpdating = false,
    this.bookmarkError,
    this.certificate,
    this.certificateStatus = CourseCertificateStatus.idle,
    this.certificateFailure,
    this.isEnrolling = false,
    this.enrollError,
    this.accessOverride,
  });

  final EnrollmentModel enrollment;
  final Set<String> expandedSections;
  final bool isBookmarked;
  final bool isBookmarkKnown;
  final Failure? bookmarkLookupFailure;

  /// Đang chờ server xác nhận lưu/bỏ lưu, chặn bấm lặp
  final bool isBookmarkUpdating;

  /// One-shot: lỗi lưu/bỏ lưu (đã rollback `isBookmarked`)
  final Failure? bookmarkError;
  final CertificateModel? certificate;
  final CourseCertificateStatus certificateStatus;
  final Failure? certificateFailure;
  final bool isEnrolling;
  final Failure? enrollError;

  /// Trạng thái server báo qua lỗi enroll (402/403/404/409), ưu tiên hơn dữ liệu course.
  final CourseAccessStatus? accessOverride;

  CourseModel? get course => enrollment.course;
  List<SectionModel> get sections => course?.sections ?? [];

  bool get isEnrolled =>
      enrollment.id.isNotEmpty && enrollment.status != 'preview';

  // Free chỉ theo `price == 0` giống backend, không tin `is_free`
  CourseAccessStatus get accessStatus {
    if (isEnrolled) return CourseAccessStatus.enrolled;
    final override = accessOverride;
    if (override != null) return override;
    final c = course;
    if (c == null) return CourseAccessStatus.unavailable;
    if (c.status == 'archived') return CourseAccessStatus.notForSale;
    return c.price == 0 ? CourseAccessStatus.free : CourseAccessStatus.paid;
  }

  @override
  List<Object?> get props => [
    enrollment,
    expandedSections,
    isBookmarked,
    isBookmarkKnown,
    bookmarkLookupFailure,
    isBookmarkUpdating,
    bookmarkError,
    certificate,
    certificateStatus,
    certificateFailure,
    isEnrolling,
    enrollError,
    accessOverride,
  ];

  /// `enrollError`, `certificateFailure`, `bookmarkError` là one-shot: không truyền thì reset về null.
  CourseDetailSuccess copyWith({
    EnrollmentModel? enrollment,
    Set<String>? expandedSections,
    bool? isBookmarked,
    bool? isBookmarkUpdating,
    Failure? bookmarkError,
    CertificateModel? certificate,
    CourseCertificateStatus? certificateStatus,
    Failure? certificateFailure,
    bool? isEnrolling,
    Failure? enrollError,
    CourseAccessStatus? accessOverride,
  }) {
    return CourseDetailSuccess(
      enrollment: enrollment ?? this.enrollment,
      expandedSections: expandedSections ?? this.expandedSections,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isBookmarkKnown: isBookmarkKnown,
      bookmarkLookupFailure: bookmarkLookupFailure,
      isBookmarkUpdating: isBookmarkUpdating ?? this.isBookmarkUpdating,
      bookmarkError: bookmarkError,
      certificate: certificate ?? this.certificate,
      certificateStatus: certificateStatus ?? this.certificateStatus,
      certificateFailure: certificateFailure,
      isEnrolling: isEnrolling ?? this.isEnrolling,
      enrollError: enrollError,
      accessOverride: accessOverride ?? this.accessOverride,
    );
  }
}

final class CourseDetailFailure extends CourseDetailState {
  const CourseDetailFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
