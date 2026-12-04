import 'parent_flow_fixtures.dart';
import 'parent_records_fixtures.dart';
import 'parent_sessions_fixtures.dart';
import 'student_quiz_history_fixtures.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/bloc/session_detail/student_session_cubit.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/presentation/schedule/student_session_detail_screen.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_cubit.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_cubit.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/presentation/delete_account_screen.dart';
import 'package:study/features/account/presentation/privacy_settings_screen.dart';
import 'package:study/features/account/repository/account_repository.dart';
import 'package:study/app/localization.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/core/error/failures.dart';
import '../features/student/bloc/live/student_live_fakes.dart';
import '../features/student/fixtures/contest_fixture.dart';
import 'package:study/core/error/result.dart';
import 'package:study/data/locale_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/features/auth/bloc/account/account_cubit.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/add_profile_screen.dart';
import 'package:study/features/auth/presentation/change_password_screen.dart';
import 'package:study/features/auth/presentation/edit_profile_screen.dart';
import 'package:study/features/auth/presentation/forgot_password_otp_screen.dart';
import 'package:study/features/auth/presentation/forgot_password_screen.dart';
import 'package:study/features/auth/presentation/login_role_picker_screen.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/auth/presentation/register_form_screen.dart';
import 'package:study/features/auth/presentation/register_otp_screen.dart';
import 'package:study/features/auth/presentation/reset_password_screen.dart';
import 'package:study/features/auth/presentation/role_registration_screen.dart';
import 'package:study/features/auth/presentation/security_screen.dart';
import 'package:study/features/auth/presentation/select_role_screen.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/models/models.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/main_screen.dart';
import 'package:study/features/onboarding/onboarding_screen.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_assistant_screen.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/presentation/learning/parent_learning_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/presentation/parent_shell.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';
import 'package:study/features/parent/presentation/profile/parent_profile_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/presentation/search/parent_search_screen.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
import 'package:study/features/splash_view.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_cubit.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/ai/ai_assistant_screen.dart';
import 'package:study/features/student/presentation/friends/friends_screen.dart';
import 'package:study/features/student/presentation/groups/group_detail_screen.dart';
import 'package:study/features/student/presentation/groups/group_members_screen.dart';
import 'package:study/features/student/presentation/groups/group_requests_screen.dart';
import 'package:study/features/student/presentation/groups/groups_screen.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/features/student/presentation/messages/conversation_chat_screen.dart';
import 'package:study/features/student/presentation/messages/conversations_screen.dart';
import 'package:study/widgets/chat/chat_draft_store.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';
import 'package:study/features/student/presentation/contests/student_contest_certificate_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_detail_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_leaderboard_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_play_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_result_screen.dart';
import 'package:study/features/student/presentation/contests/student_contests_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_detail_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_forum_screen.dart';
import 'package:study/features/student/presentation/leaderboard/leaderboard_screen.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';
import 'package:study/features/student/presentation/live/widgets/live_recordings_section.dart';
import 'package:study/features/student/presentation/groups/group_banned_screen.dart';
import 'package:study/features/student/presentation/groups/group_form_screen.dart';
import 'package:study/features/student/presentation/groups/group_invite_screen.dart';
import 'package:study/features/student/presentation/public_profile/certificate_verify_screen.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';
import 'package:study/features/student/presentation/wallet/coins_screen.dart';
import 'package:study/features/student/presentation/wallet/my_vouchers_screen.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/presentation/attendance/student_attendance_screen.dart';
import 'package:study/features/student/presentation/grades/student_grades_screen.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/features/student/presentation/achievement/achievement_screen.dart';
import 'package:study/features/student/presentation/achievement/all_achievements_screen.dart';
import 'package:study/features/student/presentation/achievement/all_certificates_screen.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/bookmark/bookmark_screen.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/presentation/home/home_screen.dart';
import 'package:study/features/student/presentation/learning/all_courses_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_detail_screen.dart';
import 'package:study/features/student/presentation/learning/learning_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/presentation/profile/profile_screen.dart';
import 'package:study/features/student/presentation/schedule/daily_goals_screen.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/features/student/presentation/student_shell.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluation_detail_cubit.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluations_cubit.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_repository.dart';
import 'package:study/features/student/presentation/evaluations/session_evaluation_detail_screen.dart';
import 'package:study/features/student/presentation/evaluations/session_evaluations_screen.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/repository/theme_repository.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/style.dart';
import 'package:study/theme/util.dart';

import 'student_absence_fixtures.dart';
import 'student_commerce_fixtures.dart';
import 'student_payment_fixtures.dart';
import 'student_portfolio_fixtures.dart';
import 'student_reports_fixtures.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _FakeSessionCheckIn implements SessionCheckInRepository {
  @override
  Future<ApiResult<SessionAttendanceRecord?>> getMyAttendance(
    String sessionId, {
    DateTime? sessionDate,
  }) async => const Result.success(null);

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkIn(String sessionId) async =>
      Result.success(SessionAttendanceRecord(sessionId: sessionId));

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkOut(String sessionId) async =>
      Result.success(SessionAttendanceRecord(sessionId: sessionId));
}

class _FakeAccountRepository implements AccountRepository {
  @override
  Future<ApiResult<PrivacySettings>> getPrivacySettings() async =>
      const Result.success(PrivacySettings());

  @override
  Future<ApiResult<PrivacySettings>> updatePrivacySettings(
    PrivacyChange change,
  ) async => Result.success(change.applyTo(const PrivacySettings()));
}

class _StudentRepository extends Mock implements StudentRepository {}

class _TeacherProfileRepository extends Mock
    implements TeacherProfileRepository {}

class _ContentSearchRepository extends Mock
    implements ContentSearchRepository {}

class _StudentRecordsRepository extends Mock
    implements StudentRecordsRepository {}

class _LeaderboardRepository extends Mock implements LeaderboardRepository {}

class _WalletRepository extends Mock implements WalletRepository {}

class _SessionEvaluationRepository extends Mock
    implements SessionEvaluationRepository {}

final _evaluation = SessionEvaluationItem(
  id: 'eval-1',
  source: SessionEvaluationSource.live,
  sessionTitle: 'Python · Buổi 8: Vòng lặp',
  contextTitle: 'Python cơ bản',
  startedAt: DateTime(2026, 12, 2, 19),
  durationSeconds: 5400,
  activeSeconds: 5040,
  overallScore: 86,
  band: SessionEvaluationBand.excellent,
  focusScore: 88,
  engagementScore: 74,
  disciplineScore: 92,
  headline: 'Theo sát bài',
  summary: 'Em có mặt gần trọn buổi.',
);

class _PublicProfileRepository extends Mock
    implements PublicProfileRepository {}

class _DiscussionsRepository extends Mock implements DiscussionsRepository {}

