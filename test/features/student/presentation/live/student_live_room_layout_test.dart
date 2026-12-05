import 'package:flutter/material.dart';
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

const _room = StudentLiveRoomSnapshot(
  linkState: StudentLiveLinkState.connected,
  localIdentity: 'me',
  localName: 'Minh',
  remoteCount: 1,
  peers: [StudentLivePeer(identity: 'host', name: 'Cô Lan')],
);

class _Env {
  _Env() {
    repository = FakeStudentLiveRepository();
    connector = FakeStudentLiveConnector();
    collab = FakeStudentLiveCollabRepository()
      ..chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [
            StudentLiveChatMessage(
              id: 'p1',
              message: 'Nhớ mang compa',
              userId: 'host',
              userName: 'Cô Lan',
              isPinned: true,
              createdAt: DateTime(2026, 12, 1, 9),
            ),
            StudentLiveChatMessage(
              id: 'm1',
              message: 'Chào cả lớp',
              userId: 'host',
              userName: 'Cô Lan',
              createdAt: DateTime(2026, 12, 1, 9, 1),
            ),
          ],
          total: 2,
          page: 1,
          pageSize: 50,
        ),
      )
      ..snapshot = const Result.success(
        StudentLiveWhiteboardSnapshot(
          elements: [
            {'id': 'r', 'type': 'rectangle', 'width': 100, 'height': 50},
          ],
          version: 1,
        ),
      )
      ..roster = const Result.success([
        StudentLiveRosterEntry(userId: 'host', role: 'teacher', isActive: true),
        StudentLiveRosterEntry(userId: 'me', role: 'student', isActive: true),
      ]);
  }

  late final FakeStudentLiveRepository repository;
  late final FakeStudentLiveConnector connector;
  late final FakeStudentLiveCollabRepository collab;

  Future<void> mount(
    WidgetTester tester, {
    Locale locale = const Locale('vi'),
    ThemeMode mode = ThemeMode.light,
  }) async {
    await tester.pumpWidget(
      studentApp(
        StudentLiveRoomScope(
          sessionId: 's1',
          connectorFactory: () => connector,
          repository: repository,
          collab: collab,
          child: const StudentLiveRoomScreen(),
        ),
        locale: locale,
        themeMode: mode,
      ),
    );
    await tester.pump();
    connector.push(_room);
    await tester.pumpAndSettle();
  }
}

const _portrait = {'small-320': Size(320, 568), 'iphone-390': Size(390, 844)};
const _landscape = {'small-568': Size(568, 320), 'iphone-844': Size(844, 390)};

void main() {
  group('StudentLiveRoomScreen layout', () {
    for (final entry in _portrait.entries) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should show video and tabs in portrait ${entry.key} '
            'scale $scale', (tester) async {
          setViewport(tester, entry.value, textScale: scale);
          final env = _Env();
          await env.mount(tester, mode: ThemeMode.dark);
          final l10n = lookupAppLocalizations(const Locale('vi'));
          expect(find.byType(TabBar), findsOneWidget);
          expect(find.text('Chào cả lớp'), findsOneWidget);
          // Tin ghim hiện ở dải trên cùng ngoài list
          expect(
            find.descendant(
              of: find.byType(Material),
              matching: find.text('Nhớ mang compa'),
            ),
            findsWidgets,
          );
          expectNoRenderErrors(tester);

          await tester.ensureVisible(find.text(l10n.studentLiveTabWhiteboard));
          await tester.tap(find.text(l10n.studentLiveTabWhiteboard));
          await tester.pumpAndSettle();
          expect(find.byType(WhiteboardView), findsOneWidget);
          expectNoRenderErrors(tester);

          await tester.ensureVisible(
            find.text(l10n.studentLiveTabParticipants),
          );
          await tester.tap(find.text(l10n.studentLiveTabParticipants));
          await tester.pumpAndSettle();
          expect(
            find.text(l10n.studentLiveParticipantYou('Minh')),
            findsOneWidget,
          );
          expect(find.text(l10n.studentLiveRoleTeacher), findsOneWidget);
          expect(
            find.text(l10n.studentLiveParticipantsTitle(2)),
            findsOneWidget,
          );
          expectNoRenderErrors(tester);
        });
      }
    }

    for (final entry in _landscape.entries) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should show fullscreen video and chat panel in landscape '
            '${entry.key} scale $scale', (tester) async {
          setViewport(tester, entry.value, textScale: scale);
          final env = _Env();
          await env.mount(tester, locale: const Locale('en'));
          final l10n = lookupAppLocalizations(const Locale('en'));
          expect(find.byType(TabBar), findsNothing);
          expect(find.text('Chào cả lớp'), findsNothing);
          await tester.tap(find.byTooltip(l10n.studentLiveOpenChat));
          await tester.pumpAndSettle();
          expect(find.text('Chào cả lớp'), findsOneWidget);
          expectNoRenderErrors(tester);
          await tester.tap(find.byTooltip(l10n.studentLiveCloseChat));
          await tester.pumpAndSettle();
          expect(find.text('Chào cả lớp'), findsNothing);
          expectNoRenderErrors(tester);
        });
      }
    }

    testWidgets('should hide landscape controls after 3 seconds', (
      tester,
    ) async {
      setViewport(tester, const Size(844, 390));
      final env = _Env();
      await env.mount(tester);
      final l10n = lookupAppLocalizations(const Locale('vi'));
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byTooltip(l10n.studentLiveOpenChat),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(opacity(), 1);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(opacity(), 0);
      // Chạm video để hiện lại
      await tester.tapAt(const Offset(300, 200));
      // Chạm đơn chờ hết khung chạm đúp (zoom) mới nhận
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(opacity(), 1);
    });

    testWidgets('should keep connection and chat draft when rotating', (
      tester,
    ) async {
      setViewport(tester, const Size(390, 844));
      final env = _Env();
      await env.mount(tester);
      final l10n = lookupAppLocalizations(const Locale('vi'));
      await tester.enterText(find.byType(TextField), 'Em hỏi');
      setViewport(tester, const Size(844, 390));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.studentLiveOpenChat));
      await tester.pumpAndSettle();
      expect(find.text('Em hỏi'), findsOneWidget);
      setViewport(tester, const Size(390, 844));
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsOneWidget);
      expect(env.connector.connectCalls, 1);
      expect(env.repository.joinCalls, 1);
      expect(env.collab.chatCalls, [1]);
      expect(env.collab.snapshotCalls, 1);
      expectNoRenderErrors(tester);
    });

    testWidgets('should send chat message and clear input', (tester) async {
      setViewport(tester, const Size(390, 844));
      final env = _Env();
      await env.mount(tester);
      final l10n = lookupAppLocalizations(const Locale('vi'));
      await tester.enterText(find.byType(TextField), 'Dạ em hiểu');
      await tester.tap(find.byTooltip(l10n.studentLiveChatSend));
      await tester.pumpAndSettle();
      expect(env.collab.sent, ['Dạ em hiểu']);
      expect(find.text('Dạ em hiểu'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
    });
  });
}
