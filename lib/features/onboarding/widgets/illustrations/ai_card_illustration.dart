import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'dot_matrix_logo.dart';
import 'illustration_motion.dart';

/// Trang 1: thẻ AI với logo X dạng chấm ghép dần, badge AI Engine nhấp nháy.
class AiCardIllustration extends StatefulWidget {
  const AiCardIllustration({super.key, required this.isActive});

  final bool isActive;

  @override
  State<AiCardIllustration> createState() => _AiCardIllustrationState();
}

class _AiCardIllustrationState extends State<AiCardIllustration>
    with TickerProviderStateMixin, IllustrationMotion {
  @override
  Duration get introDuration => const Duration(milliseconds: 1300);

  @override
  Duration get loopDuration => const Duration(milliseconds: 1800);

  @override
  bool get isActive => widget.isActive;

  @override
  void didUpdateWidget(AiCardIllustration old) {
    super.didUpdateWidget(old);
    syncActive(old.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: 280,
      height: 260,
      child: AnimatedBuilder(
        animation: Listenable.merge([intro, loop]),
        builder: (context, _) {
          final badge = phase(0.6, 0.95, Curves.easeOutBack);
          // Vòng sáng quanh chấm live, lặp khi trang active
          final pulse = math.sin(loop.value * math.pi);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const RadialDotsBackdrop(size: 280),
              Transform.rotate(
                angle: -0.1,
                child: Container(
                  width: 156,
                  height: 156,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.primaryLip,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 104,
                        height: 86,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadius.md + 2),
                        ),
                        alignment: Alignment.center,
                        child: DotMatrixLogo(
                          size: 64,
                          dotColor: cs.onSurface,
                          animated: true,
                          animationProgress: phase(0.1, 0.85, Curves.linear),
                        ),
                      ),
                      Positioned(
                        right: 14,
                        bottom: 12,
                        child: _MiniDots(
                          color: cs.onPrimary.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 6,
                top: 34,
                child: Opacity(
                  opacity: badge.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(12 * (1 - badge), 0),
                    child: Transform.rotate(
                      angle: 0.1,
                      child: IllustrationPill(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: tokens.success,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: tokens.success.withValues(
                                      alpha: 0.35 * pulse,
                                    ),
                                    spreadRadius: 5 * pulse,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.onboardingAiEngine),
                                Text(
                                  l10n.onboardingAiEngineActive,
                                  style: TextStyle(color: tokens.success),
                                ),
                              ],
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

class _MiniDots extends StatelessWidget {
  const _MiniDots({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 27,
      height: 14,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: List.generate(
          6,
          (_) => Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
