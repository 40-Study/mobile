import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

/// Seam lưu/mở biên lai — test truyền fake
typedef ReceiptSaver = Future<void> Function(Uint8List bytes, String fileName);

/// Ghi PDF vào thư mục tạm rồi mở share sheet của hệ điều hành
Future<void> shareReceiptPdf(Uint8List bytes, String fileName) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]),
  );
}

/// Nút "Tải biên lai": GET receipt → lưu/chia sẻ; lỗi → snackbar
class ReceiptButton extends StatefulWidget {
  const ReceiptButton({
    super.key,
    required this.order,
    required this.repository,
    this.saver = shareReceiptPdf,
    this.variant = AppButtonVariant.secondary,
  });

  final ParentChildOrder order;
  final ParentPaymentRepository repository;
  final ReceiptSaver saver;
  final AppButtonVariant variant;

  @override
  State<ReceiptButton> createState() => _ReceiptButtonState();
}

class _ReceiptButtonState extends State<ReceiptButton> {
  bool _busy = false;

  Future<void> _download() async {
    // Prevent duplicate request khi đang tải
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = AppLocalizations.of(context)!;
    var failedText = l10n.parentPayReceiptFailed;
    var ok = false;
    final result = await widget.repository.getReceipt(
      widget.order.childId,
      widget.order.id,
    );
    // Đơn chưa thanh toán xong / đã hoàn tiền → chưa có biên lai
    if (result.errorOrNull case ServerFailure(
      code: 'ERR_RECEIPT_NOT_AVAILABLE',
    )) {
      failedText = l10n.parentPayReceiptNotAvailable;
    }
    final bytes = result.valueOrNull;
    if (bytes != null) {
      try {
        await widget.saver(bytes, 'bien-lai-${widget.order.orderNumber}.pdf');
        ok = true;
      } catch (_) {
        ok = false;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) messenger?.showSnackBar(SnackBar(content: Text(failedText)));
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      key: const Key('parent_payment_receipt_button'),
      label: AppLocalizations.of(context)!.parentPayDownloadReceipt,
      icon: Icons.download_rounded,
      variant: widget.variant,
      loading: _busy,
      onPressed: _download,
    );
  }
}
