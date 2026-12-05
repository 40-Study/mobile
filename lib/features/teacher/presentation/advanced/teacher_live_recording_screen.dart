import 'package:flutter/material.dart';
import 'package:study/core/utils/server_file_url.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/features/teacher/data/article_html.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_evaluation.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

class _RecordingData {
  _RecordingData(this.session, this.recordings, this.analytics);
  final Map<String, dynamic> session;
  final TeacherLiveRecordings recordings;
  final TeacherLiveAnalytics? analytics;
}

/// Xem bản ghi buổi live + thông tin buổi + thống kê người xem.
class TeacherLiveRecordingScreen extends StatefulWidget {
  const TeacherLiveRecordingScreen({
    super.key,
    this.api,
    required this.sessionId,
    this.session,
  });
  final TeacherApi? api;
  final String sessionId;

  /// Dòng buổi từ danh sách (tránh gọi lại GET /livestream/:id).
  final Map<String, dynamic>? session;
  @override
  State<TeacherLiveRecordingScreen> createState() =>
      _TeacherLiveRecordingScreenState();
}

class _TeacherLiveRecordingScreenState
    extends State<TeacherLiveRecordingScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  int _revision = 0;
  String? _selectedId;
  // Đánh giá AI giữ ở State để reload danh sách bản ghi không mất kết quả
  List<TeacherSessionEvaluation>? _evals;
  bool _evaluating = false;
  Object? _evalError;
  final Set<String> _recBusy = {};

  Future<void> _evaluate() async {
    if (_evaluating) return;
    setState(() {
      _evaluating = true;
      _evalError = null;
    });
    try {
      final rows = await teacherEvaluateLive(_api, widget.sessionId);
      if (mounted) setState(() => _evals = rows);
    } catch (e) {
      if (mounted) setState(() => _evalError = e);
    } finally {
      if (mounted) setState(() => _evaluating = false);
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // Chạy thao tác bản ghi, chặn bấm trùng theo từng dòng
  Future<void> _recAction(String key, Future<String?> Function() action) async {
    if (!_recBusy.add(key)) return;
    setState(() {});
    final l10n = AppLocalizations.of(context)!;
    try {
      final message = await action();
      if (!mounted) return;
      if (message != null) _snack(message);
      _revision++;
    } catch (e) {
      if (mounted) _snack(teacherLiveRecordingError(e, l10n));
    } finally {
      _recBusy.remove(key);
      if (mounted) setState(() {});
    }
  }

  Future<void> _import(TeacherLiveRecording r) {
    final l10n = AppLocalizations.of(context)!;
    return _recAction(r.id, () async {
      final status = await teacherImportRecording(_api, widget.sessionId, r.id);
      return status == 'done'
          ? l10n.teacherLiveRecImported
          : l10n.teacherLiveRecImportStarted;
    });
  }

  Future<void> _delete(TeacherLiveRecording r, String label) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherLiveRecDeleteTitle,
      message: l10n.teacherLiveRecDeleteBody(label),
      confirmLabel: l10n.teacherDelete,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    await _recAction(r.id, () async {
      await teacherDeleteRecording(_api, widget.sessionId, r.id);
      return null;
    });
  }

  Future<void> _addExternal() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          _ExternalRecordingSheet(api: _api, sessionId: widget.sessionId),
    );
    if (added == true && mounted) setState(() => _revision++);
  }

  Future<_RecordingData> _load() async {
    final results = await Future.wait<Object?>([
      widget.session == null
          ? _api.get('/livestream/${widget.sessionId}').then(teacherMap)
          : Future.value(widget.session),
      teacherLiveRecordings(_api, widget.sessionId),
      // Thống kê lỗi/không có quyền không chặn việc xem bản ghi
      teacherLiveAnalytics(
        _api,
        widget.sessionId,
      ).then<TeacherLiveAnalytics?>((v) => v).catchError((Object _) => null),
    ]);
    return _RecordingData(
      results[0]! as Map<String, dynamic>,
      results[1]! as TeacherLiveRecordings,
      results[2] as TeacherLiveAnalytics?,
    );
  }

  Future<void> _openExternal(String url) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = safeServerFileUri(url);
    final ok =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherLiveRecOpenFailed)));
    }
  }

  String _recordingLabel(AppLocalizations l10n, TeacherLiveRecording r, int i) {
    final part = l10n.teacherLiveRecPart(r.part ?? i + 1);
    final length = r.durationSeconds;
    return length == null ? part : '$part · ${teacherLiveDuration(length)}';
  }

  (String, TeacherTone)? _recordingStatus(
    AppLocalizations l10n,
    TeacherLiveRecording r,
  ) {
    switch (r.importStatus) {
      case 'pending':
        return (l10n.teacherLiveRecImporting, TeacherTone.primary);
      case 'done':
        return (l10n.teacherLiveRecImportDone, TeacherTone.success);
      case 'failed':
        return (l10n.teacherLiveRecImportFailed, TeacherTone.danger);
    }
    if (r.status == 'failed') {
      return (l10n.teacherLiveRecFailed, TeacherTone.danger);
    }
    if (r.open || (!r.playable && !r.external)) {
      return (l10n.teacherLiveRecProcessing, TeacherTone.warning);
    }
    return null;
  }

  Widget _managedRow(
    AppLocalizations l10n,
    TeacherLiveRecording r,
    int i,
    TeacherLiveRecording? selected,
  ) {
    final label = _recordingLabel(l10n, r, i);
    final status = _recordingStatus(l10n, r);
    final busy = _recBusy.contains(r.id);
    return AppListRow(
      key: Key('teacher_live_rec_${r.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: Icon(
        r.id == selected?.id
            ? Icons.play_circle_rounded
            : Icons.play_circle_outline_rounded,
      ),
      title: label,
      subtitle: [
        r.addedByLink ? l10n.teacherLiveRecExternal : l10n.teacherLiveRecAuto,
        ?status?.$1,
      ].join(' · '),
      subtitleColor: status == null
          ? null
          : teacherToneColor(context, status.$2),
      onTap: !r.playable
          ? null
          : r.external
          ? () => _openExternal(r.playbackUrl!)
          : () => setState(() => _selectedId = r.id),
      trailing: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : !r.canImport && !r.canDelete
          ? null
          : PopupMenuButton<String>(
              key: Key('teacher_live_rec_more_${r.id}'),
              tooltip: l10n.teacherLiveRecActions,
              icon: const Icon(Icons.more_horiz_rounded),
              itemBuilder: (_) => [
                if (r.canImport)
                  PopupMenuItem(
                    value: 'import',
                    child: Text(l10n.teacherLiveRecImport),
                  ),
                if (r.canDelete)
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.teacherDelete),
                  ),
              ],
              onSelected: (v) => v == 'import' ? _import(r) : _delete(r, label),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherLiveRecordingLink)),
      body: TeacherAsyncView<_RecordingData>(
        refreshToken: _revision,
        load: _load,
        builder: (context, data) {
          final s = data.session;
          final items = data.recordings.items;
          final playable = items.where((r) => r.playable).toList();
          final selected =
              playable.where((r) => r.id == _selectedId).firstOrNull ??
              playable.where((r) => !r.external).firstOrNull;
          final start = DateTime.tryParse('${s['started_at']}');
          final end = DateTime.tryParse('${s['ended_at']}');
          final a = data.analytics;
          final ended = s['status'] == 'ended' || end != null;
          return RefreshIndicator(
            onRefresh: () async => setState(() => _revision++),
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                if (selected != null && !selected.external)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: LessonVideoPlayer(
                      key: ValueKey(selected.id),
                      videoUrl: selected.playbackUrl,
                      // Link presigned: thêm Bearer sẽ hỏng chữ ký
                      attachAuth: false,
                      allowSampleVideo: false,
                    ),
                  ),
                TeacherDetailHeader(
                  overline: s['class_name'] as String?,
                  title: '${s['title'] ?? ''}',
                ),
                TeacherSection(
                  children: [
                    if (start != null)
                      TeacherKeyValue(
                        l10n.teacherLiveRecDate,
                        teacherDisplayDate(s['started_at']),
                      ),
                    if (a != null)
                      TeacherKeyValue(
                        l10n.teacherLiveRecJoined,
                        '${a.totalViewers}',
                      ),
                    if (start != null && end != null)
                      TeacherKeyValue(
                        l10n.teacherLiveRecDuration,
                        teacherLiveDuration(end.difference(start).inSeconds),
                      ),
                  ],
                ),
                if (ended && data.recordings.canManage)
                  TeacherLiveEvaluationSection(
                    evaluations: _evals,
                    busy: _evaluating,
                    error: _evalError,
                    onEvaluate: _evaluate,
                  ),
                if (ended && data.recordings.canManage)
                  TeacherSection(
                    title: l10n.teacherLiveRecSection,
                    children: [
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            l10n.teacherLiveRecNone,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                      for (final (i, r) in items.indexed)
                        _managedRow(l10n, r, i, selected),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: OutlinedButton.icon(
                            key: const Key('teacher_live_rec_add'),
                            onPressed: _addExternal,
                            icon: const Icon(Icons.link_rounded),
                            label: Text(l10n.teacherLiveRecAddLink),
                          ),
                        ),
                      ),
                    ],
                  )
                else if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: AppStateView(
                      icon: Icons.videocam_off_outlined,
                      title: l10n.teacherLiveRecNone,
                    ),
                  )
                else if (items.length > 1 || items.first.external)
                  TeacherSection(
                    title: l10n.teacherLiveRecordingLink,
                    children: [
                      for (final (i, r) in items.indexed)
                        AppListRow(
                          key: Key('teacher_live_rec_${r.id}'),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          leading: Icon(
                            r.id == selected?.id
                                ? Icons.play_circle_rounded
                                : Icons.play_circle_outline_rounded,
                          ),
                          title: _recordingLabel(l10n, r, i),
                          subtitle: r.external
                              ? l10n.teacherLiveRecExternal
                              : null,
                          trailing: switch (_recordingStatus(l10n, r)) {
                            (final label, final tone) => TeacherStatus(
                              label,
                              tone: tone,
                            ),
                            null => null,
                          },
                          onTap: !r.playable
                              ? null
                              : r.external
                              ? () => _openExternal(r.playbackUrl!)
                              : () => setState(() => _selectedId = r.id),
                        ),
                    ],
                  )
                else if (selected == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: switch (_recordingStatus(l10n, items.first) ??
                        (l10n.teacherLiveRecProcessing, TeacherTone.warning)) {
                      (final label, final tone) => TeacherStatus(
                        label,
                        tone: tone,
                      ),
                    },
                  ),
                if (a != null)
                  TeacherSection(
                    title: l10n.teacherLiveStatsTitle,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: TeacherInlineStats(
                          items: [
                            ('${a.peakViewers}', l10n.teacherLiveStatsPeak),
                            (
                              '${a.totalMessages}',
                              l10n.teacherLiveStatsMessages,
                            ),
                            (
                              teacherLiveDuration(a.avgWatchSeconds),
                              l10n.teacherLiveStatsAvg,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Sheet thêm bản ghi bằng link ngoài (url + phần tuỳ chọn, theo DTO BE).
class _ExternalRecordingSheet extends StatefulWidget {
  const _ExternalRecordingSheet({required this.api, required this.sessionId});
  final TeacherApi api;
  final String sessionId;
  @override
  State<_ExternalRecordingSheet> createState() =>
      _ExternalRecordingSheetState();
}

class _ExternalRecordingSheetState extends State<_ExternalRecordingSheet> {
  final _form = GlobalKey<FormState>();
  final _url = TextEditingController();
  final _part = TextEditingController();
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _url.dispose();
    _part.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await teacherAddExternalRecording(
        widget.api,
        widget.sessionId,
        url: _url.text,
        part: int.tryParse(_part.text.trim()),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.teacherLiveRecAddTitle,
                  style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('teacher_live_rec_url'),
                  controller: _url,
                  keyboardType: TextInputType.url,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.teacherLiveRecUrl,
                    hintText: 'https://',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => teacherArticleUrlValid(v ?? '')
                      ? null
                      : l10n.teacherArticleUrlInvalid,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('teacher_live_rec_part'),
                  controller: _part,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.teacherLiveRecPartField,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final text = (v ?? '').trim();
                    if (text.isEmpty) return null;
                    final n = int.tryParse(text);
                    return n == null || n < 1 || n > 100
                        ? l10n.teacherLiveRecPartError
                        : null;
                  },
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      teacherLiveRecordingError(_error!, l10n),
                      style: tt.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  key: const Key('teacher_live_rec_submit'),
                  onPressed: _busy ? null : _submit,
                  child: Text(l10n.teacherLiveRecAddAction),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
