import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_metadata_cubit.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';

import 'course_form_widgets.dart';
import 'course_tag_picker.dart';

class CourseMetadataEditor extends StatefulWidget {
  const CourseMetadataEditor({super.key, required this.api, this.course});
  final TeacherApi api;
  final Map<String, dynamic>? course;
  @override
  State<CourseMetadataEditor> createState() => _CourseMetadataEditorState();
}

class _CourseMetadataEditorState extends State<CourseMetadataEditor> {
  final Map<String, TextEditingController> _inputs = {};
  late List<Map<String, dynamic>> _tags = teacherList(widget.course?['tags']);
  late bool _free = widget.course?['is_free'] == true;
  late bool _sequential = widget.course?['sequential'] == true;
  late String _level = widget.course?['level']?.toString() ?? 'beginner';
  // delivery_mode: chỉ khoá cohort mới tạo được lớp
  late String _deliveryMode =
      widget.course?['delivery_mode']?.toString() == 'cohort'
      ? 'cohort'
      : 'self_paced';
  late String? _category = widget.course?['category_id']?.toString();
  // Danh mục tải qua cubit; trường form giữ setState cục bộ
  late final _cubit = TeacherCourseMetadataCubit(
    courses: teacherRepo<TeacherCourseRepository>(
      widget.api,
      TeacherCourseRepositoryImpl.new,
    ),
    courseId: widget.course?['id']?.toString(),
  )..load();
  TextEditingController _field(String key, {String fallback = ''}) =>
      _inputs.putIfAbsent(key, () {
        final value = widget.course?[key];
        return TextEditingController(
          text: value is List
              ? value.join('\n')
              : value?.toString() ?? fallback,
        );
      });
  @override
  void dispose() {
    _cubit.close();
    for (final input in _inputs.values) {
      input.dispose();
    }
    super.dispose();
  }

  String? _url(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final uri = Uri.tryParse(value!.trim());
    return uri != null &&
            ['http', 'https'].contains(uri.scheme) &&
            uri.host.isNotEmpty
        ? null
        : AppLocalizations.of(context)!.teacherCourseUrlInvalid;
  }

