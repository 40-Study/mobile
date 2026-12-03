// IT chi tiết khoá: Retrofit → repository → CourseDetailBloc → screen thật.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';

import '../support/student_it_harness.dart';
import 't3_fixtures.dart';

const _cid = 'course-1';
const _eid = 'enroll-1';

void main() {
  group('CourseDetailScreen', () {
    late FakeBackend backend;
    late T3Wiring wiring;

    setUp(() async {
      backend = FakeBackend()
        ..reply('GET', '/api/wishlist/ids', 200, ok({'course_ids': <String>[]}))
        ..reply('GET', '/api/courses/:id/reviews', 200, ok(reviewPage([])));
      wiring = T3Wiring(fakeDio(backend), prefs: await freshPrefs());
      GetIt.instance.registerSingleton<CourseRepository>(wiring.courseRepo);
    });

    tearDown(() => GetIt.instance.reset());

    void course(Map<String, Object?> json) =>
        backend.reply('GET', '/api/courses/:id', 200, ok(json));

    Future<CourseDetailBloc> pump(
      WidgetTester tester, {
      String id = _cid,
      bool isEnrollment = false,
      AuthState? auth,
      Locale locale = const Locale('vi'),
      ThemeMode themeMode = ThemeMode.light,
    }) async {
      final bloc = CourseDetailBloc(
        wiring.studentRepo,
        wiring.courseRepo,
        wiring.wishlistRepo,
        authRepository: wiring.auth,
      )..add(CourseDetailStarted(id, isEnrollment: isEnrollment));
      addTearDown(bloc.close);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          studentApp(
            MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(
                  value: authBloc(auth ?? authAs('STUDENT')),
                ),
                BlocProvider<CourseDetailBloc>.value(value: bloc),
              ],
              child: const CourseDetailScreen(),
            ),
            locale: locale,
            themeMode: themeMode,
          ),
        );
        await tester.pumpAndSettle();
      });
      return bloc;
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    testWidgets('should load preview course and wishlist ids from server', (
      tester,
    ) async {
      course(courseJson(_cid, title: 'Hoá học 11', isEnrolled: false));
      await pump(tester);

      expect(
        backend.callsTo('GET', '/api/courses/:id').single.uri.path,
        '/api/courses/$_cid',
      );
      expect(backend.callsTo('GET', '/api/wishlist/ids'), hasLength(1));
      expect(find.text('Hoá học 11'), findsWidgets);
      expect(find.text(vi.freeCourse), findsOneWidget);
      expect(find.byKey(const Key('course_enroll_button')), findsOneWidget);
    });

    testWidgets('should enroll free course then reload enrollment detail', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend
        ..reply(
          'POST',
          '/api/courses/:id/enroll',
          201,
          ok({'id': 'e-new', 'course_id': _cid, 'status': 'active'}),
        )
        ..reply(
          'GET',
          '/api/enrollments/:id',
          200,
          ok(enrollmentJson('e-new', courseId: _cid, progress: 0)),
        );
      final bloc = await pump(tester);
      await tapKey(tester, 'course_enroll_button');

      expect(
        backend.callsTo('POST', '/api/courses/:id/enroll').single.uri.path,
        '/api/courses/$_cid/enroll',
      );
      expect(
        backend.callsTo('GET', '/api/enrollments/:id').single.uri.path,
        '/api/enrollments/e-new',
      );
      expect(
        (bloc.state as CourseDetailSuccess).accessStatus,
        CourseAccessStatus.enrolled,
      );
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      expect(wiring.prefs.getString('last_accessed_enrollment_id'), 'e-new');
    });

    testWidgets('should call enroll API only once on double tap', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend
        ..on('POST', '/api/courses/:id/enroll', (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return (201, ok({'id': 'e-new', 'course_id': _cid}));
        })
        ..reply(
          'GET',
          '/api/enrollments/:id',
          200,
          ok(enrollmentJson('e-new', courseId: _cid)),
        );
      await pump(tester);
      final button = find.byKey(const Key('course_enroll_button'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/courses/:id/enroll'), hasLength(1));
    });

    for (final (status, code, access, headline) in [
      (
        409,
        'COURSE_NOT_FOR_SALE',
        CourseAccessStatus.notForSale,
        vi.studentCourseNotForSaleHeadline,
      ),
      (
        404,
        'NOT_FOUND',
        CourseAccessStatus.unavailable,
        vi.studentCourseUnavailableHeadline,
      ),
      (
        403,
        'FORBIDDEN',
        CourseAccessStatus.notEligible,
        vi.studentCourseNotEligibleHeadline,
      ),
      (402, 'PAYMENT_REQUIRED', CourseAccessStatus.paid, null),
    ]) {
      testWidgets('should map enroll HTTP $status to $access', (tester) async {
        course(courseJson(_cid, isEnrolled: false));
        backend.reply('POST', '/api/courses/:id/enroll', status, err(code));
        final bloc = await pump(tester);
        await tapKey(tester, 'course_enroll_button');

        expect((bloc.state as CourseDetailSuccess).accessStatus, access);
        expect(find.byKey(const Key('course_enroll_button')), findsNothing);
        if (headline != null) expect(find.text(headline), findsOneWidget);
        expect(backend.callsTo('GET', '/api/enrollments/:id'), isEmpty);
      });
    }

    testWidgets('should reload existing enrollment on 409 ALREADY_ENROLLED', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend.reply(
        'POST',
        '/api/courses/:id/enroll',
        409,
        err('ALREADY_ENROLLED'),
      );
      await pump(tester);
      // Server giờ trả viewer fields đã ghi danh
      course(courseJson(_cid, isEnrolled: true, enrollmentId: _eid));
      backend.reply(
        'GET',
        '/api/enrollments/:id',
        200,
        ok(enrollmentJson(_eid, courseId: _cid, progress: 30)),
      );
      await tapKey(tester, 'course_enroll_button');

      expect(
        backend.callsTo('GET', '/api/enrollments/:id').single.uri.path,
        '/api/enrollments/$_eid',
      );
      expect(find.text('30%'), findsOneWidget);
    });

    testWidgets('should show price and no enroll CTA for paid course', (
      tester,
    ) async {
      course(courseJson(_cid, price: '599000', isEnrolled: false));
      await pump(tester);
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      // Mua trên app: không còn ghi chú "mua trên web"
      expect(find.text(vi.studentCoursePaidSubtitle), findsNothing);
      expect(find.text('599.000đ'), findsOneWidget);
    });

    testWidgets('should treat archived course as not for sale', (tester) async {
      course(courseJson(_cid, status: 'archived', isEnrolled: false));
      await pump(tester);
      expect(find.text(vi.studentCourseNotForSaleHeadline), findsOneWidget);
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
    });

    testWidgets('should hide enroll CTA for parent session', (tester) async {
      course(courseJson(_cid, isEnrolled: false));
      await pump(tester, auth: authAs('PARENT'));
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
    });

    testWidgets('should open enrollment by enrollment_id from course viewer', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: true, enrollmentId: _eid));
      backend.reply(
        'GET',
        '/api/enrollments/:id',
        200,
        ok(enrollmentJson(_eid, courseId: _cid, progress: 50)),
      );
      await pump(tester);
      expect(find.text('50%'), findsOneWidget);
      expect(backend.callsTo('GET', '/api/enrollments'), isEmpty);
    });

    testWidgets('should scan /api/enrollments when viewer fields missing', (
      tester,
    ) async {
      course(courseJson(_cid));
      backend
        ..reply(
          'GET',
          '/api/enrollments',
          200,
          ok([enrollmentJson(_eid, courseId: _cid, progress: 20)]),
        )
        ..reply(
          'GET',
          '/api/enrollments/:id',
          200,
          ok(enrollmentJson(_eid, courseId: _cid, progress: 20)),
        );
      await pump(tester);
      final scan = backend.callsTo('GET', '/api/enrollments').single;
      expect(scan.queryParameters['page_size'], 100);
      expect(find.text('20%'), findsOneWidget);
    });

    testWidgets('should show error then load on retry after 500', (
      tester,
    ) async {
      backend.reply('GET', '/api/courses/:id', 500, err('INTERNAL'));
      await pump(tester);
      expect(find.text(vi.courseLoadError), findsOneWidget);

      course(courseJson(_cid, title: 'Sau khi thử lại', isEnrolled: false));
      await tester.tap(find.text(vi.tryAgainButton));
      await tester.pumpAndSettle();
      expect(find.text('Sau khi thử lại'), findsWidgets);
    });

    testWidgets(
      'should keep HTTP status so 404/offline show specific messages',
      (tester) async {
        backend.reply('GET', '/api/courses/:id', 404, err('NOT_FOUND'));
        await pump(tester);
        // Title + message đều là courseLoadError khi 404
        expect(find.text(vi.courseLoadError), findsNWidgets(2));

        backend.failNetwork('GET', '/api/courses/:id');
        await tester.tap(find.text(vi.tryAgainButton));
        await tester.pumpAndSettle();
        expect(find.text(vi.errorNetworkError), findsOneWidget);
      },
    );

    testWidgets('should not crash on malformed course JSON', (tester) async {
      backend.reply('GET', '/api/courses/:id', 200, ok('not-a-map'));
      await pump(tester);
      expect(find.text(vi.courseLoadError), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should POST wishlist then DELETE when heart toggled', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend
        ..reply('POST', '/api/wishlist', 201, ok(null))
        ..reply('DELETE', '/api/wishlist/:id', 200, ok(null));
      await pump(tester);

      await tapKey(tester, 'course_enrollment_bar_wishlist');
      expect(backend.callsTo('POST', '/api/wishlist').single.data, {
        'course_id': _cid,
      });
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await tapKey(tester, 'course_detail_header_bookmark');
      expect(
        backend.callsTo('DELETE', '/api/wishlist/:id').single.uri.path,
        '/api/wishlist/$_cid',
      );
      expect(find.byIcon(Icons.favorite_outline_rounded), findsOneWidget);
    });

    testWidgets('should rollback heart and show session expired on 401', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend.reply('POST', '/api/wishlist', 401, err('UNAUTHORIZED'));
      await pump(tester);
      await tapKey(tester, 'course_enrollment_bar_wishlist');
      expect(find.byIcon(Icons.favorite_outline_rounded), findsOneWidget);
      expect(find.text(vi.studentSessionExpired), findsOneWidget);
    });

    testWidgets('should lock hearts and offer retry when wishlist ids fail', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      backend.failNetwork('GET', '/api/wishlist/ids');
      await pump(tester);
      expect(find.byIcon(Icons.help_outline), findsNWidgets(2));
      await tapKey(tester, 'course_enrollment_bar_wishlist');
      expect(backend.callsTo('POST', '/api/wishlist'), isEmpty);

      backend.reply(
        'GET',
        '/api/wishlist/ids',
        200,
        ok({
          'course_ids': [_cid],
        }),
      );
      await tester.tap(find.byIcon(Icons.refresh).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });

    testWidgets('should explain share is unavailable', (tester) async {
      course(courseJson(_cid, isEnrolled: false));
      await pump(tester);
      await tapKey(tester, 'course_detail_header_share');
      expect(find.text(vi.studentCourseShareUnavailable), findsOneWidget);
    });

    group('certificate', () {
      setUp(() {
        course(courseJson(_cid, title: 'Khoá xong'));
        backend.reply(
          'GET',
          '/api/enrollments/:id',
          200,
          ok(
            enrollmentJson(
              _eid,
              courseId: _cid,
              progress: 100,
              status: 'completed',
            ),
          ),
        );
      });

      testWidgets('should POST certificate and open detail when issued', (
        tester,
      ) async {
        backend.reply(
          'POST',
          '/api/certificates',
          201,
          ok({'id': 'cert-1', 'course_id': _cid, 'certificate_number': 'C-1'}),
        );
        await pump(tester, id: _eid, isEnrollment: true);
        await tapKey(tester, 'course_view_certificate_button');

        expect(backend.callsTo('POST', '/api/certificates').single.data, {
          'course_id': _cid,
          'enrollment_id': _eid,
        });
        expect(find.byType(CertificateDetailScreen), findsOneWidget);
      });

      testWidgets('should GET existing cert on 409 ALREADY_ISSUED', (
        tester,
      ) async {
        backend
          ..reply('POST', '/api/certificates', 409, {
            'code': 'ALREADY_ISSUED',
            'message': 'issued',
            'data': {'certificate_id': 'cert-9'},
          })
          ..reply(
            'GET',
            '/api/certificates/:id',
            200,
            ok({'id': 'cert-9', 'course_id': _cid}),
          );
        await pump(tester, id: _eid, isEnrollment: true);
        await tapKey(tester, 'course_view_certificate_button');

        expect(
          backend.callsTo('GET', '/api/certificates/:id').single.uri.path,
          '/api/certificates/cert-9',
        );
        expect(find.byType(CertificateDetailScreen), findsOneWidget);
      });

      testWidgets('should explain not eligible on 400 NOT_ELIGIBLE', (
        tester,
      ) async {
        backend.reply('POST', '/api/certificates', 400, err('NOT_ELIGIBLE'));
        await pump(tester, id: _eid, isEnrollment: true);
        await tapKey(tester, 'course_view_certificate_button');
        expect(find.text(vi.studentCertificateNotEligible), findsOneWidget);
        expect(find.byType(CertificateDetailScreen), findsNothing);
      });

      testWidgets('should show generic error on 500', (tester) async {
        backend.reply('POST', '/api/certificates', 500, err('INTERNAL'));
        await pump(tester, id: _eid, isEnrollment: true);
        await tapKey(tester, 'course_view_certificate_button');
        expect(find.text(vi.errorUnknown), findsOneWidget);
        expect(find.byType(CertificateDetailScreen), findsNothing);
      });
    });

    testWidgets('should render tabs at all viewports, scales and dark mode', (
      tester,
    ) async {
      course(
        courseJson(
          _cid,
          title: '<b>Khoá</b> ${'tiếng Việt rất dài 🎓 ' * 20}',
          price: 123456789,
          students: 1234567,
          rating: 4.95,
          totalRatings: 99999,
          instructorName: 'Giảng viên ${'Nguyễn ' * 20}',
          isEnrolled: false,
          sections: [
            for (var s = 0; s < 20; s++)
              {
                'id': 's$s',
                'title': 'Chương $s ${'dài ' * 15}',
                'lessons': [
                  for (var l = 0; l < 10; l++)
                    {'id': 'l$s-$l', 'title': 'Bài $l', 'duration_minutes': 9},
                ],
              },
          ],
        ),
      );
      expect(
        await layoutIssues(tester, (mode) => pump(tester, themeMode: mode)),
        isEmpty,
      );
    });

    testWidgets('should render English access texts', (tester) async {
      course(courseJson(_cid, price: 100000, isEnrolled: false));
      await pump(tester, locale: const Locale('en'));
      expect(find.text(en.studentCoursePaidSubtitle), findsNothing);
      expect(find.text(en.studentCourseNotForSaleHeadline), findsNothing);
      expect(find.text('100.000đ'), findsOneWidget);
    });

    testWidgets(
      'should not show Vietnamese hero labels in English',
      (tester) async {
        course(courseJson(_cid, students: 3, isEnrolled: false));
        await pump(tester, locale: const Locale('en'));
        expect(find.textContaining('học viên'), findsNothing);
        expect(find.text('Chưa bắt đầu'), findsNothing);
      },
    );
  });
}
