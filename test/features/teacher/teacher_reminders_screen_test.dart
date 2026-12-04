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

void main() {
  // Hành vi cũ (bật/tắt, chọn phút, PUT) đã bỏ: BE Sweep chưa đọc
  // reminder_settings nên màn chỉ hiển thị mốc cố định 15 phút.
  group('TeacherRemindersScreen', () {
    testWidgets('should show fixed 15 minutes even if a row was saved', (
      tester,
    ) async {
      final api = _ServerApi([
        {
          'id': 'r1',
          'event_type': 'class',
          'remind_before_minutes': [60],
          'channels': ['push'],
          'is_enabled': false,
        },
      ]);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('teacher_reminders_system_note')),
        findsOneWidget,
      );
      for (final type in teacherReminderEventTypes) {
        expect(
          find.descendant(
            of: find.byKey(Key('teacher_reminder_$type')),
            matching: find.text('Trước 15 phút'),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Trước 60 phút'), findsNothing);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('should not write settings when rows are tapped', (
      tester,
    ) async {
      final api = _ServerApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_quiz')));
      await tester.pumpAndSettle();

      expect(api.puts, isEmpty);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('should render preview reminder with contract shape', (
      tester,
    ) async {
      await tester.pumpWidget(_app(TeacherPreviewApi()));
      await tester.pumpAndSettle();

      expect(find.text('Buổi học'), findsOneWidget);
      expect(find.textContaining('Trước 15 phút'), findsWidgets);
    });
  });
}
