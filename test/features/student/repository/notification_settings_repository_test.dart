import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_api_client.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart';

Map<String, Object?> _dto({bool promotions = false}) => {
  'email_course_updates': true,
  'email_promotions': true,
  'email_recommendations': true,
  'push_course_updates': true,
  'push_quiz_reminders': false,
  'push_promotions': promotions,
  'push_achievements': true,
  'push_streak_reminders': false,
  'push_child_focus_alerts': true,
};

void main() {
  group('NotificationSettingsRepositoryImpl', () {
    late Dio dio;
    late NotificationSettingsRepository repository;
    late List<RequestOptions> requests;
    Object? body;
    var status = 200;

    setUp(() {
      requests = [];
      status = 200;
      body = null;
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            if (status == 0) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
            } else if (status >= 400) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: options,
                    data: body,
                    statusCode: status,
                  ),
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: body,
                  statusCode: status,
                ),
              );
            }
          },
        ),
      );
      repository = NotificationSettingsRepositoryImpl(
        NotificationSettingsApiClient(dio),
      );
    });

    tearDown(() => dio.close());

    test('should map push_* fields from data envelope', () async {
      body = {'data': _dto()};

      final settings = (await repository.fetch()).valueOrNull!;

      expect(requests.single.method, 'GET');
      expect(requests.single.uri.path, '/api/notifications/settings');
      expect(settings[NotificationPushSetting.courseUpdates], isTrue);
      expect(settings[NotificationPushSetting.quizReminders], isFalse);
      expect(settings[NotificationPushSetting.promotions], isFalse);
      expect(settings[NotificationPushSetting.achievements], isTrue);
      expect(settings[NotificationPushSetting.streakReminders], isFalse);
      expect(settings[NotificationPushSetting.childFocusAlerts], isTrue);
    });

    test('should send only changed push fields and use server reply', () async {
      body = {'data': _dto(promotions: true)};

      final result = await repository.update({
        NotificationPushSetting.promotions: true,
      });

      expect(requests.single.method, 'PUT');
      expect(requests.single.uri.path, '/api/notifications/settings');
      expect(requests.single.data, {'push_promotions': true});
      expect(result.valueOrNull![NotificationPushSetting.promotions], isTrue);
    });

    test('should fail when a push field is missing or not bool', () async {
      body = {
        'data': {..._dto(), 'push_achievements': 'true'},
      };
      expect((await repository.fetch()).errorOrNull, isA<UnknownFailure>());

      body = _dto();
      expect((await repository.fetch()).errorOrNull, isA<UnknownFailure>());
    });

    test('should map network and server errors to failures', () async {
      status = 0;
      expect((await repository.fetch()).errorOrNull, isA<NetworkFailure>());

      status = 500;
      body = {'error': 'boom'};
      final failure = (await repository.update({
        NotificationPushSetting.courseUpdates: false,
      })).errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 500);
    });
  });
}
