import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Article body view — render HTML (Tiptap) cơ bản, không thêm package.
///
/// Chỉ hỗ trợ đoạn, tiêu đề, list, trích dẫn, code và đậm/nghiêng; tag lạ bị
/// bỏ, nội dung `script`/`style`… bị loại, link chỉ hiện text (không mở).
class LessonArticleView extends StatefulWidget {
  const LessonArticleView({super.key, required this.body});

  final String body;

  @override
  State<LessonArticleView> createState() => _LessonArticleViewState();
}

class _LessonArticleViewState extends State<LessonArticleView> {
  // Cache kết quả parse, chỉ parse lại khi body đổi
  late List<ArticleBlock> _blocks = parseArticleHtml(widget.body);

  @override
  void didUpdateWidget(covariant LessonArticleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.body != widget.body) {
      _blocks = parseArticleHtml(widget.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _blocks;
    if (blocks.isEmpty) return const SizedBox.shrink();

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0) AppSpacing.vGap8,
            _ArticleBlockView(block: blocks[i]),
          ],
        ],
      ),
    );
  }
}

class _ArticleBlockView extends StatelessWidget {
  const _ArticleBlockView({required this.block});

  final ArticleBlock block;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final base = switch (block.type) {
      ArticleBlockType.heading => switch (block.level) {
        1 => tt.titleLarge,
        2 => tt.titleMedium,
        _ => tt.titleSmall,
      }?.copyWith(fontWeight: FontWeight.w700, color: cs.slate900),
      ArticleBlockType.code => tt.bodySmall?.copyWith(
        fontFamily: 'monospace',
        color: cs.slate900,
      ),
      _ => tt.bodyMedium?.copyWith(color: cs.slate900, height: 1.5),
    };
    final text = Text.rich(
      TextSpan(
        children: [
          for (final run in block.runs)
            if (run.isImage)
              // Không tải ảnh từ HTML, chỉ hiện placeholder alt
              TextSpan(
                text: run.imageAlt!.isEmpty
                    ? l10n.studentW1ArticleImage
                    : l10n.studentW1ArticleImageAlt(run.imageAlt!),
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: cs.onSurfaceVariant,
                ),
              )
            else
              TextSpan(
                text: run.text,
                style: TextStyle(
                  fontWeight: run.bold ? FontWeight.w700 : null,
                  fontStyle: run.italic ? FontStyle.italic : null,
                  fontFamily: run.code ? 'monospace' : null,
                  backgroundColor: run.code ? cs.surfaceContainerHighest : null,
                ),
              ),
        ],
      ),
      style: base,
    );

    final indent = 16.0 * block.depth;
    return switch (block.type) {
      ArticleBlockType.listItem => Padding(
        padding: EdgeInsets.only(left: indent),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 28, child: Text(block.marker ?? '•', style: base)),
            Expanded(child: text),
          ],
        ),
      ),
      ArticleBlockType.quote => Container(
        margin: EdgeInsets.only(left: indent),
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: cs.outlineVariant, width: 3)),
        ),
        child: text,
      ),
      ArticleBlockType.code => Container(
        margin: EdgeInsets.only(left: indent),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: text,
      ),
      _ => Padding(
        padding: EdgeInsets.only(left: indent),
        child: text,
      ),
    };
  }
}

enum ArticleBlockType { paragraph, heading, listItem, quote, code }

@immutable
class ArticleRun {
  const ArticleRun(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.code = false,
    this.imageAlt,
  });

  /// Placeholder cho `<img>`, alt rỗng nếu không có
  const ArticleRun.image(String alt) : this('', imageAlt: alt);

  final String text;
  final bool bold;
  final bool italic;
  final bool code;
  final String? imageAlt;

  bool get isImage => imageAlt != null;

  bool sameStyle(ArticleRun other) =>
      !isImage &&
      !other.isImage &&
      bold == other.bold &&
      italic == other.italic &&
      code == other.code;

  ArticleRun withText(String value) => ArticleRun(
    value,
    bold: bold,
    italic: italic,
    code: code,
    imageAlt: imageAlt,
  );

  @override
  bool operator ==(Object other) =>
      other is ArticleRun &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic &&
      other.code == code &&
      other.imageAlt == imageAlt;

  @override
  int get hashCode => Object.hash(text, bold, italic, code, imageAlt);

  @override
  String toString() =>
      'ArticleRun($text, b=$bold, i=$italic, c=$code, img=$imageAlt)';
}

