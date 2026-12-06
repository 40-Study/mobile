import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_review_cubit.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Text cho mã lỗi của luồng duyệt đơn xin nghỉ; mã khác theo luồng chung.
String teacherLeaveReviewError(
  Object error,
  AppLocalizations l10n, {
  bool reject = false,
}) =>
    _leaveReviewCodeText(teacherErrorCode(error), l10n, reject: reject) ??
    teacherErrorMessage(error, l10n: l10n);

/// Bản [Failure] của [teacherLeaveReviewError].
String teacherLeaveReviewFailureText(
  Failure failure,
  AppLocalizations l10n, {
  bool reject = false,
}) =>
    _leaveReviewCodeText(failure.code, l10n, reject: reject) ??
    teacherFailureMessage(failure, l10n: l10n);

String? _leaveReviewCodeText(
  String? code,
  AppLocalizations l10n, {
  required bool reject,
}) => switch (code) {
  'ERR_LEAVE_SELF_REVIEW' => l10n.teacherLeaveReviewSelf,
  'ERR_FORBIDDEN' => l10n.teacherLeaveReviewErrForbidden,
  'ERR_NOT_FOUND' => l10n.teacherLeaveReviewErrNotFound,
  'ERR_LEAVE_REQUEST_NOT_PENDING' => l10n.teacherLeaveReviewErrNotPending,
  'ERR_CLASS_ARCHIVED' ||
  'CLASS_ARCHIVED' => l10n.teacherLeaveReviewErrClassArchived,
  'ERR_SESSION_CANCELLED' => l10n.teacherLeaveReviewErrSessionCancelled,
  'ERR_SESSION_ALREADY_ENDED' => l10n.teacherLeaveReviewErrSessionEnded,
  'ERR_SESSION_HAS_SUBSTITUTE' => l10n.teacherLeaveReviewErrHasSubstitute,
  'ERR_SUBSTITUTE_BUSY' => l10n.teacherLeaveReviewErrSubstituteBusy,
  'ERR_INVALID_SUBSTITUTE' => l10n.teacherLeaveReviewErrInvalidSubstitute,
  'ERR_VALIDATION' when reject => l10n.teacherLeaveReviewRejectNoteRequired,
  _ => null,
};

(String, TeacherTone) _status(AppLocalizations l10n, String status) =>
    switch (status) {
      'approved' => (l10n.teacherLeaveApproved, TeacherTone.success),
      'rejected' => (l10n.teacherLeaveRejected, TeacherTone.danger),
      'cancelled' => (l10n.teacherLeaveCancelledStatus, TeacherTone.neutral),
      _ => (l10n.teacherLeavePending, TeacherTone.warning),
    };

String _sessionText(AppLocalizations l10n, TeacherLeaveRequest r) {
  final d = r.sessionDate;
  final time = [r.startTime, r.endTime].where((e) => e.isNotEmpty).join('–');
  return [
    if (r.sessionNumber > 0) l10n.teacherSchedSessionNo(r.sessionNumber),
    if (d != null) teacherShortDay(d),
    if (time.isNotEmpty) time,
  ].join(' · ');
}

