# Kịch bản kiểm thử thủ công trên giao diện — 40Study mobile

> Dùng cùng `docs/QA_PARITY_TEST_CHECKLIST.md`. Checklist liệt kê **cần kiểm gì**; file này hướng dẫn **bấm theo thứ tự nào** để đi hết các luồng trong một buổi test.
>
> Mỗi bước: làm đúng thao tác → so với cột "Kết quả mong đợi" → đánh `[x]` nếu đạt. Lỗi thì ghi theo mẫu ở mục 9.

---

## 0. Chuẩn bị (≈ 15 phút)

### 0.1 Chạy app

| Bản | Lệnh | Dùng cho |
|---|---|---|
| QA (chính) | `make runQa` | Toàn bộ kịch bản, dữ liệu thật, **không** có dữ liệu demo |
| Dev | `make runDev` | Chỉ mục 7 (nhãn DỮ LIỆU DEMO) |
| Giáo viên API thật | `flutter run --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa --dart-define=TEACHER_UI_PREVIEW=false` | Mục 8 |

- [ ] Backend `main` đang chạy, đã seed (`go run ./cmd/seed` trong `backend/`)
- [ ] Web chạy cùng backend để đối chiếu
- [ ] Ghi lại: commit mobile, commit backend, thiết bị + iOS/Android version

### 0.2 Tài khoản (mật khẩu chung `Demo@123`)

| Ký hiệu | Email | Vai trò |
|---|---|---|
| HS1 | student1@demo.com | Học sinh |
| HS2 | student2@demo.com | Học sinh |
| PH1 | parent1@demo.com | Phụ huynh |
| GV1 | teacher1@demo.com | Giáo viên |

### 0.3 Dữ liệu QA (tạo tự động)

Sau khi seed backend, chạy trong thư mục `mobile/`:

```bash
./scripts/qa/seed_qa_data.sh          # mặc định API=http://localhost:5001/api
```

Script gọi API thật bằng teacher1/admin/student1 (không sửa code backend). Chỉ có tài khoản NEW và thông báo mẫu được ghi thẳng vào Postgres local, vì không có API tạo các dữ liệu này. Chạy lại nhiều lần được: dữ liệu `[QA]` đã có thì script bỏ qua. Thông báo `[QA]` được tạo lại mỗi lần chạy, và buổi học được tạo mới mỗi ngày.

> Script chờ khoảng 20 giây rồi thử lại khi bị rate limit đăng nhập (5 lần/phút). Tránh đăng nhập app đúng lúc script đang chạy.

| Ký hiệu | Dữ liệu | Dùng ở bước |
|---|---|---|
| **K-FREE** | `[QA] Khoá miễn phí` (teacher1, published, `price = 0`): Bài 1 có tài liệu `tai-lieu-qa.pdf`, Bài 2 có `[QA] Quiz bài 2` (2 câu, đạt 50%). HS1 **chưa** ghi danh | 1A-3…5, 1B, 1C, 1D-1 |
| **K-PAID** | `Docker & Kubernetes thực chiến` (seed sẵn, 799.000đ). HS1 chưa ghi danh | 1A-1 |
| **K-ARCH** | `[QA] Khoá đã ngừng bán`, đã archived, **đã nằm trong Đã lưu của HS1** → mở từ tab Đã lưu | 1A-2 |
| **NEW** | `qa.norole@demo.com` / `Demo@123`, chưa có vai trò | 5-1…4 |
| Vai trò tổ chức | `teacher1@demo.com` có thêm ORG_TEACHER và ORG_OWNER → ở màn chọn vai trò, chọn một vai trò tổ chức | 5-5 |
| Bài tập | `[QA] Bài tập không có hạn nộp` và `[QA] Bài tập sắp hết hạn` (còn khoảng 5 giờ 30 phút lúc chạy script), lớp Flutter K5 của HS1. Bài quá hạn có sẵn trong seed | 3B-2…4 |
| Buổi học | `[QA] Buổi học đang diễn ra` (lớp Flutter K5, hôm nay, trạng thái `in_progress`) | 3C-2 |
| Thông báo | 17 thông báo `[QA]` cho HS1 (tổng > 20): 15 thông báo hệ thống, 1 `new_lesson` trỏ tới K-FREE, 1 `lesson_reminder` trỏ tới lịch học | 2-1…10 |
| Liên kết | PH1 ↔ HS1 đang active; HS2 chưa liên kết, chưa có yêu cầu nào | 3, 4 |

