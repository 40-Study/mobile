import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';
import 'package:study/widgets/whiteboard/whiteboard_painter.dart';

class TeacherLiveChat extends StatefulWidget {
  const TeacherLiveChat({
    super.key,
    required this.api,
    required this.sessionId,
    required this.revision,
    required this.canManage,
  });
  final TeacherApi api;
  final String sessionId;
  final int revision;
  final bool canManage;
  @override
  State<TeacherLiveChat> createState() => _TeacherLiveChatState();
}

class _TeacherLiveChatState extends State<TeacherLiveChat> {
  final input = TextEditingController();
  int revision = 0, page = 1;
  bool busy = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> action(String path, {dynamic data, bool delete = false}) async {
    setState(() => busy = true);
    try {
      if (delete) {
        await widget.api.delete(path);
      } else {
        await widget.api.post(path, data: data);
      }
      if (!mounted) return;
      if (path == '/chat/send') input.clear();
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(e, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: TeacherAsyncView<dynamic>(
            key: ValueKey('$revision-${widget.revision}-$page'),
            load: () => widget.api.get(
              '/chat/${widget.sessionId}/messages',
              query: {'page': page, 'page_size': 30},
            ),
            builder: (context, raw) {
              final items = teacherList(raw, keys: const ['messages']);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (items.isEmpty) Text(l10n.teacherLiveChatEmpty),
                  ...items.reversed.map(
                    (e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${e['message'] ?? ''}'),
                      subtitle: Text('${e['user_name'] ?? ''}'),
                      leading: e['is_pinned'] == true
                          ? const Icon(Icons.push_pin, size: 18)
                          : null,
                      trailing: widget.canManage
                          ? PopupMenuButton<String>(
                              enabled: !busy,
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: e['is_pinned'] == true
                                      ? 'unpin'
                                      : 'pin',
                                  child: Text(
                                    e['is_pinned'] == true
                                        ? l10n.teacherLiveUnpin
                                        : l10n.teacherLivePin,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.teacherLiveDeleteMessage2),
                                ),
                              ],
                              onSelected: (v) => action(
                                '/chat/${e['id']}${v == 'delete' ? '' : '/$v'}',
                                delete: v == 'delete',
                              ),
                            )
                          : null,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: page > 1
                            ? () => setState(() => page--)
                            : null,
                        child: Text(l10n.teacherConversationNewer),
                      ),
                      Text('$page'),
                      TextButton(
                        onPressed: items.length == 30
                            ? () => setState(() => page++)
                            : null,
                        child: Text(l10n.teacherConversationOlder),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.teacherLiveChatHint,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.teacherSend,
                  onPressed: busy
                      ? null
                      : () {
                          if (input.text.trim().isNotEmpty) {
                            action(
                              '/chat/send',
                              data: {
                                'session_id': widget.sessionId,
                                'message': input.text.trim(),
                              },
                            );
                          }
                        },
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TeacherLiveWhiteboard extends StatefulWidget {
  const TeacherLiveWhiteboard({
    super.key,
    required this.api,
    required this.sessionId,
    required this.revision,
    required this.canManage,
  });
  final TeacherApi api;
  final String sessionId;
  final int revision;
  final bool canManage;
  @override
  State<TeacherLiveWhiteboard> createState() => _TeacherLiveWhiteboardState();
}

class _TeacherLiveWhiteboardState extends State<TeacherLiveWhiteboard> {
  List<Map<String, dynamic>> elements = [];
  // Cache bản parse để không parse lại mỗi lần vẽ nét
  List<WhiteboardElement> scene = const [];
  Map<String, dynamic> appState = {};
  List<Offset>? stroke;
  int version = 0;
  bool busy = false, loaded = false, dirty = false;
  Object? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant TeacherLiveWhiteboard old) {
    super.didUpdateWidget(old);
    if (old.revision != widget.revision && !dirty && !busy) load();
  }

  Future<void> load() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final snapshot = teacherMap(
        await widget.api.get('/whiteboard/${widget.sessionId}/snapshot'),
      );
      if (mounted) {
        setState(() {
          elements = teacherList(snapshot, keys: const ['elements']);
          scene = WhiteboardParser.parseElements(elements);
          appState = teacherMap(snapshot['app_state']);
          version = (snapshot['version'] as num?)?.toInt() ?? 0;
          dirty = false;
          loaded = true;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    final conflict = AppLocalizations.of(context)!.teacherBoardConflict;
    setState(() => busy = true);
    try {
      // Check before saving because the backend accepts whole snapshots.
      final current = teacherMap(
        await widget.api.get('/whiteboard/${widget.sessionId}/snapshot'),
      );
      if (((current['version'] as num?)?.toInt() ?? 0) != version) {
        throw FormatException(conflict);
      }
      await widget.api.post(
        '/whiteboard/${widget.sessionId}/snapshot',
        data: {
          'session_id': widget.sessionId,
          'elements': elements,
          'app_state': appState,
          'version': version + 1,
        },
      );
      version++;
      dirty = false;
      // Cùng format web (`whiteboard_event`/`update`); kèm version để bên nhận
      // phát hiện lỡ cập nhật và tải lại snapshot
      await widget.api.post(
        '/whiteboard/${widget.sessionId}/event',
        data: {
          'type': 'whiteboard_event',
          'action': 'update',
          'payload': jsonEncode({
            'elements': elements,
            'appState': appState,
            'version': version,
          }),
        },
      );
      if (mounted) setState(() => error = null);
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> lock(bool locked) async {
    setState(() => busy = true);
    try {
      await widget.api.post(
        '/livestream/${widget.sessionId}/${locked ? 'lock' : 'unlock'}-whiteboard',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              locked
                  ? AppLocalizations.of(context)!.teacherBoardLocked
                  : AppLocalizations.of(context)!.teacherBoardUnlocked,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : load,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.reload),
              ),
              FilledButton.icon(
                onPressed: busy || !dirty ? null : save,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.teacherBoardSave),
              ),
              if (widget.canManage)
                PopupMenuButton<bool>(
                  enabled: !busy,
                  onSelected: lock,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: true,
                      child: Text(l10n.teacherBoardLock),
                    ),
                    PopupMenuItem(
                      value: false,
                      child: Text(l10n.teacherBoardUnlock),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (dirty) Text(l10n.teacherBoardUnsaved),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(teacherErrorMessage(error!, l10n: l10n)),
          ),
        if (busy) const LinearProgressIndicator(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final scale = min(bounds.maxWidth / 1000, bounds.maxHeight / 700);
              return Center(
                child: SizedBox(
                  width: 1000 * scale,
                  height: 700 * scale,
                  child: ClipRect(
                    child: ColoredBox(
                      color: Colors.white,
                      child: GestureDetector(
                        onPanStart: !loaded || busy || !widget.canManage
                            ? null
                            : (details) => setState(
                                () => stroke = [details.localPosition / scale],
                              ),
                        onPanUpdate: !loaded || busy || !widget.canManage
                            ? null
                            : (details) => setState(
                                () =>
                                    stroke?.add(details.localPosition / scale),
                              ),
                        onPanEnd: !loaded || busy || !widget.canManage
                            ? null
                            : (_) => setState(() {
                                if (stroke != null && stroke!.length > 1) {
                                  elements.add({
                                    'id':
                                        'mobile-${DateTime.now().microsecondsSinceEpoch}',
                                    'type': 'freedraw',
                                    'x': 0,
                                    'y': 0,
                                    'width': 1000,
                                    'height': 700,
                                    'angle': 0,
                                    'strokeColor': '#202124',
                                    'backgroundColor': 'transparent',
                                    'fillStyle': 'solid',
                                    'strokeWidth': 2,
                                    'strokeStyle': 'solid',
                                    'roughness': 0,
                                    'opacity': 100,
                                    'groupIds': <String>[],
                                    'frameId': null,
                                    'roundness': null,
                                    'seed': 0,
                                    'version': 1,
                                    'versionNonce': 0,
                                    'isDeleted': false,
                                    'boundElements': null,
                                    'updated':
                                        DateTime.now().millisecondsSinceEpoch,
                                    'link': null,
                                    'locked': false,
                                    'points': stroke!
                                        .map((p) => [p.dx, p.dy])
                                        .toList(),
                                    'pressures': <double>[],
                                    'simulatePressure': true,
                                    'lastCommittedPoint': null,
                                  });
                                  scene = WhiteboardParser.parseElements(
                                    elements,
                                  );
                                  dirty = true;
                                }
                                stroke = null;
                              }),
                        child: CustomPaint(
                          painter: WhiteboardPainter(
                            elements: scene,
                            pendingStroke: stroke,
                            scale: scale,
                          ),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(l10n.teacherBoardNote, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
