import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

export '../common/teacher_load_state.dart';

typedef TeacherReminderRows = Map<String, Map<String, dynamic>>;

/// Mốc hợp lệ theo BE (1..1440, bỏ trùng, tăng dần); rỗng thì BE nhắc 15 phút.
List<int> teacherReminderValidMinutes(Map<String, dynamic> row) {
  final raw = row['remind_before_minutes'];
  final minutes = raw is! List
      ? const <int>[]
      : raw
            .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
            .whereType<int>();
  final valid = {
    for (final m in minutes)
      if (m >= 1 && m <= 1440) m,
  }.toList()..sort();
  return valid.isEmpty ? const [15] : valid;
}

@immutable
class TeacherRemindersState extends Equatable {
  const TeacherRemindersState({
    this.load = const TeacherLoadState(),
    this.local = const {},
  });

  final TeacherLoadState<TeacherReminderRows> load;

  /// Dòng đã sửa trên máy, đè lên dữ liệu tải về (optimistic).
  final TeacherReminderRows local;

  Map<String, dynamic>? rowOf(String type) => local[type] ?? load.data?[type];

  TeacherRemindersState copyWith({
    TeacherLoadState<TeacherReminderRows>? load,
    TeacherReminderRows? local,
  }) => TeacherRemindersState(
    load: load ?? this.load,
    local: local ?? this.local,
  );

  @override
  List<Object?> get props => [load, local];
}

/// Nhắc lịch: tải cài đặt, lưu ngay từng thay đổi (lạc quan), lỗi thì trả
/// về giá trị cũ khi chưa có thay đổi mới hơn đè lên.
class TeacherRemindersCubit extends Cubit<TeacherRemindersState> {
  TeacherRemindersCubit({required TeacherAccountRepository account})
    : _repo = account,
      super(const TeacherRemindersState());

  final TeacherAccountRepository _repo;

  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(load: state.load.loading(keepData: false)));
    final result = await _repo.reminderSettings();
    if (isClosed) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  /// Lưu [current] với [enabled]/[minutes] mới; trả false khi lỗi.
  Future<bool> save(
    Map<String, dynamic> current, {
    bool? enabled,
    List<int>? minutes,
  }) async {
    if (isClosed) return false;
    final type = '${current['event_type']}';
    final channels =
        current['channels'] is List && (current['channels'] as List).isNotEmpty
        ? List<String>.from((current['channels'] as List).map((e) => '$e'))
        : const ['in_app'];
    final nextMinutes = minutes ?? teacherReminderValidMinutes(current);
    final nextEnabled = enabled ?? current['is_enabled'] != false;
    final next = <String, dynamic>{
      ...current,
      'remind_before_minutes': nextMinutes,
      'channels': channels,
      'is_enabled': nextEnabled,
    };
    final hadLocal = state.local.containsKey(type);
    final previous = state.local[type];
    emit(state.copyWith(local: {...state.local, type: next}));
    final result = await _repo.saveReminder(
      eventType: type,
      minutes: nextMinutes,
      channels: channels,
      enabled: nextEnabled,
    );
    if (result.isSuccess) return true;
    if (isClosed) return false;
    // Chỉ trả về khi chưa có lần đổi mới hơn đè lên
    if (identical(state.local[type], next)) {
      final local = {...state.local};
      if (hadLocal) {
        local[type] = previous!;
      } else {
        local.remove(type);
      }
      emit(state.copyWith(local: local));
    }
    return false;
  }
}
