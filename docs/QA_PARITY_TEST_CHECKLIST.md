# Checklist kiểm thử — Đồng bộ luồng Web – Mobile (parity)

> Nhánh: `fix/security-hardening` (commit `1d7231a`)
> Kế hoạch gốc: `docs/CROSS_PLATFORM_FLOW_PARITY_FIX_PLAN.md`
> Audit giáo viên: `docs/TEACHER_API_PARITY_AUDIT.md`
>
> Đánh dấu `[x]` khi đạt. Ghi lỗi vào cột/ghi chú kèm ảnh chụp, tài khoản, thời điểm. Sau khi đạt hết một mục, cập nhật bảng theo dõi (mục 8) trong kế hoạch gốc.

---

## 0. Chuẩn bị

### 0.1 Môi trường

- [ ] Backend chạy được và đã seed dữ liệu demo (`go run ./cmd/seed` trong `backend/`)
- [ ] Web chạy cùng backend đó (để đối chiếu web ↔ mobile)
- [ ] Mobile cài từ commit `1d7231a`, đã `flutter pub get` + `make gen`

| Bản chạy | Lệnh | Preview (dữ liệu mẫu) | Dùng để |
|---|---|---|---|
| QA (chính) | `make runQa` (`flutter run --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa`) | **Tắt** | Kiểm thử với dữ liệu thật |
| Dev | `make runDev` | Bật | Kiểm tra nhãn DEMO |
| QA + ép preview | `flutter run --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa --dart-define=PREVIEW_DATA=true` | Bật | Kiểm tra demo trên QA |
| Giáo viên API thật | thêm `--dart-define=TEACHER_UI_PREVIEW=false` | Tắt (giáo viên) | P2-5 |

> Mặc định chỉ test bằng **bản QA (preview tắt)**. Không dùng dữ liệu demo làm bằng chứng cho dữ liệu thật.

### 0.2 Tài khoản (mật khẩu chung `Demo@123`)

| Email | Vai trò |
|---|---|
| admin@demo.com | Admin |
| teacher1@demo.com, teacher2@demo.com | Giáo viên |
| student1@demo.com, student2@demo.com | Học sinh |
| parent1@demo.com | Phụ huynh |

Cần thêm (tự tạo): 1 tài khoản **chưa có vai trò**, 1 học sinh **chưa liên kết** phụ huynh, 1 khóa **miễn phí** (`price = 0`), 1 khóa **trả phí**, 1 khóa **archived**.

### 0.3 Ghi lại cho mỗi lần test

- [ ] Phiên bản mobile / web / backend (commit hoặc build)
- [ ] Thiết bị, OS, locale (vi / en)
- [ ] Log mạng hoặc request/response (che token)

---

## 1. Ca kiểm tra chung (áp dụng cho mọi mục)

| Ca | Thao tác | Kết quả phải đạt |
|---|---|---|
| C1 | Cùng tài khoản, thao tác trên web rồi mở mobile (và ngược lại), kéo làm mới | Trạng thái hai bên khớp |
| C2 | User A đăng xuất, user B đăng nhập trên cùng máy | Không thấy bookmark, quiz, con, thông báo của A |
| C3 | API trả danh sách rỗng | Hiện trạng thái rỗng, **không** hiện dữ liệu mẫu |
| C4 | Tắt mạng / API lỗi 401, 403, 404, 5xx | Hiện lỗi + nút thử lại; không hiện "thành công" hay số 0 giả |
| C5 | Bấm thao tác ghi 2 lần liên tiếp; đóng app rồi mở lại | Không tạo yêu cầu trùng; trạng thái lấy lại từ server |
| C6 | So bản QA (preview tắt) và bản Dev (preview bật) | Demo luôn có nhãn **DỮ LIỆU DEMO**; QA không rơi vào dữ liệu mẫu khi API lỗi |
| C7 | Đổi ngôn ngữ app sang English | Các màn đã sửa hiển thị tiếng Anh, không lẫn tiếng Việt |

---

## 2. Phụ huynh (`parent1@demo.com`)

