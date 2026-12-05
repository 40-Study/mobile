import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/core/realtime/live_session_events.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/live_ai/presentation/live_ai_host_panel.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_tools.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Phòng live: video GV cố định trên, số liệu chữ, tab Trò chuyện/Bảng trắng,
/// đáy mic · camera · ghi hình … Kết thúc (qua sheet xác nhận).
/// Pop `true` khi GV đã kết thúc buổi.
class TeacherLiveRoomScreen extends StatefulWidget {
  const TeacherLiveRoomScreen({
    super.key,
    required this.sessionId,
    required this.joinData,
    this.api,
    this.liveAi,
    this.realtime,
    this.roomFactory,
  });
  final String sessionId;
  final Map<String, dynamic> joinData;
  final TeacherApi? api;
  final RealtimeClient? realtime;
  final lk.Room Function()? roomFactory;

  /// Repository tab AI; null → dùng Dio của [api].
  final LiveAiRepository? liveAi;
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
  // Thông tin buổi (tiêu đề, giờ bắt đầu) để hiện thanh trên + thời lượng
  Map<String, dynamic> session = const <String, dynamic>{};
  bool recording = false, recordingBusy = false, ending = false;
  DateTime? recordingSince;
  // Tick mỗi giây chỉ khi đã kết nối để cập nhật thời lượng
  Timer? ticker;
  bool _terminal = false, _exitStarted = false;
  Future<void>? _cleanupFuture;
  Future<void>? _pendingConnect;

