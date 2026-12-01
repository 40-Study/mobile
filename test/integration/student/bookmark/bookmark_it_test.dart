// IT đã lưu: WishlistApiClient thật → WishlistRepositoryImpl → BookmarkBloc
// (GetIt) → BookmarkScreen; sync với CourseWishlistCubit qua cùng repository.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/presentation/bookmark/bookmark_screen.dart';

import '../course_detail/t3_fixtures.dart';
import '../support/student_it_harness.dart';

Map<String, Object?> _item(
  String courseId, {
  String? title,
  bool course = true,
}) => {
  'id': 'w-$courseId',
  'course_id': courseId,
  'created_at': '2026-11-01T00:00:00Z',
  if (course)
    'course': {
      'id': courseId,
      'title': title ?? 'Khoá $courseId',
      'price': '199000.00',
      'instructor_name': 'Cô Hoa',
    },
};

Map<String, Object?> _list(List<Object?> items) =>
    ok({'items': items, 'total_item': items.length});

void main() {
  group('BookmarkScreen', () {
    late FakeBackend backend;
    late T3Wiring wiring;

    setUp(() async {
      backend = FakeBackend();
      wiring = T3Wiring(fakeDio(backend), prefs: await freshPrefs());
      GetIt.instance.registerFactory<BookmarkBloc>(
        () => BookmarkBloc(wiring.wishlistRepo),
      );
    });

    tearDown(() => GetIt.instance.reset());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ThemeMode themeMode = ThemeMode.light,
      bool realAsync = false,
    }) async {
      await tester.pumpWidget(
        studentApp(
          const BookmarkScreen(),
          locale: locale,
          themeMode: themeMode,
        ),
      );
      if (realAsync) {
        // Response lớn (>50KB) được Dio parse bằng isolate (thời gian thật):
        // chờ ngoài fake clock tới khi hết spinner rồi mới settle.
        for (var i = 0; i < 100; i++) {
          await tester.pump();
          if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        }
      }
      await tester.pumpAndSettle();
    }

    testWidgets('should GET /api/wishlist and render items', (tester) async {
      backend.reply(
        'GET',
        '/api/wishlist',
        200,
        _list([
          _item('c1', title: 'Toán tư duy'),
          _item('c2', title: 'Văn nghị luận'),
        ]),
      );
      await pump(tester);
      expect(backend.callsTo('GET', '/api/wishlist'), hasLength(1));
      expect(find.text('Toán tư duy'), findsOneWidget);
      expect(find.text('Văn nghị luận'), findsOneWidget);
      expect(find.text('Cô Hoa'), findsNWidgets(2));
    });

    testWidgets('should show empty state for 0 items and null items', (
      tester,
    ) async {
      backend.reply('GET', '/api/wishlist', 200, ok({'items': null}));
      await pump(tester);
      expect(find.byKey(const Key('wishlist_remove_c1')), findsNothing);
      expect(find.text(vi.studentBookmarkTitle), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('should show untitled label when course info is missing', (
      tester,
    ) async {
      backend.reply(
        'GET',
        '/api/wishlist',
        200,
        _list([
          _item('c1', course: false),
          {'id': 'broken', 'course_id': ''},
          'not-a-map',
        ]),
      );
      await pump(tester);
      expect(find.text(vi.studentBookmarkUntitledCourse), findsOneWidget);
    });

    for (final (label, setup, message) in [
      (
        '401',
        (FakeBackend b) => b.reply('GET', '/api/wishlist', 401, err('UNAUTH')),
        () => vi.studentSessionExpired,
      ),
      (
        'network',
        (FakeBackend b) => b.failNetwork('GET', '/api/wishlist'),
        () => vi.errorNetworkError,
      ),
      (
        '500',
        (FakeBackend b) => b.reply('GET', '/api/wishlist', 500, err('X')),
        () => vi.errorUnknown,
      ),
    ]) {
      testWidgets('should show error and retry ($label)', (tester) async {
        setup(backend);
        await pump(tester);
        expect(find.text(message()), findsOneWidget);

        backend.reply('GET', '/api/wishlist', 200, _list([_item('c1')]));
        await tester.tap(find.text(vi.tryAgainButton));
        await tester.pumpAndSettle();
        expect(find.text('Khoá c1'), findsOneWidget);
      });
    }

    testWidgets('should DELETE by course id and drop the item', (tester) async {
      backend
        ..reply('GET', '/api/wishlist', 200, _list([_item('c1'), _item('c2')]))
        ..reply('DELETE', '/api/wishlist/:id', 200, ok(null));
      await pump(tester);
      await tester.tap(find.byKey(const Key('wishlist_remove_c1')));
      await tester.pumpAndSettle();

      expect(
        backend.callsTo('DELETE', '/api/wishlist/:id').single.uri.path,
        '/api/wishlist/c1',
      );
      expect(find.text('Khoá c1'), findsNothing);
      expect(find.text('Khoá c2'), findsOneWidget);
    });

    testWidgets('should DELETE once on double tap', (tester) async {
      backend
        ..reply('GET', '/api/wishlist', 200, _list([_item('c1')]))
        ..on('DELETE', '/api/wishlist/:id', (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return (200, ok(null));
        });
      await pump(tester);
      await tester.tap(find.byKey(const Key('wishlist_remove_c1')));
      await tester.pump();
      expect(find.byKey(const Key('wishlist_remove_c1')), findsNothing);
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/wishlist/:id'), hasLength(1));
    });

    testWidgets('should rollback item at same index when DELETE fails', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          '/api/wishlist',
          200,
          _list([_item('c1'), _item('c2'), _item('c3')]),
        )
        ..reply('DELETE', '/api/wishlist/:id', 500, err('X'));
      await pump(tester);
      await tester.tap(find.byKey(const Key('wishlist_remove_c2')));
      await tester.pumpAndSettle();

      expect(find.text(vi.errorUnknown), findsOneWidget);
      final ys = [
        for (final id in ['c1', 'c2', 'c3'])
          tester.getTopLeft(find.text('Khoá $id')).dy,
      ];
      expect(ys[0] < ys[1] && ys[1] < ys[2], isTrue);
    });

    testWidgets('should keep list and snackbar when pull-to-refresh fails', (
      tester,
    ) async {
      backend.reply('GET', '/api/wishlist', 200, _list([_item('c1')]));
      await pump(tester);
      backend.failNetwork('GET', '/api/wishlist');
      await tester.fling(find.text('Khoá c1'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(backend.callsTo('GET', '/api/wishlist'), hasLength(2));
      expect(find.text('Khoá c1'), findsOneWidget);
      expect(find.text(vi.errorNetworkError), findsOneWidget);
    });

    testWidgets('should sync when another screen saves a course', (
      tester,
    ) async {
      backend
        ..reply('GET', '/api/wishlist', 200, _list([_item('c1')]))
        ..reply(
          'GET',
          '/api/wishlist/ids',
          200,
          ok({
            'course_ids': ['c1'],
          }),
        )
        ..reply('POST', '/api/wishlist', 201, ok(null));
      await pump(tester);

      // Explore/course detail lưu khoá c2 qua cùng repository
      final cubit = CourseWishlistCubit(wiring.wishlistRepo);
      addTearDown(cubit.close);
      await tester.runAsync(cubit.load);
      backend.reply(
        'GET',
        '/api/wishlist',
        200,
        _list([_item('c2'), _item('c1')]),
      );
      await tester.runAsync(() => cubit.toggle('c2'));
      await tester.pumpAndSettle();

      expect(backend.callsTo('POST', '/api/wishlist').single.data, {
        'course_id': 'c2',
      });
      expect(find.text('Khoá c2'), findsOneWidget);
    });

    testWidgets('should not mix data between accounts (no local cache)', (
      tester,
    ) async {
      backend.reply(
        'GET',
        '/api/wishlist',
        200,
        _list([_item('a', title: 'Của A')]),
      );
      await pump(tester);
      expect(find.text('Của A'), findsOneWidget);

      backend.reply(
        'GET',
        '/api/wishlist',
        200,
        _list([_item('b', title: 'Của B')]),
      );
      await tester.pumpWidget(const SizedBox());
      await pump(tester);
      expect(find.text('Của A'), findsNothing);
      expect(find.text('Của B'), findsOneWidget);
    });

    testWidgets('should localize title in English', (tester) async {
      backend.reply('GET', '/api/wishlist', 200, _list([]));
      await pump(tester, locale: const Locale('en'));
      expect(find.text(en.studentBookmarkTitle), findsOneWidget);
    });

    testWidgets(
      'should render 300 long items at all viewports/scales/dark',
      (tester) async {
        backend.reply(
          'GET',
          '/api/wishlist',
          200,
          _list([
            for (var i = 0; i < 300; i++)
              _item('c$i', title: '<b>$i</b> ${'Tiêu đề rất dài 😀 ' * 20}'),
          ]),
        );
        expect(
          await layoutIssues(
            tester,
            (mode) => pump(tester, themeMode: mode, realAsync: true),
          ),
          isEmpty,
        );
      },
      // TODO(F2): pumpAndSettle vẫn treo với response 300 item (>50KB, Dio parse bằng isolate)
      skip: true,
    );
  });
}
