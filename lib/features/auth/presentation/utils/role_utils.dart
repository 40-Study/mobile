import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Centralized role utilities for display purposes.
class RoleUtils {
  const RoleUtils._();

  /// Label theo l10n; role lạ giữ nguyên tên từ server.
  static String labelOf(BuildContext context, String roleName) {
    final l10n = AppLocalizations.of(context)!;
    final name = roleName.toUpperCase();
    if (name == teacherApplicantRole) return l10n.authTeacherApplicantLabel;
    if (name.contains('STUDENT')) return l10n.roleStudent;
    if (name.contains('TEACHER')) return l10n.roleTeacher;
    if (name.contains('PARENT')) return l10n.roleParent;
    switch (name) {
      case orgAdminRole:
        return l10n.authRoleOrgAdmin;
      case orgAcademicRole:
        return l10n.authRoleOrgAcademic;
      case orgAccountantRole:
        return l10n.authRoleOrgAccountant;
    }
    if (name.contains('OWNER')) return l10n.authRoleOrgOwner;
    // Vai tổ chức khác (tự đặt) không mặc định là chủ tổ chức
    if (name.contains('ORG')) return l10n.roleOrganization;
    if (name.contains('ADMIN')) return l10n.authRoleAdmin;
    return roleName;
  }

  /// Nhãn profile: BE hay trả display_name = mã thô ("ORG_TEACHER - Org") →
  /// dịch role + tên tổ chức; display_name do người đặt thì giữ nguyên.
  static String roleLabel(
    BuildContext context, {
    required String roleName,
    String? displayName,
    String? organizationName,
  }) {
    final display = displayName?.trim() ?? '';
    final code = roleName.trim().toUpperCase();
    final isRaw = display.isEmpty || display.toUpperCase().startsWith(code);
    if (!isRaw) return display;
    final label = labelOf(context, roleName);
    var org = organizationName?.trim() ?? '';
    // Thiếu organization_name thì lấy phần sau "CODE - "
    if (org.isEmpty && display.length > code.length) {
      org = display
          .substring(code.length)
          .replaceFirst(RegExp(r'^\s*[-·:]\s*'), '')
          .trim();
    }
    return org.isEmpty ? label : '$label · $org';
  }

  /// Description theo l10n; role lạ trả chuỗi rỗng.
  static String descriptionOf(BuildContext context, String roleName) {
    final l10n = AppLocalizations.of(context)!;
    final name = roleName.toUpperCase();
    if (name == teacherApplicantRole) {
      return l10n.authTeacherApplicantDescription;
    }
    if (name.contains('STUDENT')) return l10n.authRoleStudentDescription;
    if (name.contains('TEACHER')) return l10n.authRoleTeacherDescription;
    if (name.contains('PARENT')) return l10n.authRoleParentDescription;
    switch (name) {
      case orgAdminRole:
        return l10n.authRoleOrgAdminDescription;
      case orgAcademicRole:
        return l10n.authRoleOrgAcademicDescription;
      case orgAccountantRole:
        return l10n.authRoleOrgAccountantDescription;
    }
    if (name.contains('OWNER')) return l10n.authRoleOrgOwnerDescription;
    if (name.contains('ORG')) return '';
    if (name.contains('ADMIN')) return l10n.authRoleAdminDescription;
    return '';
  }

  /// Returns icon for role.
  static IconData getIcon(String roleName) {
    final name = roleName.toUpperCase();
    if (name.contains('STUDENT')) return Icons.school_outlined;
    if (name.contains('TEACHER')) return Icons.assignment_ind_outlined;
    if (name.contains('PARENT')) return Icons.supervisor_account_outlined;
    switch (name) {
      case orgAdminRole:
        return Icons.manage_accounts_outlined;
      case orgAcademicRole:
        return Icons.event_note_outlined;
      case orgAccountantRole:
        return Icons.account_balance_wallet_outlined;
    }
    if (name.contains('OWNER') || name.contains('ORG')) {
      return Icons.domain_outlined;
    }
    if (name.contains('ADMIN')) return Icons.admin_panel_settings_outlined;
    return Icons.person_outline;
  }

  static const teacherApplicantRole = 'TEACHER_APPLICANT';

  // Vai làm việc mặc định của tổ chức (backend default_org_roles.go)
  static const orgAdminRole = 'ORG_ADMIN';
  static const orgAcademicRole = 'ORG_ACADEMIC';
  static const orgAccountantRole = 'ORG_ACCOUNTANT';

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
