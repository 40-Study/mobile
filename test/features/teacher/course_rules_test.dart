import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/video_upload_rules.dart';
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

  group('teacherVideoUploadId', () {
    test('should read the model id when upload_id is absent', () {
      expect(teacherVideoUploadId({'id': 'u1'}), 'u1');
      expect(teacherVideoUploadId({'upload_id': 'u2'}), 'u2');
      expect(teacherVideoUploadId(<String, dynamic>{}), isNull);
      expect(teacherVideoUploadId({'id': ''}), isNull);
    });
  });

  group('teacherIsLocalStorageHost', () {
    test('should accept loopback and private LAN IPv4 only', () {
      for (final host in [
        'localhost',
        '127.0.0.1',
        '::1',
        '10.0.0.5',
        '192.168.1.20',
        '172.16.0.1',
        '172.31.255.255',
      ]) {
        expect(teacherIsLocalStorageHost(host), isTrue, reason: host);
      }
      for (final host in [
        'storage.example.com',
        '8.8.8.8',
        '172.32.0.1',
        '172.15.0.1',
        '192.169.0.1',
        'fe80::1',
      ]) {
        expect(teacherIsLocalStorageHost(host), isFalse, reason: host);
      }
    });
  });

  group('teacherVideoStorageUrlAllowed', () {
    test('should allow https always and http only for local dev hosts', () {
      final https = Uri.parse('https://storage.example.com/x');
      final lan = Uri.parse('http://192.168.1.20:9000/x');
      final public = Uri.parse('http://storage.example.com/x');
      expect(teacherVideoStorageUrlAllowed(https, release: true), isTrue);
      expect(teacherVideoStorageUrlAllowed(lan, release: false), isTrue);
      expect(teacherVideoStorageUrlAllowed(lan, release: true), isFalse);
      expect(teacherVideoStorageUrlAllowed(public, release: false), isFalse);
    });
  });

  group('teacherVideoContentType', () {
    test('should map known video extensions and default to mp4', () {
      expect(teacherVideoContentType('a.MOV'), 'video/quicktime');
      expect(teacherVideoContentType('a.webm'), 'video/webm');
      expect(teacherVideoContentType('a.m4v'), 'video/x-m4v');
      expect(teacherVideoContentType('a.mp4'), 'video/mp4');
      expect(teacherVideoContentType('noext'), 'video/mp4');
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
