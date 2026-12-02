// Harness cho flow test: chạy App THẬT (DI, router, bloc, repository),
// chỉ thay tầng HTTP + storage nền tảng, không chạm backend.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/app.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/build_type.dart';
import 'package:study/config/environment.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/di/di_container.dart';
import 'package:study/di/di_initializer.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../test/integration/student/support/student_it_harness.dart';

export '../../../test/integration/student/support/student_it_harness.dart'
    show FakeBackend, err, ok;

final vi = lookupAppLocalizations(const Locale('vi'));

/// Backend giả: GET lạ → 404 (section tự báo lỗi), còn ghi lạ → test fail.
class FlowBackend extends FakeBackend {
  final unexpectedWrites = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final response = await super.fetch(options, requestStream, cancelFuture);
    if (response.statusCode == 404 && options.method != 'GET') {
      unexpectedWrites.add('${options.method} ${options.uri.path}');
    }
    return response;
  }
}

class _OfflineRealtime extends Fake implements RealtimeClient {
  @override
  RealtimeStatus get status => RealtimeStatus.idle;
  @override
  Stream<RealtimeStatus> get statusChanges => const Stream.empty();
  @override
  Stream<RealtimeEvent> get events => const Stream.empty();
  @override
  Stream<RealtimeEvent> on(String type) => const Stream.empty();
  @override
  Stream<void> get connected => const Stream.empty();
  @override
  Stream<String> get deniedChannels => const Stream.empty();
  @override
  void connect() {}
  @override
  void subscribe(String channel) {}
  @override
  void unsubscribe(String channel) {}
  @override
  bool send(String event, [Object? payload]) => false;
  @override
  Future<void> disconnectAndClear() async {}
  @override
  Future<void> dispose() async {}
}

// Chốt chặn cuối: mọi HttpClient thật (kể cả Dio khác) đều bị từ chối
class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory = (uri, proxyHost, proxyPort) =>
            throw const SocketException('Flow test: network is disabled');
}

class FlowApp {
  FlowApp(this.tester);

  final WidgetTester tester;
  final backend = FlowBackend();

  static Future<FlowApp> start(
    WidgetTester tester, {
    bool seenOnboarding = true,
  }) async {
    // Dữ liệu mẫu làm màn bỏ qua API → flow test mất tác dụng
    if (kPreviewDataEnabled || TeacherPreviewApi.enabled) {
      fail('Chạy với --dart-define=PREVIEW_DATA=false --dart-define=ENV=qa');
    }
    final app = FlowApp(tester);
    final previousOverrides = HttpOverrides.current;
    HttpOverrides.global = _NoNetwork();

    // Storage trong RAM, không đụng dữ liệu thật trên máy
    SharedPreferences.setMockInitialValues({
      'app_locale': 'vi',
      'has_seen_onboarding': seenOnboarding,
    });
    FlutterSecureStorage.setMockInitialValues({});
    dotenv.testLoad(fileInput: 'BASE_URL=http://flow.invalid');
    Environment.init(
      buildType: BuildType.debug,
      config: AppConfig(envFileName: ''),
    );

    await diContainer.reset();
    await initDI(diContainer, 'dev');
    diContainer<Dio>().httpClientAdapter = app.backend;
    await diContainer.unregister<RealtimeClient>();
    diContainer.registerSingleton<RealtimeClient>(_OfflineRealtime());

    addTearDown(() async {
      await diContainer.reset();
      HttpOverrides.global = previousOverrides;
      expect(
        app.backend.unexpectedWrites,
        isEmpty,
        reason: 'App gọi API ghi chưa khai báo trong fixture',
      );
    });

    app.backend.reply('POST', '/api/auth/logout', 200, ok(null));
    await tester.pumpWidget(App(key: UniqueKey()));
    return app;
  }

  /// Tháo app trước khi test kết thúc để Timer/animation được huỷ.
  Future<void> stop() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder key(String value) => find.byKey(Key(value));

