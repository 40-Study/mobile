import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'note_api_client.g.dart';

/// Ghi chú bài học theo mốc video — mọi route cần auth.
@RestApi()
abstract class NoteApiClient {
  factory NoteApiClient(Dio dio, {String baseUrl}) = _NoteApiClient;

  @GET('/api/lessons/{lessonId}/notes')
  Future<HttpResponse<dynamic>> getLessonNotes(
    @Path('lessonId') String lessonId,
  );

  @POST('/api/lessons/{lessonId}/notes')
  Future<HttpResponse<dynamic>> createNote(
    @Path('lessonId') String lessonId,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/courses/{courseId}/notes')
  Future<HttpResponse<dynamic>> getCourseNotes(
    @Path('courseId') String courseId, {
    @Query('section_id') String? sectionId,
    @Query('sort') String? sort,
  });

  @PUT('/api/notes/{id}')
  Future<HttpResponse<dynamic>> updateNote(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/notes/{id}')
  Future<HttpResponse<dynamic>> deleteNote(@Path('id') String id);
}