  Future<void> _pickDiscountEnd(
    FormFieldState<String> field, {
    bool timeOnly = false,
  }) async {
    final current =
        DateTime.tryParse(_field('discount_expires_at').text)?.toLocal() ??
        DateTime.now();
    DateTime next;
    if (timeOnly) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(current),
      );
      if (time == null || !mounted) return;
      next = DateTime(
        current.year,
        current.month,
        current.day,
        time.hour,
        time.minute,
      );
    } else {
      final date = await showDatePicker(
        context: context,
        initialDate: current,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );
      if (date == null || !mounted) return;
      next = DateTime(
        date.year,
        date.month,
        date.day,
        current.hour,
        current.minute,
      );
    }
    final value = next.toUtc().toIso8601String();
    setState(() => _field('discount_expires_at').text = value);
    field.didChange(value);
  }

  Future<ApiResult<dynamic>> _save() async {
    final payload = <String, dynamic>{
      for (final key in [
        'title',
        'short_description',
        'description',
        'thumbnail_url',
        'preview_video_url',
        'language',
      ])
        key: _field(key).text.trim(),
      for (final key in ['requirements', 'objectives', 'target_audience'])
        key: _field(key).text
            .split('\n')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
      'tag_ids': _tags.map((tag) => tag['id']).toList(),
      'level': _level, 'is_free': _free,
      'delivery_mode': _deliveryMode,
      'price': _free ? 0 : double.parse(_field('price').text.trim()),
      'discount_price': _free || _field('discount_price').text.trim().isEmpty
          ? null
          : double.parse(_field('discount_price').text.trim()),
      if (_category != null) 'category_id': _category,
      if (_field('discount_expires_at').text.trim().isNotEmpty)
        'discount_expires_at': DateTime.parse(
          _field('discount_expires_at').text.trim(),
        ).toUtc().toIso8601String(),
      // The backend only accepts progression settings on UpdateCourseDTO.
      if (widget.course != null) 'sequential': _sequential,
      if (widget.course != null)
        'min_video_pct': int.parse(
          _field('min_video_pct', fallback: '80').text,
        ),
    };
    return _cubit.save(payload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseFormPage(
      title: widget.course == null
          ? l10n.teacherCourseCreateTitle
          : l10n.teacherCourseEditTitle,
      onSave: _save,
      fields: [
        TeacherSectionTitle(title: l10n.teacherCourseSectionContent),
        courseField(
          _field('title'),
          l10n.teacherCourseFieldTitle,
          validator: (v) => (v ?? '').trim().length < 2 || v!.length > 255
              ? l10n.teacherCourseTitleLength
              : null,
        ),
        courseField(
          _field('short_description'),
          l10n.teacherCourseFieldShortDescription,
          lines: 2,
        ),
        courseField(
          _field('description'),
          l10n.teacherCourseFieldDescription,
          required: true,
          lines: 5,
        ),
        for (final item in {
          'objectives': l10n.teacherCourseFieldObjectives,
          'requirements': l10n.teacherCourseFieldRequirements,
          'target_audience': l10n.teacherCourseFieldAudience,
        }.entries)
          courseField(
            _field(item.key),
            item.value,
            lines: 2,
            helper: l10n.teacherCourseOnePerLine,
          ),
        DropdownButtonFormField<String>(
          initialValue: _level,
          decoration: InputDecoration(labelText: l10n.teacherCourseFieldLevel),
          items: [
            DropdownMenuItem(
              value: 'beginner',
              child: Text(l10n.teacherCourseLevelBeginner),
            ),
            DropdownMenuItem(
              value: 'intermediate',
              child: Text(l10n.teacherCourseLevelIntermediate),
            ),
            DropdownMenuItem(
              value: 'advanced',
              child: Text(l10n.teacherCourseLevelAdvanced),
            ),
            DropdownMenuItem(
              value: 'all_levels',
              child: Text(l10n.teacherCourseLevelAll),
            ),
          ],
          onChanged: (v) => setState(() => _level = v!),
        ),
        DropdownButtonFormField<String>(
          initialValue: _deliveryMode,
          decoration: InputDecoration(
            labelText: l10n.teacherCourseFieldDeliveryMode,
            helperText: l10n.teacherCourseDeliveryModeHint,
            helperMaxLines: 3,
          ),
          items: [
            DropdownMenuItem(
              value: 'self_paced',
              child: Text(l10n.courseDeliverySelfPaced),
            ),
            DropdownMenuItem(
              value: 'cohort',
              child: Text(l10n.courseDeliveryCohort),
            ),
          ],
          onChanged: (v) => setState(() => _deliveryMode = v!),
        ),
        courseField(
          _field('language', fallback: 'vi'),
          l10n.teacherCourseFieldLanguage,
          required: true,
          validator: (v) => (v ?? '').isEmpty || v!.length > 10
              ? l10n.teacherCourseLanguageLength
              : null,
        ),
        BlocBuilder<
          TeacherCourseMetadataCubit,
          TeacherLoadState<List<Map<String, dynamic>>>
        >(
          bloc: _cubit,
          builder: (context, state) {
            if (state.status == TeacherLoadStatus.failure &&
                state.failure != null) {
              return TeacherErrorView(
                failure: state.failure,
                onRetry: _cubit.load,
              );
            }
            final values = state.data ?? const <Map<String, dynamic>>[];
            return DropdownButtonFormField<String>(
              initialValue: values.any((c) => c['id'] == _category)
                  ? _category
                  : null,
              decoration: InputDecoration(
                labelText: l10n.teacherCourseFieldCategory,
              ),
              items: values
                  .map(
                    (c) => DropdownMenuItem(
                      value: '${c['id']}',
                      child: Text('${c['name']}'),
                    ),
                  )
                  .toList(),
              onChanged: state.hasData
                  ? (v) => setState(() => _category = v)
                  : null,
            );
          },
        ),
        FormField<List<Map<String, dynamic>>>(
          initialValue: _tags,
          builder: (field) => Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final tag in _tags)
                InputChip(
                  label: Text('${tag['name']}'),
                  onDeleted: () {
                    setState(() => _tags.remove(tag));
                    field.didChange(List.of(_tags));
                  },
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: Text(l10n.teacherCourseTagPick),
                onPressed: () async {
                  final tags = await Navigator.push<List<Map<String, dynamic>>>(
                    context,
                    teacherRoute(
                      context,
                      builder: (_) =>
                          CourseTagPicker(api: widget.api, initial: _tags),
                    ),
                  );
                  if (tags != null && mounted) {
                    setState(() => _tags = tags);
                    field.didChange(tags);
                  }
                },
              ),
            ],
          ),
        ),
        TeacherSectionTitle(title: l10n.teacherCourseSectionMedia),
        courseField(
          _field('thumbnail_url'),
          l10n.teacherCourseFieldThumbnail,
          validator: _url,
          keyboard: TextInputType.url,
        ),
        courseField(
          _field('preview_video_url'),
          l10n.teacherCourseFieldPreviewVideo,
          validator: _url,
          keyboard: TextInputType.url,
        ),
        TeacherSectionTitle(title: l10n.teacherCourseSectionPrice),
        courseSwitch(
          l10n.teacherCourseFieldFree,
          _free,
          (v) => setState(() => _free = v),
        ),
        if (!_free) ...[
          courseField(
            _field('price', fallback: '0'),
            l10n.teacherCourseFieldPrice,
            keyboard: TextInputType.number,
            validator: (v) => teacherCoursePriceError(
              v ?? '',
              l10n: AppLocalizations.of(context),
            ),
          ),
          courseField(
            _field('discount_price'),
            l10n.teacherCourseFieldDiscountPrice,
            keyboard: TextInputType.number,
            helper: l10n.teacherCourseDiscountPriceHelper,
            validator: (v) => (v ?? '').isEmpty
                ? null
                : teacherCoursePriceError(
                    v!,
                    below: double.tryParse(_field('price').text) ?? 0,
                    l10n: AppLocalizations.of(context),
                  ),
          ),
          FormField<String>(
            initialValue: _field('discount_expires_at').text,
            builder: (field) {
              final date = DateTime.tryParse(
                _field('discount_expires_at').text,
              )?.toLocal();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.teacherCourseFieldDiscountEnd),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final timeOnly in [false, true]) ...[
                        if (timeOnly) const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () =>
                                _pickDiscountEnd(field, timeOnly: timeOnly),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: timeOnly
                                    ? l10n.teacherSchedStartTime
                                    : l10n.teacherSchedDate,
                              ),
                              child: Text(
                                date == null
                                    ? '—'
                                    : DateFormat(
                                        timeOnly ? 'HH:mm' : 'dd/MM/yyyy',
                                      ).format(date),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ],
        if (widget.course != null) ...[
          TeacherSectionTitle(title: l10n.teacherCourseSectionLearning),
          courseSwitch(
            l10n.teacherCourseFieldSequential,
            _sequential,
            (v) => setState(() => _sequential = v),
            subtitle: l10n.teacherCourseSequentialHint,
          ),
          courseField(
            _field('min_video_pct', fallback: '80'),
            l10n.teacherCourseFieldMinVideo,
            keyboard: TextInputType.number,
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n != null && n >= 1 && n <= 100
                  ? null
                  : l10n.teacherCourseMinVideoRange;
            },
          ),
        ],
        Text(l10n.teacherCourseSaveNote),
      ],
    );
  }
}
