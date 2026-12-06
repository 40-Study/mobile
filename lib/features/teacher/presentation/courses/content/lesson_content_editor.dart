import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_video_upload_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_preview_banner.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';

import '../course_form_widgets.dart';
import '../exercise_editor_screen.dart';
import '../quiz_editor_screen.dart';
import 'content_resource_picker.dart';

const teacherContentTypes = [
  'article',
  'video',
  'quiz',
  'exercise',
  'livestream',
];

// Nhãn loại nội dung; null khi type lạ từ backend
String? teacherContentName(AppLocalizations l10n, String? type) =>
    switch (type) {
      'article' => l10n.teacherContentArticle,
      'video' => l10n.teacherContentVideo,
      'quiz' => l10n.teacherContentQuiz,
      'exercise' => l10n.teacherContentExercise,
      'livestream' => l10n.teacherContentLivestream,
      _ => null,
    };

IconData teacherContentIcon(String? type) => switch (type) {
  'video' => Icons.play_circle_outline,
  'article' => Icons.article_outlined,
  'quiz' => Icons.fact_check_outlined,
  'exercise' => Icons.code,
  'livestream' => Icons.sensors,
  _ => Icons.attach_file,
};

// Mô tả ngắn từng loại ở sheet "Thêm nội dung"
String? teacherContentHint(AppLocalizations l10n, String? type) =>
    switch (type) {
      'article' => l10n.teacherContentArticleHint,
      'video' => l10n.teacherContentVideoHint,
      'quiz' => l10n.teacherContentQuizHint,
      'exercise' => l10n.teacherContentExerciseHint,
      'livestream' => l10n.teacherContentLivestreamHint,
      _ => null,
    };

