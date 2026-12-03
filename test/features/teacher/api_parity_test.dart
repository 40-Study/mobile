import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_discussions_screen.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_wallet_history.dart';

// Ghi lại request để so với query backend thật đọc
class _RecordingApi extends TeacherApi {
  _RecordingApi(this.response) : super(dio: Dio());
  final Map<String, dynamic> response;
  final calls = <(String, Map<String, dynamic>)>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls.add((path, {...?query}));
    return response;
  }
}

void main() {
  group('TeacherWalletHistory', () {
    testWidgets('refund tab should send type=refund like backend filter', (
      tester,
    ) async {
      final api = _RecordingApi({
        'data': {'transactions': <dynamic>[], 'total': 0},
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherWalletHistory(api: api, withdrawals: false),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hoàn tiền'));
      await tester.pumpAndSettle();
      final last = api.calls.last;
      expect(last.$1, '/wallet/teacher/transactions');
      expect(last.$2['type'], 'refund');
    });
  });

  group('TeacherWalletHistory l10n', () {
    testWidgets('filter labels should follow en and keep income value', (
      tester,
    ) async {
      final api = _RecordingApi({
        'data': {'transactions': <dynamic>[], 'total': 0},
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherWalletHistory(api: api, withdrawals: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Tất cả'), findsNothing);
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(api.calls.last.$2['type'], 'income');
    });
  });

  group('TeacherDiscussionsScreen', () {
    testWidgets('lesson discussions should page with limit', (tester) async {
      final api = _RecordingApi({
        'data': {'posts': <dynamic>[], 'total': 0},
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: TeacherDiscussionsScreen(api: api, lessonId: 'lesson-1'),
        ),
      );
      await tester.pumpAndSettle();
      final first = api.calls.first;
      expect(first.$1, '/lessons/lesson-1/discussions');
      // Mặc định lọc "chưa trả lời" → tải mọi trang với page size tối đa
      expect(first.$2['limit'], 50);
      expect(first.$2.containsKey('page_size'), isFalse);
    });

    testWidgets('general discussions should page with page_size', (
      tester,
    ) async {
      final api = _RecordingApi({
        'data': {'posts': <dynamic>[], 'total': 0},
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherDiscussionsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      final first = api.calls.first;
      expect(first.$1, '/discussions');
      expect(first.$2['page_size'], 50);
    });
  });
}
