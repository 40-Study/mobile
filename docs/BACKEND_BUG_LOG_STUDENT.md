# Log bug gửi Backend: role Học sinh (sau đợt parity mobile ↔ web)

> Phát hiện khi nối mobile với backend `main` `72e8e6a` (30/11/2026). Mỗi mục theo mẫu báo bug của nhóm.
> Mobile đã có cách xử lý tạm cho phần lớn mục (ghi ở dòng "Mobile hiện tại"); backend sửa xong thì mobile bỏ được workaround.
> **Kiểm tra lại 01/12/2026** trên backend `main` `46641e2` (đã đồng bộ `origin/main`): **chưa mục nào được sửa**. Mục 7 là cấu hình môi trường: code đã hỗ trợ `MINIO_PUBLIC_ENDPOINT`, BE cần đặt biến này trên server QA.
> Tài khoản demo (mật khẩu `Demo@123`): `student1@demo.com` (Học sinh), `teacher1@demo.com` (Giáo viên).

**Mức ưu tiên:** 🔴 Cao (sai dữ liệu / riêng tư) · 🟠 Trung bình (sai contract, mobile phải đoán) · 🟢 Thấp (thiếu dữ liệu / đề xuất)

| # | Mức | Tiêu đề | Khu vực |
|---|---|---|---|
| 1 | 🔴 | Hồ sơ công khai vẫn trả họ tên thật khi hồ sơ riêng tư hoặc đã chọn ẩn tên | Gamification / Riêng tư |
| 2 | 🔴 | Vẫn cấp token vào phòng cho buổi livestream đã kết thúc | Livestream |
| 3 | 🔴 | Cấp độ và % tiến độ cấp không bao giờ được cập nhật | Gamification |
| 4 | 🟠 | API vào phòng livestream trả 500 kèm chuỗi lỗi thay vì mã lỗi | Livestream |
| 5 | 🟠 | Bảng xếp hạng cuộc thi không trả `user_id` | Cuộc thi |
| 6 | 🟠 | Không xem được cuộc thi theo id, chỉ theo slug | Cuộc thi |
| 7 | 🟠 | Link tải tài liệu bài học là `http://localhost:9000` | Tài liệu bài học / MinIO |
| 8 | 🟠 | `pending_assignments` vẫn tính bài đã nộp nhưng chưa chấm | Bài tập lớp |
| 9 | 🟠 | Lỗi 403 khi viết đánh giá không có mã để phân biệt nguyên nhân | Đánh giá khoá học |
| 10 | 🟢 | Không có API lưu nháp đáp án bài thi | Cuộc thi |
| 11 | 🟢 | Thiếu số giờ học theo tuần trong thống kê học sinh | Gamification |
| 12 | 🟢 | `/me/assignments` không trả tên lớp | Bài tập lớp |
| 13 | 🟢 | Danh sách diễn đàn không trả trạng thái vote của người đang xem | Diễn đàn |
| 14 | 🟢 | Không có API đánh giá theo giảng viên | Hồ sơ giảng viên |
| 15 | 🟢 | Tìm kiếm chỉ trả khoá học, không có bài học / quiz | Tìm kiếm |

---

## 1. 🔴 [API] Hồ sơ công khai vẫn trả họ tên thật khi hồ sơ riêng tư hoặc đã chọn ẩn tên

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

- **Nền tảng:** API
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi `POST /api/livestream/{id}/join` khi buổi chưa bắt đầu, khi phòng đầy, hoặc với id không tồn tại.
- **Kết quả mong đợi:** Mã HTTP đúng nghĩa (`409` chưa live / đầy, `404` không tìm thấy) kèm `code` ổn định (`SESSION_NOT_LIVE`, `SESSION_FULL`, `SESSION_NOT_FOUND`).
- **Kết quả thực tế:** Cả 3 trường hợp đều trả **500**, chỉ phân biệt được qua chuỗi `error`: `session is not live`, `session is full`, `session not found` (`livestream_service.go:797,803`).
- **Mobile hiện tại:** Đọc chuỗi để map ra thông báo. Backend đổi câu chữ thì mobile báo sai lỗi.
- **Ảnh:**

## 5. 🟠 [API] Bảng xếp hạng cuộc thi không trả `user_id`

- **Nền tảng:** API (mobile + web)
- **Tài khoản & vai trò:** Học sinh đã tham gia cuộc thi
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi leaderboard của một cuộc thi (`/api/contests/{id}/leaderboard`).
- **Kết quả mong đợi:** Mỗi dòng có `user_id` (trừ người đã chọn ẩn danh), để mở hồ sơ công khai như bảng xếp hạng chung.
- **Kết quả thực tế:** `LeaderboardItemDTO` (`internal/dto/contestDTO.go:222-229`) chỉ có `rank, user_name, avatar_url, score, total_points, percentage, time_spent_seconds, submitted_at, is_me`, không có `user_id`.
- **Mobile hiện tại:** Dòng chỉ để xem, không mở được hồ sơ.
- **Ảnh:**

