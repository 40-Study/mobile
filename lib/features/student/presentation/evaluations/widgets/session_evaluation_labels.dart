import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Nhãn mức (band) 1–2 từ, dùng chung cho học viên và phụ huynh.
String sessionEvaluationBandLabel(
  AppLocalizations l10n,
  SessionEvaluationBand band,
) => switch (band) {
  SessionEvaluationBand.excellent => l10n.studentEvalBandExcellent,
  SessionEvaluationBand.good => l10n.studentEvalBandGood,
  SessionEvaluationBand.average => l10n.studentEvalBandAverage,
  SessionEvaluationBand.needsAttention => l10n.studentEvalBandNeedsAttention,
  SessionEvaluationBand.unknown => '',
};

AchTone sessionEvaluationBandTone(SessionEvaluationBand band) => switch (band) {
  SessionEvaluationBand.excellent ||
  SessionEvaluationBand.good => AchTone.success,
  SessionEvaluationBand.average => AchTone.primary,
  SessionEvaluationBand.needsAttention => AchTone.warning,
  SessionEvaluationBand.unknown => AchTone.neutral,
};

/// Chip mức nhỏ; ẩn khi backend trả band lạ.
class SessionEvaluationBandChip extends StatelessWidget {
  const SessionEvaluationBandChip(this.band, {super.key});

  final SessionEvaluationBand band;

  @override
  Widget build(BuildContext context) {
    final label = sessionEvaluationBandLabel(
      AppLocalizations.of(context)!,
      band,
    );
    if (label.isEmpty) return const SizedBox.shrink();
    return ToneChip(label: label, tone: sessionEvaluationBandTone(band));
  }
}

/// "Video · 42 phút" / "Livestream · 90 phút".
String sessionEvaluationKindLabel(
  AppLocalizations l10n,
  SessionEvaluationItem item,
) {
  final source = switch (item.source) {
    SessionEvaluationSource.video => l10n.studentEvalSourceVideo,
    SessionEvaluationSource.live => l10n.studentEvalSourceLive,
    SessionEvaluationSource.unknown => '',
  };
  final minutes = (item.durationSeconds / 60).round();
  final duration = minutes > 0 ? l10n.studentEvalMinutes(minutes) : '';
  return [source, duration].where((s) => s.isNotEmpty).join(' · ');
}

String sessionEvaluationFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  if (failure is UnauthorizedFailure) return l10n.studentSessionExpired;
  if (failure is ServerFailure && failure.statusCode == 404) {
    return l10n.studentEvalNotFound;
  }
  return l10n.errorUnknown;
}
