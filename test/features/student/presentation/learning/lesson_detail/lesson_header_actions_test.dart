import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _LessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

class _WishlistRepo extends Mock implements WishlistRepository {}

void main() {
  group('LessonDetailScreen header', () {
    late _LessonBloc bloc;
    late _WishlistRepo repo;

    setUp(() {
      bloc = _LessonBloc();
      repo = _WishlistRepo();
      when(() => bloc.state).thenReturn(
        const LessonSuccess(
          lesson: LessonModel(id: 'lesson-1', title: 'Hàm số'),
        ),
      );
      when(() => repo.changes).thenAnswer((_) => const Stream.empty());
      diContainer.registerFactory<CourseWishlistCubit>(
        () => CourseWishlistCubit(repo),
      );
    });

    tearDown(() => diContainer.unregister<CourseWishlistCubit>());

    Future<void> pump(
      WidgetTester tester, {
      String? courseId,
      String locale = 'vi',
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<LessonBloc>.value(
            value: bloc,
            child: LessonDetailScreen(courseId: courseId, currentIndex: 2),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show localized title and hide more button', (
      tester,
    ) async {
      await pump(tester, locale: 'en');

      expect(find.text('Lesson 3. Hàm số'), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
    });

    testWidgets('should hide bookmark when lesson has no course id', (
      tester,
    ) async {
      await pump(tester);

      expect(find.byIcon(Icons.bookmark_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
      verifyNever(() => repo.getWishlistIds());
    });

    testWidgets('should save course to wishlist when bookmark tapped', (
      tester,
    ) async {
      when(() => repo.getWishlistIds()).thenAnswer((_) async => <String>{});
      when(() => repo.add('course-1')).thenAnswer((_) async {});

      await pump(tester, courseId: 'course-1');
      await tester.tap(find.byTooltip('Lưu khóa học'));
      await tester.pumpAndSettle();

      verify(() => repo.add('course-1')).called(1);
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(find.byTooltip('Bỏ lưu khóa học'), findsOneWidget);
    });

    testWidgets('should remove saved course when bookmark tapped again', (
      tester,
    ) async {
      when(() => repo.getWishlistIds()).thenAnswer((_) async => {'course-1'});
      when(() => repo.remove('course-1')).thenAnswer((_) async {});

      await pump(tester, courseId: 'course-1');
      await tester.tap(find.byTooltip('Bỏ lưu khóa học'));
      await tester.pumpAndSettle();

      verify(() => repo.remove('course-1')).called(1);
      expect(find.byIcon(Icons.bookmark_outline_rounded), findsOneWidget);
    });

    testWidgets('should hide bookmark when wishlist fails to load', (
      tester,
    ) async {
      when(
        () => repo.getWishlistIds(),
      ).thenThrow(const WishlistException(WishlistErrorType.network));

      await pump(tester, courseId: 'course-1');

      expect(find.byIcon(Icons.bookmark_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
      // Lỗi load không phải do user bấm nên không báo snackbar
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should rollback and show snackbar when save fails', (
      tester,
    ) async {
      when(() => repo.getWishlistIds()).thenAnswer((_) async => <String>{});
      when(
        () => repo.add('course-1'),
      ).thenThrow(const WishlistException(WishlistErrorType.network));

      await pump(tester, courseId: 'course-1');
      await tester.tap(find.byTooltip('Lưu khóa học'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_rounded), findsNothing);
    });

    testWidgets('should ignore taps while save request is pending', (
      tester,
    ) async {
      final pending = Completer<void>();
      when(() => repo.getWishlistIds()).thenAnswer((_) async => <String>{});
      when(() => repo.add('course-1')).thenAnswer((_) => pending.future);

      await pump(tester, courseId: 'course-1');
      await tester.tap(find.byTooltip('Lưu khóa học'));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pump();

      verify(() => repo.add('course-1')).called(1);
      verifyNever(() => repo.remove(any()));
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });
  });
}
