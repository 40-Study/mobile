import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'student_it_harness.dart';

void main() {
  group('FakeBackend', () {
    test('should route by method and path params and record calls', () async {
      final backend = FakeBackend()
        ..reply('GET', '/api/courses/:id', 200, ok({'id': 'c1'}));
      final dio = fakeDio(backend);

      final res = await dio.get<Map<String, dynamic>>('/api/courses/c1');

      expect(res.data!['data'], {'id': 'c1'});
      expect(backend.callsTo('GET', '/api/courses/:id'), hasLength(1));
    });

    test('should answer 404 for an unregistered route', () async {
      final dio = fakeDio(FakeBackend());
      await expectLater(
        dio.get<Object?>('/api/unknown'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            404,
          ),
        ),
      );
    });

    testWidgets('should render at every student viewport', (tester) async {
      for (final size in kStudentViewports.values) {
        setViewport(tester, size, textScale: 1.3);
        await tester.pumpWidget(studentApp(const Scaffold(body: Text('ok'))));
        expect(find.text('ok'), findsOneWidget);
        expectNoRenderErrors(tester);
      }
    });
  });
}
