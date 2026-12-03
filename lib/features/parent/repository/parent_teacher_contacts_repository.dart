import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';

/// Danh bạ giáo viên các khoá của từng con (web `useParentTeacherContacts`).
abstract class ParentTeacherContactsRepository {
  Future<ApiResult<ParentTeacherContactsResult>> loadContacts();
}

class ParentTeacherContactsRepositoryImpl
    implements ParentTeacherContactsRepository {
  ParentTeacherContactsRepositoryImpl(this._auth, this._api);

  final AuthRepository _auth;
  final ParentHomeApiClient _api;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<ApiResult<ParentTeacherContactsResult>> loadContacts() async {
    try {
      final children = await _auth.getChildren().timeout(_timeout);
      // Gọi song song courses từng con, trang đầu 50 như web
      final perChild = await Future.wait(
        children.map((child) async {
          final res = await _api.getCourses(child.id).timeout(_timeout);
          return (
            childId: child.id,
            childName: child.fullName ?? child.username ?? '',
            courses: _courses(res.data),
          );
        }),
      );
      return Result.success(ParentTeacherContactsResult.fromChildren(perChild));
    } on DioException catch (e) {
      final inner = e.error;
      return Result.failure(inner is Failure ? inner : DioErrorMapper.map(e));
    } on Failure catch (f) {
      return Result.failure(f);
    } on TimeoutException {
      return const Result.failure(NetworkFailure.timeout());
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  // Envelope {"data": {"courses": [...]}}
  List<ParentChildCourseRef> _courses(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final list = data is Map ? data['courses'] : null;
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ParentChildCourseRef.fromJson)
        .toList();
  }
}
