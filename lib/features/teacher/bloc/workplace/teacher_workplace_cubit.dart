import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/teacher/bloc/workplace/teacher_workplace_state.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';

export 'teacher_workplace_state.dart';

/// Đổi tổ chức xoay phiên thật rồi mới tăng [TeacherWorkplaceState.revision]
/// để các tab theo phạm vi tải lại.
class TeacherWorkplaceCubit extends Cubit<TeacherWorkplaceState> {
  TeacherWorkplaceCubit(this._repository)
    : super(const TeacherWorkplaceState());

  final TeacherWorkplaceRepository _repository;

  /// Đọc phạm vi. Tổ chức đã lưu không còn là membership `active` → lỗi
  /// (không lặng lẽ rơi về dữ liệu cá nhân), vẫn giữ tổ chức đó để chọn lại.
  Future<void> initialize() async {
    final result = await _repository.loadScope();
    if (isClosed) return;
    result.when(
      success: (scope) {
        final saved = scope.savedOrg;
        final member =
            saved == null ||
            scope.organizations.any((org) => org.id == saved.id);
        emit(
          state.copyWith(
            initialized: true,
            activeOrg: () => saved,
            organizations: scope.organizations,
            scopeLoaded: member ? true : null,
            failure: () => member
                ? null
                : teacherFailureOf(
                    TeacherFormatException(
                      TeacherErrorCode.workplaceInactiveMember,
                    ),
                  ),
          ),
        );
      },
      failure: (failure) =>
          emit(state.copyWith(initialized: true, failure: () => failure)),
    );
  }

  /// Chọn [org] (null = cá nhân). Trả lỗi để màn báo snackbar; null khi xong
  /// hoặc không cần làm gì (đang bận, chưa khởi tạo, chọn lại chính nó).
  Future<Failure?> select(OrganizationModel? org) async {
    if (state.busy || !state.initialized || org?.id == state.activeOrg?.id) {
      return null;
    }
    if (org != null && !state.organizations.any((e) => e.id == org.id)) {
      return teacherFailureOf(
        TeacherFormatException(TeacherErrorCode.workplaceUnavailable),
      );
    }
    emit(state.copyWith(busy: true, failure: () => null));
    final session = await _repository.requestSession(org);
    // Màn đã đóng: không lưu phiên muộn (tránh khôi phục phiên cũ)
    if (isClosed) return null;
    final response = session.valueOrNull;
    if (response == null) return _fail(session.errorOrNull!);
    final saved = await _repository.saveSession(response);
    if (isClosed) return null;
    final failure = saved.errorOrNull;
    if (failure != null) return _fail(failure);
    emit(
      state.copyWith(
        busy: false,
        scopeLoaded: true,
        activeOrg: () => response.activeOrg,
        revision: state.revision + 1,
      ),
    );

    return null;
  }

  Failure _fail(Failure failure) {
    emit(state.copyWith(busy: false, failure: () => failure));

    return failure;
  }
}
