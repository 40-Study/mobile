import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/students/teacher_absence_requests_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Nhãn + tone trạng thái đơn (pending/approved/rejected/cancelled).
(String, TeacherTone) teacherRequestStatus(AppLocalizations l10n, String s) =>
    switch (s) {
      'approved' => (l10n.teacherRequestApproved, TeacherTone.success),
      'rejected' => (l10n.teacherRequestRejected, TeacherTone.danger),
      'cancelled' => (l10n.teacherRequestCancelled, TeacherTone.neutral),
      _ => (l10n.teacherRequestPending, TeacherTone.warning),
    };

String _day(DateTime? d) => d == null ? '' : teacherShortDay(d);

/// Đơn xin vắng của học sinh: tab Chờ duyệt / Đã xử lý + chip lọc lớp.
class TeacherAbsenceRequestsScreen extends StatefulWidget {
  const TeacherAbsenceRequestsScreen({super.key, this.api, this.classId});
  final TeacherApi? api;

  /// Mở từ một lớp → lọc sẵn lớp đó.
  final String? classId;
  @override
  State<TeacherAbsenceRequestsScreen> createState() =>
      _TeacherAbsenceRequestsScreenState();
}

class _TeacherAbsenceRequestsScreenState
    extends State<TeacherAbsenceRequestsScreen> {
  // Màn chi tiết dùng chung api
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final TeacherAbsenceRequestsCubit _cubit = TeacherAbsenceRequestsCubit(
    requests: teacherRepo<TeacherRequestsRepository>(
      widget.api,
      TeacherRequestsRepositoryImpl.new,
    ),
  )..load();
  int _tab = 0;
  String? _classId;

  @override
  void initState() {
    super.initState();
    _classId = widget.classId;
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _open(TeacherAbsenceRequest request) async {
    final changed = await teacherPush<bool>(
      context,
      TeacherAbsenceRequestDetail(api: _api, request: request),
    );
    if (changed == true && mounted) await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      initialIndex: _tab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherAbsenceTitle),
          bottom: TabBar(
            onTap: (i) => setState(() => _tab = i),
            tabs: [
              Tab(text: l10n.teacherAbsenceTabPending),
              Tab(text: l10n.teacherAbsenceTabDone),
            ],
          ),
        ),
        body:
            BlocBuilder<
              TeacherAbsenceRequestsCubit,
              TeacherLoadState<List<TeacherAbsenceRequest>>
            >(
              bloc: _cubit,
              builder: (context, state) =>
                  TeacherLoadView<List<TeacherAbsenceRequest>>(
                    state: state,
                    onRetry: _cubit.load,
                    builder: _list,
                  ),
            ),
      ),
    );
  }

  Widget _list(BuildContext context, List<TeacherAbsenceRequest> all) {
    final l10n = AppLocalizations.of(context)!;
    // Danh sách lớp lấy từ chính các đơn để làm chip
    final classes = <String, String>{
      for (final r in all) r.classId: r.className,
    };
    final rows = all
        .where((r) => (_tab == 0) == r.pending)
        .where((r) => _classId == null || r.classId == _classId)
        .toList();
    final ids = classes.keys.toList();
    return RefreshIndicator(
      onRefresh: _cubit.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          if (classes.length > 1)
            TeacherFilterChips(
              labels: [l10n.teacherAbsenceAllClasses, ...classes.values],
              selected: _classId == null ? 0 : ids.indexOf(_classId!) + 1,
              onSelected: (i) =>
                  setState(() => _classId = i == 0 ? null : ids[i - 1]),
            ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: AppStateView(
                icon: Icons.task_alt_rounded,
                title: _tab == 0
                    ? l10n.teacherAbsenceEmptyPending
                    : l10n.teacherAbsenceEmptyDone,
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
                    key: Key('teacher_absence_${r.id}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: r.studentName,
                    subtitle: [
                      r.className,
                      _day(r.sessionDate),
                      r.reason,
                    ].where((e) => e.isNotEmpty).join(' · '),
                    trailing: r.pending
                        ? null
                        : TeacherStatus(
                            teacherRequestStatus(l10n, r.status).$1,
                            tone: teacherRequestStatus(l10n, r.status).$2,
                          ),
                    onTap: () => _open(r),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Chi tiết một đơn: duyệt / từ chối kèm ghi chú (POST approve|reject).
class TeacherAbsenceRequestDetail extends StatefulWidget {
  const TeacherAbsenceRequestDetail({
    super.key,
    this.api,
    required this.request,
  });
  final TeacherApi? api;
  final TeacherAbsenceRequest request;
  @override
  State<TeacherAbsenceRequestDetail> createState() =>
      _TeacherAbsenceRequestDetailState();
}

class _TeacherAbsenceRequestDetailState
    extends State<TeacherAbsenceRequestDetail> {
  late final TeacherRequestsRepository _requests =
      teacherRepo<TeacherRequestsRepository>(
        widget.api,
        TeacherRequestsRepositoryImpl.new,
      );
  bool _busy = false;

  Future<void> _review({required bool approve}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final r = widget.request;
    final text = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _AbsenceReviewSheet(approve: approve, request: r),
    );
    if (text == null || !mounted) return;
    // Chống bấm 2 lần khi đang gửi
    setState(() => _busy = true);
    final result = await _requests.reviewAbsence(
      r.id,
      approve: approve,
      note: text,
    );
    if (!mounted) return;
    final failure = result.errorOrNull;
    if (failure == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve ? l10n.teacherAbsenceApproved : l10n.teacherAbsenceRejected,
          ),
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teacherFailureMessage(failure, l10n: l10n))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final r = widget.request;
    final (label, tone) = teacherRequestStatus(l10n, r.status);
    final sent = r.createdAt;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherAbsenceTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          TeacherDetailHeader(
            overline: l10n.teacherClassSessionLabel(
              r.className,
              '${r.sessionNumber}',
            ),
            title: r.studentName,
            status: TeacherStatus(label, tone: tone),
          ),
          TeacherSection(
            children: [
              TeacherKeyValue(
                l10n.teacherAbsenceSession,
                '${_day(r.sessionDate)} · ${r.startTime}–${r.endTime}',
              ),
              if (r.parentName.isNotEmpty)
                TeacherKeyValue(l10n.teacherAbsenceParent, r.parentName),
              if (sent != null)
                TeacherKeyValue(
                  l10n.teacherAbsenceSentAt,
                  DateFormat('dd/MM HH:mm').format(sent),
                ),
            ],
          ),
          TeacherSection(
            title: l10n.teacherAbsenceReason,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(r.reason, style: tt.bodyMedium),
              ),
            ],
          ),
          if (!r.pending && (r.reviewNote ?? '').isNotEmpty)
            TeacherSection(
              title: r.status == 'rejected'
                  ? l10n.teacherAbsenceRejectReason
                  : l10n.teacherAbsenceYourNote,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(r.reviewNote!, style: tt.bodyMedium),
                ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: r.pending
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('teacher_absence_reject'),
                        onPressed: _busy ? null : () => _review(approve: false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(l10n.teacherAbsenceReject),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        key: const Key('teacher_absence_approve'),
                        onPressed: _busy ? null : () => _review(approve: true),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.teacherAbsenceApprove),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _AbsenceReviewSheet extends StatefulWidget {
  const _AbsenceReviewSheet({required this.approve, required this.request});
  final bool approve;
  final TeacherAbsenceRequest request;
  @override
  State<_AbsenceReviewSheet> createState() => _AbsenceReviewSheetState();
}

class _AbsenceReviewSheetState extends State<_AbsenceReviewSheet> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final approve = widget.approve;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                approve
                    ? t.teacherAbsenceApproveTitle
                    : t.teacherAbsenceRejectTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                approve
                    ? t.teacherAbsenceApproveMessage(
                        widget.request.studentName,
                        _day(widget.request.sessionDate),
                      )
                    : t.teacherAbsenceRejectMessage,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('teacher_absence_review_note'),
                controller: _note,
                maxLength: 1000,
                minLines: 2,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: approve
                      ? t.teacherAbsenceNoteOptional
                      : t.teacherAbsenceRejectReason,
                ),
                validator: (value) => !approve && (value ?? '').trim().isEmpty
                    ? t.teacherLeaveReviewRejectNoteRequired
                    : null,
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('teacher_absence_review_confirm'),
                onPressed: () {
                  if (_form.currentState!.validate())
                    Navigator.pop(context, _note.text.trim());
                },
                child: Text(
                  approve ? t.teacherAbsenceApprove : t.teacherAbsenceReject,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
