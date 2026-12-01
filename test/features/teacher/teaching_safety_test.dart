import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/absence_requests/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_complete_session_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  String status = 'scheduled';
  final rows = <String, Map<String, dynamic>>{};
  final writes = <({String verb, String path, dynamic data})>[];
  bool failDelete = false;

  void mark(String student, String value) => rows[student] = {
    'id': 'row-$student',
    'student_id': student,
    'status': value,
    'note': '',
  };

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/classes/class') {
      return {
        'data': {'id': 'class', 'name': 'Python', 'can_manage': true},
      };
    }
    if (path.endsWith('/sessions/session')) {
      return {
        'data': {
          'id': 'session',
          'date': '2026-11-27',
          'start_time': '17:00:00',
          'end_time': '18:00:00',
          'status': status,
          'notes': '',
        },
      };
    }
    if (path.endsWith('/students')) {
      return {
        'data': {
          'students': [
            {'student_id': 'minh', 'full_name': 'Minh'},
            {'student_id': 'lan', 'full_name': 'Lan'},
          ],
          'total': 2,
        },
      };
    }
    if (path.endsWith('/attendances')) {
      return {'data': rows.values.map(Map<String, dynamic>.of).toList()};
    }
    if (path == '/absence-requests') {
      return {
        'data': {
          'items': [
            {
              'id': 'request',
              'student_id': 'minh',
              'student_name': 'Minh',
              'session_id': 'session',
              'class_name': 'Python',
              'session_date': '2026-11-27',
              'reason': 'Đi khám bệnh',
              'status': 'pending',
            },
          ],
          'total': 1,
        },
      };
    }
    return {'data': <dynamic>[]};
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    writes.add((verb: 'POST', path: path, data: data));
    if (path.endsWith('/bulk')) {
      for (final row in (data as Map)['attendances'] as List) {
        mark('${row['student_id']}', '${row['status']}');
      }
    }
    return {'data': <String, dynamic>{}};
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    writes.add((verb: 'PUT', path: path, data: data));
    final id = path.split('row-').last;
    if (rows.containsKey(id)) rows[id]!.addAll(Map.from(data as Map));
    return {'data': <String, dynamic>{}};
  }

  @override
  Future<dynamic> delete(String path, {dynamic data}) async {
    if (failDelete) throw const FormatException('Mất kết nối');
    writes.add((verb: 'DELETE', path: path, data: data));
    return null;
  }
}

