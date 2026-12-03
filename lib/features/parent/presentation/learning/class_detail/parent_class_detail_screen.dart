import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết một lớp của con: tên lớp, lịch, 1 dải số liệu, giáo viên,
/// danh sách buổi (trạng thái chấm màu).
class ParentClassDetailScreen extends StatefulWidget {
  const ParentClassDetailScreen({
    super.key,
    this.classId = 'class-toan-10',
    this.childId,
    this.childName = 'Minh',
    this.repository,
    this.timetableRepository,
  });

  // Rỗng = con chưa có lớp nào
  final String classId;
  final String? childId;
  final String childName;
  final ParentLearningRepository? repository;

  /// Thời khoá biểu cố định của con, lọc theo lớp này
  final ParentScheduleTimetableRepository? timetableRepository;

  @override
  State<ParentClassDetailScreen> createState() =>
      _ParentClassDetailScreenState();
}

class _ParentClassDetailScreenState extends State<ParentClassDetailScreen> {
  ParentClassDetailModel? _detail;
  bool _isLoading = true;
  Object? _error;
  ParentTimetableCubit? _timetable;

  @override
  void initState() {
    super.initState();
    final repo =
        widget.timetableRepository ??
        (diContainer.isRegistered<ParentScheduleTimetableRepository>()
            ? diContainer<ParentScheduleTimetableRepository>()
            : null);
    // Chưa đăng ký DI (test cũ) => chỉ dùng lịch tóm tắt của lớp
    if (repo != null) _timetable = ParentTimetableCubit(repo);
    _load();
  }

  @override
  void dispose() {
    _timetable?.close();
    super.dispose();
  }

  void _loadTimetable(ParentClassDetailModel? detail) {
    final cubit = _timetable;
    final childId = (detail?.childId.isNotEmpty ?? false)
        ? detail!.childId
        : widget.childId;
    if (cubit == null || detail == null || detail.isPreview) return;
    if (childId == null || childId.isEmpty) return;
    cubit.load([childId]);
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final repo =
          widget.repository ??
          (diContainer.isRegistered<ParentLearningRepository>()
              ? diContainer<ParentLearningRepository>()
              : ParentLearningRepositoryImpl(
                  apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                      ? diContainer<ParentHomeApiClient>()
                      : null,
                ));
      final detail = await repo.getClassDetail(
        widget.classId,
        childId: widget.childId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
      _loadTimetable(detail);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parentClassDefaultName)),
      body: _buildBody(context, l10n),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error case final error?) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        isError: true,
        title: parentApiErrorMessage(l10n, error),
        actionLabel: l10n.tryAgainButton,
        onAction: _load,
      );
    }
    final detail = _detail;
    if (detail == null) {
      // classId rỗng = con chưa có lớp; còn lại = 404
      return AppStateView(
        icon: Icons.school_outlined,
        title: widget.classId.isEmpty
            ? l10n.parentLearningNoClasses
            : l10n.parentClassNotFound,
        message: widget.classId.isEmpty
            ? l10n.parentClassNoClassesMessage(widget.childName)
            : l10n.parentClassNotFoundMessage,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (detail.isPreview)
            LearningMutedLine(l10n.parentPreviewDataDefault),
          _header(detail),
          _TeacherRow(detail: detail),
          ParentSectionHeader(
            l10n.parentLearnSectionSessions,
            actionLabel: l10n.parentClassMetricAttendance,
            onAction: () => _openAttendance(context, detail),
          ),
          if (detail.lessons.isEmpty)
            LearningMutedLine(l10n.parentClassNoSessions)
          else
            ParentStatusRows(
              children: [
                for (final lesson in detail.lessons) _LessonRow(item: lesson),
              ],
            ),
        ],
      ),
    );
  }

  Widget _header(ParentClassDetailModel detail) {
    final cubit = _timetable;
    if (cubit == null) return _Header(detail: detail);
    return BlocBuilder<ParentTimetableCubit, ParentTimetableState>(
      bloc: cubit,
      builder: (context, state) => _Header(
        detail: detail,
        entries: state.status == ParentTimetableStatus.success
            ? _classEntries(state, detail.className)
            : const [],
      ),
    );
  }

  // Lọc TKB của con theo tên lớp (API timetable chưa trả classId)
  static List<ParentTimetableEntry> _classEntries(
    ParentTimetableState state,
    String className,
  ) {
    final name = className.trim().toLowerCase();
    if (name.isEmpty) return const [];
    final today = ParentSessionTime.vnToday();
    return [
      for (final tt in state.timetables)
        if (!tt.denied)
          for (final e in tt.entries)
            if (e.className.trim().toLowerCase() == name && e.isActiveOn(today))
              e,
    ];
  }

  void _openAttendance(BuildContext context, ParentClassDetailModel detail) {
    final childId = detail.childId.isNotEmpty ? detail.childId : widget.childId;
    if (childId == null || childId.isEmpty) return;
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ChildAttendanceScreen(
          childId: childId,
          childName: detail.childName.isNotEmpty
              ? detail.childName
              : widget.childName,
        ),
      ),
    );
  }
}

