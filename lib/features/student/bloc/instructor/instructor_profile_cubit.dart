import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

enum InstructorProfileStatus { initial, loading, success, failure }

@immutable
class InstructorProfileState extends Equatable {
  const InstructorProfileState({
    this.status = InstructorProfileStatus.initial,
    this.profile,
    this.failure,
  });

  final InstructorProfileStatus status;
  final PublicTeacherProfile? profile;

  /// Lỗi lần tải gần nhất; UI map sang l10n.
  final Failure? failure;

  InstructorProfileState copyWith({
    InstructorProfileStatus? status,
    PublicTeacherProfile? Function()? profile,
    Failure? Function()? failure,
  }) => InstructorProfileState(
    status: status ?? this.status,
    profile: profile != null ? profile() : this.profile,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, profile, failure];
}

class InstructorProfileCubit extends Cubit<InstructorProfileState> {
  InstructorProfileCubit(this._repository)
    : super(const InstructorProfileState());

  final TeacherProfileRepository _repository;

  String? _teacherId;

  // Tăng mỗi lần gọi → bỏ response cũ về muộn
  int _request = 0;

  Future<void> load(String teacherId) async {
    _teacherId = teacherId;
    final request = ++_request;
    // Đổi giảng viên thì bỏ hồ sơ cũ, tránh hiện nhầm người
    final keepProfile = state.profile?.id == teacherId;
    emit(
      InstructorProfileState(
        status: InstructorProfileStatus.loading,
        profile: keepProfile ? state.profile : null,
      ),
    );
    final result = await _repository.getPublicProfile(teacherId);
    if (isClosed || request != _request) return;
    result.when(
      success: (profile) => emit(
        InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: profile,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: InstructorProfileStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  /// Thử lại với id lần gần nhất; bỏ qua khi đang tải.
  Future<void> retry() async {
    final id = _teacherId;
    if (id == null || state.status == InstructorProfileStatus.loading) return;
    await load(id);
  }
}
