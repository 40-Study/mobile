# Kiểm kê và kế hoạch dữ liệu kiểm thử Teacher Demo 1

Đối chiếu với [100 ca kiểm thử Teacher](TEACHER_MANUAL_TEST_GUIDE.md). Tài khoản đích đã chốt là **`teacher1@demo.com`**. API dev ở `localhost:5000` dùng PostgreSQL Windows qua `localhost:5432`, database `study_db`. Container `study_postgres` cũng có database cùng tên và là một môi trường khác.

## Dữ liệu đã nạp

Đã chạy migration, full seed và [seed bổ sung Teacher UI](../../../backend/scripts/seed_teacher_ui_demo.sql) trên PostgreSQL Windows. Đăng nhập qua API và chọn vai trò `TEACHER` thành công với mật khẩu demo đã chốt.

| Vào từ đâu | Dữ liệu để kiểm thử |
| --- | --- |
| **Lịch → Cá nhân** | Lớp **QA-TCH1 Cá nhân** có buổi điểm danh, buổi quá giờ chưa bắt đầu, buổi đã hủy và hai buổi hoàn tất tổng cộng 150 phút trong tháng đã seed. Buổi điểm danh có bốn trạng thái đã lưu và một học viên chưa đánh dấu. |
| **Lịch → Trung tâm Lập trình ABC** | Lớp **QA-TCH1 Trung tâm ABC** có buổi quá giờ chưa hoàn tất, buổi sắp tới, lịch định kỳ và một buổi hoàn tất tháng trước thời điểm seed. |
| **Lớp** | Hai lớp active thuộc hai phạm vi, một lớp trống và một lớp lưu trữ. Giáo viên 2 là trợ giảng ở lớp QA cá nhân. Dùng `qa-tch1-student@demo.com` cho ca thêm học viên ngoài lớp. |
| **Lớp → Bài tập / Bảng điểm** | Hai bài lập trình ở trạng thái nháp/công bố, hai testcase thường/ẩn, hai lần nộp có kết quả khác nhau, cột điểm, điểm 0, ô chưa chấm và tổng kết Đạt/Chưa đạt. |
| **Thông báo / Nhắc lịch** | 24 thông báo bổ sung để thử phân trang và trạng thái đọc, cùng các cấu hình nhắc lịch. |
| **Phiên trực tuyến của lớp** | Hai phòng chờ LiveKit để chạy ca bắt đầu và ca xóa. Cần thiết bị thứ hai để nghiệm thu media và phiên tham gia thật. |
| **Khóa học cá nhân** | Khóa đã xuất bản từ seed nền, nháp thiếu giáo trình, nháp có bài đọc, chờ duyệt, từ chối và lưu trữ. Các màn ở phần 9 checklist vẫn cần lối mở riêng từ build test. |
| **Hồ sơ → Đổi vai trò** | Demo 1 có thêm vai trò Học viên để test chuyển vai trò và quay lại Teacher. |

Để kiểm tra màn **Đăng ký giảng dạy**, dùng email `qa-tch1-apply-<trạng-thái>@demo.com` với cùng mật khẩu demo. Thay `<trạng-thái>` bằng `empty`, `pending`, `rejected`, `exhausted` hoặc `approved`. Các tài khoản này vào vai trò TeacherApplicant.

Chạy mobile với `TEACHER_UI_PREVIEW=false` để dùng dữ liệu DB và thử thao tác ghi. Buổi **QA-TCH1 Điểm danh đang dạy** dùng khung giờ lúc tạo. Nếu đã qua giờ, dùng **Chi tiết buổi dạy → Quản lý buổi học → Chỉnh sửa buổi học** để chọn ngày và khung giờ phù hợp cho lượt mới.

Để xem trạng thái còn thiếu API, chạy với `TEACHER_UI_PREVIEW=true`. Chọn **Trung tâm ABC · Mẫu** để xem các trạng thái xác nhận giờ dạy trên Báo cáo, chọn tháng chứa ngày hôm qua. Từ chuông bên **Cá nhân**, mở thông báo **Trung tâm yêu cầu bổ sung giờ dạy** để thử chuyển phạm vi và mở đúng buổi. Thông báo **Buổi mẫu đã bị xóa** dùng để thử đích đã mất. Màn Xin nghỉ mẫu có đủ bốn trạng thái. Bản dev gọi API thật vẫn dùng fallback trong phiên khi route xin nghỉ trả 404.

