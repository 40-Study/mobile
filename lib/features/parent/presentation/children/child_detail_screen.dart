import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_assistant_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết con (v7): khối tóm tắt · thông tin · lối theo dõi · huỷ liên kết.
///
/// Dùng [ParentLinkCubit] có sẵn trên cây (mở từ Quản lý con) hoặc tự tạo.
/// Huỷ liên kết xong → pop(true).
class ChildDetailScreen extends StatelessWidget {
  const ChildDetailScreen({
    super.key,
    required this.child,
    this.onOpenLearning,
    this.linkRepository,
    this.stats,
  });

  final UserModel child;

  /// Số liệu tóm tắt (Trang chủ đã tải); null → khối chỉ có tên.
  final ChildDetailStats? stats;

  /// Chuyển sang tab Học tập của shell; null → mở Phân tích.
  final VoidCallback? onOpenLearning;

  /// Inject cho test khi màn tự tạo cubit.
  final ParentLinkRepository? linkRepository;

  /// Mở màn (mang scope con); trả true khi đã huỷ liên kết.
  static Future<bool> open(
    BuildContext context,
    UserModel child, {
    VoidCallback? onOpenLearning,
  }) async {
    // Lấy số liệu sẵn có của Trang chủ, không gọi API thêm
    final stats = ChildDetailStats.fromHome(
      context.read<ParentHomeBloc?>()?.state,
      child.id,
    );
    final unlinked = await Navigator.of(context).push<bool>(
      parentScopedRoute(
        context,
        (_) => ChildDetailScreen(
          child: child,
          onOpenLearning: onOpenLearning,
          stats: stats,
        ),
      ),
    );
    return unlinked ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (context.read<ParentLinkCubit?>() != null) {
      return _ChildDetailView(
        child: child,
        onOpenLearning: onOpenLearning,
        stats: stats,
        ownsCubit: false,
      );
    }
    return BlocProvider(
      create: (_) => ParentLinkCubit(
        linkRepository ??
            ParentLinkRepositoryImpl(
              apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                  ? diContainer<ParentHomeApiClient>()
                  : null,
            ),
      ),
      child: _ChildDetailView(
        child: child,
        onOpenLearning: onOpenLearning,
        stats: stats,
        ownsCubit: true,
      ),
    );
  }
}

class _ChildDetailView extends StatelessWidget {
  const _ChildDetailView({
    required this.child,
    required this.onOpenLearning,
    required this.stats,
    required this.ownsCubit,
  });

  final UserModel child;
  final VoidCallback? onOpenLearning;
  final ChildDetailStats? stats;

  /// Cubit riêng → tự hiện SnackBar (Quản lý con đã lo khi dùng chung).
  final bool ownsCubit;

  String _name(AppLocalizations l10n) =>
      child.fullName ?? child.username ?? l10n.parentChildNoName;

  // Chọn con này trong scope trước khi mở màn một con
  void _selectChild(BuildContext context) =>
      context.read<ParentChildScopeCubit?>()?.childSelected(child.id);

  void _push(BuildContext context, Widget Function() page) {
    _selectChild(context);
    Navigator.of(
      context,
    ).push<void>(parentScopedRoute<void>(context, (_) => page()));
  }

