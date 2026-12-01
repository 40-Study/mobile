import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('parentMessagesFailureText', () {
    final vi = lookupAppLocalizations(const Locale('vi'));

    test('should use parent message for not-allowed', () {
      expect(
        parentMessagesFailureText(
          vi,
          const ServerFailure(
            code: conversationNotAllowedCode,
            statusCode: 403,
          ),
        ),
        vi.parentP5MsgNotAllowed,
      );
    });

    test('should fall back to shared messages text for other errors', () {
      expect(
        parentMessagesFailureText(
          vi,
          const ServerFailure(code: conversationBlockedCode, statusCode: 403),
        ),
        vi.studentMsgBlocked,
      );
    });
  });
}
