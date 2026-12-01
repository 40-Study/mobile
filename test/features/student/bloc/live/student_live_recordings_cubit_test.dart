import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

import 'student_live_fakes.dart';

StudentLiveRecording _done(String id, String url) => StudentLiveRecording(
  id: id,
  status: StudentLiveRecordingStatus.completed,
  playbackUrl: url,
);

void main() {
  group('StudentLiveRecordingsCubit', () {
    late FakeStudentLiveRepository repository;
    late StudentLiveRecordingsCubit cubit;
    late DateTime now;

    setUp(() {
      repository = FakeStudentLiveRepository();
      now = DateTime(2026, 12, 1, 10);
      cubit = StudentLiveRecordingsCubit(repository, clock: () => now);
    });
    tearDown(() => cubit.close());

    test('should load recordings', () async {
      repository.recordings = [
        Result.success([_done('r1', 'https://m.test/a')]),
      ];
      await cubit.load('s1');
      expect(cubit.state.status, StudentLiveRecordingsStatus.success);
      expect(cubit.state.byId('r1')?.playbackUrl, 'https://m.test/a');
    });

    test('should keep failure in state', () async {
      repository.recordings = [
        const Result.failure(ServerFailure(statusCode: 403)),
      ];
      await cubit.load('s1');
      expect(cubit.state.status, StudentLiveRecordingsStatus.failure);
      expect(cubit.state.failure, const ServerFailure(statusCode: 403));
    });

    test('should refresh a broken link once per cooldown', () async {
      repository.recordings = [
        Result.success([_done('r1', 'https://m.test/old')]),
        Result.success([_done('r1', 'https://m.test/new')]),
        Result.success([_done('r1', 'https://m.test/newer')]),
      ];
      await cubit.load('s1');

      await cubit.refreshPlayback('r1');
      expect(cubit.state.byId('r1')?.playbackUrl, 'https://m.test/new');
      // Link mới cũng lỗi ngay → không gọi lại (tránh vòng lặp)
      await cubit.refreshPlayback('r1');
      expect(repository.recordingCalls, 2);

      // Hết cooldown (link hết hạn khi xem lâu) → được làm mới tiếp
      now = now.add(StudentLiveRecordingsCubit.refreshCooldown);
      await cubit.refreshPlayback('r1');
      expect(cubit.state.byId('r1')?.playbackUrl, 'https://m.test/newer');
      expect(repository.recordingCalls, 3);
    });

    test('should keep current list when refresh fails', () async {
      repository.recordings = [
        Result.success([_done('r1', 'https://m.test/old')]),
        const Result.failure(NetworkFailure()),
      ];
      await cubit.load('s1');
      await cubit.refreshPlayback('r1');
      expect(cubit.state.byId('r1')?.playbackUrl, 'https://m.test/old');
      expect(cubit.state.status, StudentLiveRecordingsStatus.success);
    });

    test('should hide signed url from toString', () async {
      repository.recordings = [
        Result.success([_done('r1', 'https://m.test/a?X-Amz-Signature=s')]),
      ];
      await cubit.load('s1');
      expect(cubit.state.toString(), isNot(contains('Signature')));
      expect(
        cubit.state.recordings.single.toString(),
        isNot(contains('Signature')),
      );
    });
  });
}
