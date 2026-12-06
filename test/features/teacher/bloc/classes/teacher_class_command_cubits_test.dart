import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_editor_cubit.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_members_cubit.dart';
import 'package:study/features/teacher/bloc/classes/teacher_start_now_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_start_now_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

class _Classes extends Mock implements TeacherClassRepository {}

const _input = TeacherClassInput(name: 'Lớp', status: 'active');
const _failure = ServerFailure(statusCode: 500);
const _opened = TeacherStartNowResult(
  sessionId: 's1',
  livestreamId: 'l1',
  alreadyRunning: false,
);

void main() {
  late _Classes classes;

  setUpAll(() => registerFallbackValue(_input));

  setUp(() => classes = _Classes());

  group('TeacherClassEditorCubit', () {
    test('create posts without checking permission', () async {
      when(
        () => classes.createClass(any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherClassEditorCubit(classes: classes);
      await cubit.save(_input);
      expect(cubit.state.submit.isSuccess, isTrue);
      expect(cubit.state.submit.result, isTrue);
      verifyNever(() => classes.classDetail(any()));
      await cubit.close();
    });

    test('update re-checks can_manage then puts', () async {
      when(() => classes.classDetail('c1')).thenAnswer(
        (_) async =>
            Result.success(TeacherClassData({'id': 'c1', 'can_manage': true})),
      );
      when(
        () => classes.updateClass('c1', any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherClassEditorCubit(classes: classes, classId: 'c1');
      await cubit.save(_input);
      expect(cubit.state.submit.isSuccess, isTrue);
      verify(() => classes.updateClass('c1', _input)).called(1);
      await cubit.close();
    });

    for (final json in [
      {'id': 'c1', 'can_manage': false},
      // Lớp lưu trữ: canManage = false dù BE trả can_manage
      {'id': 'c1', 'can_manage': true, 'status': 'archived'},
    ]) {
      test('lost permission blocks the write: $json', () async {
        when(
          () => classes.classDetail('c1'),
        ).thenAnswer((_) async => Result.success(TeacherClassData(json)));
        final cubit = TeacherClassEditorCubit(classes: classes, classId: 'c1');
        await cubit.save(_input);
        expect(cubit.state.noPermission, isTrue);
        expect(cubit.state.submit.status, TeacherSubmitStatus.failure);
        verifyNever(() => classes.updateClass(any(), any()));
        await cubit.close();
      });
    }

    test('write failure is exposed and a new save clears it', () async {
      when(
        () => classes.createClass(any()),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = TeacherClassEditorCubit(classes: classes);
      await cubit.save(_input);
      expect(cubit.state.submit.failure, _failure);
      final completer = Completer<ApiResult<void>>();
      when(
        () => classes.createClass(any()),
      ).thenAnswer((_) => completer.future);
      final pending = cubit.save(_input);
      expect(cubit.state.saving, isTrue);
      expect(cubit.state.submit.failure, isNull);
      // Đang lưu thì bỏ qua lần bấm thứ hai
      await cubit.save(_input);
      completer.complete(const Result.success(null));
      await pending;
      verify(() => classes.createClass(any())).called(2);
      await cubit.close();
    });
  });

  group('TeacherStartNowCubit', () {
    TeacherStartNowCubit build() =>
        TeacherStartNowCubit(classes: classes, classId: 'c1');

    void reply(String? code, {String? retry}) =>
        when(
          () => classes.startNow(
            'c1',
            durationMinutes: any(named: 'durationMinutes'),
            topic: any(named: 'topic'),
            sessionId: any(named: 'sessionId'),
          ),
        ).thenAnswer(
          (_) async => TeacherStartNowAttempt(
            code == null
                ? const Result.success(_opened)
                : Result.failure(ServerFailure(code: code, statusCode: 409)),
            retrySessionId: retry,
          ),
        );

    test('success exposes the opened session', () async {
      reply(null);
      final cubit = build();
      await cubit.submit(minutes: 45, topic: 'x');
      expect(cubit.state.result, same(_opened));
      verify(
        () => classes.startNow('c1', durationMinutes: 45, topic: 'x'),
      ).called(1);
      await cubit.close();
    });

    final cases = {
      'ERR_START_NOW_CLASS_OVERLAP': TeacherStartNowError.overlap,
      'ERR_START_NOW_TEACHER_OVERLAP': TeacherStartNowError.overlap,
      'ERR_ROOM_NOT_OPEN': TeacherStartNowError.roomNotOpen,
      'ERR_START_NOW_SESSION_GONE': TeacherStartNowError.gone,
      'ERR_START_NOW_TOO_LATE': TeacherStartNowError.other,
    };
    for (final MapEntry(key: code, value: kind) in cases.entries) {
      test('$code → $kind', () async {
        reply(code);
        final cubit = build();
        await cubit.submit(minutes: 60, topic: '');
        expect(cubit.state.error, kind);
        expect(cubit.state.failure?.code, code);
        expect(cubit.state.busy, isFalse);
        await cubit.close();
      });
    }

    test('overlap blocks until the duration changes', () async {
      reply('ERR_START_NOW_CLASS_OVERLAP');
      final cubit = build();
      await cubit.submit(minutes: 60, topic: '');
      expect(cubit.state.blocked, isTrue);
      cubit.durationChanged();
      expect(cubit.state.error, isNull);
      expect(cubit.state.blocked, isFalse);
      await cubit.close();
    });

    test('duration change keeps non-overlap errors', () async {
      reply('ERR_START_NOW_SESSION_GONE');
      final cubit = build();
      await cubit.submit(minutes: 60, topic: '');
      cubit.durationChanged();
      expect(cubit.state.error, TeacherStartNowError.gone);
      expect(cubit.state.blocked, isTrue);
      await cubit.close();
    });

    test('room not open retries with the kept session id', () async {
      reply('ERR_ROOM_NOT_OPEN', retry: 'kept');
      final cubit = build();
      await cubit.submit(minutes: 60, topic: '');
      expect(cubit.state.retry, isTrue);
      expect(cubit.state.retrySessionId, 'kept');
      expect(cubit.state.blocked, isFalse);
      // Lần thử lại không trả id mới vẫn giữ id cũ
      reply('ERR_ROOM_NOT_OPEN');
      await cubit.submit(minutes: 60, topic: '');
      verify(
        () => classes.startNow(
          'c1',
          durationMinutes: 60,
          topic: '',
          sessionId: 'kept',
        ),
      ).called(1);
      expect(cubit.state.retrySessionId, 'kept');
      await cubit.close();
    });

    test('room not open without id cannot retry', () async {
      reply('ERR_ROOM_NOT_OPEN');
      final cubit = build();
      await cubit.submit(minutes: 60, topic: '');
      expect(cubit.state.blocked, isTrue);
      await cubit.close();
    });

    test('double submit sends a single request', () async {
      final completer = Completer<TeacherStartNowAttempt>();
      when(
        () => classes.startNow(
          'c1',
          durationMinutes: any(named: 'durationMinutes'),
          topic: any(named: 'topic'),
          sessionId: any(named: 'sessionId'),
        ),
      ).thenAnswer((_) => completer.future);
      final cubit = build();
      final first = cubit.submit(minutes: 60, topic: '');
      await cubit.submit(minutes: 60, topic: '');
      completer.complete(const TeacherStartNowAttempt(Result.success(_opened)));
      await first;
      verify(
        () => classes.startNow(
          'c1',
          durationMinutes: 60,
          topic: '',
          sessionId: any(named: 'sessionId'),
        ),
      ).called(1);
      await cubit.close();
    });
  });

  group('TeacherClassMembersCubit', () {
    TeacherClassMembersCubit build({bool teachers = false}) =>
        TeacherClassMembersCubit(
          classes: classes,
          classId: 'c1',
          teachers: teachers,
        );

    test('blank keyword does not search', () async {
      final cubit = build();
      await cubit.search('   ');
      verifyNever(
        () => classes.searchMembers(
          any(),
          teachers: any(named: 'teachers'),
          keyword: any(named: 'keyword'),
        ),
      );
      await cubit.close();
    });

    test('search failure keeps previous rows', () async {
      when(
        () => classes.searchMembers('c1', teachers: false, keyword: 'an'),
      ).thenAnswer(
        (_) async => const Result.success([
          {'id': 's1'},
        ]),
      );
      final cubit = build();
      await cubit.search(' an ');
      expect(cubit.state.rows?.single['id'], 's1');
      when(
        () => classes.searchMembers('c1', teachers: false, keyword: 'x'),
      ).thenAnswer((_) async => const Result.failure(_failure));
      await cubit.search('x');
      expect(cubit.state.failure, _failure);
      expect(cubit.state.rows?.single['id'], 's1');
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('adding a teacher sends the role and marks added', () async {
      when(
        () => classes.addMember(
          'c1',
          teachers: true,
          personId: 't1',
          role: 'primary',
        ),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = build(teachers: true);
      await cubit.add({'id': 't1'}, role: 'primary');
      expect(cubit.state.added, isTrue);
      await cubit.close();
    });

    test('add failure re-enables the sheet', () async {
      when(
        () => classes.addMember(
          'c1',
          teachers: false,
          personId: 's1',
          role: any(named: 'role'),
        ),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build();
      await cubit.add({'id': 's1'});
      expect(cubit.state.added, isFalse);
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.failure, _failure);
      await cubit.close();
    });
  });
}
