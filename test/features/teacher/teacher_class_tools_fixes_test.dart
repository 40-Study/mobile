import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contest_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../support/teacher_screen_fixtures.dart';

final _column = {
  'id': 'a',
  'name': 'KT 15',
  'grade_type': 'quiz',
  'max_score': 10,
  'weight': 1,
};

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

DioException _badRequest(String path) => DioException(
  requestOptions: RequestOptions(path: path),
  response: Response<dynamic>(
    requestOptions: RequestOptions(path: path),
    statusCode: 400,
    data: {'error': 'bad'},
  ),
);

/// Sổ điểm giả có state: bulk insert ghi điểm thật, PUT có thể lỗi.
class _BookApi extends TeacherFixtureApi {
  _BookApi({this.columns});
  final List<Map<String, dynamic>>? columns;
  final grades = <String, List<Map<String, dynamic>>>{
    'an': [
      {
        'id': 'g1',
        'title': 'KT 15',
        'grade_type': 'quiz',
        'score': 8,
        'max_score': 10,
        'weight': 1,
      },
    ],
  };
  final roster = [
    {'student_id': 'an', 'full_name': 'An'},
    {'student_id': 'binh', 'full_name': 'Bình'},
  ];
  int bulkCalls = 0;
  bool failPut = true;
  final puts = <String>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path.endsWith('/grades')) {
      return {
        'data': {
          'columns': columns ?? [_column],
          // BE chỉ trả học sinh đã có điểm
          'students': [
            for (final e in grades.entries)
              {'student_id': e.key, 'student_name': e.key, 'grades': e.value},
          ],
        },
      };
    }
    if (path.endsWith('/students')) {
      return {
        'data': {'students': roster, 'total': roster.length},
      };
    }
    if (path.endsWith('/final-grades')) return {'data': <dynamic>[]};
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    if (path.endsWith('/grades/bulk')) {
      bulkCalls++;
      for (final g in (data as Map)['grades'] as List) {
        grades.putIfAbsent('${g['student_id']}', () => []).add({
          ...Map<String, dynamic>.from(g as Map),
          'id': 'new-${g['student_id']}',
        });
      }
      return {'data': <dynamic>[]};
    }
    return super.post(path, data: data);
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    if (failPut) throw _badRequest(path);
    puts.add(path);
    return {'data': true};
  }
}

/// Sổ vừa bị chốt ở nơi khác: mọi PUT điểm trả 409 GRADES_FINALIZED.
class _FinalizedBookApi extends _BookApi {
  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    puts.add(path);
    throw DioException(
      requestOptions: RequestOptions(path: path),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 409,
        data: {'code': 'GRADES_FINALIZED', 'error': 'grades finalized'},
      ),
    );
  }
}

/// Lô bulk đầu tiên trả 500 (không rõ đã ghi), các lần sau bình thường.
class _FlakyBulkApi extends _BookApi {
  bool failBulk = true;

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    if (path.endsWith('/grades/bulk') && failBulk) {
      failBulk = false;
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: path),
          statusCode: 500,
        ),
      );
    }
    return super.post(path, data: data);
  }
}

