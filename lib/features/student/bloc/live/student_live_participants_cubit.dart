import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

enum StudentLiveParticipantRole { teacher, assistant, student }

/// Một người hiển thị trong danh sách — chỉ tên + vai trò (không lộ user id).
@immutable
class StudentLiveParticipant extends Equatable {
  const StudentLiveParticipant({
    required this.key,
    required this.name,
    required this.role,
    this.isMe = false,
  });

  /// Khoá nội bộ cho list (identity), UI không hiển thị
  final String key;
  final String name;
  final StudentLiveParticipantRole role;
  final bool isMe;

  @override
  List<Object?> get props => [key, name, role, isMe];
}

@immutable
class StudentLiveParticipantsState extends Equatable {
  const StudentLiveParticipantsState({
    this.participants = const [],
    this.rosterFailure,
  });

  /// Mình → giáo viên → còn lại theo tên
  final List<StudentLiveParticipant> participants;

  /// Không lấy được vai trò (vẫn hiển thị danh sách LiveKit)
  final Failure? rosterFailure;

  int get count => participants.length;

  @override
  List<Object?> get props => [participants, rosterFailure];
}

/// Danh sách người trong phòng: join/leave từ LiveKit + vai trò từ REST roster.
class StudentLiveParticipantsCubit extends Cubit<StudentLiveParticipantsState> {
  StudentLiveParticipantsCubit(
    this._repository,
    this._connector, {
    Duration rosterCooldown = const Duration(seconds: 5),
  }) : _cooldown = rosterCooldown,
       super(const StudentLiveParticipantsState()) {
    _roomSub = _connector.snapshots.listen(_onRoom);
  }

  final StudentLiveCollabRepository _repository;
  final StudentLiveConnector _connector;
  final Duration _cooldown;
  StreamSubscription<StudentLiveRoomSnapshot>? _roomSub;
  Timer? _rosterTimer;
  String? _sessionId;
  String? _hostId;
  bool _loadingRoster = false;
  final _roles = <String, String>{};
  final _names = <String, String>{};
  final _asked = <String>{};
  StudentLiveRoomSnapshot? _last;
  Failure? _rosterFailure;

  Future<void> start(String sessionId) async {
    if (_sessionId != null) return;
    _sessionId = sessionId;
    await _loadRoster();
  }

  void setHost(String? hostId) {
    if (hostId == null || hostId == _hostId) return;
    _hostId = hostId;
    _rebuild();
  }

  Future<void> _loadRoster() async {
    final sessionId = _sessionId;
    if (sessionId == null || _loadingRoster || isClosed) return;
    _loadingRoster = true;
    final result = await _repository.getRoster(sessionId);
    _loadingRoster = false;
    if (isClosed) return;
    result.when(
      success: (entries) {
        _rosterFailure = null;
        for (final entry in entries) {
          _roles[entry.userId] = entry.role;
          final name = entry.userName;
          if (name != null) _names[entry.userId] = name;
        }
      },
      failure: (failure) => _rosterFailure = failure,
    );
    _rebuild();
  }

  void _onRoom(StudentLiveRoomSnapshot snapshot) {
    if (isClosed) return;
    _last = snapshot;
    // Người mới chưa có vai trò → lấy lại roster (giới hạn tần suất)
    // Mỗi identity chỉ thử một lần để không gọi lặp vô hạn
    final unknown = snapshot.peers
        .map((p) => p.identity)
        .where((id) => !_roles.containsKey(id) && _asked.add(id))
        .toList();
    // Có người mới thì thử lại theo cooldown, kể cả lần trước lỗi
    if (unknown.isNotEmpty && _rosterTimer == null) {
      _rosterTimer = Timer(_cooldown, () {
        _rosterTimer = null;
        unawaited(_loadRoster());
      });
    }
    _rebuild();
  }

  StudentLiveParticipantRole _roleOf(String identity) {
    if (identity == _hostId) return StudentLiveParticipantRole.teacher;
    return switch (_roles[identity]) {
      'teacher' => StudentLiveParticipantRole.teacher,
      'assistant' => StudentLiveParticipantRole.assistant,
      _ => StudentLiveParticipantRole.student,
    };
  }

  void _rebuild() {
    if (isClosed) return;
    final snapshot = _last;
    final list = <StudentLiveParticipant>[];
    final me = snapshot?.localIdentity;
    if (snapshot != null && me != null && me.isNotEmpty) {
      list.add(
        StudentLiveParticipant(
          key: me,
          name: _names[me] ?? snapshot.localName ?? '',
          role: _roleOf(me),
          isMe: true,
        ),
      );
    }
    final others =
        [
          for (final peer in snapshot?.peers ?? const <StudentLivePeer>[])
            if (peer.identity != me)
              StudentLiveParticipant(
                key: peer.identity,
                // Tên hồ sơ từ roster; chưa có thì tên trong token LiveKit
                name: _names[peer.identity] ?? peer.name,
                role: _roleOf(peer.identity),
              ),
        ]..sort((a, b) {
          final byRole = a.role.index.compareTo(b.role.index);
          return byRole != 0
              ? byRole
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    list.addAll(others);
    emit(
      StudentLiveParticipantsState(
        participants: List.unmodifiable(list),
        rosterFailure: _rosterFailure,
      ),
    );
  }

  @override
  Future<void> close() async {
    _rosterTimer?.cancel();
    await _roomSub?.cancel();
    return super.close();
  }
}
