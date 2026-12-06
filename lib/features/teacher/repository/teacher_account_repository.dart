import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/account_api.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';

/// Trang công khai + đánh giá mới nhất.
typedef TeacherPublicProfileData = ({
  Map<String, dynamic> page,
  List<Map<String, dynamic>> reviews,
});

/// Tài khoản giáo viên: ví/thu nhập, hồ sơ chuyên môn, trang công khai,
/// nhắc lịch (bọc `account_api.dart` + `wallet_api.dart`).
abstract class TeacherAccountRepository {
  /// Ví + giao dịch gần đây + yêu cầu rút đang mở.
  Future<ApiResult<TeacherEarningsData>> earnings();

  Future<ApiResult<void>> requestWithdrawal(TeacherWithdrawalInput input);

  Future<ApiResult<void>> cancelWithdrawal(String id);

  Future<ApiResult<void>> updateBankInfo({
    required String bankName,
    required String accountNumber,
    required String accountName,
  });

  /// Một trang lịch sử: giao dịch (lọc [type]) hoặc yêu cầu rút.
  Future<ApiResult<Map<String, dynamic>>> walletPage({
    required bool withdrawals,
    required int page,
    String type = '',
  });

  /// Đơn chưa thanh toán xong (chưa vào ví).
  Future<ApiResult<List<Map<String, dynamic>>>> pendingOrders();

  Future<ApiResult<TeacherPublicProfileData>> publicProfile(String userId);

  /// Hồ sơ chuyên môn; chưa nộp → `{}`.
  Future<ApiResult<Map<String, dynamic>>> application();

  /// Nộp mới khi [id] null, còn lại sửa.
  Future<ApiResult<void>> saveApplication(
    Object? id,
    Map<String, dynamic> data,
  );

  Future<ApiResult<void>> resubmitApplication();

  /// Cài đặt nhắc theo loại (đủ mọi loại BE hỗ trợ).
  Future<ApiResult<Map<String, Map<String, dynamic>>>> reminderSettings();

  Future<ApiResult<void>> saveReminder({
    required String eventType,
    required List<int> minutes,
    required List<String> channels,
    required bool enabled,
  });
}
