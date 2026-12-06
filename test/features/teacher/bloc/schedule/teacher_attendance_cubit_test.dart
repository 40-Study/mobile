import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_attendance_cubit.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Repo extends Mock implements TeacherScheduleRepository {}

/// Nháp trong bộ nhớ; [failWrites] giả lập keychain lỗi.
class _Store extends TeacherAttendanceDraftStore {
  final data = <String, Map<String, TeacherAttendanceEntry>>{};
  var writes = 0;
  var clears = 0;
  bool failWrites = false;

  @override
  Future<Map<String, TeacherAttendanceEntry>?> read(String sessionId) async =>
      data[sessionId];

  @override
  Future<bool> write(
    String sessionId,
    Map<String, TeacherAttendanceEntry> rows,
  ) async {
    writes++;
    if (failWrites) return false;
    data[sessionId] = Map.of(rows);
    return true;
  }

  @override
  Future<void> clear(String sessionId) async {
    clears++;
    data.remove(sessionId);
  }
}

/// Timer giả: test tự gọi [fire].
class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._callback);
  final Duration duration;
  final void Function() _callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

const _network = NetworkFailure();
const _conflict = ServerFailure(
  code: 'ATTENDANCE_ALREADY_RECORDED',
  statusCode: 409,
);
const _notStarted = ServerFailure(statusCode: 422);
const _server = ServerFailure(statusCode: 500);

final _students = [
  {'student_id': 's1', 'full_name': 'An'},
  {'student_id': 's2', 'full_name': 'Bình'},
  {'student_id': 's3', 'full_name': 'Chi'},
];

// 2026-12-06 08:00 giờ VN = 01:00 UTC
final _clock = DateTime.utc(2026, 12, 6, 2);

TeacherAttendanceSheet _sheet({
  Map<String, TeacherSavedAttendance> saved = const {},
  Set<String> excused = const {},
  bool canMark = true,
  Map<String, dynamic>? session = const {
    'date': '2026-12-06',
    'start_time': '08:00:00',
  },
}) => TeacherAttendanceSheet(
  session: session,
  canMark: canMark,
  students: _students,
  saved: saved,
  excused: excused,
);

