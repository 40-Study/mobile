import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/courses/quiz_editor_screen.dart';

class _Api extends TeacherApi {
  _Api({this.deleteError, this.attempts = 42}) : super(dio: Dio());
  final DioException? deleteError;
  final int attempts;
  final calls = <String>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls.add('GET $path');
    return {
      'data': switch (path) {
        '/quizzes/q' => {
          'id': 'q',
          'title': 'Quiz vòng lặp',
          'questions': <dynamic>[],
        },
        '/quizzes/q2' => {
          'id': 'q2',
          'title': 'Quiz vòng lặp (Copy)',
          'questions': <dynamic>[],
        },
        '/quizzes/q/statistics' => {'total_attempts': attempts},
        _ => <String, dynamic>{},
      },
    };
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    calls.add('POST $path');
    return {
      'message': 'Quiz duplicated successfully',
      'data': {'id': 'q2', 'title': 'Quiz vòng lặp (Copy)'},
    };
  }

  @override
  Future<dynamic> delete(String path, {dynamic data}) async {
    calls.add('DELETE $path');
    if (deleteError != null) throw deleteError!;
    return {'message': 'Quiz deleted successfully'};
  }
}

DioException _error(int status, Map<String, dynamic> body) {
  final request = RequestOptions(path: '/api/quizzes/q');
  return DioException(
    requestOptions: request,
    response: Response(requestOptions: request, statusCode: status, data: body),
    type: DioExceptionType.badResponse,
  );
}

/// Mở màn soạn quiz qua Navigator để đọc kết quả pop.
Future<List<Object?>> _pump(WidgetTester tester, _Api api) async {
  final results = <Object?>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await Navigator.push<dynamic>(
              context,
              MaterialPageRoute(
                builder: (_) => TeacherQuizEditorScreen(
                  api: api,
                  courseId: 'c',
                  lessonId: 'l',
                  quizId: 'q',
                ),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('should duplicate quiz and open the copy', (tester) async {
    final api = _Api();
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('teacher_quiz_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_quiz_duplicate')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('POST /quizzes/q/duplicate'));
    expect(api.calls, contains('GET /quizzes/q2'));
    expect(find.text('Quiz vòng lặp (Copy)'), findsOneWidget);
  });

  testWidgets('should confirm with attempt count then delete quiz', (
    tester,
  ) async {
    final api = _Api();
    final results = await _pump(tester, api);
    await tester.tap(find.byKey(const Key('teacher_quiz_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_quiz_delete')));
    await tester.pumpAndSettle();
    expect(find.text('Xoá "Quiz vòng lặp"?'), findsOneWidget);
    expect(find.textContaining('42 lượt làm'), findsOneWidget);
    expect(api.calls, isNot(contains('DELETE /quizzes/q')));
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(api.calls, contains('DELETE /quizzes/q'));
    expect(results, [
      {'deleted': 'q'},
    ]);
  });

  testWidgets('should not delete when teacher cancels', (tester) async {
    final api = _Api(attempts: 0);
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('teacher_quiz_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_quiz_delete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('lượt làm'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Hủy').last);
    await tester.pumpAndSettle();
    expect(api.calls, isNot(contains('DELETE /quizzes/q')));
  });

  testWidgets('should explain pending review lock when delete fails', (
    tester,
  ) async {
    final api = _Api(
      deleteError: _error(409, {
        'message': 'Course is pending review',
        'code': 'COURSE_PENDING_REVIEW',
      }),
    );
    final results = await _pump(tester, api);
    await tester.tap(find.byKey(const Key('teacher_quiz_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_quiz_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Không xoá được'), findsOneWidget);
    expect(
      find.text(
        'Khoá học đang chờ duyệt. Rút yêu cầu duyệt trên web rồi thử lại.',
      ),
      findsOneWidget,
    );
    expect(results, isEmpty);
  });
}
