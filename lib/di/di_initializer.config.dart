// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter/material.dart' as _i409;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:study/core/realtime/realtime_client.dart' as _i533;
import 'package:study/core/security/device_integrity_checker.dart' as _i541;
import 'package:study/data/bookmark_storage.dart' as _i830;
import 'package:study/data/last_accessed_course_storage.dart' as _i340;
import 'package:study/data/locale_storage.dart' as _i351;
import 'package:study/data/onboarding_storage.dart' as _i38;
import 'package:study/data/theme_storage.dart' as _i1013;
import 'package:study/di/di_app_module.dart' as _i183;
import 'package:study/di/di_bloc_module.dart' as _i125;
import 'package:study/di/di_data_module.dart' as _i207;
import 'package:study/di/di_network_module.dart' as _i541;
import 'package:study/di/di_repository_module.dart' as _i169;
import 'package:study/di/modules/ai_module.dart' as _i46;
import 'package:study/di/modules/content_search_module.dart' as _i705;
import 'package:study/di/modules/contests_module.dart' as _i330;
import 'package:study/di/modules/device_integrity_module.dart' as _i490;
import 'package:study/di/modules/discussions_module.dart' as _i1062;
import 'package:study/di/modules/friends_module.dart' as _i488;
import 'package:study/di/modules/groups_module.dart' as _i266;
import 'package:study/di/modules/leaderboard_module.dart' as _i27;
import 'package:study/di/modules/live_module.dart' as _i1002;
import 'package:study/di/modules/messages_module.dart' as _i128;
import 'package:study/di/modules/notes_reviews_module.dart' as _i808;
import 'package:study/di/modules/notification_settings_module.dart' as _i97;
import 'package:study/di/modules/parent_absence_module.dart' as _i656;
import 'package:study/di/modules/parent_analytics_module.dart' as _i523;
import 'package:study/di/modules/parent_family_module.dart' as _i1025;
import 'package:study/di/modules/parent_payment_module.dart' as _i318;
import 'package:study/di/modules/parent_timetable_module.dart' as _i519;
import 'package:study/di/modules/portfolio_module.dart' as _i763;
import 'package:study/di/modules/public_profile_module.dart' as _i201;
import 'package:study/di/modules/realtime_module.dart' as _i530;
import 'package:study/di/modules/reports_module.dart' as _i471;
import 'package:study/di/modules/student_absence_module.dart' as _i222;
import 'package:study/di/modules/student_commerce_module.dart' as _i167;
import 'package:study/di/modules/student_records_module.dart' as _i551;
import 'package:study/di/modules/teacher_account_module.dart' as _i191;
import 'package:study/di/modules/teacher_advanced_module.dart' as _i481;
import 'package:study/di/modules/teacher_class_tools_module.dart' as _i16;
import 'package:study/di/modules/teacher_core_module.dart' as _i426;
import 'package:study/di/modules/teacher_courses_module.dart' as _i351;
import 'package:study/di/modules/teacher_profile_module.dart' as _i802;
import 'package:study/di/modules/teacher_schedule_module.dart' as _i637;
import 'package:study/di/modules/teacher_shell_module.dart' as _i848;
import 'package:study/di/modules/wallet_module.dart' as _i904;
import 'package:study/features/account/repository/account_repository.dart'
    as _i146;
import 'package:study/features/account/repository/account_repository_impl.dart'
    as _i849;
import 'package:study/features/auth/data/auth_api_client.dart' as _i384;
import 'package:study/features/auth/data/auth_storage.dart' as _i450;
import 'package:study/features/auth/data/session_expired_notifier.dart'
    as _i785;
import 'package:study/features/auth/repository/auth_repository.dart' as _i584;
import 'package:study/features/course/data/course_api_client.dart' as _i511;
import 'package:study/features/course/data/note_api_client.dart' as _i618;
import 'package:study/features/course/repository/course_repository.dart'
    as _i1065;
import 'package:study/features/course/repository/course_repository_impl.dart'
    as _i38;
import 'package:study/features/course/repository/note_repository.dart' as _i288;
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart'
    as _i471;
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart'
    as _i195;
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart' as _i661;
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart'
    as _i510;
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart'
    as _i574;
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart'
    as _i321;
import 'package:study/features/parent/data/ai_report/child_ai_report_api.dart'
    as _i314;
import 'package:study/features/parent/data/analytics/child_focus_api.dart'
    as _i277;
import 'package:study/features/parent/data/attendance/parent_attendance_api_client.dart'
    as _i550;
