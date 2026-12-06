import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_attendance_cubit.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

Map<String, String> teacherAttendanceLabels(AppLocalizations l10n) => {
  'present': l10n.teacherAttendancePresent,
  'late': l10n.teacherAttLate,
  'absent': l10n.teacherAttendanceAbsent,
  'excused': l10n.teacherAttendanceExcused,
};

String teacherAttendanceMarkLabel(
  AppLocalizations l10n,
  TeacherAttendanceMark mark,
) => mark == TeacherAttendanceMark.unmarked
    ? l10n.teacherAttUnmarked
    : teacherAttendanceLabels(l10n)[mark.apiValue]!;

/// Điểm danh: mỗi HS một dòng + MỘT chip trạng thái; chạm dòng mở sheet 4 lựa chọn.
class TeacherAttendanceScreen extends StatelessWidget {
  const TeacherAttendanceScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.title,
    this.draftStore = const TeacherAttendanceDraftStore(),
    this.retryEvery = const Duration(seconds: 30),
  });
  final TeacherApi api;
  final String classId;
  final String sessionId;
  final String title;
  final TeacherAttendanceDraftStore draftStore;
  final Duration retryEvery;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherAttendanceCubit(
      repository: teacherRepo<TeacherScheduleRepository>(
        api,
        TeacherScheduleRepositoryImpl.new,
      ),
      classId: classId,
      sessionId: sessionId,
      draftStore: draftStore,
      retryEvery: retryEvery,
    )..load(),
    child: _TeacherAttendanceView(title: title),
  );
}

class _TeacherAttendanceView extends StatefulWidget {
  const _TeacherAttendanceView({required this.title});
  final String title;
  @override
  State<_TeacherAttendanceView> createState() => _TeacherAttendanceViewState();
}

class _TeacherAttendanceViewState extends State<_TeacherAttendanceView> {
  // Bộ lọc thuần UI: giữ cục bộ
  bool _exceptionsOnly = false;
  String _search = '';

  TeacherAttendanceCubit get _cubit => context.read<TeacherAttendanceCubit>();
  TeacherAttendanceState get _state => _cubit.state;

  String _id(Map<String, dynamic> s) => TeacherAttendanceState.idOf(s);

  String _name(AppLocalizations l10n, Map<String, dynamic> s) =>
      '${s['full_name'] ?? s['user_name'] ?? l10n.teacherStudentFallback}';

  TeacherAttendanceMark _mark(TeacherAttendanceState state, String id) =>
      TeacherAttendanceMarkX.fromApi(state.draft[id]?.status);

