import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_overview.dart';
import 'package:study/l10n/app_localizations.dart';

AppLocalizations get _vi => lookupAppLocalizations(const Locale('vi'));

/// API giả: GV của lớp theo [teachers]; PUT ghi lại, [putCode] mô phỏng lỗi.
class _Api extends TeacherApi {
  _Api({this.putCode}) : super(dio: Dio());
  final String? putCode;
  final puts = <(String, dynamic)>[];
  int teacherLoads = 0;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/classes/c1/teachers') {
      teacherLoads++;
      return {
        'data': {
          'teachers': [
            {
              'teacher_id': 'khoa',
              'role': 'primary',
              'teacher': {'full_name': 'Trần Minh Khoa'},
            },
            {
              'teacher_id': 'trang',
              'role': 'assistant',
              'teacher': {'full_name': 'Phạm Thu Trang'},
            },
          ],
          'total': 2,
        },
      };
    }
    return {'data': <dynamic>[]};
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    puts.add((path, data));
    if (putCode != null) {
      final r = RequestOptions(path: path);
      throw DioException(
        requestOptions: r,
        response: Response<dynamic>(
          requestOptions: r,
          statusCode: 403,
          data: {'message': 'x', 'code': putCode},
        ),
      );
    }
    return {'message': 'Teacher role updated successfully'};
  }
}

Future<void> _pump(WidgetTester tester, _Api api, {String? org}) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: TeacherClassOverview(
          api: api,
          workplaceLabel: '',
          detail: TeacherClassData({
            'id': 'c1',
            'name': 'PY-12',
            'status': 'active',
            'can_manage': true,
            'can_assign_teachers': true,
            'organization_id': ?org,
          }),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMore(WidgetTester tester) async {
  // Chỉ trợ giảng có nút ⋮
  expect(find.byTooltip(_vi.teacherClassMoreActions), findsOneWidget);
  await tester.tap(find.byTooltip(_vi.teacherClassMoreActions));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('org class: promotes an assistant after confirming', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, api, org: 'org-1');
    await _openMore(tester);

    expect(
      find.text(_vi.teacherRoleMakePrimaryHint('Trần Minh Khoa')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('teacher_member_make_primary')));
    await tester.pumpAndSettle();
    expect(
      find.text(_vi.teacherRoleConfirmMessage('Trần Minh Khoa', 'PY-12')),
      findsOneWidget,
    );
    await tester.tap(find.text(_vi.teacherRoleConfirm));
    await tester.pumpAndSettle();

    expect(api.puts, hasLength(1));
    expect(api.puts.single.$1, '/classes/c1/teachers/trang');
    expect(api.puts.single.$2, {'role': 'primary'});
    expect(api.teacherLoads, 2);
    expect(find.text(_vi.teacherRolePromoted), findsOneWidget);
  });

  testWidgets('org class: explains when only org admins may promote', (
    tester,
  ) async {
    final api = _Api(putCode: 'PRIMARY_TEACHER_FORBIDDEN');
    await _pump(tester, api, org: 'org-1');
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('teacher_member_make_primary')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_vi.teacherRoleConfirm));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('teacher_role_error')), findsOneWidget);
    expect(find.text(_vi.teacherRoleForbidden), findsOneWidget);
    expect(api.teacherLoads, 1);
  });

  testWidgets('cancelling the confirmation sends nothing', (tester) async {
    final api = _Api();
    await _pump(tester, api, org: 'org-1');
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('teacher_member_make_primary')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_vi.cancel));
    await tester.pumpAndSettle();
    expect(api.puts, isEmpty);
  });

  testWidgets('personal class: no promote option, goes straight to remove', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, api);
    await _openMore(tester);

    expect(find.byKey(const Key('teacher_member_make_primary')), findsNothing);
    expect(
      find.text(_vi.teacherClassRemoveTitle('Phạm Thu Trang')),
      findsOneWidget,
    );
  });
}
