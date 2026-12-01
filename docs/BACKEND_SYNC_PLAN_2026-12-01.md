# Plan: đồng bộ mobile với backend mới (học sinh + phụ huynh)

> Ngày lập: 01/12/2026 · Mobile `main` @ `6ebb9ba` · Backend `main` @ `e54682f` (chỉ đọc) · Đối chiếu từ `9e6d626`
> Backend PR #174–#179 đã sửa gần hết 23 mục trong `docs/BACKEND_BUG_LOG_STUDENT.md` và thêm API mới. Web chưa dùng các API này.
> Phụ huynh: backend không đổi API riêng của phụ huynh (4 mục trong `docs/BACKEND_BUG_LOG_PARENT.md` vẫn mở); phụ huynh hưởng phần tin nhắn dùng chung.
> Giữ giao diện hiện có; chỉ thêm phần mới theo cùng phong cách. Không thanh toán trên mobile. Không chia sẻ màn hình.

## 1. Backend mới → việc mobile

| Gói | Backend (PR) | Việc mobile |
|---|---|---|
| **A. Khoá học & chứng chỉ** | `delivery_mode` self_paced/cohort, `GET/POST/DELETE /courses/:id/intake-subscription`, 409 `COURSE_NO_OPEN_CLASS` (#174) · `certificate_url` presigned 15 phút + `certificate_url_expires_at` (#179) | Nhãn "Tự học / Học theo lớp"; khoá cohort chưa có lớp mở → nút "Nhận thông báo khai giảng" (bật/tắt); ghi danh miễn phí xử lý `COURSE_NO_OPEN_CLASS`; mở/tải PDF chứng chỉ (lấy lại link khi hết hạn) |
| **B. Tin nhắn (HS + PH)** | `POST /attachments/upload` + `attachments` khi gửi, đọc `attachments[]` (#179) · `conversation_new_message`, `conversation_created` trên `user:<id>` · gỡ reaction emoji mã hoá đúng (#176) | Gửi ảnh/tệp (≤4 MB, loại cho phép, mã lỗi), hiển thị tệp/ảnh trong tin, link hết hạn → tải lại; danh sách hội thoại + badge cập nhật qua kênh cá nhân; encode emoji khi gỡ reaction |
| **C. Khám phá & cộng đồng** | `GET /search/lessons`, `/search/quizzes`, `GET /teachers/:id/reviews` (#178) · `user_vote` ở `/discussions`, 403 `OWN_COURSE`/`NOT_ENROLLED` khi đánh giá (#177) · Nhóm: `code` ổn định + `DELETE /groups/:id/join-request` (#178) | Tab tìm bài học/quiz; đánh giá theo giảng viên; vote diễn đàn hiện đúng trạng thái; thông báo lỗi đánh giá theo mã; lỗi nhóm theo mã; nút huỷ yêu cầu xin vào |
| **D. Hồ sơ & cuộc thi** | public-profile ẩn `full_name`, `level`/`level_progress` thật, `weekly_study_minutes` (#177) · `GET /contests/:id` theo UUID, leaderboard có `user_id` (#177) · điểm thưởng tự cộng (#179) | Hồ sơ: hiện `user_name` khi không có `full_name`, biểu đồ phút học 7 ngày; cuộc thi mở theo id; bấm dòng bảng xếp hạng mở hồ sơ (null = ẩn danh) |
| **E. Học tập: quiz, bài tập, livestream** | `saved_answers` ở `/attempts/:id/progress`, 403 `QUIZ_LOCKED_BY_CONTEST` (#177) · `/me/assignments` có `class_name`, `course_id` · Livestream join: mã lỗi `SESSION_ENDED/CANCELLED/NOT_LIVE/FULL`, `user_name`; participants `user_name`; chat `lk-chat-message` đủ trường + `lk-chat-event` ghim/bỏ ghim/xoá; vào lại phòng đầy (#175, #179) | Khôi phục đáp án quiz đang làm; tên lớp ở bài tập; lỗi vào phòng theo mã; chat live hiện người gửi, ghim/xoá realtime |
| **F. Phụ huynh + cài đặt** | (không đổi API phụ huynh) · cài đặt thông báo/nhắc lịch lưu `false` đúng (#176) | Bật nút "Xin phép vắng" và "Nhắn giáo viên" trong chi tiết buổi học (P2/P5 đã có tính năng, nút vẫn tắt); cài đặt thông báo/nhắc lịch bỏ workaround nếu có |

`pending_assignments` đổi nghĩa (chỉ bài chưa nộp) và `points` tự cộng: không đổi shape → chỉ kiểm tra nhãn hiển thị còn đúng nghĩa.

## 2. Cách làm
Mỗi gói một agent, sở hữu file riêng; reviewer agent review chéo; chạy toàn bộ test; log bug backend mới (nếu có) vào `docs/BACKEND_BUG_LOG_STUDENT.md` / `_PARENT.md` và đánh dấu mục đã được backend sửa.
