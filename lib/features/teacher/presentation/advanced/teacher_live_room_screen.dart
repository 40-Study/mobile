import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_tools.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherLiveRoomScreen extends StatefulWidget {
  const TeacherLiveRoomScreen({
    super.key,
    required this.sessionId,
    required this.joinData,
    this.api,
  });
  final String sessionId;
  final Map<String, dynamic> joinData;
  final TeacherApi? api;
  @override
  State<TeacherLiveRoomScreen> createState() => _TeacherLiveRoomScreenState();
}

class _TeacherLiveRoomScreenState extends State<TeacherLiveRoomScreen> {
  late final api = widget.api ?? TeacherApi();
  lk.Room? room;
  lk.EventsListener<lk.RoomEvent>? listener;
  Object? error;
  bool connecting = false, connected = false, working = false;
  // Tách revision để tin chat không làm tải lại bảng và ngược lại
  int chatRevision = 0, whiteboardRevision = 0;
  bool get moderator =>
      const ['teacher', 'host', 'instructor'].contains(widget.joinData['role']);
  bool get reconnecting =>
      room?.connectionState == lk.ConnectionState.reconnecting;
  @override
  void dispose() {
    final activeRoom = room;
    activeRoom?.removeListener(changed);
    final roomListener = listener;
    unawaited(() async {
      try {
        await roomListener?.dispose();
        try {
          await activeRoom?.disconnect();
        } finally {
          await activeRoom?.dispose();
        }
      } catch (_) {
        // Disposal cannot report a recoverable media action to a closed screen.
      }
    }());
    unawaited(
      api
          .post('/livestream/${widget.sessionId}/leave')
          .catchError((Object _) => null),
    );
    super.dispose();
  }

  void changed() {
    if (mounted) {
      setState(
        () => connected = room?.connectionState == lk.ConnectionState.connected,
      );
    }
  }

