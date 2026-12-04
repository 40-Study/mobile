import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/l10n/app_localizations.dart';

/// Một lần gọi API ghi lại để kiểm path/body.
class _Call {
  _Call(this.method, this.path, this.data, this.query);
  final String method, path;
  final Object? data;
  final Map<String, dynamic>? query;
}

/// API giả không qua Dio; [respond] trả body theo path.
class _FakeApi extends TeacherApi {
  _FakeApi(this.respond)
    : super(dio: Dio(BaseOptions(baseUrl: 'https://example.test')));
  final dynamic Function(_Call) respond;
  final calls = <_Call>[];

  Future<dynamic> _call(
    String method,
    String path, [
    Object? data,
    Map<String, dynamic>? query,
  ]) async {
    final call = _Call(method, path, data, query);
    calls.add(call);
    return respond(call);
  }

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _call('GET', path, null, query);
  @override
  Future<dynamic> post(String path, {dynamic data}) =>
      _call('POST', path, data);

  List<_Call> posts(String path) =>
      calls.where((c) => c.method == 'POST' && c.path == path).toList();
}

DioException _conflict(String code) {
  final r = RequestOptions(path: '/x');
  return DioException(
    requestOptions: r,
    response: Response(
      requestOptions: r,
      statusCode: 409,
      data: {'code': code, 'message': 'x'},
    ),
    type: DioExceptionType.badResponse,
  );
}

final l10n = lookupAppLocalizations(const Locale('vi'));

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

final _past = DateTime.now().toUtc().subtract(const Duration(days: 3));
final _future = DateTime.now().toUtc().add(const Duration(days: 3));
final _cooldown = DateTime.now().add(const Duration(hours: 5));

Map<String, dynamic> _assignment({DateTime? end, bool lateOk = false}) => {
  'id': 'a1',
  'title': 'Two Pointers',
  'class_id': 'c1',
  'is_published': true,
  'language': ['python'],
  'end_time': (end ?? _future).toIso8601String(),
  'allow_late_submission': lateOk,
  'grace_period_minutes': 15,
};

Map<String, dynamic> _roster() => {
  'data': {
    'assignment': {
      'id': 'a1',
      'kind': 'code',
      'status': 'open',
      'class_name': 'K12-A',
    },
    'counts': {'all': 4, 'submitted': 2, 'awaiting_finalization': 1},
    'items': [
      {
        'student_id': 's1',
        'student_name': 'Hoàng Minh Khôi',
        'state': 'awaiting_finalization',
        'attempts': 1,
        'latest_submission': {
          'id': 'sub1',
          'verdict': 'accepted',
          'score': 100,
          'test_cases_passed': 10,
          'total_test_cases': 10,
          'is_late': false,
          'submitted_at': '2026-12-03T08:00:00Z',
          'regrading': false,
        },
      },
      {
        'student_id': 's2',
        'student_name': 'Trịnh Bảo Ngọc',
        'state': 'awaiting_finalization',
        'attempts': 2,
        'latest_submission': {
          'id': 'sub2',
          'verdict': 'wrong_answer',
          'score': 70,
          'regrading': true,
        },
      },
      {
        'student_id': 's3',
        'student_name': 'Trần Hải Long',
        'state': 'not_submitted',
        'attempts': 0,
        'last_reminded_at': '2026-12-03T14:00:00Z',
        'can_remind_at': _cooldown.toUtc().toIso8601String(),
      },
      {
        'student_id': 's4',
        'student_name': 'Đinh Công Sơn',
        'state': 'not_submitted',
        'attempts': 0,
        'grade': {
          'score': 0,
          'max_score': 10,
          'is_final': false,
          'auto_zero': false,
        },
      },
    ],
    'total': 4,
    'page': 1,
    'page_size': 100,
  },
};

