import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/course_model.dart';

void main() {
  group('LessonModel', () {
    test('should parse minimal lesson with defaults', () {
      final lesson = LessonModel.fromJson({'id': 'l1', 'title': 'Bài 1'});
      expect(lesson.contents, isNull);
      expect(lesson.progress, isNull);
      expect(lesson.isMandatory, isTrue);
      expect(lesson.durationMinutes, 0);
    });

    test('should parse contents and progress from lesson detail', () {
      final lesson = LessonModel.fromJson({
        'id': 'l1',
        'title': 'Hàm số 📈 <b>bậc nhất</b>',
        'contents': [
          {
            'id': 'v',
            'type': 'video',
            'title': 'Video',
            'video_hls_url': '/api/hls/v/index.m3u8',
            'duration': '600',
          },
          {'id': 'a', 'type': 'article', 'article_body': '<p>x</p>'},
        ],
        'progress': {'status': 'completed', 'watched_pct': '100'},
      });
      expect(lesson.title, 'Hàm số 📈 <b>bậc nhất</b>');
      expect(lesson.contents, hasLength(2));
      expect(lesson.contents!.first.duration, 600);
      expect(lesson.contents!.first.videoHlsUrl, '/api/hls/v/index.m3u8');
      expect(lesson.contents![1].title, '');
      expect(lesson.progress!.status, 'completed');
      expect(lesson.progress!.progressPercentage, 100);
    });

    test('should throw on missing id so repository maps it to failure', () {
      expect(
        () => LessonModel.fromJson({'title': 'no id'}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('LessonProgressModel', () {
    test('should default non-numeric percentage to 0', () {
      expect(
        LessonProgressModel.fromJson({'watched_pct': 'abc'}).progressPercentage,
        0,
      );
      expect(
        LessonProgressModel.fromJson({'progress_percentage': true})
            .progressPercentage,
        0,
      );
    });
  });

  group('LessonContentModel', () {
    test('should parse a very long article body', () {
      final body = '<p>${'Xin chào ' * 20000}</p>';
      final content = LessonContentModel.fromJson({
        'id': 'a',
        'type': 'article',
        'title': 't',
        'article_body': body,
      });
      expect(content.articleBody!.length, body.length);
    });
  });
}
