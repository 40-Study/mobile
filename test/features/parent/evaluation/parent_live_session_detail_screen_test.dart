import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/presentation/evaluation/parent_child_live_sessions_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_live_session_detail_screen.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';

import '../../../support/parent_sessions_fixtures.dart';
import '../../student/bloc/live/student_live_fakes.dart';

final _session = ParentChildLiveSession(
  id: 'live-1',
  title: 'Python · Buổi 8',
  className: 'PY-12',
  status: ParentLiveStatus.ended,
  startedAt: DateTime(2026, 12, 1, 18),
  endedAt: DateTime(2026, 12, 1, 19, 30),
  hasRecording: true,
);

StudentLiveRecording _rec(
  String id, {
  StudentLiveRecordingStatus status = StudentLiveRecordingStatus.completed,
  int? part,
  int hour = 18,
  int? seconds,
}) => StudentLiveRecording(
  id: id,
  status: status,
  startedAt: DateTime(2026, 12, 1, hour),
  durationSeconds: seconds,
  part: part,
  playbackUrl: status == StudentLiveRecordingStatus.completed
      ? 'https://m.test/$id'
      : null,
);

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

class _DelayedEvaluationRepo extends FixtureParentChildSessionsRepository {
  final evaluation = Completer<ApiResult<ParentEvalPage>>();
  @override
  Future<ApiResult<ParentEvalPage>> listEvaluations(
    String childId, {
    int page = 1,
    int pageSize = 20,
    ParentEvalSource? source,
  }) => evaluation.future;
}

void main() {
  late FakeStudentLiveRepository live;

  setUp(() => live = FakeStudentLiveRepository());

  Widget detail({String? evaluationId}) => ParentLiveSessionDetailScreen(
    childId: 'child',
    session: _session,
    evaluationId: evaluationId,
    repository: FixtureParentChildSessionsRepository(),
    recordingsRepository: live,
  );

  testWidgets(
    'detail gains evaluation link when independent lookup finishes after opening',
    (tester) async {
      final repo = _DelayedEvaluationRepo();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentChildLiveSessionsScreen(
            childId: 'child',
            repository: repo,
            recordingsRepository: live,
            clock: () => DateTime(2026, 12, 3),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.ensureVisible(find.text('Python · Buổi 7'));
      await tester.tap(find.text('Python · Buổi 7'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ParentLiveSessionDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('parent_recording_eval_row')), findsNothing);
      repo.evaluation.complete(
        Result.success(
          ParentEvalPage(
            items: [fixtureEvaluation],
            summary: const ParentEvalSummary(),
            total: 1,
            page: 1,
            pageSize: 50,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('parent_recording_eval_row')),
        findsOneWidget,
      );
    },
  );

  group('ParentLiveSessionDetailScreen', () {
    testWidgets('should show one recording with start time and duration', (
      tester,
    ) async {
      live.recordings = [
        Result.success([_rec('r1', seconds: 5040)]),
      ];
      await _pump(tester, detail());

      expect(find.text('PY-12'), findsOneWidget);
      expect(find.textContaining('18:00–19:30'), findsOneWidget);
      expect(find.text('Bản ghi buổi học'), findsNWidgets(2));
      expect(find.text('18:00 · 1 giờ 24 phút'), findsOneWidget);
      // Không có phiếu → không có mục đánh giá
      expect(find.byKey(const Key('parent_recording_eval_row')), findsNothing);
    });

    testWidgets('should list parts in order and dim processing ones', (
      tester,
    ) async {
      live.recordings = [
        Result.success([
          _rec('r2', part: 2, hour: 19, seconds: 38 * 60),
          _rec('r1', part: 1, seconds: 42 * 60),
          _rec('r3', part: 3, status: StudentLiveRecordingStatus.active),
        ]),
      ];
      await _pump(tester, detail());

      final p1 = tester.getTopLeft(find.text('Phần 1')).dy;
      final p2 = tester.getTopLeft(find.text('Phần 2')).dy;
      expect(p1, lessThan(p2));
      expect(find.text('18:00 · 42 phút'), findsOneWidget);
      expect(find.text('Đang xử lý, quay lại sau ít phút'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byKey(const Key('parent_recording_r3')),
          matching: find.byType(Opacity),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should open shared player and refresh expired link', (
      tester,
    ) async {
      live.recordings = [
        Result.success([_rec('r1', seconds: 600)]),
        Result.success([
          StudentLiveRecording(
            id: 'r1',
            status: StudentLiveRecordingStatus.completed,
            startedAt: DateTime(2026, 12, 1, 18),
            playbackUrl: 'https://m.test/fresh',
          ),
        ]),
      ];
      await _pump(tester, detail());

      await tester.tap(find.byKey(const Key('parent_recording_r1')));
      // Player trong test luôn init lỗi → như link hết hạn → tải lại danh sách
      await tester.pumpAndSettle();

      final player = tester.widget<LessonVideoPlayer>(
        find.byType(LessonVideoPlayer),
      );
      expect(player.videoUrl, 'https://m.test/fresh');
      expect(player.attachAuth, isFalse);
      expect(live.recordingCalls, 2);
    });

    testWidgets('should explain 403 instead of offering retry', (tester) async {
      live.recordings = [
        const Result.failure(
          ServerFailure(code: 'NOT_SESSION_MEMBER', statusCode: 403),
        ),
      ];
      await _pump(tester, detail(evaluationId: 'eval-1'));

      expect(find.text('Không xem được bản ghi'), findsOneWidget);
      expect(find.byKey(const Key('parent_recordings_failed')), findsNothing);
      // Phiếu đánh giá vẫn mở được
      await tester.tap(find.byKey(const Key('parent_recording_eval_row')));
      await tester.pumpAndSettle();
      expect(find.text('Đánh giá buổi'), findsOneWidget);
    });

    testWidgets('should retry after network failure', (tester) async {
      live.recordings = [
        const Result.failure(NetworkFailure()),
        const Result.success([]),
      ];
      await _pump(tester, detail());
      expect(find.text('Chưa tải được bản ghi.'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('parent_recordings_empty')), findsOneWidget);
    });
  });

  testWidgets('list: ended row shows recording chip and opens detail', (
    tester,
  ) async {
    live.recordings = [
      Result.success([_rec('r1', seconds: 600)]),
    ];
    await _pump(
      tester,
      ParentChildLiveSessionsScreen(
        childId: 'child',
        repository: FixtureParentChildSessionsRepository(),
        recordingsRepository: live,
        clock: () => DateTime(2026, 12, 3, 9),
      ),
    );

    final chip = find.byKey(const Key('parent_live_recording_chip'));
    await tester.scrollUntilVisible(chip, 200);
    expect(chip, findsOneWidget);
    await tester.tap(find.text('Python · Buổi 7'));
    await tester.pumpAndSettle();

    expect(find.byType(ParentLiveSessionDetailScreen), findsOneWidget);
    expect(find.byKey(const Key('parent_recording_r1')), findsOneWidget);
  });

  test('recording parses part from backend item', () {
    final r = StudentLiveRecording.tryParse({
      'id': 'r1',
      'status': 'completed',
      'started_at': '2026-12-01T11:00:00Z',
      'playback_url': 'https://m.test/a',
      'source': 'hosted',
      'import_status': 'none',
      'part': 2,
    });
    expect(r?.part, 2);
    expect(
      StudentLiveRecording.tryParse({'id': 'x', 'part': null})?.part,
      null,
    );
  });
}
