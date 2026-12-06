import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Dữ liệu màn Thu nhập: ví + vài giao dịch gần đây + yêu cầu rút đang mở.
class TeacherEarningsData {
  const TeacherEarningsData({
    required this.wallet,
    required this.recent,
    this.openWithdrawal,
  });
  final Map<String, dynamic> wallet;
  final List<Map<String, dynamic>> recent;

  /// Yêu cầu pending/approved (BE chỉ cho tối đa 1).
  final Map<String, dynamic>? openWithdrawal;
}

/// Load song song ví + giao dịch; yêu cầu mở chỉ lấy khi ví báo có.
Future<TeacherEarningsData> teacherLoadEarnings(TeacherApi api) async {
  final results = await Future.wait([
    api.get('/wallet/teacher/me'),
    api.get('/wallet/teacher/transactions', query: {'page': 1, 'limit': 3}),
  ]);
  final wallet = teacherMap(results[0]);
  final recent = teacherList(
    results[1],
    keys: const ['transactions'],
  ).take(3).toList();
  Map<String, dynamic>? open;
  if (wallet['has_open_withdrawal'] == true) {
    final rows = teacherList(
      await api.get(
        '/wallet/teacher/withdrawals',
        query: {'page': 1, 'limit': 5},
      ),
      keys: const ['items'],
    );
    for (final row in rows) {
      if (row['status'] == 'pending' || row['status'] == 'approved') {
        open = row;
        break;
      }
    }
  }
  return TeacherEarningsData(
    wallet: wallet,
    recent: recent,
    openWithdrawal: open,
  );
}

/// Huỷ yêu cầu rút đang chờ — POST /wallet/teacher/withdrawals/:id/cancel.
Future<void> teacherCancelWithdrawal(TeacherApi api, String id) =>
    api.post('/wallet/teacher/withdrawals/$id/cancel');

/// Trang công khai học viên thấy — GET /teachers/:id/public-profile (id = user id).
Future<Map<String, dynamic>> teacherLoadPublicProfile(
  TeacherApi api,
  String userId,
) async => teacherPayload(await api.get('/teachers/$userId/public-profile'));

/// Đánh giá mới nhất trên mọi khoá — GET /teachers/:id/reviews.
Future<List<Map<String, dynamic>>> teacherLoadRecentReviews(
  TeacherApi api,
  String userId, {
  int pageSize = 2,
}) async => teacherList(
  await api.get(
    '/teachers/$userId/reviews',
    query: {'page': 1, 'page_size': pageSize},
  ),
);

/// Gửi yêu cầu rút tiền — POST /wallet/teacher/withdrawals.
Future<void> teacherRequestWithdrawal(
  TeacherApi api,
  TeacherWithdrawalInput input,
) => api.post('/wallet/teacher/withdrawals', data: input.toMap());

/// Cập nhật tài khoản nhận tiền — PUT /wallet/teacher/bank-info.
Future<void> teacherUpdateBankInfo(
  TeacherApi api, {
  required String bankName,
  required String accountNumber,
  required String accountName,
}) => api.put(
  '/wallet/teacher/bank-info',
  data: {
    'bank_name': bankName,
    'bank_account_number': accountNumber,
    'bank_account_name': accountName,
  },
);

/// Hồ sơ chuyên môn — GET /teacher-profiles/me; 404 (chưa nộp) → `{}`.
Future<Map<String, dynamic>> teacherLoadApplication(TeacherApi api) async {
  try {
    return teacherPayload(await api.get('/teacher-profiles/me'));
  } on DioException catch (error) {
    if (error.response?.statusCode == 404) return {};
    rethrow;
  }
}

/// Nộp mới (POST /teacher-profiles) khi chưa có [id], còn lại sửa
/// (PUT /teacher-profiles/:id).
Future<void> teacherSaveApplication(
  TeacherApi api,
  Object? id,
  Map<String, dynamic> data,
) => id == null
    ? api.post('/teacher-profiles', data: data)
    : api.put('/teacher-profiles/$id', data: data);

/// Nộp lại hồ sơ bị từ chối — POST /teacher-profiles/me/resubmit.
Future<void> teacherResubmitApplication(TeacherApi api) =>
    api.post('/teacher-profiles/me/resubmit');

// ===== Nhắc lịch =====

/// Loại nhắc lịch BE hỗ trợ (check constraint event_type).
const teacherReminderEventTypes = ['class', 'livestream', 'assignment', 'quiz'];

// Mặc định như BE GetReminderSettings: bật, trước 15 phút, in_app
Map<String, dynamic> _defaultReminderRow(String type) => {
  'event_type': type,
  'remind_before_minutes': const [15],
  'channels': const ['in_app'],
  'is_enabled': true,
};

/// Cài đặt nhắc theo loại — GET /reminders/settings; loại chưa lưu dùng mặc
/// định của BE.
Future<Map<String, Map<String, dynamic>>> teacherReminderSettings(
  TeacherApi api,
) async {
  final saved = teacherList(await api.get('/reminders/settings'));
  final byType = {for (final r in saved) '${r['event_type']}': r};
  return {
    for (final type in teacherReminderEventTypes)
      type: byType[type] ?? _defaultReminderRow(type),
  };
}

/// Lưu một loại nhắc — PUT /reminders/settings.
Future<void> teacherSaveReminder(
  TeacherApi api, {
  required String eventType,
  required List<int> minutes,
  required List<String> channels,
  required bool enabled,
}) => api.put(
  '/reminders/settings',
  data: {
    'event_type': eventType,
    'remind_before_minutes': minutes,
    'channels': channels,
    'is_enabled': enabled,
  },
);
