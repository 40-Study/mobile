// Harness dùng chung cho Integration Test (IT) role học sinh.
// IT = chạy thật Retrofit client + repository + cubit/bloc + widget;
// chỉ giả lập backend ở tầng HTTP (Dio HttpClientAdapter).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/theme/seasonal/theme_variant.dart';
import 'package:study/theme/style.dart';

/// Một response giả: status + body JSON (Map/List/null).
typedef FakeResponse = (int status, Object? body);

/// Handler theo route; nhận request để kiểm tra query/body.
typedef FakeHandler = FutureOr<FakeResponse> Function(RequestOptions request);

/// Backend giả: đăng ký route theo `METHOD path` (path có thể chứa `:param`).
/// Route chưa đăng ký → 404 JSON để test lộ ra gọi sai endpoint.
class FakeBackend implements HttpClientAdapter {
  final _routes = <(String, RegExp, FakeHandler)>[];

  /// Mọi request đã gửi, theo thứ tự.
  final requests = <RequestOptions>[];

  /// Đăng ký route, vd `on('GET', '/api/courses/:id', (r) => (200, {...}))`.
  void on(String method, String path, FakeHandler handler) {
    final pattern = RegExp(
      '^${RegExp.escape(path).replaceAllMapped(RegExp(r':(\w+)'), (_) => '[^/]+')}\$',
    );
    _routes.insert(0, (method.toUpperCase(), pattern, handler));
  }

  /// Tiện ích: luôn trả cùng một response.
  void reply(String method, String path, int status, [Object? body]) =>
      on(method, path, (_) => (status, body));

  /// Lỗi mạng (không có response) cho route.
  void failNetwork(String method, String path) => on(
    method,
    path,
    (r) => throw DioException(
      requestOptions: r,
      type: DioExceptionType.connectionError,
    ),
  );

  /// Request đã gửi tới `METHOD path` (khớp pattern như [on]).
  List<RequestOptions> callsTo(String method, String path) {
    final pattern = RegExp(
      '^${RegExp.escape(path).replaceAllMapped(RegExp(r':(\w+)'), (_) => '[^/]+')}\$',
    );
    return requests
        .where(
          (r) =>
              r.method == method.toUpperCase() && pattern.hasMatch(r.uri.path),
        )
        .toList();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.uri.path;
    for (final (method, pattern, handler) in _routes) {
      if (method == options.method.toUpperCase() && pattern.hasMatch(path)) {
        final (status, body) = await handler(options);
        return _json(status, body);
      }
    }
    return _json(404, {
      'code': 'NOT_FOUND',
      'message': 'No fake route for ${options.method} $path',
    });
  }

  ResponseBody _json(int status, Object? body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// Dio gắn [FakeBackend]; baseUrl giả để client dùng path `/api/...`.
Dio fakeDio(FakeBackend backend) =>
    Dio(BaseOptions(baseUrl: 'http://qa.test'))..httpClientAdapter = backend;

/// Envelope chuẩn `{message, data}` của backend.
Map<String, Object?> ok(Object? data) => {'message': 'ok', 'data': data};

/// Lỗi chuẩn backend `{code, message}`.
Map<String, Object?> err(String code, [String message = 'error']) => {
  'code': code,
  'message': message,
};

/// Kích thước màn hình cần phủ (logical px): nhỏ nhất → tablet.
const kStudentViewports = <String, Size>{
  'small-320': Size(320, 568),
  'android-360': Size(360, 800),
  'iphone-390': Size(390, 844),
  'max-430': Size(430, 932),
  'tablet-768': Size(768, 1024),
  'tablet-1024': Size(1024, 1366),
};

/// Đặt kích thước + text scale cho test; tự reset khi test kết thúc.
void setViewport(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Bọc màn hình bằng MaterialApp có l10n + theme thật của app.
Widget studentApp(
  Widget home, {
  Locale locale = const Locale('vi'),
  ThemeMode themeMode = ThemeMode.light,
  AppThemeVariant variant = AppThemeVariant.classic,
}) {
  final theme = MaterialTheme(
    Typography.material2021().black,
    variant: variant,
  );
  return MaterialApp(
    locale: locale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    theme: theme.light(),
    darkTheme: theme.dark(),
    themeMode: themeMode,
    home: home,
  );
}

/// Không có lỗi layout (overflow...) hay exception trong frame vừa render.
void expectNoRenderErrors(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}