  ModalRoute<dynamic>? _ownRoute;
  StreamSubscription<RealtimeEvent>? _endedSubscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ownRoute ??= ModalRoute.of(context);
  }

  /// Server packets must identify this session and cannot originate from peers.
  void handleLiveData(String? topic, List<int> data, String? senderIdentity) {
    if (_terminal || data.length > 16 * 1024) return;
    String payload;
    try {
      payload = utf8.decode(data);
    } on FormatException {
      return;
    }
    final endedId = liveEndedSessionId(
      topic: topic,
      payload: payload,
      senderIdentity: senderIdentity,
    );
    if (endedId == widget.sessionId.trim().toLowerCase()) {
      _remoteEnded();
      return;
    }
    final kind = liveDataKind(topic, data);
    if (kind == null || !mounted) return;
    setState(() {
      if (kind == TeacherLiveDataKind.chat) {
        chatRevision++;
      } else {
        whiteboardRevision++;
      }
    });
  }

  void handleRoomDisconnected(lk.DisconnectReason? reason) {
    if (reason == lk.DisconnectReason.roomDeleted) _remoteEnded();
  }

  void _remoteEnded() {
    if (!mounted || _terminal) return;
    setState(() {
      _terminal = true;
      connected = false;
    });
    unawaited(_cleanupRoom());
    // Own End still needs its HTTP response: it may contain a closure warning.
    if (!ending) _exitEnded();
  }

  Future<void> _cleanupRoom() => _cleanupFuture ??= _disposeRoom();

  Future<void> _disposeRoom() async {
    ticker?.cancel();
    final activeRoom = room;
    final pendingConnect = _pendingConnect;
    final activeListener = listener;
    final endedSubscription = _endedSubscription;
    room = null;
    listener = null;
    _endedSubscription = null;
    activeRoom?.removeListener(changed);
    // Cancel callbacks independently; asynchronous SDK listener disposal must
    // never delay transport shutdown.
    unawaited(activeListener?.dispose().catchError((Object _) => false));
    unawaited(endedSubscription?.cancel());
    try {
      // Start shutdown before the first await, including when connect is pending.
      await activeRoom?.disconnect();
    } catch (_) {
      // Still dispose local media when transport cleanup fails.
    } finally {
      // SDK connect may resume after disconnect (native audio setup is async).
      // Wait in background, then close any transport opened by that late call.
      if (pendingConnect != null) {
        try {
          await pendingConnect;
        } catch (_) {
          // Failed connections still need final disposal.
        }
        try {
          await activeRoom?.disconnect();
        } catch (_) {
          // Final disposal remains necessary even if disconnect fails.
        }
      }
      try {
        await activeRoom?.dispose();
      } catch (_) {
        // Cleanup must remain safe after a transport failure.
      }
    }
  }

  void _exitEnded() {
    if (!mounted || _exitStarted) return;
    final route = _ownRoute;
    if (route == null || !route.isActive) return;
    _exitStarted = true;
    final navigator = Navigator.of(context);
    // Close tools/dialogs above this room, then return the room's own result.
    navigator.popUntil((candidate) => identical(candidate, route));
    navigator.pop(true);
  }

  Future<void> _finishEnd(dynamic response) async {
    if (!mounted) return;
    setState(() {
      _terminal = true;
      connected = false;
    });
    await _cleanupRoom();
    if (!mounted) return;
    final body = response is Map ? response : const <String, dynamic>{};
    final data = teacherPayload(response);
    if (body['warning'] == 'LIVEKIT_ROOM_NOT_CLOSED' ||
        data['room_close_failed'] == true) {
      final l10n = AppLocalizations.of(context)!;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Text(l10n.teacherLiveRoomCloseWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    }
    _exitEnded();
  }

  /// Room manager (điều hành phòng): backend trả `can_manage` khi vào phòng,
  /// gồm cả đồng giảng viên, người dạy thay, admin. Response cũ chưa có field
  /// này thì suy từ `role`. Chỉ để hiển thị, server vẫn kiểm quyền.
  bool get moderator {
    final canManage = widget.joinData['can_manage'];
    if (canManage is bool) return canManage;
    return const [
      'teacher',
      'host',
      'instructor',
    ].contains(widget.joinData['role']);
  }

  /// Chủ phòng (backend chỉ cho host đưa học liệu cho AI): `is_host` khi vào
  /// phòng, dự phòng so `host_id` với người dùng hiện tại.
  bool isHost(String? myId) {
    if (widget.joinData['is_host'] == true) return true;
    final hostId = '${widget.joinData['host_id'] ?? session['host_id'] ?? ''}';
    return myId != null && hostId.isNotEmpty && hostId == myId;
  }

  late final LiveAiRepository liveAi =
      widget.liveAi ?? LiveAiRepositoryImpl(api.dio);

  bool get reconnecting =>
      room?.connectionState == lk.ConnectionState.reconnecting;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSession());
    final realtime =
        widget.realtime ??
        (diContainer.isRegistered<RealtimeClient>()
            ? diContainer<RealtimeClient>()
            : null);
    _endedSubscription = realtime?.on(LiveSessionEvents.socketEnded).listen((
      event,
    ) {
      if (liveEndedSessionIdFromRealtime(event) ==
          widget.sessionId.trim().toLowerCase()) {
        _remoteEnded();
      }
    });
    realtime?.connect();
  }

  Future<void> _loadSession() async {
    try {
      final detail = teacherMap(
        await api.get('/livestream/${widget.sessionId}'),
      );
      if (!mounted || _terminal) return;
      setState(() => session = detail);
      if (!moderator) return;
      final active = (await teacherLiveRecordings(
        api,
        widget.sessionId,
      )).active;
      if (mounted && !_terminal && active != null) {
        setState(() {
          recording = true;
          recordingSince = active.startedAt?.toLocal();
        });
      }
    } catch (_) {
      // Thiếu thông tin buổi không chặn phòng live; tiêu đề rơi về mặc định
    }
  }

  @override
  void dispose() {
    unawaited(_cleanupRoom());
    unawaited(
      api
          .post('/livestream/${widget.sessionId}/leave')
          .catchError((Object _) => null),
    );
    super.dispose();
  }

  void changed() {
    if (mounted && !_terminal) {
      setState(
        () => connected = room?.connectionState == lk.ConnectionState.connected,
      );
    }
  }

  Future<void> connect() async {
    if (_terminal) return;
    setState(() {
      connecting = true;
      error = null;
    });
    try {
      final room = this.room ??= widget.roomFactory?.call() ?? lk.Room();
      room.removeListener(changed);
      room.addListener(changed);
      await listener?.dispose();
      if (!mounted || _terminal) return;
      listener = room.createListener()
        ..on<lk.DataReceivedEvent>(
          (event) => handleLiveData(
            event.topic,
            event.data,
            event.participant?.identity,
          ),
        )
        ..on<lk.RoomDisconnectedEvent>(
          (event) => handleRoomDisconnected(event.reason),
        );
      final pendingConnect = _pendingConnect = room.connect(
        '${widget.joinData['server_url']}',
        '${widget.joinData['token']}',
      );
      try {
        await pendingConnect;
      } finally {
        if (identical(_pendingConnect, pendingConnect)) _pendingConnect = null;
      }
      if (!mounted || _terminal) return;
      setState(() => connected = true);
      ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && connected) setState(() {});
      });
    } catch (e) {
      if (mounted && !_terminal) setState(() => error = e);
    } finally {
      if (mounted && !_terminal) setState(() => connecting = false);
    }
  }

  Future<void> media(Future<void> Function() callback) async {
    if (_terminal) return;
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

  /// Bật/tắt ghi hình qua /recording/start|stop; chặn bấm 2 lần.
  Future<void> toggleRecording() async {
    if (recordingBusy || _terminal) return;
    final l10n = AppLocalizations.of(context)!;
    final start = !recording;
    setState(() => recordingBusy = true);
    try {
      await teacherLiveRecordingToggle(api, widget.sessionId, start: start);
      if (!mounted || _terminal) return;
      setState(() {
        recording = start;
        recordingSince = start ? DateTime.now() : null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            start ? l10n.teacherLiveRecStarted : l10n.teacherLiveRecStopped,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherLiveRecordingError(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => recordingBusy = false);
    }
  }

  /// Kết thúc buổi (GV) hoặc rời phòng; luôn qua sheet xác nhận.
  Future<void> end() async {
    if (ending || _terminal) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: moderator ? l10n.teacherLiveEndTitle : l10n.teacherLiveLeave,
      message: moderator ? l10n.teacherLiveEndMessage : null,
      confirmLabel: moderator
          ? l10n.teacherLiveEndShort
          : l10n.teacherLiveLeave,
      cancelLabel: l10n.goBack,
      danger: true,
    );
    if (!ok || !mounted) return;
    if (!moderator) {
      Navigator.pop(context);
      return;
    }
    setState(() => ending = true);
    try {
      final response = await api.post('/livestream/${widget.sessionId}/end');
      await _finishEnd(response);
    } catch (e) {
      if (teacherErrorCode(e) == 'ERR_LIVE_ALREADY_ENDED' || _terminal) {
        await _finishEnd(const <String, dynamic>{});
        return;
      }
      if (mounted) {
        setState(() => ending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(e, l10n: l10n))),
        );
      }
    }
  }

  void _openPeople() => teacherPush<void>(
    context,
    TeacherLiveParticipantsScreen(
      api: api,
      sessionId: widget.sessionId,
      canManage: moderator,
    ),
  );

  String? get _elapsed {
    final start = DateTime.tryParse('${session['started_at']}');
    if (start == null || !connected) return null;
    return teacherLiveDuration(DateTime.now().difference(start).inSeconds);
  }

  Widget _video(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final local = room?.localParticipant;
    final track = local?.videoTrackPublications
        .map((p) => p.track)
        .whereType<lk.VideoTrack>()
        .firstOrNull;
    return ColoredBox(
      color: cs.inverseSurface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (track != null)
            lk.VideoTrackRenderer(track)
          else
            Center(
              child: Text(
                connected
                    ? l10n.teacherLiveCameraOffNote
                    : l10n.teacherLiveYourCamera,
                style: tt.bodyMedium?.copyWith(color: cs.onInverseSurface),
              ),
            ),
          if (connected)
            Positioned(
              left: AppSpacing.md,
              top: AppSpacing.md,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.error,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    'LIVE',
                    style: tt.labelSmall?.copyWith(
                      color: cs.onError,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stats(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewers = room?.remoteParticipants.length ?? 0;
    final elapsed = _elapsed;
    final (label, tone) = reconnecting
        ? (l10n.teacherLiveReconnectingShort, TeacherTone.warning)
        : connected
        ? (l10n.teacherLiveOnAir, TeacherTone.success)
        : connecting
        ? (l10n.teacherLiveConnecting, TeacherTone.neutral)
        : (l10n.teacherLiveStatusScheduled, TeacherTone.neutral);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: TeacherInlineStats(
              items: [
                ('$viewers', l10n.teacherLiveWatching),
                if (elapsed != null) (elapsed, ''),
              ],
            ),
          ),
          TeacherStatus(label, tone: tone),
        ],
      ),
    );
  }

  Widget? _recordingLine(BuildContext context) {
    if (!recording) return null;
    final l10n = AppLocalizations.of(context)!;
    final since = recordingSince;
    return Padding(
      key: const Key('teacher_live_recording_line'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        0,
      ),
      child: TeacherStatus(
        since == null
            ? l10n.teacherLiveRecActiveNoTime
            : l10n.teacherLiveRecActive(
                teacherLiveDuration(DateTime.now().difference(since).inSeconds),
              ),
        tone: TeacherTone.danger,
      ),
    );
  }

  Widget _controls(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final local = room?.localParticipant;
    final mic = local?.isMicrophoneEnabled() == true;
    final cam = local?.isCameraEnabled() == true;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton.outlined(
              tooltip: mic ? l10n.teacherLiveMicOff : l10n.teacherLiveMicOn,
              onPressed: working || !connected
                  ? null
                  : () => media(() async => local?.setMicrophoneEnabled(!mic)),
              icon: Icon(mic ? Icons.mic : Icons.mic_off),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.outlined(
              tooltip: cam
                  ? l10n.teacherLiveCameraOff
                  : l10n.teacherLiveCameraOn,
              onPressed: working || !connected
                  ? null
                  : () => media(() async => local?.setCameraEnabled(!cam)),
              icon: Icon(cam ? Icons.videocam : Icons.videocam_off),
            ),
            if (moderator) ...[
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                toggled: recording,
                child: OutlinedButton.icon(
                  key: const Key('teacher_live_record'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: recording ? cs.error : null,
                    side: recording ? BorderSide(color: cs.error) : null,
                  ),
                  onPressed: recordingBusy ? null : toggleRecording,
                  icon: Icon(
                    recording
                        ? Icons.stop_circle_outlined
                        : Icons.fiber_manual_record,
                    color: cs.error,
                    size: 18,
                  ),
                  label: Text(
                    recording
                        ? l10n.teacherLiveRecOn
                        : l10n.teacherLiveRecShort,
                    semanticsLabel: recording
                        ? l10n.teacherLiveRecStop
                        : l10n.teacherLiveRecStart,
                  ),
                ),
              ),
            ],
            const Spacer(),
            OutlinedButton(
              key: const Key('teacher_live_end'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                foregroundColor: cs.error,
                side: BorderSide(color: cs.error),
              ),
              onPressed: ending ? null : end,
              child: Text(
                moderator ? l10n.teacherLiveEndShort : l10n.teacherLiveLeave,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _connectPanel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            reconnecting
                ? l10n.teacherLiveReconnectingKeepOpen
                : connecting
                ? l10n.teacherLiveConnecting
                : l10n.teacherLiveMediaOffNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (error != null)
            Text(
              teacherErrorMessage(error!, l10n: l10n),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: AppSpacing.sm),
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
    );
  }

  Widget _tabs(BuildContext context, String? myId) {
    final l10n = AppLocalizations.of(context)!;
    final host = isHost(myId);
    return Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: l10n.teacherLiveTabChat),
            Tab(text: l10n.teacherLiveTabWhiteboard),
            if (host) Tab(text: l10n.liveAiHostTab),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              TeacherLiveChat(
                api: api,
                sessionId: widget.sessionId,
                revision: chatRevision,
                canManage: moderator,
                myUserId: myId,
              ),
              TeacherLiveWhiteboard(
                api: api,
                sessionId: widget.sessionId,
                revision: whiteboardRevision,
                canManage: moderator,
              ),
              if (host)
                LiveAiHostPanel(
                  sessionId: widget.sessionId,
                  repository: liveAi,
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.read<AuthBloc?>()?.state;
    final myId = auth is AuthAuthenticated ? auth.user.id : null;
    final title = '${session['title'] ?? ''}';
    final top = <Widget>[
      if (!connected) _connectPanel(context),
      _stats(context),
      ?_recordingLine(context),
    ];
    final host = isHost(myId);
    return DefaultTabController(
      // host_id có thể đến sau (GET /livestream/:id); đổi length thì
      // DefaultTabController tự tạo controller mới
      length: host ? 3 : 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title.isEmpty ? l10n.teacherLiveRoomTitle : title),
          actions: [
            IconButton(
              tooltip: l10n.teacherLiveParticipantsTitle,
              onPressed: _openPeople,
              icon: const Icon(Icons.people_outline),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, box) {
            // Tablet/ngang: video + điều khiển bên trái, chat/bảng cột phải
            if (box.maxWidth >= 720) {
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(child: _video(context)),
                        ...top,
                        _controls(context),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(flex: 2, child: _tabs(context, myId)),
                ],
              );
            }
            return Column(
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: _video(context)),
                ...top,
                const SizedBox(height: AppSpacing.sm),
                Expanded(child: _tabs(context, myId)),
                const Divider(height: 1),
                _controls(context),
              ],
            );
          },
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

