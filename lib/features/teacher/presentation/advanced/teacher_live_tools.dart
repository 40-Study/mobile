import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/chat/chat_bubble.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';
import 'package:study/widgets/whiteboard/whiteboard_canvas.dart';

class TeacherLiveChat extends StatefulWidget {
  const TeacherLiveChat({
    super.key,
    required this.api,
    required this.sessionId,
    required this.revision,
    required this.canManage,
    this.myUserId,
  });
  final TeacherApi api;
  final String sessionId;
  final int revision;
  final bool canManage;

  /// Id người dùng hiện tại để canh bong bóng của mình sang phải.
  final String? myUserId;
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

  // Nhấn giữ tin: ghim/bỏ ghim, xoá (xoá qua sheet xác nhận)
  Future<void> _manage(Map<String, dynamic> e) async {
    final l10n = AppLocalizations.of(context)!;
    final pinned = e['is_pinned'] == true;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: teacherDivided(sheet, [
            ListTile(
              minTileHeight: 56,
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(pinned ? l10n.teacherLiveUnpin : l10n.teacherLivePin),
              onTap: () => Navigator.pop(sheet, pinned ? 'unpin' : 'pin'),
            ),
            ListTile(
              minTileHeight: 56,
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(sheet).colorScheme.error,
              ),
              title: Text(l10n.teacherLiveDeleteMessage2),
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
          ]),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'delete') {
      final ok = await teacherConfirmSheet(
        context,
        title: l10n.teacherLiveDeleteMessage2,
        message: '${e['message'] ?? ''}',
        confirmLabel: l10n.teacherLiveDeleteMessage2,
        cancelLabel: l10n.goBack,
        danger: true,
      );
      if (!ok || !mounted) return;
      await action('/chat/${e['id']}', delete: true);
      return;
    }
    await action('/chat/${e['id']}/$choice');
  }

  void _send() {
    if (busy || input.text.trim().isEmpty) return;
    action(
      '/chat/send',
      data: {'session_id': widget.sessionId, 'message': input.text.trim()},
    );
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
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                children: [
                  if (items.length == 30 || page > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: items.length == 30
                              ? () => setState(() => page++)
                              : null,
                          child: Text(l10n.teacherConversationOlder),
                        ),
                        TextButton(
                          onPressed: page > 1
                              ? () => setState(() => page--)
                              : null,
                          child: Text(l10n.teacherConversationNewer),
                        ),
                      ],
                    ),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: Text(
                        l10n.teacherLiveChatEmpty,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  for (final e in items.reversed)
                    ChatBubble(
                      text: '${e['message'] ?? ''}',
                      isMine:
                          widget.myUserId != null &&
                          '${e['user_id']}' == widget.myUserId,
                      senderName: '${e['user_name'] ?? ''}',
                      showSender: '${e['user_id']}' != widget.myUserId,
                      time: DateTime.tryParse('${e['created_at']}'),
                      pinned: e['is_pinned'] == true,
                      onLongPress: widget.canManage && !busy
                          ? () => _manage(e)
                          : null,
                    ),
                ],
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: l10n.teacherLiveChatHint,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.teacherSend,
                  onPressed: busy ? null : _send,
                  icon: const Icon(Icons.send_rounded),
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
  Map<String, dynamic> files = {};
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
          files = snapshot['files'] is Map
              ? Map<String, dynamic>.from(snapshot['files'] as Map)
              : {};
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
      // Giữ file mới từ server khi client khác lưu cùng version cũ.
      files = {
        ...files,
        if (current['files'] is Map)
          ...Map<String, dynamic>.from(current['files'] as Map),
      };
      await widget.api.post(
        '/whiteboard/${widget.sessionId}/snapshot',
        data: {
          'session_id': widget.sessionId,
          'elements': elements,
          'app_state': appState,
          'files': files,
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
            'files': files,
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
                        child: WhiteboardCanvas(
                          elements: scene,
                          files: files,
                          pendingStroke: stroke,
                          scale: scale,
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