### P0-1. Bài tập của con
- [ ] Học tập → Bài tập: danh sách đúng bài của con đang chọn
- [ ] Trạng thái đúng: Chưa nộp / Đã nộp, chờ chấm / Quá hạn / Hoàn thành (so với web)
- [ ] Hạn nộp hiện theo `due_date` thật ("HẠN dd/MM", "Còn N ngày", "Quá hạn N ngày"); bài không có hạn ghi "Chưa có hạn nộp"
- [ ] "Cần nộp gấp" chỉ hiện khi hạn còn ≤ 24 giờ và chưa nộp
- [ ] Không còn tên giáo viên/lớp tự bịa ("Giáo viên bộ môn", "Lớp học") — thiếu dữ liệu thì ẩn dòng
- [ ] Chạm **bài thứ nhất** và **bài thứ hai**: mỗi màn chi tiết đúng ID, tiêu đề, trạng thái, số lần nộp của bài đó
- [ ] Chi tiết ghi "Chưa có dữ liệu đề bài cho phụ huynh" (backend chưa có route chi tiết)
- [ ] Không còn nút "Nhắc con", "Nhắn giáo viên", "Đặt lịch"
- [ ] Tab "Quá hạn" khi không có bài quá hạn: hiện thẻ "không có bài quá hạn"
- [ ] Con có rất nhiều bài (nếu tạo được > 10.000): hiện "Đang hiển thị x/total…" và tab Quá hạn ghi "Chưa thấy bài quá hạn trong phần đã tải"
- [ ] Tắt mạng → lỗi + "Thử lại", không hiện bài mẫu

### P0-2. Phân tích & tiến độ
- [ ] Trang chủ: card phân tích hiện điểm theo lớp từ dữ liệu điểm thật (vd "8.5/10"); điểm tổng kết "Chưa có dữ liệu" nếu backend chưa có
- [ ] Không còn "Báo cáo tuần 4 • Môn Ngữ Văn", "15%", biểu đồ/insight cố định
- [ ] Màn Tiến độ: "KHÓA ĐÃ GHI DANH" = `total` của `/parent/children/{id}/courses`; số hoàn thành chỉ tính khóa có `completed_at`
- [ ] Tiến độ trung bình = trung bình `progress_percent`; con chưa có khóa hiện "—" (khác 0%)
- [ ] **Đổi con nhanh** khi màn đang tải: dữ liệu cuối cùng thuộc đúng con đang chọn
- [ ] Insight tuần / gợi ý khóa học / chi tiết lớp: hiện "Chưa có dữ liệu" (chờ backend)
- [ ] API lỗi → báo lỗi, không hiện toàn 0
- [ ] So số liệu với web cùng tài khoản

### P0-3. Học phí
- [ ] **Bản QA**: màn Học phí hiện "Thanh toán trực tuyến chưa khả dụng", nút thanh toán bị khóa
- [ ] **Bản Dev**: có banner "DỮ LIỆU DEMO"; nút checkout ghi "Mô phỏng thanh toán"; nhãn "VietQR mô phỏng"
- [ ] Không còn số tài khoản / chủ tài khoản / nội dung chuyển khoản / nút sao chép VietQR
- [ ] Thanh toán demo chỉ dừng ở "đang xử lý" (`pending`), "Kiểm tra lại" vẫn pending — **không bao giờ** ra "Thanh toán thành công"
- [ ] Không có menu chọn trạng thái thành công
- [ ] Chi tiết hóa đơn / lịch sử: nút PDF, chia sẻ, biên lai bị khóa "(Chưa khả dụng)"
- [ ] Bấm thanh toán 2 lần → chỉ 1 yêu cầu
- [ ] Sao chép mã giao dịch: chỉ báo "đã sao chép" khi dán ra được

