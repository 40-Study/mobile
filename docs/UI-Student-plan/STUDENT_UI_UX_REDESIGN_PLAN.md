# Plan cải tổ UI/UX role Học sinh (mobile)

> Ngày lập: 01/12/2026 · Branch gốc: `fix/security-hardening` @ `5b757ff`
> Quyết định đã chốt với người dùng:
> 1. Phạm vi: **sắp lại điều hướng + làm mới giao diện**.
> 2. Tab dưới: **Trang chủ · Học tập · Lịch · Cộng đồng · Tôi**, bỏ drawer.
> 3. Phong cách: bám `Design.md` (Soft Card System) + component của role Giáo viên để 3 role đồng bộ.

## 1. Vấn đề hiện tại (đã khảo sát code)

| # | Vấn đề | Bằng chứng |
|---|---|---|
| 1 | Tính năng bị giấu, khó tìm | Điểm và Điểm danh chỉ là icon trên AppBar tab Lịch (`schedule_screen.dart:117,137`). Bài tập chỉ vào từ "Xem tất cả" ở Trang chủ. |
| 2 | Drawer quá tải, trộn nhiều loại | `app_drawer.dart` + `_extraDrawerEntries`: Thông báo, Đã lưu, Tìm kiếm, Diễn đàn, BXH, Cuộc thi, Xu, Voucher, Xác thực chứng chỉ, Cài đặt, Trợ giúp, Đăng xuất. |
| 3 | Tab "Tài khoản" gần như trống | `profile_screen.dart` chỉ có mục Portfolio (ẩn ở QA/prod). Hồ sơ, bảo mật, gia đình, cài đặt nằm rải rác. |
| 4 | Tab "Thành tích" chiếm 1 tab dù dùng ít | Thành tích, chứng chỉ, huy hiệu phù hợp hơn khi đặt trong "Tôi". |
| 5 | Điều hướng tab bằng số cứng | `home_screen.dart` gọi `onNavigateToTab(1..4)`: đổi thứ tự tab là vỡ. |
| 6 | Giao diện không đồng nhất giữa các màn | Mỗi màn tự dựng header, card, empty/error state; nhiều chuỗi tiếng Việt viết cứng; màu cứng `slate*`. |
| 7 | 45 màn hình học sinh | Phase C (diễn đàn, cuộc thi, ví…) làm nhanh để đủ chức năng, giao diện còn thô. |

## 2. Kiến trúc điều hướng mới

### 2.1 Thanh tab dưới

| Tab | Nội dung | Màn hiện có được đưa vào |
|---|---|---|
| **Trang chủ** | Lời chào, live đang diễn ra, học tiếp, việc hôm nay (lịch, bài tập sắp hạn, mục tiêu ngày), lưới lối tắt, gợi ý khoá học | `home_screen`, `LiveNowSection` |
| **Học tập** | Thanh phân đoạn: **Khoá học · Bài tập · Điểm · Đã lưu** | `learning_screen`, `student_assignments_screen`, `student_grades_screen`, `bookmark_screen` (+ khám phá, tất cả khoá học, chi tiết khoá, bài học, quiz) |
| **Lịch** | Lịch tháng/ngày, buổi live, mục tiêu ngày, **Điểm danh** thành mục rõ ràng | `schedule_screen`, `daily_goals_screen`, `student_attendance_screen` |
| **Cộng đồng** | Thanh phân đoạn cuộn ngang: **Diễn đàn · Nhóm · Bạn bè · Xếp hạng · Cuộc thi** | `discussion_forum_screen`, `groups_screen`, `friends_screen`, `leaderboard_screen`, `student_contests_screen` |
| **Tôi** | Thẻ hồ sơ + cấp độ; nhóm **Thành tích** (thành tích, chứng chỉ, huy hiệu); **Ví** (xu, voucher); **Tài khoản** (sửa hồ sơ, bảo mật, gia đình, hồ sơ công khai); **Ứng dụng** (cài đặt, ngôn ngữ, giao diện, trợ giúp, xác thực chứng chỉ); Đăng xuất | `profile_screen`, `achievement_screen`, `all_*`, `coins_screen`, `my_vouchers_screen`, `family_link_screen`, `settings_screen`, `help_center_screen`, `certificate_verify_screen` |

### 2.2 Header chung (`StudentAppHeader`)
- Bỏ nút mở drawer.
- Bên phải: **Tìm kiếm** + **Tin nhắn** (badge chưa đọc) + **Thông báo** (có badge). Avatar mở tab Tôi.
- Mỗi tab có tiêu đề riêng, cùng kiểu.

