import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_assignments_cubit.dart';
import 'package:study/features/student/data/live/student_live_assignments_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

import 'student_live_fakes.dart';

class _Repository implements StudentLiveAssignmentsRepository {
  final calls = <(String, int)>[];
  final pending = <Completer<ApiResult<StudentLiveAssignmentPage>>>[];
  @override
  Future<ApiResult<StudentLiveAssignmentPage>> list(String id, int page) {
    calls.add((id, page));
    final result = Completer<ApiResult<StudentLiveAssignmentPage>>();
    pending.add(result);
    return result.future;
  }

  void finish(int index, String id, {bool more = false}) {
    pending[index].complete(
      Result.success(
        StudentLiveAssignmentPage([
          StudentAssignment(id: id, title: id),
        ], hasMore: more),
      ),
    );
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late _Repository repository;
  late FakeStudentLiveConnector connector;
  late StudentLiveAssignmentsCubit cubit;
  setUp(() {
    repository = _Repository();
    connector = FakeStudentLiveConnector();
    cubit = StudentLiveAssignmentsCubit(repository, connector);
  });
  tearDown(() async {
    await cubit.close();
    await connector.dispose();
  });

  test(
    'discovers existing assignments then reloads on server publication',
    () async {
      final start = cubit.start('room');
      repository.finish(0, 'old');
      await start;
      connector.pushData('collaboration', {'type': 'assignment_published'});
      await _flush();
      expect(repository.calls, [('room', 1), ('room', 1)]);
      repository.finish(1, 'new');
      await _flush();
      expect(cubit.state.items.single.id, 'new');
    },
  );

  test('ignores participant events and malformed packets', () async {
    final start = cubit.start('room');
    repository.finish(0, 'old');
    await start;
    connector.pushData('collaboration', {
      'type': 'assignment_published',
    }, sender: 'student');
    connector.pushData('collaboration', '{');
    connector.pushData('whiteboard', {'type': 'assignment_published'});
    await _flush();
    expect(repository.calls.length, 1);
  });

  test('reloads after reconnect and ignores stale page response', () async {
    final start = cubit.start('room');
    repository.finish(0, 'old', more: true);
    await start;
    final page = cubit.loadMore();
    connector.push(
      const StudentLiveRoomSnapshot(linkState: StudentLiveLinkState.connected),
    );
    await _flush();
    repository.finish(2, 'fresh');
    await _flush();
    repository.finish(1, 'stale');
    await page;
    expect(cubit.state.items.map((item) => item.id), ['fresh']);
    connector.push(
      const StudentLiveRoomSnapshot(
        linkState: StudentLiveLinkState.reconnecting,
      ),
    );
    connector.push(
      const StudentLiveRoomSnapshot(linkState: StudentLiveLinkState.connected),
    );
    await _flush();
    expect(repository.calls.last, ('room', 1));
    expect(repository.calls.length, 4);
    repository.finish(3, 'reconnected');
    await _flush();
  });

  test('publication during request schedules a followup reload', () async {
    final start = cubit.start('room');
    connector.pushData('collaboration', {'type': 'assignment_published'});
    await _flush();
    repository.finish(0, 'before');
    await start;
    expect(repository.calls.length, 2);
    repository.finish(1, 'after');
    await _flush();
    expect(cubit.state.items.single.id, 'after');
  });

  test('closed room ignores late response', () async {
    final start = cubit.start('room');
    await cubit.close();
    repository.finish(0, 'late');
    await start;
    expect(cubit.state.items, isEmpty);
  });
}
