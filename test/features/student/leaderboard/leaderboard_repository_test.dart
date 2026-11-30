import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';

class _Adapter implements HttpClientAdapter {
  int status = 200;
  Object? data;
  bool offline = false;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('LeaderboardRepository', () {
    late _Adapter adapter;
    late Dio dio;
    late LeaderboardRepository repository;
    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      repository = LeaderboardRepository(dio);
    });
    tearDown(() => dio.close(force: true));

    test(
      'should send period, limit, class_id and map redacted entries',
      () async {
        adapter.data = {
          'total': 3,
          'entries': [
            {
              'rank': 1,
              'points': 150,
              'display_name': 'Visible',
              'user_id': 'u1',
              'is_me': true,
            },
            {'rank': 2, 'points': 90, 'display_name': 'Học viên ẩn danh'},
            {'rank': 'bad'},
          ],
        };
        final result = await repository.getBoard(
          period: LeaderboardPeriod.monthly,
          classId: 'c1',
        );
        final request = adapter.requests.single;
        expect(request.method, 'GET');
        expect(request.path, '/api/leaderboard');
        expect(request.queryParameters, {
          'period': 'monthly',
          'limit': 100,
          'class_id': 'c1',
        });
        expect(result.valueOrNull!.total, 3);
        expect(result.valueOrNull!.entries, hasLength(2));
        expect(result.valueOrNull!.entries.first.rank, 1);
        expect(result.valueOrNull!.entries.first.points, 150);
        expect(result.valueOrNull!.entries.first.isMe, isTrue);
        expect(result.valueOrNull!.entries.last.userId, isNull);
        expect(result.valueOrNull!.entries.last.canOpenProfile, isFalse);
      },
    );

    test(
      'should omit class_id globally and map classes and nullable my rank',
      () async {
        adapter.data = {'entries': <Object?>[], 'total': 0};
        await repository.getBoard(period: LeaderboardPeriod.allTime);
        expect(adapter.requests.last.queryParameters, {
          'period': 'all_time',
          'limit': 100,
        });
        adapter.data = [
          {'id': 'c1', 'name': 'Class A'},
          {'id': 7},
          null,
        ];
        final classes = await repository.getClasses();
        expect(adapter.requests.last.path, '/api/leaderboard/classes');
        expect(adapter.requests.last.queryParameters, isEmpty);
        expect(classes.valueOrNull, [const LeaderboardClass('c1', 'Class A')]);
        adapter.data = {'entry': null};
        final rank = await repository.getMyRank(LeaderboardPeriod.weekly);
        expect(adapter.requests.last.path, '/api/leaderboard/me');
        expect(adapter.requests.last.queryParameters, {'period': 'weekly'});
        expect(rank.isSuccess, isTrue);
        expect(rank.valueOrNull, isNull);
        adapter.data = {
          'entry': {
            'rank': 101,
            'points': 5,
            'display_name': 'Me',
            'user_id': 'me',
            'is_me': true,
          },
        };
        expect(
          (await repository.getMyRank(
            LeaderboardPeriod.weekly,
          )).valueOrNull!.rank,
          101,
        );
      },
    );

    for (final status in [401, 404]) {
      test('should map $status for every endpoint', () async {
        adapter.status = status;
        final results = await Future.wait([
          repository.getBoard(period: LeaderboardPeriod.weekly),
          repository.getMyRank(LeaderboardPeriod.weekly),
          repository.getClasses(),
        ]);
        for (final result in results) {
          if (status == 401) {
            expect(result.errorOrNull, isA<UnauthorizedFailure>());
          } else {
            expect(
              result.errorOrNull,
              isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
            );
          }
        }
      });
    }

    test(
      'should map network failures and invalid payloads without raw errors',
      () async {
        adapter.offline = true;
        expect(
          (await repository.getClasses()).errorOrNull,
          isA<NetworkFailure>(),
        );
        adapter
          ..offline = false
          ..data = {'entries': 'bad', 'total': 1};
        expect(
          (await repository.getBoard(
            period: LeaderboardPeriod.weekly,
          )).errorOrNull,
          isA<UnknownFailure>(),
        );
        adapter.data = {
          'entry': {'rank': 'bad'},
        };
        expect(
          (await repository.getMyRank(LeaderboardPeriod.weekly)).errorOrNull,
          isA<UnknownFailure>(),
        );
      },
    );
  });
}
