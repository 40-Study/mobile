import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_chat_state.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

/// Chat trong phòng live: lịch sử REST + realtime qua data channel LiveKit.
class StudentLiveChatCubit extends Cubit<StudentLiveChatState> {
  StudentLiveChatCubit(
    this._repository,
    this._connector, {
    DateTime Function()? clock,
    Duration refreshDelay = const Duration(milliseconds: 800),
    Duration refreshGap = const Duration(seconds: 3),
  }) : _clock = clock ?? DateTime.now,
       _refreshDelay = refreshDelay,
       _refreshGap = refreshGap,
       super(const StudentLiveChatState()) {
    // Nghe ngay từ khi tạo để không lỡ snapshot/gói đầu tiên
    _dataSub = _connector.dataPackets.listen(_onPacket);
    _roomSub = _connector.snapshots.listen(_onRoom);
  }

  final StudentLiveCollabRepository _repository;
  final StudentLiveConnector _connector;
  final DateTime Function() _clock;
  final Duration _refreshDelay;

  /// Khoảng tối thiểu giữa 2 lần refresh REST (throttle, tránh dồn GET cả lớp)
  final Duration _refreshGap;

  /// Backend cho tới 5000; giới hạn mobile ngắn hơn cho chat lớp học
  static const maxLength = 1000;

  /// Gửi lại đúng nội dung vừa gửi trong khoảng này → chặn
  static const repeatWindow = Duration(seconds: 3);

  /// Giới hạn bộ nhớ khi buổi học dài
  static const maxMessages = 500;

  StreamSubscription<StudentLiveDataPacket>? _dataSub;
  StreamSubscription<StudentLiveRoomSnapshot>? _roomSub;
  Timer? _refreshTimer;
  String? _sessionId;
  int _page = 1;
  int _loadToken = 0;
  int _tempSeq = 0;
  String? _myName;
  String? _lastSentText;
  DateTime? _lastSentAt;
  DateTime? _lastRefreshAt;
  bool _refreshPending = false;
  int _views = 0;

  // Tin đã bị xoá (sự kiện `message_deleted`)
  final _deleted = <String>{};

  // Đã mất kết nối sau khi tải lịch sử → cần đồng bộ lại khi connected
  bool _lostLink = false;

  Future<void> start(String sessionId) async {
    if (_sessionId != null) return;
    _sessionId = sessionId;
    await _loadFirstPage();
  }

