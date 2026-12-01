import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Seam mở URL ngoài app — test truyền fake để không gọi plugin thật.
typedef CertificateUrlLauncher = Future<bool> Function(Uri uri);

Future<bool> launchCertificateUrl(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Build các link public của chứng chỉ (PDF, trang verify web, LinkedIn).
class CertificateLinks {
  const CertificateLinks(this.certificate, {this.webBaseUrl});

  final CertificateModel certificate;

  /// Base URL web public (env `WEB_URL`); null → không build được link verify.
  final String? webBaseUrl;

  /// Đọc `WEB_URL` từ .env nếu đã load (test không load dotenv).
  static String? envWebBaseUrl() {
    if (!dotenv.isInitialized) return null;
    return dotenv.maybeGet('WEB_URL');
  }

  static Uri? _https(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  String? get _number {
    final n = certificate.certificateNumber?.trim();
    return n == null || n.isEmpty ? null : n;
  }

  /// File PDF chứng chỉ — chỉ nhận https.
  Uri? get pdfUri => _https(certificate.certificateUrl);

  /// Trang verify public của web: /certificates/verify/{number}.
  Uri? get verifyUri {
    final base = _https(webBaseUrl);
    final number = _number;
    if (base == null || number == null) return null;
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((s) => s.isNotEmpty),
        'certificates',
        'verify',
        number,
      ],
    );
  }

  /// Nội dung để share: link verify, fallback về mã chứng chỉ.
  String? get shareText => verifyUri?.toString() ?? _number;

  bool get canShare => shareText != null;

  /// Nhãn khớp nội dung sẽ copy: link verify hay chỉ mã chứng chỉ.
  String copyLabel(AppLocalizations l10n) =>
      verifyUri != null ? l10n.copyLink : l10n.studentW2CopyCertificateCode;

  /// LinkedIn "Add to profile" với dữ liệu thật của chứng chỉ.
  Uri? linkedInUri({required String organizationName}) {
    final name = certificate.courseTitle?.trim();
    if (name == null || name.isEmpty) return null;
    final issued = certificate.issueDate;
    // Không dùng PDF presigned (hết hạn sau 15 phút)
    final certUrl = verifyUri;
    final number = _number;
    return Uri.https('www.linkedin.com', '/profile/add', {
      'startTask': 'CERTIFICATION_NAME',
      'name': name,
      'organizationName': organizationName,
      if (issued != null) 'issueYear': '${issued.year}',
      if (issued != null) 'issueMonth': '${issued.month}',
      if (certUrl != null) 'certUrl': certUrl.toString(),
      'certId': ?number,
    });
  }

  /// Copy link verify (hoặc mã) vào clipboard rồi báo SnackBar.
  Future<void> copyShareText(BuildContext context) async {
    final text = shareText;
    if (text == null) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      message = verifyUri != null
          ? l10n.studentW2CertificateLinkCopied
          : l10n.studentW2CertificateCodeCopied;
    } catch (_) {
      // Clipboard platform lỗi → báo user thay vì im lặng
      message = l10n.studentW2CopyFailed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Mở URL ngoài app; lỗi thì báo SnackBar thay vì im lặng.
  static Future<void> open(
    BuildContext context,
    Uri uri,
    CertificateUrlLauncher launcher,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launcher(uri);
    } catch (_) {
      // Mọi lỗi launch (platform/argument) đều quy về "không mở được"
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.studentW2CertificateOpenFailed)),
      );
    }
  }
}