Lưu ý khi chạy với backend local:
- Link tài liệu từ MinIO local là `http://`, nên app sẽ **từ chối mở** (app chỉ mở link `https`). Ở 1C-2 chỉ cần kiểm tra danh sách và báo lỗi đúng. Bước mở file chỉ kiểm được trên môi trường có `https`.
- "Bài tập sắp hết hạn" chỉ vào tab "Cần nộp gấp" trong 24 giờ sau khi chạy script. Qua ngày khác thì chạy lại script; buổi học "đang diễn ra" cũng chỉ có trong ngày chạy.
- Muốn test lại 1A (đăng ký K-FREE) thì xoá ghi danh của HS1 trên web, hoặc dùng HS2.

> Bật ghi log mạng nếu có thể (Proxyman/Charles). Che token khi chụp màn hình.

---

## 1. Học sinh — khóa học, bài học, chứng chỉ (HS1, ≈ 25 phút)

### 1A. Đăng ký khóa học

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Đăng nhập HS1 → Khám phá → mở **K-PAID** | Hiện giá + câu "mua trên web, chưa hỗ trợ thanh toán trên app"; **không** có nút mua/đăng ký | [ ] |
| 2 | Tab **Đã lưu** → chạm **K-ARCH** | Backend không trả khoá archived cho người chưa ghi danh → app hiện "Không thể tải khóa học" + "Thử lại" (hoặc nhãn ngừng bán); **không** có nút đăng ký/mua | [ ] |
| 3 | Mở **K-FREE** → bấm **"Đăng ký ngay" 2 lần thật nhanh** | Nút khóa ngay sau lần bấm đầu; log mạng chỉ có **1** request enroll; sau đó màn chuyển sang trạng thái đã đăng ký, vào học được | [ ] |
| 4 | Thoát app hẳn, mở lại → mở K-FREE từ Khám phá | Vẫn là "đã đăng ký" (lấy từ server) | [ ] |
| 5 | Mở web bằng HS1 | Web cũng thấy đã ghi danh K-FREE | [ ] |

### 1B. Tim (Đã lưu) và chia sẻ

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Ở chi tiết K-FREE bấm icon bookmark trên **header** | Icon header và tim ở **thanh dưới** cùng đổi sang "đã lưu" | [ ] |
| 2 | Bấm tim ở **thanh dưới** | Cả hai cùng về "chưa lưu" | [ ] |
| 3 | Lưu lại → mở tab Đã lưu | K-FREE có trong danh sách; chạm vào mở đúng K-FREE | [ ] |
| 4 | Tắt mạng → bấm tim | Tim đổi lại như cũ + báo lỗi mạng | [ ] |
| 5 | **(Mới sửa)** Bấm nút **chia sẻ** trên header | Hiện snackbar "Chia sẻ khóa học chưa khả dụng trên ứng dụng" (English: "Sharing courses is not available in the app yet"). Trước đây bấm không có phản hồi | [ ] |
| 6 | Bật mạng. Bấm bookmark trên màn chi tiết khóa đã hoàn thành | **Không** tự mở màn chứng chỉ | [ ] |

### 1C. Bài học, tài liệu, quiz

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Vào bài có tài liệu → tab Tài liệu | Hiện đúng danh sách file từ server (tên, dung lượng B/KB/MB) | [ ] |
| 2 | Chạm 1 tài liệu | Mở file bằng trình duyệt/app ngoài; không báo "Đã tải xong" giả | [ ] |
| 3 | Vào bài **không** có tài liệu → tab Tài liệu | "Chưa có tài liệu cho bài học này" | [ ] |
| 4 | **(Mới sửa)** Nhìn thanh dưới cùng ở bài đầu | "Bài trước / Đầu khóa", số "1/N", "Bài học", nút "Bài tiếp theo" | [ ] |
| 5 | Ở bài cuối (có quiz, chưa làm) bấm **"Hoàn thành"** | Hộp thoại "Chưa hoàn thành bài tập". Bấm "Làm bài tập" → chuyển sang tab bài tập, bài **chưa** tính hoàn thành | [ ] |
| 6 | Bài có video, chưa xem hết, bấm nút tiếp | Hộp thoại "Chưa xem hết video" với "Xem tiếp" / "Bỏ qua" (nút không im lặng) | [ ] |
| 7 | Làm quiz chính thức và **đạt** | Sau khi server xác nhận, bài tính hoàn thành; lịch sử có nhãn "Chính thức" | [ ] |
| 8 | Mở quiz, **để app ~16 phút** (token hết hạn) rồi nộp | Nộp thành công, **không** báo hết phiên | [ ] |
| 9 | Tắt mạng → mở lại bài đã làm quiz | Banner "Chưa đồng bộ", không hiện "Đạt" từ cache | [ ] |
| 10 | Làm quiz trên **web** bằng HS1 → mở lại bài trên mobile, kéo làm mới | Điểm và trạng thái khớp web | [ ] |

