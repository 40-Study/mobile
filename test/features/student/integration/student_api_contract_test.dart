import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/bloc/lesson_documents_cubit.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _Student extends Mock implements StudentRepository {}

class _Wishlist extends Mock implements WishlistRepository {}

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  late FutureOr<(int, Object)> Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, data) = await respond(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _courseId = '7f1c2a9e-0000-4000-8000-000000000002';
const _enrollmentId = 'enrollment-1';
const _course = CourseModel(id: _courseId, title: 'Course', isEnrolled: false);
const _enrollment = EnrollmentModel(
  id: _enrollmentId,
  courseId: _courseId,
  course: _course,
  status: 'active',
);
Map<String, Object?> _attachment({
  bool expired = false,
  String url = 'https://files.example/doc.pdf?signature=secret',
}) => {
  'id': 'attachment-1',
  'file_name': 'Lesson.pdf',
  'mime_type': 'application/pdf',
  'file_size': 2048,
  'url': url,
  'url_expires_at': DateTime.now()
      .toUtc()
      .add(Duration(hours: expired ? -1 : 1))
      .toIso8601String(),
};

void main() {
  late _Adapter adapter;
  late Dio dio;
  late CourseRepositoryImpl repository;
  late _Student student;
  late _Wishlist wishlist;

  setUp(() {
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example'))
      ..httpClientAdapter = adapter;
    repository = CourseRepositoryImpl(CourseApiClient(dio));
    student = _Student();
    wishlist = _Wishlist();
    when(() => wishlist.getWishlistIds()).thenAnswer((_) async => {});
    when(() => student.setLastAccessedCourse(any())).thenAnswer((_) async {});
    when(() => student.getCourseById(_courseId)).thenAnswer(
      (_) async => Result.success(await repository.getCourse(_courseId)),
    );
    when(
      () => student.getCourseDetail(_enrollmentId),
    ).thenAnswer((_) async => const Result.success(_enrollment));
  });
  tearDown(() => dio.close(force: true));

  Future<CourseDetailSuccess> loadCourse(CourseDetailBloc bloc) async {
    final loaded = bloc.stream.firstWhere((s) => s is CourseDetailSuccess);
    bloc.add(const CourseDetailStarted(_courseId, isEnrollment: false));
    return await loaded as CourseDetailSuccess;
  }

  group('Student course API contracts', () {
    for (final (status, code, expected) in [
      (400, 'NOT_ELIGIBLE', CourseCertificateStatus.notReady),
      (404, 'ERR_NOT_FOUND', CourseCertificateStatus.notReady),
      (400, 'OTHER_ERROR', CourseCertificateStatus.failure),
      (404, 'OTHER_ERROR', CourseCertificateStatus.failure),
      (500, 'NOT_ELIGIBLE', CourseCertificateStatus.failure),
    ]) {
      blocTest<CourseDetailBloc, CourseDetailState>(
        'should classify certificate $status $code as $expected without matching message',
        build: () {
          adapter.respond = (_) => (
            status,
            {
              'code': code,
              'message':
                  'course must be completed before issuing a certificate',
            },
          );
          return CourseDetailBloc(student, repository, wishlist);
        },
        seed: () => const CourseDetailSuccess(enrollment: _enrollment),
        act: (bloc) =>
            bloc.add(const CourseDetailCertificateRequested(_enrollmentId)),
        // Dio adapter giả trả async nên chờ request POST hoàn tất
        wait: const Duration(milliseconds: 100),
        expect: () => [
          isA<CourseDetailSuccess>().having(
            (s) => s.certificateStatus,
            'status',
            CourseCertificateStatus.inProgress,
          ),
          isA<CourseDetailSuccess>()
              .having((s) => s.certificateStatus, 'status', expected)
              .having((s) => s.certificateFailure?.code, 'code', code),
        ],
        verify: (_) => expect(adapter.calls.map((r) => r.method), ['POST']),
      );
    }

    for (final enrolled in [true, false]) {
      test(
        'should use viewer fields without enrollment scan when is_enrolled=$enrolled',
        () async {
          adapter.respond = (r) {
            expect(r.path, '/api/courses/$_courseId');
            return (
              200,
              {
                'data': {
                  'id': _courseId,
                  'title': 'Course',
                  'is_enrolled': enrolled,
                  'enrollment_id': enrolled ? _enrollmentId : null,
                },
              },
            );
          };
          final bloc = CourseDetailBloc(student, repository, wishlist);
          addTearDown(bloc.close);
          final state = await loadCourse(bloc);
          expect(state.isEnrolled, enrolled);
          expect(adapter.calls, hasLength(1));
          if (enrolled)
            verify(() => student.getCourseDetail(_enrollmentId)).called(1);
        },
      );
    }

    test('should retain safe lookup when viewer fields are absent', () async {
      adapter.respond = (r) => switch (r.path) {
        '/api/courses/$_courseId' => (
          200,
          {
            'data': {'id': _courseId, 'title': 'Course'},
          },
        ),
        '/api/enrollments' => (
          200,
          {
            'data': [
              {'id': _enrollmentId, 'course_id': _courseId},
            ],
          },
        ),
        _ => throw StateError(r.path),
      };
      final bloc = CourseDetailBloc(student, repository, wishlist);
      addTearDown(bloc.close);
      expect((await loadCourse(bloc)).isEnrolled, isTrue);
      expect(adapter.calls.map((r) => r.path), [
        '/api/courses/$_courseId',
        '/api/enrollments',
      ]);
    });

    test(
      'should reload viewer enrollment on 409 ALREADY_ENROLLED regardless of message',
      () async {
        var enrolled = false;
        adapter.respond = (r) {
          if (r.method == 'POST') {
            enrolled = true;
            return (
              409,
              {
                'code': 'ALREADY_ENROLLED',
                'message': 'arbitrary translated text',
              },
            );
          }
          expect(r.path, '/api/courses/$_courseId');
          return (
            200,
            {
              'data': {
                'id': _courseId,
                'title': 'Course',
                'is_enrolled': enrolled,
                'enrollment_id': enrolled ? _enrollmentId : null,
              },
            },
          );
        };
        final bloc = CourseDetailBloc(student, repository, wishlist);
        addTearDown(bloc.close);
        await loadCourse(bloc);
        final loaded = bloc.stream.firstWhere(
          (s) => s is CourseDetailSuccess && s.isEnrolled,
        );
        bloc.add(const CourseDetailEnrollRequested());
        expect(
          (await loaded as CourseDetailSuccess).enrollment.id,
          _enrollmentId,
        );
        expect(adapter.calls.map((r) => r.path), [
          '/api/courses/$_courseId',
          '/api/courses/$_courseId/enroll',
          '/api/courses/$_courseId',
        ]);
      },
    );

    test(
      'should open ALREADY_ISSUED by returned certificate ID without scanning pages',
      () async {
        adapter.respond = (r) => switch (r.path) {
          '/api/certificates' => (
            409,
            {
              'code': 'ALREADY_ISSUED',
              'message': 'arbitrary',
              'data': {'certificate_id': 'cert-1'},
            },
          ),
          '/api/certificates/cert-1' => (
            200,
            {
              'data': {'id': 'cert-1', 'course_id': _courseId},
            },
          ),
          _ => throw StateError(r.path),
        };
        expect(
          (await repository.issueCertificate(_courseId, _enrollmentId)).id,
          'cert-1',
        );
        expect(adapter.calls.map((r) => r.method), ['POST', 'GET']);
        expect(adapter.calls.first.data, {
          'course_id': _courseId,
          'enrollment_id': _enrollmentId,
        });
      },
    );

    blocTest<CourseDetailBloc, CourseDetailState>(
      'should keep missing issued certificate distinct from enrollment eligibility',
      build: () {
        adapter.respond = (r) => r.method == 'POST'
            ? (
                409,
                {
                  'code': 'ALREADY_ISSUED',
                  'data': {'certificate_id': 'missing'},
                },
              )
            : (404, {'code': 'ERR_NOT_FOUND'});
        return CourseDetailBloc(student, repository, wishlist);
      },
      seed: () => const CourseDetailSuccess(enrollment: _enrollment),
      act: (bloc) =>
          bloc.add(const CourseDetailCertificateRequested(_enrollmentId)),
      // POST rồi GET qua Dio adapter giả async
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<CourseDetailSuccess>().having(
          (s) => s.certificateStatus,
          'status',
          CourseCertificateStatus.inProgress,
        ),
        isA<CourseDetailSuccess>()
            .having(
              (s) => s.certificateStatus,
              'status',
              CourseCertificateStatus.failure,
            )
            .having(
              (s) => s.certificateFailure?.code,
              'code',
              'CERTIFICATE_LOAD_FAILED',
            ),
      ],
    );

    test(
      'should reject malformed certificate conflict without scanning pages',
      () async {
        adapter.respond = (_) =>
            (409, {'code': 'ALREADY_ISSUED', 'data': <String, dynamic>{}});
        await expectLater(
          repository.issueCertificate(_courseId, _enrollmentId),
          throwsA(isA<DioException>()),
        );
        expect(adapter.calls, hasLength(1));
      },
    );
  });

  group('Lesson attachment Retrofit contract', () {
    test('should drop stale attachment load after a newer refresh', () async {
      final old = Completer<(int, Object)>();
      adapter.respond = (_) => adapter.calls.length == 1
          ? old.future
          : (
              200,
              {
                'data': {
                  'items': [
                    {..._attachment(), 'file_name': 'Latest.pdf'},
                  ],
                },
              },
            );
      final cubit = LessonDocumentsCubit(repository, 'lesson-1');
      addTearDown(cubit.close);
      final first = cubit.load();
      await Future<void>.delayed(Duration.zero);
      await cubit.load();
      old.complete((
        200,
        {
          'data': {
            'items': [_attachment()],
          },
        },
      ));
      await first;
      expect(cubit.state.items.single.fileName, 'Latest.pdf');
    });

    test(
      'should prevent duplicate file opens while launcher is pending',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'items': [_attachment()],
            },
          },
        );
        final pending = Completer<bool>();
        var opens = 0;
        final cubit = LessonDocumentsCubit(
          repository,
          'lesson-1',
          openUrl: (_) {
            opens++;
            return pending.future;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        final first = cubit.open('attachment-1');
        await cubit.open('attachment-1');
        expect(opens, 1);
        pending.complete(true);
        await first;
        expect(cubit.state.openingId, isNull);
      },
    );

    test(
      'should decode data.items through real Retrofit and retain optional size',
      () async {
        adapter.respond = (r) {
          expect(r.path, '/api/lessons/lesson-1/attachments');
          expect(r.method, 'GET');
          return (
            200,
            {
              'data': {
                'items': [
                  _attachment(),
                  {..._attachment(), 'file_size': null},
                ],
              },
            },
          );
        };
        final items = (await repository.getLessonAttachments(
          'lesson-1',
        )).valueOrNull!;
        expect(items.first.fileName, 'Lesson.pdf');
        expect(items.first.mimeType, 'application/pdf');
        expect(items.first.fileSize, 2048);
        expect(items.last.fileSize, isNull);
        expect(items.toString(), isNot(contains('signature')));
      },
    );

    test(
      'should refresh expired URLs and launch only fresh URL without API credentials',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'items': [
                _attachment(
                  expired: adapter.calls.length == 1,
                  url: 'https://files.example/fresh',
                ),
              ],
            },
          },
        );
        final opened = <Uri>[];
        final cubit = LessonDocumentsCubit(
          repository,
          'lesson-1',
          openUrl: (uri) async {
            opened.add(uri);
            return true;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.open('attachment-1');
        expect(adapter.calls, hasLength(2));
        expect(opened.single.toString(), 'https://files.example/fresh');
      },
    );

    test(
      'should still open when device clock makes fresh URL look expired',
      () async {
        // Đồng hồ máy chạy nhanh: mọi URL server trả đều như đã hết hạn
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'items': [_attachment(expired: true)],
            },
          },
        );
        final opened = <Uri>[];
        final cubit = LessonDocumentsCubit(
          repository,
          'lesson-1',
          openUrl: (uri) async {
            opened.add(uri);
            return true;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.open('attachment-1');
        // Tải lại 1 lần rồi vẫn mở, server tự kiểm chữ ký
        expect(adapter.calls, hasLength(2));
        expect(opened, hasLength(1));
        expect(cubit.state.failure, isNull);
      },
    );

    test('should keep loaded list when refresh during open fails', () async {
      adapter.respond = (_) => adapter.calls.length == 1
          ? (
              200,
              {
                'data': {
                  'items': [_attachment(expired: true)],
                },
              },
            )
          : (500, {'code': 'ERR_INTERNAL'});
      final cubit = LessonDocumentsCubit(
        repository,
        'lesson-1',
        openUrl: (_) async => true,
      );
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open('attachment-1');
      // Mạng chập chờn không làm biến mất danh sách đang hiện
      expect(cubit.state.status, LessonDocumentsStatus.success);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.failure, isNotNull);
    });

    test('should retry launcher once with refreshed list', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': {
            'items': [_attachment()],
          },
        },
      );
      var opened = 0;
      final cubit = LessonDocumentsCubit(
        repository,
        'lesson-1',
        openUrl: (_) async => ++opened == 2,
      );
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open('attachment-1');
      expect(opened, 2);
      expect(adapter.calls, hasLength(2));
      expect(cubit.state.failure, isNull);
    });

    for (final url in [
      'javascript:alert(1)',
      'file:///private/file',
      'http://user:pass@files.example/file',
      'ftp://files.example/file',
    ]) {
      test('should reject unsafe attachment URL $url', () async {
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'items': [_attachment(url: url)],
            },
          },
        );
        var launches = 0;
        final cubit = LessonDocumentsCubit(
          repository,
          'lesson-1',
          openUrl: (_) async {
            launches++;
            return true;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.open('attachment-1');
        expect(launches, 0);
        expect(cubit.state.failure?.code, 'ATTACHMENT_OPEN_FAILED');
      });
    }

    // Release chặn http: xem server_file_url_test (allowInsecure: false)
    test(
      'should open http attachment URL outside release (dev MinIO)',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'items': [_attachment(url: 'http://files.example/file')],
            },
          },
        );
        var launches = 0;
        final cubit = LessonDocumentsCubit(
          repository,
          'lesson-1',
          openUrl: (_) async {
            launches++;
            return true;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.open('attachment-1');
        expect(launches, 1);
        expect(cubit.state.failure, isNull);
      },
    );

    for (final (status, code) in [
      (403, 'LESSON_LOCKED'),
      (403, 'FORBIDDEN'),
      (404, 'ERR_NOT_FOUND'),
    ]) {
      test('should preserve attachment $status $code as Failure', () async {
        adapter.respond = (_) =>
            (status, {'code': code, 'message': 'arbitrary'});
        final cubit = LessonDocumentsCubit(repository, 'lesson-1');
        addTearDown(cubit.close);
        await cubit.load();
        expect(cubit.state.status, LessonDocumentsStatus.failure);
        expect(
          cubit.state.failure,
          isA<ServerFailure>().having((f) => f.code, 'code', code),
        );
      });
    }

    test('should render successful empty list as success', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': {'items': <Object>[]},
        },
      );
      final cubit = LessonDocumentsCubit(repository, 'lesson-1');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.status, LessonDocumentsStatus.success);
      expect(cubit.state.items, isEmpty);
    });
  });
}
