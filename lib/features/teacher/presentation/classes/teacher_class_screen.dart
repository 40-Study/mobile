import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_detail_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart'
    show teacherJoinLive, teacherLiveErrorText;
import 'package:study/features/teacher/presentation/ai/teacher_ai_assistant_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/teacher_start_now_sheet.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_overview.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_sessions_panel.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_students_panel.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Chi tiết lớp: 4 tab Tổng quan · Buổi · Học sinh · Bài tập (thay cho màn Công cụ lớp).
class TeacherClassScreen extends StatelessWidget {
  const TeacherClassScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.workplaceLabel,
    this.clock,
  });
  final TeacherApi api;
  final String classId;
  final String workplaceLabel;

  /// Giờ hiện tại cho sheet Dạy ngay (test cố định giờ).
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherClassDetailCubit(
      classes: teacherRepo<TeacherClassRepository>(
        api,
        TeacherClassRepositoryImpl.new,
      ),
      classId: classId,
    )..load(),
    child: _TeacherClassView(screen: this),
  );
}

class _TeacherClassView extends StatefulWidget {
  const _TeacherClassView({required this.screen});
  final TeacherClassScreen screen;
  @override
  State<_TeacherClassView> createState() => _TeacherClassViewState();
}

class _TeacherClassViewState extends State<_TeacherClassView> {
  TeacherClassScreen get _screen => widget.screen;
  TeacherClassDetailCubit get _cubit => context.read<TeacherClassDetailCubit>();
  void _reload() => _cubit.refresh();

  /// Dạy ngay chỉ cho lớp active + người có quyền ghi lớp (như tạo buổi).
  bool _canStartNow(TeacherClassData detail) =>
      detail.canManage && detail.json['status'] == 'active';

  Future<void> _startNow(TeacherClassData detail) async {
    if (_cubit.state.joining) return;
    final liveId = _cubit.state.openLiveId;
    if (liveId != null) return _enterRoom(liveId);
    final result = await showTeacherStartNowSheet(
      context,
      api: _screen.api,
      classId: detail.id,
      clock: _screen.clock,
    );
    if (result == null || !mounted) return;
    _cubit.liveOpened(result.livestreamId);
    await _enterRoom(result.livestreamId);
  }

  /// Vào phòng bằng luồng join sẵn có; rời phòng thì tải lại chi tiết lớp.
  Future<void> _enterRoom(String liveId) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit..setJoining(true);
    try {
      final ended = await teacherJoinLive(context, _screen.api, liveId);
      if (ended && mounted) cubit.liveClosed();
    } catch (error) {
      if (!mounted) return;
      // Phòng có thể đã đóng → lần sau bấm Dạy ngay tạo/lấy lại buổi
      cubit.liveClosed();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(teacherLiveErrorText(error, l10n))),
      );
    } finally {
      if (mounted) {
        cubit.setJoining(false);
        _reload();
      }
    }
  }

  Widget _startNowFooter(
    TeacherClassData detail,
    TeacherClassDetailState state,
    AppLocalizations l10n,
  ) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: FilledButton.icon(
        key: const Key('teacher_class_start_now'),
        onPressed: state.joining ? null : () => _startNow(detail),
        icon: const Icon(Icons.videocam_outlined),
        label: Text(
          state.openLiveId != null
              ? l10n.teacherStartNowOpenRoom
              : l10n.teacherStartNowAction,
        ),
      ),
    ),
  );

  Future<void> _edit(TeacherClassData detail) async {
    await teacherPush<Object?>(
      context,
      TeacherClassEditor(api: _screen.api, classData: detail),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherClassDetailCubit, TeacherClassDetailState>(
        builder: _content,
      );

  Widget _content(BuildContext context, TeacherClassDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    final detail = state.detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherClassTitle),
        actions: [
          if (detail != null && detail.canManage)
            IconButton(
              tooltip: l10n.teacherClassEditShort,
              onPressed: () => _edit(detail),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      bottomNavigationBar: detail != null && _canStartNow(detail)
          ? _startNowFooter(detail, state, l10n)
          : null,
      body: TeacherLoadView<TeacherClassData>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, detail) => DefaultTabController(
          length: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeacherDetailHeader(
                overline: _screen.workplaceLabel,
                title: detail.name,
                // Sĩ số đã có ở số liệu Tổng quan, đầu màn chỉ báo lưu trữ
                status: detail.archived
                    ? TeacherStatus(
                        teacherStatus('archived', l10n: l10n),
                        tone: TeacherTone.neutral,
                      )
                    : null,
              ),
              if (detail.archived)
                TeacherNote(
                  text: l10n.teacherClassArchivedReadOnly,
                  tone: TeacherTone.neutral,
                  icon: Icons.lock_outline_rounded,
                ),
              // Bản xem trước không gọi AI thật
              if (_screen.api is! TeacherPreviewApi)
                _AskAssistantRow(
                  onTap: () => openTeacherAiAssistant(
                    context,
                    api: _screen.api,
                    classId: detail.id,
                    className: detail.name,
                    workplaceLabel: _screen.workplaceLabel,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Theme.of(context).colorScheme.outlineVariant,
                tabs: [
                  Tab(text: l10n.tabOverview),
                  Tab(
                    key: const Key('teacher_class_tab_sessions'),
                    text: l10n.teacherClassTabSessionsShort,
                  ),
                  Tab(text: l10n.teacherClassTabStudentsShort),
                  Tab(text: l10n.teacherClassTabAssignments),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    TeacherClassOverview(
                      api: _screen.api,
                      detail: detail,
                      workplaceLabel: _screen.workplaceLabel,
                    ),
                    TeacherClassSessionsPanel(
                      api: _screen.api,
                      detail: detail,
                      workplaceLabel: _screen.workplaceLabel,
                    ),
                    TeacherClassStudentsPanel(
                      api: _screen.api,
                      detail: detail,
                      onChanged: _reload,
                    ),
                    TeacherAssignmentScreen(
                      api: _screen.api,
                      classId: detail.id,
                      canWrite: detail.json['_assignment_write'] == true,
                      embedded: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dòng phẳng "Hỏi trợ lý về lớp này" (vạch ngăn trên/dưới, không thẻ).
class _AskAssistantRow extends StatelessWidget {
  const _AskAssistantRow({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final line = BorderSide(color: cs.outlineVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: line, bottom: line),
      ),
      child: Semantics(
        button: true,
        label: l10n.teacherAiEntryTitle,
        hint: l10n.teacherAiEntrySubtitle,
        excludeSemantics: true,
        child: InkWell(
          key: const Key('teacher_class_ask_ai'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_outlined, size: 20, color: cs.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.teacherAiEntryTitle,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.teacherAiEntrySubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