  Future<void> retry() async {
    if (_sessionId == null || state.status == StudentLiveChatStatus.loading) {
      return;
    }
    await _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final token = ++_loadToken;
    emit(
      state.copyWith(status: StudentLiveChatStatus.loading, clearFailure: true),
    );
    final result = await _repository.getChatMessages(_sessionId!);
    if (isClosed || token != _loadToken) return;
    result.when(
      success: (page) {
        _page = 1;
        final merged = _merge(state.messages, page.items);
        emit(
          state.copyWith(
            status: StudentLiveChatStatus.success,
            messages: merged,
            hasMore: _canLoadMore(page, merged),
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(status: StudentLiveChatStatus.failure, failure: failure),
      ),
    );
  }

  /// Tải trang cũ hơn.
  Future<void> loadMore() async {
    if (_sessionId == null ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.status != StudentLiveChatStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    final next = _page + 1;
    final result = await _repository.getChatMessages(_sessionId!, page: next);
    if (isClosed) return;
    result.when(
      success: (page) {
        _page = next;
        final merged = _merge(state.messages, page.items);
        emit(
          state.copyWith(
            isLoadingMore: false,
            messages: merged,
            hasMore: _canLoadMore(page, merged),
          ),
        );
      },
      // Giữ list hiện có, chỉ tắt loading để người dùng bấm lại
      failure: (_) => emit(state.copyWith(isLoadingMore: false)),
    );
  }

  Future<void> send(String raw) async {
    final sessionId = _sessionId;
    final text = raw.trim();
    if (sessionId == null || text.isEmpty) return;
    // Prevent duplicate request khi bấm liên tục
    if (state.isSending) return;
    if (text.length > maxLength) {
      return _issue(StudentLiveChatSendIssue.tooLong);
    }
    final now = _clock();
    final lastAt = _lastSentAt;
    if (text == _lastSentText &&
        lastAt != null &&
        now.difference(lastAt) < repeatWindow) {
      return _issue(StudentLiveChatSendIssue.repeated);
    }
    final tempId = 'local-${++_tempSeq}';
    final pending = StudentLiveChatMessage(
      id: tempId,
      message: text,
      userId: state.myIdentity,
      userName: _myName,
      createdAt: now,
      isPending: true,
    );
    emit(
      state.copyWith(isSending: true, messages: [...state.messages, pending]),
    );
    final result = await _repository.sendChatMessage(sessionId, text);
    if (isClosed) return;
    result.when(
      success: (saved) {
        _lastSentText = text;
        _lastSentAt = _clock();
        final mine = saved.copyWith(userName: saved.userName ?? _myName);
        final rest = state.messages.where((m) => m.id != tempId).toList();
        emit(
          state.copyWith(
            isSending: false,
            myIdentity: saved.userId,
            messages: merge(rest, [mine]),
            sentCount: state.sentCount + 1,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSending: false,
            messages: state.messages.where((m) => m.id != tempId).toList(),
          ),
        );
        _issue(StudentLiveChatSendIssue.failed, failure);
      },
    );
  }

  void _issue(StudentLiveChatSendIssue issue, [Failure? failure]) {
    emit(
      state.copyWith(
        sendIssue: issue,
        sendFailure: failure,
        sendIssueId: state.sendIssueId + 1,
      ),
    );
  }

  /// Panel chat đang hiển thị (tab chat / panel ngang); refresh chỉ khi có người xem.
  void viewAttached() {
    _views++;
    if (_refreshPending) _requestRefresh();
  }

  void viewDetached() {
    if (_views > 0) _views--;
  }

  void _onRoom(StudentLiveRoomSnapshot snapshot) {
    if (isClosed) return;
    final localName = snapshot.localName;
    if (localName != null && localName.isNotEmpty) _myName = localName;
    final identity = snapshot.localIdentity;
    if (identity != null &&
        identity.isNotEmpty &&
        identity != state.myIdentity) {
      emit(state.copyWith(myIdentity: identity));
    }
    switch (snapshot.linkState) {
      case StudentLiveLinkState.reconnecting:
      case StudentLiveLinkState.disconnected:
        _lostLink = true;
      case StudentLiveLinkState.connecting:
        break;
      case StudentLiveLinkState.connected:
        // Nối lại (kể cả qua disconnected → connecting) → lấy bù tin bị lỡ
        if (_lostLink && _sessionId != null) {
          _lostLink = false;
          _requestRefresh();
        }
    }
  }

  void _onPacket(StudentLiveDataPacket packet) {
    if (isClosed || state.status != StudentLiveChatStatus.success) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(packet.payload);
    } on FormatException {
      return;
    }
    if (packet.topic == StudentLiveTopics.chat) {
      // Push thật của backend gửi qua server API (không có participant)
      if (packet.senderIdentity != null) return;
      final incoming = StudentLiveChatMessage.tryParseServerPush(decoded);
      if (incoming == null || _known(incoming.id)) return;
      // Tin của chính mình đang gửi: chờ response POST, không refresh
      if (state.messages.any(
        (m) => m.isPending && m.message == incoming.message,
      )) {
        return;
      }
      emit(state.copyWith(messages: _merge(state.messages, [incoming])));
      // Push cũ chỉ có id/nội dung → bù tên/ghim bằng REST; push mới đủ trường
      if (incoming.userName == null) _requestRefresh();
    } else if (packet.topic == StudentLiveTopics.chatEvent) {
      // Chỉ tin sự kiện do server phát (không có participant gửi)
      if (packet.senderIdentity != null) return;
      final event = StudentLiveChatEvent.tryParse(decoded);
      if (event == null) return;
      if (event.sessionId != null &&
          _sessionId != null &&
          event.sessionId != _sessionId) {
        return;
      }
      _applyEvent(event);
    } else if (packet.topic == StudentLiveTopics.whiteboard) {
      // Web tự phát `chat_message` → chỉ là TÍN HIỆU (client tự khai), không
      // lấy nội dung/tên/ghim từ gói; tin thật lấy qua REST
      if (decoded is! Map || decoded['type'] != 'chat_message') return;
      if (packet.senderIdentity == null) return;
      final raw = decoded['message'];
      final id = raw is Map ? raw['id'] : null;
      if (id is String && _known(id)) return;
      _requestRefresh();
    }
  }

  void _applyEvent(StudentLiveChatEvent event) {
    final id = event.messageId;
    if (event.type == StudentLiveChatEventType.deleted) {
      _deleted.add(id);
      if (!_known(id)) return;
      emit(
        state.copyWith(
          messages: state.messages.where((m) => m.id != id).toList(),
        ),
      );
      return;
    }
    final pinned = event.type == StudentLiveChatEventType.pinned;
    if (!_known(id)) {
      // Tin ghim nằm ngoài trang đã tải → lấy lại trang mới nhất
      if (pinned) _requestRefresh();
      return;
    }
    emit(
      state.copyWith(
        messages: [
          for (final m in state.messages)
            m.id == id ? m.copyWith(isPinned: pinned) : m,
        ],
      ),
    );
  }

  /// [merge] nhưng bỏ tin đã nhận sự kiện xoá (REST/push về muộn không hồi sinh).
  List<StudentLiveChatMessage> _merge(
    List<StudentLiveChatMessage> existing,
    Iterable<StudentLiveChatMessage> incoming,
  ) => merge(
    existing,
    _deleted.isEmpty
        ? incoming
        : incoming.where((m) => !_deleted.contains(m.id)),
  );

  // Đủ giới hạn bộ nhớ thì ẩn "tin cũ hơn" (tải thêm sẽ bị cắt ngay)
  static bool _canLoadMore(
    StudentLiveChatPage page,
    List<StudentLiveChatMessage> merged,
  ) => page.hasMore && merged.length < maxMessages;

  bool _known(String id) => state.messages.any((m) => m.id == id);

  // Throttle: tối đa 1 lần / _refreshGap; tab chat đóng thì hoãn tới khi mở
  void _requestRefresh() {
    if (isClosed || _sessionId == null) return;
    if (_views == 0) {
      _refreshPending = true;
      return;
    }
    _refreshPending = false;
    if (_refreshTimer != null) return;
    var delay = _refreshDelay;
    final last = _lastRefreshAt;
    if (last != null) {
      final wait = _refreshGap - _clock().difference(last);
      if (wait > delay) delay = wait;
    }
    _refreshTimer = Timer(delay, () {
      _refreshTimer = null;
      unawaited(_refreshLatest());
    });
  }

  Future<void> _refreshLatest() async {
    final sessionId = _sessionId;
    if (isClosed || sessionId == null) return;
    _lastRefreshAt = _clock();
    final token = _loadToken;
    final result = await _repository.getChatMessages(sessionId);
    if (isClosed || token != _loadToken) return;
    final page = result.valueOrNull;
    if (page == null) return;
    emit(state.copyWith(messages: _merge(state.messages, page.items)));
  }

  /// Gộp theo id (chống trùng), bản mới có thêm thông tin thay bản cũ;
  /// sắp xếp theo thời gian, tin đang gửi luôn cuối.
  static List<StudentLiveChatMessage> merge(
    List<StudentLiveChatMessage> existing,
    Iterable<StudentLiveChatMessage> incoming,
  ) {
    final byId = <String, StudentLiveChatMessage>{
      for (final m in existing) m.id: m,
    };
    for (final m in incoming) {
      final old = byId[m.id];
      // REST/POST là nguồn thật → ghi đè; chỉ bù field bản mới thiếu
      byId[m.id] = old == null
          ? m
          : StudentLiveChatMessage(
              id: m.id,
              message: m.message,
              userId: m.userId ?? old.userId,
              userName: m.userName ?? old.userName,
              isPinned: m.isPinned,
              createdAt: m.createdAt ?? old.createdAt,
            );
    }
    final sent = byId.values.where((m) => !m.isPending).toList();
    final pending = byId.values.where((m) => m.isPending).toList();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    // Sort ổn định: insertion order giữ nguyên khi cùng thời điểm
    final indexed = sent.indexed.toList()
      ..sort((a, b) {
        final byTime = (a.$2.createdAt ?? epoch).compareTo(
          b.$2.createdAt ?? epoch,
        );
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    final ordered = [for (final e in indexed) e.$2, ...pending];
    if (ordered.length <= maxMessages) return ordered;
    // Vượt giới hạn: bỏ tin cũ nhất nhưng giữ tin ghim
    var drop = ordered.length - maxMessages;
    final kept = <StudentLiveChatMessage>[];
    for (final m in ordered) {
      if (drop > 0 && !m.isPinned && !m.isPending) {
        drop--;
        continue;
      }
      kept.add(m);
    }
    return kept;
  }

  @override
  Future<void> close() async {
    _refreshTimer?.cancel();
    await _dataSub?.cancel();
    await _roomSub?.cancel();
    return super.close();
  }
}
