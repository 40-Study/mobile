import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_requests_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_review_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đơn xin nghỉ của giáo viên — GET /me/leave-requests; chỉ xem + huỷ đơn chờ.
/// Người duyệt được (GET /leave-requests có đơn) thấy thêm tab "Cần duyệt".
class TeacherLeaveRequestsScreen extends StatelessWidget {
  const TeacherLeaveRequestsScreen({
    super.key,
    TeacherApi? api,
    this.openReview = false,
    this.currentUserId,
  }) : _api = api;
  final TeacherApi? _api;

  /// Mở thẳng tab "Cần duyệt" khi tab này hiện.
  final bool openReview;

  /// Id người dùng hiện tại cho màn duyệt; null → đọc từ AuthStorage.
  final Future<String> Function()? currentUserId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherLeaveRequestsCubit(
      teacherRepo<TeacherRequestsRepository>(
        _api,
        TeacherRequestsRepositoryImpl.new,
      ),
    )..load(),
    child: _TeacherLeaveRequestsView(screen: this),
  );
}

class _TeacherLeaveRequestsView extends StatefulWidget {
  const _TeacherLeaveRequestsView({required this.screen});
  final TeacherLeaveRequestsScreen screen;
  @override
  State<_TeacherLeaveRequestsView> createState() =>
      _TeacherLeaveRequestsViewState();
}

