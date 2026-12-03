import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/presentation/courses/quiz_editor_screen.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherContestEditor extends StatefulWidget {
  const TeacherContestEditor({super.key, this.api, this.initial});
  final TeacherApi? api;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherContestEditor> createState() => _TeacherContestEditorState();
}

class _TeacherContestEditorState extends State<TeacherContestEditor> {
  late final api = widget.api ?? TeacherApi();
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final description = TextEditingController(
    text: widget.initial?['description']?.toString(),
  );
  late final duration = TextEditingController(
    text: '${widget.initial?['duration_minutes'] ?? 60}',
  );
  late final capacity = TextEditingController(
    text: '${widget.initial?['max_participants'] ?? 0}',
  );
  late DateTime start =
      DateTime.tryParse('${widget.initial?['start_time']}')?.toLocal() ??
      DateTime.now().add(const Duration(days: 1));
  late DateTime end =
      DateTime.tryParse('${widget.initial?['end_time']}')?.toLocal() ??
      start.add(const Duration(hours: 2));
  late String? quiz = teacherMap(widget.initial?['quiz'])['id']?.toString();
  late bool isPublic = widget.initial?['is_public'] == true;
  bool saving = false;
  String? error;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    duration.dispose();
    capacity.dispose();
    super.dispose();
  }

  Future<void> pick(bool beginning, {required bool dateOnly}) async {
    final current = beginning ? start : end;
    DateTime? value;
    if (dateOnly) {
      final date = await showDatePicker(
        context: context,
        initialDate: current,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );
      if (date != null)
        value = DateTime(
          date.year,
          date.month,
          date.day,
          current.hour,
          current.minute,
        );
    } else {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(current),
      );
      if (time != null)
        value = DateTime(
          current.year,
          current.month,
          current.day,
          time.hour,
          time.minute,
        );
    }
    if (value != null && mounted)
      setState(() {
        if (beginning) {
          start = value!;
        } else {
          end = value!;
        }
      });
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if (quiz == null ||
        !end.isAfter(start) ||
        end.difference(start).inMinutes < int.parse(duration.text)) {
      setState(() => error = l10n.teacherContestEditorTimeInvalid);
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final body = {
        'title': title.text.trim(),
        'description': description.text.trim(),
        'quiz_id': quiz,
        'start_time': start.toUtc().toIso8601String(),
        'end_time': end.toUtc().toIso8601String(),
        'duration_minutes': int.parse(duration.text),
        'max_participants': int.parse(capacity.text),
        'is_public': isPublic,
        // Giữ banner cũ: backend update ghi đè cả field rỗng
        if ('${widget.initial?['banner_url'] ?? ''}'.isNotEmpty)
          'banner_url': widget.initial!['banner_url'],
        if (widget.initial?['course_id'] != null)
          'course_id': widget.initial!['course_id'],
        if (widget.initial?['certificate_min_percentage'] != null)
          'certificate_min_percentage':
              widget.initial!['certificate_min_percentage'],
        if (widget.initial?['prizes'] != null)
          'prizes': (widget.initial!['prizes'] as List)
              .map(
                (p) => {
                  'rank_from': p['rank_from'],
                  'rank_to': p['rank_to'],
                  'grant_certificate': p['grant_certificate'],
                  'voucher_id': p['voucher']?['id'],
                },
              )
              .toList(),
      };
      if (widget.initial == null) {
        await api.post('/contests', data: body);
      } else {
        await api.put('/contests/${widget.initial!['id']}', data: body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => error = teacherErrorMessage(e, l10n: l10n));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null
              ? l10n.teacherContestsCreate
              : l10n.teacherContestEditTitle,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: FilledButton(
            onPressed: saving ? null : save,
            child: Text(
              saving ? l10n.teacherSaving : l10n.teacherContestSaveDraft,
            ),
          ),
        ),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: AppSpacing.paddingScreenAll,
          children: [
            TextFormField(
              controller: title,
              maxLength: 255,
              decoration: InputDecoration(
                labelText: l10n.teacherContestNameLabel,
              ),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? l10n.teacherMinTwoChars : null,
            ),
            TextFormField(
              controller: description,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l10n.teacherContestDescriptionLabel,
              ),
            ),
            TeacherAsyncView<dynamic>(
              load: () => api.get('/contests/manage/quiz-options'),
              builder: (context, raw) {
                final options = teacherList(raw, keys: const ['quizzes']);
                return DropdownButtonFormField<String>(
                  initialValue: options.any((e) => '${e['id']}' == quiz)
                      ? quiz
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.teacherContestQuizLabel,
                  ),
                  items: options
                      .map(
                        (e) => DropdownMenuItem(
                          value: '${e['id']}',
                          child: Text(
                            l10n.teacherContestQuizOption(
                              '${e['title']}',
                              '${e['question_count']}',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: saving
                      ? null
                      : (value) => setState(() => quiz = value),
                );
              },
            ),
            if (quiz != null)
              AppListRow(
                title: l10n.teacherQuizEditorTitle,
                onTap: saving
                    ? null
                    : () => teacherPush<dynamic>(
                        context,
                        TeacherQuizEditorScreen(
                          api: api,
                          courseId: '${widget.initial?['course_id'] ?? ''}',
                          lessonId: '',
                          quizId: quiz,
                        ),
                      ),
              ),
            for (final beginning in [true, false]) ...[
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: Text(
                  beginning
                      ? l10n.teacherScheduleStart
                      : l10n.teacherScheduleEnd,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: AppListRow(
                      title: l10n.teacherSchedDate,
                      subtitle: DateFormat(
                        'dd/MM/yyyy',
                      ).format(beginning ? start : end),
                      onTap: saving
                          ? null
                          : () => pick(beginning, dateOnly: true),
                    ),
                  ),
                  Expanded(
                    child: AppListRow(
                      title: l10n.teacherSchedStartTime,
                      subtitle: DateFormat(
                        'HH:mm',
                      ).format(beginning ? start : end),
                      onTap: saving
                          ? null
                          : () => pick(beginning, dateOnly: false),
                    ),
                  ),
                ],
              ),
            ],
            TextFormField(
              controller: duration,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.teacherContestDurationLabel,
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 || n > 600
                    ? l10n.teacherContestDurationRange
                    : null;
              },
            ),
            TextFormField(
              controller: capacity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.teacherContestCapacityLabel,
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 0 || n > 100000
                    ? l10n.teacherContestCapacityRange
                    : null;
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.teacherContestPublic),
              value: isPublic,
              onChanged: saving ? null : (v) => setState(() => isPublic = v),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
