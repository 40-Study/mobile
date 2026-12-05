import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/family_link/family_link_cubit.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Người dùng chọn "Huỷ liên kết" trong sheet quyền.
enum ParentPermissionsSheetResult { unlink }

/// Tóm tắt quyền cho dòng phụ: "xem tiến độ, điểm, điểm danh".
String parentPermSummary(AppLocalizations l10n, LinkedParentModel p) {
  final items = [
    if (p.canViewProgress) l10n.parentPermItemProgress,
    if (p.canViewGrades) l10n.parentPermItemGrades,
    if (p.canViewAttendance) l10n.parentPermItemAttendance,
  ];
  return items.isEmpty
      ? l10n.parentPermSummaryNone
      : l10n.parentPermSummary(items.join(', '));
}

/// Sheet 3 công tắc quyền xem (wireframe g1-perm). Học viên dưới 18 tuổi
/// (`managedByParent`): công tắc đang bật bị khoá, chỉ bật thêm được và không
/// có nút huỷ liên kết.
Future<ParentPermissionsSheetResult?> showParentPermissionsSheet(
  BuildContext context, {
  required FamilyLinkCubit cubit,
  required LinkedParentModel parent,
}) {
  return showModalBottomSheet<ParentPermissionsSheetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PermissionsSheet(cubit: cubit, parent: parent),
  );
}

class _PermissionsSheet extends StatefulWidget {
  const _PermissionsSheet({required this.cubit, required this.parent});

  final FamilyLinkCubit cubit;
  final LinkedParentModel parent;

  @override
  State<_PermissionsSheet> createState() => _PermissionsSheetState();
}

class _PermissionsSheetState extends State<_PermissionsSheet> {
  late bool _progress = widget.parent.canViewProgress;
  late bool _grades = widget.parent.canViewGrades;
  late bool _attendance = widget.parent.canViewAttendance;
  bool _saving = false;
  String? _error;

  LinkedParentModel get _p => widget.parent;

  bool get _changed =>
      _progress != _p.canViewProgress ||
      _grades != _p.canViewGrades ||
      _attendance != _p.canViewAttendance;

  // Chỉ gửi cờ đã đổi
  bool? _diff(bool now, bool old) => now == old ? null : now;

  Future<void> _save() async {
    if (!_changed) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final failure = await widget.cubit.updatePermissions(
      _p.id,
      canViewProgress: _diff(_progress, _p.canViewProgress),
      canViewGrades: _diff(_grades, _p.canViewGrades),
      canViewAttendance: _diff(_attendance, _p.canViewAttendance),
    );
    if (!mounted) return;
    // Thành công, hoặc liên kết đã mất (cubit reload + báo SnackBar)
    if (failure == null || familyLinkFailureIsStale(failure)) {
      Navigator.pop(context);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _saving = false;
      // Server từ chối → đặt lại công tắc như trước khi sửa
      _progress = _p.canViewProgress;
      _grades = _p.canViewGrades;
      _attendance = _p.canViewAttendance;
      _error = familyLinkFailureText(
        l10n,
        failure,
        fallback: l10n.parentPermSaveFailed,
      );
    });
  }

  String _subtitle(AppLocalizations l10n) {
    final relation = familyLinkRelationshipText(l10n, _p.relationship);
    final linked = DateTime.tryParse(_p.linkedAt ?? '');
    if (linked == null) return relation;
    final date = DateFormat('dd/MM/yyyy').format(linked.toLocal());
    return '$relation · ${l10n.parentPermLinkedSince(date)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final minor = _p.managedByParent;
    // Dưới 18 tuổi mà cả 3 quyền đã bật → không còn gì để lưu
    final allOnLocked =
        minor && _p.canViewProgress && _p.canViewGrades && _p.canViewAttendance;

    Widget toggle({
      required Key key,
      required String title,
      required String subtitle,
      required bool value,
      required bool original,
      required ValueChanged<bool> onChanged,
    }) {
      // Dưới 18 tuổi: quyền đang bật trên server không tắt được
      final locked = minor && original;
      return SwitchListTile(
        key: key,
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: tt.bodyLarge),
        subtitle: Text(
          subtitle,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        value: value,
        onChanged: locked || _saving ? null : onChanged,
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _p.fullName ?? _p.username,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppSpacing.vGap4,
            Text(
              _subtitle(l10n),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            AppSpacing.vGap8,
            toggle(
              key: const Key('parent_perm_progress'),
              title: l10n.parentPermProgressTitle,
              subtitle: l10n.parentPermProgressSub,
              value: _progress,
              original: _p.canViewProgress,
              onChanged: (v) => setState(() => _progress = v),
            ),
            const Divider(height: 1),
            toggle(
              key: const Key('parent_perm_grades'),
              title: l10n.parentPermGradesTitle,
              subtitle: l10n.parentPermGradesSub,
              value: _grades,
              original: _p.canViewGrades,
              onChanged: (v) => setState(() => _grades = v),
            ),
            const Divider(height: 1),
            toggle(
              key: const Key('parent_perm_attendance'),
              title: l10n.parentPermAttendanceTitle,
              subtitle: l10n.parentPermAttendanceSub,
              value: _attendance,
              original: _p.canViewAttendance,
              onChanged: (v) => setState(() => _attendance = v),
            ),
            if (minor) ...[
              AppSpacing.vGap12,
              Row(
                key: const Key('parent_perm_minor_note'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.parentPermMinorTitle,
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.parentPermMinorText,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (_error != null) ...[
              AppSpacing.vGap12,
              Text(
                _error!,
                key: const Key('parent_perm_error'),
                style: tt.bodyMedium?.copyWith(color: cs.error),
              ),
            ],
            AppSpacing.vGap16,
            Row(
              children: [
                Expanded(
                  child: minor
                      ? AppButton(
                          key: const Key('parent_perm_close'),
                          label: l10n.close,
                          variant: AppButtonVariant.secondary,
                          onPressed: _saving
                              ? null
                              : () => Navigator.pop(context),
                        )
                      : AppButton(
                          key: const Key('parent_perm_unlink'),
                          label: l10n.studentFamilyUnlinkTooltip,
                          variant: AppButtonVariant.danger,
                          onPressed: _saving
                              ? null
                              : () => Navigator.pop(
                                  context,
                                  ParentPermissionsSheetResult.unlink,
                                ),
                        ),
                ),
                if (!allOnLocked) ...[
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      key: const Key('parent_perm_save'),
                      label: l10n.save,
                      loading: _saving,
                      onPressed: _save,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
