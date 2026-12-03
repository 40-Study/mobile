import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:study/features/parent/bloc/payment/parent_payment_qr_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/data/payment/vietqr_payload.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../result/parent_payment_result_screen.dart';
import '../widgets/payment_formatters.dart';
import '../widgets/receipt_button.dart';

/// Thanh toán hộ bằng VietQR trong app (thay cho mở web).
class ParentPaymentQrScreen extends StatefulWidget {
  const ParentPaymentQrScreen({
    super.key,
    required this.order,
    required this.repository,
    this.clock = DateTime.now,
    this.timerFactory,
    this.idempotencyKeyFactory,
    this.receiptSaver = shareReceiptPdf,
  });

  final ParentChildOrder order;
  final ParentPaymentRepository repository;
  final DateTime Function() clock;
  final PaymentTimerFactory? timerFactory;
  final String Function()? idempotencyKeyFactory;
  final ReceiptSaver receiptSaver;

  @override
  State<ParentPaymentQrScreen> createState() => _ParentPaymentQrScreenState();
}

class _ParentPaymentQrScreenState extends State<ParentPaymentQrScreen>
    with WidgetsBindingObserver {
  late final ParentPaymentQrCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = ParentPaymentQrCubit(
      widget.repository,
      widget.order,
      clock: widget.clock,
      timerFactory: widget.timerFactory,
      idempotencyKeyFactory: widget.idempotencyKeyFactory,
    )..started();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // inactive (kéo notification, gọi đến) không tính là rời app
    switch (state) {
      case AppLifecycleState.resumed:
        _cubit.appForegroundChanged(true);
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _cubit.appForegroundChanged(false);
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cubit.close();
    super.dispose();
  }

  ParentPaymentResultScreen _result(
    ParentPaymentOutcome outcome,
    ParentPaymentQrState state,
  ) => ParentPaymentResultScreen(
    outcome: outcome,
    order: state.order,
    repository: widget.repository,
    amount: state.intent?.amount ?? state.order.totalAmount,
    latePaymentReceived: state.paymentStatus?.latePaymentReceived ?? false,
    clock: widget.clock,
    receiptSaver: widget.receiptSaver,
  );

  Future<void> _onState(
    BuildContext context,
    ParentPaymentQrState state,
  ) async {
    final navigator = Navigator.of(context);
    switch (state.status) {
      case ParentPaymentQrStatus.success:
        await navigator.pushReplacement(
          parentScopedRoute<void>(
            context,
            (_) => _result(ParentPaymentOutcome.success, state),
          ),
        );
      case ParentPaymentQrStatus.expired:
        await navigator.pushReplacement(
          parentScopedRoute<void>(
            context,
            (_) => _result(ParentPaymentOutcome.expired, state),
          ),
        );
      case ParentPaymentQrStatus.checkFailure:
        final retry = await navigator.push<bool>(
          parentScopedRoute<bool>(
            context,
            (_) => _result(ParentPaymentOutcome.checkFailed, state),
          ),
        );
        if (retry == true && mounted) await _cubit.transferConfirmed();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ParentPaymentQrCubit, ParentPaymentQrState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: _onState,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: Text(l10n.parentPayQrTitle)),
          body: _body(context, state),
          bottomNavigationBar: state.intent == null || state.isFinal
              ? null
              : _Footer(state: state, cubit: _cubit),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ParentPaymentQrState state) {
    final l10n = AppLocalizations.of(context)!;
    final intent = state.intent;
    if (state.status == ParentPaymentQrStatus.createFailure) {
      return AppStateView(
        icon: Icons.qr_code_2_rounded,
        isError: true,
        title: l10n.parentPayQrCreateFailed,
        message: state.canRetryCreate ? null : l10n.parentPayQrNotPayable,
        actionLabel: state.canRetryCreate ? l10n.tryAgainButton : null,
        onAction: state.canRetryCreate ? _cubit.createRetried : null,
      );
    }
    if (intent == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return _QrContent(state: state, intent: intent, clock: widget.clock);
  }
}

class _QrContent extends StatelessWidget {
  const _QrContent({
    required this.state,
    required this.intent,
    required this.clock,
  });

  final ParentPaymentQrState state;
  final ParentPaymentIntent intent;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final bankName = intent.bankName;
    final account = intent.accountNumber;
    // QR dùng mã thanh toán (≤ 25 ký tự) như web; nội dung chữ giữ đầy đủ
    final payload = bankName == null || account == null
        ? null
        : VietQrPayload.build(
            bankName: bankName,
            accountNumber: account,
            amount: intent.amount,
            purpose: intent.paymentCode,
          );
    final bankLine = [?bankName, ?intent.accountName].join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Text(
          formatVnd(intent.amount),
          key: const Key('parent_payment_qr_amount'),
          textAlign: TextAlign.center,
          style: tt.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (payload != null)
          Center(child: _QrImage(data: payload))
        else
          Text(
            l10n.parentPayQrNoQr,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        const SizedBox(height: AppSpacing.sm),
        _Countdown(expiresAt: intent.expiresAt, clock: clock),
        const SizedBox(height: AppSpacing.md),
        Text(
          [
            if (bankLine.isNotEmpty) bankLine,
            l10n.parentPayQrScanHint,
          ].join('\n'),
          textAlign: TextAlign.center,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        _StatusLine(state: state),
        const SizedBox(height: AppSpacing.md),
        if (account != null) ...[
          _CopyRow(
            label: l10n.parentPayQrAccount,
            value: account,
            copyValue: account.replaceAll(RegExp(r'\s'), ''),
          ),
          const Divider(height: 1, thickness: 0.5),
        ],
        _CopyRow(
          label: l10n.parentPayQrAmount,
          value: formatVnd(intent.amount).replaceAll(' đ', ''),
          copyValue: intent.amount.round().toString(),
        ),
        const Divider(height: 1, thickness: 0.5),
        _CopyRow(
          label: l10n.parentPayQrContent,
          value: intent.content,
          copyValue: intent.content,
        ),
      ],
    );
  }
}

/// Mã VietQR — surface nổi duy nhất của màn
class _QrImage extends StatelessWidget {
  const _QrImage({required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // QR luôn đen trên trắng để app ngân hàng quét được ở cả dark mode
    const paper = Colors.white;
    const ink = Colors.black;
    return Container(
      key: const Key('parent_payment_qr_image'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: QrImageView(
        data: data,
        size: 208,
        padding: EdgeInsets.zero,
        backgroundColor: paper,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        semanticsLabel: AppLocalizations.of(context)!.parentPayQrSemantics,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: ink),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: ink,
        ),
      ),
    );
  }
}

/// Đếm ngược hạn mã; chỉ widget này rebuild mỗi giây
class _Countdown extends StatefulWidget {
  const _Countdown({required this.expiresAt, required this.clock});

  final DateTime expiresAt;
  final DateTime Function() clock;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  static String _format(Duration d) {
    String two(int v) => v.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    var left = widget.expiresAt.difference(widget.clock());
    if (left.isNegative) left = Duration.zero;
    final late = left <= const Duration(minutes: 1);
    // Sắp hết hạn → cam; đã hết → đỏ (đỏ chỉ cho quá hạn)
    final lateColor = left == Duration.zero
        ? cs.error
        : context.tokens.warningText;
    return Text(
      AppLocalizations.of(context)!.parentPayQrExpiresIn(_format(left)),
      key: const Key('parent_payment_qr_countdown'),
      textAlign: TextAlign.center,
      style: tt.titleSmall?.copyWith(
        color: late ? lateColor : cs.onSurface,
        fontWeight: FontWeight.w800,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.state});

  final ParentPaymentQrState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final style = tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    final bankDown = state.paymentStatus?.bankUnavailable ?? false;
    final text = switch (state.status) {
      ParentPaymentQrStatus.checking => l10n.parentPayQrChecking,
      ParentPaymentQrStatus.notFound => l10n.parentPayQrNotFound(
        state.nextCheckDelay?.inSeconds ?? 0,
      ),
      ParentPaymentQrStatus.exhausted ||
      ParentPaymentQrStatus.checkFailure => l10n.parentPayQrExhausted,
      _ => l10n.parentPayQrWaiting,
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.status == ParentPaymentQrStatus.checking) ...[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  text,
                  key: const Key('parent_payment_qr_status'),
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ],
          ),
          if (bankDown && state.status != ParentPaymentQrStatus.checking) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.parentP4BankUnavailable,
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.copyValue,
  });

  final String label;
  final String value;
  final String copyValue;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final copied = AppLocalizations.of(context)!.parentPayQrCopied(label);
    await Clipboard.setData(ClipboardData(text: copyValue));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.parentPayQrCopy(label),
            onPressed: () => _copy(context),
            icon: Icon(Icons.copy_rounded, size: 20, color: cs.primary),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.cubit});

  final ParentPaymentQrState state;
  final ParentPaymentQrCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final button = switch (state.status) {
      ParentPaymentQrStatus.checking => AppButton(
        label: l10n.parentPayQrChecking,
        variant: AppButtonVariant.secondary,
        loading: true,
        onPressed: null,
      ),
      ParentPaymentQrStatus.waiting => AppButton(
        key: const Key('parent_payment_qr_confirm'),
        label: l10n.parentPayQrConfirm,
        onPressed: cubit.transferConfirmed,
      ),
      _ => AppButton(
        key: const Key('parent_payment_qr_recheck'),
        label: l10n.parentPayQrRecheck,
        icon: Icons.replay_rounded,
        variant: AppButtonVariant.secondary,
        onPressed: cubit.transferConfirmed,
      ),
    };
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: button,
    );
  }
}
