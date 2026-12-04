import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/student/presentation/learning/course_detail/lesson_trial_screen.dart';

class _Repo extends Mock implements CourseRepository {}

class _Api extends Mock implements CourseApiClient {}

const _lesson = LessonModel(id: 'l1', title: 'Python là gì?', isPreview: true);

void main() {
  group('CourseRepositoryImpl.getPreviewLessonContents', () {
    test('should call public preview endpoint and parse contents', () async {
      final api = _Api();
      when(() => api.getPreviewLessonContents('python', 'l1')).thenAnswer(
        (_) async => HttpResponse<dynamic>({
          'data': [
            {
              'id': 'c1',
              'lesson_id': 'l1',
              'type': 'article',
              'title': 'Mở đầu',
              'article_body': '<p>Xin chào</p>',
            },
          ],
        }, Response<dynamic>(requestOptions: RequestOptions())),
      );

      final result = await CourseRepositoryImpl(
        api,
      ).getPreviewLessonContents('python', 'l1');

      expect(result.valueOrNull?.single.articleBody, '<p>Xin chào</p>');
      verify(() => api.getPreviewLessonContents('python', 'l1')).called(1);
    });
  });

  group('LessonTrialScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: LessonTrialScreen(
            lesson: _lesson,
            courseSlug: 'python',
            repository: repo,
          ),
        ),
      );
    }

    testWidgets('should show article loaded from preview endpoint', (
      tester,
    ) async {
      when(() => repo.getPreviewLessonContents('python', 'l1')).thenAnswer(
        (_) async => const Result.success([
          LessonContentModel(
            id: 'c1',
            type: 'article',
            title: '',
            articleBody: '<p>Nội dung xem thử</p>',
          ),
        ]),
      );

      await pump(tester);
      await tester.pumpAndSettle();

      expect(find.textContaining('Nội dung xem thử'), findsOneWidget);
      expect(find.text('Bài này chưa có nội dung xem thử.'), findsNothing);
    });

    testWidgets('should show error with retry when loading fails', (
      tester,
    ) async {
      var calls = 0;
      when(() => repo.getPreviewLessonContents('python', 'l1')).thenAnswer((
        _,
      ) async {
        calls++;
        return const Result.failure(ServerFailure(statusCode: 404));
      });

      await pump(tester);
      await tester.pumpAndSettle();

      expect(find.text('Chưa tải được nội dung xem thử.'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });
}
