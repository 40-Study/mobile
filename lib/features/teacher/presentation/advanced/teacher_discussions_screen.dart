import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_discussions_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';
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
  // Màn chi tiết nhận TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final _repo = teacherRepo<TeacherMessagingRepository>(
    widget.api,
    TeacherMessagingRepositoryImpl.new,
  );
  late final _cubit = TeacherDiscussionsCubit(
    messaging: _repo,
    lessonId: widget.lessonId,
    courseId: widget.courseId,
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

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
                        // Một hành động → gọi repository trực tiếp
                        final result = await _repo.createDiscussion(
                          title: title.text.trim(),
                          content: content.text.trim(),
                          lessonId: widget.lessonId,
                        );
                        switch (result) {
                          case Success():
                            if (dialog.mounted) Navigator.pop(dialog);
                            await _cubit.load();
                          case FailureResult(error: final failure):
                            if (dialog.mounted) {
                              update(() {
                                error = teacherFailureMessage(
                                  failure,
                                  l10n: l10n,
                                );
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
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherDiscussionsCubit, TeacherDiscussionsState>(
        bloc: _cubit,
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, TeacherDiscussionsState state) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.page;
    final unanswered = state.unanswered;
    const size = TeacherMessagingRepository.discussionPageSize;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAdvancedDiscussionsTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: _cubit.load,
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
      body: TeacherLoadView<TeacherDiscussionList>(
        state: state.load,
        onRetry: _cubit.load,
        loading: const TeacherListPlaceholder(),
        builder: (context, data) {
          final all = data.posts;
          final filtered = all
              .where(
                (post) =>
                    !unanswered ||
                    (int.tryParse('${post['reply_count']}') ?? 0) == 0,
              )
              .toList();
          // Đã tải đủ (lọc/khoá học) → cắt trang ở client
          final local = data.local;
          final total = local ? filtered.length : data.total ?? filtered.length;
          final posts = local
              ? filtered.skip((page - 1) * size).take(size).toList()
              : filtered;
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              TeacherFilterChips(
                labels: [l10n.teacherCourseUnanswered, l10n.teacherFilterAll],
                selected: unanswered ? 0 : 1,
                onSelected: (i) => _cubit.setUnanswered(i == 0),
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
                        await _cubit.load();
                      },
                    ),
                    const Divider(height: 1),
                  ],
                ),
              ),
              if (total > size)
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: page > 1 ? () => _cubit.goTo(page - 1) : null,
                      child: Text(l10n.teacherPrevious),
                    ),
                    Text(l10n.teacherPage('$page')),
                    TextButton(
                      onPressed: page * size < total
                          ? () => _cubit.goTo(page + 1)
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
  late final _cubit = TeacherDiscussionCubit(
    messaging: teacherRepo<TeacherMessagingRepository>(
      widget.api,
      TeacherMessagingRepositoryImpl.new,
    ),
    slug: widget.slug,
  )..load();
  final input = TextEditingController();

  @override
  void dispose() {
    _cubit.close();
    input.dispose();
    super.dispose();
  }

  Future<void> _reply() async {
    if (input.text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final result = await _cubit.reply(input.text.trim());
    if (!mounted || result == null) return;
    switch (result) {
      case Success():
        input.clear();
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherFailureMessage(failure, l10n: l10n))),
        );
    }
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
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherDiscussionCubit, TeacherDiscussionState>(
        bloc: _cubit,
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, TeacherDiscussionState state) {
    final l10n = AppLocalizations.of(context)!;
    final sending = state.busy;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherDiscussionDetailTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: _cubit.refresh,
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
                onPressed: sending ? null : _reply,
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
      body: TeacherLoadView<Map<String, dynamic>>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, post) {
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