## 1. Kiểm kê ban đầu trước khi xác định DB của API

Lần kiểm kê trong container Docker thấy 3 tài khoản và chưa có dữ liệu demo. Sau khi đối chiếu API, xác nhận PostgreSQL Windows có cả `teacher-demo1@demo.com` và `teacher1@demo.com`. Bộ dữ liệu bổ sung trong tài liệu này gắn với `teacher1@demo.com`, username `teacher1`, tên hiển thị **Nguyễn Văn A**.

| Nhóm | Kết quả kiểm kê cục bộ | Tác động lên checklist |
| --- | --- | --- |
| Danh tính và phạm vi | 0 hồ sơ giáo viên, 0 tổ chức | Chưa có Demo 1 để đăng nhập, đổi nơi làm việc và so sánh quyền. |
| Lớp, lịch và báo cáo | 0 lớp, 0 buổi dạy | Chưa có lớp, lịch định kỳ, điểm danh hay buổi hoàn tất liên kết với Demo 1. |
| Bài tập và bảng điểm | Chưa có lớp của Demo 1 để liên kết dữ liệu | Cần lớp, học viên, bài tập, lần nộp và các cột/điểm chuẩn sau khi seed nền. |
| Thông báo và phòng trực tuyến | 0 thông báo, 0 phiên livestream | Chưa có dữ liệu để kiểm tra danh sách, trạng thái đọc, liên kết buổi và tham gia phòng. |
| Khóa học và các màn mở riêng | 0 khóa học. Chưa có Demo 1 để sở hữu khóa, ví hoặc hội thoại | Phần 9 của checklist còn phụ thuộc dữ liệu mẫu nghiệp vụ và build test có đường vào. |
| Phiên bản schema | DB hiện thiếu `classes.organization_id` và các cột xét duyệt hồ sơ/khóa học có trong mã Go hiện tại | Cần chạy migration dev và xác minh schema trước khi seed hoặc dùng dữ liệu tổ chức, xét duyệt. |

## 2. P0 — Tạo nền từ seed hiện có

1. Dùng DB của API dev làm đích. Xác minh instance PostgreSQL nếu có nhiều database cùng tên trên máy.
2. Chạy `go run ./cmd/seed -env=dev -mode=full` từ thư mục `backend` để nạp quyền, tạo `teacher1@demo.com` và dựng dữ liệu chung. Full seed có bước cập nhật một số mốc thời gian của bản ghi demo.
3. Chạy `psql -v ON_ERROR_STOP=1 -f scripts/seed_teacher_ui_demo.sql` với thông tin kết nối DB dev. Script dùng ID ổn định và giữ dữ liệu QA đã chỉnh trên các lần chạy lại.

| Seed có sẵn trong mã nguồn | Dùng lại cho `teacher1@demo.com` |
| --- | --- |
| `teacher1@demo.com`, giáo viên 2, học viên, phụ huynh và admin | Dùng các tài khoản seed làm đối tác kiểm thử. `teacher1@demo.com` là giáo viên chính của lớp QA. |
| `teacher1@demo.com` là chủ Trung tâm Lập trình ABC và thành viên Học viện CNTT XYZ | Dùng membership hiện có và lớp QA thuộc Trung tâm Lập trình ABC. |
| **Lớp ReactJS K12 - Tối 2-4-6**, **Lớp Flutter Mobile K5 - Sáng thứ 7**, lịch, buổi, điểm danh, bài tập, testcase, bài nộp và điểm | Dùng làm mẫu dựng fixture. Nếu dùng ca đọc trên lớp seed, cấp phân công phù hợp cho tài khoản đích và xác minh lớp hiện trong app. Dùng lớp QA riêng cho ca hủy, gỡ hoặc lưu trữ. |
| Khóa cá nhân của `teacher1@demo.com`, ghi danh, học liệu, quiz, cuộc thi, thảo luận, tin nhắn, thông báo và dữ liệu ví/rút tiền demo | Dùng làm mẫu. Khóa cá nhân, thông báo, hội thoại và ví phải gắn đúng tài khoản đích cho các ca tương ứng. Kiểm tra riêng hai tình huống có và không có yêu cầu rút đang mở. |

