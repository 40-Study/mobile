import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';

/// Trợ lý AI học sinh (A1–A4). Dùng Dio thô vì cần ResponseType.stream cho SSE.
@module
abstract class AiModule {
  @lazySingleton
  AiRepository provideAiRepository(Dio dio) => AiRepositoryImpl(dio);
}
