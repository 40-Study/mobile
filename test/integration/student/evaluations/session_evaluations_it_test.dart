import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluation_detail_cubit.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluations_cubit.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_repository.dart';
import 'package:study/features/student/presentation/evaluations/session_evaluation_detail_screen.dart';
import 'package:study/features/student/presentation/evaluations/session_evaluations_screen.dart';

import '../support/student_it_harness.dart';

// JSON đúng dto.SessionEvaluationItemDTO (backend session_evaluation_dto.go)
Map<String, Object?> _item({
  String id = 'eval-1',
  String source = 'live',
  String title = 'Python · Buổi 8: Vòng lặp',
  int overall = 86,
  String band = 'excellent',
  int? comprehension = 90,
}) => {
  'id': id,
  'student_id': 'stu-1',
  'student_name': 'Lan',
  'source_type': source,
  'source_session_id': 'sess-1',
  'course_id': 'course-1',
  'session_title': title,
  'context_title': 'Python cơ bản',
  'session_started_at': '2026-12-02T12:00:00Z',
  'session_ended_at': '2026-12-02T13:30:00Z',
  'duration_seconds': 5400,
  'active_seconds': 5040,
  'overall_score': overall,
  'focus_score': 88,
  'engagement_score': 74,
  'comprehension_score': comprehension,
  'discipline_score': 92,
  'performance_band': band,
  'risk_level': 'low',
  'headline': 'Theo sát bài, hỏi đúng chỗ',
  'summary': 'Em có mặt gần trọn buổi.',
  'evaluation_source': 'ai',
  'ai_model': 'm',
  'notified_parent_count': 1,
  'created_at': '2026-12-02T13:31:00Z',
  'grades_hidden': false,
};

Map<String, Object?> _page(List<Map<String, Object?>> items, {int? total}) => {
  'items': items,
  'summary': {
    'total': total ?? items.length,
    'video_count': 0,
    'live_count': items.length,
    'avg_overall_score': items.isEmpty ? null : 73.5,
    'needs_attention_count': 0,
    'unread_count': 0,
  },
  'total': total ?? items.length,
  'page': 1,
  'page_size': 20,
};

Map<String, Object?> _detail(Map<String, Object?> item) => {
  ...item,
  'metrics': {
    'active_ratio_pct': 93.3,
    'tab_switches': 0,
    'avg_playback_rate': 1,
    'forward_seeks': 0,
    'rewind_count': 2,
    'pause_count': 0,
    'idle_seconds': 0,
    'video_duration_seconds': 0,
    'lesson_completed': false,
    'joined_late_minutes': 3,
    'left_early_minutes': 0,
    'chat_messages_count': 6,
    'study_assist_answered': 0,
    'study_assist_correct': 0,
    'study_assist_timed_out': 0,
    'comprehension_evidence': 'quiz',
  },
  'timeline': <Object>[],
  'ai_analysis': {
    'headline': item['headline'],
    'summary': item['summary'],
    'strengths': <String>[],
    'areas_to_improve': <String>[],
    'parent_action_items': <String>[],
    'student_next_steps': <String>[],
    'topic_mastery': '',
    'key_moments': <Object>[],
  },
};

