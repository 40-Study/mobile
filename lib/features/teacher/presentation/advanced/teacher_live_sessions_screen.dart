import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/bloc/live/teacher_live_sessions_cubit.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_recording_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';
import 'package:study/features/teacher/repository/teacher_live_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

export 'package:study/features/teacher/data/live_api.dart'
    show teacherSortLiveSessions;

/// Nhãn + tone trạng thái buổi live (scheduled/live/ended/cancelled, quá giờ).
(String, TeacherTone) teacherLiveStatus(
  AppLocalizations l10n,
  Map<String, dynamic> item,
) => switch (item['status']) {
  'live' => (l10n.teacherLiveOnAir, TeacherTone.success),
  'ended' => (l10n.teacherLiveStatusEnded, TeacherTone.neutral),
  'cancelled' => (l10n.teacherStatusCancelled, TeacherTone.danger),
  'scheduled' when item['is_overdue'] == true => (
    l10n.teacherLiveStatusOverdue,
    TeacherTone.warning,
  ),
  'scheduled' => (l10n.teacherLiveStatusScheduled, TeacherTone.primary),
  _ => (l10n.teacherLiveStatusUpdating, TeacherTone.neutral),
};

bool _ownsLive(BuildContext context, Map<String, dynamic> item) {
  final auth = context.read<AuthBloc?>()?.state;
  return auth is AuthAuthenticated && auth.user.id == item['host_id'];
}

// Khớp BE canManageSession: host HOẶC GV của lớp (đồng dạy) được start/end
bool _canRunLive(
  BuildContext context,
  Map<String, dynamic> item,
  Set<String> classIds,
) => _ownsLive(context, item) || classIds.contains('${item['class_id']}');

/// RFC3339 (giây, UTC) cho `scheduled_at` của BE.
String teacherLiveNow([DateTime? now]) =>
    '${(now ?? DateTime.now()).toUtc().toIso8601String().split('.').first}Z';

/// Thời lượng buổi đã xong từ started_at/ended_at; null nếu thiếu.
String? _liveLength(Map<String, dynamic> item) {
  final start = DateTime.tryParse('${item['started_at']}');
  final end = DateTime.tryParse('${item['ended_at']}');
  if (start == null || end == null) return null;
  return teacherLiveDuration(end.difference(start).inSeconds);
}

TeacherLiveRepository _liveRepo(TeacherApi? api) =>
    teacherRepo<TeacherLiveRepository>(api, TeacherLiveRepositoryImpl.new);

/// Join phòng (POST join) rồi mở phòng live; lỗi ([TeacherFailureException]
/// từ repository hoặc thiếu token) thì ném ra cho caller.
/// Trả true khi GV đã bấm Kết thúc trong phòng.
Future<bool> teacherJoinLive(
  BuildContext context,
  TeacherApi api,
  String sessionId,
) async {
  final l10n = AppLocalizations.of(context)!;
  final auth = context.read<AuthBloc?>()?.state;
  final name = auth is AuthAuthenticated
      ? (auth.user.fullName ?? auth.user.username ?? l10n.roleTeacher)
      : l10n.roleTeacher;
  final result = await _liveRepo(api).join(sessionId, name);
  final joined = switch (result) {
    Success(:final value) => value,
    FailureResult(:final error) => throw TeacherFailureException(error),
  };
  if (joined['token'] is! String || joined['server_url'] is! String) {
    throw FormatException(l10n.teacherLiveJoinMissing);
  }
  if (!context.mounted) return false;
  final ended = await teacherPush<bool>(
    context,
    TeacherLiveRoomScreen(api: api, sessionId: sessionId, joinData: joined),
  );
  return ended == true;
}

/// Sheet xác nhận "Bắt đầu" → POST start → vào phòng. Trả true nếu đã start.
Future<bool> teacherStartLive(
  BuildContext context,
  TeacherApi api,
  String sessionId,
) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await teacherConfirmSheet(
    context,
    title: l10n.teacherLiveStartTitle,
    message: l10n.teacherLiveStartMessage,
    confirmLabel: l10n.teacherLiveStartShort,
    cancelLabel: l10n.cancel,
  );
  if (!ok || !context.mounted) return false;
  try {
    TeacherFailureException.throwIfFailed(
      await _liveRepo(api).start(sessionId),
    );
    if (context.mounted) await teacherJoinLive(context, api, sessionId);
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(teacherLiveErrorText(e, l10n))));
    }
    return false;
  }
}

