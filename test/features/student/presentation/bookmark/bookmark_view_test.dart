import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_state.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';
import 'package:study/features/student/presentation/bookmark/widgets/bookmark_view.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';

class _MockBookmarkBloc extends MockBloc<BookmarkEvent, BookmarkState>
    implements BookmarkBloc {}

class _MockCourseDetailBloc
    extends MockBloc<CourseDetailEvent, CourseDetailState>
    implements CourseDetailBloc {}

WishlistItemModel _item(String courseId, String title) => WishlistItemModel(
  id: 'w-$courseId',
  courseId: courseId,
  course: WishlistCourseModel(id: courseId, title: title),
);

void main() {
  group('BookmarkView', () {
    late _MockBookmarkBloc bloc;
    late _MockCourseDetailBloc detailBloc;

    setUpAll(() => registerFallbackValue(const BookmarkStarted()));

    setUp(() {
      bloc = _MockBookmarkBloc();
      detailBloc = _MockCourseDetailBloc();
      when(() => detailBloc.state).thenReturn(const CourseDetailInProgress());
      GetIt.instance.registerFactory<CourseDetailBloc>(() => detailBloc);
    });

    tearDown(() => GetIt.instance.reset());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<BookmarkBloc>.value(
            value: bloc,
            child: const BookmarkView(),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('should render server wishlist courses', (tester) async {
      when(() => bloc.state).thenReturn(
        BookmarkSuccess(items: [_item('c1', 'Toán 9'), _item('c2', 'Văn 9')]),
      );

      await pump(tester);

      expect(find.text('Toán 9'), findsOneWidget);
      expect(find.text('Văn 9'), findsOneWidget);
    });

    testWidgets('should open CourseDetail of the tapped course', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        BookmarkSuccess(items: [_item('c1', 'Toán 9'), _item('c2', 'Văn 9')]),
      );

      await pump(tester);
      await tester.tap(find.text('Văn 9'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(CourseDetailScreen), findsOneWidget);
      verify(
        () => detailBloc.add(
          const CourseDetailStarted('c2', isEnrollment: false),
        ),
      ).called(1);
      verifyNever(
        () => detailBloc.add(
          const CourseDetailStarted('c1', isEnrollment: false),
        ),
      );
    });

    testWidgets('should send remove event with course id', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(BookmarkSuccess(items: [_item('c1', 'Toán 9')]));

      await pump(tester);
      await tester.tap(find.byKey(const Key('wishlist_remove_c1')));

      verify(() => bloc.add(const BookmarkRemoved('c1'))).called(1);
    });

    testWidgets('should show error view with retry on failure', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(const BookmarkFailure(UnauthorizedFailure()));

      await pump(tester);
      // Unauthorized hiện câu lỗi đầy đủ, không phải nhãn 'Đăng nhập'
      expect(
        find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Thử lại'));

      verify(() => bloc.add(const BookmarkStarted())).called(1);
    });

    testWidgets('should show empty state in Vietnamese', (tester) async {
      when(() => bloc.state).thenReturn(const BookmarkSuccess(items: []));

      await pump(tester);

      expect(find.text('Đã lưu'), findsOneWidget);
      expect(find.text('Chưa có khóa học đã lưu'), findsOneWidget);
    });

    testWidgets('should localize title and empty state in English', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const BookmarkSuccess(items: []));

      await pump(tester, locale: const Locale('en'));

      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('No saved courses yet'), findsOneWidget);
      expect(find.text('Chưa có khóa học đã lưu'), findsNothing);
    });
  });
}
