import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

enum MessageSearchStatus { idle, loading, success, failure }

/// Số ký tự tối thiểu để gọi `/messages/search`.
const messageSearchMinLength = 2;

@immutable
class MessageSearchState extends Equatable {
  const MessageSearchState({
    this.status = MessageSearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.failure,
  });

  final MessageSearchStatus status;
  final String query;
  final List<ConversationMessage> results;
  final Failure? failure;

  @override
  List<Object?> get props => [status, query, List.of(results), failure];
}

/// Tìm tin nhắn (M1) có debounce, bỏ response cũ.
class MessageSearchCubit extends Cubit<MessageSearchState> {
  MessageSearchCubit(
    this._repository, {
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const MessageSearchState());

  final MessagesRepository _repository;
  final Duration debounce;
  Timer? _timer;
  int _request = 0;

  void queryChanged(String raw) {
    final query = raw.trim();
    _timer?.cancel();
    if (query == state.query && state.status != MessageSearchStatus.failure) {
      return;
    }
    if (query.length < messageSearchMinLength) {
      _request++;
      emit(MessageSearchState(query: query));
      return;
    }
    _timer = Timer(debounce, () => unawaited(_search(query)));
  }

  Future<void> retry() => _search(state.query);

  Future<void> _search(String query) async {
    if (query.length < messageSearchMinLength) return;
    final request = ++_request;
    emit(
      MessageSearchState(
        status: MessageSearchStatus.loading,
        query: query,
        results: state.query == query ? state.results : const [],
      ),
    );
    final result = await _repository.search(query);
    if (isClosed || request != _request) return;
    emit(
      result.when(
        success: (page) => MessageSearchState(
          status: MessageSearchStatus.success,
          query: query,
          results: List.unmodifiable(page.items),
        ),
        failure: (f) => MessageSearchState(
          status: MessageSearchStatus.failure,
          query: query,
          failure: f,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
