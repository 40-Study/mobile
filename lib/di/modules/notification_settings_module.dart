import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/bloc/notification_settings/notification_settings_cubit.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_api_client.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart';

/// Cài đặt thông báo (`/api/notifications/settings`), dùng chung mọi vai trò
@module
abstract class NotificationSettingsModule {
  @lazySingleton
  NotificationSettingsApiClient provideNotificationSettingsApiClient(Dio dio) =>
      NotificationSettingsApiClient(dio);

  @lazySingleton
  NotificationSettingsRepository provideNotificationSettingsRepository(
    NotificationSettingsApiClient api,
  ) => NotificationSettingsRepositoryImpl(api);

  @factoryMethod
  NotificationSettingsCubit provideNotificationSettingsCubit(
    NotificationSettingsRepository repository,
  ) => NotificationSettingsCubit(repository);
}
