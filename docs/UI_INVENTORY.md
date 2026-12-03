# UI Inventory — 40Study mobile

Lập ngày 2026-12-02 trên nhánh `redesign/ui` (gốc `4bc0f8d`, gồm cả thay đổi chưa commit trong working tree).

**Cách lập:** quét tĩnh mã nguồn `lib/` (trừ file sinh tự động) để dựng đồ thị widget → màn, sau đó đọc tay router, app root, ba shell và các màn tài khoản/thông báo. Chưa chạy app để xác nhận từng màn. Số dòng theo mã nguồn tại thời điểm lập.

**Quy mô:** 155 trang (kể cả shell, editor toàn màn hình, trình xem ảnh) và 241 điểm gọi thành phần nổi (122 dialog/sheet/picker/menu, 119 snackbar).

Cột **Xong** dùng ở giai đoạn 5: ☐ chưa làm, ✅ đã redesign và commit.

## 1. Danh sách màn hình

Router chỉ có 11 route có tên (`lib/routes/router.dart`). Các màn còn lại mở bằng `Navigator.push` trực tiếp, hoặc là tab trong shell. "Màn trước/sau" gồm cả lời gọi qua widget con và hàm `open*`.


### Khởi động & xác thực (16)

| # | Xong | Màn | Route | File | Màn trước | Màn sau |
|---|---|---|---|---|---|---|
| 1 | ☐ | AddProfileScreen | — | `auth/add_profile_screen.dart` | **không có lối vào** | — |
| 2 | ☐ | ChangePasswordScreen | push trực tiếp | `auth/change_password_screen.dart` | SecurityScreen | — |
| 3 | ☐ | EditProfileScreen | push trực tiếp | `auth/edit_profile_screen.dart` | ParentProfileScreen, ProfileScreen, TeacherProfileScreen | — |
| 4 | ☐ | ForgotPasswordOtpScreen | `forgotPasswordOtp` | `auth/forgot_password_otp_screen.dart` | ForgotPasswordScreen | ResetPasswordScreen |
| 5 | ☐ | ForgotPasswordScreen | `forgotPassword` | `auth/forgot_password_screen.dart` | LoginScreen | ForgotPasswordOtpScreen |
| 6 | ☐ | LoginRolePickerScreen | `loginRolePicker` | `auth/login_role_picker_screen.dart` | LoginScreen | LoginScreen, MainScreen |
| 7 | ☐ | LoginScreen | `login` | `auth/login_screen.dart` | CourseDetailScreen, LoginRolePickerScreen, OnboardingScreen, RegisterFormScreen, RegisterOtpScreen, ResetPasswordScreen, RoleRegistrationScreen, SplashView | ForgotPasswordScreen, LoginRolePickerScreen, MainScreen, RoleRegistrationScreen, SelectRoleScreen |
| 8 | ☐ | RegisterFormScreen | `registerForm` | `auth/register_form_screen.dart` | SelectRoleScreen | LoginScreen, RegisterOtpScreen |
| 9 | ☐ | RegisterOtpScreen | `registerOtp` | `auth/register_otp_screen.dart` | RegisterFormScreen | LoginScreen |
| 10 | ☐ | ResetPasswordScreen | `resetPassword` | `auth/reset_password_screen.dart` | ForgotPasswordOtpScreen | LoginScreen |
| 11 | ☐ | RoleRegistrationScreen | `roleRegistration` | `auth/role_registration_screen.dart` | LoginScreen | LoginScreen, MainScreen |
| 12 | ☐ | SecurityScreen | push trực tiếp | `auth/security_screen.dart` | ParentProfileScreen, ProfileScreen, TeacherProfileScreen | ChangePasswordScreen |
| 13 | ☐ | SelectRoleScreen | `selectRole` | `auth/select_role_screen.dart` | LoginScreen | RegisterFormScreen |
| 14 | ☐ | MainScreen | `app (`home`)` | `main_screen.dart` | LoginRolePickerScreen, LoginScreen, RoleRegistrationScreen, SplashView | ParentShell, StudentShell, TeacherApplicantScreen, TeacherShell |
| 15 | ☐ | OnboardingScreen | `onboarding` | `onboarding/onboarding_screen.dart` | SplashView | LoginScreen |
| 16 | ☐ | SplashView | mặc định khi route lạ | `splash_view.dart` | app khởi động | LoginScreen, MainScreen, OnboardingScreen |

### Phụ huynh (26)

| # | Xong | Màn | Route | File | Màn trước | Màn sau |
|---|---|---|---|---|---|---|
| 17 | ☐ | ChildAbsenceFormScreen | push trực tiếp | `parent/absence/child_absence_form_screen.dart` | ChildAbsenceScreen, ParentSessionDetailScreen | — |
| 18 | ☐ | ChildAbsenceScreen | push trực tiếp | `parent/absence/child_absence_screen.dart` | ChildDetailScreen | ChildAbsenceFormScreen |
| 19 | ☐ | ChildAiReportScreen | push trực tiếp | `parent/ai_report/child_ai_report_screen.dart` | ChildDetailScreen | — |
| 20 | ☐ | ChildAnalyticsScreen | push trực tiếp | `parent/analytics/child_analytics_screen.dart` | ChildDetailScreen | — |
| 21 | ☐ | ChildAttendanceScreen | push trực tiếp | `parent/attendance/child_attendance_screen.dart` | ChildDetailScreen | — |
| 22 | ☐ | AddChildScreen | push trực tiếp | `parent/children/add_child_screen.dart` | ManageChildrenScreen | — |
| 23 | ☐ | ChildDetailScreen | push trực tiếp | `parent/children/child_detail_screen.dart` | ManageChildrenScreen | ChildAbsenceScreen, ChildAiReportScreen, ChildAnalyticsScreen, ChildAttendanceScreen, ConversationChatScreen, ParentTeacherContactsScreen |
| 24 | ☐ | ManageChildrenScreen | push trực tiếp | `parent/children/manage_children_screen.dart` | ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentProfileScreen, ParentScheduleScreen | AddChildScreen, ChildDetailScreen |
| 25 | ☐ | ParentHomeScreen | tab | `parent/home/parent_home_screen.dart` | ParentShell | ConversationChatScreen, ConversationsScreen, FamilyInsightsInboxScreen, ManageChildrenScreen, NotificationScreen, ParentSessionDetailScreen, ParentTeacherContactsScreen |
| 26 | ☐ | FamilyInsightsInboxScreen | push trực tiếp | `parent/insights_inbox/family_insights_inbox_screen.dart` | ParentHomeScreen | — |
| 27 | ☐ | ParentClassDetailScreen | push trực tiếp | `parent/learning/class_detail/parent_class_detail_screen.dart` | ParentLearningScreen, ParentProgressScreen | ConversationChatScreen, ParentHomeworkScreen |
| 28 | ☐ | ParentCourseDetailScreen | push trực tiếp | `parent/learning/course_detail/parent_course_detail_screen.dart` | ParentRecommendedCoursesScreen | — |
| 29 | ☐ | ParentHomeworkDetailScreen | push trực tiếp | `parent/learning/homework/parent_homework_detail_screen.dart` | ParentHomeworkScreen | — |
| 30 | ☐ | ParentHomeworkScreen | push trực tiếp | `parent/learning/homework/parent_homework_screen.dart` | ParentClassDetailScreen, ParentLearningScreen, ParentProgressScreen | ParentHomeworkDetailScreen |
| 31 | ☐ | ParentLearningInsightsScreen | push trực tiếp | `parent/learning/insights/parent_learning_insights_screen.dart` | ParentLearningScreen, ParentSessionDetailScreen | ParentRecommendedCoursesScreen |
| 32 | ☐ | ParentLearningScreen | tab | `parent/learning/parent_learning_screen.dart` | ParentShell | ConversationChatScreen, ConversationsScreen, ManageChildrenScreen, NotificationScreen, ParentClassDetailScreen, ParentHomeworkScreen, ParentLearningInsightsScreen, ParentProgressScreen, ParentRecommendedCoursesScreen, ParentTeacherContactsScreen |
| 33 | ☐ | ParentProgressScreen | push trực tiếp | `parent/learning/progress/parent_progress_screen.dart` | ParentLearningScreen | ParentClassDetailScreen, ParentHomeworkScreen |
| 34 | ☐ | ParentRecommendedCoursesScreen | push trực tiếp | `parent/learning/recommended_courses/parent_recommended_courses_screen.dart` | ParentLearningInsightsScreen, ParentLearningScreen | ParentCourseDetailScreen |
| 35 | ☐ | ParentTeacherContactsScreen | push trực tiếp | `parent/messages/parent_teacher_contacts_screen.dart` | ChildDetailScreen, ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentScheduleScreen | — |
| 36 | ☐ | PaymentHistoryScreen | push trực tiếp | `parent/payment/history/payment_history_screen.dart` | ParentPaymentScreen | — |
| 37 | ☐ | ParentOrderDetailScreen | push trực tiếp | `parent/payment/order_detail/parent_order_detail_screen.dart` | ParentPaymentScreen | — |
| 38 | ☐ | ParentPaymentScreen | tab | `parent/payment/parent_payment_screen.dart` | ParentShell | ConversationChatScreen, ConversationsScreen, ManageChildrenScreen, NotificationScreen, ParentOrderDetailScreen, ParentTeacherContactsScreen, PaymentHistoryScreen |
| 39 | ☐ | ParentProfileScreen | tab | `parent/profile/parent_profile_screen.dart` | ParentShell | EditProfileScreen, HelpCenterScreen, ManageChildrenScreen, SecurityScreen, SettingsScreen |
| 40 | ☐ | ParentScheduleScreen | tab | `parent/schedule/parent_schedule_screen.dart` | ParentShell | ConversationChatScreen, ConversationsScreen, ManageChildrenScreen, NotificationScreen, ParentSessionDetailScreen, ParentTeacherContactsScreen |
| 41 | ☐ | ParentSessionDetailScreen | push trực tiếp | `parent/schedule/parent_session_detail_screen.dart` | ParentHomeScreen, ParentScheduleScreen | ChildAbsenceFormScreen, ParentLearningInsightsScreen |
| 42 | ☐ | ParentShell | thân của `home` theo vai trò | `parent/parent_shell.dart` | MainScreen | NotificationScreen, ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentProfileScreen, ParentScheduleScreen |

### Học sinh (và màn dùng chung đặt trong student/) (59)

| # | Xong | Màn | Route | File | Màn trước | Màn sau |
|---|---|---|---|---|---|---|
| 43 | ☐ | AchievementScreen | tab | `student/achievement/achievement_screen.dart` | StudentShell | AllAchievementsScreen, AllCertificatesScreen, CertificateDetailScreen, ConversationsScreen |
| 44 | ☐ | AllAchievementsScreen | push trực tiếp | `student/achievement/all_achievements_screen.dart` | AchievementScreen | — |
| 45 | ☐ | AllCertificatesScreen | push trực tiếp | `student/achievement/all_certificates_screen.dart` | AchievementScreen | CertificateDetailScreen |
| 46 | ☐ | CertificateDetailScreen | push trực tiếp | `student/achievement/certificate_detail_screen.dart` | AchievementScreen, AllCertificatesScreen, CourseDetailScreen | FullScreenCertificate |
| 47 | ☐ | AiAssistantScreen | — | `student/ai/ai_assistant_screen.dart` | **không có lối vào** | — |
| 48 | ☐ | StudentAssignmentDetailScreen | push trực tiếp | `student/assignments/student_assignment_detail_screen.dart` | HomeScreen | — |
| 49 | ☐ | StudentAssignmentsScreen | push trực tiếp | `student/assignments/student_assignments_screen.dart` | HomeScreen | — |
| 50 | ☐ | StudentAttendanceScreen | push trực tiếp | `student/attendance/student_attendance_screen.dart` | ScheduleScreen | — |
| 51 | ☐ | BookmarkScreen | push trực tiếp | `student/bookmark/bookmark_screen.dart` | StudentShell | CourseDetailScreen |
| 52 | ☐ | StudentContestCertificateScreen | push trực tiếp | `student/contests/student_contest_certificate_screen.dart` | StudentContestDetailScreen, StudentContestResultScreen | — |
| 53 | ☐ | StudentContestDetailScreen | push trực tiếp | `student/contests/student_contest_detail_screen.dart` | StudentContestsScreen | StudentContestCertificateScreen, StudentContestLeaderboardScreen, StudentContestPlayScreen, StudentContestResultScreen |
| 54 | ☐ | StudentContestLeaderboardScreen | push trực tiếp | `student/contests/student_contest_leaderboard_screen.dart` | StudentContestDetailScreen, StudentContestResultScreen | PublicProfileScreen |
| 55 | ☐ | StudentContestPlayScreen | push trực tiếp | `student/contests/student_contest_play_screen.dart` | StudentContestDetailScreen | StudentContestResultScreen |
| 56 | ☐ | StudentContestResultScreen | push trực tiếp | `student/contests/student_contest_result_screen.dart` | StudentContestDetailScreen, StudentContestPlayScreen | StudentContestCertificateScreen, StudentContestLeaderboardScreen |
| 57 | ☐ | StudentContestsScreen | push trực tiếp | `student/contests/student_contests_screen.dart` | StudentShell | StudentContestDetailScreen |
| 58 | ☐ | DiscussionDetailScreen | push trực tiếp | `student/discussions/discussion_detail_screen.dart` | DiscussionForumScreen, LessonDetailScreen | PublicProfileScreen |
| 59 | ☐ | DiscussionForumScreen | push trực tiếp | `student/discussions/discussion_forum_screen.dart` | StudentShell | DiscussionDetailScreen, PublicProfileScreen |
| 60 | ☐ | FamilyLinkScreen | push trực tiếp | `student/family/family_link_screen.dart` | NotificationScreen, SettingsScreen | — |
| 61 | ☐ | FriendsScreen | push trực tiếp | `student/friends/friends_screen.dart` | StudentShell | PublicProfileScreen |
| 62 | ☐ | StudentGradesScreen | push trực tiếp | `student/grades/student_grades_screen.dart` | ScheduleScreen | — |
| 63 | ☐ | GroupBannedScreen | push trực tiếp | `student/groups/group_banned_screen.dart` | GroupDetailScreen | — |
| 64 | ☐ | GroupDetailScreen | push trực tiếp | `student/groups/group_detail_screen.dart` | GroupsScreen | GroupBannedScreen, GroupFormScreen, GroupInviteScreen, GroupMembersScreen, GroupRequestsScreen |
| 65 | ☐ | GroupFormScreen | push trực tiếp | `student/groups/group_form_screen.dart` | GroupDetailScreen, GroupsScreen | — |
| 66 | ☐ | GroupInviteScreen | push trực tiếp | `student/groups/group_invite_screen.dart` | GroupDetailScreen | — |
| 67 | ☐ | GroupMembersScreen | push trực tiếp | `student/groups/group_members_screen.dart` | GroupDetailScreen | — |
| 68 | ☐ | GroupRequestsScreen | push trực tiếp | `student/groups/group_requests_screen.dart` | GroupDetailScreen | — |
| 69 | ☐ | GroupsScreen | push trực tiếp | `student/groups/groups_screen.dart` | StudentShell | GroupDetailScreen, GroupFormScreen |
| 70 | ☐ | HomeScreen | tab | `student/home/home_screen.dart` | StudentShell | ConversationsScreen, CourseDetailScreen, LessonDetailScreen, NotificationScreen, StudentAssignmentDetailScreen, StudentAssignmentsScreen, StudentLiveRoomScope, StudentLiveRoomScreen |
| 71 | ☐ | LeaderboardScreen | push trực tiếp | `student/leaderboard/leaderboard_screen.dart` | StudentShell | PublicProfileScreen |
| 72 | ☐ | AllCoursesScreen | push trực tiếp | `student/learning/all_courses_screen.dart` | LearningScreen | CourseDetailScreen |
| 73 | ☐ | CourseDetailScreen | push trực tiếp | `student/learning/course_detail/course_detail_screen.dart` | AllCoursesScreen, BookmarkScreen, ExploreCoursesScreen, HomeScreen, InstructorCoursesScreen, InstructorDetailScreen, LearningScreen, LessonDetailScreen, NotificationScreen, ScheduleScreen, SearchScreen | CertificateDetailScreen, InstructorDetailScreen, LessonDetailScreen, LoginScreen |
| 74 | ☐ | ExploreCoursesScreen | push trực tiếp | `student/learning/explore_courses_screen.dart` | LearningScreen | CourseDetailScreen |
| 75 | ☐ | InstructorCoursesScreen | push trực tiếp | `student/learning/instructor_courses_screen.dart` | InstructorDetailScreen | CourseDetailScreen |
| 76 | ☐ | InstructorDetailScreen | push trực tiếp | `student/learning/instructor_detail_screen.dart` | CourseDetailScreen | CourseDetailScreen, InstructorCoursesScreen |
| 77 | ☐ | InstructorReviewsScreen | — | `student/learning/instructor_reviews_screen.dart` | **không có lối vào** | — |
| 78 | ☐ | LearningScreen | tab | `student/learning/learning_screen.dart` | StudentShell | AllCoursesScreen, ConversationsScreen, CourseDetailScreen, ExploreCoursesScreen, SearchScreen |
| 79 | ☐ | LessonDetailScreen | push trực tiếp | `student/learning/lesson_detail/lesson_detail_screen.dart` | CourseDetailScreen, HomeScreen, ScheduleScreen, SearchScreen | CourseDetailScreen, DiscussionDetailScreen, PublicProfileScreen, QuizResultScreen, QuizScreen |
| 80 | ☐ | QuizResultScreen | push trực tiếp | `student/learning/quiz_result_screen.dart` | LessonDetailScreen, QuizScreen | QuizScreen |
| 81 | ☐ | QuizScreen | push trực tiếp | `student/learning/quiz_screen.dart` | LessonDetailScreen, QuizResultScreen | QuizResultScreen |
| 82 | ☐ | StudentLiveRoomScreen | push trực tiếp | `student/live/student_live_room_screen.dart` | HomeScreen, ScheduleScreen | LiveRecordingPlayerScreen |
| 83 | ☐ | LiveRecordingPlayerScreen | push trực tiếp | `student/live/widgets/live_recordings_section.dart` | StudentLiveRoomScreen | — |
| 84 | ☐ | ConversationChatScreen | push trực tiếp | `student/messages/conversation_chat_screen.dart` | ChildDetailScreen, ConversationsScreen, ParentClassDetailScreen, ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentScheduleScreen, PublicProfileScreen | ChatImageViewerPage |
| 85 | ☐ | ConversationsScreen | push trực tiếp | `student/messages/conversations_screen.dart` | AchievementScreen, HomeScreen, LearningScreen, ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentScheduleScreen, ProfileScreen, ScheduleScreen, StudentShell | ConversationChatScreen |
| 86 | ☐ | NotificationScreen | push trực tiếp | `student/notification/notification_screen.dart` | HomeScreen, ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentScheduleScreen, ParentShell, StudentShell | CourseDetailScreen, FamilyLinkScreen, ScheduleScreen |
| 87 | ☐ | PortfolioScreen | push trực tiếp | `student/portfolio/portfolio_screen.dart` | ProfileScreen | PortfolioPreviewScreen |
| 88 | ☐ | PortfolioPreviewScreen | push trực tiếp | `student/portfolio/widgets/portfolio_preview_screen.dart` | PortfolioScreen | — |
| 89 | ☐ | ProfileScreen | tab | `student/profile/profile_screen.dart` | StudentShell | ConversationsScreen, EditProfileScreen, HelpCenterScreen, PortfolioScreen, SecurityScreen, SettingsScreen |
| 90 | ☐ | CertificateVerifyScreen | push trực tiếp | `student/public_profile/certificate_verify_screen.dart` | StudentShell | — |
| 91 | ☐ | PublicProfileScreen | push trực tiếp | `student/public_profile/public_profile_screen.dart` | DiscussionDetailScreen, DiscussionForumScreen, FriendsScreen, LeaderboardScreen, LessonDetailScreen, StudentContestLeaderboardScreen | ConversationChatScreen |
| 92 | ☐ | DailyGoalsScreen | — | `student/schedule/daily_goals_screen.dart` | **không có lối vào** | — |
| 93 | ☐ | ScheduleScreen | tab | `student/schedule/schedule_screen.dart` | NotificationScreen, StudentShell | ConversationsScreen, CourseDetailScreen, LessonDetailScreen, StudentAttendanceScreen, StudentGradesScreen, StudentLiveRoomScope, StudentLiveRoomScreen |
| 94 | ☐ | SearchScreen | push trực tiếp | `student/search/search_screen.dart` | LearningScreen, StudentShell | CourseDetailScreen, LessonDetailScreen |
| 95 | ☐ | HelpCenterScreen | push trực tiếp | `student/settings/help_center_screen.dart` | ParentProfileScreen, ProfileScreen, StudentShell, TeacherProfileScreen | — |
| 96 | ☐ | SettingsScreen | push trực tiếp | `student/settings/settings_screen.dart` | ParentProfileScreen, ProfileScreen, StudentShell, TeacherProfileScreen | FamilyLinkScreen |
| 97 | ☐ | CoinsScreen | push trực tiếp | `student/wallet/coins_screen.dart` | StudentShell | — |
| 98 | ☐ | MyVouchersScreen | push trực tiếp | `student/wallet/my_vouchers_screen.dart` | StudentShell | — |
| 99 | ☐ | StudentShell | thân của `home` theo vai trò | `student/student_shell.dart` | MainScreen | AchievementScreen, BookmarkScreen, CertificateVerifyScreen, CoinsScreen, ConversationsScreen, DiscussionForumScreen, FriendsScreen, GroupsScreen, HelpCenterScreen, HomeScreen, LeaderboardScreen, LearningScreen, MyVouchersScreen, NotificationScreen, ProfileScreen, ScheduleScreen, SearchScreen, SettingsScreen, StudentContestsScreen |
| 100 | ☐ | FullScreenCertificate | push trực tiếp | `student/achievement/widgets/certificate_preview.dart` | CertificateDetailScreen | — |
| 101 | ☐ | StudentLiveRoomScope | push trực tiếp | `student/live/open_live.dart` | HomeScreen, ScheduleScreen | — |

### Giáo viên (53)

