import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/live/student_live_assignments_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

class StudentLiveAssignmentsState extends Equatable {
  const StudentLiveAssignmentsState({
    this.items = const [],
    this.loading = false,
    this.failed = false,
    this.hasMore = false,
  });
  final List<StudentAssignment> items;
  final bool loading;
  final bool failed;
  final bool hasMore;
  @override
  List<Object?> get props => [items, loading, failed, hasMore];
}

/// REST là nguồn dữ liệu; data channel chỉ báo có thay đổi trong phòng.
class StudentLiveAssignmentsCubit extends Cubit<StudentLiveAssignmentsState> {
  StudentLiveAssignmentsCubit(this._repository, StudentLiveConnector connector)
    : super(const StudentLiveAssignmentsState()) {
    _packets = connector.dataPackets.listen(_onPacket);
    _snapshots = connector.snapshots.listen((snapshot) {
      final connected = snapshot.linkState == StudentLiveLinkState.connected;
      if (connected && !_connected && _sessionId != null) {
        unawaited(refresh());
      }
      _connected = connected;
    });
  }
  final StudentLiveAssignmentsRepository? _repository;
  late final StreamSubscription<StudentLiveDataPacket> _packets;
  late final StreamSubscription<StudentLiveRoomSnapshot> _snapshots;
  String? _sessionId;
  bool _connected = false;
  int _generation = 0;
  int _page = 0;
  bool _refreshAgain = false;

  Future<void> start(String sessionId) async {
    if (isClosed || sessionId.isEmpty || _sessionId == sessionId) return;
    _sessionId = sessionId;
    _page = 0;
    _refreshAgain = false;
    emit(const StudentLiveAssignmentsState());
    await refresh();
  }

  void _onPacket(StudentLiveDataPacket packet) {
    if (_sessionId == null ||
        packet.topic != 'collaboration' ||
        packet.senderIdentity != null ||
        packet.payload.length > 16 * 1024) {
      return;
    }
    try {
      final data = jsonDecode(packet.payload);
      if (data is Map && data['type'] == 'assignment_published') {
        if (state.loading) {
          _refreshAgain = true;
        } else {
          unawaited(refresh());
        }
      }
    } on FormatException {
      // Packet không hợp lệ không được thay đổi dữ liệu bài tập.
    }
  }

  Future<void> refresh() => _load(reset: true);
  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    await _load(reset: false);
  }

  Future<void> _load({required bool reset}) async {
    final sessionId = _sessionId;
    final repository = _repository;
    if (sessionId == null || isClosed) return;
    final generation = reset ? ++_generation : _generation;
    final page = reset ? 1 : _page + 1;
    final previous = state.items;
    emit(
      StudentLiveAssignmentsState(
        items: previous,
        loading: true,
        hasMore: state.hasMore,
      ),
    );
    if (repository == null) {
      emit(StudentLiveAssignmentsState(items: previous, failed: true));
      return;
    }
    final result = await repository.list(sessionId, page);
    if (isClosed || generation != _generation) return;
    result.when(
      success: (value) {
        _page = page;
        final byId = {
          for (final item in reset ? <StudentAssignment>[] : previous)
            item.id: item,
        };
        for (final item in value.items) {
          byId[item.id] = item;
        }
        emit(
          StudentLiveAssignmentsState(
            items: List.unmodifiable(byId.values),
            hasMore: value.hasMore,
          ),
        );
      },
      failure: (_) {
        emit(
          StudentLiveAssignmentsState(
            items: previous,
            failed: true,
            hasMore: state.hasMore,
          ),
        );
      },
    );
    if (_refreshAgain) {
      _refreshAgain = false;
      unawaited(refresh());
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await _packets.cancel();
    await _snapshots.cancel();
    return super.close();
  }
}
