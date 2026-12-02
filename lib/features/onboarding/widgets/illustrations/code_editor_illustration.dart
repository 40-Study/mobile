import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

import 'illustration_motion.dart';

/// Trang 2: code editor, dòng code chạy ra như đang gõ, tia sét loé.
class CodeEditorIllustration extends StatefulWidget {
  const CodeEditorIllustration({super.key, required this.isActive});

  final bool isActive;

  @override
  State<CodeEditorIllustration> createState() => _CodeEditorIllustrationState();
}

class _CodeEditorIllustrationState extends State<CodeEditorIllustration>
    with TickerProviderStateMixin, IllustrationMotion {
  @override
  Duration get introDuration => const Duration(milliseconds: 1300);

  @override
  bool get isActive => widget.isActive;

  // Độ dài từng dòng code (tỉ lệ bề ngang)
  static const _lines = [0.42, 0.86, 0.64, 0.74];

  @override
  void didUpdateWidget(CodeEditorIllustration old) {
    super.didUpdateWidget(old);
    syncActive(old.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final ink = cs.onPrimary;

    return SizedBox(
      width: 290,
      height: 260,
      child: AnimatedBuilder(
        animation: intro,
        builder: (context, _) {
          final side = phase(0.2, 0.55);
          final boltT = phase(0.85, 1.0);
          // Loé: mờ đi rồi phóng to nhẹ
          final bolt = 1 - math.sin(boltT * math.pi) * 0.6;
          final boltScale = 1 + math.sin(boltT * math.pi) * 0.3;
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(child: RadialDotsBackdrop(size: 290)),
              Positioned(
                left: 52,
                top: 26,
                child: Container(
                  width: 180,
                  height: 128,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppRadius.xl - 4),
                  ),
                ),
              ),
              Positioned(
                left: 80,
                top: 58,
                child: Container(
                  width: 190,
                  height: 146,
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(AppRadius.xl - 4),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.primaryLip,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            _Dot(color: ink.withValues(alpha: 0.7)),
                            const SizedBox(width: 4),
                          ],
                          const Spacer(),
                          Opacity(
                            opacity: bolt,
                            child: Transform.scale(
                              scale: boltScale,
                              child: Icon(Icons.bolt, color: ink, size: 18),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      for (var i = 0; i < _lines.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Row(
                            children: [
                              _Bar(
                                width: 14,
                                color: ink.withValues(alpha: 0.85),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    // Gõ lần lượt từng dòng
                                    widthFactor:
                                        _lines[i] *
                                        phase(0.35 + i * 0.12, 0.55 + i * 0.12),
                                    child: _Bar(
                                      color: ink.withValues(alpha: 0.55),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Container(
                        height: 20,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(AppRadius.sm - 1),
                        ),
                        child: _Bar(
                          width: 64,
                          color: ink.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                top: 92,
                child: Opacity(
                  opacity: side,
                  child: Transform.translate(
                    offset: Offset(-16 * (1 - side), 0),
                    child: Transform.rotate(
                      angle: -0.07,
                      child: Container(
                        width: 66,
                        height: 100,
                        padding: const EdgeInsets.all(AppSpacing.sm + 2),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadius.md + 2),
                          boxShadow: [
                            BoxShadow(
                              color: cs.outlineVariant,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.terminal, size: 20, color: cs.primary),
                            const SizedBox(height: AppSpacing.sm),
                            _Bar(color: cs.primary),
                            const SizedBox(height: 6),
                            FractionallySizedBox(
                              widthFactor: 0.8,
                              child: _Bar(color: tokens.streak),
                            ),
                            const SizedBox(height: 6),
                            FractionallySizedBox(
                              widthFactor: 0.6,
                              child: _Bar(color: tokens.success),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, this.width});

  final Color color;
  final double? width;

  @override
  Widget build(BuildContext context) => Container(
    width: width ?? double.infinity,
    height: 5,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(5),
    ),
  );
}
