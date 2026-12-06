import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_submit_state.dart';

/// Dữ liệu ô chọn dạy thay: `candidates` từ BE; null = BE từ chối (403) nên
/// dùng danh sách GV của lớp `teachers`.
typedef TeacherLeaveReviewData = ({
  String self,
  List<(String, String)> teachers,
  List<TeacherSubstituteCandidate>? candidates,
});

@immutable
class TeacherLeaveReviewState extends Equatable {
  const TeacherLeaveReviewState({
    this.data = const TeacherLoadState<TeacherLeaveReviewData>(),
    this.selected = '',
    this.query = '',
    this.results,
    this.submit = const TeacherSubmitState<void>(),
  });

  final TeacherLoadState<TeacherLeaveReviewData> data;

  /// Người dạy thay đang chọn; rỗng = không giao.
  final String selected;

  /// Từ khoá đã tìm (rỗng = chưa lọc).
  final String query;

  /// Kết quả tìm theo tên; null = không lọc.
  final List<TeacherSubstituteCandidate>? results;
  final TeacherSubmitState<void> submit;

  bool get busy => submit.isSubmitting;

  TeacherLeaveReviewState copyWith({
    TeacherLoadState<TeacherLeaveReviewData>? data,
    String? selected,
    String? query,
    List<TeacherSubstituteCandidate>? Function()? results,
    TeacherSubmitState<void>? submit,
  }) => TeacherLeaveReviewState(
    data: data ?? this.data,
    selected: selected ?? this.selected,
    query: query ?? this.query,
    results: results == null ? this.results : results(),
    submit: submit ?? this.submit,
  );

  @override
  List<Object?> get props => [data, selected, query, results, submit];
}

/// Chi tiết đơn xin nghỉ cần duyệt: tải ứng viên dạy thay, tìm theo tên,
/// Duyệt / Từ chối.
class TeacherLeaveReviewCubit extends Cubit<TeacherLeaveReviewState> {
  TeacherLeaveReviewCubit({
    required TeacherRequestsRepository requests,
    required TeacherScheduleRepository schedule,
    required this.request,
    required Future<String> Function() currentUserId,
  }) : _requests = requests,
       _schedule = schedule,
       _currentUserId = currentUserId,
       super(TeacherLeaveReviewState(selected: request.substituteId ?? ''));

  final TeacherRequestsRepository _requests;
  final TeacherScheduleRepository _schedule;
  final TeacherLeaveRequest request;
  final Future<String> Function() _currentUserId;
  int _searchSeq = 0;

  Future<void> load() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        data: const TeacherLoadState<TeacherLeaveReviewData>(
          status: TeacherLoadStatus.loading,
        ),
      ),
    );
    String self;
    try {
      self = await _currentUserId();
    } catch (_) {
      self = '';
    }
    final r = request;
    final candidates = (await _requests.leaveSubstituteCandidates(
      r.id,
    )).valueOrNull;
    var teachers = const <(String, String)>[];
    // 403 lớp cá nhân (không phải chủ lớp) hoặc lỗi khác → GV của lớp,
    // bỏ người xin nghỉ (BE từ chối họ)
    if (candidates == null && r.classId.isNotEmpty) {
      teachers =
          (await _schedule.classTeachers(
            r.classId,
            excludeId: r.teacherId.isEmpty ? null : r.teacherId,
          )).valueOrNull ??
          const [];
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        data: TeacherLoadState<TeacherLeaveReviewData>(
          status: TeacherLoadStatus.success,
          data: (self: self, teachers: teachers, candidates: candidates),
          hasData: true,
        ),
      ),
    );
  }

  /// Tìm ứng viên theo tên; bỏ kết quả của lượt tìm cũ.
  Future<void> search(String keyword) async {
    if (isClosed) return;
    final seq = ++_searchSeq;
    if (keyword.isEmpty) {
      emit(state.copyWith(query: '', results: () => null));
      return;
    }
    final found =
        (await _requests.leaveSubstituteCandidates(
          request.id,
          keyword: keyword,
        )).valueOrNull ??
        const <TeacherSubstituteCandidate>[];
    if (isClosed || seq != _searchSeq) return;
    emit(state.copyWith(query: keyword, results: () => found));
  }

  void select(String id) {
    if (isClosed || state.busy) return;
    emit(state.copyWith(selected: id));
  }

  /// Duyệt, giao người dạy thay đang chọn (nếu có).
  Future<void> approve(String note) => _send(
    () => _requests.approveLeaveRequest(
      request.id,
      substituteTeacherId: state.selected.isEmpty ? null : state.selected,
      note: note,
    ),
  );

  /// Từ chối kèm ghi chú (bắt buộc).
  Future<void> reject(String note) =>
      _send(() => _requests.rejectLeaveRequest(request.id, note: note));

  Future<void> _send(Future<ApiResult<Object?>> Function() call) async {
    // Khoá nút khi đang gửi để chống duyệt trùng
    if (isClosed || state.busy) return;
    emit(state.copyWith(submit: TeacherSubmitState.submitting<void>()));
    final result = await call();
    if (isClosed) return;
    emit(
      state.copyWith(
        submit: TeacherSubmitState<void>(
          status: result.isSuccess
              ? TeacherSubmitStatus.success
              : TeacherSubmitStatus.failure,
          failure: result.errorOrNull,
        ),
      ),
    );
  }
}
