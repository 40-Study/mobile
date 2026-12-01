import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Seam mở URL ngoài app — test truyền fake
typedef TuitionUrlLauncher = Future<bool> Function(Uri uri);

Future<bool> launchTuitionUrl(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Link trang Học phí của con trên web (thanh toán + biên lai làm ở web).
abstract final class TuitionWebLink {
  /// `WEB_URL` từ .env nếu đã load (test không load dotenv)
  static String? envWebBaseUrl() {
    if (!dotenv.isInitialized) return null;
    return dotenv.maybeGet('WEB_URL');
  }

  /// `<WEB_URL>/parent/children/<id>?tab=tuition` — chỉ nhận https
  static Uri? childTuitionUri(String? baseUrl, String childId) {
    final raw = baseUrl?.trim();
    if (raw == null || raw.isEmpty || childId.isEmpty) return null;
    final base = Uri.tryParse(raw);
    if (base == null || base.scheme != 'https' || base.host.isEmpty) {
      return null;
    }
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((s) => s.isNotEmpty),
        'parent',
        'children',
        childId,
      ],
      queryParameters: const {'tab': 'tuition'},
    );
  }
}

/// Nút mở web; không có WEB_URL thì hiện hướng dẫn đăng nhập web.
class TuitionWebAction extends StatelessWidget {
  const TuitionWebAction({
    super.key,
    required this.uri,
    required this.label,
    required this.hint,
    required this.launcher,
    this.icon = Icons.open_in_new_rounded,
    this.outlined = false,
  });

  final Uri? uri;
  final String label;
  final String hint;
  final TuitionUrlLauncher launcher;
  final IconData icon;
  final bool outlined;

  Future<void> _open(BuildContext context, Uri target) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failedText = AppLocalizations.of(context)!.parentP4OpenWebFailed;
    var ok = false;
    try {
      ok = await launcher(target);
    } catch (_) {
      ok = false;
    }
    if (!ok) messenger?.showSnackBar(SnackBar(content: Text(failedText)));
  }

  @override
  Widget build(BuildContext context) {
    final target = uri;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    if (target == null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.language_rounded, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hint,
              style: tt.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      );
    }
    final style = ButtonStyle(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      // Font qua ButtonStyle để màu chữ vẫn theo foreground của nút
      textStyle: WidgetStatePropertyAll(
        tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        const SizedBox(width: 4),
        Icon(icon, size: 15),
      ],
    );
    return outlined
        ? OutlinedButton(
            onPressed: () => _open(context, target),
            style: style,
            child: child,
          )
        : FilledButton(
            onPressed: () => _open(context, target),
            style: style,
            child: child,
          );
  }
}
