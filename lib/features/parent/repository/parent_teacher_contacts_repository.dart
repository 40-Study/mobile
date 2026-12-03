import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_child_forbidden.dart';

/// Danh bạ GV các khoá + lớp của từng con (web `useParentTeacherContacts`).
abstract class ParentTeacherContactsRepository {
  Future<ApiResult<ParentTeacherContactsResult>> loadContacts();
}

class ParentTeacherContactsRepositoryImpl
    implements ParentTeacherContactsRepository {
  ParentTeacherContactsRepositoryImpl(this._auth, this._api);

  final AuthRepository _auth;
  final ParentHomeApiClient _api;

  static const _timeout = Duration(seconds: 15);

  // /classes nhận page_size 1-50; cap chặn loop khi total sai
  static const _classPageSize = 50;
  static const _maxClassPages = 20;

  @override
  Future<ApiResult<ParentTeacherContactsResult>> loadContacts() async {
    try {
      final children = await _auth.getChildren().timeout(_timeout);
      (Object, StackTrace)? firstError;
      // Mỗi con: khoá (GV khoá) + lớp (GV lớp) song song, như backend
      // TeacherReachRepository cho nhắn cả hai nguồn
      final perChild = await Future.wait(
        children.map((child) async {
          try {
            final refs = await Future.wait([
              _api
                  .getCourses(child.id)
                  .timeout(_timeout)
                  .then((res) => _courses(res.data)),
              // Lớp chỉ bổ sung GV: lỗi thì vẫn giữ GV khoá của con
              _classes(child.id).catchError((Object e) {
                AppLogger.w('ParentContacts: classes of ${child.id}', e);
                return const <ParentChildCourseRef>[];
              }),
            ]);
            return (
              childId: child.id,
              childName: child.fullName ?? child.username ?? '',
              courses: [...refs[0], ...refs[1]],
            );
          } catch (e, st) {
            // Con bị 403 (tắt quyền) không làm hỏng danh bạ con khác;
            // lỗi khác (mạng, 5xx) vẫn báo lỗi cả danh bạ
            if (!isParentChildForbidden(e)) rethrow;
            firstError ??= (e, st);
            return null;
          }
        }),
      );
      final loaded = perChild.nonNulls.toList();
      final error = firstError;
      if (error != null && loaded.isEmpty) {
        Error.throwWithStackTrace(error.$1, error.$2);
      }
      return Result.success(ParentTeacherContactsResult.fromChildren(loaded));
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

  // GET /parent/children/:id/classes: {items, total}; teacher_name +
  // instructor_id = giảng viên chính của lớp
  Future<List<ParentChildCourseRef>> _classes(String childId) async {
    final refs = <ParentChildCourseRef>[];
    var seen = 0;
    for (var page = 1; page <= _maxClassPages; page++) {
      final res = await _api
          .getClasses(childId, page: page, pageSize: _classPageSize)
          .timeout(_timeout);
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      final items = data is Map ? data['items'] : null;
      if (items is! List) break;
      seen += items.length;
      for (final item in items.whereType<Map<String, dynamic>>()) {
        final ref = ParentChildCourseRef.fromClassJson(item);
        if (ref != null) refs.add(ref);
      }
      final total = data is Map ? data['total'] : null;
      if (items.length < _classPageSize || (total is num && seen >= total)) {
        break;
      }
    }
    return refs;
  }
}
