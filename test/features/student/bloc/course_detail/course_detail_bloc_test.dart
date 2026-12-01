import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/role_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _CourseApi extends Mock implements CourseApiClient {}

class _AuthRepository extends Mock implements AuthRepository {}

HttpResponse<dynamic> _page(Object data) => HttpResponse({
  'data': data,
}, Response<dynamic>(requestOptions: RequestOptions()));

class _StudentRepository extends Mock implements StudentRepository {}

class _CourseRepository extends Mock implements CourseRepository {}

class _WishlistRepository extends Mock implements WishlistRepository {}

// UUID để không rơi vào nhánh mock khi preview bật
const _id = '7f1c2a9e-0000-4000-8000-000000000002';
const _enrollmentId = '7f1c2a9e-0000-4000-8000-0000000000e1';

const _freeCourse = CourseModel(id: _id, title: 'Free', status: 'published');

CourseDetailSuccess _preview(CourseModel course) => CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: '',
    courseId: course.id,
    course: course,
    status: 'preview',
  ),
);

const _enrolled = EnrollmentModel(
  id: _enrollmentId,
  courseId: _id,
  course: _freeCourse,
  status: 'active',
  progressPercentage: 100,
);

const _completedState = CourseDetailSuccess(enrollment: _enrolled);

const _cert = CertificateModel(id: 'cert-1', courseId: _id);

DioException _http(int status, {String? reason, String? code}) {
  final options = RequestOptions(path: '/api/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: {
        'message': 'server message',
        if (reason != null) 'error': reason,
        if (code != null) 'code': code,
      },
    ),
  );
}

