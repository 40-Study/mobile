import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_assistant_cubit.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_edit_cubit.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

class _Repo extends Mock implements PortfolioRepository {}

const _valid = PortfolioDocument(
  headline: 'H',
  summary: 'S',
  contact: PortfolioContact(fullName: 'Minh'),
);

void main() {
  setUpAll(() => registerFallbackValue(const PortfolioDocument()));

  group('PortfolioEditCubit', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    test('should track dirty and skill edits', () {
      final cubit = PortfolioEditCubit(repo, initial: _valid);
      expect(cubit.state.dirty, isFalse);
      cubit
        ..addSkill('Python', defaultCategory: 'Kỹ năng')
        ..addSkill('python', defaultCategory: 'Kỹ năng')
        ..addSkill('Git', defaultCategory: 'Kỹ năng');
      expect(cubit.state.draft.skills.single.category, 'Kỹ năng');
      expect(cubit.state.draft.allSkills, ['Python', 'Git']);
      expect(cubit.state.dirty, isTrue);
      cubit
        ..removeSkill(0, 0)
        ..removeSkill(0, 0);
      expect(cubit.state.draft.skills, isEmpty);
      expect(cubit.state.dirty, isFalse);
    });

    test('should stop adding projects at backend limit', () {
      final cubit = PortfolioEditCubit(repo, initial: _valid);
      for (var i = 0; i < PortfolioLimits.projects + 3; i++) {
        cubit.saveProject(PortfolioProject(title: 'P$i'));
      }
      expect(cubit.state.draft.projects.length, PortfolioLimits.projects);
      cubit.saveProject(const PortfolioProject(title: 'X'), index: 0);
      expect(cubit.state.draft.projects.first.title, 'X');
    });

    blocTest<PortfolioEditCubit, PortfolioEditState>(
      'should block save and flag errors when required fields empty',
      build: () => PortfolioEditCubit(repo, initial: const PortfolioDocument()),
      act: (c) => c.save(),
      verify: (c) {
        expect(c.state.showErrors, isTrue);
        expect(c.state.errors, {
          PortfolioFieldError.headline,
          PortfolioFieldError.summary,
          PortfolioFieldError.fullName,
        });
        verifyNever(() => repo.save(any()));
      },
    );

    blocTest<PortfolioEditCubit, PortfolioEditState>(
      'should save once and mark clean',
      setUp: () => when(() => repo.save(any())).thenAnswer(
        (inv) async =>
            Result.success(inv.positionalArguments.first as PortfolioDocument),
      ),
      build: () => PortfolioEditCubit(repo, initial: _valid),
      act: (c) async {
        c.setHeadline('New');
        final first = c.save();
        await c.save();
        await first;
      },
      verify: (c) {
        expect(c.state.dirty, isFalse);
        expect(c.state.saved.headline, 'New');
        expect(c.state.savedSerial, 1);
        verify(() => repo.save(any())).called(1);
      },
    );

    test('should apply AI suggestion as unsaved draft and bump revision', () {
      final cubit = PortfolioEditCubit(repo, initial: _valid)
        ..applySuggestion(_valid.copyWith(summary: 'AI'));
      expect(cubit.state.draft.summary, 'AI');
      expect(cubit.state.revision, 1);
      expect(cubit.state.dirty, isTrue);
    });
  });

  group('PortfolioAssistantCubit', () {
    late _Repo repo;
    var now = DateTime(2026, 12, 3, 20);
    setUp(() {
      repo = _Repo();
      now = DateTime(2026, 12, 3, 20);
    });

    void stubChat(ApiResult<PortfolioChatResult> result) => when(
      () => repo.chat(
        message: any(named: 'message'),
        history: any(named: 'history'),
        current: any(named: 'current'),
      ),
    ).thenAnswer((_) async => result);

    test(
      'should append reply with suggestion and lock at zero quota',
      () async {
        final reset = DateTime(2026, 12, 3, 20, 1);
        stubChat(
          Result.success(
            PortfolioChatResult(
              reply: const PortfolioChatReply(message: 'ok', portfolio: _valid),
              quota: PortfolioChatQuota(
                limit: 10,
                remaining: 0,
                resetAt: reset,
              ),
            ),
          ),
        );
        final cubit = PortfolioAssistantCubit(repo, now: () => now);
        await cubit.send('viết', _valid);
        expect(cubit.state.messages.length, 2);
        expect(cubit.state.messages.last.suggestion, _valid);
        expect(cubit.state.limitedUntil, reset);
        await cubit.send('nữa', _valid);
        verify(
          () => repo.chat(
            message: any(named: 'message'),
            history: any(named: 'history'),
            current: any(named: 'current'),
          ),
        ).called(1);
        now = reset.add(const Duration(seconds: 1));
        cubit.releaseLimitIfExpired();
        expect(cubit.state.limited, isFalse);
      },
    );

    test('should send previous turns as history', () async {
      stubChat(
        const Result.success(
          PortfolioChatResult(reply: PortfolioChatReply(message: 'a1')),
        ),
      );
      final cubit = PortfolioAssistantCubit(repo, now: () => now);
      await cubit.send('q1', _valid);
      await cubit.send('q2', _valid);
      final captured =
          verify(
                () => repo.chat(
                  message: 'q2',
                  history: captureAny(named: 'history'),
                  current: any(named: 'current'),
                ),
              ).captured.single
              as List<PortfolioChatTurn>;
      expect(captured, const [
        PortfolioChatTurn(role: PortfolioChatRole.user, content: 'q1'),
        PortfolioChatTurn(role: PortfolioChatRole.assistant, content: 'a1'),
      ]);
    });

    test('should drop failed message and lock on rate limit', () async {
      final retry = DateTime(2026, 12, 3, 20, 0, 42);
      stubChat(
        Result.failure(
          ServerFailure(
            code: portfolioChatLimitedCode,
            statusCode: 429,
            errors: [
              ValidationError(
                field: portfolioRetryAtField,
                message: '${retry.millisecondsSinceEpoch}',
              ),
            ],
          ),
        ),
      );
      final cubit = PortfolioAssistantCubit(repo, now: () => now);
      await cubit.send('hi', _valid);
      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.failedText, 'hi');
      expect(cubit.state.limitedUntil, retry);
    });
  });
}