/// Nhãn vai trò trong phòng live (teacher/host/instructor/assistant/…).
String teacherLiveRole(AppLocalizations l10n, Object? role) => switch (role) {
  'teacher' || 'host' || 'instructor' => l10n.roleTeacher,
  'assistant' => l10n.teacherRoleAssistant,
  _ => l10n.roleStudent,
};

/// Người tham gia: giáo viên tắt cam/mic học sinh hoặc mời ra (có xác nhận).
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
  String query = '';

  Future<void> act(Map<String, dynamic> person, String action) async {
    final camera = action == 'mute_camera';
    final l10n = AppLocalizations.of(context)!;
    final yes = await teacherConfirmSheet(
      context,
      title: action == 'kick'
          ? l10n.teacherLiveKickConfirm
          : camera
          ? l10n.teacherLiveCameraOff
          : l10n.teacherLiveMuteConfirm,
      message: _name(person),
      confirmLabel: action == 'kick'
          ? l10n.teacherLiveKick
          : camera
          ? l10n.teacherLiveCameraOff
          : l10n.teacherLiveMicOff,
      cancelLabel: l10n.goBack,
      danger: action == 'kick',
    );
    if (!yes || !mounted) return;
    setState(() => busy = true);
    try {
      await api.post(
        '/livestream/${widget.sessionId}/${camera ? 'mute' : action}',
        data: {
          'user_id': person['user_id'] ?? person['identity'],
          'action': camera ? 'mute' : action,
          if (action != 'kick') 'source': camera ? 'camera' : 'microphone',
        },
      );
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(e, l10n: l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _name(Map<String, dynamic> e) =>
      '${e['name'] ?? e['user_name'] ?? ''}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherLiveParticipantsTitle)),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        refreshToken: revision,
        loading: const TeacherListPlaceholder(),
        // BE mặc định 50 người/trang → tải hết các trang
        load: () => teacherAllPages(
          api,
          '/livestream/${widget.sessionId}/participants',
          'participants',
        ),
        builder: (context, raw) {
          final all = raw.where((e) => e['is_active'] != false).toList();
          final q = query.trim().toLowerCase();
          final items = q.isEmpty
              ? all
              : all.where((e) => _name(e).toLowerCase().contains(q)).toList();
          return RefreshIndicator(
            onRefresh: () async => setState(() => revision++),
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: l10n.teacherLiveSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: TeacherInlineStats(
                    items: [('${all.length}', l10n.teacherLiveInRoom)],
                  ),
                ),
                TeacherSection(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  children: [
                    for (final e in items)
                      AppListRow(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        title: _name(e),
                        subtitle: teacherLiveRole(l10n, e['role']),
                        trailing: widget.canManage
                            ? PopupMenuButton<String>(
                                tooltip: l10n.teacherLiveMore,
                                enabled: !busy,
                                icon: const Icon(Icons.more_horiz_rounded),
                                onSelected: (v) => act(e, v),
                                itemBuilder: (_) => [
                                  if (e['role'] == 'student') ...[
                                    PopupMenuItem(
                                      value: 'mute',
                                      child: Text(l10n.teacherLiveMicOff),
                                    ),
                                    PopupMenuItem(
                                      value: 'mute_camera',
                                      child: Text(l10n.teacherLiveCameraOff),
                                    ),
                                  ],
                                  PopupMenuItem(
                                    value: 'kick',
                                    child: Text(l10n.teacherLiveKick),
                                  ),
                                ],
                              )
                            : null,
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
