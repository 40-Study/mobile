# Plan: Phụ huynh mobile ↔ web — bỏ dữ liệu giả và bổ sung tính năng

> Ngày lập: 01/12/2026 · Mobile `fix/security-hardening` @ `3a33c34` · Backend `main` (chỉ đọc) · Web `(dashboard)/parent/children/[id]`
> Cách làm giống đợt Học sinh: giữ giao diện hiện có, nối API thật, bỏ dữ liệu giả ở QA/prod, bổ sung phần web có mà mobile thiếu.

## 1. Hiện trạng

### 1.1 Mobile đang có (5 tab: Trang chủ · Lịch · Học tập · Học phí · Hồ sơ)
| Nhóm | Màn | Nguồn dữ liệu |
|---|---|---|
| Con | Quản lý con, thêm con (gửi lời mời liên kết), chi tiết con | API thật `/api/me/children`, `/api/family/link-requests*`, `/api/family/children/:id` |
| Trang chủ | Tổng quan con, hộp "insight" gia đình | `/parent/children/:id/overview`, `/insights`; **hộp insight: dữ liệu mẫu, "đánh dấu đã đọc" chỉ đổi cục bộ, "gửi động viên" chưa có** |
| Lịch | Lịch con, chi tiết buổi | `/parent/children/:id/schedule` |
| Học tập | Khoá học, lớp, chi tiết lớp, bài tập + chi tiết, điểm, tiến độ, insight học tập, khoá gợi ý | API thật `courses/classes/assignments/grades/insights/recommended-courses` |
| Học phí | Tổng quan, hoá đơn, chi tiết, thanh toán, lịch sử, kết quả | **Chỉ có dữ liệu mẫu**: ở QA/prod ném `PaymentUnavailableException` → màn "chưa khả dụng" |
| Thông báo | Màn thông báo dùng chung | API thật |

Dữ liệu mẫu chỉ bật ở bản dev (`kPreviewDataEnabled`): con mẫu "Minh/Lan/Tùng", hoá đơn mẫu, insight mẫu.

### 1.2 Web có mà mobile thiếu
Web trang con có 10 tab: Tổng quan · **Phân tích** · Khoá học · Lớp học · Điểm số · Lịch học · **Điểm danh** · Bài tập · **Học phí** · **Xin phép vắng**.

| Tính năng web | API backend | Mobile |
|---|---|---|
| **Điểm danh** của con | `GET /parent/children/:id/attendance` | ❌ chưa có |
| **Xin phép vắng** cho con (tạo, xem, huỷ) | `POST/GET /parent/children/:id/absence-requests`, `POST …/:requestId/cancel` | ❌ chưa có |
| **Phân tích**: độ tập trung, giờ học (learning sessions) | `GET /parent/children/:id/focus` | ❌ chưa có |
| **Báo cáo AI** về con | `GET /parent/children/:id/ai-report` | ❌ (web có thẻ; sản phẩm đang tắt AI → cần chốt) |
| **Học phí của con** (đơn hàng do con tạo, xem, trả hộ, kiểm tra thanh toán, biên lai) | `/parent/children/:id/orders` (+ `/:orderId`, `/payment-intent`, `/payment-status`, `/check-payment`, `/receipt`) | ❌ màn Học phí đang là dữ liệu mẫu |
| Thời khoá biểu | `GET /parent/children/:id/timetable` | ⚠️ mobile chỉ dùng `/schedule` |
| **Tin nhắn** (phụ huynh nhắn giáo viên) | `/conversations/*` (web `/messages` cho STUDENT, PARENT) | ❌ phụ huynh chưa có lối vào tin nhắn |
| Cuộc thi (xem) | `/contests` (web cho PARENT) | ❌ |
| Liên kết gia đình: lời mời đến, danh sách phụ huynh đã liên kết | `/family/link-requests/incoming`, `/respond`, `/family/parents` | ⚠️ cần kiểm tra luồng phía phụ huynh |

## 2. Việc cần làm

### Phase A — Bỏ dữ liệu giả (P0)
| Mã | Việc | Cách làm |
|---|---|---|
| A1 | Hộp insight gia đình | Dùng `/parent/children/:id/insights` thật cho từng con; "đánh dấu đã đọc" lưu theo user (local, có `clearAll` khi đăng xuất) hoặc ẩn nếu không có API; **ẩn "gửi động viên"** (không có API) |
| A2 | Học phí | Thay dữ liệu mẫu bằng `/parent/children/:id/orders` (xem B4); ở bản dev vẫn giữ demo |
| A3 | Rà toàn bộ `enablePreviewFallback` | Bảo đảm QA/prod không bao giờ trả số liệu bịa; thiếu dữ liệu → "Chưa có dữ liệu" |

### Phase B — Nối API web đã có (P1)
| Mã | Việc | API |
|---|---|---|
| B1 | **Điểm danh** của con (danh sách buổi + trạng thái, tỉ lệ chuyên cần) | `/attendance` |
| B2 | **Xin phép vắng**: tạo (chọn buổi sắp tới, lý do), danh sách + trạng thái duyệt, huỷ | `/absence-requests` |
| B3 | **Phân tích**: độ tập trung theo ngày/tuần, phút học (biểu đồ dùng skill `dataviz`) | `/focus` |
| B4 | **Học phí của con**: danh sách đơn, chi tiết, trạng thái thanh toán, biên lai — **trả hộ: cần chốt** (mục 3) | `/orders*` |
| B5 | Thời khoá biểu (nếu web hiển thị khác lịch) | `/timetable` |
| B6 | **Tin nhắn** cho phụ huynh (dùng lại màn Tin nhắn/Chat + realtime đã làm cho học sinh; danh bạ giáo viên của con) | `/conversations/*` |
| B7 | Liên kết gia đình đầy đủ phía phụ huynh (lời mời đến, phụ huynh khác đã liên kết) | `/family/*` |
| B8 | Cuộc thi (chỉ xem) nếu cần | `/contests` |

### Phase C — Kiểm thử
- Bộ test UT/IT phụ huynh mới (giống bộ học sinh), chạy toàn bộ, log bug backend phụ huynh.

## 3. Quyết định đã chốt (01/12/2026)
1. **Học phí:** chỉ xem (đơn, chi tiết, trạng thái thanh toán, biên lai) + nút "Thanh toán trên web"; KHÔNG thanh toán trên mobile.
2. **Báo cáo AI về con** (`/parent/children/:id/ai-report`): **CÓ làm** (theo yêu cầu người dùng).
3. **Cuộc thi cho phụ huynh:** không làm.

## 4. Chia việc (giống đợt học sinh)
| Gói | Nội dung | File sở hữu |
|---|---|---|
| P1 | A1, A3 + B5 (insight, lịch) | `parent/{repository,presentation}/{home,insights_inbox,schedule}` |
| P2 | B1 + B2 (điểm danh, xin phép vắng) — mục mới trong chi tiết con | `parent/.../children/**`, data/bloc mới `absence`, `attendance` |
| P3 | B3 (phân tích độ tập trung) + **Báo cáo AI** | data/bloc/presentation mới `analytics`, `ai_report` |
| P4 | A2 + B4 (học phí) | `parent/{repository,presentation}/payment/**` |
| P5 | B6 + B7 (tin nhắn, liên kết gia đình) | `parent/presentation/{profile,children}`, lối vào shell |

Làm bằng Claude agent hoặc Codex (`gpt-6.2-astra`), Claude review agent review chéo; giữ giao diện hiện có của phụ huynh, chỉ thêm phần mới theo cùng phong cách.
