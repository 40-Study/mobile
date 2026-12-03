import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/video_upload_controller.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_video_upload_screen.dart';
import 'package:study/l10n/app_localizations_vi.dart';

void main() {
  final l10n = AppLocalizationsVi();

  group('teacherExerciseTimeLimitError', () {
    test('should accept only 1..20 seconds like the backend', () {
      expect(teacherExerciseTimeLimitError('1', l10n: l10n), isNull);
      expect(teacherExerciseTimeLimitError('20', l10n: l10n), isNull);
      expect(teacherExerciseTimeLimitError('0', l10n: l10n), isNotNull);
      expect(
        teacherExerciseTimeLimitError('21', l10n: l10n),
        'Nhập số nguyên từ 1 đến 20 giây',
      );
    });
  });

  group('teacherExerciseMemoryLimitError', () {
    test('should accept only 64..1500 MB like the backend', () {
      expect(teacherExerciseMemoryLimitError('64', l10n: l10n), isNull);
      expect(teacherExerciseMemoryLimitError('1500', l10n: l10n), isNull);
      expect(teacherExerciseMemoryLimitError('32', l10n: l10n), isNotNull);
      expect(teacherExerciseMemoryLimitError('2048', l10n: l10n), isNotNull);
      expect(teacherExerciseMemoryLimitError('abc', l10n: l10n), isNotNull);
    });
  });

  group('teacherCoursePriceLabel', () {
    test('should show free courses as free even when money is hidden', () {
      expect(
        teacherCoursePriceLabel({'price': 0}, hidden: true, l10n: l10n),
        'Miễn phí',
      );
      expect(
        teacherCoursePriceLabel(
          {'price': 99000, 'is_free': true},
          hidden: true,
          l10n: l10n,
        ),
        'Miễn phí',
      );
    });

    test('should mask paid prices while hidden', () {
      expect(
        teacherCoursePriceLabel({'price': 99000}, hidden: true, l10n: l10n),
        '•••••• đ',
      );
      expect(
        teacherCoursePriceLabel({'price': 99000}, hidden: false, l10n: l10n),
        contains('99'),
      );
    });
  });

  group('TeacherVideoUploadController', () {
    test('uploadIdOf should read the model id when upload_id is absent', () {
      expect(TeacherVideoUploadController.uploadIdOf({'id': 'u1'}), 'u1');
      expect(
        TeacherVideoUploadController.uploadIdOf({'upload_id': 'u2'}),
        'u2',
      );
      expect(TeacherVideoUploadController.uploadIdOf({}), isNull);
    });
  });

  group('teacherVideoUploadStatusLabel', () {
    test('should label incomplete uploads by their real status', () {
      expect(
        teacherVideoUploadStatusLabel({'status': 'initialized'}, l10n),
        'Chưa tải',
      );
      expect(
        teacherVideoUploadStatusLabel({
          'status': 'uploading',
          'progress': 42.4,
        }, l10n),
        'Tải dở 42%',
      );
      expect(
        teacherVideoUploadStatusLabel({'status': 'processing'}, l10n),
        l10n.teacherVideoProcessing,
      );
    });
  });
}
