import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';
import 'package:study/widgets/whiteboard/whiteboard_canvas.dart';
import 'package:study/widgets/whiteboard/whiteboard_painter.dart';
import 'package:study/widgets/whiteboard/whiteboard_view.dart';

const _allTypes = [
  {
    'id': 'f',
    'type': 'freedraw',
    'x': 10,
    'y': 10,
    'points': [
      [0, 0],
      [5, 5],
    ],
  },
  {
    'id': 'l',
    'type': 'line',
    'points': [
      [0, 0],
      [20, 0],
    ],
  },
  {
    'id': 'a',
    'type': 'arrow',
    'startArrowhead': 'arrow',
    'points': [
      [0, 0],
      [0, 30],
    ],
  },
  {'id': 'r', 'type': 'rectangle', 'width': 40, 'height': 20, 'angle': 0.3},
  {
    'id': 'e',
    'type': 'ellipse',
    'width': 30,
    'height': 30,
    'backgroundColor': '#ffc9c9',
  },
  {'id': 'd', 'type': 'diamond', 'width': 30, 'height': 40},
  {'id': 't', 'type': 'text', 'text': 'x²', 'fontSize': 28},
  {
    'id': 'i',
    'type': 'image',
    'fileId': 'f1',
    'width': 10,
    'height': 10,
    'scale': [-1, 1],
  },
];