### 2.3 Điều hướng giữa tab
- Thay `onNavigateToTab(int)` bằng `StudentTab` enum (`onNavigateToTab(StudentTab.schedule)`) và cho phép mở thẳng phân đoạn con (`StudentLearningSection.assignments`).
- Deep link / thông báo mở đúng tab + phân đoạn.

## 3. Bộ component dùng chung

Rút component của role Giáo viên (`teacher_surface.dart`, `teacher_widgets.dart`) thành bộ dùng chung trong `lib/widgets/app_surface/`; teacher giữ tên cũ qua typedef để không phải sửa hàng loạt.

| Component | Dùng cho |
|---|---|
| `AppSurface` (từ `TeacherSurface`) | Thẻ nền mềm — chỉ dùng cho nội dung trọng tâm, không bọc mọi section |
| `AppActionTile` (từ `TeacherActionTile`) | Dòng menu có icon, tiêu đề, phụ đề, mũi tên |
| `AppSectionTitle` | Tiêu đề nhóm |
| `AppAsyncView` / `AppErrorView` / `EmptyState` | Trạng thái tải / lỗi / rỗng thống nhất, có nút Thử lại |
| `AppSegmentedTabs` (mới) | Thanh phân đoạn cho Học tập, Cộng đồng |
| `QuickActionGrid` (mới) | Lưới lối tắt ở Trang chủ |
| `StatPill`, `StatusChip` (mới) | Số liệu nhỏ, trạng thái (đã nộp, quá hạn, đang live…) |

Quy tắc giao diện (áp cho mọi màn được sửa):
- **Hạn chế card** (tránh giao diện "kiểu AI"): mặc định list phẳng trên nền trang, ngăn bằng divider/khoảng trắng; card chỉ cho 1–2 nội dung trọng tâm mỗi màn; không card lồng card, không mỗi dòng một card; không gradient trang trí, emoji, vòng tròn màu sau mọi icon; phân cấp bằng typography và khoảng trắng.
- Màu chỉ lấy từ `ColorScheme`/token; không `Colors.white`, không `slate*` cứng.
- Khoảng cách từ `AppSpacing`; bo góc, đổ bóng theo Design.md.
- Vùng bấm ≥ 48dp; không tràn ở 320px và text scale 2.0; dark mode đủ tương phản.
- Mọi chuỗi mới hoặc chuỗi nằm trong màn đang sửa đều qua l10n (vi + en).
- Mọi danh sách có kéo làm mới; lỗi khi làm mới giữ dữ liệu cũ.

### 3.1 Phong cách mềm và animation dùng chung (chốt 01/12/2026)
- Wireframe chuẩn: https://claude.ai/artifact/Wombw4te2AKAiLnfMydC3i — nhóm nội dung bo 20 trên nền tông, chip/nút viên thuốc, header lớn thu gọn khi cuộn, **giữ Drawer làm menu phụ** (mở từ avatar).
- Bộ motion dùng chung `lib/widgets/motion/`: token thời lượng/curve, `AppFadeSlideIn`, `AppPressable`, `AppAnimatedSwitcher`, chuyển trang fade-through/shared-axis, header co giãn, badge bật, checkbox gạch chữ, skeleton shimmer; tôn trọng reduce motion.

## 4. Thiết kế từng tab (tóm tắt)

**Trang chủ** (bỏ lưới lối tắt; thêm "Việc cần làm hôm nay")
1. Lời chào + chuỗi ngày học (streak) + điểm xu.
2. `LiveNowSection` (ẩn khi không có).
3. Thẻ "Học tiếp" (hoặc "Khám phá khoá học" khi chưa có).
4. "Hôm nay": lịch học, bài tập sắp hạn (tối đa 3), mục tiêu ngày; mỗi mục có "Xem tất cả" sang đúng tab/phân đoạn.
5. Lưới lối tắt 4×2: Bài tập, Điểm, Điểm danh, Diễn đàn, Cuộc thi, Bạn bè, Ví xu, Đã lưu.
6. Thành tích gần đây (rút gọn).

**Học tập**: phân đoạn trên cùng; "Khoá học" giữ bộ lọc hiện có; "Bài tập" dùng lại màn danh sách bài tập (lọc cần làm / đã nộp / đã chấm, báo bài nộp trên web); "Điểm"; "Đã lưu".

**Lịch**: lịch + danh sách buổi trong ngày; mục "Điểm danh" thành thẻ có tỉ lệ chuyên cần, bấm vào xem chi tiết; mục tiêu ngày giữ nguyên.