### P0-4. Hành động chưa có backend
- [ ] Lịch → chi tiết buổi học: "Gửi thông báo", "Trò chuyện", "Gửi đánh giá", "Thêm vào lịch", "Báo cáo thắc mắc" hiện "(Chưa khả dụng)" và không bấm được
- [ ] "Sao chép tóm tắt": dán ra đúng nội dung; ở English ngày hiện "Friday, …" (không "Thứ Sáu")
- [ ] Hộp thư insight: insight thật → "Gửi lời khen (Chưa khả dụng)"; insight demo → "Đã mô phỏng lời khen" (không ghi "đã gửi đến con")
- [ ] Kéo làm mới hộp thư khi đang gửi lời khen → không gửi trùng, thẻ không mất
- [ ] Insights / Gợi ý khóa / Chi tiết lớp: chia sẻ, PDF, hẹn trao đổi, tư vấn, hotline, nhắn tin GV, xem bài học đều "(Chưa khả dụng)"
- [ ] Không còn snackbar "Đã gửi…", "Đang mở…", "Đã tải…" cho thao tác chưa xảy ra

### P1-2. Liên kết con (phía phụ huynh)
- [ ] Thêm con: form email + quan hệ (Bố/Mẹ, Người giám hộ, Ông/Bà) + lời nhắn ≤ 500 ký tự
- [ ] Email sai định dạng → báo lỗi ngay dưới form
- [ ] Email không tồn tại / đã có yêu cầu đang chờ / đã liên kết / gửi quá nhiều (429) → câu lỗi đúng, có cả bản English
- [ ] Gửi thành công → form xóa, yêu cầu xuất hiện trong "Yêu cầu đã gửi" với trạng thái "Đang chờ"
- [ ] Yêu cầu đang chờ **không** hiện tên học sinh
- [ ] Hủy yêu cầu → có xác nhận; yêu cầu đã xử lý ở nơi khác → báo lỗi và tải lại
- [ ] Hủy liên kết con: có xác nhận, không bấm Back được khi đang hủy, xong thì con biến mất
- [ ] Sau khi hủy/thêm con rồi quay lại: tab Trang chủ, Lịch, Học tập, Học phí tự làm mới; con đã hủy không còn được chọn
- [ ] Học sinh chấp nhận trên **web** trước khi phụ huynh mở Quản lý con → quay về vẫn thấy con mới ở các tab
- [ ] Kéo làm mới Trang chủ khi lấy danh sách con lỗi → thẻ "Danh sách con có thể chưa được cập nhật" + "Thử lại"

### Chung phụ huynh
- [ ] Badge thông báo ở header chỉ hiện khi có thông báo chưa đọc (lấy từ server)
- [ ] Thoát ra/vào app → badge cập nhật

---

## 3. Học sinh (`student1@demo.com`, `student2@demo.com`)

### P1-2. Liên kết phụ huynh (phía học sinh)
- [ ] Cài đặt → Liên kết phụ huynh: thấy yêu cầu đến
- [ ] Chấp nhận / Từ chối → chờ server rồi mới cập nhật (trước đây luôn lỗi 400)
- [ ] Bấm 2 lần / kéo làm mới khi đang xử lý → không gửi trùng
- [ ] Hủy liên kết phụ huynh có xác nhận
- [ ] Một danh sách lỗi → thẻ lỗi + "Thử lại", không báo "Chưa có liên kết"
- [ ] Màn rỗng vẫn kéo làm mới được
- [ ] Tắt mạng / timeout → câu lỗi mạng tương ứng
- [ ] Đối chiếu web: chấp nhận trên mobile → web phụ huynh thấy con mới

### P1-1. Đăng ký khóa học
- [ ] Khóa miễn phí (`price = 0`): "Đăng ký ngay" → ghi danh thật, tải lại rồi vào học
- [ ] Bấm 2 lần → chỉ 1 request
- [ ] Khóa trả phí: hiện giá + "mua trên web, chưa hỗ trợ thanh toán trên app", **không** có nút mua
- [ ] Khóa archived → "ngừng bán"; khóa không tồn tại → thông báo, không có nút
- [ ] Khóa đã đăng ký (mua trên web), mở từ Đã lưu / Khám phá → nhận đúng trạng thái đã đăng ký
- [ ] Phụ huynh không thấy nút đăng ký
- [ ] Khách chưa đăng nhập (nếu có lối vào): bấm đăng ký → màn đăng nhập → đăng nhập xong quay lại đúng khóa
- [ ] Đối chiếu web: đăng ký trên mobile → web thấy đã ghi danh

