import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';

import 'fake_adapter.dart';

// Shape thật theo dto.ReportResponseDTO (backend reportDTO.go)
Map<String, Object?> reportJson({
  String id = 'r1',
  String status = 'resolved',
}) => {
  'id': id,
  'reporter_id': 'u1',
  'reporter_name': 'Learner',
  'reported_type': 'review',
  'reported_id': 'rv1',
  'reason': 'inappropriate',
  'description': 'Rude words',
  'status': status,
  'admin_notes': 'Hidden the review',
  'resolved_by': 'admin',
  'resolved_at': '2026-11-17T10:00:00Z',
  'created_at': '2026-11-15T08:00:00Z',
};

void main() {
  group('DioReportsRepository', () {
    late Dio dio;
    late FakeAdapter adapter;
    late DioReportsRepository repository;

    setUp(() {
      adapter = FakeAdapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      repository = DioReportsRepository(dio);
    });
    tearDown(() => dio.close(force: true));

    test('should POST backend field names and enum values', () async {
      adapter
        ..status = 201
        ..body = {'message': 'ok', 'data': reportJson()};
      final result = await repository.create(
        type: ReportTargetType.discussion,
        id: 'd1',
        reason: ReportReason.harassment,
        description: '  bad  ',
      );
      expect(result.isSuccess, isTrue);
      expect(adapter.request.method, 'POST');
      expect(adapter.request.path, '/api/reports/');
      expect(adapter.sentData, {
        'reported_type': 'discussion',
        'reported_id': 'd1',
        'reason': 'harassment',
        'description': 'bad',
      });
    });

    test('should omit empty description', () async {
      adapter.body = {'data': reportJson()};
      await repository.create(
        type: ReportTargetType.user,
        id: 'u2',
        reason: ReportReason.spam,
        description: '   ',
      );
      expect((adapter.sentData! as Map).containsKey('description'), isFalse);
    });

    test('should tag duplicate report with reportDuplicateCode', () async {
      adapter
        ..status = 400
        ..body = {
          'message': 'Failed to create report',
          'error': 'you have already reported this content',
        };
      final result = await repository.create(
        type: ReportTargetType.course,
        id: 'c1',
        reason: ReportReason.copyright,
      );
      expect(result.errorOrNull?.code, reportDuplicateCode);
    });

    test('should tag normalized duplicate report body', () async {
      adapter
        ..status = 400
        ..body = {
          'code': 'ERR_INVALID_REQUEST',
          'message': 'Yêu cầu không hợp lệ, vui lòng kiểm tra lại thông tin.',
          'error': 'you have already reported this content',
        };
      final result = await repository.create(
        type: ReportTargetType.course,
        id: 'c1',
        reason: ReportReason.copyright,
      );
      expect(result.errorOrNull?.code, reportDuplicateCode);
    });

    test('should keep other 400 as plain ServerFailure', () async {
      adapter
        ..status = 400
        ..body = {'message': 'Validation failed', 'errors': <Object>[]};
      final result = await repository.create(
        type: ReportTargetType.course,
        id: 'c1',
        reason: ReportReason.other,
      );
      final failure = result.errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect(failure?.code, isNot(reportDuplicateCode));
    });

    test('should parse nested ReportListDTO from /reports/my', () async {
      adapter.body = {
        'message': 'ok',
        'data': {
          'data': [reportJson(), reportJson(id: 'r2', status: 'weird')],
          'total': 7,
          'page': 2,
          'page_size': 20,
        },
      };
      final result = await repository.myReports(page: 2);
      expect(adapter.request.path, '/api/reports/my');
      expect(adapter.request.queryParameters, {'page': 2, 'page_size': 20});
      final page = result.valueOrNull!;
      expect(page.total, 7);
      expect(page.page, 2);
      final first = page.items.first;
      expect(first.type, ReportTargetType.review);
      expect(first.reason, ReportReason.inappropriate);
      expect(first.status, ReportStatus.resolved);
      expect(first.adminNotes, 'Hidden the review');
      expect(first.createdAt, DateTime.utc(2026, 11, 15, 8).toLocal());
      expect(page.items.last.status, ReportStatus.unknown);
    });

    test('should GET single report by encoded id', () async {
      adapter.body = {'data': reportJson(status: 'pending')};
      final result = await repository.getReport('a/b');
      expect(adapter.request.path, '/api/reports/a%2Fb');
      expect(result.valueOrNull?.status, ReportStatus.pending);
    });
  });
}
