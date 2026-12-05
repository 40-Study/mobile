import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Form xin nghỉ — POST /me/leave-requests {session_id, reason, substitute_teacher_id?}.
class TeacherLeaveRequestFormScreen extends StatefulWidget {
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
  State<TeacherLeaveRequestFormScreen> createState() =>
      _TeacherLeaveRequestFormScreenState();
}

class _TeacherLeaveRequestFormScreenState
    extends State<TeacherLeaveRequestFormScreen> {
  late final TeacherApi _api = widget._api ?? TeacherApi();
  late Future<List<TeacherOccurrence>> _sessions = teacherUpcomingSessions(
    _api,
  );
  late final _reason = TextEditingController(text: widget.initialReason ?? '');
  String? _sessionId;
  String? _substituteId;
  Future<List<(String, String)>>? _teachers;
  String? _teachersClassId;
  bool _saving = false;
  bool _reasonMissing = false;
  bool _sessionMissing = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _sessionId = widget.sessionId;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  // Ứng viên dạy thay: GV khác của lớp, bỏ chính mình (BE từ chối)
  Future<List<(String, String)>> _teachersFor(String classId) {
    if (_teachersClassId != classId || _teachers == null) {
      _teachersClassId = classId;
      _teachers = _loadTeachers(
        classId,
      ).catchError((_) => const <(String, String)>[]);
    }
    return _teachers!;
  }

  Future<List<(String, String)>> _loadTeachers(String classId) async {
    final self = await (widget.currentUserId ?? teacherCurrentUserId)();
    return teacherClassTeachers(
      _api,
      classId,
      excludeId: self.isEmpty ? null : self,
    );
  }

  Future<void> _submit() async {
    final reason = _reason.text.trim();
    if (_sessionId == null || reason.isEmpty) {
      setState(() {
        _reasonMissing = reason.isEmpty;
        _sessionMissing = _sessionId == null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _reasonMissing = false;
      _error = null;
    });
    try {
      await teacherCreateLeaveRequest(
        _api,
        sessionId: _sessionId!,
        reason: reason,
        substituteTeacherId: _substituteId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.teacherLeaveSent)),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e;
        });
      }
    }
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherLeaveNew)),
      body: FutureBuilder<List<TeacherOccurrence>>(
        future: _sessions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TeacherErrorView(
              error: snapshot.error!,
              onRetry: () => setState(() {
                _sessions = teacherUpcomingSessions(_api);
              }),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessions = snapshot.data!;
          if (_sessionId != null &&
              !sessions.any((s) => s.sessionId == _sessionId)) {
            _sessionId = null;
          }
          final selected = sessions
              .where((s) => s.sessionId == _sessionId)
              .firstOrNull;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DropdownButtonFormField<String>(
                key: const Key('teacher_leave_session'),
                initialValue: _sessionId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.teacherLeaveSession,
                  hintText: sessions.isEmpty
                      ? l10n.teacherLeaveNoSessions
                      : l10n.teacherLeavePickSession,
                  helperText: l10n.teacherLeaveSessionHint,
                  errorText: _sessionMissing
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
                onChanged: _saving
                    ? null
                    : (v) => setState(() {
                        _sessionId = v;
                        _sessionMissing = false;
                        _substituteId = null;
                      }),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('teacher_leave_reason'),
                controller: _reason,
                enabled: !_saving,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                onChanged: (_) {
                  if (_reasonMissing) setState(() => _reasonMissing = false);
                },
                decoration: InputDecoration(
                  labelText: l10n.teacherLeaveReason,
                  errorText: _reasonMissing
                      ? l10n.teacherLeaveReasonRequired
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (selected != null)
                FutureBuilder<List<(String, String)>>(
                  future: _teachersFor(selected.classId),
                  builder: (context, teachers) {
                    final list = teachers.data ?? const <(String, String)>[];
                    return DropdownButtonFormField<String?>(
                      key: ValueKey('substitute_${selected.classId}'),
                      initialValue: _substituteId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.teacherLeaveSubstitute,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.teacherLeaveNoSubstitute),
                        ),
                        for (final (id, name) in list)
                          DropdownMenuItem<String?>(
                            value: id,
                            child: Text(name, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _substituteId = v),
                    );
                  },
                ),
              if (_error != null)
                TeacherNote(
                  text: teacherErrorMessage(_error!, l10n: l10n),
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
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? l10n.teacherSaving : l10n.teacherLeaveSubmit),
          ),
        ),
      ),
    );
  }
}
