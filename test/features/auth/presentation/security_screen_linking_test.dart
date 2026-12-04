import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/security_screen.dart';
import 'package:study/features/auth/presentation/widgets/security/linked_accounts_list.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

import '../../../integration/student/support/student_it_harness.dart';

class _Auth extends Mock implements AuthBloc {}

class _Repository extends Mock implements AuthRepository {}

void main() {
  // Backend từ chối OAuth ?mode=link (link_unsupported) → không mời liên kết
  testWidgets('should hide account linking section', (tester) async {
    final auth = _Auth();
    final repository = _Repository();
    const user = UserModel(id: 'student', fullName: 'Học sinh QA');
    when(() => auth.state).thenReturn(const AuthAuthenticated(user: user));
    when(() => auth.stream).thenAnswer((_) => const Stream<AuthState>.empty());
    when(repository.getDevices).thenAnswer((_) async => []);
    when(repository.getLinkedAccounts).thenAnswer((_) async => []);

    await tester.pumpWidget(
      RepositoryProvider<AuthRepository>.value(
        value: repository,
        child: BlocProvider<AuthBloc>.value(
          value: auth,
          child: studentApp(const SecurityScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(accountLinkingEnabled, isFalse);
    expect(find.byType(LinkedAccountsList), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });
}
