import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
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
      'should join via HTTP display name and leave without exposing token',
      (tester) async {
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
            }),
          )
          ..reply('POST', '/api/livestream/s1/leave', 200, ok(null));
        final connector = FakeStudentLiveConnector();
        final cubit = StudentLiveRoomCubit(
          StudentLiveRepositoryImpl(fakeDio(backend)),
          connector,
        );
        addTearDown(() async {
          if (!cubit.isClosed) await cubit.close();
        });
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const StudentLiveRoomScreen(),
            ),
          ),
        );
        await tester.runAsync(() => cubit.start('s1'));
        await tester.pumpAndSettle();
        expect(cubit.state.status, StudentLiveRoomStatus.connected);
        expect(find.text('Toán T2'), findsOneWidget);
        expect(find.textContaining('synthetic-t2-token'), findsNothing);
        expect(cubit.state.toString(), isNot(contains('synthetic-t2-token')));
        expect(connector.token, 'synthetic-t2-token');
        expect(connector.url, 'wss://live.example.test');
        expect(backend.callsTo('POST', '/api/livestream/s1/join').single.data, {
          'name': 'Học sinh T2',
        });
        expect(backend.callsTo('GET', '/api/auth/me'), hasLength(1));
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
}
