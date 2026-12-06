import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_request_form_cubit.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Form xin nghỉ — POST /me/leave-requests {session_id, reason, substitute_teacher_id?}.
class TeacherLeaveRequestFormScreen extends StatelessWidget {
  const TeacherLeaveRequestFormScreen({
    super.key,
    TeacherApi? api,
    this.sessionId,
    this.currentUserId,
    this.initialReason,
  }) : _api = api;
  final TeacherApi? _api;

  /// Id của chính GV (bỏ khỏi danh sách dạy thay); null → đọc từ AuthStorage.
  final Future<String> Function()? currentUserId;

  /// Mở từ Chi tiết buổi thì buổi được chọn sẵn.
  final String? sessionId;

  /// Lý do soạn sẵn (thẻ trợ lý AI create_leave_request).
  final String? initialReason;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherLeaveRequestFormCubit(
      schedule: teacherRepo<TeacherScheduleRepository>(
        _api,
        TeacherScheduleRepositoryImpl.new,
      ),
      requests: teacherRepo<TeacherRequestsRepository>(
        _api,
        TeacherRequestsRepositoryImpl.new,
      ),
      currentUserId: currentUserId ?? teacherCurrentUserId,
      initialSessionId: sessionId,
    )..loadSessions(),
    child: _TeacherLeaveRequestFormView(initialReason: initialReason),
  );
}

class _TeacherLeaveRequestFormView extends StatefulWidget {
  const _TeacherLeaveRequestFormView({this.initialReason});
  final String? initialReason;
  @override
  State<_TeacherLeaveRequestFormView> createState() =>
      _TeacherLeaveRequestFormViewState();
}

class _TeacherLeaveRequestFormViewState
    extends State<_TeacherLeaveRequestFormView> {
  late final _reason = TextEditingController(text: widget.initialReason ?? '');

  TeacherLeaveRequestFormCubit get _cubit =>
      context.read<TeacherLeaveRequestFormCubit>();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    await cubit.submit(_reason.text);
    if (!mounted || !cubit.state.submit.isSuccess) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.teacherLeaveSent)));
    Navigator.pop(context, true);
  }

  String _sessionLabel(AppLocalizations l10n, TeacherOccurrence s) {
    final number = (s.json['session_number'] as num?)?.toInt();
    return [
      s.classData.name,
      if (number != null && number > 0) l10n.teacherSchedSessionNo(number),
      teacherShortDay(s.date),
      s.start,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherLeaveRequestFormCubit, TeacherLeaveRequestFormState>(
        builder: _build,
      );

  Widget _build(BuildContext context, TeacherLeaveRequestFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final saving = state.submit.isSubmitting;
    final failure = state.submit.failure;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherLeaveNew)),
      body: TeacherLoadView<List<TeacherOccurrence>>(
        state: state.sessions,
        onRetry: _cubit.loadSessions,
        builder: (context, sessions) {
          final selected = state.selected;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DropdownButtonFormField<String>(
                key: const Key('teacher_leave_session'),
                initialValue: state.sessionId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.teacherLeaveSession,
                  hintText: sessions.isEmpty
                      ? l10n.teacherLeaveNoSessions
                      : l10n.teacherLeavePickSession,
                  helperText: l10n.teacherLeaveSessionHint,
                  errorText: state.sessionMissing
                      ? l10n.teacherLeavePickSession
                      : null,
                ),
                items: [
                  for (final s in sessions)
                    DropdownMenuItem(
                      value: s.sessionId,
                      child: Text(
                        _sessionLabel(l10n, s),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: saving ? null : _cubit.selectSession,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('teacher_leave_reason'),
                controller: _reason,
                enabled: !saving,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                onChanged: (_) => _cubit.reasonEdited(),
                decoration: InputDecoration(
                  labelText: l10n.teacherLeaveReason,
                  errorText: state.reasonMissing
                      ? l10n.teacherLeaveReasonRequired
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (selected != null)
                DropdownButtonFormField<String?>(
                  key: ValueKey('substitute_${selected.classId}'),
                  initialValue: state.substituteId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.teacherLeaveSubstitute,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.teacherLeaveNoSubstitute),
                    ),
                    for (final (id, name) in state.teachers)
                      DropdownMenuItem<String?>(
                        value: id,
                        child: Text(name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: saving ? null : _cubit.selectSubstitute,
                ),
              if (failure != null)
                TeacherNote(
                  text: teacherFailureMessage(failure, l10n: l10n),
                  tone: TeacherTone.danger,
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton(
            key: const Key('teacher_leave_submit'),
            // Khoá khi đang gửi để chống gửi trùng
            onPressed: saving ? null : _submit,
            child: Text(saving ? l10n.teacherSaving : l10n.teacherLeaveSubmit),
          ),
        ),
      ),
    );
  }
}