/// Tab "Cần duyệt": đơn chờ lên đầu, bấm mở chi tiết.
class TeacherLeaveReviewList extends StatelessWidget {
  const TeacherLeaveReviewList({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onRefresh,
  });
  final List<TeacherLeaveRequest> items;
  final ValueChanged<TeacherLeaveRequest> onOpen;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = [
      ...items.where((r) => r.pending),
      ...items.where((r) => !r.pending),
    ];
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: AppStateView(
                icon: Icons.task_alt_rounded,
                title: l10n.teacherLeaveReviewEmpty,
              ),
            )
          else
            TeacherSection(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              children: [
                for (final r in rows)
                  AppListRow(
                    key: Key('teacher_leave_review_row_${r.id}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: r.teacherName.isEmpty
                        ? l10n.teacherLeaveReviewUnknownTeacher
                        : r.teacherName,
                    subtitle: [
                      r.className,
                      _sessionText(l10n, r),
                      if (r.pending)
                        r.reason
                      else if ((r.substituteName ?? '').isNotEmpty)
                        l10n.teacherLeaveReviewSubstituteShort(
                          r.substituteName!,
                        ),
                    ].where((e) => e.isNotEmpty).join(' · '),
                    trailing: TeacherStatus(
                      _status(l10n, r.status).$1,
                      tone: _status(l10n, r.status).$2,
                    ),
                    onTap: () => onOpen(r),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Chi tiết đơn cần duyệt: chọn người dạy thay rồi Duyệt / Từ chối.
class TeacherLeaveReviewDetailScreen extends StatelessWidget {
  const TeacherLeaveReviewDetailScreen({
    super.key,
    TeacherApi? api,
    required this.request,
    this.currentUserId,
  }) : _api = api;
  final TeacherApi? _api;
  final TeacherLeaveRequest request;

  /// Id người duyệt; null → đọc từ AuthStorage.
  final Future<String> Function()? currentUserId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherLeaveReviewCubit(
      requests: teacherRepo<TeacherRequestsRepository>(
        _api,
        TeacherRequestsRepositoryImpl.new,
      ),
      schedule: teacherRepo<TeacherScheduleRepository>(
        _api,
        TeacherScheduleRepositoryImpl.new,
      ),
      request: request,
      currentUserId: currentUserId ?? teacherCurrentUserId,
    )..load(),
    child: _TeacherLeaveReviewDetailView(request: request),
  );
}

class _TeacherLeaveReviewDetailView extends StatefulWidget {
  const _TeacherLeaveReviewDetailView({required this.request});
  final TeacherLeaveRequest request;
  @override
  State<_TeacherLeaveReviewDetailView> createState() =>
      _TeacherLeaveReviewDetailViewState();
}

/// Một lựa chọn dạy thay; id rỗng = không giao người dạy thay.
/// busy = trùng giờ (không chọn được, trừ người đã đề xuất).
typedef _Option = ({String id, String name, String? sub, bool busy});

class _TeacherLeaveReviewDetailViewState
    extends State<_TeacherLeaveReviewDetailView> {
  TeacherLeaveReviewCubit get _cubit => context.read<TeacherLeaveReviewCubit>();

  // Tìm theo tên: gõ xong 400 ms mới gọi (cubit bỏ kết quả lượt cũ)
  Timer? _debounce;

  // Tên của mọi người đã thấy, để câu xác nhận vẫn có tên khi đang lọc
  final _names = <String, String>{};

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    final cubit = _cubit;
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => cubit.search(value.trim()),
    );
  }

  /// Lựa chọn từ ứng viên BE: người đề xuất (hoặc "không giao") đứng đầu.
  List<_Option> _serverOptions(
    AppLocalizations l10n,
    String self,
    List<TeacherSubstituteCandidate> candidates,
    List<TeacherSubstituteCandidate>? results,
  ) {
    final r = widget.request;
    final proposed = r.substituteId;
    for (final c in [...candidates, ...?results]) {
      _names[c.id] = c.id == self ? l10n.teacherLeaveReviewYou : c.name;
    }
    final busyOf = {for (final c in candidates) c.id: c.busy};
    _Option fromCandidate(TeacherSubstituteCandidate c) => (
      id: c.id,
      name: _names[c.id]!,
      sub: c.busy
          ? l10n.teacherSubstituteBusy
          : (c.id == proposed ? l10n.teacherLeaveReviewProposedSub : null),
      // BE giữ người đã đề xuất nên vẫn để chọn được, chỉ báo bận
      busy: c.busy && c.id != proposed,
    );
    if (results != null) return [for (final c in results) fromCandidate(c)];
    final proposedName = _names[proposed] ?? r.substituteName ?? proposed ?? '';
    if (proposed != null) _names[proposed] = proposedName;
    return [
      if (proposed == null)
        (
          id: '',
          name: l10n.teacherLeaveReviewNoSubstitute,
          sub: null,
          busy: false,
        )
      else
        (
          id: proposed,
          name: proposedName,
          sub: busyOf[proposed] == true
              ? l10n.teacherSubstituteBusy
              : l10n.teacherLeaveReviewProposedSub,
          busy: false,
        ),
      for (final c in candidates)
        if (c.id != proposed) fromCandidate(c),
    ];
  }

  List<_Option> _options(
    AppLocalizations l10n,
    String self,
    List<(String, String)> teachers,
  ) {
    final r = widget.request;
    final proposed = r.substituteId;
    final names = {for (final (id, name) in teachers) id: name};
    String label(String id) =>
        id == self ? l10n.teacherLeaveReviewYou : (names[id] ?? '');
    final options = <_Option>[
      // BE không gỡ được người đã đề xuất → "không giao" chỉ khi chưa có
      if (proposed == null)
        (
          id: '',
          name: l10n.teacherLeaveReviewNoSubstitute,
          sub: null,
          busy: false,
        )
      else
        (
          id: proposed,
          name: label(proposed).isNotEmpty
              ? label(proposed)
              : (r.substituteName ?? proposed),
          sub: l10n.teacherLeaveReviewProposedSub,
          busy: false,
        ),
      if (self.isNotEmpty && self != r.teacherId && self != proposed)
        (id: self, name: l10n.teacherLeaveReviewYou, sub: null, busy: false),
      for (final (id, name) in teachers)
        if (id != proposed && id != self)
          (id: id, name: name, sub: null, busy: false),
    ];
    return options;
  }

  Future<void> _approve(String name) async {
    final cubit = _cubit;
    if (cubit.state.busy) return;
    final l10n = AppLocalizations.of(context)!;
    final selected = cubit.state.selected;
    final note = TextEditingController();
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherLeaveReviewApproveTitle,
      message: selected.isEmpty
          ? l10n.teacherLeaveReviewApproveWithout
          : l10n.teacherLeaveReviewApproveWith(name),
      confirmLabel: l10n.teacherLeaveReviewApprove,
      cancelLabel: l10n.cancel,
      extra: TextField(
        key: const Key('teacher_leave_review_approve_note'),
        controller: note,
        maxLength: 1000,
        minLines: 2,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: l10n.teacherLeaveReviewNoteOptional,
        ),
      ),
    );
    final text = note.text;
    note.dispose();
    if (!ok || !mounted) return;
    await cubit.approve(text);
    _afterSend(cubit, done: l10n.teacherLeaveReviewApproved);
  }

  Future<void> _reject() async {
    final cubit = _cubit;
    if (cubit.state.busy) return;
    final l10n = AppLocalizations.of(context)!;
    final note = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _RejectSheet(),
    );
    if (note == null || note.trim().isEmpty || !mounted) return;
    await cubit.reject(note);
    _afterSend(cubit, done: l10n.teacherLeaveReviewRejected, reject: true);
  }

  void _afterSend(
    TeacherLeaveReviewCubit cubit, {
    required String done,
    bool reject = false,
  }) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final failure = cubit.state.submit.failure;
    if (failure == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
      Navigator.of(context).pop(true);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          teacherLeaveReviewFailureText(failure, l10n, reject: reject),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final r = widget.request;
    final (label, tone) = _status(l10n, r.status);
    return BlocBuilder<TeacherLeaveReviewCubit, TeacherLeaveReviewState>(
      builder: (context, state) {
        final data = state.data.data;
        final busy = state.busy;
        final selectedId = state.selected;
        final self = data?.self ?? '';
        final loaded = data != null;
        final isSelf = self.isNotEmpty && self == r.teacherId;
        final server = data?.candidates;
        final options = data == null
            ? const <_Option>[]
            : server != null
            ? _serverOptions(l10n, self, server, state.results)
            : _options(l10n, self, data.teachers);
        final canReview = r.pending && loaded && !isSelf;
        final chosenName =
            options.where((o) => o.id == selectedId).firstOrNull?.name ??
            _names[selectedId] ??
            '';
        final warn = teacherToneColor(context, TeacherTone.warning);
        return Scaffold(
          appBar: AppBar(title: Text(l10n.teacherLeaveTitle)),
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              TeacherDetailHeader(
                overline: r.className,
                title: r.teacherName.isEmpty
                    ? l10n.teacherLeaveReviewUnknownTeacher
                    : r.teacherName,
                status: TeacherStatus(label, tone: tone),
              ),
              TeacherSection(
                children: [
                  TeacherKeyValue(
                    l10n.teacherLeaveSession,
                    _sessionText(l10n, r),
                  ),
                  TeacherKeyValue(l10n.teacherLeaveReason, r.reason),
                  if ((r.substituteName ?? '').isNotEmpty)
                    TeacherKeyValue(
                      r.pending
                          ? l10n.teacherLeaveReviewProposed
                          : l10n.teacherLeaveReviewSubstituteTitle,
                      r.substituteName!,
                    ),
                  if (r.createdAt != null)
                    TeacherKeyValue(
                      l10n.teacherLeaveReviewSentAt,
                      DateFormat('dd/MM HH:mm').format(r.createdAt!),
                    ),
                ],
              ),
              if (isSelf)
                TeacherNote(
                  key: const Key('teacher_leave_review_self'),
                  text: l10n.teacherLeaveReviewSelf,
                  tone: TeacherTone.warning,
                ),
              if (canReview)
                TeacherSection(
                  title: l10n.teacherLeaveReviewSubstituteTitle,
                  children: [
                    if (server != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: TextField(
                          key: const Key('teacher_leave_review_search'),
                          enabled: !busy,
                          onChanged: _onQuery,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: l10n.teacherSubstituteSearchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                    if (state.query.isNotEmpty && options.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(
                          l10n.teacherSubstituteNoResults,
                          style: tt.bodyMedium,
                        ),
                      ),
                    RadioGroup<String>(
                      groupValue: selectedId,
                      onChanged: (v) {
                        if (v != null && !busy) _cubit.select(v);
                      },
                      child: Column(
                        children: [
                          for (final o in options)
                            RadioListTile<String>(
                              key: Key('teacher_leave_review_sub_${o.id}'),
                              value: o.id,
                              enabled: !busy && !o.busy,
                              contentPadding: EdgeInsets.zero,
                              title: Text(o.name),
                              subtitle: o.sub == null
                                  ? null
                                  : Text(
                                      o.sub!,
                                      style: o.sub == l10n.teacherSubstituteBusy
                                          ? TextStyle(
                                              color: warn,
                                              fontWeight: FontWeight.w700,
                                            )
                                          : null,
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              if (!r.pending && (r.reviewNote ?? '').trim().isNotEmpty)
                TeacherSection(
                  title: l10n.teacherLeaveReviewNoteTitle,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(r.reviewNote!.trim(), style: tt.bodyMedium),
                    ),
                  ],
                ),
            ],
          ),
          bottomNavigationBar: canReview
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('teacher_leave_review_reject'),
                            onPressed: busy ? null : _reject,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: Text(l10n.teacherLeaveReviewReject),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            key: const Key('teacher_leave_review_approve'),
                            onPressed: busy ? null : () => _approve(chosenName),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: busy
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.teacherLeaveReviewApprove),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

/// Sheet từ chối: ghi chú bắt buộc (BE trả ERR_VALIDATION nếu trống).
class _RejectSheet extends StatefulWidget {
  const _RejectSheet();
  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _note = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _note.text.trim();
    if (text.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.teacherLeaveReviewRejectTitle,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.teacherLeaveReviewRejectSub,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('teacher_leave_review_reject_note'),
              controller: _note,
              autofocus: true,
              maxLength: 1000,
              minLines: 3,
              maxLines: 5,
              onChanged: (_) {
                if (_missing) setState(() => _missing = false);
              },
              decoration: InputDecoration(
                labelText: l10n.teacherLeaveReviewRejectNote,
                errorText: _missing
                    ? l10n.teacherLeaveReviewRejectNoteRequired
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('teacher_leave_review_reject_confirm'),
              style: FilledButton.styleFrom(
                backgroundColor: cs.error,
                foregroundColor: cs.onError,
              ),
              onPressed: _submit,
              child: Text(l10n.teacherLeaveReviewRejectTitle),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
