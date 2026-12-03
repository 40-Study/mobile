import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

import '../../../../support/student_commerce_fixtures.dart';

class _LessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

class _WishlistRepo extends Mock implements WishlistRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockCourseDetailBloc
    extends MockBloc<CourseDetailEvent, CourseDetailState>
    implements CourseDetailBloc {}

const _courseId = '7f1c2a9e-0000-4000-8000-000000000002';
const _enrollmentId = '7f1c2a9e-0000-4000-8000-0000000000e1';

CourseDetailSuccess _preview(CourseModel course) => CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: '',
    courseId: course.id,
    course: course,
    status: 'preview',
  ),
);

const _completed = CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: _enrollmentId,
    courseId: _courseId,
    course: CourseModel(id: _courseId, title: 'Done'),
    status: 'completed',
    progressPercentage: 100,
  ),
);

const _cert = CertificateModel(
  id: 'cert-1',
  courseId: _courseId,
  courseTitle: 'Done',
  certificateNumber: 'CERT-001',
);

void main() {
  group('CourseDetailScreen', () {
    late _MockCourseDetailBloc bloc;
    late _AuthBloc auth;

    setUpAll(() => registerFallbackValue(const CourseDetailRefreshed()));

    setUp(() {
      bloc = _MockCourseDetailBloc();
      auth = _AuthBloc();
      when(() => auth.state).thenReturn(
        const AuthAuthenticated(
          user: UserModel(id: 'student'),
          activeProfile: ProfileModel(id: 'student-role', roleName: 'STUDENT'),
        ),
      );
    });

    Future<void> pump(
      WidgetTester tester, {
      bool openCertificate = false,
      Map<String, WidgetBuilder> routes = const {},
      Locale locale = const Locale('vi'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          routes: routes,
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<CourseDetailBloc>.value(value: bloc),
            ],
            child: CourseDetailScreen(openCertificate: openCertificate),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('should show enroll button for free course and send event', (
      tester,
    ) async {
      final state = _preview(
        const CourseModel(id: _courseId, title: 'Free', price: 0),
      );
      when(() => bloc.state).thenReturn(state);

      await pump(tester);
      await tester.tap(find.byKey(const Key('course_enroll_button')));

      verify(() => bloc.add(const CourseDetailEnrollRequested())).called(1);
    });

    testWidgets('should send guest to login with the course ID', (
      tester,
    ) async {
      when(() => auth.state).thenReturn(AuthUnauthenticated());
      when(
        () => bloc.state,
      ).thenReturn(_preview(const CourseModel(id: _courseId, title: 'Free')));

      await pump(
        tester,
        routes: {
          'login': (context) =>
              Text(ModalRoute.of(context)!.settings.arguments! as String),
        },
      );
      await tester.tap(find.byKey(const Key('course_enroll_button')));
      await tester.pumpAndSettle();

      expect(find.text(_courseId), findsOneWidget);
      verifyNever(() => bloc.add(const CourseDetailEnrollRequested()));
    });

    testWidgets(
      'should reopen course after guest login removes original routes',
      (tester) async {
        final nextBloc = _MockCourseDetailBloc();
        when(() => nextBloc.state).thenReturn(const CourseDetailInProgress());
        diContainer.registerFactory<CourseDetailBloc>(() => nextBloc);
        addTearDown(() => diContainer.unregister<CourseDetailBloc>());
        when(() => auth.state).thenReturn(AuthUnauthenticated());
        when(
          () => bloc.state,
        ).thenReturn(_preview(const CourseModel(id: _courseId, title: 'Free')));
        await pump(
          tester,
          routes: {
            'login': (loginContext) => Scaffold(
              body: TextButton(
                onPressed: () {
                  when(() => auth.state).thenReturn(
                    const AuthAuthenticated(
                      user: UserModel(id: 'student'),
                      activeProfile: ProfileModel(
                        id: 'student-role',
                        roleName: 'STUDENT',
                      ),
                    ),
                  );
                  Navigator.of(loginContext).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('Landing')),
                    ),
                    (_) => false,
                  );
                },
                child: const Text('Finish login'),
              ),
            ),
          },
        );
        await tester.tap(find.byKey(const Key('course_enroll_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Finish login'));
        // nextBloc đang InProgress (spinner) nên không pumpAndSettle được
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(CourseDetailScreen), findsOneWidget);
        verify(
          () => nextBloc.add(
            const CourseDetailStarted(_courseId, isEnrollment: false),
          ),
        ).called(1);
      },
    );

    testWidgets('should request certificate once after loading enrollment', (
      tester,
    ) async {
      final states = StreamController<CourseDetailState>();
      addTearDown(states.close);
      whenListen(
        bloc,
        states.stream,
        initialState: const CourseDetailInProgress(),
      );
      await pump(tester, openCertificate: true);

      states
        ..add(_completed)
        ..add(_completed.copyWith(isBookmarked: true));
      await tester.pump();

      verify(
        () => bloc.add(const CourseDetailCertificateRequested(_enrollmentId)),
      ).called(1);
    });

    testWidgets('should hide the free enrollment CTA for parents', (
      tester,
    ) async {
      when(() => auth.state).thenReturn(
        const AuthAuthenticated(
          user: UserModel(id: 'parent'),
          activeProfile: ProfileModel(id: 'parent-role', roleName: 'PARENT'),
        ),
      );
      when(
        () => bloc.state,
      ).thenReturn(_preview(const CourseModel(id: _courseId, title: 'Free')));

      await pump(tester);
      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
    });

    testWidgets('should disable enroll button while enrolling', (tester) async {
      when(() => bloc.state).thenReturn(
        _preview(
          const CourseModel(id: _courseId, title: 'Free'),
        ).copyWith(isEnrolling: true),
      );

      await pump(tester);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('course_enroll_button')),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('should offer price, add to cart and buy now for paid course', (
      tester,
    ) async {
      diContainer.registerSingleton<CommerceRepository>(
        createFixtureCommerceRepository(),
      );
      addTearDown(() => diContainer.unregister<CommerceRepository>());
      when(() => bloc.state).thenReturn(
        _preview(
          const CourseModel(
            id: _courseId,
            title: 'Paid',
            price: 1500000,
            discountPrice: 1200000,
            isFree: true,
          ),
        ),
      );

      await pump(tester);
      await tester.pump();

      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      expect(find.byKey(const Key('course_buy_now_button')), findsOneWidget);
      expect(
        find.byKey(const Key('course_add_to_cart_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('course_detail_header_cart')),
        findsOneWidget,
      );
      expect(find.text('1.200.000 đ'), findsOneWidget);
      expect(find.textContaining('mua trên web'), findsNothing);
      // Chờ request giỏ hàng giả xong để không còn timer treo
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('should show trial chip and lock reason for guest lessons', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        _preview(
          const CourseModel(
            id: _courseId,
            title: 'Paid',
            price: 199000,
            sections: [
              SectionModel(
                id: 's1',
                title: 'Chương 1',
                lessons: [
                  LessonModel(id: 'l1', title: 'Python là gì', isPreview: true),
                  LessonModel(
                    id: 'l2',
                    title: 'Biến',
                    locked: true,
                    lockReason: 'not_enrolled',
                  ),
                ],
              ),
            ],
          ),
        ).copyWith(expandedSections: {'s1'}),
      );

      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester);
      await tester.tap(find.widgetWithText(Tab, 'Bài học'));
      await tester.pumpAndSettle();

      expect(find.text('Học thử'), findsWidgets);
      expect(find.textContaining('Ghi danh để mở bài'), findsWidgets);
      final locked = find.byKey(const Key('lesson_preview_l2')).first;
      await tester.ensureVisible(locked);
      await tester.tap(locked);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('Ghi danh để mở bài'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should not offer enroll CTA when server says not for sale', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        _preview(
          const CourseModel(id: _courseId, title: 'Free'),
        ).copyWith(accessOverride: CourseAccessStatus.notForSale),
      );

      await pump(tester);

      expect(find.byKey(const Key('course_enroll_button')), findsNothing);
      expect(find.text('Khóa học đã ngừng bán'), findsOneWidget);
    });

    testWidgets(
      'should not offer enroll CTA when course is unavailable (404)',
      (tester) async {
        when(() => bloc.state).thenReturn(
          _preview(
            const CourseModel(id: _courseId, title: 'Free'),
          ).copyWith(accessOverride: CourseAccessStatus.unavailable),
        );

        await pump(tester);

        expect(find.byKey(const Key('course_enroll_button')), findsNothing);
        expect(find.text('Khóa học không khả dụng'), findsOneWidget);
      },
    );

    testWidgets(
      'should request certificate via bloc instead of opening cached one',
      (tester) async {
        when(() => bloc.state).thenReturn(
          _completed.copyWith(
            certificate: _cert,
            certificateStatus: CourseCertificateStatus.ready,
          ),
        );

        await pump(tester);
        await tester.tap(
          find.byKey(const Key('course_view_certificate_button')),
        );
        await tester.pumpAndSettle();

        verify(
          () => bloc.add(const CourseDetailCertificateRequested(_enrollmentId)),
        ).called(1);
        expect(find.byType(CertificateDetailScreen), findsNothing);
      },
    );

    testWidgets('should open certificate after server confirms request', (
      tester,
    ) async {
      final controller = StreamController<CourseDetailState>();
      addTearDown(controller.close);
      whenListen(bloc, controller.stream, initialState: _completed);

      await pump(tester);
      controller.add(
        _completed.copyWith(
          certificateStatus: CourseCertificateStatus.inProgress,
        ),
      );
      await tester.pump();
      expect(find.byType(CertificateDetailScreen), findsNothing);

      controller.add(
        _completed.copyWith(
          certificate: _cert,
          certificateStatus: CourseCertificateStatus.ready,
        ),
      );
      await tester.pumpAndSettle();

      final screen = tester.widget<CertificateDetailScreen>(
        find.byType(CertificateDetailScreen),
      );
      expect(screen.certificate.id, 'cert-1');
    });

    testWidgets('should show message when certificate is not ready', (
      tester,
    ) async {
      final controller = StreamController<CourseDetailState>();
      addTearDown(controller.close);
      whenListen(bloc, controller.stream, initialState: _completed);

      await pump(tester);
      controller
        ..add(
          _completed.copyWith(
            certificateStatus: CourseCertificateStatus.inProgress,
          ),
        )
        ..add(
          _completed.copyWith(
            certificateStatus: CourseCertificateStatus.notReady,
            certificateFailure: const ServerFailure(
              statusCode: 400,
              code: 'NOT_ELIGIBLE',
            ),
          ),
        );
      await tester.pumpAndSettle();

      expect(find.byType(CertificateDetailScreen), findsNothing);
      expect(
        find.text('Hãy hoàn thành khóa học trước khi nhận chứng chỉ.'),
        findsOneWidget,
      );
    });

    testWidgets('should not open certificate when bookmark state changes', (
      tester,
    ) async {
      final controller = StreamController<CourseDetailState>();
      addTearDown(controller.close);
      whenListen(bloc, controller.stream, initialState: _completed);

      await pump(tester);
      // Certificate có trong state nhưng không có request vừa kết thúc
      controller.add(
        _completed.copyWith(certificate: _cert, isBookmarked: true),
      );
      await tester.pumpAndSettle();
      controller.add(
        _completed.copyWith(
          certificate: _cert,
          certificateStatus: CourseCertificateStatus.ready,
          isBookmarked: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CertificateDetailScreen), findsNothing);
    });

    testWidgets(
      'should send bookmark toggle from bottom bar and header hearts',
      (tester) async {
        when(() => bloc.state).thenReturn(_completed);

        await pump(tester);
        await tester.tap(
          find.byKey(const Key('course_enrollment_bar_wishlist')),
        );
        await tester.tap(
          find.byKey(const Key('course_detail_header_bookmark')),
        );

        verify(() => bloc.add(const CourseDetailBookmarkToggled())).called(2);
      },
    );

    testWidgets('should show saved heart and disable it while pending', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        _completed.copyWith(isBookmarked: true, isBookmarkUpdating: true),
      );

      await pump(tester);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('course_enrollment_bar_wishlist')),
      );

      expect(button.onPressed, isNull);
      expect(
        find.descendant(
          of: find.byKey(const Key('course_enrollment_bar_wishlist')),
          matching: find.byIcon(Icons.favorite_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should show snackbar when bookmark request fails', (
      tester,
    ) async {
      final controller = StreamController<CourseDetailState>();
      addTearDown(controller.close);
      whenListen(bloc, controller.stream, initialState: _completed);

      await pump(tester);
      controller.add(
        _completed.copyWith(bookmarkError: const NetworkFailure()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lỗi kết nối mạng'), findsOneWidget);
      expect(find.byType(CertificateDetailScreen), findsNothing);
    });
    group('wishlist hearts', () {
      final header = find.byKey(const Key('course_detail_header_bookmark'));
      final bar = find.byKey(const Key('course_enrollment_bar_wishlist'));

      testWidgets('should show the same saved state in header and bottom bar', (
        tester,
      ) async {
        when(
          () => bloc.state,
        ).thenReturn(_completed.copyWith(isBookmarked: true));
        await pump(tester);

        expect(
          find.descendant(
            of: header,
            matching: find.byIcon(Icons.bookmark_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bar,
            matching: find.byIcon(Icons.favorite_rounded),
          ),
          findsOneWidget,
        );
      });

      testWidgets('should send one toggle event from each heart', (
        tester,
      ) async {
        when(() => bloc.state).thenReturn(_completed);
        await pump(tester);

        await tester.tap(header);
        await tester.tap(bar);

        verify(() => bloc.add(const CourseDetailBookmarkToggled())).called(2);
      });

      testWidgets('should lock both hearts when saved state is unknown', (
        tester,
      ) async {
        when(() => bloc.state).thenReturn(
          CourseDetailSuccess(
            enrollment: _completed.enrollment,
            isBookmarkKnown: false,
            bookmarkLookupFailure: const NetworkFailure(),
          ),
        );
        await pump(tester);

        await tester.tap(header, warnIfMissed: false);
        await tester.tap(bar, warnIfMissed: false);

        verifyNever(() => bloc.add(const CourseDetailBookmarkToggled()));
        expect(
          find.descendant(
            of: header,
            matching: find.byIcon(Icons.help_outline),
          ),
          findsOneWidget,
        );
      });
    });

    group('load failure', () {
      for (final (failure, vi, en) in [
        (
          const ServerFailure(message: 'not found', statusCode: 404),
          'Không thể tải khóa học',
          'Cannot load course',
        ),
        (
          const NetworkFailure(),
          'Lỗi kết nối mạng',
          'Network connection error',
        ),
      ]) {
        testWidgets('should show message and retry without CTA for $failure', (
          tester,
        ) async {
          when(() => bloc.state).thenReturn(CourseDetailFailure(failure));
          await pump(tester);

          expect(find.text(vi), findsWidgets);
          expect(find.byKey(const Key('course_enroll_button')), findsNothing);
          expect(
            find.byKey(const Key('course_enrollment_bar_wishlist')),
            findsNothing,
          );

          await tester.tap(find.byType(FilledButton));
          verify(() => bloc.add(const CourseDetailRefreshed())).called(1);

          await pump(tester, locale: const Locale('en'));
          expect(find.text(en), findsWidgets);
        });
      }
    });
    testWidgets(
      'should explain share is unavailable instead of doing nothing',
      (tester) async {
        when(() => bloc.state).thenReturn(_completed);
        await pump(tester, locale: const Locale('en'));

        await tester.tap(find.byKey(const Key('course_detail_header_share')));
        await tester.pump();

        expect(
          find.text('Sharing courses is not available in the app yet'),
          findsOneWidget,
        );
      },
    );

    testWidgets('should pass course id so lesson header can save course', (
      tester,
    ) async {
      const lesson = LessonModel(id: 'lesson-1', title: 'Bài 1');
      when(() => bloc.state).thenReturn(
        const CourseDetailSuccess(
          enrollment: EnrollmentModel(
            id: _enrollmentId,
            courseId: _courseId,
            status: 'active',
            course: CourseModel(
              id: _courseId,
              title: 'Đang học',
              sections: [
                SectionModel(id: 's1', title: 'Chương 1', lessons: [lesson]),
              ],
            ),
          ),
        ),
      );
      final lessonBloc = _LessonBloc();
      when(
        () => lessonBloc.state,
      ).thenReturn(const LessonSuccess(lesson: lesson));
      final wishlist = _WishlistRepo();
      when(() => wishlist.changes).thenAnswer((_) => const Stream.empty());
      when(wishlist.getWishlistIds).thenAnswer((_) async => {});
      when(() => wishlist.add(_courseId)).thenAnswer((_) async {});
      diContainer
        ..registerFactory<LessonBloc>(() => lessonBloc)
        ..registerFactory<CourseWishlistCubit>(
          () => CourseWishlistCubit(wishlist),
        );
      addTearDown(() {
        diContainer
          ..unregister<LessonBloc>()
          ..unregister<CourseWishlistCubit>();
      });

      await pump(tester);
      await tester.tap(find.text('Tiếp tục học'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Lưu khóa học'));
      await tester.pumpAndSettle();

      verify(() => wishlist.add(_courseId)).called(1);
    });
  });
}
