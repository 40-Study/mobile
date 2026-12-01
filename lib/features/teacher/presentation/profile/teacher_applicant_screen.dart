import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/profile/teacher_professional_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_role_switcher.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherApplicantScreen extends StatefulWidget {
  const TeacherApplicantScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherApplicantScreen> createState() => _TeacherApplicantScreenState();
}

class _TeacherApplicantScreenState extends State<TeacherApplicantScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  int _revision = 0;
  bool _saving = false;
  Object? _error;
  void _reload() => setState(() => _revision++);
  Future<void> _resubmit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _api.post('/teacher-profiles/me/resubmit');
      if (mounted) _reload();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _activate() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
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
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherApplicantTitle),
        actions: [
          IconButton(
            onPressed: _saving ? null : _reload,
            tooltip: l10n.teacherApplicantCheckUpdates,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: TeacherAsyncView<Map<String, dynamic>>(
        key: ValueKey(_revision),
        load: () => teacherLoadApplication(_api),
        builder: (context, application) {
          final status = application['approval_status'];
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.school_outlined, size: 48),
              const SizedBox(height: 24),
              Text(
                application.isEmpty
                    ? l10n.teacherApplicantCompleteTitle
                    : teacherStatus(status, l10n: AppLocalizations.of(context)),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(switch (status) {
                'pending' => l10n.teacherApplicantPendingMessage,
                'rejected' =>
                  application['can_resubmit'] == true
                      ? l10n.teacherApplicantRejectedCanResubmit
                      : l10n.teacherApplicantRejectedNoResubmit,
                'approved' => l10n.teacherApplicantApprovedMessage,
                _ => l10n.teacherApplicantDefaultMessage,
              }),
              if (application['rejection_reason'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    l10n.teacherApplicantRejectionReason(
                      '${application['rejection_reason']}',
                    ),
                  ),
                ),
              if (application['resubmission_count'] != null)
                Text(
                  l10n.teacherApplicantResubmissionCount(
                    '${application['resubmission_count']}',
                    '${application['max_resubmissions']}',
                  ),
                ),
              if (application['specialization'] != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.teacherFieldSpecialization),
                  subtitle: Text('${application['specialization']}'),
                ),
              if (application['education'] != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.education),
                  subtitle: Text('${application['education']}'),
                ),
              if (application['certificate_info'] != null)
                Text(
                  l10n.teacherApplicantCertificate(
                    '${application['certificate_info']}',
                  ),
                ),
              const SizedBox(height: 24),
              if (application.isEmpty ||
                  (status == 'rejected' && application['can_resubmit'] == true))
                FilledButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          await teacherPush<Object?>(
                            context,
                            TeacherProfessionalScreen(
                              api: _api,
                              application: application,
                            ),
                          );
                          if (mounted) _reload();
                        },
                  child: Text(
                    application.isEmpty
                        ? l10n.teacherApplicantCompleteProfile
                        : l10n.teacherApplicantEditProfile,
                  ),
                ),
              if (status == 'rejected' && application['can_resubmit'] == true)
                OutlinedButton(
                  onPressed: _saving ? null : _resubmit,
                  child: Text(
                    _saving
                        ? l10n.teacherApplicantSending
                        : l10n.teacherApplicantResubmit,
                  ),
                ),
              if (status == 'approved')
                FilledButton(
                  onPressed: _saving ? null : _activate,
                  child: Text(
                    _saving
                        ? l10n.teacherApplicantUpdating
                        : l10n.teacherApplicantStartTeaching,
                  ),
                ),
              if (_error != null)
                Text(
                  teacherErrorMessage(
                    _error!,
                    l10n: AppLocalizations.of(context),
                  ),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              TeacherSectionTitle(title: l10n.teacherApplicantOtherRoles),
              const TeacherRoleSwitcher(),
            ],
          );
        },
      ),
    );
  }
}
