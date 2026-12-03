// IT học tập: CourseApiClient/StudentApiClient thật → StudentRepositoryImpl →
// LearningBloc → LearningScreen / AllCoursesScreen / ExploreCoursesScreen.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/learning/all_courses_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/presentation/learning/learning_screen.dart';

import '../course_detail/t3_fixtures.dart';
import '../support/student_it_harness.dart';

void main() {
  late FakeBackend backend;
  late T3Wiring wiring;

  setUp(() async {
    backend = FakeBackend();
    wiring = T3Wiring(fakeDio(backend), prefs: await freshPrefs());
    backend
      ..reply('GET', '/api/courses', 200, ok(<Object>[]))
      ..reply('GET', '/api/wishlist/ids', 200, ok({'course_ids': <String>[]}));
    GetIt.instance.registerFactory<CourseWishlistCubit>(
      () => CourseWishlistCubit(wiring.wishlistRepo),
    );
  });

  tearDown(() => GetIt.instance.reset());

  void enrollments(List<Map<String, Object?>> items) =>
      backend.reply('GET', '/api/enrollments', 200, ok(items));

  // Response lớn (>50KB) được Dio parse bằng isolate (thời gian thật): chờ
  // bloc xong ngoài fake clock để pumpAndSettle không treo vì skeleton/spinner.
  // Xen kẽ pump (microtask fake zone) và chờ thời gian thật, có giới hạn.
  Future<void> settle(WidgetTester tester, LearningBloc bloc) async {
    bool done() =>
        bloc.state is LearningSuccess || bloc.state is LearningFailure;
    for (var i = 0; i < 200 && !done(); i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (done()) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pumpAndSettle();
  }

  Future<LearningBloc> pumpLearning(
    WidgetTester tester, {
    Locale locale = const Locale('vi'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    final bloc = LearningBloc(wiring.studentRepo);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      studentApp(
        MultiBlocProvider(
          providers: [
            // StudentAppHeader đọc AuthBloc để hiển thị tên/avatar
            BlocProvider<AuthBloc>.value(value: authBloc(authAs('STUDENT'))),
            BlocProvider.value(value: bloc),
          ],
          child: const LearningScreen(),
        ),
        locale: locale,
        themeMode: themeMode,
      ),
    );
    await settle(tester, bloc);
    return bloc;
  }

  Future<LearningBloc> pumpWithBloc(
    WidgetTester tester,
    Widget screen, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    final bloc = LearningBloc(wiring.studentRepo)..add(const LearningStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      studentApp(
        BlocProvider.value(value: bloc, child: screen),
        themeMode: themeMode,
      ),
    );
    await settle(tester, bloc);
    return bloc;
  }

  group('LearningScreen', () {
    testWidgets('should request active enrollments + courses and render', (
      tester,
    ) async {
      enrollments([
        enrollmentJson(
          'e1',
          courseId: 'c1',
          title: 'Toán 10 nâng cao',
          progress: 40,
          lastAccessedAt: '2026-11-20T08:00:00Z',
        ),
      ]);
      await pumpLearning(tester);

      final call = backend.callsTo('GET', '/api/enrollments').single;
      // BE bỏ qua status → không gửi
      expect(call.queryParameters.containsKey('status'), isFalse);
      expect(call.queryParameters['page'], 1);
      expect(backend.callsTo('GET', '/api/courses').single.queryParameters, {
        'page': 1,
        'page_size': 20,
      });
      expect(find.text('Toán 10 nâng cao'), findsWidgets);
      expect(find.text('Khóa học của tôi'), findsOneWidget);
    });

    testWidgets('should show empty state when server returns 0 enrollments', (
      tester,
    ) async {
      enrollments([]);
      await pumpLearning(tester);
      expect(find.text('Bạn chưa tham gia khóa học nào'), findsOneWidget);
    });

    testWidgets('empty state explore button should open ExploreCoursesScreen', (
      tester,
    ) async {
      enrollments([]);
      await pumpLearning(tester);
      await tester.tap(find.text('Khám phá khóa học'));
      await tester.pumpAndSettle();
      expect(find.byType(ExploreCoursesScreen), findsOneWidget);
      expect(find.byType(AllCoursesScreen), findsNothing);
    });

    testWidgets('should treat null data as empty, not crash', (tester) async {
      backend.reply('GET', '/api/enrollments', 200, ok(null));
      await pumpLearning(tester);
      expect(find.text('Bạn chưa tham gia khóa học nào'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    for (final (label, setup) in <(String, void Function(FakeBackend))>[
      ('500', (b) => b.reply('GET', '/api/enrollments', 500, err('X'))),
      ('401', (b) => b.reply('GET', '/api/enrollments', 401, err('UNAUTH'))),
      ('network', (b) => b.failNetwork('GET', '/api/enrollments')),
    ]) {
      testWidgets('should show error and recover on retry ($label)', (
        tester,
      ) async {
        setup(backend);
        await pumpLearning(tester);
        expect(find.text('Không thể tải nội dung học tập'), findsOneWidget);

        enrollments([enrollmentJson('e1', courseId: 'c1', title: 'Hoá 11')]);
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
        expect(find.text('Hoá 11'), findsWidgets);
        expect(backend.callsTo('GET', '/api/enrollments'), hasLength(2));
      });
    }

    testWidgets('should still render enrollments when /api/courses fails', (
      tester,
    ) async {
      enrollments([enrollmentJson('e1', courseId: 'c1', title: 'Lý 12')]);
      backend.reply('GET', '/api/courses', 500, err('X'));
      await pumpLearning(tester);
      expect(find.text('Lý 12'), findsWidgets);
      expect(find.text('Gợi ý cho bạn'), findsNothing);
    });

    testWidgets('should cap recommendations to 6 cards', (tester) async {
      enrollments([enrollmentJson('e1', courseId: 'c1')]);
      backend.reply(
        'GET',
        '/api/courses',
        200,
        ok([for (var i = 0; i < 10; i++) courseJson('r$i', title: 'Gợi ý $i')]),
      );
      final bloc = await pumpLearning(tester);
      expect((bloc.state as LearningSuccess).recommendedCourses, hasLength(10));
      await tester.scrollUntilVisible(
        find.text('Gợi ý cho bạn'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final list = tester.widget<ListView>(
        find.ancestor(
          of: find.text('Gợi ý 0'),
          matching: find.byType(ListView),
        ),
      );
      expect(list.semanticChildCount, 6);
    });

    testWidgets('should keep filter after refresh and filter by progress', (
      tester,
    ) async {
      enrollments([
        enrollmentJson('e1', courseId: 'c1', title: 'Đang học', progress: 50),
        enrollmentJson('e2', courseId: 'c2', title: 'Xong rồi', progress: 100),
      ]);
      final bloc = await pumpLearning(tester);
      bloc.add(const LearningFilterChanged(EnrollmentFilter.completed));
      await tester.pumpAndSettle();
      bloc.add(const LearningRefreshed());
      await tester.pumpAndSettle();

      final state = bloc.state as LearningSuccess;
      expect(state.filter, EnrollmentFilter.completed);
      expect(state.filteredEnrollments.map((e) => e.id), ['e2']);
      expect(backend.callsTo('GET', '/api/enrollments'), hasLength(2));
    });

    testWidgets('should keep old list when pull-to-refresh fails', (
      tester,
    ) async {
      enrollments([enrollmentJson('e1', courseId: 'c1', title: 'Sinh 10')]);
      final bloc = await pumpLearning(tester);
      backend.reply('GET', '/api/enrollments', 500, err('X'));
      bloc.add(const LearningRefreshed());
      await tester.pumpAndSettle();
      expect(find.text('Sinh 10'), findsWidgets);
    });

    testWidgets('should not show Vietnamese strings in English locale', (
      tester,
    ) async {
      enrollments([enrollmentJson('e1', courseId: 'c1')]);
      await pumpLearning(tester, locale: const Locale('en'));
      expect(find.text('Học tập của tôi'), findsNothing);
      expect(find.text('Khóa học của tôi'), findsNothing);
    });

    testWidgets('should render long/emoji/HTML titles without overflow at '
        'every viewport, text scale and dark mode', (tester) async {
      enrollments([
        for (var i = 0; i < 30; i++)
          enrollmentJson(
            'e$i',
            courseId: 'c$i',
            title: i == 0
                ? '<script>alert(1)</script> ${'Rất dài 🎓 ' * 30}'
                : 'Khoá học tiếng Việt có dấu số $i 📚',
            progress: i * 4,
            instructorName: 'Giảng viên tên rất rất dài ${'X' * 60}',
          ),
      ]);
      await mockNetworkImagesFor(() async {
        expect(
          await layoutIssues(
            tester,
            (mode) => pumpLearning(tester, themeMode: mode),
          ),
          isEmpty,
        );
      });
      // Script chỉ hiển thị dạng text
      expect(find.textContaining('<script>'), findsWidgets);
    });
  });

  group('AllCoursesScreen', () {
    final items = [
      enrollmentJson(
        'e1',
        courseId: 'c1',
        title: 'Vật lý',
        progress: 30,
        instructorName: 'Cô Lan',
      ),
      enrollmentJson('e2', courseId: 'c2', title: 'Anh văn', progress: 100),
      enrollmentJson('e3', courseId: 'c3', title: 'Toán', progress: 80),
    ];

    List<String> visibleTitles(WidgetTester tester) =>
        [
          for (final t in ['Vật lý', 'Anh văn', 'Toán'])
            if (find.text(t).evaluate().isNotEmpty) t,
        ]..sort(
          (a, b) => tester
              .getTopLeft(find.text(a).first)
              .dy
              .compareTo(tester.getTopLeft(find.text(b).first).dy),
        );

    testWidgets('empty explore button should open ExploreCoursesScreen', (
      tester,
    ) async {
      enrollments([]);
      await pumpWithBloc(tester, const AllCoursesScreen());
      await tester.tap(find.text('Khám phá khóa học'));
      await tester.pumpAndSettle();
      expect(find.byType(ExploreCoursesScreen), findsOneWidget);
    });

    testWidgets('should show overview counts and filter by status', (
      tester,
    ) async {
      enrollments(items);
      setViewport(tester, const Size(430, 2000));
      await pumpWithBloc(tester, const AllCoursesScreen());

      expect(find.text('Tất cả (3)'), findsOneWidget);
      expect(find.text('Đang học (2)'), findsOneWidget);
      expect(find.text('Đã hoàn thành (1)'), findsOneWidget);

      // Chip nằm trong hàng cuộn ngang, có thể ngoài màn hình
      await tester.ensureVisible(find.text('Đã hoàn thành (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đã hoàn thành (1)'));
      await tester.pumpAndSettle();
      expect(visibleTitles(tester), ['Anh văn']);
    });

    testWidgets('should search by instructor name and show no-match state', (
      tester,
    ) async {
      enrollments(items);
      setViewport(tester, const Size(430, 2000));
      await pumpWithBloc(tester, const AllCoursesScreen());

      await tester.enterText(find.byType(TextField), 'cô lan');
      await tester.pumpAndSettle();
      expect(visibleTitles(tester), ['Vật lý']);

      await tester.enterText(find.byType(TextField), 'không có');
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy khóa học phù hợp'), findsOneWidget);
    });

    testWidgets('should sort by progress then restore server order', (
      tester,
    ) async {
      enrollments(items);
      setViewport(tester, const Size(430, 2000));
      await pumpWithBloc(tester, const AllCoursesScreen());
      expect(visibleTitles(tester), ['Vật lý', 'Anh văn', 'Toán']);

      await tester.tap(find.text('Mới học gần đây'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiến độ cao nhất').last);
      await tester.pumpAndSettle();
      expect(visibleTitles(tester), ['Anh văn', 'Toán', 'Vật lý']);
    });

    testWidgets(
      'should restore server order after switching sort back to recent',
      (tester) async {
        enrollments(items);
        setViewport(tester, const Size(430, 2000));
        await pumpWithBloc(tester, const AllCoursesScreen());
        await tester.tap(find.text('Mới học gần đây'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tên A - Z').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tên A - Z').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mới học gần đây').last);
        await tester.pumpAndSettle();
        expect(visibleTitles(tester), ['Vật lý', 'Anh văn', 'Toán']);
      },
    );

    testWidgets('should show zero state and error state', (tester) async {
      enrollments([]);
      await pumpWithBloc(tester, const AllCoursesScreen());
      expect(find.text('Chưa có khóa học nào'), findsOneWidget);

      backend.reply('GET', '/api/enrollments', 500, err('X'));
      final bloc = await pumpWithBloc(tester, const AllCoursesScreen());
      expect(bloc.state, isA<LearningFailure>());
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('should render 200 enrollments at all viewports', (
      tester,
    ) async {
      enrollments([
        for (var i = 0; i < 200; i++)
          enrollmentJson('e$i', courseId: 'c$i', title: 'Khoá $i ${'ê' * 40}'),
      ]);
      await mockNetworkImagesFor(() async {
        expect(
          await layoutIssues(
            tester,
            (mode) =>
                pumpWithBloc(tester, const AllCoursesScreen(), themeMode: mode),
          ),
          isEmpty,
        );
      });
      expect(find.text('Tất cả (200)'), findsOneWidget);
    });
  });

  group('ExploreCoursesScreen', () {
    final catalog = [
      courseJson(
        'free',
        title: 'Khoá Free',
        price: 0,
        isFree: true,
        category: 'Toán',
        students: 10,
        createdAt: '2026-01-01T00:00:00Z',
      ),
      courseJson(
        'cheap',
        title: 'Khoá Rẻ',
        price: '99000',
        category: 'Văn',
        students: 50,
        createdAt: '2026-03-01T00:00:00Z',
      ),
      courseJson(
        'pricey',
        title: 'Khoá Đắt',
        price: 999000,
        category: 'Toán',
        students: 5,
        createdAt: '2026-02-01T00:00:00Z',
      ),
    ];

    setUp(() {
      enrollments([]);
      backend.reply('GET', '/api/courses', 200, ok(catalog));
    });

    List<String> order(WidgetTester tester) {
      final titles = [
        'Khoá Free',
        'Khoá Rẻ',
        'Khoá Đắt',
      ].where((t) => find.text(t).evaluate().isNotEmpty).toList();
      double y(String t) => tester.getTopLeft(find.text(t).last).dy;
      return titles..sort((a, b) => y(a).compareTo(y(b)));
    }

    Future<void> pumpExplore(WidgetTester tester) async {
      setViewport(tester, const Size(430, 3000));
      await mockNetworkImagesFor(
        () => pumpWithBloc(tester, const ExploreCoursesScreen()),
      );
    }

    testWidgets('should build categories from server data (string price ok)', (
      tester,
    ) async {
      await pumpExplore(tester);
      expect(find.text('Toán'), findsWidgets);
      expect(find.text('Văn'), findsWidgets);
      expect(backend.callsTo('GET', '/api/wishlist/ids'), hasLength(1));
    });

    testWidgets('should filter paid and free by price', (tester) async {
      await pumpExplore(tester);
      await tester.tap(find.text('💳 Có phí'));
      await tester.pumpAndSettle();
      expect(order(tester), containsAll(['Khoá Rẻ', 'Khoá Đắt']));
      expect(find.text('Khoá Free'), findsNothing);

      await tester.tap(find.text('🎁 Miễn phí'));
      await tester.pumpAndSettle();
      expect(order(tester), ['Khoá Free']);
    });

    testWidgets('should filter by category chip', (tester) async {
      await pumpExplore(tester);
      await tester.tap(find.text('Văn').first);
      await tester.pumpAndSettle();
      expect(order(tester), ['Khoá Rẻ']);
    });

    testWidgets('should sort popular by total_students by default', (
      tester,
    ) async {
      await pumpExplore(tester);
      // Spotlight = course đầu từ server, bỏ qua khi lọc có phí
      await tester.tap(find.text('💳 Có phí'));
      await tester.tap(find.text('Tất cả').first);
      await tester.pumpAndSettle();
      expect(order(tester), ['Khoá Rẻ', 'Khoá Đắt']);
    });

    testWidgets('should POST wishlist with course_id when heart tapped', (
      tester,
    ) async {
      backend.reply('POST', '/api/wishlist', 201, ok(null));
      await pumpExplore(tester);
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
      await tester.pumpAndSettle();

      final post = backend.callsTo('POST', '/api/wishlist').single;
      expect(post.data, {
        'course_id': isIn(['free', 'cheap', 'pricey']),
      });
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });

    testWidgets('should rollback heart and show session expired on 401', (
      tester,
    ) async {
      backend.reply('POST', '/api/wishlist', 401, err('UNAUTH'));
      await pumpExplore(tester);
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
      expect(find.text(vi.studentSessionExpired), findsOneWidget);
    });

    testWidgets(
      'should not list price>0 course under free filter even if is_free',
      (tester) async {
        backend.reply(
          'GET',
          '/api/courses',
          200,
          ok([
            courseJson('mix', title: 'Khoá Lệch', price: 50000, isFree: true),
          ]),
        );
        await pumpExplore(tester);
        await tester.tap(find.text('🎁 Miễn phí'));
        await tester.pumpAndSettle();
        expect(find.text('Khoá Lệch'), findsNothing);
      },
    );

    testWidgets('should render at all viewports and text scales', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        expect(
          await layoutIssues(
            tester,
            (mode) => pumpWithBloc(
              tester,
              const ExploreCoursesScreen(),
              themeMode: mode,
            ),
          ),
          isEmpty,
        );
      });
    });
  });
}