**Cộng đồng**: phân đoạn cuộn ngang; Diễn đàn có nút tạo bài nổi; Nhóm có nút tạo nhóm; Bạn bè có badge lời mời trên nhãn; Cuộc thi chia "Đang diễn ra / Sắp tới / Đã tham gia".

**Tôi**: thẻ hồ sơ (avatar, tên, cấp độ, xu) → các nhóm menu như mục 2.1.

## 5. Kế hoạch thực hiện

Chia gói song song (Claude agent làm, Codex review chéo từng gói, như đợt sửa bug).

| Giai đoạn | Gói | Nội dung | File sở hữu |
|---|---|---|---|
| 0 | U0 (làm trước, 1 agent) | Bộ component dùng chung + `StudentTab` mới + shell 5 tab + header mới, bỏ drawer | `lib/widgets/app_surface/**`, `teacher_surface.dart`, `teacher_widgets.dart`, `student_shell.dart`, `student_app_header.dart`, `app_drawer.dart` |
| 1 | U1 | Trang chủ | `presentation/home/**` |
| 1 | U2 | Học tập (phân đoạn + bài tập, điểm, đã lưu) | `presentation/{learning,assignments,grades,bookmark}/**` (live room giữ nguyên) |
| 1 | U3 | Lịch + điểm danh | `presentation/{schedule,attendance}/**` |
| 1 | U4 | Cộng đồng | `presentation/{discussions,groups,friends,leaderboard,contests}/**` |
| 1 | U5 | Tôi | `presentation/{profile,achievement,wallet,family,settings,public_profile,portfolio}/**` |
| 2 | Review | Codex review chéo từng gói → sửa | — |
| 3 | Kiểm thử | Cập nhật test bị ảnh hưởng, chạy toàn bộ test, analyze, thêm ca test điều hướng mới vào bộ test case, chạy app kiểm tay | `test/**`, `docs/testing/student-role/**` |

Quy tắc: không đổi bloc/repository/API trừ khi cần cho giao diện; chuỗi l10n thêm qua `l10n_add.py`; mỗi gói tự chạy test của vùng mình bằng `ftest.sh`.

## 6. Rủi ro

| Rủi ro | Cách giảm |
|---|---|
| Nhiều test IT/widget tìm theo chữ hoặc cấu trúc cũ sẽ fail | Mỗi gói sửa test vùng mình; giữ `Key` cho widget quan trọng |
| Bỏ drawer làm mất lối vào nào đó | Bảng ánh xạ mục 2.1 là checklist; test điều hướng kiểm đủ mọi màn |
| Đổi chuỗi sang l10n làm test tìm chữ tiếng Việt fail | Test chạy locale `vi` nên phần lớn vẫn khớp; sửa test khi đổi câu chữ |
| Đổi component teacher ảnh hưởng role Giáo viên | Chỉ đổi tên qua typedef, không đổi giao diện teacher; chạy test teacher |
| Trùng file giữa các gói | U0 làm xong và merge trước giai đoạn 1; bảng sở hữu file ở trên |

## 7. Tiêu chí hoàn thành

- [ ] 5 tab mới, không còn drawer; mọi màn trong bảng 2.1 vào được trong ≤ 2 lần chạm từ tab tương ứng.
- [ ] Trang chủ có lưới lối tắt và "Hôm nay"; Điểm, Điểm danh, Bài tập có lối vào rõ ràng.
- [ ] Mọi màn được sửa dùng bộ component chung; trạng thái tải/lỗi/rỗng thống nhất.
- [ ] Không tràn layout ở 6 viewport (320–1024) × text scale 1.0/1.3/2.0, sáng/tối.
- [ ] Màn được sửa không còn chuỗi tiếng Việt viết cứng (chuyển English hiển thị đúng).
- [ ] `flutter analyze` 0 error/warning; toàn bộ test pass; Codex review không còn blocker/major.

## 8. Quyết định đã chốt (01/12/2026)
- Portfolio: giữ hành vi hiện tại (ẩn ở QA/prod vì backend chưa có API).
- Lối tắt Trang chủ: Bài tập, Điểm, Điểm danh, Diễn đàn, Cuộc thi, Bạn bè, Ví xu, Đã lưu (Tin nhắn ở header).
- Không thanh toán, không AI, không chia sẻ màn hình trên mobile (giữ như cũ).
- Review bằng Claude review agent; test commit trong commit `test(...)` riêng.
