import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekly_timetable_section.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';
import 'package:study/theme/theme.dart';

class _Repo extends Mock implements ParentScheduleTimetableRepository {}

final _children = [
  FamilyScopeChild.sample(
    id: 'a',
    name: 'An Nguyễn Hoàng Bảo',
    className: '6A',
  ),
  FamilyScopeChild.sample(id: 'b', name: 'Bình', className: '9B'),
];

final _theme = MaterialTheme(Typography.material2021().black);

const _entry = ParentTimetableEntry(
  scheduleId: 's1',
  className: 'Toán nâng cao lớp 6 — luyện đề thi học sinh giỏi',
  weekday: DateTime.monday,
  startTime: '19:00',
  endTime: '20:30',
  room: 'A1',
  teacherName: 'Cô Hà',
);

void main() {
  group('ParentWeeklyTimetableSection', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<ParentTimetableCubit> pump(
      WidgetTester tester, {
      required List<String> ids,
      Locale locale = const Locale('vi'),
      Size size = const Size(390, 900),
      double textScale = 1,
      Brightness brightness = Brightness.light,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = ParentTimetableCubit(repo);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          theme: brightness == Brightness.light
              ? _theme.light()
              : _theme.dark(),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: BlocProvider.value(
                  value: cubit,
                  child: ParentWeeklyTimetableSection(children: _children),
                ),
              ),
            ),
          ),
        ),
      );
      await cubit.load(ids);
      await tester.pumpAndSettle();
      addTearDown(cubit.close);
      return cubit;
    }

    testWidgets('should render weekly entries per child and denied note', (
      tester,
    ) async {
      when(() => repo.getTimetable('a')).thenAnswer(
        (_) async => const ApiResult.success(
          ParentChildTimetable(childId: 'a', entries: [_entry]),
        ),
      );
      when(() => repo.getTimetable('b')).thenAnswer(
        (_) async => const ApiResult.success(
          ParentChildTimetable(
            childId: 'b',
            access: ParentTimetableAccess.permissionDenied,
          ),
        ),
      );

      await pump(tester, ids: ['a', 'b']);

      expect(find.text('Thời khoá biểu hằng tuần'), findsOneWidget);
      // Một dòng mỗi lớp: thứ ngắn + giờ, dòng dưới phòng · giáo viên
      expect(find.textContaining('T2 · 19:00–20:30'), findsOneWidget);
      expect(find.textContaining('Phòng A1 · Cô Hà'), findsOneWidget);
      expect(find.textContaining('Bình'), findsOneWidget);
      expect(
        find.text('Bạn chưa được cấp quyền xem lịch học của con'),
        findsOneWidget,
      );
    });

    testWidgets('should show not-linked note and upcoming live sessions', (
      tester,
    ) async {
      when(() => repo.getTimetable('a')).thenAnswer(
        (_) async => ApiResult.success(
          ParentChildTimetable(
            childId: 'a',
            liveSessions: [
              ParentTimetableLiveSession(
                sessionId: 'l1',
                className: 'Toán',
                date: DateTime(2099, 1, 5),
                startTime: '20:00',
                endTime: '21:00',
                topic: 'Ôn tập',
              ),
            ],
          ),
        ),
      );
      when(() => repo.getTimetable('b')).thenAnswer(
        (_) async => const ApiResult.success(
          ParentChildTimetable(
            childId: 'b',
            access: ParentTimetableAccess.notLinked,
          ),
        ),
      );

      await pump(tester, ids: ['a', 'b']);

      expect(find.text('Buổi trực tuyến sắp tới'), findsOneWidget);
      expect(find.text('Toán · Ôn tập'), findsOneWidget);
      expect(find.textContaining('20:00–21:00'), findsOneWidget);
      expect(
        find.text('Con chưa được liên kết hoặc liên kết chưa kích hoạt'),
        findsOneWidget,
      );
    });

    testWidgets('should show empty state instead of fake data', (tester) async {
      when(() => repo.getTimetable('a')).thenAnswer(
        (_) async =>
            const ApiResult.success(ParentChildTimetable(childId: 'a')),
      );

      await pump(tester, ids: ['a'], locale: const Locale('en'));

      expect(find.text('No timetable data yet'), findsOneWidget);
    });

    testWidgets('should hide expired schedules', (tester) async {
      when(() => repo.getTimetable('a')).thenAnswer(
        (_) async => ApiResult.success(
          ParentChildTimetable(
            childId: 'a',
            entries: [
              ParentTimetableEntry(
                scheduleId: 'old',
                className: 'Lớp cũ',
                weekday: 2,
                startTime: '08:00',
                endTime: '09:00',
                effectiveUntil: DateTime(2020),
              ),
            ],
          ),
        ),
      );

      await pump(tester, ids: ['a']);

      expect(find.text('Lớp cũ'), findsNothing);
      expect(find.text('Chưa có dữ liệu thời khoá biểu'), findsOneWidget);
    });

    testWidgets('should retry after failure', (tester) async {
      var calls = 0;
      when(() => repo.getTimetable('a')).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const ApiResult.failure(NetworkFailure())
            : const ApiResult.success(
                ParentChildTimetable(childId: 'a', entries: [_entry]),
              );
      });

      await pump(tester, ids: ['a']);
      expect(find.text('Không tải được thời khoá biểu'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.textContaining('19:00–20:30'), findsOneWidget);
    });

    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final brightness in Brightness.values) {
          testWidgets(
            'should not overflow at ${width.toInt()}px x$scale $brightness',
            (tester) async {
              when(() => repo.getTimetable(any())).thenAnswer(
                (i) async => ApiResult.success(
                  ParentChildTimetable(
                    childId: i.positionalArguments.first as String,
                    entries: const [_entry],
                  ),
                ),
              );

              await pump(
                tester,
                ids: ['a', 'b'],
                size: Size(width, 2400),
                textScale: scale,
                brightness: brightness,
              );

              expect(tester.takeException(), isNull);
              expect(find.textContaining('19:00–20:30'), findsNWidgets(2));
            },
          );
        }
      }
    }
  });
}
