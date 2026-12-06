import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/network/api_origin.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/student/data/learning_sessions/learning_idle_watcher.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_api.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';
import 'package:study/features/student/data/learning_sessions/video_event_detector.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:video_player/video_player.dart';

class LessonVideoPlayer extends StatefulWidget {
  const LessonVideoPlayer({
    super.key,
    this.videoUrl,
    this.onProgressThreshold,
    this.onPositionChanged,
    this.onLoadError,
    this.attachAuth = true,
    this.resumeFromSeconds,
    this.onExit,
    this.learningLessonId,
    this.learningTrackerFactory,
    bool? allowSampleVideo,
    // Backend mặc định chốt bài ở watched_pct >= 90
    this.progressThreshold = 0.9,
  }) : allowSampleVideo = allowSampleVideo ?? kPreviewDataEnabled;
  final String? videoUrl;

  /// Called when threshold reached. Params: playedRanges, durationSeconds
  final void Function(List<List<int>> playedRanges, int durationSeconds)?
  onProgressThreshold;
  final double progressThreshold;

  /// Vị trí phát (giây) để ghi chú gắn mốc; chỉ gọi khi giây thay đổi
  final ValueChanged<int>? onPositionChanged;

  /// Mở [videoUrl] lỗi (vd link presigned hết hạn) → parent lấy link mới
  final VoidCallback? onLoadError;

  /// false với URL presigned: thêm Bearer sẽ làm hỏng chữ ký S3
  final bool attachAuth;

  /// Video mẫu khi URL lỗi/thiếu chỉ cho preview build (nhãn DEMO)
  final bool allowSampleVideo;

  /// last_position_seconds từ backend → nút "Xem tiếp từ mm:ss" 5 giây
  final int? resumeFromSeconds;

  /// Rời player: (vị trí, thời lượng) giây để lưu last_position_seconds
  final void Function(int positionSeconds, int durationSeconds)? onExit;

  /// Có id → mở learning session (điểm tập trung) khi video bài sẵn sàng;
  /// null = không theo dõi
  final String? learningLessonId;

  /// Test thay tracker; mặc định gọi API bằng [Dio] của DI
  final LearningSessionTracker Function()? learningTrackerFactory;

  @override
  State<LessonVideoPlayer> createState() => _LessonVideoPlayerState();
}

