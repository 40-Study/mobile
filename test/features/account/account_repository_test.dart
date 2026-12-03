import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/repository/account_repository_impl.dart';

/// Adapter giả trả JSON đúng shape backend UserPreferenceHandler
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  RequestOptions? last;
  Object? lastBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    lastBody = options.data;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AccountRepositoryImpl _repo(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return AccountRepositoryImpl(dio);
}

void main() {
  group('AccountRepositoryImpl', () {
    test('getPrivacySettings should parse backend enum values', () async {
      final adapter = _FakeAdapter(200, {
        'data': {
          'profile_visibility': 'hidden',
          'activity_status': 'none',
          'leaderboard_display': 'anonymous',
        },
      });
      final result = await _repo(adapter).getPrivacySettings();

      expect(adapter.last?.path, '/api/preferences/privacy');
      expect(
        result.valueOrNull,
        const PrivacySettings(
          profileVisibility: ProfileVisibility.hidden,
          activityStatus: ActivityStatus.none,
          leaderboardDisplay: LeaderboardDisplay.anonymous,
        ),
      );
    });

    test('getPrivacySettings should fall back to backend defaults', () async {
      final adapter = _FakeAdapter(200, {
        'data': {'profile_visibility': 'weird', 'activity_status': ''},
      });
      final result = await _repo(adapter).getPrivacySettings();

      expect(result.valueOrNull, const PrivacySettings());
    });

    test('updatePrivacySettings should PUT only the changed field', () async {
      final adapter = _FakeAdapter(200, {
        'data': {
          'profile_visibility': 'public',
          'activity_status': 'friends',
          'leaderboard_display': 'name',
        },
      });
      final result = await _repo(adapter).updatePrivacySettings(
        const ActivityStatusChange(ActivityStatus.friends),
      );

      expect(adapter.last?.method, 'PUT');
      expect(adapter.lastBody, {'activity_status': 'friends'});
      expect(result.valueOrNull?.activityStatus, ActivityStatus.friends);
    });

    test('updatePrivacySettings should return failure on 400', () async {
      final adapter = _FakeAdapter(400, {
        'error': 'Giá trị cài đặt không hợp lệ',
      });
      final result = await _repo(adapter).updatePrivacySettings(
        const LeaderboardDisplayChange(LeaderboardDisplay.username),
      );

      expect(result, isA<FailureResult<PrivacySettings, Failure>>());
      expect(result.errorOrNull, isA<ServerFailure>());
    });
  });
}
