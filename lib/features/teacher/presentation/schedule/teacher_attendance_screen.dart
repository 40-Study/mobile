import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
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

/// Trạng thái gửi: lưu tạm trên máy khi mất mạng, gửi lại sau.
enum _Sync { idle, offline, pending, failed }

typedef _Saved = ({String? id, String status, String note});

/// Điểm danh: mỗi HS một dòng + MỘT chip trạng thái; chạm dòng mở sheet 4 lựa chọn.
class TeacherAttendanceScreen extends StatefulWidget {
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
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  final _draft = <String, TeacherAttendanceEntry>{};
  final _saved = <String, _Saved>{};
  // HS có đơn xin vắng đã duyệt → gợi ý "Có phép"
  final _excusedByRequest = <String>{};
  List<Map<String, dynamic>> _students = const [];
  bool _saving = false;
  bool _exceptionsOnly = false;
  // Chỉ hỏi "chưa lưu" khi GV đã tự đổi (bỏ qua gợi ý Có phép lúc mở)
  bool _touched = false;
  _Sync _sync = _Sync.idle;
  DateTime? _startsAt;
  // "HH:mm" theo giờ VN để hiện banner (không đổi theo múi giờ máy)
  String _startLabel = '';
  bool _notStarted = false;
  Object? _error;
  String _search = '';
  Timer? _retry;
  // Có bản nháp trên máy → cần xoá sau khi gửi xong
  bool _hasLocal = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    final session = await _loadSession();
    // Quyền theo buổi (GV chính, dạy thay, quản lý), không theo can_manage
    if (!teacherCanMarkAttendance(session ?? const {}, detail)) {
      throw const TeacherAttendanceForbidden();
    }
    final students = await teacherAllPages(
      widget.api,
      '/classes/${widget.classId}/students',
      'students',
    );
    final saved = await teacherSessionAttendances(widget.api, widget.sessionId);
    final excused = await _loadExcused();
    // Nháp lưu tạm từ lần mất mạng trước → khôi phục rồi gửi lại
    final local = await widget.draftStore.read(widget.sessionId);
    _saved
      ..clear()
      ..addAll(saved);
    _draft
      ..clear()
      ..addAll({
        for (final e in saved.entries)
          e.key: (status: e.value.status, note: e.value.note),
      });
    _excusedByRequest
      ..clear()
      ..addAll(excused);
    for (final s in students) {
      final id = '${s['student_id']}';
      if (!_draft.containsKey(id) && excused.contains(id)) {
        _draft[id] = (status: 'excused', note: '');
      }
    }
    _students = students;
    if (local != null && local.isNotEmpty) {
      _hasLocal = true;
      _draft.addAll(local);
      _sync = _Sync.pending;
      _scheduleRetry(immediate: true);
    }
    return students;
  }

  // Chi tiết buổi: giờ bắt đầu (giờ VN) + viewer; lỗi → null, không chặn
  Future<Map<String, dynamic>?> _loadSession() async {
    try {
      final s = teacherPayload(
        await widget.api.get(
          '/classes/${widget.classId}/sessions/${widget.sessionId}',
        ),
      );
      final date = DateTime.tryParse('${s['date']}');
      final start = teacherTime(s['start_time']);
      _startsAt = date == null || start.isEmpty ? null : teacherAt(date, start);
      _startLabel = start;
      _notStarted = _startsAt != null && DateTime.now().isBefore(_startsAt!);
      return s;
    } catch (_) {
      _startsAt = null;
      return null;
    }
  }

  Future<Set<String>> _loadExcused() async {
    try {
      return await teacherExcusedStudentIds(
        widget.api,
        classId: widget.classId,
        sessionId: widget.sessionId,
      );
    } catch (_) {
      return {};
    }
  }

  String _id(Map<String, dynamic> s) => '${s['student_id']}';

  String _name(AppLocalizations l10n, Map<String, dynamic> s) =>
      '${s['full_name'] ?? s['user_name'] ?? l10n.teacherStudentFallback}';

  TeacherAttendanceMark _mark(String id) =>
      TeacherAttendanceMarkX.fromApi(_draft[id]?.status);

  /// Dòng khác bản đã lưu (cần gửi).
  Map<String, TeacherAttendanceEntry> get _changes => {
    for (final e in _draft.entries)
      if (_saved[e.key]?.status != e.value.status ||
          (_saved[e.key]?.note ?? '') != e.value.note)
        e.key: e.value,
  };

  bool get _dirty => _changes.isNotEmpty;

  int get _unmarked =>
      _students.where((s) => !_draft.containsKey(_id(s))).length;

  int _count(String status) =>
      _students.where((s) => _draft[_id(s)]?.status == status).length;

  void _set(String id, String status, String note) {
    setState(() {
      _draft[id] = (status: status, note: note);
      _touched = true;
      if (_sync == _Sync.pending || _sync == _Sync.failed) {
        // Sửa khi đang chờ gửi → cập nhật bản lưu tạm
        _hasLocal = true;
        unawaited(widget.draftStore.write(widget.sessionId, _changes));
      }
    });
  }

  void _scheduleRetry({bool immediate = false}) {
    _retry?.cancel();
    if (immediate) {
      _retry = Timer(Duration.zero, () => _send(fromRetry: true));
      return;
    }
    _retry = Timer(widget.retryEvery, () => _send(fromRetry: true));
  }

  Future<void> _save() async {
    if (_sync == _Sync.offline) {
      // Ngoại tuyến: lưu tạm trên máy, tự gửi lại sau
      final ok = await widget.draftStore.write(widget.sessionId, _changes);
      _hasLocal = _hasLocal || ok;
      if (!mounted) return;
      setState(() => _sync = _Sync.pending);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.teacherAttLocalSaved),
          ),
        );
      }
      _scheduleRetry();
      return;
    }
    await _send();
  }

  /// Gửi thay đổi: tạo mới qua bulk, sửa qua PUT; retry luôn GET trước.
  Future<void> _send({bool fromRetry = false}) async {
    if (_saving || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (fromRetry) {
        final fresh = await teacherSessionAttendances(
          widget.api,
          widget.sessionId,
        );
        _saved
          ..clear()
          ..addAll(fresh);
      }
      final ids = _students.map(_id).toSet();
      final changes = Map.of(_changes)
        ..removeWhere((id, _) => !ids.contains(id));
      if (changes.isNotEmpty) {
        await teacherSaveAttendances(
          widget.api,
          widget.sessionId,
          creates: {
            for (final e in changes.entries)
              if (_saved[e.key] == null) e.key: e.value,
          },
          updates: {
            for (final e in changes.entries)
              if (_saved[e.key]?.id != null)
                e.key: (id: _saved[e.key]!.id!, entry: e.value),
          },
        );
      }
      if (_hasLocal) {
        await widget.draftStore.clear(widget.sessionId);
        _hasLocal = false;
      }
      // Luôn đọc lại từ server sau khi ghi, không tự suy ra kết quả
      final fresh = await teacherSessionAttendances(
        widget.api,
        widget.sessionId,
      );
      if (!mounted) return;
      setState(() {
        _saved
          ..clear()
          ..addAll(fresh);
        for (final e in fresh.entries) {
          _draft[e.key] = (status: e.value.status, note: e.value.note);
        }
        _sync = _Sync.idle;
        _touched = false;
        _retry?.cancel();
      });
      if (changes.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.teacherAttendanceSaved),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      if (teacherIsNetworkError(error)) {
        final stored = await widget.draftStore.write(
          widget.sessionId,
          _changes,
        );
        _hasLocal = _hasLocal || stored;
        if (!mounted) return;
        setState(() {
          _sync = stored ? _Sync.pending : _Sync.offline;
          _error = stored ? null : error;
        });
        _scheduleRetry();
      } else if (teacherIsAttendanceConflict(error)) {
        setState(() => _sync = _Sync.idle);
        await _conflict();
      } else if (teacherIsSessionNotStarted(error)) {
        setState(() {
          _notStarted = true;
          _sync = _Sync.idle;
        });
      } else {
        setState(() {
          _error = error;
          if (_sync == _Sync.pending) _sync = _Sync.failed;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // Người khác đã lưu: không ghi đè ngầm, tải bản mới nhất rồi sửa tiếp
  Future<void> _conflict() async {
    final l10n = AppLocalizations.of(context)!;
    await teacherConfirmSheet(
      context,
      title: l10n.teacherAttConflictTitle,
      message: l10n.teacherAttConflictMessage,
      confirmLabel: l10n.teacherAttConflictLoad,
      cancelLabel: l10n.cancel,
    );
    if (_hasLocal) {
      await widget.draftStore.clear(widget.sessionId);
      _hasLocal = false;
    }
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  Future<void> _leave() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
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
              if (_unmarked == 0 && !_notStarted) ...[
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
      await _save();
      if (!mounted || (_dirty && _sync == _Sync.idle)) return;
    }
    if ((decision == 'discard' || decision == 'save') && mounted) {
      setState(() {
        _draft
          ..clear()
          ..addAll({
            for (final e in _saved.entries)
              e.key: (status: e.value.status, note: e.value.note),
          });
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  /// "Cả lớp có mặt": chỉ đặt cho HS chưa điểm, không ghi đè ngoại lệ.
  void _allPresent() {
    final targets = _students.map(_id).where((id) => !_draft.containsKey(id));
    final count = targets.length;
    setState(() {
      for (final id in targets.toList()) {
        _draft[id] = (status: 'present', note: '');
      }
      _touched = true;
    });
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
    if (_saving || _students.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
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
                  l10n.teacherAttSetAllMessage(_students.length),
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
    final overwrite = _draft.values.any((e) => e.status != status);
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
    setState(() {
      for (final s in _students) {
        final id = _id(s);
        _draft[id] = (status: status, note: _draft[id]?.note ?? '');
      }
      _touched = true;
    });
  }

  static const _marks = [
    TeacherAttendanceMark.present,
    TeacherAttendanceMark.late,
    TeacherAttendanceMark.absent,
    TeacherAttendanceMark.excused,
  ];

  /// Sheet chọn trạng thái: 4 lựa chọn lớn + ghi chú; chạm lựa chọn là xong.
  Future<void> _pick(String id, String name) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final note = TextEditingController(text: _draft[id]?.note ?? '');
    final current = _mark(id);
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
    if (status != null && mounted) _set(id, status, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final canLeave = !_saving && (!_touched || !_dirty || _sync != _Sync.idle);
    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) => Scaffold(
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
                onPressed: _saving || _students.isEmpty ? null : _setAll,
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (snapshot.hasError) {
                return TeacherErrorView(
                  error: snapshot.error is TeacherAttendanceForbidden
                      ? FormatException(l10n.teacherAttNoPermission)
                      : snapshot.error!,
                  onRetry: () => setState(() {
                    _future = _load();
                  }),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final students = snapshot.data!;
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
                builder: (context, box) => _content(
                  context,
                  students,
                  twoColumns: box.maxWidth >= 720,
                ),
              );
            },
          ),
          bottomNavigationBar: snapshot.hasData && snapshot.data!.isNotEmpty
              ? _footer(context)
              : null,
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    List<Map<String, dynamic>> students, {
    required bool twoColumns,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final exceptions = students.where((s) {
      final status = _draft[_id(s)]?.status;
      return status != null && status != 'present';
    }).length;
    final noneMarked = _unmarked > 0;
    final query = _search.trim().toLowerCase();
    final rows = students.where((s) {
      if (query.isNotEmpty && !_name(l10n, s).toLowerCase().contains(query)) {
        return false;
      }
      if (_exceptionsOnly) {
        final status = _draft[_id(s)]?.status;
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
    final banner = _banner(context);
    Widget list(List<Map<String, dynamic>> part) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: teacherDivided(context, [
        for (final s in part) _row(context, s),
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
                  onPressed: _saving ? null : _allPresent,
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
        if (_error != null)
          TeacherNote(
            text: l10n.teacherAttendanceSaveUncertain(
              teacherErrorMessage(_error!, l10n: l10n),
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

  Widget? _banner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_notStarted) {
      return TeacherNote(
        icon: Icons.schedule_rounded,
        tone: TeacherTone.warning,
        text: l10n.teacherAttNotStarted(_startLabel),
      );
    }
    return switch (_sync) {
      _Sync.offline => TeacherNote(
        icon: Icons.wifi_off_rounded,
        tone: TeacherTone.warning,
        text: l10n.teacherAttOfflineBanner,
      ),
      _Sync.pending => TeacherNote(
        icon: Icons.schedule_rounded,
        text: l10n.teacherAttPendingBanner,
      ),
      _Sync.failed => TeacherNote(
        icon: Icons.info_outline_rounded,
        tone: TeacherTone.danger,
        text: l10n.teacherAttFailedBanner,
      ),
      _Sync.idle => null,
    };
  }

  Widget _row(BuildContext context, Map<String, dynamic> s) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final id = _id(s);
    final name = _name(l10n, s);
    final mark = _mark(id);
    final label = teacherAttendanceMarkLabel(l10n, mark);
    final note = _draft[id]?.note ?? '';
    final sub = note.isNotEmpty
        ? note
        : mark == TeacherAttendanceMark.excused &&
              _excusedByRequest.contains(id)
        ? l10n.teacherAttExcusedByRequest
        : '';
    return Semantics(
      button: true,
      label: l10n.teacherAttRowHint(name, label),
      excludeSemantics: true,
      child: InkWell(
        key: Key('attendance_row_$id'),
        onTap: _saving ? null : () => _pick(id, name),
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

  Widget _footer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final remaining = _unmarked;
    final summary = [
      l10n.teacherAttCountPresent(_count('present')),
      if (_count('late') > 0) l10n.teacherAttCountLate(_count('late')),
      if (_count('absent') > 0) l10n.teacherAttCountAbsent(_count('absent')),
      if (_count('excused') > 0) l10n.teacherAttCountExcused(_count('excused')),
    ].join(' · ');
    final String title;
    String? subtitle = summary;
    VoidCallback? onPressed;
    switch (_sync) {
      case _Sync.pending:
        title = l10n.teacherAttPendingButton;
        subtitle = null;
      case _Sync.failed:
        title = l10n.teacherAttRetry;
        onPressed = _saving ? null : () => _send(fromRetry: true);
      case _Sync.offline:
        title = l10n.teacherAttSaveWhenOnline;
        onPressed = _saving || remaining > 0 ? null : _save;
      case _Sync.idle:
        if (remaining > 0) {
          // Khoá khi còn HS chưa điểm → không lưu thiếu
          title = l10n.teacherAttRemaining(remaining);
          subtitle = null;
        } else {
          title = _saving ? l10n.teacherSaving : l10n.teacherAttendanceSave;
          onPressed = _saving || !_dirty || _notStarted ? null : _save;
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
