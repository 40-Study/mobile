import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherClassEditor extends StatefulWidget {
  const TeacherClassEditor({super.key, required this.api, this.classData});
  final TeacherApi api;
  final TeacherClassData? classData;
  @override
  State<TeacherClassEditor> createState() => _TeacherClassEditorState();
}

class _TeacherClassEditorState extends State<TeacherClassEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _max;
  late String _status;
  DateTime? _start, _end;
  String? _roomId;
  bool _roomChanged = false;
  bool _dirty = false;
  bool _saving = false;
  Object? _error;
  @override
  void initState() {
    super.initState();
    final json = widget.classData?.json;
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
      setState(() => _error = l10n.teacherClassDateInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        if (_max.text.trim().isNotEmpty) 'max_students': int.parse(_max.text),
        if (_start != null) 'start_date': teacherDate(_start!),
        if (_end != null) 'end_date': teacherDate(_end!),
        ...teacherRoomUpdate(
          changed: _roomChanged,
          roomId: _roomId,
          creating: widget.classData == null,
        ),
      };
      if (widget.classData == null) {
        await widget.api.post('/classes', data: data);
      } else {
        final detail = TeacherClassData(
          teacherPayload(
            await widget.api.get('/classes/${widget.classData!.id}'),
          ),
        );
        if (!detail.canManage) {
          throw StateError(l10n.teacherClassNoEditPermission);
        }
        await widget.api.put(
          '/classes/${detail.id}',
          data: {...data, 'status': _status},
        );
      }
      if (mounted) {
        setState(() {
          _dirty = false;
          _saving = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.pop(context, true);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error;
        });
      }
    }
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.classData == null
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
              if (widget.classData == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Text(
                    l10n.teacherClassEditorDraftNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              TextFormField(
                controller: _name,
                enabled: !_saving,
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
                enabled: !_saving,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.teacherClassFieldDescription,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _max,
                enabled: !_saving,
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
              if (widget.classData?.organizationId != null) ...[
                const SizedBox(height: AppSpacing.md),
                TeacherRoomPicker(
                  api: widget.api,
                  organizationId: widget.classData!.organizationId!,
                  roomId: _roomId,
                  enabled: !_saving,
                  onChanged: (id) => setState(() {
                    _roomId = id;
                    _roomChanged = true;
                    _dirty = true;
                  }),
                ),
              ],
              if (widget.classData != null) ...[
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
                        onSelected: _saving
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
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _error is String
                        ? '$_error'
                        : l10n.teacherSaveFailed(
                            _error is StateError
                                ? '${(_error as StateError).message}'
                                : teacherErrorMessage(_error!, l10n: l10n),
                          ),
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
              onPressed: _saving ? null : _save,
              child: Text(_saving ? l10n.teacherSaving : l10n.teacherClassSave),
            ),
          ),
        ),
      ),
    );
  }
}
