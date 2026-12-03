import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';

// Server giả: GET chỉ trả dòng đã lưu, PUT upsert theo event_type (như BE)
class _ServerApi extends TeacherApi {
  _ServerApi([List<Map<String, dynamic>>? initial])
    : rows = initial ?? [],
      super(dio: Dio());

  final List<Map<String, dynamic>> rows;
  final puts = <Map<String, dynamic>>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => {
    'data': [for (final r in rows) Map<String, dynamic>.from(r)],
  };

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    final body = Map<String, dynamic>.from(data as Map);
    puts.add(body);
    rows.removeWhere((r) => r['event_type'] == body['event_type']);
    rows.add({'id': 'r-${body['event_type']}', ...body});
    return {'data': rows.last};
  }
}

Widget _app(TeacherApi api) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: TeacherRemindersScreen(api: api),
);

Finder _switchOf(String type) => find.descendant(
  of: find.byKey(Key('teacher_reminder_$type')),
  matching: find.byType(Switch),
);

void main() {
  group('TeacherRemindersScreen', () {
    testWidgets('should send false and show value reloaded from server', (
      tester,
    ) async {
      final api = _ServerApi([
        {
          'id': 'r1',
          'event_type': 'class',
          'remind_before_minutes': [15, 60],
          'channels': ['push'],
          'is_enabled': true,
        },
      ]);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(_switchOf('class')).value, isTrue);

      await tester.tap(_switchOf('class'));
      await tester.pumpAndSettle();

      expect(api.puts.single['is_enabled'], isFalse);
      expect(api.puts.single['event_type'], 'class');
      expect(api.puts.single['remind_before_minutes'], [15, 60]);
      expect(tester.widget<Switch>(_switchOf('class')).value, isFalse);
    });

    testWidgets(
      'should show all reminder types without server rows and PUT them',
      (tester) async {
        final api = _ServerApi();
        await tester.pumpWidget(_app(api));
        await tester.pumpAndSettle();

        for (final type in teacherReminderEventTypes) {
          expect(tester.widget<Switch>(_switchOf(type)).value, isFalse);
        }
        await tester.tap(_switchOf('livestream'));
        await tester.pumpAndSettle();

        expect(api.puts.single, {
          'event_type': 'livestream',
          'remind_before_minutes': [30],
          'channels': ['push'],
          'is_enabled': true,
        });
        expect(tester.widget<Switch>(_switchOf('livestream')).value, isTrue);
      },
    );

    testWidgets('should change remind-before minutes from the picker', (
      tester,
    ) async {
      final api = _ServerApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_quiz')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_reminder_minutes_60')));
      await tester.pumpAndSettle();

      expect(api.puts.single['event_type'], 'quiz');
      expect(api.puts.single['remind_before_minutes'], [60]);
      expect(api.puts.single['is_enabled'], isFalse);
      expect(find.text('Trước 60 phút'), findsOneWidget);
    });

    testWidgets('should render preview reminder with contract shape', (
      tester,
    ) async {
      await tester.pumpWidget(_app(TeacherPreviewApi()));
      await tester.pumpAndSettle();

      expect(find.text('Buổi học'), findsOneWidget);
      expect(find.textContaining('Trước 15 phút'), findsOneWidget);
    });
  });
}
