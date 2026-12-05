import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/core/orientation/orientation_scope.dart';
import 'package:study/features/live_ai/bloc/live_ai_ask_cubit.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/live_ai/presentation/live_ai_ask_panel.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/features/student/presentation/live/widgets/live_assignments_panel.dart';
import 'package:study/features/student/presentation/live/widgets/live_chat_panel.dart';
import 'package:study/features/student/presentation/live/widgets/live_participants_panel.dart';
import 'package:study/features/student/presentation/live/widgets/live_recordings_section.dart';
import 'package:study/features/student/presentation/live/widgets/live_whiteboard_panel.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Phòng học trực tiếp của học sinh: xem/nghe + chat, bảng trắng, người tham gia.
/// Cần các cubit của `StudentLiveRoomScope` phía trên (`openStudentLiveRoom`).
/// Xoay màn chỉ đổi layout; kết nối nằm trong cubit nên không bị dựng lại.
class StudentLiveRoomScreen extends StatefulWidget {
  const StudentLiveRoomScreen({super.key, this.liveAiRepository});

  /// Repository tab Hỏi AI; null → bản dùng Dio của app.
  final LiveAiRepository? liveAiRepository;

  @override
  State<StudentLiveRoomScreen> createState() => _StudentLiveRoomScreenState();
}

class _StudentLiveRoomScreenState extends State<StudentLiveRoomScreen> {
  // Nháp chat giữ ở màn để không mất khi xoay đổi layout
  final _draft = TextEditingController();

  // Bảng trắng đang mở toàn màn hình
  bool _board = false;

  void _setBoard(OrientationScopeController? orientation, bool open) {
    setState(() => _board = open);
    open ? orientation?.enterFullscreen() : orientation?.exitFullscreen();
  }

