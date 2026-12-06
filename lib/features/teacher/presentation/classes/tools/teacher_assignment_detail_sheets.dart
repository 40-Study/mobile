import 'package:flutter/material.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail_tabs.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Một mục của menu ⋯ (bottom sheet có dòng phụ).
class TeacherManageMenuItem {
  const TeacherManageMenuItem(
    this.value,
    this.icon,
    this.title, {
    this.subtitle,
    this.danger = false,
  });
  final String value, title;
  final IconData icon;
  final String? subtitle;
  final bool danger;
}

Future<String?> showTeacherManageMenu(
  BuildContext context, {
  required String title,
  required List<TeacherManageMenuItem> items,
}) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            for (final item in items)
              ListTile(
                key: Key('menu_${item.value}'),
                leading: Icon(item.icon, color: item.danger ? cs.error : null),
                title: Text(
                  item.title,
                  style: item.danger ? TextStyle(color: cs.error) : null,
                ),
                subtitle: item.subtitle == null ? null : Text(item.subtitle!),
                onTap: () => Navigator.pop(context, item.value),
              ),
          ],
        ),
      ),
    );
  },
);

Widget _sheetFrame(BuildContext context, List<Widget> children) => SafeArea(
  child: Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  ),
);

Widget _sheetTitle(BuildContext context, String title, [String? sub]) {
  final tt = Theme.of(context).textTheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      if (sub != null) ...[
        const SizedBox(height: 4),
        Text(
          sub,
          style: tt.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}

Widget _errorText(BuildContext context, String? error) => error == null
    ? const SizedBox.shrink()
    : Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          error,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );

/// Chốt điểm 2 bước: gọi dry-run, hiện tóm tắt, bấm xác nhận mới ghi.
/// Trả kết quả đã ghi; null khi huỷ.
Future<FinalizeResult?> showTeacherFinalizeSheet(
  BuildContext context, {
  required Future<ApiResult<FinalizeResult>> Function(String mode, bool dryRun)
  run,
}) => showModalBottomSheet<FinalizeResult>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _FinalizeSheet(run: run),
);

class _FinalizeSheet extends StatefulWidget {
  const _FinalizeSheet({required this.run});
  final Future<ApiResult<FinalizeResult>> Function(String mode, bool dryRun)
  run;
  @override
  State<_FinalizeSheet> createState() => _FinalizeSheetState();
}

