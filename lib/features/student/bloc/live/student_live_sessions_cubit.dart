import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

enum StudentLiveSessionsStatus { initial, loading, success, failure }

@immutable
class StudentLiveSessionsState extends Equatable {
  const StudentLiveSessionsState({
    this.status = StudentLiveSessionsStatus.initial,
    this.sessions = const [],
    this.failure,
  });

  final StudentLiveSessionsStatus status;
  final List<StudentLiveSession> sessions;
  final Failure? failure;

  @override
  List<Object?> get props => [status, sessions, failure];
}

/// Danh sách buổi live đang diễn ra (lịch học → nút "Vào lớp trực tiếp").
class StudentLiveSessionsCubit extends Cubit<StudentLiveSessionsState> {
  StudentLiveSessionsCubit(this._repository)
    : super(const StudentLiveSessionsState());

  final StudentLiveRepository _repository;

  // Giới hạn an toàn khi duyệt hết các trang
  static const maxPages = 5;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(
      StudentLiveSessionsState(
        status: StudentLiveSessionsStatus.loading,
        sessions: state.sessions,
      ),
    );
    final sessions = <StudentLiveSession>[];
    for (var page = 1; page <= maxPages; page++) {
      final result = await _repository.getLiveSessions(page: page);
      if (isClosed || request != _request) return;
      final value = result.valueOrNull;
      if (value == null) {
        emit(
          StudentLiveSessionsState(
            status: StudentLiveSessionsStatus.failure,
            sessions: state.sessions,
            failure: result.errorOrNull ?? const UnknownFailure(),
          ),
        );
        return;
      }
      for (final s in value.items) {
        if (!sessions.any((e) => e.id == s.id)) sessions.add(s);
      }
      if (!value.hasMore) break;
    }
    emit(
      StudentLiveSessionsState(
        status: StudentLiveSessionsStatus.success,
        sessions: List.unmodifiable(sessions),
      ),
    );
  }
}
