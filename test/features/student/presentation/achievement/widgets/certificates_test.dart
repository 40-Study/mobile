import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/presentation/achievement/all_certificates_screen.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_card.dart';
import 'package:study/l10n/app_localizations.dart';

import '../achievement_test_app.dart';

Widget _screenApp(
  List<CertificateModel> certs, {
  Locale locale = const Locale('vi'),
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: AllCertificatesScreen(certificates: certs),
  );
}

void _expectNoFakeData() {
  expect(find.textContaining('ForteX'), findsNothing);
  expect(find.textContaining('FTX-2026'), findsNothing);
  expect(find.textContaining('65%'), findsNothing);
  expect(find.textContaining('16/24'), findsNothing);
  expect(find.textContaining('đang học'), findsNothing);
  expect(find.textContaining('ĐANG THEO HỌC'), findsNothing);
  expect(find.textContaining('12 Tháng 10, 2026'), findsNothing);
}

void main() {
  group('AllCertificatesScreen', () {
    testWidgets(
      'chứng chỉ thiếu field → ẩn dòng, không bịa số/giảng viên (vi)',
      (tester) async {
        await tester.pumpWidget(
          _screenApp(const [
            CertificateModel(id: 'c1', courseTitle: 'Flutter nâng cao'),
          ]),
        );
        await tester.pumpAndSettle();

        expect(find.text('Flutter nâng cao'), findsOneWidget);
        expect(find.text('1 chứng chỉ đã cấp'), findsOneWidget);
        expect(find.text('Chứng chỉ đã cấp (1)'), findsOneWidget);
        expect(find.textContaining('Giảng viên:'), findsNothing);
        // Không có mã chứng chỉ → không có nút chia sẻ giả.
        expect(find.byIcon(Icons.share_outlined), findsNothing);
        // Nút "Tải PDF" giả đã bị bỏ.
        expect(find.text('Tải PDF'), findsNothing);
        _expectNoFakeData();
      },
    );

    testWidgets('hiển thị field thật khi có (en)', (tester) async {
      await tester.pumpWidget(
        _screenApp([
          CertificateModel(
            id: 'c1',
            courseTitle: 'Go Backend',
            instructorName: 'Nguyen Van A',
            certificateNumber: 'CERT-123',
            issueDate: DateTime(2026, 3, 5),
            certificateUrl: 'https://example.com/c/CERT-123',
          ),
        ], locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Instructor: Nguyen Van A'), findsOneWidget);
      expect(find.text('CERT-123'), findsOneWidget);
      expect(find.text('Mar 5, 2026'), findsOneWidget);
      expect(find.text('VALID'), findsOneWidget);
      expect(find.text('1 certificate issued'), findsOneWidget);
      expect(find.text('Issued certificates (1)'), findsOneWidget);
      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
      _expectNoFakeData();
    });

    testWidgets('không có chứng chỉ → trạng thái rỗng', (tester) async {
      await tester.pumpWidget(_screenApp(const []));
      await tester.pumpAndSettle();
      expect(
        find.text('Chưa có chứng chỉ nào trong danh mục này'),
        findsOneWidget,
      );
      expect(find.text('0 chứng chỉ đã cấp'), findsOneWidget);

      await tester.pumpWidget(_screenApp(const [], locale: const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('No certificates in this category yet'), findsOneWidget);
    });
  });

  group('CertificateListCard', () {
    CertificateData data(CertificateModel m) => CertificateData(
      source: m,
      category: CertificateCategory.programming,
      color: Colors.blue,
    );

    testWidgets('is_valid=false → badge hết hiệu lực', (tester) async {
      await tester.pumpWidget(
        achievementTestApp(
          CertificateListCard(
            certificate: data(const CertificateModel(id: 'x', isValid: false)),
            onTap: () {},
          ),
        ),
      );
      expect(find.text('HẾT HIỆU LỰC'), findsOneWidget);
      expect(find.text('CÒN HIỆU LỰC'), findsNothing);
      // Thiếu tên khoá → nhãn chung, không tên giả.
      expect(find.text('Khóa học'), findsOneWidget);
    });

    testWidgets('should copy certificate number, not presigned pdf url', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.pumpWidget(
        achievementTestApp(
          CertificateListCard(
            certificate: data(
              const CertificateModel(
                id: 'x',
                certificateNumber: 'CERT-9',
                certificateUrl: 'https://s3.example/c.pdf?X-Amz-Signature=s',
              ),
            ),
            onTap: () {},
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pump();
      expect(copied, 'CERT-9');
      expect(find.text('Đã sao chép mã chứng chỉ'), findsOneWidget);
    });
  });
}
