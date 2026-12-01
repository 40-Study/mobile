import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));

  group('studentLiveFailureText', () {
    test('should map join codes to dedicated messages', () {
      expect(
        studentLiveFailureText(
          vi,
          const ServerFailure(code: StudentLiveErrorCodes.notStarted),
        ),
        vi.studentLiveErrorNotStarted,
      );
      expect(
        studentLiveFailureText(
          vi,
          const ServerFailure(code: StudentLiveErrorCodes.cancelled),
        ),
        vi.studentLiveErrorCancelled,
      );
    });

    test('should not retry cancelled but allow retry when not started', () {
      expect(
        studentLiveFailureRetryable(
          const ServerFailure(code: StudentLiveErrorCodes.cancelled),
        ),
        isFalse,
      );
      expect(
        studentLiveFailureRetryable(
          const ServerFailure(code: StudentLiveErrorCodes.notStarted),
        ),
        isTrue,
      );
      // Phòng đầy: vẫn cho thử lại (người đang có mặt vào lại được)
      expect(
        studentLiveFailureRetryable(
          const ServerFailure(code: StudentLiveErrorCodes.full),
        ),
        isTrue,
      );
    });
  });
}
