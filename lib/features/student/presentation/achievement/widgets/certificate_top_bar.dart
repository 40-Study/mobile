import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'certificate_actions.dart';
import 'certificate_links.dart';

class CertificateTopBar extends StatelessWidget {
  const CertificateTopBar({
    super.key,
    required this.onBack,
    required this.certificate,
    this.webBaseUrl,
    this.launcher = launchCertificateUrl,
  });

  final VoidCallback onBack;
  final CertificateModel certificate;
  final String? webBaseUrl;
  final CertificateUrlLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final links = CertificateLinks(certificate, webBaseUrl: webBaseUrl);
    final pdf = certificatePdfAction(context, links, launcher);
    final hasMore = pdf != null || links.canShare;

    final l10n = AppLocalizations.of(context)!;
    // Thanh trơn kiểu AppBar: ← · tên · tối đa 2 action
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kToolbarHeight),
      child: Row(
        children: [
          AppSpacing.hGap4,
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              l10n.certificate,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (links.canShare)
            IconButton(
              key: const Key('certificate_top_share'),
              tooltip: links.copyLabel(l10n),
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => links.copyShareText(context),
            ),
          if (hasMore)
            IconButton(
              key: const Key('certificate_top_more'),
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => _showMoreOptions(context, links, pdf),
            ),
          AppSpacing.hGap4,
        ],
      ),
    );
  }

  void _showMoreOptions(
    BuildContext context,
    CertificateLinks links,
    CertificatePdfAction? pdf,
  ) {
    final onPdf = pdf?.onTap;
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            AppSpacing.vGap24,
            // QR / báo lỗi chưa có backend nên không hiện
            if (pdf != null)
              CertificateMoreOption(
                icon: Icons.download_rounded,
                label: AppLocalizations.of(sheetContext)!.downloadPdf,
                onTap: () {
                  Navigator.pop(sheetContext);
                  onPdf?.call();
                },
              ),
            if (links.canShare)
              CertificateMoreOption(
                icon: Icons.link_rounded,
                label: links.copyLabel(AppLocalizations.of(sheetContext)!),
                onTap: () {
                  Navigator.pop(sheetContext);
                  links.copyShareText(context);
                },
              ),
            AppSpacing.vGap16,
          ],
        ),
      ),
    );
  }
}

class CertificateIconButton extends StatelessWidget {
  const CertificateIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Icon(icon, size: 20, color: cs.onSurface),
      ),
    );
  }
}

class CertificateMoreOption extends StatelessWidget {
  const CertificateMoreOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: cs.onSurface),
      title: Text(label, style: tt.bodyLarge),
      onTap: onTap,
    );
  }
}
