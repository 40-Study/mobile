import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

/// Mở form đăng bài/câu hỏi; snackbar khi đăng xong.
Future<void> showDiscussionComposeSheet(
  BuildContext context, {
  bool lesson = false,
}) async {
  final cubit = context.read<DiscussionListCubit>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final posted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: DiscussionComposeSheet(lesson: lesson),
    ),
  );
  if (posted == true) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.studentDiscussionPosted)),
    );
  }
}

/// Form theo validate backend: title 3..255 rune, content bắt buộc.
class DiscussionComposeSheet extends StatefulWidget {
  const DiscussionComposeSheet({super.key, this.lesson = false});

  /// Hỏi đáp theo bài: category cố định `qna`.
  final bool lesson;

  @override
  State<DiscussionComposeSheet> createState() => _DiscussionComposeSheetState();
}

class _DiscussionComposeSheetState extends State<DiscussionComposeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String _category = discussionCategories.first;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<DiscussionListCubit>().createPost(
      title: _title.text,
      content: _content.text,
      category: widget.lesson ? null : _category,
    );
  }

  String? _validateTitle(String? value, AppLocalizations l10n) {
    final length = (value ?? '').trim().runes.length;
    if (length < discussionTitleMinLength) {
      return l10n.studentDiscussionTitleTooShort(discussionTitleMinLength);
    }
    if (length > discussionTitleMaxLength) {
      return l10n.studentDiscussionTitleTooLong(discussionTitleMaxLength);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<DiscussionListCubit, DiscussionListState>(
      listenWhen: (prev, curr) =>
          prev.submitStatus == DiscussionSubmitStatus.submitting &&
          curr.submitStatus == DiscussionSubmitStatus.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final submitting =
            state.submitStatus == DiscussionSubmitStatus.submitting;
        final lesson = widget.lesson;
        final failure = state.submitStatus == DiscussionSubmitStatus.failure
            ? state.submitFailure
            : null;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.lesson
                        ? l10n.studentDiscussionAskQuestion
                        : l10n.studentDiscussionNewPost,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('discussion-title-field'),
                    controller: _title,
                    enabled: !submitting,
                    maxLength: discussionTitleMaxLength,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.studentDiscussionTitleLabel,
                    ),
                    validator: (v) => _validateTitle(v, l10n),
                  ),
                  if (!widget.lesson) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: InputDecoration(
                        labelText: l10n.studentDiscussionCategoryLabel,
                      ),
                      items: [
                        for (final c in discussionCategories)
                          DropdownMenuItem(
                            value: c,
                            child: Text(discussionCategoryLabel(l10n, c)),
                          ),
                      ],
                      onChanged: submitting
                          ? null
                          : (v) => setState(() => _category = v ?? _category),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('discussion-content-field'),
                    controller: _content,
                    enabled: !submitting,
                    minLines: 3,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: l10n.studentDiscussionContentLabel,
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? l10n.studentDiscussionContentRequired
                        : null,
                  ),
                  if (failure != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.studentDiscussionSubmitFailed} '
                      '${discussionFailureText(l10n, failure, lesson: lesson)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: submitting ? null : _submit,
                    child: submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.studentDiscussionSubmit),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
