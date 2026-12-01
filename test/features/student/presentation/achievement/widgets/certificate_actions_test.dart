import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_actions.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_links.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_top_bar.dart';

import '../achievement_test_app.dart';

const _download = Key('certificate_action_download');
const _share = Key('certificate_action_share');
const _linkedIn = Key('certificate_action_linkedin');
const _print = Key('certificate_action_print');

final _full = CertificateModel(
  id: 'c1',
  certificateNumber: 'CERT-2026-001',
  courseTitle: 'Toán 10',
  issueDate: DateTime(2026, 3, 15),
  certificateUrl: 'https://cdn.example.com/c1.pdf',
);

void main() {
  group('CertificateActions', () {
    late List<Uri> launched;
    late String? clipboard;

    Future<bool> fakeLauncher(Uri uri) async {
      launched.add(uri);
      return true;
    }

    setUp(() {
      launched = [];
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    Future<void> pump(
      WidgetTester tester,
      CertificateModel cert, {
      String? webBaseUrl,
    }) async {
      await tester.pumpWidget(
        achievementTestApp(
          CertificateActions(
            certificate: cert,
            webBaseUrl: webBaseUrl,
            launcher: fakeLauncher,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should hide download and print when pdf url is missing', (
      tester,
    ) async {
      await pump(tester, _full.copyWith(certificateUrl: null));

      expect(find.byKey(_download), findsNothing);
      expect(find.byKey(_print), findsNothing);
      expect(find.byKey(_share), findsOneWidget);
    });

    testWidgets('should hide download when pdf url is not https', (
      tester,
    ) async {
      await pump(
        tester,
        _full.copyWith(certificateUrl: 'http://cdn.example.com/c1.pdf'),
      );

      expect(find.byKey(_download), findsNothing);
      expect(find.byKey(_print), findsNothing);
    });

    testWidgets('should render nothing when certificate has no usable data', (
      tester,
    ) async {
      await pump(tester, const CertificateModel(id: 'empty'));

      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('should open pdf via launcher on download and print', (
      tester,
    ) async {
      await pump(tester, _full);

      await tester.tap(find.byKey(_download));
      await tester.tap(find.byKey(_print));
      await tester.pump();

      expect(launched, [
        Uri.parse('https://cdn.example.com/c1.pdf'),
        Uri.parse('https://cdn.example.com/c1.pdf'),
      ]);
    });

    testWidgets('should copy public verify link when web url is known', (
      tester,
    ) async {
      await pump(tester, _full, webBaseUrl: 'https://40study.example');

      await tester.tap(find.byKey(_share));
      await tester.pumpAndSettle();

      expect(
        clipboard,
        'https://40study.example/certificates/verify/CERT-2026-001',
      );
      expect(
        find.text('Đã sao chép liên kết xác thực chứng chỉ'),
        findsOneWidget,
      );
    });

    testWidgets('should copy certificate number when web url is unknown', (
      tester,
    ) async {
      await pump(tester, _full);

      await tester.tap(find.byKey(_share));
      await tester.pumpAndSettle();

      expect(clipboard, 'CERT-2026-001');
      expect(find.text('Đã sao chép mã chứng chỉ'), findsOneWidget);
    });

    testWidgets('should open LinkedIn add-to-profile with real data', (
      tester,
    ) async {
      await pump(tester, _full, webBaseUrl: 'https://40study.example');

      await tester.tap(find.byKey(_linkedIn));
      await tester.pump();

      final uri = launched.single;
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.linkedin.com');
      expect(uri.path, '/profile/add');
      expect(uri.queryParameters, {
        'startTask': 'CERTIFICATION_NAME',
        'name': 'Toán 10',
        'organizationName': '40Study',
        'issueYear': '2026',
        'issueMonth': '3',
        'certUrl': 'https://40study.example/certificates/verify/CERT-2026-001',
        'certId': 'CERT-2026-001',
      });
    });

    testWidgets('should label share action by what is copied', (tester) async {
      await pump(tester, _full);
      expect(find.text('Sao chép mã chứng chỉ'), findsOneWidget);

      await pump(tester, _full, webBaseUrl: 'https://40study.example');
      expect(find.text('Sao chép liên kết'), findsOneWidget);
    });

    testWidgets('should show error snackbar when clipboard fails', (
      tester,
    ) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              throw PlatformException(code: 'clipboard');
            }
            return null;
          });
      await pump(tester, _full);

      await tester.tap(find.byKey(_share));
      await tester.pumpAndSettle();

      expect(
        find.text('Không sao chép được, vui lòng thử lại'),
        findsOneWidget,
      );
    });

    testWidgets('should not send presigned pdf as LinkedIn certUrl', (
      tester,
    ) async {
      await pump(tester, _full);

      await tester.tap(find.byKey(_linkedIn));
      await tester.pump();

      // PDF presigned hết hạn sau 15 phút → không gắn vào hồ sơ LinkedIn
      expect(launched.single.queryParameters.containsKey('certUrl'), isFalse);
      expect(launched.single.queryParameters['certId'], 'CERT-2026-001');
    });

    testWidgets('should hide LinkedIn when course title is missing', (
      tester,
    ) async {
      await pump(tester, _full.copyWith(courseTitle: '  '));

      expect(find.byKey(_linkedIn), findsNothing);
      expect(find.byKey(_share), findsOneWidget);
    });

    testWidgets('should show error snackbar when launcher throws', (
      tester,
    ) async {
      await tester.pumpWidget(
        achievementTestApp(
          CertificateActions(
            certificate: _full,
            launcher: (_) async => throw ArgumentError('bad'),
          ),
        ),
      );
      await tester.tap(find.byKey(_download));
      await tester.pumpAndSettle();

      expect(find.text('Không mở được liên kết'), findsOneWidget);
    });

    testWidgets('should show error snackbar when launcher fails', (
      tester,
    ) async {
      await tester.pumpWidget(
        achievementTestApp(
          CertificateActions(certificate: _full, launcher: (_) async => false),
        ),
      );
      await tester.tap(find.byKey(_download));
      await tester.pumpAndSettle();

      expect(find.text('Không mở được liên kết'), findsOneWidget);
    });
  });

  group('CertificateActions fallback', () {
    testWidgets('should not open expired link without repository', (
      tester,
    ) async {
      final launched = <Uri>[];
      await tester.pumpWidget(
        achievementTestApp(
          CertificateActions(
            certificate: _full.copyWith(
              certificateUrlExpiresAt: DateTime.now().subtract(
                const Duration(minutes: 1),
              ),
            ),
            launcher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.tap(find.byKey(_download));
      await tester.pumpAndSettle();

      expect(launched, isEmpty);
      expect(
        find.text(
          'File PDF chứng chỉ đang được chuẩn bị, vui lòng thử lại sau ít phút',
        ),
        findsOneWidget,
      );
    });
  });

  group('CertificateTopBar', () {
    testWidgets('should hide share and more buttons without usable data', (
      tester,
    ) async {
      await tester.pumpWidget(
        achievementTestApp(
          CertificateTopBar(
            onBack: () {},
            certificate: const CertificateModel(id: 'empty'),
          ),
        ),
      );

      expect(find.byKey(const Key('certificate_top_share')), findsNothing);
      expect(find.byKey(const Key('certificate_top_more')), findsNothing);
    });

    testWidgets('should launch pdf from more sheet', (tester) async {
      final launched = <Uri>[];
      await tester.pumpWidget(
        achievementTestApp(
          CertificateTopBar(
            onBack: () {},
            certificate: _full,
            launcher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('certificate_top_more')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tải xuống PDF'));
      await tester.pumpAndSettle();

      expect(launched, [Uri.parse('https://cdn.example.com/c1.pdf')]);
    });
  });

  group('CertificateLinks', () {
    test('verifyUri should encode certificate number as one segment', () {
      const links = CertificateLinks(
        CertificateModel(id: 'c', certificateNumber: 'A/B 1'),
        webBaseUrl: 'https://40study.example',
      );

      expect(
        links.verifyUri.toString(),
        'https://40study.example/certificates/verify/A%2FB%201',
      );
    });

    test('verifyUri should keep base path and drop trailing slash', () {
      const links = CertificateLinks(
        CertificateModel(id: 'c', certificateNumber: 'N1'),
        webBaseUrl: 'https://x/app/',
      );

      expect(
        links.verifyUri.toString(),
        'https://x/app/certificates/verify/N1',
      );
    });

    test('verifyUri should reject non-https web base url', () {
      const links = CertificateLinks(
        CertificateModel(id: 'c', certificateNumber: 'N1'),
        webBaseUrl: 'http://40study.example',
      );

      expect(links.verifyUri, isNull);
      expect(links.shareText, 'N1');
    });
  });
}
