import 'package:study/features/teacher/data/teacher_api.dart';

/// `data` của response (hoặc chính response khi không bọc).
Map<String, dynamic> toolPayload(dynamic raw) {
  if (raw is! Map) return {};
  final data = raw['data'];
  return Map<String, dynamic>.from(data is Map ? data : raw);
}

/// Tải đủ mọi trang (page_size 100) theo `total`/`total_count`.
Future<List<Map<String, dynamic>>> toolPages(
  TeacherApi api,
  String path, {
  List<String> keys = const [],
  Map<String, dynamic> query = const {},
}) async {
  final rows = <Map<String, dynamic>>[];
  for (var page = 1; ; page++) {
    final raw = await api.get(
      path,
      query: {...query, 'page': page, 'page_size': 100},
    );
    final payload = toolPayload(raw);
    final items = teacherList(raw, keys: keys).map(teacherMap).toList();
    rows.addAll(items);
    final total = num.tryParse('${payload['total'] ?? payload['total_count']}');
    if (items.isEmpty || (total == null || rows.length >= total)) {
      break;
    }
  }
  return rows;
}