Map<String, dynamic> _stats({bool? canWrite = true}) => {
  'data': {
    'assignment': {'id': 'a1', 'kind': 'code', 'can_write': ?canWrite},
    'student_count': 4,
    'submitted_count': 2,
    'submit_rate': 50.0,
    'graded_count': 2,
    'accepted_rate': 50.0,
    'average_score': 85.0,
    'late_count': 0,
    'awaiting_finalization_count': 1,
    'finalized_count': 0,
    'verdict_breakdown': {'accepted': 1, 'wrong_answer': 1},
    'score_distribution': [
      for (var i = 0; i < 10; i++)
        {
          'from': i * 10,
          'to': i == 9 ? 100 : i * 10 + 9,
          'count': i == 9 ? 1 : 0,
        },
    ],
    'most_failed_tests': [
      {
        'number': 7,
        'hidden': true,
        'failed_count': 11,
        'run_count': 24,
        'fail_rate': 45.8,
      },
    ],
    'not_submitted': [
      {'student_id': 's3', 'student_name': 'Trần Hải Long'},
    ],
    'quality_warnings': <dynamic>[],
  },
};

Map<String, dynamic> _extensions() => {
  'data': [
    {
      'id': 'e1',
      'student_id': 's5',
      'student_name': 'Nguyễn Gia Bảo',
      'reason': 'Em bị sốt',
      'status': 'pending',
      'requested_until': _future.toIso8601String(),
      'created_at': '2026-12-04T01:00:00Z',
    },
    {
      'id': 'e2',
      'student_id': 's6',
      'student_name': 'Cao Mỹ Duyên',
      'reason': 'Bận',
      'status': 'rejected',
      'review_note': 'Hạn đã đủ dài',
      'created_at': '2026-12-02T01:00:00Z',
    },
  ],
};

_FakeApi _detailApi({
  Map<String, dynamic>? assignment,
  bool? canWrite = true,
  dynamic Function(_Call)? post,
}) => _FakeApi((c) {
  if (c.method == 'POST') {
    return post?.call(c) ?? {'data': <String, dynamic>{}};
  }
  return switch (c.path) {
    '/assignments/a1' => {'data': assignment ?? _assignment()},
    '/assignments/a1/roster' => _roster(),
    '/assignments/a1/stats' => _stats(canWrite: canWrite),
    '/assignments/a1/extension-requests' => _extensions(),
    _ => {'data': <dynamic>[]},
  };
});

Future<void> _open(WidgetTester tester, _FakeApi api) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(TeacherAssignmentDetail(api: api, id: 'a1', canWrite: true)),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_horiz_rounded));
  await tester.pumpAndSettle();
}

