# Kế hoạch: Học sinh mobile ↔ web — bỏ dữ liệu giả và bổ sung tính năng

> Nhánh: `fix/security-hardening` · Backend đối chiếu: `main` `72e8e6a` · Web đối chiếu: `main` `7e3e6b8`
> Ngày lập: 2026-11-30 · Phạm vi: **role học sinh** (shell học sinh, các màn dùng chung tài khoản)
> Liên quan: `docs/CROSS_PLATFORM_FLOW_PARITY_FIX_PLAN.md`, `docs/QA_MANUAL_UI_SCRIPT.md`

---

## 1. Mục tiêu

1. Bản QA/prod (preview tắt) **không còn số liệu hoặc nội dung bịa**: chỉ hiện dữ liệu server, hoặc trạng thái "Chưa có dữ liệu" / "Chưa khả dụng".
2. Nối các API backend **đã có** để mobile làm được những việc học sinh vẫn làm trên web.
3. Lập danh sách tính năng web chưa có trên mobile, xếp ưu tiên, và chỉ làm khi đã thống nhất phạm vi.

**Ngoài phạm vi:** không sửa code backend; không làm luồng mua khoá trả phí (giỏ hàng, thanh toán), giữ quyết định "mua trên web".

## 2. Nguyên tắc chung (áp cho mọi mục)

- Không bịa giá trị dự phòng: thiếu dữ liệu thì ẩn dòng hoặc ghi "Chưa có dữ liệu" (giống quy tắc đã dùng ở P0-1, P0-2).
- Dữ liệu mẫu chỉ hiện khi `kPreviewDataEnabled`, và phải có nhãn DEMO.
- Chuỗi mới đều đi qua l10n (vi + en), key có prefix `student*`.
- Repository trả `ApiResult<T>`; state chỉ giữ `Failure`, UI map `Failure` sang câu l10n; chặn bấm lặp và bỏ response cũ về muộn (`.claude/rules/bloc.md`).
- Mỗi mục có test: repository (dùng fake Dio, kiểm path, query, mapping), bloc/cubit, widget (vi + en, trạng thái rỗng, lỗi, thử lại).
- Kiểm tra cuối mỗi mục: `make gen` (nếu đổi retrofit/freezed), `flutter gen-l10n`, `flutter analyze` (0 error/warning), `flutter test`. Khôi phục `pubspec.lock` sau codegen. Chỉ `dart format` các file đã sửa.

---

## 3. Phase A — Bỏ dữ liệu giả (P0, chỉ sửa mobile)

