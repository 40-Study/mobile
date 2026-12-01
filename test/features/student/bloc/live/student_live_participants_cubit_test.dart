import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_participants_cubit.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

import 'student_live_fakes.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

const _room = StudentLiveRoomSnapshot(
  linkState: StudentLiveLinkState.connected,
  localIdentity: 'me',
  localName: 'Minh',
  peers: [
    StudentLivePeer(identity: 'u2', name: 'bình'),
    StudentLivePeer(identity: 'host', name: 'Cô Lan'),
    StudentLivePeer(identity: 'u3', name: 'An'),
  ],
);

void main() {
  group('StudentLiveParticipantsCubit', () {
    late FakeStudentLiveCollabRepository repository;
    late FakeStudentLiveConnector connector;
    late StudentLiveParticipantsCubit cubit;

    setUp(() {
      repository = FakeStudentLiveCollabRepository()
        ..roster = const Result.success([
          StudentLiveRosterEntry(
            userId: 'u3',
            role: 'assistant',
            isActive: true,
          ),
          StudentLiveRosterEntry(userId: 'u2', role: 'student', isActive: true),
          StudentLiveRosterEntry(userId: 'me', role: 'student', isActive: true),
        ]);
      connector = FakeStudentLiveConnector();
      cubit = StudentLiveParticipantsCubit(
        repository,
        connector,
        rosterCooldown: const Duration(milliseconds: 10),
      );
    });

    tearDown(() async {
      await cubit.close();
      await connector.dispose();
    });

    test('should list me first then teacher, assistant and names', () async {
      connector.push(_room);
      await _flush();
      cubit.setHost('host');
      await cubit.start('s1');
      final people = cubit.state.participants;
      expect(people.map((p) => p.name), ['Minh', 'Cô Lan', 'An', 'bình']);
      expect(people.first.isMe, isTrue);
      expect(people[1].role, StudentLiveParticipantRole.teacher);
      expect(people[2].role, StudentLiveParticipantRole.assistant);
      expect(cubit.state.count, 4);
    });

    test('should prefer roster user_name over LiveKit name', () async {
      repository.roster = const Result.success([
        StudentLiveRosterEntry(
          userId: 'u2',
          role: 'student',
          isActive: true,
          userName: 'Bình Trần',
        ),
        StudentLiveRosterEntry(userId: 'u3', role: 'student', isActive: true),
      ]);
      connector.push(
        const StudentLiveRoomSnapshot(
          linkState: StudentLiveLinkState.connected,
          localIdentity: 'me',
          localName: 'Minh',
          peers: [
            StudentLivePeer(identity: 'u2', name: ''),
            StudentLivePeer(identity: 'u3', name: 'An'),
          ],
        ),
      );
      await _flush();
      await cubit.start('s1');
      final names = {for (final p in cubit.state.participants) p.key: p.name};
      expect(names, {'me': 'Minh', 'u2': 'Bình Trần', 'u3': 'An'});
    });

    test(
      'should update list on leave and refetch roster for new peer',
      () async {
        cubit.setHost('host');
        await cubit.start('s1');
        connector.push(_room);
        await _flush();
        // 'host' chưa có trong roster → hẹn tải lại roster
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(repository.rosterCalls, 2);
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.connected,
            localIdentity: 'me',
            localName: 'Minh',
            peers: [StudentLivePeer(identity: 'host', name: 'Cô Lan')],
          ),
        );
        await _flush();
        expect(cubit.state.participants.map((p) => p.name), ['Minh', 'Cô Lan']);
      },
    );

    test('should still list LiveKit names when roster is forbidden', () async {
      repository.roster = const Result.failure(
        ServerFailure(statusCode: 403, code: 'NOT_SESSION_MEMBER'),
      );
      connector.push(_room);
      await _flush();
      await cubit.start('s1');
      expect(cubit.state.rosterFailure, isNotNull);
      expect(cubit.state.count, 4);
      expect(
        cubit.state.participants.every(
          (p) => p.role == StudentLiveParticipantRole.student,
        ),
        isTrue,
      );
    });
  });
}
