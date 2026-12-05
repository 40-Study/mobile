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

    test('should read user_vote and hide anonymous author id', () {
      final up = DiscussionPost.tryParse({
        'id': 'p1',
        'slug': 's1',
        'author_id': '00000000-0000-0000-0000-000000000000',
        'author_name': 'Học viên ẩn danh',
        'user_vote': 'upvote',
      })!;
      final down = DiscussionPost.tryParse({
        'id': 'p2',
        'slug': 's2',
        'author_id': 'u2',
        'user_vote': 'downvote',
      })!;
      final none = DiscussionPost.tryParse({'id': 'p3', 'slug': 's3'})!;

      expect(up.authorId, isEmpty);
      expect(up.authorName, 'Học viên ẩn danh');
      expect(up.hasUpvoted, isTrue);
      expect(up.hasDownvoted, isFalse);
      expect(down.authorId, 'u2');
      expect(down.hasDownvoted, isTrue);
      expect(down.hasUpvoted, isFalse);
      expect(none.userVote, isNull);
      final comment = DiscussionComment.tryParse({
        'id': 'c1',
        'author_id': '00000000-0000-0000-0000-000000000000',
      })!;
      expect(comment.authorId, isEmpty);
    });
  });

  group('nested replies', () {
    Map<String, dynamic> node(String id, [List<Object?> replies = const []]) =>
        {'id': id, 'content': id, 'replies': replies};

    test('should keep replies deeper than one level in display order', () {
      final comments = parseDiscussionComments([
        node('a', [
          node('a1', [node('a1x')]),
          node('a2'),
        ]),
        node('b'),
      ]);
      expect(
        flattenDiscussionComments(comments)
            .map((e) => '${e.$1.id}@${e.$2}')
            .toList(),
        ['a@0', 'a1@1', 'a1x@2', 'a2@1', 'b@0'],
      );
    });

    test('should cut replies past the max depth', () {
      Object? chain = node('leaf');
      for (var i = discussionMaxReplyDepth + 5; i > 0; i--) {
        chain = node('n$i', [chain]);
      }
      final flat = flattenDiscussionComments(parseDiscussionComments([chain]));
      expect(flat.last.$2, discussionMaxReplyDepth);
    });
  });
}
