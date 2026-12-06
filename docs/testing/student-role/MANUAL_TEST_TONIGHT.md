# Test tay tối nay — role Học sinh

Nguồn: `MANUAL_TEST_TONIGHT.csv` (ca không có test tự động hoặc cần thiết bị/backend thật, đã sắp theo thứ tự chạy). Ca có test tự động đã được kiểm bằng `flutter test`, không cần chạy tay.

- Tổng ca chạy tay: **1750** — **P0: 428** (chạy tối nay), P1: 1322 (chạy khi còn thời gian, lọc cột Priority trong CSV).

## 0. Chuẩn bị (10 phút)

1. Backend `main` chạy, đã seed: `go run ./cmd/seed` (trong `backend/`).
2. Tạo dữ liệu QA: `./scripts/qa/seed_qa_data.sh` (trong `mobile/`) — khoá miễn phí/archived, bài tập sắp hết hạn & không hạn, buổi học đang diễn ra, tài khoản chưa có vai trò, thông báo > 20.
3. Chạy app bản QA: `make runQa` (preview tắt). Mở web cùng backend để đối chiếu.
4. Tài khoản (mật khẩu `Demo@123`): `student1@demo.com`, `student2@demo.com`, `parent1@demo.com`, `teacher1@demo.com`, `qa.norole@demo.com`.
5. Ghi lại: commit mobile/backend, thiết bị + OS, locale.

## 1. Smoke trước (15 phút) — dừng lại báo bug nếu fail

Đăng nhập HS1 → Trang chủ → mở 1 khoá → mở bài học → quay lại → drawer: Diễn đàn, Bảng xếp hạng, Cuộc thi, Xu, Voucher, Xác thực chứng chỉ → Cài đặt → English → về Tiếng Việt → Đăng xuất.
Có thể chạy tự động trên thiết bị: `flutter test integration_test/student/student_smoke_e2e_test.dart --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa --dart-define=QA_STUDENT_PASSWORD=<mật khẩu QA> -d <device>`

## 2. Ca P0 theo thứ tự (tích cột Đạt, ghi bug theo mẫu ở cuối)

### AUT — Đăng nhập (6 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-AUT-169 | Đăng nhập — lỗi 401 | response=401; message có/không có; email/password; POST /api/auth/login | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-AUT-177 | Đăng nhập — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-AUT-179 | Đăng nhập — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T1-AUT-191 | Đăng ký — lỗi 401 | response=401; message có/không có; email/username/fullName/password/confirmPassword; registerRequest | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-AUT-199 | Đăng ký — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-AUT-201 | Đăng ký — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### OTP — OTP đăng ký (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-OTP-012 | OTP đăng ký — lỗi 401 | response=401; message có/không có; email/otp 6 ASCII digits; registerVerify/resend | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-OTP-020 | OTP đăng ký — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-OTP-022 | OTP đăng ký — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### ROL — Đăng ký vai trò học sinh (6 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-ROL-012 | Đăng ký vai trò học sinh — lỗi 401 | response=401; message có/không có; system roles; STUDENT; sessionToken; selectRole | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-ROL-020 | Đăng ký vai trò học sinh — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-ROL-022 | Đăng ký vai trò học sinh — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T1-ROL-036 | Chọn vai trò — lỗi 401 | response=401; message có/không có; 0/1/n system roles; STUDENT; admin role | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-ROL-044 | Chọn vai trò — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-ROL-046 | Chọn vai trò — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### SES — Phiên đăng nhập và logout (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-SES-010 | Phiên đăng nhập và logout — lỗi 401 | response=401; message có/không có; refreshToken; clearSession; _clearLocalUserData; quiz/search/contest draft | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-SES-018 | Phiên đăng nhập và logout — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-SES-020 | Phiên đăng nhập và logout — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### PWD — Quên mật khẩu (26 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-PWD-012 | Quên mật khẩu — lỗi 401 | response=401; message có/không có; resetPasswordRequest(email) | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-PWD-020 | Quên mật khẩu — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-PWD-022 | Quên mật khẩu — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T1-PWD-036 | OTP quên mật khẩu — lỗi 401 | response=401; message có/không có; email/otp; resend; countdown | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-PWD-044 | OTP quên mật khẩu — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-PWD-046 | OTP quên mật khẩu — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T1-PWD-060 | Đặt lại mật khẩu — lỗi 401 | response=401; message có/không có; email/otp/newPassword/confirmPassword | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-PWD-068 | Đặt lại mật khẩu — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-PWD-070 | Đặt lại mật khẩu — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T5-PWD-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | mật khẩu che mặc định; validate trước request; chuyển đúng revokeOthers; không hiện mật khẩu trong lỗi; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-PWD-008 | Loading | request pending 2 giây | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-009 | Thành công | HTTP 200; dữ liệu 1 item | mật khẩu che mặc định; validate trước request; chuyển đúng revokeOthers; không hiện mật khẩu trong lỗi |
| [ ] | T5-PWD-010 | Mất mạng | Dio connectionError; không có response | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-011 | Timeout | Dio receiveTimeout / connectionTimeout | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-012 | HTTP 400 | HTTP 400; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-015 | HTTP 404 | HTTP 404; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-016 | HTTP 409 | HTTP 409; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-017 | HTTP 422 | HTTP 422; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-018 | HTTP 500 | HTTP 500; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PWD-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-PWD-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-PWD-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-PWD-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T5-PWD-029 | Đồng bộ web ↔ mobile hai chiều | QA cùng user; đổi tên/phone/avatar; revoke session; đổi xu/voucher | Hai phía khớp dữ liệu server; session bị revoke hết quyền; số dư/voucher không bị trừ/cấp lặp |

