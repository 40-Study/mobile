# Log bug gửi Backend: role Học sinh (sau đợt parity mobile ↔ web)

> Phát hiện khi nối mobile với backend `main` `72e8e6a` (30/11/2026). Mỗi mục theo mẫu báo bug của nhóm.
> Mobile đã có cách xử lý tạm cho phần lớn mục (ghi ở dòng "Mobile hiện tại"); backend sửa xong thì mobile bỏ được workaround.
> **Kiểm tra lại 01/12/2026** trên backend `main` `46641e2` (đã đồng bộ `origin/main`): **chưa mục nào được sửa**.
> **Cập nhật 01/12/2026** trên backend `main` `e54682f` (PR #174–#179): đối chiếu code + `API_DOCUMENTATION.md`, cột "Trạng thái BE" ghi mục đã sửa. Mục còn mở/một phần: 7 (môi trường QA), 10 (nháp cuộc thi), 16 (`email_*`), 21 (notification tin nhắn). Mục 7 là cấu hình môi trường: code đã hỗ trợ `MINIO_PUBLIC_ENDPOINT`, BE cần đặt biến này trên server QA.
> Tài khoản demo (mật khẩu `Demo@123`): `student1@demo.com` (Học sinh), `teacher1@demo.com` (Giáo viên).

**Mức ưu tiên:** 🔴 Cao (sai dữ liệu / riêng tư) · 🟠 Trung bình (sai contract, mobile phải đoán) · 🟢 Thấp (thiếu dữ liệu / đề xuất)

| # | Mức | Tiêu đề | Khu vực | Trạng thái BE |
|---|---|---|---|---|
| 1 | 🔴 | Hồ sơ công khai vẫn trả họ tên thật khi hồ sơ riêng tư hoặc đã chọn ẩn tên | Gamification / Riêng tư | ✅ Đã sửa (PR #177) |
| 2 | 🔴 | Vẫn cấp token vào phòng cho buổi livestream đã kết thúc | Livestream | ✅ Đã sửa (PR #175) |
| 3 | 🔴 | Cấp độ và % tiến độ cấp không bao giờ được cập nhật | Gamification | ✅ Đã sửa (PR #177) |
| 4 | 🟠 | API vào phòng livestream trả 500 kèm chuỗi lỗi thay vì mã lỗi | Livestream | ✅ Đã sửa (PR #175) |
| 5 | 🟠 | Bảng xếp hạng cuộc thi không trả `user_id` | Cuộc thi | ✅ Đã sửa (PR #177) |
| 6 | 🟠 | Không xem được cuộc thi theo id, chỉ theo slug | Cuộc thi | ✅ Đã sửa (PR #177) |
| 7 | 🟠 | Link tải tài liệu bài học là `http://localhost:9000` | Tài liệu bài học / MinIO | ⚙️ Môi trường: code + tài liệu `MINIO_PUBLIC_ENDPOINT` (PR #177); QA cần đặt biến |
| 8 | 🟠 | `pending_assignments` vẫn tính bài đã nộp nhưng chưa chấm | Bài tập lớp | ✅ Đã sửa (PR #177) |
| 9 | 🟠 | Lỗi 403 khi viết đánh giá không có mã để phân biệt nguyên nhân | Đánh giá khoá học | ✅ Đã sửa (PR #177) |
| 10 | 🟢 | Bài thi cuộc thi không khôi phục được đáp án đang làm | Cuộc thi | ⚠️ Một phần (PR #177): quiz thường có `saved_answers`; cuộc thi vẫn chưa có nháp phía server |
| 11 | 🟢 | Thiếu số giờ học theo tuần trong thống kê học sinh | Gamification | ✅ Đã sửa (PR #177) |
| 12 | 🟢 | `/me/assignments` không trả tên lớp | Bài tập lớp | ✅ Đã sửa (PR #177) |
| 13 | 🟢 | Danh sách diễn đàn không trả trạng thái vote của người đang xem | Diễn đàn | ✅ Đã sửa (PR #177) |
| 14 | 🟢 | Không có API đánh giá theo giảng viên | Hồ sơ giảng viên | ✅ Đã sửa (PR #178) |
| 15 | 🟢 | Tìm kiếm chỉ trả khoá học, không có bài học / quiz | Tìm kiếm | ✅ Đã sửa (PR #178) |
| 16 | 🟢 | Cài đặt thông báo được lưu nhưng không được áp dụng khi gửi | Thông báo | ✅ Đã sửa phần push/realtime (PR #176); `email_*` chưa có nơi gửi |
| 17 | 🟠 | Chứng chỉ không bao giờ có `certificate_url` (không tải/in được PDF) | Chứng chỉ | ✅ Đã sửa (PR #179) |
| 18 | 🟠 | Push chat livestream thiếu người gửi; không có sự kiện ghim/xoá | Livestream | ✅ Đã sửa (PR #175) |
| 19 | 🔴 | Tên người tham gia livestream do client tự khai, giả mạo được | Livestream / Bảo mật | ✅ Đã sửa (PR #175) |
| 20 | 🟠 | Khoá bảng trắng chặn cả sự kiện của giáo viên | Livestream | ✅ Đã sửa (PR #175) |
| 21 | 🟠 | Tin nhắn mới không phát lên kênh cá nhân `user:<id>` | Tin nhắn | ✅ Đã sửa kênh cá nhân (PR #176); chưa tạo bản ghi notification cho tin nhắn |
| 22 | 🟢 | Tin nhắn: không gửi được ảnh/tệp; bỏ reaction emoji trên path có thể không khớp | Tin nhắn | ✅ Đã sửa (PR #179 đính kèm, PR #176 emoji) |
| 23 | 🟢 | Lỗi nhóm học không có `code`; thiếu API huỷ yêu cầu tham gia | Nhóm | ✅ Đã sửa (PR #178) |
| 24 | 🟢 | `GET /api/enrollments` bỏ qua `?status=` dù tài liệu ghi `?status=active` | Ghi danh | Mở |

---

## 1. 🔴 [API] Hồ sơ công khai vẫn trả họ tên thật khi hồ sơ riêng tư hoặc đã chọn ẩn tên

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (ảnh hưởng mobile + web)
- **Tài khoản & vai trò:** Học sinh A đặt hồ sơ riêng tư và/hoặc `leaderboard_display = username`; Học sinh B (người xem)
- **Trình duyệt:** Không áp dụng (gọi API)
- **Các bước:**
  1. Học sinh A bật hồ sơ riêng tư (`is_private = true`) hoặc chọn hiển thị trên bảng xếp hạng bằng username / ẩn danh.
  2. Học sinh B mở bảng xếp hạng, chạm vào dòng của A (hoặc gọi thẳng `GET /api/users/{idA}/public-profile`).
- **Kết quả mong đợi:** Hồ sơ riêng tư hoặc người đã chọn ẩn tên chỉ lộ thông tin tối thiểu (username / "Học viên ẩn danh"), không trả `full_name`.
- **Kết quả thực tế:** Response vẫn có `full_name` (`internal/service/user_stats_service.go:62,183`, DTO `internal/dto/gamificationDTO.go:119`). Test `s6_data_exposure_postgres_test.go:291` đang xác nhận hành vi này là thiết kế hiện tại.
- **Mobile hiện tại:** Khi `is_private` thì chỉ hiện tên server trả về. Không tự che được, vì server vẫn gửi họ tên.
- **Ảnh:** (đính kèm response JSON)

## 2. 🔴 [API] Vẫn cấp token vào phòng cho buổi livestream đã kết thúc

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #175)

- **Nền tảng:** API (ảnh hưởng mobile + web)
- **Tài khoản & vai trò:** `student1@demo.com`, Học sinh trong lớp có buổi live
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Lấy một buổi livestream đã `ended` mà `scheduled_at` đã qua.
  2. Gọi `POST /api/livestream/{id}/join`.
- **Kết quả mong đợi:** Từ chối (4xx, mã kiểu `SESSION_ENDED`), không cấp token LiveKit.
- **Kết quả thực tế:** Nhánh `canJoinEarly` (`internal/service/livestream_service.go:784-797`) tính `time.Now().After(earlyJoinTime)` nên đúng cho mọi buổi đã qua giờ. Buổi đã kết thúc vẫn được cấp token.
- **Mobile hiện tại:** Gọi `GET /api/livestream/{id}` để kiểm trạng thái trước. Nếu `ended` / `cancelled` thì không gọi `join`.
- **Ảnh:**

## 3. 🔴 [API] Cấp độ và % tiến độ cấp không bao giờ được cập nhật

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (ảnh hưởng mobile + web, màn Thành tích)
- **Tài khoản & vai trò:** Bất kỳ học sinh mới (không phải dữ liệu seed)
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Học sinh mới học bài, làm quiz, nhận điểm (`total_points` tăng).
  2. Gọi `GET /api/users/{id}/public-profile` → xem `stats.level`, `stats.level_progress`.
- **Kết quả mong đợi:** `level` và `level_progress` (% trong cấp hiện tại, `internal/model/gamification.go:23`) tăng theo `total_points`.
- **Kết quả thực tế:** Ngoài seed (`seeds/demo_gamification.go:125`), không có service nào ghi `user_points.level` / `level_progress`, nên giá trị luôn là cấp 1, 0%.
- **Mobile hiện tại:** Hiển thị đúng như server trả (cấp 1, 0%). Không tự tính, không hiện "X/Y XP".
- **Ảnh:**

## 4. 🟠 [API] API vào phòng livestream trả 500 kèm chuỗi lỗi thay vì mã lỗi

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #175)

- **Nền tảng:** API
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi `POST /api/livestream/{id}/join` khi buổi chưa bắt đầu, khi phòng đầy, hoặc với id không tồn tại.
- **Kết quả mong đợi:** Mã HTTP đúng nghĩa (`409` chưa live / đầy, `404` không tìm thấy) kèm `code` ổn định (`SESSION_NOT_LIVE`, `SESSION_FULL`, `SESSION_NOT_FOUND`).
- **Kết quả thực tế:** Cả 3 trường hợp đều trả **500**, chỉ phân biệt được qua chuỗi `error`: `session is not live`, `session is full`, `session not found` (`livestream_service.go:797,803`).
- **Mobile hiện tại:** Đọc chuỗi để map ra thông báo. Backend đổi câu chữ thì mobile báo sai lỗi.
- **Ảnh:**

## 5. 🟠 [API] Bảng xếp hạng cuộc thi không trả `user_id`

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (mobile + web)
- **Tài khoản & vai trò:** Học sinh đã tham gia cuộc thi
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi leaderboard của một cuộc thi (`/api/contests/{id}/leaderboard`).
- **Kết quả mong đợi:** Mỗi dòng có `user_id` (trừ người đã chọn ẩn danh), để mở hồ sơ công khai như bảng xếp hạng chung.
- **Kết quả thực tế:** `LeaderboardItemDTO` (`internal/dto/contestDTO.go:222-229`) chỉ có `rank, user_name, avatar_url, score, total_points, percentage, time_spent_seconds, submitted_at, is_me`, không có `user_id`.
- **Mobile hiện tại:** Dòng chỉ để xem, không mở được hồ sơ.
- **Ảnh:**

## 6. 🟠 [API] Không xem được cuộc thi theo id, chỉ theo slug

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Nhận thông báo hoặc deep link chỉ chứa `contest_id`.
  2. Gọi `GET /api/contests/{contest_id}`.
- **Kết quả mong đợi:** Route chi tiết nhận cả id lẫn slug, hoặc thông báo cuộc thi mang theo `slug`.
- **Kết quả thực tế:** Trả 404 "Không tìm thấy cuộc thi", vì route chỉ tra theo slug.
- **Mobile hiện tại:** Chỉ mở được từ danh sách (có slug). Thông báo hoặc deep link mang id thì không mở được chi tiết.
- **Ảnh:**

## 7. 🟠 [Môi trường QA] Link tải tài liệu bài học là `http://localhost:9000`

- **Trạng thái BE (`e54682f`):** ⚙️ Môi trường: code + tài liệu `MINIO_PUBLIC_ENDPOINT` (PR #177); QA cần đặt biến

- **Nền tảng:** API / cấu hình MinIO (QA, staging)
- **Tài khoản & vai trò:** `student1@demo.com`
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Gọi `GET /api/lessons/{lessonId}/attachments` cho bài có tài liệu.
  2. Mở `url` trên thiết bị thật hoặc trình duyệt khác máy chủ.
- **Kết quả mong đợi:** Presigned URL dùng host public và `https`.
- **Kết quả thực tế:** `url` dạng `http://localhost:9000/videos/lesson-attachments/...`. Thiết bị khác không truy cập được, và mobile chặn link `http`.
- **Mobile hiện tại:** Chỉ mở link `https`, nên nút tải báo lỗi trên môi trường này.
- **Ảnh:**

## 8. 🟠 [API] `pending_assignments` vẫn tính bài đã nộp nhưng chưa chấm

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (`GET /api/enrollments`, field `pending_assignments`)
- **Tài khoản & vai trò:** `student1@demo.com`
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Học sinh nộp bài tập lớp trên web (chưa được chấm).
  2. Gọi `GET /api/enrollments?status=active`, xem `pending_assignments`.
- **Kết quả mong đợi:** Bài đã nộp không còn nằm trong danh sách "chưa làm", hoặc có trạng thái `submitted`.
- **Kết quả thực tế:** Bài vẫn nằm trong `pending_assignments` cho tới khi có bài nộp `accepted` / được chấm (`enrollment_repository.go`, `GetPendingAssignmentsByCourseIDs`).
- **Mobile hiện tại:** Gộp thêm `/api/me/assignments` (có `my_submission`) để hiện "Đã nộp · Chờ chấm".
- **Ảnh:**

## 9. 🟠 [API] Lỗi 403 khi viết đánh giá không có mã để phân biệt nguyên nhân

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (`POST /api/courses/{id}/reviews`)
- **Tài khoản & vai trò:** (a) Học sinh chưa ghi danh; (b) Giáo viên đánh giá khoá của chính mình
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gửi đánh giá trong 2 trường hợp trên.
- **Kết quả mong đợi:** 403 kèm `code` khác nhau (`NOT_ENROLLED`, `OWN_COURSE`).
- **Kết quả thực tế:** Cùng 403, không có `code`.
- **Mobile hiện tại:** Hiện chung một câu "Cần ghi danh hoặc không thể đánh giá khoá của bạn".
- **Ảnh:**

## 10. 🟢 [API] Bài thi cuộc thi không khôi phục được đáp án đang làm

- **Trạng thái BE (`e54682f`):** ⚠️ Một phần (PR #177): quiz thường có `saved_answers`; cuộc thi vẫn chưa có nháp phía server

- **Nền tảng:** API (cuộc thi QUIZ)
- **Tài khoản & vai trò:** Học sinh đang làm bài thi
- **Trình duyệt:** Không áp dụng
- **Các bước:** Bắt đầu bài thi → chọn đáp án → đổi thiết bị hoặc đóng app.
- **Kết quả mong đợi:** Lấy lại được đáp án đã lưu theo attempt, kể cả trên thiết bị khác.
- **Kết quả thực tế:** Có `POST /api/attempts/:attemptId/save-answer` (`internal/router/quiz_router.go:61`) ghi đáp án vào Redis, nhưng không có code đọc lại: `GetAttemptProgress` chỉ gọi `GetAttemptByID` (`internal/service/quiz_service.go`). Route cuộc thi chỉ có `start` và `submit`; cần BE xác nhận `save-answer` có dùng cho attempt của cuộc thi không. (Đối chiếu bằng đọc code `46641e2`, chưa gọi API.)
- **Mobile hiện tại:** Lưu nháp trên máy theo user + attempt (mất khi đổi thiết bị), xoá khi nộp hoặc đăng xuất.
- **Ảnh:**

## 11. 🟢 [Đề xuất API] Thiếu số giờ học theo tuần trong thống kê học sinh

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (`stats` trong public-profile, `UserStatsDTO`)
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Mở màn Thành tích → biểu đồ "Xu hướng học tập 7 ngày".
- **Kết quả mong đợi:** Có `weekly_study_minutes` (7 phần tử, theo múi giờ VN).
- **Kết quả thực tế:** `UserStatsDTO` chỉ có `total_study_time_minutes`.
- **Mobile hiện tại:** Hiện "Chưa có dữ liệu học theo tuần" và tổng phút học.
- **Ảnh:**

## 12. 🟢 [Đề xuất API] `/me/assignments` không trả tên lớp

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (`GET /api/me/assignments`)
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi API, xem từng item.
- **Kết quả mong đợi:** Có `class_name` (và `course_id` nếu được) để hiển thị và mở khoá học.
- **Kết quả thực tế:** Chỉ có `class_id`.
- **Mobile hiện tại:** Hiện loại bài (Bài tập về nhà / Dự án) thay cho tên lớp.
- **Ảnh:**

## 13. 🟢 [API] Danh sách diễn đàn không trả trạng thái vote của người đang xem

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #177)

- **Nền tảng:** API (`GET /api/discussions`)
- **Tài khoản & vai trò:** Học sinh đã đăng nhập
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi danh sách diễn đàn kèm token.
- **Kết quả mong đợi:** Route dùng OptionalAuth để trả `user_vote` cho người đã đăng nhập (giống `GET /discussions/:slug`).
- **Kết quả thực tế:** Route public, không đọc token, nên không có `user_vote`.
- **Mobile hiện tại:** Chỉ vote được ở màn chi tiết.
- **Ảnh:**

## 14. 🟢 [Đề xuất API] Không có API đánh giá theo giảng viên

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #178)

- **Nền tảng:** API
- **Tài khoản & vai trò:** Học sinh xem trang giảng viên
- **Trình duyệt:** Không áp dụng
- **Các bước:** Mở trang giảng viên → mục "Đánh giá".
- **Kết quả mong đợi:** `GET /api/teachers/{id}/reviews` (phân trang), hoặc `public-profile` trả vài đánh giá gần nhất.
- **Kết quả thực tế:** Chỉ có đánh giá theo từng khoá.
- **Mobile hiện tại:** Ẩn mục đánh giá theo giảng viên, hướng dẫn xem trong từng khoá.
- **Ảnh:**

## 15. 🟢 [Đề xuất API] Tìm kiếm chỉ trả khoá học, không có bài học / quiz

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #178)

- **Nền tảng:** API (tìm kiếm)
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Tìm từ khoá có trong tên bài học hoặc quiz.
- **Kết quả mong đợi:** Có thể lọc theo bài học / quiz, giống thiết kế màn tìm kiếm.
- **Kết quả thực tế:** Chỉ trả khoá học.
- **Mobile hiện tại:** Ẩn tab "Bài học" và "Trắc nghiệm".
- **Ảnh:**

---

**Liên quan:** kế hoạch và trạng thái mobile ở `docs/STUDENT_WEB_PARITY_PLAN.md`; kịch bản kiểm tra tay ở `docs/QA_MANUAL_UI_SCRIPT.md`.

## 16. 🟢 [API] Cài đặt thông báo được lưu nhưng không được áp dụng khi gửi

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa phần push/realtime (PR #176); `email_*` chưa có nơi gửi

- **Nền tảng:** API (`GET/PUT /api/notifications/settings`, `internal/router/notification_router.go:17-18`)
- **Kết quả mong đợi:** Khi người dùng tắt một loại thông báo (vd `push_course_updates`, `email_promotions`), backend không gửi loại đó nữa.
- **Kết quả thực tế:** Giá trị chỉ được lưu và trả về (`notification_service.go` Get/Update); không nơi gửi thông báo nào đọc các field này.
- **Mobile hiện tại:** Ẩn các công tắc thông báo trong Cài đặt để không hiển thị lựa chọn không có tác dụng. Backend áp dụng xong thì mobile nối lại.

## 17. 🟠 [API] Chứng chỉ không bao giờ có `certificate_url` (không tải/in được PDF)

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #179)

- **Nền tảng:** API (danh sách/chi tiết chứng chỉ của học sinh)
- **Kết quả mong đợi:** Chứng chỉ đã cấp có `certificate_url` (link https tới file PDF) để tải, in và gắn vào LinkedIn.
- **Kết quả thực tế:** `certificate_service.go:448` chỉ copy field từ model; không có code nào sinh hoặc gán `certificate_url`, nên giá trị luôn rỗng.
- **Mobile hiện tại:** Ẩn nút Tải xuống / In / Tải PDF khi không có URL; LinkedIn dùng link xác thực công khai thay cho PDF.

## 18. 🟠 [API] Push chat livestream thiếu người gửi; không có sự kiện ghim/xoá

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #175)

- **Khu vực:** Livestream
- **Kết quả mong đợi:** Đẩy đủ `ChatMessageResponseDTO` (`user_id`, `user_name`, `is_pinned`, `created_at`) và thêm sự kiện realtime cho ghim / bỏ ghim / xoá tin.
- **Kết quả thực tế:** `lk-chat-message` (`chat_service.go:110`) chỉ có `{id, timestamp, message}`.
- **Mobile hiện tại:** Mobile coi push là tín hiệu, gọi lại REST (throttle 3s) để lấy tên và trạng thái ghim.

## 19. 🔴 [API] Tên người tham gia livestream do client tự khai, giả mạo được

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #175)

- **Khu vực:** Livestream / Bảo mật
- **Kết quả mong đợi:** Lấy tên từ hồ sơ người dùng khi cấp token (bỏ qua tên client gửi), và thêm `user_name` vào roster.
- **Kết quả thực tế:** Token LiveKit ký bằng `Name: req.Name` lấy từ body `/join` (`livestream_service.go` ~847); roster `GET /livestream/:id/participants` không có `user_name`.
- **Mobile hiện tại:** Chat chỉ dùng tên từ REST; danh sách người tham gia vẫn phải dùng tên LiveKit, nhãn vai trò lấy từ host/roster.

## 20. 🟠 [API] Khoá bảng trắng chặn cả sự kiện của giáo viên

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #175)

- **Khu vực:** Livestream
- **Kết quả mong đợi:** Cho người quản trị buổi phát sự kiện khi bảng khoá; server tự tăng `version` khi lưu snapshot.
- **Kết quả thực tế:** `BroadcastEvent` trả nil khi bảng khoá (`whiteboard_service.go:137`), kể cả với host/người quản trị buổi; snapshot web lưu không kèm `version` nên version về 0.
- **Mobile hiện tại:** Học sinh thấy nét giáo viên (mobile) khi tải lại snapshot; mobile đã tránh tải lại lặp.

## 21. 🟠 [API] Tin nhắn mới không phát lên kênh cá nhân `user:<id>`

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa kênh cá nhân (PR #176); chưa tạo bản ghi notification cho tin nhắn

- **Khu vực:** Tin nhắn
- **Kết quả mong đợi:** Phát sự kiện tin mới / hội thoại mới lên `user:<id>` của từng thành viên; tạo notification khi có tin mới.
- **Kết quả thực tế:** `conversation_message` chỉ phát vào `conversation:<id>`; hội thoại mới do người khác tạo không đến được client cho tới khi làm mới. Không có thông báo khi có tin mới.
- **Mobile hiện tại:** Mobile subscribe từng hội thoại đã tải + poll 60s.

## 22. 🟢 [API] Tin nhắn: không gửi được ảnh/tệp; bỏ reaction emoji trên path có thể không khớp

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #179 đính kèm, PR #176 emoji)

- **Khu vực:** Tin nhắn
- **Kết quả mong đợi:** Thêm API đính kèm cho tin nhắn; chuyển emoji sang query/body hoặc bật giải mã path.
- **Kết quả thực tế:** `POST /api/attachments/upload` trả 501, `SendMessageRequest` không có trường đính kèm; `DELETE …/reactions/:emoji` để emoji trên path, Fiber không giải mã percent-encoding mặc định.
- **Mobile hiện tại:** Mobile không có nút gửi ảnh; tin có đính kèm hiện 'Đã gửi một tệp đính kèm'.

## 23. 🟢 [API] Lỗi nhóm học không có `code`; thiếu API huỷ yêu cầu tham gia

- **Trạng thái BE (`e54682f`):** ✅ Đã sửa (PR #178)

- **Khu vực:** Nhóm
- **Kết quả mong đợi:** Thêm `code` cho các lỗi nhóm; thêm route huỷ yêu cầu tham gia.
- **Kết quả thực tế:** Leave/remove/ban/reject/update trả 400 kèm câu tiếng Anh, không có `code`; không có route huỷ yêu cầu tham gia.
- **Mobile hiện tại:** Mobile khớp theo câu tiếng Anh như web; trạng thái 'Đã gửi yêu cầu' chỉ là ghi chú.

## 24. 🟢 [API] `GET /api/enrollments` bỏ qua `?status=` dù tài liệu ghi `?status=active`

- **Trạng thái BE (`e54682f`):** Mở

- **Khu vực:** Ghi danh
- **Kết quả mong đợi:** `?status=active|completed` lọc danh sách như `API_DOCUMENTATION.md` (mục "API học viên": `GET /api/enrollments?status=active`) mô tả, hoặc tài liệu bỏ tham số này.
- **Kết quả thực tế:** `EnrollmentHandler.GetMyEnrollments` (`internal/handler/enrollment_handler.go:145`) chỉ đọc `page`, `page_size`; mọi trạng thái (kể cả hoàn thành, hoàn tiền) đều trả về.
- **Mobile hiện tại:** Mobile tự lọc theo `status` ở client (tìm kiếm bài học chỉ coi `active`/`completed` là có quyền vào bài); chỉ đọc trang đầu 20 ghi danh.
