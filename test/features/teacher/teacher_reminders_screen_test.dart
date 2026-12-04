import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';

// Server giả: GET chỉ trả dòng đã lưu, PUT upsert theo event_type (như BE)
class _ServerApi extends TeacherApi {
  _ServerApi([List<Map<String, dynamic>>? initial, this.failPut = false])
    : rows = initial ?? [],
      super(dio: Dio());

  final List<Map<String, dynamic>> rows;
  final bool failPut;
  final puts = <Map<String, dynamic>>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => {
    'data': [for (final r in rows) Map<String, dynamic>.from(r)],
  };

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    final body = Map<String, dynamic>.from(data as Map);
    puts.add(body);
    if (failPut) {
      throw DioException(requestOptions: RequestOptions(path: path));
    }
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

Finder _subtitle(String type, String text) => find.descendant(
  of: find.byKey(Key('teacher_reminder_$type')),
  matching: find.text(text),
);

void main() {
  // BE 04/12 đọc is_enabled + remind_before_minutes của class/livestream nên
  // màn đã chỉnh được; bỏ assert cũ "cố định 15 phút, không switch".
  group('TeacherRemindersScreen', () {
    testWidgets('should show defaults, switches and not-sent group', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_ServerApi()));
      await tester.pumpAndSettle();

      expect(_subtitle('class', 'Trước 15 phút'), findsOneWidget);
      expect(_subtitle('livestream', 'Trước 15 phút'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
      for (final type in ['assignment', 'quiz']) {
        expect(
          _subtitle(type, 'Lưu cài đặt, hệ thống chưa gửi nhắc loại này'),
          findsOneWidget,
        );
      }
      expect(find.text('Nhắc trước giờ bắt đầu'), findsOneWidget);
      expect(find.text('Chưa gửi nhắc'), findsOneWidget);
      expect(find.byKey(const Key('teacher_reminders_footer')), findsOneWidget);
      expect(find.textContaining('cố định'), findsNothing);
    });

    testWidgets('should show saved offsets and off state', (tester) async {
      final api = _ServerApi([
        {
          'id': 'r1',
          'event_type': 'class',
          'remind_before_minutes': [1440, 15],
          'channels': ['in_app'],
          'is_enabled': true,
        },
        {
          'id': 'r2',
          'event_type': 'livestream',
          'remind_before_minutes': [15],
          'channels': ['in_app'],
          'is_enabled': false,
        },
      ]);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      expect(_subtitle('class', 'Trước 15 phút, 1 ngày'), findsOneWidget);
      expect(_subtitle('livestream', 'Đang tắt'), findsOneWidget);
    });

    testWidgets('should PUT is_enabled false when switch is turned off', (
      tester,
    ) async {
      final api = _ServerApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_switch_class')));
      await tester.pumpAndSettle();

      expect(api.puts, [
        {
          'event_type': 'class',
          'remind_before_minutes': [15],
          'channels': ['in_app'],
          'is_enabled': false,
        },
      ]);
      expect(_subtitle('class', 'Đang tắt'), findsOneWidget);
    });

    testWidgets('should PUT picked offsets and keep saved custom offset', (
      tester,
    ) async {
      final api = _ServerApi([
        {
          'id': 'r1',
          'event_type': 'class',
          'remind_before_minutes': [15, 45],
          'channels': ['in_app'],
          'is_enabled': true,
        },
      ]);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_class')));
      await tester.pumpAndSettle();
      expect(find.text('Nhắc buổi học'), findsOneWidget);
      // Mốc 45 phút ngoài danh sách gợi ý vẫn hiện và giữ
      expect(
        find.byKey(const Key('teacher_reminder_option_45')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('teacher_reminder_option_1440')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('teacher_reminder_save')));
      await tester.pumpAndSettle();

      expect(api.puts.single['remind_before_minutes'], [15, 45, 1440]);
      expect(api.puts.single['is_enabled'], true);
      expect(
        _subtitle('class', 'Trước 15 phút, 45 phút, 1 ngày'),
        findsOneWidget,
      );
    });

    testWidgets('should disable save when all offsets are cleared', (
      tester,
    ) async {
      final api = _ServerApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_livestream')));
      await tester.pumpAndSettle();
      expect(find.text('Nhắc livestream'), findsOneWidget);

      await tester.tap(find.byKey(const Key('teacher_reminder_option_15')));
      await tester.pump();

      final save = tester.widget<FilledButton>(
        find.byKey(const Key('teacher_reminder_save')),
      );
      expect(save.onPressed, isNull);
      expect(api.puts, isEmpty);
    });

    testWidgets('should rollback and show toast when PUT fails', (
      tester,
    ) async {
      final api = _ServerApi(null, true);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_reminder_switch_class')));
      await tester.pumpAndSettle();

      expect(api.puts.single['is_enabled'], false);
      expect(_subtitle('class', 'Trước 15 phút'), findsOneWidget);
      expect(
        tester
            .widget<Switch>(
              find.byKey(const Key('teacher_reminder_switch_class')),
            )
            .value,
        isTrue,
      );
      expect(find.text('Không lưu được, đã trả về cài đặt cũ'), findsOneWidget);
    });

    testWidgets('should not open sheet when type is off', (tester) async {
      final api = _ServerApi([
        {
          'event_type': 'class',
          'remind_before_minutes': [15],
          'channels': ['in_app'],
          'is_enabled': false,
        },
      ]);
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('teacher_reminder_class')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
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
