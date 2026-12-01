import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/features/student/data/wishlist_api_client.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';
import 'package:study/features/student/repository/wishlist_repository_impl.dart';

class _Api extends Mock implements WishlistApiClient {}

HttpResponse<dynamic> _ok(Object? body, {int status = 200}) => HttpResponse(
  body,
  Response<dynamic>(
    requestOptions: RequestOptions(path: '/api/wishlist'),
    statusCode: status,
    data: body,
  ),
);

DioException _http(int status, {Failure? failure}) {
  final options = RequestOptions(path: '/api/wishlist');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    error: failure,
    response: Response<dynamic>(requestOptions: options, statusCode: status),
  );
}

void main() {
  group('WishlistRepositoryImpl', () {
    late _Api api;
    late SharedPreferences prefs;
    late WishlistRepositoryImpl repo;

    setUp(() async {
      // Bookmark local cũ của một tài khoản không xác định
      SharedPreferences.setMockInitialValues({
        'bookmarks':
            '[{"id":"course_x","itemId":"x","type":"course",'
            '"title":"Old","saved_at":"2026-01-01T00:00:00.000"}]',
      });
      prefs = await SharedPreferences.getInstance();
      api = _Api();
      repo = WishlistRepositoryImpl(
        apiClient: api,
        legacyStorage: SharedPreferencesBookmarkStorage(prefs),
      );
    });

    test('should map GET /wishlist items with course info', () async {
      when(() => api.getWishlist()).thenAnswer(
        (_) async => _ok({
          'message': 'ok',
          'data': {
            'items': [
              {
                'id': 'w1',
                'course_id': 'c1',
                'user_id': 'u1',
                'created_at': '2026-11-01T10:00:00Z',
                'course': {
                  'id': 'c1',
                  'title': 'Toán 9',
                  'price': '199000',
                  'instructor_name': 'Cô Lan',
                },
              },
            ],
            'total_item': 1,
          },
        }),
      );

      final items = await repo.getWishlist();

      expect(items, hasLength(1));
      expect(items.single.courseId, 'c1');
      expect(items.single.title, 'Toán 9');
      expect(items.single.course?.price, 199000);
      expect(items.single.course?.instructorName, 'Cô Lan');
    });

    test(
      'should not upload legacy local bookmarks and should purge them',
      () async {
        when(() => api.getWishlist()).thenAnswer(
          (_) async => _ok({
            'data': {'items': <dynamic>[], 'total_item': 0},
          }),
        );

        final items = await repo.getWishlist();

        expect(items, isEmpty);
        expect(prefs.getString('bookmarks'), isNull);
        verifyNever(() => api.addToWishlist(any()));
      },
    );

    test('should return course ids and treat null as empty', () async {
      when(() => api.getWishlistIds()).thenAnswer(
        (_) async => _ok({
          'data': {
            'course_ids': ['c1', 'c2'],
          },
        }),
      );
      expect(await repo.getWishlistIds(), {'c1', 'c2'});

      when(() => api.getWishlistIds()).thenAnswer(
        (_) async => _ok({
          'data': {'course_ids': null},
        }),
      );
      expect(await repo.getWishlistIds(), isEmpty);
    });

    test('should POST course_id body and emit saved change', () async {
      when(() => api.addToWishlist(any())).thenAnswer(
        (_) async => _ok({'data': <String, dynamic>{}}, status: 201),
      );
      final changes = <WishlistChange>[];
      final sub = repo.changes.listen(changes.add);

      await repo.add('c1');
      await Future<void>.delayed(Duration.zero);

      verify(() => api.addToWishlist({'course_id': 'c1'})).called(1);
      expect(changes, [const WishlistChange('c1', saved: true)]);
      await sub.cancel();
    });

    test('should DELETE by course id and emit removed change', () async {
      when(
        () => api.removeFromWishlist(any()),
      ).thenAnswer((_) async => _ok({'message': 'ok'}));
      final changes = <WishlistChange>[];
      final sub = repo.changes.listen(changes.add);

      await repo.remove('c1');
      await Future<void>.delayed(Duration.zero);

      verify(() => api.removeFromWishlist('c1')).called(1);
      expect(changes, [const WishlistChange('c1', saved: false)]);
      await sub.cancel();
    });

    test('should map 401 to unauthorized and not emit change', () async {
      when(
        () => api.addToWishlist(any()),
      ).thenThrow(_http(401, failure: const UnauthorizedFailure()));
      final changes = <WishlistChange>[];
      final sub = repo.changes.listen(changes.add);

      await expectLater(
        repo.add('c1'),
        throwsA(const WishlistException(WishlistErrorType.unauthorized)),
      );
      await Future<void>.delayed(Duration.zero);
      expect(changes, isEmpty);
      await sub.cancel();
    });

    test(
      'should map connection error to network and 404 to notFound',
      () async {
        when(() => api.removeFromWishlist(any())).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/wishlist/c1'),
            type: DioExceptionType.connectionError,
          ),
        );
        await expectLater(
          repo.remove('c1'),
          throwsA(const WishlistException(WishlistErrorType.network)),
        );

        when(() => api.addToWishlist(any())).thenThrow(_http(404));
        await expectLater(
          repo.add('c1'),
          throwsA(const WishlistException(WishlistErrorType.notFound)),
        );
      },
    );

    test(
      'should always fetch from server so switching account never mixes',
      () async {
        var call = 0;
        when(() => api.getWishlist()).thenAnswer((_) async {
          call++;
          final courseId = call == 1 ? 'a-course' : 'b-course';
          return _ok({
            'data': {
              'items': [
                {'id': 'w$call', 'course_id': courseId},
              ],
            },
          });
        });

        final first = await repo.getWishlist();
        final second = await repo.getWishlist();

        expect(first.map((i) => i.courseId), ['a-course']);
        expect(second.map((i) => i.courseId), ['b-course']);
      },
    );
  });
}
