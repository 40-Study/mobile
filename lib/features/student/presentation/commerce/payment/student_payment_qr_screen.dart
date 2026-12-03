import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/payment/vietqr_payload.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/features/student/data/payments/student_payment_session.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../orders/open_student_orders.dart';
import 'cubit/student_payment_qr_cubit.dart';
import 'open_student_payment.dart';
import 'payment_failure_text.dart';
import 'student_payment_result_screen.dart';
import 'widgets/payment_widgets.dart';

/// Lưu mã QR: mặc định mở share sheet để user lưu vào Ảnh
typedef StudentQrSaver = Future<void> Function(Uint8List png, String fileName);

Future<void> shareQrPng(Uint8List png, String fileName) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(png, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
  );
}

/// Thanh toán chuyển khoản (VietQR / thủ công) cho đơn khoá học hoặc gói xu.
class StudentPaymentQrScreen extends StatefulWidget {
  const StudentPaymentQrScreen({
    super.key,
    required String this.orderId,
    required this.method,
    this.repository,
    this.clock = DateTime.now,
    this.timerFactory,
    this.qrSaver = shareQrPng,
  }) : coinPurchase = null;

  /// Màn QR cho lượt mua xu (luôn chuyển khoản, có QR dựng từ thông tin TK)
  const StudentPaymentQrScreen.coins({
    super.key,
    required CoinPurchase purchase,
    this.repository,
    this.clock = DateTime.now,
    this.timerFactory,
    this.qrSaver = shareQrPng,
  }) : coinPurchase = purchase,
       orderId = null,
       method = StudentPaymentMethod.qrTransfer;

  final String? orderId;
  final StudentPaymentMethod method;
  final CoinPurchase? coinPurchase;
  final StudentPaymentRepository? repository;
  final DateTime Function() clock;
  final StudentPaymentTimerFactory? timerFactory;
  final StudentQrSaver qrSaver;

  @override
  State<StudentPaymentQrScreen> createState() => _StudentPaymentQrScreenState();
}

