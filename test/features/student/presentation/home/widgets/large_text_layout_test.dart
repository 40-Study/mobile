import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/home_highlight.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
import 'package:study/theme/style.dart';

const _scales = [1.0, 1.5, 2.0];

Future<void> _pump(WidgetTester tester, double scale, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: MaterialTheme(ThemeData().textTheme).light(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

/// Text có hiện đủ không (không bị cắt bởi maxLines/ellipsis).
bool _fullyShown(WidgetTester tester, Finder text) =>
    !tester.renderObject<RenderParagraph>(text).didExceedMaxLines;

void main() {
  final session = ScheduleItemModel(
    id: 's1',
    sessionId: 's1',
    title: 'Lớp ReactJS K12 - Tối 2-4-6',
    type: 'class',
    startTime: DateTime(2026, 12, 11, 19),
    endTime: DateTime(2026, 12, 11, 21),
  );

  group('Large text layout', () {
    for (final scale in _scales) {
      testWidgets('next session card shows full time at x$scale', (
        tester,
      ) async {
        await _pump(
          tester,
          scale,
          HomeSessionHighlight(item: session, isOngoing: false, onOpen: () {}),
        );

        expect(tester.takeException(), isNull);
        final eyebrow = find.textContaining('19:00 - 21:00');
        expect(eyebrow, findsOneWidget);
        expect(_fullyShown(tester, eyebrow), isTrue);
        expect(_fullyShown(tester, find.text('Xem chi tiết')), isTrue);
        expect(_fullyShown(tester, find.text(session.title)), isTrue);
      });

      testWidgets('tab header shows full greeting at x$scale', (
        tester,
      ) async {
        await _pump(
          tester,
          scale,
          const StudentTabHeader(
            eyebrow: 'Chào buổi chiều',
            title: 'C ơi, học tiếp nhé!',
            notificationCount: 0,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(_fullyShown(tester, find.text('Chào buổi chiều')), isTrue);
        expect(_fullyShown(tester, find.text('C ơi, học tiếp nhé!')), isTrue);
      });
    }
  });
}
