import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/push_foreground_banner.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/l10n/app_localizations.dart';

NotificationModel _n(String id, String title, String body) => NotificationModel(
  id: id,
  title: title,
  body: body,
  createdAt: DateTime.utc(2026, 12, 6),
);

void main() {
  late GlobalKey<NavigatorState> navigatorKey;
  late GlobalKey<ScaffoldMessengerState> messengerKey;
  late List<NotificationModel> opened;
  late PushForegroundBanner banner;

  setUp(() {
    navigatorKey = GlobalKey<NavigatorState>();
    messengerKey = GlobalKey<ScaffoldMessengerState>();
    opened = [];
    banner = PushForegroundBanner(
      navigatorKey: navigatorKey,
      messengerKey: messengerKey,
      onView: opened.add,
    );
  });

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );

  testWidgets('hiện tiêu đề + nội dung, bấm "Xem" mở đích', (tester) async {
    await pumpApp(tester);
    final n = _n('n-1', 'Bài tập mới', 'Toán chương 3');

    banner.show(n);
    await tester.pumpAndSettle();

    expect(find.text('Bài tập mới'), findsOneWidget);
    expect(find.text('Toán chương 3'), findsOneWidget);
    await tester.tap(find.text('Xem'));
    await tester.pumpAndSettle();

    expect(opened, [n]);
  });

  testWidgets('banner mới thay banner cũ, không dồn hàng', (tester) async {
    await pumpApp(tester);

    banner.show(_n('n-1', 'Cũ', ''));
    await tester.pumpAndSettle();
    banner.show(_n('n-2', 'Mới', ''));
    await tester.pumpAndSettle();

    expect(find.text('Cũ'), findsNothing);
    expect(find.text('Mới'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);

    // Banner cũ không quay lại sau khi banner mới hết giờ
    await tester.pump(PushForegroundBanner.displayDuration);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('không có tiêu đề → tiêu đề mặc định; hide() ẩn banner', (
    tester,
  ) async {
    await pumpApp(tester);

    banner.show(_n('n-3', '', 'Nội dung'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn có thông báo mới'), findsOneWidget);

    banner.hide();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('chưa có messenger/navigator → bỏ qua, không lỗi', (
    tester,
  ) async {
    banner.show(_n('n-4', 't', 'b'));
    expect(opened, isEmpty);
  });

  group('không đụng SnackBar của app', () {
    void appSnack(String text) => messengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
        persist: false,
      ),
    );

    testWidgets(
      'SnackBar app đang hiện → push tới: app vẫn hiện đủ rồi banner',
      (tester) async {
        await pumpApp(tester);
        appSnack('Đã lưu');
        await tester.pumpAndSettle();

        banner.show(_n('n-1', 'Push', ''));
        await tester.pumpAndSettle();
        expect(find.text('Đã lưu'), findsOneWidget);
        expect(find.text('Push'), findsNothing);

        // Hết giờ của SnackBar app → banner hiện sau
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Đã lưu'), findsNothing);
        expect(find.text('Push'), findsOneWidget);
      },
    );

    testWidgets('banner đang hiện + SnackBar app đang chờ → push mới: '
        'chỉ ẩn banner cũ, SnackBar app hiện trước banner mới', (tester) async {
      await pumpApp(tester);
      banner.show(_n('n-1', 'Push 1', ''));
      await tester.pumpAndSettle();
      appSnack('Đã lưu');
      await tester.pump();

      banner.show(_n('n-2', 'Push 2', ''));
      await tester.pumpAndSettle();
      expect(find.text('Push 1'), findsNothing);
      expect(find.text('Đã lưu'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Push 2'), findsOneWidget);
    });

    testWidgets('banner còn chờ sau SnackBar app → push mới đổi nội dung, '
        'không dồn thêm banner', (tester) async {
      await pumpApp(tester);
      appSnack('Đã lưu');
      await tester.pumpAndSettle();
      banner
        ..show(_n('n-1', 'Push 1', ''))
        ..show(_n('n-2', 'Push 2', ''));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Push 1'), findsNothing);
      expect(find.text('Push 2'), findsOneWidget);
      await tester.tap(find.text('Xem'));
      await tester.pumpAndSettle();
      expect(opened.single.id, 'n-2');

      // Không còn banner thứ hai xếp hàng
      await tester.pump(PushForegroundBanner.displayDuration);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
