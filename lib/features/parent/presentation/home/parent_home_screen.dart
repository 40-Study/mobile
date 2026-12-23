import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/widgets.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Trang chủ phụ huynh: vùng đầu teal 3 số · tấm trắng (Cần xử lý · Hôm
/// nay các con học · Buổi tiếp theo · Lối tắt · Nhận xét mới · Tuần này ·
/// Lớp đang học).
///
/// Thanh trên (lời chào + chọn con) do hero vẽ từ cấu hình shell.
class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({
    super.key,
    this.onNavigateToSchedule,
    this.onNavigateToLearning,
  });

  /// Chuyển sang tab Lịch học của shell.
  final VoidCallback? onNavigateToSchedule;

  /// Chuyển sang tab Học tập của shell.
  final VoidCallback? onNavigateToLearning;

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ParentHomeBloc>().add(const ParentHomeStarted());
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentHomeBloc>()
      ..add(const ParentHomeRefreshed());
    await bloc.stream.firstWhere(
      (s) => s is ParentHomeSuccess || s is ParentHomeFailure,
    );
  }

  void _retry(ParentHomeSection section) =>
      context.read<ParentHomeBloc>().add(ParentHomeSectionRetried(section));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParentHomeBloc, ParentHomeState>(
      builder: (context, state) => switch (state) {
        ParentHomeInitial() || ParentHomeLoading() => const Scaffold(
          body: ParentTabScaffold(
            hero: ParentTabHero(),
            sheetChildren: [_HomeLoading()],
            // Chủ đề mùa: cảnh + Owly chỉ ở tab Trang chủ
            showSeasonScene: true,
          ),
        ),
        ParentHomeFailure(:final error) => Scaffold(
          body: AppStateView(
            icon: Icons.cloud_off_rounded,
            title: AppLocalizations.of(context)!.parentHomeLoadFailedTitle,
            message: _loadErrorText(context, error),
            actionLabel: AppLocalizations.of(context)!.tryAgainButton,
            isError: true,
            onAction: () =>
                context.read<ParentHomeBloc>().add(const ParentHomeRefreshed()),
          ),
        ),
        // Chưa liên kết con + chủ đề mùa: vẫn có cảnh ở Trang chủ
        final ParentHomeSuccess s
            when s.children.isEmpty &&
                (context.seasonDecor?.hasScene ?? false) =>
          Scaffold(
            body: ParentTabScaffold(
              hero: const ParentTabHero(),
              onRefresh: _refresh,
              sheetChildren: [
                ?_syncError(context, s),
                ParentNoChildView(
                  onLinkChild: () => openManageChildren(context),
                ),
              ],
              showSeasonScene: true,
            ),
          ),
        final ParentHomeSuccess s when s.children.isEmpty => Scaffold(
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                ?_syncError(context, s),
                ParentNoChildView(
                  onLinkChild: () => openManageChildren(context),
                ),
              ],
            ),
          ),
        ),
        final ParentHomeSuccess s => Scaffold(
          body: ParentTabScaffold(
            hero: _hero(context, s),
            onRefresh: _refresh,
            sheetChildren: _sheetChildren(context, s),
            showSeasonScene: true,
          ),
        ),
      },
    );
  }

  Widget? _syncError(BuildContext context, ParentHomeSuccess s) =>
      s.childrenSyncFailure == null
      ? null
      : HomeInlineError(
          message: AppLocalizations.of(context)!.parentHomeChildrenSyncFailed,
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            AppSpacing.xs,
            AppSpacing.sm,
            0,
          ),
          onRetry: () =>
              context.read<ParentHomeBloc>().add(const ParentHomeRefreshed()),
        );

  static bool _allChildren(ParentHomeSuccess s) =>
      s.selectedChildId == null && s.children.length > 1;

  // Vùng đầu teal: 3 số (một con); "Cả nhà" chỉ có thanh trên
  Widget _hero(BuildContext context, ParentHomeSuccess s) {
    if (_allChildren(s)) return const ParentTabHero();
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scoreFormat = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;
    final rate = s.attendanceRate;
    final avg = s.analyticsStatus == HomeSectionStatus.success
        ? s.analytics?.averageScore
        : null;
    final overdue = s.alertsStatus == HomeSectionStatus.success
        ? s.alerts.where(_isOverdue).length
        : null;
    final partial = s.alerts.any((a) => a.partialNotice != null);
    final childId = s.selectedChildId ?? s.children.firstOrNull?.id;
    void push(WidgetBuilder builder) =>
        Navigator.of(context).push<void>(parentScopedRoute(context, builder));
    return ParentTabHero(
      key: const Key('home_overview_card'),
      stats: [
        ParentHeroStat(
          key: const Key('home_stat_attendance'),
          value: rate == null ? null : '${rate.round()}%',
          label: l10n.parentInsightsAttendanceRate,
          onTap: () => push((_) => ChildAttendanceScreen(childId: childId)),
        ),
        ParentHeroStat(
          key: const Key('home_stat_score'),
          value: avg == null ? null : scoreFormat.format(avg),
          label: l10n.parentInsightsAverageScore,
          onTap: () =>
              openParentInsights(context, initialTab: ParentInsightsTab.scores),
        ),
        ParentHeroStat(
          key: const Key('home_stat_overdue'),
          value: overdue == null ? null : '$overdue${partial ? '+' : ''}',
          label: l10n.parentInsightsOverdue,
          // Đỏ chỉ khi có bài quá hạn
          tone: (overdue ?? 0) > 0 ? ParentTone.danger : ParentTone.neutral,
          onTap: () =>
              push((_) => ParentHomeworkScreen(initialChildId: childId)),
        ),
      ],
    );
  }

  List<Widget> _sheetChildren(BuildContext context, ParentHomeSuccess s) {
    final l10n = AppLocalizations.of(context)!;
    final allChildren = _allChildren(s);
    final now = DateTime.now();
    final next = s.schedulesStatus == HomeSectionStatus.success
        ? HomeNextSession.pick(s.schedules, now)
        : null;
    final today = s.schedulesStatus == HomeSectionStatus.success
        ? HomeTodayTimeline.today(s.schedules, now)
        : const <ParentScheduleItem>[];
    final analytics = s.analytics;
    final comment = allChildren ? null : analytics?.insightText?.trim();
    // "Cả nhà" → null: màn con tự lấy con đang chọn từ scope cubit
    final childId = allChildren
        ? null
        : s.selectedChildId ?? s.children.firstOrNull?.id;
    void push(WidgetBuilder builder) =>
        Navigator.of(context).push<void>(parentScopedRoute(context, builder));
    final weekRecords = s.weekRecords;
    final classes = s.classes;
    return [
      ?_syncError(context, s),
      // Dữ liệu demo phải gắn nhãn
      if (!allChildren && analytics != null && analytics.isPreview)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            AppSpacing.xs,
            kParentSectionHPadding,
            0,
          ),
          child: Text(
            l10n.parentDemoDataBadge,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ),
        ),
      HomeTodoSection(
        items: _todoItems(context, s, allChildren),
        status: s.alertsStatus,
        errorMessage: _sectionErrorText(context, s.alertsErrorMessage),
        onRetry: () => _retry(ParentHomeSection.alerts),
      ),
      if (s.schedulesStatus == HomeSectionStatus.failure)
        HomeInlineError(
          message:
              _sectionErrorText(context, s.schedulesErrorMessage) ??
              l10n.parentP1UpcomingLoadFailed,
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            AppSpacing.sm,
            AppSpacing.sm,
            0,
          ),
          onRetry: () => _retry(ParentHomeSection.schedules),
        ),
      if (today.isNotEmpty)
        HomeTodayTimeline(
          sessions: today,
          now: now,
          accent: ParentTone.info.barColor(context),
          childNameOf: (item) => _scheduleChildName(s, item),
          onOpen: (item) => _openSession(context, s, item),
          onViewSchedule: widget.onNavigateToSchedule,
        ),
      // Hôm nay không còn buổi chưa xong → buổi kế tiếp (ngày khác)
      if (next != null && !today.contains(next))
        HomeNextSession(
          item: next,
          now: now,
          childName: allChildren ? _scheduleChildName(s, next) : null,
          onTap: () => _openSession(context, s, next),
        ),
      HomeShortcuts(
        onAbsence: () => openChildAbsenceForm(context, childId: childId),
        onAttendance: () =>
            push((_) => ChildAttendanceScreen(childId: childId)),
        onHomework: () =>
            push((_) => ParentHomeworkScreen(initialChildId: childId)),
        onMessage: () => openParentTeacherContacts(context),
      ),
      // Nhận xét mới: chỉ khi nguồn có nội dung
      if (comment != null && comment.isNotEmpty) ...[
        ParentSectionHeader(
          l10n.parentHomeLatestComment,
          actionLabel: l10n.parentInsightsTabReport,
          onAction: () => openParentInsights(context),
        ),
        ParentStatusRow(
          key: const Key('home_latest_comment'),
          title: analytics?.insightHighlight?.trim().isNotEmpty ?? false
              ? analytics!.insightHighlight!.trim()
              : comment,
          subtitle: analytics?.insightHighlight?.trim().isNotEmpty ?? false
              ? comment
              : null,
          tone: ParentTone.info,
          onTap: () => openParentInsights(context),
        ),
      ],
      // Tuần này: chỉ một con, cần điểm danh đã tải
      if (!allChildren && weekRecords != null)
        HomeWeekSection(
          summary: HomeWeekSummary.from(
            now: now,
            records: weekRecords,
            sessions: s.schedulesStatus == HomeSectionStatus.success
                ? s.schedules
                : const [],
          ),
          now: now,
          onOpen: () => push((_) => ChildAttendanceScreen(childId: childId)),
        ),
      if (classes != null && classes.isNotEmpty)
        HomeClassSection(
          classes: classes,
          analytics: s.analyticsStatus == HomeSectionStatus.success
              ? s.analyticsList
              : const [],
          showChildName: allChildren,
          onOpenLearning: widget.onNavigateToLearning,
          onOpenClass: (c) => push(
            (_) => ParentClassDetailScreen(
              classId: c.summary.id,
              childId: c.childId,
              childName: c.childName,
            ),
          ),
        ),
    ];
  }

  static bool _isOverdue(ParentAlertItem a) =>
      a.partialNotice == null &&
      (a.overdueNotice != null || a.type == ParentAlertType.overdue);

  String? _scheduleChildName(ParentHomeSuccess s, ParentScheduleItem item) {
    if (item.childName.isNotEmpty) return item.childName;
    return s.children.where((c) => c.id == item.childId).firstOrNull?.name;
  }

  void _openSession(
    BuildContext context,
    ParentHomeSuccess s,
    ParentScheduleItem item,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final child = s.children.where((c) => c.id == item.childId).firstOrNull;
    final session = item.toSession(
      fallbackChildName: child?.name,
      fallbackBadgeColor: child?.badgeColor,
      locationLabel: item.startAt == null
          ? null
          : HomeNextSession.placeLabel(l10n, item),
      lessonTopicFallback: l10n.parentScheduleTopicFallback(item.subjectName),
    );
    ParentSessionDetailScreen.open(context, session: session, child: child);
  }

  // Gộp cảnh báo + vắng chưa xin phép + đơn chờ trả, sắp theo mức ưu tiên
  List<HomeTodoItem> _todoItems(
    BuildContext context,
    ParentHomeSuccess s,
    bool allChildren,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    String? nameOf(String? childId) => !allChildren || childId == null
        ? null
        : s.children.where((c) => c.id == childId).firstOrNull?.name;
    // "Cả nhà": tên con đứng đầu dòng phụ
    String sub(String? childId, String text) =>
        [?nameOf(childId), if (text.isNotEmpty) text].join(' · ');
    // Thẻ việc gấp nhất: "An · Toán"; tóm tắt: "Toán (An)"
    String head(String? childId, String text) =>
        [?nameOf(childId), if (text.isNotEmpty) text].join(' · ');
    String short(String? childId, String text) {
      final child = nameOf(childId);
      return child == null ? text : l10n.homeRestTaskOfChild(text, child);
    }

    final items = <HomeTodoItem>[
      if (s.alertsStatus == HomeSectionStatus.success)
        for (final (i, a) in s.alerts.indexed)
          _alertItem(
            l10n,
            a,
            i,
            sub(a.childId, _alertSubtitle(l10n, a)),
            _alertAction(context, s, a),
            headOf: (text) => head(a.childId, text),
            shortOf: (text) => short(a.childId, text),
          ),
      for (final a in s.absenceTodos)
        HomeTodoItem(
          key: Key('home_absence_${a.record.id}'),
          title: l10n.parentHomeAbsentClass(
            a.record.className ?? l10n.parentP2UnknownClass,
          ),
          subtitle: sub(
            a.childId,
            a.record.date == null ? '' : formatChildShortDay(a.record.date!),
          ),
          status: l10n.parentAttendanceNotExcused,
          tone: HomeTodoTone.warning,
          headline: head(
            a.childId,
            l10n.parentHomeAbsentClass(
              a.record.className ?? l10n.parentP2UnknownClass,
            ),
          ),
          detail: [
            l10n.parentAttendanceNotExcused,
            if (a.record.date != null) formatChildShortDay(a.record.date!),
          ].join(' · '),
          restLabel: short(
            a.childId,
            a.record.className ?? l10n.parentP2UnknownClass,
          ),
          onTap: () => openChildAbsenceForm(
            context,
            childId: a.childId,
            initialClassId: a.record.classId,
            initialDate: a.record.date,
          ),
        ),
      for (final o in s.pendingOrders)
        HomeTodoItem(
          key: Key('home_order_${o.id}'),
          title: l10n.parentHomeTuitionAmount(formatVnd(o.totalAmount)),
          subtitle: sub(
            o.childId,
            o.expiresAt == null
                ? l10n.parentPaySectionPending
                : holdLabel(l10n, o.expiresAt!.toLocal(), now, compact: true),
          ),
          tone: HomeTodoTone.info,
          headline: head(
            o.childId,
            l10n.parentHomeTuitionAmount(formatVnd(o.totalAmount)),
          ),
          detail: o.expiresAt == null
              ? l10n.parentPaySectionPending
              : holdLabel(l10n, o.expiresAt!.toLocal(), now, compact: true),
          restLabel: short(
            o.childId,
            l10n.parentHomeTuitionAmount(formatVnd(o.totalAmount)),
          ),
          onTap: () => Navigator.of(context).push<void>(
            parentScopedRoute(
              context,
              (_) => ParentOrderDetailScreen(
                order: o,
                repository: diContainer<ParentPaymentRepository>(),
              ),
            ),
          ),
        ),
    ];
    // Sort ổn định: đỏ → cam → teal → trung tính
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final byTone = _toneRank(a.$2.tone).compareTo(_toneRank(b.$2.tone));
        return byTone != 0 ? byTone : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in indexed) item];
  }

  static int _toneRank(HomeTodoTone tone) => switch (tone) {
    HomeTodoTone.danger => 0,
    HomeTodoTone.warning => 1,
    HomeTodoTone.info => 2,
    HomeTodoTone.neutral => 3,
  };

  HomeTodoItem _alertItem(
    AppLocalizations l10n,
    ParentAlertItem alert,
    int index,
    String subtitle,
    VoidCallback? onTap, {
    required String Function(String text) headOf,
    required String Function(String text) shortOf,
  }) {
    final key = Key('home_alert_${index}_${alert.targetId}');
    final ownSub = _alertSubtitle(l10n, alert);
    final overdue = alert.overdueNotice;
    if (overdue != null) {
      final name = overdue.title?.trim();
      final title = name == null || name.isEmpty
          ? (alert.subjectName.isEmpty
                ? l10n.parentAlertHomework
                : alert.subjectName)
          : name;
      final subject = alert.subjectName.isEmpty ? title : alert.subjectName;
      return HomeTodoItem(
        key: key,
        title: title,
        subtitle: subtitle,
        status: l10n.parentHomeworkFilterOverdue,
        tone: HomeTodoTone.danger,
        onTap: onTap,
        due: HomeTodoDue.overdue,
        headline: headOf(subject),
        detail: [
          if (title != subject) title,
          if (ownSub.isNotEmpty) ownSub,
        ].join(' · '),
        restLabel: shortOf(title),
      );
    }
    final partial = alert.partialNotice;
    if (partial != null) {
      final total = partial.total;
      final scope = total != null && total > partial.loaded
          ? '${partial.loaded}/$total'
          : l10n.parentAlertPartialFirst(partial.loaded);
      final title = l10n.parentAlertPartialDetail(scope);
      return HomeTodoItem(
        key: key,
        title: title,
        subtitle: subtitle,
        status: l10n.parentAlertPartialTag,
        tone: HomeTodoTone.neutral,
        onTap: onTap,
        headline: headOf(title),
        detail: '',
        restLabel: shortOf(l10n.parentAlertPartialTag),
      );
    }
    final isOverdue = alert.type == ParentAlertType.overdue;
    final subject = alert.subjectName.isNotEmpty
        ? alert.subjectName
        : alert.tagLabel;
    final meta = alert.metaText.trim();
    return HomeTodoItem(
      key: key,
      title: alert.detail.isEmpty ? alert.subjectName : alert.detail,
      subtitle: subtitle,
      status: alert.tagLabel,
      tone: isOverdue ? HomeTodoTone.danger : HomeTodoTone.info,
      onTap: onTap,
      due: isOverdue
          ? HomeTodoDue.overdue
          : alert.type == ParentAlertType.dueToday
          ? HomeTodoDue.today
          : HomeTodoDue.none,
      headline: headOf(subject),
      // Mô tả + meta khi meta ngắn (giờ/hạn), tránh dòng phụ quá dài
      detail: [
        if (alert.detail.isNotEmpty) alert.detail,
        if (meta.isNotEmpty && meta.length <= _shortMetaLength) meta,
      ].join(' · '),
      restLabel: shortOf(subject.isEmpty ? alert.detail : subject),
    );
  }

  static const _shortMetaLength = 32;

  // Dòng phụ: "Hạn 30/11" cho bài quá hạn; alert khác giữ metaText sẵn
  String _alertSubtitle(AppLocalizations l10n, ParentAlertItem alert) {
    final overdue = alert.overdueNotice;
    if (overdue != null) {
      final due = DateTime.tryParse(overdue.dueDate)?.toLocal();
      return due == null
          ? ''
          : l10n.parentHomeworkDueAt(formatChildShortDay(due));
    }
    if (alert.partialNotice != null) return '';
    return alert.metaText;
  }

  /// Màn đích theo loại việc; null = chưa có màn phù hợp.
  VoidCallback? _alertAction(
    BuildContext context,
    ParentHomeSuccess s,
    ParentAlertItem alert,
  ) {
    final childId = alert.childId ?? s.selectedChildId;
    void push(WidgetBuilder builder) =>
        Navigator.of(context).push<void>(parentScopedRoute(context, builder));
    // Chưa preset bộ lọc: API filter của màn Bài tập đang đổi
    void openOverdueList() =>
        push((_) => ParentHomeworkScreen(initialChildId: childId));

    // List chưa tải đủ → mở danh sách bài quá hạn
    if (alert.partialNotice != null) return openOverdueList;
    switch (alert.type) {
      case ParentAlertType.overdue:
        final id = alert.targetId;
        if (id == null || id.isEmpty) return openOverdueList;
        return () => push(
          (_) => ParentHomeworkDetailScreen(homeworkId: id, childId: childId),
        );
      case ParentAlertType.scheduleChange:
      case ParentAlertType.dueToday:
      case ParentAlertType.upcomingExam:
        return widget.onNavigateToSchedule;
      case ParentAlertType.announcement:
        return null;
    }
  }
}

// Map lỗi bloc sang câu l10n cho Trang chủ
String _loadErrorText(BuildContext context, ParentLoadError error) {
  final l10n = AppLocalizations.of(context)!;
  return parentLoadErrorMessage(
    l10n,
    error,
    unknown: l10n.parentLoadErrorHomeUnknown,
  );
}

String? _sectionErrorText(BuildContext context, ParentLoadError? error) =>
    error == null ? null : _loadErrorText(context, error);

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 6; i++)
          const HomeSkeletonRow(horizontalPadding: kParentSectionHPadding),
      ],
    );
  }
}
