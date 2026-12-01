import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/widgets/empty_state.dart';

class TeacherLiveSessionsScreen extends StatefulWidget {
  const TeacherLiveSessionsScreen({super.key, this.api, this.classId});
  final TeacherApi? api;
  final String? classId;
  @override
  State<TeacherLiveSessionsScreen> createState() =>
      _TeacherLiveSessionsScreenState();
}

class _TeacherLiveSessionsScreenState extends State<TeacherLiveSessionsScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0, page = 1;

  Future<({List<Map<String, dynamic>> rooms, bool hasNext})>
  _loadRooms() async {
    final classId = widget.classId;
    if (classId != null) {
      final rooms = await teacherAllPages(api, '/livestream', 'data');
      return (
        rooms: rooms.where((room) => room['class_id'] == classId).toList(),
        hasNext: false,
      );
    }
    const pageSize = 20;
    final raw = await api.get(
      '/livestream',
      query: {'page': page, 'page_size': pageSize},
    );
    final rooms = teacherList(raw);
    final total = teacherPayload(raw)['total'];
    return (
      rooms: rooms,
      hasNext: total is num
          ? page * pageSize < total
          : rooms.length == pageSize,
    );
  }

  Future<void> create() async {
    final title = TextEditingController();
    String? createdId;
    String? classId = widget.classId, error;
    bool saving = false;
    final route = DialogRoute<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(context.l10n.teacherLiveCreateTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  maxLength: 255,
                  decoration: InputDecoration(
                    labelText: context.l10n.teacherLiveSessionNameLabel,
                  ),
                ),
                if (widget.classId == null)
                  TeacherAsyncView<dynamic>(
                    load: () => api.get(
                      '/classes/me',
                      query: {'page': 1, 'page_size': 100},
                    ),
                    builder: (context, raw) {
                      final classes = teacherList(raw, keys: const ['classes']);
                      return DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: context.l10n.teacherLiveClassLabel,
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
                Text(context.l10n.teacherLiveCreateNote),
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
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (title.text.trim().length < 3 || classId == null) {
                        update(
                          () => error = context.l10n.teacherLiveCreateInvalid,
                        );
                        return;
                      }
                      update(() => saving = true);
                      try {
                        final created = teacherPayload(
                          await api.post(
                            '/livestream',
                            data: {
                              'title': title.text.trim(),
                              'class_id': classId,
                              'max_viewers': 100,
                              'is_recorded': false,
                            },
                          ),
                        );
                        createdId = created['id']?.toString();
                        if (dialog.mounted) Navigator.pop(dialog);
                        if (mounted)
                          setState(() {
                            page = 1;
                            revision++;
                          });
                      } catch (e) {
                        if (dialog.mounted) {
                          update(() {
                            error = teacherErrorMessage(e);
                            saving = false;
                          });
                        }
                      }
                    },
              child: Text(
                saving
                    ? context.l10n.teacherLiveCreating
                    : context.l10n.teacherLiveCreateRoom,
              ),
            ),
          ],
        ),
      ),
    );
    await Navigator.of(context, rootNavigator: true).push(route);
    await route.completed;
    title.dispose();
    final id = createdId;
    if (mounted && id != null && id.isNotEmpty) await _openRoom(id);
  }

  Future<void> _openRoom(String id) async {
    await teacherPush<void>(
      context,
      TeacherLiveSessionScreen(api: api, sessionId: id),
    );
    if (mounted) setState(() => revision++);
  }

  String? _roomTime(Map<String, dynamic> room) {
    final start = DateTime.tryParse(
      '${room['started_at'] ?? room['scheduled_at'] ?? ''}',
    )?.toLocal();
    final end = DateTime.tryParse(
      '${room['ended_at'] ?? room['scheduled_end_at'] ?? ''}',
    )?.toLocal();
    if (start == null) return null;
    final full = DateFormat('dd/MM/yyyy HH:mm');
    return end == null
        ? full.format(start)
        : '${full.format(start)} – ${DateUtils.isSameDay(start, end) ? DateFormat('HH:mm').format(end) : full.format(end)}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.teacherAdvancedLiveTitle),
      actions: [
        IconButton(
          tooltip: context.l10n.reload,
          onPressed: () => setState(() => revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: create,
      icon: const Icon(Icons.add),
      label: Text(context.l10n.teacherLiveCreateRoom),
    ),
    body: TeacherAsyncView<({List<Map<String, dynamic>> rooms, bool hasNext})>(
      refreshToken: (revision, widget.classId),
      loading: const TeacherListPlaceholder(),
      load: _loadRooms,
      builder: (context, result) {
        final items = result.rooms;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          children: [
            if (items.isEmpty)
              EmptyState(
                style: EmptyStateStyle.inline,
                title: widget.classId == null && page > 1
                    ? 'Trang này chưa có phòng học'
                    : 'Chưa có phòng học trực tuyến',
                message: 'Bạn có thể tạo phòng học cho lớp.',
                actionLabel: context.l10n.teacherLiveCreateTitle,
                onAction: create,
              ),
            ...items.map(
              (e) => Card(
                child: ListTile(
                  leading: Icon(
                    e['status'] == 'live'
                        ? Icons.videocam
                        : Icons.videocam_outlined,
                  ),
                  title: Text('${e['title']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(switch (e['status']) {
                        'live' => context.l10n.teacherLiveStatusLive,
                        'ended' => context.l10n.teacherLiveStatusEnded,
                        _ =>
                          e['is_overdue'] == true
                              ? context.l10n.teacherLiveStatusOverdue
                              : context.l10n.teacherLiveStatusScheduled,
                      }),
                      if (_roomTime(e) case final time?) Text(time),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openRoom('${e['id']}'),
                ),
              ),
            ),
            if (widget.classId == null && (page > 1 || result.hasNext))
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: page > 1
                        ? () => setState(() {
                            page--;
                            revision++;
                          })
                        : null,
                    child: Text(context.l10n.teacherPrevious),
                  ),
                  Text(context.l10n.teacherPage('$page')),
                  TextButton(
                    onPressed: result.hasNext
                        ? () => setState(() {
                            page++;
                            revision++;
                          })
                        : null,
                    child: Text(context.l10n.teacherNext),
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class TeacherLiveSessionScreen extends StatefulWidget {
  const TeacherLiveSessionScreen({
    super.key,
    required this.sessionId,
    this.api,
  });
  final String sessionId;
  final TeacherApi? api;
  @override
  State<TeacherLiveSessionScreen> createState() =>
      _TeacherLiveSessionScreenState();
}

class _TeacherLiveSessionScreenState extends State<TeacherLiveSessionScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0;
  bool busy = false;
  Object? error;
  Future<void> action(String action) async {
    if (action == 'end' || action == 'delete') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(
            action == 'end'
                ? context.l10n.teacherLiveEndTitle
                : context.l10n.teacherLiveDeleteTitle,
          ),
          content: Text(
            action == 'end'
                ? context.l10n.teacherLiveEndMessage
                : context.l10n.teacherLiveDeleteMessage,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(context.l10n.goBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(context.l10n.confirm),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (action == 'join') {
        final auth = context.read<AuthBloc>().state;
        final name = auth is AuthAuthenticated
            ? (auth.user.fullName ?? auth.user.username ?? 'Giáo viên')
            : 'Giáo viên';
        final joined = teacherMap(
          await api.post(
            '/livestream/${widget.sessionId}/join',
            data: {'name': name},
          ),
        );
        if (joined['token'] is! String || joined['server_url'] is! String) {
          throw FormatException(context.l10n.teacherLiveJoinMissing);
        }
        if (!mounted) return;
        await teacherPush<void>(
          context,
          TeacherLiveRoomScreen(
            api: api,
            sessionId: widget.sessionId,
            joinData: joined,
          ),
        );
      } else if (action == 'delete') {
        await api.delete('/livestream/${widget.sessionId}');
        if (mounted) Navigator.pop(context);
      } else {
        await api.post('/livestream/${widget.sessionId}/$action');
      }
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.teacherLiveSessionTitle),
      actions: [
        IconButton(
          tooltip: context.l10n.reload,
          onPressed: () => setState(() => revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      key: ValueKey(revision),
      load: () => api.get('/livestream/${widget.sessionId}'),
      builder: (context, raw) {
        final item = teacherMap(raw);
        final auth = context.read<AuthBloc>().state;
        final own =
            auth is AuthAuthenticated && auth.user.id == item['host_id'];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${item['title'] ?? ''}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('${item['description'] ?? ''}'),
            Text(switch (item['status']) {
              'scheduled' => context.l10n.teacherLiveStatusScheduled,
              'live' => context.l10n.teacherLiveStatusLive,
              'ended' => context.l10n.teacherLiveStatusEnded,
              _ => context.l10n.teacherLiveStatusUpdating,
            }),
            if (item['scheduled_at'] != null)
              Text(
                context.l10n.teacherLiveScheduledAt(
                  '${teacherDisplayDate(item['scheduled_at'])}',
                ),
              ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  teacherErrorMessage(error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (item['status'] == 'live')
              FilledButton.icon(
                onPressed: busy ? null : () => action('join'),
                icon: const Icon(Icons.videocam),
                label: Text(context.l10n.teacherLiveJoin),
              ),
            if (own && item['status'] == 'scheduled') ...[
              FilledButton(
                onPressed: busy ? null : () => action('start'),
                child: Text(context.l10n.teacherLiveStart),
              ),
              TextButton(
                onPressed: busy ? null : () => action('delete'),
                child: Text(context.l10n.teacherLiveDeleteUnstarted),
              ),
            ],
            if (own && item['status'] == 'live')
              OutlinedButton(
                onPressed: busy ? null : () => action('end'),
                child: Text(context.l10n.teacherLiveEnd),
              ),
            if (item['status'] == 'ended')
              Padding(
                padding: EdgeInsets.only(top: 20),
                child: Text(context.l10n.teacherLiveEnded),
              ),
          ],
        );
      },
    ),
  );
}
