@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussions_api_client.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/discussions/discussion_detail_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_forum_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/discussions/lesson_qna_section.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../features/student/data/discussions/discussion_fixtures.dart';
import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

typedef _Screen = ({
  Widget widget,
  Future<void> Function() load,
  Failure? Function() failure,
});

_Screen _screen(String mode, DiscussionsRepository repo) {
  if (mode == 'detail') {
    final cubit = DiscussionDetailCubit(repo, 'hoi-ve-state');
    addTearDown(cubit.close);
    return (
      widget: BlocProvider.value(
        value: cubit,
        child: const DiscussionDetailScreen(),
      ),
      load: cubit.load,
      failure: () => cubit.state.failure,
    );
  }
  final cubit = DiscussionListCubit(
    repo,
    lessonId: mode == 'qna' ? lessonId : null,
  );
  addTearDown(cubit.close);
  return (
    widget: BlocProvider.value(
      value: cubit,
      child: mode == 'qna'
          ? const Scaffold(body: LessonQnaSection())
          : const DiscussionForumScreen(),
    ),
    load: cubit.load,
    failure: () => cubit.state.failure,
  );
}

String _path(String mode) => switch (mode) {
  'qna' => '/api/lessons/$lessonId/discussions',
  'detail' => '/api/discussions/hoi-ve-state',
  _ => '/api/discussions',
};

Object _payload(String mode, [int count = 1]) => mode == 'detail'
    ? detailJson(
        comments: [for (var i = 0; i < count; i++) commentJson(id: 'c$i')],
      )
    : pageJson([
        for (var i = 0; i < count; i++) postJson(id: 'p$i', slug: 's$i'),
      ], total: count);

