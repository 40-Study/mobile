import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_review_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đơn xin nghỉ của giáo viên — GET /me/leave-requests; chỉ xem + huỷ đơn chờ.
/// Người duyệt được (GET /leave-requests có đơn) thấy thêm tab "Cần duyệt".
class TeacherLeaveRequestsScreen extends StatefulWidget {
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
  State<TeacherLeaveRequestsScreen> createState() =>
      _TeacherLeaveRequestsScreenState();
}

class _TeacherLeaveRequestsScreenState extends State<TeacherLeaveRequestsScreen>
    with SingleTickerProviderStateMixin {
  late final TeacherApi _api = widget._api ?? TeacherApi();
  int _revision = 0;
  String? _status;
  bool _busy = false;

  // Tab 0 "Cần duyệt", tab 1 "Của tôi"; null = ẩn tab (403/lỗi/không có đơn)
  List<TeacherLeaveRequest>? _review;
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.openReview ? 0 : 1,
  )..addListener(_onTab);

  @override
  void initState() {
    super.initState();
    _loadReview();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTab() {
    if (!_tabs.indexIsChanging && mounted) setState(() {});
  }

  Future<void> _loadReview() async {
    try {
      final rows = await teacherLeaveReviewRequests(_api);
      if (!mounted) return;
      // Đã hiện thì giữ tab dù danh sách rỗng sau khi duyệt hết
      setState(() => _review = rows.isEmpty && _review == null ? null : rows);
    } catch (_) {
      // 403 (không phải người duyệt) hay lỗi khác: không chặn tab "Của tôi"
    }
  }

  Future<void> _reload() async {
    setState(() => _revision++);
    await _loadReview();
  }

  Future<void> _openReview(TeacherLeaveRequest r) async {
    final changed = await teacherPush<bool>(
      context,
      TeacherLeaveReviewDetailScreen(
        api: _api,
        request: r,
        currentUserId: widget.currentUserId,
      ),
    );
    if (changed == true && mounted) await _loadReview();
  }

  Future<void> _create() async {
    final sent = await teacherPush<Object?>(
      context,
      TeacherLeaveRequestFormScreen(api: _api),
    );
    if (sent == true && mounted) setState(() => _revision++);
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
    if (!yes || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await teacherCancelLeaveRequest(_api, r.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherLeaveCancelDone)));
      setState(() => _revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(e, l10n: l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final review = _review;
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
              onRefresh: _loadReview,
            )
          : TeacherAsyncView<List<TeacherLeaveRequest>>(
              refreshToken: _revision,
              loading: const TeacherListPlaceholder(),
              load: () => teacherLeaveRequests(_api),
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
                  onRefresh: _reload,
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
                            for (final r in visible) _row(context, l10n, r),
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
      onTap: r.pending && !_busy ? () => _cancel(r) : null,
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
