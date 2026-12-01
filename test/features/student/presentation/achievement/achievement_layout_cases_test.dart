@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/data/models/badge_model.dart';
import 'package:study/features/student/presentation/achievement/all_achievements_screen.dart';
import 'package:study/features/student/presentation/achievement/all_certificates_screen.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  final screens = <String, Widget Function()>{
    'AllAchievementsScreen': () => const AllAchievementsScreen(
      badges: [
        BadgeModel(
          id: 'b',
          name: 'Học chăm 🏆',
          description: 'Mô tả <script> 📚',
          category: 'learning',
          isEarned: true,
        ),
      ],
    ),
    'AllCertificatesScreen': () => const AllCertificatesScreen(
      certificates: [
        CertificateModel(
          id: 'c',
          courseTitle: 'Toán học 📚',
          certificateNumber: 'CERT-001',
        ),
      ],
    ),
    'CertificateDetailScreen': () => const CertificateDetailScreen(
      certificate: CertificateModel(
        id: 'c',
        courseTitle: 'Toán học 📚',
        userName: 'Học sinh',
        certificateNumber: 'CERT-001',
      ),
    ),
  };
  for (final screen in screens.entries) {
    group(screen.key, () {
      testWidgets(
        'should render ${screen.key} across student viewports scales themes and locales',
        (tester) async {
          for (final viewport in kStudentViewports.entries) {
            for (final scale in [1.0, 1.3, 2.0]) {
              for (final language in ['vi', 'en']) {
                for (final dark in [false, true]) {
                  setViewport(tester, viewport.value, textScale: scale);
                  await tester.pumpWidget(
                    KeyedSubtree(
                      key: UniqueKey(),
                      child: studentApp(
                        screen.value(),
                        locale: Locale(language),
                        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                  expect(find.byType(Scaffold), findsOneWidget);
                  expect(
                    tester.takeException(),
                    isNull,
                    reason:
                        '${screen.key} ${viewport.key} scale=$scale locale=$language dark=$dark',
                  );
                }
              }
            }
          }
        },
      );
    });
  }
}
