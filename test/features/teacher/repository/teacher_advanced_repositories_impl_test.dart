import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_live_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;

  setUp(() {
    api = MockTeacherApi();
    when(
      () => api.post(any(), data: any<dynamic>(named: 'data')),
    ).thenAnswer((_) async => <String, dynamic>{});
    when(
      () => api.put(any(), data: any<dynamic>(named: 'data')),
    ).thenAnswer((_) async => <String, dynamic>{});
    when(
      () => api.delete(any(), data: any<dynamic>(named: 'data')),
    ).thenAnswer((_) async => <String, dynamic>{});
  });

  group('TeacherLiveRepositoryImpl', () {
    late TeacherLiveRepositoryImpl repo;
    setUp(() => repo = TeacherLiveRepositoryImpl(api));

    test('createRoom posts the original payload', () async {
      await repo.createRoom(title: 'T', classId: 'c1', scheduledAt: 'iso');
      verify(
        () => api.post(
          '/livestream',
          data: {
            'title': 'T',
            'class_id': 'c1',
            'max_viewers': 100,
            'is_recorded': false,
            'scheduled_at': 'iso',
          },
        ),
      ).called(1);
    });

    test('join returns the token body; errors become failures', () async {
      api
          .whenPost('/livestream/s1/join')
          .thenAnswer(
            (_) async => {
              'data': {'token': 'tk'},
            },
          );
      expect((await repo.join('s1', 'GV')).valueOrNull, {'token': 'tk'});
      api
          .whenPost('/livestream/s2/join')
          .thenThrow(teacherDioError(403, {'code': 'FORBIDDEN'}));
      final failure = (await repo.join('s2', 'GV')).errorOrNull;
      expect((failure! as ServerFailure).code, 'FORBIDDEN');
    });

    test('moderate maps camera to /mute and kick has no source', () async {
      final person = {'identity': 'u1'};
      await repo.moderate('s1', person, 'mute_camera');
      await repo.moderate('s1', person, 'kick');
      await repo.moderate('s1', {'user_id': 'u2'}, 'mute');
      verify(
        () => api.post(
          '/livestream/s1/mute',
          data: {'user_id': 'u1', 'action': 'mute', 'source': 'camera'},
        ),
      ).called(1);
      verify(
        () => api.post(
          '/livestream/s1/kick',
          data: {'user_id': 'u1', 'action': 'kick'},
        ),
      ).called(1);
      verify(
        () => api.post(
          '/livestream/s1/mute',
          data: {'user_id': 'u2', 'action': 'mute', 'source': 'microphone'},
        ),
      ).called(1);
    });

    test('saveWhiteboard rejects a stale version without posting', () async {
      api
          .whenGet('/whiteboard/s1/snapshot')
          .thenAnswer((_) async => {'version': 5});
      final result = await repo.saveWhiteboard(
        's1',
        elements: const [],
        appState: const {},
        files: const {},
        version: 4,
        conflictMessage: 'Xung đột',
      );
      expect(result.errorOrNull, const UnknownFailure('Xung đột'));
      verifyNever(
        () => api.post(
          '/whiteboard/s1/snapshot',
          data: any<dynamic>(named: 'data'),
        ),
      );
    });

    test('saveWhiteboard merges server files and bumps version', () async {
      api
          .whenGet('/whiteboard/s1/snapshot')
          .thenAnswer(
            (_) async => {
              'version': 2,
              'files': {
                'f2': {'id': 'f2'},
              },
            },
          );
      final result = await repo.saveWhiteboard(
        's1',
        elements: const [
          {'id': 'e'},
        ],
        appState: const {'a': 1},
        files: const {
          'f1': {'id': 'f1'},
        },
        version: 2,
        conflictMessage: 'x',
      );
      final merged = {
        'f1': {'id': 'f1'},
        'f2': {'id': 'f2'},
      };
      expect(result.valueOrNull, merged);
      verify(
        () => api.post(
          '/whiteboard/s1/snapshot',
          data: {
            'session_id': 's1',
            'elements': [
              {'id': 'e'},
            ],
            'app_state': {'a': 1},
            'files': merged,
            'version': 3,
          },
        ),
      ).called(1);
    });

    test('broadcastWhiteboard sends the web event format', () async {
      await repo.broadcastWhiteboard('s1', {'version': 3});
      final data =
          verify(
                () => api.post(
                  '/whiteboard/s1/event',
                  data: captureAny<dynamic>(named: 'data'),
                ),
              ).captured.single
              as Map;
      expect(data['type'], 'whiteboard_event');
      expect(data['action'], 'update');
      expect(jsonDecode(data['payload'] as String), {'version': 3});
    });
  });

  group('TeacherContestRepositoryImpl', () {
    late TeacherContestRepositoryImpl repo;
    setUp(() => repo = TeacherContestRepositoryImpl(api));

    test('contests reads page items and total_count', () async {
      api
          .whenGet('/contests/manage')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'k1'},
              ],
              'total_count': 41,
            },
          );
      final page = (await repo.contests(page: 3)).valueOrNull!;
      expect(page.items.single['id'], 'k1');
      expect(page.total, 41);
      verify(
        () => api.get('/contests/manage', query: {'page': 3, 'limit': 20}),
      ).called(1);
    });

    test('save posts when creating and puts when editing', () async {
      final create = TeacherContestInput(
        title: 'A',
        description: '',
        quizId: 'q',
        start: DateTime.utc(2026),
        end: DateTime.utc(2026, 1, 2),
        durationMinutes: 30,
        maxParticipants: 10,
        isPublic: true,
      );
      await repo.save(create);
      await repo.save(create.copyWith(initial: {'id': 'k9'}));
      verify(() => api.post('/contests', data: create.toMap())).called(1);
      verify(
        () => api.put('/contests/k9', data: any<dynamic>(named: 'data')),
      ).called(1);
    });
  });

  group('TeacherMessagingRepositoryImpl', () {
    late TeacherMessagingRepositoryImpl repo;
    setUp(() => repo = TeacherMessagingRepositoryImpl(api));

    test('directConversation returns the conversation id', () async {
      api
          .whenPost('/conversations/direct')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'cv1'},
            },
          );
      expect((await repo.directConversation('u1')).valueOrNull, 'cv1');
      verify(
        () => api.post('/conversations/direct', data: {'user_id': 'u1'}),
      ).called(1);
    });

    test('conversation marks read only on page 1', () async {
      api
          .whenGet('/conversations/cv1')
          .thenAnswer((_) async => {'is_blocked': true});
      api
          .whenGet('/conversations/cv1/messages')
          .thenAnswer(
            (_) async => {
              'messages': [
                {'id': 'm1'},
              ],
              'total_count': 31,
            },
          );
      final first = (await repo.conversation('cv1')).valueOrNull!;
      expect(first.blocked, isTrue);
      expect(first.total, 31);
      await repo.conversation('cv1', page: 2);
      verify(() => api.post('/conversations/cv1/read')).called(1);
      verify(
        () => api.get(
          '/conversations/cv1/messages',
          query: {'page': 2, 'limit': 30},
        ),
      ).called(1);
    });

    test('sendMessage posts a TEXT message', () async {
      await repo.sendMessage('cv1', 'Chào');
      verify(
        () => api.post(
          '/conversations/cv1/messages',
          data: {'type': 'TEXT', 'content': 'Chào'},
        ),
      ).called(1);
    });

    test('lesson discussions page with limit when not filtered', () async {
      api
          .whenGet('/lessons/l1/discussions')
          .thenAnswer(
            (_) async => {
              'posts': [
                {'slug': 'p'},
              ],
              'total': 7,
            },
          );
      final list = (await repo.discussions(
        lessonId: 'l1',
        unanswered: false,
        page: 2,
      )).valueOrNull!;
      expect(list.local, isFalse);
      expect(list.total, 7);
      verify(
        () =>
            api.get('/lessons/l1/discussions', query: {'page': 2, 'limit': 20}),
      ).called(1);
    });
  });

  group('TeacherAiActionRepositoryImpl', () {
    late TeacherAiActionRepositoryImpl repo;
    setUp(() => repo = TeacherAiActionRepositoryImpl(api));

    test('sendMessage opens direct chat then posts the text', () async {
      api
          .whenPost('/conversations/direct')
          .thenAnswer((_) async => {'id': 'cv'});
      expect((await repo.sendMessage('u1', 'Hi')).isSuccess, isTrue);
      verify(
        () => api.post(
          '/conversations/cv/messages',
          data: {'type': 'TEXT', 'content': 'Hi'},
        ),
      ).called(1);
    });

    test('shared sheet actions map 401 like the parent side', () async {
      final options = RequestOptions(path: '/me/events');
      api
          .whenPost('/me/events')
          .thenThrow(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: options, statusCode: 401),
            ),
          );
      final failure = (await repo.createPersonalEvent({})).errorOrNull;
      expect(failure, isA<UnauthorizedFailure>());
    });

    test('cancelSession sends a reason only when present', () async {
      await repo.cancelSession('c1', 's1', '  ');
      await repo.cancelSession('c1', 's2', ' ốm ');
      verify(() => api.delete('/classes/c1/sessions/s1')).called(1);
      verify(
        () => api.delete(
          '/classes/c1/sessions/s2',
          data: {'cancel_reason': 'ốm'},
        ),
      ).called(1);
    });
  });

  group('TeacherVideoUploadRepositoryImpl', () {
    late Directory dir;
    late File file;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('teacher_upload');
      file = File('${dir.path}/a.mp4')..writeAsBytesSync(List.filled(10, 1));
    });
    tearDown(() => dir.delete(recursive: true));

    test(
      'a cancelled token stops before any chunk and is not an error',
      () async {
        api
            .whenPost('/videos/upload/init')
            .thenAnswer(
              (_) async => {'id': 'u1', 'chunk_size': 5, 'total_chunks': 2},
            );
        final cancel = CancelToken()..cancel('paused');
        final repo = TeacherVideoUploadRepositoryImpl(
          api,
          storageClient: Dio(),
        );
        final result = await repo.upload(
          file: file,
          fileName: 'a.mp4',
          resourceId: 'c1',
          cancelToken: cancel,
        );
        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull, isNull);
        verifyNever(
          () => api.post(
            '/videos/upload/presigned-urls',
            data: any<dynamic>(named: 'data'),
          ),
        );
        verifyNever(
          () => api.post(
            '/videos/upload/complete',
            data: any<dynamic>(named: 'data'),
          ),
        );
      },
    );

    test('an invalid session becomes uploadSessionInvalid', () async {
      api.whenPost('/videos/upload/init').thenAnswer((_) async => {'id': 'u1'});
      final result = await TeacherVideoUploadRepositoryImpl(api).upload(
        file: file,
        fileName: 'a.mp4',
        resourceId: 'c1',
        cancelToken: CancelToken(),
      );
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'teacher.uploadSessionInvalid'),
      );
    });

    test('dispose closes only a storage client the repo created', () async {
      final injected = Dio();
      addTearDown(injected.close);
      TeacherVideoUploadRepositoryImpl(api, storageClient: injected).dispose();
      // Client truyền vào vẫn dùng được (Dio đã đóng sẽ ném khi gửi request)
      injected.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(Response(requestOptions: o)),
        ),
      );
      await expectLater(injected.get<dynamic>('https://x.invalid'), completes);
      // Repo tự tạo client: dispose đóng nó (không ném)
      TeacherVideoUploadRepositoryImpl(api).dispose();
    });

    test('abort deletes the upload session', () async {
      await TeacherVideoUploadRepositoryImpl(api).abort('u1');
      verify(() => api.delete('/videos/upload/u1')).called(1);
    });
  });
}
