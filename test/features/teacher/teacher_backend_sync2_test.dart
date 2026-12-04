import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/l10n/app_localizations.dart';

/// API giả không qua Dio (tránh timer treo khi màn gọi API lúc dispose).
class _FakeApi extends TeacherApi {
  _FakeApi(this.respond)
    : super(dio: Dio(BaseOptions(baseUrl: 'https://example.test')));
  final Future<dynamic> Function(RequestOptions) respond;

  Future<dynamic> _call(String method, String path, Object? data) => respond(
    RequestOptions(
      method: method,
      path: path.startsWith('/api/') ? path : '/api$path',
      data: data,
    ),
  );

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _call('GET', path, null);
  @override
  Future<dynamic> post(String path, {dynamic data}) =>
      _call('POST', path, data);
  @override
  Future<dynamic> put(String path, {dynamic data}) => _call('PUT', path, data);
  @override
  Future<dynamic> delete(String path, {dynamic data}) =>
      _call('DELETE', path, data);
}

TeacherApi _api(Future<dynamic> Function(RequestOptions) respond) =>
    _FakeApi(respond);

DioException _badRequest(RequestOptions r, Map<String, dynamic> body) =>
    DioException(
      requestOptions: r,
      response: Response(requestOptions: r, statusCode: 400, data: body),
      type: DioExceptionType.badResponse,
    );

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

/// Màn gốc có nút mở [screen] để màn con pop được; ghi lại kết quả pop.
Widget _host(Widget screen, List<Object?> results) => _app(
  Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        key: const Key('open'),
        onPressed: () async => results.add(
          await Navigator.push<Object?>(
            context,
            MaterialPageRoute(builder: (_) => screen),
          ),
        ),
        child: const Text('open'),
      ),
    ),
  ),
);