## 3. P1 — Bổ sung để chạy luồng chính

Dùng tiền tố `QA-TCH1` cho bản ghi thêm riêng. `T` là thời điểm bắt đầu ca, tính theo múi giờ thiết bị `Asia/Ho_Chi_Minh`. Đặt mốc lại trước mỗi lượt chạy ca trong giờ. Nếu chạy gần đầu/cuối ngày, chọn khung test phù hợp để giờ bắt đầu và kết thúc nằm cùng ngày.

| Ưu tiên và ca | Dữ liệu cần bổ sung cho Demo 1 | Kiểm tra sau khi tạo |
| --- | --- | --- |
| P1.1 · AUTH-03, CLS-01–12 | Tạo **QA-TCH1 Cá nhân** và **QA-TCH1 Trung tâm ABC**, đều active và Demo 1 là giáo viên chính có quyền quản lý. Tạo thêm một lớp trống để lưu trữ trong ca CLS-04 và một lớp lưu trữ sẵn để xem. Thêm lớp chỉ xem hoặc dùng lớp seed nếu đã đúng quyền. Dùng giáo viên 2 làm trợ giảng ở một lớp QA, tài khoản quản lý tổ chức để kiểm tra quyền phân công riêng. | Lịch/Lớp/Báo cáo đổi phạm vi đúng. Xác minh quyền sửa lớp, quản lý học viên và phân công giáo viên bằng hai phiên khác nhau. |
| P1.2 · SCH-01–08, DONE-01–03, REP-01–04 | Mỗi phạm vi có ít nhất một lịch tuần và một lần xuất hiện chưa có buổi thật. Tạo buổi hôm nay **đang trong giờ** khoảng `T−15 phút → T+45 phút`, một buổi quá giờ **scheduled**, một buổi quá giờ **in_progress**, một buổi tương lai, một buổi hủy có lý do và hai buổi hoàn tất có thời lượng biết trước trong tháng hiện tại. Thêm một buổi hoàn tất tháng trước để test đổi tháng. | Mở lịch khi vừa tạo dữ liệu, thấy buổi hôm nay và nhóm cần xử lý đúng. Báo cáo cộng đúng số buổi và số phút, ví dụ 60 + 90 = 150 phút cho hai buổi QA khi lọc riêng lớp. Khi cần xem lý do hủy, mở từ **Lớp → Buổi cụ thể** nếu lịch cá nhân lọc buổi hủy. |
| P1.3 · ATT-01–05, DONE-02–03 | Thêm ít nhất 5 học viên active trên lớp QA. Bốn người có trạng thái có mặt, đi muộn, vắng, có phép. Một người chưa có bản ghi. Có một ghi chú và một học viên hợp lệ ngoài lớp để thêm/gỡ. Giữ thêm buổi chưa ghi điểm danh và lớp trống cho ca riêng. | Tiến độ thống kê đúng 4/5 ở buổi mẫu. Người bỏ trống không bị tính vắng. Có thể hoàn tất một bản sao thử và giữ buổi gốc cho lượt sau. |
| P1.4 · ASM-01–04, GRD-01–06 | Tận dụng bài nộp/testcase seed để kiểm tra đọc. Thêm vào lớp QA một bài nháp, một bài công bố, một ca thường và một ca ẩn, ít nhất hai lần nộp có kết quả khác nhau. Tạo tối thiểu hai cột điểm. A có điểm 0, B chưa chấm, C có điểm và nhận xét. Dùng hai lớp thử hoặc hai bộ dữ liệu để có tổng kết toàn **Đạt** và có người **Chưa đạt** chưa chốt. | Bảng điểm hiện rõ 0 và chưa chấm. Dữ liệu nhận xét và bản ghi tổng kết đọc được. Ca chốt chỉ dùng lớp dành riêng cho kiểm thử. Hai tình huống tổng kết đều kiểm tra được. |
| P1.5 · REM-01, NOTI-01 | Bổ sung cấu hình nhắc lịch nếu API chưa trả giá trị mặc định, gồm loại buổi học/bài tập và ít nhất hai kênh hoặc thời điểm. Chuẩn bị tối thiểu 21 thông báo hợp lệ để test phân trang, rải ít nhất hai ngày, có cả đã đọc và chưa đọc. | Công tắc nhắc lịch tải được và lưu lại khi mở màn. Chuông hiển thị đúng số chưa đọc. Vuốt đã đọc, tải thêm và kéo tải lại không làm lặp hàng. |
| P1.6 · SCH-09, LIVE-01–06 | Gắn buổi QA với phòng LiveKit do Demo 1 làm host. Để một phòng chờ cho ca bắt đầu và một phòng thử riêng cho ca xóa. Cho học viên QA vào từ thiết bị thứ hai sau khi start qua API/UI. Chuẩn bị tài khoản thiếu quyền host. | Hai thiết bị vào cùng một phòng, kết nối media, chat và bảng trắng. Thử ca quản lý thành viên bằng vai trò thích hợp. Trạng thái live, kết thúc và tham gia phản ánh phiên chạy thật. |