import 'package:study/features/parent/data/parent_home_api_client.dart'
    as _i933;
import 'package:study/features/parent/data/parent_invitation_api_client.dart'
    as _i462;
import 'package:study/features/parent/data/parent_timetable_api_client.dart'
    as _i590;
import 'package:study/features/parent/repository/absence/child_absence_repository.dart'
    as _i623;
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart'
    as _i527;
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart'
    as _i116;
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart'
    as _i1020;
import 'package:study/features/parent/repository/family_insights_repository.dart'
    as _i235;
import 'package:study/features/parent/repository/parent_home_repository.dart'
    as _i90;
import 'package:study/features/parent/repository/parent_invitation_repository.dart'
    as _i497;
import 'package:study/features/parent/repository/parent_learning_repository.dart'
    as _i385;
import 'package:study/features/parent/repository/parent_payment_repository.dart'
    as _i481;
import 'package:study/features/parent/repository/parent_schedule_repository.dart'
    as _i87;
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart'
    as _i128;
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart'
    as _i1018;
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart'
    as _i885;
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart'
    as _i600;
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart'
    as _i354;
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart'
    as _i841;
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart'
    as _i714;
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart'
    as _i1007;
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart'
    as _i549;
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart'
    as _i576;
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart'
    as _i830;
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart'
    as _i105;
import 'package:study/features/student/bloc/home/home_bloc.dart' as _i144;
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart'
    as _i751;
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart'
    as _i1062;
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart'
    as _i1013;
import 'package:study/features/student/bloc/learning/learning_bloc.dart'
    as _i264;
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart' as _i729;
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart'
    as _i664;
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart'
    as _i691;
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart'
    as _i938;
import 'package:study/features/student/bloc/notification/notification_bloc.dart'
    as _i185;
import 'package:study/features/student/bloc/notification_settings/notification_settings_cubit.dart'
    as _i35;
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart'
    as _i386;
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart' as _i938;
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart'
    as _i961;
import 'package:study/features/student/bloc/search/search_bloc.dart' as _i336;
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart' as _i735;
import 'package:study/features/student/data/absence/student_absence_api_client.dart'
    as _i820;
import 'package:study/features/student/data/ai/ai_repository.dart' as _i1034;
import 'package:study/features/student/data/commerce/commerce_api_client.dart'
    as _i490;
import 'package:study/features/student/data/commerce/commerce_repository.dart'
    as _i936;
import 'package:study/features/student/data/contests/contest_api_client.dart'
    as _i361;
import 'package:study/features/student/data/contests/contest_draft_storage.dart'
    as _i104;
import 'package:study/features/student/data/contests/contest_repository.dart'
    as _i519;
import 'package:study/features/student/data/discussions/discussions_api_client.dart'
    as _i427;
import 'package:study/features/student/data/discussions/discussions_repository.dart'
    as _i488;
import 'package:study/features/student/data/friends/friends_api_client.dart'
    as _i550;
import 'package:study/features/student/data/friends/friends_realtime.dart'
    as _i590;
import 'package:study/features/student/data/friends/friends_repository.dart'
    as _i450;
import 'package:study/features/student/data/groups/groups_api_client.dart'
    as _i162;
import 'package:study/features/student/data/groups/groups_repository.dart'
    as _i229;
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart'
    as _i451;
import 'package:study/features/student/data/live/student_live_collab_repository.dart'
    as _i29;
import 'package:study/features/student/data/live/student_live_connector.dart'
    as _i92;
import 'package:study/features/student/data/live/student_live_repository.dart'
    as _i1035;
import 'package:study/features/student/data/messages/messages_api_client.dart'
    as _i123;
import 'package:study/features/student/data/messages/messages_realtime.dart'
    as _i547;
import 'package:study/features/student/data/messages/messages_repository.dart'
    as _i693;
import 'package:study/features/student/data/notification_settings/notification_settings_api_client.dart'
    as _i55;
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart'
    as _i1053;
import 'package:study/features/student/data/portfolio/portfolio_repository.dart'
    as _i233;
import 'package:study/features/student/data/public_profile/public_profile_repository.dart'
    as _i436;
import 'package:study/features/student/data/quiz_result_storage.dart' as _i673;
import 'package:study/features/student/data/reports/reports_repository.dart'
    as _i39;
import 'package:study/features/student/data/search/content_search_api_client.dart'
    as _i166;
import 'package:study/features/student/data/search/content_search_repository.dart'
    as _i27;
import 'package:study/features/student/data/student_api_client.dart' as _i583;
import 'package:study/features/student/data/student_records_api_client.dart'
    as _i175;
