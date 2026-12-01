import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contests_screen.dart';

// Trả contest theo type, ghi lại mọi lời gọi ghi
class _ContestApi extends TeacherApi {
  _ContestApi(this.type) : super(dio: Dio());
  final String type;
  final writes = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/contests/manage/c1') {
      return {
        'data': {
          'id': 'c1',
          'title': 'Cuộc thi $type',
          'type': type,
          'status': 'DRAFT',
        },
      };
    }
    return {'data': <dynamic>[]};
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    writes.add('PUT $path');
    return {'data': true};
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    writes.add('POST $path');
    return {'data': true};
  }
}

Future<void> _pump(WidgetTester tester, TeacherApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherContestScreen(api: api, contestId: 'c1'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TeacherContestScreen', () {
    testWidgets('CODING contest should point to web instead of editor', (
      tester,
    ) async {
      final api = _ContestApi('CODING');
      await _pump(tester, api);
      expect(find.text('Chỉnh sửa'), findsNothing);
      await tester.tap(find.text('Sửa trên web'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(TeacherContestEditor), findsNothing);
      await tester.tap(find.text('Đã hiểu'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(api.writes, isEmpty);
    });

    testWidgets('QUIZ contest should still open mobile editor', (tester) async {
      await _pump(tester, _ContestApi('QUIZ'));
      expect(find.text('Sửa trên web'), findsNothing);
      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherContestEditor), findsOneWidget);
    });
  });
}