### P2-3. Chứng chỉ
- [ ] Học xong bài cuối **từ màn chi tiết khóa** → dialog "Chúc mừng!" có nút "Xem chứng chỉ" → mở đúng chứng chỉ khóa đó
- [ ] Học xong bài cuối **từ Trang chủ / Lịch** → "Xem chứng chỉ" vẫn mở được (hoặc nút bị ẩn nếu không xác định được khóa)
- [ ] Bấm bookmark trên màn chi tiết khóa → **không** tự mở màn chứng chỉ
- [ ] Khóa chưa hoàn thành → "Chứng chỉ chưa sẵn sàng"
- [ ] Đóng app, mở lại → vẫn xem được chứng chỉ đã cấp (kể cả khi có nhiều chứng chỉ)

### P2-1. Quiz
- [ ] Làm quiz chính thức đạt → bài học tính hoàn thành sau khi server xác nhận
- [ ] Lượt luyện tập (nếu có) hiện nhãn "Luyện tập", không tính hoàn thành
- [ ] Bài có > 20 quiz: hiện đủ
- [ ] Làm quiz trên **web** rồi mở mobile → trạng thái và điểm khớp
- [ ] Xem lịch sử: chọn được từng lượt làm, nhãn "Chính thức" / "Luyện tập"
- [ ] **Để app quá 15 phút (access token hết hạn) rồi nộp bài** → nộp thành công, không báo "Phiên đăng nhập hết hạn"
- [ ] Tắt mạng khi mở bài → banner "Chưa đồng bộ", không tính "Đạt"
- [ ] Danh sách quiz tải lỗi → "Không tải được bài tập" + thử lại, không cho hoàn thành bài
- [ ] Nộp bài lỗi 403/404 → câu lỗi riêng của lúc nộp
- [ ] Bài có video chưa xem đủ, bấm "Tiếp" → thông báo cần xem đủ video/làm đủ bài (nút không im lặng)
- [ ] Đăng xuất, user khác đăng nhập cùng máy → không thấy kết quả quiz cũ

### P2-2. Đã lưu / Wishlist
- [ ] Bấm tim ở header và thanh dưới màn chi tiết khóa → cùng trạng thái
- [ ] Lưu/bỏ lưu ở chi tiết khóa → màn Đã lưu và card Khám phá cập nhật ngay
- [ ] Chạm item trong Đã lưu → mở đúng khóa
- [ ] Tắt mạng khi bấm tim → đổi lại như cũ + thông báo lỗi
- [ ] Mở chi tiết khóa khi `/wishlist/ids` lỗi → tim bị khóa + nút thử lại (không hiện "chưa lưu")
- [ ] Lưu trên web → mobile thấy sau khi làm mới (và ngược lại)
- [ ] Đổi tài khoản → danh sách không lẫn
- [ ] Bookmark cục bộ từ bản cũ không bị đẩy lên tài khoản

### P2-4. Tài liệu bài học
- [ ] Bài thật: tab Tài liệu hiện "Chưa có tài liệu cho bài học này"
- [ ] Nút tải tài liệu khóa học bị khóa "(Chưa khả dụng)"
- [ ] Bản Dev: tài liệu mẫu có banner demo, nút tải bị khóa, không có "Đã tải xong"

### P1-4. Thông báo
- [ ] Danh sách hiện đúng tiêu đề + nội dung (so với web)
- [ ] Badge ở Home/drawer = số chưa đọc trên server; = 0 thì không có chấm đỏ
- [ ] Chạm thông báo khóa học → mở đúng khóa; thông báo lịch → mở Lịch; loại không có đích → mở nội dung + đánh dấu đã đọc
- [ ] Đọc một / đọc tất cả → badge cập nhật
- [ ] Vuốt xóa → chỉ biến mất sau khi server xóa; tắt mạng → item ở lại + thông báo lỗi
- [ ] Cuộn xuống cuối → tải thêm trang, không trùng, không sót sau khi xóa
- [ ] Thoát app ra nền rồi mở lại → badge làm mới
- [ ] English: lỗi hết phiên / xóa thất bại hiện tiếng Anh

---

## 4. Đăng nhập & vai trò

