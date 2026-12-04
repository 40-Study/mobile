import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';

final _column = {
  'id': 'a',
  'name': 'KT 15',
  'grade_type': 'quiz',
  'max_score': 10,
  'weight': 1,
};

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

/// API giả ghi lại mọi lệnh ghi; GET trả theo [routes].
class _Api extends TeacherApi {
  _Api(this.routes) : super(dio: Dio());
  final Map<String, dynamic> routes;
  final writes = <(String, String, dynamic)>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    for (final e in routes.entries) {
      if (path.endsWith(e.key)) return {'data': e.value};
    }
    throw StateError('unexpected GET $path');
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    writes.add(('POST', path, data));
    return {
      'data': {'id': 'live-1'},
    };
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    writes.add(('PUT', path, data));
    return {'data': true};
  }
}

// Sổ điểm như BE: học sinh đang học trước, học sinh đã rời lớp còn điểm ở cuối
_Api _bookApi() => _Api({
  '/grades': {
    'columns': [_column],
    'is_finalized': false,
    'students': [
      {
        'student_id': 'an',
        'student_name': 'An',
        'membership_status': 'active',
        'grades': [
          {'id': 'g-an', 'title': 'KT 15', 'grade_type': 'quiz', 'score': 8},
        ],
      },
      {
        'student_id': 'binh',
        'student_name': 'Bình',
        'membership_status': 'active',
        'grades': <dynamic>[],
      },
      {
        'student_id': 'cuong',
        'student_name': 'Cường',
        'membership_status': 'dropped',
        'grades': [
          {'id': 'g-cuong', 'title': 'KT 15', 'grade_type': 'quiz', 'score': 5},
        ],
      },
    ],
  },
  '/students': {
    'students': [
      {'student_id': 'an', 'full_name': 'An', 'status': 'active'},
      {'student_id': 'binh', 'full_name': 'Bình', 'status': 'active'},
      {'student_id': 'cuong', 'full_name': 'Cường', 'status': 'dropped'},
      // Nghỉ mà không có điểm: BE không đưa vào sổ
      {'student_id': 'dung', 'full_name': 'Dũng', 'status': 'dropped'},
    ],
    'total': 4,
  },
  '/final-grades': <dynamic>[],
});