  // Back khi toàn màn hình → thoát toàn màn trước, chưa rời phòng
  void _exitFullscreen(OrientationScopeController? orientation) {
    if (_board) setState(() => _board = false);
    orientation?.exitFullscreen();
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _onKicked(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        icon: Icon(
          Icons.block_rounded,
          color: Theme.of(dialog).colorScheme.error,
        ),
        title: Text(l10n.studentLiveKickedTitle),
        content: Text(l10n.studentLiveErrorKicked),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l10n.studentLiveKickedConfirm),
          ),
        ],
      ),
    );
    if (mounted) await navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Hội thoại Hỏi AI sống theo phòng (giữ khi đổi tab/xoay); tạo khi mở tab
    return BlocProvider(
      create: (context) => LiveAiAskCubit(
        widget.liveAiRepository ?? liveAiRepository(),
        sessionId: context.read<StudentLiveRoomCubit>().sessionId ?? '',
      ),
      child: _buildListeners(context, l10n),
    );
  }

  Widget _buildListeners(BuildContext context, AppLocalizations l10n) {
    return BlocListener<StudentLiveRoomCubit, StudentLiveRoomState>(
      listenWhen: (prev, next) =>
          prev.publishNoticeId != next.publishNoticeId &&
          next.publishNotice != null,
      listener: (context, state) {
        final text = switch (state.publishNotice!) {
          StudentLivePublishNotice.granted => l10n.studentLivePublishGranted,
          StudentLivePublishNotice.revoked => l10n.studentLivePublishRevoked,
          StudentLivePublishNotice.osDenied => l10n.studentLivePublishOsDenied,
          StudentLivePublishNotice.failed => l10n.studentLivePublishFailed,
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      },
      // Rời trạng thái trong phòng (kết thúc/kick/mất mạng) → bỏ toàn màn hình
      child: BlocListener<StudentLiveRoomCubit, StudentLiveRoomState>(
        listenWhen: (prev, next) => prev.inRoom && !next.inRoom,
        listener: (context, _) =>
            _exitFullscreen(OrientationScope.read(context)),
        child: _buildRoom(context, l10n),
      ),
    );
  }

  Widget _buildRoom(BuildContext context, AppLocalizations l10n) {
    return BlocConsumer<StudentLiveRoomCubit, StudentLiveRoomState>(
      // Bị mời ra giữa buổi → thông báo rồi thoát phòng
      listenWhen: (prev, next) =>
          prev.inRoom &&
          next.status == StudentLiveRoomStatus.failure &&
          next.failure != null &&
          studentLiveErrorKindOf(next.failure!) == StudentLiveErrorKind.kicked,
      listener: (context, _) => _onKicked(context),
      builder: (context, state) {
        final orientation = OrientationScope.maybeOf(context);
        if (state.inRoom) {
          final fullscreen = orientation?.isFullscreen ?? false;
          final landscape =
              MediaQuery.orientationOf(context) == Orientation.landscape;
          final Widget room;
          if (_board) {
            room = _BoardFullscreen(
              onClose: () => _setBoard(orientation, false),
            );
          } else if (fullscreen || landscape) {
            room = _LandscapeRoom(
              state: state,
              draft: _draft,
              fullscreen: fullscreen,
              onToggleFullscreen: orientation == null
                  ? null
                  : () => fullscreen
                        ? orientation.exitFullscreen()
                        : orientation.enterFullscreen(),
            );
          } else {
            room = _PortraitRoom(
              state: state,
              draft: _draft,
              onFullscreen: orientation?.enterFullscreen,
              onBoardFullscreen: orientation == null
                  ? null
                  : () => _setBoard(orientation, true),
            );
          }
          return PopScope(
            canPop: !fullscreen && !_board,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _exitFullscreen(orientation);
            },
            child: room,
          );
        }
        // Màn tập trung: ✕ thay ←
        return Scaffold(
          appBar: AppBar(
            leading: const CloseButton(),
            title: Text(
              state.title ?? l10n.studentLiveRoomTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(child: _StatusView(state: state)),
        );
      },
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.state});

  final StudentLiveRoomState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tokens = context.tokens;
    final cubit = context.read<StudentLiveRoomCubit>();
    final failure = state.failure;
    void back() => Navigator.of(context).maybePop();
    final List<Widget> children;
    switch (state.status) {
      case StudentLiveRoomStatus.failure
          when failure != null &&
              studentLiveErrorKindOf(failure) == StudentLiveErrorKind.ended:
        children = [
          AppIconBadge(
            Icons.event_available_rounded,
            size: 72,
            color: tokens.onSuccessContainer,
            background: tokens.successContainer,
          ),
          AppSpacing.vGap16,
          Text(
            l10n.studentLiveEndedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          AppSpacing.vGap8,
          Text(
            l10n.studentLiveEndedBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          AppSpacing.vGap24,
          AppButton(label: l10n.studentLiveBackButton, onPressed: back),
          AppSpacing.vGap24,
          const LiveRecordingsSection(),
        ];
      case StudentLiveRoomStatus.failure when failure != null:
        children = [
          AppIconBadge(
            Icons.error_outline_rounded,
            size: 72,
            color: cs.onErrorContainer,
            background: cs.errorContainer,
          ),
          AppSpacing.vGap16,
          Text(
            studentLiveFailureText(l10n, failure),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          AppSpacing.vGap24,
          if (studentLiveFailureRetryable(failure)) ...[
            AppButton(label: l10n.tryAgainButton, onPressed: cubit.retry),
            AppSpacing.vGap8,
          ],
          AppButton(
            label: l10n.studentLiveBackButton,
            variant: AppButtonVariant.secondary,
            onPressed: back,
          ),
        ];
      case StudentLiveRoomStatus.disconnected:
        children = [
          AppIconBadge(
            Icons.wifi_off_rounded,
            size: 72,
            color: cs.onErrorContainer,
            background: cs.errorContainer,
          ),
          AppSpacing.vGap16,
          Text(
            l10n.studentLiveDisconnected,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          AppSpacing.vGap24,
          AppButton(
            label: l10n.studentLiveReconnectButton,
            icon: Icons.refresh_rounded,
            onPressed: cubit.retry,
          ),
          AppSpacing.vGap8,
          AppButton(
            label: l10n.studentLiveLeaveButton,
            variant: AppButtonVariant.secondary,
            onPressed: back,
          ),
        ];
      default:
        children = [
          const CircularProgressIndicator(),
          AppSpacing.vGap16,
          Text(
            state.status == StudentLiveRoomStatus.connecting
                ? l10n.studentLiveConnecting
                : l10n.studentLiveLoading,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ];
    }
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: ConstrainedBox(
          // Nút không kéo quá rộng trên tablet
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

/// Nút tắt/bật loa cục bộ.
class _SpeakerButton extends StatelessWidget {
  const _SpeakerButton({required this.muted, this.color, this.tonal = false});

  final bool muted;
  final Color? color;

  /// Nền nhạt cho hàng điều khiển dưới video
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onPressed = context.read<StudentLiveRoomCubit>().toggleSpeaker;
    final icon = Icon(
      muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
    );
    final tooltip = muted
        ? l10n.studentLiveSpeakerOn
        : l10n.studentLiveSpeakerOff;
    if (tonal) {
      return IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
      );
    }
    return IconButton(
      tooltip: tooltip,
      color: color,
      onPressed: onPressed,
      icon: icon,
    );
  }
}

/// Nút mic/camera: chỉ hiện khi giáo viên cấp đúng nguồn (hoặc track còn bật).
class _PublishButtons extends StatelessWidget {
  const _PublishButtons({required this.state, this.color, this.tonal = false});

  final StudentLiveRoomState state;
  final Color? color;

  /// Nền nhạt cho hàng điều khiển dưới video
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<StudentLiveRoomCubit>();
    final busy = state.publishBusy;
    Widget button({
      required String tooltip,
      required VoidCallback? onPressed,
      required IconData icon,
    }) => tonal
        ? Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: IconButton.filledTonal(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon),
            ),
          )
        : IconButton(
            tooltip: tooltip,
            color: color,
            onPressed: onPressed,
            icon: Icon(icon),
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.canPublishMicrophone || state.microphoneOn)
          button(
            tooltip: state.microphoneOn
                ? l10n.studentLiveMicTurnOff
                : l10n.studentLiveMicTurnOn,
            onPressed: busy ? null : cubit.toggleMicrophone,
            icon: state.microphoneOn
                ? Icons.mic_rounded
                : Icons.mic_off_rounded,
          ),
        if (state.canPublishCamera || state.cameraOn)
          button(
            tooltip: state.cameraOn
                ? l10n.studentLiveCameraTurnOff
                : l10n.studentLiveCameraTurnOn,
            onPressed: busy ? null : cubit.toggleCamera,
            icon: state.cameraOn
                ? Icons.videocam_rounded
                : Icons.videocam_off_rounded,
          ),
      ],
    );
  }
}

class _LeaveButton extends StatelessWidget {
  const _LeaveButton({this.labeled = false});

  /// true → nút đỏ có chữ "Rời lớp" (hàng điều khiển dọc);
  /// false → nút tròn chỉ icon (thanh nổi khi xem ngang).
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    // pop (không maybePop): rời phòng kể cả khi đang toàn màn hình
    void leave() => Navigator.of(context).pop();
    if (labeled) {
      return Tooltip(
        message: l10n.studentLiveLeaveButton,
        excludeFromSemantics: true,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            minimumSize: const Size(48, 48),
            padding: AppSpacing.paddingHorizontalLg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
          ),
          onPressed: leave,
          icon: const Icon(Icons.call_end_rounded),
          label: Text(
            l10n.studentLiveLeaveButton,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }
    return IconButton.filled(
      tooltip: l10n.studentLiveLeaveButton,
      style: IconButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: scheme.onError,
      ),
      onPressed: leave,
      icon: const Icon(Icons.call_end_rounded),
    );
  }
}

