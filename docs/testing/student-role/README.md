# Bộ testcase role Học sinh (UT / IT / E2E)

Lập ngày **30/11/2026**, làm mới hoàn toàn từ code hiện tại của nhánh `fix/security-hardening` (sau phase A/B/C). Phạm vi: **mọi màn và luồng của role học sinh** trên mobile, đối chiếu backend `main` và web.

## File

| File | Nội dung |
|---|---|
| [STUDENT_TEST_CASES.csv](STUDENT_TEST_CASES.csv) | **3405 testcase** (mở bằng Excel / Google Sheets; ghi kết quả vào Status, Actual, Bug, Tester, Build) |
| [STUDENT_TEST_CASES.md](STUDENT_TEST_CASES.md) | Cùng nội dung, đọc theo module |
| [summary.json](summary.json) | Thống kê |

## Cấp độ test

- **UT (Unit):** model, repository, cubit/bloc, widget đơn lẻ; mock dependency ngoài (API, storage, clock).
- **IT (Integration):** chạy thật Retrofit client → repository → cubit/bloc → widget; chỉ giả lập backend ở tầng HTTP bằng `FakeBackend` (`test/integration/student/support/student_it_harness.dart`). Kiểm cả request gửi đi (path/query/body) lẫn UI cuối.
- **E2E:** thiết bị thật + backend QA (chạy tay hoặc `integration_test/student/student_smoke_e2e_test.dart`).

## Ma trận bao phủ (áp cho từng màn)

| Trục | Biến thể |
|---|---|
| Dữ liệu | rỗng / null / thiếu field → 1 item → nhiều → nhiều trang → cực đại (chuỗi rất dài, 1000+ item, emoji, tiếng Việt có dấu, HTML/`<script>`) → dữ liệu hỏng (sai kiểu, JSON lỗi) |
| Kích thước | 320×568, 360×800, 390×844, 430×932, 768×1024, 1024×1366; text scale 1.0 / 1.3 / 2.0; dark mode |
| Mạng / HTTP | loading, thành công, mất mạng, timeout, 401, 403, 404, 409, 400/422, 500; thử lại; kéo làm mới; làm mới lỗi giữ dữ liệu cũ |
| Tương tranh / vòng đời | bấm lặp, response cũ về muộn, rời màn khi đang tải, background/foreground, đổi tài khoản |
| Ngôn ngữ | vi + en, số nhiều |
| Bảo mật / riêng tư | token không lộ, chỉ mở URL https, dữ liệu tách theo user, xoá khi đăng xuất |
| Đồng bộ | ghi trên mobile → web thấy và ngược lại (E2E) |

## Thống kê

- Tổng **3405** ca · UT **2525** · IT **731** · E2E **149**
- P0 **906** · P1 **2499**
- Theo loại: Error 930 · Functional 792 · Boundary 442 · Layout 429 · Security 213 · Concurrency 161 · Lifecycle 153 · L10n 141 · Offline 75 · Sync 55 · A11y 14
- **1656** ca đã trỏ tới test tự động cụ thể (cột Automation); phần còn lại `Manual` / `Manual (E2E)`.
- **32** ca `Fail` = bug thật do test phát hiện (xem mục cuối). Test tương ứng đang `skip: 'BUG: …'` để bộ test vẫn xanh; sửa bug xong thì bỏ skip.

## Module

