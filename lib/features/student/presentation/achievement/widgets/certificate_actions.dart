import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'certificate_links.dart';

class CertificateActions extends StatelessWidget {
  const CertificateActions({
    super.key,
    required this.certificate,
    this.webBaseUrl,
    this.launcher = launchCertificateUrl,
  });

  final CertificateModel certificate;
  final String? webBaseUrl;
  final CertificateUrlLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final links = CertificateLinks(certificate, webBaseUrl: webBaseUrl);
    final pdf = links.pdfUri;
    final linkedIn = links.linkedInUri(organizationName: l10n.appTitle);

    // Chỉ render action có dữ liệu thật — thiếu URL thì ẩn nút
    final items = <Widget>[
      if (pdf != null)
        _ActionItem(
          key: const Key('certificate_action_download'),
          icon: Icons.download_rounded,
          label: l10n.download,
          onTap: () => CertificateLinks.open(context, pdf, launcher),
        ),
      if (links.canShare)
        _ActionItem(
          key: const Key('certificate_action_share'),
          icon: Icons.copy_rounded,
          label: links.copyLabel(l10n),
          onTap: () => links.copyShareText(context),
        ),
      if (linkedIn != null)
        _ActionItem(
          key: const Key('certificate_action_linkedin'),
          icon: Icons.link_rounded,
          label: l10n.addToLinkedIn,
          onTap: () => CertificateLinks.open(context, linkedIn, launcher),
        ),
      if (pdf != null)
        _ActionItem(
          key: const Key('certificate_action_print'),
          icon: Icons.print_rounded,
          label: l10n.printCertificate,
          onTap: () => CertificateLinks.open(context, pdf, launcher),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const _VerticalDivider(),
            Expanded(child: items[i]),
          ],
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: cs.onSurface),
            AppSpacing.vGap8,
            Text(
              label,
              style: tt.labelSmall?.copyWith(color: cs.onSurface),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 1,
      height: 48,
      color: cs.outlineVariant.withValues(alpha: 0.5),
    );
  }
}
