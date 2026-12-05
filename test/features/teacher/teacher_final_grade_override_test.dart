import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grade_edit_sheet.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';

import '../../support/teacher_screen_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

// Dòng tự tính: TB 8,6 → A / 3,44
final _auto = <String, dynamic>{
  'id': 'f1',
  'student_name': 'Nguyễn Minh Anh',
  'weighted_average': '8.6',
  'letter_grade': 'A',
  'gpa': '3.44',
  'rank': 1,
  'status': 'passed',
  'letter_grade_overridden': false,
  'gpa_overridden': false,
};

// Dòng đã sửa tay: TB 6,9 (tự tính C+ / 2,76) → B+ / 3,3
final _manual = <String, dynamic>{
  'id': 'f2',
  'student_name': 'Trần Hải Long',
  'weighted_average': '6.9',
  'letter_grade': 'B+',
  'gpa': '3.3',
  'rank': 2,
  'status': 'passed',
  'notes': 'Cộng điểm dự án',
  'letter_grade_overridden': true,
  'gpa_overridden': true,
};

class _Api extends TeacherFixtureApi {
  _Api({this.finalizedAt, this.putError});
  final String? finalizedAt;
  final DioException? putError;
  final puts = <(String, dynamic)>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path.endsWith('/final-grades')) {
      return {
        'data': [
          for (final r in [_auto, _manual])
            {...r, if (finalizedAt != null) 'finalized_at': finalizedAt},
        ],
        'total': 2,
      };
    }
    if (path.endsWith('/grade-columns')) {
      return {
        'data': [
          {'id': 'a', 'name': 'KT', 'max_score': 10, 'weight': 1},
        ],
      };
    }
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    puts.add((path, data));
    if (putError != null) throw putError!;
    return {'data': true};
  }
}

DioException _invalid() => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response<dynamic>(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: 400,
    data: {'code': 'FINAL_GRADE_OVERRIDE_INVALID', 'error': 'bad'},
  ),
);

Future<void> _open(WidgetTester tester, _Api api, String id) async {
  await tester.pumpWidget(
    _app(TeacherFinalGrades(api: api, classId: 'c', canWrite: true)),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('teacher_final_row_$id')));
  await tester.pumpAndSettle();
}

void main() {
  group('teacherFinalOverrideBody', () {
    test('should send nothing when nothing changed', () {
      expect(
        teacherFinalOverrideBody(
          _manual,
          letter: 'B+',
          gpa: '3,3',
          notes: 'Cộng điểm dự án',
        ),
        isEmpty,
      );
    });

    test('should send only the changed letter grade', () {
      expect(
        teacherFinalOverrideBody(_auto, letter: 'A+', gpa: '3,44', notes: ''),
        {'letter_grade': 'A+'},
      );
    });

    test('should parse a comma GPA as an override', () {
      expect(
        teacherFinalOverrideBody(_auto, letter: 'A', gpa: '3,9', notes: ''),
        {'gpa': 3.9},
      );
    });

    test('should send null to drop overrides back to calculated values', () {
      expect(
        teacherFinalOverrideBody(
          _manual,
          letter: 'C+',
          gpa: '2,76',
          notes: 'Cộng điểm dự án',
        ),
        {'letter_grade': null, 'gpa': null},
      );
    });

    test('should match backend letter grade and GPA calculation', () {
      expect(teacherFinalAutoLetter(8.6), 'A');
      expect(teacherFinalAutoLetter(6.9), 'C+');
      expect(teacherFinalAutoLetter(3.9), 'F');
      expect(teacherFinalAutoGpa(6.9), 2.76);
    });
  });

  group('TeacherFinalGrades override', () {
    testWidgets('should mark manually edited rows', (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        _app(TeacherFinalGrades(api: api, classId: 'c', canWrite: true)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('đã sửa tay'), findsOneWidget);
      expect(find.text('B+'), findsOneWidget);
      expect(find.textContaining('TB 8,6 · GPA 3,44'), findsOneWidget);
    });

    testWidgets('should block a GPA above 4 without calling the server', (
      tester,
    ) async {
      final api = _Api();
      await _open(tester, api, 'f1');
      await tester.enterText(find.byKey(const Key('teacher_final_gpa')), '5');
      await tester.tap(find.byKey(const Key('teacher_final_save')));
      await tester.pumpAndSettle();
      expect(find.text('GPA phải từ 0 đến 4'), findsOneWidget);
      expect(api.puts, isEmpty);
    });

    testWidgets('should PUT only the edited letter grade', (tester) async {
      final api = _Api();
      await _open(tester, api, 'f1');
      await tester.enterText(
        find.byKey(const Key('teacher_final_letter')),
        'A+',
      );
      await tester.tap(find.byKey(const Key('teacher_final_save')));
      await tester.pumpAndSettle();
      expect(api.puts.single.$1, '/classes/c/final-grades/f1');
      expect(api.puts.single.$2, {'letter_grade': 'A+'});
    });

    testWidgets('should reset overrides to calculated values with null', (
      tester,
    ) async {
      final api = _Api();
      await _open(tester, api, 'f2');
      expect(find.text('Đã sửa tay · tự tính là C+'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teacher_final_reset')));
      await tester.pumpAndSettle();
      expect(find.text('Theo điểm tự tính'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('teacher_final_save')));
      await tester.pumpAndSettle();
      expect(api.puts.single.$2, {'letter_grade': null, 'gpa': null});
    });

    testWidgets('should show the server override error in the sheet', (
      tester,
    ) async {
      final api = _Api(putError: _invalid());
      await _open(tester, api, 'f1');
      await tester.enterText(find.byKey(const Key('teacher_final_gpa')), '4');
      await tester.tap(find.byKey(const Key('teacher_final_save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_final_error')), findsOneWidget);
      expect(find.textContaining('1–5 ký tự'), findsOneWidget);
    });

    testWidgets('should open a read-only sheet once grades are finalized', (
      tester,
    ) async {
      final api = _Api(finalizedAt: '2026-12-05T02:00:00Z');
      await _open(tester, api, 'f2');
      expect(find.text('Điểm đã chốt, không sửa được nữa.'), findsOneWidget);
      expect(find.byKey(const Key('teacher_final_save')), findsNothing);
      final letter = tester.widget<TextField>(
        find.byKey(const Key('teacher_final_letter')),
      );
      expect(letter.enabled, isFalse);
    });
  });
}
