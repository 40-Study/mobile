import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

@immutable
class PortfolioAssistantMessage extends Equatable {
  const PortfolioAssistantMessage({
    required this.role,
    required this.content,
    this.options = const [],
    this.suggestion,
  });

  final PortfolioChatRole role;
  final String content;

  /// Lựa chọn nhanh khi AI hỏi lại (clarify).
  final List<String> options;

  /// Portfolio AI đề xuất (update) để áp vào bản nháp.
  final PortfolioDocument? suggestion;

  @override
  List<Object?> get props => [role, content, options, suggestion];
}

@immutable
class PortfolioAssistantState extends Equatable {
  const PortfolioAssistantState({
    this.messages = const [],
    this.sending = false,
    this.quota,
    this.limitedUntil,
    this.failure,
    this.failedText,
    this.failureSerial = 0,
  });

  final List<PortfolioAssistantMessage> messages;
  final bool sending;
  final PortfolioChatQuota? quota;

  /// Hết lượt tới thời điểm này (từ 429 hoặc remaining = 0).
  final DateTime? limitedUntil;
  final Failure? failure;

  /// Câu vừa gửi lỗi, để UI trả lại ô nhập.
  final String? failedText;
  final int failureSerial;

  bool get limited => limitedUntil != null;

  PortfolioAssistantState copyWith({
    List<PortfolioAssistantMessage>? messages,
    bool? sending,
    PortfolioChatQuota? quota,
    DateTime? Function()? limitedUntil,
    Failure? failure,
    String? failedText,
    int? failureSerial,
  }) => PortfolioAssistantState(
    messages: messages != null ? List.unmodifiable(messages) : this.messages,
    sending: sending ?? this.sending,
    quota: quota ?? this.quota,
    limitedUntil: limitedUntil != null ? limitedUntil() : this.limitedUntil,
    failure: failure,
    failedText: failedText,
    failureSerial: failureSerial ?? this.failureSerial,
  );

  @override
  List<Object?> get props => [
    messages,
    sending,
    quota,
    limitedUntil,
    failure,
    failedText,
    failureSerial,
  ];

  // Redact: không log nội dung chat
  @override
  String toString() =>
      'PortfolioAssistantState(${messages.length} msgs, sending: $sending)';
}

/// Chat với trợ lý portfolio (POST /portfolio/chat), theo dõi lượt còn lại.
class PortfolioAssistantCubit extends Cubit<PortfolioAssistantState> {
  PortfolioAssistantCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const PortfolioAssistantState());

  final PortfolioRepository _repository;
  final DateTime Function() _now;

  Future<void> send(String text, PortfolioDocument current) async {
    final message = text.trim();
    if (isClosed || state.sending || message.isEmpty) return;
    releaseLimitIfExpired();
    if (state.limited) return;
    final history = [
      for (final m in state.messages)
        PortfolioChatTurn(role: m.role, content: m.content),
    ];
    final mine = PortfolioAssistantMessage(
      role: PortfolioChatRole.user,
      content: message,
    );
    emit(state.copyWith(messages: [...state.messages, mine], sending: true));
    final result = await _repository.chat(
      message: message,
      history: history,
      current: current,
    );
    if (isClosed) return;
    result.when(
      success: (res) {
        final quota = res.quota;
        emit(
          state.copyWith(
            sending: false,
            quota: quota,
            limitedUntil: () =>
                quota != null && quota.remaining <= 0 ? quota.resetAt : null,
            messages: [
              ...state.messages,
              PortfolioAssistantMessage(
                role: PortfolioChatRole.assistant,
                content: res.reply.message,
                options: res.reply.options,
                suggestion: res.reply.portfolio,
              ),
            ],
          ),
        );
      },
      failure: (failure) {
        final retryAt = portfolioRetryAt(failure);
        emit(
          state.copyWith(
            // Bỏ tin vừa gửi, trả câu về ô nhập
            messages: [...state.messages]..remove(mine),
            sending: false,
            failure: failure,
            failedText: message,
            failureSerial: state.failureSerial + 1,
            limitedUntil: retryAt == null ? null : () => retryAt,
            quota: retryAt == null || state.quota == null
                ? null
                : PortfolioChatQuota(
                    limit: state.quota!.limit,
                    remaining: 0,
                    resetAt: retryAt,
                  ),
          ),
        );
      },
    );
  }

  /// Mở khoá ô nhập khi đã qua giờ làm mới.
  void releaseLimitIfExpired() {
    final until = state.limitedUntil;
    if (isClosed || until == null || _now().isBefore(until)) return;
    emit(state.copyWith(limitedUntil: () => null));
  }
}