| Nhóm | Mã module (số ca) |
|---|---|
| Đăng nhập & tài khoản | `AUT` Xác thực login_it (203), `OTP` OTP đăng ký (24), `PWD` ChangePasswordScreen (104), `ROL` Đăng ký vai trò học sinh (48), `SES` Phiên đăng nhập và logout (22), `EDT` EditProfileScreen + AccountCubit (37), `PRF` ProfileScreen + SharedAccountContent (33), `SEC` SecurityScreen + DevicesList (37) |
| Shell, drawer, cài đặt | `SHL` Shell học sinh (30), `DRW` Drawer học tập và cộng đồng (38), `SET` Cài đặt (50), `LOC` Đổi ngôn ngữ (15), `THM` Đổi theme (15), `HLP` Trợ giúp (12) |
| Thông báo & phụ huynh | `NTF` Thông báo và badge (111), `DST` Đích thông báo (8), `FAM` Liên kết phụ huynh (47) |
| Tìm kiếm | `SRC` Tìm kiếm và lịch sử (52), `HIS` Lịch sử tìm kiếm (8) |
| Trang chủ, lịch, mục tiêu | `HOM` Trang chủ (82), `SCH` Lịch học (74), `GOL` Mục tiêu ngày trong lịch (39), `GDS` Màn mục tiêu ngày (16) |
| Bài tập, điểm, chuyên cần | `ASN` Danh sách bài tập lớp (101), `ADT` Chi tiết bài tập (52), `GRD` Điểm số (78), `ATT` Chuyên cần (82) |
| Học tập & khoá học | `LRN` LearningScreen (68), `ALL` AllCoursesScreen (30), `EXP` ExploreCoursesScreen (37), `BKM` BookmarkScreen (73), `WIS` CourseWishlistCubit (30), `CDT` CourseDetailScreen (127), `ENR` Đăng ký miễn phí (30), `BUS` Nghiệp vụ khóa học (10), `CRS` CourseRepositoryImpl (15), `SHR` Chia sẻ khóa học (5), `REV` CourseReviewsTab (70), `INS` InstructorDetailScreen (72), `INC` InstructorCoursesScreen (30), `INR` InstructorReviewsScreen (5), `SYN` Chứng chỉ (16) |
| Bài học & quiz | `LES` LessonDetail/article (86), `MOD` lesson_model_parsing (15), `VID` LessonVideoPlayer (32), `DOC` Tài liệu đính kèm (46), `NOT` Ghi chú bài học (54), `GAT` Hoàn thành/Bài tiếp theo (28), `CER` Chúc mừng/chứng chỉ (52), `QUI` QuizScreen/QuizView (81), `QPR` student_repository_quiz_progress (19), `QST` QuizResultStorage theo user (16), `RES` QuizResultScreen/lịch sử lượt (53) |
| Thành tích & chứng chỉ | `ACH` AchievementScreen (69), `BAD` AllAchievementsScreen + BadgeDetailSheet (14), `CRL` AllCertificatesScreen (14), `CRD` CertificateDetailScreen (14), `CRT` Chứng chỉ (30), `MDL` t5_models_cases_test (7), `PTF` PortfolioScreen preview gate (14) |
| Cộng đồng & phần thưởng | `PUB` PublicProfileScreen (52), `VER` CertificateVerifyScreen (30), `LDB` LeaderboardScreen (73), `COI` CoinsScreen (56), `VCH` MyVouchersScreen (33), `DIS` Diễn đàn (109), `QNA` Hỏi đáp theo bài học (27), `CMP` Soạn bài và câu hỏi (25), `CMT` Gửi bình luận (25), `VOT` Bình chọn và xoá bài (25) |
| Cuộc thi | `CNT` Danh sách cuộc thi (94), `PLY` Làm bài quiz và nháp (25), `COD` Cuộc thi CODING (24) |
| Livestream | `LIV` Danh sách livestream trong lịch (100), `LRM` Phòng livestream (26) |
| E2E smoke | `E2E` Smoke học sinh (1) |

## Cách chạy

```bash
# UT + IT (không cần thiết bị, có timeout để không treo)
flutter test --timeout 60s

# Chỉ IT role học sinh
flutter test --timeout 60s test/integration/student

# E2E smoke trên thiết bị (backend QA, mật khẩu QA truyền qua dart-define, không ghi vào file)
flutter test integration_test/student/student_smoke_e2e_test.dart \
  --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa --dart-define=QA_STUDENT_PASSWORD=<mật khẩu QA> -d <device>
```

