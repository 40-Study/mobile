import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/parent_invitations/parent_invitations_cubit.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/parent/presentation/children/widgets/pending_invitations_section.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements ParentInvitationRepository {}

final _now = DateTime.utc(2026, 12, 1, 8);

void main() {
  group('PendingInvitationsSection', () {
    late _Repo repo;
    late ParentInvitationsCubit cubit;

    Future<void> pump(
      WidgetTester tester,
      List<ParentInvitationModel> list,
    ) async {
      when(
        () => repo.getPending(),
      ).thenAnswer((_) async => Result.success(list));
      cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: PendingInvitationsSection(now: () => _now),
            ),
          ),
        ),
      );
    }

    setUp(() => repo = _Repo());

    testWidgets('should show fallback name when backend omits student', (
      tester,
    ) async {
      await pump(tester, [
        ParentInvitationModel(
          id: 'i1',
          relationship: 'parent',
          expiresAt: _now.add(const Duration(days: 3)),
        ),
      ]);
      expect(find.text('Học viên'), findsOneWidget);
      expect(find.text('Còn 3 ngày'), findsOneWidget);
    });

    testWidgets('should show hours left when under 24h', (tester) async {
      await pump(tester, [
        ParentInvitationModel(
          id: 'i1',
          studentName: 'An',
          expiresAt: _now.add(const Duration(hours: 4, minutes: 10)),
        ),
      ]);
      expect(find.text('Còn 5 giờ'), findsOneWidget);
    });

    testWidgets('should show spinner only on the running reject button', (
      tester,
    ) async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => repo.respond('i1', accept: false),
      ).thenAnswer((_) => pending.future);
      await pump(tester, [
        const ParentInvitationModel(id: 'i1', studentName: 'An'),
      ]);
      unawaited(cubit.respond('i1', accept: false));
      await tester.pump();

      final reject = find.byKey(const Key('parent_invitation_reject_i1'));
      final accept = find.byKey(const Key('parent_invitation_accept_i1'));
      expect(
        find.descendant(
          of: reject,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: accept,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: accept, matching: find.text('Chấp nhận')),
        findsOneWidget,
      );
      pending.complete(const Result.success(null));
      await tester.pump();
    });
  });
}