void main() {
  group('gradebook membership_status', () {
    test('should keep left students last and exclude them from counts', () {
      final merged = teacherMergeGradebookStudents(
        [
          {'student_id': 'cuong', 'full_name': 'Cường', 'status': 'dropped'},
          {'student_id': 'an', 'full_name': 'An', 'status': 'active'},
          {'student_id': 'dung', 'full_name': 'Dũng', 'status': 'dropped'},
        ],
        [
          {
            'student_id': 'an',
            'student_name': 'An',
            'membership_status': 'active',
            'grades': [
              {'title': 'KT 15', 'grade_type': 'quiz', 'score': 8},
            ],
          },
          {
            'student_id': 'cuong',
            'student_name': 'Cường',
            'membership_status': 'dropped',
            'grades': [
              {'title': 'KT 15', 'grade_type': 'quiz', 'score': 5},
            ],
          },
        ],
      );
      expect(merged.map((s) => s['student_id']), ['an', 'cuong']);
      expect(teacherGradebookActive(merged.last), isFalse);
      // An đã đủ điểm → cột đủ; Cường đã rời không bị tính
      expect(teacherIncompleteColumns(merged, [_column]), 0);
      expect(teacherColumnFilled(merged, _column), 1);
      expect(teacherGradedStudents(merged, [_column]), 1);
    });

    testWidgets('entry screen should lock left students out of saving', (
      tester,
    ) async {
      final api = _bookApi();
      await tester.pumpWidget(
        _app(TeacherGradeEntryScreen(api: api, classId: 'c', column: _column)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_grade_left_cuong')), findsOneWidget);
      expect(find.text('Dũng'), findsNothing);
      final left = tester.widget<TextField>(
        find.byKey(const Key('teacher_grade_input_cuong')),
      );
      expect(left.enabled, isFalse);
      // "Đã nhập" chỉ tính học sinh đang học
      expect(find.textContaining('1/2', findRichText: true), findsOneWidget);

      // Kể cả khi ô bị đổi bằng code, lưu vẫn bỏ học sinh đã rời
      left.controller!.text = '9';
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_binh')),
        '7',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
      await tester.pumpAndSettle();

      final bulk = api.writes.singleWhere((w) => w.$2.endsWith('/bulk'));
      final ids = [
        for (final g in (bulk.$3 as Map)['grades'] as List) g['student_id'],
      ];
      expect(ids, ['binh']);
      expect(api.writes.where((w) => w.$2 == '/grades/g-cuong'), isEmpty);
    });

    testWidgets('gradebook should label left students and count active only', (
      tester,
    ) async {
      // Khổ điện thoại → tab Theo cột / Theo học sinh
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _bookApi();
      await tester.pumpWidget(
        _app(TeacherGradebookScreen(api: api, classId: 'c', canWrite: true)),
      );
      await tester.pumpAndSettle();
      // 1/2 có điểm (Cường đã rời không vào mẫu số)
      expect(find.textContaining('1/2', findRichText: true), findsWidgets);
      expect(find.textContaining('2/3', findRichText: true), findsNothing);
      await tester.tap(find.text('Theo học sinh'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('teacher_grade_student_cuong')),
          matching: find.textContaining('Đã rời lớp'),
        ),
        findsOneWidget,
      );
    });
  });

  group('live form time zone', () {
    final offset = DateTime.now().timeZoneOffset;
    testWidgets(
      'should send the chosen VN wall time regardless of device zone',
      (tester) async {
        final api = _Api({
          '/classes/me': [
            {'id': 'c1', 'name': 'Lớp A', 'can_manage': true},
          ],
        });
        await tester.pumpWidget(
          _app(TeacherLiveSessionFormScreen(api: api, classId: 'c1')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'Ôn tập');

        // Chọn một ngày tương lai (nhập tay trong date picker)
        final vnToday = teacherVnToday();
        final target = DateTime(vnToday.year + 1, 3, 10);
        await tester.tap(find.text(DateFormat('dd/MM/yyyy').format(vnToday)));
        await tester.pumpAndSettle();
        final ml = MaterialLocalizations.of(
          tester.element(find.byType(DatePickerDialog)),
        );
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextField),
          ),
          ml.formatCompactDate(target),
        );
        await tester.tap(find.text(ml.okButtonLabel));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('teacher_live_new_schedule')));
        await tester.pumpAndSettle();

        final body = api.writes.single.$3 as Map;
        // Mặc định 20:00–21:00 giờ VN = 13:00–14:00Z
        expect(body['scheduled_at'], '${teacherDate(target)}T13:00:00Z');
        expect(body['scheduled_end_at'], '${teacherDate(target)}T14:00:00Z');
      },
      // Chạy với TZ khác +7 (vd TZ=America/New_York) mới bắt được lỗi
      skip: offset == teacherVnOffset,
    );
  });

  group('substitute session before access window', () {
    TeacherOccurrence occurrence(DateTime opensAt) => TeacherOccurrence(
      json: {
        'session_id': 's1',
        'start_time': '19:00',
        'end_time': '20:30',
        'status': 'scheduled',
      },
      date: DateTime(2030, 1, 2),
      classData: TeacherClassData({
        'id': 'sub-class',
        'name': 'Lớp dạy thay',
        'teacher_role': 'substitute',
        'access_opens_at': opensAt.toUtc().toIso8601String(),
      }),
    );

    testWidgets('should show opening time instead of opening the session', (
      tester,
    ) async {
      final api = _Api({});
      final opensAt = DateTime.now().add(const Duration(days: 2));
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherSessionRow(
              session: occurrence(opensAt),
              api: api,
              workplaceLabel: '',
            ),
          ),
        ),
      );
      await tester.tap(find.text('Lớp dạy thay'));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherSessionScreen), findsNothing);
      expect(find.text('Mở lúc ${teacherVnClock(opensAt)}'), findsOneWidget);
    });
  });
}
