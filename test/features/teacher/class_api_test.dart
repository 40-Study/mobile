import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';

import '../../support/teacher_screen_fixtures.dart';

final _columns = [
  {
    'id': 'a',
    'name': 'KT 15',
    'grade_type': 'quiz',
    'max_score': 10,
    'weight': 1,
  },
  {
    'id': 'b',
    'name': 'Giữa kỳ',
    'grade_type': 'midterm',
    'max_score': 20,
    'weight': 2,
  },
];

Map<String, dynamic> _student(String id, List<Map<String, dynamic>> grades) => {
  'student_id': id,
  'student_name': id,
  'grades': grades,
};

class _GradeApi extends TeacherFixtureApi {
  Map<String, dynamic>? bulk;
  final puts = <String, dynamic>{};
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path.endsWith('/grades')) {
      return {
        'data': {
          'columns': _columns,
          'students': [
            _student('an', [
              {
                'id': 'g1',
                'title': 'KT 15',
                'grade_type': 'quiz',
                'score': 8,
                'max_score': 10,
                'weight': 1,
              },
            ]),
            _student('binh', []),
          ],
        },
      };
    }
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    if (path.endsWith('/grades/bulk')) {
      bulk = Map<String, dynamic>.from(data as Map);
      return {'data': <dynamic>[]};
    }
    return super.post(path, data: data);
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    puts[path] = data;
    return {'data': true};
  }
}

void main() {
  group('teacherStudentAverage', () {
    test('should weight scores on a 10 scale like the backend', () {
      final s = _student('x', [
        {'title': 'KT 15', 'grade_type': 'quiz', 'score': 8, 'max_score': 10},
        {
          'title': 'Giữa kỳ',
          'grade_type': 'midterm',
          'score': 10,
          'max_score': 20,
          'weight': 2,
        },
      ]);
      // (8*1 + 5*2) / 3 = 6
      expect(teacherStudentAverage(s, _columns), closeTo(6, 1e-9));
    });

    test('should ignore columns of another grade type with the same name', () {
      final s = _student('x', [
        {'title': 'KT 15', 'grade_type': 'other', 'score': 2, 'max_score': 10},
      ]);
      expect(teacherStudentAverage(s, _columns), isNull);
      expect(teacherColumnFilled([s], _columns.first), 0);
    });
  });

  group('teacherWithOrphanColumns', () {
    test('should add virtual column for grades without matching column', () {
      final students = [
        _student('s1', [
          {'title': 'KT 15', 'grade_type': 'quiz', 'score': 8},
          {
            'title': 'Giữa kỳ cũ',
            'grade_type': 'midterm',
            'score': 6,
            'max_score': 10,
          },
        ]),
        _student('s2', [
          {'title': 'Giữa kỳ cũ', 'grade_type': 'midterm', 'score': 7},
        ]),
      ];
      final columns = teacherWithOrphanColumns(_columns, students);
      expect(columns, hasLength(3));
      final orphan = columns.last;
      expect(orphan['name'], 'Giữa kỳ cũ');
      expect(orphan['orphan'], true);
      expect(teacherColumnFilled(students, orphan), 2);
    });
  });
  group('teacherBuildClassAttendance', () {
    final data = teacherBuildClassAttendance(
      sessions: [
        {'id': 's1', 'date': '2026-11-20', 'session_number': 1},
        {'id': 's2', 'date': '2026-11-27', 'session_number': 2},
      ],
      students: [
        {'student_id': 'an', 'full_name': 'An'},
        {'student_id': 'binh', 'full_name': 'Bình'},
      ],
      attendances: {
        's1': [
          {'student_id': 'an', 'status': 'absent'},
          {'student_id': 'binh', 'status': 'late'},
        ],
        's2': [
          {'student_id': 'an', 'status': 'present'},
        ],
      },
    );

    test('should count late as present and only absent against the rate', () {
      final an = data.students.firstWhere((s) => s.id == 'an');
      final binh = data.students.firstWhere((s) => s.id == 'binh');
      expect(an.rate, 50);
      expect(binh.rate, 100);
      expect(data.attention.map((s) => s.id), ['an']);
    });

    test('should report students missing a mark per session', () {
      expect(data.sessions.first.id, 's2');
      expect(data.sessions.first.missing, 1);
      expect(data.sessions.last.count(TeacherAttendanceMark.late), 1);
    });
  });

  group('teacherSessionHeld', () {
    test('should exclude cancelled and future sessions', () {
      final today = DateTime(2026, 12, 3);
      expect(teacherSessionHeld({'date': '2026-12-03'}, today), isTrue);
      expect(teacherSessionHeld({'date': '2026-12-04'}, today), isFalse);
      expect(
        teacherSessionHeld({
          'date': '2026-12-01',
          'status': 'cancelled',
        }, today),
        isFalse,
      );
    });
  });

  group('teacherSubmissionAttempts', () {
    test('should number attempts per student from oldest', () {
      final rows = [
        for (final (id, user, at) in [
          ('3', 'an', '2026-12-03T10:00:00Z'),
          ('1', 'an', '2026-12-01T10:00:00Z'),
          ('2', 'binh', '2026-12-02T10:00:00Z'),
        ])
          TeacherSubmission({'id': id, 'user_id': user, 'created_at': at}),
      ];
      expect(teacherSubmissionAttempts(rows), {'1': 1, '2': 1, '3': 2});
    });
  });

  group('TeacherGradeEntryScreen', () {
    Future<_GradeApi> pump(WidgetTester tester) async {
      final api = _GradeApi();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherGradeEntryScreen(
            api: api,
            classId: 'c',
            column: _columns.first,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return api;
    }

    testWidgets('should block saving a score above the column scale', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_binh')),
        '12',
      );
      await tester.pump();
      expect(find.text('Tối đa 10'), findsOneWidget);
      final save = tester.widget<FilledButton>(
        find.byKey(const Key('teacher_grade_entry_save')),
      );
      expect(save.onPressed, isNull);
      expect(find.text('Lưu điểm (1 lỗi)'), findsOneWidget);
    });

    testWidgets('should bulk-create new scores and update edited ones', (
      tester,
    ) async {
      final api = await pump(tester);
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_binh')),
        '7,5',
      );
      await tester.enterText(
        find.byKey(const Key('teacher_grade_input_an')),
        '9',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('teacher_grade_entry_save')));
      await tester.pumpAndSettle();
      final grades = api.bulk!['grades'] as List;
      expect(grades, hasLength(1));
      expect(grades.single['student_id'], 'binh');
      expect(grades.single['score'], 7.5);
      expect(grades.single['title'], 'KT 15');
      expect(api.puts['/grades/g1'], {'score': 9});
    });
  });
}
