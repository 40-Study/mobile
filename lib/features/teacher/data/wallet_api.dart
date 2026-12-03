import 'package:study/features/teacher/data/teacher_api.dart';

/// Đơn đã đặt chưa thanh toán xong (chưa vào ví): GET
/// /wallet/teacher/transactions?status=pending|processing, mới nhất trước.
Future<List<Map<String, dynamic>>> teacherPendingOrders(TeacherApi api) async {
  Future<List<Map<String, dynamic>>> load(String status) async => teacherList(
    await api.get(
      '/wallet/teacher/transactions',
      query: {'status': status, 'page': 1, 'limit': 100},
    ),
    keys: const ['transactions'],
  );
  final (pending, processing) = await (
    load('pending'),
    load('processing'),
  ).wait;
  final rows = [...pending, ...processing];
  DateTime at(Map<String, dynamic> r) =>
      DateTime.tryParse('${r['created_at']}') ?? DateTime(0);
  rows.sort((a, b) => at(b).compareTo(at(a)));
  return rows;
}
