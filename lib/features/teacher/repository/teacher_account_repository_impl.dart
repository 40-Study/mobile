import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/account_api.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/wallet_api.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

class TeacherAccountRepositoryImpl implements TeacherAccountRepository {
  TeacherAccountRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<TeacherEarningsData>> earnings() =>
      teacherGuard(() => teacherLoadEarnings(_api));

  @override
  Future<ApiResult<void>> requestWithdrawal(TeacherWithdrawalInput input) =>
      teacherGuard(() => teacherRequestWithdrawal(_api, input));

  @override
  Future<ApiResult<void>> cancelWithdrawal(String id) =>
      teacherGuard(() => teacherCancelWithdrawal(_api, id));

  @override
  Future<ApiResult<void>> updateBankInfo({
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) => teacherGuard(
    () => teacherUpdateBankInfo(
      _api,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
    ),
  );

  @override
  Future<ApiResult<Map<String, dynamic>>> walletPage({
    required bool withdrawals,
    required int page,
    String type = '',
  }) => teacherGuard(
    () => teacherWalletPage(
      _api,
      withdrawals: withdrawals,
      page: page,
      type: type,
    ),
  );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> pendingOrders() =>
      teacherGuard(() => teacherPendingOrders(_api));

  @override
  Future<ApiResult<TeacherPublicProfileData>> publicProfile(String userId) =>
      teacherGuard(() async {
        final (page, reviews) = await (
          teacherLoadPublicProfile(_api, userId),
          teacherLoadRecentReviews(_api, userId),
        ).wait;
        return (page: page, reviews: reviews);
      });

  @override
  Future<ApiResult<Map<String, dynamic>>> application() =>
      teacherGuard(() => teacherLoadApplication(_api));

  @override
  Future<ApiResult<void>> saveApplication(
    Object? id,
    Map<String, dynamic> data,
  ) => teacherGuard(() => teacherSaveApplication(_api, id, data));

  @override
  Future<ApiResult<void>> resubmitApplication() =>
      teacherGuard(() => teacherResubmitApplication(_api));

  @override
  Future<ApiResult<Map<String, Map<String, dynamic>>>> reminderSettings() =>
      teacherGuard(() => teacherReminderSettings(_api));

  @override
  Future<ApiResult<void>> saveReminder({
    required String eventType,
    required List<int> minutes,
    required List<String> channels,
    required bool enabled,
  }) => teacherGuard(
    () => teacherSaveReminder(
      _api,
      eventType: eventType,
      minutes: minutes,
      channels: channels,
      enabled: enabled,
    ),
  );
}
