import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';

void main() {
  group('ParentSessionDetailScreen', () {
    testWidgets('should disable menu actions that have no backend', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentSessionDetailScreen(
            session: ParentScheduleSession(
              id: 's1',
              childId: 'c1',
              childName: 'An',
              childInitial: 'A',
              childBadgeColor: Colors.blue,
              subjectName: 'Toán',
              lessonTopic: 'Phương trình',
              startTime: DateTime(2026, 11, 28, 18),
              endTime: DateTime(2026, 11, 28, 19, 30),
              instructorName: 'Cô Lan',
              status: ParentSessionStatus.upcoming,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();

      for (final label in [
        'Thêm vào lịch (Chưa khả dụng)',
        'Chi tiết giáo trình (Chưa khả dụng)',
        'Báo cáo thắc mắc (Chưa khả dụng)',
      ]) {
        final item = tester.widget<PopupMenuItem<String>>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(PopupMenuItem<String>),
          ),
        );
        expect(item.enabled, isFalse);
      }

      await tester.tap(
        find.text('Báo cáo thắc mắc (Chưa khả dụng)'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Đã gửi'), findsNothing);
      expect(find.textContaining('Đã thêm ca học'), findsNothing);
    });
  });
}
