import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Top bar và Header cho màn hình Family Insights Inbox
class InsightsInboxAppBar extends StatelessWidget {
  const InsightsInboxAppBar({
    super.key,
    required this.onBack,
    this.onFilterTap,
  });

  // Insight là thống kê theo kỳ, không có trạng thái đã đọc => không có badge
  final VoidCallback onBack;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Nút quay lại
          InkWell(
            onTap: onBack,
            borderRadius: AppRadius.borderFull,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cs.slate100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: cs.slate800,
                size: 20,
              ),
            ),
          ),
          AppSpacing.hGap12,

          // Tiêu đề & phụ đề
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Family Insights',
                  style: tt.titleLarge?.copyWith(
                    color: cs.slate900,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context)!.parentP1InsightsInboxSubtitle,
                  style: tt.bodySmall?.copyWith(
                    color: cs.slate500,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          if (onFilterTap != null)
            IconButton(
              onPressed: onFilterTap,
              icon: Icon(Icons.tune_rounded, color: cs.slate700, size: 22),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
