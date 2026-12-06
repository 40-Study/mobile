import 'package:bloc/bloc.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_state.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_schedule_data.dart';
export 'teacher_schedule_state.dart';

/// Tab Lịch: tải lịch dạy + lịch riêng của tuần/tháng đang xem.
class TeacherScheduleCubit extends Cubit<TeacherScheduleState> {
  TeacherScheduleCubit({
    required TeacherScheduleRepository schedule,
    required PersonalEventRepository personalEvents,
    required String? organizationId,
    required DateTime initialDate,
  }) : _schedule = schedule,
       _personal = personalEvents,
       _organizationId = organizationId,
       super(TeacherScheduleState(selected: _day(initialDate)));

  final TeacherScheduleRepository _schedule;
  final PersonalEventRepository _personal;
  final String? _organizationId;
  int _seq = 0;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Tải lần đầu / thử lại.
  Future<void> load() => _run(keepData: false);

  /// Tải lại khoảng đang xem (giữ nội dung cũ tới khi có kết quả).
  Future<void> refresh() => _run(keepData: true);

  /// Sang tuần/tháng trước (-1) hoặc sau (1).
  Future<void> move(int direction) {
    final s = state.selected;
    emit(
      state.copyWith(
        selected: state.month
            ? DateTime(s.year, s.month + direction)
            : DateTime(s.year, s.month, s.day + 7 * direction),
      ),
    );
    return refresh();
  }

  /// Đổi Tuần/Tháng.
  Future<void> setMonth(bool month) {
    emit(state.copyWith(month: month));
    return refresh();
  }

  /// Chọn ngày trong khoảng đang xem (không tải lại).
  void select(DateTime day) {
    if (isClosed) return;
    emit(state.copyWith(selected: _day(day)));
  }

  /// Lọc theo lớp; null = Tất cả lớp.
  void filter(String? classId) {
    if (isClosed) return;
    emit(state.copyWith(classId: () => classId));
  }

  /// Nhảy tới ngày (vd ngày của lịch riêng vừa lưu) rồi tải lại.
  Future<void> focus(DateTime day) {
    emit(state.copyWith(selected: _day(day)));
    return refresh();
  }

  Future<void> _run({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.load.hasData;
    emit(
      state.copyWith(
        load: TeacherLoadState<TeacherScheduleData>(
          status: TeacherLoadStatus.loading,
          data: keep ? state.load.data : null,
          hasData: keep,
        ),
      ),
    );
    final from = state.from;
    final to = state.to;
    // Lịch riêng tải song song; lỗi chỉ làm trống phần lịch riêng
    final eventsFuture = _personal.list(
      from,
      DateTime(to.year, to.month, to.day + 1),
    );
    final result = await _schedule.schedule(
      organizationId: _organizationId,
      from: from,
      to: to,
    );
    final events = (await eventsFuture).valueOrNull ?? const [];
    // Bỏ response cũ khi đã đổi khoảng xem
    if (isClosed || seq != _seq) return;
    final data = result.valueOrNull;
    if (data == null) {
      emit(
        state.copyWith(
          load: state.load.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => result.errorOrNull,
          ),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        classes: data.classes,
        load: TeacherLoadState<TeacherScheduleData>(
          status: TeacherLoadStatus.success,
          data: data.copyWith(events: events),
          hasData: true,
        ),
      ),
    );
  }
}
