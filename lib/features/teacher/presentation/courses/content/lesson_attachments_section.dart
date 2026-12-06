import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/courses/lesson_attachments_cubit.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mục "Tài liệu" dưới phần nội dung trong trình soạn bài học
/// (state từ [LessonAttachmentsCubit] của màn).
class TeacherLessonAttachmentsSection extends StatelessWidget {
  const TeacherLessonAttachmentsSection({super.key, required this.writable});
  final bool writable;

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<LessonAttachmentsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    PlatformFile? file;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: teacherAttachmentExtensions,
      );
      file = result?.files.single;
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teacherAttachPickFailed)),
      );
      return;
    }
    final path = file?.path;
    if (file == null || path == null) return;
    unawaited(cubit.upload(path: path, fileName: file.name, size: file.size));
  }

  Future<void> _open(BuildContext context, TeacherLessonAttachment a) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(a.url ?? '');
    final ok =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teacherAttachOpenFailed)),
      );
    }
  }

  Future<void> _delete(BuildContext context, TeacherLessonAttachment a) async {
    final cubit = context.read<LessonAttachmentsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherAttachDeleteTitle,
      message: l10n.teacherAttachDeleteBody(a.fileName),
      confirmLabel: l10n.teacherDelete,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok) return;
    final failure = await cubit.delete(a);
    if (failure != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(teacherFailureMessage(failure, l10n: l10n))),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LessonAttachmentsCubit, LessonAttachmentsState>(
        builder: (context, state) {
          final cubit = context.read<LessonAttachmentsCubit>();
          final l10n = AppLocalizations.of(context)!;
          final cs = Theme.of(context).colorScheme;
          final tt = Theme.of(context).textTheme;
          final items = state.items;
          final count = state.count;
          return TeacherSection(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            title: count == 0
                ? l10n.teacherAttachTitle
                : l10n.teacherAttachTitleCount(count),
            children: [
              if (state.loading && items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: LinearProgressIndicator(),
                )
              else if (state.failure != null && items.isEmpty)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  title: teacherFailureMessage(state.failure!, l10n: l10n),
                  trailing: TextButton(
                    onPressed: cubit.load,
                    child: Text(l10n.tryAgainButton),
                  ),
                )
              else if (count == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    l10n.teacherAttachEmpty,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              for (final a in items)
                AppListRow(
                  key: Key('teacher_attach_${a.id}'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  leading: _ExtLabel(a.extension),
                  title: a.fileName,
                  subtitle: [
                    a.extension.toUpperCase(),
                    teacherFileSize(a.fileSize),
                    if (a.createdAt != null)
                      DateFormat('dd/MM').format(a.createdAt!.toLocal()),
                  ].join(' · '),
                  onTap: a.url == null ? null : () => _open(context, a),
                  trailing: state.deleting.contains(a.id)
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : PopupMenuButton<String>(
                          tooltip: l10n.teacherAttachActions,
                          icon: const Icon(Icons.more_horiz_rounded),
                          itemBuilder: (_) => [
                            if (a.url != null)
                              PopupMenuItem(
                                value: 'open',
                                child: Text(l10n.teacherAttachOpen),
                              ),
                            if (writable)
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(l10n.teacherDelete),
                              ),
                          ],
                          onSelected: (v) => v == 'open'
                              ? _open(context, a)
                              : _delete(context, a),
                        ),
                ),
              for (final job in state.uploads)
                _UploadRow(
                  key: ValueKey(job.key),
                  job: job,
                  onDismiss: () => cubit.dismiss(job),
                ),
              if (writable)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const Key('teacher_attach_upload'),
                      onPressed: () => _pick(context),
                      icon: const Icon(Icons.upload_rounded),
                      label: Text(l10n.teacherAttachUpload),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

/// Nhãn đuôi file dạng chữ (không icon màu theo dòng).
class _ExtLabel extends StatelessWidget {
  const _ExtLabel(this.ext);
  final String ext;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: AppRadius.borderMd,
      ),
      child: ExcludeSemantics(
        child: Text(
          ext.isEmpty ? '—' : ext.toUpperCase(),
          maxLines: 1,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _UploadRow extends StatelessWidget {
  const _UploadRow({super.key, required this.job, required this.onDismiss});
  final TeacherAttachmentUpload job;
  final VoidCallback onDismiss;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final progress = job.progress;
    final error = switch (job.issue) {
      TeacherAttachmentIssue.type => l10n.teacherAttachTypeError,
      TeacherAttachmentIssue.size => l10n.teacherAttachSizeError,
      null =>
        job.failure == null
            ? null
            : teacherFailureMessage(job.failure!, l10n: l10n),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          _ExtLabel(teacherFileExtension(job.fileName)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall,
                ),
                const SizedBox(height: 4),
                if (error != null)
                  Text(error, style: tt.bodySmall?.copyWith(color: cs.error))
                else ...[
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 4),
                  Text(
                    progress == null
                        ? l10n.teacherAttachUploading
                        : '${(progress * 100).round()}% · '
                              '${teacherFileSize(job.sent)}/${teacherFileSize(job.total)}',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: Key('teacher_attach_dismiss_${job.key}'),
            tooltip: job.failed ? l10n.teacherAttachDismiss : l10n.cancel,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
