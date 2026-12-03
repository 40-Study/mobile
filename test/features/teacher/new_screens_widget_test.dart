import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_recording_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_classes_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/courses/content/article_editor_screen.dart';
import 'package:study/features/teacher/presentation/courses/lesson_contents_screen.dart';

/// Fake API theo path; path lạ trả rỗng.
class _Api extends TeacherApi {
  _Api(this.routes) : super(dio: Dio());
  final Map<String, dynamic Function()> routes;
  final posts = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      routes['GET $path']?.call() ?? {'data': <dynamic>[]};
  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add(path);
    return routes['POST $path']?.call() ?? {'data': <String, dynamic>{}};
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  group('TeacherGradebookScreen', () {
    _Api api({required bool finalized}) => _Api({
      'GET /classes/c/grades': () => {
        'data': {
          'is_finalized': finalized,
          'columns': [
            {
              'id': 'k1',
              'name': 'KT1',
              'grade_type': 'quiz',
              'max_score': 10,
              'weight': 1,
            },
          ],
          'students': <dynamic>[],
        },
      },
      'GET /classes/c/students': () => {
        'data': {
          'students': [
            {'student_id': 's', 'full_name': 'An'},
          ],
          'total': 1,
        },
      },
    });

    testWidgets(
      'should show lock banner and hide edit actions when finalized',
      (tester) async {
        await tester.pumpWidget(
          _app(
            TeacherGradebookScreen(
              api: api(finalized: true),
              classId: 'c',
              canWrite: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('teacher_gradebook_locked')),
          findsOneWidget,
        );
        expect(find.text('Đã chốt điểm'), findsOneWidget);
        await tester.tap(find.byKey(const Key('teacher_gradebook_more')));
        await tester.pumpAndSettle();
        bool hasItem(String value) => find
            .byWidgetPredicate(
              (w) => w is PopupMenuItem<String> && w.value == value,
            )
            .evaluate()
            .isNotEmpty;
        expect(hasItem('add'), isFalse);
        expect(hasItem('finalize'), isFalse);
      },
    );

    testWidgets('should keep edit actions when not finalized', (tester) async {
      await tester.pumpWidget(
        _app(
          TeacherGradebookScreen(
            api: api(finalized: false),
            classId: 'c',
            canWrite: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_gradebook_locked')), findsNothing);
      await tester.tap(find.byKey(const Key('teacher_gradebook_more')));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is PopupMenuItem<String> && w.value == 'add',
        ),
        findsOneWidget,
      );
    });
  });

  group('TeacherClassesScreen', () {
    Map<String, dynamic> lockedRow({String? org}) => {
      'id': 'ie',
      'name': 'IELTS · IE-03',
      'teacher_role': 'substitute',
      'can_manage': false,
      'can_assign_teachers': false,
      'access_opens_at': '2026-12-05T19:00:00+07:00',
      'organization_id': ?org,
    };

    Future<void> pumpClasses(
      WidgetTester tester, {
      required Map<String, dynamic> row,
      String? scope,
    }) async {
      final api = _Api({
        'GET /classes/me': () => {
          'data': [row],
        },
      });
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherClassesScreen(
              api: api,
              organizationId: scope,
              workplaceLabel: scope == null ? 'Cá nhân' : 'Org',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'should hide a locked substitute row without org in org scope',
      (tester) async {
        await pumpClasses(tester, row: lockedRow(), scope: 'org');
        expect(find.text('Mở lúc 19:00 05/12'), findsNothing);
      },
    );

    testWidgets('should show a locked substitute row in its own org scope', (
      tester,
    ) async {
      await pumpClasses(
        tester,
        row: lockedRow(org: 'org'),
        scope: 'org',
      );
      expect(find.text('Mở lúc 19:00 05/12'), findsOneWidget);
    });

    testWidgets('should hide a locked substitute row of another org', (
      tester,
    ) async {
      await pumpClasses(
        tester,
        row: lockedRow(org: 'other'),
        scope: 'org',
      );
      expect(find.text('Mở lúc 19:00 05/12'), findsNothing);
    });

    testWidgets('should not open a substitute class before its window', (
      tester,
    ) async {
      await pumpClasses(tester, row: lockedRow(), scope: null);
      await tester.pumpAndSettle();
      expect(find.text('Mở lúc 19:00 05/12'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teacher_class_ie')));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherClassScreen), findsNothing);
      expect(find.text('Mở lúc 19:00 05/12'), findsNWidgets(2));
    });
  });

  group('TeacherLiveRecordingScreen', () {
    testWidgets('should evaluate an ended session and list risky students', (
      tester,
    ) async {
      final api = _Api({
        'GET /livestream/s1/recordings': () => {
          'data': [
            {
              'id': 'r1',
              'status': 'completed',
              'source': 'external',
              'import_status': 'none',
              'playback_url': 'https://youtu.be/x',
            },
          ],
          'can_manage': true,
        },
        'POST /livestreams/s1/evaluate': () => {
          'data': {
            'count': 2,
            'evaluations': [
              {
                'id': 'e1',
                'student_name': 'Minh Anh',
                'overall_score': 86,
                'risk_level': 'low',
              },
              {
                'id': 'e2',
                'student_name': 'Đức Khang',
                'overall_score': 41,
                'risk_level': 'high',
                'notified_parent_count': 1,
              },
            ],
          },
        },
      });
      await tester.pumpWidget(
        _app(
          TeacherLiveRecordingScreen(
            api: api,
            sessionId: 's1',
            session: const {
              'id': 's1',
              'title': 'Buổi 8',
              'status': 'ended',
              'started_at': '2026-12-02T12:00:00Z',
              'ended_at': '2026-12-02T13:30:00Z',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_live_rec_add')), findsOneWidget);
      expect(find.byKey(const Key('teacher_live_rec_more_r1')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('teacher_eval_run')));
      await tester.tap(find.byKey(const Key('teacher_eval_run')));
      await tester.pumpAndSettle();
      expect(api.posts, ['/livestreams/s1/evaluate']);
      final khang = tester.getTopLeft(find.text('Đức Khang'));
      final anh = tester.getTopLeft(find.text('Minh Anh'));
      expect(khang.dy, lessThan(anh.dy));
      expect(find.text('Rủi ro cao'), findsOneWidget);
    });
  });

  group('TeacherArticleEditorScreen', () {
    testWidgets('should bold selection and render it in preview', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TeacherArticleEditorScreen(api: _Api({}), lessonId: 'l', order: 0),
        ),
      );
      await tester.pumpAndSettle();
      final body = find.widgetWithText(
        TextFormField,
        'Nội dung bài đọc (HTML)',
      );
      await tester.enterText(body, 'while');
      final field = tester.widget<TextFormField>(body);
      field.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.tap(find.byKey(const Key('teacher_article_bold')));
      await tester.pump();
      expect(field.controller!.text, '<strong>while</strong>');
      await tester.tap(find.text('Xem trước'));
      await tester.pumpAndSettle();
      expect(find.text('while', findRichText: true), findsOneWidget);
      expect(find.text('<strong>while</strong>'), findsNothing);
    });
  });

  group('TeacherLessonContentsScreen', () {
    testWidgets('should list lesson attachments under contents', (
      tester,
    ) async {
      final api = _Api({
        'GET /lessons/l/attachments': () => {
          'data': {
            'items': [
              {
                'id': 'a1',
                'file_name': 'Slide.pdf',
                'file_size': 2048,
                'mime_type': 'application/pdf',
                'url': 'https://minio.test/a1',
                'created_at': '2026-12-02T08:00:00Z',
              },
            ],
          },
        },
      });
      await tester.pumpWidget(
        _app(
          TeacherLessonContentsScreen(
            api: api,
            courseId: 'c',
            lessonId: 'l',
            title: 'Bài 8',
            writable: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tài liệu (1)'), findsOneWidget);
      expect(find.text('Slide.pdf'), findsOneWidget);
      expect(find.byKey(const Key('teacher_attach_upload')), findsOneWidget);
    });
  });
}