class _StudentPaymentQrScreenState extends State<StudentPaymentQrScreen>
    with WidgetsBindingObserver {
  late final StudentPaymentRepository _repository;
  late final StudentPaymentSession _session;
  late final StudentPaymentQrCubit _cubit;
  bool _saving = false;

  bool get _showQr => widget.method == StudentPaymentMethod.qrTransfer;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentPaymentRepository.fromDi();
    final purchase = widget.coinPurchase;
    _session = purchase != null
        ? CoinPaymentSession(_repository, purchase)
        : OrderPaymentSession(
            _repository,
            widget.orderId!,
            widget.method.apiValue,
          );
    _cubit = StudentPaymentQrCubit(
      _session,
      clock: widget.clock,
      timerFactory: widget.timerFactory,
    )..started();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // inactive (kéo notification, cuộc gọi) không tính là rời app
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

  String? _payload(StudentPaymentIntent intent) {
    final bank = intent.bankName;
    final account = intent.accountNumber;
    if (bank == null || account == null) return null;
    // QR dùng mã thanh toán (≤ 25 ký tự) như web; nội dung chữ giữ đầy đủ
    return VietQrPayload.build(
      bankName: bank,
      accountNumber: account,
      amount: intent.amount,
      purpose: intent.paymentCode,
    );
  }

  Future<void> _saveQr(String payload) async {
    if (_saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = AppLocalizations.of(context)!.studentPaySaveQrFailed;
    try {
      final data = await QrPainter(
        data: payload,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        gapless: true,
        // QR luôn đen trên trắng để app ngân hàng quét được
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
      ).toImageData(720, format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('empty');
      await widget.qrSaver(data.buffer.asUint8List(), 'vietqr-40study.png');
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmCancel(StudentPaymentQrState state) async {
    final l10n = AppLocalizations.of(context)!;
    final code = state.intent?.order?.orderNumber ?? '';
    final ok = await showPaymentConfirmSheet(
      context,
      title: l10n.studentPayCancelTitle(code).trim(),
      message: l10n.studentPayCancelText,
      cancelLabel: l10n.studentPayKeepOrder,
      confirmLabel: l10n.studentPayCancelOrder,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _cubit.cancelRequested();
  }

  Widget _result(
    StudentPaymentResultOutcome outcome,
    StudentPaymentQrState s,
  ) => StudentPaymentResultScreen(
    outcome: outcome,
    orderId: widget.orderId,
    method: widget.method,
    order: s.intent?.order,
    coins: widget.coinPurchase?.totalCoins,
    amount: s.intent?.amount ?? widget.coinPurchase?.price,
    latePaymentReceived: s.lastCheck?.latePaymentReceived ?? false,
    repository: _repository,
  );

  void _onState(BuildContext context, StudentPaymentQrState state) {
    final outcome = switch (state.status) {
      StudentPaymentQrStatus.success => StudentPaymentResultOutcome.success,
      StudentPaymentQrStatus.processing =>
        StudentPaymentResultOutcome.processing,
      StudentPaymentQrStatus.expired => StudentPaymentResultOutcome.expired,
      StudentPaymentQrStatus.cancelled => StudentPaymentResultOutcome.cancelled,
      StudentPaymentQrStatus.failed => StudentPaymentResultOutcome.failed,
      _ => null,
    };
    if (outcome == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => _result(outcome, state)),
    );
  }

  void _onCancelFailure(BuildContext context, StudentPaymentQrState state) {
    final failure = state.cancelFailure;
    if (failure == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          studentCancelFailureText(AppLocalizations.of(context)!, failure),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<StudentPaymentQrCubit, StudentPaymentQrState>(
            listenWhen: (a, b) => a.status != b.status,
            listener: _onState,
          ),
          BlocListener<StudentPaymentQrCubit, StudentPaymentQrState>(
            listenWhen: (a, b) => a.cancelFailure != b.cancelFailure,
            listener: _onCancelFailure,
          ),
        ],
        child: BlocBuilder<StudentPaymentQrCubit, StudentPaymentQrState>(
          builder: (context, state) {
            final intent = state.intent;
            final payload = intent == null || !_showQr
                ? null
                : _payload(intent);
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.parentPayQrTitle),
                actions: [
                  if (widget.coinPurchase == null)
                    _MoreMenu(
                      canCancel:
                          intent != null &&
                          !state.isFinal &&
                          !state.cancelling &&
                          state.status != StudentPaymentQrStatus.checking &&
                          intent.order?.purchasedByParent != true,
                      onCancel: () => _confirmCancel(state),
                    ),
                ],
              ),
              body: _body(context, state, payload),
              bottomNavigationBar: intent == null || state.isFinal
                  ? null
                  : _Footer(
                      state: state,
                      cubit: _cubit,
                      onSave: payload == null || _saving
                          ? null
                          : () => _saveQr(payload),
                      showSave: payload != null,
                      clock: widget.clock,
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    StudentPaymentQrState state,
    String? payload,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final intent = state.intent;
    if (state.status == StudentPaymentQrStatus.createFailure) {
      return SingleChildScrollView(
        child: AppStateView(
          icon: Icons.qr_code_2_rounded,
          isError: true,
          title: l10n.parentPayQrCreateFailed,
          message: studentCreateFailureText(l10n, state.failure),
          actionLabel: state.canRetryCreate ? l10n.tryAgainButton : null,
          onAction: state.canRetryCreate ? _cubit.createRetried : null,
        ),
      );
    }
    if (intent == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final label = _label(l10n, intent);
    return _PaymentContent(
      state: state,
      intent: intent,
      label: label,
      payload: payload,
      manual: !_showQr,
      clock: widget.clock,
    );
  }

  String _label(AppLocalizations l10n, StudentPaymentIntent intent) {
    final purchase = widget.coinPurchase;
    if (purchase != null) {
      return l10n.studentPayCoinLabel(
        studentCoins(context, purchase.totalCoins),
      );
    }
    final order = intent.order;
    if (order == null || order.orderNumber.isEmpty) return '';
    final count = order.items.length;
    final code = l10n.studentPayOrderLabel(order.orderNumber);
    return count > 0
        ? '$code · ${l10n.studentPayOrderCourses(count.toString())}'
        : code;
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.canCancel, required this.onCancel});

  final bool canCancel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // onSelected chạy sau khi menu đóng → mở sheet an toàn
    return PopupMenuButton<String>(
      key: const Key('student_payment_more'),
      tooltip: l10n.studentPayMore,
      onSelected: (value) {
        if (value == 'orders') openStudentOrders(context);
        if (value == 'cancel') onCancel();
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'orders', child: Text(l10n.studentOrdersTitle)),
        if (canCancel)
          PopupMenuItem(
            key: const Key('student_payment_cancel'),
            value: 'cancel',
            child: Text(l10n.studentPayCancelOrder),
          ),
      ],
    );
  }
}

class _PaymentContent extends StatelessWidget {
  const _PaymentContent({
    required this.state,
    required this.intent,
    required this.label,
    required this.payload,
    required this.manual,
    required this.clock,
  });

  final StudentPaymentQrState state;
  final StudentPaymentIntent intent;
  final String label;
  final String? payload;
  final bool manual;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final account = intent.accountNumber;
    final bankLine = [?intent.bankName, ?intent.accountName].join(' · ');
    final expiresAt = intent.expiresAt;

    final copyRows = [
      if (account != null) ...[
        PaymentCopyRow(
          label: l10n.parentPayQrAccount,
          value: account,
          copyValue: account.replaceAll(RegExp(r'\s'), ''),
        ),
        const Divider(height: 1, thickness: 0.5),
      ],
      PaymentCopyRow(
        label: l10n.parentPayQrAmount,
        value: studentVndPlain(intent.amount),
        copyValue: intent.amount.round().toString(),
      ),
      const Divider(height: 1, thickness: 0.5),
      PaymentCopyRow(
        label: l10n.parentPayQrContent,
        value: intent.content,
        copyValue: intent.content,
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            if (label.isNotEmpty)
              Text(
                label,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            Text(
              studentVnd(intent.amount),
              key: const Key('student_payment_amount'),
              textAlign: TextAlign.center,
              style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (manual) ...[
              _ManualNote(expiresAt: expiresAt, clock: clock),
              const SizedBox(height: AppSpacing.sm),
              if (intent.bankName != null)
                PaymentKvRow(
                  label: l10n.studentPayBank,
                  value: intent.bankName!,
                ),
              if (intent.accountName != null)
                PaymentKvRow(
                  label: l10n.studentPayAccountName,
                  value: intent.accountName!,
                ),
              ...copyRows,
              const SizedBox(height: AppSpacing.lg),
              _StatusLine(state: state),
            ] else ...[
              if (payload != null)
                Center(child: _QrImage(data: payload!))
              else
                Text(
                  l10n.parentPayQrNoQr,
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              if (expiresAt != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _Countdown(expiresAt: expiresAt, clock: clock),
              ],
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
              ...copyRows,
            ],
          ],
        ),
      ),
    );
  }
}

/// Ghi chú chuyển khoản thủ công: nội dung + hạn
class _ManualNote extends StatelessWidget {
  const _ManualNote({required this.expiresAt, required this.clock});

  final DateTime? expiresAt;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 20, color: cs.primary),
        AppSpacing.hGap8,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.studentPayManualNote, style: tt.bodyMedium),
              if (expiresAt != null)
                _Countdown(
                  expiresAt: expiresAt!,
                  clock: clock,
                  align: TextAlign.start,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mã VietQR — khối nổi duy nhất của màn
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
      key: const Key('student_payment_qr_image'),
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
  const _Countdown({
    required this.expiresAt,
    required this.clock,
    this.align = TextAlign.center,
  });

  final DateTime expiresAt;
  final DateTime Function() clock;
  final TextAlign align;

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
    // Sắp hết → cam; hết hẳn → đỏ
    final lateColor = left == Duration.zero
        ? cs.error
        : context.tokens.warningText;
    return Text(
      AppLocalizations.of(context)!.parentPayQrExpiresIn(_format(left)),
      key: const Key('student_payment_countdown'),
      textAlign: widget.align,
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

  final StudentPaymentQrState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final bankDown = state.lastCheck?.bankUnavailable ?? false;
    final failure = state.failure;
    final text = switch (state.status) {
      StudentPaymentQrStatus.checking => l10n.parentPayQrChecking,
      StudentPaymentQrStatus.notFound => l10n.parentPayQrNotFound(
        state.nextCheckDelay?.inSeconds ?? 0,
      ),
      StudentPaymentQrStatus.checkFailure when failure != null =>
        studentCheckFailureText(l10n, failure),
      StudentPaymentQrStatus.exhausted ||
      StudentPaymentQrStatus.checkFailure => l10n.parentPayQrExhausted,
      _ => l10n.parentPayQrWaiting,
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.status == StudentPaymentQrStatus.checking) ...[
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                AppSpacing.hGap8,
              ],
              Flexible(
                child: Text(
                  text,
                  key: const Key('student_payment_status'),
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(
                    color: state.status == StudentPaymentQrStatus.checkFailure
                        ? cs.error
                        : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (bankDown && state.status != StudentPaymentQrStatus.checking) ...[
            AppSpacing.vGap4,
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

class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.cubit,
    required this.onSave,
    required this.showSave,
    required this.clock,
  });

  final StudentPaymentQrState state;
  final StudentPaymentQrCubit cubit;
  final VoidCallback? onSave;
  final bool showSave;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final busy = state.cancelling;
    final button = switch (state.status) {
      StudentPaymentQrStatus.checking => AppButton(
        label: l10n.parentPayQrChecking,
        variant: AppButtonVariant.secondary,
        loading: true,
        onPressed: null,
      ),
      StudentPaymentQrStatus.waiting => AppButton(
        key: const Key('student_payment_confirm'),
        label: l10n.parentPayQrConfirm,
        loading: busy,
        onPressed: busy ? null : cubit.transferConfirmed,
      ),
      _ => _RecheckButton(
        state: state,
        busy: busy,
        clock: clock,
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
      child: Row(
        children: [
          if (showSave && state.status == StudentPaymentQrStatus.waiting) ...[
            IconButton.outlined(
              key: const Key('student_payment_save_qr'),
              tooltip: l10n.studentPaySaveQr,
              onPressed: onSave,
              constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
              icon: const Icon(Icons.download_rounded),
            ),
            AppSpacing.hGap12,
          ],
          Expanded(child: button),
        ],
      ),
    );
  }
}

/// "Kiểm tra lại": chờ đếm ngược khi đang có lượt tự kiểm tra / cooldown
class _RecheckButton extends StatefulWidget {
  const _RecheckButton({
    required this.state,
    required this.busy,
    required this.clock,
    required this.onPressed,
  });

  final StudentPaymentQrState state;
  final bool busy;
  final DateTime Function() clock;
  final VoidCallback onPressed;

  @override
  State<_RecheckButton> createState() => _RecheckButtonState();
}

class _RecheckButtonState extends State<_RecheckButton> {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final at = widget.state.nextCheckAt;
    final left = at?.difference(widget.clock());
    final waiting = left != null && left > Duration.zero;
    final enabled = !widget.busy && widget.state.canRecheck && !waiting;
    final secs = waiting ? (left.inMilliseconds / 1000).ceil() : 0;
    String two(int v) => v.toString().padLeft(2, '0');
    final time = '${two(secs ~/ 60)}:${two(secs % 60)}';
    return AppButton(
      key: const Key('student_payment_recheck'),
      label: waiting ? l10n.studentPayRecheckIn(time) : l10n.parentPayQrRecheck,
      icon: Icons.replay_rounded,
      variant: AppButtonVariant.secondary,
      loading: widget.busy,
      onPressed: enabled ? widget.onPressed : null,
    );
  }
}

/// Lỗi tạo phiên → câu ngắn
String? studentCreateFailureText(AppLocalizations l10n, Failure? failure) {
  if (failure == null) return null;
  return switch (failure.code) {
    'ERR_PAYMENT_VERIFYING' => l10n.studentPayVerifying,
    'COURSE_NOT_FOR_SALE' => l10n.studentPayNotForSale,
    'VOUCHER_FIRST_ORDER_ONLY' => l10n.studentPayVoucherFirstOrder,
    'ERR_ORDER_NOT_PAYABLE' ||
    'ERR_NOT_FOUND' ||
    'ERR_PARENT_CANNOT_PURCHASE' ||
    'ERR_VALIDATION' => l10n.parentPayQrNotPayable,
    _ => studentPaymentFailureText(l10n, failure),
  };
}
