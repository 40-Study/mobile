import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/whiteboard/whiteboard_view.dart';

import '../../../../integration/student/support/student_it_harness.dart';
import '../../bloc/live/student_live_fakes.dart';

const _landscape = [
  'DeviceOrientation.landscapeLeft',
  'DeviceOrientation.landscapeRight',
];
const _all = [
  'DeviceOrientation.portraitUp',
  'DeviceOrientation.landscapeLeft',
  'DeviceOrientation.landscapeRight',
];
const _portrait = ['DeviceOrientation.portraitUp'];
const _restored = 'manual';
const _immersive = 'SystemUiMode.immersiveSticky';

StudentLiveRoomSnapshot _room({
  String videoId = 'v1',
  bool canPublish = false,
  StudentLiveLinkState link = StudentLiveLinkState.connected,
  StudentLiveDisconnectCause? cause,
}) => StudentLiveRoomSnapshot(
  linkState: link,
  cause: cause,
  canPublishMicrophone: canPublish,
  canPublishCamera: canPublish,
  localIdentity: 'me',
  localName: 'Minh',
  videos: [
    StudentLiveVideo(
      id: videoId,
      participantName: 'Cô Lan',
      isScreenShare: false,
      track: 'track',
    ),
  ],
);

void main() {
  group('StudentLiveRoomScreen fullscreen', () {
    late List<List<String>> orientations;
    late List<String> uiModes;
    late FakeStudentLiveConnector connector;
    late FakeStudentLiveCollabRepository collab;
    final nav = GlobalKey<NavigatorState>();

    setUp(() {
      orientations = [];
      uiModes = [];
      connector = FakeStudentLiveConnector();
      collab = FakeStudentLiveCollabRepository()
        ..snapshot = const Result.success(
          StudentLiveWhiteboardSnapshot(
            elements: [
              {'id': 'r', 'type': 'rectangle', 'width': 80, 'height': 40},
            ],
            version: 1,
          ),
        );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'SystemChrome.setPreferredOrientations') {
              orientations.add((call.arguments as List).cast<String>());
            }
            if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
              uiModes.add(call.arguments as String);
            }
            // Khôi phục mặc định app: manual + đủ thanh hệ thống
            if (call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
              uiModes.add(_restored);
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    Future<void> mount(WidgetTester tester, {Size? size}) async {
      setViewport(tester, size ?? const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Text('home'),
        ),
      );
      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => StudentLiveRoomScope(
            sessionId: 's1',
            connectorFactory: () => connector,
            repository: FakeStudentLiveRepository(),
            collab: collab,
            child: const StudentLiveRoomScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      connector.push(_room());
      await tester.pumpAndSettle();
    }

    final l10n = lookupAppLocalizations(const Locale('vi'));

    testWidgets('should force landscape immersive and exit on system back', (
      tester,
    ) async {
      await mount(tester);
      expect(orientations.last, _all);
      await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
      await tester.pumpAndSettle();
      expect(orientations.last, _landscape);
      expect(uiModes.last, 'SystemUiMode.immersiveSticky');
      expect(find.byType(TabBar), findsNothing);
      expect(find.byTooltip(l10n.studentLiveExitFullscreen), findsOneWidget);

      // Back hệ thống → thoát toàn màn, vẫn ở phòng
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(orientations.last, _all);
      expect(uiModes.last, _restored);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(connector.connectCalls, 1);
    });

    testWidgets('should restore portrait and system UI when leaving '
        'from fullscreen', (tester) async {
      await mount(tester);
      await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.studentLiveLeaveButton));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(orientations.last, _portrait);
      expect(uiModes.last, _restored);
    });

    testWidgets('should zoom video on double tap and reset on track change', (
      tester,
    ) async {
      await mount(tester);
      double scale() => tester
          .widget<InteractiveViewer>(
            find.descendant(
              of: find.byType(StudentLiveRoomScreen),
              matching: find.byType(InteractiveViewer),
            ),
          )
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      final video = find.text('Cô Lan');
      Future<void> doubleTap() async {
        await tester.tap(video, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(video, warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      expect(scale(), 1);
      await doubleTap();
      expect(scale(), closeTo(2, 0.001));
      await doubleTap();
      expect(scale(), 1);
      await doubleTap();
      connector.push(_room(videoId: 'screen'));
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('should open whiteboard fullscreen and close it', (
      tester,
    ) async {
      await mount(tester);
      await tester.tap(find.text(l10n.studentLiveTabWhiteboard));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.studentLiveWhiteboardFullscreen));
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsNothing);
      expect(find.byType(WhiteboardView), findsOneWidget);
      expect(orientations.last, _landscape);
      expect(uiModes.last, 'SystemUiMode.immersiveSticky');
      await tester.tap(find.byTooltip(l10n.studentLiveCloseWhiteboard));
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsOneWidget);
      expect(uiModes.last, _restored);
    });

    for (final size in const [
      Size(568, 320),
      Size(844, 390),
      Size(1024, 768),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should lay out fullscreen ${size.width}x${size.height} '
            'scale $scale with chat panel', (tester) async {
          await mount(tester, size: size);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
          await tester.pumpAndSettle();
          expectNoRenderErrors(tester);
          await tester.tap(find.byTooltip(l10n.studentLiveOpenChat));
          await tester.pumpAndSettle();
          expect(find.byTooltip(l10n.studentLiveCloseChat), findsOneWidget);
          expectNoRenderErrors(tester);
        });
      }
    }

    for (final entry in {
      'ended': StudentLiveDisconnectCause.roomEnded,
      'kicked': StudentLiveDisconnectCause.removed,
      'network': StudentLiveDisconnectCause.network,
    }.entries) {
      testWidgets('should leave fullscreen when room ${entry.key}', (
        tester,
      ) async {
        await mount(tester);
        await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
        await tester.pumpAndSettle();
        expect(uiModes.last, _immersive);
        connector.push(
          _room(link: StudentLiveLinkState.disconnected, cause: entry.value),
        );
        await tester.pumpAndSettle();
        expect(uiModes.last, _restored);
        expect(orientations.last, isNot(_landscape));
        if (entry.value == StudentLiveDisconnectCause.removed) {
          await tester.tap(find.text(l10n.studentLiveKickedConfirm));
          await tester.pumpAndSettle();
          expect(find.text('home'), findsOneWidget);
          expect(orientations.last, _portrait);
        }
      });
    }

    testWidgets('should restore immersive after covering screen pops', (
      tester,
    ) async {
      await mount(tester);
      await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
      await tester.pumpAndSettle();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('other')),
      );
      await tester.pumpAndSettle();
      expect(orientations.last, _portrait);
      expect(uiModes.last, _restored);
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(orientations.last, _landscape);
      expect(uiModes.last, _immersive);
    });

    testWidgets('should reapply immersive when app resumes', (tester) async {
      await mount(tester);
      await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
      await tester.pumpAndSettle();
      uiModes.clear();
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(uiModes, [_immersive]);
    });

    testWidgets('should close whiteboard fullscreen on system back', (
      tester,
    ) async {
      await mount(tester);
      await tester.tap(find.text(l10n.studentLiveTabWhiteboard));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.studentLiveWhiteboardFullscreen));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(uiModes.last, _restored);
    });

    testWidgets('should fit fullscreen with cutout, mic/camera and chat', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(left: 44, right: 44);
      addTearDown(tester.view.resetPadding);
      await mount(tester, size: const Size(568, 320));
      connector.push(_room(canPublish: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.studentLiveFullscreen));
      await tester.pumpAndSettle();
      expect(find.byTooltip(l10n.studentLiveMicTurnOn), findsOneWidget);
      expect(find.byTooltip(l10n.studentLiveCameraTurnOn), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.studentLiveOpenChat));
      await tester.pumpAndSettle();
      expect(find.byTooltip(l10n.studentLiveCloseChat), findsOneWidget);
      expectNoRenderErrors(tester);
    });
  });
}
