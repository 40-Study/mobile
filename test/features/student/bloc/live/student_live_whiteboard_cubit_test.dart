import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_whiteboard_cubit.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

import 'student_live_fakes.dart';

Map<String, Object?> _rect(String id, {int version = 1, double x = 0}) => {
  'id': id,
  'type': 'rectangle',
  'x': x,
  'y': 0,
  'width': 10,
  'height': 10,
  'version': version,
};

// Gói tới qua microtask, emit gộp qua Timer → cần 2 vòng event loop
Future<void> _flush() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

class _DeferredWhiteboardRepository extends FakeStudentLiveCollabRepository {
  Completer<ApiResult<StudentLiveWhiteboardSnapshot>>? snapshotGate;

  @override
  Future<ApiResult<StudentLiveWhiteboardSnapshot>> getWhiteboardSnapshot(
    String sessionId,
  ) {
    final immediate = super.getWhiteboardSnapshot(sessionId);
    return snapshotGate?.future ?? immediate;
  }
}

void main() {
  group('StudentLiveWhiteboardCubit', () {
    late _DeferredWhiteboardRepository repository;
    late FakeStudentLiveConnector connector;
    late StudentLiveWhiteboardCubit cubit;

    setUp(() {
      repository = _DeferredWhiteboardRepository()
        ..snapshot = Result.success(
          StudentLiveWhiteboardSnapshot(
            elements: [
              _rect('r1'),
              {'id': 'img', 'type': 'image'},
            ],
            version: 3,
          ),
        );
      connector = FakeStudentLiveConnector();
      cubit = StudentLiveWhiteboardCubit(
        repository,
        connector,
        emitDelay: Duration.zero,
      )..setAccess(hostId: 'host', locked: false);
    });

    tearDown(() async {
      await cubit.close();
      await connector.dispose();
    });

    void pushUpdate(Object payload, {String sender = 'host'}) =>
        connector.pushData(StudentLiveTopics.whiteboard, {
          'type': 'whiteboard_event',
          'action': 'update',
          'payload': payload is String ? payload : jsonEncode(payload),
        }, sender: sender);

    test('should load snapshot and skip unknown element types', () async {
      await cubit.start('s1');
      expect(cubit.state.status, StudentLiveWhiteboardStatus.success);
      expect(cubit.state.elements.map((e) => e.id), ['r1']);
      expect(cubit.state.version, 3);
    });

    test(
      'should keep snapshot image files and merge event file additions',
      () async {
        repository.snapshot = Result.success(
          StudentLiveWhiteboardSnapshot(
            elements: [
              {
                'id': 'img1',
                'type': 'image',
                'fileId': 'f1',
                'width': 100,
                'height': 50,
              },
            ],
            version: 3,
            files: const {
              'f1': {'dataURL': 'https://cdn.example.test/first.png'},
            },
          ),
        );
        await cubit.start('s1');
        expect(cubit.state.isEmpty, isFalse);
        expect(cubit.state.elements.single.fileId, 'f1');
        expect(cubit.state.files['f1'], {
          'dataURL': 'https://cdn.example.test/first.png',
        });
        final oldState = cubit.state;
        pushUpdate({
          'elements': <Object?>[],
          'files': {
            'f2': {'dataURL': 'https://cdn.example.test/next.png'},
          },
          'version': 4,
        });
        await _flush();
        expect(cubit.state.files.keys, containsAll(['f1', 'f2']));
        expect(oldState.files.keys, ['f1']);
      },
    );

    test(
      'should retain realtime file URL when older snapshot completes later',
      () async {
        await cubit.start('s1');
        final gate = Completer<ApiResult<StudentLiveWhiteboardSnapshot>>();
        repository.snapshotGate = gate;
        final loading = cubit.reload();
        pushUpdate({
          'elements': <Object?>[],
          'files': {
            'f1': {'dataURL': 'https://cdn.example.test/new.png'},
          },
          'version': 4,
        });
        await _flush();
        gate.complete(
          const Result.success(
            StudentLiveWhiteboardSnapshot(
              elements: [],
              version: 3,
              files: {
                'f1': {'dataURL': 'https://cdn.example.test/old.png'},
                'f2': {'dataURL': 'https://cdn.example.test/other.png'},
              },
            ),
          ),
        );
        await loading;
        expect(cubit.state.files['f1'], {
          'dataURL': 'https://cdn.example.test/new.png',
        });
        expect(cubit.state.files, contains('f2'));
        repository.snapshotGate = null;
        repository.snapshot = const Result.success(
          StudentLiveWhiteboardSnapshot(
            elements: [],
            version: 4,
            files: {
              'f1': {'dataURL': 'https://cdn.example.test/refreshed.png'},
            },
          ),
        );
        await cubit.reload();
        expect(cubit.state.files['f1'], {
          'dataURL': 'https://cdn.example.test/refreshed.png',
        });
      },
    );

    test('should merge web update keeping newer element versions', () async {
      await cubit.start('s1');
      pushUpdate([_rect('r1', version: 2, x: 50), _rect('r2')]);
      await _flush();
      expect(cubit.state.elements.map((e) => e.id), ['r1', 'r2']);
      expect(cubit.state.elements.first.x, 50);
      // Bản cũ hơn tới muộn không được đè
      pushUpdate([_rect('r1', x: 99)]);
      await _flush();
      expect(cubit.state.elements.first.x, 50);
    });

    test(
      'should apply next version and reload snapshot on version gap',
      () async {
        await cubit.start('s1');
        pushUpdate({
          'elements': [_rect('r2')],
          'version': 4,
        });
        await _flush();
        expect(cubit.state.version, 4);
        expect(repository.snapshotCalls, 1);
        pushUpdate({
          'elements': [_rect('r3')],
          'version': 9,
        });
        await _flush();
        await _flush();
        // Áp phần tử trước rồi mới tải lại snapshot để đồng bộ
        expect(repository.snapshotCalls, 2);
        expect(cubit.state.elements.map((e) => e.id), contains('r3'));
        // Snapshot cũ (v3) không kéo version lùi → lần sau không reload nữa
        expect(cubit.state.version, 9);
        pushUpdate({
          'elements': [_rect('r4')],
          'version': 10,
        });
        await _flush();
        expect(repository.snapshotCalls, 2);
      },
    );

    test('should reload snapshot when payload is malformed', () async {
      await cubit.start('s1');
      pushUpdate('{not json');
      await _flush();
      expect(repository.snapshotCalls, 2);
    });

    test(
      'should accept teacher event relayed by backend while locked',
      () async {
        await cubit.start('s1');
        cubit.setAccess(locked: true);
        // REST `/whiteboard/:id/event` → backend SendData: không có sender
        connector.pushData(StudentLiveTopics.whiteboard, {
          'type': 'whiteboard_event',
          'action': 'update',
          'payload': jsonEncode({
            'elements': [_rect('t1')],
            'version': 4,
          }),
        });
        await _flush();
        expect(cubit.state.elements.map((e) => e.id), contains('t1'));
        expect(cubit.state.version, 4);
        expect(repository.snapshotCalls, 1);
      },
    );

    test('should merge same-version event without reloading', () async {
      await cubit.start('s1');
      pushUpdate({
        'elements': [_rect('r1', version: 5, x: 7)],
        'version': 3,
      });
      await _flush();
      expect(cubit.state.elements.single.x, 7);
      expect(repository.snapshotCalls, 1);
    });

    test('should discard non-host strokes while board is locked', () async {
      await cubit.start('s1');
      cubit.setAccess(locked: true);
      pushUpdate([_rect('s1')], sender: 'student');
      await _flush();
      expect(cubit.state.elements.map((e) => e.id), ['r1']);
      pushUpdate([_rect('h1')]);
      await _flush();
      expect(cubit.state.elements.map((e) => e.id), ['r1', 'h1']);
    });

    test('should follow lock control only from host', () async {
      await cubit.start('s1');
      connector.pushData(StudentLiveTopics.whiteboard, {
        'type': 'whiteboard_control',
        'action': 'unpublish',
      }, sender: 'student');
      await _flush();
      expect(cubit.state.locked, isFalse);
      connector.pushData(StudentLiveTopics.whiteboard, {
        'type': 'whiteboard_control',
        'action': 'unpublish',
      }, sender: 'host');
      await _flush();
      expect(cubit.state.locked, isTrue);
    });

    test('should reload snapshot after disconnected then rejoin', () async {
      await cubit.start('s1');
      for (final link in const [
        StudentLiveLinkState.disconnected,
        StudentLiveLinkState.connecting,
        StudentLiveLinkState.connected,
      ]) {
        connector.push(StudentLiveRoomSnapshot(linkState: link));
        await _flush();
      }
      await _flush();
      expect(repository.snapshotCalls, 2);
    });

    test('should reload snapshot after reconnect', () async {
      await cubit.start('s1');
      connector
        ..push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.reconnecting,
          ),
        )
        ..push(
          const StudentLiveRoomSnapshot(
            linkState: StudentLiveLinkState.connected,
          ),
        );
      await _flush();
      await _flush();
      expect(repository.snapshotCalls, 2);
    });

    test('should show failure when first snapshot fails', () async {
      repository.snapshot = const Result.failure(NetworkFailure());
      await cubit.start('s1');
      expect(cubit.state.status, StudentLiveWhiteboardStatus.failure);
      expect(cubit.state.failure, const NetworkFailure());
    });
  });
}