Future<SessionEvaluationsCubit> _pumpList(
  WidgetTester tester,
  FakeBackend backend,
) async {
  final dio = fakeDio(backend);
  addTearDown(dio.close);
  final cubit = SessionEvaluationsCubit(SessionEvaluationRepository(dio));
  addTearDown(cubit.close);
  await tester.runAsync(cubit.load);
  await tester.pumpWidget(
    studentApp(
      BlocProvider.value(value: cubit, child: const SessionEvaluationsScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

Future<SessionEvaluationDetailCubit> _pumpDetail(
  WidgetTester tester,
  FakeBackend backend, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final dio = fakeDio(backend);
  addTearDown(dio.close);
  final cubit = SessionEvaluationDetailCubit(
    SessionEvaluationRepository(dio),
    'eval-1',
  );
  addTearDown(cubit.close);
  await tester.runAsync(cubit.load);
  await tester.pumpWidget(
    studentApp(
      BlocProvider.value(
        value: cubit,
        child: const SessionEvaluationDetailScreen(),
      ),
      themeMode: themeMode,
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  group('SessionEvaluationItem', () {
    test('should parse backend item and map band/source', () {
      final item = SessionEvaluationItem.fromJson(
        _item(band: 'needs_attention', source: 'video', comprehension: null),
      );
      expect(item.band, SessionEvaluationBand.needsAttention);
      expect(item.source, SessionEvaluationSource.video);
      expect(item.comprehensionScore, isNull);
      expect(item.focusScore, 88);
    });

    test('should drop items missing id or score', () {
      expect(SessionEvaluationItem.tryParse({..._item(), 'id': null}), isNull);
      expect(
        SessionEvaluationItem.tryParse({..._item(), 'overall_score': '86'}),
        isNull,
      );
    });
  });

  group('SessionEvaluationsScreen', () {
    testWidgets('should render list with score, band and summary stats', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations',
          200,
          ok(
            _page([
              _item(),
              _item(id: 'eval-2', overall: 54, band: 'needs_attention'),
            ]),
          ),
        );
      await _pumpList(tester, backend);
      final call = backend.callsTo('GET', '/api/me/session-evaluations').single;
      expect(call.queryParameters['page_size'], 20);
      expect(find.text('Python · Buổi 8: Vòng lặp'), findsNWidgets(2));
      expect(find.text('86'), findsOneWidget);
      expect(find.text('Xuất sắc'), findsOneWidget);
      expect(find.text('Cần cố gắng'), findsOneWidget);
      expect(find.text('73,5'), findsOneWidget);
      expect(find.text('Livestream · 90 phút'), findsNWidgets(2));
      expectNoRenderErrors(tester);
    });

    testWidgets('should show empty state when backend has no evaluation', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..reply('GET', '/api/me/session-evaluations', 200, ok(_page([])));
      await _pumpList(tester, backend);
      expect(find.text('Chưa có đánh giá'), findsOneWidget);
    });

    testWidgets('should show localized error and retry on 500', (tester) async {
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations',
          500,
          err('ERR_INTERNAL', 'raw server message'),
        );
      await _pumpList(tester, backend);
      expect(find.text('raw server message'), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
      backend.reply(
        'GET',
        '/api/me/session-evaluations',
        200,
        ok(_page([_item()])),
      );
      await tester.tap(find.text('Thử lại'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(find.text('86'), findsOneWidget);
    });

    test('should request next page and append items', () async {
      final backend = FakeBackend()
        ..on('GET', '/api/me/session-evaluations', (r) {
          final page = r.queryParameters['page'];
          return (200, ok(_page([_item(id: 'eval-$page')], total: 2)));
        });
      final dio = fakeDio(backend);
      final cubit = SessionEvaluationsCubit(SessionEvaluationRepository(dio));
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.items.map((e) => e.id), ['eval-1', 'eval-2']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      expect(backend.requests, hasLength(2));
      await cubit.close();
    });
  });

  group('SessionEvaluationDetailScreen', () {
    testWidgets('should render components, feedback and live metrics', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations/:id',
          200,
          ok(_detail(_item(comprehension: null))),
        );
      await _pumpDetail(tester, backend);
      expect(find.text('86'), findsOneWidget);
      expect(find.text('Tập trung'), findsOneWidget);
      expect(find.text('88'), findsOneWidget);
      // Hiểu bài null → "Chưa có" thay vì 0
      expect(find.text('Chưa có'), findsOneWidget);
      expect(find.text('Theo sát bài, hỏi đúng chỗ'), findsOneWidget);
      expect(find.text('84/90 phút'), findsOneWidget);
      expect(find.text('3 phút / 0 phút'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      // Livestream không có số lần tua
      expect(find.text('Số lần tua'), findsNothing);
    });

    testWidgets('should show rewinds for video sessions', (tester) async {
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations/:id',
          200,
          ok(_detail(_item(source: 'video'))),
        );
      await _pumpDetail(tester, backend);
      expect(find.text('Số lần tua'), findsOneWidget);
      expect(find.text('Vào trễ / ra sớm'), findsNothing);
    });

    testWidgets('should show not found message on 404', (tester) async {
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations/:id',
          404,
          err('NOT_FOUND'),
        );
      await _pumpDetail(tester, backend);
      expect(find.text('Không tìm thấy đánh giá'), findsOneWidget);
    });

    testWidgets('should not overflow at 320px, text scale 1.3, dark mode', (
      tester,
    ) async {
      setViewport(tester, const Size(320, 568), textScale: 1.3);
      final backend = FakeBackend()
        ..reply(
          'GET',
          '/api/me/session-evaluations/:id',
          200,
          ok(_detail(_item())),
        );
      await _pumpDetail(tester, backend, themeMode: ThemeMode.dark);
      expectNoRenderErrors(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      expectNoRenderErrors(tester);
    });
  });
}
