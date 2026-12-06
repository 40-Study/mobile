import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/bloc/account/teacher_applicant_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/profile/teacher_professional_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_role_switcher.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherApplicantScreen extends StatefulWidget {
  const TeacherApplicantScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherApplicantScreen> createState() => _TeacherApplicantScreenState();
}

class _TeacherApplicantScreenState extends State<TeacherApplicantScreen> {
  // Màn sửa hồ sơ dùng chung api
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final TeacherApplicantCubit _cubit = TeacherApplicantCubit(
    account: teacherRepo<TeacherAccountRepository>(
      widget.api,
      TeacherAccountRepositoryImpl.new,
    ),
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _reload() => _cubit.load();

  Future<void> _resubmit() => _cubit.resubmit();

  Future<void> _activate() {
    final l10n = AppLocalizations.of(context)!;
    return _cubit.runExternal(() async {
      final repository = context.read<AuthRepository>();
      final profiles = await repository.getProfiles();
      final teachers = profiles
          .where(
            (p) =>
                p.roleName.toUpperCase() == 'TEACHER' && p.systemRoleId != null,
          )
          .toList();
      if (teachers.isEmpty) {
        throw FormatException(l10n.teacherApplicantRoleNotReady);
      }
      final profile = teachers.first;
      final response = await repository.switchRole(
        roleId: profile.systemRoleId!,
        roleType: profile.type,
        organizationId: profile.organizationId,
      );
      if (mounted) context.read<AuthBloc>().add(AuthProfileSwitched(response));
    });
  }

  // Vai trò khác: link chữ mở sheet đổi vai trò
  void _otherRoles() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context)!.teacherApplicantOtherRoles,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSpacing.sm),
            const TeacherRoleSwitcher(),
          ],
        ),
      ),
    ),
  );

  Future<void> _editProfile(Map<String, dynamic> application) async {
    await teacherPush<Object?>(
      context,
      TeacherProfessionalScreen(api: _api, application: application),
    );
    if (mounted) _reload();
  }

  Widget _footer(Map<String, dynamic> application, bool saving) {
    final l10n = AppLocalizations.of(context)!;
    final status = application['approval_status'];
    final canResubmit =
        status == 'rejected' && application['can_resubmit'] == true;
    const size = Size.fromHeight(48);
    final Widget child;
    if (application.isEmpty) {
      child = FilledButton(
        key: const Key('teacher_applicant_complete'),
        style: FilledButton.styleFrom(minimumSize: size),
        onPressed: saving ? null : () => _editProfile(application),
        child: Text(l10n.teacherApplicantCompleteProfile),
      );
    } else if (canResubmit) {
      // Giữ 2 bước như BE: lưu hồ sơ (PUT) rồi nộp lại (POST resubmit)
      child = Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('teacher_applicant_edit'),
              style: OutlinedButton.styleFrom(minimumSize: size),
              onPressed: saving ? null : () => _editProfile(application),
              child: Text(l10n.teacherApplicantEditProfile),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              key: const Key('teacher_applicant_resubmit'),
              style: FilledButton.styleFrom(minimumSize: size),
              onPressed: saving ? null : _resubmit,
              child: Text(
                saving
                    ? l10n.teacherApplicantSending
                    : l10n.teacherApplicantResubmit,
              ),
            ),
          ),
        ],
      );
    } else if (status == 'approved') {
      child = FilledButton(
        key: const Key('teacher_applicant_start'),
        style: FilledButton.styleFrom(minimumSize: size),
        onPressed: saving ? null : _activate,
        child: Text(
          saving
              ? l10n.teacherApplicantUpdating
              : l10n.teacherApplicantStartTeaching,
        ),
      );
    } else {
      child = OutlinedButton(
        key: const Key('teacher_applicant_check'),
        style: OutlinedButton.styleFrom(minimumSize: size),
        onPressed: saving ? null : _reload,
        child: Text(l10n.teacherApplicantCheckUpdates),
      );
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherApplicantTitle)),
      body: BlocBuilder<TeacherApplicantCubit, TeacherApplicantState>(
        bloc: _cubit,
        builder: (context, state) => TeacherLoadView<Map<String, dynamic>>(
          state: state.load,
          onRetry: _cubit.load,
          builder: (context, application) {
            final error = state.error;
            final status = application['approval_status'];
            final (label, tone) = switch (status) {
              'approved' => (
                teacherStatus(status, l10n: l10n),
                TeacherTone.success,
              ),
              'rejected' => (
                teacherStatus(status, l10n: l10n),
                TeacherTone.danger,
              ),
              'pending' => (
                teacherStatus(status, l10n: l10n),
                TeacherTone.warning,
              ),
              _ => (l10n.teacherApplicantStatusNotSent, TeacherTone.neutral),
            };
            final reason = '${application['rejection_reason'] ?? ''}'.trim();
            final years = int.tryParse('${application['experience_years']}');
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TeacherStatus(label, tone: tone),
                            const SizedBox(height: AppSpacing.sm),
                            Text(switch (status) {
                              'pending' => l10n.teacherApplicantPendingMessage,
                              'rejected' =>
                                application['can_resubmit'] == true
                                    ? l10n.teacherApplicantRejectedCanResubmit
                                    : l10n.teacherApplicantRejectedNoResubmit,
                              'approved' =>
                                l10n.teacherApplicantApprovedMessage,
                              _ => l10n.teacherApplicantDefaultMessage,
                            }, style: tt.bodyMedium),
                          ],
                        ),
                      ),
                      if (status == 'rejected' && reason.isNotEmpty)
                        TeacherNote(
                          tone: TeacherTone.danger,
                          title: l10n.teacherApplicantReasonTitle,
                          text: [
                            reason,
                            if (application['resubmission_count'] != null)
                              l10n.teacherApplicantResubmissionCount(
                                '${application['resubmission_count']}',
                                '${application['max_resubmissions']}',
                              ),
                          ].join(' · '),
                        ),
                      if (application.isNotEmpty)
                        TeacherSection(
                          children: [
                            if (application['specialization'] != null)
                              TeacherKeyValue(
                                l10n.teacherFieldSpecialization,
                                '${application['specialization']}',
                              ),
                            if (application['education'] != null)
                              TeacherKeyValue(
                                l10n.education,
                                '${application['education']}',
                              ),
                            if (years != null)
                              TeacherKeyValue(
                                l10n.teacherFieldExperienceYears,
                                l10n.teacherApplicantYears(years),
                              ),
                            if (application['certificate_info'] != null)
                              TeacherKeyValue(
                                l10n.teacherApplicantCertificateLabel,
                                '${application['certificate_info']}',
                              ),
                          ],
                        ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                            0,
                          ),
                          child: Text(
                            error is Failure
                                ? teacherFailureMessage(error, l10n: l10n)
                                : teacherErrorMessage(error, l10n: l10n),
                            style: tt.bodySmall?.copyWith(color: cs.error),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.sm,
                          AppSpacing.md,
                          AppSpacing.sm,
                          0,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            key: const Key('teacher_applicant_other_roles'),
                            onPressed: _otherRoles,
                            child: Text(l10n.teacherApplicantOtherRoles),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _footer(application, state.busy),
              ],
            );
          },
        ),
      ),
    );
  }
}
