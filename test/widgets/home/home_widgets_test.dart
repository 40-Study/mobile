import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/widgets.dart';

Widget _wrap(Widget child, {double textScale = 1}) => MaterialApp(
  theme: const MaterialTheme(TextTheme()).light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  ),
);

void main() {
  group('UrgentTaskCard', () {
    testWidgets('should show task, call action and open the rest', (
      tester,
    ) async {
      var acted = 0;
      var rest = 0;
      await tester.pumpWidget(
        _wrap(
          UrgentTaskCard(
            label: 'LÀM TRƯỚC · QUÁ HẠN',
            title: '1 bài quá hạn',
            subtitle: 'Học sinh chưa nộp, đã qua hạn',
            actionLabel: 'Xem',
            onAction: () => acted++,
            restSummary: 'Còn 3 việc: a, b, c',
            onRestTap: () => rest++,
          ),
        ),
      );

      expect(find.text('1 bài quá hạn'), findsOneWidget);
      await tester.tap(find.byKey(const Key('urgent_task_action')));
      await tester.tap(find.byKey(const Key('urgent_task_rest')));
      expect(acted, 1);
      expect(rest, 1);
    });

    testWidgets('should hide rest row when there is no rest summary', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const UrgentTaskCard(label: 'LÀM TRƯỚC', title: 'Một việc')),
      );

      expect(find.byKey(const Key('urgent_task_rest')), findsNothing);
      expect(find.byKey(const Key('urgent_task_action')), findsNothing);
    });

    testWidgets('should not overflow with large text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          UrgentTaskCard(
            label: 'LÀM TRƯỚC · HẠN HÔM NAY',
            title: 'Bài viết luận văn học Ngữ văn 10 rất dài',
            subtitle: 'Hạn chót: 23:59 hôm nay',
            actionLabel: 'Làm bài',
            onAction: () {},
            restSummary: 'Còn 2 việc: Hình học 10, Vật lý 10',
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('DayTimeline', () {
    testWidgets('should render every entry and the live action', (
      tester,
    ) async {
      var attended = 0;
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            entries: [
              const DayTimelineEntry(
                time: '09:00',
                state: DayTimelineState.done,
                child: DayTimelineRow(title: 'Python cơ bản', muted: true),
              ),
              DayTimelineEntry(
                time: '14:00',
                state: DayTimelineState.live,
                child: DayTimelineLiveCard(
                  status: 'ĐANG DIỄN RA · đến 15:30',
                  title: 'Thiết kế Web',
                  actionLabel: 'Điểm danh',
                  onAction: () => attended++,
                ),
              ),
              const DayTimelineEntry(
                time: '17:00',
                state: DayTimelineState.upcoming,
                child: DayTimelineRow(overline: 'LAN', title: 'Tiếng Anh'),
              ),
            ],
          ),
        ),
      );

      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('Thiết kế Web'), findsOneWidget);
      expect(find.text('LAN'), findsOneWidget);
      await tester.tap(find.byKey(const Key('day_timeline_live_action')));
      expect(attended, 1);
    });

    testWidgets('should not overflow with large text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DayTimeline(
            entries: [
              DayTimelineEntry(
                time: '09:00',
                state: DayTimelineState.live,
                child: DayTimelineLiveCard(
                  status: 'MINH ĐANG HỌC · đến 10:30',
                  title: 'Toán (Đại số 10)',
                  subtitle: 'Phương trình bậc hai & Định lý Vi-ét',
                ),
              ),
            ],
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
