import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_timetable_api_client.g.dart';

/// Thời khoá biểu lặp tuần của con (web tab "Lịch học").
@RestApi()
abstract class ParentTimetableApiClient {
  factory ParentTimetableApiClient(Dio dio, {String baseUrl}) =
      _ParentTimetableApiClient;

  @GET('/api/parent/children/{childId}/timetable')
  Future<HttpResponse<dynamic>> getTimetable(@Path('childId') String childId);
}
