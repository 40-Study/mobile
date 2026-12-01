import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';

// Server giả: lưu đúng is_enabled nhận được (backend #176)
class _ServerApi extends TeacherApi {
  _ServerApi() : super(dio: Dio());

  final rows = <Map<String, dynamic>>[
    {
      'id': 'r1',
      'event_type': 'class',
      'remind_before_minutes': [15, 60],
      'channels': ['push'],
      'is_enabled': true,
    },
  ];
  final puts = <Map<String, dynamic>>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => {
    'data': [for (final r in rows) Map<String, dynamic>.from(r)],
  };

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    final body = Map<String, dynamic>.from(data as Map);
    puts.add(body);
    rows.first['is_enabled'] = body['is_enabled'];
    return {'data': rows.first};
  }
}

Widget _app(TeacherApi api) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: TeacherRemindersScreen(api: api),
);

void main() {
  group('TeacherRemindersScreen', () {
    testWidgets('should send false and show value reloaded from server', (
      tester,
    ) async {
      final api = _ServerApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(api.puts.single['is_enabled'], isFalse);
      expect(api.puts.single['event_type'], 'class');
      expect(api.puts.single['remind_before_minutes'], [15, 60]);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
    });

    testWidgets('should render preview reminder with contract shape', (
      tester,
    ) async {
      await tester.pumpWidget(_app(TeacherPreviewApi()));
      await tester.pumpAndSettle();

      expect(find.text('Buổi học'), findsOneWidget);
      expect(find.textContaining('Nhắc trước 15 phút'), findsOneWidget);
    });
  });
}