## 4. P2 — Bổ sung các ca mở rộng

| Ca | Dữ liệu hoặc thiết lập còn cần |
| --- | --- |
| AUTH-03, PROF-04, APP-01–04 | Nếu cần test ô **Tìm tổ chức**, tạo nhóm QA để Demo 1 có tổng cộng trên 5 tổ chức hoạt động. Dùng một tài khoản nhiều vai trò cho ca đổi vai trò. Dùng các tài khoản Applicant riêng cho chưa có hồ sơ, chờ duyệt, từ chối còn lượt, từ chối hết lượt và đã duyệt. Giữ Demo 1 ở vai trò Teacher để chạy luồng chính. |
| CRS-01–12 | Với build test có lối vào khóa học, dùng khóa xuất bản từ seed. Tạo riêng một khóa nháp còn thiếu giáo trình, một nháp đủ tài nguyên và các khóa chờ duyệt, từ chối có lý do, lưu trữ. Có ghi danh và tiến độ, khóa không có học viên, bài đọc, video sẵn sàng, quiz, bài lập trình và testcase. Dùng quy trình gửi duyệt/phản hồi trên môi trường test để dựng trạng thái tương ứng. |
| WAL-01–04 | Dùng DB sandbox, ví của tài khoản đích có doanh thu khả dụng và tài khoản nhận tiền thử nghiệm. Chuẩn bị hai lượt có và không có yêu cầu đang mở qua luồng có quyền. Chuẩn bị lịch sử đủ các loại cần lọc và một ca timeout có kiểm soát. |
| MSG-01–02, DISC-01–02, CNT-01–02 | Dùng lại tin nhắn, thảo luận và cuộc thi seed. Bổ sung hội thoại bị chặn, trả lời lồng nhau và thí sinh có nhiều trạng thái; thêm cuộc thi nháp riêng cho ca xóa. Chỉ tạo thêm bản ghi đủ vượt kích thước trang ở các danh sách cần test phân trang. |
| VID-01–02 | Chuẩn bị file video nhỏ và file đủ nhiều phần để dừng giữa chừng, giữ file gốc để tiếp tục. Tạo phiên tải từ app; kiểm tra storage và xử lý video ở dev. Dùng thêm một tệp khác để kiểm tra từ chối tiếp tục với tệp sai. |

## 5. Ca còn phụ thuộc API hoặc build

