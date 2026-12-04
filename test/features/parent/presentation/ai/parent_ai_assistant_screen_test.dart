import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_assistant_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_top_bar.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';

import '../../../../support/screen_fixtures.dart';

class _Repo extends Mock implements AiRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An', className: 'PY-12');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

const _messageChild = AiChatAction(
  kind: AiChatActionKind.messageChild,
  targetId: 'c1',
  label: 'Nhắn An nhắc nộp bài',
  text: 'Con nộp bài nhé.',
  recipientUserId: 'c1',
);

const _openTuition = AiChatAction(
  kind: AiChatActionKind.openTuition,
  targetId: 'c1',
  label: 'Xem học phí của An',
);

void main() {
  setUpAll(() => registerFallbackValue(const AiChatRequest(message: 'x')));

  late _Repo repo;
  late List<AiChatRequest> requests;
  late List<String> cubitChildren;
  late StreamController<AiStreamEvent> events;
  final controllers = <StreamController<AiStreamEvent>>[];

  tearDown(() async {
    for (final c in controllers) {
      await c.close();
    }
    controllers.clear();
  });

  setUp(() {
    repo = _Repo();
    requests = [];
    cubitChildren = [];
    when(
      () => repo.health(),
    ).thenAnswer((_) async => const Result.success(AiHealth(healthy: true)));
    when(
      () => repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((inv) async {
      requests.add(inv.positionalArguments.first as AiChatRequest);
      events = StreamController<AiStreamEvent>();
      controllers.add(events);
      return Result.success(AiChatStream(events: events.stream));
    });
  });

  AiAssistantCubit factory(FamilyScopeChild child) {
    cubitChildren.add(child.id);
    return AiAssistantCubit(
      repo,
      page: parentAiChildPage(child.id),
      attachments: parentAiChildAttachments(child.id),
    );
  }

  Widget app(Widget home) => MaterialApp(
    locale: const Locale('vi'),
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    home: home,
  );

  Future<void> pump(
    WidgetTester tester, {
    List<FamilyScopeChild>? children,
    String? initial,
    ParentAiActionRunner? runAction,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        ParentAiAssistantScreen(
          children: children ?? [_an, _binh],
          initialChildId: initial,
          createCubit: factory,
          runAction:
              runAction ?? (context, action, {required childId}) async => false,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> answer(WidgetTester tester, List<AiChatAction> actions) async {
    events
      ..add(const AiStreamChunk('Tuần này An dự 3/3 buổi.'))
      ..add(AiStreamDone('s1', actions));
    await tester.pumpAndSettle();
  }

  group('ParentAiAssistantScreen', () {
    test('page and attachment match backend parent_child / child', () {
      expect(parentAiChildPage('c1').toJson(), {
        'kind': 'parent_child',
        'id': 'c1',
        'path': '/parent/children/c1',
      });
      expect(parentAiChildAttachments('c1').single.toJson(), {
        'kind': 'child',
        'id': 'c1',
      });
    });

    testWidgets('should show child chip and empty state for initial child', (
      tester,
    ) async {
      await pump(tester, initial: 'c2');
      expect(find.text('Đang hỏi về Bình'), findsOneWidget);
      expect(find.text('Hỏi về việc học của Bình'), findsOneWidget);
      expect(find.byKey(const Key('parent_ai_suggestion_3')), findsOneWidget);
      expect(cubitChildren, ['c2']);
    });

    testWidgets('should send suggestion with child page and attachment', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('parent_ai_suggestion_1')));
      await tester.pump();

      expect(requests, hasLength(1));
      final json = requests.single.toJson();
      expect(json['message'], 'Con còn bài nào chưa nộp?');
      expect(json['page'], {
        'kind': 'parent_child',
        'id': 'c1',
        'path': '/parent/children/c1',
      });
      expect(json['attachments'], [
        {'kind': 'child', 'id': 'c1'},
      ]);
      expect(find.text('Đang xem điểm và bài tập của An…'), findsOneWidget);
    });

    testWidgets('should switch child via sheet and start new conversation', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('parent_ai_suggestion_0')));
      await tester.pump();
      await answer(tester, const []);
      expect(find.text('Tuần này An dự 3/3 buổi.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('parent_ai_child_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Hỏi về con nào?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('parent_ai_child_c2')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('parent_ai_child_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Đang hỏi về Bình'), findsOneWidget);
      expect(find.text('Tuần này An dự 3/3 buổi.'), findsNothing);
      expect(cubitChildren, ['c1', 'c2']);

      await tester.tap(find.byKey(const Key('parent_ai_suggestion_0')));
      await tester.pump();
      expect(requests.last.page?.id, 'c2');
      expect(requests.last.sessionId, isNull);
    });

    testWidgets('should not open child sheet with only one child', (
      tester,
    ) async {
      await pump(tester, children: [_an]);
      await tester.tap(find.byKey(const Key('parent_ai_child_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Hỏi về con nào?'), findsNothing);
      expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
    });

    testWidgets('should run action with childId and mark sent on success', (
      tester,
    ) async {
      final calls = <(String, String)>[];
      await pump(
        tester,
        initial: 'c1',
        runAction: (context, action, {required childId}) async {
          calls.add((action.kind.wire, childId));
          return true;
        },
      );
      await tester.tap(find.byKey(const Key('parent_ai_suggestion_0')));
      await tester.pump();
      await answer(tester, const [_messageChild, _openTuition]);

      final childCard = find.text('Nhắn An nhắc nộp bài');
      expect(childCard, findsOneWidget);
      await tester.tap(childCard);
      await tester.pumpAndSettle();
      expect(calls, [('message_child', 'c1')]);
      // Đã gửi → nhãn đổi, bấm lại không chạy nữa
      expect(find.text('Nhắn An nhắc nộp bài'), findsNothing);

      await tester.tap(find.text('Xem học phí của An'));
      await tester.pumpAndSettle();
      expect(calls.last, ('open_tuition', 'c1'));
      // Thẻ mở màn không chuyển "đã gửi"
      expect(find.text('Xem học phí của An'), findsOneWidget);
    });

    testWidgets('should keep card when action is cancelled', (tester) async {
      var count = 0;
      await pump(
        tester,
        runAction: (context, action, {required childId}) async {
          count++;
          return false;
        },
      );
      await tester.tap(find.byKey(const Key('parent_ai_suggestion_0')));
      await tester.pump();
      await answer(tester, const [_messageChild]);
      await tester.tap(find.text('Nhắn An nhắc nộp bài'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhắn An nhắc nộp bài'));
      await tester.pumpAndSettle();
      expect(count, 2);
    });

    testWidgets('should not overflow with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('entry points', () {
    tearDown(() => GetIt.instance.reset());

    testWidgets('openParentAiAssistant uses selected child of scope', (
      tester,
    ) async {
      GetIt.instance.registerSingleton<AiRepository>(repo);
      final scope = ParentChildScopeCubit()
        ..childrenLoaded([_an, _binh])
        ..childSelected('c2');
      addTearDown(scope.close);
      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: scope,
            child: Builder(
              builder: (context) => Scaffold(
                body: ParentTopBar(
                  title: 'Home',
                  showChildBar: false,
                  onNotificationTap: () {},
                  onAssistantTap: () => openParentAiAssistant(context),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('parent_top_bar_assistant')));
      await tester.pumpAndSettle();
      expect(find.byType(ParentAiAssistantScreen), findsOneWidget);
      expect(find.text('Đang hỏi về Bình'), findsOneWidget);
    });

    testWidgets('top bar hides assistant button without callback', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: ParentTopBar(
              title: 'Home',
              showChildBar: false,
              onNotificationTap: () {},
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('parent_top_bar_assistant')), findsNothing);
    });

    testWidgets('child detail row opens assistant for that child', (
      tester,
    ) async {
      // Fixture đã đăng ký AiRepository giả
      await setUpScreenFixtures();
      await pumpScreenFixture(
        tester,
        const ChildDetailScreen(
          child: UserModel(id: 'c9', email: 'k@example.com', fullName: 'Khoa'),
        ),
      );
      final row = find.byKey(const Key('child_detail_ai'));
      expect(row, findsOneWidget);
      expect(find.text('Hỏi trợ lý về Khoa'), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ParentAiAssistantScreen), findsOneWidget);
      expect(find.text('Đang hỏi về Khoa'), findsOneWidget);
    });
  });
}
