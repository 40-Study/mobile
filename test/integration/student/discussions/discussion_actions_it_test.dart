@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/data/discussions/discussions_api_client.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/discussions/discussion_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../features/student/data/discussions/discussion_fixtures.dart';
import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

void main() {
  group('DiscussionDetailScreen', () {
    testWidgets(
      'should synchronize upvote remove vote and comment through HTTP',
      (tester) async {
        final backend = FakeBackend();
        final dio = fakeDio(backend);
        addTearDown(() => dio.close(force: true));
        var voted = false;
        var commented = false;
        backend
          ..on(
            'GET',
            '/api/discussions/hoi-ve-state',
            (_) => (
              200,
              ok(
                detailJson(
                  upvotes: voted ? 9 : 8,
                  userVote: voted ? 'upvote' : null,
                  comments: commented
                      ? [commentJson(content: 'Nội dung mới 😀')]
                      : [],
                ),
              ),
            ),
          )
          ..on('POST', '/api/discussions/$postId/vote', (_) {
            voted = true;
            return (200, ok(null));
          })
          ..on('DELETE', '/api/discussions/$postId/vote', (_) {
            voted = false;
            return (200, ok(null));
          })
          ..on('POST', '/api/discussions/hoi-ve-state/comments', (_) {
            commented = true;
            return (201, ok(commentJson(content: 'Nội dung mới 😀')));
          });
        final cubit = DiscussionDetailCubit(
          DiscussionsRepositoryImpl(DiscussionsApiClient(dio)),
          'hoi-ve-state',
        );
        addTearDown(cubit.close);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const DiscussionDetailScreen(),
            ),
          ),
        );
        await pumpUntilDone(tester, cubit.load());
        await tester.pumpAndSettle();
        final vote = find.byKey(const Key('discussion-upvote-$postId'));
        await tester.tap(vote);
        await tester.pumpAndSettle();
        expect(
          backend.callsTo('POST', '/api/discussions/$postId/vote').single.data,
          {'vote_type': 'upvote'},
        );
        expect(
          find.descendant(of: vote, matching: find.text('9')),
          findsOneWidget,
        );
        await tester.tap(vote);
        await tester.pumpAndSettle();
        expect(
          backend.callsTo('DELETE', '/api/discussions/$postId/vote'),
          hasLength(1),
        );
        expect(
          find.descendant(of: vote, matching: find.text('8')),
          findsOneWidget,
        );
        await tester.enterText(find.byType(TextField), ' Nội dung mới 😀 ');
        // Nút gửi bật lại sau khi rebuild theo text mới
        await tester.pump();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold)),
        )!;
        await tester.tap(find.byTooltip(l10n.studentDiscussionCommentSend));
        await tester.pumpAndSettle();
        expect(
          backend
              .callsTo('POST', '/api/discussions/hoi-ve-state/comments')
              .single
              .data,
          {'content': 'Nội dung mới 😀'},
        );
        expect(
          backend.callsTo('GET', '/api/discussions/hoi-ve-state'),
          hasLength(4),
        );
        expect(find.text('Nội dung mới 😀'), findsOneWidget);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
        expectNoRenderErrors(tester);
      },
    );
  });
}
