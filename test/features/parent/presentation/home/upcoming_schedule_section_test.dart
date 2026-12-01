import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/upcoming_schedule_section.dart';

ParentScheduleItem _item(String id, DateTime start, {Duration? length}) =>
    ParentScheduleItem(
      id: id,
      childId: 'c1',
      startTime: '',
      childName: '',
      subjectName: 'Toán $id',
      locationOrLink: 'Tại cơ sở',
      teacherOrRoom: '',
      mode: ParentScheduleMode.offline,
      statusLabel: '',
      startAt: start,
      endAt: start.add(length ?? const Duration(minutes: 90)),
    );

void main() {
  group('UpcomingScheduleSection', () {
    Future<void> pump(
      WidgetTester tester,
      List<ParentScheduleItem> items, {
      Locale locale = const Locale('vi'),
      double width = 390,
      double textScale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: UpcomingScheduleSection(
                schedules: items,
                selectedChildId: 'c1',
                children: [
                  FamilyScopeChild.sample(
                    id: 'c1',
                    name: 'An',
                    className: '6A',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should label sessions by real time, not fixed text', (
      tester,
    ) async {
      final now = DateTime.now();
      await pump(tester, [
        _item('a', now.subtract(const Duration(minutes: 10))),
        _item('b', now.add(const Duration(minutes: 30, seconds: 30))),
        _item('c', now.add(const Duration(hours: 3, minutes: 1))),
        _item('d', DateTime(2099, 1, 5, 19)),
      ]);

      expect(find.text('Đang diễn ra'), findsWidgets);
      expect(find.text('Bắt đầu sau 30 phút'), findsOneWidget);
      expect(find.text('Bắt đầu sau 3 giờ'), findsOneWidget);
      expect(find.text('Thứ Hai, 05/01 · 19:00'), findsOneWidget);
      expect(find.text('Sắp bắt đầu'), findsNothing);
      // Tên con lấy theo childId khi backend không trả child_name
      expect(find.textContaining('An — Toán a'), findsOneWidget);
    });

    testWidgets('should localize date label in English', (tester) async {
      await pump(tester, [
        _item('d', DateTime(2099, 1, 5, 19)),
      ], locale: const Locale('en'));

      expect(find.text('Monday, 05/01 · 19:00'), findsOneWidget);
    });

    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should not overflow at ${width.toInt()}px x$scale', (
          tester,
        ) async {
          await pump(
            tester,
            [
              _item('a', DateTime.now().subtract(const Duration(minutes: 5))),
              _item('d', DateTime(2099, 1, 5, 19)),
            ],
            width: width,
            textScale: scale,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
