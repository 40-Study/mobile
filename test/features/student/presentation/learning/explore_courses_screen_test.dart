import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _MockWishlistRepository extends Mock implements WishlistRepository {}

class MockLearningBloc extends MockBloc<LearningEvent, LearningState>
    implements LearningBloc {}

void main() {
  late MockLearningBloc mockLearningBloc;
  late _MockWishlistRepository wishlist;

  final testCourses = [
    const CourseModel(
      id: 'course_1',
      title: 'Khóa học Flutter Toàn Diện',
      categoryName: 'Lập trình',
      instructorName: 'Nguyễn Văn A',
      price: 299000,
      isFree: false,
      averageRating: 4.8,
      totalRatings: 120,
      totalStudents: 1540,
      totalLessons: 32,
      level: 'beginner',
    ),
    const CourseModel(
      id: 'course_2',
      title: 'Thiết kế UI/UX Chuyên Nghiệp',
      categoryName: 'Thiết kế',
      instructorName: 'Trần Thị B',
      price: 0,
      isFree: true,
      averageRating: 4.9,
      totalRatings: 95,
      totalStudents: 2100,
      totalLessons: 18,
      level: 'intermediate',
    ),
    const CourseModel(
      id: 'course_3',
      title: 'Lập trình Backend Golang',
      categoryName: 'Lập trình',
      instructorName: 'Lê Văn C',
      price: 450000,
      isFree: false,
      averageRating: 4.7,
      totalRatings: 60,
      totalStudents: 800,
      totalLessons: 40,
      level: 'advanced',
    ),
  ];

  setUp(() {
    mockLearningBloc = MockLearningBloc();
    wishlist = _MockWishlistRepository();
    when(() => wishlist.changes).thenAnswer((_) => const Stream.empty());
    when(() => wishlist.getWishlistIds()).thenAnswer((_) async => {});
    when(() => wishlist.add(any())).thenAnswer((_) async {});
    when(() => wishlist.remove(any())).thenAnswer((_) async {});
    GetIt.instance.registerFactory<CourseWishlistCubit>(
      () => CourseWishlistCubit(wishlist),
    );
  });

  tearDown(() => GetIt.instance.reset());

  Widget buildTestWidget() {
    return MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: BlocProvider<LearningBloc>.value(
        value: mockLearningBloc,
        child: const ExploreCoursesScreen(),
      ),
    );
  }

  group('ExploreCoursesScreen Discovery Hub Tests', () {
    testWidgets('renders search bar, category chips, sort bar and courses', (
      tester,
    ) async {
      when(
        () => mockLearningBloc.state,
      ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Verify app bar title
      expect(find.text('Khám phá khóa học'), findsOneWidget);

      // Verify search bar
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Tìm khóa học, giảng viên, kỹ năng...'), findsOneWidget);

      // Verify category chips
      expect(find.text('Tất cả'), findsWidgets);
      expect(find.text('Lập trình'), findsWidgets);
      expect(find.text('Thiết kế'), findsWidgets);

      // Verify price filter pills
      expect(find.text('🎁 Miễn phí'), findsOneWidget);
      expect(find.text('💳 Có phí'), findsOneWidget);

      // Verify Spotlight banner is displayed (for first course)
      expect(find.text('KHÓA HỌC NỔI BẬT'), findsOneWidget);

      // Verify course titles
      expect(find.text('Khóa học Flutter Toàn Diện'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Lập trình Backend Golang'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lập trình Backend Golang'), findsOneWidget);
    });

    testWidgets(
      'filtering by search query updates list and hides spotlight banner',
      (tester) async {
        when(
          () => mockLearningBloc.state,
        ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Enter search query
        await tester.enterText(find.byType(TextField), 'Golang');
        await tester.pumpAndSettle();

        // Only Golang should be shown
        expect(find.text('Lập trình Backend Golang'), findsOneWidget);
        expect(find.text('Khóa học Flutter Toàn Diện'), findsNothing);
        expect(find.text('Thiết kế UI/UX Chuyên Nghiệp'), findsNothing);

        // Spotlight banner must be hidden when querying
        expect(find.text('KHÓA HỌC NỔI BẬT'), findsNothing);

        // Clear button should be visible
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // All courses restored
        expect(find.text('Khóa học Flutter Toàn Diện'), findsWidgets);
      },
    );

    testWidgets('filtering by price pill filters free and paid courses', (
      tester,
    ) async {
      when(
        () => mockLearningBloc.state,
      ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap on '🎁 Miễn phí'
      await tester.tap(find.text('🎁 Miễn phí'));
      await tester.pumpAndSettle();

      // Only free course should be visible
      expect(find.text('Thiết kế UI/UX Chuyên Nghiệp'), findsOneWidget);
      expect(find.text('Khóa học Flutter Toàn Diện'), findsNothing);
      expect(find.text('Lập trình Backend Golang'), findsNothing);
    });

    testWidgets('shows empty state with reset button when no courses match', (
      tester,
    ) async {
      when(
        () => mockLearningBloc.state,
      ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Search for something non-existent
      await tester.enterText(find.byType(TextField), 'xyznonexistent123');
      await tester.pumpAndSettle();

      // Empty state
      expect(find.text('Không tìm thấy khóa học phù hợp'), findsOneWidget);
      expect(find.text('Đặt lại bộ lọc'), findsOneWidget);

      // Tap reset
      await tester.tap(find.text('Đặt lại bộ lọc'));
      await tester.pumpAndSettle();

      // Restored
      expect(find.text('Khóa học Flutter Toàn Diện'), findsWidgets);
    });

    testWidgets('bookmark button toggles state between outline and filled', (
      tester,
    ) async {
      when(
        () => mockLearningBloc.state,
      ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find first unbookmarked icon
      final initialBookmark = find.byIcon(Icons.bookmark_border_rounded).first;
      expect(initialBookmark, findsOneWidget);

      // Tap bookmark
      await tester.tap(initialBookmark);
      await tester.pumpAndSettle();

      // Verify toggled to filled bookmark icon
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

      // Tap again to untoggle
      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pumpAndSettle();

      // Verify toggled back
      expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsWidgets);
      // Card gọi wishlist server thay vì set local
      verify(() => wishlist.add(any())).called(1);
      verify(() => wishlist.remove(any())).called(1);
    });

    testWidgets('should show saved heart from server and rollback on error', (
      tester,
    ) async {
      when(
        () => mockLearningBloc.state,
      ).thenReturn(LearningSuccess(recommendedCourses: testCourses));
      when(
        () => wishlist.getWishlistIds(),
      ).thenAnswer((_) async => {'course_2'});
      when(
        () => wishlist.remove(any()),
      ).thenThrow(const WishlistException(WishlistErrorType.unauthorized));

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pumpAndSettle();

      verify(() => wishlist.remove('course_2')).called(1);
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(
        find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'renders tinted level badges with distinct styling for each level',
      (tester) async {
        when(
          () => mockLearningBloc.state,
        ).thenReturn(LearningSuccess(recommendedCourses: testCourses));

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Course 1 is beginner -> 'Cơ bản'
        expect(find.text('Cơ bản'), findsWidgets);

        // Course 2 is intermediate -> 'Trung cấp'
        expect(find.text('Trung cấp'), findsOneWidget);

        // Scroll to Course 3 (advanced -> 'Nâng cao')
        await tester.scrollUntilVisible(
          find.text('Nâng cao'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Nâng cao'), findsOneWidget);
      },
    );

    testWidgets('should badge only cohort courses as class-based', (
      tester,
    ) async {
      when(() => mockLearningBloc.state).thenReturn(
        LearningSuccess(
          recommendedCourses: [
            testCourses[0].copyWith(deliveryMode: 'cohort'),
            testCourses[1].copyWith(deliveryMode: 'self_paced'),
          ],
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tự học là mặc định → không gắn nhãn trên thẻ
      expect(find.text('Học theo lớp'), findsOneWidget);
      expect(find.text('Tự học'), findsNothing);
    });

    testWidgets('should not invent rating or level for unrated course', (
      tester,
    ) async {
      when(() => mockLearningBloc.state).thenReturn(
        const LearningSuccess(
          recommendedCourses: [
            CourseModel(id: 'n1', title: 'Spotlight chưa đánh giá'),
            CourseModel(id: 'n2', title: 'Thẻ chưa đánh giá'),
          ],
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('4.8'), findsNothing);
      expect(find.text('4.9'), findsNothing);
      expect(find.textContaining('(120)'), findsNothing);
      expect(find.byKey(const Key('explore_spotlight_rating')), findsNothing);
      expect(find.text('Chưa có đánh giá'), findsWidgets);
      // Không có level → không gắn "Mọi trình độ"
      expect(find.text('Mọi trình độ'), findsNothing);
    });

    testWidgets('should show real rating and all_levels label from server', (
      tester,
    ) async {
      when(() => mockLearningBloc.state).thenReturn(
        LearningSuccess(
          recommendedCourses: [
            testCourses[0],
            testCourses[1].copyWith(
              averageRating: 4.2,
              totalRatings: 7,
              level: 'all_levels',
            ),
          ],
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('4.2'), findsOneWidget);
      expect(find.text(' (7)'), findsOneWidget);
      expect(find.text('Mọi trình độ'), findsOneWidget);
      expect(find.text('all_levels'), findsNothing);
    });

    testWidgets('should hide level badge for unknown server value', (
      tester,
    ) async {
      when(() => mockLearningBloc.state).thenReturn(
        LearningSuccess(
          recommendedCourses: [
            testCourses[0],
            testCourses[1].copyWith(level: 'expert_plus'),
          ],
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('expert_plus'), findsNothing);
    });
  });
}