  Future<void> connect() async {
    setState(() {
      connecting = true;
      error = null;
    });
    try {
      final room = this.room ??= lk.Room();
      room.removeListener(changed);
      room.addListener(changed);
      await listener?.dispose();
      if (!mounted) return;
      listener = room.createListener()
        ..on<lk.DataReceivedEvent>((event) {
          final kind = liveDataKind(event.topic, event.data);
          if (kind == null || !mounted) return;
          setState(() {
            if (kind == TeacherLiveDataKind.chat) {
              chatRevision++;
            } else {
              whiteboardRevision++;
            }
          });
        });
      await room.connect(
        '${widget.joinData['server_url']}',
        '${widget.joinData['token']}',
      );
      if (mounted) setState(() => connected = true);
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => connecting = false);
    }
  }

  Future<void> media(Future<void> Function() callback) async {
    setState(() => working = true);
    try {
      await callback();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.teacherLiveDeviceFailed(
                teacherErrorMessage(e, l10n: AppLocalizations.of(context)),
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final participants = <lk.Participant>[
      if (room?.localParticipant != null) room!.localParticipant!,
      ...?room?.remoteParticipants.values,
    ];
    final videos = participants
        .expand((p) => p.videoTrackPublications.map((pub) => (p, pub.track)))
        .where((entry) => entry.$2 is lk.VideoTrack)
        .toList();
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherLiveRoomTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.teacherLiveTabVideo),
              Tab(text: l10n.teacherLiveTabChat),
              Tab(text: l10n.teacherLiveTabWhiteboard),
            ],
          ),
        ),
        body: Column(
          children: [
            if (!connected)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      reconnecting
                          ? l10n.teacherLiveReconnectingKeepOpen
                          : connecting
                          ? l10n.teacherLiveConnecting
                          : l10n.teacherLiveMediaOffNote,
                    ),
                    if (error != null)
                      Text(teacherErrorMessage(error!, l10n: l10n)),
                    FilledButton(
                      onPressed: connecting || reconnecting ? null : connect,
                      child: Text(
                        reconnecting
                            ? l10n.teacherLiveReconnecting
                            : l10n.teacherLiveConnect,
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: videos.isEmpty
                            ? Center(child: Text(l10n.teacherLiveNoVideo))
                            : GridView.builder(
                                padding: const EdgeInsets.all(12),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: videos.length > 1 ? 2 : 1,
                                      childAspectRatio: 3 / 4,
                                    ),
                                itemCount: videos.length,
                                itemBuilder: (context, index) {
                                  final entry = videos[index];
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      lk.VideoTrackRenderer(
                                        entry.$2! as lk.VideoTrack,
                                      ),
                                      Align(
                                        alignment: Alignment.bottomLeft,
                                        child: ColoredBox(
                                          color: Colors.black54,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text(
                                              entry.$1.name,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ),
                      if (connected)
                        SafeArea(
                          top: false,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            children: [
                              IconButton.filledTonal(
                                tooltip:
                                    room?.localParticipant
                                            ?.isMicrophoneEnabled() ==
                                        true
                                    ? l10n.teacherLiveMicOff
                                    : l10n.teacherLiveMicOn,
                                onPressed: working
                                    ? null
                                    : () => media(() async {
                                        await room?.localParticipant
                                            ?.setMicrophoneEnabled(
                                              !(room?.localParticipant
                                                      ?.isMicrophoneEnabled() ??
                                                  false),
                                            );
                                      }),
                                icon: Icon(
                                  room?.localParticipant
                                              ?.isMicrophoneEnabled() ==
                                          true
                                      ? Icons.mic
                                      : Icons.mic_off,
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip:
                                    room?.localParticipant?.isCameraEnabled() ==
                                        true
                                    ? l10n.teacherLiveCameraOff
                                    : l10n.teacherLiveCameraOn,
                                onPressed: working
                                    ? null
                                    : () => media(() async {
                                        await room?.localParticipant
                                            ?.setCameraEnabled(
                                              !(room?.localParticipant
                                                      ?.isCameraEnabled() ??
                                                  false),
                                            );
                                      }),
                                icon: Icon(
                                  room?.localParticipant?.isCameraEnabled() ==
                                          true
                                      ? Icons.videocam
                                      : Icons.videocam_off,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.teacherLiveMembers,
                                onPressed: () => teacherPush<void>(
                                  context,
                                  TeacherLiveParticipantsScreen(
                                    api: api,
                                    sessionId: widget.sessionId,
                                    canManage: moderator,
                                  ),
                                ),
                                icon: const Icon(Icons.people_outline),
                              ),
                              IconButton.filled(
                                tooltip: l10n.teacherLiveLeave,
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.call_end),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  TeacherLiveChat(
                    api: api,
                    sessionId: widget.sessionId,
                    revision: chatRevision,
                    canManage: moderator,
                  ),
                  TeacherLiveWhiteboard(
                    api: api,
                    sessionId: widget.sessionId,
                    revision: whiteboardRevision,
                    canManage: moderator,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum TeacherLiveDataKind { chat, whiteboard }

/// Phân loại gói data LiveKit: chat (`lk-chat-message` hoặc `chat_message`
/// của web trên topic `whiteboard`) / cập nhật bảng; con trỏ + gói lạ → null.
TeacherLiveDataKind? liveDataKind(String? topic, List<int> data) {
  if (topic == 'lk-chat-message') return TeacherLiveDataKind.chat;
  if (topic != 'whiteboard') return null;
  Object? event;
  try {
    event = jsonDecode(utf8.decode(data));
  } on FormatException {
    return null;
  }
  if (event is! Map) return null;
  return switch (event['type']) {
    'chat_message' => TeacherLiveDataKind.chat,
    'whiteboard_event' || 'whiteboard' => TeacherLiveDataKind.whiteboard,
    _ => null,
  };
}

class TeacherLiveParticipantsScreen extends StatefulWidget {
  const TeacherLiveParticipantsScreen({
    super.key,
    required this.sessionId,
    required this.canManage,
    this.api,
  });
  final String sessionId;
  final bool canManage;
  final TeacherApi? api;
  @override
  State<TeacherLiveParticipantsScreen> createState() =>
      _TeacherLiveParticipantsScreenState();
}

class _TeacherLiveParticipantsScreenState
    extends State<TeacherLiveParticipantsScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0;
  bool busy = false;
  Future<void> act(Map<String, dynamic> person, String action) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) {
        final l10n = AppLocalizations.of(c)!;
        return AlertDialog(
          title: Text(
            action == 'kick'
                ? l10n.teacherLiveKickConfirm
                : l10n.teacherLiveMuteConfirm,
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
    setState(() => busy = true);
    try {
      await api.post(
        '/livestream/${widget.sessionId}/$action',
        data: {
          'user_id': person['user_id'] ?? person['identity'],
          'action': action,
        },
      );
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherLiveParticipantsTitle),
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
        load: () => api.get('/livestream/${widget.sessionId}/participants'),
        builder: (context, raw) {
          final items = teacherList(raw, keys: const ['participants']);
          return ListView(
            children: items
                .map(
                  (e) => ListTile(
                    title: Text('${e['name'] ?? e['user_name'] ?? ''}'),
                    subtitle: Text('${e['role'] ?? ''}'),
                    trailing: widget.canManage
                        ? PopupMenuButton<String>(
                            enabled: !busy,
                            onSelected: (v) => act(e, v),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'mute',
                                child: Text(l10n.teacherLiveMicOff),
                              ),
                              PopupMenuItem(
                                value: 'kick',
                                child: Text(l10n.teacherLiveKick),
                              ),
                            ],
                          )
                        : null,
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}