### SHL — Shell học sinh (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-SHL-020 | Shell học sinh — lỗi 401 | response=401; message có/không có; home/learning/schedule/achievement/profile; unreadCount | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-SHL-028 | Shell học sinh — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-SHL-030 | Shell học sinh — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### DRW — Drawer học tập và cộng đồng (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-DRW-038 | Drawer học tập và cộng đồng — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### HOM — Trang chủ (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-HOM-005 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-HOM-012 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-HOM-016 | Trạng thái mạng 401 | /api/me/timetable; /api/me/assignments; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-HOM-024 | Phân quyền và bảo mật dữ liệu | /api/me/timetable; /api/me/assignments; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### LRN — LearningScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-LRN-045 | LearningScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-LRN-046 | LearningScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-LRN-051 | LearningScreen: xử lý 401 | GET /api/enrollments?status=active&page=1; GET /api/courses?page=1&page_size=20; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-LRN-052 | LearningScreen: xử lý 403 | GET /api/enrollments?status=active&page=1; GET /api/courses?page=1&page_size=20; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-LRN-054 | LearningScreen: xử lý 409 | GET /api/enrollments?status=active&page=1; GET /api/courses?page=1&page_size=20; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-LRN-061 | LearningScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-LRN-062 | LearningScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-LRN-063 | LearningScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-LRN-065 | LearningScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-LRN-068 | LearningScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### EXP — ExploreCoursesScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-EXP-014 | ExploreCoursesScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-EXP-015 | ExploreCoursesScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-EXP-020 | ExploreCoursesScreen: xử lý 401 | GET /api/courses?page=1&page_size=20; GET /api/wishlist/ids; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-EXP-021 | ExploreCoursesScreen: xử lý 403 | GET /api/courses?page=1&page_size=20; GET /api/wishlist/ids; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-EXP-023 | ExploreCoursesScreen: xử lý 409 | GET /api/courses?page=1&page_size=20; GET /api/wishlist/ids; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-EXP-030 | ExploreCoursesScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-EXP-031 | ExploreCoursesScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-EXP-032 | ExploreCoursesScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-EXP-034 | ExploreCoursesScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-EXP-037 | ExploreCoursesScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### ALL — AllCoursesScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-ALL-007 | AllCoursesScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-ALL-008 | AllCoursesScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-ALL-013 | AllCoursesScreen: xử lý 401 | GET /api/enrollments?status=active; GET /api/courses; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-ALL-014 | AllCoursesScreen: xử lý 403 | GET /api/enrollments?status=active; GET /api/courses; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-ALL-016 | AllCoursesScreen: xử lý 409 | GET /api/enrollments?status=active; GET /api/courses; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-ALL-023 | AllCoursesScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-ALL-024 | AllCoursesScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-ALL-025 | AllCoursesScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-ALL-027 | AllCoursesScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-ALL-030 | AllCoursesScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### CDT — CourseDetailScreen (13 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-CDT-079 | CourseDetailScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-CDT-080 | CourseDetailScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-CDT-085 | CourseDetailScreen: xử lý 401 | GET /api/courses/:id; GET /api/wishlist/ids; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-CDT-086 | CourseDetailScreen: xử lý 403 | GET /api/courses/:id; GET /api/wishlist/ids; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-CDT-088 | CourseDetailScreen: xử lý 409 | GET /api/courses/:id; GET /api/wishlist/ids; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-CDT-095 | CourseDetailScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-CDT-096 | CourseDetailScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-CDT-097 | CourseDetailScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-CDT-099 | CourseDetailScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-CDT-102 | CourseDetailScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |
| [ ] | T6-CDT-020 | Chi tiết và đăng ký cuộc thi: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-CDT-022 | Chi tiết và đăng ký cuộc thi: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-CDT-025 | Chi tiết và đăng ký cuộc thi: đồng bộ web ↔ mobile | QA; cùng user A; phiên web và mobile; thao tác tạo/sửa/xoá/bình chọn/đăng ký/nộp tương ứng | Hai phía hiển thị cùng dữ liệu và quyền; không mất hoặc lặp giao dịch |

### ENR — Đăng ký miễn phí (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-ENR-007 | Đăng ký miễn phí: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-ENR-008 | Đăng ký miễn phí: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-ENR-013 | Đăng ký miễn phí: xử lý 401 | POST /api/courses/:id/enroll; GET /api/enrollments/:id; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-ENR-014 | Đăng ký miễn phí: xử lý 403 | POST /api/courses/:id/enroll; GET /api/enrollments/:id; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-ENR-016 | Đăng ký miễn phí: xử lý 409 | POST /api/courses/:id/enroll; GET /api/enrollments/:id; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-ENR-023 | Đăng ký miễn phí: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-ENR-024 | Đăng ký miễn phí: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-ENR-025 | Đăng ký miễn phí: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-ENR-027 | Đăng ký miễn phí: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-ENR-030 | Đăng ký miễn phí: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### REV — CourseReviewsTab (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-REV-047 | CourseReviewsTab: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-REV-048 | CourseReviewsTab: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-REV-053 | CourseReviewsTab: xử lý 401 | GET /api/courses/:id/reviews?page=1&page_size=10; POST /api/courses/:id/reviews; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-REV-054 | CourseReviewsTab: xử lý 403 | GET /api/courses/:id/reviews?page=1&page_size=10; POST /api/courses/:id/reviews; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-REV-056 | CourseReviewsTab: xử lý 409 | GET /api/courses/:id/reviews?page=1&page_size=10; POST /api/courses/:id/reviews; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-REV-063 | CourseReviewsTab: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-REV-064 | CourseReviewsTab: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-REV-065 | CourseReviewsTab: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-REV-067 | CourseReviewsTab: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-REV-070 | CourseReviewsTab: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### INS — InstructorDetailScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-INS-049 | InstructorDetailScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-INS-050 | InstructorDetailScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-INS-055 | InstructorDetailScreen: xử lý 401 | GET /api/teachers/:id/public-profile; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-INS-056 | InstructorDetailScreen: xử lý 403 | GET /api/teachers/:id/public-profile; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-INS-058 | InstructorDetailScreen: xử lý 409 | GET /api/teachers/:id/public-profile; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-INS-065 | InstructorDetailScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-INS-066 | InstructorDetailScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-INS-067 | InstructorDetailScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-INS-069 | InstructorDetailScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-INS-072 | InstructorDetailScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### INC — InstructorCoursesScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-INC-007 | InstructorCoursesScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-INC-008 | InstructorCoursesScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-INC-013 | InstructorCoursesScreen: xử lý 401 | GET /api/teachers/:id/public-profile; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-INC-014 | InstructorCoursesScreen: xử lý 403 | GET /api/teachers/:id/public-profile; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-INC-016 | InstructorCoursesScreen: xử lý 409 | GET /api/teachers/:id/public-profile; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-INC-023 | InstructorCoursesScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-INC-024 | InstructorCoursesScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-INC-025 | InstructorCoursesScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-INC-027 | InstructorCoursesScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-INC-030 | InstructorCoursesScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### BKM — BookmarkScreen (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-BKM-050 | BookmarkScreen: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-BKM-051 | BookmarkScreen: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-BKM-056 | BookmarkScreen: xử lý 401 | GET /api/wishlist; DELETE /api/wishlist/:courseId; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-BKM-057 | BookmarkScreen: xử lý 403 | GET /api/wishlist; DELETE /api/wishlist/:courseId; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-BKM-059 | BookmarkScreen: xử lý 409 | GET /api/wishlist; DELETE /api/wishlist/:courseId; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-BKM-066 | BookmarkScreen: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-BKM-067 | BookmarkScreen: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-BKM-068 | BookmarkScreen: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-BKM-070 | BookmarkScreen: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-BKM-073 | BookmarkScreen: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### WIS — CourseWishlistCubit (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-WIS-007 | CourseWishlistCubit: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-WIS-008 | CourseWishlistCubit: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-WIS-013 | CourseWishlistCubit: xử lý 401 | GET /api/wishlist/ids; POST /api/wishlist {course_id}; DELETE /api/wishlist/:courseId; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-WIS-014 | CourseWishlistCubit: xử lý 403 | GET /api/wishlist/ids; POST /api/wishlist {course_id}; DELETE /api/wishlist/:courseId; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-WIS-016 | CourseWishlistCubit: xử lý 409 | GET /api/wishlist/ids; POST /api/wishlist {course_id}; DELETE /api/wishlist/:courseId; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-WIS-023 | CourseWishlistCubit: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-WIS-024 | CourseWishlistCubit: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-WIS-025 | CourseWishlistCubit: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-WIS-027 | CourseWishlistCubit: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-WIS-030 | CourseWishlistCubit: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### LES — LessonDetail/article (2 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-LES-070 | LessonDetail/article: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-LES-083 | LessonDetail/article: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |

### VID — LessonVideoPlayer (7 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-VID-014 | LessonVideoPlayer: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-VID-027 | LessonVideoPlayer: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-VID-028 | Preview/prod: URL thiếu hoặc lỗi; allowSampleVideo=false | URL thiếu hoặc lỗi; allowSampleVideo=false | Null không render video; lỗi có retry; không phát sample, không cập nhật tiến độ giả. |
| [ ] | T4-VID-029 | Preview/prod: URL lỗi; allowSampleVideo=true | URL lỗi; allowSampleVideo=true | Fallback có badge DEMO; không gửi progressThreshold hoặc timestamp ghi chú từ sample. |
| [ ] | T4-VID-030 | Mốc ghi chú: Video thật; vị trí 0,1,1,42 giây | Video thật; vị trí 0,1,1,42 giây | onPositionChanged chỉ gọi khi giây thay đổi; note gửi timestampSeconds=42. |
| [ ] | T4-VID-031 | Cổng video: duration=100s; vị trí 89s,90s,100s | duration=100s; vị trí 89s,90s,100s | Threshold 0.9 báo tại 90s; cuối video báo mốc cuối; không tự coi seek là thời lượng đã xem. |
| [ ] | T4-VID-032 | Quyền token: URL API cùng origin / CDN khác origin | URL API cùng origin / CDN khác origin | Authorization chỉ tới API cùng origin; không lộ token sang CDN khác origin. |

### DOC — Tài liệu đính kèm (2 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-DOC-033 | Tài liệu đính kèm: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-DOC-046 | Tài liệu đính kèm: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |

### NOT — Ghi chú bài học (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-NOT-040 | Ghi chú bài học: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-NOT-053 | Ghi chú bài học: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-NOT-054 | Giới hạn rune: 1999/2000/2001 emoji; whitespace-only; timestampSeconds=0 | 1999/2000/2001 emoji; whitespace-only; timestampSeconds=0 | 1999/2000 rune được chấp nhận; 2001 và rỗng sau trim không gọi repository; timestamp mặc định 0. |

### GAT — Hoàn thành/Bài tiếp theo (9 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-GAT-001 | Hoàn thành/Bài tiếp theo: dữ liệu 0 item / null / thiếu field | 0 item / null / thiếu field | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-002 | Hoàn thành/Bài tiếp theo: dữ liệu 1 item hợp lệ | 1 item hợp lệ | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-003 | Hoàn thành/Bài tiếp theo: dữ liệu 30 item / trang đầy | 30 item / trang đầy | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-004 | Hoàn thành/Bài tiếp theo: dữ liệu 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-005 | Hoàn thành/Bài tiếp theo: dữ liệu Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-006 | Hoàn thành/Bài tiếp theo: dữ liệu Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Chỉ chuyển khi server xác nhận hoàn thành; cache chưa xác minh và lượt luyện tập không được tính đỗ chính thức; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-GAT-014 | Hoàn thành/Bài tiếp theo: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-GAT-027 | Hoàn thành/Bài tiếp theo: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-GAT-028 | Cổng official/practice: 1 official pass verified / practice pass / cached unverified / quiz list lỗi | 1 official pass verified / practice pass / cached unverified / quiz list lỗi | Chỉ verified official pass được đếm; danh sách quiz lỗi chặn hoàn thành; chờ server trước điều hướng. |

