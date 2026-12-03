import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/data/models/badge_model.dart';
import 'package:study/features/student/presentation/achievement/all_achievements_screen.dart';
import 'package:study/features/student/presentation/achievement/all_certificates_screen.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  final screens = <String, Widget Function()>{
    'AllAchievementsScreen': () => const AllAchievementsScreen(
      badges: [BadgeModel(id: 'b', name: 'Học chăm', category: 'learning')],
    ),
    'AllCertificatesScreen': () => const AllCertificatesScreen(
      certificates: [
        CertificateModel(id: 'c', courseTitle: 'Toán', certificateNumber: 'C1'),
      ],
    ),
  };

  for (final screen in screens.entries) {
    group(screen.key, () {
      testWidgets('filter sheet should open without overflow', (tester) async {
        for (final size in [const Size(402, 874), const Size(320, 568)]) {
          for (final scale in [1.0, 1.3, 2.0]) {
            setViewport(tester, size, textScale: scale);
            await tester.pumpWidget(
              KeyedSubtree(key: UniqueKey(), child: studentApp(screen.value())),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byIcon(Icons.tune_rounded).first);
            await tester.pumpAndSettle();
            expect(find.byType(BottomSheet), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '${screen.key} $size scale=$scale',
            );
          }
        }
      });
    });
  }
}
