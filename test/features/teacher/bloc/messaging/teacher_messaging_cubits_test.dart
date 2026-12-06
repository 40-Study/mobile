import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_contacts_cubit.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_conversation_cubit.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_discussions_cubit.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_messages_cubit.dart';
import 'package:study/features/teacher/data/teacher_realtime.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

import '../../repository/_teacher_api_mock.dart';

class _Messaging extends Mock implements TeacherMessagingRepository {}

/// Realtime giả: không mở socket, ghi lại connect/dispose.
class _FakeRealtime extends TeacherRealtime {
  _FakeRealtime({required super.onEvent, required super.onStatus})
    : super(api: MockTeacherApi(), channels: const []);
  int connects = 0, disposes = 0;
  @override
  Future<void> connect() async => connects++;
  @override
  void dispose() => disposes++;
}

const _boom = ServerFailure(statusCode: 500);
const _ok = Result<void, Failure>.success(null);

ApiResult<TeacherConversationPage> _conv(String id, {bool blocked = false}) =>
    Result.success(
      TeacherConversationPage(
        [
          {'id': id},
        ],
        60,
        blocked: blocked,
      ),
    );

void main() {
  late _Messaging messaging;
  setUp(() => messaging = _Messaging());

  group('TeacherConversationCubit', () {
    TeacherConversationCubit cubit() =>
        TeacherConversationCubit(messaging: messaging, conversationId: 'cv');

    setUp(() {
      when(
        () => messaging.conversation('cv', page: any(named: 'page')),
      ).thenAnswer((i) async => _conv('p${i.namedArguments[#page]}'));
    });

    test('send ignores duplicates while a send is pending', () async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => messaging.sendMessage('cv', 'Chào'),
      ).thenAnswer((_) => pending.future);
      final c = cubit();
      await c.load();
      final first = c.send('  Chào ');
      expect(c.state.sending, isTrue);
      expect(await c.send('Chào'), isNull);
      pending.complete(_ok);
      expect((await first)!.isSuccess, isTrue);
      expect(c.state.sending, isFalse);
      verify(() => messaging.sendMessage('cv', 'Chào')).called(1);
      await c.close();
    });

    test('send is skipped when blank or blocked', () async {
      when(
        () => messaging.conversation('cv', page: 1),
      ).thenAnswer((_) async => _conv('p1', blocked: true));
      final c = cubit();
      expect(await c.send('   '), isNull);
      await c.load();
      expect(c.state.blocked, isTrue);
      expect(await c.send('Hi'), isNull);
      verifyNever(() => messaging.sendMessage(any(), any()));
      await c.close();
    });

    test('older/newer paging and success returns to page 1', () async {
      when(
        () => messaging.sendMessage('cv', 'Hi'),
      ).thenAnswer((_) async => _ok);
      final c = cubit();
      await c.load();
      await c.goTo(2);
      expect(c.state.page, 2);
      expect(c.state.load.data!.messages.single['id'], 'p2');
      await c.goTo(1);
      expect(c.state.load.data!.messages.single['id'], 'p1');
      await c.goTo(2);
      await c.send('Hi');
      expect(c.state.page, 1);
      expect(c.state.load.data!.messages.single['id'], 'p1');
      await c.close();
    });

    test('send failure keeps the page and still reloads', () async {
      when(
        () => messaging.sendMessage('cv', 'Hi'),
      ).thenAnswer((_) async => const Result.failure(_boom));
      final c = cubit();
      await c.goTo(2);
      expect((await c.send('Hi'))!.errorOrNull, _boom);
      expect(c.state.page, 2);
      verify(() => messaging.conversation('cv', page: 2)).called(2);
      await c.close();
    });

    test('realtime event reloads; close disposes the socket once', () async {
      late _FakeRealtime socket;
      final c = cubit()
        ..connectRealtime(
          ({required onEvent, required onStatus}) =>
              socket = _FakeRealtime(onEvent: onEvent, onStatus: onStatus),
        )
        // Gọi lại không mở socket thứ hai
        ..connectRealtime(
          ({required onEvent, required onStatus}) =>
              throw StateError('second socket'),
        );
      expect(socket.connects, 1);
      socket.onStatus(true);
      expect(c.state.connected, isTrue);
      socket.onEvent();
      await pumpEventQueue();
      verify(() => messaging.conversation('cv', page: 1)).called(1);
      await c.close();
      expect(socket.disposes, 1);
      // Sự kiện về sau khi đóng bị bỏ qua
      socket
        ..onEvent()
        ..onStatus(false);
      await pumpEventQueue();
      verifyNever(() => messaging.conversation('cv', page: 1));
    });

    test('closing while a send is pending does not emit', () async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => messaging.sendMessage('cv', 'Hi'),
      ).thenAnswer((_) => pending.future);
      final c = cubit();
      final sending = c.send('Hi');
      await c.close();
      pending.complete(_ok);
      expect((await sending)!.isSuccess, isTrue);
      verifyNever(
        () => messaging.conversation(any(), page: any(named: 'page')),
      );
    });
  });

  test('TeacherMessagesCubit pages conversations', () async {
    when(() => messaging.conversations(page: any(named: 'page'))).thenAnswer(
      (i) async => Result.success(
        TeacherMessagingPage([
          {'id': 'c${i.namedArguments[#page]}'},
        ], 25),
      ),
    );
    final c = TeacherMessagesCubit(messaging: messaging);
    await c.load();
    await c.goTo(2);
    expect(c.state.load.data!.items.single['id'], 'c2');
    await c.close();
  });

  group('TeacherDiscussionsCubit', () {
    test('local list pages without refetching; filter resets page', () async {
      when(
        () => messaging.discussions(
          lessonId: 'l1',
          courseId: null,
          unanswered: any(named: 'unanswered'),
          page: any(named: 'page'),
        ),
      ).thenAnswer(
        (i) async => Result.success(
          TeacherDiscussionList(
            const [],
            local: i.namedArguments[#unanswered] as bool,
          ),
        ),
      );
      final c = TeacherDiscussionsCubit(messaging: messaging, lessonId: 'l1');
      await c.load();
      await c.goTo(2);
      expect(c.state.page, 2);
      verify(
        () => messaging.discussions(
          lessonId: 'l1',
          courseId: null,
          unanswered: true,
          page: any(named: 'page'),
        ),
      ).called(1);
      await c.setUnanswered(false);
      expect(c.state.page, 1);
      await c.goTo(2);
      verify(
        () => messaging.discussions(
          lessonId: 'l1',
          courseId: null,
          unanswered: false,
          page: 2,
        ),
      ).called(1);
      await c.close();
    });

    test('TeacherDiscussionCubit reply reloads the post', () async {
      when(
        () => messaging.discussion('p'),
      ).thenAnswer((_) async => const Result.success({'slug': 'p'}));
      when(
        () => messaging.replyDiscussion('p', 'Đáp'),
      ).thenAnswer((_) async => _ok);
      final c = TeacherDiscussionCubit(messaging: messaging, slug: 'p');
      await c.load();
      await c.reply('Đáp');
      verify(() => messaging.discussion('p')).called(2);
      await c.close();
    });
  });

  test('TeacherContactsCubit keeps class filters after narrowing', () async {
    when(() => messaging.contacts(kind: 'all')).thenAnswer(
      (_) async => const Result.success({
        'contacts': <dynamic>[],
        'filters': {
          'classes': [
            {'id': 'c1'},
          ],
        },
      }),
    );
    when(() => messaging.contacts(kind: 'all', classId: 'c1')).thenAnswer(
      (_) async => const Result.success({
        'contacts': <dynamic>[],
        'filters': <String, dynamic>{},
      }),
    );
    when(
      () => messaging.contacts(kind: 'parent', classId: 'c1'),
    ).thenAnswer((_) async => const Result.failure(_boom));
    final c = TeacherContactsCubit(messaging: messaging);
    await c.load();
    await c.setClass('c1');
    expect(c.state.classes.single['id'], 'c1');
    await c.setKind('parent');
    expect(c.state.kind, 'parent');
    expect(c.state.load.failure, _boom);
    expect(c.state.classes, hasLength(1));
    await c.close();
  });
}
