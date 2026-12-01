import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_state.dart';

/// Đăng ký nhận thông báo khai giảng cho khoá `cohort` chưa có lớp còn chỗ.
class CourseIntakeCubit extends Cubit<CourseIntakeState> {
  CourseIntakeCubit(this._repository, {required String courseId})
    : _courseId = courseId,
      super(const CourseIntakeState());

  final CourseRepository _repository;
  final String _courseId;
  int _requestId = 0;

  /// Mã lỗi bật/tắt làm nút không còn áp dụng (đã mở lớp, đã ghi danh…).
  static const _goneCodes = {
    'COURSE_HAS_OPEN_CLASS',
    'ALREADY_ENROLLED',
    'COURSE_NOT_COHORT',
  };

  /// [knownNoOpenClass]: enroll vừa báo `COURSE_NO_OPEN_CLASS` → bỏ check lớp.
  Future<void> load({bool knownNoOpenClass = false}) async {
    // Đang bật/tắt → bỏ qua để không ghi đè kết quả
    if (state.status == CourseIntakeStatus.updating) return;
    final requestId = ++_requestId;
    final skipCheck = knownNoOpenClass || state.noOpenClass;
    emit(
      state.copyWith(
        status: CourseIntakeStatus.loading,
        noOpenClass: skipCheck,
      ),
    );

    if (!skipCheck) {
      final seat = await _repository.hasOpenClassSeat(_courseId);
      if (isClosed || requestId != _requestId) return;
      if (seat.errorOrNull case final failure?) {
        // 404: khoá chưa xuất bản; lỗi khác: chưa biết → không đoán chưa mở lớp
        emit(
          state.copyWith(
            status: _is404(failure)
                ? CourseIntakeStatus.hidden
                : CourseIntakeStatus.unknown,
            loadFailure: failure,
          ),
        );
        return;
      }
      if (seat.valueOrNull == true) {
        emit(state.copyWith(status: CourseIntakeStatus.hidden));
        return;
      }
      emit(state.copyWith(noOpenClass: true));
    }

    final result = await _repository.getIntakeSubscription(_courseId);
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (subscribed) => emit(
        state.copyWith(
          status: CourseIntakeStatus.success,
          subscribed: subscribed,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: _is404(failure)
              ? CourseIntakeStatus.hidden
              : CourseIntakeStatus.failure,
          loadFailure: failure,
        ),
      ),
    );
  }

  static bool _is404(Failure failure) =>
      failure is ServerFailure && failure.statusCode == 404;

  Future<void> toggle() async {
    // Prevent duplicate request khi đang bật/tắt
    if (state.status != CourseIntakeStatus.success) return;
    final previous = state.subscribed;
    final target = !previous;
    final requestId = ++_requestId;
    emit(
      state.copyWith(status: CourseIntakeStatus.updating, subscribed: target),
    );

    final result = await _repository.setIntakeSubscription(
      _courseId,
      subscribed: target,
    );
    if (isClosed || requestId != _requestId) return;
    final revision = state.updateRevision + 1;
    result.when(
      success: (subscribed) => emit(
        state.copyWith(
          status: CourseIntakeStatus.success,
          subscribed: subscribed,
          updateRevision: revision,
        ),
      ),
      failure: (failure) {
        final gone =
            failure is ServerFailure &&
            (failure.statusCode == 404 || _goneCodes.contains(failure.code));
        emit(
          state.copyWith(
            status: gone
                ? CourseIntakeStatus.hidden
                : CourseIntakeStatus.success,
            noOpenClass: gone ? false : null,
            subscribed: previous,
            updateFailure: failure,
            updateRevision: revision,
          ),
        );
      },
    );
  }
}
