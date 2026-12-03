/// Thân bài article lưu dạng HTML (BE: "HTML Tiptap", web render qua
/// sanitizer). Mobile soạn thẳng HTML + thanh định dạng chèn thẻ, xem trước
/// bằng parser tập con dưới đây.
library;

enum TeacherArticleFormat {
  bold,
  italic,
  heading,
  bullets,
  numbers,
  link,
  image,
  code,
}

String teacherHtmlEscape(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String teacherHtmlUnescape(String value) => value
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// Chỉ nhận link http(s) cho thẻ a/img.
bool teacherArticleUrlValid(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty;
}

/// Bọc vùng chọn [start, end) bằng thẻ của [format]; trả text mới + vùng chọn
/// mới (con trỏ đặt sau phần chèn, hoặc giữa cặp thẻ khi không chọn gì).
(String, int, int) teacherArticleApply(
  String text,
  int start,
  int end,
  TeacherArticleFormat format, {
  String url = '',
}) {
  if (start < 0 || end < 0) start = end = text.length;
  if (start > end) (start, end) = (end, start);
  final selected = text.substring(start, end);
  final href = teacherHtmlEscape(url.trim());
  (String, String) wrap(String tag) => ('<$tag>', '</$tag>');
  String listOf(String tag) {
    final lines = selected
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final items = (lines.isEmpty ? [''] : lines).map((l) => '<li>$l</li>');
    return '<$tag>\n${items.join('\n')}\n</$tag>';
  }

  final String insert;
  int caret;
  switch (format) {
    case TeacherArticleFormat.bullets || TeacherArticleFormat.numbers:
      insert = listOf(format == TeacherArticleFormat.bullets ? 'ul' : 'ol');
      caret = selected.trim().isEmpty ? insert.indexOf('</li>') : insert.length;
    case TeacherArticleFormat.image:
      insert = '<img src="$href" alt="${teacherHtmlEscape(selected)}">';
      caret = insert.length;
    case TeacherArticleFormat.code:
      const open = '<pre><code>', close = '</code></pre>';
      // Code giữ nguyên ký tự: escape để <, & không thành thẻ
      final body = teacherHtmlEscape(selected).replaceAll('&quot;', '"');
      insert = '$open$body$close';
      caret = body.isEmpty ? open.length : insert.length;
    default:
      final (open, close) = switch (format) {
        TeacherArticleFormat.bold => wrap('strong'),
        TeacherArticleFormat.italic => wrap('em'),
        TeacherArticleFormat.heading => wrap('h2'),
        _ => ('<a href="$href">', '</a>'),
      };
      final inner = format == TeacherArticleFormat.link && selected.isEmpty
          ? href
          : selected;
      insert = '$open$inner$close';
      caret = inner.isEmpty ? open.length : insert.length;
  }
  final result = text.replaceRange(start, end, insert);
  return (result, start + caret, start + caret);
}

enum TeacherArticleBlockKind {
  paragraph,
  heading,
  bullet,
  numbered,
  code,
  image,
}

class TeacherArticleSpan {
  const TeacherArticleSpan(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.code = false,
    this.link,
  });
  final String text;
  final bool bold;
  final bool italic;
  final bool code;
  final String? link;
}

class TeacherArticleBlock {
  const TeacherArticleBlock(
    this.kind, {
    this.spans = const [],
    this.level = 0,
    this.text = '',
  });
  final TeacherArticleBlockKind kind;
  final List<TeacherArticleSpan> spans;

  /// heading: 1–6; numbered: số thứ tự; bullet: độ sâu list.
  final int level;

  /// code: nội dung thô; image: src.
  final String text;
  String get plain => spans.map((s) => s.text).join();
}

final _token = RegExp(r'<[^>]*>|[^<]+');
final _tagName = RegExp(r'^</?\s*([a-zA-Z0-9]+)');
final _attr = RegExp(r'''([a-zA-Z-]+)\s*=\s*("([^"]*)"|'([^']*)')''');

String? _attrOf(String tag, String name) {
  for (final m in _attr.allMatches(tag)) {
    if (m.group(1)!.toLowerCase() == name) return m.group(3) ?? m.group(4);
  }
  return null;
}

