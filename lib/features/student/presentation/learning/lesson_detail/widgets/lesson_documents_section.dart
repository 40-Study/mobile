import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/l10n/app_localizations.dart';

/// Documents tab của bài học.
/// Backend chưa expose attachment theo bài học nên bài thật chỉ hiện empty state.
class LessonDocumentsSection extends StatelessWidget {
  const LessonDocumentsSection({super.key, this.showPreviewSamples = false});

  /// Chỉ bật cho mock lesson khi preview data enabled
  final bool showPreviewSamples;

  // Sample chỉ để demo layout, không có file thật
  static const List<_SampleDocument> _previewSamples = [
    _SampleDocument(
      format: 'PDF',
      title: 'Slide - Giới thiệu Kiến trúc & Công nghệ',
      meta: '18 trang',
      icon: Icons.picture_as_pdf_rounded,
      color: Color(0xFFEF4444),
    ),
    _SampleDocument(
      format: 'ZIP',
      title: 'starter_template_project.zip',
      meta: '12 tệp mã nguồn',
      icon: Icons.folder_zip_rounded,
      color: Color(0xFFF59E0B),
    ),
    _SampleDocument(
      format: 'WEB',
      title: 'Official Cheat Sheet & Best Practices',
      meta: 'Tài liệu ngoài',
      icon: Icons.language_rounded,
      color: Color(0xFF3D5FC4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showPreviewSamples) ...[
            _buildPreviewBanner(context),
            const SizedBox(height: 12),
            ..._previewSamples.map((doc) => _buildSampleCard(context, doc)),
          ] else
            _buildEmptyState(context),
          // Chừa chỗ cho LessonBottomBar
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.description_outlined, size: 48, color: cs.slate400),
            const SizedBox(height: 12),
            Text(
              l10n.studentLessonDocumentsEmptyTitle,
              style: tt.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.slate900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.studentLessonDocumentsEmptySubtitle,
              style: TextStyle(color: cs.slate500, fontSize: 12.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0xFFFED7AA), width: 0.8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.science_outlined,
            size: 18,
            color: Color(0xFFC2410C),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.studentLessonDocumentsPreviewBanner,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9A3412),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSampleCard(BuildContext context, _SampleDocument doc) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.5),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 48,
            decoration: BoxDecoration(
              color: doc.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(doc.icon, color: doc.color, size: 22),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.title,
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.slate900,
                    fontSize: 13.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${doc.format} • ${doc.meta}',
                  style: TextStyle(fontSize: 11, color: cs.slate500),
                ),
              ],
            ),
          ),
          AppSpacing.hGap8,
          // Disable download vì chưa có file/API thật
          IconButton(
            onPressed: null,
            icon: const Icon(Icons.download_rounded, size: 17),
            tooltip: AppLocalizations.of(
              context,
            )!.studentLessonDocumentDownloadUnavailable,
          ),
        ],
      ),
    );
  }
}

class _SampleDocument {
  const _SampleDocument({
    required this.format,
    required this.title,
    required this.meta,
    required this.icon,
    required this.color,
  });

  final String format;
  final String title;
  final String meta;
  final IconData icon;
  final Color color;
}
