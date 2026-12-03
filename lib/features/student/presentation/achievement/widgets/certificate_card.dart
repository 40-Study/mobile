import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import '../all_certificates_screen.dart';
import 'certificate_links.dart';
import 'tone_chip.dart';

/// Card chứng chỉ đã cấp. Chỉ hiển thị field thật của CertificateModel;
/// thiếu giảng viên / ngày cấp / mã số thì ẩn dòng tương ứng.
class CertificateListCard extends StatelessWidget {
  const CertificateListCard({
    super.key,
    required this.certificate,
    required this.onTap,
  });

  final CertificateData certificate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final certId = certificate.certificateNumber;
    final instructor = certificate.instructorName;
    final issueDate = certificate.issueDate;
    final issueDateStr = issueDate == null
        ? null
        : DateFormat.yMMMd(locale).format(issueDate.toLocal());
    // Share link verify/mã chứng chỉ, không share PDF presigned (hết hạn 15 phút)
    final links = CertificateLinks(
      certificate.source,
      webBaseUrl: CertificateLinks.envWebBaseUrl(),
    );
    final isValid = certificate.isValid;
    final hasMetaLine = issueDateStr != null || certId != null;

    // Dòng phẳng kẻ mảnh thay thẻ lớn
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToneIcon(
                Icons.workspace_premium_rounded,
                tone: isValid ? AchTone.warning : AchTone.neutral,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certificate.courseTitle ??
                          l10n.studentCertificateCourseFallback,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (instructor != null)
                      Text(
                        l10n.studentCertificateInstructor(instructor),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (hasMetaLine)
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          if (issueDateStr != null)
                            Text(
                              issueDateStr,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          if (certId != null)
                            Text(
                              certId,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontFamily: 'monospace',
                              ),
                            ),
                        ],
                      ),
                    AppSpacing.vGap4,
                    ToneChip(
                      label: isValid
                          ? l10n.studentCertificateValidBadge
                          : l10n.studentCertificateInvalidBadge,
                      tone: isValid ? AchTone.success : AchTone.error,
                    ),
                  ],
                ),
              ),
              // Share: chỉ hiện khi có link verify / mã chứng chỉ thật
              if (links.canShare)
                IconButton(
                  tooltip: links.copyLabel(l10n),
                  onPressed: () => links.copyShareText(context),
                  icon: Icon(
                    Icons.share_outlined,
                    size: AppIconSize.md,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