| Mã | Màn / file | Hiện trạng | Cách sửa | Tiêu chí nghiệm thu |
|---|---|---|---|---|
| **A1** | Bài học → tab Nội dung · `lesson_detail/widgets/lesson_content_section.dart` | Tiến độ cố định 65%, thời gian học tính theo 65%, 3 "Mục tiêu bài học" viết cứng | Tiến độ lấy từ `lesson.progress` (`progressPercentage`); không có thì chỉ hiện "Đã hoàn thành" / "Chưa học". Mục tiêu lấy từ `lesson.description`; không có thì ẩn cả khối | Bài chưa có progress không hiện %; không còn 3 câu mục tiêu cố định |
| **A2** | Mục nội dung bài · `widgets/lesson_detail/lesson_content_item.dart` | Mở ra hiện mục con giả ("Dễ học, dễ đọc", "Đa nền tảng"); không có thời lượng thì hiện `0:30` | Bỏ phần mở rộng giả; thời lượng = 0 thì ẩn; nhãn loại đúng (`article` → Bài viết, `exercise` → Bài tập, `quiz` → Quiz) | Không còn mục con giả; không có "0:30" bịa |
| **A3** | Chi tiết khoá → tab Giảng viên · `course_detail/widgets/course_instructor_tab.dart` | "12 khóa học • 15k học viên", chỉ số 12 / 4.8 / 15k cố định | Tạm ẩn khối chỉ số; khi xong B4 thì lấy từ `public-profile.stats` | Không còn số cố định |
| **A4** | Thành tích → biểu đồ tuần · `achievement/widgets/learning_trend_chart.dart` | `weeklyStudyHours ?? [30, 45, 60, 50, 80, 105, 70]`; backend không trả field này nên **luôn** là số giả | Không có dữ liệu thì hiện "Chưa có dữ liệu" thay cho biểu đồ; chỉ hiện tổng `total_study_time_minutes` | Biểu đồ không còn số giả |
| **A5** | Thành tích → XP · `student_stats_model.dart`, `stats_hero_card.dart`, `academic_journey_timeline.dart`, `weekly_achievement_card.dart` | `level_progress` được map vào `nextLevelXp`; dự phòng `1000` | Đọc service backend để xác định `level_progress` là % hay XP, rồi map đúng; bỏ dự phòng `1000` | Thanh XP khớp web cùng tài khoản |
| **A6** | Tất cả chứng chỉ · `all_certificates_screen.dart`, `certificate_card.dart` | "Giảng viên ForteX", `FTX-2026-${8800+i}`, `FTX-2026-8819`, tiến độ 65%, 24 và 16 bài | Chỉ dùng field của `CertificateModel`; thiếu thì ẩn dòng; chứng chỉ đã cấp mới hiện, không tạo "đang học 65%" | Không còn số chứng chỉ, giảng viên hay số bài bịa |
| **A7** | Trang chủ → Tiếp tục học · `home/widgets/continue_learning_card.dart` | Không có tên giảng viên thì hiện "ForteX" | Thiếu thì ẩn dòng giảng viên | Không còn "ForteX" |
| **A8** | Tìm kiếm · `bloc/search/search_state.dart`, `search_bloc.dart`, `domain/search_recommendation_engine.dart` | Lịch sử mặc định `Flutter/Bloc/UI Design` và không được lưu; từ khoá xu hướng cố định; 5 khoá dự phòng giả có id giả (bấm vào báo lỗi) | Lịch sử bắt đầu rỗng, lưu `SharedPreferences` theo `userId` (đăng xuất thì xoá); bỏ "xu hướng" (backend không có API); bỏ khoá dự phòng giả, API rỗng thì hiện trạng thái rỗng | Tài khoản mới không có lịch sử giả; đổi tài khoản không lẫn; không còn khoá giả |
| **A9** | Trợ giúp · `settings/help_center_screen.dart`, `student_shell.dart:140` | Hotline `1900 xxxx xx`; Live chat và nút Help trong drawer bấm không làm gì | Ẩn hotline cho tới khi có số thật; Live chat ghi "(Chưa khả dụng)"; nút Help trong drawer mở `HelpCenterScreen` | Không còn số giả, không còn nút bấm im lặng |
| **A10** | Portfolio · `portfolio/*` | Toàn bộ `kMock*`; nút xuất PDF là TODO | Backend chưa có API: ẩn lối vào Portfolio ở Hồ sơ khi preview tắt; preview bật thì giữ, có banner DEMO | Bản QA không thấy Portfolio giả |

**Giữ nguyên:** `data/mock/mock_course_detail_data.dart` (chỉ chạy khi preview bật và id bắt đầu bằng `mock_`).

---

## 4. Phase B — Nối API backend đã có (P1)

### B1. Nội dung bài viết (`article`)
- **Hiện trạng:** `LessonContentModel` không có `article_body`, nên bài dạng bài viết trên mobile không có nội dung.
- **API:** nội dung bài học đã trả `article_body` (xem `CreateLessonContentDTO`).
- **Làm:** thêm `@JsonKey(name: 'article_body') String? articleBody` vào model (freezed, chạy `make gen`). Ở tab Nội dung, render văn bản (markdown hoặc text; nếu cần package markdown thì hỏi trước khi thêm dependency).
- **Nghiệm thu:** mở `[QA] Khoá miễn phí` → Bài 1 thấy "Nội dung bài học dùng để kiểm thử."

### B2. Ghi chú bài học
- **API:** `GET/POST /api/lessons/:lessonId/notes`, `PUT/DELETE /api/notes/:id`, `GET /api/courses/:courseId/notes`.
  DTO: `id, lesson_id, lesson_title, section_id, section_title, course_id, timestamp_seconds, content, created_at, updated_at`; tạo bằng `{timestamp_seconds, content}`.
- **Làm:** `NoteApiClient` (retrofit) và `NoteRepository`; `LessonNotesCubit` có tải, thêm, sửa, xoá, chặn bấm lặp và bỏ response cũ. Mốc thời gian lấy từ vị trí video hiện tại (thay cho `'02:45'`). Bài không có video thì không gắn mốc.
- **Nghiệm thu:** ghi chú tạo trên mobile hiện trên web và ngược lại; tắt mạng thì báo lỗi, không mất nội dung đang gõ.

### B3. Đánh giá khoá học
- **API:** `GET /api/courses/:courseId/reviews` (công khai), `POST` (cần đăng nhập), `PUT/DELETE /api/reviews/:id`, `POST/DELETE /api/reviews/:id/reaction`. Retrofit đã có sẵn trong `course_api_client.dart`.
  DTO: `id, user_id, user_name, avatar_url, rating, comment, created_at, helpful_count, user_reaction`; tạo bằng `{rating, comment}`.
