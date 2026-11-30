import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import '../all_certificates_screen.dart';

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
    final shareUrl = certificate.certificateUrl;
    final isValid = certificate.isValid;
    final hasMetaLine = issueDateStr != null || certId != null;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainer : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? cs.outlineVariant.withValues(alpha: 0.3)
                : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header: Tag & Verified Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? cs.primary.withValues(alpha: 0.15)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: isDark
                                ? Border.all(
                                    color: cs.primary.withValues(alpha: 0.3),
                                    width: 0.8,
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.school_rounded,
                                size: 12,
                                color: isDark
                                    ? cs.primary
                                    : const Color(0xFF3D5FC4),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.studentCertificateCardTag,
                                  style: TextStyle(
                                    color: isDark
                                        ? cs.primary
                                        : const Color(0xFF3D5FC4),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isValid
                                ? const Color(0xFFFEF3C7)
                                : cs.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                              color: isValid
                                  ? const Color(0xFFFDE68A)
                                  : cs.error.withValues(alpha: 0.4),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isValid
                                    ? Icons.verified_rounded
                                    : Icons.error_outline_rounded,
                                size: 13,
                                color: isValid
                                    ? const Color(0xFFD97706)
                                    : cs.onErrorContainer,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  isValid
                                      ? l10n.studentCertificateValidBadge
                                      : l10n.studentCertificateInvalidBadge,
                                  style: TextStyle(
                                    color: isValid
                                        ? const Color(0xFFB45309)
                                        : cs.onErrorContainer,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Course Title
                  Text(
                    certificate.courseTitle ??
                        l10n.studentCertificateCourseFallback,
                    style: tt.titleSmall?.copyWith(
                      color: cs.slate900,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Credentials Info Box (Seamless & Clean)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? cs.surfaceContainerLow
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (instructor != null)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline_rounded,
                                      size: 14,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        l10n.studentCertificateInstructor(
                                          instructor,
                                        ),
                                        style: TextStyle(
                                          color: cs.slate700,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              if (instructor != null && hasMetaLine)
                                const SizedBox(height: 4),
                              if (hasMetaLine)
                                Row(
                                  children: [
                                    if (issueDateStr != null) ...[
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 12,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        issueDateStr,
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                    if (issueDateStr != null && certId != null)
                                      const Text(
                                        ' • ',
                                        style: TextStyle(
                                          color: Color(0xFFCBD5E1),
                                        ),
                                      ),
                                    if (certId != null)
                                      Flexible(
                                        child: Text(
                                          certId,
                                          style: const TextStyle(
                                            color: Color(0xFF94A3B8),
                                            fontSize: 10.5,
                                            fontFamily: 'monospace',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? cs.surfaceContainerHigh
                                : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? cs.outlineVariant.withValues(alpha: 0.3)
                                  : const Color(0xFFE2E8F0),
                              width: 0.8,
                            ),
                          ),
                          child: Icon(
                            Icons.qr_code_2_rounded,
                            size: 22,
                            color: isDark
                                ? cs.primary
                                : const Color(0xFF3D5FC4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Bottom Action Buttons
                  Row(
                    children: [
                      // Share: chỉ hiện khi có certificate_url thật; copy link.
                      if (shareUrl != null)
                        Material(
                          color: isDark
                              ? cs.surfaceContainerHigh
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: InkWell(
                            onTap: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final copiedText = l10n.linkCopiedToShare;
                              await Clipboard.setData(
                                ClipboardData(text: shareUrl),
                              );
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(copiedText),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? cs.outlineVariant.withValues(alpha: 0.3)
                                      : const Color(0xFFE2E8F0),
                                  width: 0.8,
                                ),
                              ),
                              child: Icon(
                                Icons.share_outlined,
                                size: 15,
                                color: cs.slate500,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),

                      // Details Tonal Pill
                      Material(
                        color: isDark
                            ? cs.primary.withValues(alpha: 0.15)
                            : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: InkWell(
                          onTap: onTap,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                              border: Border.all(
                                color: isDark
                                    ? cs.primary.withValues(alpha: 0.3)
                                    : const Color(0xFFBFDBFE),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 14,
                                  color: isDark
                                      ? cs.primary
                                      : const Color(0xFF3D5FC4),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  l10n.details,
                                  style: TextStyle(
                                    color: isDark
                                        ? cs.primary
                                        : const Color(0xFF3D5FC4),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
