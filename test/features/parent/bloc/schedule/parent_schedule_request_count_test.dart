import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';

import '../../support/fake_parent_api.dart';

void main() {
  group('ParentScheduleBloc request dedupe', () {
    late FakeParentAdapter adapter;
    late ParentScheduleBloc bloc;

    int calls(String suffix) =>
        adapter.requests.where((r) => r.path.endsWith(suffix)).length;

    setUp(() {
      adapter = FakeParentAdapter((o) {
        if (o.path == '/api/me/children') {
          return ok([
            {'id': 'c1', 'username': 'an', 'full_name': 'An'},
            {'id': 'c2', 'username': 'binh', 'full_name': 'Bình'},
          ]);
        }
        return ok({'upcoming_sessions': const <Object>[]});
      });
      bloc = ParentScheduleBloc(
        ParentScheduleRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: false,
        ),
      );
    });

    tearDown(() => bloc.close());

    test(
      'Started should call /me/children once and /schedule once per child',
      () async {
        bloc.add(const ParentScheduleStarted());
        await bloc.stream.firstWhere((s) => s.isSuccess);

        expect(calls('/api/me/children'), 1);
        expect(calls('/c1/schedule'), 1);
        expect(calls('/c2/schedule'), 1);
      },
    );

    test('each new load should fetch fresh data exactly once', () async {
      bloc.add(const ParentScheduleStarted());
      await bloc.stream.firstWhere((s) => s.isSuccess);
      adapter.requests.clear();

      bloc.add(
        ParentScheduleDateSelected(DateTime.now().add(const Duration(days: 1))),
      );
      await bloc.stream.firstWhere((s) => s.isSuccess);

      expect(calls('/api/me/children'), 1);
      expect(calls('/c1/schedule'), 1);
      expect(calls('/c2/schedule'), 1);
    });

    test(
      'should retry API after a failed load instead of caching error',
      () async {
        var fail = true;
        adapter = FakeParentAdapter((o) {
          if (o.path == '/api/me/children') {
            if (fail) return error(500, 'ERR');
            return ok([
              {'id': 'c1', 'username': 'an', 'full_name': 'An'},
            ]);
          }
          return ok({'upcoming_sessions': const <Object>[]});
        });
        final repo = ParentScheduleRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: false,
        );

        await expectLater(repo.getChildren(), throwsA(anything));
        fail = false;
        expect(await repo.getChildren(), hasLength(1));
      },
    );
  });
}
