import 'package:equatable/equatable.dart';

/// Markdown tối giản cho câu trả lời AI: đoạn, tiêu đề, list, **đậm**,
/// `code`, code block, link https. HTML luôn hiện dạng chữ thường.
sealed class AiBlock extends Equatable {
  const AiBlock();
}

final class AiParagraph extends AiBlock {
  const AiParagraph(this.spans);

  final List<AiSpan> spans;

  @override
  List<Object?> get props => [spans];
}

final class AiHeading extends AiBlock {
  const AiHeading(this.level, this.spans);

  final int level;
  final List<AiSpan> spans;

  @override
  List<Object?> get props => [level, spans];
}

final class AiListBlock extends AiBlock {
  const AiListBlock({
    required this.ordered,
    required this.items,
    this.start = 1,
  });

  final bool ordered;
  final int start;
  final List<List<AiSpan>> items;

  @override
  List<Object?> get props => [ordered, start, items];
}

final class AiCodeBlock extends AiBlock {
  const AiCodeBlock(this.code, {this.language});

  final String? language;
  final String code;

  @override
  List<Object?> get props => [language, code];
}

class AiSpan extends Equatable {
  const AiSpan(this.text, {this.bold = false, this.code = false, this.url});

  final String text;
  final bool bold;
  final bool code;

  /// Chỉ có khi là link https hợp lệ.
  final Uri? url;

  @override
  List<Object?> get props => [text, bold, code, url];
}

final _fence = RegExp(r'^\s*(```|~~~)\s*([\w+#.-]*)\s*$');
final _heading = RegExp(r'^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$');
final _bullet = RegExp(r'^\s*[-*+•]\s+(.*)$');
final _ordered = RegExp(r'^\s*(\d{1,9})[.)]\s+(.*)$');

List<AiBlock> parseAiMarkdown(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  final blocks = <AiBlock>[];
  final paragraph = <String>[];
  List<List<AiSpan>>? listItems;
  var listOrdered = false;
  var listStart = 1;

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    blocks.add(AiParagraph(parseAiInline(paragraph.join('\n'))));
    paragraph.clear();
  }

  void flushList() {
    final items = listItems;
    if (items == null) return;
    blocks.add(
      AiListBlock(ordered: listOrdered, items: items, start: listStart),
    );
    listItems = null;
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final fence = _fence.firstMatch(line);
    if (fence != null) {
      flushParagraph();
      flushList();
      final marker = fence.group(1)!;
      final lang = fence.group(2);
      final code = <String>[];
      i++;
      // Fence chưa đóng (đang stream) → phần còn lại là code
      while (i < lines.length && lines[i].trim() != marker) {
        code.add(lines[i]);
        i++;
      }
      i++;
      blocks.add(
        AiCodeBlock(
          code.join('\n'),
          language: lang == null || lang.isEmpty ? null : lang,
        ),
      );
      continue;
    }
    if (line.trim().isEmpty) {
      flushParagraph();
      flushList();
      i++;
      continue;
    }
    final heading = _heading.firstMatch(line);
    if (heading != null) {
      flushParagraph();
      flushList();
      blocks.add(
        AiHeading(heading.group(1)!.length, parseAiInline(heading.group(2)!)),
      );
      i++;
      continue;
    }
    final bullet = _bullet.firstMatch(line);
    final ordered = bullet == null ? _ordered.firstMatch(line) : null;
    if (bullet != null || ordered != null) {
      flushParagraph();
      final isOrdered = ordered != null;
      if (listItems != null && listOrdered != isOrdered) flushList();
      if (listItems == null) {
        listItems = [];
        listOrdered = isOrdered;
        listStart = isOrdered ? int.parse(ordered.group(1)!) : 1;
      }
      final text = isOrdered ? ordered.group(2)! : bullet!.group(1)!;
      listItems!.add(parseAiInline(text));
      i++;
      continue;
    }
    if (listItems != null) flushList();
    paragraph.add(line);
    i++;
  }
  flushParagraph();
  flushList();
  return blocks;
}

final _inline = RegExp(
  r'`([^`\n]+)`'
  r'|\*\*(.+?)\*\*'
  r'|\[([^\]\n]+)\]\(([^)\s]+)\)'
  r'|(https://[^\s<>()\[\]]+)',
);

/// Parse inline; `**` lồng `code`/link không hỗ trợ (giữ đơn giản).
List<AiSpan> parseAiInline(String text) {
  final spans = <AiSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > last) spans.add(AiSpan(text.substring(last, m.start)));
    if (m.group(1) != null) {
      spans.add(AiSpan(m.group(1)!, code: true));
    } else if (m.group(2) != null) {
      spans.add(AiSpan(m.group(2)!, bold: true));
    } else if (m.group(3) != null) {
      final url = safeAiLink(m.group(4)!);
      // Link không phải https → chỉ hiện chữ
      spans.add(AiSpan(m.group(3)!, url: url));
    } else {
      var raw = m.group(5)!;
      var trailing = '';
      // Bỏ dấu câu dính cuối URL
      while (raw.isNotEmpty && '.,;:!?'.contains(raw[raw.length - 1])) {
        trailing = raw[raw.length - 1] + trailing;
        raw = raw.substring(0, raw.length - 1);
      }
      spans.add(AiSpan(raw, url: safeAiLink(raw)));
      if (trailing.isNotEmpty) spans.add(AiSpan(trailing));
    }
    last = m.end;
  }
  if (last < text.length) spans.add(AiSpan(text.substring(last)));
  return spans;
}

/// Chỉ nhận https có host, không userinfo (chống link giả mạo).
Uri? safeAiLink(String raw) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  if (uri.userInfo.isNotEmpty) return null;
  return uri;
}