class TeacherLessonContentEditor extends StatefulWidget {
  const TeacherLessonContentEditor({
    required this.api,
    required this.courseId,
    required this.lessonId,
    required this.type,
    required this.order,
    this.initial,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  final String type;
  final int order;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherLessonContentEditor> createState() =>
      _TeacherLessonContentEditorState();
}

class _TeacherLessonContentEditorState
    extends State<TeacherLessonContentEditor> {
  late final _title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final _url = TextEditingController(
    text: widget.initial?['video_upload_id'] == null
        ? (widget.initial?['video_url']?.toString())
        : '/api/hls/${widget.initial!['video_upload_id']}/master.m3u8',
  );
  late final _subtitle = TextEditingController(
    text: widget.initial?['subtitle_url']?.toString(),
  );
  late final _duration = TextEditingController(
    text: '${widget.initial?['duration'] ?? 0}',
  );
  late final _resource = TextEditingController(
    text: widget.initial?['${widget.type}_id']?.toString(),
  );
  late bool _mandatory = widget.initial?['is_mandatory'] == true;
  final _resourceField = GlobalKey<FormFieldState<String>>();
  String? _resourceTitle;
  @override
  void dispose() {
    for (final c in [_title, _url, _subtitle, _duration, _resource]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _resourceEditor() async {
    final id = _resource.text.trim();
    final page = widget.type == 'quiz'
        ? TeacherQuizEditorScreen(
            api: widget.api,
            courseId: widget.courseId,
            lessonId: widget.lessonId,
            quizId: id.isEmpty ? null : id,
          )
        : TeacherExerciseEditorScreen(
            api: widget.api,
            exerciseId: id.isEmpty ? null : id,
          );
    final result = await Navigator.push<dynamic>(
      context,
      teacherRoute(context, builder: (_) => page),
    );
    if (result != null && mounted) {
      final resource = teacherMap(result);
      // Quiz / bài code vừa bị xoá trong màn soạn → bỏ liên kết cũ.
      if (resource['deleted'] != null &&
          '${resource['deleted']}' == _resource.text.trim()) {
        setState(() {
          _resource.clear();
          _resourceTitle = null;
        });
        _resourceField.currentState?.didChange('');
        return;
      }
      if (resource['id'] != null) {
        setState(() {
          _resource.text = '${resource['id']}';
          _resourceTitle = resource['title']?.toString();
        });
        _resourceField.currentState?.didChange(_resource.text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeName = '${teacherContentName(l10n, widget.type)}';
    return CourseFormPage(
      title: widget.initial == null
          ? l10n.teacherContentAddTitle(typeName)
          : l10n.teacherContentEditTitle(typeName),
      fields: [
        courseField(_title, l10n.teacherContentFieldTitle, required: true),
        if (widget.type == 'video') ...[
          OutlinedButton.icon(
            onPressed: () => Navigator.push<dynamic>(
              context,
              teacherRoute(
                context,
                builder: (_) => TeacherVideoUploadScreen(
                  api: widget.api,
                  courseId: widget.courseId,
                  onUploaded: (upload) {
                    if (upload['upload_id'] == null || !mounted) return;
                    setState(() {
                      _url.text = '/api/hls/${upload['upload_id']}/master.m3u8';
                      if (upload['duration'] is num) {
                        _duration.text =
                            '${(upload['duration'] as num).round()}';
                      }
                    });
                  },
                ),
              ),
            ),
            icon: const Icon(Icons.upload_file),
            label: Text(l10n.teacherContentUploadVideo),
          ),

          courseField(
            _url,
            l10n.teacherContentFieldVideoUrl,
            required: true,
            keyboard: TextInputType.url,
            helper: l10n.teacherContentVideoUrlHelper,
          ),
          courseField(
            _subtitle,
            l10n.teacherContentFieldSubtitle,
            keyboard: TextInputType.url,
            helper: l10n.teacherContentSubtitleHelper,
          ),
          courseField(
            _duration,
            l10n.teacherContentFieldDuration,
            keyboard: TextInputType.number,
            validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0
                ? l10n.teacherContentDurationError
                : null,
          ),
        ],
        if (['quiz', 'exercise'].contains(widget.type)) ...[
          FormField<String>(
            key: _resourceField,
            initialValue: _resource.text,
            validator: (_) => _resource.text.isEmpty
                ? l10n.teacherContentResourceRequired
                : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _resource.text.isEmpty
                      ? l10n.teacherContentResourceNone
                      : _resourceTitle ?? l10n.teacherContentResourceSelected,
                ),
                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final selection =
                        await Navigator.push<Map<String, dynamic>>(
                          context,
                          teacherRoute(
                            context,
                            builder: (_) => TeacherContentResourcePicker(
                              api: widget.api,
                              type: widget.type,
                              lessonId: widget.lessonId,
                            ),
                          ),
                        );
                    if (selection != null && mounted) {
                      setState(() {
                        _resource.text = '${selection['id']}';
                        _resourceTitle = '${selection['title']}';
                      });
                      field.didChange(_resource.text);
                    }
                  },
                  icon: const Icon(Icons.library_books_outlined),
                  label: Text(l10n.teacherContentPickLibrary),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _resourceEditor,
            icon: const Icon(Icons.edit_note),
            label: Text(
              _resource.text.isEmpty
                  ? l10n.teacherContentAuthorNew
                  : l10n.teacherContentEditSelected,
            ),
          ),
          Text(l10n.teacherContentAttachNote),
        ],
        if (widget.type == 'livestream')
          Text(l10n.teacherContentLivestreamNote),
        courseSwitch(
          l10n.teacherContentFieldMandatory,
          _mandatory,
          (v) => setState(() => _mandatory = v),
        ),
      ],
      onSave: () {
        final data = <String, dynamic>{
          if (widget.initial == null) 'type': widget.type,
          'title': _title.text.trim(),
          'is_mandatory': _mandatory,
          if (widget.initial == null) 'display_order': widget.order,
          if (widget.type == 'video') ...{
            'video_url': _url.text.trim(),
            'duration': int.parse(_duration.text),
            'subtitle_url': _subtitle.text.trim(),
          },
          if (['quiz', 'exercise'].contains(widget.type))
            '${widget.type}_id': _resource.text.trim(),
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
