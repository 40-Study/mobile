import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/features/student/presentation/live/widgets/live_recordings_section.dart';

import '../../bloc/live/student_live_fakes.dart';

StudentLiveRecording _done(String url) => StudentLiveRecording(
  id: 'r1',
  status: StudentLiveRecordingStatus.completed,
  startedAt: DateTime(2026, 12, 1, 9),
  durationSeconds: 125,
  playbackUrl: url,
);

void main() {
  group('LiveRecordingsSection', () {
    late FakeStudentLiveRepository repository;
    late StudentLiveRecordingsCubit cubit;

    setUp(() {
      repository = FakeStudentLiveRepository();
      cubit = StudentLiveRecordingsCubit(repository);
    });
    tearDown(() => cubit.close());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const SingleChildScrollView(
                child: LiveRecordingsSection(),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('should retry after list failure', (tester) async {
      repository.recordings = [
        const Result.failure(NetworkFailure()),
        Result.success([_done('https://m.test/a')]),
      ];
      await cubit.load('s1');
      await pump(tester);
      expect(find.text('Không tải được bản ghi.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('live_recordings_retry')));
      await tester.pump();
      await tester.pump();

      expect(find.text('2:05'), findsOneWidget);
    });

    testWidgets('should fetch a new link once when playback fails', (
      tester,
    ) async {
      repository.recordings = [
        Result.success([_done('https://m.test/old')]),
        Result.success([_done('https://m.test/new')]),
        Result.success([_done('https://m.test/newer')]),
      ];
      await cubit.load('s1');
      await pump(tester);

      await tester.tap(find.byKey(const Key('live_recording_r1')));
      // Player trong test luôn init lỗi (không có plugin) → như link hết hạn
      await tester.pumpAndSettle();

      final player = tester.widget<LessonVideoPlayer>(
        find.byType(LessonVideoPlayer),
      );
      expect(player.videoUrl, 'https://m.test/new');
      expect(player.attachAuth, isFalse);
      // Link mới cũng lỗi → không làm mới lặp lại
      expect(repository.recordingCalls, 2);
    });
  });
}