## 6. 🟠 [API] Không xem được cuộc thi theo id, chỉ theo slug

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

- **Nền tảng:** API (`POST /api/courses/{id}/reviews`)
- **Tài khoản & vai trò:** (a) Học sinh chưa ghi danh; (b) Giáo viên đánh giá khoá của chính mình
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gửi đánh giá trong 2 trường hợp trên.
- **Kết quả mong đợi:** 403 kèm `code` khác nhau (`NOT_ENROLLED`, `OWN_COURSE`).
- **Kết quả thực tế:** Cùng 403, không có `code`.
- **Mobile hiện tại:** Hiện chung một câu "Cần ghi danh hoặc không thể đánh giá khoá của bạn".
- **Ảnh:**

## 10. 🟢 [Đề xuất API] Không có API lưu nháp đáp án bài thi

- **Nền tảng:** API (cuộc thi QUIZ)
- **Tài khoản & vai trò:** Học sinh đang làm bài thi
- **Trình duyệt:** Không áp dụng
- **Các bước:** Bắt đầu bài thi → chọn đáp án → đổi thiết bị hoặc đóng app.
- **Kết quả mong đợi:** Có endpoint lưu nháp theo attempt, khôi phục được trên thiết bị khác.
- **Kết quả thực tế:** Chỉ có `start` và `submit` một lần.
- **Mobile hiện tại:** Lưu nháp trên máy theo user + attempt (mất khi đổi thiết bị), xoá khi nộp hoặc đăng xuất.
- **Ảnh:**

## 11. 🟢 [Đề xuất API] Thiếu số giờ học theo tuần trong thống kê học sinh

- **Nền tảng:** API (`stats` trong public-profile, `UserStatsDTO`)
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Mở màn Thành tích → biểu đồ "Xu hướng học tập 7 ngày".
- **Kết quả mong đợi:** Có `weekly_study_minutes` (7 phần tử, theo múi giờ VN).
- **Kết quả thực tế:** `UserStatsDTO` chỉ có `total_study_time_minutes`.
- **Mobile hiện tại:** Hiện "Chưa có dữ liệu học theo tuần" và tổng phút học.
- **Ảnh:**

## 12. 🟢 [Đề xuất API] `/me/assignments` không trả tên lớp

- **Nền tảng:** API (`GET /api/me/assignments`)
- **Tài khoản & vai trò:** Học sinh
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi API, xem từng item.
- **Kết quả mong đợi:** Có `class_name` (và `course_id` nếu được) để hiển thị và mở khoá học.
- **Kết quả thực tế:** Chỉ có `class_id`.
- **Mobile hiện tại:** Hiện loại bài (Bài tập về nhà / Dự án) thay cho tên lớp.
- **Ảnh:**

## 13. 🟢 [API] Danh sách diễn đàn không trả trạng thái vote của người đang xem

- **Nền tảng:** API (`GET /api/discussions`)
- **Tài khoản & vai trò:** Học sinh đã đăng nhập
- **Trình duyệt:** Không áp dụng
- **Các bước:** Gọi danh sách diễn đàn kèm token.
- **Kết quả mong đợi:** Route dùng OptionalAuth để trả `user_vote` cho người đã đăng nhập (giống `GET /discussions/:slug`).
- **Kết quả thực tế:** Route public, không đọc token, nên không có `user_vote`.
- **Mobile hiện tại:** Chỉ vote được ở màn chi tiết.
- **Ảnh:**

## 14. 🟢 [Đề xuất API] Không có API đánh giá theo giảng viên

- **Nền tảng:** API
- **Tài khoản & vai trò:** Học sinh xem trang giảng viên
- **Trình duyệt:** Không áp dụng
- **Các bước:** Mở trang giảng viên → mục "Đánh giá".
- **Kết quả mong đợi:** `GET /api/teachers/{id}/reviews` (phân trang), hoặc `public-profile` trả vài đánh giá gần nhất.
- **Kết quả thực tế:** Chỉ có đánh giá theo từng khoá.
- **Mobile hiện tại:** Ẩn mục đánh giá theo giảng viên, hướng dẫn xem trong từng khoá.
- **Ảnh:**

## 15. 🟢 [Đề xuất API] Tìm kiếm chỉ trả khoá học, không có bài học / quiz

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
