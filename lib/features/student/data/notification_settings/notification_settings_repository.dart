import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_api_client.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';

/// Cài đặt thông báo của user hiện tại (mọi vai trò); không cache.
abstract class NotificationSettingsRepository {
  Future<ApiResult<NotificationSettings>> fetch();

  /// PUT partial chỉ các field trong [changes]; trả settings server đã lưu.
  Future<ApiResult<NotificationSettings>> update(
    Map<NotificationPushSetting, bool> changes,
  );
}

class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  NotificationSettingsRepositoryImpl(this._api);

  final NotificationSettingsApiClient _api;

  @override
  Future<ApiResult<NotificationSettings>> fetch() => _guard(() async {
    final res = await _api.getSettings();
    return _parse(res.data);
  });

  @override
  Future<ApiResult<NotificationSettings>> update(
    Map<NotificationPushSetting, bool> changes,
  ) => _guard(() async {
    final res = await _api.updateSettings({
      for (final e in changes.entries) e.key.apiKey: e.value,
    });
    return _parse(res.data);
  });

  // Body chuẩn `{data: ...}`; sai format → UnknownFailure
  ApiResult<NotificationSettings> _parse(Object? body) {
    final value = NotificationSettings.tryParse(
      body is Map ? body['data'] : null,
    );
    if (value == null) {
      return const Result.failure(
        UnknownFailure('Invalid notification settings'),
      );
    }
    return Result.success(value);
  }

  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }
}
