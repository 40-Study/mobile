import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/schedule/parent_session_actions_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/data/models/parent_session_detail_model.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/learning/insights/parent_learning_insights_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/schedule/widgets/widgets.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

/// Màn hình Chi tiết ca học dành cho Phụ huynh.
/// Tuân thủ: Locked Child Context, View-only, Back navigation, Real data.
class ParentSessionDetailScreen extends StatefulWidget {
  const ParentSessionDetailScreen({
    super.key,
    required this.session,
    this.child,
    this.learningRepository,
    this.absenceRepository,
    this.onMessageTeacher,
  });

  final ParentScheduleSession session;
  final FamilyScopeChild? child;

  /// Inject cho test; mặc định lấy từ DI.
  final ParentLearningRepository? learningRepository;
  final ChildAbsenceRepository? absenceRepository;

  /// Mặc định [openParentTeacherChat]; inject cho test.
  final void Function(BuildContext context, String instructorId)?
  onMessageTeacher;

  static Future<void> open(
    BuildContext context, {
    required ParentScheduleSession session,
    FamilyScopeChild? child,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            ParentSessionDetailScreen(session: session, child: child),
      ),
    );
  }

  @override
  State<ParentSessionDetailScreen> createState() =>
      _ParentSessionDetailScreenState();
}

