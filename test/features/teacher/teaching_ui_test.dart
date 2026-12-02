import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_columns_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';

import '../../support/teacher_screen_fixtures.dart';

class _Api extends TeacherFixtureApi {
  final columns = <Map<String, dynamic>>[
    {
      'id': 'a',
      'name': 'Điểm A',
      'grade_type': 'assignment',
      'max_score': 10,
      'weight': 1,
    },
    {
      'id': 'b',
      'name': 'Điểm B',
      'grade_type': 'quiz',
      'max_score': 10,
      'weight': 1,
    },
  ];
  List<String>? reordered;
  String? deleted;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    if (path.endsWith('/grade-columns')) return Future.value({'data': columns});
    if (path.endsWith('/grades'))
      return Future.value({
        'data': {'columns': columns, 'students': <dynamic>[]},
      });
    if (path.endsWith('/attendances'))
      return Future.value({
        'data': [
          {'student_id': 'student', 'status': 'absent'},
        ],
      });
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    if (path.endsWith('/reorder')) {
      reordered = List<String>.from(data['column_ids'] as List);
      final ordered = [
        for (final id in reordered!) columns.singleWhere((c) => c['id'] == id),
      ];
      columns
        ..clear()
        ..addAll(ordered);
      return {'data': true};
    }
    throw StateError('Unexpected write');
  }

  @override
  Future<dynamic> delete(String path, {dynamic data}) async {
    deleted = path;
    columns.removeWhere((c) => path.endsWith('/${c['id']}'));
    return {'data': true};
  }
}

void main() {
  testWidgets('class has direct assignment and grade tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,

        home: TeacherClassScreen(
          api: _Api(),
          classId: 'teacher-class',
          workplaceLabel: 'Cá nhân',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).tabs.length, 4);
    await tester.ensureVisible(find.widgetWithText(Tab, 'Bài tập'));
    await tester.tap(find.widgetWithText(Tab, 'Bài tập'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo bài tập'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'grade columns reorder sends complete ID order and removal resets selection',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: TeacherGradebookScreen(
            api: api,
            classId: 'teacher-class',
            canWrite: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Cột điểm mở từ menu ⋯ của sổ điểm (thiết kế mới, bỏ dropdown chọn cột)
      await tester.tap(find.byTooltip('Thêm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quản lý cột điểm'));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherGradeColumnsScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Thao tác cột Điểm A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Di chuyển xuống'));
      await tester.pumpAndSettle();
      expect(api.reordered, ['b', 'a']);
      await tester.tap(find.byTooltip('Thao tác cột Điểm A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa cấu hình cột'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Xác nhận'));
      await tester.pumpAndSettle();
      expect(api.deleted, '/classes/teacher-class/grade-columns/a');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Sổ điểm tải lại sau khi xoá cột: cột A không còn
      expect(find.text('Điểm A'), findsNothing);
      expect(find.text('Điểm B'), findsOneWidget);
    },
  );
  testWidgets('bulk present asks before overwriting existing absent status', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,

        home: TeacherAttendanceScreen(
          api: _Api(),
          classId: 'teacher-class',
          sessionId: 'teacher-session',
          title: 'Lớp toán',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vắng'), findsOneWidget);
    await tester.tap(find.byKey(const Key('attendance_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('attendance_all_present')));
    await tester.pumpAndSettle();
    expect(find.text('Ghi đè điểm danh đã chọn?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Vắng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'teaching schedule switches month with class chips and live shortcut',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: Scaffold(
            body: TeacherScheduleScreen(
              api: _Api(),
              organizationId: null,
              workplaceLabel: 'Cá nhân',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tất cả lớp'), findsOneWidget);
      expect(find.text('Buổi live'), findsOneWidget);
      await tester.tap(find.text('Tháng'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
