import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());

  final calls = <(String, dynamic)>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => {
    'data': {
      'participants': [
        {
          'id': 'p',
          'user_id': 'student',
          'user_name': 'Học sinh',
          'role': 'student',
          'is_active': true,
        },
      ],
      'total': 1,
    },
  };

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    calls.add((path, data));
    return <String, dynamic>{};
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Api api, {
  bool canManage = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherLiveParticipantsScreen(
        sessionId: 'live',
        canManage: canManage,
        api: api,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final source in ['microphone', 'camera']) {
    testWidgets(
      'should turn off student $source without changing other media',
      (tester) async {
        final api = _Api();
        await _pump(tester, api);
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        final label = source == 'camera' ? 'Tắt camera' : 'Tắt micro';
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(api.calls, isEmpty);
        await tester.tap(find.widgetWithText(FilledButton, label));
        await tester.pumpAndSettle();
        expect(api.calls.single.$1, '/livestream/live/mute');
        expect(api.calls.single.$2, {
          'user_id': 'student',
          'action': 'mute',
          'source': source,
        });
      },
    );
  }

  testWidgets('should hide moderation without management rights', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, api, canManage: false);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(api.calls, isEmpty);
  });
}