class _ParentSessionDetailScreenState extends State<ParentSessionDetailScreen>
    with SingleTickerProviderStateMixin {
  late final ParentSessionDetail _detail;
  late final TabController _tabController;
  late final ParentSessionActionsCubit _actions;
  ChildAbsenceRepository? _absenceRepository;
  // Chặn bấm 2 lần push 2 form
  bool _openingAbsence = false;

  @override
  void initState() {
    super.initState();
    _detail = ParentSessionDetail.fromSession(
      widget.session,
      child: widget.child,
    );
    _absenceRepository =
        widget.absenceRepository ??
        (diContainer.isRegistered<ChildAbsenceRepository>()
            ? diContainer<ChildAbsenceRepository>()
            : null);
    final session = widget.session;
    _actions = ParentSessionActionsCubit(
      childId: session.childId,
      sessionId: session.id,
      classId: session.classId,
      sessionStart: session.startTime,
      isUpcoming: session.status == ParentSessionStatus.upcoming,
      learningRepository:
          widget.learningRepository ??
          (diContainer.isRegistered<ParentLearningRepository>()
              ? diContainer<ParentLearningRepository>()
              : null),
      absenceRepository: _absenceRepository,
    )..load();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _detail.isCompleted ? 1 : 0,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _actions.close();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: _buildAppBar(context, cs),
      body: TabBarView(
        controller: _tabController,
        children: [_buildOverviewTab(cs), _buildAnalysisTab(cs)],
      ),
      bottomNavigationBar:
          BlocBuilder<ParentSessionActionsCubit, ParentSessionActionsState>(
            bloc: _actions,
            builder: (context, actions) => SessionDetailBottomBar(
              isCompleted: _detail.isCompleted,
              onTeacherChat: actions.canMessageTeacher
                  ? () => _openTeacherChatSheet(context)
                  : null,
              onReminder: () => _showReminderActionSheet(context),
              onAbsenceRequest: actions.canRequestAbsence
                  ? () => _openAbsenceForm(context)
                  : null,
            ),
          ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ColorScheme cs) {
    final tt = Theme.of(context).textTheme;
    final isDone = _detail.isCompleted;
    final lessonTitle = _detail.session.lessonTopic.isNotEmpty
        ? _detail.session.lessonTopic
        : _detail.session.subjectName;
    final l10n = AppLocalizations.of(context)!;
    final dateStr = _formatDayOfWeekAndDate(l10n, _detail.session.startTime);
    final className = _detail.className;
    final subtitle =
        _detail.studentMajor ??
        (className != null
            ? l10n.parentSessionClassLabel(className)
            : _detail.session.subjectName);

    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0.5,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: cs.slate800,
          size: 20,
        ),
        onPressed: () => Navigator.of(context).pop(),
        tooltip: l10n.goBack,
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.parentSessionLessonTitle(
              lessonTitle,
              _detail.session.childName,
            ),
            style: tt.titleMedium?.copyWith(
              color: cs.slate900,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            '$subtitle · $dateStr',
            style: tt.labelSmall?.copyWith(
              color: cs.slate500,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: cs.slate700, size: 22),
          onSelected: (val) => _handleMenuAction(context, val),
          itemBuilder: (ctx) => [
            // Chưa có calendar/giáo trình/báo cáo API → disable thay vì báo giả
            _buildMenuItem(
              'calendar',
              Icons.event_note_outlined,
              AppLocalizations.of(context)!.parentLabelUnavailable(
                AppLocalizations.of(context)!.parentAddToCalendar,
              ),
              enabled: false,
            ),
            _buildMenuItem(
              'share',
              Icons.share_outlined,
              l10n.parentSessionShareMenu,
            ),
            _buildMenuItem(
              'lesson',
              Icons.menu_book_outlined,
              AppLocalizations.of(context)!.parentLabelUnavailable(
                AppLocalizations.of(context)!.parentSyllabusDetails,
              ),
              enabled: false,
            ),
            if (isDone)
              _buildMenuItem(
                'feedback',
                Icons.star_outline_rounded,
                l10n.parentSessionFeedbackMenu,
              ),
            _buildMenuItem(
              'report',
              Icons.flag_outlined,
              AppLocalizations.of(context)!.parentLabelUnavailable(
                AppLocalizations.of(context)!.parentReportQuestion,
              ),
              enabled: false,
            ),
          ],
        ),
        const SizedBox(width: 4),
      ],
      bottom: TabBar(
        controller: _tabController,
        labelColor: cs.primary,
        unselectedLabelColor: cs.slate500,
        indicatorColor: cs.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: tt.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(text: l10n.tabOverview),
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.parentSessionResultsTab),
                if (isDone) ...[
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(
    String value,
    IconData icon,
    String text, {
    bool enabled = true,
  }) {
    return PopupMenuItem(
      value: value,
      enabled: enabled,
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ColorScheme cs) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionChildIdentityCard(detail: _detail),
          const SizedBox(height: 12),
          if (_detail.hasRescheduleInfo) ...[
            SessionRescheduleBanner(detail: _detail),
            const SizedBox(height: 12),
          ],
          SessionHeroCard(
            detail: _detail,
            onTeacherChatTap: () => _openTeacherChatSheet(context),
          ),
          const SizedBox(height: 16),
          if (_detail.isCompleted) ...[
            SessionPreparationSection(
              detail: _detail,
              onDownloadMaterial: _handleDownloadMaterial,
            ),
            const SizedBox(height: 16),
            SessionRecordingVideoSection(detail: _detail),
            const SizedBox(height: 16),
          ] else ...[
            SessionPreparationSection(
              detail: _detail,
              onDownloadMaterial: _handleDownloadMaterial,
            ),
            const SizedBox(height: 16),
            SessionParentGuidanceCard(detail: _detail),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalysisTab(ColorScheme cs) {
    final tt = Theme.of(context).textTheme;
    if (!_detail.isCompleted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: AppSpacing.paddingLg,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  size: 36,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.parentSessionNotStartedTitle,
                style: tt.titleMedium?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.parentSessionNotStartedBody,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.slate500, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quiz chỉ hiện khi có data; sheet đáp án là mẫu → chỉ preview
          if ((_detail.completedAnalysis?.quizTotalQuestions ?? 0) > 0) ...[
            SessionQuizResultCard(
              detail: _detail,
              onViewDetailsTap: _detail.isPreview
                  ? () => showQuizAnswersSheet(context)
                  : null,
            ),
            const SizedBox(height: 14),
          ],
          SessionTeacherFeedbackCard(detail: _detail),
          const SizedBox(height: 14),
          SessionHomeworkNextStepCard(
            detail: _detail,
            onInsightsTap: _handleInsightsTap,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // ACTIONS
  // =========================================================================

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'share':
        showShareSessionSheet(
          context,
          childName: _detail.session.childName,
          subjectName: _detail.session.subjectName,
          timeRangeText: _detail.session.timeRangeText,
          startTime: _detail.session.startTime,
          roomOrPlatform: _detail.session.roomOrPlatform,
          instructorName: _detail.session.instructorName,
        );
      case 'feedback':
        _openFeedbackSheet(context);
    }
  }

  Future<void> _handleDownloadMaterial(SessionMaterial mat) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final uri = mat.downloadUrl == null ? null : Uri.tryParse(mat.downloadUrl!);
    // Chỉ mở khi có link thật, không báo "đang tải" giả
    var opened = false;
    if (uri != null && uri.hasScheme) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.parentMaterialNoLink(mat.fileName)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleInsightsTap() {
    // Điều hướng thật sang màn Insights của con
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ParentLearningInsightsScreen(
          childId: _detail.session.childId,
          childName: _detail.session.childName,
        ),
      ),
    );
  }

  // Mở form tạo đơn thật, chọn sẵn buổi này
  Future<void> _openAbsenceForm(BuildContext context) async {
    final repo = _absenceRepository;
    if (repo == null || _openingAbsence) return;
    _openingAbsence = true;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final created = await Navigator.of(context).push<AbsenceRequest>(
        MaterialPageRoute<AbsenceRequest>(
          builder: (_) => ChildAbsenceFormScreen(
            childId: widget.session.childId,
            repository: repo,
            initialSessionId: widget.session.id,
          ),
        ),
      );
      if (created == null || !mounted) return;
      // Chỉ khoá nút khi đơn vừa gửi là của buổi này
      if (created.sessionId == widget.session.id) _actions.absenceCreated();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.parentP2AbsenceCreatedNotice)),
      );
    } finally {
      _openingAbsence = false;
    }
  }

  void _openTeacherChatSheet(BuildContext context) {
    final instructorId = _actions.state.instructorId;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => TeacherChatBottomSheet(
        teacher:
            _detail.teacherInfo ??
            TeacherDetailInfo(fullName: _detail.session.instructorName),
        onMessage: instructorId == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                (widget.onMessageTeacher ?? openParentTeacherChat)(
                  context,
                  instructorId,
                );
              },
      ),
    );
  }

  void _openFeedbackSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SessionFeedbackBottomSheet(
        subjectName: _detail.session.subjectName,
        instructorName: _detail.session.instructorName,
      ),
    );
  }

  void _showReminderActionSheet(BuildContext context) {
    showReminderActionSheet(
      context,
      childName: _detail.session.childName,
      homeworkTitle: _detail.completedAnalysis?.homeworkTitle,
    );
  }

  String _formatDayOfWeekAndDate(AppLocalizations l10n, DateTime date) {
    final wd = parentWeekdayName(l10n, date.weekday);
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$wd, $d/$m';
  }
}