/// Text lỗi luồng live: lỗi repository ([TeacherFailureException]) hoặc
/// exception (vd thiếu token) — cùng câu với `teacherErrorMessage`.
String teacherLiveErrorText(Object error, AppLocalizations l10n) =>
    teacherFailureMessage(teacherFailureOf(error), l10n: l10n);

/// Buổi live của lớp: mỗi buổi một dòng; sắp tới có "Bắt đầu", đã xong có
/// "Bản ghi".
class TeacherLiveSessionsScreen extends StatelessWidget {
  const TeacherLiveSessionsScreen({super.key, this.api, this.classId});
  final TeacherApi? api;
  final String? classId;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        TeacherLiveSessionsCubit(live: _liveRepo(api), classId: classId)
          ..load(),
    child: _TeacherLiveSessionsView(api: api, classId: classId),
  );
}

class _TeacherLiveSessionsView extends StatefulWidget {
  const _TeacherLiveSessionsView({this.api, this.classId});
  final TeacherApi? api;
  final String? classId;
  @override
  State<_TeacherLiveSessionsView> createState() =>
      _TeacherLiveSessionsScreenState();
}

class _TeacherLiveSessionsScreenState extends State<_TeacherLiveSessionsView> {
  // Luồng vào phòng + màn con nhận TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final _repo = _liveRepo(widget.api);
  TeacherLiveSessionsCubit get _cubit =>
      context.read<TeacherLiveSessionsCubit>();

