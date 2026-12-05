import 'package:study/core/error/failures.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/presentation/ai/ai_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

/// Câu lỗi của hỏi đáp live: mã riêng study-assist trước, còn lại như chat AI.
String liveAiFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is ServerFailure) {
    switch (failure.code) {
      case LiveAiErrorCodes.hostOnly || LiveAiErrorCodes.teacherOnly:
        return l10n.liveAiHostOnly;
      case LiveAiErrorCodes.busy:
        return l10n.liveAiBusy;
    }
    // 400 khác (độ dài câu hỏi, học liệu quá dài): câu của server cụ thể hơn
    if (failure.statusCode == 400) {
      final message = failure.message;
      return message != null && message.isNotEmpty
          ? message
          : l10n.liveAiQuestionInvalid;
    }
  }
  if (aiErrorKindOf(failure) == AiErrorKind.invalidRequest) {
    return l10n.liveAiQuestionInvalid;
  }
  return aiFailureText(l10n, failure);
}
