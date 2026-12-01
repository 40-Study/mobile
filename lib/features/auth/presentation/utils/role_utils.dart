import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Centralized role utilities for display purposes.
class RoleUtils {
  const RoleUtils._();

  /// Label theo l10n; role chưa có key thì fallback [getLabel].
  static String labelOf(BuildContext context, String roleName) {
    if (roleName.toUpperCase() == teacherApplicantRole) {
      return AppLocalizations.of(context)!.authTeacherApplicantLabel;
    }
    return getLabel(roleName);
  }

  /// Description theo l10n; role chưa có key thì fallback [getDescription].
  static String descriptionOf(BuildContext context, String roleName) {
    if (roleName.toUpperCase() == teacherApplicantRole) {
      return AppLocalizations.of(context)!.authTeacherApplicantDescription;
    }
    return getDescription(roleName);
  }

  /// Returns label for role name (TEACHER_APPLICANT cần [labelOf]).
  static String getLabel(String roleName) {
    final name = roleName.toUpperCase();
    if (name.contains('STUDENT')) return 'Học sinh';
    if (name.contains('TEACHER')) return 'Giáo viên';
    if (name.contains('PARENT')) return 'Phụ huynh';
    if (name.contains('OWNER') || name.contains('ORG')) return 'Chủ tổ chức';
    if (name.contains('ADMIN')) return 'Quản trị viên';
    return roleName;
  }

  /// Returns description for role (TEACHER_APPLICANT cần [descriptionOf]).
  static String getDescription(String roleName) {
    final name = roleName.toUpperCase();
    if (name.contains('STUDENT'))
      return 'Học tập, luyện đề và theo dõi tiến độ';
    if (name.contains('TEACHER')) return 'Tạo khóa học, quản lý học sinh';
    if (name.contains('PARENT')) return 'Theo dõi kết quả học tập của con em';
    if (name.contains('OWNER') || name.contains('ORG')) {
      return 'Quản lý tổ chức giáo dục của bạn';
    }
    if (name.contains('ADMIN')) return 'Quản trị hệ thống';
    return '';
  }

  /// Returns icon for role.
  static IconData getIcon(String roleName) {
    final name = roleName.toUpperCase();
    if (name.contains('STUDENT')) return Icons.school_outlined;
    if (name.contains('TEACHER')) return Icons.assignment_ind_outlined;
    if (name.contains('PARENT')) return Icons.supervisor_account_outlined;
    if (name.contains('OWNER') || name.contains('ORG')) {
      return Icons.domain_outlined;
    }
    if (name.contains('ADMIN')) return Icons.admin_panel_settings_outlined;
    return Icons.person_outline;
  }

  static const teacherApplicantRole = 'TEACHER_APPLICANT';

  // Allowlist tự cấp, khớp selfServiceSystemRoles ở backend
  static const selfServiceRoles = ['STUDENT', 'PARENT', teacherApplicantRole];

  /// Role user được tự chọn khi chưa có vai trò (exact match, không contains).
  static bool isSelfServiceRole(String roleName) =>
      selfServiceRoles.contains(roleName.toUpperCase());

  /// Checks if role name matches any of the allowed patterns.
  static bool isAllowedRole(String roleName) {
    final name = roleName.toUpperCase();
    return name.contains('STUDENT') ||
        name.contains('TEACHER') ||
        name.contains('PARENT') ||
        name.contains('OWNER') ||
        name.contains('ORG');
  }

  /// Sort order for roles (for consistent display).
  static int getSortOrder(String roleName) {
    final name = roleName.toUpperCase();
    if (name.contains('STUDENT')) return 0;
    if (name.contains('TEACHER')) return 1;
    if (name.contains('PARENT')) return 2;
    if (name.contains('OWNER') || name.contains('ORG')) return 3;
    return 99;
  }
}
