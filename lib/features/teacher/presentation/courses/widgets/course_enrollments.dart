import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class CourseEnrollments extends StatefulWidget {
  const CourseEnrollments({
    super.key,
    required this.api,
    required this.courseId,
  });
  final TeacherApi api;
  final String courseId;
  @override
  State<CourseEnrollments> createState() => _CourseEnrollmentsState();
}

class _CourseEnrollmentsState extends State<CourseEnrollments> {
  int _page = 1;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherEnrollmentsTitle)),
      body: TeacherAsyncView<dynamic>(
        key: ValueKey(_page),
        load: () => widget.api.get(
          '/courses/${widget.courseId}/enrollments',
          query: {'page': _page, 'page_size': 20},
        ),
        builder: (context, raw) {
          final data = teacherMap(raw);
          final items = teacherList(raw, keys: const ['enrollments']);
          final total = int.tryParse('${data['total']}') ?? items.length;
          return ListView(
            children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.teacherEnrollmentsEmpty),
                ),
              for (final item in items)
                ListTile(
                  title: Text('${item['user_name'] ?? item['user_id']}'),
                  subtitle: Text(
                    l10n.teacherEnrollmentsSubtitle(
                      '${item['progress_percentage'] ?? 0}',
                      DateTime.tryParse('${item['enrolled_at']}') == null
                          ? '—'
                          : DateFormat('dd/MM/yyyy').format(
                              DateTime.parse(
                                '${item['enrolled_at']}',
                              ).toLocal(),
                            ),
                    ),
                  ),
                  isThreeLine: true,
                  trailing: item['completed_at'] != null
                      ? Tooltip(
                          message: l10n.completed,
                          child: const Icon(Icons.check_circle_outline),
                        )
                      : null,
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: l10n.teacherPreviousPage,
                    onPressed: _page > 1 ? () => setState(() => _page--) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(l10n.teacherEnrollmentsPageSummary(_page, total)),
                  IconButton(
                    tooltip: l10n.teacherNextPage,
                    onPressed: _page * 20 < total
                        ? () => setState(() => _page++)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
