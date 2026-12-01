import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';

enum StudentLiveChatStatus { initial, loading, success, failure }

/// Lý do không gửi được, UI hiện thông báo tương ứng.
enum StudentLiveChatSendIssue { tooLong, repeated, failed }

@immutable
class StudentLiveChatState extends Equatable {
  const StudentLiveChatState({
    this.status = StudentLiveChatStatus.initial,
    this.messages = const [],
    this.failure,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isSending = false,
    this.myIdentity,
    this.sendIssue,
    this.sendFailure,
    this.sendIssueId = 0,
    this.sentCount = 0,
  });

  final StudentLiveChatStatus status;

  /// Cũ → mới
  final List<StudentLiveChatMessage> messages;
  final Failure? failure;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isSending;
  final String? myIdentity;
  final StudentLiveChatSendIssue? sendIssue;
  final Failure? sendFailure;

  /// Tăng mỗi lần có lỗi gửi để UI báo lại kể cả lỗi giống lần trước
  final int sendIssueId;

  /// Tăng khi gửi thành công → UI xoá ô nhập
  final int sentCount;

  List<StudentLiveChatMessage> get pinned =>
      messages.where((m) => m.isPinned).toList();

  bool isMine(StudentLiveChatMessage message) =>
      message.isPending || (myIdentity != null && message.userId == myIdentity);

  StudentLiveChatState copyWith({
    StudentLiveChatStatus? status,
    List<StudentLiveChatMessage>? messages,
    Failure? failure,
    bool clearFailure = false,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isSending,
    String? myIdentity,
    StudentLiveChatSendIssue? sendIssue,
    Failure? sendFailure,
    int? sendIssueId,
    int? sentCount,
  }) {
    return StudentLiveChatState(
      status: status ?? this.status,
      messages: messages != null ? List.unmodifiable(messages) : this.messages,
      failure: clearFailure ? null : (failure ?? this.failure),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSending: isSending ?? this.isSending,
      myIdentity: myIdentity ?? this.myIdentity,
      sendIssue: sendIssue ?? this.sendIssue,
      sendFailure: sendFailure ?? this.sendFailure,
      sendIssueId: sendIssueId ?? this.sendIssueId,
      sentCount: sentCount ?? this.sentCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    messages,
    failure,
    hasMore,
    isLoadingMore,
    isSending,
    myIdentity,
    sendIssue,
    sendFailure,
    sendIssueId,
    sentCount,
  ];
}