| Ca | Điều kiện để chạy với dữ liệu thật | Cách chạy trong lúc chờ |
| --- | --- | --- |
| LEAVE-01–04 | Mobile cần `/me/leave-requests` để giáo viên xin nghỉ. Backend hiện có `/absence-requests` để giáo viên xử lý đơn phụ huynh xin nghỉ cho học viên. Hai luồng khác đối tượng. Sau khi có API Teacher tương ứng, tạo đơn chờ duyệt, đã duyệt, từ chối có phản hồi, đã rút, phủ phạm vi cá nhân và tổ chức. | Dùng fallback dev nếu API trả 404/405/501. Ghi kết quả tạo/rút là dữ liệu mẫu trong phiên. |
| DONE-04, REP-03 | Backend hiện chưa thấy trường `hour_confirmation_status` trong hợp đồng buổi dạy mà mobile đọc, cùng dữ liệu phản hồi liên quan. Sau khi API hỗ trợ, bổ sung buổi hoàn tất ở ba trạng thái xác nhận và một buổi thiếu thông tin. Gửi bổ sung thật cần chức năng tương ứng phía app và API. | Test nhóm thiếu thông tin trên dữ liệu hiện có. Dùng mục **Thử gửi bổ sung giờ dạy** hoặc fixture cho trạng thái phản hồi. |
| NOTI-02–03 | Thông báo backend hiện dùng loại và tham chiếu của backend. Mobile cần năm loại do app nhận diện và `payload` có ID đích. Khi hợp đồng khớp, tạo thông báo cùng nơi làm việc, khác nơi, ID mất quyền hoặc đích đã xóa. | Test đọc/phân trang thật bằng thông báo hợp lệ và dùng fixture cho chuyển nơi làm việc, mở đích và lỗi liên kết. |
| SCH-08, SCH-09 | Backend hiện có phân công lớp `primary` và `assistant`. Cần xác minh API phát `teacher_role` theo buổi để kiểm tra hành vi riêng của trợ giảng/người dạy thay. Nhánh mở liên kết ngoài cần API trả trường liên kết mobile đọc. | Test quyền lớp và nhánh LiveKit với API thật. Dùng fixture cho người dạy thay hoặc liên kết ngoài nếu API chưa trả được. |
| LIVE, ASM, VID, WAL | Ca LiveKit, chạy chấm code mới, xử lý video và ví cần dịch vụ dev tương ứng. Lúc kiểm kê container LiveKit đang chạy, hai container Judge đang khởi động lại, dịch vụ giao dịch báo unhealthy. Trạng thái container chưa xác nhận khả năng vào phòng hoặc thanh toán. | Chạy ca xem bài nộp, điểm và lịch sử có sẵn trước. Kiểm tra riêng khả năng vào phòng bằng hai thiết bị, xử lý video và ví sandbox trước các ca ghi tương ứng. |
| Phần 9 checklist | `a19c8d1` chưa có đường vào các màn gốc Hôm nay, Khóa học cá nhân, Công cụ giảng dạy và Công cụ lớp học từ shell Teacher. | Dùng build test mở widget tương ứng. Ghi **Bị chặn** khi chỉ có APK hiện hành. |

## 6. Tiêu chí bàn giao dữ liệu

- Sau seed nền, ghi email Demo 1, tên QA và ID lớp, buổi, bài tập, cột điểm, phòng và các bản ghi mở rộng vào bảng bàn giao nội bộ. Ghi giờ chạy các ca có mốc thời gian.
- Dữ liệu bổ sung gắn khóa ổn định theo mục đích ca. Khi chạy lại chỉ tạo mục còn thiếu hoặc khôi phục riêng bản ghi QA dành cho ca lặp, để có thể dùng nhiều lần và tránh tạo trùng.
- Xác nhận nhanh bằng API và UI theo chuỗi **đăng nhập → đổi nơi làm việc → chọn lớp → mở buổi → điểm danh → hoàn tất → Báo cáo**. Ghi riêng kết quả fixture và API dev, cùng lý do cho từng ca còn bị chặn.

Các bước P2 còn lại, như video tải nhiều phần, trạng thái hội thoại bị chặn và kiểm thử ví qua dịch vụ giao dịch, cần dữ liệu hoặc phiên kiểm thử riêng theo bảng trên.

Nguồn đối chiếu gồm [seed nền](../../../backend/cmd/seed/main.go), [tài khoản demo](../../../backend/internal/database/seeds/demo_users.go), [seed buổi dạy](../../../backend/internal/database/seeds/demo_class_sessions.go), [API nghỉ của học viên](../../../backend/internal/router/absence_request_router.go) và [bộ nhận thông báo Teacher](../../lib/features/teacher/data/teacher_notification_api.dart).
