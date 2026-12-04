import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

// Mọi lời gọi repo treo ở trạng thái tải: test chỉ kiểm tra màn được mở
class _PendingRepo implements StudentAbsenceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

const _requestId = '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d';

void main() {
  setUp(
    () =>
        diContainer.registerSingleton<StudentAbsenceRepository>(_PendingRepo()),
  );
  tearDown(() async => diContainer.reset(dispose: false));

  testWidgets('should open student absence list at notified request', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => openNotificationDestination(
              context,
              const NotificationStudentAbsenceDestination(_requestId),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final screen = tester.widget<StudentAbsenceRequestsScreen>(
      find.byType(StudentAbsenceRequestsScreen),
    );
    expect(screen.initialRequestId, _requestId);
    expect(find.text('Đơn xin phép vắng'), findsOneWidget);
  });
}
