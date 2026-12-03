import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_api_client.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/data/submissions/code_submission_repository_impl.dart';

CodeSubmissionRepository? _instance;

/// Repository dùng chung; dựng từ Dio/SharedPreferences/AuthStorage đã có trong
/// container (chưa đăng ký injectable để không đụng file DI sinh tự động).
CodeSubmissionRepository codeSubmissionRepository() {
  if (diContainer.isRegistered<CodeSubmissionRepository>()) {
    return diContainer<CodeSubmissionRepository>();
  }
  return _instance ??= CodeSubmissionRepositoryImpl(
    CodeSubmissionApiClient(diContainer<Dio>()),
    CodeDraftStorage(
      diContainer<SharedPreferences>(),
      userId: () async => (await diContainer<AuthStorage>().getUser())?.id,
    ),
  );
}
