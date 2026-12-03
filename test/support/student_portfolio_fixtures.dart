import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_assistant_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_edit_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';

const samplePortfolio = PortfolioDocument(
  headline: 'Học sinh yêu lập trình Python',
  summary: 'Mình đang học lớp 10, thích làm game nhỏ và tự động hoá bài tập.',
  contact: PortfolioContact(
    fullName: 'Nguyễn Minh Anh',
    email: 'minhanh@example.com',
    links: ['github.com/minhanh'],
  ),
  skills: [
    PortfolioSkillGroup(
      category: 'Kỹ năng',
      items: ['Python', 'Pygame', 'Git', 'Toán rời rạc'],
    ),
  ],
  projects: [
    PortfolioProject(
      title: 'Game rắn săn mồi',
      techStack: ['Python', 'Pygame'],
    ),
    PortfolioProject(title: 'Bot chấm bài tập Toán', techStack: ['Python']),
  ],
  achievements: [
    PortfolioAchievement(
      title: 'CLB Tin học THPT Chu Văn An',
      detail: 'Thành viên · 09/2025 – nay',
    ),
  ],
  courses: [PortfolioCourseItem(title: 'Python cơ bản', progress: 100)],
);

/// Repo giả cho portfolio (không gọi mạng).
class FakePortfolioRepository implements PortfolioRepository {
  FakePortfolioRepository({this.document = samplePortfolio});

  final PortfolioDocument? document;

  @override
  Future<ApiResult<PortfolioMe>> getMe() async => Result.success(
    PortfolioMe(
      aiConfigured: true,
      portfolio: document,
      fullName: 'Nguyễn Minh Anh',
      email: 'minhanh@example.com',
      updatedAt: DateTime(2026, 12, 1),
    ),
  );

  @override
  Future<ApiResult<PortfolioDocument>> save(PortfolioDocument doc) async =>
      Result.success(doc);

  @override
  Future<ApiResult<PortfolioChatResult>> chat({
    required String message,
    required List<PortfolioChatTurn> history,
    required PortfolioDocument current,
  }) async => const Result.success(
    PortfolioChatResult(reply: PortfolioChatReply(message: 'OK')),
  );
}

List<Widget> createStudentPortfolioFixtures() => const [
  PortfolioScreen(),
  PortfolioEditScreen(initial: samplePortfolio, aiEnabled: true),
  PortfolioAssistantScreen(current: samplePortfolio),
];
