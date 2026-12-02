import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

class TeacherCourseMembersScreen extends StatefulWidget {
  const TeacherCourseMembersScreen({
    super.key,
    this.api,
    required this.courseId,
  });
  final TeacherApi? api;
  final String courseId;
  @override
  State<TeacherCourseMembersScreen> createState() =>
      _TeacherCourseMembersScreenState();
}

class _TeacherCourseMembersScreenState
    extends State<TeacherCourseMembersScreen> {
  late final api = widget.api ?? TeacherApi();
  int filter = 0;
  String search = '';
  bool messaging = false;

  Future<void> message(Map<String, dynamic> item) async {
    if (messaging) return;
    setState(() => messaging = true);
    try {
      final conversation = teacherMap(
        await api.post(
          '/conversations/direct',
          data: {'user_id': item['user_id']},
        ),
      );
      if (!mounted) return;
      await teacherPush<void>(
        context,
        TeacherConversationScreen(
          api: api,
          conversationId: '${conversation['id']}',
          title: '${item['user_name'] ?? ''}',
        ),
      );
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(error, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => messaging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherEnrollmentsTitle)),
      body: TeacherAsyncView<dynamic>(
        load: () => teacherCoursePages(
          api,
          '/courses/${widget.courseId}/enrollments',
          keys: const ['enrollments'],
        ),
        builder: (context, raw) {
          final all = teacherList(raw['rows']);
          final items = all.where((e) {
            final done = e['completed_at'] != null;
            return '${e['user_name'] ?? ''}'.toLowerCase().contains(
                  search.toLowerCase(),
                ) &&
                (filter == 0 || (filter == 2 ? done : !done));
          }).toList();
          return ListView(
            children: [
              Padding(
                padding: AppSpacing.paddingScreenAll,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: l10n.teacherCourseMembersSearch,
                  ),
                  onChanged: (v) => setState(() => search = v),
                ),
              ),
              TeacherFilterChips(
                labels: [
                  l10n.teacherFilterAll,
                  l10n.teacherCourseLearning,
                  l10n.teacherCourseCompleted,
                ],
                selected: filter,
                onSelected: (v) => setState(() => filter = v),
              ),
              Padding(
                padding: AppSpacing.paddingScreenAll,
                child: Text(
                  '${all.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (items.isEmpty)
                Padding(
                  padding: AppSpacing.paddingScreenAll,
                  child: Text(l10n.teacherEnrollmentsEmpty),
                ),
              ...teacherDivided(context, [
                for (final item in items)
                  AppListRow(
                    title: '${item['user_name'] ?? ''}',
                    subtitle: l10n.teacherEnrollmentsSubtitle(
                      '${item['progress_percentage'] ?? 0}',
                      teacherDisplayDate(
                        item['enrolled_at'],
                      ).split(' · ').first,
                    ),
                    trailing: item['user_id'] == null
                        ? null
                        : IconButton(
                            tooltip: l10n.teacherAdvancedMessagesTitle,
                            icon: const Icon(Icons.chat_bubble_outline),
                            onPressed: messaging ? null : () => message(item),
                          ),
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
