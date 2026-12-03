import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/home/widgets/schedule_timeline_item.dart';

Widget _wrap(ScheduleTimelineItemData data) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: ScheduleTimelineItem(data: data)),
);

void main() {
  group('ScheduleTimelineItem', () {
    testWidgets('should strike cancelled session and show "Đã huỷ"', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ScheduleTimelineItemData(
            time: '17:00 - 18:00',
            title: 'IELTS',
            subtitle: 'Phòng 203',
            type: ScheduleItemType.video,
            cancelled: true,
          ),
        ),
      );

      expect(find.text('Đã huỷ'), findsOneWidget);
      final title = tester.widget<Text>(find.text('IELTS'));
      expect(title.style?.decoration, TextDecoration.lineThrough);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('should show badge instead of type label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          ScheduleTimelineItemData(
            time: '14:00 - 15:00',
            title: 'Python',
            subtitle: 'online',
            type: ScheduleItemType.video,
            badge: 'Đột xuất',
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Đột xuất'), findsOneWidget);
      expect(find.text('Đã huỷ'), findsNothing);
    });
  });
}