- **Làm:** tab Đánh giá tải danh sách có phân trang. Học sinh đã ghi danh được viết, sửa, xoá đánh giá của mình; có nút "Hữu ích". Map mã lỗi backend (chưa ghi danh, đã đánh giá) sang câu l10n.
- **Nghiệm thu:** danh sách và điểm trung bình khớp web; viết đánh giá trên mobile thì web thấy; bấm gửi 2 lần chỉ tạo 1 request.

### B4. Trang giảng viên
- **API:** `GET /api/teachers/:id/public-profile` (công khai). DTO: `full_name, avatar_url, bio, is_verified, joined_at, profile_hidden, specialization, education, experience_years, department, stats, courses`.
- **Làm:** `InstructorDetailScreen`, `InstructorCoursesScreen` dùng dữ liệu này (bỏ `course_1…`, "Hà Nội", kỹ năng cứng). `profile_hidden = true` thì chỉ hiện tên. `InstructorReviewsScreen`: backend không có review theo giảng viên, nên gộp review từ các khoá của giảng viên, hoặc ẩn mục này (chốt khi làm).
- **Nghiệm thu:** trang giảng viên teacher1 khớp web `/teachers/[id]`; bấm khoá học mở đúng khoá.

### B5. Điểm số (web `my-grades`)
- **API:** `GET /api/me/grades`, `GET /api/me/grades/class/:classId`. Đọc DTO trong `grade_handler.go` trước khi code.
- **Làm:** màn "Điểm của tôi" (mở từ Thành tích hoặc Hồ sơ): điểm theo lớp, bấm vào xem chi tiết lớp; có trạng thái rỗng, lỗi, thử lại.
- **Nghiệm thu:** điểm khớp web cùng tài khoản.

### B6. Điểm danh (web `my-attendance`)
- **API:** `GET /api/me/attendances`.
- **Làm:** màn "Chuyên cần": danh sách buổi học và trạng thái có mặt / vắng / muộn, tỷ lệ theo lớp; mở từ Lịch học.
- **Nghiệm thu:** khớp web.

### B7. Bài tập lớp (đã làm, chưa commit)
- `/api/me/assignments`: Trang chủ hiện trạng thái nộp trên web, màn chi tiết, trang "Xem tất cả" có 4 tab.
- **Còn lại:** nhận thông báo khi giáo viên chấm bài (kiểm tra `notification_type` tương ứng); hiện tên lớp (cần nguồn `class_id` → tên lớp).

---

## 5. Phase C — Tính năng web chưa có, cần chốt phạm vi trước (P2)

| Mã | Tính năng | API backend | Ghi chú / độ lớn |
|---|---|---|---|
| C1 | Hỏi đáp, thảo luận theo bài học (web `lesson-qna`, `/discussions`) | `GET /lessons/:lessonId/discussions`, `GET/POST /discussions`, `POST /discussions/:slug/comments`, vote | Vừa. Tab "Hỏi đáp" trong bài học và trang diễn đàn |
| C2 | Bảng xếp hạng | `GET /leaderboard`, `/leaderboard/me`, `/leaderboard/classes` | Nhỏ đến vừa. Có chế độ ẩn danh theo cài đặt |
| C3 | Cuộc thi (danh sách, làm bài, kết quả, chứng chỉ) | `/contests/*` (22 route) | Lớn. Quiz contest làm được trên mobile; coding contest để web |
| C4 | Xu, voucher của tôi | `/coins`, `/vouchers` | Nhỏ, chỉ xem |
| C5 | Hồ sơ công khai người khác, xác thực chứng chỉ | public profile, `certificates/verify` | Nhỏ |
| C6 | Livestream (vào phòng học trực tiếp) | LiveKit | Lớn. Hiện mobile chỉ mở Lịch học |

## 6. Phase D — Để sau hoặc giữ trên web

Bạn bè, nhóm, tin nhắn; AI chat; giỏ hàng, thanh toán, đơn hàng; bài tập code và sandbox trong bài học. Lý do: cần trình soạn code, cần realtime, hoặc là quyết định sản phẩm "mua trên web".

---

## 7. Cần hỏi backend (không chặn Phase A)

1. Ý nghĩa của `level_progress` (% hay XP trong cấp) và XP cần để lên cấp kế tiếp (A5).
2. Có thể thêm số giờ học theo ngày trong tuần không (`weekly_study_hours`, cho A4)?
3. Môi trường QA có trả link tài liệu `https` không (mobile chỉ mở link `https`)?
4. `/me/assignments` có thể trả kèm `class_name` không (B7)?

---

## 8. Chia việc và review

