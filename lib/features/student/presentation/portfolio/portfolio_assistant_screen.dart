import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_assistant_cubit.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Trợ lý AI cho portfolio (POST /portfolio/chat). Pop trả portfolio gợi ý
/// khi bấm "Áp vào bản nháp".
class PortfolioAssistantScreen extends StatelessWidget {
  const PortfolioAssistantScreen({super.key, required this.current});

  /// Bản nháp hiện tại gửi kèm làm `current`.
  final PortfolioDocument current;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PortfolioAssistantCubit(diContainer<PortfolioRepository>()),
      child: _AssistantView(current: current),
    );
  }
}

class _AssistantView extends StatefulWidget {
  const _AssistantView({required this.current});

  final PortfolioDocument current;

  @override
  State<_AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<_AssistantView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _unlock;

  @override
  void dispose() {
    _unlock?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final value = text ?? _input.text;
    if (value.trim().isEmpty) return;
    if (text == null) _input.clear();
    context.read<PortfolioAssistantCubit>().send(value, widget.current);
  }

  // Hẹn giờ mở khoá ô nhập khi tới giờ làm mới
  void _scheduleUnlock(DateTime? until) {
    _unlock?.cancel();
    if (until == null) return;
    final wait = until.difference(DateTime.now());
    final cubit = context.read<PortfolioAssistantCubit>();
    _unlock = Timer(
      wait.isNegative ? Duration.zero : wait + const Duration(seconds: 1),
      cubit.releaseLimitIfExpired,
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppMotion.reduced(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _failureText(AppLocalizations l10n, Failure? failure) =>
      switch (failure) {
        final NetworkFailure f => networkFailureText(l10n, f),
        ServerFailure(code: 'ai_unavailable' || 'AI_RATE_LIMITED') =>
          l10n.studentPortfolioAssistantUnavailable,
        ServerFailure(statusCode: 503) =>
          l10n.studentPortfolioAssistantUnavailable,
        _ => l10n.studentPortfolioAssistantFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return MultiBlocListener(
      listeners: [
        BlocListener<PortfolioAssistantCubit, PortfolioAssistantState>(
          listenWhen: (p, c) => p.limitedUntil != c.limitedUntil,
          listener: (_, state) => _scheduleUnlock(state.limitedUntil),
        ),
        BlocListener<PortfolioAssistantCubit, PortfolioAssistantState>(
          listenWhen: (p, c) => p.messages.length != c.messages.length,
          listener: (_, _) => _scrollToEnd(),
        ),
        BlocListener<PortfolioAssistantCubit, PortfolioAssistantState>(
          listenWhen: (p, c) => p.failureSerial != c.failureSerial,
          listener: (context, state) {
            // Trả câu lỗi về ô nhập nếu user chưa gõ câu khác
            if (_input.text.isEmpty && state.failedText != null) {
              _input.text = state.failedText!;
            }
            if (portfolioRetryAt(state.failure!) != null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(_failureText(l10n, state.failure))),
              );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(title: Text(l10n.studentPortfolioAssistantTitle)),
        body: BlocBuilder<PortfolioAssistantCubit, PortfolioAssistantState>(
          builder: (context, state) => Column(
            children: [
              _QuotaBanner(state: state),
              Expanded(
                child: state.messages.isEmpty
                    ? _Intro(onPrompt: state.limited ? null : _send)
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount:
                            state.messages.length + (state.sending ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i >= state.messages.length) {
                            return const _Typing();
                          }
                          final message = state.messages[i];
                          final last = i == state.messages.length - 1;
                          return _Bubble(
                            message: message,
                            onOption: last && !state.sending && !state.limited
                                ? _send
                                : null,
                          );
                        },
                      ),
              ),
              _Composer(
                controller: _input,
                enabled: !state.sending && !state.limited,
                limited: state.limited,
                onSend: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dải mảnh báo lượt còn lại / giờ làm mới (từ header X-RateLimit-*).
class _QuotaBanner extends StatelessWidget {
  const _QuotaBanner({required this.state});

  final PortfolioAssistantState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final until = state.limitedUntil;
    final quota = state.quota;
    if (until == null && quota == null) return const SizedBox.shrink();
    final time = DateFormat.Hm();
    final limited = until != null;
    final color = limited ? tokens.warningText : cs.primary;
    final title = limited
        ? l10n.studentPortfolioAssistantLimited
        : l10n.studentPortfolioAssistantQuota(
            '${quota!.remaining}',
            '${quota.limit}',
          );
    final sub = limited
        ? l10n.studentPortfolioAssistantLimitedUntil(time.format(until))
        : l10n.studentPortfolioAssistantResetAt(time.format(quota!.resetAt));
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: cs.surfaceContainerLow,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(
              limited ? Icons.schedule_rounded : Icons.auto_awesome_outlined,
              size: AppIconSize.md,
              color: color,
            ),
            AppSpacing.hGap8,
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    TextSpan(text: ' · $sub'),
                  ],
                ),
                style: tt.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onPrompt});

  final ValueChanged<String>? onPrompt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prompts = [
      l10n.studentPortfolioAssistantPromptIntro,
      l10n.studentPortfolioAssistantPromptProjects,
      l10n.studentPortfolioAssistantPromptSkills,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          AppStateView(
            icon: Icons.auto_awesome_outlined,
            title: l10n.studentPortfolioAssistantIntroTitle,
            message: l10n.studentPortfolioAssistantIntroText,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final p in prompts)
                ActionChip(
                  label: Text(p),
                  onPressed: onPrompt == null ? null : () => onPrompt!(p),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.onOption});

  final PortfolioAssistantMessage message;
  final ValueChanged<String>? onOption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final mine = message.role == PortfolioChatRole.user;
    final suggestion = message.suggestion;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: mine ? cs.primaryContainer : cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.content,
                style: tt.bodyMedium?.copyWith(
                  color: mine ? cs.onPrimaryContainer : cs.onSurface,
                ),
              ),
              if (suggestion != null) ...[
                AppSpacing.vGap8,
                Text(
                  l10n.studentPortfolioAssistantSuggestion,
                  style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (suggestion.headline.isNotEmpty)
                  Text(suggestion.headline, style: tt.bodyMedium),
                if (suggestion.summary.isNotEmpty)
                  Text(
                    suggestion.summary,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                AppSpacing.vGap8,
                AppButton(
                  key: const Key('portfolio-ai-apply'),
                  label: l10n.studentPortfolioAssistantApply,
                  expand: false,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(suggestion),
                ),
              ],
              if (message.options.isNotEmpty && onOption != null) ...[
                AppSpacing.vGap8,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final o in message.options)
                      ActionChip(label: Text(o), onPressed: () => onOption!(o)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.all(AppSpacing.sm),
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.limited,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool limited;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('portfolio-ai-input'),
              controller: controller,
              enabled: !limited,
              minLines: 1,
              maxLines: 4,
              maxLength: 2000,
              buildCounter:
                  (
                    _, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
              textInputAction: TextInputAction.send,
              onSubmitted: enabled ? (_) => onSend() : null,
              decoration: InputDecoration(
                hintText: limited
                    ? l10n.studentPortfolioAssistantLimited
                    : l10n.studentPortfolioAssistantInputHint,
              ),
            ),
          ),
          AppSpacing.hGap8,
          IconButton.filled(
            key: const Key('portfolio-ai-send'),
            tooltip: l10n.studentPortfolioAssistantSend,
            onPressed: enabled ? onSend : null,
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
