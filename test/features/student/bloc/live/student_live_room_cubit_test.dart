import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

import 'student_live_fakes.dart';

const _video = StudentLiveVideo(
  id: 'TR_1',
  participantName: 'Cô Lan',
  isScreenShare: true,
  track: 'track',
);

void main() {
  group('StudentLiveRoomCubit', () {
    late FakeStudentLiveRepository repository;
    late FakeStudentLiveConnector connector;

    setUp(() {
      repository = FakeStudentLiveRepository();
      connector = FakeStudentLiveConnector();
    });

    StudentLiveRoomCubit build() => StudentLiveRoomCubit(repository, connector);

    test('initial state should be initial', () {
      final cubit = build();
      expect(cubit.state.status, StudentLiveRoomStatus.initial);
      unawaited(cubit.close());
    });

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should load, connect with token from API and become connected',
      build: build,
      act: (c) => c.start('s1'),
      expect: () => [
        const StudentLiveRoomState(status: StudentLiveRoomStatus.loading),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.loading,
          title: 'Toán 10',
        ),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.connecting,
          title: 'Toán 10',
        ),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.connected,
          title: 'Toán 10',
        ),
      ],
      verify: (_) {
        expect(connector.url, 'wss://live.example.test');
        expect(connector.token, 'jwt');
      },
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should not join when session already ended',
      setUp: () => repository.session = const Result.success(
        StudentLiveSession(id: 's1', title: 'T', status: 'ended'),
      ),
      build: build,
      act: (c) => c.start('s1'),
      expect: () => [
        const StudentLiveRoomState(status: StudentLiveRoomStatus.loading),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          failure: ServerFailure(code: StudentLiveErrorCodes.ended),
        ),
      ],
      verify: (_) {
        expect(repository.joinCalls, 0);
        expect(connector.connectCalls, 0);
      },
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should emit failure from join and not fake being in class',
      setUp: () => repository.joinResult = const Result.failure(
        ServerFailure(code: StudentLiveErrorCodes.notStarted),
      ),
      build: build,
      act: (c) => c.start('s1'),
      skip: 2,
      expect: () => [
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          title: 'Toán 10',
          failure: ServerFailure(code: StudentLiveErrorCodes.notStarted),
        ),
      ],
      verify: (_) => expect(connector.connectCalls, 0),
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should map LiveKit connect error to connectFailed',
      setUp: () => connector.connectError = Exception('ws'),
      build: build,
      act: (c) => c.start('s1'),
      skip: 3,
      expect: () => [
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          title: 'Toán 10',
          failure: ServerFailure(code: StudentLiveErrorCodes.connectFailed),
        ),
      ],
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should track reconnecting, network drop and remote videos',
      build: build,
      act: (c) async {
        await c.start('s1');
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.connected,
            videos: [_video],
            remoteCount: 1,
            hasRemoteAudio: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.reconnecting,
            videos: [_video],
            remoteCount: 1,
            hasRemoteAudio: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.disconnected,
            cause: StudentLiveDisconnectCause.network,
          ),
        );
      },
      skip: 4,
      expect: () => [
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.connected,
          title: 'Toán 10',
          videos: [_video],
          remoteCount: 1,
          hasRemoteAudio: true,
        ),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.reconnecting,
          title: 'Toán 10',
          videos: [_video],
          remoteCount: 1,
          hasRemoteAudio: true,
        ),
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.disconnected,
          title: 'Toán 10',
        ),
      ],
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should turn room deleted into ended failure',
      build: build,
      act: (c) async {
        await c.start('s1');
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.disconnected,
            cause: StudentLiveDisconnectCause.roomEnded,
          ),
        );
      },
      skip: 4,
      expect: () => [
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          title: 'Toán 10',
          failure: ServerFailure(code: StudentLiveErrorCodes.ended),
        ),
      ],
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'should ignore client initiated disconnect',
      build: build,
      act: (c) async {
        await c.start('s1');
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.disconnected,
            cause: StudentLiveDisconnectCause.client,
          ),
        );
      },
      skip: 4,
      expect: () => <StudentLiveRoomState>[],
    );

    blocTest<StudentLiveRoomCubit, StudentLiveRoomState>(
      'retry should rejoin with a fresh token after network drop',
      build: build,
      act: (c) async {
        await c.start('s1');
        connector.push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.disconnected,
            cause: StudentLiveDisconnectCause.network,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        await c.retry();
      },
      verify: (c) {
        expect(repository.joinCalls, 2);
        expect(connector.connectCalls, 2);
        expect(c.state.status, StudentLiveRoomStatus.connected);
      },
    );

    test('retry should be ignored while joining', () async {
      repository.joinGate = Completer<void>();
      final cubit = build();
      final started = cubit.start('s1');
      await Future<void>.delayed(Duration.zero);
      await cubit.retry();
      repository.joinGate!.complete();
      await started;
      expect(repository.joinCalls, 1);
      await cubit.close();
    });

    test('close during failed join should not send leave', () async {
      repository
        ..joinGate = Completer<void>()
        ..joinResult = const Result.failure(NetworkFailure());
      final cubit = build();
      final started = cubit.start('s1');
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      repository.joinGate!.complete();
      await started;
      expect(repository.leaveCalls, 0);
    });

    test('close should release connector and leave after joined', () async {
      final cubit = build();
      await cubit.start('s1');
      await cubit.close();
      expect(connector.disposed, isTrue);
      expect(repository.leaveCalls, 1);
    });

    test(
      'close during join should not connect and should send compensating leave',
      () async {
        repository.joinGate = Completer<void>();
        final cubit = build();
        final started = cubit.start('s1');
        await Future<void>.delayed(Duration.zero);
        await cubit.close();
        repository.joinGate!.complete();
        await started;
        expect(connector.connectCalls, 0);
        expect(repository.leaveCalls, 1);
        expect(connector.disposed, isTrue);
      },
    );
  });
}