### QUI — QuizScreen/QuizView (9 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-QUI-050 | QuizScreen/QuizView: dữ liệu 0 item / null / thiếu field | 0 item / null / thiếu field | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-051 | QuizScreen/QuizView: dữ liệu 1 item hợp lệ | 1 item hợp lệ | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-052 | QuizScreen/QuizView: dữ liệu 30 item / trang đầy | 30 item / trang đầy | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-053 | QuizScreen/QuizView: dữ liệu 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-054 | QuizScreen/QuizView: dữ liệu Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-055 | QuizScreen/QuizView: dữ liệu Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Câu hỏi và lựa chọn đúng response; single thay thế và multi toggle; kết quả lấy điểm server; lỗi không báo thành công; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QUI-063 | QuizScreen/QuizView: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-QUI-076 | QuizScreen/QuizView: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-QUI-077 | Token hết hạn khi nộp: Đã chọn đáp án; submit trả UnauthorizedFailure (401) | Đã chọn đáp án; submit trả UnauthorizedFailure (401) | Không tạo điểm/đỗ/chứng chỉ giả; UI báo hết phiên; không lộ token trong thông báo/log. |

### RES — QuizResultScreen/lịch sử lượt (11 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-RES-001 | QuizResultScreen/lịch sử lượt: dữ liệu 0 item / null / thiếu field | 0 item / null / thiếu field | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-002 | QuizResultScreen/lịch sử lượt: dữ liệu 1 item hợp lệ | 1 item hợp lệ | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-003 | QuizResultScreen/lịch sử lượt: dữ liệu 30 item / trang đầy | 30 item / trang đầy | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-004 | QuizResultScreen/lịch sử lượt: dữ liệu 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-005 | QuizResultScreen/lịch sử lượt: dữ liệu Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-006 | QuizResultScreen/lịch sử lượt: dữ liệu Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Điểm và review đúng attemptId; phân biệt official/practice; chỉ submitted official passed được tính hoàn thành; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-RES-014 | QuizResultScreen/lịch sử lượt: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-RES-027 | QuizResultScreen/lịch sử lượt: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-RES-028 | Chọn lịch sử lượt: attempt old-official / latest-practice / unsubmitted | attempt old-official / latest-practice / unsubmitted | Review lấy đúng ID đã chọn; unsubmitted không được tính đỗ; latest practice không thay kết quả official. |
| [ ] | T6-RES-020 | Kết quả cuộc thi: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-RES-022 | Kết quả cuộc thi: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### CER — Chúc mừng/chứng chỉ (5 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-CER-014 | Chúc mừng/chứng chỉ: phản hồi 401 | response=401; request tải/ghi tương ứng; 409 chỉ ở mutation có xung đột | loading hiện chờ; success đúng dữ liệu; lỗi hiện thông báo đúng loại; 401 không báo hoàn thành/đỗ; lỗi không thay dữ liệu thật bằng demo. |
| [ ] | T4-CER-027 | Chúc mừng/chứng chỉ: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-CER-028 | Luồng cuối khóa: lessonCompleted=true; courseCompleted=true; certificate pending/ready | lessonCompleted=true; courseCompleted=true; certificate pending/ready | Mở đúng course/enrollment; pending có thông báo; ready mở chứng chỉ server. |
| [ ] | T6-CER-020 | Chứng nhận: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-CER-022 | Chứng nhận: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### CRT — Chứng chỉ (10 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-CRT-007 | Chứng chỉ: dữ liệu sai kiểu | data="oops"; rating="năm"; price={}; sections=42 | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-CRT-008 | Chứng chỉ: dữ liệu JSON lỗi | HTTP 200; body={invalid-json | Không có uncaught exception; hiện lỗi/fallback; không thực hiện mutation |
| [ ] | T3-CRT-013 | Chứng chỉ: xử lý 401 | POST /api/certificates {course_id,enrollment_id}; GET /api/certificates/:id; response=401 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; 401 hết phiên không hiển thị dữ liệu riêng tư của phiên khác |
| [ ] | T3-CRT-014 | Chứng chỉ: xử lý 403 | POST /api/certificates {course_id,enrollment_id}; GET /api/certificates/:id; response=403 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-CRT-016 | Chứng chỉ: xử lý 409 | POST /api/certificates {course_id,enrollment_id}; GET /api/certificates/:id; response=409 | Không crash; state lỗi có thể phục hồi; không báo thành công giả; retry sau khi phục hồi trả đúng dữ liệu |
| [ ] | T3-CRT-023 | Chứng chỉ: bấm lặp khi pending | 2 thao tác giống nhau trong 10ms; response chậm 500ms | Tối đa 1 mutation cùng ID; pending được mở khóa sau kết thúc |
| [ ] | T3-CRT-024 | Chứng chỉ: response cũ về muộn | Request A chậm 800ms; B nhanh 50ms; ID/route đổi A sang B | State cuối thuộc B; response A không ghi đè B |
| [ ] | T3-CRT-025 | Chứng chỉ: rời màn trong request | Request chậm 500ms; pop route sau 50ms | Không emit sau close/setState after dispose; không điều hướng hoặc snackbar trên màn khác |
| [ ] | T3-CRT-027 | Chứng chỉ: đổi tài khoản khi còn request | User A c1; logout; user B c2; response A về muộn | Không còn c1 hoặc quyền của A trong state/UI của B |
| [ ] | T3-CRT-030 | Chứng chỉ: request/log không lộ token | Token giả T3_FAKE_TOKEN; text <script>; URL http://invalid.test; https://cdn.test | Không ghi token vào log/UI; không thực thi script; link bên ngoài chỉ HTTPS theo yêu cầu an toàn |

