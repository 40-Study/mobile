import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/presentation/schedule/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class _MockCubit extends MockCubit<StudentLiveSessionsState>
    implements StudentLiveSessionsCubit {}

Future<void> _pump(
  WidgetTester tester,
  _MockCubit cubit,
  StudentLiveSessionsState state,
  Locale locale,
) async {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.load()).thenAnswer((_) async {});
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<StudentLiveSessionsCubit>.value(
          value: cubit,
          child: const LiveNowList(),
        ),
      ),
    ),
  );
}

void main() {
  group('LiveNowList', () {
    late _MockCubit cubit;
    setUp(() => cubit = _MockCubit());

    for (final locale in const [Locale('vi'), Locale('en')]) {
      final l10n = lookupAppLocalizations(locale);
      testWidgets('should list live sessions with join button '
          '(${locale.languageCode})', (tester) async {
        await _pump(
          tester,
          cubit,
          const StudentLiveSessionsState(
            status: StudentLiveSessionsStatus.success,
            sessions: [
              StudentLiveSession(id: 's1', title: 'Toán 10', status: 'live'),
              StudentLiveSession(id: 's2', title: '', status: 'live'),
            ],
          ),
          locale,
        );
        expect(find.text(l10n.studentLiveNowTitle), findsOneWidget);
        expect(find.text('Toán 10'), findsOneWidget);
        expect(find.text(l10n.studentLiveUntitled), findsOneWidget);
        expect(find.byType(StudentLiveJoinButton), findsNWidgets(2));
      });

      testWidgets('should show error with retry (${locale.languageCode})', (
        tester,
      ) async {
        await _pump(
          tester,
          cubit,
          const StudentLiveSessionsState(
            status: StudentLiveSessionsStatus.failure,
            failure: NetworkFailure(),
          ),
          locale,
        );
        expect(
          find.textContaining(l10n.studentLiveSessionsError),
          findsOneWidget,
        );
        await tester.tap(find.text(l10n.tryAgainButton));
        verify(() => cubit.load()).called(1);
      });
    }

    testWidgets('should render nothing when no live session', (tester) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveSessionsState(
          status: StudentLiveSessionsStatus.success,
        ),
        const Locale('vi'),
      );
      expect(find.byType(StudentLiveJoinButton), findsNothing);
      expect(
        find.text(
          lookupAppLocalizations(const Locale('vi')).studentLiveNowTitle,
        ),
        findsNothing,
      );
    });
  });
}
