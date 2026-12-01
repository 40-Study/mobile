import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Map [Failure] của tin nhắn sang câu l10n.
String messagesFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      UnauthorizedFailure() => l10n.studentSessionExpired,
      ServerFailure(code: conversationBlockedCode) => l10n.studentMsgBlocked,
      ServerFailure(code: conversationNotAllowedCode) =>
        l10n.studentMsgNotAllowed,
      ServerFailure(code: AttachmentErrorCodes.tooLarge) ||
      ServerFailure(statusCode: 413) => l10n.studentMsgAttachTooLarge,
      ServerFailure(code: AttachmentErrorCodes.typeNotAllowed) =>
        l10n.studentMsgAttachTypeNotAllowed,
      ServerFailure(code: AttachmentErrorCodes.fileRequired) =>
        l10n.studentMsgAttachUnreadable,
      ServerFailure(code: AttachmentErrorCodes.notFound) =>
        l10n.studentMsgAttachGone,
      ServerFailure(code: AttachmentErrorCodes.alreadyUsed) =>
        l10n.studentMsgAttachUsed,
      ServerFailure(code: AttachmentErrorCodes.tooMany) =>
        l10n.studentMsgAttachTooMany,
      ServerFailure(code: AttachmentErrorCodes.unavailable) =>
        l10n.studentMsgAttachUnavailable,
      ServerFailure(code: AttachmentErrorCodes.openFailed) =>
        l10n.studentMsgAttachOpenFailed,
      ServerFailure(statusCode: 404) => l10n.studentMsgNotFound,
      _ => l10n.errorUnknown,
    };
