import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/role_capability.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tile chọn role dạng list dọc: viền 2 + lip, chọn thì tô màu role.
class RoleOptionTile extends StatelessWidget {
  const RoleOptionTile({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final RoleModel role;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _lip = 4;
  static const double _iconBox = 48;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final duration = AppMotion.of(context, AppMotion.medium);

    final appRole = appRoleOf(role.name);
    final accent = appRole == null ? cs.primary : tokens.roleColor(appRole, cs);
    final container = appRole == null
        ? cs.primaryContainer
        : tokens.roleContainer(appRole, cs);

    final label = RoleUtils.roleLabel(
      context,
      roleName: role.name,
      displayName: role.displayName,
      organizationName: role.organizationName,
    );
    final description = role.description?.isNotEmpty == true
        ? role.description!
        : RoleUtils.descriptionOf(context, role.name);
    final border = isSelected ? accent : cs.outlineVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.standard,
        // Chừa chỗ cho lip để tile không đè lên tile dưới
        margin: const EdgeInsets.only(bottom: _lip),
        decoration: BoxDecoration(
          color: isSelected
              ? Color.alphaBlend(container.withValues(alpha: 0.45), cs.surface)
              : cs.surfaceContainerLowest,
          borderRadius: AppRadius.borderCard,
          border: Border.all(color: border, width: 2),
          boxShadow: [BoxShadow(color: border, offset: const Offset(0, _lip))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.borderCard,
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: _iconBox,
                        height: _iconBox,
                        decoration: BoxDecoration(
                          color: container,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Icon(
                          RoleUtils.getIcon(role.name),
                          color: accent,
                        ),
                      ),
                      AppSpacing.hGap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: tt.titleMedium?.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                            if (description.isNotEmpty) ...[
                              AppSpacing.vGap4,
                              Text(
                                description,
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppSpacing.hGap8,
                      _CheckMark(selected: isSelected, color: accent),
                    ],
                  ),
                  // Capabilities chỉ hiện ở tile đang chọn
                  AnimatedSize(
                    duration: duration,
                    curve: AppMotion.standard,
                    alignment: Alignment.topCenter,
                    child: isSelected
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: Column(
                              children: [
                                for (final cap in roleCapabilities(
                                  l10n,
                                  role.name,
                                ))
                                  _CapabilityRow(cap: cap, color: accent),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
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

/// Map role name từ server sang AppRole để lấy màu; role lạ trả null.
AppRole? appRoleOf(String roleName) {
  final name = roleName.toUpperCase();
  if (name.contains('STUDENT')) return AppRole.student;
  if (name.contains('PARENT')) return AppRole.parent;
  if (name.contains('TEACHER')) return AppRole.teacher;
  return null;
}

/// Capabilities theo role, giữ nguyên nội dung như RoleCard cũ.
List<RoleCapability> roleCapabilities(AppLocalizations l10n, String roleName) {
  final name = roleName.toUpperCase();
  if (name.contains('STUDENT')) {
    return [
      RoleCapability(Icons.menu_book_outlined, l10n.authCapStudentAnywhere),
      RoleCapability(Icons.assignment_outlined, l10n.authCapStudentTests),
      RoleCapability(Icons.insights_outlined, l10n.authCapStudentProgress),
    ];
  }
  if (name.contains('PARENT')) {
    return [
      RoleCapability(Icons.visibility_outlined, l10n.authCapParentProgress),
      RoleCapability(Icons.notifications_outlined, l10n.authCapParentReports),
      RoleCapability(Icons.chat_outlined, l10n.authCapParentTeachers),
    ];
  }
  if (name.contains('TEACHER')) {
    return [
      RoleCapability(Icons.groups_outlined, l10n.authCapTeacherClasses),
      RoleCapability(Icons.add_task_outlined, l10n.authCapTeacherLessons),
      RoleCapability(Icons.analytics_outlined, l10n.authCapTeacherResults),
    ];
  }
  if (name == RoleUtils.orgAcademicRole) {
    return [
      RoleCapability(Icons.event_note_outlined, l10n.authCapOrgClasses),
      RoleCapability(Icons.people_outline, l10n.authCapOrgStudents),
    ];
  }
  if (name == RoleUtils.orgAccountantRole) {
    return [
      RoleCapability(
        Icons.account_balance_wallet_outlined,
        l10n.authCapOrgFinance,
      ),
      RoleCapability(Icons.description_outlined, l10n.authCapOrgContracts),
      RoleCapability(Icons.bar_chart_outlined, l10n.authCapOrgReports),
    ];
  }
  // ORG_OWNER và ORG_ADMIN (cùng bộ quyền quản trị tổ chức)
  if (name == RoleUtils.orgOwnerRole || name == RoleUtils.orgAdminRole) {
    return [
      RoleCapability(Icons.domain_outlined, l10n.authCapOrgManage),
      RoleCapability(Icons.people_outline, l10n.authCapOrgStaff),
      RoleCapability(Icons.bar_chart_outlined, l10n.authCapOrgReports),
    ];
  }
  return [
    RoleCapability(Icons.dashboard_outlined, l10n.authCapDefaultWorkspace),
    RoleCapability(Icons.security_outlined, l10n.authCapDefaultAccess),
  ];
}

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.selected, required this.color});

  final bool selected;
  final Color color;

  static const double _size = 24;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? color : Colors.transparent,
        border: Border.all(color: selected ? color : cs.outline, width: 2),
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: _size * 0.66, color: cs.surface)
          : null,
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({required this.cap, required this.color});

  final RoleCapability cap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(cap.icon, size: 18, color: color),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              cap.label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
