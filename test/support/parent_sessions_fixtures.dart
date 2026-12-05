import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/evaluation/parent_child_live_sessions_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_live_session_detail_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluations_screen.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_child_checkout_screen.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

/// Fixture màn đánh giá buổi / buổi live / mua khoá cho con (phụ huynh).
final _sessionsRepo = FixtureParentChildSessionsRepository();

List<Widget> createParentSessionsFixtures() => [
  ParentSessionEvaluationsScreen(childId: 'child', repository: _sessionsRepo),
  ParentSessionEvaluationDetailScreen(
    childId: 'child',
    evaluationId: 'eval-1',
    repository: _sessionsRepo,
  ),
  ParentChildLiveSessionsScreen(
    childId: 'child',
    repository: _sessionsRepo,
    clock: () => DateTime(2026, 12, 3, 9),
  ),
  ParentLiveSessionDetailScreen(
    childId: 'child',
    session: ParentChildLiveSession(
      id: 'live-1',
      title: 'Python · Buổi 7',
      className: 'PY-12',
      status: ParentLiveStatus.ended,
      startedAt: DateTime(2026, 11, 28, 19),
      endedAt: DateTime(2026, 11, 28, 20, 30),
      hasRecording: true,
    ),
    evaluationId: 'eval-1',
    repository: _sessionsRepo,
    recordingsRepository: _FixtureRecordingsRepository(),
  ),
  const ParentChildCheckoutScreen(
    childId: 'child',
    children: [
      FamilyScopeChild(
        id: 'child',
        name: 'Minh Anh',
        className: '10A1',
        initialLetter: 'M',
        badgeColor: Color(0xFFDBEAFE),
      ),
    ],
  ),
];

final fixtureEvaluation = ParentSessionEvaluation(
  id: 'eval-1',
  source: ParentEvalSource.live,
  sourceSessionId: 'live-1',
  sessionTitle: 'Buổi 7: Điều kiện',
  contextTitle: 'Python',
  sessionEndedAt: DateTime(2026, 11, 28, 20),
  durationSeconds: 5400,
  activeSeconds: 3720,
  overallScore: 54,
  focusScore: 48,
  engagementScore: 40,
  comprehensionScore: 66,
  disciplineScore: 62,
  risk: ParentEvalRisk.high,
  headline: 'Rời buổi sớm, ít tương tác',
  summary: 'Con vào trễ 12 phút và rời sớm 16 phút.',
);

/// Repo fake trả dữ liệu cố định, không gọi mạng.
class FixtureParentChildSessionsRepository
    implements ParentChildSessionsRepository {
  @override
  Future<ApiResult<ParentEvalPage>> listEvaluations(
    String childId, {
    int page = 1,
    int pageSize = 20,
    ParentEvalSource? source,
  }) async => Result.success(
    ParentEvalPage(
      items: [fixtureEvaluation],
      summary: const ParentEvalSummary(
        total: 1,
        avgOverallScore: 54,
        needsAttentionCount: 1,
        unreadCount: 1,
      ),
      total: 1,
      page: 1,
      pageSize: pageSize,
    ),
  );

  @override
  Future<ApiResult<ParentSessionEvaluationDetail>> getEvaluation(
    String childId,
    String evalId,
  ) async => Result.success(
    ParentSessionEvaluationDetail(
      evaluation: fixtureEvaluation,
      metrics: const ParentEvalMetrics(
        joinedLateMinutes: 12,
        leftEarlyMinutes: 16,
      ),
      parentActionItems: const ['Nhắc con xem lại phần if lồng nhau'],
    ),
  );

  @override
  Future<ApiResult<ParentSessionEvaluationDetail>> saveNote(
    String childId,
    String evalId,
    String note,
  ) => getEvaluation(childId, evalId);

  @override
  Future<ApiResult<ParentSessionEvaluationDetail>> regenerate(
    String childId,
    String evalId,
  ) => getEvaluation(childId, evalId);

  @override
  Future<ApiResult<ParentLiveSessionPage>> listLiveSessions(
    String childId, {
    int page = 1,
    int pageSize = 50,
  }) async => Result.success(
    ParentLiveSessionPage(
      total: 3,
      page: 1,
      pageSize: pageSize,
      items: [
        ParentChildLiveSession(
          id: 'live-2',
          title: 'Python · Buổi 9',
          className: 'PY-12',
          status: ParentLiveStatus.live,
          startedAt: DateTime(2026, 12, 3, 8, 30),
          scheduledEndAt: DateTime(2026, 12, 3, 10),
        ),
        ParentChildLiveSession(
          id: 'live-3',
          title: 'IELTS · Speaking',
          status: ParentLiveStatus.scheduled,
          scheduledAt: DateTime(2026, 12, 6, 8),
        ),
        ParentChildLiveSession(
          id: 'live-1',
          title: 'Python · Buổi 7',
          className: 'PY-12',
          status: ParentLiveStatus.ended,
          scheduledAt: DateTime(2026, 11, 28, 19),
          hasRecording: true,
        ),
      ],
    ),
  );
}

/// Bản ghi cố định cho màn chi tiết buổi live (2 phần + 1 đang xử lý).
class _FixtureRecordingsRepository implements StudentLiveRepository {
  @override
  Future<ApiResult<List<StudentLiveRecording>>> getRecordings(
    String sessionId,
  ) async => Result.success([
    StudentLiveRecording(
      id: 'rec-1',
      status: StudentLiveRecordingStatus.completed,
      startedAt: DateTime(2026, 11, 28, 19),
      durationSeconds: 42 * 60,
      playbackUrl: 'https://media.test/rec-1.mp4',
      part: 1,
    ),
    StudentLiveRecording(
      id: 'rec-2',
      status: StudentLiveRecordingStatus.active,
      startedAt: DateTime(2026, 11, 28, 19, 45),
      part: 2,
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