/// Khối tóm tắt (tên lớp + buổi · chuyên cần · điểm TB) + lịch cố định.
class _Header extends StatelessWidget {
  const _Header({required this.detail, this.entries = const []});

  final ParentClassDetailModel detail;

  /// Lịch cố định của lớp từ thời khoá biểu; rỗng → dùng tóm tắt của lớp
  final List<ParentTimetableEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final schedule = entries.isNotEmpty
        ? _timetableText(l10n, entries)
        : detail.scheduleFixed.isNotEmpty
        ? localizeScheduleSummary(l10n, detail.scheduleFixed)
        : detail.semester;
    final average = detail.averageGrade;
    final attendance = detail.attendanceRatePercent;
    final semester = detail.semester.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentSummaryBlock(
          title: detail.className.isEmpty
              ? l10n.parentClassDefaultName
              : detail.className,
          // Lịch đã hiện riêng bên dưới → dòng phụ chỉ là học kỳ
          subtitle: semester.isNotEmpty && semester != schedule
              ? semester
              : null,
          stats: [
            ParentSummaryStat(
              value: '${detail.completedSessions}/${detail.totalSessions}',
              label: l10n.parentLearnStatSessions,
            ),
            ParentSummaryStat(
              value: attendance == null ? null : '$attendance%',
              label: l10n.parentClassMetricAttendance,
            ),
            // Chưa có điểm => '—', không hiện 0.0 như điểm thật
            ParentSummaryStat(
              value: average == null ? null : _formatScore(average),
              label: l10n.parentInsightsAverageScore,
              tone: average == null ? ParentTone.neutral : _scoreTone(average),
            ),
          ],
        ),
        if (schedule.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              kParentSectionHPadding,
              0,
              kParentSectionHPadding,
              AppSpacing.sm,
            ),
            child: Text(
              schedule,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }

  // Cùng giờ gộp thành `T2, T4 · 19:00–20:30`, mỗi khung giờ 1 dòng + phòng
  static String _timetableText(
    AppLocalizations l10n,
    List<ParentTimetableEntry> entries,
  ) {
    final slots = <String, List<int>>{};
    final sorted = [...entries]..sort((a, b) => a.weekday - b.weekday);
    for (final e in sorted) {
      slots.putIfAbsent('${e.startTime}–${e.endTime}', () => []).add(e.weekday);
    }
    final room = entries
        .map((e) => e.room?.trim() ?? '')
        .firstWhere((r) => r.isNotEmpty, orElse: () => '');
    return [
      for (final s in slots.entries)
        [
          s.value.map((d) => parentWeekdayShort(l10n, d)).join(', '),
          s.key,
        ].join(' · '),
      // BE có thể trả sẵn "Phòng 301" => không lặp chữ
      if (room.isNotEmpty)
        RegExp(r'^\d').hasMatch(room) ? l10n.parentP1TimetableRoom(room) : room,
    ].join('\n');
  }

