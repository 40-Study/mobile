import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_editor_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherClassEditor extends StatelessWidget {
  const TeacherClassEditor({super.key, required this.api, this.classData});
  final TeacherApi api;
  final TeacherClassData? classData;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherClassEditorCubit(
      classes: teacherRepo<TeacherClassRepository>(
        api,
        TeacherClassRepositoryImpl.new,
      ),
      classId: classData?.id,
    ),
    child: _TeacherClassEditorForm(editor: this),
  );
}

class _TeacherClassEditorForm extends StatefulWidget {
  const _TeacherClassEditorForm({required this.editor});
  final TeacherClassEditor editor;
  @override
  State<_TeacherClassEditorForm> createState() =>
      _TeacherClassEditorFormState();
}

class _TeacherClassEditorFormState extends State<_TeacherClassEditorForm> {
  TeacherClassEditor get _editor => widget.editor;
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _max;
  late String _status;
  DateTime? _start, _end;
  String? _roomId;
  bool _roomChanged = false;
  bool _dirty = false;

  /// Lỗi kiểm tra tại chỗ (ngày kết thúc trước ngày bắt đầu).
  String? _dateError;
  bool get _saving => context.read<TeacherClassEditorCubit>().state.saving;
  @override
  void initState() {
    super.initState();
    final json = _editor.classData?.json;
    _name = TextEditingController(text: json?['name']?.toString());
    _description = TextEditingController(
      text: json?['description']?.toString(),
    );
    _max = TextEditingController(text: json?['max_students']?.toString());
    _status = json?['status']?.toString() ?? 'draft';
    _roomId = json?['room_id']?.toString();
    _start = DateTime.tryParse('${json?['start_date']}')?.toLocal();
    _end = DateTime.tryParse('${json?['end_date']}')?.toLocal();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if (_start != null && _end != null && _end!.isBefore(_start!)) {
      setState(() => _dateError = l10n.teacherClassDateInvalid);
      return;
    }
    setState(() => _dateError = null);
    final editing = _editor.classData != null;
    await context.read<TeacherClassEditorCubit>().save(
      TeacherClassInput(
        name: _name.text,
        description: _description.text,
        maxStudents: _max.text.trim().isEmpty ? null : int.parse(_max.text),
        startDate: _start,
        endDate: _end,
        roomChanged: _roomChanged,
        roomId: _roomId,
        status: editing ? _status : null,
      ),
    );
  }

  void _onSaved() {
    setState(() => _dirty = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, true);
    });
  }

  Future<void> _leave() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final discard = await teacherConfirmSheet(
      context,
      title: l10n.teacherClassEditorUnsavedTitle,
      message: l10n.teacherDiscardChangesPrompt,
      confirmLabel: l10n.teacherDiscardChanges,
      cancelLabel: l10n.teacherKeepEditing,
      danger: true,
    );
    if (discard && mounted) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  Future<void> _pick(bool start) async {
    final current = start ? _start : _end;
    final day = await showDatePicker(
      context: context,
      initialDate: current ?? _start ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (day == null || !mounted) return;
    setState(() {
      if (start) {
        _start = day;
      } else {
        _end = day;
      }
      _dirty = true;
    });
  }

  Widget _dateField(String label, DateTime? value, bool start) => InkWell(
    onTap: _saving ? null : () => _pick(start),
    child: InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined),
      ),
      child: Text(value == null ? '' : DateFormat('dd/MM/yyyy').format(value)),
    ),
  );

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TeacherClassEditorCubit, TeacherClassEditorState>(
        listenWhen: (a, b) => !a.submit.isSuccess && b.submit.isSuccess,
        listener: (context, state) => _onSaved(),
        builder: _content,
      );

  String? _errorText(TeacherClassEditorState state, AppLocalizations l10n) {
    if (_dateError != null) return _dateError;
    if (state.noPermission) {
      return l10n.teacherSaveFailed(l10n.teacherClassNoEditPermission);
    }
    final failure = state.submit.failure;
    if (failure == null) return null;
    return l10n.teacherSaveFailed(teacherFailureMessage(failure, l10n: l10n));
  }

  Widget _content(BuildContext context, TeacherClassEditorState state) {
    final l10n = AppLocalizations.of(context)!;
    final saving = state.saving;
    final error = _errorText(state, l10n);
    return PopScope(
      canPop: !_dirty && !saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _editor.classData == null
                ? l10n.teacherClassCreatePersonal
                : l10n.teacherClassEditTitle,
          ),
        ),
        body: Form(
          key: _form,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (_editor.classData == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Text(
                    l10n.teacherClassEditorDraftNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              TextFormField(
                controller: _name,
                enabled: !saving,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: l10n.teacherClassFieldName,
                ),
                validator: (value) => (value?.trim().length ?? 0) < 2
                    ? l10n.teacherClassFieldNameInvalid
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _description,
                enabled: !saving,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.teacherClassFieldDescription,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _max,
                enabled: !saving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.teacherClassFieldMaxStudents,
                ),
                validator: (value) =>
                    value == null ||
                        value.isEmpty ||
                        (int.tryParse(value) ?? 0) > 0
                    ? null
                    : l10n.teacherClassFieldMaxStudentsInvalid,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _dateField(l10n.teacherClassStart, _start, true),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _dateField(l10n.teacherClassEnd, _end, false),
                  ),
                ],
              ),
              if (_editor.classData?.organizationId != null) ...[
                const SizedBox(height: AppSpacing.md),
                TeacherRoomPicker(
                  api: _editor.api,
                  organizationId: _editor.classData!.organizationId!,
                  roomId: _roomId,
                  enabled: !saving,
                  onChanged: (id) => setState(() {
                    _roomId = id;
                    _roomChanged = true;
                    _dirty = true;
                  }),
                ),
              ],
              if (_editor.classData != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.status,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final s in ['draft', 'active', 'archived'])
                      ChoiceChip(
                        label: Text(teacherStatus(s, l10n: l10n)),
                        selected: _status == s,
                        onSelected: saving
                            ? null
                            : (_) => setState(() {
                                _status = s;
                                _dirty = true;
                              }),
                      ),
                  ],
                ),
                if (_status == 'archived')
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.teacherClassArchiveNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              onPressed: saving ? null : _save,
              child: Text(saving ? l10n.teacherSaving : l10n.teacherClassSave),
            ),
          ),
        ),
      ),
    );
  }
}