@immutable
class ArticleBlock {
  const ArticleBlock({
    required this.type,
    required this.runs,
    this.level = 0,
    this.depth = 0,
    this.marker,
  });

  final ArticleBlockType type;
  final List<ArticleRun> runs;

  /// Heading level 1-6
  final int level;

  /// Độ sâu list lồng nhau để thụt lề
  final int depth;

  /// "•" hoặc "1." cho list item
  final String? marker;

  String get text => runs.map((r) => r.text).join();
}

// Chỉ coi là HTML khi có dạng tag thật, `a < b` vẫn là text
final _looksLikeHtml = RegExp(r'<[a-zA-Z/!]');
// Độ dài entity bị giới hạn để regex luôn tuyến tính
final _entity = RegExp(r'&(#[xX][0-9a-fA-F]{1,6}|#[0-9]{1,7}|[a-zA-Z]{2,8});');
final _whitespace = RegExp(r'\s+');
final _olStart = RegExp(r'''\bstart\s*=\s*["']?(-?\d{1,6})''');
final _imgAlt = RegExp(
  r'''\balt\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))''',
  caseSensitive: false,
);

const _namedEntities = {
  'nbsp': ' ',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'amp': '&',
};

// Raw text: nội dung không bao giờ hiển thị, nhảy thẳng tới tag đóng
const _skipTags = {
  'script',
  'style',
  'iframe',
  'object',
  'embed',
  'noscript',
  'template',
  'svg',
  'math',
  'head',
  'title',
  'textarea',
  'select',
};
const _blockTags = {'p', 'div', 'section', 'article', 'tr', 'table'};

/// Parse HTML thành block an toàn (chỉ text, không chạy gì), O(n) kể cả với
/// HTML hỏng. Chuỗi không có tag được giữ nguyên xuống dòng.
List<ArticleBlock> parseArticleHtml(String html) {
  final source = html.replaceAll('\r\n', '\n');
  if (!_looksLikeHtml.hasMatch(source)) {
    final text = decodeArticleEntities(source).trim();
    return text.isEmpty
        ? const []
        : [
            ArticleBlock(
              type: ArticleBlockType.paragraph,
              runs: [ArticleRun(text)],
            ),
          ];
  }
  return _ArticleParser(source).parse();
}

/// Giải mã entity một lượt: `&#38;lt;` → `&lt;` (không giải mã lặp).
String decodeArticleEntities(String input) {
  if (!input.contains('&')) return input;
  return input.replaceAllMapped(_entity, (m) {
    final body = m.group(1)!;
    if (!body.startsWith('#')) {
      return _namedEntities[body.toLowerCase()] ?? m.group(0)!;
    }
    final hex = body.length > 1 && (body[1] == 'x' || body[1] == 'X');
    final code = hex
        ? int.tryParse(body.substring(2), radix: 16)
        : int.tryParse(body.substring(1));
    final invalid =
        code == null ||
        code <= 0 ||
        code > 0x10FFFF ||
        (code >= 0xD800 && code <= 0xDFFF);
    return invalid ? m.group(0)! : String.fromCharCode(code);
  });
}

bool _isNameChar(int c) =>
    (c >= 0x61 && c <= 0x7A) || // a-z
    (c >= 0x41 && c <= 0x5A) || // A-Z
    (c >= 0x30 && c <= 0x39); // 0-9