class _ContestRepository extends Mock implements ContestRepository {}

class _StudentLiveRepository extends Mock implements StudentLiveRepository {}

// Phase C: mọi repo trả lỗi chung → màn render trạng thái lỗi, không gọi mạng
late _LeaderboardRepository _leaderboardRepo;
late _WalletRepository _walletRepo;
late CommerceRepository _commerceRepo;
late _SessionEvaluationRepository _evalRepo;
late _PublicProfileRepository _publicProfileRepo;
late _DiscussionsRepository _discussionsRepo;
late _ContestRepository _contestRepo;
late _StudentLiveRepository _liveRepo;

void _setUpPhaseCRepositories(GetIt di) {
  registerFallbackValue(LeaderboardPeriod.values.first);
  registerFallbackValue(ContestListTab.values.first);
  _leaderboardRepo = _LeaderboardRepository();
  _evalRepo = _SessionEvaluationRepository();
  when(() => _evalRepo.list(page: any(named: 'page'))).thenAnswer(
    (_) async => Result.success(
      SessionEvaluationPage(
        items: [_evaluation],
        total: 1,
        summaryTotal: 1,
        avgOverallScore: 86,
      ),
    ),
  );
  when(() => _evalRepo.detail(any())).thenAnswer(
    (_) async => Result.success(
      SessionEvaluationDetail(
        item: _evaluation,
        metrics: const SessionEvaluationMetrics(joinedLateMinutes: 3),
      ),
    ),
  );
  when(
    () => _leaderboardRepo.getBoard(
      period: any(named: 'period'),
      classId: any(named: 'classId'),
    ),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _leaderboardRepo.getClasses(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _leaderboardRepo.getMyRank(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  _walletRepo = _WalletRepository();
  _commerceRepo = createFixtureCommerceRepository();
  when(
    () => _walletRepo.balance(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _walletRepo.transactions(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _walletRepo.rewards(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _walletRepo.vouchers(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  _publicProfileRepo = _PublicProfileRepository();
  when(
    () => _publicProfileRepo.getProfile(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _publicProfileRepo.verifyCertificate(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  _discussionsRepo = _DiscussionsRepository();
  when(
    () => _discussionsRepo.listPosts(
      category: any(named: 'category'),
      page: any(named: 'page'),
    ),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _discussionsRepo.listByLesson(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _discussionsRepo.getPost(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  _contestRepo = _ContestRepository();
  when(
    () => _contestRepo.list(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _contestRepo.detail(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _contestRepo.myResult(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _contestRepo.leaderboard(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _contestRepo.certificate(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  _liveRepo = _StudentLiveRepository();
  when(
    () => _liveRepo.getLiveSessions(page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  di
    ..registerSingleton<DiscussionsRepository>(_discussionsRepo)
    ..registerSingleton<ContestRepository>(_contestRepo)
    ..registerFactory<StudentLiveSessionsCubit>(
      () => StudentLiveSessionsCubit(_liveRepo),
    );
}

class _AiRepository extends Mock implements AiRepository {}

class _MessagesRepository extends Mock implements MessagesRepository {}

class _MessagesRealtime extends Mock implements MessagesRealtime {}

class _FriendsRepository extends Mock implements FriendsRepository {}

class _GroupsRepository extends Mock implements GroupsRepository {}

// Social: màn nhận repo qua constructor → mock top-level, stub lại mỗi setUp
final _aiRepo = _AiRepository();
final _messagesRepo = _MessagesRepository();
final _messagesRealtime = _MessagesRealtime();
final _friendsRepo = _FriendsRepository();
final _groupsRepo = _GroupsRepository();
final _groupsDeps = GroupsDeps(
  repository: _groupsRepo,
  friendsRepository: _friendsRepo,
  viewerId: 'user',
  openChat: (_, _) async {},
  openProfile: (_, _) async {},
);
const _group = StudyGroup(
  id: 'group',
  name: 'Nhóm Toán 10A1',
  slug: 'nhom-toan',
  privacy: GroupPrivacy.private,
  memberCount: 12,
  maxMembers: 50,
  myRole: GroupRole.owner,
);

// Mọi repo social trả lỗi chung; realtime không mở socket thật
void _setUpSocialRepositories(GetIt di) {
  registerFallbackValue(MyGroupsKind.joined);
  registerFallbackValue(FriendRequestDirection.incoming);
  when(
    () => _aiRepo.health(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.listConversations(page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.getConversation(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.listMessages(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.search(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.markRead(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _messagesRepo.unread(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(() => _messagesRepo.readMarks).thenAnswer((_) => const Stream.empty());
  when(() => _messagesRealtime.events).thenAnswer((_) => const Stream.empty());
  when(
    () => _messagesRealtime.connected,
  ).thenAnswer((_) => const Stream.empty());
  when(
    () => _messagesRealtime.deniedConversations,
  ).thenAnswer((_) => const Stream.empty());
  when(() => _messagesRealtime.isConnected).thenReturn(false);
  when(() => _messagesRealtime.watch(any())).thenReturn(null);
  when(() => _messagesRealtime.unwatch(any())).thenReturn(null);
  when(() => _messagesRealtime.ensureConnected()).thenReturn(null);
  when(
    () => _messagesRealtime.sendTyping(any(), isTyping: any(named: 'isTyping')),
  ).thenReturn(false);
  when(
    () => _friendsRepo.listFriends(
      page: any(named: 'page'),
      keyword: any(named: 'keyword'),
    ),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _friendsRepo.summary(),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _friendsRepo.listRequests(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _friendsRepo.search(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _friendsRepo.relationship(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _friendsRepo.listBlocks(page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _groupsRepo.listGroups(
      page: any(named: 'page'),
      keyword: any(named: 'keyword'),
      privacy: any(named: 'privacy'),
    ),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _groupsRepo.myGroups(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _groupsRepo.getGroup(any()),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _groupsRepo.members(
      any(),
      page: any(named: 'page'),
      banned: any(named: 'banned'),
    ),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  when(
    () => _groupsRepo.joinRequests(any(), page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
  di
    ..registerSingleton<AiRepository>(_aiRepo)
    ..registerSingleton<CommerceRepository>(_commerceRepo)
    ..registerSingleton<MessagesRepository>(_messagesRepo)
    ..registerSingleton<MessagesRealtime>(_messagesRealtime)
    ..registerSingleton<ChatDraftStore>(ChatDraftStore())
    ..registerSingleton<FriendsRepository>(_friendsRepo)
    ..registerSingleton<GroupsRepository>(_groupsRepo);
}

class _CourseRepository extends Mock implements CourseRepository {}

// Wishlist in-memory cho screen fixtures
class _FakeWishlistRepository implements WishlistRepository {
  List<WishlistItemModel> items = [];

  @override
  Stream<WishlistChange> get changes => const Stream.empty();

  @override
  Future<List<WishlistItemModel>> getWishlist() async => List.of(items);

  @override
  Future<Set<String>> getWishlistIds() async =>
      items.map((i) => i.courseId).toSet();

  @override
  Future<void> add(String courseId) async {}

  @override
  Future<void> remove(String courseId) async =>
      items.removeWhere((i) => i.courseId == courseId);
}

class _ParentLearningRepository extends Mock
    implements ParentLearningRepository {}

class _FamilyInsightsRepository extends Mock
    implements FamilyInsightsRepository {}

class _ParentHomeRepository extends Mock implements ParentHomeRepository {}

class _ParentScheduleRepository extends Mock
    implements ParentScheduleRepository {}

const _user = UserModel(
  id: 'user',
  email: 'student@example.com',
  fullName: 'Test Student',
);
const _role = RoleModel(id: 'student', name: 'STUDENT', type: 'system');
const _course = CourseModel(
  id: 'course',
  title: 'Test Course',
  instructorName: 'Test Teacher',
);
const _lesson = LessonModel(id: 'lesson', title: 'Test Lesson');
const _enrollment = EnrollmentModel(
  id: 'enrollment',
  courseId: 'course',
  course: _course,
);
const _certificate = CertificateModel(
  id: 'certificate',
  courseTitle: 'Test Course',
  userName: 'Test Student',
);
final _parentSession = ParentScheduleSession(
  id: 'session',
  childId: 'child',
  childName: 'Minh',
  childInitial: 'M',
  childBadgeColor: Colors.blue,
  subjectName: 'Toán',
  lessonTopic: 'Hàm số',
  startTime: DateTime.utc(2026, 9, 27, 9),
  endTime: DateTime.utc(2026, 9, 27, 10),
  instructorName: 'Cô Lan',
  status: ParentSessionStatus.upcoming,
);

// Each concrete screen has an explicit fixture. The inventory test below makes
// adding a screen without adding its fixture a test failure.
final _contest = ContestSummary.tryParse(contestSummaryJson())!;

List<Widget> createScreenFixtures({int itemCount = 0}) => <Widget>[
  const SplashView(),
  const MainScreen(),
  const OnboardingScreen(),
  const LoginScreen(),
  const LoginRolePickerScreen(sessionToken: 'session', roles: [_role]),
  const RoleRegistrationScreen(sessionToken: 'session'),
  const SelectRoleScreen(),
  const RegisterFormScreen(),
  const RegisterOtpScreen(),
  const ForgotPasswordScreen(),
  const ForgotPasswordOtpScreen(),
  const ResetPasswordScreen(),
  const AddProfileScreen(),
  const ChangePasswordScreen(),
  const EditProfileScreen(),
  const SecurityScreen(),
  const DeleteAccountScreen(),
  const PrivacySettingsScreen(),
  StudentSessionDetailScreen(
    item: ScheduleItemModel(
      id: 'ses-1',
      sessionId: 'ses-1',
      title: 'PY-12',
      type: 'class',
      startTime: DateTime(2026, 12, 3, 19),
      endTime: DateTime(2026, 12, 3, 20, 30),
      instructorName: 'Cô Thu Hà',
      location: '203',
    ),
    clock: () => DateTime(2026, 12, 3, 19, 5),
  ),
  const ParentShell(),
  const ParentHomeScreen(),
  const ParentLearningScreen(),
  const ParentScheduleScreen(),
  const ParentPaymentScreen(),
  ...createParentFlowFixtures(),
  ...createParentRecordsFixtures(),
  ...createStudentAbsenceFixtures(),
  ...createStudentQuizHistoryFixtures(),
  ...createParentSessionsFixtures(),
  const ParentProfileScreen(),
  const ParentClassDetailScreen(),
  const ParentCourseDetailScreen(courseId: 'course', childName: 'Minh'),
  const ParentRecommendedCoursesScreen(childId: 'child', childName: 'Minh'),
  const ParentSearchScreen(),
  ParentSessionDetailScreen(session: _parentSession),
  const ManageChildrenScreen(),
  const AddChildScreen(),
  const ChildDetailScreen(child: _user),
  ParentAiAssistantScreen(
    children: [FamilyScopeChild.sample(id: 'child', name: 'Minh')],
  ),
  const StudentShell(),
  const HomeScreen(),
  const LearningScreen(),
  const ScheduleScreen(),
  const AchievementScreen(),
  const ProfileScreen(),
  const BookmarkScreen(),
  const SearchScreen(),
  const NotificationScreen(),
  const FamilyLinkScreen(),
  const AllCoursesScreen(),
  const ExploreCoursesScreen(),
  const CourseDetailScreen(),
  const LessonDetailScreen(),
  const InstructorDetailScreen(
    instructorId: 'teacher',
    instructorName: 'Test Teacher',
  ),
  const QuizScreen(quizId: 'quiz', title: 'Test Quiz'),
  const QuizResultScreen(title: 'Test Quiz', correct: 1, total: 1, score: 100),
  AllAchievementsScreen(badges: _badges(itemCount)),
  AllCertificatesScreen(certificates: _certificates(itemCount)),
  const CertificateDetailScreen(certificate: _certificate),
  DailyGoalsScreen(date: DateTime(2026, 9, 27)),
  const SettingsScreen(),
  ...createStudentReportsFixtures(),
  ...createStudentPaymentFixtures(),
  const NotificationSettingsScreen(),
  const StudentAssignmentsScreen(),
  const LeaderboardScreen(),
  const SessionEvaluationsScreen(),
  const SessionEvaluationDetailScreen(),
  const CoinsScreen(),
  const MyVouchersScreen(),
  ...studentCommerceScreens(),
  const PublicProfileScreen(userId: 'user-2'),
  const CertificateVerifyScreen(),
  const DiscussionForumScreen(),
  const DiscussionDetailScreen(),
  const StudentLiveRoomScreen(),
  const LiveRecordingPlayerScreen(recordingId: 'r1', title: 'Toán T2'),
  const StudentContestsScreen(),
  const StudentContestDetailScreen(),
  StudentContestPlayScreen(contest: _contest),
  StudentContestResultScreen(contest: _contest),
  StudentContestLeaderboardScreen(contest: _contest),
  StudentContestCertificateScreen(contest: _contest),
  const StudentGradesScreen(),
  const StudentAttendanceScreen(),
  const StudentAttendanceClassScreen(className: 'Lớp T2'),
  const StudentAssignmentDetailScreen(
    assignment: StudentAssignment(id: 'assignment', title: 'Bài tập lớp'),
  ),
  const AiAssistantScreen(),
  const ConversationsScreen(viewerId: 'user', viewerName: 'Test Student'),
  const ConversationChatScreen(viewerId: 'user'),
  FriendsScreen(repository: _friendsRepo),
  GroupsScreen(deps: _groupsDeps),
  GroupDetailScreen(deps: _groupsDeps, slug: _group.slug),
  GroupMembersScreen(deps: _groupsDeps, group: _group),
  GroupRequestsScreen(deps: _groupsDeps, group: _group),
  GroupFormScreen(repository: _groupsRepo),
  GroupInviteScreen(deps: _groupsDeps, friends: _friendsRepo, group: _group),
  GroupBannedScreen(deps: _groupsDeps, group: _group),
  const HelpCenterScreen(),
  ...createStudentPortfolioFixtures(),
];

late AuthRepository auth;
late StudentRepository student;
late StudentRecordsRepository records;
late SharedPreferences prefs;

Future<void> setUpScreenFixtures({int itemCount = 0}) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  prefs = await SharedPreferences.getInstance();
  auth = _AuthRepository();
  student = _StudentRepository();
  when(() => auth.getSavedUser()).thenAnswer((_) async => _user);
  when(() => auth.getSavedProfile()).thenAnswer((_) async => null);
  when(() => auth.getSavedRole()).thenAnswer((_) async => null);
  when(() => auth.getMe()).thenAnswer((_) async => _user);
  when(() => auth.getProfiles()).thenAnswer((_) async => []);
  when(() => auth.getSystemRoles()).thenAnswer((_) async => [_role]);
  when(() => auth.getChildren()).thenAnswer((_) async => []);
  when(() => auth.getDevices()).thenAnswer((_) async => []);
  when(() => auth.getLinkedAccounts()).thenAnswer((_) async => []);
  when(
    () => student.getContinueLearning(),
  ).thenAnswer((_) async => const Result.success(null));
  when(
    () => student.getTodaySchedule(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getScheduleByDate(any()),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getEventDates(any()),
  ).thenAnswer((_) async => const Result.success(<DateTime>{}));
  when(
    () => student.getPendingAssignments(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getMyAssignments(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getActiveEnrollments(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getAllCourses(page: any(named: 'page')),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getStats(),
  ).thenAnswer((_) async => const Result.success(StudentStatsModel()));
  when(
    () => student.getBadges(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getCertificates(),
  ).thenAnswer((_) async => const Result.success([]));
  when(
    () => student.getContributions(any()),
  ).thenAnswer((_) async => const Result.success([]));
  when(() => student.getNotifications(page: any(named: 'page'))).thenAnswer(
    (_) async => const Result.success((
      items: <NotificationModel>[],
      hasMore: false,
      unreadCount: 0,
    )),
  );
  when(
    () => student.notificationMutations,
  ).thenAnswer((_) => const Stream<void>.empty());
  when(
    () => student.getUnreadNotificationCount(),
  ).thenAnswer((_) async => const Result.success(0));
  when(() => student.getIncomingLinkRequests()).thenAnswer(
    (_) async => const Result.success([
      ParentLinkRequestModel(
        id: 'link-request',
        relationship: 'guardian',
        message: 'Bố muốn theo dõi tiến độ học tập của con',
        studentEmail: 'student@example.com',
        parent: LinkUserModel(
          id: 'parent',
          username: 'parent',
          fullName: 'Nguyễn Văn Bố',
          email: 'parent@example.com',
        ),
      ),
    ]),
  );
  when(() => student.getLinkedParents()).thenAnswer(
    (_) async => const Result.success([
      LinkedParentModel(
        id: 'linked-parent',
        username: 'mother',
        fullName: 'Trần Thị Mẹ',
        email: 'mother@example.com',
      ),
    ]),
  );
  when(
    () => student.getCourseDetail(any()),
  ).thenAnswer((_) async => const Result.success(_enrollment));
  when(() => student.setLastAccessedCourse(any())).thenAnswer((_) async {});
  when(
    () => student.getLessonDetail(any()),
  ).thenAnswer((_) async => const Result.success(_lesson));
  when(
    () => student.getQuizzesByLesson(any()),
  ).thenAnswer((_) async => const Result.success([]));
  when(() => student.startQuiz(any())).thenAnswer(
    (_) async => const Result.success((
      attemptId: 'attempt',
      timeLimitMinutes: 5,
      questions: [
        QuizQuestionModel(
          id: 'question',
          question: 'What is 1 + 1?',
          answers: [
            QuizAnswerModel(id: 'a', answerText: '2', isCorrect: true),
            QuizAnswerModel(id: 'b', answerText: '3'),
          ],
        ),
      ],
    )),
  );
  final di = GetIt.instance..registerSingleton<StudentRepository>(student);
  di.registerSingleton<ReportsRepository>(FakeReportsRepository());
  di.registerSingleton<PortfolioRepository>(FakePortfolioRepository());
  // Học phí phụ huynh: repo thật không API → không con, không dữ liệu mẫu
  di.registerLazySingleton<ParentPaymentRepository>(
    () => ParentPaymentRepositoryImpl(enablePreviewFallback: false),
  );
  // Hồ sơ giảng viên lỗi 404 → màn giảng viên hiện trạng thái không tìm thấy
  final teacherProfile = _TeacherProfileRepository();
  when(() => teacherProfile.getPublicProfile(any())).thenAnswer(
    (_) async => const Result.failure(ServerFailure(statusCode: 404)),
  );
  when(
    () => teacherProfile.getReviews(
      any(),
      page: any(named: 'page'),
      pageSize: any(named: 'pageSize'),
    ),
  ).thenAnswer(
    (_) async => const Result.failure(ServerFailure(statusCode: 404)),
  );
  // Tìm bài học/quiz: không có kết quả mẫu
  final contentSearch = _ContentSearchRepository();
  when(
    () => contentSearch.searchLessons(any(), page: any(named: 'page')),
  ).thenAnswer(
    (_) async => const Result.success(
      SearchHitPage<LessonSearchHit>(
        items: [],
        total: 0,
        page: 1,
        pageSize: 20,
      ),
    ),
  );
  when(
    () => contentSearch.searchQuizzes(any(), page: any(named: 'page')),
  ).thenAnswer(
    (_) async => const Result.success(
      SearchHitPage<QuizSearchHit>(items: [], total: 0, page: 1, pageSize: 20),
    ),
  );
  di
    ..registerSingleton<TeacherProfileRepository>(teacherProfile)
    ..registerSingleton<ContentSearchRepository>(contentSearch)
    ..registerFactory<InstructorProfileCubit>(
      () => InstructorProfileCubit(teacherProfile),
    )
    ..registerFactory<InstructorReviewsCubit>(
      () => InstructorReviewsCubit(teacherProfile),
    );
  records = _StudentRecordsRepository();
  when(
    () => records.getMyGrades(classId: any(named: 'classId')),
  ).thenAnswer((_) async => const Result.success([]));
  when(() => records.getMyAttendances(page: any(named: 'page'))).thenAnswer(
    (_) async => Result.success(
      StudentAttendancePage(items: const [], page: 1, pageSize: 20, total: 0),
    ),
  );
  di.registerSingleton<StudentRecordsRepository>(records);
  _setUpPhaseCRepositories(di);
  _setUpSocialRepositories(di);
  final parentLearning = _ParentLearningRepository();
  final familyInsights = _FamilyInsightsRepository();
  final parentHome = _ParentHomeRepository();
  final parentSchedule = _ParentScheduleRepository();
  when(
    () => parentLearning.getClassDetail(any(), childId: any(named: 'childId')),
  ).thenAnswer((_) async => null);
  when(
    () => parentLearning.getLearningInsights(any()),
  ).thenAnswer((_) async => null);
  when(
    () => parentLearning.getChildInsights(any(), period: any(named: 'period')),
  ).thenAnswer(
    (_) async => const ParentChildInsightsModel(
      childId: 'child',
      period: 'week',
      submittedCount: 3,
      notes: ['Có 1 bài quá hạn.'],
    ),
  );
  when(parentLearning.getChildren).thenAnswer((_) async => []);
  when(parentLearning.getAllLearningHubData).thenAnswer((_) async => {});
  when(
    () => parentLearning.getRecommendedCourses(any()),
  ).thenAnswer((_) async => []);
  when(
    () => parentLearning.getRecommendedCourseDetail(
      any(),
      childId: any(named: 'childId'),
    ),
  ).thenAnswer((_) async => null);
  when(
    familyInsights.getInsights,
  ).thenAnswer((_) async => const ApiResult.success([]));
  when(parentHome.getChildren).thenAnswer((_) async => []);
  when(parentHome.getAlerts).thenAnswer((_) async => []);
  when(parentHome.getSchedules).thenAnswer((_) async => []);
  when(parentHome.getAnalyticsList).thenAnswer((_) async => []);
  when(parentSchedule.getChildren).thenAnswer((_) async => []);
  when(
    () => parentSchedule.getSessionsForDate(date: any(named: 'date')),
  ).thenAnswer((_) async => []);
  when(
    () => parentSchedule.getEventsMapByMonth(month: any(named: 'month')),
  ).thenAnswer((_) async => {});
  when(
    () => parentSchedule.getSessionCountForWeek(
      anchorDate: any(named: 'anchorDate'),
    ),
  ).thenAnswer((_) async => 0);
  when(parentSchedule.getScheduleSessions).thenAnswer((_) async => []);
  when(
    () => parentSchedule.getEventDates(anchorDate: any(named: 'anchorDate')),
  ).thenAnswer((_) async => []);
  di
    ..registerSingleton<ParentLearningRepository>(parentLearning)
    ..registerSingleton<FamilyInsightsRepository>(familyInsights)
    ..registerSingleton<ParentHomeRepository>(parentHome)
    ..registerSingleton<ParentScheduleRepository>(parentSchedule);
  registerParentRecordsCubits(di);
  when(
    () => student.getCourseById(any()),
  ).thenAnswer((_) async => const Result.success(_course));
  final wishlist = _FakeWishlistRepository();
  di
    ..registerSingleton<WishlistRepository>(wishlist)
    ..registerFactory<CourseWishlistCubit>(() => CourseWishlistCubit(wishlist))
    ..registerFactory<HomeBloc>(() => HomeBloc(student))
    ..registerFactory<LearningBloc>(() => LearningBloc(student))
    ..registerFactory<ScheduleBloc>(() => ScheduleBloc(student))
    ..registerFactory<AchievementBloc>(() => AchievementBloc(student, auth))
    ..registerFactory<BookmarkBloc>(() => BookmarkBloc(wishlist))
    ..registerFactory<SearchBloc>(() => SearchBloc(student))
    ..registerFactory<NotificationBloc>(() => NotificationBloc(student))
    ..registerFactory<QuizBloc>(() => QuizBloc(student))
    ..registerFactory<LessonBloc>(() => LessonBloc(student))
    ..registerFactory<ParentHomeBloc>(() => ParentHomeBloc(parentHome))
    ..registerFactory<ParentLearningBloc>(
      () => ParentLearningBloc(parentLearning),
    )
    ..registerFactory<ParentScheduleBloc>(
      () => ParentScheduleBloc(parentSchedule),
    )
    ..registerFactory<CourseDetailBloc>(
      () => CourseDetailBloc(student, _CourseRepository(), wishlist),
    );
  if (itemCount > 0) await _populateData(itemCount);
}

Future<void> pumpScreenFixture(
  WidgetTester tester,
  Widget screen, {
  Size? size = const Size(390, 844),
  bool disableAnimations = true,
  bool deferScreen = false,
  int pumpCount = 15,
  Duration pumpDuration = const Duration(milliseconds: 100),
}) async {
  if (size != null) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  final key = GlobalKey<NavigatorState>();
  final navigation = NavigationService(navigatorKey: key);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: auth),
        RepositoryProvider<MessagesRepository>.value(value: _messagesRepo),
        RepositoryProvider<MessagesRealtime>.value(value: _messagesRealtime),
        RepositoryProvider<ChatDraftStore>(create: (_) => ChatDraftStore()),
        RepositoryProvider<AuthStorage>.value(
          value: SharedPreferencesAuthStorage(prefs),
        ),
        RepositoryProvider<NavigationService>.value(value: navigation),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(auth)
              ..emit(
                // MainScreen cần profile, không còn default StudentShell
                const AuthAuthenticated(
                  user: _user,
                  activeProfile: ProfileModel(id: 'p', roleName: 'student'),
                ),
              ),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(
              ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
            ),
          ),
          BlocProvider(
            create: (_) => LocaleCubit(SharedPreferencesLocaleStorage(prefs)),
          ),
          BlocProvider(
            create: (_) => AccountCubit(authRepository: auth)..loadAccount(),
          ),
          BlocProvider(create: (_) => HomeBloc(student)),
          BlocProvider(create: (_) => StudentAssignmentsCubit(student)..load()),
          BlocProvider(create: (_) => StudentGradesCubit(records)..load()),
          BlocProvider(create: (_) => LeaderboardCubit(_leaderboardRepo)),
          BlocProvider(
            create: (_) => SessionEvaluationsCubit(_evalRepo)..load(),
          ),
          BlocProvider(
            create: (_) =>
                SessionEvaluationDetailCubit(_evalRepo, 'eval-1')..load(),
          ),
          BlocProvider(
            create: (_) => WalletCubit(_walletRepo, WalletMode.coins),
          ),
          ...studentCommerceProviders(_commerceRepo),
          BlocProvider(create: (_) => PublicProfileCubit(_publicProfileRepo)),
          BlocProvider(
            create: (_) => CertificateVerifyCubit(_publicProfileRepo),
          ),
          BlocProvider(create: (_) => DiscussionListCubit(_discussionsRepo)),
          BlocProvider(
            create: (_) => DiscussionDetailCubit(_discussionsRepo, 'slug'),
          ),
          BlocProvider(create: (_) => AiAssistantCubit(_aiRepo)..checkHealth()),
          BlocProvider(
            create: (_) => ConversationListCubit(
              _messagesRepo,
              _messagesRealtime,
              viewerId: 'user',
            )..load(),
          ),
          BlocProvider(create: (_) => MessageSearchCubit(_messagesRepo)),
          BlocProvider(
            create: (_) => ConversationChatCubit(
              _messagesRepo,
              _messagesRealtime,
              conversationId: 'conversation',
              viewerId: 'user',
            )..load(),
          ),
          BlocProvider(create: (_) => ContestListCubit(_contestRepo)),
          BlocProvider(create: (_) => ContestDetailCubit(_contestRepo)),
          BlocProvider(create: (_) => ContestPlayCubit(_contestRepo)),
          BlocProvider(create: (_) => ContestResultCubit(_contestRepo)),
          BlocProvider(create: (_) => ContestLeaderboardCubit(_contestRepo)),
          BlocProvider(create: (_) => ContestCertificateCubit(_contestRepo)),
          BlocProvider(create: (_) => StudentAttendanceCubit(records)..load()),
          BlocProvider(create: (_) => DeleteAccountCubit(authRepository: auth)),
          BlocProvider(
            create: (_) =>
                StudentSessionCubit(_FakeSessionCheckIn(), 'ses-1')..load(),
          ),
          BlocProvider(
            create: (_) =>
                PrivacySettingsCubit(_FakeAccountRepository())..load(),
          ),
          BlocProvider(
            create: (_) {
              final bloc = LearningBloc(student);
              // These list routes inherit already-loaded data in the real app.
              if (screen is AllCoursesScreen ||
                  screen is ExploreCoursesScreen) {
                bloc.add(const LearningStarted());
              }
              return bloc;
            },
          ),
          BlocProvider(create: (_) => ScheduleBloc(student)),
          BlocProvider(create: (_) => AchievementBloc(student, auth)),
          BlocProvider(
            create: (_) =>
                GetIt.instance<CourseDetailBloc>()
                  ..add(const CourseDetailStarted('enrollment')),
          ),
          BlocProvider(
            create: (_) =>
                LessonBloc(student)..add(const LessonStarted('lesson')),
          ),
          BlocProvider(
            create: (_) =>
                ParentHomeBloc(GetIt.instance<ParentHomeRepository>()),
          ),
          BlocProvider(
            create: (_) =>
                ParentLearningBloc(GetIt.instance<ParentLearningRepository>()),
          ),
          BlocProvider(
            create: (_) =>
                ParentScheduleBloc(GetIt.instance<ParentScheduleRepository>()),
          ),
          ...createParentRecordsBlocProviders(),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            theme: MaterialTheme(createTextTheme(context: context)).light(),
            navigatorKey: key,
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: disableAnimations),
              child: child!,
            ),
            onGenerateRoute: (settings) =>
                settings.name == '/' || settings.name == '/fixture'
                ? MaterialPageRoute<void>(
                    settings: RouteSettings(
                      arguments: screen is ForgotPasswordOtpScreen
                          ? 'student@example.com'
                          : screen is ResetPasswordScreen
                          ? {'email': 'student@example.com', 'otp': '123456'}
                          : null,
                    ),
                    builder: (_) => deferScreen && settings.name == '/'
                        ? const Scaffold(body: SizedBox.shrink())
                        : screen is StudentLiveRoomScreen
                        // Live room cần scope thật (4 cubit + connector fake)
                        ? StudentLiveRoomScope(
                            sessionId: 's1',
                            connectorFactory: FakeStudentLiveConnector.new,
                            repository: FakeStudentLiveRepository(),
                            collab: FakeStudentLiveCollabRepository(),
                            child: screen,
                          )
                        : screen is LiveRecordingPlayerScreen
                        // Player bản ghi đọc URL từ cubit của danh sách bản ghi
                        ? BlocProvider(
                            create: (_) => StudentLiveRecordingsCubit(
                              FakeStudentLiveRepository(),
                            ),
                            child: screen,
                          )
                        : screen,
                  )
                : navigation.onGenerateRoute(settings),
          ),
        ),
      ),
    ),
  );
  // Bounded pumps also work with OTP/quiz timers and looping illustrations.
  for (var i = 0; i < pumpCount; i++) {
    await tester.pump(pumpDuration);
  }
}

Future<void> disposeScreenFixture(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  expect(tester.takeException(), isNull);
}

// Only these screens consume the variable repository/argument lists below.
// Fixed forms and demo-only screens are measured once rather than pretending
// that changing repository data changes their contents.
const variableDataScreens = <String>{
  'MainScreen',
  'ParentShell',
  'ParentHomeScreen',
  'ParentLearningScreen',
  'ParentScheduleScreen',
  'ParentProfileScreen',
  'ManageChildrenScreen',
  'ParentClassDetailScreen',
  'ParentCourseDetailScreen',
  'ParentInsightsScreen',
  'ParentRecommendedCoursesScreen',
  'SecurityScreen',
  'StudentShell',
  'HomeScreen',
  'LearningScreen',
  'ScheduleScreen',
  'AchievementScreen',
  'ProfileScreen',
  'BookmarkScreen',
  'SearchScreen',
  'NotificationScreen',
  'AllCoursesScreen',
  'ExploreCoursesScreen',
  'CourseDetailScreen',
  'LessonDetailScreen',
  'AllAchievementsScreen',
  'AllCertificatesScreen',
};

List<BadgeModel> _badges(int count) => List.generate(
  count,
  (i) => BadgeModel(
    id: 'badge-$i',
    name: 'Huy hiệu học tập $i',
    description: 'Hoàn thành bài học',
    isEarned: i.isEven,
    category: 'learning',
  ),
);

List<CertificateModel> _certificates(int count) => List.generate(
  count,
  (i) =>
      _certificate.copyWith(id: 'certificate-$i', courseTitle: 'Khóa học $i'),
);

Future<void> _populateData(int count) async {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day);
  final children = List.generate(
    count > 5 ? 5 : count,
    (i) => UserModel(
      id: 'child-$i',
      email: 'child$i@example.com',
      fullName: 'Học sinh $i',
    ),
  );
  final scopes = children.map(FamilyScopeChild.fromUserModel).toList();
  final lessons = List.generate(
    count,
    (i) => LessonModel(
      id: 'lesson-$i',
      title: 'Bài học $i: Đại số và ứng dụng',
      durationMinutes: 20,
    ),
  );
  final courses = List.generate(
    count,
    (i) => _course.copyWith(
      id: 'course-$i',
      title: 'Khóa học $i: Toán nâng cao',
      categoryName: 'Toán',
      totalLessons: count,
      averageRating: 4.8,
      totalStudents: 120,
      sections: [
        SectionModel(
          id: 'section-$i',
          title: 'Chương trình học',
          totalLessons: count,
          lessons: lessons,
        ),
      ],
    ),
  );
  final enrollments = List.generate(
    count,
    (i) => _enrollment.copyWith(
      id: 'enrollment-$i',
      courseId: courses[i].id,
      course: courses[i],
      status: 'active',
      totalLessons: count,
      progressPercentage: 35,
    ),
  );
  final schedule = List.generate(
    count,
    (i) => ScheduleItemModel(
      id: 'schedule-$i',
      title: 'Buổi học $i',
      type: 'livestream',
      startTime: day.add(Duration(hours: 8, minutes: i * 5)),
      endTime: day.add(Duration(hours: 9, minutes: i * 5)),
      courseName: 'Toán nâng cao',
      instructorName: 'Cô Lan',
    ),
  );
  final assignments = List.generate(
    count,
    (i) => AssignmentModel(
      id: 'assignment-$i',
      title: 'Bài tập $i',
      courseName: 'Toán nâng cao',
      dueDate: day.add(const Duration(days: 1)),
      questionCount: 10,
    ),
  );
  when(() => auth.getChildren()).thenAnswer((_) async => children);
  when(() => auth.getProfiles()).thenAnswer(
    (_) async => List.generate(
      count > 3 ? 3 : count,
      (i) => ProfileModel(
        id: 'profile-$i',
        roleName: 'STUDENT',
        displayName: 'Hồ sơ $i',
      ),
    ),
  );
  when(() => auth.getDevices()).thenAnswer(
    (_) async => List.generate(
      count,
      (i) => DeviceModel(
        deviceId: 'device-$i',
        deviceName: 'Thiết bị $i',
        os: 'iOS',
      ),
    ),
  );
  when(
    () => student.getContinueLearning(),
  ).thenAnswer((_) async => Result.success(enrollments.first));
  when(
    () => student.getTodaySchedule(),
  ).thenAnswer((_) async => Result.success(schedule));
  when(
    () => student.getScheduleByDate(any()),
  ).thenAnswer((_) async => Result.success(schedule));
  when(
    () => student.getEventDates(any()),
  ).thenAnswer((_) async => Result.success({day}));
  when(
    () => student.getPendingAssignments(),
  ).thenAnswer((_) async => Result.success(assignments));
  when(() => student.getMyAssignments()).thenAnswer(
    (_) async => Result.success([
      for (final a in assignments)
        StudentAssignment(id: a.id, title: a.title, dueDate: a.dueDate),
    ]),
  );
  when(
    () => student.getActiveEnrollments(),
  ).thenAnswer((_) async => Result.success(enrollments));
  when(() => student.getAllCourses(page: any(named: 'page'))).thenAnswer(
    (call) async => Result.success(
      call.namedArguments[#page] == 1 ? courses : <CourseModel>[],
    ),
  );
  when(
    () => student.searchCourses(any()),
  ).thenAnswer((_) async => Result.success(courses));
  when(
    () => student.getCourseDetail(any()),
  ).thenAnswer((_) async => Result.success(enrollments.first));
  when(
    () => student.getCourseById(any()),
  ).thenAnswer((_) async => Result.success(courses.first));
  when(() => student.getLessonDetail(any())).thenAnswer(
    (_) async => Result.success(
      lessons.first.copyWith(
        description: 'Nội dung bài học',
        contents: List.generate(
          count,
          (i) => LessonContentModel(
            id: 'content-$i',
            type: 'text',
            title: 'Nội dung $i',
          ),
        ),
      ),
    ),
  );
  when(() => student.getStats()).thenAnswer(
    (_) async => const Result.success(
      StudentStatsModel(totalCourses: 10, completedCourses: 3),
    ),
  );
  when(
    () => student.getBadges(),
  ).thenAnswer((_) async => Result.success(_badges(count)));
  when(
    () => student.getCertificates(),
  ).thenAnswer((_) async => Result.success(_certificates(count)));
  when(() => student.getContributions(any())).thenAnswer(
    (_) async => Result.success(
      List.generate(
        count,
        (i) => ContributionModel(
          date: day.subtract(Duration(days: i)).toIso8601String(),
          count: i % 5,
        ),
      ),
    ),
  );
  when(() => student.getNotifications(page: any(named: 'page'))).thenAnswer(
    (_) async => Result.success((
      items: List.generate(
        count,
        (i) => NotificationModel(
          id: 'notification-$i',
          title: 'Thông báo $i',
          body: 'Lịch học và bài tập mới đã được cập nhật',
          type: NotificationType.courseUpdate,
          createdAt: now.subtract(Duration(hours: i)),
          isRead: i.isEven,
        ),
      ),
      hasMore: false,
      unreadCount: count ~/ 2,
    )),
  );
  // Khớp với số item isRead == false ở trên (i lẻ).
  when(
    () => student.getUnreadNotificationCount(),
  ).thenAnswer((_) async => Result.success(count ~/ 2));
  (GetIt.instance<WishlistRepository>() as _FakeWishlistRepository)
      .items = List.generate(
    count,
    (i) => WishlistItemModel(
      id: 'wishlist-$i',
      courseId: courses[i].id,
      createdAt: now,
      course: WishlistCourseModel(id: courses[i].id, title: courses[i].title),
    ),
  );

  final di = GetIt.instance;
  final home = di<ParentHomeRepository>();
  final learning = di<ParentLearningRepository>();
  final parentSchedule = di<ParentScheduleRepository>();
  final insights = di<FamilyInsightsRepository>();
  final alerts = List.generate(
    count,
    (i) => ParentAlertItem(
      type: ParentAlertType.dueToday,
      childId: children[i % children.length].id,
      childName: children[i % children.length].fullName!,
      subjectName: 'Toán',
      detail: 'Bài tập $i cần hoàn thành',
      metaText: 'Hạn nộp hôm nay',
      tagLabel: 'Hôm nay',
    ),
  );
  final sessions = List.generate(
    count,
    (i) => ParentScheduleSession(
      id: 'session-$i',
      childId: children[i % children.length].id,
      childName: children[i % children.length].fullName!,
      childInitial: 'H',
      childBadgeColor: Colors.blue,
      subjectName: 'Toán',
      lessonTopic: 'Đại số $i',
      startTime: day.add(Duration(hours: 8, minutes: i * 5)),
      endTime: day.add(Duration(hours: 9, minutes: i * 5)),
      instructorName: 'Cô Lan',
      status: ParentSessionStatus.upcoming,
    ),
  );
  final analytics = scopes
      .map(
        (c) => ParentAnalyticsData(
          childId: c.id,
          childName: c.name,
          className: '10A1',
          reportLabel: 'Báo cáo tuần',
          subjectName: 'Toán',
          progressPercent: 15,
          averageScore: 8.5,
          weeklyTrend: const [0.5, 0.6, 0.7, 0.85],
          insightText: 'Con có tiến bộ trong học tập',
        ),
      )
      .toList();
  when(home.getChildren).thenAnswer((_) async => scopes);
  when(
    () => home.getAlerts(childId: any(named: 'childId')),
  ).thenAnswer((_) async => alerts);
  when(() => home.getSchedules(childId: any(named: 'childId'))).thenAnswer(
    (_) async => sessions
        .map(
          (s) => ParentScheduleItem(
            id: s.id,
            childId: s.childId,
            startTime: '09:00',
            childName: s.childName,
            subjectName: s.subjectName,
            lessonTopic: s.lessonTopic,
            locationOrLink: 'Phòng 302',
            teacherOrRoom: s.instructorName,
            mode: ParentScheduleMode.offline,
            statusLabel: 'Sắp diễn ra',
          ),
        )
        .toList(),
  );
  when(
    () => home.getAnalyticsList(childId: any(named: 'childId')),
  ).thenAnswer((_) async => analytics);
  when(parentSchedule.getChildren).thenAnswer((_) async => scopes);
  when(
    () => parentSchedule.getSessionsForDate(
      childId: any(named: 'childId'),
      date: any(named: 'date'),
    ),
  ).thenAnswer((_) async => sessions);
  when(
    () => parentSchedule.getEventsMapByMonth(
      childId: any(named: 'childId'),
      month: any(named: 'month'),
    ),
  ).thenAnswer((_) async => {day: children.map((c) => c.id).toList()});
  when(
    () => parentSchedule.getSessionCountForWeek(
      childId: any(named: 'childId'),
      anchorDate: any(named: 'anchorDate'),
    ),
  ).thenAnswer((_) async => count);
  when(learning.getChildren).thenAnswer((_) async => scopes);
  final hubs = {
    for (final c in scopes)
      c.id: ParentLearningHubData(
        childId: c.id,
        childName: c.name,
        className: '10A1',
        activeClassCount: count,
        activeClassNames: List.generate(count, (i) => 'Lớp Toán $i'),
        newInsightsCount: count,
        pendingHomeworkCount: count,
        courseProgressPercent: 0.65,
      ),
  };
  when(learning.getAllLearningHubData).thenAnswer((_) async => hubs);
  when(() => learning.getLearningHubData(any())).thenAnswer(
    (call) async => hubs[call.positionalArguments.first] ?? hubs.values.first,
  );
  when(
    () => learning.getClassDetail(any(), childId: any(named: 'childId')),
  ).thenAnswer(
    (_) async => ParentClassDetailModel(
      classId: 'class',
      className: 'Toán nâng cao',
      childName: children.first.fullName!,
      childId: children.first.id,
      semester: 'Học kỳ I',
      teacherName: 'Cô Lan',
      teacherTitle: 'Giáo viên Toán',
      teacherInitials: 'CL',
      scheduleFixed: 'Thứ 2 · 09:00',
      roomOrPlatform: 'Phòng 302',
      completedSessions: 1,
      totalSessions: count,
      attendanceRatePercent: 95,
      averageGrade: 8.5,
      lessons: List.generate(
        count,
        (i) => ClassLessonItem(
          sessionNumber: i + 1,
          title: 'Buổi học $i',
          timeSubtitle: '09:00',
          status: ClassLessonStatus.upcoming,
          statusLabel: 'Sắp diễn ra',
        ),
      ),
    ),
  );
  when(() => learning.getLearningInsights(any())).thenAnswer(
    (_) async => ParentLearningInsightsModel(
      childId: children.first.id,
      childName: children.first.fullName!,
      className: '10A1',
      focusTrendPoints: List.generate(
        count > 12 ? 12 : count,
        (i) => FocusTrendDataPoint(
          week: i + 1,
          score: 70 + i.toDouble(),
          label: 'T${i + 1}',
        ),
      ),
      focusTrendNote: 'Tiến bộ theo tuần',
      observationContent: 'Tập trung tốt hơn',
      interpretationContent: 'Con đã chủ động học tập',
      actionContent: 'Tiếp tục luyện tập',
      strengthTitle: 'Tư duy logic',
      strengthContent: 'Áp dụng kiến thức vào bài tập',
    ),
  );
  when(() => learning.getRecommendedCourses(any())).thenAnswer(
    (_) async => List.generate(
      count,
      (i) => ParentRecommendedCourseItem(
        id: 'course-$i',
        title: 'Khóa Toán $i',
        reasonDescription: 'Phù hợp với tiến độ học tập của con',
        tagLabel: 'Gợi ý',
        tagTextColor: Colors.blue,
        tagBgColor: const Color(0xFFEFF6FF),
        matchPercent: 95,
        sessionInfo: '12 buổi',
        teacherName: 'Cô Lan',
        tuitionFee: 1600000,
        categoryFilter: 'toan',
      ),
    ),
  );
  when(
    () => learning.getRecommendedCourseDetail(
      any(),
      childId: any(named: 'childId'),
    ),
  ).thenAnswer(
    (_) async => ParentRecommendedCourseDetailModel(
      courseId: 'course',
      courseName: 'Toán nâng cao',
      subtitle: 'Đại số',
      childName: children.first.fullName!,
      whyRecommendedReason: 'Phù hợp với nhu cầu học tập',
      syllabusModules: List.generate(
        count,
        (i) => CourseSyllabusModule(
          order: i + 1,
          title: 'Chuyên đề $i',
          description: 'Lý thuyết và bài tập',
        ),
      ),
    ),
  );
  when(() => insights.getInsights(childId: any(named: 'childId'))).thenAnswer(
    (_) async => ApiResult.success(
      List.generate(
        count,
        (i) => FamilyInsightItem(
          id: 'insight-$i',
          childId: children[i % children.length].id,
          childName: children[i % children.length].fullName!,
          className: '10A1',
          subjectOrSkill: 'Toán',
          category: FamilyInsightCategory.values[i % 3],
          timeAgoText: 'Hôm nay',
          title: 'Tiến bộ học tập $i',
          description: 'Con đã hoàn thành tốt bài học',
          metrics: const [InsightMetric(label: 'Điểm', value: '8.5')],
        ),
      ),
    ),
  );
}
