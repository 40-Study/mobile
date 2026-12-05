import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_records.dart';
import 'package:study/features/teacher/presentation/courses/exercise_editor_screen.dart';

Map<String, dynamic> _submission(int i) => {
  'id': 's$i',
  'exercise_id': 'e',
  'user_id': 'u$i',
  'language': 'python',
  'code': 'print("bai $i")',
  'verdict': i == 1 ? 'wrong_answer' : 'accepted',
  'test_cases_passed': i == 1 ? 7 : 10,
  'total_test_cases': 10,
  'execution_time_ms': 48,
  'memory_used_kb': 12288,
  'created_at': '2026-12-05T13:30:00Z',
  'student': {'id': 'u$i', 'full_name': 'Học viên $i', 'email': ''},
};

class _Api extends TeacherApi {
  _Api({this.total = 2}) : super(dio: Dio());
  final int total;
  final calls = <String>[];
  final bodies = <String, dynamic>{};

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls.add('GET $path${query == null ? '' : '?page=${query['page']}'}');
    return switch (path) {
      '/exercises/e' => {
        'data': {'id': 'e', 'title': 'Bảng cửu chương', 'description': 'Đề'},
      },
      '/exercises/e/testcases' => {
        'data': [
          {
            'id': 't1',
            'input': '2',
            'expected_output': '2 x 1 = 2',
            'is_hidden': false,
          },
        ],
      },
      // Envelope lồng như BE: {message, data: {data, total, page, page_size}}
      '/exercises/e/submissions' => {
        'message': 'ok',
        'data': {
          'data': [
            for (
              var i = (query!['page'] as int) * 20 - 19;
              i <= total && i <= (query['page'] as int) * 20;
              i++
            )
              _submission(i),
          ],
          'total': total,
          'page': query['page'],
          'page_size': 20,
        },
      },
      '/assignments/a/testcases' => {
        'data': [
          {
            'id': 'tc',
            'input': '1 2',
            'expected_output': '3',
            'is_hidden': true,
          },
        ],
      },
      _ => {'data': <dynamic>[]},
    };
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    calls.add('PUT $path');
    bodies[path] = data;
    return {'message': 'ok', 'data': data};
  }

  @override
  Future<dynamic> delete(String path, {dynamic data}) async {
    calls.add('DELETE $path');
    return {'message': 'ok'};
  }
}

Future<List<Object?>> _pump(WidgetTester tester, Widget screen) async {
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
              MaterialPageRoute(builder: (_) => screen),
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
  testWidgets('should edit a test case sending only changed fields', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, TeacherExerciseEditorScreen(api: api, exerciseId: 'e'));
    await tester.tap(find.widgetWithText(Tab, 'Testcase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_testcase_edit_0')));
    await tester.pumpAndSettle();
    expect(find.text('Sửa test 1'), findsOneWidget);
    // Form đã điền sẵn giá trị cũ
    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, '2 x 1 = 2'),
      '2 x 1 = 2\n2 x 2 = 4',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
    expect(api.bodies['/exercises/e/testcases/t1'], {
      'expected_output': '2 x 1 = 2\n2 x 2 = 4',
    });
  });

  testWidgets('should list submissions and open read-only code', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, TeacherExerciseEditorScreen(api: api, exerciseId: 'e'));
    await tester.tap(find.widgetWithText(Tab, 'Bài nộp'));
    await tester.pumpAndSettle();
    expect(find.text('2 lượt nộp · mới nhất trước'), findsOneWidget);
    expect(find.text('Học viên 1'), findsOneWidget);
    expect(find.text('Sai kết quả'), findsOneWidget);
    expect(find.text('Đúng'), findsOneWidget);
    await tester.tap(find.text('Học viên 1'));
    await tester.pumpAndSettle();
    expect(find.text('Lượt nộp · Học viên 1'), findsOneWidget);
    expect(find.text('Sai kết quả · 7/10 test'), findsOneWidget);
    expect(find.text('48 ms · 12.0 MB'), findsOneWidget);
    expect(find.text('print("bai 1")'), findsOneWidget);
  });

  testWidgets('should load the next submissions page on scroll', (
    tester,
  ) async {
    final api = _Api(total: 25);
    await _pump(tester, TeacherExerciseEditorScreen(api: api, exerciseId: 'e'));
    await tester.tap(find.widgetWithText(Tab, 'Bài nộp'));
    await tester.pumpAndSettle();
    expect(api.calls, contains('GET /exercises/e/submissions?page=1'));
    expect(api.calls, isNot(contains('GET /exercises/e/submissions?page=2')));
    await tester.drag(find.text('Học viên 3'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(api.calls, contains('GET /exercises/e/submissions?page=2'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('Học viên 25'), findsOneWidget);
    expect(api.calls, isNot(contains('GET /exercises/e/submissions?page=3')));
  });

  testWidgets('should delete exercise after confirmation', (tester) async {
    final api = _Api();
    final results = await _pump(
      tester,
      TeacherExerciseEditorScreen(api: api, exerciseId: 'e'),
    );
    await tester.tap(find.byKey(const Key('teacher_exercise_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_exercise_delete')));
    await tester.pumpAndSettle();
    expect(find.text('Xoá "Bảng cửu chương"?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(api.calls, contains('DELETE /exercises/e'));
    expect(results, [
      {'deleted': 'e'},
    ]);
  });

  testWidgets('should edit class assignment test case with regrade note', (
    tester,
  ) async {
    final api = _Api();
    await _pump(
      tester,
      TeacherAssignmentRecords(api: api, id: 'a', tests: true, canWrite: true),
    );
    await tester.tap(find.byKey(const Key('teacher_assignment_test_edit_0')));
    await tester.pumpAndSettle();
    expect(find.text('Sửa test sẽ chấm lại các bài đã nộp.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '3'), '4');
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
    expect(api.bodies['/assignments/a/testcases/tc'], {'expected_output': '4'});
  });

  testWidgets('should hide test case edit when class is read-only', (
    tester,
  ) async {
    await _pump(
      tester,
      TeacherAssignmentRecords(
        api: _Api(),
        id: 'a',
        tests: true,
        canWrite: false,
      ),
    );
    expect(
      find.byKey(const Key('teacher_assignment_test_edit_0')),
      findsNothing,
    );
  });
}