import 'package:study/features/student/data/teacher_profile_api_client.dart'
    as _i1004;
import 'package:study/features/student/data/wallet/wallet_repository.dart'
    as _i125;
import 'package:study/features/student/data/wishlist_api_client.dart' as _i625;
import 'package:study/features/student/repository/absence/student_absence_repository.dart'
    as _i252;
import 'package:study/features/student/repository/session_checkin_repository.dart'
    as _i91;
import 'package:study/features/student/repository/student_records_repository.dart'
    as _i970;
import 'package:study/features/student/repository/student_repository.dart'
    as _i962;
import 'package:study/features/student/repository/teacher_profile_repository.dart'
    as _i466;
import 'package:study/features/student/repository/wishlist_repository.dart'
    as _i691;
import 'package:study/features/teacher/data/teacher_api.dart' as _i461;
import 'package:study/features/teacher/repository/teacher_account_repository.dart'
    as _i387;
import 'package:study/features/teacher/repository/teacher_ai_action_repository.dart'
    as _i602;
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart'
    as _i166;
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart'
    as _i424;
import 'package:study/features/teacher/repository/teacher_class_repository.dart'
    as _i936;
import 'package:study/features/teacher/repository/teacher_contest_repository.dart'
    as _i351;
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart'
    as _i912;
import 'package:study/features/teacher/repository/teacher_course_repository.dart'
    as _i767;
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart'
    as _i499;
import 'package:study/features/teacher/repository/teacher_home_repository.dart'
    as _i650;
import 'package:study/features/teacher/repository/teacher_insights_repository.dart'
    as _i852;
import 'package:study/features/teacher/repository/teacher_live_repository.dart'
    as _i302;
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart'
    as _i769;
import 'package:study/features/teacher/repository/teacher_requests_repository.dart'
    as _i246;
import 'package:study/features/teacher/repository/teacher_room_repository.dart'
    as _i58;
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart'
    as _i218;
import 'package:study/features/teacher/repository/teacher_stats_repository.dart'
    as _i399;
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart'
    as _i227;
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart'
    as _i481;
