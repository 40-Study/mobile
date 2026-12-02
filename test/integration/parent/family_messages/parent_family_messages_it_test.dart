@Timeout(Duration(seconds: 120))
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/data/parent_invitation_api_client.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/messages/parent_teacher_contacts_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_app_header.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';

import '../../student/support/student_it_harness.dart';

class _Auth extends Mock implements AuthRepository {}

class _LinkRepo extends Mock implements ParentLinkRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Unread extends MockCubit<MessagesUnreadState>
    implements MessagesUnreadCubit {}

const _an = UserModel(id: 'c1', email: 'an@x.vn', fullName: 'Nguyễn An');
const _binh = UserModel(id: 'c2', email: 'binh@x.vn', fullName: 'Trần Bình');

Map<String, Object?> _invitation(String id, String name) => {
  'id': id,
  'relationship': 'parent',
  'message': 'Bố ơi, liên kết với con nhé',
  'created_at': '2026-11-30T00:00:00Z',
  'expires_at': '2099-12-30T00:00:00Z',
  'student': {'user_name': name.toLowerCase(), 'full_name': name},
};

Future<void> _settle(WidgetTester tester, [int rounds = 12]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
  }
}

void main() {
  group('ManageChildrenScreen invitations', () {
    late FakeBackend backend;
    late _Auth auth;
    late ParentInvitationRepository invitations;
    late _LinkRepo linkRepo;

    setUp(() {
      backend = FakeBackend();
      auth = _Auth();
      // Quản lý con tải thêm yêu cầu đã gửi (mục Đang chờ)
      linkRepo = _LinkRepo();
      when(
        linkRepo.getSentRequests,
      ).thenAnswer((_) async => const Result.success([]));
      invitations = ParentInvitationRepositoryImpl(
        ParentInvitationApiClient(fakeDio(backend)),
      );
      when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
      backend.reply(
        'GET',
        '/api/invitations/pending',
        200,
        ok([_invitation('i1', 'Trần Bình')]),
      );
    });

    Widget app({
      Locale locale = const Locale('vi'),
      ThemeMode mode = ThemeMode.light,
    }) => RepositoryProvider<AuthRepository>.value(
      value: auth,
      child: studentApp(
        ManageChildrenScreen(
          linkRepository: linkRepo,
          invitationRepository: invitations,
        ),
        locale: locale,
        themeMode: mode,
      ),
    );

    testWidgets('should accept invitation then reload linked children', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      backend.reply('POST', '/api/invitations/i1/respond', 200, ok(null));
      await tester.pumpWidget(app());
      await _settle(tester);

      expect(find.text('Lời mời từ con'), findsOneWidget);
      expect(find.text('Trần Bình'), findsOneWidget);
      expect(find.text('mời bạn làm bố/mẹ'), findsOneWidget);

      when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]);
      await tester.tap(find.byKey(const Key('parent_invitation_accept_i1')));
      await _settle(tester);

      expect(
        backend.callsTo('POST', '/api/invitations/i1/respond').single.data,
        {'action': 'accept'},
      );
      expect(find.text('Lời mời từ con'), findsNothing);
      expect(
        find.text('Đã chấp nhận lời mời. Con đã được liên kết.'),
        findsOneWidget,
      );
      verify(() => auth.getChildren()).called(2);
      expect(find.text('Trần Bình'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should reject only after confirmation', (tester) async {
      setViewport(tester, kStudentViewports['android-360']!);
      backend.reply('POST', '/api/invitations/i1/respond', 200, ok(null));
      await tester.pumpWidget(app());
      await _settle(tester);

      await tester.tap(find.byKey(const Key('parent_invitation_reject_i1')));
      await tester.pumpAndSettle();
      expect(find.text('Từ chối lời mời?'), findsOneWidget);
      await tester.tap(find.text('Không'));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/invitations/i1/respond'), isEmpty);

      await tester.tap(find.byKey(const Key('parent_invitation_reject_i1')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('parent_invitation_reject_confirm')),
      );
      await _settle(tester);
      expect(
        backend.callsTo('POST', '/api/invitations/i1/respond').single.data,
        {'action': 'reject'},
      );
      expect(find.text('Đã từ chối lời mời.'), findsOneWidget);
      verify(() => auth.getChildren()).called(1);
    });

    testWidgets('should show error with retry when pending load fails', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      backend.failNetwork('GET', '/api/invitations/pending');
      await tester.pumpWidget(app());
      await _settle(tester);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
    });

    testWidgets('should render across viewports, scale, theme and locale', (
      tester,
    ) async {
      for (final size in kStudentViewports.values) {
        for (final scale in [1.0, 2.0]) {
          for (final mode in [ThemeMode.light, ThemeMode.dark]) {
            for (final locale in [const Locale('vi'), const Locale('en')]) {
              setViewport(tester, size, textScale: scale);
              await tester.pumpWidget(app(locale: locale, mode: mode));
              await _settle(tester, 4);
              expectNoRenderErrors(tester);
            }
          }
        }
      }
    });
  });

  group('ParentTeacherContactsScreen', () {
    late FakeBackend backend;
    late _Auth auth;
    late ParentTeacherContactsRepository repo;

    setUp(() {
      backend = FakeBackend();
      auth = _Auth();
      repo = ParentTeacherContactsRepositoryImpl(
        auth,
        ParentHomeApiClient(fakeDio(backend)),
      );
      when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]);
      for (final id in ['c1', 'c2']) {
        backend.reply(
          'GET',
          '/api/parent/children/$id/courses',
          200,
          ok({
            'courses': [
              {
                'course_name': 'Toán nâng cao lớp 6 cho học sinh giỏi',
                'instructor_id': '11111111-1111-4111-8111-111111111111',
                'instructor_name': 'Cô Nguyễn Thị Hà',
              },
            ],
          }),
        );
      }
    });

    Widget app(
      ValueChanged<ParentTeacherContact> onTap, {
      Locale locale = const Locale('vi'),
      ThemeMode mode = ThemeMode.light,
    }) => studentApp(
      BlocProvider(
        create: (_) => ParentTeacherContactsCubit(repo)..load(),
        child: ParentTeacherContactsScreen(onContactTap: onTap),
      ),
      locale: locale,
      themeMode: mode,
    );

    testWidgets('should list merged teachers and open chat on tap', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      ParentTeacherContact? tapped;
      await tester.pumpWidget(app((c) => tapped = c));
      await _settle(tester);

      expect(find.text('Cô Nguyễn Thị Hà'), findsOneWidget);
      // v7: các lớp/con gộp vào dòng phụ của ParentStatusRow
      expect(
        find.textContaining(
          'Toán nâng cao lớp 6 cho học sinh giỏi (con: Trần Bình)',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cô Nguyễn Thị Hà'));
      expect(tapped?.id, '11111111-1111-4111-8111-111111111111');
    });

    testWidgets('should show only teachers of the selected child', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      backend.reply(
        'GET',
        '/api/parent/children/c2/courses',
        200,
        ok({
          'courses': [
            {
              'course_name': 'Văn 6',
              'instructor_id': '22222222-2222-4222-8222-222222222222',
              'instructor_name': 'Thầy Minh',
            },
          ],
        }),
      );
      final scope = ParentChildScopeCubit()
        ..childrenLoaded([
          FamilyScopeChild.sample(id: 'c1', name: 'Nguyễn An'),
          FamilyScopeChild.sample(id: 'c2', name: 'Trần Bình'),
        ])
        ..childSelected('c1');
      addTearDown(scope.close);
      await tester.pumpWidget(
        studentApp(
          BlocProvider.value(
            value: scope,
            child: BlocProvider(
              create: (_) => ParentTeacherContactsCubit(repo)..load(),
              child: ParentTeacherContactsScreen(onContactTap: (_) {}),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('Cô Nguyễn Thị Hà'), findsOneWidget);
      expect(find.text('Thầy Minh'), findsNothing);

      scope.childSelected('c2');
      await _settle(tester);
      expect(find.text('Cô Nguyễn Thị Hà'), findsNothing);
      expect(find.text('Thầy Minh'), findsOneWidget);
    });

    testWidgets('should show no-courses state without fake data', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      for (final id in ['c1', 'c2']) {
        backend.reply(
          'GET',
          '/api/parent/children/$id/courses',
          200,
          ok({'courses': <Object>[]}),
        );
      }
      await tester.pumpWidget(app((_) {}));
      await _settle(tester);
      expect(
        find.text(
          'Con chưa tham gia khoá học nào nên chưa có giáo viên để nhắn.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should show error and retry', (tester) async {
      setViewport(tester, kStudentViewports['android-360']!);
      backend.failNetwork('GET', '/api/parent/children/c1/courses');
      await tester.pumpWidget(app((_) {}));
      await _settle(tester);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Cô Nguyễn Thị Hà'), findsNothing);
    });

    testWidgets('should render across viewports, scale, theme and locale', (
      tester,
    ) async {
      for (final size in kStudentViewports.values) {
        for (final scale in [1.0, 2.0]) {
          for (final mode in [ThemeMode.light, ThemeMode.dark]) {
            for (final locale in [const Locale('vi'), const Locale('en')]) {
              setViewport(tester, size, textScale: scale);
              await tester.pumpWidget(app((_) {}, locale: locale, mode: mode));
              await _settle(tester, 4);
              expectNoRenderErrors(tester);
            }
          }
        }
      }
    });
  });

  group('ParentMessagesButton', () {
    late _AuthBloc authBloc;

    setUp(() {
      authBloc = _AuthBloc();
      when(() => authBloc.state).thenReturn(AuthInitial());
    });

    Widget header({MessagesUnreadCubit? unread, VoidCallback? onOpen}) {
      final h = onOpen == null
          ? const ParentAppHeader(title: 'Lịch học')
          : Row(children: [ParentMessagesButton(onPressed: onOpen)]);
      return BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: studentApp(
          Scaffold(
            body: unread == null
                ? h
                : BlocProvider<MessagesUnreadCubit>.value(
                    value: unread,
                    child: h,
                  ),
          ),
        ),
      );
    }

    testWidgets('should appear in parent header with unread badge', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['small-320']!, textScale: 2);
      final unread = _Unread();
      when(() => unread.state).thenReturn(const MessagesUnreadState(total: 3));
      await tester.pumpWidget(header(unread: unread));
      await tester.pump();

      expect(find.byKey(const Key('parent_messages_button')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should render icon without cubit and call onPressed', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      var opened = 0;
      await tester.pumpWidget(header(onOpen: () => opened++));
      await tester.tap(find.byKey(const Key('parent_messages_button')));
      expect(opened, 1);
    });
  });
}
