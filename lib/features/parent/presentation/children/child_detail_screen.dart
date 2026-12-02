import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/children/widgets/widgets.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

class ChildDetailScreen extends StatelessWidget {
  const ChildDetailScreen({super.key, required this.child});

  final UserModel child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(child.fullName ?? l10n.parentDetails),
        actions: [
          TextButton.icon(
            onPressed: () => _navigateToEdit(context),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.parentEditInfo),
          ),
          AppSpacing.hGap8,
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Avatar + Name card
          _ProfileCard(child: child),
          AppSpacing.vGap24,
          // Info section
          InfoSection(
            title: l10n.parentChildBasicInfo,
            items: [
              InfoItem(
                icon: Icons.person_outline,
                label: l10n.fullNameLabel,
                value: child.fullName ?? l10n.notUpdated,
              ),
              InfoItem(
                icon: Icons.email_outlined,
                label: l10n.emailLabel,
                value: child.email.isNotEmpty ? child.email : l10n.notUpdated,
              ),
              InfoItem(
                icon: Icons.phone_outlined,
                label: l10n.phoneLabel,
                value: child.phone ?? l10n.notUpdated,
              ),
              InfoItem(
                icon: Icons.cake_outlined,
                label: l10n.dateOfBirthLabel,
                value: child.dateOfBirth ?? l10n.notUpdated,
              ),
            ],
          ),
          AppSpacing.vGap24,
          ChildDetailEntriesSection(
            title: AppLocalizations.of(context)!.parentP2SectionTitle,
            entries: childDetailEntries(context, child),
          ),
        ],
      ),
    );
  }

  void _navigateToEdit(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.parentEditComingSoon)));
  }
}

/// Mục điều hướng trong chi tiết con (Điểm danh, Xin phép vắng, ...).
class ChildDetailEntry {
  const ChildDetailEntry({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}

/// Danh sách mục điều hướng của con; thêm mục mới vào đây.
List<ChildDetailEntry> childDetailEntries(
  BuildContext context,
  UserModel child,
) {
  final l10n = AppLocalizations.of(context)!;
  return [
    ChildDetailEntry(
      icon: Icons.fact_check_outlined,
      title: l10n.parentP2AttendanceTitle,
      subtitle: l10n.parentP2AttendanceEntrySubtitle,
      onTap: () =>
          openChildAttendance(context, child.id, childName: child.fullName),
    ),
    ChildDetailEntry(
      icon: Icons.event_busy_outlined,
      title: l10n.parentP2AbsenceTitle,
      subtitle: l10n.parentP2AbsenceEntrySubtitle,
      onTap: () =>
          openChildAbsence(context, child.id, childName: child.fullName),
    ),
    ChildDetailEntry(
      icon: Icons.insights_outlined,
      title: l10n.parentP3AnalyticsTitle,
      subtitle: l10n.parentP3AnalyticsEntrySubtitle,
      onTap: () => openParentInsights(
        context,
        initialTab: ParentInsightsTab.time,
        childId: child.id,
        childName: child.fullName,
      ),
    ),
    ChildDetailEntry(
      icon: Icons.summarize_outlined,
      title: l10n.parentP3AiReportTitle,
      subtitle: l10n.parentP3AiReportEntrySubtitle,
      onTap: () => openParentInsights(
        context,
        childId: child.id,
        childName: child.fullName,
      ),
    ),
    ChildDetailEntry(
      icon: Icons.chat_bubble_outline,
      title: l10n.parentP5MessageTeacher,
      subtitle: l10n.parentP2MessageTeacherSubtitle,
      onTap: () => openParentTeacherContacts(context),
    ),
  ];
}

class ChildDetailEntriesSection extends StatelessWidget {
  const ChildDetailEntriesSection({
    super.key,
    required this.title,
    required this.entries,
  });

  final String title;
  final List<ChildDetailEntry> entries;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title,
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Material(
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.borderLg,
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                ListTile(
                  leading: Icon(entries[i].icon, color: cs.primary),
                  title: Text(
                    entries[i].title,
                    style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  subtitle: entries[i].subtitle == null
                      ? null
                      : Text(
                          entries[i].subtitle!,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: entries[i].onTap,
                ),
                if (i < entries.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: cs.outlineVariant.withValues(alpha: 0.5),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.child});

  final UserModel child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadius.borderXl,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.2),
                width: 3,
              ),
            ),
            child: CachedAvatar(
              url: child.avatarUrl,
              radius: 45,
              backgroundColor: cs.primaryContainer,
              name: child.fullName ?? 'Con',
            ),
          ),
          AppSpacing.vGap16,
          Text(
            child.fullName ?? l10n.parentChildNoName,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (child.email.isNotEmpty) ...[
            AppSpacing.vGap4,
            Text(
              child.email,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