  void _openLearning(BuildContext context, String name) {
    _selectChild(context);
    final switchTab = onOpenLearning;
    if (switchTab == null) {
      openParentInsights(context, childId: child.id, childName: name);
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
    switchTab();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = _name(l10n);
    final className = context
        .read<ParentChildScopeCubit?>()
        ?.state
        .childById(child.id)
        ?.className;
    final info = <(String, String?)>[
      (l10n.emailLabel, child.email),
      (l10n.phoneLabel, child.phone),
      (l10n.dateOfBirthLabel, child.dateOfBirth),
    ].where((e) => e.$2 != null && e.$2!.trim().isNotEmpty).toList();

    return MultiBlocListener(
      listeners: [
        // Server đã gỡ liên kết → về màn trước để reload
        BlocListener<ParentLinkCubit, ParentLinkState>(
          listenWhen: (prev, curr) =>
              prev.childrenSyncSeq != curr.childrenSyncSeq,
          listener: (context, _) => Navigator.of(context).pop(true),
        ),
        if (ownsCubit)
          BlocListener<ParentLinkCubit, ParentLinkState>(
            listenWhen: (prev, curr) =>
                curr.notice != null && prev.notice != curr.notice,
            listener: (context, state) {
              final notice = state.notice!;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(l10n.parentLinkNoticeMessage(notice)),
                    backgroundColor: notice.isError
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                );
            },
          ),
      ],
      child: BlocSelector<ParentLinkCubit, ParentLinkState, (bool, bool)>(
        selector: (s) => (s.unlinkingChildId == child.id, s.isBusy),
        builder: (context, flags) {
          final (unlinking, busy) = flags;
          return PopScope(
            // Giữ route tới khi DELETE xong để kết quả sync về màn trước
            canPop: !unlinking,
            child: Scaffold(
              appBar: AppBar(title: Text(l10n.parentChildDefaultName)),
              body: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  ParentSummaryBlock(
                    title: name,
                    subtitle: className,
                    stats: _summaryStats(context, l10n, name),
                  ),
                  if (info.isNotEmpty) ...[
                    AppSpacing.vGap8,
                    for (final (label, value) in info)
                      ParentKeyValueRow(label: label, value: value!),
                  ],
                  ParentFlatSection(
                    children: [
                      AppListRow(
                        key: const Key('child_detail_ai'),
                        leading: const _AiRowIcon(),
                        title: l10n.parentAiEntryTitle(name),
                        subtitle: l10n.parentAiEntrySubtitle,
                        onTap: () {
                          _selectChild(context);
                          openParentAiAssistant(
                            context,
                            childId: child.id,
                            fallbackChild: FamilyScopeChild.fromUserModel(
                              child,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  ParentFlatSection(
                    title: l10n.parentDrawerGroupTrack,
                    children: [
                      AppListRow(
                        key: const Key('child_detail_attendance'),
                        title: l10n.parentDrawerAttendance,
                        onTap: () => _push(
                          context,
                          () => ChildAttendanceScreen(
                            childId: child.id,
                            childName: name,
                          ),
                        ),
                      ),
                      AppListRow(
                        key: const Key('child_detail_absence'),
                        title: l10n.parentDrawerAbsence,
                        onTap: () => _push(
                          context,
                          () => ChildAbsenceScreen(
                            childId: child.id,
                            childName: name,
                          ),
                        ),
                      ),
                      AppListRow(
                        key: const Key('child_detail_learning'),
                        title: l10n.parentLearning,
                        onTap: () => _openLearning(context, name),
                      ),
                      AppListRow(
                        key: const Key('child_detail_teachers'),
                        title: l10n.parentDrawerTeachers,
                        onTap: () {
                          _selectChild(context);
                          openParentTeacherContacts(context);
                        },
                      ),
                    ],
                  ),
                  AppSpacing.vGap16,
                  ParentActionRow(
                    key: Key('unlink_child_${child.id}'),
                    label: l10n.parentUnlinkChild,
                    destructive: true,
                    busy: unlinking,
                    onTap: busy ? null : () => _confirmUnlink(context, name),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Chỉ hiện số có dữ liệu; thiếu hết → khối chỉ có tên
  List<ParentSummaryStat> _summaryStats(
    BuildContext context,
    AppLocalizations l10n,
    String name,
  ) {
    final s = stats;
    if (s == null) return const [];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scoreFormat = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;
    final rate = s.attendanceRate;
    final avg = s.averageScore;
    final overdue = s.overdueCount;
    return [
      if (rate != null)
        ParentSummaryStat(
          key: const Key('child_detail_stat_attendance'),
          value: '${rate.round()}%',
          label: l10n.parentInsightsAttendanceRate,
          onTap: () => _push(
            context,
            () => ChildAttendanceScreen(childId: child.id, childName: name),
          ),
        ),
      if (avg != null)
        ParentSummaryStat(
          key: const Key('child_detail_stat_score'),
          value: scoreFormat.format(avg),
          label: l10n.parentInsightsAverageScore,
          onTap: () {
            _selectChild(context);
            openParentInsights(
              context,
              initialTab: ParentInsightsTab.scores,
              childId: child.id,
              childName: name,
            );
          },
        ),
      if (overdue != null)
        ParentSummaryStat(
          key: const Key('child_detail_stat_overdue'),
          value: '$overdue${s.overduePartial ? '+' : ''}',
          label: l10n.parentInsightsOverdue,
          tone: overdue > 0 ? ParentTone.danger : ParentTone.neutral,
          onTap: () => _push(
            context,
            () => ParentHomeworkScreen(initialChildId: child.id),
          ),
        ),
    ];
  }

  Future<void> _confirmUnlink(BuildContext context, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.parentUnlinkChildTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              Text(
                l10n.parentUnlinkChildContent(name),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              AppButton(
                key: const Key('unlink_child_confirm'),
                label: l10n.parentUnlinkChild,
                variant: AppButtonVariant.danger,
                onPressed: () => Navigator.pop(ctx, true),
              ),
              AppSpacing.vGap12,
              AppButton(
                label: l10n.parentNo,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ParentLinkCubit>().unlinkChild(child.id);
  }
}

/// Ô icon trợ lý của dòng "Hỏi trợ lý về {con}".
class _AiRowIcon extends StatelessWidget {
  const _AiRowIcon();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: AppRadius.borderMd,
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 20,
          color: cs.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// Số liệu tóm tắt một con, lấy từ state Trang chủ đã tải.
@immutable
class ChildDetailStats {
  const ChildDetailStats({
    this.attendanceRate,
    this.averageScore,
    this.overdueCount,
    this.overduePartial = false,
  });

  /// 0–100.
  final double? attendanceRate;
  final double? averageScore;
  final int? overdueCount;

  /// Danh sách quá hạn chưa tải đủ → "n+".
  final bool overduePartial;

  /// null khi Trang chủ chưa có số nào của [childId].
  static ChildDetailStats? fromHome(ParentHomeState? state, String childId) {
    if (state is! ParentHomeSuccess) return null;
    final single =
        state.selectedChildId ??
        (state.children.length == 1 ? state.children.first.id : null);
    final isSingle = single == childId;
    final rate = isSingle ? state.attendanceRate : null;
    final avg = state.analyticsStatus != HomeSectionStatus.success
        ? null
        : isSingle
        ? state.analytics?.averageScore
        : state.analyticsList
              .where((a) => a.childId == childId)
              .firstOrNull
              ?.averageScore;
    // Alert chỉ đủ khi đang xem con này hoặc cả nhà
    final alertsCover =
        state.alertsStatus == HomeSectionStatus.success &&
        (isSingle || state.selectedChildId == null);
    final alerts = alertsCover
        ? state.alerts
              .where(
                (a) => a.childId == childId || (isSingle && a.childId == null),
              )
              .toList()
        : null;
    final overdue = alerts
        ?.where(
          (a) =>
              a.partialNotice == null &&
              (a.overdueNotice != null || a.type == ParentAlertType.overdue),
        )
        .length;
    if (rate == null && avg == null && overdue == null) return null;
    return ChildDetailStats(
      attendanceRate: rate,
      averageScore: avg,
      overdueCount: overdue,
      overduePartial: alerts?.any((a) => a.partialNotice != null) ?? false,
    );
  }
}