// Chỉ hạ ASCII để index trùng với chuỗi gốc (toLowerCase có thể đổi độ dài)
String _asciiLower(String s) => String.fromCharCodes(
  s.codeUnits.map((c) => c >= 0x41 && c <= 0x5A ? c + 0x20 : c),
);

bool _isLetter(int c) => (c >= 0x61 && c <= 0x7A) || (c >= 0x41 && c <= 0x5A);

class _ListCtx {
  _ListCtx({required this.ordered, this.counter = 0});

  final bool ordered;
  int counter;
}

class _ArticleParser {
  _ArticleParser(this._html) : _lower = _asciiLower(_html);

  final String _html;
  // Bản lowercase để tìm tag đóng không phân biệt hoa thường
  final String _lower;
  final _blocks = <ArticleBlock>[];
  final _runs = <ArticleRun>[];
  final _lists = <_ListCtx>[];
  var _type = ArticleBlockType.paragraph;
  var _level = 0;
  _ListCtx? _liList;
  var _bold = 0;
  var _italic = 0;
  var _code = 0;
  var _pre = 0;
  var _quote = 0;

  List<ArticleBlock> parse() {
    final html = _html;
    final n = html.length;
    var i = 0;
    while (i < n) {
      final lt = html.indexOf('<', i);
      if (lt < 0) {
        _text(html.substring(i));
        break;
      }
      _text(html.substring(i, lt));
      i = _tag(lt);
    }
    _flush();
    return List.unmodifiable(_blocks);
  }

  /// Xử lý 1 tag bắt đầu tại [lt], trả về vị trí tiếp theo (n = dừng).
  int _tag(int lt) {
    final html = _html;
    final n = html.length;
    if (html.startsWith('<!--', lt)) {
      // Comment không đóng → bỏ phần còn lại
      final end = html.indexOf('-->', lt + 4);
      return end < 0 ? n : end + 3;
    }
    final next = lt + 1 < n ? html.codeUnitAt(lt + 1) : -1;
    if (next == 0x21 || next == 0x3F) {
      // <!DOCTYPE …> / <?xml …?>
      final end = html.indexOf('>', lt);
      return end < 0 ? n : end + 1;
    }
    final closing = next == 0x2F;
    final nameStart = closing ? lt + 2 : lt + 1;
    var j = nameStart;
    if (j >= n || !_isLetter(html.codeUnitAt(j))) {
      // `a < b`, `</ x` → '<' là text
      _text('<');
      return lt + 1;
    }
    while (j < n && _isNameChar(html.codeUnitAt(j))) {
      j++;
    }
    final name = _lower.substring(nameStart, j);
    // Tìm '>' ngoài ngoặc kép/đơn của giá trị thuộc tính
    var k = j;
    int? quote;
    while (k < n) {
      final c = html.codeUnitAt(k);
      if (quote != null) {
        if (c == quote) quote = null;
      } else if (c == 0x22 || c == 0x27) {
        quote = c;
      } else if (c == 0x3E) {
        break;
      }
      k++;
    }
    if (k >= n) {
      // Tag không đóng → phần còn lại là text
      _text(html.substring(lt));
      return n;
    }
    final raw = html.substring(lt, k + 1);
    if (closing) {
      _close(name);
      return k + 1;
    }
    if (_skipTags.contains(name)) {
      if (raw.endsWith('/>')) return k + 1;
      final end = _lower.indexOf('</$name', k + 1);
      if (end < 0) return n;
      final gt = html.indexOf('>', end);
      return gt < 0 ? n : gt + 1;
    }
    _open(name, raw);
    return k + 1;
  }

