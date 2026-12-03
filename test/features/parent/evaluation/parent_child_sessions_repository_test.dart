import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_child_sessions_api.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';

class _Api extends Mock implements ParentChildSessionsApi {}

// Đúng shape SessionEvaluationItemDTO của backend
Map<String, dynamic> _item({
  String id = 'e1',
  String? viewedAt,
  bool gradesHidden = false,
}) => {
  'id': id,
  'student_id': 's1',
  'student_name': 'Minh Anh',
  'source_type': 'live',
  'source_session_id': 'live-1',
  'session_title': 'Buổi 7',
  'context_title': 'Python',
  'session_started_at': '2026-11-28T12:00:00Z',
  'session_ended_at': '2026-11-28T13:30:00Z',
  'duration_seconds': 5400,
  'active_seconds': 3720,
  'overall_score': 54,
  'focus_score': 48,
  'engagement_score': 40,
  'comprehension_score': gradesHidden ? null : 66,
  'discipline_score': 62,
  'performance_band': 'needs_attention',
  'risk_level': 'high',
  'headline': 'Rời buổi sớm',
  'summary': 'Con vào trễ 12 phút.',
  'evaluation_source': 'ai_llm',
  'ai_model': 'x',
  'notified_parent_count': 1,
  'parent_viewed_at': viewedAt,
  'created_at': '2026-11-28T13:31:00Z',
  'grades_hidden': gradesHidden,
};

void main() {
  group('ParentChildSessionsRepository', () {
    late _Api api;
    late ParentChildSessionsRepository repo;

    setUp(() {
      api = _Api();
      repo = ParentChildSessionsRepository(api);
    });

    test('should parse evaluation list with summary and paging', () async {
      when(
        () =>
            api.listEvaluations('c1', page: 1, pageSize: 20, sourceType: null),
      ).thenAnswer(
        (_) async => {
          'message': 'success',
          'data': {
            'items': [
              _item(),
              _item(id: 'e2', viewedAt: '2026-11-29T01:00:00Z'),
              {'id': 'broken'},
            ],
            'summary': {
              'total': 30,
              'video_count': 10,
              'live_count': 20,
              'avg_overall_score': 78.4,
              'needs_attention_count': 1,
              'unread_count': 2,
            },
            'total': 30,
            'page': 1,
            'page_size': 20,
          },
        },
      );

      final page = (await repo.listEvaluations('c1')).valueOrNull!;

      expect(page.items.map((e) => e.id), ['e1', 'e2']);
      expect(page.items.first.risk, ParentEvalRisk.high);
      expect(page.items.first.source, ParentEvalSource.live);
      expect(page.items.first.isUnread, isTrue);
      expect(page.items.last.isUnread, isFalse);
      expect(page.summary.avgOverallScore, 78.4);
      expect(page.summary.unreadCount, 2);
      expect(page.hasMore, isTrue);
    });

    test('should send source_type live when filtering', () async {
      when(
        () => api.listEvaluations(
          'c1',
          page: 1,
          pageSize: 50,
          sourceType: 'live',
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'items': <Object>[], 'summary': <String, Object>{}},
        },
      );

      final result = await repo.listEvaluations(
        'c1',
        pageSize: 50,
        source: ParentEvalSource.live,
      );

      expect(result.isSuccess, isTrue);
    });

    test(
      'should parse detail metrics, ai analysis and hidden grades',
      () async {
        when(() => api.getEvaluation('c1', 'e1')).thenAnswer(
          (_) async => {
            'data': {
              ..._item(gradesHidden: true),
              'parent_note': 'Cố lên con',
              'parent_note_at': '2026-12-03T01:10:00Z',
              'metrics': {
                'joined_late_minutes': 12,
                'left_early_minutes': 16,
                'chat_messages_count': 0,
                'rewind_count': 5,
                'comprehension_evidence': 'hidden',
              },
              'timeline': <Object>[],
              'ai_analysis': {
                'headline': 'x',
                'strengths': <String>[],
                'areas_to_improve': ['If lồng nhau'],
                'parent_action_items': ['Nhắc con xem lại', ''],
              },
            },
          },
        );

        final d = (await repo.getEvaluation('c1', 'e1')).valueOrNull!;

        expect(d.evaluation.gradesHidden, isTrue);
        expect(d.evaluation.comprehensionScore, isNull);
        expect(d.evaluation.parentNote, 'Cố lên con');
        expect(d.metrics.joinedLateMinutes, 12);
        expect(d.metrics.leftEarlyMinutes, 16);
        expect(d.parentActionItems, ['Nhắc con xem lại']);
      },
    );

    test('should read live sessions from top-level data list', () async {
      when(() => api.listLiveSessions('c1', page: 1, pageSize: 50)).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'l1',
              'title': 'Buổi 9',
              'class_id': 'cl',
              'class_name': 'PY-12',
              'status': 'live',
              'scheduled_at': '2026-12-03T12:00:00Z',
              'scheduled_end_at': '2026-12-03T13:30:00Z',
              'started_at': '2026-12-03T12:02:00Z',
              'ended_at': null,
              'has_recording': false,
            },
          ],
          'total': 1,
          'page': 1,
          'page_size': 50,
        },
      );

      final page = (await repo.listLiveSessions('c1')).valueOrNull!;
      final list = page.items;
      expect(page.hasMore, isFalse);

      expect(list.single.status, ParentLiveStatus.live);
      expect(list.single.className, 'PY-12');
      expect(list.single.startTime, DateTime.utc(2026, 12, 3, 12, 2).toLocal());
    });

    test('should map backend error code to failure', () async {
      final options = RequestOptions(path: '/x');
      when(() => api.regenerate('c1', 'e1')).thenThrow(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 409,
            data: {'code': 'EVAL_REGENERATE_COOLDOWN', 'message': 'wait'},
          ),
        ),
      );

      final failure = (await repo.regenerate('c1', 'e1')).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect(failure!.code, 'EVAL_REGENERATE_COOLDOWN');
    });

    test('should fail when envelope shape is wrong', () async {
      when(
        () => api.listLiveSessions('c1', page: 1, pageSize: 50),
      ).thenAnswer((_) async => {'data': <String, Object>{}});

      expect((await repo.listLiveSessions('c1')).isFailure, isTrue);
    });
  });
}
