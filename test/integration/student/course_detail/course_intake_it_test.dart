// IT khoá cohort: delivery_mode → nhãn, open-classes + intake-subscription,
// ghi danh miễn phí 409 COURSE_NO_OPEN_CLASS. Retrofit → repository → UI thật.
import 'dart:async';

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
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';

import '../support/student_it_harness.dart';
import 't3_fixtures.dart';

const _cid = 'course-cohort-1';
const _switch = Key('course_intake_switch');

Map<String, Object?> _openClass({bool isFull = false}) => {
  'id': 'class-1',
  'name': 'Lớp A',
  'max_students': 10,
  'student_count': isFull ? 10 : 3,
  'seats_left': isFull ? 0 : 7,
  'is_full': isFull,
  'is_member': false,
};

void main() {
  group('CourseDetailScreen intake', () {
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

    void intake(String method, int status, Object body) => backend.reply(
      method,
      '/api/courses/:id/intake-subscription',
      status,
      body,
    );

    Future<CourseDetailBloc> pump(
      WidgetTester tester, {
      AuthState? auth,
      Locale locale = const Locale('vi'),
    }) async {
      final bloc = CourseDetailBloc(
        wiring.studentRepo,
        wiring.courseRepo,
        wiring.wishlistRepo,
        authRepository: wiring.auth,
      )..add(const CourseDetailStarted(_cid, isEnrollment: false));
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
          ),
        );
        await tester.pumpAndSettle();
      });
      return bloc;
    }

    Future<void> tap(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    bool switchValue(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byKey(_switch)).value;

    testWidgets('should label course by delivery_mode', (tester) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'self_paced'));
      await pump(tester);
      expect(find.text(vi.courseDeliverySelfPaced), findsOneWidget);
      expect(backend.callsTo('GET', '/api/courses/:id/open-classes'), isEmpty);
      expect(find.byKey(_switch), findsNothing);
    });

    testWidgets('should not label course when delivery_mode is missing', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false));
      await pump(tester);
      expect(find.byKey(const Key('course_delivery_mode_badge')), findsNothing);
    });

    testWidgets('should hide intake toggle when an open class has seats', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      backend.reply(
        'GET',
        '/api/courses/:id/open-classes',
        200,
        ok([_openClass(isFull: true), _openClass()]),
      );
      await pump(tester);

      expect(find.text(vi.courseDeliveryCohort), findsOneWidget);
      expect(find.byKey(_switch), findsNothing);
      expect(find.byKey(const Key('course_enroll_button')), findsOneWidget);
      expect(
        backend.callsTo('GET', '/api/courses/:id/intake-subscription'),
        isEmpty,
      );
    });

    testWidgets('should subscribe then unsubscribe when no open class', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      backend.reply(
        'GET',
        '/api/courses/:id/open-classes',
        200,
        ok([_openClass(isFull: true)]),
      );
      intake('GET', 200, ok({'subscribed': false}));
      intake('POST', 200, ok({'subscribed': true}));
      intake('DELETE', 200, ok({'subscribed': false}));
      await pump(tester);

      // Không có lớp còn chỗ → ẩn nút ghi danh, hiện toggle
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      expect(find.text(vi.courseNoOpenClassSubtitle), findsOneWidget);
      expect(switchValue(tester), isFalse);
      expect(
        backend
            .callsTo('GET', '/api/courses/:id/intake-subscription')
            .single
            .uri
            .path,
        '/api/courses/$_cid/intake-subscription',
      );

      await tap(tester, _switch);
      expect(
        backend.callsTo('POST', '/api/courses/:id/intake-subscription'),
        hasLength(1),
      );
      expect(switchValue(tester), isTrue);
      expect(find.text(vi.courseIntakeSubscribed), findsOneWidget);

      await tap(tester, _switch);
      expect(
        backend.callsTo('DELETE', '/api/courses/:id/intake-subscription'),
        hasLength(1),
      );
      expect(switchValue(tester), isFalse);
      expect(find.text(vi.courseIntakeUnsubscribed), findsOneWidget);
    });

    testWidgets(
      'should hide toggle and reload course on COURSE_HAS_OPEN_CLASS',
      (tester) async {
        course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
        backend.reply('GET', '/api/courses/:id/open-classes', 200, ok([]));
        intake('GET', 200, ok({'subscribed': false}));
        intake('POST', 409, err('COURSE_HAS_OPEN_CLASS'));
        await pump(tester);
        final before = backend.callsTo('GET', '/api/courses/:id').length;

        await tap(tester, _switch);

        expect(find.text(vi.courseIntakeHasOpenClass), findsOneWidget);
        expect(find.byKey(_switch), findsNothing);
        expect(
          backend.callsTo('GET', '/api/courses/:id').length,
          greaterThan(before),
        );
      },
    );

    testWidgets('should rollback toggle and explain on 500', (tester) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      backend.reply('GET', '/api/courses/:id/open-classes', 200, ok([]));
      intake('GET', 200, ok({'subscribed': true}));
      intake('DELETE', 500, err('INTERNAL'));
      await pump(tester);

      await tap(tester, _switch);

      expect(switchValue(tester), isTrue);
      expect(find.text(vi.courseIntakeUpdateFailed), findsOneWidget);
    });

    testWidgets('should map free enroll 409 COURSE_NO_OPEN_CLASS to toggle', (
      tester,
    ) async {
      // Thiếu delivery_mode (backend cũ) nhưng enroll báo chưa mở lớp
      course(courseJson(_cid, isEnrolled: false));
      backend.reply(
        'POST',
        '/api/courses/:id/enroll',
        409,
        err('COURSE_NO_OPEN_CLASS'),
      );
      intake('GET', 200, ok({'subscribed': false}));
      final bloc = await pump(tester);

      await tap(tester, const Key('course_enroll_button'));

      expect(
        (bloc.state as CourseDetailSuccess).accessStatus,
        CourseAccessStatus.noOpenClass,
      );
      expect(find.text(vi.courseEnrollNoOpenClass), findsOneWidget);
      expect(find.text(vi.courseNoOpenClassHeadline), findsOneWidget);
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      expect(find.byKey(_switch), findsOneWidget);
      // Server đã báo chưa mở lớp → không gọi lại open-classes
      expect(backend.callsTo('GET', '/api/courses/:id/open-classes'), isEmpty);
    });

    testWidgets('should keep enroll button when open-classes fails', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      backend.reply(
        'GET',
        '/api/courses/:id/open-classes',
        500,
        err('INTERNAL'),
      );
      await pump(tester);

      // Chưa biết còn lớp không → không kết luận "chưa mở lớp"
      final button = find.byKey(const Key('course_enroll_button'));
      expect(button, findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      expect(find.text(vi.courseNoOpenClassSubtitle), findsNothing);
      expect(find.byKey(_switch), findsNothing);
      expect(
        backend.callsTo('GET', '/api/courses/:id/intake-subscription'),
        isEmpty,
      );
    });

    testWidgets(
      'should keep no-open-class state when only subscription fails',
      (tester) async {
        course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
        backend.reply('GET', '/api/courses/:id/open-classes', 200, ok([]));
        intake('GET', 500, err('INTERNAL'));
        await pump(tester);

        expect(find.byKey(const Key('course_enroll_button')), findsNothing);
        expect(find.text(vi.courseNoOpenClassSubtitle), findsOneWidget);
        expect(find.byKey(const Key('course_intake_retry')), findsOneWidget);
      },
    );

    testWidgets('should disable enroll while checking open classes', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      final gate = Completer<void>();
      backend.on('GET', '/api/courses/:id/open-classes', (_) async {
        await gate.future;
        return (200, ok([_openClass()]));
      });
      final bloc = CourseDetailBloc(
        wiring.studentRepo,
        wiring.courseRepo,
        wiring.wishlistRepo,
        authRepository: wiring.auth,
      )..add(const CourseDetailStarted(_cid, isEnrollment: false));
      addTearDown(bloc.close);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          studentApp(
            MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(
                  value: authBloc(authAs('STUDENT')),
                ),
                BlocProvider<CourseDetailBloc>.value(value: bloc),
              ],
              child: const CourseDetailScreen(),
            ),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
      });
      final button = find.byKey(const Key('course_enroll_button'));
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      gate.complete();
      await mockNetworkImagesFor(() => tester.pumpAndSettle());
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    });

    testWidgets('should not show toggle for parent session', (tester) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      await pump(tester, auth: authAs('PARENT'));
      expect(find.byKey(_switch), findsNothing);
      expect(backend.callsTo('GET', '/api/courses/:id/open-classes'), isEmpty);
    });

    testWidgets('should show retry when intake status fails to load', (
      tester,
    ) async {
      course(courseJson(_cid, isEnrolled: false, deliveryMode: 'cohort'));
      backend.reply('GET', '/api/courses/:id/open-classes', 200, ok([]));
      intake('GET', 500, err('INTERNAL'));
      await pump(tester, locale: const Locale('en'));

      expect(find.byKey(const Key('course_intake_retry')), findsOneWidget);
      intake('GET', 200, ok({'subscribed': true}));
      await tap(tester, const Key('course_intake_retry'));

      expect(switchValue(tester), isTrue);
      expect(find.text(en.courseIntakeNotifyTitle), findsOneWidget);
    });
  });
}
