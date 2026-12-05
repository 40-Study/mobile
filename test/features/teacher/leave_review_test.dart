import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_review_screen.dart';
import 'package:study/l10n/app_localizations.dart';

/// API giả theo request; respond ném DioException để mô phỏng BE.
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

DioException _err(RequestOptions r, int status, String code) => DioException(
  requestOptions: r,
  response: Response<dynamic>(
    requestOptions: r,
    statusCode: status,
    data: {'code': code, 'message': 'x'},
  ),
);

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

Map<String, dynamic> _request({
  String id = 'lr1',
  String status = 'pending',
  String? substituteId,
  String? substituteName,
}) => {
  'id': id,
  'teacher_id': 'ta',
  'teacher_name': 'Nguyễn Thu Hà',
  'class_id': 'c1',
  'class_name': 'PY-12',
  'session_id': 's1',
  'session_number': 9,
  'session_date': '2026-12-06',
  'start_time': '18:00',
  'end_time': '19:30',
  'reason': 'Ốm',
  'status': status,
  'substitute_teacher_id': ?substituteId,
  'substitute_teacher_name': ?substituteName,
};

Map<String, dynamic> _page(List<Map<String, dynamic>> items) => {
  'success': true,
  'data': {'items': items, 'total': items.length, 'page': 1, 'page_size': 50},
};

final _classTeachers = {
  'data': {
    'teachers': [
      {
        'teacher_id': 'ta',
        'teacher': {'full_name': 'Nguyễn Thu Hà'},
      },
      {
        'teacher_id': 'tam',
        'teacher': {'full_name': 'Lê Văn Tâm'},
      },
      {
        'teacher_id': 'me',
        'teacher': {'full_name': 'Tôi'},
      },
    ],
    'total': 3,
  },
};

AppLocalizations get _vi => lookupAppLocalizations(const Locale('vi'));

