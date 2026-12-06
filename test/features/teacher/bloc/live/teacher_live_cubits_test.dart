import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/live/teacher_live_recordings_cubit.dart';
import 'package:study/features/teacher/bloc/live/teacher_live_room_cubit.dart';
import 'package:study/features/teacher/bloc/live/teacher_live_sessions_cubit.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';

class _Live extends Mock implements TeacherLiveRepository {}

const _ok = Result<void, Failure>.success(null);
const _boom = ServerFailure(statusCode: 500);

void main() {
  late _Live live;
  setUp(() => live = _Live());

  group('TeacherLiveRoomCubit', () {
    TeacherLiveRoomCubit cubit() => TeacherLiveRoomCubit(
      live: live,
      sessionId: 's1',
      now: () => DateTime(2026, 12, 6, 9),
    );

    test('loadSession picks up an active recording for moderators', () async {
      when(
        () => live.session('s1'),
      ).thenAnswer((_) async => const Result.success({'title': 'Buổi 1'}));
      when(() => live.recordings('s1')).thenAnswer(
        (_) async => Result.success(
          TeacherLiveRecordings([
            TeacherLiveRecording({
              'id': 'r1',
              'status': 'active',
              'started_at': '2026-12-06T01:00:00Z',
            }),
          ], canManage: true),
        ),
      );
      final c = cubit();
      await c.loadSession(moderator: true);
      expect(c.state.session['title'], 'Buổi 1');
      expect(c.state.recording, isTrue);
      await c.close();
    });

    test('toggleRecording blocks a second tap while busy', () async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => live.toggleRecording('s1', start: true),
      ).thenAnswer((_) => pending.future);
      final c = cubit();
      final first = c.toggleRecording();
      expect(await c.toggleRecording(), isNull);
      pending.complete(_ok);
      expect((await first)!.isSuccess, isTrue);
      expect(c.state.recording, isTrue);
      expect(c.state.recordingSince, DateTime(2026, 12, 6, 9));
      verify(() => live.toggleRecording('s1', start: true)).called(1);
      await c.close();
    });

    test('end treats ERR_LIVE_ALREADY_ENDED as success', () async {
      when(() => live.end('s1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: teacherLiveAlreadyEndedCode),
        ),
      );
      final c = cubit();
      final result = await c.end();
      expect(result!.isSuccess, isTrue);
      await c.close();
    });

    test('end failure clears ending so it can be retried', () async {
      when(
        () => live.end('s1'),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = cubit();
      expect((await c.end())!.errorOrNull, _boom);
      expect(c.state.ending, isFalse);
      await c.close();
    });

    test('late REST results after remote end are ignored', () async {
      final pending = Completer<ApiResult<Map<String, dynamic>>>();
      when(() => live.session('s1')).thenAnswer((_) => pending.future);
      final c = cubit();
      final loading = c.loadSession(moderator: true);
      c.markTerminal();
      pending.complete(const Result.success({'title': 'muộn'}));
      await loading;
      expect(c.state.session, isEmpty);
      expect(await c.toggleRecording(), isNull);
      expect(await c.end(), isNull);
      verifyNever(() => live.recordings(any()));
      await c.close();
    });

    test('closing mid-request does not emit and leave posts once', () async {
      final pending = Completer<ApiResult<Map<String, dynamic>>>();
      when(() => live.session('s1')).thenAnswer((_) => pending.future);
      when(() => live.leave('s1')).thenAnswer((_) async => _ok);
      final c = cubit();
      final loading = c.loadSession(moderator: false);
      await c.leave();
      await c.leave();
      await c.close();
      pending.complete(const Result.success({'title': 'x'}));
      await loading; // không ném "emit after close"
      verify(() => live.leave('s1')).called(1);
    });
  });

  group('TeacherLiveParticipantsCubit', () {
    test('moderate runs the action then reloads', () async {
      when(() => live.participants('s1')).thenAnswer(
        (_) async => const Result.success([
          {'identity': 'u1'},
        ]),
      );
      when(
        () => live.moderate('s1', any(), 'kick'),
      ).thenAnswer((_) async => _ok);
      final c = TeacherLiveParticipantsCubit(live: live, sessionId: 's1');
      await c.load();
      await c.moderate({'identity': 'u1'}, 'kick');
      verify(() => live.participants('s1')).called(2);
      await c.close();
    });
  });

  group('TeacherLiveSessionsCubit', () {
    test('class ids load once across refreshes', () async {
      when(
        () => live.sessions(classId: 'c1'),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => live.liveClassIds(),
      ).thenAnswer((_) async => const Result.success({'c1'}));
      final c = TeacherLiveSessionsCubit(live: live, classId: 'c1');
      await c.load();
      await c.refresh();
      expect(c.state.data!.classIds, {'c1'});
      verify(() => live.liveClassIds()).called(1);
      verify(() => live.sessions(classId: 'c1')).called(2);
      await c.close();
    });

    test('startFlow that throws unlocks busy and still reloads', () async {
      when(
        () => live.sessions(),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => live.liveClassIds(),
      ).thenAnswer((_) async => const Result.success({}));
      final c = TeacherLiveSessionsCubit(live: live);
      await c.load();
      await c.startFlow(() async => throw StateError('no token'));
      expect(c.state.busy, isFalse);
      var ran = false;
      await c.startFlow(() async => ran = true);
      expect(ran, isTrue);
      await pumpEventQueue();
      verify(() => live.sessions()).called(3);
      await c.close();
    });

    test('class id failure falls back to an empty set', () async {
      when(
        () => live.sessions(),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => live.liveClassIds(),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = TeacherLiveSessionsCubit(live: live);
      await c.load();
      expect(c.state.data!.classIds, isEmpty);
      await c.close();
    });
  });

  group('TeacherLiveSessionCubit', () {
    setUp(() {
      when(
        () => live.session('s1'),
      ).thenAnswer((_) async => const Result.success({'id': 's1'}));
      when(
        () => live.liveClassIds(),
      ).thenAnswer((_) async => const Result.success({}));
    });

    test('joinFlow keeps the repository failure in state', () async {
      final c = TeacherLiveSessionCubit(live: live, sessionId: 's1');
      await c.load();
      final result = await c.joinFlow(
        () async => throw const TeacherFailureException(_boom),
      );
      expect(result!.errorOrNull, _boom);
      expect(c.state.failure, _boom);
      await c.close();
    });

    test('delete does not reload', () async {
      when(() => live.delete('s1')).thenAnswer((_) async => _ok);
      final c = TeacherLiveSessionCubit(live: live, sessionId: 's1');
      await c.load();
      await c.delete();
      verify(() => live.session('s1')).called(1);
      await c.close();
    });
  });

  group('TeacherLiveRecordingsCubit', () {
    final recordings = TeacherLiveRecordings([], canManage: true);
    setUp(() {
      when(
        () => live.recordings('s1'),
      ).thenAnswer((_) async => Result.success(recordings));
    });

    test('analytics failure does not block recordings', () async {
      when(
        () => live.analytics('s1'),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = TeacherLiveRecordingsCubit(
        live: live,
        sessionId: 's1',
        session: const {'id': 's1'},
      );
      await c.load();
      expect(c.state.load.data!.analytics, isNull);
      expect(c.state.load.data!.recordings, same(recordings));
      verifyNever(() => live.session(any()));
      await c.close();
    });

    test('evaluations survive reloads; row actions block duplicates', () async {
      when(
        () => live.analytics('s1'),
      ).thenAnswer((_) async => const Result.failure(_boom));
      when(() => live.evaluate('s1')).thenAnswer(
        (_) async => Result.success([TeacherSessionEvaluation(const {})]),
      );
      final pending = Completer<ApiResult<String>>();
      when(
        () => live.importRecording('s1', 'r1'),
      ).thenAnswer((_) => pending.future);
      final c = TeacherLiveRecordingsCubit(
        live: live,
        sessionId: 's1',
        session: const {'id': 's1'},
      );
      await c.load();
      await c.evaluate();
      final first = c.importRecording('r1');
      expect(c.state.busyIds, {'r1'});
      expect(await c.importRecording('r1'), isNull);
      pending.complete(const Result.success('done'));
      expect((await first)!.valueOrNull, 'done');
      expect(c.state.busyIds, isEmpty);
      expect(c.state.evaluations, hasLength(1));
      verify(() => live.recordings('s1')).called(2);
      await c.close();
    });

    test('evaluate failure is recorded separately', () async {
      when(
        () => live.evaluate('s1'),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = TeacherLiveRecordingsCubit(live: live, sessionId: 's1');
      await c.evaluate();
      expect(c.state.evalFailure, _boom);
      expect(c.state.evaluating, isFalse);
      await c.close();
    });
  });
}
