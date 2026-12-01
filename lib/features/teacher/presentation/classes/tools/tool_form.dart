import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import '../../../data/teacher_api.dart';

/// Keeps entered values and server errors visible until a successful write.
/// Field keys là label hiển thị; [multilineFields] chọn field nhiều dòng.
Future<bool> teacherToolForm(
  BuildContext context, {
  required String title,
  required Map<String, String> fields,
  required Future<void> Function(Map<String, String>) save,
  String? Function(Map<String, String>)? validate,
  String? action,
  Map<String, Map<String, String>> choices = const {},
  Set<String> dateFields = const {},
  Set<String> multilineFields = const {},
  Set<String> requiredExistingDates = const {},
  Map<String, String> sectionTitles = const {},
  Set<String> rawFields = const {},
  bool Function(String field, Map<String, String> values)? showField,
}) async {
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
  final route = DialogRoute<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => PopScope(
        canPop: !busy,
        child: AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final field in controllers.entries)
                    if (showField?.call(
                          field.key,
                          controllers.map((name, c) => MapEntry(name, c.text)),
                        ) ??
                        true) ...[
                      if (sectionTitles[field.key] case final section?)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              section,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: choices.containsKey(field.key)
                            ? DropdownButtonFormField<String>(
                                initialValue: field.value.text,
                                decoration: InputDecoration(
                                  labelText: field.key,
                                ),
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
                                    : (value) => setState(
                                        () => field.value.text = value ?? '',
                                      ),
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
                                      ? const Icon(
                                          Icons.calendar_today_outlined,
                                        )
                                      : null,
                                  prefixIcon:
                                      dateFields.contains(field.key) &&
                                          !requiredExistingDates.contains(
                                            field.key,
                                          ) &&
                                          dates[field.key] != null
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
                    ],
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
              onPressed: busy
                  ? null
                  : () => Navigator.pop(dialogContext, false),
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
                              : rawFields.contains(key)
                              ? c.text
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
                      try {
                        await save(values);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          setState(() {
                            busy = false;
                            error = e is StateError
                                ? '${e.message}'
                                : teacherErrorMessage(e, l10n: l10n);
                          });
                        }
                      }
                    },
              child: Text(busy ? l10n.teacherSaving : action ?? l10n.save),
            ),
          ],
        ),
      ),
    ),
  );
  final result = await Navigator.of(context, rootNavigator: true).push(route);
  await route.completed;
  for (final c in controllers.values) {
    c.dispose();
  }
  return result == true;
}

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

Map<String, dynamic> toolPayload(dynamic raw) {
  if (raw is! Map) return {};
  final data = raw['data'];
  return Map<String, dynamic>.from(data is Map ? data : raw);
}

Future<List<Map<String, dynamic>>> toolPages(
  TeacherApi api,
  String path, {
  List<String> keys = const [],
  Map<String, dynamic> query = const {},
}) async {
  final rows = <Map<String, dynamic>>[];
  for (var page = 1; ; page++) {
    final raw = await api.get(
      path,
      query: {...query, 'page': page, 'page_size': 100},
    );
    final payload = toolPayload(raw);
    final items = teacherList(raw, keys: keys).map(teacherMap).toList();
    rows.addAll(items);
    final total = num.tryParse('${payload['total'] ?? payload['total_count']}');
    if (items.isEmpty || (total == null || rows.length >= total)) {
      break;
    }
  }
  return rows;
}