| # | Xong | Màn | Route | File | Màn trước | Màn sau |
|---|---|---|---|---|---|---|
| 102 | ☐ | TeacherAdvancedScreen | push trực tiếp | `teacher/advanced/teacher_advanced_screen.dart` | TeacherHomeScreen | TeacherContestsScreen, TeacherDiscussionsScreen, TeacherLiveSessionsScreen, TeacherMessagesScreen, TeacherVideoUploadScreen |
| 103 | ☐ | TeacherContactPickerScreen | push trực tiếp | `teacher/advanced/teacher_contact_picker_screen.dart` | TeacherMessagesScreen | TeacherConversationScreen |
| 104 | ☐ | TeacherContestScreen | push trực tiếp | `teacher/advanced/teacher_contest_detail_screen.dart` | TeacherContestsScreen | TeacherContestEditor |
| 105 | ☐ | TeacherContestsScreen | push trực tiếp | `teacher/advanced/teacher_contests_screen.dart` | TeacherAdvancedScreen, TeacherCoursesScreen | TeacherContestEditor, TeacherContestScreen |
| 106 | ☐ | TeacherConversationScreen | push trực tiếp | `teacher/advanced/teacher_conversation_screen.dart` | TeacherContactPickerScreen, TeacherMessagesScreen | — |
| 107 | ☐ | TeacherDiscussionsScreen | push trực tiếp | `teacher/advanced/teacher_discussions_screen.dart` | TeacherAdvancedScreen | TeacherDiscussionScreen |
| 108 | ☐ | TeacherDiscussionScreen | push trực tiếp | `teacher/advanced/teacher_discussions_screen.dart` | TeacherDiscussionsScreen | — |
| 109 | ☐ | TeacherLiveRoomScreen | push trực tiếp | `teacher/advanced/teacher_live_room_screen.dart` | TeacherLiveSessionScreen | TeacherLiveParticipantsScreen |
| 110 | ☐ | TeacherLiveParticipantsScreen | push trực tiếp | `teacher/advanced/teacher_live_room_screen.dart` | TeacherLiveRoomScreen | — |
| 111 | ☐ | TeacherLiveSessionsScreen | push trực tiếp | `teacher/advanced/teacher_live_sessions_screen.dart` | TeacherAdvancedScreen, TeacherSessionScreen | TeacherLiveSessionScreen |
| 112 | ☐ | TeacherLiveSessionScreen | push trực tiếp | `teacher/advanced/teacher_live_sessions_screen.dart` | TeacherLiveSessionsScreen, TeacherSessionScreen | TeacherLiveRoomScreen |
| 113 | ☐ | TeacherMessagesScreen | push trực tiếp | `teacher/advanced/teacher_messages_screen.dart` | TeacherAdvancedScreen, TeacherHomeScreen | TeacherContactPickerScreen, TeacherConversationScreen |
| 114 | ☐ | TeacherVideoUploadScreen | push trực tiếp | `teacher/advanced/teacher_video_upload_screen.dart` | TeacherAdvancedScreen, TeacherCoursesScreen, TeacherLessonContentEditor | — |
| 115 | ☐ | TeacherClassScreen | push trực tiếp | `teacher/classes/teacher_class_screen.dart` | TeacherClassesScreen, TeacherSessionScreen | TeacherAssignmentScreen, TeacherClassEditor, TeacherClassPeopleScreen, TeacherClassToolsScreen, TeacherGradebookScreen, TeacherScheduleEditor, TeacherSessionScreen |
| 116 | ☐ | TeacherClassesScreen | tab | `teacher/classes/teacher_classes_screen.dart` | TeacherShell | TeacherClassEditor, TeacherClassScreen |
| 117 | ☐ | TeacherAssignmentScreen | push trực tiếp | `teacher/classes/tools/teacher_assignment_screen.dart` | TeacherClassScreen, TeacherClassToolsScreen | TeacherAssignmentDetail |
| 118 | ☐ | TeacherClassPeopleScreen | push trực tiếp | `teacher/classes/tools/teacher_class_tools_screen.dart` | TeacherClassScreen, TeacherClassToolsScreen | — |
| 119 | ☐ | TeacherClassToolsScreen | push trực tiếp | `teacher/classes/tools/teacher_class_tools_screen.dart` | TeacherClassScreen | TeacherAssignmentScreen, TeacherClassPeopleScreen, TeacherGradebookScreen |
| 120 | ☐ | TeacherGradeColumnsScreen | push trực tiếp | `teacher/classes/tools/teacher_grade_columns_screen.dart` | TeacherGradebookScreen | — |
| 121 | ☐ | TeacherGradebookScreen | push trực tiếp | `teacher/classes/tools/teacher_gradebook_screen.dart` | TeacherClassScreen, TeacherClassToolsScreen | TeacherFinalGrades, TeacherGradeColumnsScreen |
| 122 | ☐ | TeacherCourseDetailScreen | push trực tiếp | `teacher/courses/course_detail_screen.dart` | TeacherCoursesScreen | CourseEnrollments, CourseMetadataEditor, TeacherCourseOutlineScreen |
| 123 | ☐ | TeacherCourseOutlineScreen | push trực tiếp | `teacher/courses/course_outline_screen.dart` | TeacherCourseDetailScreen | OutlineItemEditor, TeacherLessonContentsScreen |
| 124 | ☐ | TeacherExerciseEditorScreen | push trực tiếp | `teacher/courses/exercise_editor_screen.dart` | TeacherLessonContentEditor | TeacherExerciseSettings, TeacherTestcaseEditor |
| 125 | ☐ | TeacherLessonContentsScreen | push trực tiếp | `teacher/courses/lesson_contents_screen.dart` | TeacherCourseOutlineScreen | TeacherLessonContentEditor |
| 126 | ☐ | TeacherQuizEditorScreen | push trực tiếp | `teacher/courses/quiz_editor_screen.dart` | TeacherLessonContentEditor | TeacherQuestionEditor, TeacherQuizSettings |
| 127 | ☐ | TeacherCoursesScreen | tab | `teacher/courses/teacher_courses_screen.dart` | TeacherShell | CourseMetadataEditor, TeacherContestsScreen, TeacherCourseDetailScreen, TeacherEarningsScreen, TeacherProfessionalScreen, TeacherVideoUploadScreen |
| 128 | ☐ | TeacherEarningsScreen | push trực tiếp | `teacher/earnings/teacher_earnings_screen.dart` | TeacherCoursesScreen | TeacherWalletHistory |
| 129 | ☐ | TeacherHomeScreen | tab | `teacher/home/teacher_home_screen.dart` | TeacherShell | TeacherAdvancedScreen, TeacherMessagesScreen, TeacherProfessionalScreen, TeacherSessionScreen |
| 130 | ☐ | TeacherApplicantScreen | thân của `home` theo vai trò | `teacher/profile/teacher_applicant_screen.dart` | MainScreen | TeacherProfessionalScreen |
| 131 | ☐ | TeacherProfessionalScreen | push trực tiếp | `teacher/profile/teacher_professional_screen.dart` | TeacherApplicantScreen, TeacherCoursesScreen, TeacherHomeScreen | — |
| 132 | ☐ | TeacherProfileScreen | tab | `teacher/profile/teacher_profile_screen.dart` | TeacherShell | EditProfileScreen, HelpCenterScreen, SecurityScreen, SettingsScreen |
| 133 | ☐ | TeacherRemindersScreen | push trực tiếp | `teacher/profile/teacher_reminders_screen.dart` | TeacherScheduleScreen | — |
| 134 | ☐ | TeacherAttendanceScreen | push trực tiếp | `teacher/schedule/teacher_attendance_screen.dart` | TeacherSessionScreen | — |
| 135 | ☐ | TeacherScheduleScreen | tab | `teacher/schedule/teacher_schedule_screen.dart` | TeacherShell | TeacherRemindersScreen, TeacherSessionScreen |
| 136 | ☐ | TeacherSessionScreen | push trực tiếp | `teacher/schedule/teacher_session_screen.dart` | TeacherClassScreen, TeacherHomeScreen, TeacherScheduleScreen | TeacherAttendanceScreen, TeacherClassScreen, TeacherLiveSessionScreen, TeacherLiveSessionsScreen, TeacherScheduleEditor |
| 137 | ☐ | TeacherShell | thân của `home` theo vai trò | `teacher/teacher_shell.dart` | MainScreen | TeacherClassesScreen, TeacherCoursesScreen, TeacherHomeScreen, TeacherProfileScreen, TeacherScheduleScreen |
| 138 | ☐ | TeacherContestEditor | push trực tiếp | `teacher/advanced/teacher_contest_editor.dart` | TeacherContestScreen, TeacherContestsScreen | — |
| 139 | ☐ | TeacherScheduleEditor | push trực tiếp | `teacher/schedule/teacher_schedule_editor.dart` | TeacherClassScreen, TeacherSessionScreen | — |
| 140 | ☐ | TeacherClassEditor | push trực tiếp | `teacher/classes/teacher_class_editor.dart` | TeacherClassScreen, TeacherClassesScreen | — |
| 141 | ☐ | TeacherAssignmentDetail | push trực tiếp | `teacher/classes/tools/teacher_assignment_detail.dart` | TeacherAssignmentScreen | TeacherAssignmentRecords |
| 142 | ☐ | TeacherAssignmentRecords | push trực tiếp | `teacher/classes/tools/teacher_assignment_records.dart` | TeacherAssignmentDetail | — |
| 143 | ☐ | TeacherFinalGrades | push trực tiếp | `teacher/classes/tools/widgets/final_grades.dart` | TeacherGradebookScreen | — |
| 144 | ☐ | CourseTagPicker | push trực tiếp | `teacher/courses/course_tag_picker.dart` | CourseMetadataEditor | — |
| 145 | ☐ | CourseMetadataEditor | push trực tiếp | `teacher/courses/course_metadata_editor.dart` | TeacherCourseDetailScreen, TeacherCoursesScreen | CourseTagPicker |
| 146 | ☐ | TeacherQuizSettings | push trực tiếp | `teacher/courses/editors/quiz_settings.dart` | TeacherQuizEditorScreen | — |
| 147 | ☐ | OutlineItemEditor | push trực tiếp | `teacher/courses/editors/outline_item_editor.dart` | TeacherCourseOutlineScreen | — |
| 148 | ☐ | TeacherTestcaseEditor | push trực tiếp | `teacher/courses/editors/testcase_editor.dart` | TeacherExerciseEditorScreen | — |
| 149 | ☐ | TeacherQuestionEditor | push trực tiếp | `teacher/courses/editors/question_editor.dart` | TeacherQuizEditorScreen | — |
| 150 | ☐ | TeacherExerciseSettings | push trực tiếp | `teacher/courses/editors/exercise_settings.dart` | TeacherExerciseEditorScreen | — |
| 151 | ☐ | TeacherContentResourcePicker | push trực tiếp | `teacher/courses/content/content_resource_picker.dart` | TeacherLessonContentEditor | — |
| 152 | ☐ | TeacherLessonContentEditor | push trực tiếp | `teacher/courses/content/lesson_content_editor.dart` | TeacherLessonContentsScreen | TeacherContentResourcePicker, TeacherExerciseEditorScreen, TeacherQuizEditorScreen, TeacherVideoUploadScreen |
| 153 | ☐ | CourseEnrollments | push trực tiếp | `teacher/courses/widgets/course_enrollments.dart` | TeacherCourseDetailScreen | — |
| 154 | ☐ | TeacherWalletHistory | push trực tiếp | `teacher/earnings/teacher_wallet_history.dart` | TeacherEarningsScreen | — |

### Dùng chung (1)

| # | Xong | Màn | Route | File | Màn trước | Màn sau |
|---|---|---|---|---|---|---|
| 155 | ☐ | ChatImageViewerPage | push trực tiếp | `lib/widgets/chat/chat_attachments.dart` | ConversationChatScreen | — |

Ghi chú điều hướng:

- `_AppListeners` (`lib/app/app.dart`) quyết định màn sau Splash theo `InitBloc` (onboarding / login / home). Khi `AuthBloc` chuyển từ đã đăng nhập sang chưa đăng nhập, mọi màn bị xoá khỏi stack và về `login`.
- `MainScreen` chọn shell theo vai trò. Không có profile hoặc vai trò lạ thì hiện `_InvalidSessionView`.
- `NotificationScreen` mở khoá học, lịch học hoặc liên kết gia đình theo loại thông báo; loại không có đích thì mở bottom sheet nội dung.
- `_InvalidSessionView` (trong `main_screen.dart`) là một trạng thái của `MainScreen`, phải redesign cùng màn này.
- `StudentLiveRoomScope` là lớp bọc của `StudentLiveRoomScreen`, không phải giao diện riêng.
- `CourseDetailScreen` mở `login` với tham số `courseId` khi cần đăng nhập.
- `CourseDetailScreen` mở lại chính nó bằng route mới sau khi đăng nhập (`course_detail_screen.dart:205`). Từ bài học, `openLessonCertificate` mở `CourseDetailScreen` với `openCertificate: true`.
- Không có deep link trong `lib/` (không tìm thấy `app_links`, `uni_links`).
- Bốn màn không tìm thấy lối vào trong `lib/`: AddProfileScreen, AiAssistantScreen, InstructorReviewsScreen, DailyGoalsScreen.

## 2. Trạng thái từng màn

Trạng thái được nhận diện bằng mẫu mã nguồn; số trong ngoặc là file:dòng bằng chứng đầu tiên. Đây là bằng chứng **có khả năng** tồn tại trạng thái, cần xem lại khi làm từng màn. Trạng thái không liệt kê nghĩa là **không tìm thấy dấu hiệu trong code**, và redesign không tự thêm.

**Chưa đăng nhập (chung):** mọi màn sau đăng nhập bị đưa về `login` khi phiên hết hạn (xem `_AppListeners`). Riêng CourseDetailScreen có nhánh mở `login`. **Lỗi mạng:** hiển thị qua trạng thái "Lỗi + thử lại" hoặc snackbar ở mục 3.


### Khởi động & xác thực

- **1. AddProfileScreen** — Có dữ liệu/mặc định; Loading (`add_profile_screen.dart:118`).
- **2. ChangePasswordScreen** — Có dữ liệu/mặc định; Loading (`change_password_screen.dart:215`); Lỗi + thử lại (`change_password_screen.dart:72`); Validation form (`change_password_screen.dart:141`). Trạng thái riêng trong code: `SecurityChangingPassword`, `SecurityFailure`, `SecurityPasswordChanged`.
- **3. EditProfileScreen** — Có dữ liệu/mặc định; Loading (`edit_profile_screen.dart:92`); Lỗi + thử lại (`edit_profile_screen.dart:127`); Validation form (`edit_profile_screen.dart:155`). Trạng thái riêng trong code: `AccountFailure`, `AccountUpdateSuccess`, `AccountUpdating`, `AuthAuthenticated`.
- **4. ForgotPasswordOtpScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`forgot_password_otp_screen.dart:100`); Hết hạn/đếm ngược (`forgot_password_otp_screen.dart:25`). Trạng thái riêng trong code: `ForgotPasswordFailure`, `ForgotPasswordInProgress`, `ForgotPasswordInitial`, `ForgotPasswordOTPSent`, `ForgotPasswordOTPVerifiedState`, `ForgotPasswordSuccess`.
- **5. ForgotPasswordScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`forgot_password_screen.dart:88`); Validation form (`forgot_password_screen.dart:50`). Trạng thái riêng trong code: `ForgotPasswordFailure`, `ForgotPasswordInProgress`, `ForgotPasswordInitial`, `ForgotPasswordOTPSent`, `ForgotPasswordOTPVerifiedState`, `ForgotPasswordSuccess`.
- **6. LoginRolePickerScreen** — Có dữ liệu/mặc định; Loading (`login_role_picker_screen.dart:112`); Lỗi + thử lại (`login_role_picker_screen.dart:94`). Trạng thái riêng trong code: `LoginFailure`, `LoginInProgress`, `LoginRoleUnsupported`, `LoginSuccess`.
- **7. LoginScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`login_screen.dart:130`); Validation form (`login_screen.dart:64`). Trạng thái riêng trong code: `AuthScreenAnimStatus.success`, `LoginFailure`, `LoginInProgress`, `LoginInitial`, `LoginNeedsRoleRegistration`, `LoginNeedsRoleSelection`, `LoginRoleUnsupported`, `LoginSuccess`.
- **8. RegisterFormScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`register_form_screen.dart:150`); Validation form (`register_form_screen.dart:76`). Trạng thái riêng trong code: `RegisterFailure`, `RegisterInProgress`, `RegisterInitial`, `RegisterOTPSent`, `RegisterSuccess`.
- **9. RegisterOtpScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`register_otp_screen.dart:98`); Hết hạn/đếm ngược (`register_otp_screen.dart:25`). Trạng thái riêng trong code: `AuthScreenAnimStatus.success`, `RegisterFailure`, `RegisterInProgress`, `RegisterInitial`, `RegisterOTPSent`, `RegisterSuccess`.
- **10. ResetPasswordScreen** — Có dữ liệu/mặc định; Loading (`auth_button.dart:130`); Lỗi + thử lại (`reset_password_screen.dart:107`); Validation form (`reset_password_screen.dart:56`). Trạng thái riêng trong code: `AuthScreenAnimStatus.success`, `ForgotPasswordFailure`, `ForgotPasswordInProgress`, `ForgotPasswordInitial`, `ForgotPasswordOTPSent`, `ForgotPasswordOTPVerifiedState`, `ForgotPasswordSuccess`.
- **11. RoleRegistrationScreen** — Có dữ liệu/mặc định; Loading (`role_registration_screen.dart:162`); Lỗi + thử lại (`role_registration_screen.dart:45`); Validation form (`role_registration_screen.dart:43`); Đang gửi/lưu (`role_registration_screen.dart:82`); Hết hạn/đếm ngược (`role_registration_screen.dart:69`). Trạng thái riêng trong code: `NetworkFailure`, `RoleRegistrationStatus.initial`, `RoleRegistrationStatus.loadFailure`, `RoleRegistrationStatus.loading`, `RoleRegistrationStatus.ready`, `RoleRegistrationStatus.sessionExpired`, `RoleRegistrationStatus.submitFailure`, `RoleRegistrationStatus.submitting`, `RoleRegistrationStatus.success`.
- **12. SecurityScreen** — Có dữ liệu/mặc định; Loading (`devices_list.dart:30`); Lỗi + thử lại (`security_screen.dart:217`). Trạng thái riêng trong code: `AuthAuthenticated`, `SecurityAccountUnlinked`, `SecurityChangingPassword`, `SecurityFailure`, `SecurityLoaded`, `SecurityLoading`, `SecurityLoggedOutAll`, `SecurityLoggingOutAll`, `SecurityPasswordChanged`, `SecurityUnlinkingAccount`.
- **13. SelectRoleScreen** — Có dữ liệu/mặc định; Loading (`select_role_screen.dart:99`); Lỗi + thử lại (`select_role_screen.dart:107`). Trạng thái riêng trong code: `SelectRoleInitial`, `SelectRoleLoaded`, `SelectRoleLoading`.
- **14. MainScreen** — Có dữ liệu/mặc định; Loading (`main_screen.dart:20`). Trạng thái riêng trong code: `AuthAuthenticated`.
- **15. OnboardingScreen** — Có dữ liệu/mặc định; Lỗi + thử lại (`animated_onboarding_page_content.dart:354`).
- **16. SplashView** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.

### Phụ huynh

