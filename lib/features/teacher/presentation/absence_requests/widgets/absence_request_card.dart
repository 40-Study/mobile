import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_absence_request_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

/// Card hiển thị đơn xin vắng
class AbsenceRequestCard extends StatelessWidget {
  const AbsenceRequestCard({
    super.key,
    required this.request,
    this.onApprove,
    this.onReject,
    this.isLoading = false,
  });

  final AbsenceRequest request;
  final VoidCallback? onApprove;
  final Future<void> Function(String? note)? onReject;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Material(
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderLg,
        side: BorderSide(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: student name + status badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.studentName,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                TeacherStatusBadge.fromString(
                  request.status,
                  label: _statusLabel(request.status),
                ),
              ],
            ),
            AppSpacing.vGap8,

            // Class name
            _InfoRow(
              icon: Icons.class_outlined,
              text: request.className,
            ),

            // Session date + time
            _InfoRow(
              icon: Icons.schedule_outlined,
              text: '${dateFormat.format(request.sessionDate)} | '
                  '${request.startTime} - ${request.endTime}',
            ),

            // Reason
            if (request.reason.isNotEmpty) ...[
              AppSpacing.vGap8,
              Text(
                'Lý do: ${request.reason}',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // Review note (nếu đã xử lý)
            if (request.reviewNote != null &&
                request.reviewNote!.isNotEmpty) ...[
              AppSpacing.vGap8,
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: AppRadius.borderSm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.comment_outlined,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.reviewNote!,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Action buttons (only for pending)
            if (request.isPending && !isLoading) ...[
              AppSpacing.vGap12,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _showRejectDialog(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.error,
                      side: BorderSide(color: cs.error),
                    ),
                    child: const Text('Từ chối'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: onApprove,
                    child: const Text('Duyệt'),
                  ),
                ],
              ),
            ],

            // Loading indicator
            if (isLoading) ...[
              AppSpacing.vGap12,
              const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
        'pending' => 'Chờ duyệt',
        'approved' => 'Đã cho phép',
        'rejected' => 'Bị từ chối',
        'cancelled' => 'Đã huỷ',
        _ => status,
      };

  Future<void> _showRejectDialog(BuildContext context) async {
    final noteController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Từ chối đơn xin vắng'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Ghi chú (không bắt buộc)',
            hintText: 'Nhập lý do từ chối...',
            counterText: '',
          ),
          maxLines: 3,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Từ chối'),
          ),
        ],
      ),
    );

    if (result == true && onReject != null) {
      final note = noteController.text.trim();
      await onReject!(note.isNotEmpty ? note : null);
    }
    noteController.dispose();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
