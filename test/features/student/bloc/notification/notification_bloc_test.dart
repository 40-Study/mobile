import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/bloc/notification/notification_state.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _StudentRepository extends Mock implements StudentRepository {}

NotificationModel _notif(String id, {bool isRead = false}) => NotificationModel(
  id: id,
  title: 'T$id',
  body: 'B$id',
  type: NotificationType.system,
  isRead: isRead,
  createdAt: DateTime(2026, 11, 1),
);

Future<void> _until(bool Function() condition) async {
  while (!condition()) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('NotificationBloc', () {
    late _StudentRepository repository;

    // State sau khi đã load trang 2, vẫn còn trang tiếp
    final page2State = NotificationSuccess(
      notifications: [_notif('1'), _notif('2')],
      unreadCount: 2,
      hasMore: true,
      currentPage: 2,
    );

    setUp(() {
      repository = _StudentRepository();
      when(
        () => repository.getUnreadNotificationCount(),
      ).thenAnswer((_) async => const Result.success(1));
    });

    blocTest<NotificationBloc, NotificationState>(
      'should keep currentPage and hasMore after marking one as read',
      build: () {
        when(
          () => repository.markNotificationRead('1'),
        ).thenAnswer((_) async => const Result.success(null));
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationMarkedRead('1')),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.currentPage, 2);
        expect(s.hasMore, isTrue);
        expect(s.notifications.first.isRead, isTrue);
        expect(s.pendingIds, isEmpty);
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should keep currentPage and hasMore after marking all as read',
      build: () {
        when(
          () => repository.markAllNotificationsRead(),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.success(0));
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationMarkedAllRead()),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.currentPage, 2);
        expect(s.hasMore, isTrue);
        expect(s.unreadCount, 0);
        expect(s.isMarkAllPending, isFalse);
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should fetch page 3 on load more after marking as read',
      build: () {
        when(
          () => repository.markNotificationRead('1'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer(
          (_) async => Result.success((
            items: [_notif('3')],
            hasMore: false,
            unreadCount: null,
          )),
        );
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) async {
        bloc.add(const NotificationMarkedRead('1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NotificationLoadMore());
      },
      verify: (bloc) {
        verify(() => repository.getNotifications(page: 3)).called(1);
        verifyNever(() => repository.getNotifications(page: 2));
        final s = bloc.state as NotificationSuccess;
        expect(s.notifications.map((n) => n.id), ['1', '2', '3']);
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should remove unread item and take count from reload only after delete succeeds',
      build: () {
        when(
          () => repository.deleteNotification('1'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer(
          (_) async => Result.success((
            items: [_notif('2')],
            hasMore: false,
            unreadCount: 1,
          )),
        );
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationDeleted('1')),
      expect: () => [
        // Pending: item vẫn còn trong list khi chờ server
        isA<NotificationSuccess>()
            .having((s) => s.notifications.map((n) => n.id), 'ids', ['1', '2'])
            .having((s) => s.pendingIds, 'pending', {'1'}),
        isA<NotificationSuccess>()
            .having((s) => s.notifications.map((n) => n.id), 'ids', ['2'])
            .having((s) => s.isLoadingMore, 'reloading', isTrue),
        isA<NotificationSuccess>()
            .having((s) => s.notifications.map((n) => n.id), 'ids', ['2'])
            .having((s) => s.unreadCount, 'unread', 1)
            .having((s) => s.isLoadingMore, 'reloading', isFalse)
            .having((s) => s.pendingIds, 'pending', isEmpty),
      ],
      verify: (_) => verifyNever(() => repository.getUnreadNotificationCount()),
    );

    blocTest<NotificationBloc, NotificationState>(
      'should keep server count when deleting a read item',
      build: () {
        when(
          () => repository.deleteNotification('r'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer(
          (_) async => Result.success((
            items: [_notif('2')],
            hasMore: false,
            unreadCount: 1,
          )),
        );
        return NotificationBloc(repository);
      },
      seed: () => NotificationSuccess(
        notifications: [_notif('r', isRead: true), _notif('2')],
        unreadCount: 1,
      ),
      act: (bloc) => bloc.add(const NotificationDeleted('r')),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.notifications.map((n) => n.id), ['2']);
        expect(s.unreadCount, 1);
        verifyNever(() => repository.getUnreadNotificationCount());
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should keep item and expose error when delete fails',
      build: () {
        when(() => repository.deleteNotification('1')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(message: 'notification not found', statusCode: 404),
          ),
        );
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationDeleted('1')),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.notifications.map((n) => n.id), ['1', '2']);
        expect(s.unreadCount, 2);
        expect(s.pendingIds, isEmpty);
        expect(
          s.actionError,
          const NotificationActionError(
            NotificationAction.delete,
            ServerFailure(message: 'notification not found', statusCode: 404),
          ),
        );
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should keep unread and expose error when mark read returns 403',
      build: () {
        when(() => repository.markNotificationRead('1')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(message: 'forbidden', statusCode: 403),
          ),
        );
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationMarkedRead('1')),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.notifications.first.isRead, isFalse);
        expect(s.unreadCount, 2);
        expect(
          s.actionError,
          const NotificationActionError(
            NotificationAction.markRead,
            ServerFailure(message: 'forbidden', statusCode: 403),
          ),
        );
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should emit failure when list returns 401',
      build: () {
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
        return NotificationBloc(repository);
      },
      act: (bloc) => bloc.add(const NotificationStarted()),
      expect: () => [
        const NotificationInProgress(),
        const NotificationFailure(UnauthorizedFailure()),
      ],
    );
    test(
      'should not skip shifted item when loading more after delete',
      () async {
        // Fake server phân trang offset trên list thay đổi được
        final server = List.generate(25, (i) => _notif('n$i'));
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer((inv) async {
          final page = inv.namedArguments[#page] as int;
          final start = (page - 1) * 20;
          final items = server.skip(start).take(20).toList();
          return Result.success((
            items: items,
            hasMore: start + 20 < server.length,
            unreadCount: server.where((n) => !n.isRead).length,
          ));
        });
        when(() => repository.deleteNotification(any())).thenAnswer((
          inv,
        ) async {
          final id = inv.positionalArguments.first as String;
          server.removeWhere((n) => n.id == id);
          return const Result.success(null);
        });
        final bloc = NotificationBloc(repository);

        bloc.add(const NotificationStarted());
        await bloc.stream.firstWhere((s) => s is NotificationSuccess);
        bloc.add(const NotificationDeleted('n0'));
        await bloc.stream.firstWhere(
          (s) =>
              s is NotificationSuccess &&
              s.pendingIds.isEmpty &&
              !s.isLoadingMore,
        );
        bloc.add(const NotificationLoadMore());
        final done =
            await bloc.stream.firstWhere(
                  (s) => s is NotificationSuccess && !s.isLoadingMore,
                )
                as NotificationSuccess;

        // n20 dịch lên trang 1 sau khi xóa n0 → vẫn phải có trong list
        expect(
          done.notifications.map((n) => n.id),
          List.generate(24, (i) => 'n${i + 1}'),
        );
        expect(done.unreadCount, 24);
        await bloc.close();
      },
    );

    test(
      'should fall back to refetching current page when reload after delete fails',
      () async {
        final server = List.generate(25, (i) => _notif('n$i'));
        var failReload = false;
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer((inv) async {
          if (failReload) {
            failReload = false;
            return const Result.failure(NetworkFailure());
          }
          final page = inv.namedArguments[#page] as int;
          final start = (page - 1) * 20;
          return Result.success((
            items: server.skip(start).take(20).toList(),
            hasMore: start + 20 < server.length,
            unreadCount: null,
          ));
        });
        when(() => repository.deleteNotification(any())).thenAnswer((
          inv,
        ) async {
          server.removeWhere((n) => n.id == inv.positionalArguments.first);
          failReload = true;
          return const Result.success(null);
        });
        final bloc = NotificationBloc(repository);

        bloc.add(const NotificationStarted());
        await bloc.stream.firstWhere((s) => s is NotificationSuccess);
        bloc.add(const NotificationDeleted('n0'));
        await bloc.stream.firstWhere(
          (s) =>
              s is NotificationSuccess &&
              s.pendingIds.isEmpty &&
              !s.isLoadingMore,
        );
        bloc.add(const NotificationLoadMore());
        await bloc.stream.firstWhere(
          (s) => s is NotificationSuccess && !s.isLoadingMore,
        );
        bloc.add(const NotificationLoadMore());
        final done =
            await bloc.stream.firstWhere(
                  (s) => s is NotificationSuccess && !s.isLoadingMore,
                )
                as NotificationSuccess;

        expect(
          done.notifications.map((n) => n.id),
          List.generate(24, (i) => 'n${i + 1}'),
        );
        await bloc.close();
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'should use unread_count from list response instead of counting page',
      build: () {
        when(
          () => repository.getNotifications(page: any(named: 'page')),
        ).thenAnswer(
          (_) async => Result.success((
            items: List.generate(20, (i) => _notif('$i')),
            hasMore: true,
            unreadCount: 30,
          )),
        );
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        return NotificationBloc(repository);
      },
      act: (bloc) => bloc.add(const NotificationStarted()),
      skip: 1,
      expect: () => [
        isA<NotificationSuccess>().having((s) => s.unreadCount, 'unread', 30),
      ],
      verify: (_) => verifyNever(() => repository.getUnreadNotificationCount()),
    );

    blocTest<NotificationBloc, NotificationState>(
      'should refetch server count after marking all as read',
      build: () {
        when(
          () => repository.markAllNotificationsRead(),
        ).thenAnswer((_) async => const Result.success(null));
        // Server vừa nhận 1 thông báo mới sau read-all
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.success(1));
        return NotificationBloc(repository);
      },
      seed: () => page2State,
      act: (bloc) => bloc.add(const NotificationMarkedAllRead()),
      verify: (bloc) {
        final s = bloc.state as NotificationSuccess;
        expect(s.unreadCount, 1);
        expect(s.notifications.every((n) => n.isRead), isTrue);
        verify(() => repository.getUnreadNotificationCount()).called(1);
      },
    );
    test(
      'should keep unread count at 0 when stale load more returns after mark all read',
      () async {
        final stalePage2 = Completer<ApiResult<NotificationPage>>();
        var page2Calls = 0;
        when(() => repository.getNotifications(page: 2)).thenAnswer((_) {
          page2Calls++;
          if (page2Calls == 1) return stalePage2.future;
          return Future.value(
            Result.success((
              items: [_notif('21', isRead: true)],
              hasMore: false,
              unreadCount: 0,
            )),
          );
        });
        when(
          () => repository.markAllNotificationsRead(),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.success(0));
        final bloc = NotificationBloc(repository)
          ..emit(
            NotificationSuccess(
              notifications: List.generate(20, (i) => _notif('$i')),
              unreadCount: 30,
              hasMore: true,
            ),
          );

        bloc.add(const NotificationLoadMore());
        await bloc.stream.firstWhere(
          (s) => s is NotificationSuccess && s.isLoadingMore,
        );
        bloc.add(const NotificationMarkedAllRead());
        await bloc.stream.firstWhere(
          (s) =>
              s is NotificationSuccess &&
              !s.isMarkAllPending &&
              s.unreadCount == 0,
        );
        // Trang 2 snapshot trước read-all trả muộn
        stalePage2.complete(
          Result.success((
            items: [_notif('21')],
            hasMore: false,
            unreadCount: 30,
          )),
        );
        final done =
            await bloc.stream.firstWhere(
                  (s) => s is NotificationSuccess && !s.isLoadingMore,
                )
                as NotificationSuccess;

        expect(done.unreadCount, 0);
        expect(done.notifications.every((n) => n.isRead), isTrue);
        expect(page2Calls, 2);
        await bloc.close();
      },
    );

    test(
      'should keep confirmed mark read when stale reload after delete returns',
      () async {
        final staleReload = Completer<ApiResult<NotificationPage>>();
        var reloadCalls = 0;
        when(() => repository.getNotifications(page: 1)).thenAnswer((_) {
          reloadCalls++;
          if (reloadCalls == 1) return staleReload.future;
          return Future.value(
            Result.success((
              items: [_notif('B', isRead: true)],
              hasMore: false,
              unreadCount: 0,
            )),
          );
        });
        when(
          () => repository.deleteNotification('A'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.markNotificationRead('B'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.success(0));
        final bloc = NotificationBloc(repository)
          ..emit(
            NotificationSuccess(
              notifications: [_notif('A'), _notif('B')],
              unreadCount: 2,
            ),
          );

        bloc.add(const NotificationDeleted('A'));
        await bloc.stream.firstWhere(
          (s) => s is NotificationSuccess && s.isLoadingMore,
        );
        bloc.add(const NotificationMarkedRead('B'));
        await bloc.stream.firstWhere(
          (s) =>
              s is NotificationSuccess &&
              !s.pendingIds.contains('B') &&
              s.notifications.any((n) => n.id == 'B' && n.isRead),
        );
        // Snapshot reload lấy trước khi B được đọc
        staleReload.complete(
          Result.success((
            items: [_notif('B')],
            hasMore: false,
            unreadCount: 1,
          )),
        );
        final done =
            await bloc.stream.firstWhere(
                  (s) => s is NotificationSuccess && !s.isLoadingMore,
                )
                as NotificationSuccess;

        expect(done.notifications.map((n) => n.id), ['B']);
        expect(done.notifications.single.isRead, isTrue);
        expect(done.unreadCount, 0);
        expect(reloadCalls, 2);
        await bloc.close();
      },
    );

    group('stale refetch limit', () {
      NotificationPage page(
        List<NotificationModel> items, {
        bool hasMore = false,
        int? unreadCount,
      }) => (items: items, hasMore: hasMore, unreadCount: unreadCount);

      test(
        'should not restore mark read when every delete reload round is stale',
        () async {
          final rounds = List.generate(
            3,
            (_) => Completer<ApiResult<NotificationPage>>(),
          );
          var reloadCalls = 0;
          when(
            () => repository.getNotifications(page: 1),
          ).thenAnswer((_) => rounds[reloadCalls++].future);
          when(
            () => repository.deleteNotification('A'),
          ).thenAnswer((_) async => const Result.success(null));
          when(
            () => repository.markNotificationRead(any()),
          ).thenAnswer((_) async => const Result.success(null));
          when(
            () => repository.getUnreadNotificationCount(),
          ).thenAnswer((_) async => const Result.success(0));
          final bloc = NotificationBloc(repository)
            ..emit(
              NotificationSuccess(
                notifications: [
                  _notif('A'),
                  _notif('B'),
                  _notif('C'),
                  _notif('D'),
                ],
                unreadCount: 4,
              ),
            );
          // Snapshot lấy trước mutation của từng lượt
          final stale = page([
            _notif('B'),
            _notif('C'),
            _notif('D'),
          ], unreadCount: 3);

          bloc.add(const NotificationDeleted('A'));
          for (final (i, id) in ['B', 'C', 'D'].indexed) {
            await _until(() => reloadCalls == i + 1);
            bloc.add(NotificationMarkedRead(id));
            await bloc.stream.firstWhere(
              (s) =>
                  s is NotificationSuccess &&
                  s.notifications.any((n) => n.id == id && n.isRead),
            );
            rounds[i].complete(Result.success(stale));
          }
          final done =
              await bloc.stream.firstWhere(
                    (s) => s is NotificationSuccess && !s.isLoadingMore,
                  )
                  as NotificationSuccess;

          expect(done.notifications.map((n) => n.id), ['B', 'C', 'D']);
          expect(done.notifications.every((n) => n.isRead), isTrue);
          expect(done.unreadCount, 0);
          expect(done.pendingIds, isEmpty);
          expect(reloadCalls, 3);
          await bloc.close();
        },
      );

      test(
        'should keep state and allow retry when every load more round is stale',
        () async {
          final rounds = List.generate(
            3,
            (_) => Completer<ApiResult<NotificationPage>>(),
          );
          var page2Calls = 0;
          when(() => repository.getNotifications(page: 2)).thenAnswer((_) {
            final call = page2Calls++;
            if (call < rounds.length) return rounds[call].future;
            return Future.value(
              Result.success(
                page([_notif('21', isRead: true)], unreadCount: 0),
              ),
            );
          });
          when(
            () => repository.markNotificationRead(any()),
          ).thenAnswer((_) async => const Result.success(null));
          when(
            () => repository.markAllNotificationsRead(),
          ).thenAnswer((_) async => const Result.success(null));
          when(
            () => repository.getUnreadNotificationCount(),
          ).thenAnswer((_) async => const Result.success(0));
          final bloc = NotificationBloc(repository)
            ..emit(
              NotificationSuccess(
                notifications: List.generate(20, (i) => _notif('$i')),
                unreadCount: 30,
              ),
            );
          final stale = page([_notif('21')], hasMore: true, unreadCount: 30);

          bloc.add(const NotificationLoadMore());
          // Mỗi lượt fetch bị một mutation khác nhau làm cũ
          final mutations =
              <(NotificationEvent, bool Function(NotificationSuccess))>[
                (
                  const NotificationMarkedRead('0'),
                  (s) => s.pendingIds.isEmpty && s.notifications[0].isRead,
                ),
                (
                  const NotificationMarkedAllRead(),
                  (s) =>
                      !s.isMarkAllPending &&
                      s.notifications.every((n) => n.isRead),
                ),
                (
                  const NotificationMarkedRead('1'),
                  (s) => s.pendingIds.isEmpty,
                ),
              ];
          for (final (i, (event, settled)) in mutations.indexed) {
            await _until(() => page2Calls == i + 1);
            bloc.add(event);
            await bloc.stream.firstWhere(
              (s) => s is NotificationSuccess && settled(s),
            );
            rounds[i].complete(Result.success(stale));
          }
          final done =
              await bloc.stream.firstWhere(
                    (s) => s is NotificationSuccess && !s.isLoadingMore,
                  )
                  as NotificationSuccess;

          expect(done.notifications, hasLength(20));
          expect(done.notifications.every((n) => n.isRead), isTrue);
          expect(done.unreadCount, 0);
          expect(done.currentPage, 1);
          expect(done.hasMore, isTrue);
          expect(page2Calls, 3);

          // Thử lại khi revision đã ổn định → nạp bình thường
          bloc.add(const NotificationLoadMore());
          final retried =
              await bloc.stream.firstWhere(
                    (s) =>
                        s is NotificationSuccess &&
                        !s.isLoadingMore &&
                        s.currentPage == 2,
                  )
                  as NotificationSuccess;
          expect(retried.notifications.last.id, '21');
          expect(retried.unreadCount, 0);
          await bloc.close();
        },
      );

      test(
        'should emit failure instead of stale list when start stays stale',
        () async {
          final rounds = List.generate(
            3,
            (_) => Completer<ApiResult<NotificationPage>>(),
          );
          final marks = {
            for (final id in ['B', 'C', 'D']) id: Completer<ApiResult<void>>(),
          };
          var fetchCalls = 0;
          when(
            () => repository.getNotifications(page: any(named: 'page')),
          ).thenAnswer((_) => rounds[fetchCalls++].future);
          when(
            () => repository.markNotificationRead(any()),
          ).thenAnswer((inv) => marks[inv.positionalArguments.first]!.future);
          final bloc = NotificationBloc(repository)
            ..emit(
              NotificationSuccess(
                notifications: [_notif('B'), _notif('C'), _notif('D')],
                unreadCount: 3,
              ),
            );
          final stale = page([
            _notif('B'),
            _notif('C'),
            _notif('D'),
          ], unreadCount: 3);

          for (final id in marks.keys) {
            bloc.add(NotificationMarkedRead(id));
          }
          await bloc.stream.firstWhere(
            (s) => s is NotificationSuccess && s.pendingIds.length == 3,
          );
          bloc.add(const NotificationStarted());
          for (final (i, mark) in marks.values.indexed) {
            await _until(() => fetchCalls == i + 1);
            // Server xác nhận đọc trong lúc fetch đang chờ
            mark.complete(const Result.success(null));
            await Future<void>.delayed(Duration.zero);
            rounds[i].complete(Result.success(stale));
          }
          final done = await bloc.stream.firstWhere(
            (s) => s is! NotificationInProgress,
          );

          expect(done, const NotificationFailure(UnknownFailure()));
          expect(fetchCalls, 3);
          await bloc.close();
        },
      );
    });
  });
}
