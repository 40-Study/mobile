# Log bug gửi Backend: role Phụ huynh (sau đợt parity mobile ↔ web)

> Phát hiện khi nối mobile phụ huynh với backend (01/12/2026). Mỗi mục theo mẫu báo bug của nhóm.
> Mobile đã có cách xử lý tạm (ghi ở dòng "Mobile hiện tại"); backend sửa xong thì mobile bỏ được workaround.

**Mức ưu tiên:** 🔴 Cao (sai dữ liệu / riêng tư) · 🟠 Trung bình (sai contract, mobile phải đoán) · 🟢 Thấp (thiếu dữ liệu / đề xuất)

| # | Mức | Tiêu đề | Khu vực | Trạng thái (backend `main` @ `e54682f`) |
|---|---|---|---|---|
| 1 | 🔴 | `GET /invitations/pending` trả nguyên model, lộ `token_hash` và `invitee_email` | Liên kết gia đình / Bảo mật | ⏳ Còn mở |
| 2 | 🟠 | `GET /invitations/pending` không preload `student` nên không biết con nào mời | Liên kết gia đình | ⏳ Còn mở |
| 3 | 🟠 | Lời mời đã quá `expires_at` vẫn nằm trong danh sách pending | Liên kết gia đình | ⏳ Còn mở |
| 4 | 🟠 | `/invitations/*` lỗi trả `err.Error()` thô, respond luôn 400 không có `code` | Liên kết gia đình | ⏳ Còn mở |

> **Kiểm tra lại 01/12/2026 (backend `main` @ `e54682f`, sau PR #174–#179):** cả 4 mục vẫn còn, đã đối chiếu code:
> - #1: `GetPendingInvitations` vẫn trả `[]model.ParentInvitation` (`parent_invitation_service.go:422`); model vẫn có `json:"token_hash"` (`model/parent_invitation.go:47`) và `json:"invitee_email"` (`:31`).
> - #2: `FindPendingByInviteeUserID` (`parent_invitation_repository.go:77-81`) vẫn không `Preload("Student")`.
> - #3: Query vẫn chỉ lọc `status IN (invited, pending)`; `ExpireOldInvitations` có trong repository nhưng không nơi nào gọi.
> - #4: `RespondToInvitation` lỗi vẫn trả 400 + `"error": err.Error()`, không `code`; `GetPendingInvitations` lỗi vẫn 500 + `err.Error()` (`parent_invitation_handler.go`).
> - Các PR #174–#179 không đổi router/handler/service của phụ huynh (`parent_*`, `family`, `absence_request`).

---

## 1. 🔴 [API] `GET /invitations/pending` trả nguyên model, lộ `token_hash` và `invitee_email`

- **Nền tảng:** API (ảnh hưởng mobile + web)
- **Tài khoản & vai trò:** Phụ huynh có lời mời từ con đang chờ
- **Trình duyệt:** Không áp dụng (gọi API)
- **Các bước:**
  1. Học sinh mời phụ huynh qua `POST /api/invitations/invite`.
  2. Phụ huynh gọi `GET /api/invitations/pending`.
- **Kết quả mong đợi:** Trả DTO chỉ gồm trường cần hiển thị (`id`, `relationship`, `message`, `created_at`, `expires_at`, `student{id,user_name,full_name,avatar_url}`).
- **Kết quả thực tế:** Handler trả thẳng `[]model.ParentInvitation` (`internal/handler/parent_invitation_handler.go:158`, `internal/service/parent_invitation_service.go:422`), JSON có `token_hash` (`internal/model/parent_invitation.go:46`) và `invitee_email`.
- **Mobile hiện tại:** Chỉ đọc các trường cần hiển thị, bỏ qua phần còn lại. Không tự che được vì server vẫn gửi.
- **Ảnh:** (đính kèm response JSON)

## 2. 🟠 [API] `GET /invitations/pending` không preload `student` nên không biết con nào mời

- **Nền tảng:** API (ảnh hưởng mobile + web `PendingInvitationsCard`)
- **Tài khoản & vai trò:** Phụ huynh có lời mời từ con đang chờ
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Như mục 1, gọi `GET /api/invitations/pending`.
- **Kết quả mong đợi:** Mỗi item có `student` (tên, avatar) để phụ huynh biết con nào mời.
- **Kết quả thực tế:** `FindPendingByInviteeUserID` (`internal/repository/parent_invitation_repository.go:77`) không gọi `Preload("Student")`, nên `student` bị bỏ (omitempty). Cần thêm `Preload("Student")` (và nên trả DTO như mục 1).
- **Mobile hiện tại:** Hiện tên mặc định "Học viên"; có test khoá fallback này.
- **Ảnh:**

## 3. 🟠 [API] Lời mời đã quá `expires_at` vẫn nằm trong danh sách pending

- **Nền tảng:** API
- **Tài khoản & vai trò:** Phụ huynh có lời mời đã quá 7 ngày
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Tạo lời mời, để quá `expires_at` (hoặc sửa DB).
  2. Gọi `GET /api/invitations/pending`.
- **Kết quả mong đợi:** Lời mời hết hạn không có trong danh sách (hoặc có `status = expired`).
- **Kết quả thực tế:** Query chỉ lọc `status IN (invited, pending)`, không lọc `expires_at > now()` (`parent_invitation_repository.go:79`).
- **Mobile hiện tại:** Hiện nhãn "Đã hết hạn"; nếu bấm chấp nhận mà server từ chối thì báo lỗi rồi tải lại.
- **Ảnh:**

## 4. 🟠 [API] `/invitations/*` lỗi trả `err.Error()` thô, respond luôn 400 không có `code`

- **Nền tảng:** API
- **Tài khoản & vai trò:** Phụ huynh
- **Trình duyệt:** Không áp dụng
- **Các bước:**
  1. Gọi `POST /api/invitations/{id}/respond` với lời mời đã xử lý / hết hạn / không thuộc mình.
- **Kết quả mong đợi:** 4xx có `code` riêng (vd `INVITATION_EXPIRED`, `INVITATION_NOT_PENDING`, `INVITATION_NOT_FOUND`), không lộ chuỗi lỗi nội bộ.
- **Kết quả thực tế:** `parent_invitation_handler.go:145-150` luôn trả 400 kèm `"error": err.Error()`; `GetPendingInvitations` lỗi trả 500 kèm `err.Error()`.
- **Mobile hiện tại:** Không hiện chuỗi server; hiện câu lỗi chung rồi tải lại danh sách.
- **Ảnh:**
