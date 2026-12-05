import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/live/student_live_whiteboard_cubit.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/whiteboard/whiteboard_view.dart';

/// Bảng trắng chỉ xem trong phòng live.
class StudentLiveWhiteboardPanel extends StatelessWidget {
  const StudentLiveWhiteboardPanel({super.key, this.onFullscreen});

  /// Có giá trị → hiện nút mở bảng toàn màn hình
  final VoidCallback? onFullscreen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<StudentLiveWhiteboardCubit, StudentLiveWhiteboardState>(
      builder: (context, state) {
        final failure = state.failure;
        final Widget body = switch (state.status) {
          StudentLiveWhiteboardStatus.initial ||
          StudentLiveWhiteboardStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          StudentLiveWhiteboardStatus.failure => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    failure == null
                        ? l10n.studentLiveWhiteboardError
                        : studentLiveFailureText(l10n, failure),
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: context
                        .read<StudentLiveWhiteboardCubit>()
                        .reload,
                    child: Text(l10n.tryAgainButton),
                  ),
                ],
              ),
            ),
          ),
          StudentLiveWhiteboardStatus.success when state.isEmpty => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.studentLiveWhiteboardEmpty,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          StudentLiveWhiteboardStatus.success => Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: AppRadius.borderMd,
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: ClipRRect(
                borderRadius: AppRadius.borderMd,
                child: WhiteboardView(
                  elements: state.elements,
                  files: state.files,
                  fitTooltip: l10n.studentLiveWhiteboardFit,
                ),
              ),
            ),
          ),
        };
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    state.locked ? Icons.lock_outline : Icons.visibility,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.locked
                          ? l10n.studentLiveWhiteboardLocked
                          : l10n.studentLiveWhiteboardViewOnly,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (onFullscreen != null)
                    IconButton(
                      tooltip: l10n.studentLiveWhiteboardFullscreen,
                      onPressed: onFullscreen,
                      icon: const Icon(Icons.fullscreen),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}
