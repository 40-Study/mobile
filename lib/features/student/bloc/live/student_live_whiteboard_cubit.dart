import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';

enum StudentLiveWhiteboardStatus { initial, loading, success, failure }

@immutable
class StudentLiveWhiteboardState extends Equatable {
  const StudentLiveWhiteboardState({
    this.status = StudentLiveWhiteboardStatus.initial,
    this.elements = const [],
    this.files = const {},
    this.version = 0,
    this.locked = false,
    this.failure,
  });

  final StudentLiveWhiteboardStatus status;

  /// Thứ tự vẽ của Excalidraw (dưới → trên)
  final List<WhiteboardElement> elements;
  final Map<String, Object?> files;

  /// Version snapshot/sự kiện đã áp gần nhất
  final int version;

  /// Giáo viên đã khoá bảng
  final bool locked;
  final Failure? failure;

  bool get isEmpty => !elements.any((e) => !e.isDeleted);

  StudentLiveWhiteboardState copyWith({
    StudentLiveWhiteboardStatus? status,
    List<WhiteboardElement>? elements,
    Map<String, Object?>? files,
    int? version,
    bool? locked,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return StudentLiveWhiteboardState(
      status: status ?? this.status,
      elements: elements != null ? List.unmodifiable(elements) : this.elements,
      files: files != null ? Map.unmodifiable(files) : this.files,
      version: version ?? this.version,
      locked: locked ?? this.locked,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    elements,
    files,
    version,
    locked,
    failure,
  ];
}

/// Bảng trắng chỉ xem: snapshot khi vào + cập nhật topic `whiteboard`;
/// lệch version / payload hỏng / nối lại → tải lại snapshot.
class StudentLiveWhiteboardCubit extends Cubit<StudentLiveWhiteboardState> {
  StudentLiveWhiteboardCubit(
    this._repository,
    this._connector, {
    Duration emitDelay = const Duration(milliseconds: 100),
  }) : _emitDelay = emitDelay,
       super(const StudentLiveWhiteboardState()) {
    _dataSub = _connector.dataPackets.listen(_onPacket);
    _roomSub = _connector.snapshots.listen(_onRoom);
  }

  final StudentLiveCollabRepository _repository;
  final StudentLiveConnector _connector;
  StreamSubscription<StudentLiveDataPacket>? _dataSub;
  StreamSubscription<StudentLiveRoomSnapshot>? _roomSub;
  String? _sessionId;
  String? _hostId;
  final Duration _emitDelay;
  Timer? _emitTimer;
  int? _pendingVersion;
  int _seenVersion = 0;
  bool _lostLink = false;
  bool _loading = false;
  bool _reloadQueued = false;

  // Giữ thứ tự chèn = thứ tự vẽ
  final _byId = <String, WhiteboardElement>{};
  final _files = <String, Object?>{};
  final _fileEventRevisions = <String, int>{};
  int _fileEventRevision = 0;

  Future<void> start(String sessionId) async {
    if (_sessionId != null) return;
    _sessionId = sessionId;
    await reload();
  }

  /// Host + trạng thái khoá từ server (GET buổi / room metadata).
  void setAccess({String? hostId, required bool locked}) {
    if (hostId != null) _hostId = hostId;
    if (!isClosed && locked != state.locked) {
      emit(state.copyWith(locked: locked));
    }
  }

  Future<void> reload() async {
    final sessionId = _sessionId;
    if (sessionId == null || isClosed) return;
    // Đang tải thì gộp yêu cầu, tải thêm một lần sau cùng
    if (_loading) {
      _reloadQueued = true;
      return;
    }
    _loading = true;
    if (state.status != StudentLiveWhiteboardStatus.success) {
      emit(
        state.copyWith(
          status: StudentLiveWhiteboardStatus.loading,
          clearFailure: true,
        ),
      );
    }
    final fileRevisionAtStart = _fileEventRevision;
    final result = await _repository.getWhiteboardSnapshot(sessionId);
    _loading = false;
    if (isClosed) return;
    result.when(
      success: (snapshot) {
        _merge(WhiteboardParser.parseElements(snapshot.elements));
        // Snapshot cũ không được đè URL vừa tới qua realtime khi GET đang chạy.
        for (final entry in snapshot.files.entries) {
          if ((_fileEventRevisions[entry.key] ?? 0) <= fileRevisionAtStart) {
            _files[entry.key] = entry.value;
          }
        }
        emit(
          state.copyWith(
            status: StudentLiveWhiteboardStatus.success,
            elements: _byId.values.toList(),
            files: _files,
            // Version theo snapshot; không lùi dưới version sự kiện đã thấy
            // (web lưu snapshot version 0) để không reload mỗi lần lưu
            version: snapshot.version > _seenVersion
                ? snapshot.version
                : _seenVersion,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        // Đã có bảng thì giữ nguyên, chỉ báo lỗi khi chưa có gì
        if (state.status != StudentLiveWhiteboardStatus.success) {
          emit(
            state.copyWith(
              status: StudentLiveWhiteboardStatus.failure,
              failure: failure,
            ),
          );
        }
      },
    );
    if (_reloadQueued && !isClosed) {
      _reloadQueued = false;
      await reload();
    }
  }

  void _onRoom(StudentLiveRoomSnapshot snapshot) {
    switch (snapshot.linkState) {
      case StudentLiveLinkState.reconnecting:
      case StudentLiveLinkState.disconnected:
        _lostLink = true;
      case StudentLiveLinkState.connecting:
        break;
      case StudentLiveLinkState.connected:
        // Có thể đã lỡ sự kiện khi mất mạng (kể cả rejoin) → đồng bộ lại
        if (_lostLink && _sessionId != null) {
          _lostLink = false;
          unawaited(reload());
        }
    }
  }

  void _onPacket(StudentLiveDataPacket packet) {
    if (isClosed || packet.topic != StudentLiveTopics.whiteboard) return;
    if (state.status == StudentLiveWhiteboardStatus.initial) return;
    final Object? event;
    try {
      event = jsonDecode(packet.payload);
    } on FormatException {
      return;
    }
    if (event is! Map) return;
    final type = event['type'];
    final action = event['action'];
    final sender = packet.senderIdentity;
    final fromHost = _hostId != null && sender == _hostId;
    if (type == 'whiteboard_control') {
      // Chỉ host được đổi quyền vẽ (web: publish = mở, unpublish = khoá)
      if (!fromHost) return;
      if (action == 'publish') emit(state.copyWith(locked: false));
      if (action == 'unpublish') emit(state.copyWith(locked: true));
      return;
    }
    final isUpdate =
        (type == 'whiteboard_event' && action == 'update') ||
        // Teacher mobile gửi qua REST `/whiteboard/:id/event`
        (type == 'whiteboard' && action == 'sync');
    if (!isUpdate) return;
    // Bảng khoá: bỏ nét của người không phải host (lọc phía nhận như web);
    // sender null = backend `BroadcastEvent` (đã kiểm thành viên + khoá)
    if (state.locked && !fromHost && sender != null) return;
    _applyUpdate(event['payload']);
  }

  // Payload: chuỗi JSON / list / `{elements, version}`
  void _applyUpdate(Object? payload) {
    var data = payload;
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        unawaited(reload());
        return;
      }
    }
    final rawElements = data is List
        ? data
        : (data is Map ? data['elements'] : null);
    if (rawElements is! List) {
      unawaited(reload());
      return;
    }
    // Áp theo version từng phần tử trước, không bỏ cập nhật
    _merge(WhiteboardParser.parseElements(rawElements));
    if (data is Map && data['files'] is Map) {
      final revision = ++_fileEventRevision;
      for (final entry in (data['files'] as Map).entries) {
        if (entry.key is String) {
          final key = entry.key as String;
          _files[key] = entry.value;
          _fileEventRevisions[key] = revision;
        }
      }
    }
    final version = data is Map ? data['version'] : null;
    if (version is num) {
      final v = version.toInt();
      final known = _pendingVersion ?? state.version;
      // Nhảy version → đã lỡ cập nhật, lấy lại snapshot cho chắc
      if (v > known + 1) unawaited(reload());
      if (v > known) _pendingVersion = v;
      if (v > _seenVersion) _seenVersion = v;
    }
    _scheduleEmit();
  }

  // Gộp nhiều cập nhật liên tiếp thành 1 lần vẽ lại
  void _scheduleEmit() {
    if (_emitTimer != null) return;
    _emitTimer = Timer(_emitDelay, () {
      _emitTimer = null;
      if (isClosed) return;
      final version = _pendingVersion;
      _pendingVersion = null;
      emit(
        state.copyWith(
          status: StudentLiveWhiteboardStatus.success,
          elements: _byId.values.toList(),
          files: _files,
          version: version != null && version > state.version ? version : null,
        ),
      );
    });
  }

  // Excalidraw reconcile: version cao hơn (hoặc bằng) thì thắng
  void _merge(List<WhiteboardElement> incoming) {
    for (final element in incoming) {
      final old = _byId[element.id];
      if (old == null || element.version >= old.version) {
        _byId[element.id] = element;
      }
    }
  }

  @override
  Future<void> close() async {
    _emitTimer?.cancel();
    await _dataSub?.cancel();
    await _roomSub?.cancel();
    return super.close();
  }
}
