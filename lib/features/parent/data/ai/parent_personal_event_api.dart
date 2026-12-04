import 'package:dio/dio.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/repository/analytics/parent_report_request.dart';

/// Sự kiện lịch cá nhân gửi `POST /me/events` (dto.CreatePersonalEventDTO).
class ParentPersonalEventDraft {
  const ParentPersonalEventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.description,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final String? description;

  Map<String, dynamic> toJson() => {
    'title': title,
    'start_time': rfc3339(start),
    'end_time': rfc3339(end),
    'is_all_day': false,
    if (description != null && description!.trim().isNotEmpty)
      'description': description!.trim(),
  };

  /// Backend parse `time.RFC3339`: gửi UTC, bỏ phần mili giây.
  static String rfc3339(DateTime t) {
    final utc = t.toUtc();
    final s = DateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second,
    ).toIso8601String();
    return s.replaceFirst('.000Z', 'Z');
  }
}

class ParentPersonalEventApi {
  ParentPersonalEventApi(this._dio);

  final Dio _dio;

  Future<ApiResult<void>> create(ParentPersonalEventDraft draft) =>
      runParentReportRequest(() async {
        await _dio.post<Object?>('/api/me/events', data: draft.toJson());
      });
}