void main() {
  group('teacherMergeGradebookStudents', () {
    test('should include roster students without grades', () {
      final merged = teacherMergeGradebookStudents(
        [
          {'student_id': 'an', 'full_name': 'An'},
          {'student_id': 'binh', 'full_name': 'Bình'},
        ],
        [
          {
            'student_id': 'an',
            'student_name': 'An',
            'grades': [
              {'title': 'KT 15', 'grade_type': 'quiz', 'score': 8},
            ],
          },
          {
            'student_id': 'left',
            'student_name': 'Đã rời lớp',
            'grades': <dynamic>[],
          },
        ],
      );
      expect(merged.map((s) => s['student_id']), ['an', 'binh', 'left']);
      expect(merged[1]['student_name'], 'Bình');
      expect(merged[1]['grades'], isEmpty);
      expect(teacherIncompleteColumns(merged, [_column]), 1);
      expect(teacherGradedStudents(merged, [_column]), 1);
    });
  });

  group('teacherGroupSubmissions', () {
    final rows = [
      for (final (id, user, at, score) in [
        ('1', 'an', '2026-12-01T10:00:00Z', 40),
        ('2', 'an', '2026-12-02T10:00:00Z', 90),
        ('3', 'an', '2026-12-03T10:00:00Z', 60),
        ('4', 'binh', '2026-12-02T12:00:00Z', 100),
      ])
        TeacherSubmission({
          'id': id,
          'user_id': user,
          'created_at': at,
          'score': score,
          'verdict': 'accepted',
        }),
    ];

    test('should keep one row per student with latest attempt first', () {
      final groups = teacherGroupSubmissions(rows);
      expect(groups.map((g) => g.studentId), ['an', 'binh']);
      expect(groups.first.latest.id, '3');
      expect(groups.first.count, 3);
      expect(groups.first.best, 90);
    });

    test('should list roster students that never submitted', () {
      final missing = teacherStudentsWithoutSubmission([
        {'student_id': 'an'},
        {'student_id': 'cuong'},
      ], teacherGroupSubmissions(rows));
      expect(missing.map((s) => s['student_id']), ['cuong']);
    });

    test('should not use the user id as the student name', () {
      expect(rows.first.studentName, isEmpty);
    });
  });

  group('teacherLanguageLabel', () {
    test('should display-case known languages', () {
      expect(teacherLanguageLabel('javascript'), 'JavaScript');
      expect(teacherLanguageLabel('cpp'), 'C++');
      expect(teacherLanguageLabel('python'), 'Python');
      expect(teacherLanguageLabel('elixir'), 'Elixir');
    });
  });

  group('teacherSortAssignments', () {
    test('should order open by deadline, then drafts, then closed', () {
      final now = DateTime.utc(2026, 12, 3);
      final sorted = teacherSortAssignments([
        {'id': 'closed-old', 'is_published': true, 'end_time': '2026-11-01'},
        {'id': 'draft', 'is_published': false},
        {'id': 'open-late', 'is_published': true, 'end_time': '2026-12-20'},
        {'id': 'closed-new', 'is_published': true, 'end_time': '2026-12-01'},
        {'id': 'open-soon', 'is_published': true, 'end_time': '2026-12-05'},
        {'id': 'open-none', 'is_published': true},
      ], now);
      expect(sorted.map((a) => a['id']), [
        'open-soon',
        'open-late',
        'open-none',
        'draft',
        'closed-new',
        'closed-old',
      ]);
    });
  });

  group('TeacherGradeEntryScreen', () {
    testWidgets('should list roster students that have no grade yet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TeacherGradeEntryScreen(
            api: _BookApi(),
            classId: 'c',
            column: _column,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_grade_input_binh')), findsOneWidget);
      expect(find.text('Bình'), findsOneWidget);
    });

    testWidgets(
      'should reload after a partial save so new grades are not inserted twice',
      (tester) async {
        final api = _BookApi();
        await tester.pumpWidget(
          _app(
            TeacherGradeEntryScreen(api: api, classId: 'c', column: _column),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('teacher_grade_input_binh')),
          '7',
        );
        await tester.enterText(
          find.byKey(const Key('teacher_grade_input_an')),
          '9',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
        await tester.pumpAndSettle();
        expect(api.bulkCalls, 1);
        // Draft của An được giữ sau reload
        final an = tester.widget<TextField>(
          find.byKey(const Key('teacher_grade_input_an')),
        );
        expect(an.controller!.text, '9');

        api.failPut = false;
        await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
        await tester.pumpAndSettle();
        expect(api.bulkCalls, 1);
        expect(api.puts, ['/grades/g1']);
      },
    );
  });

  group('TeacherGradeEntryScreen GRADES_FINALIZED', () {
    testWidgets('should lock inputs and show the lock message on 409', (
      tester,
    ) async {
      final api = _FinalizedBookApi();
      await tester.pumpWidget(
        _app(TeacherGradeEntryScreen(api: api, classId: 'c', column: _column)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_an')),
        '9',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.text(l10n.teacherGradeLockedError), findsOneWidget);
      expect(find.text(l10n.teacherGradeLockedHint), findsOneWidget);
      // Đã khoá: không còn nút lưu, ô nhập bị tắt, chỉ gọi PUT một lần
      expect(find.byKey(const Key('teacher_grade_entry_save')), findsNothing);
      final an = tester.widget<TextField>(
        find.byKey(const Key('teacher_grade_input_an')),
      );
      expect(an.enabled, isFalse);
      expect(api.puts, ['/grades/g1']);
    });
  });

  group('TeacherGradeEntryScreen uncertain save', () {
    testWidgets('should offer retry that reloads and unlocks saving', (
      tester,
    ) async {
      final api = _FlakyBulkApi();
      await tester.pumpWidget(
        _app(TeacherGradeEntryScreen(api: api, classId: 'c', column: _column)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_binh')),
        '7',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('teacher_grade_entry_save'));
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const Key('teacher_grade_entry_reload')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_grade_entry_reload')), findsNothing);
      // Nháp được giữ, lưu mở lại
      final binh = tester.widget<TextField>(
        find.byKey(const Key('teacher_grade_input_binh')),
      );
      expect(binh.controller!.text, '7');
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    });
  });

  group('TeacherGradebookScreen', () {
    testWidgets('should disable finalize when the book has no columns', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TeacherGradebookScreen(
            api: _BookApi(columns: const []),
            classId: 'c',
            canWrite: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_gradebook_more')));
      await tester.pumpAndSettle();
      final item = tester.widget<PopupMenuItem<String>>(
        find.byWidgetPredicate(
          (w) => w is PopupMenuItem<String> && w.value == 'finalize',
        ),
      );
      expect(item.enabled, isFalse);
      expect(find.text('Cần ít nhất một cột điểm'), findsOneWidget);
    });
  });

  group('TeacherFinalGrades', () {
    testWidgets('should disable calculate when there are no grade columns', (
      tester,
    ) async {
      final api = _FinalApi(columns: 0);
      await tester.pumpWidget(
        _app(TeacherFinalGrades(api: api, classId: 'c', canWrite: true)),
      );
      await tester.pumpAndSettle();
      final calc = tester.widget<OutlinedButton>(
        find.byKey(const Key('teacher_final_calculate')),
      );
      expect(calc.onPressed, isNull);
    });

    testWidgets('should recalculate before finalizing', (tester) async {
      final api = _FinalApi(columns: 1);
      await tester.pumpWidget(
        _app(TeacherFinalGrades(api: api, classId: 'c', canWrite: true)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_final_finalize')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(api.posts, [
        '/classes/c/final-grades/calculate',
        '/classes/c/final-grades/finalize',
      ]);
    });
  });

  group('TeacherContestEditor', () {
    testWidgets('should send the existing banner back when editing', (
      tester,
    ) async {
      final api = _ContestApi();
      await tester.pumpWidget(
        _app(
          TeacherContestEditor(
            api: api,
            initial: {
              'id': 'k1',
              'title': 'Thử thách',
              'description': 'Mô tả',
              'duration_minutes': 30,
              'max_participants': 0,
              'start_time': '2030-01-01T08:00:00Z',
              'end_time': '2030-01-01T10:00:00Z',
              'quiz': {'id': 'q1'},
              'banner_url': 'https://cdn.example.com/b.png',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu bản nháp'));
      await tester.pumpAndSettle();
      expect(api.body?['banner_url'], 'https://cdn.example.com/b.png');
    });
  });

  group('TeacherSubmissionDetail', () {
    testWidgets(
      'should show the student name, display-cased language and no empty test section',
      (tester) async {
        await tester.pumpWidget(
          _app(
            TeacherSubmissionDetail(
              api: _SubmissionApi(),
              submissionId: 's1',
              studentName: 'Nguyễn An',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Nguyễn An'), findsOneWidget);
        expect(find.textContaining('JavaScript'), findsOneWidget);
        expect(find.textContaining('9d141f09'), findsNothing);
        expect(find.text('Chưa có kết quả testcase.'), findsNothing);
        expect(find.textContaining('3/3', findRichText: true), findsWidgets);
      },
    );
  });
}

class _FinalApi extends TeacherFixtureApi {
  _FinalApi({required this.columns});
  final int columns;
  final posts = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path.endsWith('/final-grades')) {
      return {
        'data': [
          {'id': 'f1', 'student_name': 'An', 'weighted_average': 8},
        ],
      };
    }
    if (path.endsWith('/grade-columns')) {
      return {
        'data': [for (var i = 0; i < columns; i++) _column],
      };
    }
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add(path);
    return {'data': true};
  }
}

class _SubmissionApi extends TeacherFixtureApi {
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/submissions/s1') {
      return {
        'data': {
          'id': 's1',
          'user_id': '9d141f09-0000-0000-0000-000000000000',
          'language': 'javascript',
          'code': 'const a = 1;\nconsole.log(a);',
          'verdict': 'accepted',
          'score': 100,
          'test_cases_passed': 3,
          'total_test_cases': 3,
          'created_at': '2026-12-01T10:00:00Z',
        },
      };
    }
    return super.get(path, query: query);
  }
}

class _ContestApi extends TeacherFixtureApi {
  Map<String, dynamic>? body;
  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    body = Map<String, dynamic>.from(data as Map);
    return {'data': true};
  }
}