/// Hàng điều khiển dưới video (dọc): mic/camera khi được cấp, loa, Rời lớp.
class _ControlBar extends StatelessWidget {
  const _ControlBar({required this.state});

  final StudentLiveRoomState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            _PublishButtons(state: state, tonal: true),
            _SpeakerButton(muted: state.speakerMuted, tonal: true),
            const Spacer(),
            const Flexible(flex: 4, child: _LeaveButton(labeled: true)),
          ],
        ),
      ),
    );
  }
}

/// Chấm đỏ "đang trực tiếp" trên thanh trên.
class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: AppLocalizations.of(context)!.studentLiveNowTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Container(
          width: AppSpacing.md,
          height: AppSpacing.md,
          decoration: BoxDecoration(
            color: cs.error,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: cs.error.withValues(alpha: 0.35),
                spreadRadius: AppSpacing.xs,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReconnectingBanner extends StatelessWidget {
  const _ReconnectingBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Material(
      color: tokens.streakContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppIconSize.sm,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: tokens.streak,
              ),
            ),
            AppSpacing.hGap12,
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.studentLiveReconnecting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.streak,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortraitRoom extends StatelessWidget {
  const _PortraitRoom({
    required this.state,
    required this.draft,
    this.onFullscreen,
    this.onBoardFullscreen,
  });

  final StudentLiveRoomState state;
  final TextEditingController draft;
  final VoidCallback? onFullscreen;
  final VoidCallback? onBoardFullscreen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        // Màn tập trung: ✕ · tên buổi · chấm LIVE; điều khiển nằm dưới video
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(
            state.title ?? l10n.studentLiveRoomTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: const [_LiveDot()],
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, box) {
              // 16:9, không quá 40% chiều cao; màn thấp/chữ lớn thì thu video
              // để vẫn chừa chỗ cho hàng điều khiển, tab và khung trò chuyện
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final reserved =
                  (AppButton.height + AppSpacing.sm) * 2 +
                  AppSpacing.hero * (1.75 + textScale);
              final height = math.max(
                AppSpacing.hero * 1.25,
                math.min(
                  math.min(
                    box.maxWidth * 9 / 16,
                    MediaQuery.sizeOf(context).height * 0.4,
                  ),
                  box.maxHeight - reserved,
                ),
              );
              return Column(
                children: [
                  if (state.status == StudentLiveRoomStatus.reconnecting)
                    const _ReconnectingBanner(),
                  SizedBox(
                    height: height,
                    width: double.infinity,
                    child: _VideoStage(
                      state: state,
                      onFullscreen: onFullscreen,
                    ),
                  ),
                  _ControlBar(state: state),
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(text: l10n.studentLiveTabChat),
                      Tab(text: l10n.liveAiTab),
                      Tab(text: l10n.studentLiveTabWhiteboard),
                      Tab(text: l10n.studentLiveTabParticipants),
                      Tab(text: l10n.studentAssignmentsTitle),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      // Tắt vuốt để không giành cử chỉ kéo/phóng của bảng trắng
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StudentLiveChatPanel(controller: draft),
                        const LiveAiAskPanel(),
                        StudentLiveWhiteboardPanel(
                          onFullscreen: onBoardFullscreen,
                        ),
                        const StudentLiveParticipantsPanel(),
                        const StudentLiveAssignmentsPanel(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LandscapeRoom extends StatefulWidget {
  const _LandscapeRoom({
    required this.state,
    required this.draft,
    this.fullscreen = false,
    this.onToggleFullscreen,
  });

  final StudentLiveRoomState state;
  final TextEditingController draft;
  final bool fullscreen;
  final VoidCallback? onToggleFullscreen;

  @override
  State<_LandscapeRoom> createState() => _LandscapeRoomState();
}

class _LandscapeRoomState extends State<_LandscapeRoom> {
  static const hideDelay = Duration(seconds: 3);
  bool _controlsVisible = true;
  bool _chatOpen = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(hideDelay, () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  void _setChat(bool open) {
    setState(() => _chatOpen = open);
    _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    final onVideo = theme.colorScheme.onInverseSurface;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: theme.colorScheme.scrim,
      body: Row(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Chạm để hiện/ẩn điều khiển, chạm đúp/chụm để zoom
                _VideoStage(
                  state: state,
                  onTap: _toggleControls,
                  fullscreen: widget.fullscreen,
                ),
                if (state.status == StudentLiveRoomStatus.reconnecting)
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: _ReconnectingBanner(),
                  ),
                IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: AnimatedOpacity(
                    opacity: _controlsVisible ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.scrim.withValues(alpha: 0.5),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Row(
                            children: [
                              BackButton(color: onVideo),
                              // Màn hẹp (ngang + tai thỏ + chat): nút xuống dòng, ẩn tiêu đề
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, box) {
                                    final actions = Wrap(
                                      alignment: WrapAlignment.end,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        _PublishButtons(
                                          state: state,
                                          color: onVideo,
                                        ),
                                        _SpeakerButton(
                                          muted: state.speakerMuted,
                                          color: onVideo,
                                        ),
                                        if (!_chatOpen)
                                          IconButton(
                                            tooltip: l10n.studentLiveOpenChat,
                                            color: onVideo,
                                            onPressed: () => _setChat(true),
                                            icon: const Icon(
                                              Icons.chat_bubble_outline,
                                            ),
                                          ),
                                        if (widget.onToggleFullscreen != null)
                                          IconButton(
                                            tooltip: widget.fullscreen
                                                ? l10n.studentLiveExitFullscreen
                                                : l10n.studentLiveFullscreen,
                                            color: onVideo,
                                            onPressed: () {
                                              widget.onToggleFullscreen!();
                                              _scheduleHide();
                                            },
                                            icon: Icon(
                                              widget.fullscreen
                                                  ? Icons.fullscreen_exit
                                                  : Icons.fullscreen,
                                            ),
                                          ),
                                        const _LeaveButton(),
                                        const SizedBox(width: 8),
                                      ],
                                    );
                                    if (box.maxWidth < 420) return actions;
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            state.title ??
                                                l10n.studentLiveRoomTitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(color: onVideo),
                                          ),
                                        ),
                                        Flexible(child: actions),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_chatOpen)
            SizedBox(
              width: math.min(360, width * 0.42),
              child: Material(
                color: theme.colorScheme.surface,
                child: SafeArea(
                  left: false,
                  // Khung bên: Chat | Hỏi AI
                  child: DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TabBar(
                                isScrollable: true,
                                tabAlignment: TabAlignment.start,
                                tabs: [
                                  Tab(text: l10n.studentLiveTabChat),
                                  Tab(text: l10n.liveAiTab),
                                  Tab(text: l10n.studentAssignmentsTitle),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.studentLiveCloseChat,
                              onPressed: () => _setChat(false),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              StudentLiveChatPanel(controller: widget.draft),
                              const LiveAiAskPanel(),
                              const StudentLiveAssignmentsPanel(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Video chính (ưu tiên chia sẻ màn hình) + dải video phụ; chụm 2 ngón
/// hoặc chạm đúp để zoom video chính.
class _VideoStage extends StatefulWidget {
  const _VideoStage({
    required this.state,
    this.onTap,
    this.onFullscreen,
    this.fullscreen = false,
  });

  final StudentLiveRoomState state;
  final VoidCallback? onTap;
  final VoidCallback? onFullscreen;
  final bool fullscreen;

  @override
  State<_VideoStage> createState() => _VideoStageState();
}

class _VideoStageState extends State<_VideoStage> {
  static const _doubleTapScale = 2.0;
  final _zoom = TransformationController();
  Offset? _doubleTapAt;

  String? get _mainId =>
      widget.state.videos.isEmpty ? null : widget.state.videos.first.id;

  @override
  void didUpdateWidget(covariant _VideoStage old) {
    super.didUpdateWidget(old);
    final oldId = old.state.videos.isEmpty ? null : old.state.videos.first.id;
    // Đổi track / chia sẻ màn hình / vào-ra toàn màn → bỏ zoom cũ
    if (oldId != _mainId || old.fullscreen != widget.fullscreen) {
      _zoom.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (_zoom.value.getMaxScaleOnAxis() > 1.01) {
      _zoom.value = Matrix4.identity();
      return;
    }
    final at = _doubleTapAt ?? Offset.zero;
    // Phóng 2x quanh điểm chạm
    _zoom.value = Matrix4.identity()
      ..translateByDouble(
        -at.dx * (_doubleTapScale - 1),
        -at.dy * (_doubleTapScale - 1),
        0,
        1,
      )
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    final main = state.videos.isEmpty ? null : state.videos.first;
    final others = state.videos.length > 1
        ? state.videos.sublist(1)
        : const <StudentLiveVideo>[];
    return ColoredBox(
      color: theme.colorScheme.scrim,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
            onDoubleTap: main == null ? null : _onDoubleTap,
            child: main == null
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.studentLiveWaitingTeacher,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                        ),
                      ),
                    ),
                  )
                : ClipRect(
                    child: InteractiveViewer(
                      transformationController: _zoom,
                      minScale: 1,
                      maxScale: 4,
                      child: _VideoTile(video: main),
                    ),
                  ),
          ),
          if (others.isNotEmpty)
            Align(
              alignment: Alignment.bottomLeft,
              child: SizedBox(
                height: 72,
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(8),
                  scrollDirection: Axis.horizontal,
                  itemCount: others.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _VideoTile(video: others[i]),
                    ),
                  ),
                ),
              ),
            ),
          if (state.localVideo != null)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: SizedBox(
                  width: 96,
                  height: 72,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _VideoTile(
                      video: state.localVideo!,
                      label: l10n.studentLiveSelfPreview,
                      mirror: true,
                    ),
                  ),
                ),
              ),
            ),
          if (widget.onFullscreen != null)
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: IconButton(
                  tooltip: l10n.studentLiveFullscreen,
                  color: theme.colorScheme.onInverseSurface,
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.scrim.withValues(
                      alpha: 0.5,
                    ),
                  ),
                  onPressed: widget.onFullscreen,
                  icon: const Icon(Icons.fullscreen),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bảng trắng toàn màn hình (ép ngang qua [OrientationScope]).
class _BoardFullscreen extends StatelessWidget {
  const _BoardFullscreen({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n.studentLiveTabWhiteboard,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.studentLiveCloseWhiteboard,
                  onPressed: onClose,
                  icon: const Icon(Icons.fullscreen_exit),
                ),
              ],
            ),
            const Expanded(child: StudentLiveWhiteboardPanel()),
          ],
        ),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video, this.label, this.mirror = false});

  final StudentLiveVideo video;
  final String? label;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final track = video.track;
    final label =
        this.label ??
        (video.isScreenShare
            ? l10n.studentLiveScreenShareLabel(video.participantName)
            : video.participantName);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (track is lk.VideoTrack)
          lk.VideoTrackRenderer(
            track,
            key: ValueKey(video.id),
            fit: lk.VideoViewFit.contain,
            mirrorMode: mirror
                ? lk.VideoViewMirrorMode.mirror
                : lk.VideoViewMirrorMode.off,
          )
        else
          ColoredBox(color: theme.colorScheme.scrim),
        if (label.isNotEmpty)
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.scrim.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onInverseSurface,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
