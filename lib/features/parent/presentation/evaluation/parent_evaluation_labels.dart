import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';

/// Vạch/chữ theo mức rủi ro: cao đỏ, trung bình cam, thấp xanh.
ParentTone parentEvalRiskTone(ParentEvalRisk risk) => switch (risk) {
  ParentEvalRisk.high => ParentTone.danger,
  ParentEvalRisk.medium => ParentTone.warning,
  ParentEvalRisk.low => ParentTone.success,
  ParentEvalRisk.unknown => ParentTone.neutral,
};

/// Nhãn đuôi dòng: "Rủi ro cao" / "Trung bình" / "Thấp".
String parentEvalRiskLabel(AppLocalizations l10n, ParentEvalRisk risk) =>
    switch (risk) {
      ParentEvalRisk.high => l10n.parentEvalRiskHigh,
      ParentEvalRisk.medium => l10n.parentEvalRiskMedium,
      ParentEvalRisk.low => l10n.parentEvalRiskLow,
      ParentEvalRisk.unknown => '—',
    };

/// Giá trị ngắn trong khối tóm tắt: "Cao" / "TB" / "Thấp".
String parentEvalRiskShort(AppLocalizations l10n, ParentEvalRisk risk) =>
    switch (risk) {
      ParentEvalRisk.high => l10n.parentEvalRiskShortHigh,
      ParentEvalRisk.medium => l10n.parentEvalRiskShortMedium,
      ParentEvalRisk.low => l10n.parentEvalRiskLow,
      ParentEvalRisk.unknown => '—',
    };

String parentEvalSourceLabel(AppLocalizations l10n, ParentEvalSource s) =>
    switch (s) {
      ParentEvalSource.live => l10n.parentEvalSourceLive,
      _ => l10n.parentEvalSourceVideo,
    };

final _day = DateFormat('dd/MM');
final _dayTime = DateFormat('HH:mm dd/MM');

String parentEvalDay(DateTime d) => _day.format(d);

String parentEvalDayTime(DateTime d) => _dayTime.format(d);

/// Câu lỗi cho màn đánh giá; không hiện message thô của backend.
String parentEvalFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      ServerFailure(:final code) when code == 'ERR_NOTE_TOO_LONG' =>
        l10n.parentEvalNoteTooLong(500),
      ServerFailure(:final code)
          when code == 'EVAL_REGENERATE_COOLDOWN' || code == 'RATE_LIMITED' =>
        l10n.parentEvalRegenerateLimited,
      ServerFailure(:final statusCode) when statusCode == 429 =>
        l10n.parentEvalRegenerateLimited,
      ServerFailure(:final statusCode) when statusCode == 404 =>
        l10n.parentEvalNotFound,
      _ => childRecordsFailureText(l10n, failure),
    };