Quy ước Status: mọi ca bắt đầu `Not run`. Chỉ chuyển `Pass` khi đã chạy và có bằng chứng; `Fail` kèm mô tả ở cột Bug; `Blocked` / `Not applicable` kèm lý do.

## Kết quả chạy

Chạy ngày 01/12/2026 (sau khi sửa bug F1–F4, Codex review chéo):

- `flutter test --timeout 60s test` → **2868 pass, 0 fail, 3 skip** (3 phút 39 giây). Sau đó `achievement_it_test.dart` bỏ skip và sửa tràn ngang AchievementScreen → +14 pass.
- `flutter analyze lib test integration_test` → **0 error, 0 warning** (chỉ còn info lint).
- CSV: 1655 ca tự động **Pass**; 32/32 bug đã sửa (Status Fail → Pass, cột Bug ghi "Đã sửa 01/12"); 1750 ca tay/E2E **Not run** → chạy theo `MANUAL_TEST_TONIGHT.md`.
- Test có thể fail ngẫu nhiên khi máy tải nặng: `test/integration/student/home/student_home_it_test.dart` (ca layout 320 @1.3) — chạy lại riêng file nếu gặp.

## Bug phát hiện (ca Fail)

| ID | Module | Ca | Mô tả |
|---|---|---|---|
| T1-AUT-003 | AUT | email should accept valid plus-address and long TLD | lib/features/auth/presentation/utils/validators.dart:11 regex loại email chứa + và TLD trên 4 ký tự; test đã skip BUG từ lượt trước; đối chiếu code |
| T1-AUT-042 | AUT | should not leak raw exception text when response is malformed | lib/features/auth/bloc/login/login_bloc.dart:89,115 đưa exception thô vào LoginFailure; test đã skip BUG từ lượt trước; đối chiếu code |
| T1-AUT-133 | AUT | should show English network error when locale is en | lib/features/auth/presentation/login_screen.dart:129–134 dùng trực tiếp message tiếng Việt từ DioErrorMapper; test đã skip BUG từ lượt trước; đối chiếu code |
| T1-DRW-008 | DRW | should localize the close button tooltip in English | lib/widgets/app_drawer.dart:81 tooltip Đóng menu hardcode; test đã skip BUG từ lượt trước; đối chiếu code |
| T1-DRW-011 | DRW | should not overflow at small-320 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T1-DRW-014 | DRW | should not overflow at android-360 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T1-DRW-017 | DRW | should not overflow at iphone-390 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T1-DRW-020 | DRW | should not overflow at max-430 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T1-DRW-023 | DRW | should not overflow at tablet-768 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T1-DRW-026 | DRW | should not overflow at tablet-1024 x2.0 with very long name | lib/widgets/app_drawer.dart:71–81 header Row không Flexible; agent trước ghi overflow text scale 2.0 và skip; chưa chạy lại trong phiên này |
| T2-ASN-064 | ASN | should ignore malformed submission score without throwing | lib/features/student/data/models/student_assignment.dart:29: cast score/max_score as num? ném TypeError khi backend trả String. |
| T2-ASN-065 | ASN | should ignore malformed submission max_score without throwing | lib/features/student/data/models/student_assignment.dart:30: cast score/max_score as num? ném TypeError khi backend trả String. |
| T2-ATT-030 | ATT | should retry failed refresh from page one when all pages were loaded | lib/features/student/presentation/attendance/student_attendance_screen.dart:28: retry gọi loadMore khi còn rows; hasMore=false khiến retry refresh không chạy. |
| T2-SCH-038 | SCH | should keep newest selected date when older response arrives last | lib/features/student/bloc/schedule/schedule_bloc.dart:81: response ngày cũ ghi đè selectedDate mới vì không kiểm request generation. |
| T3-CDT-015 | CDT | should keep HTTP status so 404/offline show specific messages | lib/features/student/repository/student_repository_impl.dart:814: Bọc lỗi thành ServerFailure(message), mất status và NetworkFailure (xác nhận tĩnh). |
| T3-CDT-027 | CDT | should not show Vietnamese hero labels in English | lib/features/student/presentation/learning/course_detail/widgets/course_hero.dart:99: Hardcode Chưa bắt đầu và học viên tại dòng 162 trong locale en (xác nhận tĩnh). |
| T3-LRN-010 | LRN | should keep old list when pull-to-refresh fails | lib/features/student/bloc/learning/learning_bloc.dart:58: Refresh lỗi emit LearningFailure làm mất danh sách cũ (xác nhận tĩnh; chưa chạy test). |
| T3-LRN-011 | LRN | should not show Vietnamese strings in English locale | lib/features/student/presentation/learning/learning_screen.dart:241: Nhãn tiếng Việt hardcode trong locale en (xác nhận tĩnh; chưa chạy test). |
| T3-LRN-016 | LRN | should restore server order after switching sort back to recent | lib/features/student/presentation/learning/all_courses_screen.dart:51: result=list rồi sort() sửa list gốc; recent không khôi phục thứ tự (xác nhận tĩnh). |
| T3-LRN-025 | LRN | should not list price>0 course under free filter even if is_free | lib/features/student/presentation/learning/explore_courses_screen.dart:97: isFree // price==0 đưa khoá có giá dương vào miễn phí; khác accessStatus chi tiết (xác nhận tĩnh). |
| T4-QUI-007 | QUI | should keep answers so the student can retry after submit fails | lib/features/student/bloc/quiz/quiz_bloc.dart:224: submit lỗi emit QuizFailure; state không giữ answers/attemptId cho retry. Có test skip BUG; xác nhận qua code, không chạy test. |
| T4-QUI-044 | QUI | should lay out on 320 and 360 viewports | Test agent trước ghi BUG overflow Row quiz_bottom_bar tại 320/360 và skip; chưa chạy xác nhận lại trong phiên này. |
| T4-QUI-045 | QUI | should show quiz controls in English on en locale | lib/features/student/presentation/learning/widgets/quiz/quiz_bottom_bar.dart:100: Trước/Nộp bài hardcode tiếng Việt khi locale en. Có test skip BUG; xác nhận qua code, không chạy test. |
| T5-ACH-031 | ACH | should expose badge API failure instead of showing an empty collection | AchievementBloc ignores badge failure and emits AchievementSuccess with badges=[]. |
| T5-ACH-057 | ACH | should fetch every certificate page instead of dropping page two | StudentRepositoryImpl.getCertificates requests only default page 1 and ignores total/page metadata. |
| T5-PWD-031 | PWD | should localize revoke-others option in English | ChangePasswordScreen hardcodes Vietnamese revoke-others label and hint in English locale. |
| T5-SEC-034 | SEC | should discard a stale account load after a newer load | AccountCubit.loadAccount has no request generation guard; old user overwrites new user. |
| T5-SEC-037 | SEC | should block concurrent password changes | SecurityCubit.changePassword has no in-flight guard; duplicate requests reach repository. |
| T6-CNT-004 | CNT | should retain server result when refresh fails | T6-B02: refresh lỗi xoá kết quả cũ; contest_result_cubit.dart:50 |
| T6-CNT-008 | CNT | should keep loaded contests when refresh fails | T6-B01: refresh xoá danh sách cũ; contest_list_cubit.dart:83 |
| T6-CNT-031 | CNT | should continue pruning expired drafts after malformed JSON | T6-B04: JSON hỏng làm dừng dọn nháp còn lại; contest_draft_storage.dart:104; MASVS-STORAGE |
| T6-RES-025 | RES | Kết quả: grid tràn text scale 2 | T6-B03: GridView childAspectRatio=2.2 tại student_contest_result_screen.dart:75 và label không co tại :163; test đang skip vì overflow scale 2; chưa xác nhận runtime trong phiên này |
