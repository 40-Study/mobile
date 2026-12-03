import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';

class _LearningRepo extends Mock implements ParentLearningRepository {}

class _TimetableRepo extends Mock
    implements ParentScheduleTimetableRepository {}

ParentTimetableEntry _entry(String cls, int weekday, {String? room}) =>
    ParentTimetableEntry(
      scheduleId: '$cls-$weekday',
      className: cls,
      weekday: weekday,
      startTime: '19:00',
      endTime: '20:30',
      room: room,
    );

void main() {
  group('ParentClassDetailScreen', () {
    setUp(() async {
      await diContainer.reset();
      // Bật preview để có chi tiết lớp demo
      diContainer.registerSingleton<ParentLearningRepository>(
        ParentLearningRepositoryImpl(enablePreviewFallback: true),
      );
    });

    tearDown(diContainer.reset);

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentClassDetailScreen(
            childId: ParentLearningRepositoryImpl.studentMinhId,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should drop unavailable share and rules actions', (
      tester,
    ) async {
      await pump(tester);

      // Thiết kế mới bỏ hẳn "Chia sẻ lớp" / "Quy chế lớp" (chưa khả dụng)
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should disable message teacher for preview data', (
      tester,
    ) async {
      await pump(tester);

      final message = find.widgetWithText(
        TextButton,
        'Nhắn tin (Chưa khả dụng)',
      );
      expect(tester.widget<TextButton>(message).onPressed, isNull);
      await tester.tap(message, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.textContaining('Mở hội thoại'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should show fixed timetable of this class only', (
      tester,
    ) async {
      final learning = _LearningRepo();
      final timetable = _TimetableRepo();
      when(() => learning.getClassDetail('cls-1', childId: 'c1')).thenAnswer(
        (_) async => const ParentClassDetailModel(
          classId: 'cls-1',
          className: 'Toán 9A',
          childName: 'An',
          childId: 'c1',
          semester: '',
          teacherName: 'Cô Hạnh',
          teacherTitle: '',
          teacherInitials: 'CH',
          scheduleFixed: 'T3 · 08:00–09:00',
          roomOrPlatform: '',
          completedSessions: 1,
          totalSessions: 10,
          attendanceRatePercent: 90,
          averageGrade: null,
          lessons: [],
        ),
      );
      when(() => timetable.getTimetable('c1')).thenAnswer(
        (_) async => Result.success(
          ParentChildTimetable(
            childId: 'c1',
            entries: [
              _entry('Toán 9A', DateTime.friday, room: '301'),
              _entry('Toán 9A', DateTime.monday),
              _entry('Văn 9', DateTime.tuesday),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentClassDetailScreen(
            classId: 'cls-1',
            childId: 'c1',
            repository: learning,
            timetableRepository: timetable,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Thứ sắp theo tuần, chỉ lớp này (không lấy Văn 9), phòng không lặp chữ
      expect(find.text('T2, T6 · 19:00–20:30\nPhòng 301'), findsOneWidget);
      expect(find.textContaining('08:00'), findsNothing);
    });
  });
}
