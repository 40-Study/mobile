import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Format giây video thành `mm:ss` / `h:mm:ss`.
@visibleForTesting
String formatNoteTimestamp(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}

String _notesFailureText(
  AppLocalizations l10n,
  Failure failure, {
  required String fallback,
}) {
  return switch (failure) {
    NetworkFailure() => networkFailureText(l10n, failure),
    UnauthorizedFailure() => l10n.studentSessionExpired,
    ServerFailure(statusCode: 403) => l10n.studentNotesForbidden,
    _ => fallback,
  };
}

/// Tab Ghi chú: soạn nhanh + danh sách ghi chú server của bài học.
/// Cần `LessonNotesCubit` ở context (screen provide theo lesson).
class LessonNotesSection extends StatefulWidget {
  const LessonNotesSection({super.key, this.positionSeconds});

  /// Giây video hiện tại; null = không có video/chưa biết thì không gắn mốc.
  final ValueListenable<int?>? positionSeconds;

  @override
  State<LessonNotesSection> createState() => _LessonNotesSectionState();
}

class _LessonNotesSectionState extends State<LessonNotesSection>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Giữ draft khi đổi tab
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onDraftChanged);
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onDraftChanged() => setState(() {});

  void _addNote(BuildContext context) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    context.read<LessonNotesCubit>().create(
      text,
      timestampSeconds: widget.positionSeconds?.value,
    );
  }

  void _onAction(BuildContext context, LessonNotesState state) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.actionFailure;
    final action = state.lastAction;
    if (action == null) return;
    if (failure == null && action == LessonNotesAction.created) {
      // Chỉ clear draft khi server đã lưu
      _textController.clear();
      _focusNode.unfocus();
    }
    final message = failure == null
        ? switch (action) {
            LessonNotesAction.created => l10n.studentNotesCreated,
            LessonNotesAction.updated => l10n.studentNotesUpdated,
            LessonNotesAction.deleted => l10n.studentNotesDeleted,
          }
        : _notesFailureText(
            l10n,
            failure,
            fallback: action == LessonNotesAction.deleted
                ? l10n.studentNotesDeleteFailed
                : l10n.studentNotesSaveFailed,
          );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocConsumer<LessonNotesCubit, LessonNotesState>(
      listenWhen: (prev, curr) => prev.actionSeq != curr.actionSeq,
      listener: _onAction,
      builder: (context, state) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildComposer(context, state),
            const SizedBox(height: 18),
            ..._buildList(context, state),
            // Bottom padding tránh LessonBottomBar
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer(BuildContext context, LessonNotesState state) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final draft = _textController.text;
    final tooLong = isLessonNoteTooLong(draft);
    final canSave = !state.isCreating && draft.trim().isNotEmpty && !tooLong;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            child: TextField(
              key: const Key('lesson_notes_composer'),
              controller: _textController,
              focusNode: _focusNode,
              minLines: 3,
              maxLines: 6,
              enabled: !state.isCreating,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: l10n.studentNotesComposerHint,
                // Đếm rune giống backend, báo lỗi thay vì cắt im lặng
                counterText: l10n.studentNotesCharCount(
                  lessonNoteLength(draft),
                  kLessonNoteMaxLength,
                ),
                errorText: tooLong
                    ? l10n.studentNotesTooLong(kLessonNoteMaxLength)
                    : null,
                hintStyle: TextStyle(color: cs.slate400, fontSize: 13.5),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: TextStyle(
                color: cs.slate900,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
          Divider(
            height: 12,
            thickness: 0.6,
            color: cs.outlineVariant.withValues(alpha: 0.4),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
            child: Row(
              children: [
                _buildPositionChip(context),
                const Spacer(),
                FilledButton.icon(
                  key: const Key('lesson_notes_save'),
                  onPressed: canSave ? () => _addNote(context) : null,
                  icon: state.isCreating
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bookmark_add_rounded, size: 14),
                  label: Text(
                    state.isCreating
                        ? l10n.studentNotesSaving
                        : l10n.studentNotesSaveButton,
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Chỉ hiện mốc khi biết vị trí video thật
  Widget _buildPositionChip(BuildContext context) {
    final listenable = widget.positionSeconds;
    if (listenable == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<int?>(
      valueListenable: listenable,
      builder: (context, seconds, _) {
        if (seconds == null) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule_rounded, size: 13, color: cs.primary),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(
                  context,
                )!.studentNotesAtTimestamp(formatNoteTimestamp(seconds)),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildList(BuildContext context, LessonNotesState state) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    switch (state.status) {
      case LessonNotesStatus.initial:
      case LessonNotesStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        ];
      case LessonNotesStatus.failure:
        final failure = state.failure ?? const UnknownFailure();
        return [
          Center(
            child: Column(
              children: [
                Text(
                  _notesFailureText(
                    l10n,
                    failure,
                    fallback: l10n.studentNotesLoadFailed,
                  ),
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                AppSpacing.vGap8,
                TextButton.icon(
                  key: const Key('lesson_notes_retry'),
                  onPressed: () => context.read<LessonNotesCubit>().load(),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.tryAgainButton),
                ),
              ],
            ),
          ),
        ];
      case LessonNotesStatus.success:
        return [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.studentNotesHeader(state.notes.length),
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.slate900,
                    fontSize: 14,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.cloud_done_rounded,
                    size: 12,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.studentNotesSyncedBadge,
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (state.notes.isEmpty)
            _buildEmptyState(context)
          else
            for (final note in state.notes)
              _NoteCard(key: ValueKey(note.id), note: note),
        ];
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.note_alt_outlined, size: 44, color: cs.slate400),
          AppSpacing.vGap12,
          Text(
            l10n.studentNotesEmptyTitle,
            style: tt.titleSmall?.copyWith(
              color: cs.slate800,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.studentNotesEmptyMessage,
            style: TextStyle(color: cs.slate500, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatefulWidget {
  const _NoteCard({super.key, required this.note});

  final LessonNote note;

  @override
  State<_NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<_NoteCard> {
  TextEditingController? _editController;

  bool get _editing => _editController != null;

  @override
  void dispose() {
    _editController?.dispose();
    super.dispose();
  }

  void _startEdit() {
    setState(
      () => _editController = TextEditingController(text: widget.note.content),
    );
  }

  void _stopEdit() {
    final controller = _editController;
    setState(() => _editController = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => controller?.dispose());
  }

  void _save(BuildContext context) {
    final text = _editController?.text.trim() ?? '';
    if (text.isEmpty) return;
    if (text == widget.note.content) {
      _stopEdit();
      return;
    }
    context.read<LessonNotesCubit>().update(widget.note.id, text);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<LessonNotesCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(l10n.studentNotesDeleteConfirmTitle),
          content: Text(l10n.studentNotesDeleteConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('lesson_notes_delete_confirm'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.studentNotesDeleteButton),
            ),
          ],
        );
      },
    );
    if (confirmed == true && !cubit.isClosed) {
      await cubit.delete(widget.note.id);
    }
  }

  String _relativeTime(AppLocalizations l10n, DateTime time) {
    final diff = DateTime.now().difference(time.toLocal());
    if (diff.inMinutes < 1) return l10n.studentNotesJustNow;
    if (diff.inMinutes < 60) return l10n.studentNotesMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.studentNotesHoursAgo(diff.inHours);
    return l10n.studentNotesDaysAgo(diff.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final note = widget.note;
    final createdAt = note.createdAt;

    return BlocConsumer<LessonNotesCubit, LessonNotesState>(
      listenWhen: (prev, curr) =>
          prev.actionSeq != curr.actionSeq &&
          curr.lastAction == LessonNotesAction.updated &&
          curr.lastActionNoteId == note.id &&
          curr.actionFailure == null,
      // Lưu thành công mới đóng form, lỗi thì giữ draft
      listener: (_, _) => _stopEdit(),
      buildWhen: (prev, curr) =>
          (prev.savingId == note.id) != (curr.savingId == note.id) ||
          (prev.deletingId == note.id) != (curr.deletingId == note.id) ||
          (prev.deletingId == null) != (curr.deletingId == null),
      builder: (context, state) {
        final saving = state.savingId == note.id;
        final deleting = state.deletingId == note.id;
        final busy = saving || deleting;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.5),
              width: 0.8,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Mốc 0 = không gắn mốc (bài không video)
                    if (note.timestampSeconds > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          formatNoteTimestamp(note.timestampSeconds),
                          style: TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (createdAt != null)
                      Flexible(
                        child: Text(
                          _relativeTime(l10n, createdAt),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: cs.slate400, fontSize: 11),
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: note.content));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.studentNotesCopied),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      color: cs.slate400,
                      tooltip: l10n.studentNotesCopyTooltip,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      key: Key('lesson_note_edit_${note.id}'),
                      onPressed: busy || _editing ? null : _startEdit,
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      color: cs.slate400,
                      tooltip: l10n.studentNotesEditTooltip,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      key: Key('lesson_note_delete_${note.id}'),
                      onPressed: busy || state.deletingId != null
                          ? null
                          : () => _confirmDelete(context),
                      icon: deleting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline_rounded, size: 16),
                      color: cs.slate400,
                      tooltip: l10n.studentNotesDeleteTooltip,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_editController case final controller?)
                  _buildEditor(context, controller, saving)
                else
                  Text(
                    note.content,
                    style: TextStyle(
                      color: cs.slate900,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditor(
    BuildContext context,
    TextEditingController controller,
    bool saving,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tooLong = isLessonNoteTooLong(controller.text);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              key: Key('lesson_note_editor_${widget.note.id}'),
              controller: controller,
              enabled: !saving,
              minLines: 2,
              maxLines: 6,
              autofocus: true,
              decoration: InputDecoration(
                errorText: tooLong
                    ? l10n.studentNotesTooLong(kLessonNoteMaxLength)
                    : null,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: saving ? null : _stopEdit,
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: Key('lesson_note_save_${widget.note.id}'),
                  onPressed: saving || controller.text.trim().isEmpty || tooLong
                      ? null
                      : () => _save(context),
                  child: Text(saving ? l10n.studentNotesSaving : l10n.save),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
