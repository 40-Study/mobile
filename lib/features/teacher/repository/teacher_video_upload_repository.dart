import 'dart:io';

import 'package:dio/dio.dart' show CancelToken;
import 'package:study/core/error/result.dart';

/// Upload video bài học theo phiên nhiều phần (init/resume → link ký sẵn mỗi
/// phần → PUT thẳng lên kho → xác nhận → complete) và quản lý phiên dở.
abstract class TeacherVideoUploadRepository {
  /// GET /courses/mine (100 khoá) để chọn khoá đích.
  Future<ApiResult<List<Map<String, dynamic>>>> myCourses();

  /// GET /videos/upload/incomplete.
  Future<ApiResult<List<Map<String, dynamic>>>> incomplete();

  /// Chạy cả phiên upload. [resumeId]: tiếp phiên cũ (file phải trùng tên +
  /// dung lượng). [onSession] nhận phiên ngay khi có (để tiếp/huỷ sau),
  /// [onProgress] 0..1. Huỷ [cancelToken] dừng request đang chạy và trả
  /// `success(null)`; xong thì trả body `complete`.
  Future<ApiResult<Map<String, dynamic>?>> upload({
    required File file,
    required String fileName,
    required String resourceId,
    String? resumeId,
    required CancelToken cancelToken,
    void Function(Map<String, dynamic> session)? onSession,
    void Function(double progress)? onProgress,
  });

  /// GET /videos/upload/:id/status.
  Future<ApiResult<Map<String, dynamic>>> status(String uploadId);

  /// POST /videos/upload/:id/reprocess.
  Future<ApiResult<void>> reprocess(String uploadId);

  /// DELETE /videos/upload/:id (huỷ phiên dở).
  Future<ApiResult<void>> abort(String uploadId);
}
