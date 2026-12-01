import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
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
                    TeacherAsyncView<dynamic>(
                      load: () => api.get(
                        '/classes/me',
                        query: {'page': 1, 'page_size': 100},
                      ),
                      builder: (context, raw) {
                        final classes = teacherList(
                          raw,
                          keys: const ['classes'],
                        );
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
                        try {
                          await api.post(
                            '/livestream',
                            data: {
                              'title': title.text.trim(),
                              'class_id': classId,
                              'max_viewers': 100,
                              'is_recorded': false,
                            },
                          );
                          if (dialog.mounted) Navigator.pop(dialog);
                          if (mounted) setState(() => revision++);
                        } catch (e) {
                          if (dialog.mounted) {
                            update(() {
                              error = teacherErrorMessage(e, l10n: l10n);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAdvancedLiveTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: () => setState(() => revision++),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: create,
        icon: const Icon(Icons.add),
        label: Text(l10n.teacherLiveCreateRoom),
      ),
      body: TeacherAsyncView<dynamic>(
        refreshToken: revision,
        loading: const TeacherListPlaceholder(),
        load: () =>
            api.get('/livestream', query: {'page': page, 'page_size': 20}),
        builder: (context, raw) {
          final all = teacherList(raw);
          final items = widget.classId == null
              ? all
              : all.where((e) => e['class_id'] == widget.classId).toList();
          final total =
              (teacherMap(raw)['total'] as num?)?.toInt() ?? all.length;
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              if (items.isEmpty)
                EmptyState(
                  style: EmptyStateStyle.inline,
                  title: l10n.teacherLiveEmptyTitle,
                  message: l10n.teacherLiveEmptyMessage,
                  actionLabel: l10n.teacherLiveCreateTitle,
                  onAction: create,
                ),
              ...items.map(
                (e) => ListTile(
                  leading: Icon(
                    e['status'] == 'live'
                        ? Icons.videocam
                        : Icons.videocam_outlined,
                  ),
                  title: Text('${e['title']}'),
                  subtitle: Text(switch (e['status']) {
                    'live' => l10n.teacherLiveStatusLive,
                    'ended' => l10n.teacherLiveStatusEnded,
                    _ =>
                      e['is_overdue'] == true
                          ? l10n.teacherLiveStatusOverdue
                          : l10n.teacherLiveStatusScheduled,
                  }),
                  onTap: () async {
                    await teacherPush<void>(
                      context,
                      TeacherLiveSessionScreen(
                        api: api,
                        sessionId: '${e['id']}',
                      ),
                    );
                    if (mounted) setState(() => revision++);
                  },
                ),
              ),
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
                    child: Text(l10n.teacherPrevious),
                  ),
                  Text(l10n.teacherPage('$page')),
                  TextButton(
                    onPressed: page * 20 < total
                        ? () => setState(() {
                            page++;
                            revision++;
                          })
                        : null,
                    child: Text(l10n.teacherNext),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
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
        builder: (c) {
          final l10n = AppLocalizations.of(c)!;
          return AlertDialog(
            title: Text(
              action == 'end'
                  ? l10n.teacherLiveEndTitle
                  : l10n.teacherLiveDeleteTitle,
            ),
            content: Text(
              action == 'end'
                  ? l10n.teacherLiveEndMessage
                  : l10n.teacherLiveDeleteMessage,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(l10n.goBack),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text(l10n.confirm),
              ),
            ],
          );
        },
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (action == 'join') {
        final missingRoom = AppLocalizations.of(
          context,
        )!.teacherLiveJoinMissing;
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
          throw FormatException(missingRoom);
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherLiveSessionTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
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
                'scheduled' => l10n.teacherLiveStatusScheduled,
                'live' => l10n.teacherLiveStatusLive,
                'ended' => l10n.teacherLiveStatusEnded,
                _ => l10n.teacherLiveStatusUpdating,
              }),
              if (item['scheduled_at'] != null)
                Text(
                  l10n.teacherLiveScheduledAt(
                    teacherDisplayDate(item['scheduled_at']),
                  ),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    teacherErrorMessage(error!, l10n: l10n),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (item['status'] == 'live')
                FilledButton.icon(
                  onPressed: busy ? null : () => action('join'),
                  icon: const Icon(Icons.videocam),
                  label: Text(l10n.teacherLiveJoin),
                ),
              if (own && item['status'] == 'scheduled') ...[
                FilledButton(
                  onPressed: busy ? null : () => action('start'),
                  child: Text(l10n.teacherLiveStart),
                ),
                TextButton(
                  onPressed: busy ? null : () => action('delete'),
                  child: Text(l10n.teacherLiveDeleteUnstarted),
                ),
              ],
              if (own && item['status'] == 'live')
                OutlinedButton(
                  onPressed: busy ? null : () => action('end'),
                  child: Text(l10n.teacherLiveEnd),
                ),
              if (item['status'] == 'ended')
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(l10n.teacherLiveEnded),
                ),
            ],
          );
        },
      ),
    );
  }
}
