import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Trạng thái một mốc trên [DayTimeline].
enum DayTimelineState { done, live, upcoming }

/// Một mốc trong ngày: giờ bên trái, chấm trên trục, nội dung bên phải.
class DayTimelineEntry {
  const DayTimelineEntry({
    required this.time,
    required this.state,
    required this.child,
  });

  /// Giờ bắt đầu, ví dụ "09:00". Chuỗi rỗng thì để trống cột giờ.
  final String time;
  final DayTimelineState state;

  /// Nội dung mốc. Mốc `live` thường là thẻ có nút (Điểm danh, Vào lớp…).
  final Widget child;
}

/// Dòng thời gian trong ngày dùng ở trang chủ 3 vai trò.
///
/// Cột giờ rộng 48, trục 20, nội dung co giãn. Mốc đã xong mờ đi,
/// mốc đang diễn ra có chấm viền màu nhấn và giờ đậm.
class DayTimeline extends StatelessWidget {
  const DayTimeline({super.key, required this.entries, this.accent});

  final List<DayTimelineEntry> entries;

  /// Màu nhấn của mốc đang diễn ra; mặc định `colorScheme.primary`.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final palette = context.learningPalette;
    final accentColor = accent ?? cs.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 48,
                  child: Text(
                    entries[i].time,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: tt.labelLarge?.copyWith(
                      fontWeight: entries[i].state == DayTimelineState.live
                          ? FontWeight.w800
                          : FontWeight.w700,
                      color: entries[i].state == DayTimelineState.live
                          ? accentColor
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      _Dot(
                        state: entries[i].state,
                        accent: accentColor,
                        done: palette.success,
                        idle: cs.outlineVariant,
                        idleBorder: cs.onSurfaceVariant.withValues(alpha: .4),
                      ),
                      if (i < entries.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.only(top: 4),
                            color: cs.onSurfaceVariant.withValues(alpha: .25),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < entries.length - 1 ? AppSpacing.lg + 4 : 0,
                    ),
                    child: entries[i].child,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.state,
    required this.accent,
    required this.done,
    required this.idle,
    required this.idleBorder,
  });

  final DayTimelineState state;
  final Color accent;
  final Color done;
  final Color idle;
  final Color idleBorder;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          DayTimelineState.done => done,
          DayTimelineState.live => surface,
          DayTimelineState.upcoming => Colors.transparent,
        },
        border: switch (state) {
          DayTimelineState.done => null,
          DayTimelineState.live => Border.all(color: accent, width: 3),
          DayTimelineState.upcoming => Border.all(color: idleBorder, width: 2),
        },
      ),
    );
  }
}

/// Khung thẻ cho mốc đang diễn ra: viền màu nhấn, nhãn trạng thái, nút chính.
class DayTimelineLiveCard extends StatelessWidget {
  const DayTimelineLiveCard({
    super.key,
    required this.status,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.accent,
  });

  /// Ví dụ "ĐANG DIỄN RA · đến 15:30".
  final String status;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = accent ?? cs.primary;
    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                status,
                style: tt.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              if (actionLabel != null) ...[
                const SizedBox(height: AppSpacing.sm + 2),
                FilledButton(
                  key: const Key('day_timeline_live_action'),
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Nội dung gọn cho mốc đã xong hoặc sắp tới.
class DayTimelineRow extends StatelessWidget {
  const DayTimelineRow({
    super.key,
    this.overline,
    required this.title,
    this.subtitle,
    this.trailing,
    this.muted = false,
    this.onTap,
  });

  /// Dòng nhỏ phía trên, ví dụ tên con ở trang phụ huynh.
  final String? overline;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Mốc đã xong: chữ mờ.
  final bool muted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final main = muted ? cs.onSurfaceVariant : cs.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null)
                  Text(
                    overline!,
                    style: tt.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(
                  title,
                  style: tt.bodyLarge?.copyWith(
                    color: main,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
