import 'package:flutter/material.dart';
import 'package:study/features/account/presentation/shared_account_content.dart';
import 'package:study/features/parent/presentation/profile/widgets/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_earnings_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_professional_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_public_profile_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Tài khoản của GV: phần dùng chung + nhóm "Giảng dạy".
/// Không gọi Teacher API khi mở tab (chỉ gọi khi vào màn con).
class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({
    super.key,
    this.api,
    this.workplaceLabel,
    this.onWorkplace,
    this.onAdvanced,
  });
  final TeacherApi? api;
  final String? workplaceLabel;
  final VoidCallback? onWorkplace;
  final VoidCallback? onAdvanced;

  @override
  Widget build(BuildContext context) => SharedAccountContent(
    roleSections: (context) => [_TeachingSection(api: api)],
  );
}

class _TeachingSection extends StatelessWidget {
  const _TeachingSection({this.api});
  final TeacherApi? api;

  // Lấy TeacherApi lúc bấm để tab không cần DI/network khi render
  TeacherApi get _api => teacherRepo<TeacherApi>(api, (a) => a);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    void open(Widget Function(TeacherApi) screen) =>
        teacherPush<void>(context, screen(_api));
    // Icon đầu dòng giống các nhóm Tài khoản / Chung
    Widget icon(IconData data) => AppIconBadge(
      data,
      color: cs.primary,
      background: cs.primary.withValues(alpha: 0.12),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SettingsGroup(
        title: l10n.teacherAccountTeaching,
        children: [
          AppListRow(
            key: const Key('teacher_account_professional'),
            leading: icon(Icons.workspace_premium_outlined),
            title: l10n.teacherAccountProfessional,
            onTap: () => open((a) => TeacherProfessionalScreen(api: a)),
          ),
          AppListRow(
            key: const Key('teacher_account_public_profile'),
            leading: icon(Icons.public_rounded),
            title: l10n.teacherAccountPublicProfile,
            subtitle: l10n.teacherAccountPublicProfileSub,
            onTap: () => open((a) => TeacherPublicProfileScreen(api: a)),
          ),
          AppListRow(
            key: const Key('teacher_account_earnings'),
            leading: icon(Icons.account_balance_wallet_outlined),
            title: l10n.teacherAccountEarnings,
            showChevron: true,
            // Số dư không tải ở tab này: luôn hiện dạng che
            trailing: Text(
              teacherMaskMoney('', hidden: true),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            onTap: () => open((a) => TeacherEarningsScreen(api: a)),
          ),
          AppListRow(
            key: const Key('teacher_account_leave'),
            leading: icon(Icons.event_busy_outlined),
            title: l10n.teacherLeaveTitle,
            onTap: () => open((a) => TeacherLeaveRequestsScreen(api: a)),
          ),
          AppListRow(
            key: const Key('teacher_account_reminders'),
            leading: icon(Icons.notifications_active_outlined),
            title: l10n.teacherRemindersTitle,
            onTap: () => open((a) => TeacherRemindersScreen(api: a)),
          ),
        ],
      ),
    );
  }
}
