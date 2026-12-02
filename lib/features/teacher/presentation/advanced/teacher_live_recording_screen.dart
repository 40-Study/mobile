import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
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
    final uri = Uri.tryParse(url);
    final ok =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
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
    if (r.status == 'failed') {
      return (l10n.teacherLiveRecFailed, TeacherTone.danger);
    }
    if (r.open || (!r.playable && !r.external)) {
      return (l10n.teacherLiveRecProcessing, TeacherTone.warning);
    }
    return null;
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
                if (items.isEmpty)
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
