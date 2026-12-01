import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/theme/theme.dart';

Future<Map<String, dynamic>> teacherLoadApplication(TeacherApi api) async {
  try {
    return teacherPayload(await api.get('/teacher-profiles/me'));
  } on DioException catch (error) {
    if (error.response?.statusCode == 404) return {};
    rethrow;
  }
}

class TeacherProfessionalScreen extends StatefulWidget {
  const TeacherProfessionalScreen({
    super.key,
    required this.api,
    this.application = const {},
  });
  final TeacherApi api;
  final Map<String, dynamic> application;
  @override
  State<TeacherProfessionalScreen> createState() =>
      _TeacherProfessionalScreenState();
}

class _TeacherProfessionalScreenState extends State<TeacherProfessionalScreen> {
  final _form = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  bool _dirty = false;
  bool _saving = false;
  Object? _error;
  static const _fieldKeys = [
    'specialization',
    'education',
    'experience_years',
    'department',
    'certificate_info',
  ];
  Map<String, String> get _labels => {
    'specialization': context.l10n.teacherFieldSpecialization,
    'education': context.l10n.teacherFieldEducationLevel,
    'experience_years': context.l10n.teacherFieldExperienceYears,
    'department': context.l10n.teacherFieldDepartment,
    'certificate_info': context.l10n.teacherFieldCertificateInfo,
  };
  @override
  void initState() {
    super.initState();
    for (final key in _fieldKeys) {
      _controllers[key] = TextEditingController(
        text: '${widget.application[key] ?? ''}',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = <String, dynamic>{
        for (final entry in _controllers.entries)
          if (entry.key != 'experience_years' ||
              entry.value.text.trim().isNotEmpty)
            entry.key: entry.key == 'experience_years'
                ? int.parse(entry.value.text.trim())
                : entry.value.text.trim(),
      };
      final id = widget.application['id'];
      if (id == null) {
        await widget.api.post('/teacher-profiles', data: data);
      } else {
        await widget.api.put('/teacher-profiles/$id', data: data);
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
          _error = error;
          _saving = false;
        });
      }
    }
  }

  Future<void> _leave() async {
    if (_saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.teacherProfessionalUnsavedTitle),
        content: Text(context.l10n.teacherDiscardChangesPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.teacherKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.teacherDiscardChanges),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty && !_saving,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.teacherProfessionalTitle)),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _form,
              onChanged: () => setState(() => _dirty = true),
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: AppSpacing.paddingLg,
                children: [
                  if (widget.application.isEmpty)
                    Text(context.l10n.teacherProfessionalIntro),
                  if (widget.application['approval_status'] == 'rejected')
                    const TeacherSurface(
                      showShadow: false,
                      child: Text(
                        'Sau khi lưu, quay lại trang trạng thái và chọn '
                        'Nộp lại hồ sơ để gửi xét duyệt.',
                      ),
                    ),
                  const TeacherSectionTitle(title: 'Thông tin chuyên môn'),
                  _field('specialization'),
                  _field('education'),
                  _field('experience_years'),
                  _field('department'),
                  const TeacherSectionTitle(title: 'Chứng chỉ'),
                  _field('certificate_info'),
                ],
              ),
            ),
          ),
          Material(
            child: SafeArea(
              top: false,
              minimum: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error case final error?) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        teacherErrorMessage(error),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                    AppSpacing.vGap8,
                  ],
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving
                          ? context.l10n.teacherSaving
                          : widget.application.isEmpty
                          ? context.l10n.teacherProfessionalSubmit
                          : context.l10n.teacherProfessionalSave,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _field(String key) {
    final isYears = key == 'experience_years';
    final isCertificate = key == 'certificate_info';
    final required = key == 'specialization' || key == 'education';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: TextFormField(
        controller: _controllers[key],
        enabled: !_saving,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: _labels[key],
          helperText: required ? null : 'Tùy chọn',
        ),
        maxLines: isCertificate ? 4 : 1,
        maxLength: isYears || isCertificate ? null : 255,
        textInputAction: isCertificate
            ? TextInputAction.newline
            : TextInputAction.next,
        keyboardType: isYears ? TextInputType.number : null,
        validator: (value) {
          final text = value?.trim() ?? '';
          if (required && text.isEmpty) {
            return context.l10n.teacherProfessionalFieldRequired;
          }
          if (isYears && text.isNotEmpty && (int.tryParse(text) ?? -1) < 0) {
            return context.l10n.teacherProfessionalExperienceInvalid;
          }
          return null;
        },
      ),
    );
  }
}
