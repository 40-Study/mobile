import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/l10n/app_localizations.dart';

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
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        if (_max.text.trim().isNotEmpty) 'max_students': int.parse(_max.text),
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
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.teacherClassEditorUnsavedTitle),
          content: Text(l10n.teacherDiscardChangesPrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.teacherKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.teacherDiscardChanges),
            ),
          ],
        );
      },
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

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
          onChanged: () => setState(() => _dirty = true),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.classData == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(l10n.teacherClassEditorDraftNote),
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l10n.teacherClassFieldDescription,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _max,
                enabled: !_saving,
                keyboardType: TextInputType.number,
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
              if (widget.classData != null)
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(labelText: l10n.status),
                  items: ['draft', 'active', 'archived']
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            teacherStatus(
                              s,
                              l10n: AppLocalizations.of(context),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _status = value!;
                          _dirty = true;
                        }),
                ),
              if (_status == 'archived') Text(l10n.teacherClassArchiveNote),
              if (_error != null)
                Text(
                  l10n.teacherSaveFailed('$_error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving ? l10n.teacherSaving : l10n.teacherClassSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