- **17. ChildAbsenceFormScreen** — Có dữ liệu/mặc định; Loading (`child_absence_form_screen.dart:163`); Rỗng (`child_absence_form_screen.dart:203`); Lỗi + thử lại (`child_absence_form_screen.dart:193`); Validation form (`child_absence_form_screen.dart:62`); Đang gửi/lưu (`child_absence_form_screen.dart:60`); Hết hạn/đếm ngược (`child_records_common.dart:24`). Trạng thái riêng trong code: `ChildAbsenceFormStatus.failure`, `ChildAbsenceFormStatus.initial`, `ChildAbsenceFormStatus.loading`, `ChildAbsenceFormStatus.ready`, `ChildAbsenceSubmitStatus.success`.
- **18. ChildAbsenceScreen** — Có dữ liệu/mặc định; Loading (`child_absence_screen.dart:188`); Rỗng (`child_absence_screen.dart:207`); Lỗi + thử lại (`child_absence_screen.dart:193`); Kéo làm mới (`child_absence_screen.dart:151`); Tải thêm (`child_absence_screen.dart:204`); Đang gửi/lưu (`child_absence_screen.dart:211`); Hết hạn/đếm ngược (`child_records_common.dart:24`). Trạng thái riêng trong code: `AbsenceRequestStatus.approved`, `AbsenceRequestStatus.cancelled`, `AbsenceRequestStatus.pending`, `AbsenceRequestStatus.rejected`, `ChildAbsenceListStatus.failure`.
- **19. ChildAiReportScreen** — Có dữ liệu/mặc định; Loading (`child_ai_report_screen.dart:94`); Rỗng (`child_ai_report_screen.dart:74`); Lỗi + thử lại (`child_ai_report_screen.dart:71`); Kéo làm mới (`child_ai_report_screen.dart:42`). Trạng thái riêng trong code: `ChildAiReportStatus.failure`, `ChildAiReportStatus.loading`.
- **20. ChildAnalyticsScreen** — Có dữ liệu/mặc định; Loading (`child_analytics_screen.dart:82`); Rỗng (`child_analytics_screen.dart:64`); Lỗi + thử lại (`child_analytics_screen.dart:61`); Kéo làm mới (`child_analytics_screen.dart:32`). Trạng thái riêng trong code: `ChildFocusStatus.failure`, `ChildFocusStatus.loading`.
- **21. ChildAttendanceScreen** — Có dữ liệu/mặc định; Loading (`child_attendance_screen.dart:93`); Rỗng (`child_attendance_screen.dart:114`); Lỗi + thử lại (`child_attendance_screen.dart:98`); Kéo làm mới (`child_attendance_screen.dart:70`); Tải thêm (`child_attendance_screen.dart:110`); Hết hạn/đếm ngược (`child_records_common.dart:24`). Trạng thái riêng trong code: `ChildAttendanceLoadStatus.failure`, `ChildAttendanceStatus.absent`, `ChildAttendanceStatus.excused`, `ChildAttendanceStatus.late`, `ChildAttendanceStatus.present`, `ChildAttendanceStatus.unknown`.
- **22. AddChildScreen** — Có dữ liệu/mặc định; Loading (`add_child_screen.dart:230`); Rỗng (`add_child_screen.dart:163`); Lỗi + thử lại (`add_child_screen.dart:133`); Validation form (`add_child_screen.dart:104`); Kéo làm mới (`add_child_screen.dart:66`); Đang gửi/lưu (`add_child_screen.dart:103`). Trạng thái riêng trong code: `ParentLinkStatus.failure`, `ParentLinkStatus.initial`, `ParentLinkStatus.loading`, `ParentLinkStatus.success`, `ParentLinkSubmitStatus.success`.
- **23. ChildDetailScreen** — Có dữ liệu/mặc định; Rỗng (`child_detail_screen.dart:264`); Đang gửi/lưu (`child_detail_screen.dart:113`).
- **24. ManageChildrenScreen** — Có dữ liệu/mặc định; Loading (`child_card.dart:84`); Rỗng (`manage_children_screen.dart:221`); Lỗi + thử lại (`manage_children_screen.dart:230`); Kéo làm mới (`manage_children_screen.dart:306`); Hết hạn/đếm ngược (`pending_invitations_section.dart:226`). Trạng thái riêng trong code: `ManageChildrenInitial`, `ManageChildrenLoading`, `ManageChildrenSuccess`, `ParentInvitationsStatus.failure`.
- **25. ParentHomeScreen** — Có dữ liệu/mặc định; Loading (`action_required_section.dart:69`); Rỗng (`action_required_section.dart:226`); Lỗi + thử lại (`parent_home_screen.dart:92`); Kéo làm mới (`parent_home_screen.dart:181`). Trạng thái riêng trong code: `AuthAuthenticated`, `HomeSectionStatus.failure`, `HomeSectionStatus.loading`, `HomeSectionStatus.success`, `ParentHomeFailure`, `ParentHomeInitial`, `ParentHomeLoading`, `ParentHomeSuccess`, `ParentSessionStatus.cancelled`, `ParentSessionStatus.completed`, `ParentSessionStatus.inProgress`, `ParentSessionStatus.rescheduled`, `ParentSessionStatus.upcoming`.
- **26. FamilyInsightsInboxScreen** — Có dữ liệu/mặc định; Loading (`family_insights_inbox_screen.dart:114`); Rỗng (`family_insights_inbox_screen.dart:244`); Lỗi + thử lại (`family_insights_inbox_screen.dart:78`); Kéo làm mới (`family_insights_inbox_screen.dart:164`); Hết hạn/đếm ngược (`family_insights_inbox_screen.dart:104`). Trạng thái riêng trong code: `FamilyInsightsInboxFailure`, `FamilyInsightsInboxInitial`, `FamilyInsightsInboxLoading`, `FamilyInsightsInboxSuccess`.
- **27. ParentClassDetailScreen** — Có dữ liệu/mặc định; Loading (`parent_class_detail_screen.dart:182`); Rỗng (`parent_class_detail_screen.dart:242`); Lỗi + thử lại (`parent_class_detail_screen.dart:48`). Trạng thái riêng trong code: `ClassAttendanceStatus.absent`, `ClassAttendanceStatus.excused`, `ClassAttendanceStatus.late`, `ClassAttendanceStatus.present`, `ClassLessonStatus.cancelled`, `ClassLessonStatus.completed`, `ClassLessonStatus.completedToday`, `ClassLessonStatus.inProgress`, `ClassLessonStatus.upcoming`.
- **28. ParentCourseDetailScreen** — Có dữ liệu/mặc định; Loading (`parent_course_detail_screen.dart:147`); Lỗi + thử lại (`parent_course_detail_screen.dart:39`); Kéo làm mới (`parent_course_detail_screen.dart:187`).
- **29. ParentHomeworkDetailScreen** — Có dữ liệu/mặc định; Loading (`parent_homework_detail_screen.dart:92`); Rỗng (`parent_homework_detail_screen.dart:361`); Lỗi + thử lại (`parent_homework_detail_screen.dart:37`). Trạng thái riêng trong code: `ParentHomeworkStatus.completed`, `ParentHomeworkStatus.graded`, `ParentHomeworkStatus.inProgress`, `ParentHomeworkStatus.notStarted`, `ParentHomeworkStatus.overdue`, `ParentHomeworkStatus.submitted`, `ParentHomeworkStatus.urgent`.
- **30. ParentHomeworkScreen** — Có dữ liệu/mặc định; Loading (`parent_homework_screen.dart:287`); Rỗng (`parent_homework_screen.dart:361`); Lỗi + thử lại (`parent_homework_screen.dart:39`); Kéo làm mới (`parent_homework_screen.dart:290`). Trạng thái riêng trong code: `ParentHomeworkStatus.completed`, `ParentHomeworkStatus.graded`, `ParentHomeworkStatus.inProgress`, `ParentHomeworkStatus.notStarted`, `ParentHomeworkStatus.overdue`.
- **31. ParentLearningInsightsScreen** — Có dữ liệu/mặc định; Loading (`parent_learning_insights_screen.dart:183`); Rỗng (`real_insights_view.dart:87`); Lỗi + thử lại (`parent_learning_insights_screen.dart:51`); Kéo làm mới (`parent_learning_insights_screen.dart:217`).
- **32. ParentLearningScreen** — Có dữ liệu/mặc định; Loading (`parent_learning_screen.dart:391`); Rỗng (`parent_learning_screen.dart:249`); Lỗi + thử lại (`parent_learning_screen.dart:106`); Kéo làm mới (`parent_learning_screen.dart:115`).
- **33. ParentProgressScreen** — Có dữ liệu/mặc định; Loading (`parent_progress_screen.dart:398`); Rỗng (`parent_progress_screen.dart:407`); Lỗi + thử lại (`parent_progress_screen.dart:39`); Kéo làm mới (`parent_progress_screen.dart:399`); Không có quyền (`parent_progress_screen.dart:122`). Trạng thái riêng trong code: `CourseAccessStatus.enrolled`, `CourseAccessStatus.free`, `CourseAccessStatus.noOpenClass`, `CourseAccessStatus.notEligible`, `CourseAccessStatus.notForSale`, `CourseAccessStatus.paid`, `CourseAccessStatus.unavailable`, `CourseCertificateStatus.inProgress`.
- **34. ParentRecommendedCoursesScreen** — Có dữ liệu/mặc định; Loading (`parent_recommended_courses_screen.dart:184`); Rỗng (`parent_recommended_courses_screen.dart:290`); Lỗi + thử lại (`parent_recommended_courses_screen.dart:45`); Kéo làm mới (`parent_recommended_courses_screen.dart:218`).
- **35. ParentTeacherContactsScreen** — Có dữ liệu/mặc định; Loading (`parent_teacher_contacts_screen.dart:29`); Rỗng (`parent_teacher_contacts_screen.dart:46`); Lỗi + thử lại (`parent_teacher_contacts_screen.dart:31`); Kéo làm mới (`parent_teacher_contacts_screen.dart:49`). Trạng thái riêng trong code: `ParentTeacherContactsStatus.failure`, `ParentTeacherContactsStatus.initial`, `ParentTeacherContactsStatus.loading`, `ParentTeacherContactsStatus.success`.
- **36. PaymentHistoryScreen** — Có dữ liệu/mặc định; Loading (`payment_history_screen.dart:112`); Rỗng (`payment_history_screen.dart:135`); Lỗi + thử lại (`payment_history_screen.dart:113`); Tải thêm (`payment_history_screen.dart:130`); Hết hạn/đếm ngược (`payment_history_screen.dart:51`). Trạng thái riêng trong code: `ParentOrderHistoryStatus.failure`, `ParentOrderHistoryStatus.loading`, `ParentOrderHistoryStatus.success`, `ParentOrderStatus.cancelled`, `ParentOrderStatus.completed`, `ParentOrderStatus.expired`, `ParentOrderStatus.pending`, `ParentOrderStatus.processing`, `ParentOrderStatus.refunded`.
- **37. ParentOrderDetailScreen** — Có dữ liệu/mặc định; Loading (`parent_order_detail_screen.dart:74`); Rỗng (`parent_order_detail_screen.dart:190`); Lỗi + thử lại (`parent_order_detail_screen.dart:64`); Kéo làm mới (`parent_order_detail_screen.dart:65`). Trạng thái riêng trong code: `ParentOrderDetailStatus.loading`, `ParentOrderStatus.completed`, `ServerFailure`.
- **38. ParentPaymentScreen** — Có dữ liệu/mặc định; Loading (`parent_payment_screen.dart:161`); Rỗng (`parent_payment_screen.dart:281`); Lỗi + thử lại (`parent_payment_screen.dart:166`); Kéo làm mới (`parent_payment_screen.dart:176`); Tải thêm (`parent_payment_screen.dart:276`); Không có quyền (`parent_payment_screen.dart:272`). Trạng thái riêng trong code: `ParentTuitionStatus.failure`, `ParentTuitionStatus.initial`, `ParentTuitionStatus.loading`.
- **39. ParentProfileScreen** — Có dữ liệu/mặc định; Loading (`shared_account_content.dart:30`); Lỗi + thử lại (`shared_account_content.dart:91`); Kéo làm mới (`shared_account_content.dart:112`). Trạng thái riêng trong code: `AuthAuthenticated`, `ProfileFailure`, `ProfileLoaded`, `ProfileLoading`, `ProfileSwitchFailure`, `ProfileSwitched`, `ProfileSwitching`.
- **40. ParentScheduleScreen** — Có dữ liệu/mặc định; Loading (`parent_schedule_screen.dart:357`); Rỗng (`parent_schedule_screen.dart:363`); Lỗi + thử lại (`parent_schedule_screen.dart:147`); Kéo làm mới (`parent_schedule_screen.dart:214`); Không có quyền (`parent_weekly_timetable_section.dart:95`). Trạng thái riêng trong code: `ParentSessionStatus.cancelled`, `ParentSessionStatus.completed`, `ParentSessionStatus.inProgress`, `ParentSessionStatus.rescheduled`, `ParentSessionStatus.upcoming`, `ParentTimetableStatus.failure`, `ParentTimetableStatus.initial`, `ParentTimetableStatus.loading`, `ParentTimetableStatus.success`.
- **41. ParentSessionDetailScreen** — Có dữ liệu/mặc định; Loading (`session_progress_card.dart:98`); Rỗng (`parent_session_detail_screen.dart:447`). Trạng thái riêng trong code: `ParentSessionStatus.cancelled`, `ParentSessionStatus.completed`, `ParentSessionStatus.inProgress`, `ParentSessionStatus.rescheduled`, `ParentSessionStatus.upcoming`.
- **42. ParentShell** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.

### Học sinh (và màn dùng chung đặt trong student/)

