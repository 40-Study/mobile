import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _StudentApi extends Mock implements StudentApiClient {}

class _CourseApi extends Mock implements CourseApiClient {}

class _AuthRepository extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _QuizStorage extends Mock implements QuizResultStorage {}

final _options = RequestOptions(path: '/api/notifications');

HttpResponse<dynamic> _ok(Object? body) =>
    HttpResponse<dynamic>(body, Response<dynamic>(requestOptions: _options, data: body, statusCode: 200));

DioException _http(int status, String error) => DioException(
      requestOptions: _options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: _options,
        statusCode: status,
        data: {'error': error},
      ),
    );

Map<String, dynamic> _item(String id, {String type = 'system', bool isRead = false}) => {
      'id': id,
      'title': 'T$id',
      'content': 'C$id',
      'notification_type': type,
      'is_read': isRead,
      'created_at': '2026-11-27T08:00:00Z',
    };

void main() {
  group('StudentRepositoryImpl notifications', () {
    late _StudentApi api;
    late StudentRepositoryImpl repo;

    setUp(() {
      api = _StudentApi();
      repo = StudentRepositoryImpl(
        studentApi: api,
        courseApi: _CourseApi(),
        authRepository: _AuthRepository(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: _QuizStorage(),
      );
    });

    test('should parse NotificationListResponseDTO and compute hasMore from total', () async {
      when(() => api.getNotifications(page: 1, pageSize: 20)).thenAnswer(
        (_) async => _ok({
          'data': {
            'notifications': [
              _item('a', type: 'new_lesson'),
              _item('b', type: 'brand_new_type', isRead: true),
              {'id': 'broken'}, // Thiếu field bắt buộc → bỏ qua
            ],
            'total': 21,
            'unread_count': 1,
            'page': 1,
            'page_size': 20,
          },
        }),
      );

      final result = await repo.getNotifications();
      final data = result.valueOrNull!;

      expect(data.items.map((n) => n.id), ['a', 'b']);
      expect(data.items[0].type, NotificationType.newLesson);
      expect(data.items[1].type, NotificationType.unknown);
      expect(data.items[1].isRead, isTrue);
      expect(data.hasMore, isTrue);
      expect(data.unreadCount, 1);
    });

    test('should leave unreadCount null when list response omits it', () async {
      when(() => api.getNotifications(page: 1, pageSize: 20)).thenAnswer(
        (_) async => _ok({
          'data': {'notifications': [_item('a')], 'total': 1},
        }),
      );

      final data = (await repo.getNotifications()).valueOrNull!;

      expect(data.unreadCount, isNull);
    });

    test('should emit mutation only after server confirms read/read-all/delete', () async {
      final events = <void>[];
      final sub = repo.notificationMutations.listen(events.add);
      when(() => api.markRead('n1')).thenAnswer((_) async => _ok({'message': 'ok'}));
      when(() => api.markAllRead()).thenAnswer((_) async => _ok({'message': 'ok'}));
      when(() => api.deleteNotification('n1')).thenAnswer((_) async => _ok({'message': 'Deleted'}));
      when(() => api.deleteNotification('n2')).thenThrow(_http(404, 'notification not found'));

      await repo.markNotificationRead('n1');
      await repo.markAllNotificationsRead();
      await repo.deleteNotification('n1');
      await repo.deleteNotification('n2');
      await pumpEventQueue();

      expect(events, hasLength(3));
      await sub.cancel();
    });

    test('should report no more page when total is reached', () async {
      when(() => api.getNotifications(page: 2, pageSize: 20)).thenAnswer(
        (_) async => _ok({
          'data': {'notifications': [_item('x')], 'total': 21, 'unread_count': 0, 'page': 2, 'page_size': 20},
        }),
      );

      final data = (await repo.getNotifications(page: 2)).valueOrNull!;

      expect(data.hasMore, isFalse);
    });

    test('should read data.unread_count', () async {
      when(() => api.getUnreadCount()).thenAnswer(
        (_) async => _ok({'data': {'unread_count': 5}}),
      );

      expect((await repo.getUnreadNotificationCount()).valueOrNull, 5);
    });

    test('should map 401 to UnauthorizedFailure', () async {
      when(() => api.getNotifications(page: 1, pageSize: 20))
          .thenThrow(_http(401, 'unauthorized'));

      final failure = (await repo.getNotifications()).errorOrNull;

      expect(failure, isA<UnauthorizedFailure>());
    });

    test('should map 403 to ServerFailure with status code', () async {
      when(() => api.getUnreadCount()).thenThrow(_http(403, 'forbidden'));

      final failure = (await repo.getUnreadNotificationCount()).errorOrNull;

      expect(failure, isA<ServerFailure>().having((f) => f.statusCode, 'status', 403));
    });

    test('should call DELETE endpoint and succeed', () async {
      when(() => api.deleteNotification('n1')).thenAnswer((_) async => _ok({'message': 'Deleted'}));

      final result = await repo.deleteNotification('n1');

      expect(result.isSuccess, isTrue);
      verify(() => api.deleteNotification('n1')).called(1);
    });

    test('should return failure when delete returns 404', () async {
      when(() => api.deleteNotification('n1')).thenThrow(_http(404, 'notification not found'));

      final failure = (await repo.deleteNotification('n1')).errorOrNull;

      expect(
        failure,
        isA<ServerFailure>()
            .having((f) => f.statusCode, 'status', 404)
            .having((f) => f.message, 'message', 'notification not found'),
      );
    });
  });
}
