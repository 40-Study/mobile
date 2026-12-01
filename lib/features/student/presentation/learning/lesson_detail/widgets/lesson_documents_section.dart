import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/bloc/lesson_documents_cubit.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';

class LessonDocumentsSection extends StatelessWidget {
  const LessonDocumentsSection({
    super.key,
    this.lessonId = '',
    this.repository,
  });

  final String lessonId;
  final CourseRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(lessonId),
    create: (_) => LessonDocumentsCubit(
      repository ??
          (diContainer.isRegistered<CourseRepository>()
              ? diContainer<CourseRepository>()
              : null),
      lessonId,
    )..load(),
    child: const _DocumentsView(),
  );
}

class _DocumentsView extends StatelessWidget {
  const _DocumentsView();

  String _failureMessage(BuildContext context, Failure failure) {
    final l10n = AppLocalizations.of(context)!;
    return switch (failure) {
      ServerFailure(code: 'LESSON_LOCKED') => l10n.studentAttachmentsLocked,
      ServerFailure(statusCode: 403) => l10n.studentAttachmentsForbidden,
      ServerFailure(statusCode: 404) => l10n.studentAttachmentsUnavailable,
      ServerFailure(code: 'ATTACHMENT_OPEN_FAILED') =>
        l10n.studentAttachmentsOpenFailed,
      _ => learningFailureMessage(context, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<LessonDocumentsCubit, LessonDocumentsState>(
      builder: (context, state) {
        if (state.status == LessonDocumentsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.failure != null)
              Text(_failureMessage(context, state.failure!)),
            if (state.status == LessonDocumentsStatus.success &&
                state.items.isEmpty)
              Text(l10n.studentAttachmentsEmpty),
            for (final item in state.items)
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(item.fileName),
                subtitle: Text(
                  [
                    if (item.mimeType.isNotEmpty) item.mimeType,
                    if (item.fileSize != null && item.fileSize! > 0)
                      _formatSize(item.fileSize!),
                  ].join(' • '),
                ),
                trailing: IconButton(
                  tooltip: l10n.studentAttachmentsOpen,
                  onPressed: state.openingId == null
                      ? () => context.read<LessonDocumentsCubit>().open(item.id)
                      : null,
                  icon: state.openingId == item.id
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded),
                ),
              ),
            TextButton.icon(
              onPressed: state.openingId == null
                  ? () => context.read<LessonDocumentsCubit>().load()
                  : null,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.studentAttachmentsRefresh),
            ),
          ],
        );
      },
    );
  }
}

// Byte sang B/KB/MB dễ đọc
String _formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