- **43. AchievementScreen** — Có dữ liệu/mặc định; Loading (`achievement_screen.dart:55`); Rỗng (`learning_trend_chart.dart:76`); Lỗi + thử lại (`achievement_screen.dart:57`); Kéo làm mới (`achievement_screen.dart:118`). Trạng thái riêng trong code: `AchievementFailure`, `AchievementInProgress`, `AchievementInitial`, `AchievementSuccess`.
- **44. AllAchievementsScreen** — Có dữ liệu/mặc định; Loading (`achievements_hero_banner.dart:180`); Rỗng (`all_achievements_screen.dart:258`). Trạng thái riêng trong code: `BadgeStatus.earned`, `BadgeStatus.inProgress`, `BadgeStatus.locked`.
- **45. AllCertificatesScreen** — Có dữ liệu/mặc định; Rỗng (`all_certificates_screen.dart:24`).
- **46. CertificateDetailScreen** — Có dữ liệu/mặc định; Loading (`certificate_actions.dart:160`); Lỗi + thử lại (`certificate_detail_screen.dart:52`); Tải thêm (`certificate_top_bar.dart:27`); Hết hạn/đếm ngược (`certificate_detail_screen.dart:53`). Trạng thái riêng trong code: `CertificatePdfStatus.loading`, `CertificatePdfStatus.preparing`, `CertificatePdfStatus.ready`.
- **47. AiAssistantScreen** — Có dữ liệu/mặc định; Loading (`ai_assistant_screen.dart:293`); Rỗng (`ai_assistant_screen.dart:87`); Lỗi + thử lại (`ai_assistant_screen.dart:130`); Đang gửi/lưu (`ai_assistant_screen.dart:26`). Trạng thái riêng trong code: `AiHealthStatus.down`, `AiMessageStatus.failed`, `AiMessageStatus.stopped`, `AiMessageStatus.streaming`.
- **48. StudentAssignmentDetailScreen** — Có dữ liệu/mặc định; Rỗng (`student_assignment_detail_screen.dart:64`). Trạng thái riêng trong code: `StudentAssignmentStatus.graded`, `StudentAssignmentStatus.overdue`, `StudentAssignmentStatus.submitted`, `StudentAssignmentStatus.todo`.
- **49. StudentAssignmentsScreen** — Có dữ liệu/mặc định; Loading (`student_assignments_screen.dart:58`); Rỗng (`student_assignments_screen.dart:128`); Lỗi + thử lại (`student_assignments_screen.dart:60`); Kéo làm mới (`student_assignments_screen.dart:103`); Hết hạn/đếm ngược (`student_assignments_screen.dart:190`). Trạng thái riêng trong code: `StudentAssignmentStatus.graded`, `StudentAssignmentStatus.overdue`, `StudentAssignmentStatus.submitted`, `StudentAssignmentStatus.todo`, `StudentAssignmentsStatus.failure`, `StudentAssignmentsStatus.initial`, `StudentAssignmentsStatus.loading`, `StudentAssignmentsStatus.success`.
- **50. StudentAttendanceScreen** — Có dữ liệu/mặc định; Loading (`student_attendance_screen.dart:39`); Rỗng (`student_attendance_screen.dart:25`); Lỗi + thử lại (`student_attendance_screen.dart:28`); Kéo làm mới (`student_records_widgets.dart:29`); Tải thêm (`student_attendance_screen.dart:28`); Hết hạn/đếm ngược (`student_records_widgets.dart:39`). Trạng thái riêng trong code: `StudentAttendanceLoadStatus.initial`, `StudentAttendanceLoadStatus.loading`, `StudentAttendanceStatus.absent`, `StudentAttendanceStatus.excused`, `StudentAttendanceStatus.late`, `StudentAttendanceStatus.present`, `StudentAttendanceStatus.unknown`.
- **51. BookmarkScreen** — Có dữ liệu/mặc định; Loading (`bookmark_view.dart:42`); Rỗng (`bookmark_empty_view.dart:6`); Lỗi + thử lại (`bookmark_error_view.dart:5`); Kéo làm mới (`bookmark_view.dart:49`). Trạng thái riêng trong code: `BookmarkFailure`, `BookmarkInitial`, `BookmarkSuccess`.
- **52. StudentContestCertificateScreen** — Có dữ liệu/mặc định; Loading (`student_contest_certificate_screen.dart:33`); Rỗng (`contest_format.dart:80`); Lỗi + thử lại (`student_contest_certificate_screen.dart:25`); Hết hạn/đếm ngược (`contest_format.dart:66`). Trạng thái riêng trong code: `ContestCertificateStatus.failure`, `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **53. StudentContestDetailScreen** — Có dữ liệu/mặc định; Loading (`student_contest_detail_screen.dart:47`); Rỗng (`contest_format.dart:80`); Lỗi + thử lại (`student_contest_detail_screen.dart:40`); Kéo làm mới (`student_contest_detail_screen.dart:49`); Hết hạn/đếm ngược (`student_contest_detail_screen.dart:259`). Trạng thái riêng trong code: `ContestAttemptStatus.expired`, `ContestAttemptStatus.inProgress`, `ContestAttemptStatus.notStarted`, `ContestAttemptStatus.submitted`, `ContestDetailStatus.failure`, `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **54. StudentContestLeaderboardScreen** — Có dữ liệu/mặc định; Loading (`student_contest_leaderboard_screen.dart:31`); Rỗng (`student_contest_leaderboard_screen.dart:42`); Lỗi + thử lại (`student_contest_leaderboard_screen.dart:32`); Kéo làm mới (`student_contest_leaderboard_screen.dart:51`); Tải thêm (`student_contest_leaderboard_screen.dart:47`); Hết hạn/đếm ngược (`contest_format.dart:66`). Trạng thái riêng trong code: `ContestLeaderboardStatus.failure`, `ContestLeaderboardStatus.initial`, `ContestLeaderboardStatus.loading`, `ContestLeaderboardStatus.success`, `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **55. StudentContestPlayScreen** — Có dữ liệu/mặc định; Loading (`student_contest_play_screen.dart:110`); Rỗng (`student_contest_play_screen.dart:87`); Lỗi + thử lại (`student_contest_play_screen.dart:117`); Đang gửi/lưu (`student_contest_play_screen.dart:58`); Hết hạn/đếm ngược (`student_contest_play_screen.dart:147`). Trạng thái riêng trong code: `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `ContestPlayStatus.alreadySubmitted`, `ContestPlayStatus.expired`, `ContestPlayStatus.initial`, `ContestPlayStatus.playing`, `ContestPlayStatus.startFailure`, `ContestPlayStatus.starting`, `ContestPlayStatus.submitted`, `ContestPlayStatus.submitting`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **56. StudentContestResultScreen** — Có dữ liệu/mặc định; Loading (`student_contest_result_screen.dart:36`); Rỗng (`student_contest_result_screen.dart:122`); Lỗi + thử lại (`student_contest_result_screen.dart:28`); Kéo làm mới (`student_contest_result_screen.dart:38`); Hết hạn/đếm ngược (`contest_format.dart:66`). Trạng thái riêng trong code: `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `ContestResultStatus.failure`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **57. StudentContestsScreen** — Có dữ liệu/mặc định; Loading (`student_contests_screen.dart:57`); Rỗng (`student_contests_screen.dart:78`); Lỗi + thử lại (`student_contests_screen.dart:63`); Kéo làm mới (`student_contests_screen.dart:73`); Tải thêm (`student_contests_screen.dart:90`); Hết hạn/đếm ngược (`contest_format.dart:66`). Trạng thái riêng trong code: `ContestListStatus.failure`, `ContestListStatus.initial`, `ContestListStatus.loading`, `ContestListStatus.success`, `ContestPhase.active`, `ContestPhase.ended`, `ContestPhase.finalized`, `ContestPhase.other`, `ContestPhase.upcoming`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **58. DiscussionDetailScreen** — Có dữ liệu/mặc định; Loading (`discussion_detail_screen.dart:113`); Rỗng (`discussion_detail_screen.dart:212`); Lỗi + thử lại (`discussion_detail_screen.dart:107`); Kéo làm mới (`discussion_detail_screen.dart:119`); Đang gửi/lưu (`discussion_detail_screen.dart:275`); Không có quyền (`discussion_widgets.dart:54`); Hết hạn/đếm ngược (`discussion_widgets.dart:53`). Trạng thái riêng trong code: `DiscussionCommentStatus.failure`, `DiscussionCommentStatus.submitting`, `DiscussionCommentStatus.success`.
- **59. DiscussionForumScreen** — Có dữ liệu/mặc định; Loading (`discussion_compose_sheet.dart:172`); Rỗng (`discussion_forum_screen.dart:28`); Lỗi + thử lại (`discussion_compose_sheet.dart:88`); Validation form (`discussion_compose_sheet.dart:57`); Kéo làm mới (`discussion_post_list.dart:63`); Tải thêm (`discussion_post_list.dart:75`); Đang gửi/lưu (`discussion_compose_sheet.dart:56`); Không có quyền (`discussion_widgets.dart:54`); Hết hạn/đếm ngược (`discussion_widgets.dart:53`). Trạng thái riêng trong code: `DiscussionListStatus.initial`, `DiscussionListStatus.loading`, `DiscussionSubmitStatus.failure`, `DiscussionSubmitStatus.submitting`, `DiscussionSubmitStatus.success`.
- **60. FamilyLinkScreen** — Có dữ liệu/mặc định; Loading (`family_link_screen.dart:56`); Rỗng (`family_link_screen.dart:134`); Lỗi + thử lại (`family_link_screen.dart:58`); Kéo làm mới (`family_link_screen.dart:127`). Trạng thái riêng trong code: `FamilyLinkFailure`, `FamilyLinkInitial`, `FamilyLinkSuccess`.
- **61. FriendsScreen** — Có dữ liệu/mặc định; Loading (`friends_screen.dart:450`); Rỗng (`friends_screen.dart:428`); Lỗi + thử lại (`friends_screen.dart:228`); Kéo làm mới (`friend_widgets.dart:351`); Tải thêm (`friend_widgets.dart:304`); Hết hạn/đếm ngược (`friend_widgets.dart:18`). Trạng thái riêng trong code: `AuthAuthenticated`, `FriendPagedStatus.initial`, `FriendPagedStatus.loading`, `FriendRelationStatus.blockedByMe`, `FriendRelationStatus.friends`, `FriendRelationStatus.none`, `FriendRelationStatus.pendingIn`, `FriendRelationStatus.pendingOut`, `FriendRelationStatus.self`, `FriendRelationshipStatus.failure`, `FriendRelationshipStatus.hidden`, `FriendRelationshipStatus.initial`, `FriendRelationshipStatus.loading`, `FriendRelationshipStatus.ready`, `FriendSearchStatus.failure`, `FriendSearchStatus.idle`, `FriendSearchStatus.loading`, `FriendSearchStatus.success`.
- **62. StudentGradesScreen** — Có dữ liệu/mặc định; Loading (`student_records_widgets.dart:35`); Rỗng (`student_grades_screen.dart:31`); Lỗi + thử lại (`student_records_widgets.dart:14`); Kéo làm mới (`student_records_widgets.dart:29`); Hết hạn/đếm ngược (`student_records_widgets.dart:39`). Trạng thái riêng trong code: `StudentGradesStatus.initial`, `StudentGradesStatus.loading`.
- **63. GroupBannedScreen** — Có dữ liệu/mặc định; Loading (`group_widgets.dart:435`); Rỗng (`group_banned_screen.dart:51`); Lỗi + thử lại (`group_banned_screen.dart:39`); Kéo làm mới (`group_widgets.dart:493`); Tải thêm (`group_widgets.dart:444`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupPagedStatus.initial`, `GroupPagedStatus.loading`.
- **64. GroupDetailScreen** — Có dữ liệu/mặc định; Loading (`group_detail_screen.dart:77`); Rỗng (`group_detail_screen.dart:339`); Lỗi + thử lại (`group_detail_screen.dart:50`); Kéo làm mới (`group_detail_screen.dart:80`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`).
- **65. GroupFormScreen** — Có dữ liệu/mặc định; Loading (`group_form_screen.dart:208`); Lỗi + thử lại (`group_form_screen.dart:86`); Validation form (`group_form_screen.dart:111`); Đang gửi/lưu (`group_form_screen.dart:54`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupFormStatus.success`.
- **66. GroupInviteScreen** — Có dữ liệu/mặc định; Loading (`group_invite_screen.dart:119`); Rỗng (`group_invite_screen.dart:129`); Lỗi + thử lại (`group_invite_screen.dart:91`); Tải thêm (`group_invite_screen.dart:159`); Đang gửi/lưu (`group_invite_screen.dart:144`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupInviteStatus.initial`, `GroupInviteStatus.loading`.
- **67. GroupMembersScreen** — Có dữ liệu/mặc định; Loading (`group_members_screen.dart:154`); Rỗng (`group_members_screen.dart:96`); Lỗi + thử lại (`group_members_screen.dart:80`); Kéo làm mới (`group_widgets.dart:493`); Tải thêm (`group_widgets.dart:444`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupPagedStatus.initial`, `GroupPagedStatus.loading`.
- **68. GroupRequestsScreen** — Có dữ liệu/mặc định; Loading (`group_widgets.dart:435`); Rỗng (`group_requests_screen.dart:59`); Lỗi + thử lại (`group_requests_screen.dart:43`); Kéo làm mới (`group_widgets.dart:493`); Tải thêm (`group_widgets.dart:444`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupPagedStatus.initial`, `GroupPagedStatus.loading`.
- **69. GroupsScreen** — Có dữ liệu/mặc định; Loading (`group_widgets.dart:435`); Rỗng (`groups_screen.dart:190`); Lỗi + thử lại (`group_widgets.dart:310`); Kéo làm mới (`group_widgets.dart:493`); Tải thêm (`group_widgets.dart:444`); Không có quyền (`group_widgets.dart:20`); Hết hạn/đếm ngược (`group_widgets.dart:18`). Trạng thái riêng trong code: `GroupPagedStatus.initial`, `GroupPagedStatus.loading`.
- **70. HomeScreen** — Có dữ liệu/mặc định; Loading (`home_screen.dart:111`); Rỗng (`home_screen.dart:243`); Lỗi + thử lại (`home_screen.dart:113`); Kéo làm mới (`home_screen.dart:180`). Trạng thái riêng trong code: `AchievementFailure`, `AchievementSuccess`, `AuthAuthenticated`, `HomeFailure`, `HomeInitial`, `HomeSuccess`, `StudentAssignmentStatus.graded`, `StudentAssignmentStatus.submitted`, `StudentLiveSessionsStatus.failure`.
- **71. LeaderboardScreen** — Có dữ liệu/mặc định; Loading (`leaderboard_screen.dart:79`); Rỗng (`leaderboard_screen.dart:113`); Lỗi + thử lại (`leaderboard_screen.dart:86`); Kéo làm mới (`leaderboard_screen.dart:28`); Không có quyền (`leaderboard_screen.dart:167`); Hết hạn/đếm ngược (`leaderboard_screen.dart:166`). Trạng thái riêng trong code: `LeaderboardStatus.initial`, `LeaderboardStatus.loading`.
- **72. AllCoursesScreen** — Có dữ liệu/mặc định; Loading (`all_courses_screen.dart:115`); Rỗng (`all_courses_screen.dart:318`); Lỗi + thử lại (`all_courses_screen.dart:119`); Kéo làm mới (`all_courses_screen.dart:171`). Trạng thái riêng trong code: `LearningFailure`, `LearningInProgress`, `LearningSuccess`.
- **73. CourseDetailScreen** — Có dữ liệu/mặc định; Loading (`course_detail_screen.dart:284`); Rỗng (`course_detail_screen.dart:348`); Lỗi + thử lại (`course_detail_screen.dart:241`); Tải thêm (`course_reviews_tab.dart:216`); Đang gửi/lưu (`course_reviews_tab.dart:120`); Không có quyền (`course_reviews_tab.dart:21`); Hết hạn/đếm ngược (`course_detail_screen.dart:363`). Trạng thái riêng trong code: `AuthAuthenticated`, `AuthUnauthenticated`, `CourseAccessStatus.enrolled`, `CourseAccessStatus.free`, `CourseAccessStatus.noOpenClass`, `CourseAccessStatus.notEligible`, `CourseAccessStatus.notForSale`, `CourseAccessStatus.paid`, `CourseAccessStatus.unavailable`, `CourseCertificateStatus.inProgress`, `CourseCertificateStatus.notReady`, `CourseCertificateStatus.ready`, `CourseDetailFailure`, `CourseDetailInitial`, `CourseDetailSuccess`, `CourseIntakeStatus.failure`, `CourseIntakeStatus.hidden`, `CourseIntakeStatus.updating`, `CourseReviewsStatus.failure`, `CourseReviewsStatus.initial`, `CourseReviewsStatus.loading`, `CourseReviewsStatus.success`, `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`.
- **74. ExploreCoursesScreen** — Có dữ liệu/mặc định; Loading (`explore_courses_screen.dart:195`); Rỗng (`explore_courses_screen.dart:81`); Lỗi + thử lại (`explore_courses_screen.dart:199`); Kéo làm mới (`explore_courses_screen.dart:267`). Trạng thái riêng trong code: `LearningFailure`, `LearningInProgress`, `LearningSuccess`.
- **75. InstructorCoursesScreen** — Có dữ liệu/mặc định; Loading (`instructor_courses_screen.dart:63`); Rỗng (`instructor_courses_screen.dart:72`); Lỗi + thử lại (`instructor_courses_screen.dart:57`); Hết hạn/đếm ngược (`instructor_format.dart:50`). Trạng thái riêng trong code: `InstructorProfileStatus.failure`.
- **76. InstructorDetailScreen** — Có dữ liệu/mặc định; Loading (`instructor_detail_screen.dart:173`); Rỗng (`instructor_detail_screen.dart:393`); Lỗi + thử lại (`instructor_detail_screen.dart:167`); Tải thêm (`instructor_detail_screen.dart:604`); Hết hạn/đếm ngược (`instructor_format.dart:50`). Trạng thái riêng trong code: `InstructorProfileStatus.failure`, `InstructorReviewsStatus.failure`, `InstructorReviewsStatus.initial`, `InstructorReviewsStatus.loading`, `InstructorReviewsStatus.success`.
- **77. InstructorReviewsScreen** — Có dữ liệu/mặc định; Rỗng (`instructor_reviews_screen.dart:43`).
- **78. LearningScreen** — Có dữ liệu/mặc định; Loading (`continue_learning_card.dart:179`); Rỗng (`learning_screen.dart:215`); Lỗi + thử lại (`learning_screen.dart:120`); Kéo làm mới (`learning_screen.dart:221`). Trạng thái riêng trong code: `LearningFailure`, `LearningInProgress`, `LearningInitial`, `LearningSuccess`.
- **79. LessonDetailScreen** — Có dữ liệu/mặc định; Loading (`lesson_detail_screen.dart:289`); Rỗng (`lesson_detail_screen.dart:91`); Lỗi + thử lại (`lesson_detail_screen.dart:266`); Validation form (`discussion_compose_sheet.dart:57`); Kéo làm mới (`discussion_post_list.dart:63`); Tải thêm (`discussion_post_list.dart:75`); Đang gửi/lưu (`discussion_compose_sheet.dart:56`); Không có quyền (`discussion_widgets.dart:54`); Hết hạn/đếm ngược (`discussion_widgets.dart:53`). Trạng thái riêng trong code: `AuthAuthenticated`, `CourseWishlistStatus.failure`, `CourseWishlistStatus.initial`, `CourseWishlistStatus.loading`, `CourseWishlistStatus.success`, `DiscussionListStatus.initial`, `DiscussionListStatus.loading`, `DiscussionSubmitStatus.failure`, `DiscussionSubmitStatus.submitting`, `DiscussionSubmitStatus.success`, `LessonDocumentsStatus.loading`, `LessonDocumentsStatus.success`, `LessonFailure`, `LessonInitial`, `LessonNotesStatus.failure`, `LessonNotesStatus.initial`, `LessonNotesStatus.loading`, `LessonNotesStatus.success`, `LessonQuizProgressStatus.failure`, `LessonQuizProgressStatus.initial`, `LessonQuizProgressStatus.loading`, `LessonSuccess`.
- **80. QuizResultScreen** — Có dữ liệu/mặc định; Loading (`quiz_result_screen.dart:312`); Rỗng (`quiz_result_screen.dart:317`); Lỗi + thử lại (`quiz_result_screen.dart:58`).
- **81. QuizScreen** — Có dữ liệu/mặc định; Loading (`quiz_header.dart:189`); Lỗi + thử lại (`quiz_error_view.dart:6`); Đang gửi/lưu (`quiz_view.dart:91`). Trạng thái riêng trong code: `QuizCompleted`, `QuizFailure`, `QuizLoading`, `QuizReady`, `QuizSubmitting`, `ServerFailure`.
- **82. StudentLiveRoomScreen** — Có dữ liệu/mặc định; Loading (`student_live_room_screen.dart:248`); Rỗng (`live_chat_panel.dart:169`); Lỗi + thử lại (`student_live_room_screen.dart:106`); Tải thêm (`live_chat_panel.dart:171`); Đang gửi/lưu (`live_chat_panel.dart:286`). Trạng thái riêng trong code: `StudentLiveChatStatus.failure`, `StudentLiveChatStatus.initial`, `StudentLiveChatStatus.loading`, `StudentLiveChatStatus.success`, `StudentLiveRecordingStatus.active`, `StudentLiveRecordingStatus.completed`, `StudentLiveRecordingStatus.failed`, `StudentLiveRecordingsStatus.failure`, `StudentLiveRecordingsStatus.initial`, `StudentLiveRecordingsStatus.loading`, `StudentLiveRecordingsStatus.success`, `StudentLiveRoomStatus.connecting`, `StudentLiveRoomStatus.disconnected`, `StudentLiveRoomStatus.failure`, `StudentLiveRoomStatus.reconnecting`, `StudentLiveWhiteboardStatus.failure`, `StudentLiveWhiteboardStatus.initial`, `StudentLiveWhiteboardStatus.loading`, `StudentLiveWhiteboardStatus.success`.
- **83. LiveRecordingPlayerScreen** — Có dữ liệu/mặc định; Loading (`lesson_video_player.dart:121`); Lỗi + thử lại (`live_recordings_section.dart:181`).
- **84. ConversationChatScreen** — Có dữ liệu/mặc định; Loading (`conversation_chat_screen.dart:439`); Rỗng (`conversation_chat_screen.dart:291`); Lỗi + thử lại (`conversation_chat_screen.dart:354`); Hết hạn/đếm ngược (`conversation_chat_screen.dart:587`). Trạng thái riêng trong code: `ChatBubbleStatus.failed`, `ChatBubbleStatus.sending`, `ChatBubbleStatus.sent`, `ConversationChatStatus.failure`, `ConversationChatStatus.initial`, `ConversationChatStatus.loading`, `ConversationChatStatus.success`.
- **85. ConversationsScreen** — Có dữ liệu/mặc định; Loading (`conversations_screen.dart:154`); Rỗng (`conversations_screen.dart:157`); Lỗi + thử lại (`conversations_screen.dart:156`); Kéo làm mới (`conversations_screen.dart:176`); Tải thêm (`conversations_screen.dart:191`). Trạng thái riêng trong code: `ConversationListStatus.failure`, `ConversationListStatus.initial`, `ConversationListStatus.loading`, `ConversationListStatus.success`, `MessageSearchStatus.failure`, `MessageSearchStatus.idle`, `MessageSearchStatus.loading`, `MessageSearchStatus.success`.
- **86. NotificationScreen** — Có dữ liệu/mặc định; Loading (`notification_tile.dart:111`); Rỗng (`empty_view.dart:6`); Lỗi + thử lại (`error_view.dart:5`); Kéo làm mới (`notification_view.dart:101`); Tải thêm (`notification_view.dart:111`). Trạng thái riêng trong code: `AuthAuthenticated`, `NotificationFailure`, `NotificationInProgress`, `NotificationSuccess`.
- **87. PortfolioScreen** — Có dữ liệu/mặc định; Đang gửi/lưu (`add_experience_dialog.dart:94`).
- **88. PortfolioPreviewScreen** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.
- **89. ProfileScreen** — Có dữ liệu/mặc định; Loading (`shared_account_content.dart:30`); Lỗi + thử lại (`shared_account_content.dart:91`); Kéo làm mới (`shared_account_content.dart:112`). Trạng thái riêng trong code: `AuthAuthenticated`, `ProfileFailure`, `ProfileLoaded`, `ProfileLoading`, `ProfileSwitchFailure`, `ProfileSwitched`, `ProfileSwitching`.
- **90. CertificateVerifyScreen** — Có dữ liệu/mặc định; Loading (`certificate_verify_screen.dart:74`); Lỗi + thử lại (`certificate_verify_screen.dart:76`); Validation form (`certificate_verify_screen.dart:61`); Hết hạn/đếm ngược (`public_profile_widgets.dart:15`). Trạng thái riêng trong code: `PublicLookupStatus.failure`, `PublicLookupStatus.initial`, `PublicLookupStatus.invalidInput`, `PublicLookupStatus.loading`, `PublicLookupStatus.success`, `ServerFailure`.
- **91. PublicProfileScreen** — Có dữ liệu/mặc định; Loading (`public_profile_screen.dart:30`); Rỗng (`public_profile_screen.dart:91`); Lỗi + thử lại (`public_profile_screen.dart:31`); Hết hạn/đếm ngược (`friend_widgets.dart:18`). Trạng thái riêng trong code: `AuthAuthenticated`, `FriendRelationStatus.blockedByMe`, `FriendRelationStatus.friends`, `FriendRelationStatus.none`, `FriendRelationStatus.pendingIn`, `FriendRelationStatus.pendingOut`, `FriendRelationStatus.self`, `FriendRelationshipStatus.failure`, `FriendRelationshipStatus.hidden`, `FriendRelationshipStatus.initial`, `FriendRelationshipStatus.loading`, `FriendRelationshipStatus.ready`, `PublicLookupStatus.failure`, `PublicLookupStatus.initial`, `PublicLookupStatus.invalidInput`, `PublicLookupStatus.loading`, `PublicLookupStatus.success`, `ServerFailure`.
- **92. DailyGoalsScreen** — Có dữ liệu/mặc định; Loading (`daily_goals_screen.dart:121`); Rỗng (`daily_goals_screen.dart:168`).
- **93. ScheduleScreen** — Có dữ liệu/mặc định; Loading (`schedule_screen.dart:164`); Rỗng (`daily_goals_section.dart:91`); Lỗi + thử lại (`schedule_screen.dart:166`); Kéo làm mới (`schedule_screen.dart:226`). Trạng thái riêng trong code: `ScheduleFailure`, `ScheduleInitial`, `ScheduleSuccess`, `StudentLiveSessionsStatus.failure`.
- **94. SearchScreen** — Có dữ liệu/mặc định; Loading (`search_screen.dart:224`); Rỗng (`empty_result.dart:42`); Lỗi + thử lại (`search_screen.dart:205`); Kéo làm mới (`search_screen.dart:169`); Tải thêm (`search_screen.dart:319`); Hết hạn/đếm ngược (`search_screen.dart:284`). Trạng thái riêng trong code: `AuthAuthenticated`, `SearchEmpty`, `SearchFailure`, `SearchInProgress`, `SearchInitial`, `SearchSuccess`.
- **95. HelpCenterScreen** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.
- **96. SettingsScreen** — Có dữ liệu/mặc định; Loading (`settings_screen.dart:260`); Lỗi + thử lại (`settings_screen.dart:220`); Hết hạn/đếm ngược (`settings_screen.dart:310`). Trạng thái riêng trong code: `NotificationSettingsStatus.failure`.
- **97. CoinsScreen** — Có dữ liệu/mặc định; Loading (`coins_screen.dart:70`); Rỗng (`coins_screen.dart:93`); Lỗi + thử lại (`wallet_feedback.dart:6`); Kéo làm mới (`coins_screen.dart:63`); Tải thêm (`coins_screen.dart:155`); Hết hạn/đếm ngược (`wallet_feedback.dart:7`). Trạng thái riêng trong code: `NetworkFailure`, `UnauthorizedFailure`.
- **98. MyVouchersScreen** — Có dữ liệu/mặc định; Loading (`my_vouchers_screen.dart:50`); Rỗng (`my_vouchers_screen.dart:61`); Lỗi + thử lại (`wallet_feedback.dart:6`); Kéo làm mới (`my_vouchers_screen.dart:42`); Tải thêm (`my_vouchers_screen.dart:107`); Hết hạn/đếm ngược (`my_vouchers_screen.dart:77`). Trạng thái riêng trong code: `MyVoucherStatus.active`, `MyVoucherStatus.expired`, `MyVoucherStatus.inactive`, `MyVoucherStatus.unavailable`, `NetworkFailure`, `UnauthorizedFailure`.
- **99. StudentShell** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh. Trạng thái riêng trong code: `AuthAuthenticated`.
- **100. FullScreenCertificate** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.
- **101. StudentLiveRoomScope** — Có dữ liệu/mặc định; chỉ có trạng thái tĩnh.

### Giáo viên

- **102. TeacherAdvancedScreen** — Có dữ liệu/mặc định; Loading (`teacher_surface.dart:75`).
- **103. TeacherContactPickerScreen** — Có dữ liệu/mặc định; Loading (`teacher_contact_picker_screen.dart:56`); Rỗng (`teacher_contact_picker_screen.dart:107`); Lỗi + thử lại (`teacher_contact_picker_screen.dart:56`).
- **104. TeacherContestScreen** — Có dữ liệu/mặc định; Loading (`teacher_contest_detail_screen.dart:105`); Rỗng (`teacher_contest_detail_screen.dart:185`); Lỗi + thử lại (`teacher_contest_detail_screen.dart:65`).
- **105. TeacherContestsScreen** — Có dữ liệu/mặc định; Loading (`teacher_contests_screen.dart:47`); Rỗng (`teacher_contests_screen.dart:60`); Lỗi + thử lại (`teacher_contests_screen.dart:47`).
- **106. TeacherConversationScreen** — Có dữ liệu/mặc định; Loading (`teacher_conversation_screen.dart:129`); Rỗng (`teacher_conversation_screen.dart:72`); Lỗi + thử lại (`teacher_conversation_screen.dart:92`).
- **107. TeacherDiscussionsScreen** — Có dữ liệu/mặc định; Loading (`teacher_discussions_screen.dart:132`); Rỗng (`teacher_discussions_screen.dart:69`); Lỗi + thử lại (`teacher_discussions_screen.dart:49`).
- **108. TeacherDiscussionScreen** — Có dữ liệu/mặc định; Loading (`teacher_discussions_screen.dart:262`); Rỗng (`teacher_discussions_screen.dart:292`); Lỗi + thử lại (`teacher_discussions_screen.dart:262`).
- **109. TeacherLiveRoomScreen** — Có dữ liệu/mặc định; Loading (`teacher_live_tools.dart:69`); Rỗng (`teacher_live_room_screen.dart:184`); Lỗi + thử lại (`teacher_live_room_screen.dart:115`).
- **110. TeacherLiveParticipantsScreen** — Có dữ liệu/mặc định; Loading (`teacher_live_room_screen.dart:425`); Lỗi + thử lại (`teacher_live_room_screen.dart:401`).
- **111. TeacherLiveSessionsScreen** — Có dữ liệu/mặc định; Loading (`teacher_live_sessions_screen.dart:45`); Rỗng (`teacher_live_sessions_screen.dart:160`); Lỗi + thử lại (`teacher_live_sessions_screen.dart:45`).
- **112. TeacherLiveSessionScreen** — Có dữ liệu/mặc định; Loading (`teacher_live_sessions_screen.dart:350`); Lỗi + thử lại (`teacher_live_sessions_screen.dart:350`). Trạng thái riêng trong code: `AuthAuthenticated`.
- **113. TeacherMessagesScreen** — Có dữ liệu/mặc định; Loading (`teacher_messages_screen.dart:56`); Rỗng (`teacher_messages_screen.dart:58`); Lỗi + thử lại (`teacher_messages_screen.dart:56`).
- **114. TeacherVideoUploadScreen** — Có dữ liệu/mặc định; Loading (`teacher_video_upload_screen.dart:72`); Rỗng (`teacher_video_upload_screen.dart:242`); Lỗi + thử lại (`teacher_video_upload_screen.dart:54`).
- **115. TeacherClassScreen** — Có dữ liệu/mặc định; Loading (`teacher_class_screen.dart:55`); Rỗng (`teacher_class_elements.dart:56`); Lỗi + thử lại (`teacher_class_screen.dart:55`).
- **116. TeacherClassesScreen** — Có dữ liệu/mặc định; Loading (`teacher_classes_screen.dart:159`); Rỗng (`teacher_classes_screen.dart:178`); Lỗi + thử lại (`teacher_classes_screen.dart:152`); Kéo làm mới (`teacher_classes_screen.dart:168`).
- **117. TeacherAssignmentScreen** — Có dữ liệu/mặc định; Loading (`teacher_assignment_screen.dart:181`); Rỗng (`teacher_assignment_screen.dart:86`); Lỗi + thử lại (`teacher_assignment_screen.dart:181`). Trạng thái riêng trong code: `StateError`.
- **118. TeacherClassPeopleScreen** — Có dữ liệu/mặc định; Loading (`teacher_class_tools_screen.dart:208`); Rỗng (`teacher_class_tools_screen.dart:161`); Lỗi + thử lại (`teacher_class_tools_screen.dart:208`). Trạng thái riêng trong code: `StateError`.
- **119. TeacherClassToolsScreen** — Có dữ liệu/mặc định; Loading (`teacher_class_tools_screen.dart:26`); Lỗi + thử lại (`teacher_class_tools_screen.dart:26`).
- **120. TeacherGradeColumnsScreen** — Có dữ liệu/mặc định; Loading (`teacher_grade_columns_screen.dart:181`); Rỗng (`teacher_grade_columns_screen.dart:187`); Lỗi + thử lại (`teacher_grade_columns_screen.dart:151`). Trạng thái riêng trong code: `StateError`.
- **121. TeacherGradebookScreen** — Có dữ liệu/mặc định; Loading (`teacher_gradebook_screen.dart:216`); Rỗng (`teacher_gradebook_screen.dart:278`); Lỗi + thử lại (`teacher_gradebook_screen.dart:118`); Validation form (`grade_student_row.dart:96`). Trạng thái riêng trong code: `StateError`.
- **122. TeacherCourseDetailScreen** — Có dữ liệu/mặc định; Loading (`course_detail_screen.dart:157`); Rỗng (`course_detail_screen.dart:79`); Lỗi + thử lại (`course_detail_screen.dart:33`); Đang gửi/lưu (`course_detail_screen.dart:32`).
- **123. TeacherCourseOutlineScreen** — Có dữ liệu/mặc định; Loading (`course_outline_screen.dart:178`); Rỗng (`course_outline_screen.dart:255`); Lỗi + thử lại (`course_outline_screen.dart:34`); Đang gửi/lưu (`course_outline_screen.dart:33`).
- **124. TeacherExerciseEditorScreen** — Có dữ liệu/mặc định; Loading (`exercise_editor_screen.dart:115`); Rỗng (`exercise_editor_screen.dart:166`); Lỗi + thử lại (`exercise_editor_screen.dart:27`); Đang gửi/lưu (`exercise_editor_screen.dart:26`).
- **125. TeacherLessonContentsScreen** — Có dữ liệu/mặc định; Loading (`lesson_contents_screen.dart:92`); Rỗng (`lesson_contents_screen.dart:111`); Lỗi + thử lại (`lesson_contents_screen.dart:34`); Đang gửi/lưu (`lesson_contents_screen.dart:33`).
- **126. TeacherQuizEditorScreen** — Có dữ liệu/mặc định; Loading (`quiz_editor_screen.dart:112`); Rỗng (`quiz_editor_screen.dart:144`); Lỗi + thử lại (`quiz_editor_screen.dart:29`); Đang gửi/lưu (`quiz_editor_screen.dart:30`).
- **127. TeacherCoursesScreen** — Có dữ liệu/mặc định; Loading (`teacher_courses_screen.dart:225`); Rỗng (`teacher_courses_screen.dart:227`); Lỗi + thử lại (`teacher_courses_screen.dart:62`).
- **128. TeacherEarningsScreen** — Có dữ liệu/mặc định; Loading (`teacher_earnings_screen.dart:139`); Rỗng (`teacher_earnings_screen.dart:141`); Lỗi + thử lại (`teacher_earnings_screen.dart:139`). Trạng thái riêng trong code: `StateError`.
- **129. TeacherHomeScreen** — Có dữ liệu/mặc định; Loading (`teacher_home_screen.dart:143`); Rỗng (`teacher_home_screen.dart:105`); Lỗi + thử lại (`teacher_home_screen.dart:143`); Đang gửi/lưu (`teacher_home_screen.dart:231`).
- **130. TeacherApplicantScreen** — Có dữ liệu/mặc định; Loading (`teacher_applicant_screen.dart:86`); Rỗng (`teacher_applicant_screen.dart:108`); Lỗi + thử lại (`teacher_applicant_screen.dart:23`); Đang gửi/lưu (`teacher_applicant_screen.dart:22`). Trạng thái riêng trong code: `AuthAuthenticated`, `ProfileFailure`, `ProfileLoaded`, `ProfileLoading`, `ProfileSwitchFailure`, `ProfileSwitched`, `ProfileSwitching`.
- **131. TeacherProfessionalScreen** — Có dữ liệu/mặc định; Rỗng (`teacher_professional_screen.dart:77`); Lỗi + thử lại (`teacher_professional_screen.dart:34`); Validation form (`teacher_professional_screen.dart:68`); Đang gửi/lưu (`teacher_professional_screen.dart:33`).
- **132. TeacherProfileScreen** — Có dữ liệu/mặc định; Loading (`shared_account_content.dart:30`); Lỗi + thử lại (`shared_account_content.dart:91`); Kéo làm mới (`shared_account_content.dart:112`). Trạng thái riêng trong code: `AuthAuthenticated`, `ProfileFailure`, `ProfileLoaded`, `ProfileLoading`, `ProfileSwitchFailure`, `ProfileSwitched`, `ProfileSwitching`.
- **133. TeacherRemindersScreen** — Có dữ liệu/mặc định; Loading (`teacher_reminders_screen.dart:45`); Rỗng (`teacher_reminders_screen.dart:52`); Lỗi + thử lại (`teacher_reminders_screen.dart:16`); Đang gửi/lưu (`teacher_reminders_screen.dart:15`).
- **134. TeacherAttendanceScreen** — Có dữ liệu/mặc định; Loading (`teacher_attendance_screen.dart:296`); Rỗng (`teacher_attendance_screen.dart:360`); Lỗi + thử lại (`teacher_attendance_screen.dart:38`); Đang gửi/lưu (`teacher_attendance_screen.dart:37`).
- **135. TeacherScheduleScreen** — Có dữ liệu/mặc định; Loading (`teacher_schedule_screen.dart:239`); Rỗng (`teacher_schedule_screen.dart:435`); Lỗi + thử lại (`teacher_schedule_screen.dart:232`); Kéo làm mới (`teacher_schedule_screen.dart:254`).
- **136. TeacherSessionScreen** — Có dữ liệu/mặc định; Loading (`teacher_session_screen.dart:120`); Rỗng (`teacher_session_screen.dart:230`); Lỗi + thử lại (`teacher_session_screen.dart:36`); Kéo làm mới (`teacher_session_screen.dart:128`); Đang gửi/lưu (`teacher_session_screen.dart:35`).
- **137. TeacherShell** — Có dữ liệu/mặc định; Loading (`teacher_shell.dart:186`); Lỗi + thử lại (`teacher_shell.dart:175`). Trạng thái riêng trong code: `AuthAuthenticated`.
- **138. TeacherContestEditor** — Có dữ liệu/mặc định; Loading (`teacher_contest_editor.dart:166`); Lỗi + thử lại (`teacher_contest_editor.dart:127`); Validation form (`teacher_contest_editor.dart:81`).
- **139. TeacherScheduleEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`teacher_schedule_editor.dart:42`); Validation form (`teacher_schedule_editor.dart:125`); Đang gửi/lưu (`teacher_schedule_editor.dart:41`).
- **140. TeacherClassEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`teacher_class_editor.dart:22`); Validation form (`teacher_class_editor.dart:44`); Đang gửi/lưu (`teacher_class_editor.dart:21`).
- **141. TeacherAssignmentDetail** — Có dữ liệu/mặc định; Loading (`teacher_assignment_detail.dart:65`); Rỗng (`assignment_format.dart:7`); Lỗi + thử lại (`teacher_assignment_detail.dart:47`). Trạng thái riêng trong code: `StateError`.
- **142. TeacherAssignmentRecords** — Có dữ liệu/mặc định; Loading (`teacher_assignment_records.dart:81`); Rỗng (`teacher_assignment_records.dart:93`); Lỗi + thử lại (`teacher_assignment_records.dart:81`). Trạng thái riêng trong code: `StateError`.
- **143. TeacherFinalGrades** — Có dữ liệu/mặc định; Loading (`final_grades.dart:58`); Rỗng (`final_grades.dart:85`); Lỗi + thử lại (`final_grades.dart:43`). Trạng thái riêng trong code: `StateError`.
- **144. CourseTagPicker** — Có dữ liệu/mặc định; Loading (`course_tag_picker.dart:59`); Rỗng (`course_tag_picker.dart:78`); Lỗi + thử lại (`course_tag_picker.dart:59`).
- **145. CourseMetadataEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`course_metadata_editor.dart:194`); Validation form (`course_metadata_editor.dart:134`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **146. TeacherQuizSettings** — Có dữ liệu/mặc định; Lỗi + thử lại (`course_form_widgets.dart:30`); Validation form (`quiz_settings.dart:57`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **147. OutlineItemEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`course_form_widgets.dart:30`); Validation form (`outline_item_editor.dart:61`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **148. TeacherTestcaseEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`course_form_widgets.dart:30`); Validation form (`testcase_editor.dart:75`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **149. TeacherQuestionEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`question_editor.dart:183`); Validation form (`question_editor.dart:133`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **150. TeacherExerciseSettings** — Có dữ liệu/mặc định; Lỗi + thử lại (`course_form_widgets.dart:30`); Validation form (`exercise_settings.dart:68`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **151. TeacherContentResourcePicker** — Có dữ liệu/mặc định; Loading (`content_resource_picker.dart:34`); Rỗng (`content_resource_picker.dart:51`); Lỗi + thử lại (`content_resource_picker.dart:34`).
- **152. TeacherLessonContentEditor** — Có dữ liệu/mặc định; Lỗi + thử lại (`lesson_content_editor.dart:209`); Validation form (`lesson_content_editor.dart:129`); Đang gửi/lưu (`course_form_widgets.dart:27`).
- **153. CourseEnrollments** — Có dữ liệu/mặc định; Loading (`course_enrollments.dart:25`); Rỗng (`course_enrollments.dart:40`); Lỗi + thử lại (`course_enrollments.dart:25`).
- **154. TeacherWalletHistory** — Có dữ liệu/mặc định; Loading (`teacher_wallet_history.dart:77`); Rỗng (`teacher_wallet_history.dart:98`); Lỗi + thử lại (`teacher_wallet_history.dart:77`).

### Dùng chung

- **155. ChatImageViewerPage** — Có dữ liệu/mặc định; Loading (`chat_attachments.dart:361`); Lỗi + thử lại (`chat_attachments.dart:362`).

## 3. Thành phần nổi

Cột "Kích hoạt" là hàm hoặc callback chứa lời gọi. Cột "Nội dung gần nhất" là chuỗi tiếng Việt đầu tiên tìm thấy sau lời gọi, chỉ để nhận diện; `—` là nội dung động hoặc không trích được. Một thành phần có thể thuộc nhiều màn khi nằm trong widget dùng chung.

### 3.1 Dialog, bottom sheet, picker, menu, popup xác nhận

| Xong | Loại | Vị trí | Màn | Kích hoạt | Nội dung gần nhất |
|---|---|---|---|---|---|
| ☐ | showDialog | `auth/security_screen.dart:270` | SecurityScreen | _showLogoutAllDialog() | Đăng xuất tất cả thiết bị |
| ☐ | showDialog | `auth/security_screen.dart:298` | SecurityScreen | _showUnlinkDialog() | Hủy liên kết {provider} |
| ☐ | showDatePicker | `auth/edit_profile_screen.dart:201` | EditProfileScreen | _selectDate() | — |
| ☐ | showModalBottomSheet | `auth/edit_profile_screen.dart:233` | EditProfileScreen | _pickAndUploadImage() | Chụp ảnh |
| ☐ | showModalBottomSheet | `student/settings/settings_screen.dart:383` | SettingsScreen | _pick() | — |
| ☐ | showDialog | `student/home/home_screen.dart:455` | HomeScreen | _handleClassCourseNavigation() | Thêm |
| ☐ | showDialog | `student/schedule/schedule_screen.dart:352` | ScheduleScreen | _handleClassCourseNavigation() | Thêm |
| ☐ | showModalBottomSheet | `student/messages/conversations_screen.dart:58` | ConversationsScreen | _showActions() | Bỏ ghim |
| ☐ | showModalBottomSheet | `student/messages/conversation_chat_screen.dart:138` | ConversationChatScreen | _pickAttachments() | Ảnh |
| ☐ | showModalBottomSheet | `student/messages/conversation_chat_screen.dart:276` | ConversationChatScreen | _showActions() | Sao chép |
| ☐ | showModalBottomSheet | `student/messages/conversation_chat_screen.dart:344` | ConversationChatScreen | _showFailedActions() | Gửi lại |
| ☐ | showDialog | `student/messages/conversation_chat_screen.dart:373` | ConversationChatScreen | _confirmDelete() | Xoá tin nhắn? |
| ☐ | showModalBottomSheet | `student/achievement/all_achievements_screen.dart:393` | AllAchievementsScreen | _showFilterSheet() | — |
| ☐ | showModalBottomSheet | `student/achievement/all_achievements_screen.dart:403` | AllAchievementsScreen | _showBadgeDetail() | — |
| ☐ | showModalBottomSheet | `student/achievement/all_certificates_screen.dart:306` | AllCertificatesScreen | _showFilterSheet() | — |
| ☐ | showDialog | `student/achievement/widgets/badge_item.dart:110` | AchievementScreen | _showBadgeDetail() | Tất cả |
| ☐ | showModalBottomSheet | `student/achievement/widgets/certificate_top_bar.dart:65` | CertificateDetailScreen | _showMoreOptions() | Tất cả |
| ☐ | showDiscussionComposeSheet | `student/discussions/discussion_forum_screen.dart:23` | DiscussionForumScreen | onPressed | Tạo bài viết |
| ☐ | showDialog | `student/discussions/discussion_detail_screen.dart:35` | DiscussionDetailScreen | _confirmDelete() | Xoá bài viết này? |
| ☐ | showDiscussionComposeSheet | `student/discussions/lesson_qna_section.dart:25` | LessonDetailScreen | onPressed | Đặt câu hỏi |
| ☐ | showModalBottomSheet | `student/discussions/discussion_compose_sheet.dart:16` | DiscussionForumScreen, LessonDetailScreen | showDiscussionComposeSheet() | Đã đăng |
| ☐ | showModalBottomSheet | `student/notification/notification_navigation.dart:62` | NotificationScreen | showNotificationContent() | — |
| ☐ | PopupMenuButton | `student/learning/all_courses_screen.dart:230` | AllCoursesScreen | onRefresh | — |
| ☐ | PopupMenuButton | `student/learning/explore_courses_screen.dart:500` | ExploreCoursesScreen | _buildFilterAndSortBar() | — |
| ☐ | showDialog | `student/learning/lesson_detail/lesson_detail_screen.dart:93` | LessonDetailScreen | _showCourseCompletedDialog() | Chúc mừng! |
| ☐ | showDialog | `student/learning/lesson_detail/lesson_detail_screen.dart:183` | LessonDetailScreen | _showSkipVideoDialog() | Chưa xem hết video |
| ☐ | showDialog | `student/learning/lesson_detail/lesson_detail_screen.dart:209` | LessonDetailScreen | _showSkipQuizDialog() | Chưa hoàn thành bài tập |
| ☐ | showModalBottomSheet | `student/learning/lesson_detail/widgets/lesson_exercise_section.dart:578` | LessonDetailScreen | _showAttempts() | Chính thức |
| ☐ | showDialog | `student/learning/lesson_detail/widgets/lesson_notes_section.dart:429` | LessonDetailScreen | _confirmDelete() | Xoá ghi chú này? |
| ☐ | showDialog | `student/learning/course_detail/widgets/course_reviews_tab.dart:71` | CourseDetailScreen | _confirmDelete() | Xoá đánh giá của bạn? |
| ☐ | showQuestionPaletteBottomSheet | `student/learning/widgets/quiz/quiz_content.dart:70` | QuizScreen | onOpenPalette | Thêm |
| ☐ | showQuestionPaletteBottomSheet | `student/learning/widgets/quiz/quiz_content.dart:153` | QuizScreen | onOpenPalette | Thêm |
| ☐ | showDialog | `student/learning/widgets/quiz/quiz_header.dart:210` | QuizScreen | _showExitDialog() | Thoát bài kiểm tra? |
| ☐ | showDialog | `student/learning/widgets/quiz/quiz_bottom_bar.dart:25` | QuizScreen | _confirmSubmit() | Xác nhận nộp bài |
| ☐ | showQuestionPaletteBottomSheet | `student/learning/widgets/quiz/quiz_progress.dart:25` | không rõ | _openPalette() | — |
| ☐ | showModalBottomSheet | `student/learning/widgets/quiz/quiz_progress.dart:129` | QuizScreen | showQuestionPaletteBottomSheet() | — |
| ☐ | showDialog | `student/family/family_link_screen.dart:444` | FamilyLinkScreen | _confirmUnlink() | Hủy liên kết? |
| ☐ | PopupMenuButton | `student/groups/group_members_screen.dart:158` | GroupMembersScreen | _memberTile() | Thao tác thành viên |
| ☐ | showDialog | `student/groups/group_members_screen.dart:199` | GroupMembersScreen | _onAction() | Chọn vai |
| ☐ | showDialog | `student/groups/group_detail_screen.dart:134` | GroupDetailScreen | _delete() | Sửa thông tin nhóm |
| ☐ | PopupMenuButton | `student/groups/group_detail_screen.dart:175` | GroupDetailScreen | build() | Quản lý nhóm |
| ☐ | showDialog | `student/groups/group_invite_screen.dart:44` | GroupInviteScreen | _showResult() | Kết quả mời |
| ☐ | showDialog | `student/groups/group_widgets.dart:106` | GroupBannedScreen, GroupDetailScreen, GroupMembersScreen, GroupRequestsScreen | confirmGroupAction() | — |
| ☐ | showDialog | `student/live/student_live_room_screen.dart:56` | StudentLiveRoomScreen | _onKicked() | Bạn đã rời buổi học |
| ☐ | showDialog | `student/wallet/coins_screen.dart:23` | CoinsScreen | _redeem() | Đổi quà |
| ☐ | showModalBottomSheet | `student/portfolio/portfolio_screen.dart:240` | PortfolioScreen | _showAddSectionSheet() | Tất cả |
| ☐ | showDialog | `student/portfolio/portfolio_screen.dart:307` | PortfolioScreen | _showAddProjectDialog() | Thêm |
| ☐ | showDialog | `student/portfolio/portfolio_screen.dart:316` | PortfolioScreen | _showAddSkillDialog() | Thêm |
| ☐ | showDialog | `student/portfolio/portfolio_screen.dart:324` | PortfolioScreen | _showAddExperienceDialog() | Thêm |
| ☐ | showDialog | `student/portfolio/portfolio_screen.dart:333` | PortfolioScreen | _showEditProfileDialog() | — |
| ☐ | showDialog | `student/portfolio/portfolio_screen.dart:343` | PortfolioScreen | _showLayoutEditor() | Tất cả |
| ☐ | showModalBottomSheet | `student/portfolio/portfolio_screen.dart:363` | PortfolioScreen | _showMoreMenu() | Tất cả |
| ☐ | showModalBottomSheet | `student/portfolio/portfolio_screen.dart:445` | PortfolioScreen | _showVisibilitySettings() | Tất cả |
| ☐ | PopupMenuButton | `student/friends/friends_screen.dart:476` | FriendsScreen | build() | Tuỳ chọn khác |
| ☐ | PopupMenuButton | `student/friends/friend_relationship_button.dart:191` | FriendsScreen, PublicProfileScreen | _unfriend() | Tuỳ chọn khác |
| ☐ | showDialog | `student/friends/friend_widgets.dart:67` | FriendsScreen, PublicProfileScreen | _confirm() | Hủy |
| ☐ | showDialog | `student/contests/student_contest_play_screen.dart:159` | StudentContestPlayScreen | _confirmLeave() | Rời màn làm bài? |
| ☐ | showDialog | `student/contests/student_contest_play_screen.dart:361` | StudentContestPlayScreen | _confirmSubmit() | Nộp bài thi? |
| ☐ | showModalBottomSheet | `parent/home/widgets/parent_no_child_view.dart:44` | ParentHomeScreen, ParentLearningScreen, ParentPaymentScreen, ParentScheduleScreen | _showSupportDialog() | Tất cả |
| ☐ | showDialog | `parent/absence/child_absence_screen.dart:248` | ChildAbsenceScreen | _confirmCancel() | Huỷ đơn xin phép? |
| ☐ | PopupMenuButton | `parent/schedule/parent_session_detail_screen.dart:204` | ParentSessionDetailScreen | _buildAppBar() | {label} (Chưa khả dụng) |
| ☐ | showQuizAnswersSheet | `parent/schedule/parent_session_detail_screen.dart:394` | ParentSessionDetailScreen | _buildAnalysisTab() | — |
| ☐ | showShareSessionSheet | `parent/schedule/parent_session_detail_screen.dart:417` | ParentSessionDetailScreen | _handleMenuAction() | — |
| ☐ | showModalBottomSheet | `parent/schedule/parent_session_detail_screen.dart:496` | ParentSessionDetailScreen | _openTeacherChatSheet() | — |
| ☐ | showModalBottomSheet | `parent/schedule/parent_session_detail_screen.dart:517` | ParentSessionDetailScreen | _openFeedbackSheet() | — |
| ☐ | showReminderActionSheet | `parent/schedule/parent_session_detail_screen.dart:529` | ParentSessionDetailScreen | _showReminderActionSheet() | — |
| ☐ | showModalBottomSheet | `parent/schedule/widgets/session_detail_dialogs.dart:13` | ParentSessionDetailScreen | showQuizAnswersSheet() | — |
| ☐ | showModalBottomSheet | `parent/schedule/widgets/session_detail_dialogs.dart:179` | ParentSessionDetailScreen | showReminderActionSheet() | — |
| ☐ | showModalBottomSheet | `parent/schedule/widgets/session_detail_dialogs.dart:637` | ParentSessionDetailScreen | showShareSessionSheet() | Tất cả |
| ☐ | showModalBottomSheet | `parent/learning/parent_learning_screen.dart:461` | ParentLearningScreen | _openClassDetail() | Chọn lớp học |
| ☐ | showModalBottomSheet | `parent/learning/insights/parent_learning_insights_screen.dart:489` | ParentLearningInsightsScreen | _handleContactTeacher() | — |
| ☐ | showModalBottomSheet | `parent/learning/insights/parent_learning_insights_screen.dart:593` | ParentLearningInsightsScreen | _showEvidenceModal() | Tất cả |
| ☐ | showModalBottomSheet | `parent/learning/progress/parent_progress_screen.dart:189` | ParentProgressScreen | _showCertificateBottomSheet() | Tất cả |
| ☐ | showModalBottomSheet | `parent/profile/widgets/logout_tile.dart:75` | ParentProfileScreen, ProfileScreen, TeacherProfileScreen | showLogoutConfirmation() | Tất cả |
| ☐ | showDialog | `parent/children/manage_children_screen.dart:342` | ManageChildrenScreen | _confirmUnlink() | Huỷ liên kết với con? |
| ☐ | showDialog | `parent/children/add_child_screen.dart:430` | AddChildScreen | _confirmCancel() | Huỷ yêu cầu liên kết? |
| ☐ | showDialog | `parent/children/widgets/pending_invitations_section.dart:243` | ManageChildrenScreen | _confirmReject() | Từ chối lời mời? |
| ☐ | showAboutDialog | `account/shared_account_content.dart:209` | ParentProfileScreen, ProfileScreen, TeacherProfileScreen | _AccountBody() | — |
| ☐ | showModalBottomSheet | `teacher/teacher_shell.dart:91` | TeacherShell | _selectWorkplace() | Tất cả |
| ☐ | PopupMenuButton | `teacher/advanced/teacher_live_tools.dart:90` | TeacherLiveRoomScreen | build() | Bỏ ghim |
| ☐ | PopupMenuButton | `teacher/advanced/teacher_live_tools.dart:332` | TeacherLiveRoomScreen | onPressed | Khóa học viên vẽ |
| ☐ | showDialog | `teacher/advanced/teacher_contest_detail_screen.dart:22` | TeacherContestScreen | action() | Xóa bản nháp? |
| ☐ | showDialog | `teacher/advanced/teacher_contest_detail_screen.dart:75` | TeacherContestScreen | editOnWeb() | Sửa trên web |
| ☐ | showDatePicker | `teacher/advanced/teacher_contest_editor.dart:51` | TeacherContestEditor | pick() | — |
| ☐ | showTimePicker | `teacher/advanced/teacher_contest_editor.dart:58` | TeacherContestEditor | pick() | Chọn bộ câu hỏi và khung thời gian đủ cho thời lượng làm bài. |
| ☐ | DialogRoute | `teacher/advanced/teacher_discussions_screen.dart:23` | TeacherDiscussionsScreen | create() | Tạo thảo luận |
| ☐ | DialogRoute | `teacher/advanced/teacher_live_sessions_screen.dart:26` | TeacherLiveSessionsScreen | create() | Tạo phòng học |
| ☐ | showDialog | `teacher/advanced/teacher_live_sessions_screen.dart:261` | TeacherLiveSessionScreen | action() | Kết thúc buổi học? |
| ☐ | showDialog | `teacher/advanced/teacher_live_room_screen.dart:362` | TeacherLiveParticipantsScreen | act() | Mời người này rời phòng? |
| ☐ | PopupMenuButton | `teacher/advanced/teacher_live_room_screen.dart:437` | TeacherLiveParticipantsScreen | onPressed | Tắt micro |
| ☐ | showModalBottomSheet | `teacher/schedule/teacher_schedule_screen.dart:76` | TeacherScheduleScreen | _filter() | Lọc theo lớp |
| ☐ | PopupMenuButton | `teacher/schedule/teacher_schedule_screen.dart:166` | TeacherScheduleScreen | onSelectionChanged | Tùy chọn lịch dạy |
| ☐ | showDialog | `teacher/schedule/teacher_attendance_screen.dart:140` | TeacherAttendanceScreen | _leave() | Điểm danh chưa lưu |
| ☐ | showDialog | `teacher/schedule/teacher_attendance_screen.dart:190` | TeacherAttendanceScreen | _markAll() | Ghi đè điểm danh đã chọn? |
| ☐ | showDialog | `teacher/schedule/teacher_attendance_screen.dart:230` | TeacherAttendanceScreen | _editNote() | Ghi chú · {name} |
| ☐ | showDialog | `teacher/schedule/teacher_session_screen.dart:63` | TeacherSessionScreen | _cancel() | Hủy buổi học? |
| ☐ | showDatePicker | `teacher/schedule/teacher_schedule_editor.dart:89` | TeacherScheduleEditor | _pickDate() | — |
| ☐ | showTimePicker | `teacher/schedule/teacher_schedule_editor.dart:108` | TeacherScheduleEditor | _pickTime() | Kiểm tra giờ kết thúc và khoảng ngày. |
| ☐ | showDialog | `teacher/schedule/teacher_schedule_editor.dart:204` | TeacherScheduleEditor | _discard() | Lịch chưa lưu |
| ☐ | showDialog | `teacher/classes/teacher_class_editor.dart:93` | TeacherClassEditor | _leave() | Thông tin lớp chưa lưu |
| ☐ | showDialog | `teacher/classes/teacher_class_screen.dart:228` | TeacherClassScreen | _deleteSchedule() | Xóa lịch lặp? |
| ☐ | DialogRoute | `teacher/classes/tools/tool_form.dart:35` | TeacherAssignmentScreen, TeacherClassPeopleScreen, TeacherGradeColumnsScreen, TeacherGradebookScreen +4 | Function() | — |
| ☐ | showDatePicker | `teacher/classes/tools/tool_form.dart:78` | TeacherAssignmentScreen, TeacherClassPeopleScreen, TeacherGradeColumnsScreen, TeacherGradebookScreen +4 | Function() | — |
| ☐ | showTimePicker | `teacher/classes/tools/tool_form.dart:87` | TeacherAssignmentScreen, TeacherClassPeopleScreen, TeacherGradeColumnsScreen, TeacherGradebookScreen +4 | Function() | — |
| ☐ | showDialog | `teacher/classes/tools/tool_form.dart:201` | TeacherClassPeopleScreen, TeacherGradeColumnsScreen, TeacherGradebookScreen, TeacherEarningsScreen +4 | teacherToolConfirm() | Xác nhận |
| ☐ | showDialog | `teacher/classes/tools/teacher_assignment_records.dart:124` | TeacherAssignmentRecords | onTap | Bài nộp · Chỉ đọc |
| ☐ | showDialog | `teacher/classes/tools/teacher_class_tools_screen.dart:153` | TeacherClassPeopleScreen | add() | Chọn người phù hợp |
| ☐ | PopupMenuButton | `teacher/classes/tools/teacher_grade_columns_screen.dart:206` | TeacherGradeColumnsScreen | onPressed | Thao tác cột {name} |
| ☐ | PopupMenuButton | `teacher/classes/widgets/teacher_class_schedules_panel.dart:110` | TeacherClassScreen | onPressed | Thao tác lịch dạy |
| ☐ | showDialog | `teacher/courses/course_form_widgets.dart:190` | TeacherCourseDetailScreen, TeacherCourseOutlineScreen, TeacherExerciseEditorScreen, TeacherLessonContentsScreen +8 | courseConfirm() | Hủy |
| ☐ | showDialog | `teacher/courses/course_detail_screen.dart:70` | TeacherCourseDetailScreen | _performReview() | Giáo trình chưa sẵn sàng |
| ☐ | PopupMenuButton | `teacher/courses/course_outline_screen.dart:133` | TeacherCourseOutlineScreen | _controls() | Thao tác |
| ☐ | showDialog | `teacher/courses/lesson_contents_screen.dart:130` | TeacherLessonContentsScreen | onTap | Bài đọc |
| ☐ | PopupMenuButton | `teacher/courses/lesson_contents_screen.dart:145` | TeacherLessonContentsScreen | onTap | Thao tác nội dung |
| ☐ | showDatePicker | `teacher/courses/course_metadata_editor.dart:57` | CourseMetadataEditor | _pickDiscountEnd() | — |
| ☐ | showTimePicker | `teacher/courses/course_metadata_editor.dart:64` | CourseMetadataEditor | _pickDiscountEnd() | — |
| ☐ | PopupMenuButton | `teacher/courses/teacher_courses_screen.dart:91` | TeacherCoursesScreen | onPressed | Quản lý giảng dạy |
| ☐ | PopupMenuButton | `teacher/courses/quiz_editor_screen.dart:162` | TeacherQuizEditorScreen | onRetry | Thao tác câu hỏi |
| ☐ | showDialog | `teacher/profile/teacher_professional_screen.dart:109` | TeacherProfessionalScreen | _leave() | Hồ sơ chưa lưu |
| ☐ | showDialog | `teacher/earnings/teacher_wallet_history.dart:125` | TeacherWalletHistory | onTap | Chi tiết |
| ☐ | showModalBottomSheet | `lib/widgets/filter_sheet.dart:30` | AllAchievementsScreen, AllCertificatesScreen | show() | — |
| ☐ | showModalBottomSheet | `lib/widgets/bottom_sheet_dialog.dart:13` | không rõ | showBottomSheetDialog() | — |

### 3.2 Snackbar / toast

| Xong | Loại | Vị trí | Màn | Kích hoạt | Nội dung gần nhất |
|---|---|---|---|---|---|
| ☐ | showSnackBar | `auth/security_screen.dart:202` | SecurityScreen | _handleStateChange() | Đổi mật khẩu thành công |
| ☐ | showSnackBar | `auth/security_screen.dart:207` | SecurityScreen | _handleStateChange() | Đã đăng xuất tất cả thiết bị |
| ☐ | showSnackBar | `auth/security_screen.dart:211` | SecurityScreen | _handleStateChange() | Đã hủy liên kết {provider} |
| ☐ | showSnackBar | `auth/security_screen.dart:218` | SecurityScreen | _handleStateChange() | — |
| ☐ | showSnackBar | `auth/security_screen.dart:328` | SecurityScreen | _linkAccount() | Liên kết {provider} chỉ khả dụng trên môi trường production |
| ☐ | showSnackBar | `auth/security_screen.dart:350` | SecurityScreen | _linkAccount() | Không thể liên kết với {provider} |
| ☐ | showSnackBar | `auth/add_profile_screen.dart:75` | AddProfileScreen | _addRole() | Đã thêm vai trò {role} |
| ☐ | showSnackBar | `auth/add_profile_screen.dart:90` | AddProfileScreen | _addRole() | Lỗi: Không thể thêm vai trò |
| ☐ | showSnackBar | `auth/forgot_password_otp_screen.dart:54` | ForgotPasswordOtpScreen | _onVerify() | Mã OTP không hợp lệ |
| ☐ | showSnackBar | `auth/forgot_password_otp_screen.dart:99` | ForgotPasswordOtpScreen | listener (bloc đổi trạng thái) | Gửi lại mã |
| ☐ | showSnackBar | `auth/forgot_password_otp_screen.dart:104` | ForgotPasswordOtpScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/register_form_screen.dart:78` | RegisterFormScreen | _onSubmit() | Vui lòng quay lại chọn vai trò |
| ☐ | showSnackBar | `auth/register_form_screen.dart:154` | RegisterFormScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/register_otp_screen.dart:88` | RegisterOtpScreen | listener (bloc đổi trạng thái) | Đăng ký |
| ☐ | showSnackBar | `auth/register_otp_screen.dart:97` | RegisterOtpScreen | listener (bloc đổi trạng thái) | Gửi lại mã |
| ☐ | showSnackBar | `auth/register_otp_screen.dart:102` | RegisterOtpScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/change_password_screen.dart:64` | ChangePasswordScreen | listener (bloc đổi trạng thái) | Đổi mật khẩu |
| ☐ | showSnackBar | `auth/change_password_screen.dart:73` | ChangePasswordScreen | listener (bloc đổi trạng thái) | Lỗi |
| ☐ | showSnackBar | `auth/change_password_screen.dart:296` | ChangePasswordScreen | _changePassword() | Trường này là bắt buộc |
| ☐ | showSnackBar | `auth/login_screen.dart:127` | LoginScreen | listener (bloc đổi trạng thái) | Vai trò tổ chức chưa được hỗ trợ trên ứng dụng di động. Vui lòng dùng phiên bản web hoặc đăng nhập lại để chọn vai trò khác. |
| ☐ | showSnackBar | `auth/login_screen.dart:133` | LoginScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/login_screen.dart:324` | LoginScreen | _loginWithOAuth() | Đăng nhập bằng {provider} chỉ khả dụng trên môi trường production |
| ☐ | showSnackBar | `auth/login_screen.dart:347` | LoginScreen | _loginWithOAuth() | Không thể đăng nhập bằng {provider} |
| ☐ | showSnackBar | `auth/forgot_password_screen.dart:92` | ForgotPasswordScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/reset_password_screen.dart:102` | ResetPasswordScreen | listener (bloc đổi trạng thái) | Đặt lại mật khẩu |
| ☐ | showSnackBar | `auth/reset_password_screen.dart:111` | ResetPasswordScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `auth/edit_profile_screen.dart:118` | EditProfileScreen | listener (bloc đổi trạng thái) | Cập nhật thành công |
| ☐ | showSnackBar | `auth/edit_profile_screen.dart:128` | EditProfileScreen | listener (bloc đổi trạng thái) | Lỗi |
| ☐ | showSnackBar | `auth/role_registration_screen.dart:70` | RoleRegistrationScreen | _onStateChanged() | Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để chọn vai trò. |
| ☐ | showSnackBar | `auth/role_registration_screen.dart:75` | RoleRegistrationScreen | _onStateChanged() | — |
| ☐ | showSnackBar | `auth/login_role_picker_screen.dart:86` | LoginRolePickerScreen | listener (bloc đổi trạng thái) | Vai trò tổ chức chưa được hỗ trợ trên ứng dụng di động. Vui lòng dùng phiên bản web hoặc đăng nhập lại để chọn vai trò khác. |
| ☐ | showSnackBar | `auth/login_role_picker_screen.dart:95` | LoginRolePickerScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `student/settings/settings_screen.dart:216` | SettingsScreen | listener (bloc đổi trạng thái) | Không lưu được cài đặt thông báo, đã khôi phục giá trị cũ. |
| ☐ | showSnackBar | `student/settings/help_center_screen.dart:124` | HelpCenterScreen | _launchEmail() | Không mở được ứng dụng email. Vui lòng gửi thư tới {email}. |
| ☐ | showSnackBar | `student/home/home_screen.dart:430` | HomeScreen | _onScheduleItemTap() | Mở: {title} |
| ☐ | showSnackBar | `student/home/home_screen.dart:482` | HomeScreen | _handleClassCourseNavigation() | Không tìm thấy khóa học |
| ☐ | showSnackBar | `student/schedule/schedule_screen.dart:378` | ScheduleScreen | _handleClassCourseNavigation() | Khóa học của lớp này hiện không còn khả dụng |
| ☐ | showSnackBar | `student/messages/conversations_screen.dart:107` | ConversationsScreen | listener (bloc đổi trạng thái) | Tìm cuộc trò chuyện, tin nhắn |
| ☐ | showSnackBar | `student/messages/open_messages.dart:122` | PublicProfileScreen | openDirectConversation() | — |
| ☐ | showSnackBar | `student/messages/conversation_chat_screen.dart:266` | ConversationChatScreen | _snack() | — |
| ☐ | showSnackBar | `student/achievement/certificate_detail_screen.dart:58` | CertificateDetailScreen | _onPdfResult() | — |
| ☐ | showSnackBar | `student/achievement/widgets/certificate_actions.dart:116` | CertificateDetailScreen | certificatePdfAction() | File PDF chứng chỉ đang được chuẩn bị, vui lòng thử lại sau ít phút |
| ☐ | showSnackBar | `student/achievement/widgets/certificate_links.dart:104` | AllCertificatesScreen, CertificateDetailScreen | copyShareText() | Không mở được liên kết |
| ☐ | showSnackBar | `student/achievement/widgets/certificate_links.dart:123` | AllCertificatesScreen, CertificateDetailScreen | open() | Không mở được liên kết |
| ☐ | showSnackBar | `student/bookmark/widgets/bookmark_view.dart:35` | BookmarkScreen | listener (bloc đổi trạng thái) | Thêm |
| ☐ | showSnackBar | `student/discussions/discussion_detail_screen.dart:66` | DiscussionDetailScreen | _showSnack() | Thảo luận |
| ☐ | showSnackBar | `student/discussions/discussion_compose_sheet.dart:26` | DiscussionForumScreen, LessonDetailScreen | showDiscussionComposeSheet() | Đã đăng |
| ☐ | showSnackBar | `student/notification/widgets/notification_view.dart:78` | NotificationScreen | listener (bloc đổi trạng thái) | Thêm |
| ☐ | showSnackBar | `student/learning/learning_screen.dart:111` | LearningScreen | listener (bloc đổi trạng thái) | Không thể làm mới. Đang hiển thị dữ liệu đã tải trước đó. |
| ☐ | showSnackBar | `student/learning/explore_courses_screen.dart:168` | ExploreCoursesScreen | listener (bloc đổi trạng thái) | Khám phá khóa học |
| ☐ | showSnackBar | `student/learning/quiz_result_screen.dart:154` | QuizResultScreen | _shareTranscript() | Đã tạo bản chụp bảng điểm học thuật để chia sẻ! |
| ☐ | showSnackBar | `student/learning/lesson_detail/lesson_detail_screen.dart:267` | LessonDetailScreen | listener (bloc đổi trạng thái) | Bài học chưa hoàn thành. Hãy xem đủ video và hoàn thành các bài kiểm tra theo yêu cầu của khóa học. |
| ☐ | showSnackBar | `student/learning/lesson_detail/lesson_detail_screen.dart:277` | LessonDetailScreen | listener (bloc đổi trạng thái) | Bài học chưa hoàn thành. Hãy xem đủ video và hoàn thành các bài kiểm tra theo yêu cầu của khóa học. |
| ☐ | showSnackBar | `student/learning/lesson_detail/widgets/lesson_notes_section.dart:106` | LessonDetailScreen | _onAction() | — |
| ☐ | showSnackBar | `student/learning/lesson_detail/widgets/lesson_notes_section.dart:540` | LessonDetailScreen | onPressed | Đã sao chép ghi chú vào bộ nhớ tạm |
| ☐ | showSnackBar | `student/learning/lesson_detail/widgets/lesson_bookmark_button.dart:27` | LessonDetailScreen | listener (bloc đổi trạng thái) | Lưu khóa học |
| ☐ | showSnackBar | `student/learning/course_detail/course_detail_screen.dart:83` | CourseDetailScreen | _navigateToLesson() | Bạn cần hoàn thành bài học trước để mở khoá bài này |
| ☐ | showSnackBar | `student/learning/course_detail/course_detail_screen.dart:246` | CourseDetailScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `student/learning/course_detail/course_detail_screen.dart:264` | CourseDetailScreen | listener (bloc đổi trạng thái) | Không tìm thấy ghi danh hợp lệ để cấp chứng chỉ. |
| ☐ | showSnackBar | `student/learning/course_detail/course_detail_screen.dart:426` | CourseDetailScreen | _buildAccessCard() | Thêm |
| ☐ | showSnackBar | `student/learning/course_detail/course_detail_screen.dart:499` | CourseDetailScreen | _buildContent() | Chia sẻ khóa học chưa khả dụng trên ứng dụng |
| ☐ | showSnackBar | `student/learning/course_detail/widgets/course_reviews_tab.dart:66` | CourseDetailScreen | _onAction() | Xoá đánh giá của bạn? |
| ☐ | showSnackBar | `student/learning/widgets/open_lesson_certificate.dart:15` | LessonDetailScreen | openLessonCertificate() | Không xác định được khóa học. Hãy mở chứng chỉ từ trang khóa học. |
| ☐ | showSnackBar | `student/learning/widgets/open_lesson_certificate.dart:37` | LessonDetailScreen | openLessonCertificate() | Lỗi cấp chứng chỉ: {error} |
| ☐ | showSnackBar | `student/family/family_link_screen.dart:46` | FamilyLinkScreen | listener (bloc đổi trạng thái) | Không thể tải dữ liệu liên kết gia đình. |
| ☐ | showSnackBar | `student/groups/group_widgets.dart:40` | GroupBannedScreen, GroupDetailScreen, GroupFormScreen, GroupInviteScreen +2 | showGroupSnack() | — |
| ☐ | showSnackBar | `student/ai/ai_assistant_screen.dart:32` | AiAssistantScreen | _submit() | Câu hỏi phải từ 1 đến 4000 ký tự. |
| ☐ | showSnackBar | `student/ai/ai_markdown_view.dart:133` | AiAssistantScreen | _open() | Thêm |
| ☐ | showSnackBar | `student/ai/ai_markdown_view.dart:221` | AiAssistantScreen | onPressed | Đã sao chép |
| ☐ | showSnackBar | `student/live/student_live_room_screen.dart:89` | StudentLiveRoomScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `student/live/widgets/live_chat_panel.dart:62` | StudentLiveRoomScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `student/wallet/coins_screen.dart:62` | CoinsScreen | listener (bloc đổi trạng thái) | Đã đổi quà. Xem trong Voucher của tôi. |
| ☐ | showSnackBar | `student/wallet/my_vouchers_screen.dart:33` | MyVouchersScreen | _copy() | Voucher của tôi |
| ☐ | showSnackBar | `student/portfolio/portfolio_screen.dart:557` | PortfolioScreen | _sharePortfolio() | Đã sao chép liên kết để chia sẻ |
| ☐ | showSnackBar | `student/portfolio/portfolio_screen.dart:570` | PortfolioScreen | _copyLink() | Đã sao chép liên kết |
| ☐ | showSnackBar | `student/portfolio/portfolio_screen.dart:582` | PortfolioScreen | _downloadPdf() | Đang tạo PDF... |
| ☐ | showSnackBar | `student/friends/friend_widgets.dart:57` | FriendsScreen, PublicProfileScreen | showFriendFailure() | — |
| ☐ | showSnackBar | `student/contests/student_contest_detail_screen.dart:29` | StudentContestDetailScreen | listener (bloc đổi trạng thái) | Không đăng ký được: {reason} |
| ☐ | showSnackBar | `parent/absence/child_absence_screen.dart:101` | ChildAbsenceScreen | _pushForm() | Đã gửi đơn xin phép. |
| ☐ | showSnackBar | `parent/absence/child_absence_screen.dart:130` | ChildAbsenceScreen | listener (bloc đổi trạng thái) | Xin phép vắng |
| ☐ | showSnackBar | `parent/schedule/parent_session_detail_screen.dart:445` | ParentSessionDetailScreen | _handleDownloadMaterial() | Tài liệu {name} chưa có link tải (Chưa khả dụng). |
| ☐ | showSnackBar | `parent/schedule/parent_session_detail_screen.dart:486` | ParentSessionDetailScreen | _openAbsenceForm() | Đã gửi đơn xin phép. |
| ☐ | showSnackBar | `parent/schedule/widgets/session_detail_dialogs.dart:257` | ParentSessionDetailScreen | showReminderActionSheet() | Đã sao chép lời nhắn! Phụ huynh có thể dán vào Zalo/SMS để gửi cho con. |
| ☐ | showSnackBar | `parent/schedule/widgets/session_detail_dialogs.dart:264` | ParentSessionDetailScreen | showReminderActionSheet() | Không sao chép được lời nhắn, vui lòng thử lại. |
| ☐ | showSnackBar | `parent/schedule/widgets/session_detail_dialogs.dart:672` | ParentSessionDetailScreen | showShareSessionSheet() | Đã sao chép tóm tắt vào bộ nhớ tạm. |
| ☐ | showSnackBar | `parent/schedule/widgets/session_detail_dialogs.dart:679` | ParentSessionDetailScreen | showShareSessionSheet() | Không sao chép được tóm tắt, vui lòng thử lại. |
| ☐ | showSnackBar | `parent/messages/open_parent_messages.dart:59` | ChildDetailScreen, ParentHomeScreen, ParentClassDetailScreen, ParentLearningScreen +2 | openParentTeacherChat() | — |
| ☐ | showSnackBar | `parent/payment/widgets/tuition_web_link.dart:68` | ParentOrderDetailScreen, ParentPaymentScreen | _open() | — |
| ☐ | showSnackBar | `parent/learning/progress/parent_progress_screen.dart:322` | ParentProgressScreen | _showCertificateBottomSheet() | Đang tải bản chứng nhận điện tử (PDF)... |
| ☐ | showSnackBar | `parent/children/manage_children_screen.dart:163` | ManageChildrenScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `parent/children/manage_children_screen.dart:182` | ManageChildrenScreen | listener (bloc đổi trạng thái) | Lỗi |
| ☐ | showSnackBar | `parent/children/child_detail_screen.dart:79` | ChildDetailScreen | _navigateToEdit() | Sửa thông tin - Coming soon |
| ☐ | showSnackBar | `parent/children/add_child_screen.dart:52` | AddChildScreen | listener (bloc đổi trạng thái) | Liên kết hồ sơ con |
| ☐ | showSnackBar | `account/shared_account_content.dart:92` | ParentProfileScreen, ProfileScreen, TeacherProfileScreen | listener (bloc đổi trạng thái) | — |
| ☐ | showSnackBar | `teacher/teacher_shell.dart:171` | TeacherShell | _selectWorkplace() | Chưa chuyển được nơi làm việc. {error} |
| ☐ | showSnackBar | `teacher/advanced/teacher_live_tools.dart:50` | TeacherLiveRoomScreen | action() | Tất cả |
| ☐ | showSnackBar | `teacher/advanced/teacher_live_tools.dart:294` | TeacherLiveRoomScreen | lock() | Đã khóa quyền vẽ của học viên. |
| ☐ | showSnackBar | `teacher/advanced/teacher_contest_detail_screen.dart:62` | TeacherContestScreen | action() | Sửa trên web |
| ☐ | showSnackBar | `teacher/advanced/teacher_video_upload_screen.dart:53` | TeacherVideoUploadScreen | pick() | Tải video bài giảng |
| ☐ | showSnackBar | `teacher/advanced/teacher_video_upload_screen.dart:144` | TeacherVideoUploadScreen | onPressed | Kiểm tra xử lý |
| ☐ | showSnackBar | `teacher/advanced/teacher_video_upload_screen.dart:178` | TeacherVideoUploadScreen | onPressed | Yêu cầu xử lý lại |
| ☐ | showSnackBar | `teacher/advanced/teacher_video_upload_screen.dart:225` | TeacherVideoUploadScreen | _TeacherVideoUploadScreenState() | Hủy phiên tải |
| ☐ | showSnackBar | `teacher/advanced/teacher_discussions_screen.dart:304` | TeacherDiscussionScreen | onPressed | Đang gửi… |
| ☐ | showSnackBar | `teacher/advanced/teacher_conversation_screen.dart:89` | TeacherConversationScreen | send() | Hội thoại |
| ☐ | showSnackBar | `teacher/advanced/teacher_contact_picker_screen.dart:143` | TeacherContactPickerScreen | onTap | — |
| ☐ | showSnackBar | `teacher/advanced/teacher_live_room_screen.dart:111` | TeacherLiveRoomScreen | media() | Không bật được thiết bị. Kiểm tra quyền camera/micro. {error} |
| ☐ | showSnackBar | `teacher/advanced/teacher_live_room_screen.dart:398` | TeacherLiveParticipantsScreen | act() | Người tham gia |
| ☐ | showSnackBar | `teacher/schedule/teacher_attendance_screen.dart:126` | TeacherAttendanceScreen | _save() | Đã lưu điểm danh. |
| ☐ | showSnackBar | `teacher/schedule/teacher_attendance_screen.dart:260` | TeacherAttendanceScreen | _editNote() | Chọn trạng thái trước khi thêm ghi chú. |
| ☐ | showSnackBar | `teacher/classes/teacher_class_screen.dart:254` | TeacherClassScreen | _deleteSchedule() | Học viên |
| ☐ | showSnackBar | `teacher/classes/tools/teacher_assignment_detail.dart:44` | TeacherAssignmentDetail | mutate() | Tiêu đề |
| ☐ | showSnackBar | `teacher/classes/tools/teacher_assignment_records.dart:165` | TeacherAssignmentRecords | _TeacherAssignmentRecordsState() | Không xóa được: {error} |
| ☐ | showSnackBar | `teacher/classes/tools/teacher_class_tools_screen.dart:252` | TeacherClassPeopleScreen | onPressed | Không xóa được: {error} |
| ☐ | showSnackBar | `teacher/classes/tools/teacher_grade_columns_screen.dart:144` | TeacherGradeColumnsScreen | change() | Đã cập nhật cột điểm. |
| ☐ | showSnackBar | `teacher/classes/tools/teacher_grade_columns_screen.dart:148` | TeacherGradeColumnsScreen | change() | Cột điểm |
| ☐ | showSnackBar | `teacher/classes/tools/widgets/final_grades.dart:40` | TeacherFinalGrades | action() | Tổng kết lớp |
| ☐ | showSnackBar | `teacher/courses/teacher_courses_screen.dart:59` | TeacherCoursesScreen | _professional() | Khóa học cá nhân |
| ☐ | showSnackBar | `teacher/profile/teacher_role_switcher.dart:27` | TeacherApplicantScreen | listener (bloc đổi trạng thái) | {message} · Thử lại |
| ☐ | showSnackBar | `teacher/earnings/teacher_wallet_history.dart:211` | TeacherWalletHistory | _TeacherWalletHistoryState() | Không hủy được: {error} |

### 3.3 Menu thả xuống (DropdownButton*, MenuAnchor)

| Xong | Vị trí | Loại |
|---|---|---|
| ☐ | `student/discussions/discussion_compose_sheet.dart:125` | DropdownButtonFormField |
| ☐ | `student/leaderboard/leaderboard_screen.dart:34` | DropdownButtonFormField |
| ☐ | `student/groups/group_form_screen.dart:128` | DropdownButtonFormField |
| ☐ | `student/groups/group_form_screen.dart:154` | DropdownButtonFormField |
| ☐ | `student/portfolio/dialogs/add_project_dialog.dart:84` | DropdownButtonFormField |
| ☐ | `student/friends/friend_relationship_button.dart:246` | MenuAnchor |
| ☐ | `parent/children/add_child_screen.dart:173` | DropdownButtonFormField |
| ☐ | `teacher/advanced/teacher_video_upload_screen.dart:77` | DropdownButtonFormField |
| ☐ | `teacher/advanced/teacher_contest_editor.dart:170` | DropdownButtonFormField |
| ☐ | `teacher/advanced/teacher_contact_picker_screen.dart:58` | DropdownButtonFormField |
| ☐ | `teacher/advanced/teacher_live_sessions_screen.dart:55` | DropdownButtonFormField |
| ☐ | `teacher/schedule/teacher_schedule_editor.dart:257` | DropdownButtonFormField |
| ☐ | `teacher/classes/teacher_class_editor.dart:184` | DropdownButtonFormField |
| ☐ | `teacher/classes/tools/tool_form.dart:53` | DropdownButtonFormField |
| ☐ | `teacher/classes/tools/widgets/grade_column_selector.dart:35` | DropdownButtonFormField |
| ☐ | `teacher/courses/course_metadata_editor.dart:160` | DropdownButtonFormField |
| ☐ | `teacher/courses/course_metadata_editor.dart:205` | DropdownButtonFormField |
| ☐ | `teacher/courses/editors/question_editor.dart:116` | DropdownButtonFormField |
| ☐ | `teacher/courses/editors/exercise_settings.dart:78` | DropdownButtonFormField |

### 3.4 Chặn thoát màn và mở ứng dụng ngoài

Redesign phải giữ nguyên `PopScope` và các lời gọi `launchUrl`.

| Vị trí | Loại |
|---|---|
| `auth/security_screen.dart:344` | launchUrl |
| `auth/login_screen.dart:341` | launchUrl |
| `auth/role_registration_screen.dart:100` | PopScope |
| `student/settings/help_center_screen.dart:116` | launchUrl |
| `student/achievement/widgets/certificate_links.dart:12` | launchUrl |
| `student/ai/ai_markdown_view.dart:128` | launchUrl |
| `student/live/open_live.dart:69` | OrientationScope |
| `student/live/student_live_room_screen.dart:142` | PopScope |
| `student/contests/student_contest_play_screen.dart:59` | PopScope |
| `parent/absence/child_absence_form_screen.dart:79` | PopScope |
| `parent/schedule/parent_session_detail_screen.dart:439` | launchUrl |
| `parent/payment/widgets/tuition_web_link.dart:10` | launchUrl |
| `parent/children/manage_children_screen.dart:198` | PopScope |
| `teacher/schedule/teacher_attendance_screen.dart:277` | PopScope |
| `teacher/schedule/teacher_schedule_editor.dart:235` | PopScope |
| `teacher/classes/teacher_class_editor.dart:124` | PopScope |
| `teacher/classes/tools/teacher_gradebook_screen.dart:167` | PopScope |
| `teacher/classes/tools/tool_form.dart:39` | PopScope |
| `teacher/courses/course_form_widgets.dart:79` | PopScope |
| `teacher/profile/teacher_professional_screen.dart:140` | PopScope |

## 4. Widget dùng chung

Widget công khai được dùng ở ít nhất 2 file khác (không kể màn). Theme hiện có: `lib/theme/` gồm `AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `MaterialTheme` (light + dark), `AchievementColors`.

| Widget | File | Số file dùng | Nơi dùng |
|---|---|---|---|
| TeacherAsyncView | `teacher/widgets/teacher_widgets.dart` | 37 | `teacher_contact_picker_screen.dart`, `teacher_contest_detail_screen.dart`, `teacher_contest_editor.dart`, `teacher_contests_screen.dart`, `teacher_conversation_screen.dart`, `teacher_discussions_screen.dart`, `teacher_live_room_screen.dart`, `teacher_live_sessions_screen.dart`, `teacher_live_tools.dart`, `teacher_messages_screen.dart`, `teacher_video_upload_screen.dart`, `teacher_class_screen.dart`, `teacher_assignment_detail.dart`, `teacher_assignment_records.dart`, `teacher_assignment_screen.dart`, `teacher_class_tools_screen.dart`, `teacher_grade_columns_screen.dart`, `teacher_gradebook_screen.dart`, `final_grades.dart`, `teacher_class_schedules_panel.dart`, `teacher_class_sessions_panel.dart`, `teacher_class_students_panel.dart`, `teacher_class_teachers_panel.dart`, `content_resource_picker.dart`, `course_detail_screen.dart`, `course_outline_screen.dart`, `course_tag_picker.dart`, `exercise_editor_screen.dart`, `lesson_contents_screen.dart`, `quiz_editor_screen.dart`, `teacher_courses_screen.dart`, `course_enrollments.dart`, `teacher_earnings_screen.dart`, `teacher_wallet_history.dart`, `teacher_home_screen.dart`, `teacher_applicant_screen.dart`, `teacher_reminders_screen.dart` |
| CachedAvatar | `lib/widgets/cached_avatar.dart` | 24 | `edit_profile_avatar.dart`, `child_detail_screen.dart`, `child_card.dart`, `pending_invitations_section.dart`, `parent_home_header.dart`, `parent_teacher_contacts_screen.dart`, `profile_card.dart`, `family_link_screen.dart`, `friend_widgets.dart`, `group_banned_screen.dart`, `group_detail_screen.dart`, `group_invite_screen.dart`, `group_members_screen.dart`, `group_requests_screen.dart`, `group_widgets.dart`, `course_hero.dart`, `course_instructor_tab.dart`, `instructor_review_item.dart`, `conversations_screen.dart`, `student_home_top_bar.dart`, `app_drawer.dart`, `app_header_bar.dart`, `chat_bubble.dart`, `role_app_header.dart` |
| TeacherSurface | `teacher/widgets/teacher_surface.dart` | 15 | `teacher_advanced_screen.dart`, `grade_column_selector.dart`, `grade_student_row.dart`, `course_outline_screen.dart`, `course_detail_header.dart`, `course_management_actions.dart`, `course_outline_action.dart`, `course_review_section.dart`, `course_section_card.dart`, `teacher_earnings_screen.dart`, `teacher_wallet_bank_card.dart`, `teacher_wallet_summary.dart`, `teacher_home_screen.dart`, `teacher_quick_actions.dart`, `teacher_session_screen.dart` |
| EmptyState | `lib/widgets/empty_state.dart` | 12 | `parent_teacher_contacts_screen.dart`, `learning_screen.dart`, `conversation_chat_screen.dart`, `conversations_screen.dart`, `teacher_discussions_screen.dart`, `teacher_live_sessions_screen.dart`, `teacher_messages_screen.dart`, `teacher_classes_screen.dart`, `teacher_courses_screen.dart`, `teacher_wallet_history.dart`, `teacher_home_screen.dart`, `async_list_scaffold.dart` |
| TeacherErrorView | `teacher/widgets/teacher_widgets.dart` | 12 | `teacher_classes_screen.dart`, `course_metadata_editor.dart`, `course_outline_screen.dart`, `exercise_editor_screen.dart`, `lesson_contents_screen.dart`, `quiz_editor_screen.dart`, `course_review_section.dart`, `teacher_home_screen.dart`, `teacher_attendance_screen.dart`, `teacher_schedule_screen.dart`, `teacher_session_screen.dart`, `teacher_shell.dart` |
| SectionHeader | `lib/widgets/section_header.dart` | 11 | `security_screen.dart`, `section_header.dart`, `all_achievements_screen.dart`, `all_certificates_screen.dart`, `category_chip.dart`, `home_screen.dart`, `learning_screen.dart`, `notification_view.dart`, `section_header.dart`, `teacher_home_screen.dart`, `teacher_widgets.dart` |
| TeacherSectionTitle | `teacher/widgets/teacher_widgets.dart` | 11 | `teacher_advanced_screen.dart`, `teacher_contest_detail_screen.dart`, `teacher_discussions_screen.dart`, `teacher_video_upload_screen.dart`, `teacher_class_overview.dart`, `teacher_class_schedules_panel.dart`, `course_metadata_editor.dart`, `exercise_editor_screen.dart`, `teacher_earnings_screen.dart`, `teacher_home_screen.dart`, `teacher_applicant_screen.dart` |
| CourseFormPage | `teacher/courses/course_form_widgets.dart` | 7 | `lesson_content_editor.dart`, `course_metadata_editor.dart`, `exercise_settings.dart`, `outline_item_editor.dart`, `question_editor.dart`, `quiz_settings.dart`, `testcase_editor.dart` |
| FamilyScopeSelector | `parent/widgets/family_scope_selector.dart` | 7 | `parent_home_screen.dart`, `family_insights_inbox_screen.dart`, `parent_homework_screen.dart`, `parent_learning_screen.dart`, `parent_progress_screen.dart`, `parent_payment_screen.dart`, `parent_schedule_screen.dart` |
| AuthBear | `auth/widgets/login_bear.dart` | 6 | `forgot_password_otp_screen.dart`, `forgot_password_screen.dart`, `login_screen.dart`, `register_form_screen.dart`, `register_otp_screen.dart`, `reset_password_screen.dart` |
| AuthFormCard | `auth/widgets/auth_form_card.dart` | 6 | `forgot_password_otp_screen.dart`, `forgot_password_screen.dart`, `login_screen.dart`, `register_form_screen.dart`, `register_otp_screen.dart`, `reset_password_screen.dart` |
| ContestErrorView | `student/contests/widgets/contest_status_views.dart` | 6 | `student_contest_certificate_screen.dart`, `student_contest_detail_screen.dart`, `student_contest_leaderboard_screen.dart`, `student_contest_play_screen.dart`, `student_contest_result_screen.dart`, `student_contests_screen.dart` |
| ParentPreviewDataBanner | `parent/widgets/parent_preview_data_banner.dart` | 6 | `family_insights_inbox_screen.dart`, `parent_class_detail_screen.dart`, `parent_course_detail_screen.dart`, `parent_learning_insights_screen.dart`, `parent_progress_screen.dart`, `parent_recommended_courses_screen.dart` |
| StaggeredColumn | `auth/widgets/auth_animations.dart` | 6 | `forgot_password_otp_screen.dart`, `forgot_password_screen.dart`, `login_screen.dart`, `register_form_screen.dart`, `register_otp_screen.dart`, `reset_password_screen.dart` |
| TeacherClassPanel | `teacher/classes/widgets/teacher_class_elements.dart` | 6 | `teacher_class_header.dart`, `teacher_class_overview.dart`, `teacher_class_schedules_panel.dart`, `teacher_class_sessions_panel.dart`, `teacher_class_students_panel.dart`, `teacher_class_teachers_panel.dart` |
| GroupMessageView | `student/groups/group_widgets.dart` | 5 | `group_banned_screen.dart`, `group_invite_screen.dart`, `group_members_screen.dart`, `group_requests_screen.dart`, `groups_screen.dart` |
| TeacherListPlaceholder | `teacher/widgets/teacher_widgets.dart` | 5 | `teacher_discussions_screen.dart`, `teacher_live_sessions_screen.dart`, `teacher_messages_screen.dart`, `teacher_courses_screen.dart`, `teacher_earnings_screen.dart` |
| AppHeaderBar | `lib/widgets/app_header_bar.dart` | 4 | `change_password_screen.dart`, `security_screen.dart`, `daily_goals_screen.dart`, `settings_screen.dart` |
| AuthButton | `auth/widgets/auth_button.dart` | 4 | `forgot_password_otp_screen.dart`, `forgot_password_screen.dart`, `register_form_screen.dart`, `auth_animated_submit_button.dart` |
| AuthTextField | `auth/widgets/auth_text_field.dart` | 4 | `forgot_password_screen.dart`, `login_screen.dart`, `register_form_screen.dart`, `reset_password_screen.dart` |
| GroupPagedList | `student/groups/group_widgets.dart` | 4 | `group_banned_screen.dart`, `group_members_screen.dart`, `group_requests_screen.dart`, `groups_screen.dart` |
| ParentNoChildView | `parent/home/widgets/parent_no_child_view.dart` | 4 | `parent_home_screen.dart`, `parent_learning_screen.dart`, `parent_payment_screen.dart`, `parent_schedule_screen.dart` |
| PortfolioSectionHeader | `student/portfolio/widgets/portfolio_section_header.dart` | 4 | `experience_section.dart`, `intro_section.dart`, `projects_section.dart`, `skills_section.dart` |
| SectionErrorCard | `parent/home/widgets/section_error_card.dart` | 4 | `parent_home_screen.dart`, `action_required_section.dart`, `learning_analytics_card.dart`, `upcoming_schedule_section.dart` |
| SettingItem | `lib/widgets/setting_item.dart` | 4 | `shared_account_content.dart`, `parent_profile_screen.dart`, `settings_section.dart`, `profile_screen.dart` |
| TeacherActionTile | `teacher/widgets/teacher_surface.dart` | 4 | `teacher_advanced_screen.dart`, `course_management_actions.dart`, `teacher_earnings_screen.dart`, `teacher_home_screen.dart` |
| TeacherClassEmpty | `teacher/classes/widgets/teacher_class_elements.dart` | 4 | `teacher_class_schedules_panel.dart`, `teacher_class_sessions_panel.dart`, `teacher_class_students_panel.dart`, `teacher_class_teachers_panel.dart` |
| AuthAnimatedSubmitButton | `auth/widgets/auth_animated_submit_button.dart` | 3 | `login_screen.dart`, `register_otp_screen.dart`, `reset_password_screen.dart` |
| ChildGroupSubHeader | `parent/widgets/child_group_sub_header.dart` | 3 | `action_required_section.dart`, `upcoming_schedule_section.dart`, `parent_schedule_screen.dart` |
| ChildRecordsChip | `parent/attendance/child_records_common.dart` | 3 | `child_absence_form_screen.dart`, `child_absence_screen.dart`, `child_attendance_screen.dart` |
| ChildRecordsEmpty | `parent/attendance/child_records_common.dart` | 3 | `child_absence_form_screen.dart`, `child_absence_screen.dart`, `child_attendance_screen.dart` |
| ChildRecordsError | `parent/attendance/child_records_common.dart` | 3 | `child_absence_form_screen.dart`, `child_absence_screen.dart`, `child_attendance_screen.dart` |
| ContestMessageView | `student/contests/widgets/contest_status_views.dart` | 3 | `student_contest_leaderboard_screen.dart`, `student_contest_play_screen.dart`, `student_contests_screen.dart` |
| ContinueLearningCard | `student/learning/widgets/learning_cards.dart` | 3 | `home_screen.dart`, `continue_learning_card.dart`, `learning_screen.dart` |
| CourseDetailHeader | `teacher/courses/widgets/course_detail_header.dart` | 3 | `course_detail_screen.dart`, `course_detail_header.dart`, `course_detail_screen.dart` |
| CourseProgressCard | `parent/learning/progress/widgets/course_progress_card.dart` | 3 | `parent_progress_screen.dart`, `course_detail_screen.dart`, `course_progress_card.dart` |
| CurvedSurfaceTray | `student/home/widgets/curved_surface_tray.dart` | 3 | `home_screen.dart`, `learning_screen.dart`, `teacher_home_screen.dart` |
| MessagesHeaderButton | `student/messages/messages_unread_badge.dart` | 3 | `open_parent_messages.dart`, `student_app_header.dart`, `student_home_top_bar.dart` |
| SharedAccountContent | `account/shared_account_content.dart` | 3 | `parent_profile_screen.dart`, `profile_screen.dart`, `teacher_profile_screen.dart` |
| SkillsSection | `student/portfolio/widgets/skills_section.dart` | 3 | `skills_section.dart`, `portfolio_screen.dart`, `portfolio_preview_screen.dart` |
| ThumbnailPlaceholder | `student/learning/widgets/thumbnail_placeholder.dart` | 3 | `course_hero.dart`, `learning_cards.dart`, `recommendation_card.dart` |
| AcademicLevelRoadmap | `student/achievement/widgets/academic_level_roadmap.dart` | 2 | `achievement_screen.dart`, `overview_statistics.dart` |
| AchievementBackButton | `student/achievement/widgets/category_chip.dart` | 2 | `all_achievements_screen.dart`, `all_certificates_screen.dart` |
| AssignmentItem | `student/home/widgets/assignment_item.dart` | 2 | `student_assignments_screen.dart`, `assignment_list.dart` |
| CategoryChip | `student/achievement/widgets/category_chip.dart` | 2 | `all_achievements_screen.dart`, `all_certificates_screen.dart` |
| ChildRecordsCard | `parent/attendance/child_records_common.dart` | 2 | `child_absence_screen.dart`, `child_attendance_screen.dart` |
| ChildRecordsStaleBanner | `parent/attendance/child_records_common.dart` | 2 | `child_absence_screen.dart`, `child_attendance_screen.dart` |
| ContestChip | `student/contests/widgets/contest_status_views.dart` | 2 | `student_contest_detail_screen.dart`, `student_contests_screen.dart` |
| ContestInlineError | `student/contests/widgets/contest_status_views.dart` | 2 | `student_contest_result_screen.dart`, `student_contests_screen.dart` |
| CourseDeliveryModeBadge | `student/learning/widgets/course_delivery_mode_badge.dart` | 2 | `course_hero.dart`, `explore_courses_screen.dart` |
| CourseFilterChips | `parent/learning/recommended_courses/widgets/course_filter_chips.dart` | 2 | `parent_recommended_courses_screen.dart`, `course_filter_chips.dart` |
| CourseStatusBadge | `teacher/courses/course_status_badge.dart` | 2 | `course_detail_header.dart`, `teacher_course_card.dart` |
| DiscussionFailureView | `student/discussions/discussion_widgets.dart` | 2 | `discussion_detail_screen.dart`, `discussion_post_list.dart` |
| DiscussionPostList | `student/discussions/discussion_post_list.dart` | 2 | `discussion_forum_screen.dart`, `lesson_qna_section.dart` |
| ExperienceSection | `student/portfolio/widgets/experience_section.dart` | 2 | `portfolio_screen.dart`, `portfolio_preview_screen.dart` |
| FilterButton | `student/achievement/widgets/category_chip.dart` | 2 | `all_achievements_screen.dart`, `all_certificates_screen.dart` |
| FilterSheet | `lib/widgets/filter_sheet.dart` | 2 | `certificate_filter_sheet.dart`, `filter_bottom_sheet.dart` |
| FriendRelationshipButton | `student/friends/friend_relationship_button.dart` | 2 | `friends_screen.dart`, `public_profile_screen.dart` |
| GroupChip | `student/groups/group_widgets.dart` | 2 | `group_detail_screen.dart`, `group_members_screen.dart` |
| GroupFailureView | `student/groups/group_widgets.dart` | 2 | `group_detail_screen.dart`, `group_invite_screen.dart` |
| InstructorLoadError | `student/learning/widgets/instructor_load_error.dart` | 2 | `instructor_courses_screen.dart`, `instructor_detail_screen.dart` |
| IntroSection | `student/portfolio/widgets/intro_section.dart` | 2 | `portfolio_screen.dart`, `portfolio_preview_screen.dart` |
| LessonVideoPlayer | `student/learning/widgets/lesson_video_player.dart` | 2 | `lesson_detail_screen.dart`, `live_recordings_section.dart` |
| LiveNowSection | `student/schedule/widgets/live_now_section.dart` | 2 | `home_screen.dart`, `schedule_screen.dart` |
| MessagesUnreadScope | `student/messages/messages_unread_badge.dart` | 2 | `open_parent_messages.dart`, `student_shell.dart` |
| OrientationScope | `lib/core/orientation/orientation_scope.dart` | 2 | `open_live.dart`, `student_live_room_screen.dart` |
| OtpBoxes | `auth/widgets/otp_boxes.dart` | 2 | `forgot_password_otp_screen.dart`, `register_otp_screen.dart` |
| ParentMessagesButton | `parent/messages/open_parent_messages.dart` | 2 | `parent_home_header.dart`, `parent_app_header.dart` |
| ParentOrderCard | `parent/payment/widgets/parent_order_card.dart` | 2 | `payment_history_screen.dart`, `parent_payment_screen.dart` |
| ParentScheduleCard | `parent/widgets/parent_schedule_card.dart` | 2 | `upcoming_schedule_section.dart`, `parent_schedule_screen.dart` |
| PaymentStateBadge | `parent/payment/widgets/payment_formatters.dart` | 2 | `parent_order_detail_screen.dart`, `parent_order_card.dart` |
| ProfileHero | `student/portfolio/widgets/profile_hero.dart` | 2 | `portfolio_screen.dart`, `portfolio_preview_screen.dart` |
| ProjectsSection | `student/portfolio/widgets/projects_section.dart` | 2 | `portfolio_screen.dart`, `portfolio_preview_screen.dart` |
| PublicLookupError | `student/public_profile/public_profile_widgets.dart` | 2 | `certificate_verify_screen.dart`, `public_profile_screen.dart` |
| ReportCard | `parent/analytics/widgets/report_ui.dart` | 2 | `child_ai_report_screen.dart`, `child_analytics_screen.dart` |
| ReportEmptyState | `parent/analytics/widgets/report_ui.dart` | 2 | `child_ai_report_screen.dart`, `child_analytics_screen.dart` |
| ReportErrorState | `parent/analytics/widgets/report_ui.dart` | 2 | `child_ai_report_screen.dart`, `child_analytics_screen.dart` |
| ReportPeriodSelector | `parent/analytics/widgets/report_ui.dart` | 2 | `child_ai_report_screen.dart`, `child_analytics_screen.dart` |
| ReportStaleBanner | `parent/analytics/widgets/report_ui.dart` | 2 | `child_ai_report_screen.dart`, `child_analytics_screen.dart` |
| RoleCard | `auth/widgets/role_card.dart` | 2 | `login_role_picker_screen.dart`, `select_role_screen.dart` |
| ScheduleTimeline | `student/home/widgets/schedule_timeline.dart` | 2 | `home_screen.dart`, `schedule_screen.dart` |
| SettingsCard | `auth/widgets/security/settings_card.dart` | 2 | `security_screen.dart`, `linked_accounts_list.dart` |
| StatCard | `student/learning/widgets/course_detail/stat_card.dart` | 2 | `course_overview_tab.dart`, `stat_card.dart` |
| StudentRecordsBody | `student/grades/student_records_widgets.dart` | 2 | `student_attendance_screen.dart`, `student_grades_screen.dart` |
| TeacherArticlePreview | `teacher/courses/content/article_preview.dart` | 2 | `lesson_content_editor.dart`, `lesson_contents_screen.dart` |
| TeacherClassAvatar | `teacher/classes/widgets/teacher_class_elements.dart` | 2 | `teacher_class_students_panel.dart`, `teacher_class_teachers_panel.dart` |
| TeacherClassStatus | `teacher/classes/widgets/teacher_class_elements.dart` | 2 | `teacher_class_header.dart`, `teacher_class_sessions_panel.dart` |
| TeacherSessionRow | `teacher/schedule/teacher_session_row.dart` | 2 | `teacher_home_screen.dart`, `teacher_schedule_screen.dart` |
| TuitionWebAction | `parent/payment/widgets/tuition_web_link.dart` | 2 | `parent_order_detail_screen.dart`, `parent_payment_screen.dart` |

### Widget không được dựng ở đâu trong `lib/`

Không redesign, không xoá nếu chưa được duyệt. Có thể còn widget chỉ được dùng bởi các widget này.

- InsightsChildFilterBar (`parent/insights_inbox/widgets/insights_child_filter_bar.dart`)
- ParentSessionDetailSheet (`parent/widgets/parent_session_detail_sheet.dart`)
- CertificateDetailSheet (`student/achievement/widgets/certificate_detail_sheet.dart`)
- CertificateOverviewCard (`student/achievement/widgets/certificate_overview_card.dart`)
- FilterOption (`student/achievement/widgets/filter_bottom_sheet.dart`)
- OverallProgressCard (`student/achievement/widgets/overall_progress_card.dart`)
- OverviewStatistics (`student/achievement/widgets/overview_statistics.dart`)
- StatsHeroCard (`student/achievement/widgets/stats_hero_card.dart`)
- DailyGoalCard (`student/home/widgets/daily_goal_card.dart`)
- InstructorInfoTag (`student/learning/widgets/instructor_info_tag.dart`)
- InstructorRatingBar (`student/learning/widgets/instructor_rating_bar.dart`)
- InstructorSkillChip (`student/learning/widgets/instructor_skill_chip.dart`)
- LessonContentTabs (`student/learning/widgets/lesson_content_tabs.dart`)
- SessionInfoCard (`student/learning/widgets/lesson_detail/session_info_card.dart`)
- LessonNavBar (`student/learning/widgets/lesson_nav_bar.dart`)
- QuizProgress (`student/learning/widgets/quiz/quiz_progress.dart`)
- ScoreCircle (`student/learning/widgets/quiz/score_circle.dart`)
- SectionList (`student/learning/widgets/section_list.dart`)
- TrendingKeywordsSection (`student/search/widgets/trending_keywords_section.dart`)
- AsyncListScaffold (`lib/widgets/async_list_scaffold.dart`)
- EnrollmentCard (`lib/widgets/enrollment_card.dart`)
- LoadingPage (`lib/widgets/loading_indicator.dart`)
- PreferenceSwitch (`lib/widgets/preference_switch.dart`)
- ScheduleCard (`lib/widgets/schedule_card.dart`)
- TabScreenHeader (`lib/widgets/tab_screen_header.dart`)
- TimelineDot (`lib/widgets/timeline_dot.dart`)
- TogetherSettingsSection (`lib/widgets/together_settings.dart`)
- TogetherSettingsTile (`lib/widgets/together_settings.dart`)
- TogetherSettingsToggle (`lib/widgets/together_settings.dart`)
- TogetherProfileHeader (`lib/widgets/together_settings.dart`)
- TogetherDangerSection (`lib/widgets/together_settings.dart`)

## 5. Sơ đồ luồng chính

### Khởi động, đăng nhập, đăng ký

```mermaid
flowchart TD
  Splash -->|InitOpenOnboarding| Onboarding --> Login
  Splash -->|InitOpenLogin| Login
  Splash -->|InitOpenApp| Main
  Login -->|một vai trò| Main
  Login -->|nhiều vai trò| RolePicker[LoginRolePicker] --> Main
  Login -->|chưa có vai trò| RoleReg[RoleRegistration] --> Main
  RolePicker -->|vai trò tổ chức không hỗ trợ| Login
  RoleReg -->|hết phiên / nút về đăng nhập| Login
  Login --> SelectRole --> RegisterForm --> RegisterOtp -->|thành công| Login
  Login --> Forgot[ForgotPassword] --> ForgotOtp --> Reset[ResetPassword] --> Login
  Main -->|student| StudentShell
  Main -->|parent| ParentShell
  Main -->|teacher| TeacherShell
  Main -->|teacher_applicant| Applicant[TeacherApplicant]
  Main -->|không có profile / vai trò lạ| Invalid[InvalidSession]
```

### Học sinh

```mermaid
flowchart TD
  S[StudentShell] --> Home & Learning & Schedule & Achievement & Profile
  S -->|drawer| Drawer[Thông báo, Đánh dấu, Tìm kiếm, Tin nhắn, Bạn bè, Nhóm, Thảo luận, Xếp hạng, Cuộc thi, Xu, Voucher, Xác minh chứng chỉ, Cài đặt, Trợ giúp]
  Home --> Assignments & AssignmentDetail & Course & Lesson & Live
  Learning --> AllCourses & Explore & Search
  AllCourses --> Course[CourseDetail]
  Explore --> Course
  Search --> Course & Lesson
  Course --> Lesson[LessonDetail] & Instructor & CertDetail
  Lesson --> Quiz --> QuizResult -->|làm lại| Quiz
  Schedule --> Grades & Attendance & Live[LiveRoom] & Course & Lesson
  Live --> Recording
  Achievement --> Badges[AllAchievements] & Certs[AllCertificates] & CertDetail[CertificateDetail]
  Certs --> CertDetail
  Profile --> EditProfile & Security
  Security --> ChangePassword
  Profile --> Portfolio --> PortfolioPreview
  Drawer --> Contests --> ContestDetail --> ContestPlay --> ContestResult
  Drawer --> Groups --> GroupDetail --> GroupAdmin[Thành viên, Yêu cầu, Mời, Cấm, Sửa]
  Drawer --> Conversations --> Chat
```

### Phụ huynh

```mermaid
flowchart TD
  P[ParentShell] --> PHome & PSchedule & PLearning & PPayment & PProfile
  PHome --> Inbox[FamilyInsightsInbox] & Session[ParentSessionDetail]
  PSchedule --> Session --> AbsenceForm
  PLearning --> Progress & ClassDetail & Homework & Insights & Recommended
  Progress --> ClassDetail --> Homework --> HomeworkDetail
  Recommended --> CourseDetail
  PPayment --> History & OrderDetail
  PHome & PSchedule & PLearning & PPayment & PProfile --> ManageChildren
  ManageChildren --> AddChild & ChildDetail
  ChildDetail --> ChildAttendance & ChildAbsence & ChildAnalytics & ChildAiReport & TeacherContacts
  ChildAbsence --> AbsenceForm
  TeacherContacts --> Chat
```

### Giáo viên

```mermaid
flowchart TD
  T[TeacherShell] --> THome & TSchedule & TClasses & TCourses & TProfile
  THome --> Session & Messages & Advanced & Professional
  TSchedule --> Reminders & Session[TeacherSession]
  Session --> Attendance & LiveSession
  LiveSession --> LiveRoom --> Participants
  Session --> ScheduleEditor
  TClasses --> ClassEditor & Class[TeacherClass]
  Class --> Tools[ClassTools] & People & Assignment & Gradebook
  Assignment --> AssignmentDetail --> AssignmentRecords
  Gradebook --> GradeColumns & FinalGrades
  Tools --> People & Assignment & Gradebook
  TCourses --> CourseDetail --> Outline --> LessonContents --> ContentEditor
  ContentEditor --> QuizEditor & ExerciseEditor & VideoUpload
  CourseDetail --> Enrollments & MetadataEditor
  MetadataEditor --> TagPicker
  ContentEditor --> ResourcePicker
  TCourses --> Earnings & Contests
  Earnings --> WalletHistory
  Advanced --> LiveSessions & Messages & Discussions & VideoUpload & Contests
  Messages --> Conversation & ContactPicker
  ContactPicker --> Conversation
```

## 6. Rủi ro

### 6.1 Màn có logic lẫn trong widget

Không tự refactor; hỏi trước khi chạm. Cột "Gọi dữ liệu" là số lời gọi phương thức của repository hoặc API ngay trong `presentation/` (không tính việc chỉ truyền repository vào bloc/cubit). Cột FutureBuilder gồm cả StreamBuilder và AsyncView. Liệt kê file có gọi dữ liệu, có Timer/StreamSubscription, hoặc từ 5 `await`.

| File | Gọi dữ liệu | await | setState | Timer/Sub | FutureBuilder |
|---|---|---|---|---|---|
| `teacher/advanced/teacher_live_tools.dart` | 8 | 7 | 19 | 0 | 1 |
| `teacher/advanced/teacher_live_sessions_screen.dart` | 7 | 9 | 10 | 0 | 3 |
| `teacher/classes/tools/teacher_class_tools_screen.dart` | 5 | 11 | 4 | 0 | 2 |
| `teacher/classes/tools/teacher_grade_columns_screen.dart` | 5 | 8 | 4 | 0 | 1 |
| `teacher/schedule/teacher_attendance_screen.dart` | 4 | 10 | 9 | 0 | 1 |
| `teacher/schedule/teacher_schedule_editor.dart` | 4 | 7 | 9 | 0 | 0 |
| `teacher/advanced/teacher_video_upload_screen.dart` | 4 | 7 | 8 | 0 | 2 |
| `teacher/courses/course_detail_screen.dart` | 4 | 7 | 7 | 0 | 1 |
| `teacher/advanced/teacher_discussions_screen.dart` | 4 | 5 | 9 | 0 | 2 |
| `teacher/advanced/teacher_conversation_screen.dart` | 4 | 4 | 9 | 0 | 1 |
| `teacher/advanced/teacher_contest_detail_screen.dart` | 4 | 4 | 7 | 0 | 2 |
| `teacher/courses/course_metadata_editor.dart` | 4 | 3 | 8 | 0 | 1 |
| `teacher/advanced/teacher_live_room_screen.dart` | 3 | 10 | 12 | 0 | 1 |
| `teacher/courses/lesson_contents_screen.dart` | 3 | 8 | 6 | 0 | 1 |
| `teacher/classes/tools/teacher_gradebook_screen.dart` | 3 | 7 | 12 | 0 | 1 |
| `teacher/courses/quiz_editor_screen.dart` | 3 | 7 | 7 | 0 | 1 |
| `teacher/schedule/teacher_session_screen.dart` | 3 | 7 | 4 | 0 | 1 |
| `teacher/earnings/teacher_earnings_screen.dart` | 3 | 7 | 4 | 0 | 1 |
| `teacher/courses/course_outline_screen.dart` | 3 | 6 | 8 | 0 | 1 |
| `teacher/classes/teacher_class_screen.dart` | 3 | 6 | 1 | 0 | 1 |
| `teacher/courses/exercise_editor_screen.dart` | 3 | 5 | 7 | 0 | 1 |
| `teacher/classes/tools/teacher_assignment_detail.dart` | 3 | 5 | 4 | 0 | 1 |
| `parent/learning/homework/parent_homework_screen.dart` | 3 | 4 | 9 | 0 | 0 |
| `teacher/profile/teacher_applicant_screen.dart` | 3 | 4 | 7 | 0 | 1 |
| `teacher/advanced/teacher_contest_editor.dart` | 3 | 4 | 7 | 0 | 1 |
| `teacher/classes/teacher_class_editor.dart` | 3 | 4 | 6 | 0 | 0 |
| `teacher/profile/teacher_professional_screen.dart` | 3 | 4 | 5 | 0 | 0 |
| `auth/add_profile_screen.dart` | 3 | 2 | 5 | 0 | 0 |
| `teacher/classes/tools/widgets/final_grades.dart` | 2 | 4 | 4 | 0 | 1 |
| `teacher/classes/tools/teacher_assignment_records.dart` | 2 | 4 | 4 | 0 | 1 |
| `parent/learning/progress/parent_progress_screen.dart` | 2 | 3 | 9 | 0 | 0 |
| `teacher/earnings/teacher_wallet_history.dart` | 2 | 3 | 6 | 0 | 1 |
| `teacher/advanced/teacher_contact_picker_screen.dart` | 2 | 2 | 6 | 0 | 2 |
| `teacher/courses/content/lesson_content_editor.dart` | 2 | 2 | 5 | 0 | 0 |
| `teacher/profile/teacher_reminders_screen.dart` | 2 | 2 | 4 | 0 | 1 |
| `parent/learning/insights/parent_learning_insights_screen.dart` | 2 | 2 | 3 | 0 | 0 |
| `teacher/courses/editors/question_editor.dart` | 2 | 0 | 4 | 0 | 0 |
| `teacher/courses/editors/quiz_settings.dart` | 2 | 0 | 3 | 0 | 0 |
| `teacher/courses/editors/outline_item_editor.dart` | 2 | 0 | 2 | 0 | 0 |
| `teacher/courses/editors/testcase_editor.dart` | 2 | 0 | 1 | 0 | 0 |
| `teacher/courses/editors/exercise_settings.dart` | 2 | 0 | 1 | 0 | 0 |
| `teacher/classes/tools/tool_form.dart` | 1 | 7 | 5 | 0 | 0 |
| `teacher/classes/tools/teacher_assignment_screen.dart` | 1 | 3 | 2 | 0 | 1 |
| `teacher/courses/teacher_courses_screen.dart` | 1 | 3 | 1 | 0 | 1 |
| `teacher/advanced/teacher_messages_screen.dart` | 1 | 2 | 5 | 0 | 1 |
| `student/messages/open_messages.dart` | 1 | 2 | 0 | 0 | 0 |
| `parent/messages/open_parent_messages.dart` | 1 | 2 | 0 | 0 | 0 |
| `student/learning/quiz_result_screen.dart` | 1 | 1 | 5 | 0 | 0 |
| `teacher/advanced/teacher_contests_screen.dart` | 1 | 1 | 4 | 0 | 1 |
| `parent/learning/recommended_courses/parent_recommended_courses_screen.dart` | 1 | 1 | 4 | 0 | 0 |
| `parent/learning/homework/parent_homework_detail_screen.dart` | 1 | 1 | 4 | 0 | 0 |
| `parent/learning/course_detail/parent_course_detail_screen.dart` | 1 | 1 | 3 | 0 | 0 |
| `parent/learning/class_detail/parent_class_detail_screen.dart` | 1 | 1 | 3 | 0 | 0 |
| `teacher/courses/course_tag_picker.dart` | 1 | 0 | 4 | 0 | 1 |
| `teacher/courses/widgets/course_enrollments.dart` | 1 | 0 | 2 | 0 | 1 |
| `teacher/courses/content/content_resource_picker.dart` | 1 | 0 | 2 | 0 | 1 |
| `student/messages/conversation_chat_screen.dart` | 0 | 19 | 4 | 0 | 0 |
| `student/groups/group_detail_screen.dart` | 0 | 13 | 1 | 0 | 0 |
| `student/home/home_screen.dart` | 0 | 6 | 1 | 0 | 0 |
| `student/learning/course_detail/course_detail_screen.dart` | 0 | 5 | 0 | 0 | 0 |
| `student/contests/student_contest_play_screen.dart` | 0 | 5 | 0 | 0 | 0 |
| `student/friends/friends_screen.dart` | 0 | 4 | 1 | 1 | 0 |
| `student/live/student_live_room_screen.dart` | 0 | 2 | 5 | 1 | 0 |
| `student/learning/widgets/quiz/quiz_header.dart` | 0 | 0 | 1 | 1 | 0 |
| `auth/utils/otp_countdown_mixin.dart` | 0 | 0 | 1 | 1 | 0 |
| `student/search/search_screen.dart` | 0 | 0 | 0 | 1 | 0 |
| `student/learning/widgets/quiz/academic_score_hero.dart` | 0 | 0 | 0 | 1 | 0 |

Điểm cần giữ nguyên khi viết lại cây widget:

- Student/Parent shell dùng `PageView`, tab thay đổi theo cả vuốt và bấm. Teacher shell dùng `IndexedStack` với `_visited`, `KeyedSubtree` theo `_workplace.revision`. Đổi cấu trúc sẽ đổi vòng đời bloc.
- Nhiều màn tạo `BlocProvider` ngay tại điểm push (hàm `open*`, `_open`). Không di chuyển provider.
- Splash, auth và onboarding có animation gắn với trạng thái bloc; `_animatedRoutes` trong router quy định hiệu ứng chuyển trang.
- Lỗi và thành công ở nhiều màn chỉ hiện qua snackbar trong `BlocListener`. Bỏ listener là mất hành vi.
- Live room, quiz, cuộc thi có timer, giữ hướng màn hình, chặn back; đây là nhóm rủi ro cao nhất, nên làm sau cùng.
- Một số nút ở màn phụ huynh cố ý bị vô hiệu hoá hoặc chỉ là nhãn vì chưa có API (chia sẻ, tải PDF, tư vấn, wishlist). Không biến thành nút bấm được.
- Phần giáo viên phần lớn dùng `setState` + API thay vì bloc, và nhánh `feat/teacher-sync` đang phát triển song song.

### 6.2 Style viết cứng

Tổng số lần xuất hiện (đếm theo mẫu; `Colors.*`/`Color(0x…)` trừ `Colors.transparent`; gồm cả file chỉ chứa widget): màu 1516, padding có số 832, radius có số 282, fontSize 28, elevation 33. 25 file nhiều nhất:

| File | Màu | Padding | Radius | Font | Elevation |
|---|---|---|---|---|---|
| `student/achievement/widgets/academic_level_roadmap.dart` | 72 | 9 | 11 | 1 | 0 |
| `parent/learning/course_detail/parent_course_detail_screen.dart` | 67 | 13 | 7 | 1 | 2 |
| `parent/learning/homework/parent_homework_detail_screen.dart` | 60 | 14 | 9 | 0 | 1 |
| `student/learning/explore_courses_screen.dart` | 39 | 15 | 9 | 1 | 1 |
| `student/learning/lesson_detail/widgets/lesson_exercise_section.dart` | 34 | 13 | 4 | 0 | 1 |
| `parent/schedule/widgets/session_progress_card.dart` | 35 | 10 | 4 | 1 | 0 |
| `student/schedule/widgets/daily_goals_section.dart` | 34 | 13 | 1 | 0 | 1 |
| `parent/schedule/widgets/session_detail_dialogs.dart` | 28 | 10 | 10 | 1 | 0 |
| `parent/learning/insights/parent_learning_insights_screen.dart` | 32 | 10 | 4 | 1 | 2 |
| `parent/learning/progress/parent_progress_screen.dart` | 29 | 11 | 5 | 0 | 1 |
| `parent/learning/parent_learning_screen.dart` | 30 | 7 | 4 | 1 | 0 |
| `parent/schedule/widgets/session_detail_header.dart` | 33 | 4 | 3 | 1 | 0 |
| `student/achievement/widgets/achievements_hero_banner.dart` | 34 | 2 | 1 | 0 | 0 |
| `parent/learning/progress/widgets/course_progress_card.dart` | 22 | 6 | 8 | 0 | 0 |
| `student/achievement/widgets/certificate_card.dart` | 25 | 6 | 4 | 0 | 0 |
| `parent/learning/homework/widgets/homework_item_card.dart` | 24 | 4 | 6 | 0 | 0 |
| `parent/learning/class_detail/widgets/class_lesson_timeline_widget.dart` | 26 | 5 | 3 | 0 | 0 |
| `parent/insights_inbox/widgets/insight_card_item.dart` | 27 | 5 | 0 | 2 | 0 |
| `parent/home/widgets/action_required_section.dart` | 24 | 9 | 0 | 0 | 0 |
| `parent/schedule/widgets/session_content_timeline.dart` | 26 | 5 | 2 | 0 | 0 |
| `parent/learning/homework/widgets/graded_homework_summary_card.dart` | 19 | 6 | 6 | 0 | 0 |
| `student/learning/widgets/quiz/question_review_card.dart` | 20 | 7 | 3 | 0 | 0 |
| `parent/home/widgets/learning_analytics_card.dart` | 14 | 13 | 0 | 2 | 0 |
| `student/learning/widgets/quiz/quiz_progress.dart` | 13 | 5 | 8 | 0 | 1 |
| `student/learning/widgets/quiz/academic_score_hero.dart` | 20 | 3 | 3 | 0 | 0 |

### 6.3 Lưu ý khác

- `AppSpacing` hiện có 4/8/12/16/24/32/48/64/80. Yêu cầu giai đoạn 3 là 4/8/16/24/32, cần quyết định giữ hay bỏ mức 12 (`AppSpacing.md`, cũng là `listItemSpacing`) và 48 trở lên.
- Ứng dụng có 5 ngôn ngữ (vi, en, de, pt, uk). Kiểm tra chữ dài ở cả tiếng Việt và tiếng Đức.
- Có chuỗi viết cứng ngoài l10n (ví dụ "ELEVATING EDUCATION" ở splash). Không đổi khi redesign trừ khi được yêu cầu.
- `StudentAssignmentDetailScreen` đang có thay đổi logic chưa commit trong working tree, cần tách khỏi commit redesign.
- Hai điểm mở thành phần nổi không gắn với màn nào: `QuizProgress` (bảng câu hỏi) và `showBottomSheetDialog` trong `lib/widgets/`. Có vẻ là code không còn dùng; màn ghi "không rõ" ở mục 3.
- Mobile không có luồng thanh toán và chia sẻ màn hình; redesign không được thêm.

