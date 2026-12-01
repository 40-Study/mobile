import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

import 'widgets/transaction_detail_card.dart';
import 'widgets/transaction_status_header.dart';

class PaymentTransactionResultScreen extends StatefulWidget {
  const PaymentTransactionResultScreen({
    super.key,
    required this.initialResult,
    this.repository,
    this.onReturnToPaymentHome,
    this.onRetryPayment,
    this.onViewReceipt,
  });

  final PaymentTransactionResult initialResult;
  final ParentPaymentRepository? repository;
  final VoidCallback? onReturnToPaymentHome;
  final VoidCallback? onRetryPayment;
  final void Function(String transactionId)? onViewReceipt;

  @override
  State<PaymentTransactionResultScreen> createState() =>
      _PaymentTransactionResultScreenState();
}

class _PaymentTransactionResultScreenState
    extends State<PaymentTransactionResultScreen> {
  late final ParentPaymentRepository _repository;
  late PaymentTransactionResult _currentResult;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ParentPaymentRepositoryImpl();
    _currentResult = widget.initialResult;
  }

  Future<void> _handleCheckStatus() async {
    // Prevent duplicate check request
    if (_isChecking) return;
    setState(() => _isChecking = true);
    try {
      final updated = await _repository.checkPaymentStatus(
        _currentResult.transactionId,
      );
      if (!mounted) return;
      // Chỉ cập nhật status từ response, giữ thông tin giao dịch gốc
      final prev = _currentResult;
      setState(() {
        _currentResult = PaymentTransactionResult(
          transactionId: prev.transactionId,
          invoiceId: prev.invoiceId,
          amount: prev.amount,
          status: updated.status,
          statusTitle: updated.statusTitle,
          message: updated.message,
          paymentMethod: prev.paymentMethod,
          timestamp: updated.timestamp,
          idempotencyKey: prev.idempotencyKey,
          receiptPdfUrl: updated.receiptPdfUrl,
          errorMessage: updated.errorMessage,
          vatInfo: prev.vatInfo,
          isDemo: prev.isDemo || updated.isDemo,
        );
        _isChecking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cập nhật trạng thái: ${_currentResult.statusTitle}'),
        ),
      );
    } catch (e) {
      // Tránh loading mãi khi check status lỗi
      if (!mounted) return;
      setState(() => _isChecking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is PaymentUnavailableException
                ? '$e'
                : 'Không kiểm tra được trạng thái giao dịch.',
          ),
        ),
      );
    }
  }

  void _handleContactSupport() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tổng đài Đối soát Giao dịch',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mã giao dịch đối soát: ${_currentResult.transactionId}\n'
                  'Mã Idempotency: ${_currentResult.idempotencyKey}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.phone_rounded, color: Color(0xFF1D4ED8)),
                  ),
                  title: const Text('Hotline Kế toán & Đối soát'),
                  subtitle: const Text('1900 6868 (Phím 1) — 24/7'),
                  onTap: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );
    final status = _currentResult.status;

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        backgroundColor: surfaceBg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        automaticallyImplyLeading: false,
        title: const Text(
          'Kết quả giao dịch',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              if (_currentResult.isDemo) ...[
                _buildDemoBanner(),
                const SizedBox(height: 16),
              ],

              // 1. Icon & Tiêu đề trạng thái kết quả
              TransactionStatusHeader(
                status: status,
                title: _currentResult.statusTitle,
                message: _currentResult.message,
              ),

              const SizedBox(height: 24),

              // 2. Thẻ chi tiết giao dịch
              TransactionDetailCard(result: _currentResult),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(
            top: BorderSide(
              color: cs.outlineVariant.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cụm nút hành động theo từng trạng thái cụ thể
            if (status == PaymentTransactionStatus.success) ...[
              // Demo không có biên lai thật
              if (!_currentResult.isDemo) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    // Không có handler xem biên lai thì disable, không báo giả
                    onPressed: widget.onViewReceipt == null
                        ? null
                        : () => widget.onViewReceipt!(
                            _currentResult.transactionId,
                          ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF15803D),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.parentPaymentViewEReceipt,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    if (widget.onReturnToPaymentHome != null) {
                      widget.onReturnToPaymentHome!();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Về trang Học phí',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ] else if (status == PaymentTransactionStatus.failed) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (widget.onRetryPayment != null) {
                      widget.onRetryPayment!();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Thử lại thanh toán (Attempt mới)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Đổi phương thức thanh toán',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ] else if (status == PaymentTransactionStatus.pending) ...[
              // QUY TẮC BẢO TOÀN IDEMPOTENCY: KHÔNG CÓ NÚT THỬ LẠI KHI PENDING!
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isChecking ? null : _handleCheckStatus,
                  icon: _isChecking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text(
                    'Kiểm tra lại trạng thái',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    if (widget.onReturnToPaymentHome != null) {
                      widget.onReturnToPaymentHome!();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Về trang Học phí',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Trạng thái Unknown / Timeout
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isChecking ? null : _handleCheckStatus,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text(
                    'Kiểm tra lại trạng thái',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF475569),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _handleContactSupport,
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: const Text(
                    'Liên hệ hỗ trợ đối soát',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Text(
        AppLocalizations.of(context)!.parentPaymentResultDemoBanner,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFFC2410C),
        ),
      ),
    );
  }
}