class _LessonVideoPlayerState extends State<LessonVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _usedFallback = false;
  bool _thresholdTriggered = false;
  bool _endTriggered = false;

  // Track played ranges
  final List<List<int>> _playedRanges = [];
  int? _lastReportedSecond;
  int? _currentRangeStart;
  bool _wasPlaying = false;

  // Nút xem tiếp tự ẩn sau 5 giây
  Duration? _resumeAt;
  Timer? _resumeTimer;

  // Learning session: điểm tập trung khi xem video bài học
  LearningSessionTracker? _tracker;
  VideoEventDetector? _detector;
  LearningIdleWatcher? _idleWatcher;
  bool _appHidden = false;

  // Fallback video khi URL chính lỗi
  static const _fallbackVideoUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final tracker = _tracker;
    if (tracker == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_appHidden) return;
      _appHidden = true;
      tracker.record(LearningEventType.tabHidden, position: _positionSeconds());
      // App có thể bị kill khi ở nền → gửi luôn
      unawaited(tracker.flush());
    } else if (state == AppLifecycleState.resumed && _appHidden) {
      _appHidden = false;
      tracker.record(
        LearningEventType.tabVisible,
        position: _positionSeconds(),
      );
    }
  }

  double? _positionSeconds() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return null;
    return controller.value.position.inMilliseconds / 1000;
  }

  /// Chuẩn bị tracker khi video bài sẵn sàng; phiên tạo ở lần phát đầu.
  void _startTracking(VideoPlayerController controller) {
    final lessonId = widget.learningLessonId;
    if (lessonId == null || _tracker != null) return;
    // Video mẫu không phải video bài học
    if (_usedFallback || widget.videoUrl == null) return;
    final factory = widget.learningTrackerFactory;
    if (factory == null && !diContainer.isRegistered<Dio>()) return;
    final tracker =
        factory?.call() ??
        LearningSessionTracker(LearningSessionApi(diContainer<Dio>()));
    _tracker = tracker;
    _detector = VideoEventDetector(tracker)
      ..reset(
        position: controller.value.position,
        isPlaying: controller.value.isPlaying,
        rate: controller.value.playbackSpeed,
      );
    // Mọi lần chạm/cuộn trong app (kể cả ngoài khung video) là "còn ở đó";
    // route toàn cục nên không phải bọc thêm widget.
    _idleWatcher = LearningIdleWatcher(tracker, position: _positionSeconds);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onGlobalPointer);
  }

  void _onGlobalPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerScrollEvent) {
      _idleWatcher?.onActivity();
    }
  }

  void _stopIdleWatch() {
    if (_idleWatcher == null) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onGlobalPointer);
    _idleWatcher?.dispose();
    _idleWatcher = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_videoController == null && _hasSource) {
      _initializeVideo();
    }
  }

  bool get _hasSource => widget.videoUrl != null || widget.allowSampleVideo;

  Future<void> _initializeVideo({bool useFallback = false}) async {
    try {
      final lessonUrl = widget.videoUrl;
      final url = useFallback || lessonUrl == null
          ? _fallbackVideoUrl
          : lessonUrl;

      final apiBase = Uri.parse(diContainer<Dio>().options.baseUrl);
      // Backend trả URL HLS tương đối → resolve theo API base
      final uri = apiBase.resolve(url);
      final headers = widget.attachAuth && isSameOrigin(uri, apiBase)
          ? videoAuthHeaders(
              uri,
              apiBase: apiBase,
              token: await diContainer<AuthStorage>().getAccessToken(),
            )
          : const <String, String>{};

      final controller = VideoPlayerController.networkUrl(
        uri,
        httpHeaders: headers,
      );
      _videoController = controller;

      await controller.initialize();

      if (!mounted) return;

      final primary = Theme.of(context).colorScheme.primary;

      _chewieController = ChewieController(
        videoPlayerController: controller,
        autoPlay: false,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: primary,
          handleColor: primary,
          bufferedColor: Colors.white30,
          backgroundColor: Colors.white12,
        ),
        placeholder: Container(
          color: const Color(0xFF1a1a2e),
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorBuilder: (ctx, errorMessage) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              AppSpacing.vGap8,
              Text(
                AppLocalizations.of(ctx)!.videoLoadError,
                style: Theme.of(
                  ctx,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );

      // Listen progress để trigger callback khi đạt threshold
      controller.addListener(_onVideoProgress);
      _offerResume(controller.value.duration);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _usedFallback = useFallback || widget.videoUrl == null;
        });
        _startTracking(controller);
      }
    } catch (e) {
      // Fallback video mẫu chỉ khi preview bật
      if (!useFallback && widget.videoUrl != null && widget.allowSampleVideo) {
        await _initializeVideo(useFallback: true);
        return;
      }

      if (mounted) setState(() => _hasError = true);
      if (!useFallback && widget.videoUrl != null) widget.onLoadError?.call();
    }
  }

  void _onVideoProgress() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    final durationMs = controller.value.duration.inMilliseconds;
    final positionMs = controller.value.position.inMilliseconds;
    if (durationMs <= 0) return;

    final isPlaying = controller.value.isPlaying;
    final positionSec = controller.value.position.inSeconds;
    // Video mẫu không phải video bài học → không gắn mốc ghi chú
    final isLessonVideo = !_usedFallback && widget.videoUrl != null;
    if (isLessonVideo && positionSec != _lastReportedSecond) {
      _lastReportedSecond = positionSec;
      widget.onPositionChanged?.call(positionSec);
    }

    final tracker = _tracker;
    final lessonId = widget.learningLessonId;
    // Bắt đầu xem (phát lần đầu) mới tạo learning session
    if (isPlaying && tracker != null && lessonId != null) {
      if (!tracker.isStarted) unawaited(tracker.start(lessonId));
    }
    _detector?.onValue(
      position: controller.value.position,
      isPlaying: isPlaying,
      rate: controller.value.playbackSpeed,
    );
    _idleWatcher?.setPlaying(isPlaying);

    // Track play/pause để build played ranges
    if (isPlaying && !_wasPlaying) {
      _currentRangeStart = positionSec;
    } else if (!isPlaying && _wasPlaying && _currentRangeStart != null) {
      _playedRanges.add([_currentRangeStart!, positionSec]);
      _currentRangeStart = null;
    }
    _wasPlaying = isPlaying;

    // Clip fallback không tính tiến độ bài học
    if (!isLessonVideo) return;
    final progress = positionMs / durationMs;
    // Báo 2 mốc: threshold và cuối video
    final reachedThreshold =
        !_thresholdTriggered && progress >= widget.progressThreshold;
    // Mốc cuối: video thực sự phát hết (course có thể yêu cầu min_video_pct = 100)
    final reachedEnd = !_endTriggered && positionMs >= durationMs - 300;
    if (reachedThreshold || reachedEnd) {
      _thresholdTriggered = true;
      if (reachedEnd) _endTriggered = true;
      // Close current range, mở range mới nếu vẫn đang play
      // Ở mốc cuối, đóng range tại duration để không bị cắt xuống giây trước đó
      final endSec = reachedEnd
          ? controller.value.duration.inSeconds
          : positionSec;
      if (_currentRangeStart != null) {
        _playedRanges.add([_currentRangeStart!, endSec]);
        _currentRangeStart = isPlaying ? endSec : null;
      } else if (reachedEnd &&
          _playedRanges.isNotEmpty &&
          _playedRanges.last[1] >= positionSec) {
        // Vừa pause sát cuối (range đã đóng ở giây trước) → kéo tới duration
        _playedRanges.last[1] = endSec;
      }
      widget.onProgressThreshold?.call(
        List.from(_playedRanges),
        controller.value.duration.inSeconds,
      );
    }
  }

  void _offerResume(Duration duration) {
    final at = widget.resumeFromSeconds;
    if (at == null || _usedFallback || widget.videoUrl == null) return;
    // Bỏ qua vị trí sát đầu/cuối video
    if (at < 5 || at > duration.inSeconds - 5) return;
    _resumeAt = Duration(seconds: at);
    _resumeTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _resumeAt = null);
    });
  }

  Future<void> _resume() async {
    final at = _resumeAt;
    final controller = _videoController;
    if (at == null || controller == null) return;
    _resumeTimer?.cancel();
    setState(() => _resumeAt = null);
    await controller.seekTo(at);
    await controller.play();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final tracker = _tracker;
    if (tracker != null) {
      // Đang phát mà rời màn → ghi pause để server tính đúng thời gian xem
      final value = _videoController?.value;
      if (value != null && value.isInitialized && value.isPlaying) {
        tracker.record(
          LearningEventType.pause,
          position: value.position.inMilliseconds / 1000,
        );
      }
      unawaited(tracker.stop());
      _tracker = null;
      _detector = null;
    }
    _stopIdleWatch();
    _resumeTimer?.cancel();
    final controller = _videoController;
    // Lưu vị trí để lần sau xem tiếp (chỉ video bài học thật)
    if (controller != null &&
        controller.value.isInitialized &&
        !_usedFallback &&
        widget.videoUrl != null) {
      final position = controller.value.position.inSeconds;
      if (position > 0) {
        widget.onExit?.call(position, controller.value.duration.inSeconds);
      }
    }
    _videoController?.removeListener(_onVideoProgress);
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _hasError = false;
      _isInitialized = false;
      _usedFallback = false;
    });
    _videoController?.dispose();
    _chewieController?.dispose();
    // Controller mới bắt đầu lại từ 0: không tính là tua
    _detector?.forget();
    _videoController = null;
    _chewieController = null;
    _initializeVideo();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    // Bài không có video và không preview: không hiện video giả
    if (!_hasSource) return const SizedBox.shrink();
    if (_hasError) {
      return Container(
        color: const Color(0xFF1a1a2e),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.videocam_off_rounded,
                  color: Colors.white54,
                  size: 48,
                ),
                AppSpacing.vGap12,
                Text(
                  l10n.videoLoadError,
                  style: tt.bodyMedium?.copyWith(color: Colors.white70),
                ),
                AppSpacing.vGap16,
                OutlinedButton.icon(
                  key: const Key('lesson_video_retry'),
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.tryAgainButton),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white30),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isInitialized || _chewieController == null) {
      return Container(
        color: const Color(0xFF1a1a2e),
        child: const AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        children: [
          Chewie(controller: _chewieController!),
          if (_resumeAt != null)
            Positioned(
              left: AppSpacing.md,
              bottom: AppSpacing.xxl,
              child: _ResumeChip(
                label: AppLocalizations.of(
                  context,
                )!.lessonResumeFrom(formatVideoClock(_resumeAt!)),
                onTap: _resume,
              ),
            ),
          // Banner khi dùng fallback video
          if (_usedFallback)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: AppRadius.borderXs,
                ),
                child: Text(
                  l10n.studentNotesVideoDemoBadge,
                  style: tt.labelSmall?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// mm:ss (hoặc h:mm:ss) cho nhãn xem tiếp.
String formatVideoClock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final sec = d.inSeconds.remainder(60);
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}

class _ResumeChip extends StatelessWidget {
  const _ResumeChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.inverseSurface.withValues(alpha: 0.85),
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('lesson_video_resume'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.replay_rounded,
                  size: 18,
                  color: cs.onInverseSurface,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: cs.onInverseSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
