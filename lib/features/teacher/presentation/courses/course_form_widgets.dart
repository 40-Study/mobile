import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import '../widgets/teacher_ui.dart';

/// A saved mutation closes the editor (pops the BE body, or `true` when it is
/// null); a failed mutation keeps all entered data.
class CourseFormPage extends StatefulWidget {
  const CourseFormPage({
    super.key,
    required this.title,
    required this.fields,
    required this.onSave,
    this.submitLabel,
    this.onChanged,
  });
  final String title;
  final List<Widget> fields;
  final Future<ApiResult<dynamic>> Function() onSave;
  final String? submitLabel;
  final VoidCallback? onChanged;
  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  bool _dirty = false;
  bool _canPop = false;

  /// Lỗi lưu từ repository.
  Failure? _failure;

  /// Lỗi ném ra khi dựng payload trước khi gọi BE (vd JSON nhập sai).
  Object? _error;
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
      _error = null;
    });
    ApiResult<dynamic>? result;
    Object? thrown;
    try {
      result = await widget.onSave();
    } catch (error) {
      thrown = error;
    }
    if (!mounted) return;
    if (result case Success(:final value)) {
      setState(() {
        _dirty = false;
        _canPop = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context, value ?? true);
      });
      return;
    }
    setState(() {
      _failure = result?.errorOrNull;
      _error = thrown;
      _busy = false;
    });
  }

  String? _errorText(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_failure case final failure?) {
      return teacherFailureMessage(failure, l10n: l10n);
    }
    if (_error case final error?) return teacherErrorMessage(error, l10n: l10n);
    return null;
  }

  Future<void> _leave() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final leave =
        !_dirty ||
        await courseConfirm(
          context,
          l10n.teacherFormDiscardTitle,
          l10n.teacherFormDiscardBody,
          confirm: l10n.teacherFormDiscardConfirm,
        );
    if (leave && mounted) {
      setState(() => _canPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: _canPop || (!_dirty && !_busy),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Form(
          key: _form,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
            widget.onChanged?.call();
          },
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...widget.fields.map(
                            (field) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: field,
                            ),
                          ),
                          if (_errorText(context) case final error?)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.lg,
                              ),
                              child: Text(
                                error,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_dirty && !_busy)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: Text(
                                l10n.teacherFormUnsaved,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          FilledButton(
                            onPressed: _busy ? null : _save,
                            child: Text(
                              _busy
                                  ? l10n.teacherFormSaving
                                  : widget.submitLabel ?? l10n.save,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> courseConfirm(
  BuildContext context,
  String title,
  String body, {
  String? confirm,
}) async {
  final l10n = AppLocalizations.of(context)!;
  return teacherConfirmSheet(
    context,
    title: title,
    message: body,
    confirmLabel: confirm ?? l10n.confirm,
    cancelLabel: l10n.cancel,
    danger:
        confirm == l10n.teacherDelete ||
        confirm == l10n.teacherFormDiscardConfirm,
  );
}

// Builder để validator lấy được l10n từ context
Widget courseField(
  TextEditingController controller,
  String label, {
  bool required = false,
  int lines = 1,
  TextInputType? keyboard,
  String? Function(String?)? validator,
  String? helper,
}) => Builder(
  builder: (context) => TextFormField(
    controller: controller,
    minLines: lines,
    maxLines: lines == 1 ? 1 : lines + 4,
    keyboardType: keyboard,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      border: const OutlineInputBorder(),
    ),
    validator:
        validator ??
        (value) => required && (value ?? '').trim().isEmpty
            ? AppLocalizations.of(context)!.teacherFormFieldRequired(label)
            : null,
  ),
);

Widget courseSwitch(
  String title,
  bool value,
  ValueChanged<bool> onChanged, {
  String? subtitle,
}) => FormField<bool>(
  initialValue: value,
  builder: (field) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    value: value,
    onChanged: (next) {
      field.didChange(next);
      onChanged(next);
    },
  ),
);