class _FinalizeSheetState extends State<_FinalizeSheet> {
  // Mặc định chốt mọi bài đã chấm tự động (cả bài chưa đạt hết test)
  String _mode = 'auto_graded';
  FinalizeResult? _preview;
  String? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _load(first: true);
  }

  Future<void> _load({bool first = false}) async {
    if (!first) {
      setState(() {
        _busy = true;
        _error = null;
      });
    }
    final result = await widget.run(_mode, true);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      result.when(
        success: (preview) => _preview = preview,
        failure: (f) => _error = teacherFailureMessage(f, l10n: l10n),
      );
      _busy = false;
    });
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.run(_mode, false);
    if (!mounted) return;
    final failure = result.errorOrNull;
    if (failure == null) {
      Navigator.pop(context, result.valueOrNull);
      return;
    }
    setState(() {
      _error = teacherFailureMessage(failure, l10n: l10n);
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = _preview;
    final count = p == null
        ? 0
        : (p.finalized > 0 ? p.finalized : p.items.length);
    return _sheetFrame(context, [
      _sheetTitle(
        context,
        l10n.teacherManageFinalizeTitle(count),
        l10n.teacherManageFinalizePreview,
      ),
      SwitchListTile(
        key: const Key('finalize_accepted_only'),
        contentPadding: EdgeInsets.zero,
        value: _mode == 'accepted',
        title: Text(l10n.teacherManageFinalizeAcceptedOnly),
        onChanged: _busy
            ? null
            : (v) {
                setState(() => _mode = v ? 'accepted' : 'auto_graded');
                _load();
              },
      ),
      if (p == null && _busy)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (p != null) ...[
        TeacherKeyValue(l10n.teacherManageFinalizeCreate, '${p.created}'),
        TeacherKeyValue(l10n.teacherManageFinalizeKeep, '${p.keptManual}'),
        TeacherKeyValue(
          l10n.teacherManageFinalizeReplace,
          '${p.replacedAutoZero}',
        ),
        TeacherKeyValue(
          l10n.teacherManageFinalizeSkipped,
          '${p.skipped.length}',
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          count == 0
              ? l10n.teacherManageFinalizeNothing
              : l10n.teacherManageFinalizeNote,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      _errorText(context, _error),
      const SizedBox(height: AppSpacing.lg),
      FilledButton(
        key: const Key('finalize_confirm'),
        onPressed: _busy || count == 0 ? null : _confirm,
        child: Text(l10n.teacherManageFinalizeCount(count)),
      ),
    ]);
  }
}

/// Duyệt/từ chối một yêu cầu gia hạn; trả true khi đã xử lý xong.
Future<bool> showTeacherExtensionSheet(
  BuildContext context, {
  required ExtensionRequest request,
  required Future<ApiResult<void>> Function(DateTime? until, String note)
  approve,
  required Future<ApiResult<void>> Function(String note) reject,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) =>
          _ExtensionSheet(request: request, approve: approve, reject: reject),
    ) ??
    false;

class _ExtensionSheet extends StatefulWidget {
  const _ExtensionSheet({
    required this.request,
    required this.approve,
    required this.reject,
  });
  final ExtensionRequest request;
  final Future<ApiResult<void>> Function(DateTime? until, String note) approve;
  final Future<ApiResult<void>> Function(String note) reject;
  @override
  State<_ExtensionSheet> createState() => _ExtensionSheetState();
}

class _ExtensionSheetState extends State<_ExtensionSheet> {
  final _note = TextEditingController();
  late DateTime? _until = widget.request.requestedUntil?.toLocal();
  bool _changed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final initial = _until ?? DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _until = DateTime(day.year, day.month, day.day, time.hour, time.minute);
      _changed = true;
    });
  }

  Future<void> _submit(bool approve) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    // Không đổi ngày → để BE dùng đúng hạn học viên xin
    final result = approve
        ? await widget.approve(_changed ? _until : null, _note.text)
        : await widget.reject(_note.text);
    if (!mounted) return;
    final failure = result.errorOrNull;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _error = teacherFailureMessage(failure, l10n: l10n);
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final r = widget.request;
    final sub = [
      if (r.requestedUntil != null) teacherManageTime(r.requestedUntil!),
      if (r.reason.isNotEmpty) '"${r.reason}"',
    ].join(' · ');
    return _sheetFrame(context, [
      _sheetTitle(context, l10n.teacherManageExtSheetTitle(r.studentName), sub),
      const SizedBox(height: AppSpacing.md),
      InkWell(
        key: const Key('ext_until'),
        onTap: _busy ? null : _pick,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: l10n.teacherManageExtUntil,
            helperText: l10n.teacherManageExtUntilHint,
            suffixIcon: const Icon(Icons.event_outlined),
          ),
          child: Text(_until == null ? '' : teacherManageTime(_until!)),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      TextField(
        key: const Key('ext_note'),
        controller: _note,
        maxLength: 1000,
        decoration: InputDecoration(labelText: l10n.teacherManageExtNote),
      ),
      _errorText(context, _error),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('ext_reject'),
              onPressed: _busy ? null : () => _submit(false),
              child: Text(l10n.teacherManageExtReject),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FilledButton(
              key: const Key('ext_approve'),
              onPressed: _busy ? null : () => _submit(true),
              child: Text(l10n.teacherManageExtApprove),
            ),
          ),
        ],
      ),
    ]);
  }
}
