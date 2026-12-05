import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/personal_event/presentation/personal_event_widgets.dart';
import 'package:study/l10n/app_localizations_vi.dart';

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  FutureOr<(int, Object)> Function(RequestOptions) respond = (_) =>
      (200, <String, Object>{'data': <Object>[]});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, data) = await respond(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _json({
  String id = 'e1',
  String start = '2026-12-05T13:00:00Z',
  String end = '2026-12-05T14:00:00Z',
  bool allDay = false,
  int? reminder = 30,
  String? location = 'Thư viện tầng 3',
}) => {
  'id': id,
  'user_id': 'u1',
  'title': 'Ôn thi giữa kỳ',
  'start_time': start,
  'end_time': end,
  'is_all_day': allDay,
  'reminder_minutes': ?reminder,
  'location': ?location,
  'created_at': '2026-12-01T00:00:00Z',
  'updated_at': '2026-12-01T00:00:00Z',
};

void main() {
  late _Adapter adapter;
  late PersonalEventRepository repository;

  setUp(() {
    adapter = _Adapter();
    repository = PersonalEventRepository(
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );
  });

  test('list sends start/end RFC3339 (not start_date) and parses', () async {
    adapter.respond = (_) => (
      200,
      {
        'message': 'ok',
        'data': [
          _json(id: 'b', start: '2026-12-05T13:00:00Z'),
          _json(id: 'a', allDay: true, start: '2026-12-05T00:00:00Z'),
        ],
      },
    );
    final from = DateTime(2026, 12, 5);
    final result = await repository.list(from, DateTime(2026, 12, 6));

    final call = adapter.calls.single;
    expect(call.method, 'GET');
    expect(call.path, '/api/me/events');
    expect(call.queryParameters.keys, containsAll(['start', 'end']));
    expect(call.queryParameters.containsKey('start_date'), isFalse);
    expect(
      call.queryParameters['start'],
      matches(RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$')),
    );
    expect(
      DateTime.parse(call.queryParameters['start'] as String),
      from.toUtc(),
    );
    final events = result.valueOrNull!;
    // Cả ngày lên trước
    expect(events.map((e) => e.id), ['a', 'b']);
    expect(events[1].start, DateTime.utc(2026, 12, 5, 13).toLocal());
    expect(events[1].reminderMinutes, 30);
    expect(events[1].location, 'Thư viện tầng 3');
  });

  test('create omits empty optional fields', () async {
    adapter.respond = (_) => (201, {'data': _json()});
    final draft = PersonalEventDraft(
      title: '  Ôn thi  ',
      start: DateTime.utc(2026, 12, 5, 13),
      end: DateTime.utc(2026, 12, 5, 14),
    );
    final result = await repository.create(draft);

    final call = adapter.calls.single;
    expect(call.method, 'POST');
    expect(call.data, {
      'title': 'Ôn thi',
      'start_time': '2026-12-05T13:00:00Z',
      'end_time': '2026-12-05T14:00:00Z',
      'is_all_day': false,
    });
    expect(result.valueOrNull?.id, 'e1');
  });

  test('update sends only changed fields, clears with empty/0', () async {
    final old = PersonalEvent.fromJson(_json());
    adapter.respond = (_) => (200, {'data': _json(reminder: 0)});
    final draft = PersonalEventDraft(
      title: old.title,
      start: old.start,
      end: old.end.add(const Duration(minutes: 30)),
      location: '',
    );
    await repository.update(old, draft);

    final call = adapter.calls.single;
    expect(call.method, 'PUT');
    expect(call.path, '/api/me/events/e1');
    expect(call.data, {
      'end_time': '2026-12-05T14:30:00Z',
      'location': '',
      'reminder_minutes': 0,
    });
  });

  test('update without changes does not call backend', () async {
    final old = PersonalEvent.fromJson(_json());
    final result = await repository.update(
      old,
      PersonalEventDraft(
        title: old.title,
        start: old.start,
        end: old.end,
        location: old.location!,
        reminderMinutes: 30,
      ),
    );
    expect(adapter.calls, isEmpty);
    expect(result.valueOrNull, same(old));
  });

  test('delete hits /me/events/:id; 400 not found maps to gone text', () async {
    adapter.respond = (_) => (
      400,
      {'message': 'Failed to delete event', 'error': 'event not found'},
    );
    final result = await repository.delete('e9');

    expect(adapter.calls.single.method, 'DELETE');
    expect(adapter.calls.single.path, '/api/me/events/e9');
    final failure = result.errorOrNull!;
    expect(failure, isA<ServerFailure>());
    final l10n = AppLocalizationsVi();
    expect(
      personalEventFailureText(l10n, failure, delete: true),
      l10n.personalEventGone,
    );
    expect(
      personalEventFailureText(l10n, const ServerFailure(), delete: true),
      l10n.personalEventDeleteError,
    );
  });

  test('occursOn covers multi-day and excludes end at midnight', () {
    final e = PersonalEvent(
      id: 'x',
      title: 't',
      start: DateTime(2026, 12, 5, 22),
      end: DateTime(2026, 12, 7),
    );
    expect(e.occursOn(DateTime(2026, 12, 4)), isFalse);
    expect(e.occursOn(DateTime(2026, 12, 5)), isTrue);
    expect(e.occursOn(DateTime(2026, 12, 6)), isTrue);
    expect(e.occursOn(DateTime(2026, 12, 7)), isFalse);
  });

  test('reminder text', () {
    final l10n = AppLocalizationsVi();
    expect(personalEventReminderText(l10n, 0), 'Không nhắc');
    expect(personalEventReminderText(l10n, 30), '30 phút');
    expect(personalEventReminderText(l10n, 120), '2 giờ');
    expect(personalEventReminderText(l10n, 10080), '7 ngày');
  });
}
