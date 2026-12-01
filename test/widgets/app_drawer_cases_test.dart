// T1 — AppDrawer: nhóm "Học tập & cộng đồng", badge, layout, l10n (UT widget).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/app_drawer.dart';

import '../integration/student/support/student_it_harness.dart';

void main() {
  group('AppDrawer', () {
    late List<String> taps;

    setUp(() => taps = []);

    Widget drawer({
      String name = 'Học sinh A',
      String email = 'student1@demo.com',
      int count = 0,
      List<AppDrawerEntry>? extra,
      String? section = 'Học tập & cộng đồng',
    }) => AppDrawer(
      userName: name,
      userEmail: email,
      userAvatar: 'https://cdn.test/a.png',
      notificationCount: count,
      onNotificationsTap: () => taps.add('notifications'),
      onBookmarksTap: () => taps.add('bookmarks'),
      onSearchTap: () => taps.add('search'),
      onSettingsTap: () => taps.add('settings'),
      onHelpTap: () => taps.add('help'),
      onLogoutTap: () => taps.add('logout'),
      extraSectionTitle: section,
      extraEntries:
          extra ??
          [
            for (final label in [
              'Diễn đàn',
              'Bảng xếp hạng',
              'Cuộc thi',
              'Xu',
              'Voucher',
              'Xác thực chứng chỉ',
            ])
              AppDrawerEntry(
                icon: Icons.star,
                label: label,
                onTap: () => taps.add(label),
              ),
          ],
    );

    Future<void> open(
      WidgetTester tester,
      Widget d, {
      Locale locale = const Locale('vi'),
      ThemeMode themeMode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(
        studentApp(
          Scaffold(drawer: d, body: const SizedBox()),
          locale: locale,
          themeMode: themeMode,
        ),
      );
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
    }

    testWidgets('should render study & community section with all entries', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        setViewport(tester, const Size(390, 1400));
        await open(tester, drawer());

        expect(find.text('Học tập & cộng đồng'), findsOneWidget);
        for (final label in ['Diễn đàn', 'Bảng xếp hạng', 'Cuộc thi', 'Xu']) {
          await tester.tap(find.text(label));
        }
        expect(taps, ['Diễn đàn', 'Bảng xếp hạng', 'Cuộc thi', 'Xu']);
      });
    });

    testWidgets('should hide section header when there is no extra entry', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        await open(tester, drawer(extra: const []));
        expect(find.text('Học tập & cộng đồng'), findsNothing);
      });
    });

    testWidgets('should route every main item to its own callback', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        setViewport(tester, const Size(390, 1400));
        await open(tester, drawer(extra: const []));
        for (final label in [
          'Thông báo',
          'Đã lưu',
          'Tìm kiếm',
          'Cài đặt',
          'Trợ giúp',
          'Đăng xuất',
        ]) {
          await tester.tap(find.text(label));
        }
        expect(taps, [
          'notifications',
          'bookmarks',
          'search',
          'settings',
          'help',
          'logout',
        ]);
      });
    });

    for (final (count, shown) in [(0, null), (1, '1'), (120, '120')]) {
      testWidgets('should show badge $shown for $count unread', (tester) async {
        await mockNetworkImagesFor(() async {
          await open(tester, drawer(count: count));
          final tile = find.ancestor(
            of: find.text('Thông báo'),
            matching: find.byType(ListTile),
          );
          final trailing = tester.widget<ListTile>(tile).trailing;
          if (shown == null) {
            expect(trailing, isNull);
          } else {
            expect(
              find.descendant(of: tile, matching: find.text(shown)),
              findsOneWidget,
            );
          }
        });
      });
    }

    testWidgets('should render English labels', (tester) async {
      await mockNetworkImagesFor(() async {
        await open(tester, drawer(extra: const []), locale: const Locale('en'));
        final l10n = AppLocalizations.of(
          tester.element(find.byType(AppDrawer)),
        )!;
        expect(find.text(l10n.drawerSettings), findsOneWidget);
        expect(find.text('Cài đặt'), findsNothing);
      });
    });

    testWidgets('should localize the close button tooltip in English', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        await open(tester, drawer(), locale: const Locale('en'));
        expect(find.byTooltip('Đóng menu'), findsNothing);
        expect(find.byTooltip('Close menu'), findsOneWidget);
      });
    });

    for (final entry in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          'should not overflow at ${entry.key} x$scale with very long name',
          (tester) async {
            await mockNetworkImagesFor(() async {
              setViewport(tester, entry.value, textScale: scale);
              await open(
                tester,
                drawer(
                  name: 'Nguyễn Thị Phương Thảo Hoàng Minh Châu 🌸' * 3,
                  email: '${'very.long.student.email' * 4}@truong.edu.vn',
                  count: 9999,
                ),
                themeMode: scale > 1 ? ThemeMode.dark : ThemeMode.light,
              );
              expectNoRenderErrors(tester);
            });
          },
        );
      }
    }
  });
}
