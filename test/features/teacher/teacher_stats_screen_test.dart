import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/stats/teacher_analytics_screen.dart';

import '../../support/screen_fixtures.dart';
import '../../support/teacher_phase_account_fixtures.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/livestream') {
      return {
        'data': [
          {'id': 'live', 'title': 'Ôn tập phân số'},
        ],
      };
    }
    if (path == '/courses/mine') {
      return {
        'data': {
          'courses': [
            {'id': 'course', 'title': 'Toán 6'},
          ],
        },
      };
    }
    if (path.contains('/sections')) {
      return {
        'data': [
          {
            'id': 's',
            'lessons': [
              {'id': 'l', 'title': 'Bài 1'},
            ],
          },
        ],
      };
    }
    if (path == '/teacher/courses/course/rewind-heatmap') {
      return {'data': teacherAccountFixtureData(path)};
    }
    if (path == '/teacher-profiles/me') {
      return {
        'data': {
          'id': 'p',
          'approval_status': 'rejected',
          'rejection_reason': 'Thiếu ảnh chứng chỉ',
          'can_resubmit': true,
          'resubmission_count': 1,
          'max_resubmissions': 3,
          'specialization': 'Toán',
          'experience_years': 8,
        },
      };
    }
    return {'data': teacherAccountFixtureData(path) ?? <dynamic>[]};
  }
}

void main() {
  setUp(setUpScreenFixtures);
  tearDown(() async => GetIt.instance.reset());
  final api = _Api();
  group('TeacherAnalyticsScreen', () {
    testWidgets('should load each tab from its own endpoint', (tester) async {
      await mockNetworkImagesFor(() async {
        await pumpScreenFixture(
          tester,
          TeacherAnalyticsScreen(api: api),
          size: const Size(360, 800),
        );
        expect(find.textContaining('17 đã vào'), findsOneWidget);
        await tester.tap(find.text('Bài kiểm tra'));
        await tester.pumpAndSettle();
        expect(find.textContaining('58% sai'), findsOneWidget);
        await tester.tap(find.text('Tất cả câu'));
        await tester.pumpAndSettle();
        expect(find.textContaining('đúng lần đầu'), findsWidgets);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Video'));
        await tester.pumpAndSettle();
        expect(find.text('Nên giải thích thêm'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await disposeScreenFixture(tester);
      });
    });
  });
}
