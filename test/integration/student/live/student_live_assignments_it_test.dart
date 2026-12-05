import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/live/student_live_assignments_cubit.dart';
import 'package:study/features/student/data/live/student_live_assignments_repository.dart';
import 'package:study/features/student/presentation/live/widgets/live_assignments_panel.dart';

import '../../../features/student/bloc/live/student_live_fakes.dart';
import '../support/student_it_harness.dart';

void main() {
  testWidgets('loads session assignments through HTTP and opens detail', (
    tester,
  ) async {
    final backend = FakeBackend();
    backend.on('GET', '/api/assignments', (request) {
      expect(request.queryParameters['session_id'], 'room');
      expect(request.queryParameters['page'], 1);
      return (
        200,
        {
          'data': [
            {'id': 'published', 'title': 'Live exercise', 'is_published': true},
            {'id': 'draft', 'title': 'Draft exercise', 'is_published': false},
          ],
          'total': 2,
        },
      );
    });
    final connector = FakeStudentLiveConnector();
    final cubit = StudentLiveAssignmentsCubit(
      StudentLiveAssignmentsRepositoryImpl(fakeDio(backend)),
      connector,
    );
    await tester.runAsync(() => cubit.start('room'));
    await tester.pumpWidget(
      studentApp(
        BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: StudentLiveAssignmentsPanel()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Live exercise'), findsOneWidget);
    expect(find.text('Draft exercise'), findsNothing);
    await tester.tap(find.text('Live exercise'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết bài tập'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(backend.callsTo('GET', '/api/assignments'), hasLength(2));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await cubit.close();
      await connector.dispose();
    });
  });

  test(
    'keeps HTTP authorization errors and invalid responses as failures',
    () async {
      final backend = FakeBackend();
      final repo = StudentLiveAssignmentsRepositoryImpl(fakeDio(backend));
      backend.reply('GET', '/api/assignments', 403, {'code': 'ERR_FORBIDDEN'});
      expect((await repo.list('room', 1)).isFailure, isTrue);
      backend.reply('GET', '/api/assignments', 200, {
        'unexpected': <Object?>[],
      });
      expect((await repo.list('room', 1)).isFailure, isTrue);
    },
  );
}