void main() {
  group('data', () {
    test('should list review requests from /leave-requests', () async {
      final paths = <String>[];
      final api = _api((r) async {
        paths.add('${r.path}?${r.queryParameters['page_size']}');
        return _page([_request(substituteId: 'tam', substituteName: 'Tâm')]);
      });
      final rows = await teacherLeaveReviewRequests(api);
      expect(paths, ['/api/leave-requests?50']);
      expect(rows.single.teacherName, 'Nguyễn Thu Hà');
      expect(rows.single.teacherId, 'ta');
      expect(rows.single.classId, 'c1');
      expect(rows.single.substituteId, 'tam');
      expect(rows.single.pending, isTrue);
    });

    test('should approve without substitute key when none chosen', () async {
      final bodies = <Object?>[];
      final api = _api((r) async {
        bodies.add(r.data);
        return {'data': _request(status: 'approved')};
      });
      final out = await teacherApproveLeaveRequest(api, 'lr1');
      await teacherApproveLeaveRequest(
        api,
        'lr1',
        substituteTeacherId: 'tam',
        note: '  ok  ',
      );
      expect(out.status, 'approved');
      expect(bodies, [
        <String, dynamic>{},
        {'substitute_teacher_id': 'tam', 'note': 'ok'},
      ]);
    });

    test('should map leave review error codes', () {
      final r = RequestOptions(path: '/x');
      expect(
        teacherLeaveReviewError(_err(r, 409, 'ERR_SUBSTITUTE_BUSY'), _vi),
        _vi.teacherLeaveReviewErrSubstituteBusy,
      );
      expect(
        teacherLeaveReviewError(_err(r, 403, 'ERR_LEAVE_SELF_REVIEW'), _vi),
        _vi.teacherLeaveReviewSelf,
      );
      expect(
        teacherLeaveReviewError(
          _err(r, 409, 'ERR_LEAVE_REQUEST_NOT_PENDING'),
          _vi,
        ),
        _vi.teacherLeaveReviewErrNotPending,
      );
      expect(
        teacherLeaveReviewError(
          _err(r, 400, 'ERR_VALIDATION'),
          _vi,
          reject: true,
        ),
        _vi.teacherLeaveReviewRejectNoteRequired,
      );
    });
  });

  group('tab Cần duyệt', () {
    testWidgets('should hide review tab when /leave-requests is forbidden', (
      tester,
    ) async {
      final api = _api((r) async {
        if (r.path == '/api/leave-requests') {
          throw _err(r, 403, 'ERR_FORBIDDEN');
        }
        return _page([]);
      });
      await tester.pumpWidget(_app(TeacherLeaveRequestsScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_leave_tab_review')), findsNothing);
    });

    testWidgets('should hide review tab when nothing to review', (
      tester,
    ) async {
      final api = _api((r) async => _page([]));
      await tester.pumpWidget(_app(TeacherLeaveRequestsScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_leave_tab_review')), findsNothing);
    });

    testWidgets('should show review tab with pending count', (tester) async {
      final api = _api((r) async {
        if (r.path == '/api/leave-requests') {
          return _page([_request(), _request(id: 'lr2', status: 'approved')]);
        }
        return _page([]);
      });
      await tester.pumpWidget(_app(TeacherLeaveRequestsScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.text('Cần duyệt (1)'), findsOneWidget);
      await tester.tap(find.text('Cần duyệt (1)'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('teacher_leave_review_row_lr1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('teacher_leave_review_row_lr2')),
        findsOneWidget,
      );
    });
  });

  group('chi tiết duyệt', () {
    late List<String> posts;
    late Map<String, dynamic> current;
    DioException? Function(RequestOptions)? failWith;
    // Ứng viên từ BE; null = 403 (lớp cá nhân, không phải chủ lớp)
    List<Map<String, dynamic>>? candidates;
    late List<String> candidateQueries;

    TeacherApi reviewApi() => _api((r) async {
      if (r.method == 'POST') {
        final fail = failWith?.call(r);
        if (fail != null) throw fail;
        posts.add('${r.path} ${jsonEncode(r.data)}');
        current = {
          ...current,
          'status': r.path.endsWith('approve') ? 'approved' : 'rejected',
        };
        return {'data': current};
      }
      if (r.path == '/api/leave-requests') return _page([current]);
      if (r.path == '/api/leave-requests/lr1/substitute-candidates') {
        final keyword = '${r.queryParameters['keyword'] ?? ''}';
        candidateQueries.add(keyword);
        if (candidates == null) throw _err(r, 403, 'ERR_FORBIDDEN');
        return {
          'message': 'success',
          'data': {
            'items': [
              for (final c in candidates!)
                if (keyword.isEmpty ||
                    '${c['full_name']}'.toLowerCase().contains(
                      keyword.toLowerCase(),
                    ))
                  c,
            ],
          },
        };
      }
      if (r.path == '/api/classes/c1/teachers') return _classTeachers;
      return _page([]);
    });

    Future<void> open(WidgetTester tester, {String self = 'me'}) async {
      await tester.pumpWidget(
        _app(
          TeacherLeaveRequestsScreen(
            api: reviewApi(),
            openReview: true,
            currentUserId: () async => self,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_leave_review_row_lr1')));
      await tester.pumpAndSettle();
    }

    setUp(() {
      posts = [];
      failWith = null;
      current = _request();
      candidates = null;
      candidateQueries = [];
    });

    Future<void> approve(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
      await tester.pumpAndSettle();
    }

    group('server candidates', () {
      final serverRows = [
        {
          'id': 'tam',
          'user_name': 'tam',
          'full_name': 'Lê Văn Tâm',
          'busy': false,
        },
        {
          'id': 'bao',
          'user_name': 'bao',
          'full_name': 'Lê Quốc Bảo',
          'busy': false,
        },
        {
          'id': 'linh',
          'user_name': 'linh',
          'full_name': 'Đỗ Mai Linh',
          'busy': true,
        },
      ];

      testWidgets('should list candidates with busy ones disabled', (
        tester,
      ) async {
        candidates = serverRows;
        current = _request(substituteId: 'tam', substituteName: 'Lê Văn Tâm');
        await open(tester);

        expect(candidateQueries, ['']);
        // Danh sách lớp cũ không còn được dùng; "Bạn" không tự thêm
        expect(
          find.byKey(const Key('teacher_leave_review_sub_me')),
          findsNothing,
        );
        expect(find.text(_vi.teacherLeaveReviewProposedSub), findsOneWidget);
        expect(find.text(_vi.teacherSubstituteBusy), findsOneWidget);
        final busy = tester.widget<RadioListTile<String>>(
          find.byKey(const Key('teacher_leave_review_sub_linh')),
        );
        expect(busy.enabled, isFalse);

        final linh = find.byKey(const Key('teacher_leave_review_sub_linh'));
        await tester.ensureVisible(linh);
        await tester.pumpAndSettle();
        await tester.tap(linh, warnIfMissed: false);
        await tester.pumpAndSettle();
        await approve(tester);
        expect(posts, [
          '/api/leave-requests/lr1/approve {"substitute_teacher_id":"tam"}',
        ]);
      });

      testWidgets('should search by keyword after a pause and pick a result', (
        tester,
      ) async {
        candidates = serverRows;
        await open(tester);
        expect(
          find.byKey(const Key('teacher_leave_review_sub_')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key('teacher_leave_review_search')),
          'Bảo',
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(candidateQueries, ['']);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(candidateQueries, ['', 'Bảo']);
        expect(
          find.byKey(const Key('teacher_leave_review_sub_tam')),
          findsNothing,
        );

        await tester.tap(find.byKey(const Key('teacher_leave_review_sub_bao')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
        await tester.pumpAndSettle();
        expect(
          find.text(_vi.teacherLeaveReviewApproveWith('Lê Quốc Bảo')),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
        await tester.pumpAndSettle();
        expect(posts, [
          '/api/leave-requests/lr1/approve {"substitute_teacher_id":"bao"}',
        ]);
      });

      testWidgets('should say when the search finds nobody', (tester) async {
        candidates = serverRows;
        await open(tester);
        await tester.enterText(
          find.byKey(const Key('teacher_leave_review_search')),
          'xyz',
        );
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(find.text(_vi.teacherSubstituteNoResults), findsOneWidget);
      });

      testWidgets(
        'should select a search result outside the initial candidates',
        (tester) async {
          candidates = [
            for (var i = 0; i < 20; i++)
              {'id': 'initial-$i', 'full_name': 'Giáo viên $i', 'busy': false},
          ];
          await open(tester);
          candidates = [
            {'id': 'new', 'full_name': 'Nguyễn Mỹ', 'busy': false},
          ];
          final search = find.byKey(const Key('teacher_leave_review_search'));
          await tester.enterText(search, 'Mỹ');
          await tester.pump(const Duration(milliseconds: 450));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(
            find.byKey(const Key('teacher_leave_review_sub_new')),
          );
          await tester.pumpAndSettle();

          // Xoá bộ lọc vẫn giữ tên người đã chọn cho bước xác nhận.
          await tester.enterText(search, '');
          await tester.pump(const Duration(milliseconds: 450));
          await tester.pumpAndSettle();
          final approveButton = find.byKey(
            const Key('teacher_leave_review_approve'),
          );
          await tester.ensureVisible(approveButton);
          await tester.tap(approveButton);
          await tester.pumpAndSettle();
          expect(
            find.text(_vi.teacherLeaveReviewApproveWith('Nguyễn Mỹ')),
            findsOneWidget,
          );
          await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
          await tester.pumpAndSettle();
          expect(posts, [
            '/api/leave-requests/lr1/approve {"substitute_teacher_id":"new"}',
          ]);
        },
      );

      testWidgets('should fall back to class teachers on 403', (tester) async {
        await open(tester);
        expect(candidateQueries, ['']);
        expect(
          find.byKey(const Key('teacher_leave_review_search')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('teacher_leave_review_sub_tam')),
          findsOneWidget,
        );
      });
    });

    testWidgets('should default to proposed substitute and approve with it', (
      tester,
    ) async {
      current = _request(substituteId: 'tam', substituteName: 'Lê Văn Tâm');
      await open(tester);
      // Không có "không giao" khi đã có đề xuất; người xin nghỉ bị loại
      expect(find.byKey(const Key('teacher_leave_review_sub_')), findsNothing);
      expect(
        find.byKey(const Key('teacher_leave_review_sub_ta')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('teacher_leave_review_sub_me')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
      await tester.pumpAndSettle();
      expect(posts, [
        '/api/leave-requests/lr1/approve {"substitute_teacher_id":"tam"}',
      ]);
      // Quay về danh sách đã cập nhật
      expect(find.text('Cần duyệt (0)'), findsOneWidget);
    });

    testWidgets('should approve without substitute when none chosen', (
      tester,
    ) async {
      await open(tester);
      expect(
        find.byKey(const Key('teacher_leave_review_sub_')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
      await tester.pumpAndSettle();
      expect(posts, ['/api/leave-requests/lr1/approve {}']);
    });

    testWidgets('should send chosen substitute (Bạn)', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('teacher_leave_review_sub_me')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
      await tester.pumpAndSettle();
      expect(posts, [
        '/api/leave-requests/lr1/approve {"substitute_teacher_id":"me"}',
      ]);
    });

    testWidgets('should show busy substitute error and stay on detail', (
      tester,
    ) async {
      failWith = (r) => _err(r, 409, 'ERR_SUBSTITUTE_BUSY');
      await open(tester);
      await tester.tap(find.byKey(const Key('teacher_leave_review_sub_tam')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_leave_review_approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Duyệt').last);
      await tester.pumpAndSettle();
      expect(
        find.text(_vi.teacherLeaveReviewErrSubstituteBusy),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('teacher_leave_review_approve')),
        findsOneWidget,
      );
    });

    testWidgets('should require a note before rejecting', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('teacher_leave_review_reject')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('teacher_leave_review_reject_confirm')),
      );
      await tester.pumpAndSettle();
      expect(posts, isEmpty);
      expect(find.text('Nhập lý do từ chối'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('teacher_leave_review_reject_note')),
        'Buổi kiểm tra giữa kỳ',
      );
      await tester.tap(
        find.byKey(const Key('teacher_leave_review_reject_confirm')),
      );
      await tester.pumpAndSettle();
      expect(posts, [
        '/api/leave-requests/lr1/reject {"note":"Buổi kiểm tra giữa kỳ"}',
      ]);
    });

    testWidgets('should block reviewing own request', (tester) async {
      await open(tester, self: 'ta');
      expect(
        find.byKey(const Key('teacher_leave_review_self')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('teacher_leave_review_approve')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('teacher_leave_review_reject')),
        findsNothing,
      );
    });
  });
}