  /// Việc một lần từ cubit: snackbar / sheet conflict.
  Future<void> _onEffect(
    BuildContext context,
    TeacherAttendanceState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    switch (state.effect) {
      case TeacherAttendanceEffect.saved:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.teacherAttendanceSaved)));
      case TeacherAttendanceEffect.localSaved:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.teacherAttLocalSaved)));
      case TeacherAttendanceEffect.conflict:
        await _conflict();
      case TeacherAttendanceEffect.none:
        break;
    }
  }

  // Người khác đã lưu: không ghi đè ngầm, tải bản mới nhất rồi sửa tiếp
  Future<void> _conflict() async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    await teacherConfirmSheet(
      context,
      title: l10n.teacherAttConflictTitle,
      message: l10n.teacherAttConflictMessage,
      confirmLabel: l10n.teacherAttConflictLoad,
      cancelLabel: l10n.cancel,
    );
    await cubit.reloadAfterConflict();
  }

  Future<void> _leave() async {
    if (_state.saving) return;
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    final canSave = _state.unmarked == 0 && !_state.notStarted;
    final decision = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.teacherAttendanceUnsavedTitle,
                style: Theme.of(
                  sheet,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(l10n.teacherAttendanceUnsavedMessage),
              const SizedBox(height: 16),
              if (canSave) ...[
                FilledButton(
                  onPressed: () => Navigator.pop(sheet, 'save'),
                  child: Text(l10n.teacherAttendanceSaveAndBack),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton(
                key: const Key('attendance_unsaved_discard'),
                onPressed: () => Navigator.pop(sheet, 'discard'),
                child: Text(l10n.teacherScheduleDiscard),
              ),
              TextButton(
                key: const Key('attendance_unsaved_stay'),
                onPressed: () => Navigator.pop(sheet, 'stay'),
                child: Text(l10n.teacherAttStay),
              ),
            ],
          ),
        ),
      ),
    );
    if (decision == 'save' && mounted) {
      await cubit.save();
      final state = cubit.state;
      if (!mounted ||
          (state.dirty && state.sync == TeacherAttendanceSync.idle)) {
        return;
      }
    }
    if ((decision == 'discard' || decision == 'save') && mounted) {
      cubit.discardChanges();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  /// "Cả lớp có mặt": chỉ đặt cho HS chưa điểm, không ghi đè ngoại lệ.
  void _allPresent() {
    final count = _cubit.markAllPresent();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.teacherAttAllPresentDone(count),
        ),
      ),
    );
  }

  /// ⋯ Đặt cả lớp: chọn 1 trạng thái cho mọi HS (hỏi trước khi ghi đè).
  Future<void> _setAll() async {
    final students = _state.students;
    if (_state.saving || students.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    final status = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.teacherAttSetAll,
                  style: Theme.of(
                    sheet,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.teacherAttSetAllMessage(students.length),
                  style: Theme.of(sheet).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final mark in _marks) ...[
                  _MarkOption(
                    key: Key('attendance_all_${mark.apiValue}'),
                    mark: mark,
                    label: teacherAttendanceMarkLabel(l10n, mark),
                    selected: false,
                    onTap: () => Navigator.pop(sheet, mark.apiValue),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (status == null || !mounted) return;
    final overwrite = cubit.state.draft.values.any((e) => e.status != status);
    if (overwrite) {
      final yes = await teacherConfirmSheet(
        context,
        title: l10n.teacherAttendanceOverwriteTitle,
        message: l10n.teacherAttendanceOverwriteMessage,
        confirmLabel: l10n.teacherAttendanceMarkAll,
        cancelLabel: l10n.cancel,
      );
      if (!yes || !mounted) return;
    }
    cubit.markAll(status);
  }

  static const _marks = [
    TeacherAttendanceMark.present,
    TeacherAttendanceMark.late,
    TeacherAttendanceMark.absent,
    TeacherAttendanceMark.excused,
  ];

  /// Sheet chọn trạng thái: 4 lựa chọn lớn + ghi chú; chạm lựa chọn là xong.
  Future<void> _pick(String id, String name) async {
    if (_state.saving) return;
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    final note = TextEditingController(text: _state.draft[id]?.note ?? '');
    final current = _mark(_state, id);
    final status = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(sheet).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                name,
                style: Theme.of(
                  sheet,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 2.6,
                children: [
                  for (final mark in _marks)
                    _MarkOption(
                      key: Key('attendance_${id}_${mark.apiValue}'),
                      mark: mark,
                      label: teacherAttendanceMarkLabel(l10n, mark),
                      selected: mark == current,
                      onTap: () => Navigator.pop(sheet, mark.apiValue),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('attendance_note'),
                controller: note,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.teacherAttNoteOptional,
                ),
              ),
              if (current != TeacherAttendanceMark.unmarked) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () => Navigator.pop(sheet, current.apiValue),
                  child: Text(l10n.teacherAttendanceApply),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (status != null && mounted) cubit.mark(id, status, text);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TeacherAttendanceCubit, TeacherAttendanceState>(
        listenWhen: (a, b) => a.effectSeq != b.effectSeq,
        listener: (context, state) => unawaited(_onEffect(context, state)),
        builder: _build,
      );

  Widget _build(BuildContext context, TeacherAttendanceState state) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final students = state.students;
    return PopScope(
      canPop: state.canLeave,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.teacherSessionAttendance),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            IconButton(
              key: const Key('attendance_more'),
              tooltip: l10n.teacherAttSetAll,
              onPressed: state.saving || students.isEmpty ? null : _setAll,
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          ],
        ),
        body: Builder(
          builder: (context) {
            if (state.loadStatus == TeacherAttendanceLoadStatus.failure) {
              final failure = state.loadFailure;
              return TeacherErrorView(
                error: state.forbidden || failure == null
                    ? FormatException(l10n.teacherAttNoPermission)
                    : null,
                failure: state.forbidden ? null : failure,
                onRetry: _cubit.load,
              );
            }
            if (!state.loaded) {
              return const Center(child: CircularProgressIndicator());
            }
            if (students.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.groups_outlined, size: 36, color: cs.outline),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.teacherAttNoStudents, style: tt.titleMedium),
                  ],
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, box) =>
                  _content(context, state, twoColumns: box.maxWidth >= 720),
            );
          },
        ),
        bottomNavigationBar: state.loaded && students.isNotEmpty
            ? _footer(context, state)
            : null,
      ),
    );
  }

  Widget _content(
    BuildContext context,
    TeacherAttendanceState state, {
    required bool twoColumns,
  }) {
    final students = state.students;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final exceptions = students.where((s) {
      final status = state.draft[_id(s)]?.status;
      return status != null && status != 'present';
    }).length;
    final noneMarked = state.unmarked > 0;
    final query = _search.trim().toLowerCase();
    final rows = students.where((s) {
      if (query.isNotEmpty && !_name(l10n, s).toLowerCase().contains(query)) {
        return false;
      }
      if (_exceptionsOnly) {
        final status = state.draft[_id(s)]?.status;
        return status != null && status != 'present';
      }
      return true;
    }).toList();
    final search = TextField(
      key: const Key('attendance_search'),
      onChanged: (v) => setState(() => _search = v),
      decoration: InputDecoration(
        hintText: l10n.teacherAttSearch,
        prefixIcon: const Icon(Icons.search_rounded),
        isDense: true,
      ),
    );
    final chips = TeacherFilterChips(
      labels: [
        l10n.teacherAttAll(students.length),
        l10n.teacherAttExceptions(exceptions),
      ],
      selected: _exceptionsOnly ? 1 : 0,
      onSelected: (i) => setState(() => _exceptionsOnly = i == 1),
    );
    final banner = _banner(context, state);
    Widget list(List<Map<String, dynamic>> part) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: teacherDivided(context, [
        for (final s in part) _row(context, state, s),
      ]),
    );
    final half = (rows.length / 2).ceil();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        ?banner,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: twoColumns
              ? Row(
                  children: [
                    Expanded(child: search),
                    Expanded(child: chips),
                  ],
                )
              : search,
        ),
        if (noneMarked && !_exceptionsOnly && query.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  key: const Key('attendance_mark_all'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: state.saving ? null : _allPresent,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.teacherAttAllPresent),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.teacherAttAllPresentHint,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          )
        else if (!twoColumns)
          chips,
        if (state.saveFailure != null)
          TeacherNote(
            text: l10n.teacherAttendanceSaveUncertain(
              teacherFailureMessage(state.saveFailure!, l10n: l10n),
            ),
            tone: TeacherTone.danger,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: twoColumns
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: list(rows.take(half).toList())),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(child: list(rows.skip(half).toList())),
                  ],
                )
              : list(rows),
        ),
      ],
    );
  }

  Widget? _banner(BuildContext context, TeacherAttendanceState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.notStarted) {
      return TeacherNote(
        icon: Icons.schedule_rounded,
        tone: TeacherTone.warning,
        text: l10n.teacherAttNotStarted(state.startLabel),
      );
    }
    return switch (state.sync) {
      TeacherAttendanceSync.offline => TeacherNote(
        icon: Icons.wifi_off_rounded,
        tone: TeacherTone.warning,
        text: l10n.teacherAttOfflineBanner,
      ),
      TeacherAttendanceSync.pending => TeacherNote(
        icon: Icons.schedule_rounded,
        text: l10n.teacherAttPendingBanner,
      ),
      TeacherAttendanceSync.failed => TeacherNote(
        icon: Icons.info_outline_rounded,
        tone: TeacherTone.danger,
        text: l10n.teacherAttFailedBanner,
      ),
      TeacherAttendanceSync.idle => null,
    };
  }

  Widget _row(
    BuildContext context,
    TeacherAttendanceState state,
    Map<String, dynamic> s,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final id = _id(s);
    final name = _name(l10n, s);
    final mark = _mark(state, id);
    final label = teacherAttendanceMarkLabel(l10n, mark);
    final note = state.draft[id]?.note ?? '';
    final sub = note.isNotEmpty
        ? note
        : mark == TeacherAttendanceMark.excused && state.excused.contains(id)
        ? l10n.teacherAttExcusedByRequest
        : '';
    return Semantics(
      button: true,
      label: l10n.teacherAttRowHint(name, label),
      excludeSemantics: true,
      child: InkWell(
        key: Key('attendance_row_$id'),
        onTap: state.saving ? null : () => _pick(id, name),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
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
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TeacherAttendanceChip(mark: mark, label: label),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, TeacherAttendanceState state) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final remaining = state.unmarked;
    final saving = state.saving;
    int count(String status) => state.count(status);
    final summary = [
      l10n.teacherAttCountPresent(count('present')),
      if (count('late') > 0) l10n.teacherAttCountLate(count('late')),
      if (count('absent') > 0) l10n.teacherAttCountAbsent(count('absent')),
      if (count('excused') > 0) l10n.teacherAttCountExcused(count('excused')),
    ].join(' · ');
    final String title;
    String? subtitle = summary;
    VoidCallback? onPressed;
    switch (state.sync) {
      case TeacherAttendanceSync.pending:
        title = l10n.teacherAttPendingButton;
        subtitle = null;
      case TeacherAttendanceSync.failed:
        title = l10n.teacherAttRetry;
        onPressed = saving ? null : _cubit.retry;
      case TeacherAttendanceSync.offline:
        title = l10n.teacherAttSaveWhenOnline;
        onPressed = saving || remaining > 0 ? null : _cubit.save;
      case TeacherAttendanceSync.idle:
        if (remaining > 0) {
          // Khoá khi còn HS chưa điểm → không lưu thiếu
          title = l10n.teacherAttRemaining(remaining);
          subtitle = null;
        } else {
          title = saving ? l10n.teacherSaving : l10n.teacherAttendanceSave;
          onPressed = saving || !state.dirty || state.notStarted
              ? null
              : _cubit.save;
        }
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: FilledButton(
          key: const Key('attendance_save'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: onPressed,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: tt.labelSmall?.fontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lựa chọn trạng thái lớn trong sheet (ký hiệu + chữ, vùng chạm ≥ 56px).
class _MarkOption extends StatelessWidget {
  const _MarkOption({
    super.key,
    required this.mark,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final TeacherAttendanceMark mark;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = teacherToneColor(context, mark.tone);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? teacherToneContainer(context, mark.tone) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: selected ? color : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Text(
                    mark.symbol,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