  void _open(String name, String raw) {
    switch (name) {
      case 'br':
        _append('\n');
      case 'img':
        final m = _imgAlt.firstMatch(raw);
        final alt = m == null
            ? ''
            : (m.group(1) ?? m.group(2) ?? m.group(3) ?? '');
        _runs.add(
          ArticleRun.image(
            decodeArticleEntities(alt).replaceAll(_whitespace, ' ').trim(),
          ),
        );
      case 'strong' || 'b':
        _bold++;
      case 'em' || 'i':
        _italic++;
      case 'code':
        _code++;
      case 'ul' || 'ol':
        _flush();
        final start = name == 'ol'
            ? int.tryParse(_olStart.firstMatch(raw)?.group(1) ?? '')
            : null;
        _lists.add(_ListCtx(ordered: name == 'ol', counter: (start ?? 1) - 1));
      case 'li':
        _flush();
        _type = ArticleBlockType.listItem;
        _liList = _lists.isEmpty ? null : _lists.last;
      case 'blockquote':
        _flush();
        _quote++;
        _resetType();
      case 'pre':
        _flush();
        _pre++;
        _resetType();
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        _flush();
        _type = ArticleBlockType.heading;
        _level = int.parse(name.substring(1));
      default:
        // <p> trong <li> (Tiptap) giữ marker của li nếu chưa có text
        if (_blockTags.contains(name) && _hasContent) _flush();
    }
  }

  void _close(String name) {
    switch (name) {
      case 'strong' || 'b':
        if (_bold > 0) _bold--;
      case 'em' || 'i':
        if (_italic > 0) _italic--;
      case 'code':
        if (_code > 0) _code--;
      case 'ul' || 'ol':
        _flush();
        if (_lists.isNotEmpty) _lists.removeLast();
        _resetType();
      case 'blockquote':
        _flush();
        if (_quote > 0) _quote--;
        _resetType();
      case 'pre':
        _flush();
        if (_pre > 0) _pre--;
        _resetType();
      case 'h1' ||
          'h2' ||
          'h3' ||
          'h4' ||
          'h5' ||
          'h6' ||
          'li' ||
          'p' ||
          'div' ||
          'section' ||
          'article' ||
          'tr' ||
          'table':
        _flush();
    }
  }

  void _text(String raw) {
    if (raw.isEmpty) return;
    var text = decodeArticleEntities(raw);
    if (_pre == 0) text = text.replaceAll(_whitespace, ' ');
    if (text.isEmpty) return;
    _append(text);
  }

  void _append(String text) {
    final run = ArticleRun(
      text,
      bold: _bold > 0,
      italic: _italic > 0,
      code: _code > 0 && _pre == 0,
    );
    // Gộp run cùng style để TextSpan gọn
    if (_runs.isNotEmpty && _runs.last.sameStyle(run)) {
      _runs[_runs.length - 1] = run.withText(_runs.last.text + text);
      return;
    }
    _runs.add(run);
  }

  bool get _hasContent =>
      _runs.any((r) => r.isImage || r.text.trim().isNotEmpty);

  void _flush() {
    if (_hasContent) {
      var runs = List.of(_runs);
      if (_type != ArticleBlockType.code) {
        // Trim đầu/cuối block, giữ khoảng trắng giữa các run
        runs[0] = runs.first.withText(runs.first.text.trimLeft());
        runs[runs.length - 1] = runs.last.withText(runs.last.text.trimRight());
        runs = runs.where((r) => r.isImage || r.text.isNotEmpty).toList();
      }
      String? marker;
      if (_type == ArticleBlockType.listItem) {
        // Chỉ li có nội dung mới tăng số thứ tự
        final list = _liList;
        if (list != null && list.ordered) {
          list.counter++;
          marker = '${list.counter}.';
        } else {
          marker = '•';
        }
      }
      _blocks.add(
        ArticleBlock(
          type: _type,
          runs: List.unmodifiable(runs),
          level: _level,
          depth: _lists.isEmpty ? 0 : _lists.length - 1,
          marker: marker,
        ),
      );
    }
    _runs.clear();
    _resetType();
  }

  // Sau khi xong 1 block, đoạn tiếp theo kế thừa ngữ cảnh pre/quote
  void _resetType() {
    _type = _pre > 0
        ? ArticleBlockType.code
        : _quote > 0
        ? ArticleBlockType.quote
        : ArticleBlockType.paragraph;
    _level = 0;
    _liList = null;
  }
}