### 1D. Chứng chỉ

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Học xong bài cuối **từ màn chi tiết khóa** | Dialog "Chúc mừng!" + nút "Xem chứng chỉ" → mở đúng chứng chỉ K-FREE | [ ] |
| 2 | Học xong bài cuối **từ Trang chủ / Lịch** (dùng khóa khác nếu cần) | "Xem chứng chỉ" vẫn mở được, hoặc nút bị ẩn khi không xác định được khóa | [ ] |
| 3 | Mở khóa chưa hoàn thành → xem chứng chỉ | "Hãy hoàn thành khóa học trước khi nhận chứng chỉ." | [ ] |
| 4 | Đóng app, mở lại → mở chứng chỉ đã cấp | Vẫn xem được | [ ] |

---

## 2. Học sinh — thông báo (HS1, ≈ 10 phút)

> Tạo thông báo bằng cách: GV1 thêm bài mới vào K-FREE trên web, hoặc gửi lời mời liên kết (mục 4).

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Trang chủ / drawer | Badge = số chưa đọc trên server; = 0 thì **không** có chấm đỏ | [ ] |
| 2 | Mở Thông báo | Tiêu đề + nội dung khớp web | [ ] |
| 3 | Chạm thông báo "bài học mới" của K-FREE | Đánh dấu đã đọc, mở **đúng** K-FREE | [ ] |
| 4 | Chạm thông báo nhắc lịch học | Mở màn Lịch học. **(Mới sửa)** Ở English tiêu đề là "Schedule" | [ ] |
| 5 | Chạm thông báo không có đích (hệ thống) | Mở sheet nội dung đầy đủ + đánh dấu đã đọc | [ ] |
| 6 | Bấm "Đọc tất cả" 2 lần nhanh | Nút khóa trong lúc gửi, chỉ 1 request; xong thì badge về 0 và nút biến mất | [ ] |
| 7 | Vuốt xóa 1 thông báo | Chỉ biến mất sau khi server xóa xong | [ ] |
| 8 | Tắt mạng → vuốt xóa | Item ở lại + báo lỗi | [ ] |
| 9 | Có > 20 thông báo: cuộn xuống cuối | Tải thêm trang, không trùng, không sót (kể cả sau khi vừa xóa 1 item) | [ ] |
| 10 | Đưa app ra nền, tạo thông báo mới trên web, mở lại app | Badge tự cập nhật | [ ] |

---

## 3. Phụ huynh — học tập của con (PH1, ≈ 25 phút)

### 3A. Trang chủ & Tiến độ

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Đăng nhập PH1 → Trang chủ | Card phân tích hiện điểm theo lớp từ dữ liệu thật (vd "8.5/10"); không có "Báo cáo tuần 4", "15%" cố định | [ ] |
| 2 | Học tập → Tiến độ | "KHÓA ĐÃ GHI DANH" = số khóa trên web; số hoàn thành chỉ tính khóa đã có ngày hoàn thành | [ ] |
| 3 | Con chưa có khóa nào | Tiến độ trung bình hiện "—" (không phải 0%) | [ ] |
| 4 | Có ≥ 2 con: **đổi con liên tục** khi màn đang tải | Dữ liệu cuối cùng thuộc đúng con đang chọn | [ ] |
| 5 | Tắt mạng → kéo làm mới | Báo lỗi + "Thử lại", **không** hiện toàn số 0 | [ ] |

### 3B. Bài tập

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Học tập → Bài tập | Danh sách đúng bài của con đang chọn (so với web) | [ ] |
| 2 | Xem nhãn hạn nộp | Bài có hạn: "Còn N ngày" / "Còn N giờ" / "Quá hạn N ngày"; bài không có hạn: "Chưa có hạn nộp" | [ ] |
| 3 | Tab "Cần nộp gấp" | Chỉ có bài còn ≤ 24 giờ và **chưa nộp** | [ ] |
| 4 | Tab "Quá hạn" | Chỉ bài quá hạn; không có bài nào thì thẻ "không có bài quá hạn" | [ ] |
| 5 | Chạm bài thứ nhất, quay lại, chạm bài thứ hai | Mỗi màn chi tiết đúng tiêu đề, trạng thái, đề bài, giáo viên, bài nộp gần nhất của **chính bài đó** | [ ] |
| 6 | Trong chi tiết bài | Không có nút "Nhắc con", "Nhắn giáo viên", "Đặt lịch" | [ ] |