  Future<void> create() async {
    final title = TextEditingController();
    String? classId = widget.classId, error;
    bool saving = false;
    final route = DialogRoute<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.teacherLiveCreateTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    maxLength: 255,
                    decoration: InputDecoration(
                      labelText: l10n.teacherLiveSessionNameLabel,
                    ),
                  ),
                  if (widget.classId == null)
                    TeacherFetchView<List<Map<String, dynamic>>>(
                      fetch: _repo.classOptions,
                      builder: (context, classes) {
                        return DropdownButtonFormField<String>(
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.teacherLiveClassLabel,
                          ),
                          items: classes
                              .map(
                                (e) => DropdownMenuItem(
                                  value: '${e['id']}',
                                  child: Text(
                                    '${e['name']}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: saving
                              ? null
                              : (v) => update(() => classId = v),
                        );
                      },
                    ),
                  Text(l10n.teacherLiveCreateNote),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialog),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (title.text.trim().length < 3 || classId == null) {
                          update(() => error = l10n.teacherLiveCreateInvalid);
                          return;
                        }
                        update(() => saving = true);
                        // Một hành động → gọi repository trực tiếp
                        final result = await _repo.createRoom(
                          title: title.text.trim(),
                          classId: classId!,
                          // Có giờ → BE gắn phiên này vào buổi học trùng
                          // giờ thay vì tự mở phòng thứ hai lúc T-15
                          scheduledAt: teacherLiveNow(),
                        );
                        switch (result) {
                          case Success():
                            if (dialog.mounted) Navigator.pop(dialog);
                            await _cubit.refresh();
                          case FailureResult(error: final failure):
                            if (dialog.mounted) {
                              update(() {
                                error = teacherFailureMessage(
                                  failure,
                                  l10n: l10n,
                                );
                                saving = false;
                              });
                            }
                        }
                      },
                child: Text(
                  saving
                      ? l10n.teacherLiveCreating
                      : l10n.teacherLiveCreateRoom,
                ),
              ),
            ],
          );
        },
      ),
    );
    await Navigator.of(context, rootNavigator: true).push(route);
    await route.completed;
    title.dispose();
  }

  Future<void> _start(Map<String, dynamic> item) =>
      _cubit.startFlow(() => teacherStartLive(context, api, '${item['id']}'));

  Future<void> _open(Widget screen) async {
    final cubit = _cubit;
    await teacherPush<void>(context, screen);
    await cubit.refresh();
  }

  Widget _row(
    BuildContext context,
    Map<String, dynamic> e,
    Set<String> classIds,
    bool busy,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final id = '${e['id']}';
    final (status, tone) = teacherLiveStatus(l10n, e);
    final length = _liveLength(e);
    final Widget trailing = switch (e['status']) {
      'scheduled' when _canRunLive(context, e, classIds) => FilledButton(
        key: Key('teacher_live_start_$id'),
        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: busy ? null : () => _start(e),
        child: Text(l10n.teacherLiveStartShort),
      ),
      'ended' => TextButton(
        key: Key('teacher_live_recording_$id'),
        style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: () => _open(
          TeacherLiveRecordingScreen(api: api, sessionId: id, session: e),
        ),
        child: Text(l10n.teacherLiveRecordingLink),
      ),
      _ => TeacherStatus(status, tone: tone),
    };
    return AppListRow(
      key: Key('teacher_live_$id'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      leading: _LiveTime(
        at: DateTime.tryParse(
          '${e['started_at'] ?? e['scheduled_at'] ?? ''}',
        )?.toLocal(),
      ),
      title: '${e['title'] ?? ''}',
      subtitle: [
        if (widget.classId == null && e['class_name'] != null)
          '${e['class_name']}',
        if (e['status'] == 'ended' && length != null) length else status,
      ].join(' · '),
      trailing: trailing,
      onTap: () => _open(TeacherLiveSessionScreen(api: api, sessionId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<TeacherLiveSessionsCubit>().state;
    final items = state.data?.items;
    // Lấy tên lớp từ dòng đầu để làm tiêu đề "Live · <lớp>"
    final className = widget.classId == null || items == null || items.isEmpty
        ? null
        : items.first['class_name'] as String?;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          className == null
              ? l10n.teacherAdvancedLiveTitle
              : l10n.teacherLiveListTitle(className),
        ),
        actions: [
          IconButton(
            tooltip: l10n.teacherLiveCreateRoom,
            onPressed: create,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: TeacherLoadView<TeacherLiveSessionsData>(
        state: state.load,
        onRetry: _cubit.load,
        loading: const TeacherListPlaceholder(),
        builder: (context, data) {
          final items = data.items;
          return RefreshIndicator(
            onRefresh: _cubit.refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    child: AppStateView(
                      icon: Icons.videocam_outlined,
                      title: l10n.teacherLiveEmptyShort,
                      actionLabel: l10n.teacherLiveCreateTitle,
                      onAction: create,
                    ),
                  )
                else
                  TeacherSection(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    children: [
                      for (final e in items)
                        _row(context, e, data.classIds, state.busy),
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

/// Cột giờ bên trái dòng: HH:mm + "Hôm nay"/dd/MM.
class _LiveTime extends StatelessWidget {
  const _LiveTime({required this.at});
  final DateTime? at;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final d = at;
    final today =
        d != null &&
        d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
    return SizedBox(
      width: 52,
      child: Column(
        children: [
          Text(
            d == null ? '—' : DateFormat('HH:mm').format(d),
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          if (d != null)
            Text(
              today ? l10n.teacherScheduleToday : DateFormat('dd/MM').format(d),
              style: tt.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Chi tiết một buổi (giữ class cho deep link): trạng thái + thao tác.
class TeacherLiveSessionScreen extends StatelessWidget {
  const TeacherLiveSessionScreen({
    super.key,
    required this.sessionId,
    this.api,
  });
  final String sessionId;
  final TeacherApi? api;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        TeacherLiveSessionCubit(live: _liveRepo(api), sessionId: sessionId)
          ..load(),
    child: _TeacherLiveSessionView(sessionId: sessionId, api: api),
  );
}

class _TeacherLiveSessionView extends StatefulWidget {
  const _TeacherLiveSessionView({required this.sessionId, this.api});
  final String sessionId;
  final TeacherApi? api;
  @override
  State<_TeacherLiveSessionView> createState() =>
      _TeacherLiveSessionScreenState();
}

class _TeacherLiveSessionScreenState extends State<_TeacherLiveSessionView> {
  // Luồng vào phòng + màn con nhận TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  TeacherLiveSessionCubit get _cubit => context.read<TeacherLiveSessionCubit>();

  Future<void> action(String action) async {
    if (_cubit.state.busy) return;
    final l10n = AppLocalizations.of(context)!;
    if (action == 'start') {
      await _cubit.startFlow(
        () => teacherStartLive(context, api, widget.sessionId),
      );
      return;
    }
    if (action == 'end' || action == 'delete') {
      final yes = await teacherConfirmSheet(
        context,
        title: action == 'end'
            ? l10n.teacherLiveEndTitle
            : l10n.teacherLiveDeleteTitle,
        message: action == 'end'
            ? l10n.teacherLiveEndMessage
            : l10n.teacherLiveDeleteMessage,
        confirmLabel: action == 'end'
            ? l10n.teacherLiveEndShort
            : l10n.teacherLiveDeleteUnstarted,
        cancelLabel: l10n.goBack,
        danger: true,
      );
      if (!yes || !mounted) return;
    }
    switch (action) {
      case 'join':
        await _cubit.joinFlow(
          () => teacherJoinLive(context, api, widget.sessionId),
        );
      case 'delete':
        final result = await _cubit.delete();
        if (mounted && result != null && result.isSuccess) {
          Navigator.pop(context);
        }
      default:
        await _cubit.end();
    }
  }

  /// Mở form ở chế độ sửa; tải lại chi tiết khi đã lưu.
  Future<void> _edit(Map<String, dynamic> item) async {
    final cubit = _cubit;
    final saved = await teacherPush<Object?>(
      context,
      TeacherLiveSessionFormScreen(api: api, session: item),
    );
    if (saved == true) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<TeacherLiveSessionCubit>().state;
    final busy = state.busy;
    final error = state.failure;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherLiveSessionTitle)),
      body: TeacherLoadView<TeacherLiveSessionDetail>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, detail) {
          final item = detail.item;
          final own = _canRunLive(context, item, detail.classIds);
          final (status, tone) = teacherLiveStatus(l10n, item);
          final length = _liveLength(item);
          final cs = Theme.of(context).colorScheme;
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              TeacherDetailHeader(
                overline: item['class_name'] as String?,
                title: '${item['title'] ?? ''}',
                status: TeacherStatus(status, tone: tone),
              ),
              TeacherSection(
                children: [
                  if (item['scheduled_at'] != null)
                    TeacherKeyValue(
                      l10n.teacherLiveRecDate,
                      teacherDisplayDate(item['scheduled_at']),
                    ),
                  if (length != null)
                    TeacherKeyValue(l10n.teacherLiveRecDuration, length),
                  if ('${item['description'] ?? ''}'.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text('${item['description']}'),
                    ),
                ],
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    teacherFailureMessage(error, l10n: l10n),
                    style: TextStyle(color: cs.error),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item['status'] == 'live')
                      FilledButton.icon(
                        onPressed: busy ? null : () => action('join'),
                        icon: const Icon(Icons.videocam),
                        label: Text(l10n.teacherLiveJoin),
                      ),
                    if (own && item['status'] == 'scheduled') ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('teacher_live_edit'),
                              onPressed: busy ? null : () => _edit(item),
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(l10n.teacherLiveEditAction),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              onPressed: busy ? null : () => action('start'),
                              child: Text(l10n.teacherLiveStart),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: cs.error),
                        onPressed: busy ? null : () => action('delete'),
                        child: Text(l10n.teacherLiveDeleteUnstarted),
                      ),
                    ],
                    if (own && item['status'] == 'live')
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cs.error,
                          side: BorderSide(color: cs.error),
                        ),
                        onPressed: busy ? null : () => action('end'),
                        child: Text(l10n.teacherLiveEnd),
                      ),
                    // Buổi đã bắt đầu/kết thúc: BE chỉ cho sửa tên, mô tả
                    if (own &&
                        (item['status'] == 'live' || item['status'] == 'ended'))
                      OutlinedButton.icon(
                        key: const Key('teacher_live_edit'),
                        onPressed: busy ? null : () => _edit(item),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.teacherLiveEditTextOnly),
                      ),
                    if (item['status'] == 'ended')
                      OutlinedButton(
                        onPressed: () => teacherPush<void>(
                          context,
                          TeacherLiveRecordingScreen(
                            api: api,
                            sessionId: widget.sessionId,
                            session: item,
                          ),
                        ),
                        child: Text(l10n.teacherLiveRecordingLink),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
