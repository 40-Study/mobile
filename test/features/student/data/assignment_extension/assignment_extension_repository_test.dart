import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/assignment_extension/assignment_extension_repository.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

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

// Đúng dạng dto.ExtensionRequestDTO (trường omitempty có thể vắng)
Map<String, Object?> _dto({
  String id = 'e1',
  String status = 'pending',
  String createdAt = '2026-12-04T14:30:00Z',
  String? note,
  String? approvedUntil,
}) => {
  'id': id,
  'assignment_id': 'a1',
  'student_id': 's1',
  'student_name': 'Lan',
  'reason': 'Em bị sốt',
  'requested_days': 2,
  'requested_until': '2026-12-07T16:59:00Z',
  'status': status,
  'review_note': ?note,
  'approved_until': ?approvedUntil,
  'created_at': createdAt,
};

void main() {
  late _Adapter adapter;
  late AssignmentExtensionRepository repo;

  setUp(() {
    adapter = _Adapter();
    repo = AssignmentExtensionRepository(
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );
  });

  group('AssignmentExtensionRepository.list', () {
    test('should parse own requests newest first', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': [
            _dto(
              id: 'old',
              status: 'rejected',
              note: ' Cố lên ',
              createdAt: '2026-12-01T00:00:00Z',
            ),
            _dto(
              id: 'new',
              status: 'approved',
              approvedUntil: '2026-12-08T16:59:00Z',
            ),
            {'id': 'bad', 'status': 'unknown'},
          ],
        },
      );

      final result = await repo.list('a1');

      expect(
        adapter.calls.single.path,
        '/api/assignments/a1/extension-requests',
      );
      final items = result.valueOrNull!;
      expect(items.map((e) => e.id), ['new', 'old']);
      expect(items.first.status, ExtensionRequestStatus.approved);
      expect(items.first.approvedUntil, DateTime.utc(2026, 12, 8, 16, 59));
      expect(items.last.reviewNote, 'Cố lên');
      expect(items.last.requestedUntil, DateTime.utc(2026, 12, 7, 16, 59));
    });

    test('should treat null data as no request', () async {
      adapter.respond = (_) => (200, {'data': null});
      expect((await repo.list('a1')).valueOrNull, isEmpty);
    });
  });

  group('AssignmentExtensionRepository.create', () {
    test('should send trimmed reason and RFC3339 UTC without millis', () async {
      adapter.respond = (_) => (201, {'data': _dto()});

      final result = await repo.create(
        'a1',
        reason: '  Em bị sốt  ',
        until: DateTime.utc(2026, 12, 7, 16, 59, 0, 123),
      );

      final call = adapter.calls.single;
      expect(call.method, 'POST');
      expect(call.path, '/api/assignments/a1/extension-requests');
      expect(call.data, {
        'reason': 'Em bị sốt',
        'requested_until': '2026-12-07T16:59:00.000Z',
      });
      expect(result.valueOrNull?.status, ExtensionRequestStatus.pending);
    });

    test('should keep backend code on business errors', () async {
      adapter.respond = (_) => (
        400,
        {
          'code': 'EXTENSION_TOO_LONG',
          'message': 'Chỉ xin gia hạn tối đa 30 ngày sau hạn nộp.',
        },
      );

      final failure = (await repo.create(
        'a1',
        reason: 'x',
        until: DateTime.utc(2027),
      )).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect(failure?.code, ExtensionErrorCode.tooLong);
    });
  });

  group('StudentAssignment effective deadline', () {
    test('should use effective_end_time as due and keep end_time', () {
      final a = StudentAssignment.tryParse({
        'id': 'a',
        'title': 'A',
        'end_time': '2026-12-05T16:59:00Z',
        'effective_end_time': '2026-12-07T16:59:00Z',
        'extension_until': '2026-12-07T16:59:00Z',
        'has_extension': true,
      })!;

      expect(a.dueDate, DateTime.utc(2026, 12, 7, 16, 59));
      expect(a.endTime, DateTime.utc(2026, 12, 5, 16, 59));
      expect(a.hasExtension, isTrue);
      // Quá hạn gốc nhưng còn trong hạn được gia hạn → vẫn cần làm
      expect(
        a.statusAt(DateTime.utc(2026, 12, 6)),
        StudentAssignmentStatus.todo,
      );
      expect(a.withCourse(courseName: 'C').dueDate, a.dueDate);
    });

    test('should fall back to end_time without effective_end_time', () {
      final a = StudentAssignment.tryParse({
        'id': 'a',
        'title': 'A',
        'end_time': '2026-12-05T16:59:00Z',
      })!;
      expect(a.dueDate, a.endTime);
      expect(a.hasExtension, isFalse);
    });
  });
}