### 3C. Lớp học, insight, gợi ý khóa học

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Học tập → card Lớp học | Số lớp + tên lớp thật | [ ] |
| 2 | Mở 1 lớp | Giáo viên, danh sách buổi, chuyên cần, điểm đúng như web. Buổi đang diễn ra có nhãn **"Đang diễn ra"** (chấm xanh), không bị ghi "sắp học" | [ ] |
| 3 | Insight của con → đổi kỳ (tuần/tháng) | Số liệu tải lại theo kỳ | [ ] |
| 4 | Gợi ý khóa học | Danh sách thật, giá/giảm giá đúng; không có "AI match %" bịa | [ ] |
| 5 | Các nút chia sẻ, PDF, hẹn tư vấn, hotline, nhắn GV | Ghi "(Chưa khả dụng)", không bấm được, không có snackbar "Đã gửi…" | [ ] |

### 3D. Học phí (bản QA)

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Mở tab Học phí | "Thanh toán trực tuyến chưa khả dụng."; nút "Thanh toán (chưa khả dụng)" bị khóa | [ ] |
| 2 | Tìm số tài khoản / VietQR / nội dung chuyển khoản | **Không** có | [ ] |

### 3E. Lịch & hộp thư insight

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Lịch → chi tiết buổi học → menu | "Gửi thông báo", "Trò chuyện", "Gửi đánh giá", "Thêm vào lịch", "Báo cáo thắc mắc" đều "(Chưa khả dụng)" | [ ] |
| 2 | "Sao chép tóm tắt" → dán ra Ghi chú | Nội dung đúng buổi học | [ ] |
| 3 | Hộp thư insight → insight thật | "Gửi lời khen (Chưa khả dụng)" | [ ] |
| 4 | Badge chuông | Chỉ hiện khi có thông báo chưa đọc trên server | [ ] |

---

## 4. Liên kết phụ huynh ↔ học sinh (PH1 + HS2, cần 2 thiết bị hoặc mobile + web, ≈ 15 phút)

| # | Ai | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|---|
| 1 | PH1 | Quản lý con → Thêm con → nhập `abc` → Gửi | Báo lỗi email ngay dưới ô, **không** gửi request | [ ] |
| 2 | PH1 | Mở ô "Mối quan hệ" | Đúng 3 lựa chọn: Bố/Mẹ, Người giám hộ, Ông/Bà | [ ] |
| 3 | PH1 | Dán lời nhắn > 500 ký tự | Ô dừng ở 500, bộ đếm "500/500" | [ ] |
| 4 | PH1 | Nhập email không tồn tại → Gửi | Câu lỗi rõ ràng (không phải lỗi kỹ thuật) | [ ] |
| 5 | PH1 | Nhập email HS2, chọn "Người giám hộ" → bấm Gửi **2 lần** | 1 request; form xóa; "Yêu cầu đã gửi" có HS2 trạng thái "Đang chờ", **không** hiện tên HS2 | [ ] |
| 6 | PH1 | Gửi lại đúng email HS2 | Báo "đã có yêu cầu đang chờ" | [ ] |
| 7 | HS2 | Cài đặt → Liên kết phụ huynh | Thấy yêu cầu của PH1; thông báo "lời mời phụ huynh" chạm vào mở đúng màn này | [ ] |
| 8 | HS2 | Bấm **Chấp nhận** 2 lần / kéo làm mới khi đang xử lý | Chỉ 1 request; chờ server rồi mới cập nhật | [ ] |
| 9 | PH1 | Quay về Trang chủ, Lịch, Học tập, Học phí | Tất cả tự làm mới, thấy HS2 | [ ] |
| 10 | PH1 | Hủy liên kết HS2 (có xác nhận); trong lúc đang hủy bấm Back | Không thoát được khi đang hủy; xong thì HS2 biến mất ở mọi tab | [ ] |
| 11 | HS2 | Tắt mạng → mở Liên kết phụ huynh | Thẻ lỗi mạng + "Thử lại", **không** báo "Chưa có liên kết" | [ ] |

---