void main() {
  group('parse', () {
    test('should parse roster rows by state', () {
      final roster = AssignmentRoster.fromJson(_roster());
      expect(roster.count('submitted'), 2);
      expect(roster.count('awaiting_finalization'), 1);
      expect(roster.items, hasLength(4));
      final first = roster.items.first;
      expect(first.state, RosterState.awaiting);
      expect(first.submission!.passed, 10);
      expect(first.submission!.verdict, 'accepted');
      expect(roster.items[1].submission!.regrading, isTrue);
      final waiting = roster.items[2];
      expect(waiting.canRemindAt, isNotNull);
      expect(waiting.remindable(DateTime.now()), isFalse);
      expect(roster.items[3].remindable(DateTime.now()), isTrue);
      expect(roster.items[3].grade!.maxScore, 10);
    });

    test('should parse stats with can_write', () {
      final stats = AssignmentStats.fromJson(_stats());
      expect(stats.canWrite, isTrue);
      expect(stats.averageScore, 85);
      expect(stats.scoreDistribution, hasLength(10));
      expect(stats.mostFailedTests.single.number, 7);
      expect(stats.notSubmitted.single.studentId, 's3');
      expect(AssignmentStats.fromJson(_stats(canWrite: null)).canWrite, isNull);
    });

    test('should merge every roster page', () async {
      final api = _FakeApi((c) {
        final page = c.query!['page'] as int;
        return {
          'data': {
            'counts': {'all': 150},
            'items': [
              for (var i = 0; i < (page == 1 ? 100 : 50); i++)
                {'student_id': 'p$page-$i', 'state': 'not_submitted'},
            ],
            'total': 150,
          },
        };
      });
      final roster = await TeacherAssignmentManageApi(api, 'a1').roster();
      expect(roster.items, hasLength(150));
      expect(api.calls, hasLength(2));
      expect(api.calls.first.query!['page_size'], 100);
    });
  });

  group('actions send backend body', () {
    late _FakeApi api;
    late TeacherAssignmentManageApi manage;
    setUp(() {
      api = _FakeApi(
        (c) => {
          'data': {
            'reminded': ['s1'],
            'skipped': [
              {
                'student_id': 's2',
                'reason': 'cooldown',
                'next_allowed_at': '2026-12-05T10:00:00Z',
              },
            ],
            'cooldown_hours': 24,
            'dry_run': true,
            'finalized': 3,
            'created': 2,
            'kept_manual': 1,
            'affected': ['s3'],
          },
        },
      );
      manage = TeacherAssignmentManageApi(api, 'a1');
    });

    test('should remind all or one student', () async {
      final all = await manage.remind();
      await manage.remind(studentIds: ['s3'], message: ' Nộp nhé ');
      expect(api.calls[0].path, '/assignments/a1/reminders');
      expect(api.calls[0].data, <String, dynamic>{});
      expect(api.calls[1].data, {
        'student_ids': ['s3'],
        'message': 'Nộp nhé',
      });
      expect(all.reminded, ['s1']);
      expect(all.skipped.single.reason, 'cooldown');
      expect(all.nextAllowedAt, DateTime.utc(2026, 12, 5, 10));
    });

    test('should finalize with mode and dry_run', () async {
      final r = await manage.finalize(mode: 'auto_graded', dryRun: true);
      expect(api.calls.single.path, '/assignments/a1/finalize-grades');
      expect(api.calls.single.data, {'mode': 'auto_graded', 'dry_run': true});
      expect(r.finalized, 3);
      expect(r.keptManual, 1);
    });

    test('should send zero, undo, extend, close, reopen, regrade', () async {
      await manage.zeroGrades();
      await manage.undoZeroGrades(['s3']);
      await manage.extend(DateTime.utc(2026, 12, 31, 16, 59));
      await manage.close();
      await manage.reopen();
      await manage.regrade();
      expect(api.calls.map((c) => c.path), [
        '/assignments/a1/zero-grades',
        '/assignments/a1/zero-grades/undo',
        '/assignments/a1/extend',
        '/assignments/a1/close',
        '/assignments/a1/reopen',
        '/assignments/a1/regrade',
      ]);
      expect(api.calls[0].data, <String, dynamic>{});
      expect(api.calls[1].data, {
        'student_ids': ['s3'],
      });
      expect(api.calls[2].data, {'end_time': '2026-12-31T16:59:00.000Z'});
    });

    test('should duplicate to the chosen class', () async {
      await manage.duplicate(classId: 'c2', title: ' Bản sao ');
      expect(api.calls.single.path, '/assignments/a1/duplicate');
      expect(api.calls.single.data, {'class_id': 'c2', 'title': 'Bản sao'});
    });

    test('should approve and reject extension requests', () async {
      await manage.approveExtension(
        'e1',
        approvedUntil: DateTime.utc(2026, 12, 7, 5),
        note: 'ok',
      );
      await manage.approveExtension('e1');
      await manage.rejectExtension('e2', note: 'Hạn đã đủ dài');
      expect(api.calls[0].path, '/extension-requests/e1/approve');
      expect(api.calls[0].data, {
        'approved_until': '2026-12-07T05:00:00.000Z',
        'note': 'ok',
      });
      expect(api.calls[1].data, <String, dynamic>{});
      expect(api.calls[2].path, '/extension-requests/e2/reject');
      expect(api.calls[2].data, {'note': 'Hạn đã đủ dài'});
    });
  });

  group('zero grade window', () {
    final now = DateTime.utc(2026, 12, 10, 12);
    Map<String, dynamic> a(Map<String, dynamic> extra) => {
      'is_published': true,
      'end_time': '2026-12-10T11:00:00Z',
      'grace_period_minutes': 15,
      ...extra,
    };

    test('should allow only after deadline + grace without late', () {
      expect(assignmentZeroGradeAllowed(a({}), now), isTrue);
      expect(
        assignmentZeroGradeAllowed(a({'grace_period_minutes': 120}), now),
        isFalse,
      );
      expect(
        assignmentZeroGradeAllowed(a({'is_published': false}), now),
        isFalse,
      );
    });

    test('should respect late window and early close', () {
      expect(
        assignmentZeroGradeAllowed(a({'allow_late_submission': true}), now),
        isFalse,
      );
      expect(
        assignmentZeroGradeAllowed(
          a({
            'allow_late_submission': true,
            'max_late_days': 1,
            'end_time': '2026-12-08T11:00:00Z',
          }),
          now,
        ),
        isTrue,
      );
      expect(
        assignmentZeroGradeAllowed(
          a({
            'end_time': '2026-12-20T11:00:00Z',
            'closed_at': '2026-12-10T00:00:00Z',
          }),
          now,
        ),
        isTrue,
      );
    });
  });

  test('should map assignment manage error codes', () {
    String msg(String code) => teacherErrorMessage(_conflict(code), l10n: l10n);
    expect(msg('REMINDER_COOLDOWN'), l10n.teacherManageErrReminderCooldown);
    expect(msg('NOTHING_TO_REMIND'), l10n.teacherManageErrNothingToRemind);
    expect(msg('ASSIGNMENT_NOT_OVERDUE'), l10n.teacherManageErrNotOverdue);
    expect(msg('EXTEND_NOT_LATER'), l10n.teacherManageErrExtendNotLater);
    expect(msg('EXTENSION_TOO_LONG'), l10n.teacherManageErrExtensionTooLong);
    expect(
      msg('EXTENSION_REQUEST_NOT_PENDING'),
      l10n.teacherManageErrExtensionNotPending,
    );
    expect(msg('STUDENT_NOT_IN_CLASS'), l10n.teacherManageErrStudentNotInClass);
    expect(msg('ERR_DUE_DATE_IN_PAST'), l10n.teacherManageErrDueInPast);
    expect(msg('GRADES_FINALIZED'), l10n.teacherGradeLockedError);
  });

  group('TeacherAssignmentDetail manage', () {
    testWidgets('should show roster states, stats header and cooldown', (
      tester,
    ) async {
      await _open(tester, _detailApi());
      expect(find.textContaining('2/4'), findsOneWidget);
      expect(find.textContaining('8,5'), findsOneWidget);
      expect(find.textContaining('Accepted · 10/10 test'), findsOneWidget);
      expect(find.text(l10n.teacherManageRegrading), findsOneWidget);
      final wait = DateFormat('HH:mm').format(_cooldown);
      expect(
        find.textContaining(l10n.teacherManageRemindAgainAt(wait)),
        findsOneWidget,
      );
      // Còn cooldown → không có nút nhắc riêng; người kia nhắc được
      expect(find.byKey(const Key('remind_s3')), findsNothing);
      expect(find.byKey(const Key('remind_s4')), findsOneWidget);
      expect(find.text(l10n.teacherManageRemindAll(1)), findsOneWidget);
    });

    testWidgets('should remind one student and show cooldown skips', (
      tester,
    ) async {
      final api = _detailApi(
        post: (c) => {
          'data': {
            'reminded': <String>[],
            'skipped': [
              {
                'student_id': 's4',
                'reason': 'cooldown',
                'next_allowed_at': _cooldown.toUtc().toIso8601String(),
              },
            ],
            'cooldown_hours': 24,
          },
        },
      );
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('remind_s4')));
      await tester.pumpAndSettle();
      expect(api.posts('/assignments/a1/reminders').single.data, {
        'student_ids': ['s4'],
      });
      expect(
        find.text(
          l10n.teacherManageRemindSkipped(
            1,
            DateFormat('HH:mm dd/MM').format(_cooldown),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should remind all not-submitted students', (tester) async {
      final api = _detailApi(
        post: (c) => {
          'data': {
            'reminded': ['s4'],
            'skipped': <dynamic>[],
            'cooldown_hours': 24,
          },
        },
      );
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('remind_all')));
      await tester.pumpAndSettle();
      expect(
        api.posts('/assignments/a1/reminders').single.data,
        <String, dynamic>{},
      );
      expect(find.text(l10n.teacherManageRemindedToast(1)), findsOneWidget);
    });

    testWidgets('should preview finalize with dry_run then confirm', (
      tester,
    ) async {
      final api = _detailApi(
        post: (c) {
          final dry = (c.data! as Map)['dry_run'] == true;
          return {
            'data': {
              'dry_run': dry,
              'items': [
                {'student_id': 's1'},
              ],
              'finalized': 1,
              'created': 1,
              'kept_manual': 0,
              'replaced_auto_zero': 0,
              'skipped': [
                {'student_id': 's2', 'reason': 'not_graded_yet'},
              ],
            },
          };
        },
      );
      await _open(tester, api);
      await tester.tap(find.byKey(const Key('finalize_open')));
      await tester.pumpAndSettle();
      final calls = api.posts('/assignments/a1/finalize-grades');
      expect(calls.single.data, {'mode': 'auto_graded', 'dry_run': true});
      expect(find.text(l10n.teacherManageFinalizeTitle(1)), findsOneWidget);
      expect(find.text(l10n.teacherManageFinalizePreview), findsOneWidget);
      // Chưa xác nhận thì chưa ghi
      expect(calls, hasLength(1));
      await tester.tap(find.byKey(const Key('finalize_confirm')));
      await tester.pumpAndSettle();
      final after = api.posts('/assignments/a1/finalize-grades');
      expect(after, hasLength(2));
      expect(after.last.data, {'mode': 'auto_graded', 'dry_run': false});
      expect(find.text(l10n.teacherManageFinalizedToast(1)), findsOneWidget);
    });

    testWidgets('should hide every write action when can_write=false', (
      tester,
    ) async {
      final api = _detailApi(
        canWrite: false,
        assignment: _assignment(end: _past),
      );
      await _open(tester, api);
      expect(find.byKey(const Key('remind_all')), findsNothing);
      expect(find.byKey(const Key('finalize_open')), findsNothing);
      expect(find.byKey(const Key('remind_s4')), findsNothing);
      expect(find.text(l10n.teacherManageReadOnly), findsOneWidget);
      await _openMenu(tester);
      for (final key in [
        'edit',
        'extend',
        'close',
        'regrade',
        'duplicate',
        'zero',
        'unpublish',
      ]) {
        expect(find.byKey(Key('menu_$key')), findsNothing, reason: key);
      }
      expect(find.byKey(const Key('menu_tests')), findsOneWidget);
    });

    testWidgets('should offer zero grades only after the deadline', (
      tester,
    ) async {
      await _open(tester, _detailApi());
      await _openMenu(tester);
      expect(find.byKey(const Key('menu_extend')), findsOneWidget);
      expect(find.byKey(const Key('menu_zero')), findsNothing);
    });

    testWidgets('should zero grades when overdue', (tester) async {
      final api = _detailApi(assignment: _assignment(end: _past));
      await _open(tester, api);
      await _openMenu(tester);
      await tester.tap(find.byKey(const Key('menu_zero')));
      await tester.pumpAndSettle();
      // s3 và s4 chưa nộp, s4 đã có điểm → chỉ 1 người
      expect(find.text(l10n.teacherManageZeroConfirm(1)), findsOneWidget);
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.teacherManageZeroAction),
      );
      await tester.pumpAndSettle();
      expect(
        api.posts('/assignments/a1/zero-grades').single.data,
        <String, dynamic>{},
      );
    });

    testWidgets('should approve an extension request from the tab', (
      tester,
    ) async {
      final api = _detailApi();
      await _open(tester, api);
      await tester.tap(find.text(l10n.teacherManageTabExtensions));
      await tester.pumpAndSettle();
      expect(find.text(l10n.teacherManageExtPending(1)), findsOneWidget);
      expect(find.text(l10n.teacherManageExtRejected), findsOneWidget);
      await tester.tap(find.byKey(const Key('ext_e1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('ext_note')), 'Được');
      await tester.tap(find.byKey(const Key('ext_approve')));
      await tester.pumpAndSettle();
      // Không đổi ngày → BE dùng hạn học viên xin
      expect(api.posts('/extension-requests/e1/approve').single.data, {
        'note': 'Được',
      });
      expect(find.text(l10n.teacherManageExtApprovedToast), findsOneWidget);
    });

    testWidgets('should reject an extension request with note', (tester) async {
      final api = _detailApi();
      await _open(tester, api);
      await tester.tap(find.text(l10n.teacherManageTabExtensions));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ext_e1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('ext_note')), 'Không');
      await tester.tap(find.byKey(const Key('ext_reject')));
      await tester.pumpAndSettle();
      expect(api.posts('/extension-requests/e1/reject').single.data, {
        'note': 'Không',
      });
    });

    testWidgets('should show backend error inline when approve fails', (
      tester,
    ) async {
      final api = _detailApi(
        post: (c) => throw _conflict('EXTENSION_REQUEST_NOT_PENDING'),
      );
      await _open(tester, api);
      await tester.tap(find.text(l10n.teacherManageTabExtensions));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ext_e1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ext_approve')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.teacherManageErrExtensionNotPending),
        findsOneWidget,
      );
    });
  });
}
