import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

class _Api extends Mock implements ParentHomeApiClient {}

HttpResponse<dynamic> _assignmentsResponse(
  List<Map<String, dynamic>> items, {
  int? total,
  int page = 1,
  int pageSize = 20,
}) {
  final body = {
    'message': 'success',
    'data': {
      'assignments': items,
      'total': total ?? items.length,
      'page': page,
      'page_size': pageSize,
    },
  };
  return HttpResponse<dynamic>(
    body,
    Response<dynamic>(requestOptions: RequestOptions(), data: body),
  );
}

void main() {
  group('ParentLearningRepositoryImpl', () {
    late _Api api;
    const childId = 'real-child';

    final future = DateTime.now().add(const Duration(days: 5));
    final items = [
      {
        'id': 'asg-1',
        'title': 'Bài tập Python 1',
        'status': 'not_started',
        'due_date': future.toIso8601String(),
        'submission_count': 0,
      },
      {
        'id': 'asg-2',
        'title': 'Đồ án cuối kỳ',
        'status': 'completed',
        'class_name': 'Lớp Lập trình',
        'submission_count': 2,
      },
    ];

    setUp(() => api = _Api());

    ParentLearningRepositoryImpl repoWith({required bool preview}) =>
        ParentLearningRepositoryImpl(
          apiClient: api,
          enablePreviewFallback: preview,
        );

    test('getHomeworkList should map real status and due_date', () async {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => _assignmentsResponse(items));

      final list = (await repoWith(
        preview: false,
      ).getHomeworkList(childId)).items;

      expect(list.map((e) => e.id), ['asg-1', 'asg-2']);
      expect(list[0].status, ParentHomeworkStatus.notStarted);
      expect(list[0].isUrgent, isFalse);
      expect(list[0].dueDate, isNotNull);
      expect(list[0].teacherName, isNull);
      expect(list[1].status, ParentHomeworkStatus.completed);
      expect(list[1].subjectName, 'Lớp Lập trình');
    });

    test('getHomeworkList should fetch every page until total', () async {
      when(
        () => api.getAssignments(
          childId,
          page: 1,
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async => _assignmentsResponse([items[0]], total: 2, pageSize: 1),
      );
      when(
        () => api.getAssignments(
          childId,
          page: 2,
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async =>
            _assignmentsResponse([items[1]], total: 2, page: 2, pageSize: 1),
      );

      final list = (await repoWith(
        preview: false,
      ).getHomeworkList(childId)).items;

      expect(list.map((e) => e.id), ['asg-1', 'asg-2']);
      verifyNever(
        () => api.getAssignments(
          childId,
          page: 3,
          pageSize: any(named: 'pageSize'),
        ),
      );
    });

    void stubAssignmentPages(int total) {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((inv) async {
        final page = inv.namedArguments[#page] as int;
        final start = (page - 1) * 50;
        final count = (total - start).clamp(0, 50);
        return _assignmentsResponse(
          [
            for (var i = start; i < start + count; i++)
              {'id': 'asg-$i', 'title': 'Bài $i', 'status': 'not_started'},
          ],
          total: total,
          page: page,
          pageSize: 50,
        );
      });
    }

    test('getHomeworkList should keep loading past 1000 items', () async {
      stubAssignmentPages(1001);

      final list = (await repoWith(
        preview: false,
      ).getHomeworkList(childId)).items;

      expect(list, hasLength(1001));
      expect(list.last.id, 'asg-1000');
    });

    test(
      'getHomeworkList should flag partial when list exceeds page cap',
      () async {
        // Cap 200 trang x 50 => bài thứ 10001 không tải được
        stubAssignmentPages(10001);

        final result = await repoWith(preview: false).getHomeworkList(childId);

        expect(result.items, hasLength(10000));
        expect(result.totalCount, 10001);
        expect(result.isComplete, isFalse);
      },
    );

    test('getHomeworkList should flag complete list', () async {
      stubAssignmentPages(1001);

      final result = await repoWith(preview: false).getHomeworkList(childId);

      expect(result.isComplete, isTrue);
      expect(result.totalCount, 1001);
    });

    test('getHomeworkDetail should find item past 1000th', () async {
      stubAssignmentPages(1001);

      final detail = await repoWith(
        preview: false,
      ).getHomeworkDetail('asg-1000', childId: childId);

      expect(detail, isNotNull);
      expect(detail!.title, 'Bài 1000');
    });

    test('getHomeworkList should rethrow API error even with preview', () {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      expect(
        repoWith(preview: true).getHomeworkList(childId),
        throwsA(isA<DioException>()),
      );
    });

    test('getHomeworkList should return empty for empty API list', () async {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => _assignmentsResponse(const []));

      final list = (await repoWith(
        preview: true,
      ).getHomeworkList(childId)).items;
      expect(list, isEmpty);
    });

    test(
      'getHomeworkList should not return mock child data without preview',
      () async {
        when(
          () => api.getAssignments(
            ParentLearningRepositoryImpl.studentMinhId,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenAnswer((_) async => _assignmentsResponse(const []));

        final result = await repoWith(
          preview: false,
        ).getHomeworkList(ParentLearningRepositoryImpl.studentMinhId);
        expect(result.items, isEmpty);
      },
    );

    test('getHomeworkDetail should return matching real item by id', () async {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => _assignmentsResponse(items));
      final repo = repoWith(preview: true);

      final first = await repo.getHomeworkDetail('asg-1', childId: childId);
      final second = await repo.getHomeworkDetail('asg-2', childId: childId);

      expect(first?.id, 'asg-1');
      expect(first?.title, 'Bài tập Python 1');
      expect(second?.id, 'asg-2');
      expect(second?.title, 'Đồ án cuối kỳ');
      expect(first?.isPreview, isFalse);
      expect(second?.isPreview, isFalse);
    });

    test('getHomeworkDetail should return null for unknown real id', () async {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => _assignmentsResponse(items));

      final detail = await repoWith(
        preview: true,
      ).getHomeworkDetail('missing', childId: childId);
      expect(detail, isNull);
    });

    test('getHomeworkDetail should rethrow API error, not sample', () {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          response: Response<dynamic>(
            requestOptions: RequestOptions(),
            statusCode: 403,
          ),
        ),
      );

      expect(
        repoWith(preview: true).getHomeworkDetail('asg-1', childId: childId),
        throwsA(isA<DioException>()),
      );
    });

    test(
      'getHomeworkDetail should return labeled sample only in preview',
      () async {
        final detail = await repoWith(preview: true).getHomeworkDetail(
          'hw-minh-toan-1',
          childId: ParentLearningRepositoryImpl.studentMinhId,
        );
        expect(detail?.isPreview, isTrue);
        verifyNever(
          () => api.getAssignments(
            any(),
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        );
      },
    );

    test('getHomeworkDetail should never return hw-generic sample', () async {
      final detail = await repoWith(preview: true).getHomeworkDetail(
        'unknown-id',
        childId: ParentLearningRepositoryImpl.studentMinhId,
      );
      expect(detail, isNull);
    });
  });
}