## 5. Đăng nhập & vai trò (≈ 10 phút)

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | Đăng nhập **NEW** | Vào màn chọn vai trò (không phải snackbar) | [ ] |
| 2 | Xem danh sách | Chỉ Học sinh / Phụ huynh / Đăng ký làm giáo viên; không có Giáo viên, Admin | [ ] |
| 3 | Chọn Học sinh → bấm "Tiếp tục" 2 lần; trong lúc gửi thử Back | 1 request; không Back được khi đang gửi; vào shell học sinh | [ ] |
| 4 | Đóng app hẳn, mở lại | Vẫn ở shell học sinh, đúng vai trò | [ ] |
| 5 | Đăng xuất → đăng nhập `teacher1@demo.com` → chọn **ORG_TEACHER - Học viện CNTT XYZ** | Thông báo "Vai trò tổ chức chưa được hỗ trợ…", ở lại màn đăng nhập, **không** vào nhầm shell học sinh | [ ] |
| 6 | Hồ sơ → thêm vai trò | Snackbar "Đã thêm vai trò …" | [ ] |
| 7 | **Đổi tài khoản:** HS1 đăng xuất → HS2 đăng nhập cùng máy | Không thấy Đã lưu, kết quả quiz, thông báo, con của HS1 | [ ] |

---

## 6. English (≈ 10 phút)

Đổi ngôn ngữ app sang English, đi lại nhanh các màn sau:

| # | Màn | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | **(Mới sửa)** Bài học → thanh dưới | "Previous / Course start", "Lesson", "Next lesson"; bài cuối "Finish" | [ ] |
| 2 | **(Mới sửa)** Thông báo nhắc lịch → màn Lịch | Tiêu đề "Schedule" | [ ] |
| 3 | **(Mới sửa)** Chi tiết khóa → chia sẻ | "Sharing courses is not available in the app yet" | [ ] |
| 4 | Chi tiết khóa trả phí, Quiz, Đã lưu, Thông báo, Chọn vai trò | Không còn câu tiếng Việt (trừ dữ liệu từ server) | [ ] |
| 5 | Phụ huynh: Học phí, Bài tập, Tiến độ, Liên kết con, Hộp thư insight | Như trên | [ ] |
| 6 | Quiz có 1 câu và 2 câu | "1 question" / "2 questions"; bài tập "1 day left" / "3 days left" | [ ] |
| 7 | Tắt mạng ở một màn bất kỳ | Lỗi mạng bằng tiếng Anh | [ ] |

---

## 7. Bản Dev — dữ liệu demo (`make runDev`, ≈ 5 phút)

| # | Thao tác | Kết quả mong đợi | Đạt |
|---|---|---|---|
| 1 | PH1 → Học phí | Banner "DỮ LIỆU DEMO"; nút "Mô phỏng thanh toán"; "VietQR mô phỏng" | [ ] |
| 2 | Thanh toán demo → "Kiểm tra lại" | Luôn dừng ở "đang xử lý", **không bao giờ** "Thanh toán thành công" | [ ] |
| 3 | Bất kỳ dữ liệu mẫu nào | Luôn có nhãn DEMO; bản QA (mục 1–6) **không** bao giờ hiện dữ liệu mẫu khi API lỗi | [ ] |

---

## 8. Giáo viên (GV1, bản `TEACHER_UI_PREVIEW=false`, ≈ 20 phút)

Làm theo checklist chi tiết trong `docs/TEACHER_API_PARITY_AUDIT.md`. Tối thiểu:

- [ ] Tạo/sửa khóa, bài học → web thấy thay đổi
- [ ] Lớp, bài tập, chấm điểm, lịch khớp web
- [ ] Ví → lọc "Hoàn tiền" chỉ hiện giao dịch hoàn tiền
- [ ] Cuộc thi CODING: nút "Sửa trên web" + dialog giải thích
- [ ] Bản QA không có banner "Dữ liệu mẫu"

---

## 9. Mẫu báo lỗi

```
[Mobile] <tóm tắt lỗi>

Nền tảng: iOS 18.x / Android 14 — thiết bị
Bản build: mobile <commit>, backend <commit>, ENV=qa
Tài khoản & vai trò: student1@demo.com — Học sinh
Bước kịch bản: 1C-5

Các bước:
1. ...
2. ...

Kết quả mong đợi: ...
Kết quả thực tế: ...
Ảnh / video / log mạng: (che token)
```

---

## 10. Tổng kết buổi test

| Mục | Người test | Ngày | Đạt / Tổng | Lỗi (mã bước) |
|---|---|---|---|---|
| 1. HS khóa học | | | / 25 | |
| 2. HS thông báo | | | / 10 | |
| 3. PH học tập | | | / 22 | |
| 4. Liên kết | | | / 11 | |
| 5. Đăng nhập & vai trò | | | / 7 | |
| 6. English | | | / 7 | |
| 7. Dev demo | | | / 3 | |
| 8. Giáo viên | | | / 5 | |
