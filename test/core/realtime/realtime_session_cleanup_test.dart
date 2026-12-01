import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_session_cleanup.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_interceptor.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/session_expired_notifier.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/widgets/chat/chat_draft_store.dart';

import '../../features/student/messages/messages_fixtures.dart';

class _Api extends Mock implements AuthApiClient {}

class _AuthStorage extends Mock implements AuthStorage {}

class _Bookmarks extends Mock implements BookmarkStorage {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _Goals extends Mock implements DailyGoalsStorage {}

class _QuizResults extends Mock implements QuizResultStorage {}

class _Notifier extends Mock implements SessionExpiredNotifier {}

/// Realtime giả: ghi lại số lần bị ngắt.
class _TrackingRealtime extends FakeRealtimeClient {
  int cleared = 0;

  @override
  Future<void> disconnectAndClear() async {
    cleared++;
    await super.disconnectAndClear();
  }
}

// Mọi request 401, refresh cũng 401 → interceptor xoá phiên
class _Always401 implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'message': 'unauthorized'}),
    401,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late _TrackingRealtime realtime;
  late ChatDraftStore drafts;
  late _AuthStorage storage;

  setUp(() async {
    await diContainer.reset();
    realtime = _TrackingRealtime()..subscribe('conversation:x');
    drafts = ChatDraftStore()..write('c1', 'nháp riêng tư');
    diContainer
      ..registerSingleton<RealtimeClient>(realtime)
      ..registerSingleton<ChatDraftStore>(drafts);
    storage = _AuthStorage();
    when(() => storage.clearAll()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await diContainer.reset();
    await realtime.dispose();
  });

  void expectCleared() {
    expect(realtime.cleared, 1);
    expect(realtime.channels, isEmpty);
    expect(drafts.read('c1'), isEmpty);
  }

  group('clearRealtimeSession', () {
    test('should be a no-op when DI has nothing registered', () async {
      await diContainer.reset();
      await clearRealtimeSession();
      expect(realtime.cleared, 0);
    });
  });

  group('AuthRepositoryImpl', () {
    late _Api api;
    late AuthRepositoryImpl repo;

    setUp(() {
      api = _Api();
      final bookmarks = _Bookmarks();
      final last = _LastAccessed();
      final goals = _Goals();
      final quiz = _QuizResults();
      when(bookmarks.clear).thenAnswer((_) async {});
      when(last.clear).thenAnswer((_) async {});
      when(goals.clear).thenAnswer((_) async {});
      when(quiz.clear).thenAnswer((_) async {});
      repo = AuthRepositoryImpl(
        apiClient: api,
        authStorage: storage,
        dio: Dio(),
        bookmarkStorage: bookmarks,
        lastAccessedStorage: last,
        dailyGoalsStorage: goals,
        quizResultStorage: quiz,
      );
    });

    test('should disconnect realtime and clear drafts on logout', () async {
      when(api.logout).thenThrow(Exception('offline'));
      await expectLater(repo.logout(), throwsException);
      expectCleared();
    });

    test('should disconnect realtime on session clear', () async {
      await repo.clearSession();
      expectCleared();
    });
  });

  group('AuthInterceptor', () {
    test('should disconnect realtime when refresh fails', () async {
      final notifier = _Notifier();
      when(storage.getAccessToken).thenAnswer((_) async => 'old');
      when(storage.getRefreshToken).thenAnswer((_) async => 'r1');
      final options = BaseOptions(baseUrl: 'https://api.test');
      final adapter = _Always401();
      final dio = Dio(options)..httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          authStorage: storage,
          dio: dio,
          sessionNotifier: notifier,
          retryDio: Dio(options)..httpClientAdapter = adapter,
        ),
      );
      await expectLater(
        dio.get<dynamic>('/api/x'),
        throwsA(isA<DioException>()),
      );
      expectCleared();
    });
  });
}
