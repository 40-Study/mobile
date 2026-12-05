import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_chat_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_assignments_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_participants_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_whiteboard_cubit.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_assignments_repository.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/features/student/presentation/schedule/widgets/live_now_section.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../features/student/bloc/live/student_live_fakes.dart';
import '../support/student_it_harness.dart';

void main() {
  group('LiveNowSection', () {
    late FakeBackend backend;
    late StudentLiveSessionsCubit cubit;
    setUp(() {
      backend = FakeBackend();
      cubit = StudentLiveSessionsCubit(
        StudentLiveRepositoryImpl(fakeDio(backend)),
      );
    });
    tearDown(() => cubit.close());
    void reply(int count) {
      backend.on('GET', '/api/livestream', (request) {
        final page = request.queryParameters['page'] as int;
        final start = (page - 1) * 20;
        final end = (start + 20).clamp(0, count);
        return (
          200,
          {
            ...ok([
              for (var i = start; i < end; i++)
                {'id': 'live-$i', 'title': 'Live $i', 'status': 'live'},
            ]),
            'page': page,
            'page_size': 20,
            'total': count,
          },
        );
      });
    }

    Future<void> mount(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: SingleChildScrollView(
              child: BlocProvider.value(
                value: cubit,
                child: const LiveNowList(),
              ),
            ),
          ),
          locale: locale,
          themeMode: mode,
        ),
      );
    }

    for (final count in [0, 1, 20, 21, 1001]) {
      testWidgets(
        'should render live HTTP count $count within safety page cap',
        (tester) async {
          reply(count);
          await mount(tester);
          await tester.runAsync(cubit.load);
          await tester.pumpAndSettle();
          final expected = count.clamp(0, 100);
          expect(cubit.state.sessions, hasLength(expected));
          expect(find.byType(StudentLiveJoinButton), findsNWidgets(expected));
          final pages = count == 0 ? 1 : (count / 20).ceil().clamp(1, 5);
          final calls = backend.callsTo('GET', '/api/livestream');
          expect(calls, hasLength(pages));
          expect(calls.map((r) => r.queryParameters), [
            for (var p = 1; p <= pages; p++)
              {'status': 'live', 'page': p, 'page_size': 20},
          ]);
          if (count > 0) expect(find.text('Live 0'), findsOneWidget);
          expectNoRenderErrors(tester);
        },
      );
    }
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets('should retry live list HTTP $status', (tester) async {
        backend.reply(
          'GET',
          '/api/livestream',
          status,
          err('T2', 'private-server-detail'),
        );
        await mount(tester);
        await tester.runAsync(cubit.load);
        await tester.pumpAndSettle();
        expect(cubit.state.status, StudentLiveSessionsStatus.failure);
        expect(find.textContaining('private-server-detail'), findsNothing);
        reply(1);
        await tester.tap(
          find.text(lookupAppLocalizations(const Locale('vi')).tryAgainButton),
        );
        // Chờ HTTP thật xong (tap không await load) rồi mới settle
        for (
          var i = 0;
          i < 1000 && cubit.state.status != StudentLiveSessionsStatus.success;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(find.text('Live 0'), findsOneWidget);
        expect(backend.callsTo('GET', '/api/livestream'), hasLength(2));
        expectNoRenderErrors(tester);
      });
    }
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          testWidgets('should fit live ${viewport.key} scale $scale '
              '${locale.languageCode} dark', (tester) async {
            setViewport(tester, viewport.value, textScale: scale);
            reply(1);
            await mount(tester, locale: locale, mode: ThemeMode.dark);
            await tester.runAsync(cubit.load);
            await tester.pumpAndSettle();
            expect(
              find.text(lookupAppLocalizations(locale).studentLiveJoinButton),
              findsOneWidget,
            );
            expect(backend.callsTo('GET', '/api/livestream'), hasLength(1));
            expectNoRenderErrors(tester);
          });
        }
      }
    }
  });
  group('StudentLiveRoomScreen', () {
    testWidgets(
      'should join with server display name and leave without exposing token',
      (tester) async {
        setViewport(tester, kStudentViewports['iphone-390']!);
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/livestream/s1',
            200,
            ok({'id': 's1', 'title': 'Toán T2', 'status': 'live'}),
          )
          ..reply(
            'GET',
            '/api/auth/me',
            200,
            ok({'full_name': '  Học sinh T2  '}),
          )
          ..reply(
            'POST',
            '/api/livestream/s1/join',
            200,
            ok({
              'token': 'synthetic-t2-token',
              'server_url': 'wss://live.example.test',
              'user_name': 'Học sinh T2',
            }),
          )
          ..reply('POST', '/api/livestream/s1/leave', 200, ok(null))
          ..reply('GET', '/api/assignments', 200, {
            'data': <Object?>[],
            'total': 0,
          })
          ..reply('GET', '/api/chat/s1/messages', 200, {
            'data': [
              {
                'id': 'm1',
                'user_id': 'host',
                'user_name': 'Cô Lan',
                'message': 'Chào cả lớp',
                'created_at': '2026-12-01T09:00:00Z',
              },
            ],
            'total': 1,
            'page': 1,
            'page_size': 50,
          })
          ..reply(
            'GET',
            '/api/whiteboard/s1/snapshot',
            200,
            ok({'elements': <Object>[], 'version': 0}),
          )
          ..reply('GET', '/api/livestream/s1/participants', 200, {
            'data': <Object>[],
          });
        final connector = FakeStudentLiveConnector();
        final cubit = StudentLiveRoomCubit(
          StudentLiveRepositoryImpl(fakeDio(backend)),
          connector,
        );
        final collab = StudentLiveCollabRepositoryImpl(fakeDio(backend));
        addTearDown(() async {
          if (!cubit.isClosed) await cubit.close();
        });
        await tester.pumpWidget(
          studentApp(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
                BlocProvider(
                  create: (_) => StudentLiveAssignmentsCubit(
                    StudentLiveAssignmentsRepositoryImpl(fakeDio(backend)),
                    connector,
                  ),
                ),
                BlocProvider(
                  create: (_) => StudentLiveChatCubit(collab, connector),
                ),
                BlocProvider(
                  create: (_) => StudentLiveWhiteboardCubit(collab, connector),
                ),
                BlocProvider(
                  create: (_) =>
                      StudentLiveParticipantsCubit(collab, connector),
                ),
              ],
              child: const StudentLiveRoomCoordinator(
                sessionId: 's1',
                child: StudentLiveRoomScreen(),
              ),
            ),
          ),
        );
        await tester.runAsync(() => cubit.start('s1'));
        // Vào phòng → coordinator tải lịch sử chat qua HTTP
        for (
          var i = 0;
          i < 200 && find.text('Chào cả lớp').evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          // Dio cần timer của fake zone
          await tester.pump(const Duration(milliseconds: 10));
        }
        await tester.pumpAndSettle();
        expect(find.text('Chào cả lớp'), findsOneWidget);
        expect(
          backend.callsTo('GET', '/api/whiteboard/s1/snapshot'),
          hasLength(1),
        );
        expect(
          backend.callsTo('GET', '/api/livestream/s1/participants'),
          hasLength(1),
        );
        expect(cubit.state.status, StudentLiveRoomStatus.connected);
        expect(find.text('Toán T2'), findsOneWidget);
        expect(find.textContaining('synthetic-t2-token'), findsNothing);
        expect(cubit.state.toString(), isNot(contains('synthetic-t2-token')));
        expect(connector.token, 'synthetic-t2-token');
        expect(connector.url, 'wss://live.example.test');
        // Server lấy tên từ hồ sơ, client không tự khai name
        final joinBody = backend
            .callsTo('POST', '/api/livestream/s1/join')
            .single
            .data;
        expect(joinBody is Map ? joinBody.containsKey('name') : false, isFalse);
        expect(backend.callsTo('GET', '/api/auth/me'), isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          await cubit.close();
          // Leave best-effort cần chờ adapter nhận request.
          for (
            var i = 0;
            i < 10 &&
                backend.callsTo('POST', '/api/livestream/s1/leave').isEmpty;
            i++
          ) {
            await Future<void>.delayed(Duration.zero);
          }
        });
        expect(
          backend.callsTo('POST', '/api/livestream/s1/leave'),
          hasLength(1),
        );
        expect(connector.disposed, isTrue);
        expectNoRenderErrors(tester);
      },
    );
  });

  group('StudentLiveCollabRepositoryImpl', () {
    late FakeBackend backend;
    late StudentLiveCollabRepositoryImpl repository;
    setUp(() {
      backend = FakeBackend();
      repository = StudentLiveCollabRepositoryImpl(fakeDio(backend));
    });

    test('should read chat history including null data page', () async {
      backend.reply('GET', '/api/chat/s1/messages', 200, {
        'data': null,
        'total': 0,
        'page': 1,
        'page_size': 50,
      });
      final empty = await repository.getChatMessages('s1');
      expect(empty.valueOrNull!.items, isEmpty);
      backend.reply('GET', '/api/chat/s1/messages', 200, {
        'data': [
          {
            'id': 'm1',
            'session_id': 's1',
            'user_id': 'u1',
            'user_name': 'Cô Lan',
            'message': 'Chào lớp',
            'is_pinned': true,
            'created_at': '2026-12-01T09:00:00Z',
          },
          {'id': 'broken'},
        ],
        'total': 51,
        'page': 1,
        'page_size': 50,
      });
      final page = (await repository.getChatMessages('s1')).valueOrNull!;
      expect(page.items.single.userName, 'Cô Lan');
      expect(page.items.single.isPinned, isTrue);
      expect(page.hasMore, isTrue);
      expect(
        backend.callsTo('GET', '/api/chat/s1/messages').last.queryParameters,
        {'page': 1, 'page_size': 50},
      );
    });

    test('should send chat without user id and parse saved message', () async {
      backend.reply('POST', '/api/chat/send', 201, {
        'message': 'Message sent',
        'data': {
          'id': 'm9',
          'session_id': 's1',
          'user_id': 'me',
          'message': 'Dạ',
          'is_pinned': false,
          'is_deleted': false,
          'created_at': '2026-12-01T09:00:00Z',
        },
      });
      final saved = await repository.sendChatMessage('s1', 'Dạ');
      expect(saved.valueOrNull!.id, 'm9');
      expect(backend.callsTo('POST', '/api/chat/send').single.data, {
        'session_id': 's1',
        'message': 'Dạ',
      });
    });

    test('should map forbidden chat send to member failure', () async {
      backend.reply('POST', '/api/chat/send', 403, {
        'message': 'NOT_SESSION_MEMBER',
        'error': 'private-detail',
      });
      final result = await repository.sendChatMessage('s1', 'x');
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'NOT_SESSION_MEMBER', statusCode: 403),
      );
    });

    test('should read whiteboard snapshot and roster roles', () async {
      backend
        ..reply('GET', '/api/whiteboard/s1/snapshot', 200, {
          'data': {
            'elements': [
              {'id': 'r', 'type': 'rectangle'},
            ],
            'app_state': <String, Object?>{},
            'version': 7,
            'files': {
              'f1': {
                'id': 'f1',
                'mimeType': 'image/png',
                'dataURL': 'https://cdn.example.test/diagram.png',
              },
            },
          },
        })
        ..reply('GET', '/api/livestream/s1/participants', 200, {
          'data': [
            {'user_id': 'u1', 'role': 'teacher', 'is_active': true},
            {'user_id': 'u2', 'role': 'student', 'is_kicked': true},
            {'role': 'student'},
          ],
          'total': 3,
        });
      final snapshot = (await repository.getWhiteboardSnapshot(
        's1',
      )).valueOrNull!;
      expect(snapshot.version, 7);
      expect(snapshot.files, {
        'f1': {
          'id': 'f1',
          'mimeType': 'image/png',
          'dataURL': 'https://cdn.example.test/diagram.png',
        },
      });
      expect(snapshot.elements, hasLength(1));
      final roster = (await repository.getRoster('s1')).valueOrNull!;
      expect(roster, const [
        StudentLiveRosterEntry(userId: 'u1', role: 'teacher', isActive: true),
        StudentLiveRosterEntry(userId: 'u2', role: 'student', isActive: false),
      ]);
    });

    test('should page through roster until total is reached', () async {
      backend.on('GET', '/api/livestream/s1/participants', (request) {
        final page = request.queryParameters['page'] as int;
        final count = page == 1 ? 100 : 30;
        return (
          200,
          {
            'data': [
              for (var i = 0; i < count; i++)
                {'user_id': 'u$page-$i', 'role': 'student'},
            ],
            'total': 130,
          },
        );
      });
      final roster = (await repository.getRoster('s1')).valueOrNull!;
      expect(roster, hasLength(130));
      expect(
        backend
            .callsTo('GET', '/api/livestream/s1/participants')
            .map((r) => r.queryParameters['page']),
        [1, 2],
      );
    });
  });
}
