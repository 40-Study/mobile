import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_preview_banner.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/section_header.dart';

export 'teacher_preview_banner.dart' show teacherRoute;

Future<T?> teacherPush<T>(BuildContext context, Widget screen) => Navigator.of(
  context,
).push<T>(teacherRoute<T>(context, builder: (_) => screen));

String teacherDisplayDate(dynamic value) {
  final date = DateTime.tryParse('$value')?.toLocal();
  return date == null ? '—' : DateFormat('dd/MM/yyyy · HH:mm').format(date);
}

class TeacherSectionTitle extends StatelessWidget {
  const TeacherSectionTitle({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(child: SectionHeader(title: title)),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class TeacherErrorView extends StatelessWidget {
  const TeacherErrorView({
    super.key,
    this.error,
    this.failure,
    required this.onRetry,
  }) : assert(error != null || failure != null);

  /// Exception thô (luồng cũ, dịch qua [teacherErrorMessage]).
  final Object? error;

  /// Lỗi từ repository (ưu tiên hơn [error]).
  final Failure? failure;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    final text = failure != null
        ? teacherFailureMessage(failure, l10n: l10n)
        : teacherErrorMessage(error ?? Object(), l10n: l10n);

    return _buildBody(context, text);
  }

  Widget _buildBody(BuildContext context, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    ),
  );
}

class TeacherListPlaceholder extends StatelessWidget {
  const TeacherListPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.teacherLoadingContent,
    child: ExcludeSemantics(
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 24),
        itemBuilder: (context, index) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FractionallySizedBox(
              widthFactor: .72,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const SizedBox(height: 18),
              ),
            ),
            const SizedBox(height: 12),
            FractionallySizedBox(
              widthFactor: .45,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainer,
                child: const SizedBox(height: 12),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
