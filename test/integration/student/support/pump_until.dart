import 'package:flutter_test/flutter_test.dart';

/// Chờ [future] tạo trong fake zone của `testWidgets` bằng cách pump.
///
/// Dio cần timer của fake zone mới hoàn tất: `await` trực tiếp hoặc chờ
/// trong `runAsync` sẽ treo vô hạn (timeout của test cũng không chạy).
/// Xen kẽ pump (timer fake zone) và chờ thật ngắn (isolate decode JSON).
Future<T> pumpUntilDone<T>(
  WidgetTester tester,
  Future<T> future, {
  Duration step = const Duration(milliseconds: 10),
  int maxSteps = 1000,
}) async {
  var done = false;
  T? value;
  Object? error;
  StackTrace? stack;
  future.then(
    (v) {
      value = v;
      done = true;
    },
    onError: (Object e, StackTrace s) {
      error = e;
      stack = s;
      done = true;
    },
  );
  for (var i = 0; i < maxSteps && !done; i++) {
    await tester.pump(step);
    // Payload lớn được dio decode ở isolate khác → cần thời gian thật
    if (!done) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
    }
  }
  if (!done) throw TestFailure('Future chưa hoàn tất sau $maxSteps lần pump');
  if (error != null) Error.throwWithStackTrace(error!, stack!);
  return value as T;
}
