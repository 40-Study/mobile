import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';

List<String> _texts(String html) =>
    parseArticleHtml(html).map((b) => b.text).toList();

void main() {
  group('parseArticleHtml', () {
    test('should map headings, lists and inline styles to blocks', () {
      final blocks = parseArticleHtml(
        '<h2>Tiêu đề</h2><p>Dòng <strong>đậm</strong> và <em>nghiêng</em></p>'
        '<ul><li><p>A &amp; B</p></li><li>&lt;x&gt;</li></ul>'
        '<ol><li>Một</li><li>Hai</li></ol>',
      );

      expect(blocks.map((b) => b.type), [
        ArticleBlockType.heading,
        ArticleBlockType.paragraph,
        ArticleBlockType.listItem,
        ArticleBlockType.listItem,
        ArticleBlockType.listItem,
        ArticleBlockType.listItem,
      ]);
      expect(blocks[0].level, 2);
      expect(blocks[1].runs, const [
        ArticleRun('Dòng '),
        ArticleRun('đậm', bold: true),
        ArticleRun(' và '),
        ArticleRun('nghiêng', italic: true),
      ]);
      expect(blocks.skip(2).map((b) => '${b.marker} ${b.text}'), [
        '• A & B',
        '• <x>',
        '1. Một',
        '2. Hai',
      ]);
    });

    test('should indent nested lists and keep parent numbering', () {
      final blocks = parseArticleHtml(
        '<ol start="3"><li>Cha<ul><li>Con</li></ul></li><li></li>'
        '<li>Kế</li></ol>',
      );

      expect(blocks.map((b) => '${b.depth}:${b.marker} ${b.text}'), [
        '0:3. Cha',
        '1:• Con',
        '0:4. Kế',
      ]);
    });

    test('should drop script, style and comments in any case', () {
      expect(
        _texts(
          '<p>Trước<SCRIPT type="x">alert("<p>x</p>")</ScRiPt></p>'
          '<style>p{}</style><!-- <p>ẩn</p> -->'
          '<p><a href="javascript:x"><span>Sau</span></a></p>',
        ),
        ['Trước', 'Sau'],
      );
    });

    test('should drop rest of input after unclosed script or comment', () {
      expect(_texts('<p>Giữ</p><script>alert(1)<p>mất</p>'), ['Giữ']);
      expect(_texts('<p>Giữ</p><!-- <p>mất</p>'), ['Giữ']);
    });

    test('should treat less-than without tag name as text', () {
      expect(_texts('<p>1 < 2 và a<3</p>'), ['1 < 2 và a<3']);
      expect(_texts('<p>x</p>a<b'), ['x', 'a<b']);
    });

    test('should ignore greater-than inside quoted attributes', () {
      expect(_texts('<p title="1>2" data-x=\'a>b\'>Nội dung</p>'), [
        'Nội dung',
      ]);
    });

    test('should decode entities once and keep invalid ones', () {
      expect(_texts('<p>&#38;lt; &#x26; &#0; &#xD800; &bogus; &nbsp;x</p>'), [
        '&lt; & &#0; &#xD800; &bogus; x',
      ]);
    });

    test('should keep pre whitespace and br line breaks', () {
      final blocks = parseArticleHtml(
        '<p>Dòng 1<br>Dòng 2</p><pre><code>a  =\n  1</code></pre>',
      );

      expect(blocks[0].text, 'Dòng 1\nDòng 2');
      expect(blocks[1].type, ArticleBlockType.code);
      expect(blocks[1].text, 'a  =\n  1');
    });

    test('should keep image alt as placeholder run', () {
      final runs = parseArticleHtml(
        '<p>Xem <img src="https://x/a.png" alt="Sơ đồ &amp; bảng"></p>'
        '<p><img src="b.png"/></p>',
      ).expand((b) => b.runs).toList();

      expect(runs.where((r) => r.isImage).map((r) => r.imageAlt), [
        'Sơ đồ & bảng',
        '',
      ]);
    });

    test('should keep plain text line breaks unchanged', () {
      expect(_texts('Một\n\nHai < Ba'), ['Một\n\nHai < Ba']);
    });

    test('should parse 200KB of broken html in under one second', () {
      final inputs = [
        '<p>${'<a' * 100000}',
        '<!--' * 50000,
        '<p title="${'"' * 1000}${'<b x="' * 30000}',
        '${'<script>' * 20000}x',
        '${'&#x' * 60000}<p>',
      ];
      for (final input in inputs) {
        final watch = Stopwatch()..start();
        parseArticleHtml(input);
        expect(
          watch.elapsedMilliseconds,
          lessThan(1000),
          reason: input.substring(0, 20),
        );
      }
    });
  });

  group('LessonArticleView', () {
    Widget wrap(String body) => MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(body: LessonArticleView(body: body)),
    );

    testWidgets('should render image placeholder instead of loading it', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap('<p><img src="https://x/a.png" alt="Ảnh"></p>'),
      );
      await tester.pumpAndSettle();

      expect(find.text('[Hình ảnh: Ảnh]'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('should re-parse when body changes', (tester) async {
      await tester.pumpWidget(wrap('<p>Cũ</p>'));
      await tester.pumpWidget(wrap('<h1>Mới</h1>'));
      await tester.pumpAndSettle();

      expect(find.text('Cũ'), findsNothing);
      expect(find.text('Mới'), findsOneWidget);
    });
  });
}
