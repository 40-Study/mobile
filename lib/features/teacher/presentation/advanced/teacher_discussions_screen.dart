import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/data/course_discussions.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/empty_state.dart';

class TeacherDiscussionsScreen extends StatefulWidget {
  const TeacherDiscussionsScreen({
    super.key,
    this.api,
    this.lessonId,
    this.courseId,
    this.teacherId,
  });
  final TeacherApi? api;
  final String? lessonId;
  final String? courseId;
  final String? teacherId;
  @override
  State<TeacherDiscussionsScreen> createState() =>
      _TeacherDiscussionsScreenState();
}

class _TeacherDiscussionsScreenState extends State<TeacherDiscussionsScreen> {
  late final api = widget.api ?? TeacherApi();
  int page = 1, revision = 0;
  bool unanswered = true;
  Future<void> create() async {
    final title = TextEditingController(), content = TextEditingController();
    bool saving = false;
    String? error;
    final route = DialogRoute<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.teacherDiscussionCreateTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    maxLength: 255,
                    decoration: InputDecoration(
                      labelText: l10n.teacherDiscussionTitleLabel,
                    ),
                  ),
                  TextField(
                    controller: content,
                    minLines: 3,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: l10n.teacherDiscussionContentLabel,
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
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialog),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (title.text.trim().length < 3 ||
                            content.text.trim().isEmpty) {
                          update(() => error = l10n.teacherDiscussionInvalid);
                          return;
                        }
                        update(() => saving = true);
                        try {
                          await api.post(
                            '/discussions',
                            data: {
                              'title': title.text.trim(),
                              'content': content.text.trim(),
                              'category': 'qna',
                              if (widget.lessonId != null)
                                'lesson_id': widget.lessonId,
                            },
                          );
                          if (dialog.mounted) Navigator.pop(dialog);
                          if (mounted) setState(() => revision++);
                        } catch (e) {
                          if (dialog.mounted) {
                            update(() {
                              error = teacherErrorMessage(e, l10n: l10n);
                              saving = false;
                            });
                          }
                        }
                      },
                child: Text(
                  saving
                      ? l10n.teacherDiscussionPosting
                      : l10n.teacherDiscussionPost,
                ),
              ),
            ],
          );
        },
      ),
    );
    await Navigator.of(context, rootNavigator: true).push(route);
    await route.completed;
    title.dispose();
    content.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAdvancedDiscussionsTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: () => setState(() => revision++),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: widget.courseId != null
          ? null
          : FloatingActionButton.extended(
              onPressed: create,
              icon: const Icon(Icons.add),
              label: Text(l10n.teacherDiscussionAsk),
            ),
      body: TeacherAsyncView<dynamic>(
        refreshToken: revision,
        loading: const TeacherListPlaceholder(),
        load: () async {
          if (widget.courseId != null) {
            return {
              'data': {
                'posts': await teacherCourseDiscussions(api, widget.courseId!),
              },
            };
          }
          final path = widget.lessonId == null
              ? '/discussions'
              : '/lessons/${widget.lessonId}/discussions';
          // Route theo bài học đọc `limit`, route chung đọc `page_size`
          final sizeKey = widget.lessonId == null ? 'page_size' : 'limit';
          // BE không lọc "chưa trả lời" → tải hết rồi lọc + phân trang ở client
          if (unanswered) {
            return {
              'data': {
                'posts': await teacherAllDiscussionPosts(
                  api,
                  path,
                  sizeKey: sizeKey,
                ),
              },
            };
          }
          return api.get(path, query: {'page': page, sizeKey: 20});
        },
        builder: (context, raw) {
          final all = teacherList(raw, keys: const ['posts']);
          final filtered = all
              .where(
                (post) =>
                    !unanswered ||
                    (int.tryParse('${post['reply_count']}') ?? 0) == 0,
              )
              .toList();
          // Đã tải đủ (lọc/khoá học) → cắt trang ở client
          final local = unanswered || widget.courseId != null;
          final total = local
              ? filtered.length
              : (teacherMap(raw)['total'] as num?)?.toInt() ?? filtered.length;
          final posts = local
              ? filtered.skip((page - 1) * 20).take(20).toList()
              : filtered;
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              TeacherFilterChips(
                labels: [l10n.teacherCourseUnanswered, l10n.teacherFilterAll],
                selected: unanswered ? 0 : 1,
                onSelected: (i) => setState(() {
                  unanswered = i == 0;
                  page = 1;
                  revision++;
                }),
              ),
              if (posts.isEmpty)
                EmptyState(
                  style: EmptyStateStyle.inline,
                  title: l10n.teacherDiscussionEmptyTitle,
                  message: l10n.teacherDiscussionEmptyMessage,
                  actionLabel: widget.courseId == null
                      ? l10n.teacherDiscussionAsk
                      : null,
                  onAction: widget.courseId == null ? create : null,
                ),
              ...posts.map(
                (e) => Column(
                  children: [
                    AppListRow(
                      title: '${e['title']}',
                      subtitle:
                          [
                                e['author_name'],
                                e['lesson_title'],
                                teacherDisplayDate(e['created_at']),
                              ]
                              .where(
                                (value) => value != null && '$value'.isNotEmpty,
                              )
                              .join(' · '),
                      trailing: (int.tryParse('${e['reply_count']}') ?? 0) == 0
                          ? TeacherStatus(
                              l10n.teacherCourseUnanswered,
                              tone: TeacherTone.warning,
                            )
                          : null,
                      onTap: () async {
                        await teacherPush<void>(
                          context,
                          TeacherDiscussionScreen(
                            api: api,
                            slug: '${e['slug']}',
                            teacherId: widget.teacherId,
                          ),
                        );
                        if (mounted) setState(() => revision++);
                      },
                    ),
                    const Divider(height: 1),
                  ],
                ),
              ),
              if (total > 20)
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: page > 1
                          ? () => setState(() {
                              page--;
                              if (!local) revision++;
                            })
                          : null,
                      child: Text(l10n.teacherPrevious),
                    ),
                    Text(l10n.teacherPage('$page')),
                    TextButton(
                      onPressed: page * 20 < total
                          ? () => setState(() {
                              page++;
                              if (!local) revision++;
                            })
                          : null,
                      child: Text(l10n.teacherNext),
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

class TeacherDiscussionScreen extends StatefulWidget {
  const TeacherDiscussionScreen({
    super.key,
    required this.slug,
    this.api,
    this.teacherId,
  });
  final String slug;
  final String? teacherId;
  final TeacherApi? api;
  @override
  State<TeacherDiscussionScreen> createState() =>
      _TeacherDiscussionScreenState();
}

class _TeacherDiscussionScreenState extends State<TeacherDiscussionScreen> {
  late final api = widget.api ?? TeacherApi();
  final input = TextEditingController();
  int revision = 0;
  bool sending = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Widget comment(Map<String, dynamic> e, {bool nested = false}) => Padding(
    padding: EdgeInsets.fromLTRB(nested ? 16 : 0, 12, 0, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            '${e['author_name'] ?? ''}',
            if (widget.teacherId != null &&
                '${e['author_id']}' == widget.teacherId)
              AppLocalizations.of(context)!.teacherTeacherFallbackName,
            teacherDisplayDate(e['created_at']),
          ].where((part) => part.isNotEmpty).join(' · '),
          style: Theme.of(context).textTheme.labelMedium,
        ),
        SelectableText('${e['content'] ?? ''}'),
        const Divider(height: 1),
        ...teacherList(
          e,
          keys: const ['replies'],
        ).map((e) => comment(e, nested: true)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherDiscussionDetailTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: () => setState(() => revision++),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: input,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l10n.teacherDiscussionReplyLabel,
                ),
              ),
              FilledButton(
                onPressed: sending
                    ? null
                    : () async {
                        if (input.text.trim().isEmpty) return;
                        setState(() => sending = true);
                        try {
                          await api.post(
                            '/discussions/${widget.slug}/comments',
                            data: {'content': input.text.trim()},
                          );
                          if (!mounted) return;
                          input.clear();
                          if (mounted) setState(() => revision++);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  teacherErrorMessage(e, l10n: l10n),
                                ),
                              ),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => sending = false);
                        }
                      },
                child: Text(
                  sending
                      ? l10n.teacherEarningsSending
                      : l10n.teacherDiscussionSendReply,
                ),
              ),
            ],
          ),
        ),
      ),
      body: TeacherAsyncView<dynamic>(
        key: ValueKey(revision),
        load: () => api.get('/discussions/${widget.slug}'),
        builder: (context, raw) {
          final post = teacherMap(raw);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '${post['title'] ?? ''}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('${post['author_name'] ?? ''}'),
              const SizedBox(height: 20),
              SelectableText('${post['content'] ?? ''}'),
              TeacherSectionTitle(title: l10n.teacherDiscussionRepliesSection),
              ...teacherList(post, keys: const ['comments']).map(comment),
            ],
          );
        },
      ),
    );
  }
}