| Gói | Mục | Người làm | Review chéo |
|---|---|---|---|
| G1 | A1, A2, B1 (bài học) | Agent 1 | Codex |
| G2 | A3, B4 (giảng viên) | Agent 2 | Codex |
| G3 | A4, A5, A6, A7 (thành tích, chứng chỉ, trang chủ) | Agent 3 | Codex |
| G4 | A8, A9, A10 (tìm kiếm, trợ giúp, portfolio) | Agent 4 | Codex |
| G5 | B2, B3 (ghi chú, đánh giá) | Agent 5 | Codex |
| G6 | B5, B6 (điểm, điểm danh) | Agent 6 | Codex |

- Các gói không chung file code. ARB thì mỗi gói dùng prefix key riêng; điều phối gộp và chạy `gen-l10n` (tránh hai agent ghi đè nhau).
- Codex review từng gói (chỉ đọc). Điều phối chạy `flutter test`, vì sandbox của Codex không chạy được test.
- Thứ tự: **A** (G1, G3, G4 song song) → **B** (G2, G5, G6) → chốt **C** với bạn.

## 9. Rủi ro

- Đổi model freezed (B1) phải chạy `make gen`, ảnh hưởng nhiều file generated.
- Test cũ đang assert theo số giả (vd 65%, `FTX-2026`), nên phải sửa test cùng lúc với code.
- Màn chứng chỉ và thành tích có nhiều widget lồng nhau; bỏ dữ liệu giả có thể làm layout trống, nên cần thiết kế trạng thái "Chưa có dữ liệu".

## 10. Theo dõi

| Mã | Trạng thái | Người làm / review | Ghi chú |
|---|---|---|---|
| A1, A2, B1 | Code xong, đã review, chờ nghiệm thu | Claude G1 / Codex | Tiến độ đọc `watched_pct`; `article_body` (HTML) hiển thị dạng text |
| A3, B4 | Code xong, đã review, chờ nghiệm thu | Claude G2 / Codex | `public-profile`; màn review theo giảng viên ẩn (không có API) |
| A4–A7 | Code xong, đã review, chờ nghiệm thu | Claude G3 / Codex | `level_progress` là % trong cấp; không có XP mốc cấp |
| A8–A10 | Code xong, đã review + sửa, chờ nghiệm thu | Codex G4 / Claude | Debounce 350ms, lưu lịch sử khi chốt; email `support@fortex.edu.vn` |
| B2, B3 | Code xong, đã review + sửa, chờ nghiệm thu | Claude G5 / Codex | Mốc ghi chú lấy từ vị trí video thật; bản thật không dùng video mẫu |
| B5, B6 | Code xong, đã review + sửa, chờ nghiệm thu | Codex G6 / Claude | Lối vào ở màn Lịch học |
| B7 | Code xong, chờ nghiệm thu | Claude | `/me/assignments` |
| C1 Hỏi đáp + Diễn đàn | Code xong, đã review + sửa, chờ nghiệm thu | Claude / Codex | Tab "Hỏi đáp" trong bài học; diễn đàn ở drawer |
| C2 Bảng xếp hạng | Code xong, đã review, chờ nghiệm thu | Codex / Claude | Hệ thống + theo lớp, kỳ tuần/tháng/tất cả |
| C3 Cuộc thi | Code xong, đã review + sửa, chờ nghiệm thu | Claude / Codex | Quiz làm trên app (nháp lưu máy, đồng hồ theo server); CODING làm trên web |
| C4 Xu + Voucher | Code xong, đã review + sửa, chờ nghiệm thu | Codex / Claude | Đổi quà có Idempotency-Key |
| C5 Hồ sơ công khai + Xác thực chứng chỉ | Code xong, đã review + sửa, chờ nghiệm thu | Codex / Claude | |
| C6 Livestream | Code xong, đã review + sửa, chờ nghiệm thu | Claude / Codex | Học sinh chỉ xem/nghe; nút vào lớp ở Lịch học. Chưa thử LiveKit thật |

Kiểm tra cuối: `flutter analyze` 0 error/warning; `flutter test` 1243 pass, 1 skip, 0 fail.
Sau phase C: `flutter analyze` 0 error/warning; `flutter test` 1501 pass, 1 skip, 0 fail.

**Cần backend (phase C):** BXH cuộc thi thiếu `user_id`; livestream join trả 500 + chuỗi thay vì mã lỗi và vẫn cấp token cho buổi `ended`; `public-profile` trả `full_name` kể cả khi hồ sơ riêng tư / ẩn tên trên BXH; không có API lưu nháp bài thi.

**Còn lại (ngoài A/B):** 4 nút bấm im lặng ở chi tiết chứng chỉ (`CertificateActions`); nút bookmark/more + chuỗi cứng ở header màn bài học; danh hiệu học thuật ở Thành tích còn tiếng Việt cứng; backend chưa cập nhật `level`/`level_progress`, thiếu `weekly_study_hours`, link tài liệu QA chưa `https`.