import 'package:study/repository/onboarding_repository.dart' as _i812;
import 'package:study/repository/theme_repository.dart' as _i354;
import 'package:study/widgets/chat/chat_draft_store.dart' as _i1053;
import 'package:talker/talker.dart' as _i993;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final studentLiveModule = _$StudentLiveModule();
    final dIAppModule = _$DIAppModule();
    final dIDataModule = _$DIDataModule();
    final networkModule = _$NetworkModule();
    final repositoryModule = _$RepositoryModule();
    final deviceIntegrityModule = _$DeviceIntegrityModule();
    final messagesModule = _$MessagesModule();
    final realtimeModule = _$RealtimeModule();
    final friendsModule = _$FriendsModule();
    final aiModule = _$AiModule();
    final leaderboardModule = _$LeaderboardModule();
    final notesReviewsModule = _$NotesReviewsModule();
    final notificationSettingsModule = _$NotificationSettingsModule();
    final parentAbsenceModule = _$ParentAbsenceModule();
    final parentAnalyticsModule = _$ParentAnalyticsModule();
    final portfolioModule = _$PortfolioModule();
    final publicProfileModule = _$PublicProfileModule();
    final reportsModule = _$ReportsModule();
    final studentAbsenceModule = _$StudentAbsenceModule();
    final studentCommerceModule = _$StudentCommerceModule();
    final teacherCoreModule = _$TeacherCoreModule();
    final walletModule = _$WalletModule();
    final contentSearchModule = _$ContentSearchModule();
    final contestsModule = _$ContestsModule();
    final discussionsModule = _$DiscussionsModule();
    final groupsModule = _$GroupsModule();
    final parentFamilyModule = _$ParentFamilyModule();
    final parentTimetableModule = _$ParentTimetableModule();
    final studentRecordsModule = _$StudentRecordsModule();
    final teacherProfileModule = _$TeacherProfileModule();
    final blocModule = _$BlocModule();
    final teacherAccountModule = _$TeacherAccountModule();
    final teacherAdvancedModule = _$TeacherAdvancedModule();
    final teacherClassToolsModule = _$TeacherClassToolsModule();
    final teacherCoursesModule = _$TeacherCoursesModule();
    final teacherScheduleModule = _$TeacherScheduleModule();
    final teacherShellModule = _$TeacherShellModule();
    final parentPaymentModule = _$ParentPaymentModule();
    gh.factory<_i92.StudentLiveConnector>(
      () => studentLiveModule.provideStudentLiveConnector(),
    );
    gh.lazySingleton<_i409.GlobalKey<_i409.NavigatorState>>(
      () => dIAppModule.navigatorKey,
    );
    gh.lazySingleton<_i993.Talker>(() => dIAppModule.provideLogger());
    gh.lazySingleton<_i1013.ThemeStorage>(() => dIDataModule.themeStorage);
    gh.lazySingleton<_i351.LocaleStorage>(() => dIDataModule.localeStorage);
    gh.lazySingleton<_i38.OnboardingStorage>(
      () => dIDataModule.onboardingStorage,
    );
    gh.lazySingleton<_i450.AuthStorage>(() => dIDataModule.authStorage);
    gh.lazySingleton<_i340.LastAccessedCourseStorage>(
      () => dIDataModule.lastAccessedCourseStorage,
    );
    gh.lazySingleton<_i785.SessionExpiredNotifier>(
      () => dIDataModule.sessionExpiredNotifier,
    );
    gh.lazySingleton<_i361.Dio>(() => networkModule.provideDio());
    gh.lazySingleton<_i830.BookmarkStorage>(
      () => repositoryModule.provideBookmarkStorage(),
    );
    gh.lazySingleton<_i235.FamilyInsightsRepository>(
      () => repositoryModule.provideFamilyInsightsRepository(),
    );
    gh.lazySingleton<_i541.DeviceIntegrityChecker>(
      () => deviceIntegrityModule.provideDeviceIntegrityChecker(),
    );
    gh.lazySingleton<_i1053.ChatDraftStore>(
      () => messagesModule.provideChatDraftStore(),
    );
    gh.lazySingleton<_i673.QuizResultStorage>(() => _i673.QuizResultStorage());
    gh.lazySingleton<_i533.RealtimeClient>(
      () => realtimeModule.provideRealtimeClient(
        gh<_i361.Dio>(),
        gh<_i450.AuthStorage>(),
      ),
    );
    gh.factory<_i354.ThemeRepository>(
      () => repositoryModule.provideThemeRepository(gh<_i1013.ThemeStorage>()),
    );
    gh.lazySingleton<_i146.AccountRepository>(
      () => _i849.AccountRepositoryImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i91.SessionCheckInRepository>(
      () => _i91.SessionCheckInRepositoryImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i590.FriendsRealtime>(
      () => friendsModule.provideFriendsRealtime(gh<_i533.RealtimeClient>()),
    );
    gh.lazySingleton<_i547.MessagesRealtime>(
      () => messagesModule.provideMessagesRealtime(gh<_i533.RealtimeClient>()),
    );
    gh.lazySingleton<_i384.AuthApiClient>(
      () => networkModule.provideAuthApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i511.CourseApiClient>(
      () => networkModule.provideCourseApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1034.AiRepository>(
      () => aiModule.provideAiRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i451.LeaderboardRepository>(
      () => leaderboardModule.provideLeaderboardRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1035.StudentLiveRepository>(
      () => studentLiveModule.provideStudentLiveRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i29.StudentLiveCollabRepository>(
      () =>
          studentLiveModule.provideStudentLiveCollabRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i618.NoteApiClient>(
      () => notesReviewsModule.provideNoteApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i55.NotificationSettingsApiClient>(
      () => notificationSettingsModule.provideNotificationSettingsApiClient(
        gh<_i361.Dio>(),
      ),
    );
    gh.lazySingleton<_i550.ParentAttendanceApiClient>(
      () =>
          parentAbsenceModule.provideParentAttendanceApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i321.ParentAbsenceApiClient>(
      () => parentAbsenceModule.provideParentAbsenceApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i277.ChildFocusApi>(
      () => parentAnalyticsModule.childFocusApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i314.ChildAiReportApi>(
      () => parentAnalyticsModule.childAiReportApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i233.PortfolioRepository>(
      () => portfolioModule.providePortfolioRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i436.PublicProfileRepository>(
      () => publicProfileModule.providePublicProfileRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i39.ReportsRepository>(
      () => reportsModule.provideReportsRepository(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i820.StudentAbsenceApiClient>(
      () =>
          studentAbsenceModule.provideStudentAbsenceApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i490.CommerceApiClient>(
      () => studentCommerceModule.commerceApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i461.TeacherApi>(
      () => teacherCoreModule.provideTeacherApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i125.WalletApi>(
      () => walletModule.walletApi(gh<_i361.Dio>()),
    );
    gh.factory<_i583.StudentApiClient>(
      () => repositoryModule.provideStudentApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i625.WishlistApiClient>(
      () => repositoryModule.provideWishlistApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i933.ParentHomeApiClient>(
      () => repositoryModule.provideParentHomeApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i166.ContentSearchApiClient>(
      () => contentSearchModule.provideContentSearchApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i361.ContestApiClient>(
      () => contestsModule.provideContestApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i427.DiscussionsApiClient>(
      () => discussionsModule.provideDiscussionsApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i550.FriendsApiClient>(
      () => friendsModule.provideFriendsApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i162.GroupsApiClient>(
      () => groupsModule.provideGroupsApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i123.MessagesApiClient>(
      () => messagesModule.provideMessagesApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i462.ParentInvitationApiClient>(
      () =>
          parentFamilyModule.provideParentInvitationApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i590.ParentTimetableApiClient>(
      () => parentTimetableModule.provideParentTimetableApiClient(
        gh<_i361.Dio>(),
      ),
    );
    gh.factory<_i175.StudentRecordsApiClient>(
      () =>
          studentRecordsModule.provideStudentRecordsApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i1004.TeacherProfileApiClient>(
      () =>
          teacherProfileModule.provideTeacherProfileApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i488.DiscussionsRepository>(
      () => discussionsModule.provideDiscussionsRepository(
        gh<_i427.DiscussionsApiClient>(),
      ),
    );
    gh.lazySingleton<_i1065.CourseRepository>(
      () => _i38.CourseRepositoryImpl(gh<_i511.CourseApiClient>()),
    );
    gh.lazySingleton<_i936.CommerceRepository>(
      () => studentCommerceModule.commerceRepository(
        gh<_i490.CommerceApiClient>(),
      ),
    );
    gh.lazySingleton<_i229.GroupsRepository>(
      () => groupsModule.provideGroupsRepository(gh<_i162.GroupsApiClient>()),
    );
    gh.lazySingleton<_i1053.NotificationSettingsRepository>(
      () => notificationSettingsModule.provideNotificationSettingsRepository(
        gh<_i55.NotificationSettingsApiClient>(),
      ),
    );
    gh.lazySingleton<_i693.MessagesRepository>(
      () => messagesModule.provideMessagesRepository(
        gh<_i123.MessagesApiClient>(),
      ),
    );
    gh.lazySingleton<_i90.ParentHomeRepository>(
      () => repositoryModule.provideParentHomeRepository(
        gh<_i933.ParentHomeApiClient>(),
      ),
    );
    gh.lazySingleton<_i87.ParentScheduleRepository>(
      () => repositoryModule.provideParentScheduleRepository(
        gh<_i933.ParentHomeApiClient>(),
      ),
    );
    gh.lazySingleton<_i385.ParentLearningRepository>(
      () => repositoryModule.provideParentLearningRepository(
        gh<_i933.ParentHomeApiClient>(),
      ),
    );
    gh.lazySingleton<_i116.ChildFocusRepository>(
      () =>
          parentAnalyticsModule.childFocusRepository(gh<_i277.ChildFocusApi>()),
    );
    gh.lazySingleton<_i623.ChildAbsenceRepository>(
      () => parentAbsenceModule.provideChildAbsenceRepository(
        gh<_i321.ParentAbsenceApiClient>(),
      ),
    );
    gh.factory<_i510.ParentLearningBloc>(
      () => blocModule.parentLearningBloc(gh<_i385.ParentLearningRepository>()),
    );
    gh.factory<_i691.StudentLiveSessionsCubit>(
      () => studentLiveModule.provideStudentLiveSessionsCubit(
        gh<_i1035.StudentLiveRepository>(),
        gh<_i533.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i125.WalletRepository>(
      () => walletModule.walletRepository(gh<_i125.WalletApi>()),
    );
    gh.lazySingleton<_i104.ContestDraftStorage>(
      () => contestsModule.provideContestDraftStorage(gh<_i450.AuthStorage>()),
    );
    gh.lazySingleton<_i519.ContestRepository>(
      () => contestsModule.provideContestRepository(
        gh<_i361.ContestApiClient>(),
        gh<_i104.ContestDraftStorage>(),
      ),
    );
    gh.factory<_i812.OnboardingRepository>(
      () => repositoryModule.provideOnboardingRepository(
        gh<_i38.OnboardingStorage>(),
      ),
    );
    gh.lazySingleton<_i466.TeacherProfileRepository>(
      () => teacherProfileModule.provideTeacherProfileRepository(
        gh<_i1004.TeacherProfileApiClient>(),
      ),
    );
    gh.factory<_i938.MessagesUnreadCubit>(
      () => messagesModule.provideMessagesUnreadCubit(
        gh<_i693.MessagesRepository>(),
        gh<_i547.MessagesRealtime>(),
      ),
    );
    gh.factory<_i35.NotificationSettingsCubit>(
      () => notificationSettingsModule.provideNotificationSettingsCubit(
        gh<_i1053.NotificationSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i691.WishlistRepository>(
      () => repositoryModule.provideWishlistRepository(
        gh<_i625.WishlistApiClient>(),
        gh<_i830.BookmarkStorage>(),
      ),
    );
    gh.lazySingleton<_i970.StudentRecordsRepository>(
      () => studentRecordsModule.provideStudentRecordsRepository(
        gh<_i175.StudentRecordsApiClient>(),
      ),
    );
    gh.lazySingleton<_i252.StudentAbsenceRepository>(
      () => studentAbsenceModule.provideStudentAbsenceRepository(
        gh<_i820.StudentAbsenceApiClient>(),
      ),
    );
    gh.factory<_i1013.LeaderboardCubit>(
      () => leaderboardModule.provideLeaderboardCubit(
        gh<_i451.LeaderboardRepository>(),
      ),
    );
    gh.lazySingleton<_i497.ParentInvitationRepository>(
      () => parentFamilyModule.provideParentInvitationRepository(
        gh<_i462.ParentInvitationApiClient>(),
      ),
    );
    gh.lazySingleton<_i1020.ChildAttendanceRepository>(
      () => parentAbsenceModule.provideChildAttendanceRepository(
        gh<_i550.ParentAttendanceApiClient>(),
      ),
    );
    gh.lazySingleton<_i288.NoteRepository>(
      () => notesReviewsModule.provideNoteRepository(gh<_i618.NoteApiClient>()),
    );
    gh.factoryParam<_i195.ChildFocusCubit, String, dynamic>(
      (childId, _) => parentAnalyticsModule.childFocusCubit(
        gh<_i116.ChildFocusRepository>(),
        childId,
      ),
    );
    gh.factory<_i549.ContestListCubit>(
      () =>
          contestsModule.provideContestListCubit(gh<_i519.ContestRepository>()),
    );
    gh.factory<_i714.ContestDetailCubit>(
      () => contestsModule.provideContestDetailCubit(
        gh<_i519.ContestRepository>(),
      ),
    );
    gh.factory<_i576.ContestPlayCubit>(
      () =>
          contestsModule.provideContestPlayCubit(gh<_i519.ContestRepository>()),
    );
    gh.factory<_i830.ContestResultCubit>(
      () => contestsModule.provideContestResultCubit(
        gh<_i519.ContestRepository>(),
      ),
    );
    gh.factory<_i1007.ContestLeaderboardCubit>(
      () => contestsModule.provideContestLeaderboardCubit(
        gh<_i519.ContestRepository>(),
      ),
    );
    gh.factory<_i841.ContestCertificateCubit>(
      () => contestsModule.provideContestCertificateCubit(
        gh<_i519.ContestRepository>(),
      ),
    );
    gh.factory<_i386.PublicProfileCubit>(
      () => publicProfileModule.providePublicProfileCubit(
        gh<_i436.PublicProfileRepository>(),
      ),
    );
    gh.factory<_i386.CertificateVerifyCubit>(
      () => publicProfileModule.provideCertificateVerifyCubit(
        gh<_i436.PublicProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i852.TeacherInsightsRepository>(
      () => teacherAccountModule.provideTeacherInsightsRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i399.TeacherStatsRepository>(
      () => teacherAccountModule.provideTeacherStatsRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i387.TeacherAccountRepository>(
      () => teacherAccountModule.provideTeacherAccountRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i302.TeacherLiveRepository>(
      () => teacherAdvancedModule.provideTeacherLiveRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i351.TeacherContestRepository>(
      () => teacherAdvancedModule.provideTeacherContestRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i769.TeacherMessagingRepository>(
      () => teacherAdvancedModule.provideTeacherMessagingRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i227.TeacherVideoUploadRepository>(
      () => teacherAdvancedModule.provideTeacherVideoUploadRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i602.TeacherAiActionRepository>(
      () => teacherAdvancedModule.provideTeacherAiActionRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i166.TeacherAssignmentRepository>(
      () => teacherClassToolsModule.provideTeacherAssignmentRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i499.TeacherGradebookRepository>(
      () => teacherClassToolsModule.provideTeacherGradebookRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i936.TeacherClassRepository>(
      () => teacherCoreModule.provideTeacherClassRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i246.TeacherRequestsRepository>(
      () => teacherCoreModule.provideTeacherRequestsRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i424.TeacherAssignmentTodoRepository>(
      () => teacherCoreModule.provideTeacherAssignmentTodoRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i767.TeacherCourseRepository>(
      () => teacherCoursesModule.provideTeacherCourseRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i912.TeacherCourseContentRepository>(
      () => teacherCoursesModule.provideTeacherCourseContentRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i218.TeacherScheduleRepository>(
      () => teacherScheduleModule.provideTeacherScheduleRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i58.TeacherRoomRepository>(
      () => teacherScheduleModule.provideTeacherRoomRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i650.TeacherHomeRepository>(
      () => teacherShellModule.provideTeacherHomeRepository(
        gh<_i461.TeacherApi>(),
      ),
    );
    gh.lazySingleton<_i481.ParentPaymentRepository>(
      () => parentPaymentModule.parentPaymentRepository(
        gh<_i933.ParentHomeApiClient>(),
        gh<_i361.Dio>(),
      ),
    );
    gh.lazySingleton<_i527.ChildAiReportRepository>(
      () => parentAnalyticsModule.childAiReportRepository(
        gh<_i314.ChildAiReportApi>(),
      ),
    );
    gh.lazySingleton<_i128.ParentScheduleTimetableRepository>(
      () => parentTimetableModule.provideParentScheduleTimetableRepository(
        gh<_i590.ParentTimetableApiClient>(),
      ),
    );
    gh.factory<_i664.StudentLiveRoomCubit>(
      () => studentLiveModule.provideStudentLiveRoomCubit(
        gh<_i1035.StudentLiveRepository>(),
        gh<_i92.StudentLiveConnector>(),
        gh<_i533.RealtimeClient>(),
      ),
    );
    gh.factory<_i661.ParentHomeBloc>(
      () => blocModule.parentHomeBloc(
        gh<_i90.ParentHomeRepository>(),
        gh<_i1020.ChildAttendanceRepository>(),
        gh<_i623.ChildAbsenceRepository>(),
        gh<_i481.ParentPaymentRepository>(),
        gh<_i385.ParentLearningRepository>(),
      ),
    );
    gh.lazySingleton<_i450.FriendsRepository>(
      () =>
          friendsModule.provideFriendsRepository(gh<_i550.FriendsApiClient>()),
    );
    gh.lazySingleton<_i27.ContentSearchRepository>(
      () => contentSearchModule.provideContentSearchRepository(
        gh<_i166.ContentSearchApiClient>(),
      ),
    );
    gh.factory<_i584.AuthRepository>(
      () => repositoryModule.provideAuthRepository(
        gh<_i384.AuthApiClient>(),
        gh<_i450.AuthStorage>(),
        gh<_i361.Dio>(),
        gh<_i830.BookmarkStorage>(),
        gh<_i340.LastAccessedCourseStorage>(),
        gh<_i673.QuizResultStorage>(),
      ),
    );
    gh.lazySingleton<_i962.StudentRepository>(
      () => repositoryModule.provideStudentRepository(
        gh<_i583.StudentApiClient>(),
        gh<_i511.CourseApiClient>(),
        gh<_i584.AuthRepository>(),
        gh<_i340.LastAccessedCourseStorage>(),
        gh<_i673.QuizResultStorage>(),
      ),
    );
    gh.factoryParam<_i471.ChildAiReportCubit, String, dynamic>(
      (childId, _) => parentAnalyticsModule.childAiReportCubit(
        gh<_i527.ChildAiReportRepository>(),
        childId,
      ),
    );
    gh.lazySingleton<_i481.TeacherWorkplaceRepository>(
      () => teacherShellModule.provideTeacherWorkplaceRepository(
        gh<_i461.TeacherApi>(),
        gh<_i450.AuthStorage>(),
        gh<_i584.AuthRepository>(),
      ),
    );
    gh.factory<_i600.BookmarkBloc>(
      () => blocModule.bookmarkBloc(gh<_i691.WishlistRepository>()),
    );
    gh.factory<_i354.CourseWishlistCubit>(
      () => blocModule.courseWishlistCubit(gh<_i691.WishlistRepository>()),
    );
    gh.factory<_i574.ParentScheduleBloc>(
      () => blocModule.parentScheduleBloc(gh<_i87.ParentScheduleRepository>()),
    );
    gh.factory<_i885.AchievementBloc>(
      () => blocModule.achievementBloc(
        gh<_i962.StudentRepository>(),
        gh<_i584.AuthRepository>(),
      ),
    );
    gh.factoryParam<_i735.WalletCubit, _i735.WalletMode, dynamic>(
      (mode, _) => walletModule.walletCubit(gh<_i125.WalletRepository>(), mode),
    );
    gh.factory<_i751.InstructorProfileCubit>(
      () => teacherProfileModule.provideInstructorProfileCubit(
        gh<_i466.TeacherProfileRepository>(),
      ),
    );
    gh.factory<_i1062.InstructorReviewsCubit>(
      () => teacherProfileModule.provideInstructorReviewsCubit(
        gh<_i466.TeacherProfileRepository>(),
      ),
    );
    gh.factory<_i105.CourseDetailBloc>(
      () => blocModule.courseDetailBloc(
        gh<_i962.StudentRepository>(),
        gh<_i1065.CourseRepository>(),
        gh<_i691.WishlistRepository>(),
      ),
    );
    gh.lazySingleton<_i1018.ParentTeacherContactsRepository>(
      () => parentFamilyModule.provideParentTeacherContactsRepository(
        gh<_i584.AuthRepository>(),
        gh<_i933.ParentHomeApiClient>(),
      ),
    );
    gh.factory<_i144.HomeBloc>(
      () => blocModule.homeBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i264.LearningBloc>(
      () => blocModule.learningBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i961.ScheduleBloc>(
      () => blocModule.scheduleBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i729.LessonBloc>(
      () => blocModule.lessonBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i336.SearchBloc>(
      () => blocModule.searchBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i938.QuizBloc>(
      () => blocModule.quizBloc(gh<_i962.StudentRepository>()),
    );
    gh.factory<_i185.NotificationBloc>(
      () => blocModule.notificationBloc(gh<_i962.StudentRepository>()),
    );
    return this;
  }
}

class _$StudentLiveModule extends _i1002.StudentLiveModule {}

class _$DIAppModule extends _i183.DIAppModule {}

class _$DIDataModule extends _i207.DIDataModule {}

class _$NetworkModule extends _i541.NetworkModule {}

class _$RepositoryModule extends _i169.RepositoryModule {}

class _$DeviceIntegrityModule extends _i490.DeviceIntegrityModule {}

class _$MessagesModule extends _i128.MessagesModule {}

class _$RealtimeModule extends _i530.RealtimeModule {}

class _$FriendsModule extends _i488.FriendsModule {}

class _$AiModule extends _i46.AiModule {}

class _$LeaderboardModule extends _i27.LeaderboardModule {}

class _$NotesReviewsModule extends _i808.NotesReviewsModule {}

class _$NotificationSettingsModule extends _i97.NotificationSettingsModule {}

class _$ParentAbsenceModule extends _i656.ParentAbsenceModule {}

class _$ParentAnalyticsModule extends _i523.ParentAnalyticsModule {}

class _$PortfolioModule extends _i763.PortfolioModule {}

class _$PublicProfileModule extends _i201.PublicProfileModule {}

class _$ReportsModule extends _i471.ReportsModule {}

class _$StudentAbsenceModule extends _i222.StudentAbsenceModule {}

class _$StudentCommerceModule extends _i167.StudentCommerceModule {}

class _$TeacherCoreModule extends _i426.TeacherCoreModule {}

class _$WalletModule extends _i904.WalletModule {}

class _$ContentSearchModule extends _i705.ContentSearchModule {}

class _$ContestsModule extends _i330.ContestsModule {}

class _$DiscussionsModule extends _i1062.DiscussionsModule {}

class _$GroupsModule extends _i266.GroupsModule {}

class _$ParentFamilyModule extends _i1025.ParentFamilyModule {}

class _$ParentTimetableModule extends _i519.ParentTimetableModule {}

class _$StudentRecordsModule extends _i551.StudentRecordsModule {}

class _$TeacherProfileModule extends _i802.TeacherProfileModule {}

class _$BlocModule extends _i125.BlocModule {}

class _$TeacherAccountModule extends _i191.TeacherAccountModule {}

class _$TeacherAdvancedModule extends _i481.TeacherAdvancedModule {}

class _$TeacherClassToolsModule extends _i16.TeacherClassToolsModule {}

class _$TeacherCoursesModule extends _i351.TeacherCoursesModule {}

class _$TeacherScheduleModule extends _i637.TeacherScheduleModule {}

class _$TeacherShellModule extends _i848.TeacherShellModule {}

class _$ParentPaymentModule extends _i318.ParentPaymentModule {}