### CRL — AllCertificatesScreen (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-CRL-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | danh sách và bộ lọc đúng chứng chỉ thật; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-CRL-011 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-CRL-013 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### CRD — CertificateDetailScreen (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-CRD-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | ẩn field thiếu; is_valid=false hiện hết hiệu lực; copy certificate_url thật; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-CRD-011 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-CRD-013 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### SCH — Lịch học (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-SCH-005 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-SCH-012 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-SCH-016 | Trạng thái mạng 401 | /api/me/timetable; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-SCH-024 | Phân quyền và bảo mật dữ liệu | /api/me/timetable; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### GOL — Mục tiêu ngày trong lịch (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-GOL-006 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-GOL-013 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-GOL-015 | Phân quyền và bảo mật dữ liệu | local DailyGoalsStorage; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### GDS — Màn mục tiêu ngày (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-GDS-006 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-GDS-013 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-GDS-015 | Phân quyền và bảo mật dữ liệu | local state _goals; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### ASN — Danh sách bài tập lớp (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-ASN-004 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-ASN-011 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-ASN-015 | Trạng thái mạng 401 | /api/me/assignments?page=1&page_size=100; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-ASN-023 | Phân quyền và bảo mật dữ liệu | /api/me/assignments?page=1&page_size=100; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### ADT — Chi tiết bài tập lớp (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-ADT-006 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-ADT-013 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-ADT-015 | Phân quyền và bảo mật dữ liệu | StudentAssignment nhận qua route; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### GRD — Điểm số và điểm theo lớp (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-GRD-004 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-GRD-011 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-GRD-015 | Trạng thái mạng 401 | /api/me/grades; /api/me/grades/class/:classId; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-GRD-023 | Phân quyền và bảo mật dữ liệu | /api/me/grades; /api/me/grades/class/:classId; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### ATT — Chuyên cần (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-ATT-004 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-ATT-011 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-ATT-015 | Trạng thái mạng 401 | /api/me/attendances?page=1&page_size=20; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-ATT-023 | Phân quyền và bảo mật dữ liệu | /api/me/attendances?page=1&page_size=20; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### LIV — Danh sách livestream trong lịch (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-LIV-004 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-LIV-011 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-LIV-015 | Trạng thái mạng 401 | /api/livestream?status=live&page=1&page_size=20; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-LIV-023 | Phân quyền và bảo mật dữ liệu | /api/livestream?status=live&page=1&page_size=20; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### LRM — Phòng livestream (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T2-LRM-006 | Dữ liệu hỏng | JSON không hợp lệ; [] thay map; id thiếu; score="invalid"; optional field sai kiểu | Bỏ mục hỏng hoặc trả typed failure; widget hiện lỗi có kiểm soát; không exception không bắt. |
| [ ] | T2-LRM-013 | Đổi tài khoản | User A có item A; logout; User B có item B | Không hiện mục, điểm, chuyên cần, mục tiêu hoặc token của A trong phiên B. |
| [ ] | T2-LRM-017 | Trạng thái mạng 401 | /api/livestream/:id; /api/auth/me; POST /api/livestream/:id/join; POST /leave; 401; riêng từng endpoint nếu có nhiều | Hiện lỗi l10n có kiểm soát hoặc fallback theo HomeBloc; không lộ server detail/token; retry thành công sau khi backend trả 200. |
| [ ] | T2-LRM-025 | Phân quyền và bảo mật dữ liệu | /api/livestream/:id; /api/auth/me; POST /api/livestream/:id/join; POST /leave; User A/B; HTTPS cho HTTP, WSS cho LiveKit | Backend từ chối dữ liệu ngoài quyền; không lộ token trong UI/state/log; kết nối dùng giao thức bảo mật. |

### NTF — Danh sách thông báo (6 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-NTF-075 | Danh sách thông báo — lỗi 401 | response=401; message có/không có; notifications; unread_count; page; hasMore | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-NTF-083 | Danh sách thông báo — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-NTF-085 | Danh sách thông báo — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |
| [ ] | T1-NTF-099 | Badge thông báo — lỗi 401 | response=401; message có/không có; unread_count=0/1/99/100/2147483647 | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-NTF-107 | Badge thông báo — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-NTF-109 | Badge thông báo — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### DST — Đích thông báo (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-DST-008 | Đích thông báo — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### FAM — Liên kết phụ huynh (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-FAM-035 | Liên kết phụ huynh — lỗi 401 | response=401; message có/không có; incoming requests/linked parents; accept/reject/unlink | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-FAM-043 | Liên kết phụ huynh — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-FAM-045 | Liên kết phụ huynh — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### SRC — Tìm kiếm (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-SRC-039 | Tìm kiếm — lỗi 401 | response=401; message có/không có; query/filter/results/recommendations/recent history | Không crash/hang; lỗi được map; không báo thành công; retry phục hồi. 401 protected xử lý phiên; 409 giữ dữ liệu khi xung đột |
| [ ] | T1-SRC-047 | Tìm kiếm — bấm lặp và response cũ | tap 2 lần trong 50ms; response A=2s/B=100ms | Không tạo mutation trùng; kết quả cũ không ghi đè phiên/query mới |
| [ ] | T1-SRC-049 | Tìm kiếm — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### HIS — Lịch sử tìm kiếm (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-HIS-008 | Lịch sử tìm kiếm — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### ACH — AchievementScreen (7 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-ACH-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | AchievementSuccess; XP lấy total_points; không bịa số liệu; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-ACH-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-ACH-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-ACH-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-ACH-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-ACH-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-ACH-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### BAD — AllAchievementsScreen + BadgeDetailSheet (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-BAD-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | lọc đúng huy hiệu; chi tiết đúng tên và trạng thái unlocked; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-BAD-011 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-BAD-013 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### PRF — ProfileScreen + SharedAccountContent (7 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-PRF-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | hiện đúng user đang đăng nhập; menu và vai trò đúng tài khoản; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-PRF-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PRF-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PRF-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-PRF-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-PRF-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-PRF-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### EDT — EditProfileScreen + AccountCubit (8 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-EDT-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | trim tên; số 0901234567 gửi +84901234567; 29/02/2008 gửi 2008-02-29; chỉ lưu user khi thành công; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-EDT-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-EDT-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-EDT-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-EDT-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-EDT-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-EDT-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T5-EDT-029 | Đồng bộ web ↔ mobile hai chiều | QA cùng user; đổi tên/phone/avatar; revoke session; đổi xu/voucher | Hai phía khớp dữ liệu server; session bị revoke hết quyền; số dư/voucher không bị trừ/cấp lặp |

### SEC — SecurityScreen + DevicesList (8 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-SEC-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | deviceName thiếu dùng unknownDevice; không tự đặt tên; tải lại gọi repository đúng một lần; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-SEC-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-SEC-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-SEC-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-SEC-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-SEC-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-SEC-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T5-SEC-029 | Đồng bộ web ↔ mobile hai chiều | QA cùng user; đổi tên/phone/avatar; revoke session; đổi xu/voucher | Hai phía khớp dữ liệu server; session bị revoke hết quyền; số dư/voucher không bị trừ/cấp lặp |

