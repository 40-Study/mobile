import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/article_html.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import '../course_form_widgets.dart';
import 'article_preview.dart';

/// Soạn nội dung type=article: tiêu đề + thân HTML có thanh định dạng,
/// segmented Soạn / Xem trước. Lưu qua API nội dung bài học.
class TeacherArticleEditorScreen extends StatefulWidget {
  const TeacherArticleEditorScreen({
    super.key,
    required this.api,
    required this.lessonId,
    required this.order,
    this.initial,
  });
  final TeacherApi api;
  final String lessonId;
  final int order;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherArticleEditorScreen> createState() =>
      _TeacherArticleEditorScreenState();
}

class _TeacherArticleEditorScreenState
    extends State<TeacherArticleEditorScreen> {
  late final _title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final _body = TextEditingController(
    text: widget.initial?['article_body']?.toString(),
  );
  late bool _mandatory = widget.initial?['is_mandatory'] == true;
  bool _preview = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<String?> _askUrl(String title) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(hintText: 'https://'),
            validator: (v) => teacherArticleUrlValid(v ?? '')
                ? null
                : l10n.teacherArticleUrlInvalid,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: Text(l10n.teacherArticleInsert),
          ),
        ],
      ),
    );
    controller.dispose();
    return url;
  }

  Future<void> _format(TeacherArticleFormat format) async {
    final l10n = AppLocalizations.of(context)!;
    var url = '';
    if (format == TeacherArticleFormat.link ||
        format == TeacherArticleFormat.image) {
      final value = await _askUrl(
        format == TeacherArticleFormat.link
            ? l10n.teacherArticleLink
            : l10n.teacherArticleImage,
      );
      if (value == null || !mounted) return;
      url = value;
    }
    final sel = _body.selection;
    final (text, start, end) = teacherArticleApply(
      _body.text,
      sel.isValid ? sel.start : -1,
      sel.isValid ? sel.end : -1,
      format,
      url: url,
    );
    _body.value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: start, extentOffset: end),
    );
  }

  Widget _toolbar(AppLocalizations l10n) {
    final tools = [
      (TeacherArticleFormat.bold, Icons.format_bold, l10n.teacherArticleBold),
      (
        TeacherArticleFormat.italic,
        Icons.format_italic,
        l10n.teacherArticleItalic,
      ),
      (TeacherArticleFormat.heading, Icons.title, l10n.teacherArticleHeading),
      (
        TeacherArticleFormat.bullets,
        Icons.format_list_bulleted,
        l10n.teacherArticleBullets,
      ),
      (
        TeacherArticleFormat.numbers,
        Icons.format_list_numbered,
        l10n.teacherArticleNumbers,
      ),
      (TeacherArticleFormat.link, Icons.link, l10n.teacherArticleLink),
      (
        TeacherArticleFormat.image,
        Icons.image_outlined,
        l10n.teacherArticleImage,
      ),
      (TeacherArticleFormat.code, Icons.code, l10n.teacherArticleCode),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (format, icon, label) in tools)
            IconButton(
              key: Key('teacher_article_${format.name}'),
              tooltip: label,
              icon: Icon(icon),
              onPressed: () => _format(format),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeName = l10n.teacherContentArticle;
    return CourseFormPage(
      title: widget.initial == null
          ? l10n.teacherContentAddTitle(typeName)
          : l10n.teacherContentEditTitle(typeName),
      fields: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              label: Text(l10n.teacherArticleCompose),
            ),
            ButtonSegment(value: true, label: Text(l10n.teacherArticlePreview)),
          ],
          selected: {_preview},
          showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => _preview = v.first),
        ),
        // Offstage giữ field trong Form để validate cả khi đang xem trước
        Offstage(
          offstage: _preview,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              courseField(
                _title,
                l10n.teacherContentFieldTitle,
                required: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              _toolbar(l10n),
              courseField(
                _body,
                l10n.teacherContentFieldArticle,
                lines: 12,
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l10n.teacherContentArticleRequired
                    : v!.runes.length > 200000
                    ? l10n.teacherContentArticleMax
                    : null,
                helper: l10n.teacherArticleHelper,
              ),
              courseSwitch(
                l10n.teacherContentFieldMandatory,
                _mandatory,
                (v) => setState(() => _mandatory = v),
              ),
            ],
          ),
        ),
        if (_preview)
          TeacherArticlePreview(body: _body.text, title: _title.text),
      ],
      onSave: () {
        final data = <String, dynamic>{
          if (widget.initial == null) 'type': 'article',
          'title': _title.text.trim(),
          'is_mandatory': _mandatory,
          if (widget.initial == null) 'display_order': widget.order,
          'article_body': _body.text,
        };
        return teacherRepo<TeacherCourseContentRepository>(
          widget.api,
          TeacherCourseContentRepositoryImpl.new,
        ).saveLessonContent(
          widget.lessonId,
          data,
          contentId: widget.initial?['id']?.toString(),
        );
      },
    );
  }
}
