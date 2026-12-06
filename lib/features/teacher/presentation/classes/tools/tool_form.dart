import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

// Giữ export cho nơi cũ (earnings, test) còn lấy toolPages qua file này
export 'package:study/features/teacher/data/tool_pagination.dart';

/// Keeps entered values and server errors visible until a successful write.
/// Field keys là label hiển thị; [multilineFields] chọn field nhiều dòng.
/// Ghi bằng [submit] (repository trả `ApiResult`, lỗi → câu theo `Failure`)
/// hoặc [save] (ném lỗi); phải có đúng một trong hai.
Future<bool> teacherToolForm(
  BuildContext context, {
  required String title,
  required Map<String, String> fields,
  Future<void> Function(Map<String, String>)? save,
  Future<ApiResult<void>> Function(Map<String, String>)? submit,
  String? Function(Map<String, String>)? validate,
  String? action,
  Map<String, Map<String, String>> choices = const {},
  Set<String> dateFields = const {},
  Set<String> multilineFields = const {},
  // Bottom sheet thay vì dialog (vd rút tiền, ngân hàng); logic lưu giữ nguyên
  bool sheet = false,
  // Dòng báo trước hiện trên các field (vd "sửa test sẽ chấm lại")
  String? note,
}) async {
  assert((save == null) != (submit == null), 'save hoặc submit');
  final l10n = AppLocalizations.of(context)!;
  final controllers = fields.map(
    (key, value) => MapEntry(key, TextEditingController(text: value)),
  );
  final dates = <String, DateTime>{};
  for (final key in dateFields) {
    final date = DateTime.tryParse(fields[key] ?? '');
    if (date != null) {
      dates[key] = date;
      controllers[key]!.text = DateFormat(
        'dd/MM/yyyy HH:mm',
      ).format(date.toLocal());
    }
  }
  String? error;
  var busy = false;
  Widget builder(BuildContext dialogContext) => StatefulBuilder(
    builder: (context, setState) => _toolFormFrame(
      sheet: sheet,
      busy: busy,
      dialog: AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (note != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      note,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final field in controllers.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: choices.containsKey(field.key)
                        ? DropdownButtonFormField<String>(
                            initialValue: field.value.text,
                            decoration: InputDecoration(labelText: field.key),
                            items: choices[field.key]!.entries
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                            onChanged: busy
                                ? null
                                : (value) => field.value.text = value ?? '',
                          )
                        : TextField(
                            controller: field.value,
                            enabled: !busy,
                            readOnly: dateFields.contains(field.key),
                            onTap: !dateFields.contains(field.key)
                                ? null
                                : () async {
                                    final initial =
                                        dates[field.key]?.toLocal() ??
                                        DateTime.now();
                                    final day = await showDatePicker(
                                      context: context,
                                      initialDate: initial,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2100),
                                    );
                                    if (day == null || !context.mounted) {
                                      return;
                                    }
                                    final time = await showTimePicker(
                                      context: context,
                                      initialTime: TimeOfDay.fromDateTime(
                                        initial,
                                      ),
                                    );
                                    if (time == null || !context.mounted) {
                                      return;
                                    }
                                    final date = DateTime(
                                      day.year,
                                      day.month,
                                      day.day,
                                      time.hour,
                                      time.minute,
                                    );
                                    setState(() {
                                      dates[field.key] = date;
                                      field.value.text = DateFormat(
                                        'dd/MM/yyyy HH:mm',
                                      ).format(date);
                                    });
                                  },
                            maxLines: multilineFields.contains(field.key)
                                ? 4
                                : 1,
                            decoration: InputDecoration(
                              labelText: field.key,
                              suffixIcon: dateFields.contains(field.key)
                                  ? IconButton(
                                      tooltip: l10n.teacherToolClearTime,
                                      icon: const Icon(Icons.clear),
                                      onPressed: busy
                                          ? null
                                          : () => setState(() {
                                              dates.remove(field.key);
                                              field.value.clear();
                                            }),
                                    )
                                  : null,
                            ),
                          ),
                  ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    final values = controllers.map(
                      (key, c) => MapEntry(
                        key,
                        dateFields.contains(key)
                            ? dates[key]?.toUtc().toIso8601String() ?? ''
                            : c.text.trim(),
                      ),
                    );
                    final invalid = validate?.call(values);
                    if (invalid != null) {
                      setState(() => error = invalid);
                      return;
                    }
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    String? failed;
                    try {
                      if (submit != null) {
                        final failure = (await submit(values)).errorOrNull;
                        if (failure != null) {
                          failed = teacherFailureMessage(failure, l10n: l10n);
                        }
                      } else {
                        await save!(values);
                      }
                    } catch (e) {
                      failed = e is StateError
                          ? '${e.message}'
                          : teacherErrorMessage(e, l10n: l10n);
                    }
                    if (failed == null) {
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    } else if (context.mounted) {
                      setState(() {
                        busy = false;
                        error = failed;
                      });
                    }
                  },
            child: Text(busy ? l10n.teacherSaving : action ?? l10n.save),
          ),
        ],
      ),
    ),
  );
  final PopupRoute<bool> route = sheet
      ? ModalBottomSheetRoute<bool>(
          isScrollControlled: true,
          isDismissible: false,
          enableDrag: false,
          showDragHandle: true,
          builder: builder,
        )
      : DialogRoute<bool>(
          context: context,
          barrierDismissible: false,
          builder: builder,
        );
  final result = await Navigator.of(context, rootNavigator: true).push(route);
  await route.completed;
  for (final c in controllers.values) {
    c.dispose();
  }
  return result == true;
}

/// Dialog hoặc sheet dùng chung nội dung/nút; chặn đóng khi đang gửi.
Widget _toolFormFrame({
  required bool sheet,
  required bool busy,
  required AlertDialog dialog,
}) => PopScope(
  canPop: !busy,
  child: !sheet
      ? dialog
      : Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.titleLarge,
                    child: dialog.title!,
                  ),
                  const SizedBox(height: 12),
                  Flexible(child: dialog.content!),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (final (i, a) in dialog.actions!.indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        a,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
);

Future<bool> teacherToolConfirm(BuildContext context, String message) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.confirm),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.goBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    ) ??
    false;
