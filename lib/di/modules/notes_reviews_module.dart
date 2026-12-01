import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/course/data/note_api_client.dart';
import 'package:study/features/course/repository/note_repository.dart';

@module
abstract class NotesReviewsModule {
  @lazySingleton
  NoteApiClient provideNoteApiClient(Dio dio) => NoteApiClient(dio);

  @lazySingleton
  NoteRepository provideNoteRepository(NoteApiClient api) =>
      NoteRepositoryImpl(api);
}
