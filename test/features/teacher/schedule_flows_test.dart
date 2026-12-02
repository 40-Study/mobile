import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';

class _MemoryStore extends TeacherAttendanceDraftStore {
  _MemoryStore();
  final data = <String, Map<String, TeacherAttendanceEntry>>{};
  @override
  Future<Map<String, TeacherAttendanceEntry>?> read(String sessionId) async =>
      data[sessionId];
  @override
  Future<bool> write(
    String sessionId,
    Map<String, TeacherAttendanceEntry> rows,
  ) async {
    data[sessionId] = Map.of(rows);
    return true;
  }

  @override
  Future<void> clear(String sessionId) async => data.remove(sessionId);
}

/// API giả theo path; respond ném DioException để mô phỏng mạng/BE.
TeacherApi _api(Future<dynamic> Function(RequestOptions) respond) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              data: await respond(options),
              statusCode: 200,
            ),
          );
        } on DioException catch (e) {
          handler.reject(e);
        }
      },
    ),
  );
  return TeacherApi(dio: dio);
}

Map<String, dynamic>? _classRead(RequestOptions r) {
  if (r.path == '/api/classes/class') {
    return {
      'data': {'id': 'class', 'can_manage': true},
    };
  }
  if (r.path.endsWith('/students')) {
    return {
      'data': {
        'students': [
          {'student_id': 'one', 'full_name': 'An'},
          {'student_id': 'two', 'full_name': 'Bình'},
        ],
        'total': 2,
      },
    };
  }
  return null;
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  group('TeacherAttendanceScreen', () {
    testWidgets(
      'should fill only unmarked students when marking whole class present',
      (tester) async {
        final api = _api((r) async {
          final c = _classRead(r);
          if (c != null) return c;
          if (r.path.endsWith('/attendances')) {
            return {
              'data': [
                {'id': 'a2', 'student_id': 'two', 'status': 'absent'},
              ],
            };
          }
          return {'data': <dynamic>[]};
        });
        await tester.pumpWidget(
          _app(
            TeacherAttendanceScreen(
              api: api,
              classId: 'class',
              sessionId: 'session',
              title: 'Toán',
              draftStore: _MemoryStore(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attendance_mark_all')));
        await tester.pumpAndSettle();
        expect(find.text('Có mặt'), findsOneWidget);
        expect(find.text('Vắng'), findsOneWidget);
        expect(find.text('Đã đặt 1 học sinh: Có mặt'), findsOneWidget);
      },
    );

    testWidgets('should PUT a changed existing record instead of bulk create', (
      tester,
    ) async {
      final writes = <String>[];
      final api = _api((r) async {
        final c = _classRead(r);
        if (c != null) return c;
        if (r.method != 'GET') {
          writes.add('${r.method} ${r.path} ${r.data}');
          return {'data': true};
        }
        if (r.path.endsWith('/attendances')) {
          return {
            'data': [
              {'id': 'a1', 'student_id': 'one', 'status': 'present'},
              {'id': 'a2', 'student_id': 'two', 'status': 'present'},
            ],
          };
        }
        return {'data': <dynamic>[]};
      });
      await tester.pumpWidget(
        _app(
          TeacherAttendanceScreen(
            api: api,
            classId: 'class',
            sessionId: 'session',
            title: 'Toán',
            draftStore: _MemoryStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_row_two')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_two_late')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_save')));
      await tester.pumpAndSettle();
      expect(writes, [
        'PUT /api/sessions/session/attendances/a2 {status: late, note: }',
      ]);
    });

    testWidgets('should keep the draft on the device when the network fails', (
      tester,
    ) async {
      final store = _MemoryStore();
      final api = _api((r) async {
        final c = _classRead(r);
        if (c != null) return c;
        if (r.method == 'POST') {
          throw DioException(
            requestOptions: r,
            type: DioExceptionType.connectionError,
          );
        }
        return {'data': <dynamic>[]};
      });
      await tester.pumpWidget(
        _app(
          TeacherAttendanceScreen(
            api: api,
            classId: 'class',
            sessionId: 'session',
            title: 'Toán',
            draftStore: store,
            retryEvery: const Duration(hours: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_mark_all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attendance_save')));
      await tester.pumpAndSettle();
      expect(store.data['session']?.length, 2);
      expect(find.textContaining('Đã lưu tạm trên máy'), findsWidgets);
      expect(find.text('Chờ gửi…'), findsOneWidget);
    });

    testWidgets(
      'should ask to reload instead of overwriting when another teacher saved',
      (tester) async {
        var reads = 0;
        final api = _api((r) async {
          final c = _classRead(r);
          if (c != null) return c;
          if (r.path.endsWith('/bulk')) {
            throw DioException(
              requestOptions: r,
              response: Response(
                requestOptions: r,
                statusCode: 400,
                data: {
                  'message': 'attendance already recorded for student one',
                },
              ),
              type: DioExceptionType.badResponse,
            );
          }
          if (r.path.endsWith('/attendances')) reads++;
          return {'data': <dynamic>[]};
        });
        await tester.pumpWidget(
          _app(
            TeacherAttendanceScreen(
              api: api,
              classId: 'class',
              sessionId: 'session',
              title: 'Toán',
              draftStore: _MemoryStore(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attendance_mark_all')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attendance_save')));
        await tester.pumpAndSettle();
        expect(find.text('Buổi đã được điểm danh'), findsOneWidget);
        await tester.tap(find.text('Tải bản mới nhất'));
        await tester.pumpAndSettle();
        expect(reads, 2);
        expect(find.text('Chưa điểm'), findsNWidgets(2));
      },
    );
  });

  group('teacherSessionConflicts', () {
    test('should flag both overlapping sessions but not cancelled ones', () {
      final klass = TeacherClassData({'id': 'c', 'name': 'A'});
      TeacherOccurrence s(String start, String end, {String status = 'x'}) =>
          TeacherOccurrence(
            json: {
              'session_id': '$start$status',
              'start_time': start,
              'end_time': end,
              'status': status,
            },
            date: DateTime(2026, 12, 2),
            classData: klass,
          );
      final a = s('19:00', '20:30');
      final b = s('20:00', '21:00');
      final c = s('21:00', '22:00');
      final d = s('19:30', '20:00', status: 'cancelled');
      expect(teacherSessionConflicts([a, b, c, d]), {a, b});
    });
  });

  group('TeacherLeaveRequestsScreen', () {
    testWidgets('should cancel a pending request after confirming', (
      tester,
    ) async {
      final cancels = <String>[];
      final api = _api((r) async {
        if (r.method == 'POST') {
          cancels.add(r.path);
          return {'data': true};
        }
        return {
          'data': {
            'items': [
              {
                'id': 'lr1',
                'class_name': 'Toán 9A',
                'session_number': 14,
                'session_date': '2026-12-04',
                'start_time': '19:00',
                'reason': 'Ốm',
                'status': cancels.isEmpty ? 'pending' : 'cancelled',
              },
            ],
          },
        };
      });
      await tester.pumpWidget(_app(TeacherLeaveRequestsScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.text('Toán 9A · Buổi 14'), findsOneWidget);
      await tester.tap(find.text('Toán 9A · Buổi 14'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Huỷ đơn'));
      await tester.pumpAndSettle();
      expect(cancels, ['/api/me/leave-requests/lr1/cancel']);
      expect(find.text('Đã huỷ'), findsWidgets);
    });
  });
}
