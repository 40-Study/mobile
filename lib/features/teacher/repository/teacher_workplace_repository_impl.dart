import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/auth_response.dart';
import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';

class TeacherWorkplaceRepositoryImpl implements TeacherWorkplaceRepository {
  TeacherWorkplaceRepositoryImpl(
    this._api, {
    AuthStorage? storage,
    AuthRepository? authRepository,
  }) : _storage = storage ?? diContainer<AuthStorage>(),
       _authRepository = authRepository ?? diContainer<AuthRepository>();

  final TeacherApi _api;
  final AuthStorage _storage;
  final AuthRepository _authRepository;

  static const _pageSize = 100;

  /// Trần số trang, phòng BE trả `total` sai khiến vòng lặp không dừng.
  static const _maxPages = 50;

  @override
  Future<ApiResult<TeacherWorkplaceScope>> loadScope() => teacherGuard(
    () async {
      final saved = await _storage.getActiveOrg();
      final memberships = <Map<String, dynamic>>[];
      for (var page = 1; page <= _maxPages; page++) {
        final raw = teacherMap(
          await _api.get(
            '/me/organizations',
            query: {'page': page, 'pageSize': _pageSize},
          ),
        );
        final rows = teacherList(raw, keys: const ['organizations']);
        memberships.addAll(rows);
        final total = raw['total'];
        if (rows.isEmpty ||
            (total is num && memberships.length >= total) ||
            (total == null && rows.length < _pageSize)) {
          break;
        }
      }
      final fallbackName = teacherL10n().roleOrganization;

      return TeacherWorkplaceScope(
        savedOrg: saved,
        organizations: memberships
            .where((e) => e['status'] == 'active')
            .map(
              (e) => OrganizationModel(
                id: '${e['id'] ?? e['organization_id']}',
                name: '${e['name'] ?? e['organization_name'] ?? fallbackName}',
              ),
            )
            .toList(),
      );
    },
  );

  @override
  Future<ApiResult<AuthResponse>> requestSession(OrganizationModel? org) =>
      teacherGuard(() async {
        final raw = await _api.post(
          '/auth/select-org',
          data: {'organization_id': org?.id ?? ''},
        );
        final response = AuthResponse.fromJson(teacherMap(raw));
        if (response.accessToken == null || response.refreshToken == null) {
          throw TeacherFormatException(TeacherErrorCode.noNewSession);
        }

        return response.copyWith(
          activeProfile: await _storage.getActiveProfile(),
        );
      });

  @override
  Future<ApiResult<void>> saveSession(AuthResponse session) =>
      teacherGuard(() => _authRepository.saveSession(session));
}
