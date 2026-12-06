import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contest_editor_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/courses/quiz_editor_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

class TeacherContestEditor extends StatelessWidget {
  const TeacherContestEditor({super.key, this.api, this.initial});
  final TeacherApi? api;
  final Map<String, dynamic>? initial;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherContestEditorCubit(
      contests: teacherRepo<TeacherContestRepository>(
        api,
        TeacherContestRepositoryImpl.new,
      ),
    ),
    child: _TeacherContestEditorView(api: api, initial: initial),
  );
}

class _TeacherContestEditorView extends StatefulWidget {
  const _TeacherContestEditorView({this.api, this.initial});
  final TeacherApi? api;
  final Map<String, dynamic>? initial;
  @override
  State<_TeacherContestEditorView> createState() =>
      _TeacherContestEditorState();
}

class _TeacherContestEditorState extends State<_TeacherContestEditorView> {
  // Trình soạn quiz nhận TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final _repo = teacherRepo<TeacherContestRepository>(
    widget.api,
    TeacherContestRepositoryImpl.new,
  );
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
  // Lỗi kiểm ở client (giờ/quiz); lỗi BE nằm trong state cubit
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
    final cubit = context.read<TeacherContestEditorCubit>();
    if (cubit.state.isSubmitting || !form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if (quiz == null ||
        !end.isAfter(start) ||
        end.difference(start).inMinutes < int.parse(duration.text)) {
      setState(() => error = l10n.teacherContestEditorTimeInvalid);
      return;
    }
    setState(() => error = null);
    final saved = await cubit.save(
      TeacherContestInput(
        title: title.text,
        description: description.text,
        quizId: quiz!,
        start: start,
        end: end,
        durationMinutes: int.parse(duration.text),
        maxParticipants: int.parse(capacity.text),
        isPublic: isPublic,
        initial: widget.initial,
      ),
    );
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final submit = context.watch<TeacherContestEditorCubit>().state;
    final saving = submit.isSubmitting;
    final serverFailure = submit.status == TeacherSubmitStatus.failure
        ? submit.failure
        : null;
    final error =
        this.error ??
        (serverFailure == null
            ? null
            : teacherFailureMessage(serverFailure, l10n: l10n));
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
            TeacherFetchView<List<Map<String, dynamic>>>(
              fetch: _repo.quizOptions,
              builder: (context, options) {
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
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
