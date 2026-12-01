@Timeout(Duration(seconds: 60))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';

import 'discussion_fixtures.dart';

void main() {
  group('DiscussionPage', () {
    for (final count in [0, 1, 20, 1001]) {
      test('should parse $count valid posts and discard corrupt siblings', () {
        final page = DiscussionPage.tryParse(
          pageJson([
            null,
            3,
            {'id': 'missing-slug'},
            for (var i = 0; i < count; i++) postJson(id: 'p$i', slug: 's$i'),
          ], total: count),
        );
        expect(page, isNotNull);
        expect(page!.posts.map((p) => p.id), [
          for (var i = 0; i < count; i++) 'p$i',
        ]);
        expect(page.total, count);
        expect(page.posts.clear, throwsUnsupportedError);
      });
    }
    for (final raw in [
      null,
      42,
      'broken',
      {'posts': <String, Object?>{}},
      {'posts': true},
    ]) {
      test('should reject malformed page $raw', () {
        expect(DiscussionPage.tryParse(raw), isNull);
      });
    }
  });
  group('DiscussionPost', () {
    test(
      'should preserve long Unicode title and default invalid optional fields',
      () {
        final title = List.filled(
          1000,
          'Hỏi đáp 👩🏽‍💻 <script>x()</script>',
        ).join();
        final post = DiscussionPost.tryParse({
          ...postJson(title: title),
          'upvote_count': '9007199254740991',
          'reply_count': <String, Object?>{},
          'created_at': 'bad-date',
          'author_name': false,
          'content': 42,
        })!;
        expect(post.title, title);
        expect(post.upvoteCount, 9007199254740991);
        expect(post.replyCount, 0);
        expect(post.createdAt, isNull);
        expect(post.authorName, isNull);
        expect(post.content, isEmpty);
      },
    );
  });
  group('DiscussionComment', () {
    test(
      'should filter corrupt nested replies without losing valid content',
      () {
        final comment = DiscussionComment.tryParse({
          'id': 'root',
          'content': 'Nội dung tiếng Việt 😀',
          'replies': [
            null,
            {'content': 'missing-id'},
            {'id': 'reply', 'replies': false},
          ],
        })!;
        expect(comment.content, 'Nội dung tiếng Việt 😀');
        expect(comment.replies.single.id, 'reply');
        expect(comment.replies.single.replies, isEmpty);
        expect(comment.replies.clear, throwsUnsupportedError);
      },
    );
  });
}
