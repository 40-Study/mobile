import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thời lượng chọn nhanh (BE nhận 30..240, mặc định 60).
const teacherStartNowDurations = [30, 45, 60, 90, 120];
const teacherStartNowDefaultMinutes = 60;
const teacherStartNowTopicMax = 200;

/// Buổi BE trả về sau POST start-now.
class TeacherStartNowResult {
  const TeacherStartNowResult({
    required this.sessionId,
    required this.livestreamId,
    required this.alreadyRunning,
  });
  factory TeacherStartNowResult.fromJson(Map<String, dynamic> json) =>
      TeacherStartNowResult(
        sessionId: json['session_id']?.toString() ?? '',
        livestreamId: json['livestream_id']?.toString() ?? '',
        alreadyRunning: json['already_running'] == true,
      );
  final String sessionId;
  final String livestreamId;
  final bool alreadyRunning;
}

/// POST /classes/:id/sessions/start-now; gọi lặp an toàn (BE trả buổi đang chạy).
Future<TeacherStartNowResult> teacherStartClassNow(
  TeacherApi api,
  String classId, {
  required int durationMinutes,
  String topic = '',
  String? sessionId,
}) async {
  final body = <String, dynamic>{
    'duration_minutes': durationMinutes,
    if (sessionId != null) 'session_id': sessionId,
    if (topic.trim().isNotEmpty) 'topic': topic.trim(),
  };
  final result = TeacherStartNowResult.fromJson(
    teacherPayload(
      await api.post('/classes/$classId/sessions/start-now', data: body),
    ),
  );
  if (result.livestreamId.isEmpty) {
    throw FormatException(teacherL10n().teacherLiveJoinMissing);
  }
  return result;
}

/// Mở sheet "Dạy ngay"; trả buổi đã mở, null nếu đóng sheet.
Future<TeacherStartNowResult?> showTeacherStartNowSheet(
  BuildContext context, {
  required TeacherApi api,
  required String classId,
  DateTime Function()? clock,
  int? initialMinutes,
  String? initialTopic,
}) => showModalBottomSheet<TeacherStartNowResult>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => TeacherStartNowSheet(
    api: api,
    classId: classId,
    clock: clock,
    initialMinutes: initialMinutes,
    initialTopic: initialTopic,
  ),
);

class TeacherStartNowSheet extends StatefulWidget {
  const TeacherStartNowSheet({
    super.key,
    required this.api,
    required this.classId,
    this.clock,
    this.initialMinutes,
    this.initialTopic,
  });
  final TeacherApi api;
  final String classId;

  /// Điền sẵn từ thẻ trợ lý AI (start_class_now); null → mặc định 60 phút.
  final int? initialMinutes;
  final String? initialTopic;

  /// Giờ hiện tại (test cố định giờ); mặc định DateTime.now.
  final DateTime Function()? clock;
  @override
  State<TeacherStartNowSheet> createState() => _TeacherStartNowSheetState();
}

enum _SheetError { overlap, roomNotOpen, gone, other }

class _TeacherStartNowSheetState extends State<TeacherStartNowSheet> {
  late final _topic = TextEditingController(text: widget.initialTopic ?? '');
  late int _minutes = widget.initialMinutes ?? teacherStartNowDefaultMinutes;

  // Thời lượng AI đề xuất ngoài danh sách chọn nhanh vẫn hiện thành chip
  late final List<int> _durations = {
    ...teacherStartNowDurations,
    ?widget.initialMinutes,
  }.toList()..sort();
  bool _busy = false;
  String? _retrySessionId;
  ({_SheetError kind, String text})? _error;

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  /// "HH:mm" giờ VN của bây giờ và lúc kết thúc (BE cắt ở 23:59).
  (String, String) _window() {
    final vn = (widget.clock ?? DateTime.now)().toUtc().add(teacherVnOffset);
    final start = DateTime.utc(vn.year, vn.month, vn.day, vn.hour, vn.minute);
    final lastMinute = DateTime.utc(vn.year, vn.month, vn.day, 23, 59);
    var end = start.add(Duration(minutes: _minutes));
    if (end.isAfter(lastMinute)) end = lastMinute;
    String two(int v) => v.toString().padLeft(2, '0');
    String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
    return (hm(start), hm(end));
  }

  void _setMinutes(int value) => setState(() {
    _minutes = value;
    // Đổi thời lượng là cách gỡ trùng lịch → bỏ lỗi cũ
    if (_error?.kind == _SheetError.overlap) _error = null;
  });

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final result = await teacherStartClassNow(
        widget.api,
        widget.classId,
        durationMinutes: _minutes,
        topic: _topic.text,
        sessionId: _retrySessionId,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (error) {
      if (!mounted) return;
      final code = teacherErrorCode(error);
      final kind = switch (code) {
        'ERR_START_NOW_CLASS_OVERLAP' ||
        'ERR_START_NOW_TEACHER_OVERLAP' => _SheetError.overlap,
        'ERR_ROOM_NOT_OPEN' => _SheetError.roomNotOpen,
        'ERR_START_NOW_SESSION_GONE' => _SheetError.gone,
        _ => _SheetError.other,
      };
      if (kind == _SheetError.roomNotOpen && error is DioException) {
        final body = error.response?.data;
        final id = body is Map ? body['session_id'] : null;
        if (id is String && id.isNotEmpty) _retrySessionId = id;
      }
      setState(() {
        _busy = false;
        _error = (
          kind: kind,
          // Trùng lịch: câu server đã có giờ + gợi ý (tiếng Việt)
          text: switch (kind) {
            _SheetError.roomNotOpen => l10n.teacherStartNowRoomNotOpen,
            _SheetError.gone => l10n.teacherStartNowSessionGone,
            _ => teacherErrorMessage(error, l10n: l10n),
          },
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (start, end) = _window();
    final error = _error;
    final retry = error?.kind == _SheetError.roomNotOpen;
    // Còn trùng lịch với thời lượng đang chọn thì chưa cho bấm lại
    final blocked =
        error?.kind == _SheetError.overlap ||
        error?.kind == _SheetError.gone ||
        (retry && _retrySessionId == null);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.teacherStartNowAction,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.teacherStartNowSubtitle,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.teacherStartNowDuration, style: tt.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final m in _durations)
                  ChoiceChip(
                    key: Key('teacher_start_now_duration_$m'),
                    label: Text(
                      m % 60 == 0 && m > 60
                          ? l10n.teacherStartNowHours(m ~/ 60)
                          : l10n.teacherStartNowMinutes(m),
                    ),
                    selected: _minutes == m,
                    onSelected: _busy || retry ? null : (_) => _setMinutes(m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('teacher_start_now_topic'),
              controller: _topic,
              enabled: !_busy && !retry,
              maxLength: teacherStartNowTopicMax,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.teacherStartNowTopic),
            ),
            Text(
              l10n.teacherStartNowWindow(start, end),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            if (error != null)
              TeacherNote(
                key: const Key('teacher_start_now_error'),
                title: switch (error.kind) {
                  _SheetError.overlap => l10n.teacherStartNowOverlapTitle,
                  _SheetError.roomNotOpen =>
                    l10n.teacherStartNowRoomNotOpenTitle,
                  _SheetError.other || _SheetError.gone => null,
                },
                text: error.text,
                tone: retry ? TeacherTone.warning : TeacherTone.danger,
              ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const Key('teacher_start_now_submit'),
              onPressed: _busy || blocked ? null : _submit,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      retry ? Icons.replay_rounded : Icons.videocam_outlined,
                    ),
              label: Text(
                retry ? l10n.teacherStartNowRetry : l10n.teacherStartNowSubmit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
