import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/presentation/analytics/child_analytics_screen.dart';
import 'package:study/features/parent/presentation/analytics/widgets/report_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mở màn Phân tích của con; điều phối gắn vào child detail.
Future<void> openChildAnalytics(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) => diContainer<ChildFocusCubit>(param1: childId)..load(),
      child: ChildAnalyticsScreen(childName: childName),
    ),
  ),
);

/// Ô lối vào dạng thẻ (icon + tiêu đề + mô tả) cho màn chi tiết con.
class ParentReportEntryTile extends StatelessWidget {
  const ParentReportEntryTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  /// Lối vào Phân tích học tập.
  factory ParentReportEntryTile.analytics(
    BuildContext context, {
    required String childId,
    String? childName,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ParentReportEntryTile(
      icon: Icons.insights_rounded,
      title: l10n.parentP3AnalyticsTitle,
      subtitle: l10n.parentP3AnalyticsEntrySubtitle,
      onTap: () => openChildAnalytics(context, childId, childName: childName),
    );
  }

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Material(
      color: parentReportCardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderLg,
        side: BorderSide(color: cs.slate200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.borderMd,
                ),
                child: Icon(icon, color: cs.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.titleMedium?.copyWith(
                        color: cs.slate900,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: tt.bodySmall?.copyWith(color: cs.slate500),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.slate400),
            ],
          ),
        ),
      ),
    );
  }
}