### PTF — PortfolioScreen preview gate (3 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-PTF-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | flag=false ẩn entry và DEMO; direct route hiện studentPortfolioUnavailable; flag=true hiện studentPortfolioDemo; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash; flag=false không khởi tạo nội dung DEMO hay gửi request cho dữ liệu portfolio |
| [ ] | T5-PTF-011 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-PTF-013 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### PUB — PublicProfileScreen (12 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-PUB-001 | Rỗng / null / thiếu field | 0 item; optional=null; bỏ optional field | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu |
| [ ] | T5-PUB-002 | Một bản ghi | 1 item; user=student-A | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu |
| [ ] | T5-PUB-003 | Trang đầy | 20 item; leaderboard=100 item | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu |
| [ ] | T5-PUB-004 | Nhiều trang / total lớn | total=10001; page=1→2; size=20; offset=0→20 | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu |
| [ ] | T5-PUB-005 | Dữ liệu cực đại | 1001 item; tên 4096 ký tự; số=1000000001; Tiếng Việt 🏆; <script>alert(1)</script> | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu |
| [ ] | T5-PUB-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | hồ sơ private không lộ stats/achievement/course/activity; field thiếu không bịa dữ liệu; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-PUB-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PUB-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-PUB-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-PUB-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-PUB-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-PUB-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### VER — CertificateVerifyScreen (12 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-VER-001 | Rỗng / null / thiếu field | 0 item; optional=null; bỏ optional field | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính |
| [ ] | T5-VER-002 | Một bản ghi | 1 item; user=student-A | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính |
| [ ] | T5-VER-003 | Trang đầy | 20 item; leaderboard=100 item | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính |
| [ ] | T5-VER-004 | Nhiều trang / total lớn | total=10001; page=1→2; size=20; offset=0→20 | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính |
| [ ] | T5-VER-005 | Dữ liệu cực đại | 1001 item; tên 4096 ký tự; số=1000000001; Tiếng Việt 🏆; <script>alert(1)</script> | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính |
| [ ] | T5-VER-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | trim ký tự vô hình; rỗng không gọi HTTP; chứng chỉ invalid/revoked không lộ danh tính; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-VER-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-VER-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-VER-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-VER-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-VER-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-VER-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |

### LDB — LeaderboardScreen (9 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-LDB-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | đúng period/class_id; class board không gọi global rank; anonymous không lộ danh tính; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-LDB-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-LDB-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-LDB-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-LDB-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-LDB-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-LDB-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T6-LDB-020 | BXH cuộc thi: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-LDB-022 | BXH cuộc thi: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### COI — CoinsScreen (22 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-COI-001 | Rỗng / null / thiếu field | 0 item; optional=null; bỏ optional field | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-002 | Một bản ghi | 1 item; user=student-A | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-003 | Trang đầy | 20 item; leaderboard=100 item | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-004 | Nhiều trang / total lớn | total=10001; page=1→2; size=20; offset=0→20 | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-005 | Dữ liệu cực đại | 1001 item; tên 4096 ký tự; số=1000000001; Tiếng Việt 🏆; <script>alert(1)</script> | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-COI-008 | Loading | request pending 2 giây | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-009 | Thành công | HTTP 200; dữ liệu 1 item | số dư từ server; xác nhận đổi trước POST; một thao tác một lần trừ xu; retry mạng giữ key |
| [ ] | T5-COI-010 | Mất mạng | Dio connectionError; không có response | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-011 | Timeout | Dio receiveTimeout / connectionTimeout | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-012 | HTTP 400 | HTTP 400; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-015 | HTTP 404 | HTTP 404; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-016 | HTTP 409 | HTTP 409; error body chứa QA_PRIVATE | Map INSUFFICIENT_COINS / OUT_OF_STOCK / IDEMPOTENCY_IN_PROGRESS; refresh số dư/tồn kho; không trừ xu lặp |
| [ ] | T5-COI-017 | HTTP 422 | HTTP 422; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-018 | HTTP 500 | HTTP 500; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-COI-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-COI-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-COI-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-COI-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T5-COI-029 | Đồng bộ web ↔ mobile hai chiều | QA cùng user; đổi tên/phone/avatar; revoke session; đổi xu/voucher | Hai phía khớp dữ liệu server; session bị revoke hết quyền; số dư/voucher không bị trừ/cấp lặp |

### VCH — MyVouchersScreen (8 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T5-VCH-006 | Payload hỏng | data=null; list="bad"; counter="NaN"; JSON="{"; date="invalid" | phân trang bằng offset server; deduplicate id; voucher hết hạn/bị xóa không được dùng; copy có phản hồi; dữ liệu hỏng được chặn ở boundary hoặc báo lỗi có kiểm soát; không crash |
| [ ] | T5-VCH-013 | HTTP 401 | HTTP 401; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-VCH-014 | HTTP 403 | HTTP 403; error body chứa QA_PRIVATE | Hiện loading hoặc lỗi phù hợp; không bịa dữ liệu thành công; không hiển thị QA_PRIVATE; mutation thất bại không lưu/trừ xu |
| [ ] | T5-VCH-021 | Bấm lặp | student-A→student-B; pending=Completer; response A trễ 2 giây | Không mutation trùng; không nhân bản item; không crash |
| [ ] | T5-VCH-022 | Response cũ về muộn | student-A→student-B; pending=Completer; response A trễ 2 giây | UI cuối cùng thuộc B; A không ghi đè dữ liệu mới |
| [ ] | T5-VCH-025 | Đổi tài khoản | student-A→logout→student-B | Không có tên/số dư/chứng chỉ/device của A trong phiên B |
| [ ] | T5-VCH-027 | Quyền riêng tư và URL | QA token; avatar/certificate URL http:,https:,javascript:,data: | Token/mật khẩu không hiện trong UI/log/clipboard; link ngoài chỉ https; private không lộ identity |
| [ ] | T5-VCH-029 | Đồng bộ web ↔ mobile hai chiều | QA cùng user; đổi tên/phone/avatar; revoke session; đổi xu/voucher | Hai phía khớp dữ liệu server; session bị revoke hết quyền; số dư/voucher không bị trừ/cấp lặp |

