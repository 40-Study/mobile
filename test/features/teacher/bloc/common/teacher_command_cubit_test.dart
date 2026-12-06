import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';

class _Cubit extends TeacherCommandCubit<int> {
  _Cubit() : super(() async => const Result.success(1));

  Future<ApiResult<void>?> exec(Future<ApiResult<void>> Function() action) =>
      run(action);
}

void main() {
  test('an action that throws still clears busy and rethrows', () async {
    final cubit = _Cubit();
    addTearDown(cubit.close);
    await expectLater(
      cubit.exec(() async => throw StateError('boom')),
      throwsStateError,
    );
    expect(cubit.state.busy, isFalse);
    // Lần bấm sau vẫn chạy được
    final next = await cubit.exec(() async => const Result.success(null));
    expect(next!.isSuccess, isTrue);
    expect(cubit.state.busy, isFalse);
  });
}
