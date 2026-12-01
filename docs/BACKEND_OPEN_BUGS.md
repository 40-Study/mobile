# Bug backend còn mở: Học sinh và Phụ huynh

> Tổng hợp ngày 01/12/2026, đối chiếu backend `main` @ `e54682f` (sau PR #174–#179).
> Chi tiết đầy đủ (bước tái hiện, mobile đang xử lý tạm thế nào) nằm trong `docs/BACKEND_BUG_LOG_PARENT.md` và `docs/BACKEND_BUG_LOG_STUDENT.md`; file này chỉ liệt kê những mục **chưa xong**.

**Mức:** 🔴 Cao (riêng tư / sai dữ liệu) · 🟠 Trung bình (sai contract, mobile phải đoán) · 🟢 Thấp (thiếu dữ liệu / đề xuất)

## Tổng quan

| # | Mức | Role | Vấn đề | Trạng thái | Chi tiết |
|---|---|---|---|---|---|
| P1 | 🔴 | Phụ huynh | `GET /invitations/pending` trả nguyên model, lộ `token_hash` và `invitee_email` | Mở | Parent log #1 |
| P2 | 🟠 | Phụ huynh | `GET /invitations/pending` không preload `student`, không biết con nào mời | Mở | Parent log #2 |
| P3 | 🟠 | Phụ huynh | Lời mời quá `expires_at` vẫn nằm trong danh sách pending | Mở | Parent log #3 |
| P4 | 🟠 | Phụ huynh | `/invitations/*` lỗi trả `err.Error()` thô, luôn 400, không có `code` | Mở | Parent log #4 |
| S7 | 🟠 | Học sinh | Link tài liệu bài học trên QA là `http://localhost:9000` | Code đã sửa, **QA chưa đặt `MINIO_PUBLIC_ENDPOINT`** | Student log #7 |
| S10 | 🟢 | Học sinh | Bài thi cuộc thi không có nháp phía server (quiz thường đã có) | Một phần | Student log #10 |
| S16 | 🟢 | Học sinh | Cột `email_*` của cài đặt thông báo được lưu nhưng chưa có nơi gửi email | Một phần | Student log #16 |
| S21 | 🟢 | Học sinh/PH | Tin nhắn mới chưa tạo bản ghi `notifications` (kênh realtime cá nhân đã có) | Một phần | Student log #21 |
| S24 | 🟢 | Học sinh | `GET /api/enrollments` bỏ qua `?status=` dù tài liệu ghi `?status=active` | Mở | Student log #24 |
| N1 | 🟢 | Phụ huynh | `upcoming_sessions` của `/parent/children/:id/schedule` thiếu `instructor_id` | Mở (đề xuất) | Bên dưới |
| N2 | 🟢 | Phụ huynh | `/parent/children/:id/schedule` chỉ trả khoảng 20 buổi sắp tới, không phân trang | Mở (đề xuất) | Bên dưới |
| N3 | 🟢 | Học sinh | `POST /attempts/:id/save-answer` vẫn ghi nháp sau khi bài đã nộp | Cần BE xác nhận | Bên dưới |
| N5 | 🟢 | Mọi role | `GET/PUT /api/notifications/settings` lỗi trả `{"error": err.Error()}`, không có `code` | Mở | Bên dưới |
| N4 | 🟢 | Học sinh/PH | `sender_name` trong `conversation_new_message` là tên đăng nhập, không phải họ tên | Cần BE xác nhận ý đồ | Bên dưới |

Ưu tiên đề xuất: **P1** (rò rỉ token và email) → **S7** (cấu hình QA, sửa nhanh) → P2–P4 → các mục 🟢.

## Phụ huynh: lời mời liên kết gia đình (P1–P4)

Kiểm lại code ngày 01/12/2026, cả 4 mục vẫn còn:
- **P1:** `GetPendingInvitations` trả `[]model.ParentInvitation` (`internal/service/parent_invitation_service.go:422`). Model có `json:"token_hash"` (`internal/model/parent_invitation.go:47`) và `json:"invitee_email"` (`:31`). **Đề xuất:** trả DTO gồm `id, relationship, message, created_at, expires_at, student{id,user_name,full_name,avatar_url}`.
- **P2:** `FindPendingByInviteeUserID` (`internal/repository/parent_invitation_repository.go:77-81`) không có `Preload("Student")`.
- **P3:** Query chỉ lọc `status IN (invited, pending)`. Hàm `ExpireOldInvitations` đã có nhưng không nơi nào gọi.
- **P4:** `RespondToInvitation` lỗi trả 400 + `"error": err.Error()`, không có `code`. `GetPendingInvitations` lỗi trả 500 + `err.Error()` (`internal/handler/parent_invitation_handler.go`).

Mobile đang tạm xử lý: chỉ đọc trường cần hiển thị; tên con mặc định "Học viên"; hiện nhãn "Đã hết hạn"; lỗi thì báo chung rồi tải lại.

## Học sinh: chỉ sửa một phần hoặc còn mở (S7, S10, S16, S21, S24)

- **S7:** code và tài liệu `MINIO_PUBLIC_ENDPOINT` đã có (PR #177). Môi trường QA cần đặt biến này thành host public dùng `https`. Mobile chặn link `http`, nên hiện tại học sinh không tải được tài liệu bài học trên QA.
- **S10:** `saved_answers` đã có cho quiz thường (PR #177). Quiz gắn cuộc thi trả `403 QUIZ_LOCKED_BY_CONTEST` ở cả `progress` lẫn `save-answer`, nên bài thi cuộc thi chưa có nháp phía server.
- **S16:** các cột `push_*` đã có tác dụng (PR #176). Cột `email_*` chưa có nơi gửi. Mobile không hiển thị công tắc email.
- **S21:** sự kiện kênh cá nhân `conversation_new_message` / `conversation_created` đã có (PR #176). Chưa tạo bản ghi `notifications` cho tin nhắn, vì CHECK `notification_type` không có loại tin nhắn.
- **S24:** `EnrollmentHandler.GetMyEnrollments` (`internal/handler/enrollment_handler.go:145`) chỉ đọc `page` và `page_size`, trả mọi trạng thái kể cả hoàn tiền. Trong khi đó `API_DOCUMENTATION.md` (mục "API học viên") ghi `GET /api/enrollments?status=active`. **Đề xuất:** hỗ trợ `?status=` hoặc sửa tài liệu. Mobile đang tự lọc ở client và chỉ đọc trang đầu (20 ghi danh).

## Phát hiện mới trong đợt đồng bộ này (N1–N4)

### N1. 🟢 `upcoming_sessions` thiếu `instructor_id`
- **API:** `GET /api/parent/children/:id/schedule`
- **Thực tế:** mỗi buổi trong `upcoming_sessions` có `class_id` nhưng không có `instructor_id`.
- **Ảnh hưởng:** để nút "Nhắn giáo viên" trong chi tiết buổi học hoạt động, mobile phải gọi thêm `GET /parent/children/:id/classes/:classId` cho mỗi lần mở buổi.
- **Đề xuất:** thêm `instructor_id` (và tên giáo viên) vào từng buổi.

### N2. 🟢 Lịch phụ huynh chỉ trả khoảng 20 buổi sắp tới
- **API:** `GET /api/parent/children/:id/schedule`
- **Thực tế:** `upcoming_sessions` bị cắt ở 20 buổi (`childUpcomingSessionsCap = 20`, `internal/service/parent_dashboard_service.go:281`), không phân trang và không có tham số khoảng ngày. Mobile phải gộp thêm `/timetable` theo tuần để đủ lịch.
- **Đề xuất:** thêm `from`/`to` hoặc phân trang.

### N3. 🟢 Lưu nháp quiz vẫn được ghi sau khi đã nộp
- **API:** `POST /api/attempts/:attemptId/save-answer`
- **Thực tế (theo review code mobile/backend, cần BE xác nhận):** `SaveAnswer` không kiểm tra `completed_at`. Một request lưu nháp đang chạy dở lúc nộp bài vẫn ghi lại nháp vào Redis.
- **Ảnh hưởng:** vô hại cho người dùng, vì `GET /attempts/:id/progress` bỏ qua nháp khi lượt đã xong. Nhưng Redis giữ key thừa tới khi hết hạn 24 giờ.
- **Đề xuất:** từ chối (409) hoặc bỏ qua `save-answer` khi lượt đã nộp.

### N4. 🟢 `sender_name` của `conversation_new_message` là tên đăng nhập
- **Sự kiện:** WebSocket `conversation_new_message` trên kênh `user:<id>`
- **Thực tế:** `sender_name` lấy `user_name`, không phải `full_name`. Gói đầy đủ `conversation_message` và danh sách hội thoại lại hiện họ tên.
- **Ảnh hưởng:** mobile chỉ dùng cho preview nên chưa lỗi. Nếu sau này dùng cho thông báo đẩy thì tên sẽ không nhất quán.
- **Đề xuất:** thống nhất dùng tên hiển thị (theo cùng luật riêng tư `leaderboard_display`), hoặc ghi rõ trong tài liệu.

### N5. 🟢 Cài đặt thông báo lỗi không có `code`
- **API:** `GET /api/notifications/settings`, `PUT /api/notifications/settings`
- **Thực tế:** lỗi trả `{"error": err.Error()}` (câu lỗi nội bộ), không có `code`.
- **Ảnh hưởng:** mobile chỉ phân biệt được mạng / phiên hết hạn / lỗi chung; câu lỗi nội bộ có thể lộ chi tiết DB.
- **Đề xuất:** trả `{ "code": "ERR_VALIDATION" | "ERR_INTERNAL", "message": ... }` như các route khác.