  static String _formatScore(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  static ParentTone _scoreTone(double v) => v >= 8
      ? ParentTone.success
      : v >= 5
      ? ParentTone.warning
      : ParentTone.danger;
}

/// Giáo viên là 1 dòng có nút "Nhắn tin".
class _TeacherRow extends StatelessWidget {
  const _TeacherRow({required this.detail});

  final ParentClassDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final hasTeacher = detail.teacherName.isNotEmpty;
    final instructorId = (detail.instructorId ?? '').trim();
    // Preview / thiếu instructorId => không mở chat
    final canMessage = !detail.isPreview && instructorId.isNotEmpty;
    return Column(
      children: [
        const Divider(height: 1, thickness: 0.5),
        AppListRow(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: cs.secondaryContainer,
            foregroundColor: cs.onSecondaryContainer,
            child: Text(
              detail.teacherInitials,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          title: hasTeacher ? detail.teacherName : l10n.parentClassNoTeacher,
          subtitle: detail.teacherTitle.isNotEmpty ? detail.teacherTitle : null,
          trailing: hasTeacher
              ? TextButton(
                  onPressed: canMessage
                      ? () => openParentTeacherChat(context, instructorId)
                      : null,
                  child: Text(
                    canMessage
                        ? l10n.parentMessageTeacher
                        : l10n.parentLabelUnavailable(
                            l10n.parentMessageTeacher,
                          ),
                  ),
                )
              : null,
        ),
        const Divider(height: 1, thickness: 0.5),
      ],
    );
  }
}

/// Dòng buổi học: số buổi + giờ, trạng thái chấm màu bên phải.
class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.item});

  final ClassLessonItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, tone) = _status(l10n);
    final parts = [
      if (item.timeSubtitle.isNotEmpty) item.timeSubtitle,
      if (item.quizScoreText != null)
        l10n.parentClassQuizScore(item.quizScoreText!),
      if (item.hasVideoRecording) l10n.parentClassHasRecording,
      if (item.noteText != null) item.noteText!,
    ];
    return ParentStatusRow(
      title: item.title,
      subtitle: parts.isEmpty ? null : parts.join(' · '),
      tone: tone,
      trailingLabel: label,
    );
  }

  // Ưu tiên điểm danh của con; chưa điểm danh → trạng thái buổi
  (String, ParentTone) _status(AppLocalizations l10n) {
    if (item.attendance case final a?) {
      return switch (a) {
        ClassAttendanceStatus.present => (
          l10n.parentClassAttendancePresent,
          ParentTone.success,
        ),
        // Vắng/muộn cam; đỏ chỉ cho quá hạn/lỗi
        ClassAttendanceStatus.absent => (
          l10n.parentClassAttendanceAbsent,
          ParentTone.warning,
        ),
        ClassAttendanceStatus.late => (
          l10n.parentClassAttendanceLate,
          ParentTone.warning,
        ),
        ClassAttendanceStatus.excused => (
          l10n.parentClassAttendanceExcused,
          ParentTone.info,
        ),
      };
    }
    final label = item.statusLabel.isNotEmpty ? item.statusLabel : null;
    return switch (item.status) {
      ClassLessonStatus.completedToday => (
        label ?? l10n.parentClassSessionToday,
        ParentTone.info,
      ),
      ClassLessonStatus.completed => (
        label ?? l10n.parentClassSessionCompleted,
        ParentTone.neutral,
      ),
      ClassLessonStatus.upcoming => (
        label ?? l10n.parentClassSessionUpcoming,
        ParentTone.neutral,
      ),
      ClassLessonStatus.inProgress => (
        label ?? l10n.parentClassSessionInProgress,
        ParentTone.info,
      ),
      ClassLessonStatus.cancelled => (
        label ?? l10n.parentClassSessionCancelled,
        ParentTone.neutral,
      ),
    };
  }
}
