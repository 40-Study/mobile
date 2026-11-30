import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class _MockCubit extends MockCubit<StudentLiveRoomState>
    implements StudentLiveRoomCubit {}

Future<void> _pump(
  WidgetTester tester,
  _MockCubit cubit,
  StudentLiveRoomState state, {
  Locale locale = const Locale('vi'),
}) async {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.retry()).thenAnswer((_) async {});
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<StudentLiveRoomCubit>.value(
        value: cubit,
        child: const StudentLiveRoomScreen(),
      ),
    ),
  );
}

void main() {
  group('StudentLiveRoomScreen', () {
    late _MockCubit cubit;
    setUp(() => cubit = _MockCubit());

    for (final locale in const [Locale('vi'), Locale('en')]) {
      testWidgets('should show loading text in ${locale.languageCode}', (
        tester,
      ) async {
        await _pump(
          tester,
          cubit,
          const StudentLiveRoomState(status: StudentLiveRoomStatus.loading),
          locale: locale,
        );
        final l10n = lookupAppLocalizations(locale);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(l10n.studentLiveLoading), findsOneWidget);
        expect(find.text(l10n.studentLiveRoomTitle), findsOneWidget);
      });

      testWidgets(
        'should show not started error with retry in ${locale.languageCode}',
        (tester) async {
          await _pump(
            tester,
            cubit,
            const StudentLiveRoomState(
              status: StudentLiveRoomStatus.failure,
              title: 'Toán 10',
              failure: ServerFailure(code: StudentLiveErrorCodes.notStarted),
            ),
            locale: locale,
          );
          final l10n = lookupAppLocalizations(locale);
          expect(find.text('Toán 10'), findsOneWidget);
          expect(find.text(l10n.studentLiveErrorNotStarted), findsOneWidget);
          await tester.tap(find.text(l10n.tryAgainButton));
          verify(() => cubit.retry()).called(1);
        },
      );
    }

    testWidgets('should hide retry when class ended', (tester) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          failure: ServerFailure(code: StudentLiveErrorCodes.ended),
        ),
      );
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.text(l10n.studentLiveErrorEnded), findsOneWidget);
      expect(find.text(l10n.tryAgainButton), findsNothing);
      expect(find.text(l10n.studentLiveBackButton), findsOneWidget);
    });

    testWidgets('should show network error text for NetworkFailure', (
      tester,
    ) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.failure,
          failure: NetworkFailure(),
        ),
        locale: const Locale('en'),
      );
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.errorNetworkError), findsOneWidget);
      expect(find.text(l10n.tryAgainButton), findsOneWidget);
    });

    testWidgets('should offer reconnect after network drop', (tester) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(status: StudentLiveRoomStatus.disconnected),
      );
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.text(l10n.studentLiveDisconnected), findsOneWidget);
      await tester.tap(find.text(l10n.studentLiveReconnectButton));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('should show waiting text and reconnecting banner in room', (
      tester,
    ) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.reconnecting,
          remoteCount: 2,
        ),
        locale: const Locale('en'),
      );
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.studentLiveReconnecting), findsOneWidget);
      expect(find.text(l10n.studentLiveWaitingTeacher), findsOneWidget);
      expect(find.text(l10n.studentLiveParticipantCount(2)), findsOneWidget);
      expect(find.text(l10n.studentLiveLeaveButton), findsOneWidget);
    });
  });
}
