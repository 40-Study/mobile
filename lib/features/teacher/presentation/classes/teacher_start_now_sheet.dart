import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_start_now_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_start_now_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

export 'package:study/features/teacher/data/teacher_start_now_api.dart';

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

class TeacherStartNowSheet extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherStartNowCubit(
      classes: teacherRepo<TeacherClassRepository>(
        api,
        TeacherClassRepositoryImpl.new,
      ),
      classId: classId,
    ),
    child: _StartNowView(sheet: this),
  );
}

class _StartNowView extends StatefulWidget {
  const _StartNowView({required this.sheet});
  final TeacherStartNowSheet sheet;
  @override
  State<_StartNowView> createState() => _StartNowViewState();
}

class _StartNowViewState extends State<_StartNowView> {
  TeacherStartNowSheet get _sheet => widget.sheet;
  TeacherStartNowCubit get _cubit => context.read<TeacherStartNowCubit>();
  late final _topic = TextEditingController(text: _sheet.initialTopic ?? '');
  late int _minutes = _sheet.initialMinutes ?? teacherStartNowDefaultMinutes;

  // Thời lượng AI đề xuất ngoài danh sách chọn nhanh vẫn hiện thành chip
  late final List<int> _durations = {
    ...teacherStartNowDurations,
    ?_sheet.initialMinutes,
  }.toList()..sort();

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  /// "HH:mm" giờ VN của bây giờ và lúc kết thúc (BE cắt ở 23:59).
  (String, String) _window() {
    final vn = (_sheet.clock ?? DateTime.now)().toUtc().add(teacherVnOffset);
    final start = DateTime.utc(vn.year, vn.month, vn.day, vn.hour, vn.minute);
    final lastMinute = DateTime.utc(vn.year, vn.month, vn.day, 23, 59);
    var end = start.add(Duration(minutes: _minutes));
    if (end.isAfter(lastMinute)) end = lastMinute;
    String two(int v) => v.toString().padLeft(2, '0');
    String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
    return (hm(start), hm(end));
  }

  void _setMinutes(int value) {
    setState(() => _minutes = value);
    _cubit.durationChanged();
  }

  void _submit() => _cubit.submit(minutes: _minutes, topic: _topic.text);

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TeacherStartNowCubit, TeacherStartNowState>(
        listenWhen: (a, b) => a.result != b.result && b.result != null,
        listener: (context, state) => Navigator.pop(context, state.result),
        builder: _content,
      );

  Widget _content(BuildContext context, TeacherStartNowState state) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (start, end) = _window();
    final error = state.error;
    final busy = state.busy;
    final retry = state.retry;
    // Còn trùng lịch với thời lượng đang chọn thì chưa cho bấm lại
    final blocked = state.blocked;
    final failure = state.failure;
    // Trùng lịch: câu server đã có giờ + gợi ý (tiếng Việt)
    final errorText = switch (error) {
      null => '',
      TeacherStartNowError.roomNotOpen => l10n.teacherStartNowRoomNotOpen,
      TeacherStartNowError.gone => l10n.teacherStartNowSessionGone,
      _ =>
        failure == null
            ? l10n.teacherErrorGeneric
            : teacherFailureMessage(failure, l10n: l10n),
    };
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
                    onSelected: busy || retry ? null : (_) => _setMinutes(m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('teacher_start_now_topic'),
              controller: _topic,
              enabled: !busy && !retry,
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
                title: switch (error) {
                  TeacherStartNowError.overlap =>
                    l10n.teacherStartNowOverlapTitle,
                  TeacherStartNowError.roomNotOpen =>
                    l10n.teacherStartNowRoomNotOpenTitle,
                  TeacherStartNowError.other ||
                  TeacherStartNowError.gone => null,
                },
                text: errorText,
                tone: retry ? TeacherTone.warning : TeacherTone.danger,
              ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const Key('teacher_start_now_submit'),
              onPressed: busy || blocked ? null : _submit,
              icon: busy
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
