import 'dart:math';

import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';
import 'package:study/features/teacher/repository/teacher_live_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/chat/chat_bubble.dart';
import 'package:study/widgets/whiteboard/whiteboard_canvas.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';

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

// Công cụ live giữ setState cục bộ (theo kế hoạch); REST qua repository
class _TeacherLiveChatState extends State<TeacherLiveChat> {
  late final _repo = teacherRepo<TeacherLiveRepository>(
    widget.api,
    TeacherLiveRepositoryImpl.new,
  );
  final input = TextEditingController();
  int revision = 0, page = 1;
  bool busy = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  /// Chạy một lệnh chat; [sent] = lệnh gửi tin (xong thì xoá ô nhập).
  Future<void> action(
    Future<ApiResult<void>> Function() call, {
    bool sent = false,
  }) async {
    setState(() => busy = true);
    final result = await call();
    if (!mounted) return;
    switch (result) {
      case Success():
        if (sent) input.clear();
        setState(() {
          revision++;
          busy = false;
        });
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherFailureMessage(
                failure,
                l10n: AppLocalizations.of(context),
              ),
            ),
          ),
        );
        setState(() => busy = false);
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
      await action(() => _repo.deleteChat('${e['id']}'));
      return;
    }
    await action(() => _repo.chatAction('${e['id']}', choice));
  }

  void _send() {
    if (busy || input.text.trim().isEmpty) return;
    final message = input.text.trim();
    action(() => _repo.sendChat(widget.sessionId, message), sent: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: TeacherFetchView<List<Map<String, dynamic>>>(
            key: ValueKey('$revision-${widget.revision}-$page'),
            fetch: () => _repo.chatMessages(widget.sessionId, page: page),
            builder: (context, items) {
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
  late final _repo = teacherRepo<TeacherLiveRepository>(
    widget.api,
    TeacherLiveRepositoryImpl.new,
  );
  List<Map<String, dynamic>> elements = [];
  // Cache bản parse để không parse lại mỗi lần vẽ nét
  List<WhiteboardElement> scene = const [];
  Map<String, dynamic> appState = {};
  Map<String, dynamic> files = {};
  List<Offset>? stroke;
  int version = 0;
  bool busy = false, loaded = false, dirty = false;
  Failure? error;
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
    final result = await _repo.whiteboard(widget.sessionId);
    if (!mounted) return;
    setState(() {
      busy = false;
      switch (result) {
        case Success(value: final snapshot):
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
        case FailureResult(error: final failure):
          error = failure;
      }
    });
  }

  Future<void> save() async {
    final conflict = AppLocalizations.of(context)!.teacherBoardConflict;
    setState(() => busy = true);
    // Repository kiểm version trước khi lưu (BE nhận cả snapshot)
    final saved = await _repo.saveWhiteboard(
      widget.sessionId,
      elements: elements,
      appState: appState,
      files: files,
      version: version,
      conflictMessage: conflict,
    );
    var failure = saved.errorOrNull;
    if (failure == null) {
      files = saved.valueOrNull!;
      version++;
      dirty = false;
      final sent = await _repo.broadcastWhiteboard(widget.sessionId, {
        'elements': elements,
        'appState': appState,
        'files': files,
        'version': version,
      });
      failure = sent.errorOrNull;
    }
    if (!mounted) return;
    setState(() {
      error = failure;
      busy = false;
    });
  }

  Future<void> lock(bool locked) async {
    setState(() => busy = true);
    final result = await _repo.lockWhiteboard(widget.sessionId, locked: locked);
    if (!mounted) return;
    if (result.isSuccess) {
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
    setState(() {
      if (result.errorOrNull case final failure?) error = failure;
      busy = false;
    });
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
            child: Text(teacherFailureMessage(error!, l10n: l10n)),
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
