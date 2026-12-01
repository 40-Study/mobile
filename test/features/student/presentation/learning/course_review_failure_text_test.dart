import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_reviews_tab.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('courseReviewFailureText', () {
    final vi = lookupAppLocalizations(const Locale('vi'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('should map 403 OWN_COURSE by code, not message', () {
      const failure = ServerFailure(
        statusCode: 403,
        code: 'OWN_COURSE',
        message: 'Bạn cần đăng ký khoá học này mới đánh giá được',
      );
      expect(courseReviewFailureText(vi, failure), vi.studentReviewOwnCourse);
      expect(courseReviewFailureText(en, failure), en.studentReviewOwnCourse);
    });

    test('should map 403 NOT_ENROLLED by code', () {
      const failure = ServerFailure(statusCode: 403, code: 'NOT_ENROLLED');
      expect(
        courseReviewFailureText(vi, failure),
        vi.studentReviewNeedEnrollment,
      );
    });

    test('should keep generic text for 403 without known code', () {
      const failure = ServerFailure(statusCode: 403);
      expect(courseReviewFailureText(vi, failure), vi.studentReviewNotEnrolled);
      expect(
        courseReviewFailureText(vi, const ServerFailure(statusCode: 409)),
        vi.studentReviewAlreadyReviewed,
      );
    });
  });
}
