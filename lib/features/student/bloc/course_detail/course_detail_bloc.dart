import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/data/mock/mock_course_detail_data.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class CourseDetailBloc extends Bloc<CourseDetailEvent, CourseDetailState> {
  CourseDetailBloc(
    this._repository,
    this._courseRepository,
    this._wishlistRepository, {
    AuthRepository? authRepository,
  }) : _authRepository = authRepository,
       super(const CourseDetailInitial()) {
    on<CourseDetailStarted>(_onStarted);
    on<CourseDetailRefreshed>(_onRefreshed);
    on<CourseDetailSectionToggled>(_onSectionToggled);
    on<CourseDetailBookmarkToggled>(_onBookmarkToggled);
    on<CourseDetailCertificateRequested>(_onCertificateRequested);
    on<CourseDetailEnrollRequested>(_onEnrollRequested);
  }

  final StudentRepository _repository;
  final CourseRepository _courseRepository;
  final WishlistRepository _wishlistRepository;
  final AuthRepository? _authRepository;
  int _bookmarkRevision = 0;
  int _loadVersion = 0;
  int _routeVersion = 0;
  bool _enrolling = false;
  String? _id;
  bool _isEnrollment = true;

  Future<void> _onStarted(
    CourseDetailStarted event,
    Emitter<CourseDetailState> emit,
  ) async {
    ++_routeVersion;
    _id = event.id;
    _isEnrollment = event.isEnrollment;
    emit(const CourseDetailInProgress());
    await _loadData(emit);
  }

  Future<void> _onRefreshed(
    CourseDetailRefreshed event,
    Emitter<CourseDetailState> emit,
  ) async {
    if (_id == null || _enrolling) return;
    await _loadData(emit);
  }

  Future<void> _loadData(Emitter<CourseDetailState> emit) async {
    final version = ++_loadVersion;
    if (_isEnrollment) {
      await _loadEnrollment(emit, version);
    } else {
      await _loadCourse(emit, version);
    }
  }

  Future<void> _loadEnrollment(
    Emitter<CourseDetailState> emit,
    int version, {
    String? enrollmentId,
  }) async {
    if (version != _loadVersion) return;
    final id = enrollmentId ?? _id;
    if (kPreviewDataEnabled && MockCourseDetailData.isMockId(id)) {
      emit(
        MockCourseDetailData.getMockCourseDetail(id ?? '', isEnrollment: true),
      );
      return;
    }
    if (id == null || id.isEmpty) {
      emit(const CourseDetailFailure(ServerFailure(statusCode: 404)));
      return;
    }

    final result = await _repository.getCourseDetail(id);
    if (version != _loadVersion) return;

    await result.when(
      success: (enrollment) async {
        // Lưu last accessed course
        unawaited(_repository.setLastAccessedCourse(enrollment.id));

        final courseId = enrollment.course?.id ?? enrollment.courseId;
        final bookmarkRevision = _bookmarkRevision;
        final (isBookmarked, bookmarkFailure) = await _checkBookmarkStatus(
          courseId,
        );
        if (version != _loadVersion) return;

        final firstSectionId = enrollment.course?.sections?.firstOrNull?.id;
        emit(
          _withCertificateOf(
            CourseDetailSuccess(
              enrollment: enrollment,
              expandedSections: firstSectionId != null ? {firstSectionId} : {},
              isBookmarked: isBookmarked,
              isBookmarkKnown: bookmarkFailure == null,
              bookmarkLookupFailure: bookmarkFailure,
            ),
            bookmarkRevision,
          ),
        );
      },
      failure: (error) {
        emit(CourseDetailFailure(error));
      },
    );
  }

  Future<void> _loadCourse(Emitter<CourseDetailState> emit, int version) async {
    final id = _id;
    if (kPreviewDataEnabled && MockCourseDetailData.isMockId(id)) {
      emit(
        MockCourseDetailData.getMockCourseDetail(id ?? '', isEnrollment: false),
      );
      return;
    }
    if (id == null || id.isEmpty) {
      emit(const CourseDetailFailure(ServerFailure(statusCode: 404)));
      return;
    }

    final result = await _repository.getCourseById(id);
    if (version != _loadVersion) return;

    await result.when(
      success: (course) async {
        final enrollmentId = course.enrollmentId;
        if (course.isEnrolled == true &&
            enrollmentId != null &&
            enrollmentId.isNotEmpty) {
          await _loadEnrollment(emit, version, enrollmentId: enrollmentId);
          return;
        }
        // Fallback chỉ cho contract cũ hoặc thiếu enrollment_id.
        if (course.isEnrolled == null || course.isEnrolled == true) {
          try {
            final loggedIn = await _authRepository?.isLoggedIn() ?? true;
            if (version != _loadVersion) return;
            if (loggedIn &&
                await _reloadExistingEnrollment(id, emit, version)) {
              return;
            }
          } catch (error) {
            if (version == _loadVersion) {
              emit(CourseDetailFailure(_failureOf(error)));
            }
            return;
          }
          if (version != _loadVersion) return;
          if (course.isEnrolled == true) {
            emit(
              const CourseDetailFailure(
                ServerFailure(code: 'ENROLLMENT_UNAVAILABLE'),
              ),
            );
            return;
          }
        }
        final bookmarkRevision = _bookmarkRevision;
        final (isBookmarked, bookmarkFailure) = await _checkBookmarkStatus(
          course.id,
        );
        if (version != _loadVersion) return;

        // Wrap course in enrollment for UI compatibility
        final enrollment = EnrollmentModel(
          id: '',
          courseId: course.id,
          course: course,
          status: 'preview',
        );
        final firstSectionId = course.sections?.firstOrNull?.id;
        emit(
          _withCertificateOf(
            CourseDetailSuccess(
              enrollment: enrollment,
              expandedSections: firstSectionId != null ? {firstSectionId} : {},
              isBookmarked: isBookmarked,
              isBookmarkKnown: bookmarkFailure == null,
              bookmarkLookupFailure: bookmarkFailure,
            ),
            bookmarkRevision,
          ),
        );
      },
      failure: (error) {
        emit(CourseDetailFailure(error));
      },
    );
  }

  void _onSectionToggled(
    CourseDetailSectionToggled event,
    Emitter<CourseDetailState> emit,
  ) {
    final currentState = state;
    if (currentState is! CourseDetailSuccess) return;

    final expanded = Set<String>.from(currentState.expandedSections);
    if (expanded.contains(event.sectionId)) {
      expanded.remove(event.sectionId);
    } else {
      expanded.add(event.sectionId);
    }

    emit(currentState.copyWith(expandedSections: expanded));
  }

  Future<(bool, Failure?)> _checkBookmarkStatus(String? courseId) async {
    if (courseId == null || courseId.isEmpty) return (false, null);
    if (kPreviewDataEnabled && MockCourseDetailData.isMockId(courseId)) {
      return (false, null);
    }
    try {
      final ids = await _wishlistRepository.getWishlistIds();
      return (ids.contains(courseId), null);
    } catch (error) {
      return (false, _failureOf(error));
    }
  }

  Future<void> _onBookmarkToggled(
    CourseDetailBookmarkToggled event,
    Emitter<CourseDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CourseDetailSuccess) return;
    // Prevent duplicate request
    if (currentState.isBookmarkUpdating || !currentState.isBookmarkKnown) {
      return;
    }

    final courseId = currentState.course?.id;
    if (courseId == null || courseId.isEmpty) return;

    final target = !currentState.isBookmarked;
    // Khóa mock preview không có trên server, chỉ đổi UI
    if (kPreviewDataEnabled && MockCourseDetailData.isMockId(courseId)) {
      emit(currentState.copyWith(isBookmarked: target));
      return;
    }

    ++_bookmarkRevision;
    // Optimistic update
    emit(currentState.copyWith(isBookmarked: target, isBookmarkUpdating: true));

    Failure? error;
    try {
      if (target) {
        await _wishlistRepository.add(courseId);
      } else {
        await _wishlistRepository.remove(courseId);
      }
    } catch (e) {
      error = _failureOf(e);
    }
    ++_bookmarkRevision;

    // Emit trên state mới nhất để không ghi đè certificate/enroll đang chạy
    final latest = state;
    if (latest is! CourseDetailSuccess || latest.course?.id != courseId) return;
    emit(
      latest.copyWith(
        // Rollback khi server lỗi
        isBookmarked: error == null ? target : !target,
        isBookmarkUpdating: false,
        bookmarkError: error,
      ),
    );
  }

  // Giữ certificate + status khi reload để request đang chạy không bị mất kết quả
  CourseDetailSuccess _withCertificateOf(
    CourseDetailSuccess next,
    int bookmarkRevision,
  ) {
    final prev = state;
    if (prev is! CourseDetailSuccess) return next;
    if (prev.course?.id != next.course?.id) return next;
    final keepBookmark =
        prev.isBookmarkUpdating || bookmarkRevision != _bookmarkRevision;
    if (keepBookmark) {
      next = CourseDetailSuccess(
        enrollment: next.enrollment,
        expandedSections: next.expandedSections,
        isBookmarked: prev.isBookmarked,
        isBookmarkKnown: prev.isBookmarkKnown,
        bookmarkLookupFailure: prev.bookmarkLookupFailure,
        isBookmarkUpdating: prev.isBookmarkUpdating,
        isEnrolling: next.isEnrolling,
      );
    }
    return next.copyWith(
      certificate: prev.certificate,
      certificateStatus: prev.certificateStatus,
    );
  }

  Future<void> _onCertificateRequested(
    CourseDetailCertificateRequested event,
    Emitter<CourseDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CourseDetailSuccess) return;
    // Prevent duplicate request
    if (currentState.certificateStatus == CourseCertificateStatus.inProgress) {
      return;
    }

    final course = currentState.course;
    final courseId = course?.id ?? currentState.enrollment.courseId;
    if (courseId == null || event.enrollmentId != currentState.enrollment.id) {
      return;
    }
    final routeVersion = _routeVersion;

    emit(
      currentState.copyWith(
        certificateStatus: CourseCertificateStatus.inProgress,
      ),
    );

    final isMock =
        kPreviewDataEnabled && MockCourseDetailData.isMockId(courseId);
    var cert = currentState.certificate?.courseId == courseId || isMock
        ? currentState.certificate
        : null;
    if (cert == null && isMock) {
      cert = MockCourseDetailData.createMockCertificate(
        courseId,
        course?.title,
        course?.instructorName,
      );
    }

    if (cert == null) {
      if (!currentState.isEnrolled) {
        _emitCertificateResult(
          emit,
          routeVersion,
          CourseCertificateStatus.notReady,
          message: const ServerFailure(code: 'COURSE_INCOMPLETE'),
        );
        return;
      }

      try {
        cert = await _courseRepository.issueCertificate(
          courseId,
          currentState.enrollment.id,
        );
      } catch (error) {
        final failure = _failureOf(error);
        if (failure is ServerFailure &&
            ((failure.statusCode == 400 && failure.code == 'NOT_ELIGIBLE') ||
                (failure.statusCode == 404 &&
                    failure.code == 'ERR_NOT_FOUND'))) {
          _emitCertificateResult(
            emit,
            routeVersion,
            CourseCertificateStatus.notReady,
            message: failure,
          );
          return;
        }
        _emitCertificateResult(
          emit,
          routeVersion,
          CourseCertificateStatus.failure,
          message: _failureOf(error),
        );
        return;
      }
    }

    _emitCertificateResult(
      emit,
      routeVersion,
      CourseCertificateStatus.ready,
      certificate: cert,
    );
  }

  // Emit trên state mới nhất, tránh ghi đè bookmark/reload xảy ra trong lúc await
  void _emitCertificateResult(
    Emitter<CourseDetailState> emit,
    int routeVersion,
    CourseCertificateStatus status, {
    CertificateModel? certificate,
    Failure? message,
  }) {
    final latest = state;
    if (routeVersion != _routeVersion || latest is! CourseDetailSuccess) return;
    emit(
      latest.copyWith(
        certificate: certificate,
        certificateStatus: status,
        certificateFailure: message,
      ),
    );
  }

  Future<void> _onEnrollRequested(
    CourseDetailEnrollRequested event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailSuccess ||
        _enrolling ||
        current.accessStatus != CourseAccessStatus.free) {
      return;
    }
    final courseId = current.course?.id;
    if (courseId == null) return;
    final routeVersion = _routeVersion;
    _enrolling = true;
    try {
      final auth = _authRepository;
      if (auth != null) {
        if (!await auth.isLoggedIn()) {
          _emitEnrollError(emit, routeVersion, const UnauthorizedFailure());
          return;
        }
        final role = await auth.getSavedRole();
        if (role == null || role.name.toUpperCase() == 'PARENT') {
          _emitEnrollError(
            emit,
            routeVersion,
            const ServerFailure(statusCode: 403),
          );
          return;
        }
      }

      final latest = state;
      if (routeVersion != _routeVersion ||
          latest is! CourseDetailSuccess ||
          latest.accessStatus != CourseAccessStatus.free) {
        return;
      }
      emit(latest.copyWith(isEnrolling: true));

      final enrollment = await _courseRepository.enrollCourse(courseId);
      if (routeVersion != _routeVersion) return;
      await _loadEnrollment(emit, ++_loadVersion, enrollmentId: enrollment.id);
    } catch (error) {
      if (routeVersion != _routeVersion) return;
      final status = _httpStatusOf(error);
      final failure = _failureOf(error);
      if (status == 409 && failure.code == 'ALREADY_ENROLLED') {
        await _loadCourse(emit, ++_loadVersion);
        return;
      }
      final access = switch (status) {
        402 => CourseAccessStatus.paid,
        403 => CourseAccessStatus.notEligible,
        404 => CourseAccessStatus.unavailable,
        409 when failure.code == 'COURSE_NO_OPEN_CLASS' =>
          CourseAccessStatus.noOpenClass,
        409 => CourseAccessStatus.notForSale,
        _ => null,
      };
      _emitEnrollError(emit, routeVersion, failure, access: access);
    } finally {
      _enrolling = false;
    }
  }

  void _emitEnrollError(
    Emitter<CourseDetailState> emit,
    int routeVersion,
    Failure failure, {
    CourseAccessStatus? access,
  }) {
    final latest = state;
    if (routeVersion != _routeVersion || latest is! CourseDetailSuccess) return;
    emit(
      latest.copyWith(
        isEnrolling: false,
        enrollError: failure,
        accessOverride: access,
      ),
    );
  }

  // Fallback cho backend chưa có viewer enrollment fields
  Future<bool> _reloadExistingEnrollment(
    String courseId,
    Emitter<CourseDetailState> emit,
    int version,
  ) async {
    final existing = await _courseRepository.findEnrollment(courseId: courseId);
    if (version != _loadVersion) return true;
    if (existing == null || existing.id.isEmpty) return false;
    await _loadEnrollment(emit, version, enrollmentId: existing.id);
    return true;
  }

  Failure _failureOf(Object error) => switch (error) {
    Failure() => error,
    WishlistException() => error.failure,
    DioException(error: final Failure failure) => failure,
    DioException() => DioErrorMapper.map(error),
    _ => const UnknownFailure(),
  };

  int? _httpStatusOf(Object e) {
    if (e is DioException) {
      final failure = e.error;
      return e.response?.statusCode ??
          (failure is ServerFailure ? failure.statusCode : null);
    }
    if (e is ServerFailure) return e.statusCode;
    return null;
  }
}
