import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

import '../reports/fake_adapter.dart';

// Shape thật theo service.PortfolioMeResponse / PortfolioDocument
Map<String, Object?> documentJson() => {
  'template': 'minimal',
  'language': 'vi',
  'headline': 'Học sinh yêu Python',
  'target_role': 'Intern',
  'summary': 'Lớp 10, thích làm game.',
  'contact': {
    'full_name': 'Minh Anh',
    'email': 'a@b.c',
    'phone': '0909',
    'location': 'HN',
    'links': ['github.com/minhanh'],
  },
  'skills': [
    {
      'category': 'Ngôn ngữ',
      'items': ['Python', 'Git'],
      'evidence': 'x',
    },
  ],
  'projects': [
    {
      'title': 'Game rắn',
      'role': 'Dev',
      'tech_stack': ['Python', 'Pygame'],
      'highlights': ['100 người chơi'],
      'source': 'Tự bổ sung',
    },
  ],
  'courses': [
    {'title': 'Python cơ bản', 'progress': 100, 'level': 'beginner'},
  ],
  'certificates': [
    {'title': 'Python', 'code': 'C-1', 'issued_at': '2026-01-01'},
  ],
  'achievements': [
    {'title': 'CLB Tin học', 'detail': 'Thành viên'},
  ],
  'custom_sections': [
    {
      'title': 'Sở thích',
      'items': ['Cờ vua'],
    },
  ],
};

void main() {
  group('DioPortfolioRepository', () {
    late Dio dio;
    late FakeAdapter adapter;
    late DioPortfolioRepository repository;
    final now = DateTime(2026, 12, 3, 20, 30);

    setUp(() {
      adapter = FakeAdapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      repository = DioPortfolioRepository(dio, now: () => now);
    });
    tearDown(() => dio.close(force: true));

    test(
      'should parse /portfolio/me with evidence user and document',
      () async {
        adapter.body = {
          'data': {
            'configured': true,
            'evidence': {
              'user': {'full_name': 'Minh Anh', 'email': 'a@b.c'},
            },
            'portfolio': documentJson(),
            'updated_at': '2026-12-01T10:00:00Z',
          },
        };
        final me = (await repository.getMe()).valueOrNull!;
        expect(adapter.request.path, '/api/portfolio/me');
        expect(me.aiConfigured, isTrue);
        expect(me.portfolio!.projects.single.techStack, ['Python', 'Pygame']);
        expect(me.portfolio!.allSkills, ['Python', 'Git']);
        expect(me.portfolio!.achievements.single.detail, 'Thành viên');
      },
    );

    test('should draft from evidence user when no portfolio saved', () async {
      adapter.body = {
        'data': {
          'configured': false,
          'evidence': {
            'user': {'full_name': 'Minh Anh', 'email': 'a@b.c'},
          },
          'portfolio': null,
        },
      };
      final me = (await repository.getMe()).valueOrNull!;
      expect(me.portfolio, isNull);
      expect(me.draft.contact.fullName, 'Minh Anh');
      expect(me.draft.contact.email, 'a@b.c');
    });

    test('should PUT document keeping fields the app does not edit', () async {
      final doc = PortfolioDocument.tryParse(documentJson())!;
      adapter.body = {'data': documentJson()};
      await repository.save(doc.copyWith(headline: 'Mới'));
      expect(adapter.request.method, 'PUT');
      final sent = adapter.sentData! as Map<String, dynamic>;
      expect(sent['headline'], 'Mới');
      expect(sent['template'], 'minimal');
      expect(sent['target_role'], 'Intern');
      expect((sent['contact'] as Map)['phone'], '0909');
      expect((sent['courses'] as List).single, {
        'title': 'Python cơ bản',
        'progress': 100,
        'level': 'beginner',
      });
      expect((sent['certificates'] as List).single['code'], 'C-1');
      expect((sent['custom_sections'] as List).single['title'], 'Sở thích');
      expect((sent['projects'] as List).single['source'], 'Tự bổ sung');
    });

    test('should send chat payload and read quota headers', () async {
      adapter
        ..headers = {
          'x-ratelimit-limit': ['10'],
          'x-ratelimit-remaining': ['7'],
          'x-ratelimit-reset': ['1796328000'],
        }
        ..body = {
          'data': {
            'action': 'update',
            'message': 'Đã cập nhật',
            'portfolio': documentJson(),
          },
        };
      final history = List.generate(
        14,
        (i) => PortfolioChatTurn(role: PortfolioChatRole.user, content: '$i'),
      );
      final result = await repository.chat(
        message: ' Viết giới thiệu ',
        history: history,
        current: const PortfolioDocument(),
      );
      final sent = adapter.sentData! as Map<String, dynamic>;
      expect(adapter.request.path, '/api/portfolio/chat');
      expect(sent['message'], 'Viết giới thiệu');
      expect((sent['history'] as List).length, 12);
      expect((sent['history'] as List).first, {'role': 'user', 'content': '2'});
      expect(sent['force_generate'], isFalse);
      final value = result.valueOrNull!;
      expect(value.quota!.remaining, 7);
      expect(value.quota!.limit, 10);
      expect(
        value.quota!.resetAt,
        DateTime.fromMillisecondsSinceEpoch(1796328000 * 1000),
      );
      expect(value.reply.portfolio!.headline, 'Học sinh yêu Python');
    });

    test('should parse clarify options without portfolio', () async {
      adapter.body = {
        'data': {
          'action': 'clarify',
          'message': 'Bạn muốn vị trí nào?',
          'clarification': {
            'question': 'Vị trí?',
            'options': ['Python', 'Web'],
            'placeholder': '...',
          },
        },
      };
      final reply = (await repository.chat(
        message: 'tạo CV',
        history: const [],
        current: const PortfolioDocument(),
      )).valueOrNull!.reply;
      expect(reply.options, ['Python', 'Web']);
      expect(reply.portfolio, isNull);
    });

    test('should map rate limiter 429 to retry time', () async {
      adapter
        ..status = 429
        ..body = {'error': 'Bạn gửi quá nhanh', 'retry_after': 42};
      final result = await repository.chat(
        message: 'hi',
        history: const [],
        current: const PortfolioDocument(),
      );
      final failure = result.errorOrNull!;
      expect(failure.code, portfolioChatLimitedCode);
      expect(portfolioRetryAt(failure), now.add(const Duration(seconds: 42)));
    });

    test('should keep upstream AI 429 as unavailable, not quota', () async {
      adapter
        ..status = 429
        ..body = {'code': 'AI_RATE_LIMITED', 'message': 'busy'};
      final failure = (await repository.chat(
        message: 'hi',
        history: const [],
        current: const PortfolioDocument(),
      )).errorOrNull!;
      expect(failure, isA<ServerFailure>());
      expect(failure.code, 'AI_RATE_LIMITED');
      expect(portfolioRetryAt(failure), isNull);
    });
  });
}