/// Màn cao để form dài dựng đủ (dòng lỗi ở cuối ListView).
void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));

  group('TeacherAssignmentEditor language', () {
    const initial = {
      'id': 'a1',
      'title': 'Tổng hai số',
      'description': 'Đọc a, b in a+b',
      'difficulty': 'easy',
      'language': ['python'],
      'type': 'homework',
    };
    Finder languages() =>
        find.widgetWithText(TextField, l10n.teacherAssignmentFieldLanguages);

    testWidgets('should not send an empty language list (BE min=1)', (
      tester,
    ) async {
      _tall(tester);
      final puts = <Object?>[];
      final api = _api((r) async {
        puts.add(r.data);
        return {'data': initial};
      });
      await tester.pumpWidget(
        _host(TeacherAssignmentEditor(api: api, initial: initial), []),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();

      await tester.enterText(languages(), ' , ');
      await tester.tap(find.byKey(const Key('teacher_assignment_editor_save')));
      await tester.pumpAndSettle();
      expect(puts, isEmpty);
      expect(find.text(l10n.teacherAssignmentLanguageRequired), findsOneWidget);

      await tester.enterText(languages(), 'python, , go');
      await tester.tap(find.byKey(const Key('teacher_assignment_editor_save')));
      await tester.pumpAndSettle();
      expect(puts, hasLength(1));
      expect((puts.single as Map)['language'], ['python', 'go']);
    });

    testWidgets('should map ERR_INVALID_TIME from BE to a readable message', (
      tester,
    ) async {
      _tall(tester);
      final api = _api(
        (r) async => throw _badRequest(r, {
          'code': 'ERR_INVALID_TIME',
          'message': 'end_time phải theo định dạng RFC3339.',
        }),
      );
      await tester.pumpWidget(
        _host(TeacherAssignmentEditor(api: api, initial: initial), []),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_assignment_editor_save')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.teacherAssignmentInvalidTimes), findsOneWidget);
    });

    test('should map assignment time codes and keep ERR_VALIDATION', () {
      String message(Map<String, dynamic> body) {
        final r = RequestOptions(path: '/assignments');
        return teacherErrorMessage(_badRequest(r, body), l10n: l10n);
      }

      expect(
        message({'code': 'ERR_INVALID_TIME_RANGE', 'message': 'x'}),
        l10n.teacherAssignmentDeadlineAfterStart,
      );
      expect(
        message({'code': 'ERR_VALIDATION', 'message': 'x'}),
        l10n.teacherErrorValidation,
      );
    });
  });

  group('TeacherAssignmentDetail can_write', () {
    TeacherApi detailApi(bool? canWrite) => _api((r) async {
      if (r.path == '/api/assignments/a1') {
        return {
          'data': {
            'id': 'a1',
            'title': 'Tổng hai số',
            'is_published': false,
            'language': ['python'],
            'can_write': ?canWrite,
          },
        };
      }
      return {'data': <dynamic>[]};
    });

    Future<void> open(
      WidgetTester tester,
      TeacherApi api,
      bool fallback,
    ) async {
      await tester.pumpWidget(
        _app(TeacherAssignmentDetail(api: api, id: 'a1', canWrite: fallback)),
      );
      await tester.pumpAndSettle();
    }

    Finder publish() =>
        find.widgetWithText(FilledButton, l10n.teacherAssignmentPublish);

    Future<bool> hasEdit(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();
      final found = find.text(l10n.teacherAssignmentEdit).evaluate().isNotEmpty;
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      return found;
    }

    testWidgets('should hide edit/publish when BE says can_write=false', (
      tester,
    ) async {
      await open(tester, detailApi(false), true);
      expect(publish(), findsNothing);
      expect(await hasEdit(tester), isFalse);
    });

    testWidgets('should allow edit/publish when BE says can_write=true', (
      tester,
    ) async {
      await open(tester, detailApi(true), false);
      expect(publish(), findsOneWidget);
      expect(await hasEdit(tester), isTrue);
    });

    testWidgets('should fall back to class permission without can_write', (
      tester,
    ) async {
      await open(tester, detailApi(null), true);
      expect(publish(), findsOneWidget);
    });
  });

  group('live end refresh', () {
    testWidgets('should pop true from the live room after ending', (
      tester,
    ) async {
      final posts = <String>[];
      final api = _api((r) async {
        if (r.method == 'POST') posts.add(r.path);
        if (r.path == '/api/livestream/live') {
          return {
            'data': {'id': 'live', 'title': 'Buổi 13', 'status': 'live'},
          };
        }
        return {'data': <dynamic>[]};
      });
      final results = <Object?>[];
      await tester.pumpWidget(
        _host(
          TeacherLiveRoomScreen(
            api: api,
            sessionId: 'live',
            joinData: const {'role': 'teacher'},
          ),
          results,
        ),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_live_end')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Kết thúc'));
      await tester.pumpAndSettle();
      expect(posts, contains('/api/livestream/live/end'));
      expect(results, [true]);
    });

    testWidgets('should reload the class session after leaving live', (
      tester,
    ) async {
      var sessionLoads = 0;
      final api = _api((r) async {
        if (r.path == '/api/classes/class') {
          return {
            'data': {'id': 'class', 'name': 'Toán', 'can_manage': true},
          };
        }
        if (r.path == '/api/classes/class/sessions/s1') {
          sessionLoads++;
          return {
            'data': {
              'id': 's1',
              'date': '2099-10-14',
              'start_time': '08:00',
              'end_time': '09:00',
              'status': 'scheduled',
              'livestream_session_id': 'live',
            },
          };
        }
        if (r.path == '/api/livestream/live') {
          return {
            'data': {'id': 'live', 'title': 'Buổi 13', 'status': 'ended'},
          };
        }
        return {'data': <dynamic>[]};
      });
      await tester.pumpWidget(
        _app(
          TeacherSessionScreen(
            api: api,
            classId: 'class',
            sessionId: 's1',
            workplaceLabel: 'Cá nhân',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(sessionLoads, 1);

      final tile = find.text(l10n.teacherSchedLiveOfClass);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(l10n.teacherLiveSessionTitle), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(sessionLoads, 2);
    });
  });

  group('TeacherLeaveRequest review', () {
    const reviewed = '2026-12-03T07:30:00Z';

    test('should parse reviewed_at', () {
      final r = TeacherLeaveRequest({'reviewed_at': reviewed});
      expect(r.reviewedAt, DateTime.parse(reviewed).toLocal());
      expect(TeacherLeaveRequest({}).reviewedAt, isNull);
    });

    testWidgets('should show "Duyệt lúc" on reviewed requests only', (
      tester,
    ) async {
      final api = _api(
        (r) async => {
          'data': {
            'items': [
              {
                'id': 'lr1',
                'class_name': 'Toán 9A',
                'session_date': '2026-12-04',
                'start_time': '19:00',
                'reason': 'Ốm',
                'status': 'approved',
                'reviewed_at': reviewed,
              },
              {
                'id': 'lr2',
                'class_name': 'Lý 9B',
                'session_date': '2026-12-05',
                'start_time': '19:00',
                'reason': 'Bận',
                'status': 'pending',
              },
            ],
          },
        },
      );
      await tester.pumpWidget(_app(TeacherLeaveRequestsScreen(api: api)));
      await tester.pumpAndSettle();
      final at = DateTime.parse(reviewed).toLocal();
      final text = tester.widget<Text>(
        find.byKey(const Key('teacher_leave_reviewed_at_lr1')),
      );
      expect(text.data, startsWith('Duyệt lúc '));
      expect(text.data, contains(DateFormat('HH:mm').format(at)));
      expect(
        find.byKey(const Key('teacher_leave_reviewed_at_lr2')),
        findsNothing,
      );
    });
  });
}
