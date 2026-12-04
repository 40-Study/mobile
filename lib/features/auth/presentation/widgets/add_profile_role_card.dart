import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/theme/theme.dart';

class AddProfileRoleCard extends StatelessWidget {
  const AddProfileRoleCard({
    super.key,
    required this.role,
    required this.onTap,
  });

  final RoleModel role;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: Container(
          padding: AppSpacing.paddingLg,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: cs.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cs.primaryContainer,
                      cs.primaryContainer.withValues(alpha: 0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  RoleUtils.getIcon(role.name),
                  color: cs.primary,
                  size: 28,
                ),
              ),
              AppSpacing.hGap16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      RoleUtils.labelOf(context, role.name),
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    AppSpacing.vGap4,
                    Text(
                      _getRoleDescription(context, role.name),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleDescription(BuildContext context, String roleName) {
    switch (roleName.toUpperCase()) {
      case RoleUtils.orgAdminRole:
      case RoleUtils.orgAcademicRole:
      case RoleUtils.orgAccountantRole:
        return RoleUtils.descriptionOf(context, roleName);
      case 'STUDENT':
        return 'Hoc vien - Tham gia khoa hoc va lam bai tap';
      case 'TEACHER':
        return 'Giang vien - Tao va quan ly khoa hoc';
      case 'PARENT':
        return 'Phu huynh - Theo doi tien do hoc tap';
      case 'ORG_OWNER':
        return 'Chu to chuc - Quan ly to chuc giao duc';
      default:
        return 'Vai tro he thong';
    }
  }
}
