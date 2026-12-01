import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';
import 'package:study/features/student/presentation/public_profile/weekly_study_chart.dart';
import 'package:study/l10n/app_localizations.dart';

import 'fixtures.dart';

class _Repository extends Mock implements PublicProfileRepository {}

Widget _app(Widget child, {String locale = 'vi'}) => MaterialApp(
  locale: Locale(locale),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

Map<String, dynamic> _json({
  Object? fullName = 'Learner Name',
  Object? weekly = const [0, 15, 0, 30, 45, 0, 20],
  bool private = false,
}) {
  final json = publicProfileJson(private: private);
  if (fullName == null) {
    json.remove('full_name');
  } else {
    json['full_name'] = fullName;
  }
  json['stats'] = <String, dynamic>{
    ...json['stats'] as Map<String, Object?>,
    'level_progress': 40,
    'weekly_study_minutes': weekly,
  };
  return json;
}

void main() {
  group('StudentPublicProfile', () {
    test('should fall back to user_name when full_name is hidden', () {
      expect(
        StudentPublicProfile.tryParse(_json(fullName: null))!.name,
        'student',
      );
      expect(
        StudentPublicProfile.tryParse(_json(fullName: '  '))!.name,
        'student',
      );
      expect(
        StudentPublicProfile.tryParse(
          _json(fullName: null, private: true),
        )!.name,
        'student',
      );
    });

    test('should parse level_progress and 7-day study minutes', () {
      final stats = StudentPublicProfile.tryParse(_json())!.stats!;
      expect(stats.level, 4);
      expect(stats.levelProgress, 40);
      expect(stats.weeklyStudyMinutes, [0, 15, 0, 30, 45, 0, 20]);
    });

    test('should drop weekly minutes with wrong shape', () {
      for (final weekly in <Object?>[
        <int>[],
        [1, 2, 3],
        [0, 15, 0, -30, 45, 0, 20],
        [0, 15, 0, '30', 45, 0, 20],
        null,
      ]) {
        final stats = StudentPublicProfile.tryParse(
          _json(weekly: weekly),
        )!.stats!;
        expect(stats.weeklyStudyMinutes, isEmpty, reason: '$weekly');
      }
    });
  });

  group('WeeklyStudyMinutesChart', () {
    testWidgets('should end with today in Vietnam time', (tester) async {
      final handle = tester.ensureSemantics();
      // 20:00 UTC thứ Ba 01/12 = 03:00 thứ Tư 02/12 giờ VN
      await tester.pumpWidget(
        _app(
          WeeklyStudyMinutesChart(
            minutes: const [0, 15, 0, 30, 45, 0, 20],
            now: DateTime.utc(2026, 12, 1, 20),
          ),
        ),
      );
      expect(find.text('Phút học 7 ngày'), findsOneWidget);
      expect(find.text('Tổng 110 phút'), findsOneWidget);
      final labels = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(Row).last,
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .toList();
      expect(labels, ['T5', 'T6', 'T7', 'CN', 'T2', 'T3', 'T4']);
      expect(find.bySemanticsLabel('Hôm nay: 20 phút'), findsOneWidget);
      expect(find.bySemanticsLabel('T3: 0 phút'), findsOneWidget);
      handle.dispose();
    });
  });

  group('PublicProfileScreen', () {
    late _Repository repository;
    setUp(() => repository = _Repository());

    Future<void> pumpProfile(
      WidgetTester tester,
      Map<String, dynamic> json, {
      String locale = 'vi',
    }) async {
      when(() => repository.getProfile('1')).thenAnswer(
        (_) async => Result.success(StudentPublicProfile.tryParse(json)!),
      );
      final cubit = PublicProfileCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('1');
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlocProvider.value(
            value: cubit,
            child: const PublicProfileScreen(userId: '1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final locale in ['vi', 'en']) {
      testWidgets('should show username, level progress and chart ($locale)', (
        tester,
      ) async {
        await pumpProfile(tester, _json(fullName: null), locale: locale);
        expect(find.text('student'), findsOneWidget);
        expect(find.text('Learner Name'), findsNothing);
        expect(
          find.text(locale == 'vi' ? 'Cấp độ: 4 (40%)' : 'Level: 4 (40%)'),
          findsOneWidget,
        );
        expect(
          find.text(
            locale == 'vi' ? 'Phút học 7 ngày' : 'Study minutes, last 7 days',
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('should hide chart when weekly minutes are empty', (
      tester,
    ) async {
      await pumpProfile(tester, _json(weekly: const <int>[]));
      expect(
        find.byKey(const ValueKey('public_profile_weekly_minutes')),
        findsNothing,
      );
    });
  });
}
