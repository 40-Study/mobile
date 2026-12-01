/// Nháp ô nhập theo key (vd id hội thoại), chỉ giữ trong RAM.
/// Đăng xuất phải gọi [clearAll] để không lộ nháp sang tài khoản khác.
class ChatDraftStore {
  final _drafts = <String, String>{};

  String read(String key) => _drafts[key] ?? '';

  void write(String key, String text) {
    if (text.trim().isEmpty) {
      _drafts.remove(key);
    } else {
      _drafts[key] = text;
    }
  }

  void clearAll() => _drafts.clear();
}