### P1-3. Tài khoản chưa có vai trò
- [ ] Đăng nhập tài khoản chưa có vai trò → màn chọn vai trò (không còn snackbar)
- [ ] Chỉ thấy Học sinh / Phụ huynh / Đăng ký làm giáo viên (không thấy Giáo viên, Admin)
- [ ] Chọn → vào đúng shell; đóng app mở lại → vẫn đúng vai trò
- [ ] Bấm "Tiếp tục" 2 lần → 1 request; khi đang gửi không Back được
- [ ] Phiên hết hạn (chờ lâu rồi chọn) → thông báo và về màn đăng nhập
- [ ] Tắt mạng khi tải vai trò → lỗi + "Thử lại"; English hiển thị tiếng Anh

### Vai trò tổ chức
- [ ] Tài khoản có vai trò tổ chức, chọn vai trò đó → thông báo "chưa hỗ trợ trên ứng dụng", về màn đăng nhập (không vào nhầm shell học sinh)

### Thêm vai trò
- [ ] Hồ sơ → thêm vai trò → snackbar "Đã thêm vai trò …" (English: tiếng Anh)

---

## 5. Giáo viên (`teacher1@demo.com`) — P2-5

Chạy với `--dart-define=TEACHER_UI_PREVIEW=false`. Làm theo checklist chi tiết trong `docs/TEACHER_API_PARITY_AUDIT.md` và ghi kết quả (HTTP status, quan sát) vào đó.

- [ ] Tạo / sửa khóa học, nội dung bài học → web thấy thay đổi
- [ ] Lớp học, bài tập, chấm điểm, lịch → khớp web
- [ ] Ví → lọc "Hoàn tiền" chỉ hiện giao dịch hoàn tiền (trước hiện cả thu nhập)
- [ ] Thảo luận theo bài học → phân trang không sót bài
- [ ] Cuộc thi QUIZ: sửa được; cuộc thi CODING: nút "Sửa trên web" + dialog giải thích, không mở form
- [ ] Lỗi quyền (tài khoản khác) → báo lỗi đúng
- [ ] Bản preview (Dev): banner "Dữ liệu mẫu · Chỉ xem giao diện" ở **mọi** màn (cả màn mở sâu); thao tác ghi bị chặn
- [ ] Bản QA: không có banner demo

---

## 6. Android (cần Android SDK)

- [ ] `make debug_apk` build thành công (manifest mới: `allowBackup=false`, `data_extraction_rules.xml`)
- [ ] Cài app, đăng nhập, gỡ cài đặt, cài lại → không bị lỗi đọc secure storage
- [ ] Settings → Backup không sao lưu dữ liệu app

---

## 7. Đa ngôn ngữ

- [ ] Chuyển app sang English, đi qua: Học phí, Hộp thư insight, Bài tập, Tiến độ, Liên kết con, Chi tiết khóa, Quiz, Đã lưu, Thông báo, Chọn vai trò, banner giáo viên
- [ ] Không còn câu tiếng Việt trong các phần đã sửa (trừ dữ liệu từ server và dữ liệu mẫu)
- [ ] Số ít/nhiều đúng (vd "1 question", "2 questions")

---

## 8. Ghi nhận ngoài phạm vi mobile (không phải lỗi app)

Các mục sau hiện "Chưa có dữ liệu" / "Chưa khả dụng" là **đúng thiết kế**, chờ backend (đã log 13 bug):
chi tiết bài tập phụ huynh, lọc bài tập theo trạng thái, danh sách/chi tiết lớp, insight, gợi ý khóa học, tài liệu bài học, học phí, hành động phụ huynh (nhắc con, hẹn GV, xin phép, đánh giá, lời khen), `is_enrolled`, mã lỗi enroll/chứng chỉ, thông báo `event_reminder`/`parent_invitation_*`.

---

## 9. Kết quả

| Phần | Người test | Ngày | Đạt / Lỗi | Ghi chú |
|---|---|---|---|---|
| 1. Ca chung | | | | |
| 2. Phụ huynh | | | | |
| 3. Học sinh | | | | |
| 4. Đăng nhập & vai trò | | | | |
| 5. Giáo viên | | | | |
| 6. Android | | | | |
| 7. Đa ngôn ngữ | | | | |
