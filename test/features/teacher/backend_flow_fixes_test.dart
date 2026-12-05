import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_sessions_panel.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_students_panel.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_editor.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/l10n/app_localizations.dart';

class _Storage extends Fake implements AuthStorage {
  @override
  Future<OrganizationModel?> getActiveOrg() async =>
      const OrganizationModel(id: 'org', name: 'Org');
}

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  final gets = <String>[];
  final writes = <({String method, String path, dynamic data})>[];
  List<String> permissions = ['ORG_SCHEDULE_MANAGE'];
  Map<String, dynamic> detail = {
    'id': 'class',
    'name': 'Math',
    'status': 'active',
    'organization_id': 'org',
    'can_manage': true,
  };
  dynamic generation = {
    'data': [
      {'id': 'session'},
    ],
    'skipped': [
      {'date': '2026-12-05', 'reason': 'room_busy'},
    ],
  };
  DioException? generationError;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    gets.add(path);
    if (path == '/auth/me/permissions') {
      return {
        'data': {'permissions': permissions},
      };
    }
    if (path == '/classes/class') return {'data': detail};
    if (path == '/classes/class/students') {
      return {
        'data': {
          'students': [
            {'student_id': 'student', 'full_name': 'Student'},
          ],
          'total': 1,
        },
      };
    }
    if (path == '/organizations/org/branches') {
      return {
        'data': [
          {'id': 'north', 'organization_id': 'org', 'status': 'active'},
          {'id': 'south', 'organization_id': 'org', 'status': 'active'},
        ],
      };
    }
    if (path == '/organizations/org/rooms') {
      return {
        'data': [
          {
            'id': 'room-a',
            'name': 'A',
            'branch_id': 'north',
            'branch_name': 'North',
            'organization_id': 'org',
            'status': 'active',
          },
          {
            'id': 'room-b',
            'name': 'B',
            'branch_id': 'south',
            'branch_name': 'South',
            'organization_id': 'org',
            'status': 'active',
          },
          {
            'id': 'foreign',
            'branch_id': 'north',
            'name': 'Foreign',
            'organization_id': 'other',
            'status': 'active',
          },
          {
            'id': 'inactive-branch-room',
            'branch_id': 'closed-branch',
            'name': 'Active room in closed branch',
            'organization_id': 'org',
            'status': 'active',
          },
          {
            'id': 'inactive',
            'branch_id': 'north',
            'name': 'Closed',
            'organization_id': 'org',
            'status': 'inactive',
          },
        ],
      };
    }
    return {'data': <Object?>[]};
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    writes.add((method: 'POST', path: path, data: data));
    if (path.endsWith('/generate')) {
      if (generationError != null) throw generationError!;
      return generation;
    }
    return {
      'data': {'id': 'new-session'},
    };
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    writes.add((method: 'PUT', path: path, data: data));
    return {'data': <String, dynamic>{}};
  }
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: child,
);