void main() {
  late _Repo repo;
  late _Store store;
  late List<_FakeTimer> timers;

  setUp(() {
    repo = _Repo();
    store = _Store();
    timers = [];
  });

  TeacherAttendanceCubit build() => TeacherAttendanceCubit(
    repository: repo,
    classId: 'c1',
    sessionId: 'sess',
    draftStore: store,
    retryEvery: const Duration(seconds: 30),
    now: () => _clock,
    timer: (d, cb) {
      final t = _FakeTimer(d, cb);
      timers.add(t);
      return t;
    },
  );

  void stubSheet(TeacherAttendanceSheet sheet) => when(
    () => repo.attendanceSheet(classId: 'c1', sessionId: 'sess'),
  ).thenAnswer((_) async => Result.success(sheet));

  void stubSave(ApiResult<void> result) => when(
    () => repo.saveAttendances(
      'sess',
      creates: any(named: 'creates'),
      updates: any(named: 'updates'),
    ),
  ).thenAnswer((_) async => result);

  void stubFresh(Map<String, TeacherSavedAttendance> rows) => when(
    () => repo.sessionAttendances('sess'),
  ).thenAnswer((_) async => Result.success(rows));

  /// Đánh dấu cả lớp có mặt để nút Lưu bật.
  Future<TeacherAttendanceCubit> loaded({TeacherAttendanceSheet? sheet}) async {
    stubSheet(sheet ?? _sheet());
    final cubit = build();
    await cubit.load();
    return cubit;
  }

  group('load', () {
    test('builds the draft from saved rows and suggests excused', () async {
      final cubit = await loaded(
        sheet: _sheet(
          saved: {'s1': (id: 'a1', status: 'absent', note: 'ốm')},
          // s1 đã có bản ghi → không ghi đè bằng gợi ý
          excused: {'s1', 's2'},
        ),
      );
      final s = cubit.state;
      expect(s.loadStatus, TeacherAttendanceLoadStatus.ready);
      expect(s.loaded, isTrue);
      expect(s.draft['s1'], (status: 'absent', note: 'ốm'));
      expect(s.draft['s2'], (status: 'excused', note: ''));
      expect(s.draft.containsKey('s3'), isFalse);
      expect(s.excused, {'s1', 's2'});
      expect(s.unmarked, 1);
      // Gợi ý Có phép là thay đổi nhưng chưa phải GV tự đổi → rời màn không hỏi
      expect(s.dirty, isTrue);
      expect(s.touched, isFalse);
      expect(s.canLeave, isTrue);
      expect(timers, isEmpty);
      await cubit.close();
    });

    test('forbidden session shows the no-permission state', () async {
      final cubit = await loaded(sheet: _sheet(canMark: false));
      expect(cubit.state.loadStatus, TeacherAttendanceLoadStatus.failure);
      expect(cubit.state.forbidden, isTrue);
      expect(cubit.state.loadFailure, isNull);
      await cubit.close();
    });

    test('load failure keeps the failure for the retry view', () async {
      when(
        () => repo.attendanceSheet(classId: 'c1', sessionId: 'sess'),
      ).thenAnswer((_) async => const Result.failure(_server));
      final cubit = build();
      await cubit.load();
      expect(cubit.state.loadStatus, TeacherAttendanceLoadStatus.failure);
      expect(cubit.state.loadFailure, _server);
      expect(cubit.state.forbidden, isFalse);
      await cubit.close();
    });

    test('notStarted when the session starts after now (VN time)', () async {
      final cubit = await loaded(
        sheet: _sheet(
          session: const {'date': '2026-12-06', 'start_time': '14:30:00'},
        ),
      );
      expect(cubit.state.notStarted, isTrue);
      expect(cubit.state.startLabel, '14:30');
      await cubit.close();
    });

    test('started session is not locked', () async {
      final cubit = await loaded();
      expect(cubit.state.notStarted, isFalse);
      expect(cubit.state.startLabel, '08:00');
      await cubit.close();
    });

    test('restores the offline draft and retries immediately', () async {
      store.data['sess'] = {'s1': (status: 'late', note: '')};
      final cubit = await loaded(
        sheet: _sheet(saved: {'s2': (id: 'a2', status: 'present', note: '')}),
      );
      expect(cubit.state.draft['s1'], (status: 'late', note: ''));
      expect(cubit.state.sync, TeacherAttendanceSync.pending);
      expect(timers.single.duration, Duration.zero);

      // Retry: GET bản mới nhất rồi tạo bản ghi s1 qua bulk
      stubFresh({'s2': (id: 'a2', status: 'present', note: '')});
      stubSave(const Result.success(null));
      timers.single.fire();
      await pumpEventQueue();
      final creates =
          verify(
                () => repo.saveAttendances(
                  'sess',
                  creates: captureAny(named: 'creates'),
                  updates: any(named: 'updates'),
                ),
              ).captured.single
              as Map<String, TeacherAttendanceEntry>;
      expect(creates.keys, ['s1']);
      expect(store.data, isEmpty);
      expect(store.clears, 1);
      expect(cubit.state.sync, TeacherAttendanceSync.idle);
      await cubit.close();
    });
  });

  group('editing', () {
    test('markAllPresent fills only unmarked students', () async {
      final cubit = await loaded(
        sheet: _sheet(saved: {'s1': (id: 'a1', status: 'absent', note: '')}),
      );
      expect(cubit.markAllPresent(), 2);
      expect(cubit.state.draft['s1']!.status, 'absent');
      expect(cubit.state.draft['s2']!.status, 'present');
      expect(cubit.state.touched, isTrue);
      expect(cubit.state.canLeave, isFalse);
      await cubit.close();
    });

    test('markAll overwrites status but keeps notes', () async {
      final cubit = await loaded(
        sheet: _sheet(saved: {'s1': (id: 'a1', status: 'absent', note: 'x')}),
      );
      cubit.markAll('late');
      expect(cubit.state.draft.values.map((e) => e.status).toSet(), {'late'});
      expect(cubit.state.draft['s1']!.note, 'x');
      await cubit.close();
    });

    test('discardChanges returns to saved rows', () async {
      final cubit = await loaded(
        sheet: _sheet(saved: {'s1': (id: 'a1', status: 'absent', note: '')}),
      );
      cubit.markAllPresent();
      cubit.discardChanges();
      expect(cubit.state.draft, {'s1': (status: 'absent', note: '')});
      expect(cubit.state.dirty, isFalse);
      await cubit.close();
    });
  });

  group('save', () {
    test('success splits creates/updates, re-reads and emits saved', () async {
      final cubit = await loaded(
        sheet: _sheet(saved: {'s1': (id: 'a1', status: 'absent', note: '')}),
      );
      cubit
        ..markAllPresent()
        ..mark('s1', 'late', 'kẹt xe');
      stubSave(const Result.success(null));
      stubFresh({
        's1': (id: 'a1', status: 'late', note: 'kẹt xe'),
        's2': (id: 'a2', status: 'present', note: ''),
        's3': (id: 'a3', status: 'present', note: ''),
      });
      final effects = <TeacherAttendanceEffect>[];
      final sub = cubit.stream.listen((s) => effects.add(s.effect));
      await cubit.save();
      await pumpEventQueue();
      final captured = verify(
        () => repo.saveAttendances(
          'sess',
          creates: captureAny(named: 'creates'),
          updates: captureAny(named: 'updates'),
        ),
      ).captured;
      expect((captured[0] as Map).keys, ['s2', 's3']);
      final updates =
          captured[1]
              as Map<String, ({String id, TeacherAttendanceEntry entry})>;
      expect(updates['s1']!.id, 'a1');
      expect(updates['s1']!.entry, (status: 'late', note: 'kẹt xe'));
      final s = cubit.state;
      expect(s.saving, isFalse);
      expect(s.dirty, isFalse);
      expect(s.touched, isFalse);
      expect(s.sync, TeacherAttendanceSync.idle);
      expect(effects, contains(TeacherAttendanceEffect.saved));
      await sub.cancel();
      await cubit.close();
    });

    test('network failure stores the draft and schedules a retry', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      stubSave(const Result.failure(_network));
      await cubit.save();
      expect(store.data['sess']!.length, 3);
      expect(cubit.state.sync, TeacherAttendanceSync.pending);
      expect(cubit.state.saveFailure, isNull);
      expect(timers.single.duration, const Duration(seconds: 30));
      await cubit.close();
    });

    test(
      'network failure without storage goes offline, then save stores locally',
      () async {
        final cubit = await loaded();
        cubit.markAllPresent();
        store.failWrites = true;
        stubSave(const Result.failure(_network));
        await cubit.save();
        expect(cubit.state.sync, TeacherAttendanceSync.offline);
        expect(cubit.state.saveFailure, _network);

        // Nút "Lưu khi có mạng": thử lưu tạm lại
        store.failWrites = false;
        final effects = <TeacherAttendanceEffect>[];
        final sub = cubit.stream.listen((s) => effects.add(s.effect));
        await cubit.save();
        await pumpEventQueue();
        expect(store.data['sess']!.length, 3);
        expect(cubit.state.sync, TeacherAttendanceSync.pending);
        expect(effects, contains(TeacherAttendanceEffect.localSaved));
        expect(timers.last.duration, const Duration(seconds: 30));
        await sub.cancel();
        await cubit.close();
      },
    );

    test('editing while pending updates the stored draft', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      stubSave(const Result.failure(_network));
      await cubit.save();
      cubit.mark('s2', 'absent', '');
      await pumpEventQueue();
      expect(store.data['sess']!['s2'], (status: 'absent', note: ''));
      await cubit.close();
    });

    test(
      'timer retry reads the server first and keeps the typed draft',
      () async {
        final cubit = await loaded();
        cubit.markAllPresent();
        stubSave(const Result.failure(_network));
        await cubit.save();
        // Trong lúc chờ, người khác đã tạo bản ghi s1 → retry phải PUT s1
        stubFresh({'s1': (id: 'a1', status: 'absent', note: '')});
        stubSave(const Result.success(null));
        clearInteractions(repo);
        timers.last.fire();
        await pumpEventQueue();
        final captured = verify(
          () => repo.saveAttendances(
            'sess',
            creates: captureAny(named: 'creates'),
            updates: captureAny(named: 'updates'),
          ),
        ).captured;
        expect((captured[0] as Map).keys, ['s2', 's3']);
        expect((captured[1] as Map).keys, ['s1']);
        verify(() => repo.sessionAttendances('sess')).called(2);
        expect(cubit.state.sync, TeacherAttendanceSync.idle);
        expect(store.data, isEmpty);
        await cubit.close();
      },
    );

    test('409 conflict asks to reload; reload takes the server rows', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      stubSave(const Result.failure(_conflict));
      final effects = <TeacherAttendanceEffect>[];
      final sub = cubit.stream.listen((s) => effects.add(s.effect));
      await cubit.save();
      await pumpEventQueue();
      expect(effects, contains(TeacherAttendanceEffect.conflict));
      expect(cubit.state.sync, TeacherAttendanceSync.idle);
      expect(cubit.state.saving, isFalse);
      // Không ghi đè ngầm: chỉ gửi 1 lần
      verify(
        () => repo.saveAttendances(
          'sess',
          creates: any(named: 'creates'),
          updates: any(named: 'updates'),
        ),
      ).called(1);

      // Tải bản mới nhất: nháp đang nhập thay bằng dữ liệu server
      stubSheet(_sheet(saved: {'s1': (id: 'x', status: 'absent', note: '')}));
      await cubit.reloadAfterConflict();
      expect(cubit.state.draft, {'s1': (status: 'absent', note: '')});
      expect(cubit.state.saved['s1']!.id, 'x');
      await sub.cancel();
      await cubit.close();
    });

    test('conflict reload after an offline draft clears it first', () async {
      store.data['sess'] = {'s1': (status: 'late', note: '')};
      final cubit = await loaded();
      // Retry ngay khi mở: server báo conflict
      stubFresh(const {});
      stubSave(const Result.failure(_conflict));
      timers.single.fire();
      await pumpEventQueue();
      stubSheet(_sheet(saved: {'s1': (id: 'x', status: 'absent', note: '')}));
      await cubit.reloadAfterConflict();
      expect(store.clears, 1);
      expect(cubit.state.draft, {'s1': (status: 'absent', note: '')});
      await cubit.close();
    });

    test('422 marks the session as not started', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      stubSave(const Result.failure(_notStarted));
      await cubit.save();
      expect(cubit.state.notStarted, isTrue);
      expect(cubit.state.sync, TeacherAttendanceSync.idle);
      expect(cubit.state.saveFailure, isNull);
      await cubit.close();
    });

    test('other errors keep the draft; pending becomes failed', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      stubSave(const Result.failure(_network));
      await cubit.save();
      expect(cubit.state.sync, TeacherAttendanceSync.pending);
      stubFresh(const {});
      stubSave(const Result.failure(_server));
      await cubit.retry();
      expect(cubit.state.sync, TeacherAttendanceSync.failed);
      expect(cubit.state.saveFailure, _server);
      expect(cubit.state.draft.length, 3);
      expect(cubit.state.dirty, isTrue);
      await cubit.close();
    });

    test('ignores a second save while one is running', () async {
      final cubit = await loaded();
      cubit.markAllPresent();
      final gate = Completer<ApiResult<void>>();
      when(
        () => repo.saveAttendances(
          'sess',
          creates: any(named: 'creates'),
          updates: any(named: 'updates'),
        ),
      ).thenAnswer((_) => gate.future);
      stubFresh(const {});
      final first = cubit.save();
      await cubit.save();
      gate.complete(const Result.success(null));
      await first;
      verify(
        () => repo.saveAttendances(
          'sess',
          creates: any(named: 'creates'),
          updates: any(named: 'updates'),
        ),
      ).called(1);
      await cubit.close();
    });
  });

  test('close cancels the retry timer', () async {
    final cubit = await loaded();
    cubit.markAllPresent();
    stubSave(const Result.failure(_network));
    await cubit.save();
    final timer = timers.single;
    expect(timer.isActive, isTrue);
    await cubit.close();
    expect(timer.isActive, isFalse);
  });

  testWidgets('real Timer retries after retryEvery', (tester) async {
    stubSheet(_sheet());
    final cubit = TeacherAttendanceCubit(
      repository: repo,
      classId: 'c1',
      sessionId: 'sess',
      draftStore: store,
      retryEvery: const Duration(seconds: 5),
      now: () => _clock,
    );
    await tester.runAsync(cubit.load);
    cubit.markAllPresent();
    stubSave(const Result.failure(_network));
    await cubit.save();
    expect(cubit.state.sync, TeacherAttendanceSync.pending);
    stubFresh(const {});
    stubSave(const Result.success(null));
    await tester.pump(const Duration(seconds: 4));
    expect(cubit.state.sync, TeacherAttendanceSync.pending);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(cubit.state.sync, TeacherAttendanceSync.idle);
    await cubit.close();
  });
}