void main() {
  for (final mode in ['forum', 'qna', 'detail']) {
    group('Discussions $mode HTTP integration', () {
      late FakeBackend backend;
      late Dio dio;
      late DiscussionsRepository repo;
      setUp(() {
        backend = FakeBackend();
        dio = fakeDio(backend);
        repo = DiscussionsRepositoryImpl(DiscussionsApiClient(dio));
      });
      tearDown(() => dio.close(force: true));

      for (final count in [0, 1, 20, 1001]) {
        testWidgets('should render $mode with $count items from HTTP', (
          tester,
        ) async {
          backend.reply('GET', _path(mode), 200, ok(_payload(mode, count)));
          final screen = _screen(mode, repo);
          await tester.pumpWidget(studentApp(screen.widget));
          await pumpUntilDone(tester, screen.load());
          await tester.pumpAndSettle();
          final calls = backend.callsTo('GET', _path(mode));
          expect(calls, hasLength(1));
          expect(
            calls.single.queryParameters,
            mode == 'detail'
                ? isEmpty
                : {'page': 1, mode == 'qna' ? 'limit' : 'page_size': 20},
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(Scaffold).first),
          )!;
          if (mode == 'detail' || count > 0) {
            expect(find.text('Hỏi về state'), findsWidgets);
          } else {
            expect(
              find.text(
                mode == 'qna'
                    ? l10n.studentDiscussionLessonEmpty
                    : l10n.studentDiscussionForumEmpty,
              ),
              findsOneWidget,
            );
          }
          expect(screen.failure(), isNull);
          expectNoRenderErrors(tester);
        });
      }
      for (final error in [
        '400',
        '401',
        '403',
        '404',
        '409',
        '422',
        '500',
        'offline',
        'timeout',
        'malformed',
      ]) {
        testWidgets('should map $mode $error and recover through retry UI', (
          tester,
        ) async {
          if (error == 'offline') {
            backend.failNetwork('GET', _path(mode));
          } else if (error == 'timeout') {
            backend.on(
              'GET',
              _path(mode),
              (r) => throw DioException(
                requestOptions: r,
                type: DioExceptionType.receiveTimeout,
              ),
            );
          } else if (error == 'malformed') {
            backend.reply('GET', _path(mode), 200, ok({'posts': true}));
          } else {
            backend.reply(
              'GET',
              _path(mode),
              int.parse(error),
              err('TEST_ERROR'),
            );
          }
          final screen = _screen(mode, repo);
          await tester.pumpWidget(
            studentApp(screen.widget, locale: const Locale('en')),
          );
          await pumpUntilDone(tester, screen.load());
          await tester.pumpAndSettle();
          final failure = screen.failure();
          if (error == '401') {
            expect(failure, isA<UnauthorizedFailure>());
          } else if (error == 'offline' || error == 'timeout') {
            expect(
              failure,
              isA<NetworkFailure>().having(
                (f) => f.kind,
                'kind',
                error == 'timeout'
                    ? NetworkFailureKind.timeout
                    : NetworkFailureKind.connection,
              ),
            );
          } else if (error == 'malformed') {
            expect(failure, isA<UnknownFailure>());
          } else {
            expect(
              failure,
              isA<ServerFailure>().having(
                (f) => f.statusCode,
                'status',
                int.parse(error),
              ),
            );
          }
          final l10n = AppLocalizations.of(
            tester.element(find.byType(Scaffold).first),
          )!;
          expect(
            find.text(
              discussionFailureText(l10n, failure!, lesson: mode == 'qna'),
            ),
            findsOneWidget,
          );
          expect(find.byType(DiscussionFailureView), findsOneWidget);
          backend.reply('GET', _path(mode), 200, ok(_payload(mode)));
          await tester.tap(
            find.descendant(
              of: find.byType(DiscussionFailureView),
              matching: find.byType(OutlinedButton),
            ),
          );
          await tester.pumpAndSettle();
          expect(backend.callsTo('GET', _path(mode)), hasLength(2));
          expect(find.text('Hỏi về state'), findsWidgets);
          expect(screen.failure(), isNull);
          expectNoRenderErrors(tester);
        });
      }
      for (final viewport in kStudentViewports.entries) {
        for (final scale in [1.0, 1.3, 2.0]) {
          for (final lang in ['vi', 'en']) {
            testWidgets(
              'should render $mode ${viewport.key} scale $scale $lang dark',
              (tester) async {
                setViewport(tester, viewport.value, textScale: scale);
                backend.reply('GET', _path(mode), 200, ok(_payload(mode)));
                final screen = _screen(mode, repo);
                await tester.pumpWidget(
                  studentApp(
                    screen.widget,
                    locale: Locale(lang),
                    themeMode: ThemeMode.dark,
                  ),
                );
                await pumpUntilDone(tester, screen.load());
                await tester.pumpAndSettle();
                expect(backend.callsTo('GET', _path(mode)), hasLength(1));
                expect(find.text('Hỏi về state'), findsWidgets);
                expectNoRenderErrors(tester);
              },
            );
          }
        }
      }
      testWidgets('should discard $mode response after leaving screen', (
        tester,
      ) async {
        final response = Completer<FakeResponse>();
        backend.on('GET', _path(mode), (_) => response.future);
        final screen = _screen(mode, repo);
        await tester.pumpWidget(studentApp(screen.widget));
        final load = screen.load();
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pumpWidget(studentApp(const Scaffold(body: Text('left'))));
        // Cubit close được kiểm riêng ở UT; UI không nhận callback sau dispose.
        response.complete((200, ok(_payload(mode))));
        await pumpUntilDone(tester, load);
        await tester.pumpAndSettle();
        expect(backend.callsTo('GET', _path(mode)), hasLength(1));
        expect(find.text('left'), findsOneWidget);
        expectNoRenderErrors(tester);
      });
    });
  }

  group('DiscussionForumScreen pagination and mutations', () {
    testWidgets(
      'should keep visible posts after failed refresh and retry next page',
      (tester) async {
        final backend = FakeBackend();
        final dio = fakeDio(backend);
        addTearDown(() => dio.close(force: true));
        backend.on(
          'GET',
          '/api/discussions',
          (r) => (
            200,
            ok(
              pageJson([
                postJson(
                  id: r.queryParameters['page'] == 2 ? 'p2' : 'p1',
                  title: r.queryParameters['page'] == 2
                      ? 'Trang hai'
                      : 'Trang một',
                ),
              ], total: 2),
            ),
          ),
        );
        final cubit = DiscussionListCubit(
          DiscussionsRepositoryImpl(DiscussionsApiClient(dio)),
        );
        addTearDown(cubit.close);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const DiscussionForumScreen(),
            ),
          ),
        );
        await pumpUntilDone(tester, cubit.load());
        await tester.pumpAndSettle();
        backend.reply('GET', '/api/discussions', 500, err('SERVER_ERROR'));
        final refresh = tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show();
        await tester.pumpAndSettle();
        await pumpUntilDone(tester, refresh);
        expect(find.text('Trang một'), findsOneWidget);
        expect(cubit.state.failure, isA<ServerFailure>());
        backend.on(
          'GET',
          '/api/discussions',
          (r) => (
            200,
            ok(pageJson([postJson(id: 'p2', title: 'Trang hai')], total: 2)),
          ),
        );
        await pumpUntilDone(tester, cubit.refresh());
        await pumpUntilDone(tester, cubit.loadMore());
        await tester.pumpAndSettle();
        expect(
          backend.callsTo('GET', '/api/discussions').last.queryParameters,
          {'page': 2, 'page_size': 20},
        );
        expect(find.text('Trang hai'), findsOneWidget);
        expectNoRenderErrors(tester);
      },
    );

    testWidgets(
      'should create lesson question with trimmed body and reload visible list',
      (tester) async {
        final backend = FakeBackend();
        final dio = fakeDio(backend);
        addTearDown(() => dio.close(force: true));
        var created = false;
        backend
          ..on(
            'GET',
            '/api/lessons/$lessonId/discussions',
            (_) => (
              200,
              ok(
                pageJson(
                  created ? [postJson(title: 'Câu hỏi mới')] : [],
                  total: created ? 1 : 0,
                ),
              ),
            ),
          )
          ..on('POST', '/api/discussions', (_) {
            created = true;
            return (201, ok(postJson(title: 'Câu hỏi mới')));
          });
        final cubit = DiscussionListCubit(
          DiscussionsRepositoryImpl(DiscussionsApiClient(dio)),
          lessonId: lessonId,
        );
        addTearDown(cubit.close);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const Scaffold(body: LessonQnaSection()),
            ),
          ),
        );
        await pumpUntilDone(tester, cubit.load());
        await tester.pumpAndSettle();
        await pumpUntilDone(
          tester,
          cubit.createPost(
            title: ' Câu hỏi mới ',
            content: ' Nội dung 😀 ',
            category: 'design',
          ),
        );
        await tester.pumpAndSettle();
        expect(backend.callsTo('POST', '/api/discussions').single.data, {
          'title': 'Câu hỏi mới',
          'content': 'Nội dung 😀',
          'category': 'qna',
          'lesson_id': lessonId,
        });
        expect(
          backend.callsTo('GET', '/api/lessons/$lessonId/discussions'),
          hasLength(2),
        );
        expect(find.text('Câu hỏi mới'), findsOneWidget);
      },
    );
  });
}