/// Parse tập con HTML (p, h1–h6, ul/ol/li, strong/b, em/i, code, pre, a, img,
/// br). Thẻ lạ bỏ qua nhưng giữ chữ; script/style bỏ cả nội dung. Không có
/// thẻ nào (dữ liệu seed markdown cũ) → tách đoạn theo dòng trống.
List<TeacherArticleBlock> teacherParseArticle(String html) {
  if (!html.contains(RegExp(r'<[a-zA-Z/!]'))) {
    return [
      for (final part in html.split(RegExp(r'\n\s*\n')))
        if (part.trim().isNotEmpty)
          TeacherArticleBlock(
            TeacherArticleBlockKind.paragraph,
            spans: [TeacherArticleSpan(teacherHtmlUnescape(part.trim()))],
          ),
    ];
  }
  final blocks = <TeacherArticleBlock>[];
  var spans = <TeacherArticleSpan>[];
  var kind = TeacherArticleBlockKind.paragraph;
  var level = 0;
  var bold = 0, italic = 0, code = 0;
  String? link;
  final lists = <List<int>>[]; // [ordered(0/1), counter]
  StringBuffer? pre;
  String? skipUntil;

  void flush() {
    final text = spans.map((s) => s.text).join();
    if (text.trim().isNotEmpty) {
      // Cắt khoảng trắng đầu/cuối block
      final trimmed = [...spans];
      trimmed[0] = TeacherArticleSpan(
        trimmed[0].text.trimLeft(),
        bold: trimmed[0].bold,
        italic: trimmed[0].italic,
        code: trimmed[0].code,
        link: trimmed[0].link,
      );
      final last = trimmed.length - 1;
      trimmed[last] = TeacherArticleSpan(
        trimmed[last].text.trimRight(),
        bold: trimmed[last].bold,
        italic: trimmed[last].italic,
        code: trimmed[last].code,
        link: trimmed[last].link,
      );
      blocks.add(TeacherArticleBlock(kind, spans: trimmed, level: level));
    }
    spans = [];
    kind = TeacherArticleBlockKind.paragraph;
    level = 0;
  }

  for (final match in _token.allMatches(html)) {
    final token = match.group(0)!;
    final isTag = token.startsWith('<');
    if (skipUntil != null) {
      if (isTag && token.toLowerCase().startsWith('</$skipUntil')) {
        skipUntil = null;
      }
      continue;
    }
    if (!isTag) {
      final text = teacherHtmlUnescape(token);
      if (pre != null) {
        pre.write(text);
      } else {
        final collapsed = text.replaceAll(RegExp(r'\s+'), ' ');
        if (collapsed.trim().isEmpty && spans.isEmpty) continue;
        spans.add(
          TeacherArticleSpan(
            collapsed,
            bold: bold > 0,
            italic: italic > 0,
            code: code > 0,
            link: link,
          ),
        );
      }
      continue;
    }
    final name = _tagName.firstMatch(token)?.group(1)?.toLowerCase();
    if (name == null) continue;
    final closing = token.startsWith('</');
    if (pre != null && !(closing && name == 'pre')) continue;
    switch (name) {
      case 'script' || 'style':
        if (!closing) skipUntil = name;
      case 'p' || 'div' || 'blockquote':
        flush();
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        flush();
        if (!closing) {
          kind = TeacherArticleBlockKind.heading;
          level = int.parse(name.substring(1));
        }
      case 'ul' || 'ol':
        flush();
        if (closing) {
          if (lists.isNotEmpty) lists.removeLast();
        } else {
          lists.add([name == 'ol' ? 1 : 0, 0]);
        }
      case 'li':
        flush();
        if (!closing && lists.isNotEmpty) {
          final list = lists.last;
          list[1]++;
          kind = list[0] == 1
              ? TeacherArticleBlockKind.numbered
              : TeacherArticleBlockKind.bullet;
          level = list[0] == 1 ? list[1] : lists.length;
        }
      case 'br':
        spans.add(const TeacherArticleSpan('\n'));
      case 'strong' || 'b':
        bold += closing ? (bold > 0 ? -1 : 0) : 1;
      case 'em' || 'i':
        italic += closing ? (italic > 0 ? -1 : 0) : 1;
      case 'code':
        code += closing ? (code > 0 ? -1 : 0) : 1;
      case 'a':
        link = closing ? null : _attrOf(token, 'href');
      case 'pre':
        if (closing) {
          if (pre == null) continue;
          blocks.add(
            TeacherArticleBlock(
              TeacherArticleBlockKind.code,
              text: pre.toString().replaceAll(RegExp(r'^\n|\n$'), ''),
            ),
          );
          pre = null;
        } else {
          flush();
          pre = StringBuffer();
        }
      case 'img':
        final src = _attrOf(token, 'src');
        if (src != null && src.isNotEmpty) {
          flush();
          blocks.add(
            TeacherArticleBlock(
              TeacherArticleBlockKind.image,
              text: teacherHtmlUnescape(src),
            ),
          );
        }
    }
  }
  if (pre != null) {
    blocks.add(
      TeacherArticleBlock(TeacherArticleBlockKind.code, text: pre.toString()),
    );
  }
  flush();
  return blocks;
}