### DIS — Diễn đàn (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-DIS-077 | Diễn đàn: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-DIS-079 | Diễn đàn: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-DIS-101 | Chi tiết bài và bình luận: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-DIS-103 | Chi tiết bài và bình luận: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### QNA — Hỏi đáp theo bài học (2 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-QNA-021 | Hỏi đáp theo bài học: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-QNA-023 | Hỏi đáp theo bài học: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### CMP — Soạn bài và câu hỏi (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-CMP-012 | Soạn bài và câu hỏi: 401 | POST /api/discussions; response=401 | 401→UnauthorizedFailure; offline/timeout→NetworkFailure; JSON hỏng→UnknownFailure; HTTP còn lại→ServerFailure; UI hiện thông báo lỗi theo locale; retry gọi lại đúng route nếu lỗi không terminal |
| [ ] | T6-CMP-020 | Soạn bài và câu hỏi: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-CMP-022 | Soạn bài và câu hỏi: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-CMP-025 | Soạn bài và câu hỏi: đồng bộ web ↔ mobile | QA; cùng user A; phiên web và mobile; thao tác tạo/sửa/xoá/bình chọn/đăng ký/nộp tương ứng | Hai phía hiển thị cùng dữ liệu và quyền; không mất hoặc lặp giao dịch |

### CMT — Gửi bình luận (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-CMT-012 | Gửi bình luận: 401 | POST /api/discussions/{slug}/comments; response=401 | 401→UnauthorizedFailure; offline/timeout→NetworkFailure; JSON hỏng→UnknownFailure; HTTP còn lại→ServerFailure; UI hiện thông báo lỗi theo locale; retry gọi lại đúng route nếu lỗi không terminal |
| [ ] | T6-CMT-020 | Gửi bình luận: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-CMT-022 | Gửi bình luận: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-CMT-025 | Gửi bình luận: đồng bộ web ↔ mobile | QA; cùng user A; phiên web và mobile; thao tác tạo/sửa/xoá/bình chọn/đăng ký/nộp tương ứng | Hai phía hiển thị cùng dữ liệu và quyền; không mất hoặc lặp giao dịch |

### VOT — Bình chọn và xoá bài (4 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-VOT-012 | Bình chọn và xoá bài: 401 | POST hoặc DELETE /api/discussions/{id}/vote; DELETE /api/discussions/{id}; response=401 | 401→UnauthorizedFailure; offline/timeout→NetworkFailure; JSON hỏng→UnknownFailure; HTTP còn lại→ServerFailure; UI hiện thông báo lỗi theo locale; retry gọi lại đúng route nếu lỗi không terminal |
| [ ] | T6-VOT-020 | Bình chọn và xoá bài: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-VOT-022 | Bình chọn và xoá bài: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-VOT-025 | Bình chọn và xoá bài: đồng bộ web ↔ mobile | QA; cùng user A; phiên web và mobile; thao tác tạo/sửa/xoá/bình chọn/đăng ký/nộp tương ứng | Hai phía hiển thị cùng dữ liệu và quyền; không mất hoặc lặp giao dịch |

### CNT — Danh sách cuộc thi (2 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-CNT-090 | Danh sách cuộc thi: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-CNT-092 | Danh sách cuộc thi: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### PLY — Làm bài quiz và nháp (11 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-PLY-001 | Làm bài quiz và nháp: dữ liệu rỗng | 0 item; field null; thiếu field; không có participation | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-002 | Làm bài quiz và nháp: dữ liệu một | 1 bài/cuộc thi/câu hỏi/comment/entry hoặc chứng nhận hợp lệ | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-003 | Làm bài quiz và nháp: dữ liệu trang đầy | 20 item; danh sách cuộc thi limit=12; leaderboard limit=50 | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-004 | Làm bài quiz và nháp: dữ liệu nhiều trang | page=1 → 2; total=1000000; có id trùng; trang cuối rỗng | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-005 | Làm bài quiz và nháp: dữ liệu cực đại | 1001 item; title/content 10000 ký tự; số 2147483647; tiếng Việt 😀 <script>alert(1)</script> | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-006 | Làm bài quiz và nháp: dữ liệu hỏng | JSON không hợp lệ; data sai kiểu; id thiếu; item null | Không crash; chỉ hiển thị item hợp lệ; trạng thái rỗng hoặc lỗi rõ ràng; không lặp id; không hiển thị script như mã thực thi |
| [ ] | T6-PLY-008 | Làm bài quiz và nháp: loading | POST /api/contests/{id}/start; POST /api/contests/{id}/submit; response=loading | Loading hiển thị spinner; success hiển thị dữ liệu fixture |
| [ ] | T6-PLY-009 | Làm bài quiz và nháp: success | POST /api/contests/{id}/start; POST /api/contests/{id}/submit; response=success | Loading hiển thị spinner; success hiển thị dữ liệu fixture |
| [ ] | T6-PLY-020 | Làm bài quiz và nháp: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-PLY-022 | Làm bài quiz và nháp: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |
| [ ] | T6-PLY-025 | Làm bài quiz và nháp: đồng bộ web ↔ mobile | QA; cùng user A; phiên web và mobile; thao tác tạo/sửa/xoá/bình chọn/đăng ký/nộp tương ứng | Hai phía hiển thị cùng dữ liệu và quyền; không mất hoặc lặp giao dịch |

### COD — Cuộc thi CODING (2 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T6-COD-020 | Cuộc thi CODING: Bấm lặp và response cũ | Bấm 3 lần khi request A đang chờ; request B hoàn tất trước A | Mutation không gửi trùng khi pending; response A không ghi đè B |
| [ ] | T6-COD-022 | Cuộc thi CODING: Đổi tài khoản và token | A tải dữ liệu; logout; đăng nhập B; endpoint HTTPS; input <script> | Không lẫn nháp hoặc dữ liệu riêng; token không xuất hiện trong UI/log; không thực thi script; MASVS-STORAGE/AUTH/NETWORK |