  Future<void> settle([int frames = 8]) async {
    // Có animation lặp vô hạn → không dùng pumpAndSettle
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> waitFor(Finder finder, {int maxFrames = 150}) async {
    for (var i = 0; i < maxFrames; i++) {
      if (finder.evaluate().isNotEmpty) return settle();
      await tester.pump(const Duration(milliseconds: 100));
    }
    final texts = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .whereType<String>()
        .take(40)
        .join(' | ');
    final missing = backend.requests
        .map((r) => '${r.method} ${r.uri.path}')
        .toSet()
        .join('\n');
    fail('Không thấy $finder.\nMàn hiện tại: $texts\nĐã gọi:\n$missing');
  }

  Future<void> waitGone(Finder finder, {int maxFrames = 100}) async {
    for (var i = 0; i < maxFrames; i++) {
      if (finder.evaluate().isEmpty) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('$finder vẫn còn trên màn');
  }

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder.first);
      await settle();
    }
    // Màn đang chuyển cảnh có thể che widget → chờ tới khi bấm được
    final target = finder.hitTestable();
    for (var i = 0; i < 30 && target.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (target.evaluate().isEmpty) {
      fail('Không bấm được: ${finder.describeMatch(Plurality.one)}');
    }
    await tester.tap(finder.hitTestable().first);
    await settle();
  }

  Future<void> tapKey(String value) => tap(key(value));

  /// Cuộn danh sách lazy [scrollable] tới khi thấy rồi bấm.
  Future<void> scrollTap(Finder finder, {Finder? scrollable}) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: scrollable ?? find.byType(Scrollable).hitTestable().last,
    );
    await tester.ensureVisible(finder);
    await settle();
    await tap(finder);
  }

  Future<void> enter(String fieldKey, String text) async {
    await waitFor(key(fieldKey));
    await tester.ensureVisible(key(fieldKey));
    final editable = find.descendant(
      of: key(fieldKey),
      matching: find.byType(EditableText),
    );
    await tester.enterText(editable, text);
    await settle(2);
  }

  /// Bấm icon hiện/ẩn mật khẩu của [fieldKey].
  Future<void> toggleObscure(String fieldKey) => tap(
    find.descendant(of: key(fieldKey), matching: find.byType(IconButton)),
  );

  Future<void> enterOtp(String otp) async {
    await waitFor(key('otp_box_0'));
    for (var i = 0; i < otp.length; i++) {
      await enter('otp_box_$i', otp[i]);
    }
  }

  /// Nút back hệ thống (tôn trọng PopScope).
  Future<void> systemBack() async {
    await tester.binding.handlePopRoute();
    await settle();
  }

  bool isSelectedTab(String navKey) {
    final bar = tester.widget<NavigationBar>(
      find.ancestor(of: key(navKey), matching: find.byType(NavigationBar)),
    );
    final index = bar.destinations.indexWhere((d) => d.key == Key(navKey));
    return index == bar.selectedIndex;
  }

  void stubLogin(String role) {
    final id = role.toLowerCase();
    backend
      ..reply(
        'POST',
        '/api/auth/login',
        200,
        ok({
          'completed': true,
          'access_token': 'at',
          'refresh_token': 'rt',
          'user': flowUser,
          'active_role': {'id': 'r-$id', 'role_name': role, 'type': 'system'},
        }),
      )
      ..reply(
        'GET',
        '/api/auth/me/profiles',
        200,
        ok({
          'profiles': [
            {'id': 'p-$id', 'system_role_id': 'r-$id', 'role_name': role},
          ],
        }),
      )
      ..reply('GET', '/api/auth/me', 200, ok(flowUser));
  }

  Future<void> submitLogin({String password = 'matkhau123'}) async {
    await waitFor(find.byType(LoginScreen));
    await enter('login_email', 'qa@example.test');
    await enter('login_password', password);
    await tapKey('login_submit');
  }

  /// Đăng nhập qua UI rồi chờ tab đầu của shell theo role.
  Future<void> loginAs(String role, {required String firstTab}) async {
    stubLogin(role);
    await submitLogin();
    await waitFor(key(firstTab));
    await settle(10);
  }

  Map<String, dynamic> lastBody(String method, String path) =>
      Map<String, dynamic>.from(backend.callsTo(method, path).last.data as Map);
}

const flowUser = {
  'id': 'u-flow',
  'email': 'qa@example.test',
  'username': 'qaflow',
  'full_name': 'Người Dùng Thử',
};
