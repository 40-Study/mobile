import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'tone_chip.dart';

/// Hero Banner cho màn hình Tất cả Chứng chỉ (AllCertificatesScreen)
/// Thiết kế phẳng sáng (Flat Light Surface), không sử dụng gradient,
/// mang phong cách công nghệ học thuật và chứng nhận năng lực số.
class CertificatesHeroBanner extends StatelessWidget {
  const CertificatesHeroBanner({super.key, required this.issuedCount});

  /// Số chứng chỉ đã cấp (API chỉ trả chứng chỉ đã cấp).
  final int issuedCount;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    // Đầu màn gọn: tiêu đề + số đã cấp + ghi chú xác thực
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studentCertificateHeroOverline,
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          AppSpacing.vGap4,
          Text(
            l10n.studentCertificateHeroTitle,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          AppSpacing.vGap12,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.studentCertificateIssuedCount(issuedCount),
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              ToneChip(label: l10n.verified, tone: AchTone.success),
            ],
          ),
          AppSpacing.vGap8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_rounded,
                size: AppIconSize.sm,
                color: context.tokens.success,
              ),
              AppSpacing.hGap8,
              Expanded(
                child: Text(
                  l10n.studentCertificateHeroVerifyNote,
                  style: muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
