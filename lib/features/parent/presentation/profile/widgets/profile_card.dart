import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Khối hồ sơ (phụ huynh/giáo viên): avatar, tên, email, vai trò + nút sửa.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.user,
    this.activeProfile,
    this.onEditProfile,
  });

  final UserModel user;
  final ProfileModel? activeProfile;

  /// Null = ẩn nút sửa (đã có dòng "Hồ sơ" trong nhóm Tài khoản)
  final VoidCallback? onEditProfile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final fullName = user.fullName?.trim() ?? '';
    final name = fullName.isNotEmpty ? fullName : (user.username ?? user.email);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CachedAvatar(
                  url: user.avatarUrl,
                  radius: 28,
                  backgroundColor: cs.primaryContainer,
                  name: name,
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      if (activeProfile != null) ...[
                        AppSpacing.vGap4,
                        _RolePill(profileRoleLabel(l10n, activeProfile!)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (onEditProfile != null) ...[
              AppSpacing.vGap12,
              AppButton(
                label: l10n.editProfile,
                icon: Icons.edit_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: onEditProfile,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Nhãn vai trò: display_name của BE, rỗng thì dịch role_name.
String profileRoleLabel(AppLocalizations l10n, ProfileModel profile) {
  final display = profile.displayName?.trim() ?? '';
  if (display.isNotEmpty &&
      display.toUpperCase() != profile.roleName.toUpperCase()) {
    return display;
  }
  return switch (profile.roleName.toUpperCase()) {
    'STUDENT' => l10n.roleStudent,
    'TEACHER' => l10n.roleTeacher,
    'PARENT' => l10n.roleParent,
    'ORG_OWNER' || 'ORGANIZATION' => l10n.roleOrganization,
    'ORG_ADMIN' => l10n.authRoleOrgAdmin,
    'ORG_ACADEMIC' => l10n.authRoleOrgAcademic,
    'ORG_ACCOUNTANT' => l10n.authRoleOrgAccountant,
    _ => profile.roleName,
  };
}

class _RolePill extends StatelessWidget {
  const _RolePill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: AppRadius.borderFull,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: cs.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
