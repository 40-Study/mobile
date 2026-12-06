import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/account/teacher_professional_profile_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherProfessionalScreen extends StatefulWidget {
  const TeacherProfessionalScreen({
    super.key,
    required this.api,
    this.application,
  });
  final TeacherApi api;

  /// null → tự tải `/teacher-profiles/me` (mở từ Tài khoản).
  final Map<String, dynamic>? application;
  @override
  State<TeacherProfessionalScreen> createState() =>
      _TeacherProfessionalScreenState();
}

class _TeacherProfessionalScreenState extends State<TeacherProfessionalScreen> {
  final _form = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  late final TeacherProfessionalProfileCubit _cubit =
      TeacherProfessionalProfileCubit(
        account: teacherRepo<TeacherAccountRepository>(
          widget.api,
          TeacherAccountRepositoryImpl.new,
        ),
        application: widget.application,
      );
  bool _dirty = false;
  Map<String, dynamic>? _application;
  Map<String, dynamic> get _app => _application ?? const {};
  static const _fields = [
    'specialization',
    'education',
    'experience_years',
    'department',
    'certificate_info',
  ];
  static Map<String, String> _labels(AppLocalizations l10n) => {
    'specialization': l10n.teacherFieldSpecialization,
    'education': l10n.teacherFieldEducationLevel,
    'experience_years': l10n.teacherFieldExperienceYears,
    'department': l10n.teacherFieldDepartment,
    'certificate_info': l10n.teacherFieldCertificateInfo,
  };
  @override
  void initState() {
    super.initState();
    for (final key in _fields) {
      _controllers[key] = TextEditingController();
    }
    if (widget.application != null) {
      _fill(widget.application!);
    } else {
      _cubit.load();
    }
  }

  void _fill(Map<String, dynamic> app) {
    _application = app;
    for (final key in _fields) {
      _controllers[key]!.text = '${app[key] ?? ''}';
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _cubit.close();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final data = <String, dynamic>{
      for (final entry in _controllers.entries)
        if (entry.key != 'experience_years' ||
            entry.value.text.trim().isNotEmpty)
          entry.key: entry.key == 'experience_years'
              ? int.parse(entry.value.text.trim())
              : entry.value.text.trim(),
    };
    await _cubit.save(data);
  }

  void _onState(BuildContext context, TeacherProfessionalProfileState state) {
    final app = state.application.data;
    // Tải xong lần đầu → đổ vào form
    if (_application == null && app != null) setState(() => _fill(app));
    if (state.submit.isSuccess) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context, true);
      });
    }
  }

  Future<void> _leave() async {
    if (_cubit.state.saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.teacherProfessionalUnsavedTitle),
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
  Widget build(BuildContext context) =>
      BlocConsumer<
        TeacherProfessionalProfileCubit,
        TeacherProfessionalProfileState
      >(bloc: _cubit, listener: _onState, builder: _build);

  Widget _build(BuildContext context, TeacherProfessionalProfileState state) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final ready = _application != null;
    final saving = state.saving;
    final failure = state.submit.failure;
    final rejected = _app['approval_status'] == 'rejected';
    return PopScope(
      canPop: !_dirty && !saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.teacherAccountProfessional)),
        body: !ready
            ? TeacherLoadView<Map<String, dynamic>>(
                state: state.application,
                onRetry: _cubit.load,
                builder: (_, _) => const SizedBox.shrink(),
              )
            : Form(
                key: _form,
                onChanged: () => setState(() => _dirty = true),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  children: [
                    // Bị yêu cầu bổ sung: 1 hộp ghi chú đỏ trên cùng
                    if (rejected)
                      TeacherNote(
                        tone: TeacherTone.danger,
                        title: l10n.teacherProfessionalNeedsInfo,
                        text: '${_app['rejection_reason'] ?? ''}'.trim().isEmpty
                            ? l10n.teacherProfessionalRejectedNote
                            : '${_app['rejection_reason']}',
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Column(
                        children: [
                          for (final entry in _labels(l10n).entries)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: TextFormField(
                                controller: _controllers[entry.key],
                                enabled: !saving,
                                decoration: InputDecoration(
                                  labelText: entry.value,
                                ),
                                minLines: entry.key == 'certificate_info'
                                    ? 3
                                    : 1,
                                maxLines: entry.key == 'certificate_info'
                                    ? 6
                                    : 1,
                                maxLength:
                                    entry.key == 'experience_years' ||
                                        entry.key == 'certificate_info'
                                    ? null
                                    : 255,
                                keyboardType: entry.key == 'experience_years'
                                    ? TextInputType.number
                                    : null,
                                validator: (value) {
                                  if (entry.key == 'experience_years' &&
                                      value != null &&
                                      value.isNotEmpty &&
                                      (int.tryParse(value) == null ||
                                          int.parse(value) < 0)) {
                                    return l10n
                                        .teacherProfessionalExperienceInvalid;
                                  }
                                  if ((entry.key == 'specialization' ||
                                          entry.key == 'education') &&
                                      (value?.trim().isEmpty ?? true)) {
                                    return l10n
                                        .teacherProfessionalFieldRequired;
                                  }
                                  return null;
                                },
                              ),
                            ),
                          if (rejected)
                            Text(
                              l10n.teacherProfessionalRejectedNote,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          if (failure != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.sm,
                              ),
                              child: Text(
                                l10n.teacherSaveFailed(
                                  teacherFailureMessage(failure, l10n: l10n),
                                ),
                                style: tt.bodySmall?.copyWith(color: cs.error),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: !ready
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: FilledButton(
                    key: const Key('teacher_professional_save'),
                    onPressed: saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(
                      saving
                          ? l10n.teacherSaving
                          : _app.isEmpty
                          ? l10n.teacherProfessionalSubmit
                          : l10n.teacherProfessionalSave,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