void main() {
  group('CourseDetailBloc', () {
    late _StudentRepository repo;
    late _CourseRepository courseRepo;
    late _WishlistRepository wishlist;
    late _CourseApi lookupApi;

    setUp(() {
      repo = _StudentRepository();
      courseRepo = _CourseRepository();
      wishlist = _WishlistRepository();
      when(() => wishlist.getWishlistIds()).thenAnswer((_) async => {});
      when(() => wishlist.add(any())).thenAnswer((_) async {});
      when(() => wishlist.remove(any())).thenAnswer((_) async {});
      when(() => repo.setLastAccessedCourse(any())).thenAnswer((_) async {});
      when(
        () => courseRepo.getMyEnrollments(pageSize: 100),
      ).thenAnswer((_) async => []);
    });

    CourseDetailBloc build() => CourseDetailBloc(repo, courseRepo, wishlist);

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should emit CourseDetailFailure when getCourseById fails',
      build: () {
        when(() => repo.getCourseById(_id)).thenAnswer(
          (_) async => const Result.failure(ServerFailure(message: 'boom')),
        );
        return build();
      },
      act: (b) => b.add(const CourseDetailStarted(_id, isEnrollment: false)),
      expect: () => [
        const CourseDetailInProgress(),
        const CourseDetailFailure(ServerFailure(message: 'boom')),
      ],
    );

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should emit CourseDetailFailure when getCourseDetail fails',
      build: () {
        when(() => repo.getCourseDetail(_id)).thenAnswer(
          (_) async => const Result.failure(ServerFailure(message: 'boom')),
        );
        return build();
      },
      act: (b) => b.add(const CourseDetailStarted(_id)),
      expect: () => [
        const CourseDetailInProgress(),
        const CourseDetailFailure(ServerFailure(message: 'boom')),
      ],
    );

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should open an existing enrollment by course ID on load and refresh',
      build: () {
        when(
          () => repo.getCourseById(_id),
        ).thenAnswer((_) async => const Result.success(_freeCourse));
        final api = lookupApi = _CourseApi();
        when(() => api.getMyEnrollments(pageSize: 100)).thenAnswer(
          (_) async => _page({
            'enrollments': [
              {'id': _enrollmentId, 'course_id': _id},
            ],
          }),
        );
        when(
          () => repo.getCourseDetail(_enrollmentId),
        ).thenAnswer((_) async => const Result.success(_enrolled));
        return CourseDetailBloc(repo, CourseRepositoryImpl(api), wishlist);
      },
      act: (bloc) async {
        bloc.add(const CourseDetailStarted(_id, isEnrollment: false));
        await bloc.stream.firstWhere((state) => state is CourseDetailSuccess);
        bloc.add(const CourseDetailRefreshed());
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [const CourseDetailInProgress(), _completedState],
      verify: (_) {
        verify(() => repo.getCourseDetail(_enrollmentId)).called(2);
        verify(() => repo.getCourseById(_id)).called(2);
        verifyNever(() => lookupApi.getEnrollment(any()));
      },
    );

    for (final loggedIn in [false, true]) {
      blocTest<CourseDetailBloc, CourseDetailState>(
        'should block enroll in a guest or parent session (loggedIn=$loggedIn)',
        build: () {
          final auth = _AuthRepository();
          when(() => auth.isLoggedIn()).thenAnswer((_) async => loggedIn);
          when(() => auth.getSavedRole()).thenAnswer(
            (_) async =>
                loggedIn ? const RoleModel(id: 'role', name: 'PARENT') : null,
          );
          return CourseDetailBloc(
            repo,
            courseRepo,
            wishlist,
            authRepository: auth,
          );
        },
        seed: () => _preview(_freeCourse),
        act: (bloc) async {
          bloc.add(const CourseDetailEnrollRequested());
          await Future<void>.delayed(Duration.zero);
        },
        expect: () => [
          isA<CourseDetailSuccess>().having(
            (state) => state.enrollError,
            'failure',
            loggedIn ? isA<ServerFailure>() : isA<UnauthorizedFailure>(),
          ),
        ],
        verify: (_) => verifyNever(() => courseRepo.enrollCourse(any())),
      );
    }

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should block toggle when wishlist IDs fail and allow it after retry',
      build: () {
        when(
          () => repo.getCourseById(_id),
        ).thenAnswer((_) async => const Result.success(_freeCourse));
        when(
          () => wishlist.getWishlistIds(),
        ).thenThrow(const WishlistException(WishlistErrorType.network));
        return build();
      },
      act: (bloc) async {
        bloc.add(const CourseDetailStarted(_id, isEnrollment: false));
        await bloc.stream.firstWhere((state) => state is CourseDetailSuccess);
        bloc.add(const CourseDetailBookmarkToggled());
        await Future<void>.delayed(Duration.zero);
        verifyNever(() => wishlist.add(any()));
        verifyNever(() => wishlist.remove(any()));

        when(() => wishlist.getWishlistIds()).thenAnswer((_) async => {_id});
        final ready = bloc.stream.firstWhere(
          (state) => state is CourseDetailSuccess && state.isBookmarkKnown,
        );
        bloc.add(const CourseDetailRefreshed());
        await ready;
        bloc.add(const CourseDetailBookmarkToggled());
      },
      expect: () => [
        const CourseDetailInProgress(),
        isA<CourseDetailSuccess>()
            .having((state) => state.isBookmarkKnown, 'known', false)
            .having(
              (state) => state.bookmarkLookupFailure,
              'failure',
              isA<NetworkFailure>(),
            ),
        _preview(_freeCourse).copyWith(isBookmarked: true),
        _preview(_freeCourse).copyWith(isBookmarkUpdating: true),
        _preview(_freeCourse),
      ],
      verify: (_) => verify(() => wishlist.remove(_id)).called(1),
    );

    group('accessStatus', () {
      test('should be free when price is 0 even if is_free is false', () {
        expect(_preview(_freeCourse).accessStatus, CourseAccessStatus.free);
      });

      test('should be paid when price > 0 even if is_free is true', () {
        const course = CourseModel(
          id: _id,
          title: 'P',
          price: 199000,
          isFree: true,
        );
        expect(_preview(course).accessStatus, CourseAccessStatus.paid);
      });

      test('should be notForSale when course is archived', () {
        const course = CourseModel(id: _id, title: 'A', status: 'archived');
        expect(_preview(course).accessStatus, CourseAccessStatus.notForSale);
      });

      test('should be enrolled when enrollment comes from server', () {
        expect(_completedState.accessStatus, CourseAccessStatus.enrolled);
      });
    });

    group('CourseDetailEnrollRequested', () {
      blocTest<CourseDetailBloc, CourseDetailState>(
        'should enroll free course then reload enrollment from server',
        build: () {
          when(() => courseRepo.enrollCourse(_id)).thenAnswer(
            (_) async =>
                const EnrollmentModel(id: _enrollmentId, courseId: _id),
          );
          when(
            () => repo.getCourseDetail(_enrollmentId),
          ).thenAnswer((_) async => const Result.success(_enrolled));
          return build();
        },
        seed: () => _preview(_freeCourse),
        act: (b) => b.add(const CourseDetailEnrollRequested()),
        expect: () => [
          _preview(_freeCourse).copyWith(isEnrolling: true),
          isA<CourseDetailSuccess>()
              .having((s) => s.enrollment.id, 'enrollment id', _enrollmentId)
              .having(
                (s) => s.accessStatus,
                'access',
                CourseAccessStatus.enrolled,
              ),
        ],
        verify: (_) =>
            verify(() => repo.getCourseDetail(_enrollmentId)).called(1),
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should not call enroll API for paid course',
        build: build,
        seed: () => _preview(
          const CourseModel(id: _id, title: 'P', price: 199000, isFree: true),
        ),
        act: (b) => b.add(const CourseDetailEnrollRequested()),
        expect: () => <CourseDetailState>[],
        verify: (_) => verifyNever(() => courseRepo.enrollCourse(any())),
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should call enroll only once when tapped twice',
        build: () {
          final completer = Completer<EnrollmentModel>();
          when(
            () => courseRepo.enrollCourse(_id),
          ).thenAnswer((_) => completer.future);
          return build();
        },
        seed: () => _preview(_freeCourse),
        act: (b) {
          b
            ..add(const CourseDetailEnrollRequested())
            ..add(const CourseDetailEnrollRequested());
        },
        expect: () => [_preview(_freeCourse).copyWith(isEnrolling: true)],
        verify: (_) => verify(() => courseRepo.enrollCourse(_id)).called(1),
      );

      for (final (status, access) in [
        (402, CourseAccessStatus.paid),
        (403, CourseAccessStatus.notEligible),
        (404, CourseAccessStatus.unavailable),
        (409, CourseAccessStatus.notForSale),
      ]) {
        blocTest<CourseDetailBloc, CourseDetailState>(
          'should map HTTP $status to $access without enrolling',
          build: () {
            when(() => courseRepo.enrollCourse(_id)).thenThrow(_http(status));
            return build();
          },
          seed: () => _preview(_freeCourse),
          act: (b) => b.add(const CourseDetailEnrollRequested()),
          expect: () => [
            _preview(_freeCourse).copyWith(isEnrolling: true),
            isA<CourseDetailSuccess>()
                .having((s) => s.accessStatus, 'access', access)
                .having((s) => s.isEnrolling, 'isEnrolling', false)
                .having((s) => s.enrollError, 'enrollError', isNotNull),
          ],
        );
      }

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should map 409 COURSE_NO_OPEN_CLASS to noOpenClass not notForSale',
        build: () {
          when(
            () => courseRepo.enrollCourse(_id),
          ).thenThrow(_http(409, code: 'COURSE_NO_OPEN_CLASS'));
          return build();
        },
        seed: () => _preview(_freeCourse),
        act: (b) => b.add(const CourseDetailEnrollRequested()),
        skip: 1,
        expect: () => [
          isA<CourseDetailSuccess>()
              .having(
                (s) => s.accessStatus,
                'access',
                CourseAccessStatus.noOpenClass,
              )
              .having(
                (s) => s.enrollError?.code,
                'code',
                'COURSE_NO_OPEN_CLASS',
              ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should reload existing enrollment when server says already enrolled',
        build: () {
          when(
            () => courseRepo.enrollCourse(_id),
          ).thenThrow(_http(409, code: 'ALREADY_ENROLLED'));
          when(() => repo.getCourseById(_id)).thenAnswer(
            (_) async => Result.success(
              _freeCourse.copyWith(
                isEnrolled: true,
                enrollmentId: _enrollmentId,
              ),
            ),
          );
          when(() => courseRepo.getMyEnrollments(pageSize: 100)).thenAnswer(
            (_) async => [
              const EnrollmentModel(id: _enrollmentId, courseId: _id),
            ],
          );
          when(
            () => repo.getCourseDetail(_enrollmentId),
          ).thenAnswer((_) async => const Result.success(_enrolled));
          return build();
        },
        seed: () => _preview(_freeCourse),
        act: (b) => b.add(const CourseDetailEnrollRequested()),
        expect: () => [
          _preview(_freeCourse).copyWith(isEnrolling: true),
          isA<CourseDetailSuccess>().having(
            (s) => s.accessStatus,
            'access',
            CourseAccessStatus.enrolled,
          ),
        ],
      );
    });

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should preserve HTTP 400 without enrollment scan',
      build: () {
        when(() => courseRepo.enrollCourse(_id)).thenThrow(_http(400));
        when(
          () => courseRepo.getMyEnrollments(
            page: any(named: 'page'),
            pageSize: 100,
          ),
        ).thenAnswer((invocation) async {
          final page = invocation.namedArguments[#page] as int;
          // Stop test nếu pagination guard bị xóa.
          if (page > 50) return [];
          return List.filled(
            100,
            const EnrollmentModel(id: 'other', courseId: 'other-course'),
          );
        });
        return build();
      },
      seed: () => _preview(_freeCourse),
      act: (bloc) => bloc.add(const CourseDetailEnrollRequested()),
      expect: () => [
        _preview(_freeCourse).copyWith(isEnrolling: true),
        _preview(_freeCourse).copyWith(
          enrollError: const ServerFailure(
            statusCode: 400,
            message: 'server message',
          ),
        ),
      ],
      errors: () => <Object>[],
      verify: (_) {
        verify(() => courseRepo.enrollCourse(_id)).called(1);
        verifyNever(
          () => courseRepo.getMyEnrollments(
            page: any(named: 'page'),
            pageSize: 100,
          ),
        );
        verifyNever(() => repo.getCourseDetail(any()));
      },
    );

    group('CourseDetailCertificateRequested', () {
      blocTest<CourseDetailBloc, CourseDetailState>(
        'should issue certificate when server has none yet',
        build: () {
          when(
            () => courseRepo.getMyCertificates(),
          ).thenAnswer((_) async => const []);
          when(
            () => courseRepo.issueCertificate(_id, _enrollmentId),
          ).thenAnswer((_) async => _cert);
          return build();
        },
        seed: () => _completedState,
        act: (b) =>
            b.add(const CourseDetailCertificateRequested(_enrollmentId)),
        expect: () => [
          _completedState.copyWith(
            certificateStatus: CourseCertificateStatus.inProgress,
          ),
          _completedState.copyWith(
            certificate: _cert,
            certificateStatus: CourseCertificateStatus.ready,
          ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should emit notReady when server refuses to issue certificate',
        build: () {
          when(
            () => courseRepo.getMyCertificates(),
          ).thenAnswer((_) async => const []);
          when(() => courseRepo.issueCertificate(_id, _enrollmentId)).thenThrow(
            _http(400, reason: 'arbitrary text', code: 'NOT_ELIGIBLE'),
          );
          return build();
        },
        seed: () => _completedState,
        act: (b) =>
            b.add(const CourseDetailCertificateRequested(_enrollmentId)),
        expect: () => [
          _completedState.copyWith(
            certificateStatus: CourseCertificateStatus.inProgress,
          ),
          isA<CourseDetailSuccess>()
              .having(
                (s) => s.certificateStatus,
                'status',
                CourseCertificateStatus.notReady,
              )
              .having((s) => s.certificate, 'certificate', isNull)
              .having((s) => s.certificateFailure, 'message', isNotNull),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should emit failure when certificate issue API fails',
        build: () {
          when(
            () => courseRepo.issueCertificate(_id, _enrollmentId),
          ).thenThrow(const ServerFailure(message: 'boom'));
          return build();
        },
        seed: () => _completedState,
        act: (b) =>
            b.add(const CourseDetailCertificateRequested(_enrollmentId)),
        expect: () => [
          _completedState.copyWith(
            certificateStatus: CourseCertificateStatus.inProgress,
          ),
          isA<CourseDetailSuccess>().having(
            (s) => s.certificateStatus,
            'status',
            CourseCertificateStatus.failure,
          ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should keep certificate status when bookmark is toggled',
        build: build,
        seed: () => _completedState.copyWith(
          certificate: _cert,
          certificateStatus: CourseCertificateStatus.ready,
        ),
        act: (b) => b.add(const CourseDetailBookmarkToggled()),
        expect: () => [
          _completedState.copyWith(
            certificate: _cert,
            certificateStatus: CourseCertificateStatus.ready,
            isBookmarked: true,
            isBookmarkUpdating: true,
          ),
          _completedState.copyWith(
            certificate: _cert,
            certificateStatus: CourseCertificateStatus.ready,
            isBookmarked: true,
          ),
        ],
      );
    });

    group('CourseDetailBookmarkToggled', () {
      final preview = _preview(_freeCourse);

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should read bookmark status from server wishlist ids on load',
        build: () {
          when(
            () => repo.getCourseById(_id),
          ).thenAnswer((_) async => const Result.success(_freeCourse));
          when(() => wishlist.getWishlistIds()).thenAnswer((_) async => {_id});
          return build();
        },
        act: (b) => b.add(const CourseDetailStarted(_id, isEnrollment: false)),
        expect: () => [
          const CourseDetailInProgress(),
          isA<CourseDetailSuccess>().having(
            (s) => s.isBookmarked,
            'isBookmarked',
            isTrue,
          ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should call POST wishlist and keep saved state on success',
        build: build,
        seed: () => preview,
        act: (b) => b.add(const CourseDetailBookmarkToggled()),
        expect: () => [
          preview.copyWith(isBookmarked: true, isBookmarkUpdating: true),
          preview.copyWith(isBookmarked: true),
        ],
        verify: (_) {
          verify(() => wishlist.add(_id)).called(1);
          verifyNever(() => wishlist.remove(any()));
        },
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should call DELETE wishlist when course is already saved',
        build: build,
        seed: () => preview.copyWith(isBookmarked: true),
        act: (b) => b.add(const CourseDetailBookmarkToggled()),
        expect: () => [
          preview.copyWith(isBookmarked: false, isBookmarkUpdating: true),
          preview.copyWith(isBookmarked: false),
        ],
        verify: (_) => verify(() => wishlist.remove(_id)).called(1),
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should rollback and expose error when server fails',
        build: () {
          when(
            () => wishlist.add(any()),
          ).thenThrow(const WishlistException(WishlistErrorType.network));
          return build();
        },
        seed: () => preview,
        act: (b) => b.add(const CourseDetailBookmarkToggled()),
        expect: () => [
          preview.copyWith(isBookmarked: true, isBookmarkUpdating: true),
          preview.copyWith(
            isBookmarked: false,
            bookmarkError: const WishlistException(
              WishlistErrorType.network,
            ).failure,
          ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should rollback with login message on 401',
        build: () {
          when(
            () => wishlist.remove(any()),
          ).thenThrow(const WishlistException(WishlistErrorType.unauthorized));
          return build();
        },
        seed: () => preview.copyWith(isBookmarked: true),
        act: (b) => b.add(const CourseDetailBookmarkToggled()),
        expect: () => [
          preview.copyWith(isBookmarked: false, isBookmarkUpdating: true),
          preview.copyWith(
            isBookmarked: true,
            bookmarkError: const WishlistException(
              WishlistErrorType.unauthorized,
            ).failure,
          ),
        ],
      );

      blocTest<CourseDetailBloc, CourseDetailState>(
        'should ignore repeated taps while request is pending',
        build: () {
          final gate = Completer<void>();
          when(() => wishlist.add(any())).thenAnswer((_) => gate.future);
          addTearDown(gate.complete);
          return build();
        },
        seed: () => preview,
        act: (b) => b
          ..add(const CourseDetailBookmarkToggled())
          ..add(const CourseDetailBookmarkToggled())
          ..add(const CourseDetailBookmarkToggled()),
        expect: () => [
          preview.copyWith(isBookmarked: true, isBookmarkUpdating: true),
        ],
        verify: (_) => verify(() => wishlist.add(_id)).called(1),
      );
    });

    // Chỉ chạy với --dart-define=ENV=prod: id mock không được trả mock data
    if (const String.fromEnvironment('ENV') == 'prod') {
      blocTest<CourseDetailBloc, CourseDetailState>(
        'should not return mock data for mock id when preview disabled',
        build: () {
          when(() => repo.getCourseById('course_1')).thenAnswer(
            (_) async => const Result.failure(ServerFailure(message: 'boom')),
          );
          return build();
        },
        act: (b) =>
            b.add(const CourseDetailStarted('course_1', isEnrollment: false)),
        expect: () => [
          const CourseDetailInProgress(),
          const CourseDetailFailure(ServerFailure(message: 'boom')),
        ],
      );
    }
  });
}
