import 'package:study/core/error/result.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';

abstract class AccountRepository {
  Future<ApiResult<PrivacySettings>> getPrivacySettings();

  Future<ApiResult<PrivacySettings>> updatePrivacySettings(
    PrivacyChange change,
  );
}
