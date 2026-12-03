import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';

enum StudentSessionStatus { loading, ready, failure }

/// Lý do điểm danh lỗi để UI chọn câu l10n.
enum SessionCheckError { closed, network, unknown }

@immutable
class StudentSessionState extends Equatable {
  const StudentSessionState({
    this.status = StudentSessionStatus.loading,
    this.record,
    this.submitting = false,
    this.error,
    this.errorCount = 0,
  });

  final StudentSessionStatus status;
  final SessionAttendanceRecord? record;
  final bool submitting;
  final SessionCheckError? error;

  /// Tăng mỗi lần lỗi để listener báo một lần
  final int errorCount;

  StudentSessionState copyWith({
    StudentSessionStatus? status,
    SessionAttendanceRecord? record,
    bool? submitting,
    SessionCheckError? error,
    int? errorCount,
  }) => StudentSessionState(
    status: status ?? this.status,
    record: record ?? this.record,
    submitting: submitting ?? this.submitting,
    error: error ?? this.error,
    errorCount: errorCount ?? this.errorCount,
  );

  @override
  List<Object?> get props => [status, record, submitting, error, errorCount];
}