Future<void> _attendance(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherAttendanceScreen(
        api: api,
        classId: 'class',
        sessionId: 'session',
        title: 'Python',
        now: () => DateTime(2026, 11, 27, 20),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _status(String label, int row) =>
    find.widgetWithText(FilledButton, label).at(row);

void main() {
  group('TeacherAttendanceScreen', () {
    testWidgets('should accept attendance after the session is completed', (
      tester,
    ) async {
      final api = _Api()..status = 'completed';
      await _attendance(tester, api);
      await _tap(tester, _status('Có mặt', 0));
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      expect(api.rows['minh']?['status'], 'present');
    });

    testWidgets('should not overwrite a status changed elsewhere', (
      tester,
    ) async {
      final api = _Api();
      await _attendance(tester, api);
      await _tap(tester, _status('Vắng', 0));
      api.mark('minh', 'excused');
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      expect(api.writes, isEmpty);
      expect(
        find.text('Minh vừa được cập nhật thành Có phép.'),
        findsOneWidget,
      );

      // Bấm lưu lần nữa khi chưa chọn cũng không được ghi
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      expect(api.writes, isEmpty);

      await _tap(tester, find.text('Giữ Có phép'));
      expect(api.rows['minh']?['status'], 'excused');
      expect(find.textContaining('vừa được cập nhật'), findsNothing);
    });

    testWidgets('should write the teacher choice after it is confirmed', (
      tester,
    ) async {
      final api = _Api();
      await _attendance(tester, api);
      await _tap(tester, _status('Vắng', 0));
      api.mark('minh', 'excused');
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      await _tap(tester, find.text('Đổi thành Vắng'));
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      expect(api.writes.single.verb, 'PUT');
      expect(api.rows['minh']?['status'], 'absent');
    });

    testWidgets('should bulk mark only unmarked students and undo', (
      tester,
    ) async {
      final api = _Api()..mark('minh', 'late');
      await _attendance(tester, api);
      await _tap(tester, find.text('Có mặt 1 bạn còn lại'));
      expect(find.textContaining('(2/2)'), findsOneWidget);
      await _tap(tester, find.text('Hoàn tác'));
      expect(find.textContaining('(1/2)'), findsOneWidget);
      await _tap(tester, find.text('Có mặt 1 bạn còn lại'));
      await _tap(tester, find.textContaining('Lưu điểm danh'));
      expect(api.rows['minh']?['status'], 'late');
      expect(api.rows['lan']?['status'], 'present');
    });

    testWidgets('should clear an unsaved mark when tapped again', (
      tester,
    ) async {
      await _attendance(tester, _Api());
      await _tap(tester, _status('Có mặt', 0));
      expect(find.textContaining('(1/2)'), findsOneWidget);
      await _tap(tester, _status('Có mặt', 0));
      expect(find.textContaining('(0/2)'), findsOneWidget);
    });
  });

  group('TeacherSessionNotesScreen', () {
    testWidgets('should save notes without touching the session status', (
      tester,
    ) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherSessionNotesScreen(
            api: api,
            classId: 'class',
            sessionId: 'session',
            className: 'Python',
            date: '2026-11-27',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Vòng lặp');
      await tester.pump();
      await _tap(tester, find.text('Lưu nội dung'));
      expect(api.writes.single.data, {'notes': 'Vòng lặp'});
    });
  });

  group('TeacherSessionScreen', () {
    Future<void> show(WidgetTester tester, _Api api, DateTime now) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherSessionScreen(
            api: api,
            classId: 'class',
            sessionId: 'session',
            workplaceLabel: 'Cá nhân',
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should lead with attendance and lock rescheduling after end', (
      tester,
    ) async {
      await show(tester, _Api(), DateTime(2026, 11, 27, 19));
      expect(find.text('Đã hoàn thành'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Điểm danh'), findsOneWidget);
      expect(find.textContaining('Hoàn tất'), findsNothing);
      expect(find.byTooltip('Quản lý buổi học'), findsNothing);
    });

    testWidgets('should require a reason and keep it when cancelling fails', (
      tester,
    ) async {
      final api = _Api()..failDelete = true;
      await show(tester, api, DateTime(2026, 11, 27, 8));
      await _tap(tester, find.byTooltip('Quản lý buổi học'));
      await _tap(tester, find.text('Hủy buổi học'));
      final submit = find.widgetWithText(FilledButton, 'Hủy buổi dạy');
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Giáo viên ốm');
      await tester.pump();
      await _tap(tester, submit);
      expect(find.text('Giáo viên ốm'), findsOneWidget);
      expect(find.textContaining('Chưa hủy được buổi dạy'), findsOneWidget);
      api.failDelete = false;
      await _tap(tester, submit);
      expect(api.writes.single.data, {'cancel_reason': 'Giáo viên ốm'});
      expect(find.text('Đã hủy buổi dạy.'), findsOneWidget);
    });
  });

  group('TeacherAbsenceRequestsScreen', () {
    testWidgets('should warn before replacing a recorded status', (
      tester,
    ) async {
      final api = _Api()..mark('minh', 'present');
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherAbsenceRequestsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Xem và duyệt'));
      expect(find.textContaining('từ Có mặt sang Có phép'), findsOneWidget);
      expect(api.writes, isEmpty);
      await _tap(tester, find.text('Để sau'));
      expect(api.writes, isEmpty);
      await _tap(tester, find.text('Xem và duyệt'));
      await _tap(tester, find.text('Vẫn duyệt và ghi Có phép'));
      expect(api.writes.single.path, '/absence-requests/request/approve');
    });
  });
}
