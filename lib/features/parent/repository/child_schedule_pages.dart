import 'package:retrofit/retrofit.dart';

/// Gọi 1 trang `GET /parent/children/:id/schedule` (page bắt đầu từ 1).
typedef ChildSchedulePageFetcher =
    Future<HttpResponse<dynamic>> Function(int page, int pageSize);

/// page_size tối đa backend nhận (ChildScheduleQuery, mặc định 20).
const childSchedulePageSize = 100;

// Cap cứng chỉ chặn loop khi `upcoming_total` sai
const _maxPages = 50;

/// `yyyy-MM-dd` cho query `from`/`to` (ngày theo lịch, không đổi múi giờ).
String childScheduleDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Gom mọi trang `upcoming_sessions`, lật trang theo `upcoming_total`
/// (backend mặc định chỉ trả 20 buổi đầu).
Future<List<Map<String, dynamic>>> fetchAllChildUpcomingSessions(
  ChildSchedulePageFetcher fetchPage, {
  int pageSize = childSchedulePageSize,
  int maxPages = _maxPages,
}) async {
  final items = <Map<String, dynamic>>[];
  for (var page = 1; page <= maxPages; page++) {
    final body = (await fetchPage(page, pageSize)).data;
    final data = body is Map && body['data'] is Map ? body['data'] : body;
    final raw = data is Map ? data['upcoming_sessions'] : null;
    final pageItems = raw is List
        ? raw.whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];
    items.addAll(pageItems);
    final total = data is Map && data['upcoming_total'] is num
        ? (data['upcoming_total'] as num).toInt()
        : null;
    // Backend cũ không có upcoming_total → dừng khi trang thiếu
    final rawLength = raw is List ? raw.length : 0;
    if (rawLength < pageSize || (total != null && page * pageSize >= total)) {
      break;
    }
  }
  return items;
}
