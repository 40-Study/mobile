import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_parser.dart';

void main() {
  group('parseAiMarkdown', () {
    test('should parse heading, paragraph, lists and code block', () {
      final blocks = parseAiMarkdown(
        '## Biến\n'
        'Dùng **final** khi không đổi.\n'
        '\n'
        '- một\n'
        '* hai\n'
        '3. ba\n'
        '4) bốn\n'
        '```dart\n'
        'final x = 1;\n'
        '\n'
        '  print(x);\n'
        '```\n'
        'Hết',
      );
      expect(blocks, [
        const AiHeading(2, [AiSpan('Biến')]),
        const AiParagraph([
          AiSpan('Dùng '),
          AiSpan('final', bold: true),
          AiSpan(' khi không đổi.'),
        ]),
        const AiListBlock(
          ordered: false,
          items: [
            [AiSpan('một')],
            [AiSpan('hai')],
          ],
        ),
        const AiListBlock(
          ordered: true,
          start: 3,
          items: [
            [AiSpan('ba')],
            [AiSpan('bốn')],
          ],
        ),
        const AiCodeBlock('final x = 1;\n\n  print(x);', language: 'dart'),
        const AiParagraph([AiSpan('Hết')]),
      ]);
    });

    test('should treat unclosed fence (still streaming) as code', () {
      final blocks = parseAiMarkdown('Ví dụ:\n```\nvoid main() {');
      expect(blocks.last, const AiCodeBlock('void main() {'));
    });

    test('should not interpret markdown inside code block', () {
      final blocks = parseAiMarkdown('```\n- **x**\n# y\n```');
      expect(blocks, [const AiCodeBlock('- **x**\n# y')]);
    });

    test('should keep HTML as plain text', () {
      final blocks = parseAiMarkdown('<script>alert(1)</script> <b>x</b>');
      expect(blocks, [
        const AiParagraph([AiSpan('<script>alert(1)</script> <b>x</b>')]),
      ]);
    });
  });

  group('parseAiInline', () {
    test('should parse inline code without bold inside', () {
      expect(parseAiInline('gọi `a**b**` nhé'), const [
        AiSpan('gọi '),
        AiSpan('a**b**', code: true),
        AiSpan(' nhé'),
      ]);
    });

    test('should only link https and strip trailing punctuation', () {
      final spans = parseAiInline(
        '[docs](https://dart.dev/x) [bad](javascript:alert(1)) '
        '[http](http://a.com) xem https://flutter.dev.',
      );
      expect(spans[0], AiSpan('docs', url: Uri.parse('https://dart.dev/x')));
      expect(spans.where((s) => s.text == 'bad').single.url, isNull);
      expect(spans.where((s) => s.text == 'http').single.url, isNull);
      final bare = spans.firstWhere((s) => s.text == 'https://flutter.dev');
      expect(bare.url, Uri.parse('https://flutter.dev'));
      expect(spans.last, const AiSpan('.'));
    });

    test('should keep unmatched ** literal', () {
      expect(parseAiInline('a ** b'), const [AiSpan('a ** b')]);
    });
  });

  group('safeAiLink', () {
    test('should reject userinfo and non-https', () {
      expect(safeAiLink('https://evil@bank.com'), isNull);
      expect(safeAiLink('file:///etc/passwd'), isNull);
      expect(safeAiLink('https://'), isNull);
      expect(safeAiLink('https://40study.vn/a'), isNotNull);
    });
  });
}
