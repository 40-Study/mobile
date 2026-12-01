import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đánh dấu subtree đang dùng dữ liệu mẫu (TeacherPreviewApi).
class TeacherPreviewScope extends InheritedWidget {
  const TeacherPreviewScope({
    super.key,
    required this.enabled,
    required super.child,
  });
  final bool enabled;

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TeacherPreviewScope>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(TeacherPreviewScope oldWidget) =>
      enabled != oldWidget.enabled;
}

class TeacherPreviewBanner extends StatelessWidget {
  const TeacherPreviewBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.science_outlined, size: 16, color: scheme.tertiary),
          AppSpacing.hGap8,
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.teacherPreviewBanner,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Route chung cho màn teacher: preview bật thì gắn banner phía trên page.
/// Scope đọc từ context lúc push vì route mới không thừa kế từ shell.
MaterialPageRoute<T> teacherRoute<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final preview = TeacherPreviewScope.of(context);
  return MaterialPageRoute<T>(
    builder: preview
        ? (routeContext) => TeacherPreviewScope(
            enabled: true,
            child: _TeacherPreviewFrame(child: builder(routeContext)),
          )
        : builder,
  );
}

class _TeacherPreviewFrame extends StatelessWidget {
  const _TeacherPreviewFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: Column(
      children: [
        const SafeArea(bottom: false, child: TeacherPreviewBanner()),
        // Banner đã chiếm phần status bar nên page không cần padding top nữa
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    ),
  );
}
