import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherGradeColumnSelector extends StatelessWidget {
  const TeacherGradeColumnSelector({
    super.key,
    required this.columns,
    required this.columnId,
    required this.selectedColumn,
    required this.busy,
    required this.uncertain,
    required this.hasDrafts,
    required this.hasDraftEntries,
    required this.error,
    required this.onChanged,
    required this.onEdit,
  });
  final List<Map<String, dynamic>> columns;
  final String? columnId;
  final Map<String, dynamic>? selectedColumn;
  final bool busy, uncertain, hasDrafts, hasDraftEntries;
  final String? error;
  final ValueChanged<String?> onChanged;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TeacherSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: columns.any((c) => c['id'] == columnId)
                  ? columnId
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.teacherGradeColumnForEntry,
              ),
              items: columns
                  .map(
                    (c) => DropdownMenuItem(
                      value: '${c['id']}',
                      child: Text(
                        l10n.teacherGradeColumnOption(
                          '${c['name']}',
                          '${c['max_score']}',
                          '${c['weight']}',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: busy || uncertain || hasDrafts ? null : onChanged,
            ),
            if (selectedColumn != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: busy || hasDraftEntries ? null : onEdit,
                  child: Text(l10n.teacherGradeColumnConfigEdit),
                ),
              ),
            Text(l10n.teacherGradeEntryHint),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
