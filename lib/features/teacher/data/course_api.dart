import 'teacher_api.dart';

// Pagination đầy đủ trước khi lọc để không bỏ sót dữ liệu giữa các trang.
Future<Map<String, dynamic>> teacherCoursePages(
  TeacherApi api,
  String path, {
  required List<String> keys,
  String pageSizeKey = 'page_size',
  String totalKey = 'total',
}) async {
  final rows = <Map<String, dynamic>>[];
  var data = <String, dynamic>{};
  for (var page = 1; ; page++) {
    data = teacherMap(
      await api.get(path, query: {'page': page, pageSizeKey: 100}),
    );
    final items = teacherList(data, keys: keys);
    rows.addAll(items);
    final total = int.tryParse('${data[totalKey]}');
    if (items.isEmpty ||
        (total != null ? rows.length >= total : items.length < 100)) {
      break;
    }
  }
  return {...data, 'rows': rows};
}
