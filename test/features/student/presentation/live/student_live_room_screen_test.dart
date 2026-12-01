import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_chat_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_participants_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/bloc/live/student_live_whiteboard_cubit.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../bloc/live/student_live_fakes.dart';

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
  when(() => cubit.toggleSpeaker()).thenAnswer((_) async {});
  when(() => cubit.toggleMicrophone()).thenAnswer((_) async {});
  when(() => cubit.toggleCamera()).thenAnswer((_) async {});
  final collab = FakeStudentLiveCollabRepository();
  final connector = FakeStudentLiveConnector();
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<StudentLiveRoomCubit>.value(value: cubit),
          BlocProvider(create: (_) => StudentLiveChatCubit(collab, connector)),
          BlocProvider(
            create: (_) => StudentLiveWhiteboardCubit(collab, connector),
          ),
          BlocProvider(
            create: (_) => StudentLiveParticipantsCubit(collab, connector),
          ),
        ],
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
      expect(find.text(l10n.studentLiveEndedTitle), findsOneWidget);
      expect(find.text(l10n.studentLiveEndedBody), findsOneWidget);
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
      expect(find.byTooltip(l10n.studentLiveLeaveButton), findsOneWidget);
    });

    testWidgets('should hide mic and camera without teacher grant', (
      tester,
    ) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(status: StudentLiveRoomStatus.connected),
      );
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.byTooltip(l10n.studentLiveMicTurnOn), findsNothing);
      expect(find.byTooltip(l10n.studentLiveCameraTurnOn), findsNothing);
    });

    testWidgets('should show only granted source and toggle it', (
      tester,
    ) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(
          status: StudentLiveRoomStatus.connected,
          canPublishMicrophone: true,
        ),
      );
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.byTooltip(l10n.studentLiveCameraTurnOn), findsNothing);
      await tester.tap(find.byTooltip(l10n.studentLiveMicTurnOn));
      verify(() => cubit.toggleMicrophone()).called(1);
    });

    testWidgets('should toggle speaker from app bar', (tester) async {
      await _pump(
        tester,
        cubit,
        const StudentLiveRoomState(status: StudentLiveRoomStatus.connected),
      );
      final l10n = lookupAppLocalizations(const Locale('vi'));
      await tester.tap(find.byTooltip(l10n.studentLiveSpeakerOff));
      verify(() => cubit.toggleSpeaker()).called(1);
    });

    testWidgets('should show kicked dialog then leave the room', (
      tester,
    ) async {
      const inRoom = StudentLiveRoomState(
        status: StudentLiveRoomStatus.connected,
      );
      const kicked = StudentLiveRoomState(
        status: StudentLiveRoomStatus.failure,
        failure: ServerFailure(code: StudentLiveErrorCodes.kicked),
      );
      whenListen(
        cubit,
        Stream.fromIterable(const [kicked]),
        initialState: inRoom,
      );
      when(() => cubit.retry()).thenAnswer((_) async {});
      final observer = _PopObserver();
      final collab = FakeStudentLiveCollabRepository();
      final connector = FakeStudentLiveConnector();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          navigatorObservers: [observer],
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<StudentLiveRoomCubit>.value(value: cubit),
                      BlocProvider(
                        create: (_) => StudentLiveChatCubit(collab, connector),
                      ),
                      BlocProvider(
                        create: (_) =>
                            StudentLiveWhiteboardCubit(collab, connector),
                      ),
                      BlocProvider(
                        create: (_) =>
                            StudentLiveParticipantsCubit(collab, connector),
                      ),
                    ],
                    child: const StudentLiveRoomScreen(),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(const Locale('vi'));
      expect(find.text(l10n.studentLiveKickedTitle), findsOneWidget);
      await tester.tap(find.text(l10n.studentLiveKickedConfirm));
      await tester.pumpAndSettle();
      expect(observer.pops, 2);
      expect(find.text('open'), findsOneWidget);
    });
  });
}

class _PopObserver extends NavigatorObserver {
  int pops = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => pops++;
}