class _TeacherLeaveRequestsViewState extends State<_TeacherLeaveRequestsView>
    with SingleTickerProviderStateMixin {
  TeacherApi? get _api => widget.screen._api;
  TeacherLeaveRequestsCubit get _cubit =>
      context.read<TeacherLeaveRequestsCubit>();

  // Lọc trạng thái thuần UI
  String? _status;

  // Tab 0 "Cần duyệt", tab 1 "Của tôi"
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.screen.openReview ? 0 : 1,
  )..addListener(_onTab);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTab() {
    if (_tabs.indexIsChanging || !mounted) return;
    setState(() {});
    // Như bản cũ: mở lại tab "Của tôi" thì tải lại đơn của mình.
    if (_tabs.index == 1) unawaited(_cubit.refreshMine());
  }

  Future<void> _openReview(TeacherLeaveRequest r) async {
    final cubit = _cubit;
    final changed = await teacherPush<bool>(
      context,
      TeacherLeaveReviewDetailScreen(
        api: _api,
        request: r,
        currentUserId: widget.screen.currentUserId,
      ),
    );
    if (changed == true && mounted) await cubit.loadReview();
  }

  Future<void> _create() async {
    final cubit = _cubit;
    final sent = await teacherPush<Object?>(
      context,
      TeacherLeaveRequestFormScreen(api: _api),
    );
    if (sent == true && mounted) await cubit.refreshMine();
  }

  Future<void> _cancel(TeacherLeaveRequest r) async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await teacherConfirmSheet(
      context,
      title: l10n.teacherLeaveCancelTitle,
      message: [r.className, _when(r)].where((e) => e.isNotEmpty).join(' · '),
      confirmLabel: l10n.teacherLeaveCancel,
      cancelLabel: l10n.teacherLeaveKeep,
      danger: true,
    );
    if (!yes || !mounted || _cubit.state.busy) return;
    final cubit = _cubit;
    await cubit.cancel(r.id);
    if (!mounted) return;
    final cancel = cubit.state.cancel;
    final failure = cancel.failure;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.teacherLeaveCancelDone
              : teacherFailureMessage(failure, l10n: l10n),
        ),
      ),
    );
  }

  String _when(TeacherLeaveRequest r) {
    final d = r.sessionDate;
    if (d == null) return '';
    return '${teacherShortDay(d)} · ${r.startTime}';
  }

  (String, TeacherTone) _statusOf(AppLocalizations l10n, String status) =>
      switch (status) {
        'pending' => (l10n.teacherLeavePending, TeacherTone.warning),
        'approved' => (l10n.teacherLeaveApproved, TeacherTone.success),
        'rejected' => (l10n.teacherLeaveRejected, TeacherTone.danger),
        'cancelled' => (l10n.teacherLeaveCancelledStatus, TeacherTone.neutral),
        _ => (status, TeacherTone.neutral),
      };

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherLeaveRequestsCubit, TeacherLeaveRequestsState>(
        builder: _build,
      );

  Widget _build(BuildContext context, TeacherLeaveRequestsState state) {
    final l10n = AppLocalizations.of(context)!;
    final review = state.review;
    final showReview = review != null && _tabs.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherLeaveTitle),
        bottom: review == null
            ? null
            : TabBar(
                controller: _tabs,
                tabs: [
                  Tab(
                    key: const Key('teacher_leave_tab_review'),
                    text: l10n.teacherLeaveTabReview(
                      review.where((r) => r.pending).length,
                    ),
                  ),
                  Tab(
                    key: const Key('teacher_leave_tab_mine'),
                    text: l10n.teacherLeaveTabMine,
                  ),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('teacher_leave_new'),
            tooltip: l10n.teacherLeaveNew,
            onPressed: _create,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: showReview
          ? TeacherLeaveReviewList(
              items: review,
              onOpen: _openReview,
              onRefresh: _cubit.loadReview,
            )
          : TeacherLoadView<List<TeacherLeaveRequest>>(
              state: state.mine,
              loading: const TeacherListPlaceholder(),
              onRetry: _cubit.retryMine,
              builder: (context, rows) {
                if (rows.isEmpty) {
                  return _Empty(onCreate: _create);
                }
                // Chỉ hiện chip của trạng thái đang có
                final statuses = [
                  for (final s in const [
                    'pending',
                    'approved',
                    'rejected',
                    'cancelled',
                  ])
                    if (s == 'pending' || rows.any((r) => r.status == s)) s,
                ];
                final visible = rows
                    .where((r) => _status == null || r.status == _status)
                    .toList();
                return RefreshIndicator(
                  onRefresh: _cubit.refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      TeacherFilterChips(
                        labels: [
                          l10n.teacherLeaveAll,
                          for (final s in statuses) _statusOf(l10n, s).$1,
                        ],
                        selected: _status == null
                            ? 0
                            : statuses.indexOf(_status!) + 1,
                        onSelected: (i) => setState(
                          () => _status = i == 0 ? null : statuses[i - 1],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          children: teacherDivided(context, [
                            for (final r in visible)
                              _row(context, l10n, r, state.busy),
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    TeacherLeaveRequest r,
    bool busy,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final (label, tone) = _statusOf(l10n, r.status);
    final d = r.sessionDate;
    final reviewedAt = r.reviewedAt;
    final sub = r.substituteName == null || r.substituteName!.isEmpty
        ? r.reason
        : l10n.teacherLeaveSubstituteSub(r.reason, r.substituteName!);
    return InkWell(
      onTap: r.pending && !busy ? () => _cancel(r) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  children: [
                    Text(
                      d == null ? '—' : d.day.toString().padLeft(2, '0'),
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (d != null)
                      Text(
                        l10n.teacherLeaveMonthShort('${d.month}'),
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        r.className,
                        if (r.sessionNumber > 0)
                          l10n.teacherSchedSessionNo(r.sessionNumber),
                      ].join(' · '),
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    if (!r.pending && reviewedAt != null)
                      Text(
                        l10n.teacherLeaveReviewedAt(
                          '${teacherShortDay(reviewedAt)} · '
                          '${DateFormat('HH:mm').format(reviewedAt)}',
                        ),
                        key: Key('teacher_leave_reviewed_at_${r.id}'),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    // Phản hồi của người duyệt (BE trả review_note)
                    if (!r.pending && (r.reviewNote ?? '').trim().isNotEmpty)
                      Text(
                        l10n.teacherLeaveReviewNote(r.reviewNote!.trim()),
                        key: Key('teacher_leave_review_${r.id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TeacherStatus(label, tone: tone),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onCreate});
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_note_outlined, size: 36, color: cs.outline),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.teacherLeaveEmpty,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onCreate,
              child: Text(l10n.teacherLeaveNew),
            ),
          ],
        ),
      ),
    );
  }
}
