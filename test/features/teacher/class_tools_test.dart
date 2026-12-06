import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';

class _Api extends TeacherApi {
  _Api({
    required this.assign,
    this.archived = false,
    this.assignedTeacher = false,
    this.orphanGrades = false,
    this.manage = true,
  }) : super(dio: Dio());
  final bool assign, archived, assignedTeacher, orphanGrades, manage;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    // Điểm có title nhưng BE không trả cột nào
    if (orphanGrades && path == '/classes/class/grades') {
      return {
        'data': {
          'columns': <dynamic>[],
          'students': [
            {
              'student_id': 's1',
              'grades': [
                {'title': 'Giữa kỳ', 'grade_type': 'midterm', 'score': 8},
                {'title': 'Bài 1', 'grade_type': 'assignment', 'score': 7},
              ],
            },
          ],
        },
      };
    }
    if (path == '/classes/class')
      return {
        'data': {
          'id': 'class',
          'name': 'Lớp Dart',
          'status': archived ? 'archived' : 'active',
          'can_manage': manage,
          'can_assign_teachers': assign,
        },
      };
    if (path == '/classes/me') {
      return {
        'data': {
          'classes': [
            if (assignedTeacher) {'id': 'class'},
          ],
        },
      };
    }
    return {
      'data': {'teachers': <dynamic>[], 'students': <dynamic>[], 'total': 0},
    };
  }
}

Future<void> _pumpClass(WidgetTester tester, TeacherApi api) async {
  // Màn cao để mục Giáo viên cuối Tổng quan nằm trong khung
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherClassScreen(api: api, classId: 'class', workplaceLabel: ''),
    ),
  );
  await tester.pumpAndSettle();
}

// Tab có thể nằm ngoài khung → kéo tới trước khi chạm
Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(TabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TeacherClassOverview', () {
    testWidgets('gradebook count should include orphan grade columns', (
      tester,
    ) async {
      await _pumpClass(tester, _Api(assign: false, orphanGrades: true));
      expect(find.text('2 cột'), findsOneWidget);
    });
  });

  group('TeacherClassScreen permissions', () {
    for (final (manage, archived) in [
      (true, false),
      (false, false),
      (true, true),
    ]) {
      testWidgets(
        'edit action follows canManage: manage=$manage archived=$archived',
        (tester) async {
          await _pumpClass(
            tester,
            _Api(assign: false, manage: manage, archived: archived),
          );
          expect(
            find.byTooltip('Sửa lớp'),
            manage && !archived ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets('class manage should not imply permission to assign teachers', (
      tester,
    ) async {
      await _pumpClass(tester, _Api(assign: false));
      expect(find.text('Giáo viên'), findsWidgets);
      expect(find.text('Thêm giáo viên'), findsNothing);
    });

    testWidgets('teacher assignment capability should show add teacher', (
      tester,
    ) async {
      await _pumpClass(tester, _Api(assign: true));
      expect(find.text('Thêm giáo viên'), findsOneWidget);
    });

    testWidgets('archived classes should suppress member writes', (
      tester,
    ) async {
      await _pumpClass(tester, _Api(assign: true, archived: true));
      expect(find.text('Thêm giáo viên'), findsNothing);
      await _openTab(tester, 'Học sinh');
      expect(find.widgetWithText(TextButton, 'Thêm'), findsNothing);
    });

    testWidgets('active managed classes should allow adding students', (
      tester,
    ) async {
      await _pumpClass(tester, _Api(assign: false));
      await _openTab(tester, 'Học sinh');
      expect(find.widgetWithText(TextButton, 'Thêm'), findsOneWidget);
    });

    for (final assigned in [false, true]) {
      testWidgets(
        'assignment writes should require actual teaching ownership: $assigned',
        (tester) async {
          await _pumpClass(
            tester,
            _Api(assign: false, assignedTeacher: assigned),
          );
          await _openTab(tester, 'Bài tập');
          expect(
            find.text('Tạo bài tập'),
            assigned ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  });

  group('toolPages', () {
    test(
      'unpaginated testcase arrays should terminate even at exactly page size',
      () async {
        final api = _PagesApi(paginated: false);
        final rows = await toolPages(api, '/assignments/id/testcases');
        expect(rows.length, 100);
        expect(api.calls, 1);
      },
    );
    test('roster should include later pages instead of truncating', () async {
      final api = _PagesApi(paginated: true);
      final rows = await toolPages(
        api,
        '/classes/id/students',
        keys: ['students'],
      );
      expect(rows.length, 101);
      expect(api.calls, 2);
    });
  });
}

class _PagesApi extends TeacherApi {
  _PagesApi({required this.paginated}) : super(dio: Dio());
  final bool paginated;
  int calls = 0;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls++;
    final rows = List.generate(
      calls == 1 ? 100 : 1,
      (i) => {'id': '$calls/$i'},
    );
    if (!paginated) return {'data': rows};
    return {
      'data': {'students': rows, 'total': 101},
    };
  }
}