void main() {
  final t = lookupAppLocalizations(const Locale('en'));
  test(
    'schedule permission is scoped and does not grant class management',
    () async {
      final api = _Api();
      final detail = TeacherClassData({...api.detail, 'can_manage': false});
      expect(
        await teacherScheduleWriteAccess(
          api,
          detail,
          activeOrganizationId: 'org',
        ),
        isTrue,
      );
      expect(detail.canManage, isFalse);
      api.gets.clear();
      expect(
        await teacherScheduleWriteAccess(
          api,
          detail,
          activeOrganizationId: 'other',
        ),
        isFalse,
      );
      expect(api.gets, isEmpty);
      api.permissions = ['ORG_CLASSES_VIEW'];
      expect(
        await teacherScheduleWriteAccess(
          api,
          detail,
          activeOrganizationId: 'org',
        ),
        isFalse,
      );
      expect(
        await teacherScheduleWriteAccess(
          api,
          TeacherClassData({...api.detail, 'status': 'archived'}),
          activeOrganizationId: 'org',
        ),
        isFalse,
      );
    },
  );

  testWidgets(
    'schedule-only org member can add session without class edit rights',
    (tester) async {
      diContainer.registerSingleton<AuthStorage>(_Storage());
      addTearDown(() => diContainer.unregister<AuthStorage>());
      final api = _Api();
      api.detail['can_manage'] = false;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherClassSessionsPanel(
              api: api,
              detail: TeacherClassData(api.detail),
              workplaceLabel: 'Org',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.teacherClassAddSession));
      await tester.tap(find.text(t.teacherClassAddSession));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_schedule_save')));
      await tester.pumpAndSettle();
      expect(api.writes.single.path, '/classes/class/sessions');
      expect(api.detail['can_manage'], isFalse);
      expect(find.text(t.teacherScheduleReadOnly), findsNothing);
    },
  );

  test('rooms exclude inactive and foreign organization records', () async {
    expect((await teacherRooms(_Api(), 'org')).map((r) => r.id), [
      'room-a',
      'room-b',
    ]);
  });

  testWidgets(
    'teacher roster retains enrollment but removes forbidden removal action',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherClassStudentsPanel(
              api: api,
              detail: TeacherClassData(api.detail),
              onChanged: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Student'), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
      expect(find.text(t.teacherClassAdd), findsOneWidget);
    },
  );

  testWidgets(
    'generation shows skipped dates before leaving successful result',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        _app(
          TeacherScheduleEditor(
            api: api,
            classId: 'class',
            generate: true,
            initial: const {
              'date': '2026-12-01',
              'effective_until': '2026-12-10',
            },
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('teacher_schedule_save')));
      await tester.pumpAndSettle();
      expect(find.text(t.teacherGenerateSummary(1, 1)), findsOneWidget);
      expect(find.text('2026-12-05'), findsOneWidget);
      expect(find.text(t.teacherGenerateSkippedRoomBusy), findsOneWidget);
      expect(api.writes.single.path, '/classes/class/sessions/generate');
      await tester.tap(find.text(t.close));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('all skipped conflict reports reasons and keeps range editable', (
    tester,
  ) async {
    final api = _Api()
      ..generationError = DioException(
        requestOptions: RequestOptions(path: '/generate'),
        response: Response(
          requestOptions: RequestOptions(path: '/generate'),
          statusCode: 409,
          data: {
            'skipped': [
              {'date': '2026-12-06', 'reason': 'duplicate'},
            ],
          },
        ),
      );
    await tester.pumpWidget(
      _app(
        TeacherScheduleEditor(
          api: api,
          classId: 'class',
          generate: true,
          initial: const {
            'date': '2026-12-01',
            'effective_until': '2026-12-10',
          },
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('teacher_schedule_save')));
    await tester.pumpAndSettle();
    expect(find.text(t.teacherGenerateSummary(0, 1)), findsOneWidget);
    expect(find.text(t.teacherGenerateSkippedDuplicate), findsOneWidget);
    await tester.tap(find.text(t.close));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('teacher_schedule_save')), findsOneWidget);
  });

  testWidgets('session room picker changes and clears explicit booking', (
    tester,
  ) async {
    final api = _Api();
    await tester.pumpWidget(
      _app(
        TeacherScheduleEditor(
          api: api,
          classId: 'class',
          sessionId: 'session',
          initial: const {
            'date': '2026-12-06',
            'start_time': '08:00',
            'end_time': '09:00',
            'room_id': 'room-a',
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.teacherRoomInherited).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher_schedule_save')));
    await tester.pumpAndSettle();
    expect(api.writes.single.data['clear_room'], isTrue);
    expect(api.writes.single.data.containsKey('room_id'), isFalse);
  });

  testWidgets('class editor sends selected scoped room', (tester) async {
    final api = _Api();
    await tester.pumpWidget(
      _app(
        TeacherClassEditor(api: api, classData: TeacherClassData(api.detail)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TeacherRoomPicker));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('South · B').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.teacherClassSave));
    await tester.pumpAndSettle();
    expect(api.writes.single.data['room_id'], 'room-b');
    expect(api.writes.single.data.containsKey('clear_room'), isFalse);
  });
}