void main() {
  group('WhiteboardParser', () {
    test('should parse all supported Excalidraw element types', () {
      final elements = WhiteboardParser.parseElements(_allTypes);
      expect(elements.map((e) => e.type), WhiteboardElementType.values);
    });

    test('should skip unknown types and malformed items without throwing', () {
      final elements = WhiteboardParser.parseElements([
        {'id': 'img', 'type': 'image', 'fileId': 'x'},
        {'id': 'fr', 'type': 'frame'},
        {'type': 'rectangle'},
        {'id': '', 'type': 'rectangle'},
        'not a map',
        null,
        {
          'id': 'bad-line',
          'type': 'line',
          'points': [
            ['a', 1],
          ],
        },
        {'id': 'empty-text', 'type': 'text', 'text': ''},
        {'id': 'ok', 'type': 'rectangle'},
      ]);
      expect(elements.map((e) => e.id), ['ok']);
    });

    test('should retain image reference, opacity and mirror direction', () {
      final element = WhiteboardParser.parseElement({
        ..._allTypes.last,
        'opacity': 50,
      })!;
      expect(element.fileId, 'f1');
      expect(element.imageScaleX, -1);
      expect(element.imageScaleY, 1);
      expect(element.opacity, 0.5);
    });

    test('should return empty list for non-list input', () {
      expect(WhiteboardParser.parseElements({'elements': <Object>[]}), isEmpty);
      expect(WhiteboardParser.parseElements(null), isEmpty);
    });

    test('should default missing fields', () {
      final e = WhiteboardParser.parseElement({
        'id': 'r',
        'type': 'rectangle',
      })!;
      expect(e.x, 0);
      expect(e.width, 0);
      expect(e.opacity, 1);
      expect(e.strokeColor, const Color(0xff1e1e1e));
      expect(e.backgroundColor, isNull);
      expect(e.version, 0);
      expect(e.isDeleted, isFalse);
    });

    test('should honor arrowhead null and deleted flag', () {
      final e = WhiteboardParser.parseElement({
        'id': 'a',
        'type': 'arrow',
        'endArrowhead': null,
        'isDeleted': true,
        'opacity': 50,
        'points': [
          [0, 0],
          [1, 1],
        ],
      })!;
      expect(e.endArrowhead, isFalse);
      expect(e.isDeleted, isTrue);
      expect(e.opacity, 0.5);
    });

    test('should parse hex colors and reject others', () {
      expect(WhiteboardParser.parseColor('#f00'), const Color(0xffff0000));
      expect(WhiteboardParser.parseColor('#1971c2'), const Color(0xff1971c2));
      expect(WhiteboardParser.parseColor('#00000080'), const Color(0x80000000));
      expect(WhiteboardParser.parseColor('transparent'), isNull);
      expect(WhiteboardParser.parseColor('#zzzzzz'), isNull);
      expect(WhiteboardParser.parseColor(12), isNull);
    });

    test('should compute bounds from points offset by position', () {
      final e = WhiteboardParser.parseElement(_allTypes.first)!;
      expect(e.bounds, const Rect.fromLTRB(10, 10, 15, 15));
    });
  });

  group('WhiteboardCanvas', () {
    test('should reject unsafe file URLs and keep signed HTTPS URLs', () {
      for (final url in [
        'file:///etc/passwd',
        'data:image/png;base64,AA',
        'https://user:password@example.test/a.png',
        '//example.test/a.png',
        'javascript:alert(1)',
      ]) {
        expect(WhiteboardCanvas.fileUri({'dataURL': url}), isNull);
      }
      expect(
        WhiteboardCanvas.fileUri({
          'dataURL': 'https://cdn.example.test/a.png?sig=x',
        }).toString(),
        'https://cdn.example.test/a.png?sig=x',
      );
    });
  });

  group('WhiteboardPainter', () {
    test(
      'should paint remote image in scene order beneath later shapes',
      () async {
        final sourceRecorder = PictureRecorder();
        Canvas(
          sourceRecorder,
        ).drawColor(const Color(0xffff0000), BlendMode.src);
        final picture = sourceRecorder.endRecording();
        final image = await picture.toImage(10, 10);
        picture.dispose();
        final recorder = PictureRecorder();
        WhiteboardPainter(
          elements: WhiteboardParser.parseElements([
            {
              'id': 'i',
              'type': 'image',
              'fileId': 'f1',
              'width': 10,
              'height': 10,
            },
            {
              'id': 'r',
              'type': 'rectangle',
              'x': 5,
              'width': 5,
              'height': 10,
              'strokeColor': '#0000ff',
              'backgroundColor': '#0000ff',
            },
          ]),
          images: {'f1': image},
        ).paint(Canvas(recorder), const Size(10, 10));
        final outputPicture = recorder.endRecording();
        final output = await outputPicture.toImage(10, 10);
        final pixels = (await output.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        expect(pixels.getUint8((5 * 10 + 1) * 4), 255); // image red
        expect(pixels.getUint8((5 * 10 + 8) * 4 + 2), 255); // later shape blue
        image.dispose();
        output.dispose();
        outputPicture.dispose();
      },
    );

    test('should paint every supported type without errors', () {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      WhiteboardPainter(
        elements: WhiteboardParser.parseElements(_allTypes),
        scale: 2,
        origin: const Offset(-5, -5),
        pendingStroke: const [Offset.zero, Offset(3, 3)],
      ).paint(canvas, const Size(200, 200));
      expect(recorder.endRecording(), isNotNull);
    });

    test('should repaint when list grows in place', () {
      final list = WhiteboardParser.parseElements(_allTypes).toList();
      final old = WhiteboardPainter(elements: list);
      list.add(list.first);
      expect(WhiteboardPainter(elements: list).shouldRepaint(old), isTrue);
      final same = WhiteboardPainter(elements: list);
      expect(WhiteboardPainter(elements: list).shouldRepaint(same), isFalse);
    });
  });

  group('WhiteboardView', () {
    testWidgets('should render zoomable board without layout errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhiteboardView(
              elements: WhiteboardParser.parseElements(_allTypes),
            ),
          ),
        ),
      );
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('should ignore deleted elements in scene bounds', () {
      final bounds = WhiteboardView.sceneBounds([
        const WhiteboardElement(
          id: 'a',
          type: WhiteboardElementType.rectangle,
          width: 10,
          height: 10,
        ),
        const WhiteboardElement(
          id: 'b',
          type: WhiteboardElementType.rectangle,
          x: 1000,
          width: 10,
          height: 10,
          isDeleted: true,
        ),
      ]);
      expect(bounds, const Rect.fromLTWH(0, 0, 10, 10));
    });
  });
}
