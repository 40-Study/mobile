import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Nhãn demo để không nhầm dữ liệu mẫu với dữ liệu thật của con.
class ParentPreviewDataBanner extends StatelessWidget {
  const ParentPreviewDataBanner({
    super.key,
    this.message,
    this.margin = EdgeInsets.zero,
  });

  /// null → dùng thông báo demo mặc định theo locale.
  final String? message;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.science_outlined,
            size: 16,
            color: Color(0xFFC2410C),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message ?? AppLocalizations.of(context)!.parentPreviewDataDefault,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFC2410C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
