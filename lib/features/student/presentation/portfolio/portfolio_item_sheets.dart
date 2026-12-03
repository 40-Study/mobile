import 'package:flutter/material.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

List<String> _split(String raw, Pattern by) => [
  for (final part in raw.split(by))
    if (part.trim().isNotEmpty) part.trim(),
];

/// Form con thêm/sửa dự án; trả null khi huỷ.
Future<PortfolioProject?> showProjectSheet(
  BuildContext context, {
  PortfolioProject? initial,
}) {
  final l10n = AppLocalizations.of(context)!;
  return _showForm<PortfolioProject>(
    context,
    title: initial == null
        ? l10n.studentPortfolioAddProject
        : l10n.studentPortfolioEditProject,
    fields: [
      _Field(l10n.studentPortfolioProjectTitle, initial?.title ?? ''),
      _Field(l10n.studentPortfolioProjectRole, initial?.role ?? ''),
      _Field(
        l10n.studentPortfolioProjectTech,
        initial?.techStack.join(', ') ?? '',
      ),
      _Field(
        l10n.studentPortfolioProjectHighlights,
        initial?.highlights.join('\n') ?? '',
        multiline: true,
      ),
    ],
    build: (v) => PortfolioProject(
      title: v[0],
      role: v[1],
      techStack: _split(v[2], ','),
      highlights: _split(v[3], '\n'),
      source: initial?.source ?? '',
    ),
  );
}

/// Form con thêm/sửa kinh nghiệm (`achievements`).
Future<PortfolioAchievement?> showExperienceSheet(
  BuildContext context, {
  PortfolioAchievement? initial,
}) {
  final l10n = AppLocalizations.of(context)!;
  return _showForm<PortfolioAchievement>(
    context,
    title: initial == null
        ? l10n.studentPortfolioAddExperience
        : l10n.studentPortfolioEditExperience,
    fields: [
      _Field(l10n.studentPortfolioExperienceTitle, initial?.title ?? ''),
      _Field(
        l10n.studentPortfolioExperienceDetail,
        initial?.detail ?? '',
        multiline: true,
      ),
    ],
    build: (v) => PortfolioAchievement(title: v[0], detail: v[1]),
  );
}

class _Field {
  const _Field(this.label, this.value, {this.multiline = false});

  final String label;
  final String value;
  final bool multiline;
}

Future<T?> _showForm<T>(
  BuildContext context, {
  required String title,
  required List<_Field> fields,
  required T Function(List<String> values) build,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _FormSheet<T>(title: title, fields: fields, build: build),
);

/// Trường đầu tiên bắt buộc (tên), các trường khác tuỳ chọn.
class _FormSheet<T> extends StatefulWidget {
  const _FormSheet({
    required this.title,
    required this.fields,
    required this.build,
  });

  final String title;
  final List<_Field> fields;
  final T Function(List<String> values) build;

  @override
  State<_FormSheet<T>> createState() => _FormSheetState<T>();
}

class _FormSheetState<T> extends State<_FormSheet<T>> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.value),
  ];
  bool _showError = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (_controllers.first.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(
      context,
    ).pop(widget.build([for (final c in _controllers) c.text.trim()]));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: tt.titleLarge),
            AppSpacing.vGap12,
            for (final (i, field) in widget.fields.indexed) ...[
              TextField(
                key: Key('portfolio-form-$i'),
                controller: _controllers[i],
                autofocus: i == 0,
                minLines: field.multiline ? 2 : 1,
                maxLines: field.multiline ? 6 : 1,
                textInputAction: field.multiline
                    ? TextInputAction.newline
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: field.label,
                  hintText: i == 0 ? null : l10n.studentPortfolioOptional,
                  errorText: i == 0 && _showError
                      ? l10n.studentPortfolioFieldRequired
                      : null,
                ),
              ),
              AppSpacing.vGap12,
            ],
            AppButton(
              key: const Key('portfolio-form-save'),
              label: l10n.save,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
