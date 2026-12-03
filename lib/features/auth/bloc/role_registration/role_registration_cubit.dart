import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/auth/data/error_handler.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

part 'role_registration_state.dart';

/// Chọn vai trò đầu tiên cho tài khoản chưa có role (login trả session_token).
class RoleRegistrationCubit extends Cubit<RoleRegistrationState> {
  RoleRegistrationCubit({
    required AuthRepository authRepository,
    required String sessionToken,
  }) : _authRepository = authRepository,
       _sessionToken = sessionToken,
       super(const RoleRegistrationState());

  final AuthRepository _authRepository;
  final String _sessionToken;

  // Backend trả lỗi này khi pending login trong Redis đã hết hạn
  static final _sessionExpiredPattern = RegExp(
    'session expired|login again',
    caseSensitive: false,
  );

  Future<void> loadRoles() async {
    if (state.status == RoleRegistrationStatus.submitting ||
        state.status == RoleRegistrationStatus.success) {
      return;
    }
    emit(state.copyWith(status: RoleRegistrationStatus.loading));

    try {
      final allRoles = await _authRepository.getSystemRoles();
      if (isClosed) return;
      // Chỉ hiện role backend trả và nằm trong allowlist tự cấp
      final roles =
          allRoles
              .where((role) => RoleUtils.isSelfServiceRole(role.name))
              .toList()
            ..sort(
              (a, b) => RoleUtils.selfServiceRoles
                  .indexOf(a.name.toUpperCase())
                  .compareTo(
                    RoleUtils.selfServiceRoles.indexOf(b.name.toUpperCase()),
                  ),
            );

      emit(
        RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: roles,
          // Một role thì chọn sẵn, user vẫn phải bấm xác nhận
          selectedRoleId: roles.length == 1 ? roles.single.id : null,
        ),
      );
    } on DioException catch (e) {
      if (isClosed) return;
      AppLogger.w('RoleRegistrationCubit: load roles failed', e.message);
      emit(
        _failure(
          RoleRegistrationStatus.loadFailure,
          _failureFrom(e),
          RoleRegistrationError.loadFailed,
        ),
      );
    } catch (e, stack) {
      AppLogger.e('RoleRegistrationCubit: load roles error', e, stack);
      if (isClosed) return;
      emit(
        _failure(
          RoleRegistrationStatus.loadFailure,
          null,
          RoleRegistrationError.loadFailed,
        ),
      );
    }
  }

  void roleSelected(String roleId) {
    if (!state.canEdit) return;
    if (!state.roles.any((role) => role.id == roleId)) return;
    emit(state.copyWith(selectedRoleId: roleId));
  }

  Future<void> submitted() async {
    // Prevent duplicate request khi bấm lặp
    if (!state.canEdit) return;
    final roleId = state.selectedRoleId;
    if (roleId == null) return;

    emit(state.copyWith(status: RoleRegistrationStatus.submitting));

    try {
      final response = await _authRepository.selectRole(
        sessionToken: _sessionToken,
        roleId: roleId,
        roleType: 'system',
      );
      // Screen chặn rời màn khi submitting; vẫn guard để không emit sau close
      if (isClosed) return;
      if (response.accessToken == null || response.user == null) {
        emit(
          _failure(
            RoleRegistrationStatus.submitFailure,
            null,
            RoleRegistrationError.loginIncomplete,
          ),
        );
        return;
      }
      // Không giữ AuthResponse/token trong state (logger in state)
      emit(state.copyWith(status: RoleRegistrationStatus.success));
    } on DioException catch (e) {
      if (isClosed) return;
      if (_isSessionExpired(e)) {
        emit(state.copyWith(status: RoleRegistrationStatus.sessionExpired));
        return;
      }
      emit(
        _failure(
          RoleRegistrationStatus.submitFailure,
          _failureFrom(e),
          RoleRegistrationError.submitFailed,
        ),
      );
    } catch (e, stack) {
      AppLogger.e('RoleRegistrationCubit: select role error', e, stack);
      if (isClosed) return;
      emit(
        _failure(
          RoleRegistrationStatus.submitFailure,
          null,
          RoleRegistrationError.submitFailed,
        ),
      );
    }
  }

  // Tạo state mới để xóa failure cũ; UI map failure/error code sang l10n
  RoleRegistrationState _failure(
    RoleRegistrationStatus status,
    Failure? failure,
    RoleRegistrationError error,
  ) => RoleRegistrationState(
    status: status,
    roles: state.roles,
    selectedRoleId: state.selectedRoleId,
    failure: failure,
    error: error,
  );

  // Bỏ default Việt của mapper, chỉ giữ message thật từ body
  static Failure _failureFrom(DioException e) {
    final inner = e.error;
    final mapped = inner is Failure ? inner : DioErrorMapper.map(e);
    if (mapped is! ServerFailure) return mapped;
    return ServerFailure(
      message: _serverMessage(e.response?.data),
      code: mapped.code,
      statusCode: mapped.statusCode,
    );
  }

  static String? _serverMessage(Object? data) {
    if (data is! Map) return null;
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      final text = first is Map ? (first['message'] ?? first['error']) : first;
      if (text is String && text.isNotEmpty) return text;
    }
    for (final value in [data['message'], data['error']]) {
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  bool _isSessionExpired(DioException e) {
    if (e.response?.statusCode == 401 || e.error is UnauthorizedFailure) {
      return true;
    }
    // Backend chỉ báo hết phiên chờ bằng câu `error` (không có mã riêng)
    final data = e.response?.data;
    final raw = data is Map ? '${data['error'] ?? ''}' : '';
    return _sessionExpiredPattern.hasMatch(
      '$raw ${AuthErrorHandler.extractMessage(e)}',
    );
  }
}
