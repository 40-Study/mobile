import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/discussions/discussion_detail_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_forum_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/discussions/lesson_qna_section.dart';

class _Repo extends Mock implements DiscussionsRepository {}

const _post = DiscussionPost(
  id: 'p1',
  slug: 'hoi-ve-state',
  title: 'Hỏi về state',
  content: '<p>Nội dung <b>đậm</b> &amp; rõ</p><script>x()</script>',
  category: 'design',
  authorId: 'me',
  authorName: 'Nguyễn An',
  upvoteCount: 2,
  replyCount: 2,
);

const _detail = DiscussionDetail(
  post: _post,
  comments: [
    DiscussionComment(
      id: 'c1',
      content: 'Trả lời đầu tiên',
      authorId: 'other',
      authorName: 'Trần Bình',
      replies: [DiscussionComment(id: 'r1', content: 'Reply lồng')],
    ),
  ],
);

ApiResult<DiscussionPage> _page(List<DiscussionPost> posts) => Result.success(
  DiscussionPage(posts: posts, total: posts.length, page: 1, pageSize: 20),
);

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: child,
);

void main() {
  group('discussionPlainText', () {
    test('should strip tags/scripts and decode entities once', () {
      expect(
        discussionPlainText(
          '<p>A <b>b</b> &amp;lt;</p><script>evil()</script>',
        ),
        'A b &lt;',
      );
      expect(discussionPlainText('<p>x<br>y</p>'), 'x\ny');
    });

    test('should keep plain text with angle brackets verbatim', () {
      expect(discussionPlainText('List<String> là gì?'), 'List<String> là gì?');
      expect(discussionPlainText('a < b && c > d'), 'a < b && c > d');
      expect(discussionPlainText('Dùng <b> thế nào?'), 'Dùng <b> thế nào?');
      expect(discussionPlainText('&amp; giữ nguyên'), '&amp; giữ nguyên');
    });
  });

  group('DiscussionForumScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(WidgetTester tester, {Locale? locale}) async {
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => DiscussionListCubit(repo)..load(),
            child: const DiscussionForumScreen(),
          ),
          locale: locale ?? const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should list posts and filter by category (vi)', (
      tester,
    ) async {
      when(
        () => repo.listPosts(
          category: any(named: 'category'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page([_post]));

      await pump(tester);

      expect(find.text('Diễn đàn thảo luận'), findsOneWidget);
      expect(find.text('Hỏi về state'), findsOneWidget);
      expect(find.text('Nội dung đậm & rõ'), findsOneWidget);
      // Số bình luận nằm cạnh icon, không phải dòng riêng
      final replies = find.byKey(
        ValueKey('discussion-card-replies-${_post.id}'),
      );
      expect(tester.widget<Text>(replies).data, '2');
      final icon = find.byIcon(Icons.chat_bubble_outline_rounded);
      expect(
        (tester.getCenter(replies).dy - tester.getCenter(icon).dy).abs(),
        lessThan(4),
      );
      expect(find.bySemanticsLabel(RegExp('2 bình luận')), findsOneWidget);
      expect(find.textContaining('<'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Dự án'));
      await tester.pumpAndSettle();

      verify(() => repo.listPosts(category: 'project', page: 1)).called(1);
    });

    testWidgets('should show own vote state and lock anonymous author', (
      tester,
    ) async {
      final posts = [
        DiscussionPost.tryParse({
          'id': 'up',
          'slug': 'up',
          'title': 'Đã thích',
          'author_id': '00000000-0000-0000-0000-000000000000',
          'author_name': 'Học viên ẩn danh',
          'user_vote': 'upvote',
          'upvote_count': 3,
        })!,
        DiscussionPost.tryParse({
          'id': 'down',
          'slug': 'down',
          'title': 'Không thích',
          'author_id': 'u2',
          'author_name': 'Bình',
          'user_vote': 'downvote',
        })!,
        DiscussionPost.tryParse({'id': 'none', 'slug': 'none', 'title': 'X'})!,
      ];
      when(
        () => repo.listPosts(
          category: any(named: 'category'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page(posts));

      await pump(tester);

      Icon icon(String key) => tester.widget<Icon>(find.byKey(ValueKey(key)));
      expect(icon('discussion-card-upvote-up').icon, Icons.thumb_up_alt);
      expect(
        icon('discussion-card-upvote-none').icon,
        Icons.thumb_up_alt_outlined,
      );
      expect(
        find.byKey(const ValueKey('discussion-card-downvote-down')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('discussion-card-downvote-up')),
        findsNothing,
      );
      // Ẩn danh: tên không bấm được (không mở hồ sơ)
      final anonLink = tester.widget<InkWell>(
        find
            .ancestor(
              of: find.text('Học viên ẩn danh'),
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(anonLink.onTap, isNull);
      final namedLink = tester.widget<InkWell>(
        find
            .ancestor(of: find.text('Bình'), matching: find.byType(InkWell))
            .first,
      );
      expect(namedLink.onTap, isNotNull);
    });

    testWidgets('should show empty state in English', (tester) async {
      when(
        () => repo.listPosts(
          category: any(named: 'category'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page([]));

      await pump(tester, locale: const Locale('en'));

      expect(find.text('Discussion forum'), findsOneWidget);
      expect(find.text('No posts yet.'), findsOneWidget);
      expect(find.text('New post'), findsOneWidget);
    });

    testWidgets('should show network error and retry', (tester) async {
      var calls = 0;
      when(
        () => repo.listPosts(
          category: any(named: 'category'),
          page: any(named: 'page'),
        ),
      ).thenAnswer(
        (_) async =>
            calls++ == 0 ? const Result.failure(NetworkFailure()) : _page([]),
      );

      await pump(tester);

      expect(find.text('Lỗi kết nối mạng'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có bài viết nào.'), findsOneWidget);
    });
  });

  group('LessonQnaSection', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(WidgetTester tester, {Locale? locale}) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: BlocProvider(
              create: (_) => DiscussionListCubit(repo, lessonId: 'l1')..load(),
              child: const LessonQnaSection(),
            ),
          ),
          locale: locale ?? const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show not enrolled message for 403 (en)', (
      tester,
    ) async {
      when(() => repo.listByLesson('l1', page: 1)).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      );

      await pump(tester, locale: const Locale('en'));

      expect(
        find.text('Enroll in the course to view and ask questions.'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('should validate then ask question with qna category (vi)', (
      tester,
    ) async {
      when(
        () => repo.listByLesson('l1', page: 1),
      ).thenAnswer((_) async => _page([]));
      when(
        () => repo.createPost(
          title: any(named: 'title'),
          content: any(named: 'content'),
          category: any(named: 'category'),
          lessonId: any(named: 'lessonId'),
        ),
      ).thenAnswer((_) async => const Result.success(_post));

      await pump(tester);
      expect(
        find.text('Chưa có câu hỏi nào cho bài này. Hãy đặt câu hỏi đầu tiên!'),
        findsOneWidget,
      );

      await tester.tap(find.text('Đặt câu hỏi'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('discussion-title-field')),
        'ab',
      );
      await tester.tap(find.text('Đăng'));
      await tester.pumpAndSettle();

      expect(find.text('Tiêu đề cần ít nhất 3 ký tự'), findsOneWidget);
      expect(find.text('Vui lòng nhập nội dung'), findsOneWidget);
      verifyNever(
        () => repo.createPost(
          title: any(named: 'title'),
          content: any(named: 'content'),
          category: any(named: 'category'),
          lessonId: any(named: 'lessonId'),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('discussion-title-field')),
        'Vì sao setState?',
      );
      await tester.enterText(
        find.byKey(const ValueKey('discussion-content-field')),
        'Không hiểu phần này',
      );
      await tester.tap(find.text('Đăng'));
      await tester.pumpAndSettle();

      verify(
        () => repo.createPost(
          title: 'Vì sao setState?',
          content: 'Không hiểu phần này',
          category: 'qna',
          lessonId: 'l1',
        ),
      ).called(1);
      expect(find.text('Đã đăng'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('DiscussionDetailScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(
      WidgetTester tester, {
      Locale? locale,
      String? viewerId = 'me',
    }) async {
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => DiscussionDetailCubit(repo, 'hoi-ve-state')..load(),
            child: DiscussionDetailScreen(viewerId: viewerId),
          ),
          locale: locale ?? const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should render post, comments and vote (vi)', (tester) async {
      when(
        () => repo.getPost('hoi-ve-state'),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(
        () => repo.upvote(any()),
      ).thenAnswer((_) async => const Result.success(null));

      await pump(tester);

      expect(find.text('Hỏi về state'), findsOneWidget);
      expect(find.text('Nội dung đậm & rõ'), findsOneWidget);
      expect(find.text('Bình luận (2)'), findsOneWidget);
      expect(find.text('Trả lời đầu tiên'), findsOneWidget);
      expect(find.text('Reply lồng'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('discussion-upvote-p1')));
      await tester.pumpAndSettle();

      verify(() => repo.upvote('p1')).called(1);
      verify(() => repo.getPost('hoi-ve-state')).called(2);
    });

    testWidgets('should confirm before deleting own post', (tester) async {
      when(
        () => repo.getPost('hoi-ve-state'),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(
        () => repo.delete('p1'),
      ).thenAnswer((_) async => const Result.success(null));

      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('discussion-delete-post')));
      await tester.pumpAndSettle();

      expect(find.text('Xoá bài viết này?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Hủy'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.delete(any()));

      await tester.tap(find.byKey(const ValueKey('discussion-delete-post')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Xoá'));
      await tester.pumpAndSettle();

      verify(() => repo.delete('p1')).called(1);
      expect(find.text('Đã xoá'), findsOneWidget);
    });

    testWidgets('should hide delete for other people posts', (tester) async {
      when(
        () => repo.getPost('hoi-ve-state'),
      ).thenAnswer((_) async => const Result.success(_detail));

      await pump(tester, viewerId: 'someone-else');

      expect(
        find.byKey(const ValueKey('discussion-delete-post')),
        findsNothing,
      );
    });

    testWidgets('should send comment and clear field', (tester) async {
      when(
        () => repo.getPost('hoi-ve-state'),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(() => repo.addComment('hoi-ve-state', content: 'Cảm ơn')).thenAnswer(
        (_) async => const Result.success(
          DiscussionComment(id: 'c9', content: 'Cảm ơn'),
        ),
      );

      await pump(tester);
      await tester.enterText(
        find.byKey(const ValueKey('discussion-comment-field')),
        'Cảm ơn',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Gửi bình luận'));
      await tester.pumpAndSettle();

      verify(
        () => repo.addComment('hoi-ve-state', content: 'Cảm ơn'),
      ).called(1);
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('discussion-comment-field')),
      );
      expect(field.controller!.text, isEmpty);
    });

    testWidgets('should show not found with retry (en)', (tester) async {
      when(() => repo.getPost('hoi-ve-state')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 404)),
      );

      await pump(tester, locale: const Locale('en'));

      expect(
        find.text("This post doesn't exist or has been removed."),
        findsOneWidget,
      );
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      verify(() => repo.getPost('hoi-ve-state')).called(2);
    });

    testWidgets('should show session expired on 401 (vi)', (tester) async {
      when(
        () => repo.getPost('hoi-ve-state'),
      ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));

      await pump(tester);

      expect(
        find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
        findsOneWidget,
      );
    });
  });
}
