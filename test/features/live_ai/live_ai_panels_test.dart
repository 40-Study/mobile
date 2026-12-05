import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/live_ai/bloc/live_ai_ask_cubit.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/presentation/live_ai_ask_panel.dart';
import 'package:study/features/live_ai/presentation/live_ai_host_panel.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../integration/student/support/student_it_harness.dart';
import '../student/bloc/live/student_live_fakes.dart';
import 'live_ai_fakes.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

const _following = LiveAiStatus(
  context: LiveAiContextInfo(
    segmentCount: 18,
    hasMaterials: true,
    lastEnd: 1450,
  ),
  summary: ['Vòng lặp lồng nhau', 'break và continue'],
);

void main() {
  group('LiveAiAskPanel', () {
    late FakeLiveAiRepository repo;
    late LiveAiAskCubit cubit;

    Future<void> pump(WidgetTester tester) async {
      cubit = LiveAiAskCubit(repo, sessionId: 'live-1');
      await tester.pumpWidget(
        _app(BlocProvider.value(value: cubit, child: const LiveAiAskPanel())),
      );
      await tester.pump();
    }

    tearDown(() => cubit.close());

    testWidgets('should show waiting line when there is no context', (
      tester,
    ) async {
      repo = FakeLiveAiRepository();
      await pump(tester);
      expect(repo.statusCalls, 1);
      expect(find.text(_vi.liveAiWaiting), findsOneWidget);
      expect(find.text(_vi.liveAiSummaryTitle), findsNothing);
      expect(find.text(_vi.liveAiSuggestion1), findsOneWidget);
    });

    testWidgets('should show context, summary and ask from a suggestion', (
      tester,
    ) async {
      repo = FakeLiveAiRepository(
        statusResult: const Result.success(_following),
      );
      await pump(tester);
      expect(
        find.text(
          '${_vi.liveAiFollowing(18, '24:10')} · ${_vi.liveAiWithMaterials}',
        ),
        findsOneWidget,
      );
      expect(find.text('Vòng lặp lồng nhau'), findsOneWidget);

      await tester.tap(find.text(_vi.liveAiSuggestion1));
      await tester.pump();
      expect(repo.asks.single['question'], _vi.liveAiSuggestion1);
      expect(find.text(_vi.liveAiReading), findsOneWidget);
      expect(find.byKey(const ValueKey('live-ai-stop')), findsOneWidget);

      repo.askController!
        ..add(const AiStreamChunk('Thầy nói ở [21:35] rằng break thoát'))
        ..add(const AiStreamDone());
      await tester.pumpAndSettle();
      // Mốc thời gian hiện dạng chip code, không còn ngoặc vuông
      expect(find.textContaining('21:35', findRichText: true), findsWidgets);
      expect(find.textContaining('[21:35]', findRichText: true), findsNothing);
      expect(find.byKey(const ValueKey('live-ai-send')), findsOneWidget);
      // Polling dừng khi panel bị bỏ
      await tester.pumpWidget(_app(const SizedBox()));
      final calls = repo.statusCalls;
      await tester.pump(const Duration(seconds: 31));
      expect(repo.statusCalls, calls);
    });

    testWidgets('should show rate limit error and retry button', (
      tester,
    ) async {
      repo = FakeLiveAiRepository()
        ..askFailure = const ServerFailure(
          statusCode: 429,
          code: 'AI_RATE_LIMITED',
        );
      await pump(tester);
      await tester.enterText(
        find.byKey(const ValueKey('live-ai-input')),
        'Thầy vừa nói gì?',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('live-ai-send')));
      await tester.pumpAndSettle();
      expect(find.text(_vi.studentAiRateLimitedNoTime), findsOneWidget);
      expect(find.byKey(const ValueKey('live-ai-retry')), findsOneWidget);
    });
  });

  group('LiveAiHostPanel', () {
    Future<void> pump(
      WidgetTester tester,
      FakeLiveAiRepository repo, {
      LiveAiFilePicker? pickFile,
    }) async {
      await tester.pumpWidget(
        _app(
          LiveAiHostPanel(
            sessionId: 'live-1',
            repository: repo,
            pickFile: pickFile,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show empty context and web-only note', (tester) async {
      final repo = FakeLiveAiRepository();
      await pump(tester, repo);
      expect(find.text(_vi.liveAiTranscriptNone), findsOneWidget);
      expect(find.text(_vi.liveAiMaterialsEmpty), findsOneWidget);
      expect(find.text(_vi.liveAiWebOnlyTitle), findsOneWidget);
    });

    testWidgets('should paste materials and send them to AI', (tester) async {
      final repo = FakeLiveAiRepository();
      await pump(tester, repo);
      await tester.tap(find.byKey(const ValueKey('live-ai-paste')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('live-ai-paste-field')),
        'Vòng lặp lồng: n×m lần',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('live-ai-paste-submit')));
      await tester.pumpAndSettle();
      expect(repo.saved, ['Vòng lặp lồng: n×m lần']);
      expect(find.text(_vi.liveAiPastedName), findsOneWidget);
      expect(find.text(_vi.liveAiSaved), findsOneWidget);
    });

    testWidgets('should block pasted text over 12000 characters', (
      tester,
    ) async {
      final repo = FakeLiveAiRepository();
      await pump(tester, repo);
      await tester.tap(find.byKey(const ValueKey('live-ai-paste')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('live-ai-paste-field')),
        'a' * (liveAiMaterialsMaxRunes + 1),
      );
      await tester.pump();
      expect(find.text(_vi.liveAiPasteTooLong), findsOneWidget);
      final submit = tester.widget<FilledButton>(
        find.byKey(const ValueKey('live-ai-paste-submit')),
      );
      expect(submit.onPressed, isNull);
    });

    testWidgets('should upload file, truncate to 12000 and save', (
      tester,
    ) async {
      final repo = FakeLiveAiRepository()
        ..documentResult = Result.success(
          LiveAiDocument(name: 'Chuong5.pdf', text: 'x' * 13000),
        );
      await pump(
        tester,
        repo,
        pickFile: () async =>
            PlatformFile(name: 'Chuong5.pdf', size: 4, bytes: _bytes),
      );
      await tester.tap(find.byKey(const ValueKey('live-ai-upload')));
      await tester.pumpAndSettle();
      expect(repo.documents, ['Chuong5.pdf']);
      expect(repo.saved.single.length, liveAiMaterialsMaxRunes);
      expect(find.textContaining(_vi.liveAiTruncated), findsOneWidget);
    });

    testWidgets('should show unreadable note for scanned PDF', (tester) async {
      final repo = FakeLiveAiRepository()
        ..documentResult = const Result.failure(
          ServerFailure(statusCode: 400, code: LiveAiErrorCodes.fileUnreadable),
        );
      await pump(
        tester,
        repo,
        pickFile: () async =>
            PlatformFile(name: 'scan.pdf', size: 4, bytes: _bytes),
      );
      await tester.tap(find.byKey(const ValueKey('live-ai-upload')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('live-ai-unreadable')), findsOneWidget);
      expect(find.text(_vi.liveAiFileUnreadable('scan.pdf')), findsOneWidget);
      expect(repo.saved, isEmpty);
    });

    testWidgets('should reject files over 3 MB without uploading', (
      tester,
    ) async {
      final repo = FakeLiveAiRepository();
      await pump(
        tester,
        repo,
        pickFile: () async =>
            PlatformFile(name: 'big.pdf', size: liveAiFileMaxBytes + 1),
      );
      await tester.tap(find.byKey(const ValueKey('live-ai-upload')));
      await tester.pumpAndSettle();
      expect(find.text(_vi.liveAiFileTooLarge), findsOneWidget);
      expect(repo.documents, isEmpty);
    });
  });

  group('room integration', () {
    testWidgets('student room should have an Ask AI tab', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final connector = FakeStudentLiveConnector();
      final ai = FakeLiveAiRepository(
        statusResult: const Result.success(_following),
      );
      await tester.pumpWidget(
        studentApp(
          StudentLiveRoomScope(
            sessionId: 's1',
            connectorFactory: () => connector,
            repository: FakeStudentLiveRepository(),
            collab: FakeStudentLiveCollabRepository(),
            child: StudentLiveRoomScreen(liveAiRepository: ai),
          ),
        ),
      );
      await tester.pump();
      connector.push(
        const StudentLiveRoomSnapshot(
          linkState: StudentLiveLinkState.connected,
          localIdentity: 'me',
          localName: 'Minh',
        ),
      );
      await tester.pumpAndSettle();
      expect(ai.statusCalls, 0);
      await tester.tap(find.text(_vi.liveAiTab));
      await tester.pumpAndSettle();
      expect(ai.statusCalls, 1);
      expect(find.text('Vòng lặp lồng nhau'), findsOneWidget);
    });

    Future<void> pumpTeacher(
      WidgetTester tester,
      Map<String, dynamic> joinData,
      FakeLiveAiRepository ai,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherLiveRoomScreen(
            api: _RoomApi(),
            sessionId: 'live',
            joinData: joinData,
            liveAi: ai,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('teacher host should see AI tab', (tester) async {
      final ai = FakeLiveAiRepository();
      await pumpTeacher(tester, const {'role': 'teacher', 'is_host': true}, ai);
      await tester.tap(find.text(_vi.liveAiHostTab));
      await tester.pumpAndSettle();
      expect(find.text(_vi.liveAiContextTitle), findsOneWidget);
      expect(ai.statusCalls, 1);
    });

    testWidgets('teacher who is not host should not see AI tab', (
      tester,
    ) async {
      final ai = FakeLiveAiRepository();
      await pumpTeacher(tester, const {
        'role': 'teacher',
        'is_host': false,
      }, ai);
      expect(find.text(_vi.liveAiHostTab), findsNothing);
    });
  });
}

final _bytes = Uint8List.fromList(const [37, 80, 68, 70]);

class _RoomApi extends TeacherApi {
  _RoomApi() : super(dio: Dio(BaseOptions(baseUrl: 'https://fixture.invalid')));

  @override
  Future<dynamic> post(String path, {dynamic data}) async => {
    'data': <String, dynamic>{},
  };

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/livestream/live') {
      return {
        'data': {'id': 'live', 'title': 'Buổi 10', 'status': 'live'},
      };
    }
    return {'data': <dynamic>[]};
  }
}
