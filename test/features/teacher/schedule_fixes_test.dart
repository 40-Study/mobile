import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/l10n/app_localizations.dart';

TeacherApi _api(Future<dynamic> Function(RequestOptions) respond) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async => handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          data: await respond(options),
          statusCode: 200,
        ),
      ),
    ),
  );
  return TeacherApi(dio: dio);
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));

  group('teacherSessionTitle', () {
    test('should not repeat "Buổi N" when topic already starts with it', () {
      expect(
        teacherSessionTitle(l10n, number: 14, topic: 'Buổi 14: useEffect'),
        'Buổi 14: useEffect',
      );
      expect(
        teacherSessionTitle(l10n, number: 1, topic: 'Buổi 14: useEffect'),
        'Buổi 1 – Buổi 14: useEffect',
      );
      expect(
        teacherSessionTitle(l10n, number: 3, topic: 'Hooks'),
        'Buổi 3 – Hooks',
      );
      expect(teacherSessionTitle(l10n, fallback: 'Buổi học'), 'Buổi học');
    });
  });

  group('teacherAt', () {
    test('should read session wall-clock time as Asia/Ho_Chi_Minh', () {
      expect(
        teacherAt(DateTime(2026, 10, 14), '08:30'),
        DateTime.utc(2026, 10, 14, 1, 30),
      );
      // 23:30 UTC = 06:30 hôm sau ở VN
      expect(
        teacherVnToday(DateTime.utc(2026, 10, 14, 23, 30)),
        DateTime(2026, 10, 15),
      );
    });
  });

  group('teacherCanMarkAttendance', () {
    final readOnlyClass = TeacherClassData({'id': 'c', 'can_manage': false});
    final managedClass = TeacherClassData({'id': 'c', 'can_manage': true});
    test('should follow viewer.can_mark_attendance from the backend', () {
      expect(
        teacherCanMarkAttendance({
          'viewer': {'can_mark_attendance': true},
        }, readOnlyClass),
        isTrue,
      );
      expect(
        teacherCanMarkAttendance({
          'viewer': {'can_mark_attendance': false},
        }, managedClass),
        isFalse,
      );
    });

    test('should fall back to timetable role then class can_manage', () {
      expect(
        teacherCanMarkAttendance({'teacher_role': 'substitute'}, readOnlyClass),
        isTrue,
      );
      expect(
        teacherCanMarkAttendance({'teacher_role': 'assistant'}, managedClass),
        isFalse,
      );
      expect(teacherCanMarkAttendance(const {}, managedClass), isTrue);
      expect(teacherCanMarkAttendance(const {}, readOnlyClass), isFalse);
    });
  });

  group('teacherAbsenceRequests', () {
    test('should request page_size 50 and fetch every page', () async {
      final pages = <Object?>[];
      final api = _api((request) async {
        pages.add(request.queryParameters['page']);
        expect(request.queryParameters['page_size'], 50);
        expect(request.queryParameters['status'], 'approved');
        final page = request.queryParameters['page'] as int;
        return {
          'data': {
            'items': [
              for (var i = 0; i < (page == 1 ? 50 : 3); i++)
                {'id': '$page-$i', 'session_id': 's', 'student_id': '$i'},
            ],
            'total': 53,
          },
        };
      });
      final rows = await teacherAbsenceRequests(api, status: 'approved');
      expect(pages, [1, 2]);
      expect(rows, hasLength(53));
    });

    test('should parse review_note for leave requests', () async {
      final api = _api(
        (request) async => {
          'data': {
            'items': [
              {'id': 'l1', 'status': 'rejected', 'review_note': 'Trùng lịch'},
            ],
            'total': 1,
          },
        },
      );
      final rows = await teacherLeaveRequests(api);
      expect(rows.single.reviewNote, 'Trùng lịch');
    });
  });

  group('TeacherAttendanceScreen', () {
    Future<dynamic> respond(RequestOptions r, {required bool canMark}) async {
      if (r.path == '/api/classes/class') {
        return {
          'data': {'id': 'class', 'can_manage': false},
        };
      }
      if (r.path == '/api/classes/class/sessions/session') {
        return {
          'data': {
            'id': 'session',
            'date': '2020-01-01',
            'start_time': '08:00',
            'end_time': '09:00',
            'viewer': {
              'teacher_role': canMark ? 'substitute' : 'assistant',
              'can_mark_attendance': canMark,
            },
          },
        };
      }
      if (r.path.endsWith('/students')) {
        return {
          'data': {
            'students': [
              {'student_id': 'one', 'full_name': 'An'},
            ],
            'total': 1,
          },
        };
      }
      return {'data': <Map<String, dynamic>>[]};
    }

    testWidgets(
      'should let a substitute mark attendance on a read-only class',
      (tester) async {
        await tester.pumpWidget(
          _app(
            TeacherAttendanceScreen(
              api: _api((r) => respond(r, canMark: true)),
              classId: 'class',
              sessionId: 'session',
              title: 'Toán',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('attendance_row_one')), findsOneWidget);
        expect(find.text(l10n.teacherAttNoPermission), findsNothing);
      },
    );

    testWidgets('should block attendance when viewer cannot mark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TeacherAttendanceScreen(
            api: _api((r) => respond(r, canMark: false)),
            classId: 'class',
            sessionId: 'session',
            title: 'Toán',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.teacherAttNoPermission), findsOneWidget);
      expect(find.byKey(const Key('attendance_row_one')), findsNothing);
    });
  });

  group('TeacherSessionScreen', () {
    testWidgets(
      'should create a projected occurrence via from-schedule with schedule_id',
      (tester) async {
        final posts = <(String, Object?)>[];
        final api = _api((request) async {
          if (request.method == 'POST') {
            posts.add((request.path, request.data));
            return {
              'data': {'id': 'created'},
            };
          }
          if (request.path == '/api/classes/class') {
            return {
              'data': {'id': 'class', 'name': 'Toán', 'can_manage': true},
            };
          }
          return {
            'data': {
              'id': 'created',
              'date': '2099-10-14',
              'start_time': '08:00',
              'end_time': '09:00',
              'status': 'scheduled',
            },
          };
        });
        await tester.pumpWidget(
          _app(
            TeacherSessionScreen(
              api: api,
              classId: 'class',
              sessionId: null,
              workplaceLabel: 'Cá nhân',
              occurrence: TeacherOccurrence(
                json: {
                  'schedule_id': 'weekly',
                  'start_time': '08:00',
                  'end_time': '09:00',
                },
                date: DateTime(2099, 10, 14),
                classData: TeacherClassData({'id': 'class'}),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('teacher_session_create')));
        await tester.pumpAndSettle();

        expect(posts.single.$1, '/api/classes/class/sessions/from-schedule');
        expect(posts.single.$2, {
          'schedule_id': 'weekly',
          'date': '2099-10-14',
        });
        expect(
          find.byKey(const Key('teacher_open_attendance')),
          findsOneWidget,
        );
      },
    );
  });

  group('TeacherLeaveRequestFormScreen', () {
    testWidgets('should not offer the requesting teacher as substitute', (
      tester,
    ) async {
      // Buổi trong khoảng 60 ngày tới (form chỉ lấy buổi sắp tới)
      final day = teacherDate(DateTime.now().add(const Duration(days: 3)));
      final api = _api((request) async {
        if (request.path == '/api/classes/me') {
          return {
            'data': {
              'classes': [
                {'id': 'class', 'name': 'Toán'},
              ],
            },
          };
        }
        if (request.path == '/api/me/timetable') {
          return {
            'data': {
              'entries': [
                {
                  'session_id': 's1',
                  'class_id': 'class',
                  'date': day,
                  'start_time': '08:00',
                  'end_time': '09:00',
                  'status': 'scheduled',
                },
              ],
            },
          };
        }
        if (request.path.endsWith('/teachers')) {
          return {
            'data': {
              'teachers': [
                {
                  'teacher_id': 'me',
                  'teacher': {'full_name': 'Tôi'},
                },
                {
                  'teacher_id': 'other',
                  'teacher': {'full_name': 'Cô Lan'},
                },
              ],
              'total': 2,
            },
          };
        }
        return {'data': <Map<String, dynamic>>[]};
      });
      await tester.pumpWidget(
        _app(
          TeacherLeaveRequestFormScreen(
            api: api,
            sessionId: 's1',
            currentUserId: () async => 'me',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.teacherLeaveNoSubstitute));
      await tester.pumpAndSettle();

      expect(find.text('Cô Lan'), findsWidgets);
      expect(find.text('Tôi'), findsNothing);
    });
  });

  group('teacherIsAttendanceConflict', () {
    DioException http(int status, Map<String, dynamic> body) {
      final options = RequestOptions(path: '/sessions/s1/attendance');
      return DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: status,
          data: body,
        ),
      );
    }

    test('should detect ATTENDANCE_ALREADY_RECORDED by code', () {
      expect(
        teacherIsAttendanceConflict(
          http(409, {
            'code': 'ATTENDANCE_ALREADY_RECORDED',
            'message': 'Học viên này đã được điểm danh ở buổi học này.',
            'student_id': 'u1',
          }),
        ),
        isTrue,
      );
    });

    test('should not treat CLASS_ARCHIVED as conflict', () {
      expect(
        teacherIsAttendanceConflict(
          http(409, {'code': 'CLASS_ARCHIVED', 'message': 'Lớp đã lưu trữ.'}),
        ),
        isFalse,
      );
    });
  });
}
