import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart'
    show teacherJoinLive;
import 'package:study/features/teacher/presentation/ai/teacher_ai_assistant_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/teacher_start_now_sheet.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_overview.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_sessions_panel.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_students_panel.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Chi tiết lớp: 4 tab Tổng quan · Buổi · Học sinh · Bài tập (thay cho màn Công cụ lớp).
class TeacherClassScreen extends StatefulWidget {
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
  State<TeacherClassScreen> createState() => _TeacherClassScreenState();
}

class _TeacherClassScreenState extends State<TeacherClassScreen> {
  int _revision = 0;
  TeacherClassData? _detail;
  void _reload() => setState(() => _revision++);

  /// Phòng live của buổi Dạy ngay đang mở (GET lớp không trả buổi đang chạy).
  String? _openLiveId;
  bool _joining = false;

  /// Dạy ngay chỉ cho lớp active + người có quyền ghi lớp (như tạo buổi).
  bool _canStartNow(TeacherClassData detail) =>
      detail.canManage && detail.json['status'] == 'active';

  Future<void> _startNow(TeacherClassData detail) async {
    if (_joining) return;
    final liveId = _openLiveId;
    if (liveId != null) return _enterRoom(liveId);
    final result = await showTeacherStartNowSheet(
      context,
      api: widget.api,
      classId: detail.id,
      clock: widget.clock,
    );
    if (result == null || !mounted) return;
    setState(() => _openLiveId = result.livestreamId);
    await _enterRoom(result.livestreamId);
  }

  /// Vào phòng bằng luồng join sẵn có; rời phòng thì tải lại chi tiết lớp.
  Future<void> _enterRoom(String liveId) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _joining = true);
    try {
      final ended = await teacherJoinLive(context, widget.api, liveId);
      if (ended && mounted) setState(() => _openLiveId = null);
    } catch (error) {
      if (!mounted) return;
      // Phòng có thể đã đóng → lần sau bấm Dạy ngay tạo/lấy lại buổi
      setState(() => _openLiveId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(teacherErrorMessage(error, l10n: l10n))),
      );
    } finally {
      if (mounted) {
        setState(() => _joining = false);
        _reload();
      }
    }
  }

  Widget _startNowFooter(TeacherClassData detail, AppLocalizations l10n) =>
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: FilledButton.icon(
            key: const Key('teacher_class_start_now'),
            onPressed: _joining ? null : () => _startNow(detail),
            icon: const Icon(Icons.videocam_outlined),
            label: Text(
              _openLiveId != null
                  ? l10n.teacherStartNowOpenRoom
                  : l10n.teacherStartNowAction,
            ),
          ),
        ),
      );

  Future<TeacherClassData> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    // Quyền ghi bài tập cần đúng người dạy lớp, không chỉ can_manage
    detail.json['_assignment_write'] =
        detail.canManage &&
        await teacherAssignmentWriteAccess(widget.api, detail.json);
    if (mounted) setState(() => _detail = detail);
    return detail;
  }

  Future<void> _edit(TeacherClassData detail) async {
    await teacherPush<Object?>(
      context,
      TeacherClassEditor(api: widget.api, classData: detail),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = _detail;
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
          ? _startNowFooter(detail, l10n)
          : null,
      body: TeacherAsyncView<TeacherClassData>(
        refreshToken: _revision,
        load: _load,
        builder: (context, detail) => DefaultTabController(
          length: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeacherDetailHeader(
                overline: widget.workplaceLabel,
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
              if (widget.api is! TeacherPreviewApi)
                _AskAssistantRow(
                  onTap: () => openTeacherAiAssistant(
                    context,
                    api: widget.api,
                    classId: detail.id,
                    className: detail.name,
                    workplaceLabel: widget.workplaceLabel,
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
                      api: widget.api,
                      detail: detail,
                      workplaceLabel: widget.workplaceLabel,
                    ),
                    TeacherClassSessionsPanel(
                      api: widget.api,
                      detail: detail,
                      workplaceLabel: widget.workplaceLabel,
                    ),
                    TeacherClassStudentsPanel(
                      api: widget.api,
                      detail: detail,
                      onChanged: _reload,
                    ),
                    TeacherAssignmentScreen(
                      api: widget.api,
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
