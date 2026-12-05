import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  final posts = <({String path, dynamic data})>[];
  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add((path: path, data: data));
    return {
      'data': {'id': 'request', 'status': 'rejected'},
    };
  }
}

Future<void> _pump(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherAbsenceRequestDetail(
        api: api,
        request: TeacherAbsenceRequest({
          'id': 'request',
          'status': 'pending',
          'student_name': 'Student',
          'class_name': 'Class',
          'reason': 'Absent',
        }),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'reject keeps sheet open for blank note then sends trimmed reason',
    (tester) async {
      final api = _Api();
      await _pump(tester, api);
      await tester.tap(find.byKey(const Key('teacher_absence_reject')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_absence_review_note')),
        '   ',
      );
      await tester.tap(find.byKey(const Key('teacher_absence_review_confirm')));
      await tester.pumpAndSettle();
      expect(api.posts, isEmpty);
      expect(
        find.byKey(const Key('teacher_absence_review_note')),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('teacher_absence_review_note')),
        '  Please provide details  ',
      );
      await tester.tap(find.byKey(const Key('teacher_absence_review_confirm')));
      await tester.pumpAndSettle();
      expect(api.posts.single.path, '/absence-requests/request/reject');
      expect(api.posts.single.data, {'note': 'Please provide details'});
    },
  );

  testWidgets(
    'reject remains usable on small phone with keyboard and validation',
    (tester) async {
      final api = _Api();
      await _pump(tester, api);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_absence_reject')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final note = find.byKey(const Key('teacher_absence_review_note'));
      final confirm = find.byKey(const Key('teacher_absence_review_confirm'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(api.posts, isEmpty);
      expect(note, findsOneWidget);
      await tester.ensureVisible(note);
      await tester.enterText(note, 'Valid reason');
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(api.posts.single.data, {'note': 'Valid reason'});
    },
  );

  testWidgets('approval permits omitted note', (tester) async {
    final api = _Api();
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('teacher_absence_approve')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_absence_review_confirm')));
    await tester.pumpAndSettle();
    expect(api.posts.single.path, '/absence-requests/request/approve');
    expect(api.posts.single.data, {'note': ''});
  });
}
