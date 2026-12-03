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
