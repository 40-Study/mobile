import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/role_capability.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Role card - soft, refined design
class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final RoleModel role;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    final label = role.displayName ?? RoleUtils.labelOf(context, role.name);
    final description = role.description?.isNotEmpty == true
        ? role.description!
        : RoleUtils.descriptionOf(context, role.name);
    final icon = RoleUtils.getIcon(role.name);
    final capabilities = _getCapabilities(l10n, role.name);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: AppRadius.borderXl,
          border: Border.all(
            color: isSelected
                ? cs.brandBlue.withValues(alpha: 0.5)
                : cs.slate200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? cs.brandBlue.withValues(alpha: 0.12)
                  : cs.slate900.withValues(alpha: 0.06),
              blurRadius: isSelected ? 24 : 12,
              offset: Offset(0, isSelected ? 8 : 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              // Selected badge
              AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: cs.blue50,
                    borderRadius: AppRadius.borderFull,
                    border: Border.all(
                      color: cs.brandBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    l10n.authRoleCardSelected,
                    style: tt.labelSmall?.copyWith(
                      color: cs.brandBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              AppSpacing.vGap16,

              // Icon with soft background
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: cs.blue50,
                  borderRadius: AppRadius.borderLg,
                ),
                child: Icon(icon, size: 36, color: cs.brandBlue),
              ),

              AppSpacing.vGap16,

              // Role name
              Text(
                label,
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                  letterSpacing: -0.2,
                ),
                textAlign: TextAlign.center,
              ),

              AppSpacing.vGap8,

              // Description
              Text(
                description,
                style: tt.bodyMedium?.copyWith(color: cs.slate500, height: 1.5),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              AppSpacing.vGap24,

              // Capabilities
              Expanded(
                child: Column(
                  children: capabilities.map((cap) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: cs.blue50,
                              borderRadius: AppRadius.borderSm,
                            ),
                            child: Icon(
                              cap.icon,
                              size: 18,
                              color: cs.brandBlue,
                            ),
                          ),
                          AppSpacing.hGap12,
                          Expanded(
                            child: Text(
                              cap.label,
                              style: tt.bodyMedium?.copyWith(
                                color: cs.slate700,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Radio indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? cs.brandBlue : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? cs.brandBlue : cs.slate300,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<RoleCapability> _getCapabilities(
    AppLocalizations l10n,
    String roleName,
  ) {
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

    if (name.contains('OWNER') || name.contains('ORG')) {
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
}
