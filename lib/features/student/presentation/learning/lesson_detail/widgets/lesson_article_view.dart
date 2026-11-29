import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Article body view — hiển thị nội dung bài viết dạng văn bản thường.
///
/// Backend lưu `article_body` là HTML (Tiptap); mobile không render HTML
/// (không thêm package) nên chuyển sang plain text, giữ xuống dòng.
class LessonArticleView extends StatelessWidget {
  const LessonArticleView({super.key, required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final text = articleBodyToPlainText(body);
    if (text.isEmpty) return const SizedBox.shrink();

    return SelectableText(
      text,
      style: tt.bodyMedium?.copyWith(color: cs.slate900, height: 1.5),
    );
  }
}

final _blockBreak = RegExp(
  r'<\s*(br\s*/?|/p|/div|/h[1-6]|/li|/blockquote|/pre|/tr)\s*>',
  caseSensitive: false,
);
final _listItem = RegExp(r'<\s*li[^>]*>', caseSensitive: false);
final _anyTag = RegExp(r'<[^>]*>');
final _numericEntity = RegExp(r'&#(x?[0-9a-fA-F]+);');
final _manyBlankLines = RegExp(r'\n{3,}');

/// HTML → plain text: tag khối thành xuống dòng, `<li>` thành "• ", bỏ tag
/// còn lại, giải mã entity cơ bản. Chuỗi không có tag giữ nguyên.
String articleBodyToPlainText(String html) {
  var text = html.replaceAll('\r\n', '\n');
  text = text.replaceAll(_blockBreak, '\n');
  text = text.replaceAll(_listItem, '• ');
  text = text.replaceAll(_anyTag, '');
  text = text.replaceAllMapped(_numericEntity, (m) {
    final raw = m.group(1)!;
    final code = raw.startsWith('x') || raw.startsWith('X')
        ? int.tryParse(raw.substring(1), radix: 16)
        : int.tryParse(raw);
    if (code == null || code < 0 || code > 0x10FFFF) return m.group(0)!;
    return String.fromCharCode(code);
  });
  text = text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      // &amp; giải mã cuối để không tạo entity mới
      .replaceAll('&amp;', '&');
  final lines = text.split('\n').map((l) => l.trimRight());
  return lines.join('\n').replaceAll(_manyBlankLines, '\n\n').trim();
}
