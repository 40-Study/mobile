import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/theme/app_spacing.dart';

class TeacherGradeColumnSelector extends StatelessWidget {
  const TeacherGradeColumnSelector({
    super.key,
    required this.columns,
    required this.columnId,
    required this.busy,
    required this.uncertain,
    required this.hasDrafts,
    required this.error,
    required this.onChanged,
  });
  final List<Map<String, dynamic>> columns;
  final String? columnId;
  final bool busy, uncertain, hasDrafts;
  final String? error;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) {
    final canNavigate = !busy && !uncertain && !hasDrafts && columns.length > 1;
    final current = columns.indexWhere((c) => '${c['id']}' == columnId);

    void navigateColumn(int delta) {
      if (!canNavigate) return;
      final newIndex = (current + delta).clamp(0, columns.length - 1);
      if (newIndex != current) {
        onChanged('${columns[newIndex]['id']}');
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (columns.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: canNavigate
                  ? (details) {
                      final velocity = details.primaryVelocity ?? 0;
                      if (velocity > 200) {
                        navigateColumn(-1); // swipe right = prev
                      } else if (velocity < -200) {
                        navigateColumn(1); // swipe left = next
                      }
                    }
                  : null,
              child: Row(
                children: [
                  IconButton(
                    onPressed: canNavigate && current > 0
                        ? () => navigateColumn(-1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Cột trước',
                    visualDensity: VisualDensity.compact,
                  ),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: columns.any((c) => '${c['id']}' == columnId)
                          ? columnId
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: columns.length > 1
                            ? 'Cột ${current + 1}/${columns.length}'
                            : context.l10n.teacherGradeColumnsTitle,
                        isDense: true,
                      ),
                      items: columns
                          .map(
                            (c) => DropdownMenuItem(
                              value: '${c['id']}',
                              child: Text(
                                '${c['name']} · Thang ${c['max_score']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: canNavigate ? onChanged : null,
                    ),
                  ),
                  IconButton(
                    onPressed: canNavigate && current < columns.length - 1
                        ? () => navigateColumn(1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Cột sau',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          if (error != null) ...[
            AppSpacing.vGap8,
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