### SET — Cài đặt (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-SET-010 | Cài đặt — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### LOC — Đổi ngôn ngữ (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-LOC-015 | Đổi ngôn ngữ — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### THM — Đổi theme (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-THM-015 | Đổi theme — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### HLP — Trợ giúp (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-HLP-012 | Trợ giúp — đổi tài khoản | user A và B; A có quiz/search/contest drafts; B chưa có | B không thấy dữ liệu riêng A; token không hiện trong UI/log/state; quyền STUDENT được kiểm tra |

### SYN — Wishlist (16 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-SYN-001 | Wishlist: web → mobile | web → mobile; thêm/bỏ lưu c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-002 | Wishlist: mobile → web | mobile → web; thêm/bỏ lưu c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-003 | Đăng ký: web → mobile | web → mobile; đăng ký khóa free c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-004 | Đăng ký: mobile → web | mobile → web; đăng ký khóa free c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-005 | Review: web → mobile | web → mobile; thêm/sửa/xóa review của mình và helpful | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-006 | Review: mobile → web | mobile → web; thêm/sửa/xóa review của mình và helpful | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-007 | Chứng chỉ: web → mobile | web → mobile; cấp chứng chỉ hoàn tất c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T3-SYN-008 | Chứng chỉ: mobile → web | mobile → web; cấp chứng chỉ hoàn tất c1 | Dữ liệu/ID/count đúng giữa hai client; không nhân đôi bản ghi; tài khoản khác không nhận dữ liệu riêng tư |
| [ ] | T4-SYN-001 | Ghi chú: đồng bộ web → mobile | QA cùng user; web → mobile; tạo/sửa/xóa note | content và timestamp đúng; note bị xóa không xuất hiện lại |
| [ ] | T4-SYN-002 | Ghi chú: đồng bộ mobile → web | QA cùng user; mobile → web; tạo/sửa/xóa note | content và timestamp đúng; note bị xóa không xuất hiện lại |
| [ ] | T4-SYN-003 | Tiến độ bài học: đồng bộ web → mobile | QA cùng user; web → mobile; hoàn thành bài bằng video + official quiz | progress và trạng thái completed thống nhất |
| [ ] | T4-SYN-004 | Tiến độ bài học: đồng bộ mobile → web | QA cùng user; mobile → web; hoàn thành bài bằng video + official quiz | progress và trạng thái completed thống nhất |
| [ ] | T4-SYN-005 | Quiz/lịch sử lượt: đồng bộ web → mobile | QA cùng user; web → mobile; nộp official rồi practice | điểm/attemptId/mode thống nhất; practice không mở cổng official |
| [ ] | T4-SYN-006 | Quiz/lịch sử lượt: đồng bộ mobile → web | QA cùng user; mobile → web; nộp official rồi practice | điểm/attemptId/mode thống nhất; practice không mở cổng official |
| [ ] | T4-SYN-007 | Chứng chỉ: đồng bộ web → mobile | QA cùng user; web → mobile; hoàn thành khóa và yêu cầu chứng chỉ | cùng chứng chỉ/quyền truy cập; chưa đủ điều kiện không được cấp |
| [ ] | T4-SYN-008 | Chứng chỉ: đồng bộ mobile → web | QA cùng user; mobile → web; hoàn thành khóa và yêu cầu chứng chỉ | cùng chứng chỉ/quyền truy cập; chưa đủ điều kiện không được cấp |

### E2E — Smoke học sinh (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T1-E2E-001 | App thật: học tập → cộng đồng → English → logout | student1@demo.com; mật khẩu từ --dart-define=QA_STUDENT_PASSWORD; ENV=qa; thiếu QA_STUDENT_PASSWORD thì test skip; timeout 60s | Mở đúng màn; nội dung lesson thật; ngôn ngữ English; trở lại Login; phiên bị xoá |

### BUS — Nghiệp vụ khóa học (1 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T3-BUS-005 | Phụ huynh không đăng ký học sinh | role=PARENT; free course | Ẩn CTA; không gửi POST enroll |

### QST — QuizResultStorage theo user (8 ca)

| Đạt | ID | Ca | Dữ liệu | Kết quả mong đợi |
|---|---|---|---|---|
| [ ] | T4-QST-005 | QuizResultStorage theo user: dữ liệu 0 item / null / thiếu field | 0 item / null / thiếu field | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-006 | QuizResultStorage theo user: dữ liệu 1 item hợp lệ | 1 item hợp lệ | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-007 | QuizResultStorage theo user: dữ liệu 30 item / trang đầy | 30 item / trang đầy | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-008 | QuizResultStorage theo user: dữ liệu 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | 1000 item; total=100000; nhiều trang nếu API hỗ trợ (list không phân trang: kiểm đủ 1000 item) | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-009 | QuizResultStorage theo user: dữ liệu Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Chuỗi 20000 ký tự; tiếng Việt có dấu; emoji 🧮; <script>alert(1)</script>; số 2147483647 | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-010 | QuizResultStorage theo user: dữ liệu Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Sai kiểu: items="bad"; percentage=true; JSON không hợp lệ {bad | Secure storage đúng user; dữ liệu hỏng trả null và xóa entry; cache luôn unverified; clear không bị write cũ ghi lại; dữ liệu hỏng phải thành lỗi có kiểm soát ở boundary, không crash UI. |
| [ ] | T4-QST-015 | QuizResultStorage theo user: Đổi user A sang B khi request A còn chạy | Đổi user A sang B khi request A còn chạy | Không emit/setState sau dispose; không áp response cũ vào context mới; không ghi/gửi trùng; dữ liệu user A không lộ cho B. |
| [ ] | T4-QST-016 | Owner payload: Key user B nhưng JSON user_id=A | Key user B nhưng JSON user_id=A | Trả null; xóa entry sai owner; không trả lịch sử A cho B. |

## 3. Mẫu báo lỗi

```
[Mobile] <tóm tắt>
ID testcase: <vd T3-CDT-012>
Nền tảng: iOS/Android — thiết bị, OS
Build: mobile <commit>, backend <commit>, ENV=qa
Tài khoản & vai trò: student1@demo.com — Học sinh
Các bước: 1) … 2) …
Kết quả mong đợi: …
Kết quả thực tế: …
Ảnh / video / log mạng (che token):
```
