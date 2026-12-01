# Kết quả kiểm thử thủ công Teacher trên mobile

Đợt kiểm thử dừng tại **LIVE-01**. Tài liệu ghi các quan sát, lỗi và thay đổi mong muốn đã được báo trong đợt này. Các ca hoặc bước không có ghi chú chưa có kết luận đạt hay lỗi. Ca ATT-04 có một quan sát về nút **Bỏ thay đổi** và các bước còn lại chưa kiểm tra được trên môi trường dev.

Đối chiếu mã ca theo [Hướng dẫn kiểm thử thủ công](TEACHER_MANUAL_TEST_GUIDE.md).

## Bàn giao API sau cập nhật mobile

| Mã ca | Post QA |
| --- | --- |
| SCH-05 | [Tạo đúng một buổi từ lịch định kỳ](https://discord.com/channels/1461387513636851826/1576992831933915249) |
| DONE-02, DONE-03, CLS-04 | [Đồng bộ trạng thái hoàn tất](https://discord.com/channels/1461387513636851826/1576992837017276578) |
| ATT-01, ATT-05 | [Tách quyền xem và quyền ghi điểm danh](https://discord.com/channels/1461387513636851826/1576992840708526180) |
| CLS-11 | [Phân công giáo viên chính và duyệt thay đổi](https://discord.com/channels/1461387513636851826/1576992844919611392) |
| SCH-08 | [Bổ sung buổi dạy thay trên dev](https://discord.com/channels/1461387513636851826/1576994436255187005) |
| REM-01 | [Nhắc lịch vẫn bật sau khi gửi false](https://discord.com/channels/1461387513636851826/1576997561745670285) |
| LEAVE-01, LEAVE-02, LEAVE-03 | [Thiếu API đơn xin nghỉ của giáo viên](https://discord.com/channels/1461387513636851826/1576997803895423100) |
| SCH-09, LIVE-01 | [Dev không kết nối được LiveKit khi bắt đầu phòng](https://discord.com/channels/1461387513636851826/1577001298685993101) |

### Đối chiếu dữ liệu dev sau cập nhật

| Mã ca | Kết quả |
| --- | --- |
| SCH-05 | Chi tiết lần dự kiến mở thẳng tab Lịch định kỳ của lớp. Có thể dùng **Tạo các buổi từ lịch định kỳ** trong lúc chờ API tạo theo từng ngày. |
| CLS-07, SCH-07 | Tạo một lịch định kỳ trên lớp QA và sinh một buổi. Sau khi xóa lịch định kỳ, GET không còn lịch đó và vẫn đọc được buổi thật theo ID. Sau khi hủy buổi thử, API trả trạng thái `cancelled` và lý do hủy. |
| CLS-03 | Sau PUT sức chứa lớp QA-TCH1 Trung tâm ABC, GET chi tiết và danh sách lớp cùng trả giá trị mới. Đã khôi phục sức chứa ban đầu. |
| CLS-04 | Hai buổi ngày 29/11 ở QA-TCH1 Cá nhân vẫn lần lượt là `scheduled` và `in_progress`. Lớp đang lưu trữ. |
| SCH-08, DONE-04 | Teacher 2 có 19 mục thời khóa biểu trong khoảng kiểm tra, chưa có mục `teacher_role = substitute`. GET thời khóa biểu Teacher 1 và Teacher 2 chưa trả trạng thái `needs_info`. |
| REM-01 | Gửi `is_enabled: false` cho nhắc buổi học. Phản hồi PUT và GET tiếp theo đều trả `true`. |
| GRD-03 | Cập nhật một điểm đã lưu trong lớp QA-TCH1 Trung tâm ABC. PUT và GET bảng điểm cùng trả giá trị mới ở đúng ID. Đã khôi phục điểm ban đầu. |
| LEAVE-01, LEAVE-02, LEAVE-03 | GET đơn xin nghỉ của giáo viên trả 404. Bản dev dùng dữ liệu mẫu cho luồng xin nghỉ. |
| SCH-09, LIVE-01 | Phòng thử tạo thành công, xuất hiện khi tải lại và mở được chi tiết. Khi bắt đầu phòng, API trả 500 và đọc lại vẫn là `scheduled`. Đã xóa phòng thử sau kiểm tra. |

### Kiểm thử mobile

- 96 ca kiểm thử Teacher đạt với `ENV=dev` và `TEACHER_UI_PREVIEW=false`. Có ca kiểm tra vuốt tuần/tháng, mốc bắt đầu và kết thúc, bỏ bản nháp điểm danh, giờ dự kiến/thực tế, tắt nhắc lịch, sửa điểm, gửi bổ sung thử, màn hẹp 320 dp, chữ lớn, sáng và tối.
- Ca kiểm thử lịch native đạt trên Redmi Note 9S. Đã build APK dev tắt preview. Lần cài APK cuối trả `INSTALL_FAILED_USER_RESTRICTED`. Thiết bị cũng từ chối thao tác nhập từ ADB, nên các lượt ghi và đọc lại trên dữ liệu dev trong bảng trên được đối chiếu trực tiếp qua API.
- `flutter analyze --no-pub` không báo lỗi biên dịch. Lệnh trả mã lỗi vì các lint thông tin và một cảnh báo unused import sẵn có ở kiểm thử Student.

## Lịch và buổi dạy

| Mã ca | Kết quả, câu hỏi hoặc thay đổi mong muốn |
| --- | --- |
| SCH-01 | Thêm thao tác vuốt ngang để chuyển tuần ở lịch thu gọn và chuyển tháng ở lịch mở rộng. Chỉ hiện nút **Hôm nay** khi người dùng chọn một ngày khác ngày hiện tại. |
| SCH-02 | Tên lớp dài đẩy nhãn **Cần xử lý** và nút menu thao tác xuống dòng. Bố trí lại bộ lọc lớp, nhãn và menu để cả ba vẫn dễ đọc và dễ thao tác khi tên lớp dài. |
| SCH-03 | Thêm cử chỉ vuốt quay lại từ **Buổi học cần xử lý** về Lịch. Thiết kế lại màn này với phân cấp rõ giữa lớp, buổi học và lý do cần xử lý. |
| SCH-04 | Bố trí lại nội dung bảng xem nhanh ở dưới màn hình khi nhấn giữ thẻ buổi học. |
| SCH-05 | Tạo buổi từ lịch định kỳ ở khung giờ ban đầu bị chặn. Đổi sang khung giờ khác thì buổi thật xuất hiện, đồng thời mục dự kiến vẫn còn. Xem phân tích API bên dưới. |
| SCH-07 | Buổi đã hủy biến mất khỏi tab **Lịch**. Cần xác định nơi có thể xem lại buổi và lý do hủy. Xem kết quả đối chiếu API bên dưới. |
| SCH-08 | Cần dữ liệu để kiểm tra bằng vai trò trợ giảng và người dạy thay. Xem dữ liệu mẫu bên dưới. |
| SCH-09 | Chưa kiểm thử được luồng **Vào phòng**. Danh sách phòng đã được xem và hiện chủ yếu hiển thị dưới dạng văn bản. Gộp yêu cầu thiết kế lại danh sách vào LIVE-01. |

### SCH-05 · Tạo buổi từ lịch định kỳ

- Từ một lần xuất hiện dự kiến, nút **Tạo buổi học** mở biểu mẫu điền sẵn. Khi lưu, mobile gọi `POST /classes/:classId/sessions` để tạo một buổi lẻ. Yêu cầu gửi ngày, giờ, chủ đề và ghi chú. Bản ghi mới không gắn `schedule_id`, nên lần xuất hiện dự kiến vẫn còn khi tải lại.
- Luồng **Tạo các buổi từ lịch định kỳ** gọi `POST /classes/:classId/sessions/generate`. Backend sinh buổi có `schedule_id`. Mobile dùng cặp `schedule_id` và ngày để ẩn lần dự kiến tương ứng khi đã có buổi thật. Đây là luồng dùng để chuyển các lần dự kiến thành buổi thật có liên kết với lịch định kỳ.
- API tạo buổi lẻ trả `409 Conflict` khi khung giờ giao với một buổi đã lưu, chưa hủy, của cùng lớp hoặc của giảng viên lớp. Kiểm tra này dựa trên các buổi đã lưu. Để xác định vì sao lượt test cụ thể bị chặn, cần đối chiếu phản hồi API và các buổi đã lưu của lớp hoặc giảng viên trong ngày đó.
- Đề xuất làm rõ nhãn **Tạo buổi lẻ** nếu giữ hành vi hiện tại. Nếu mục đích của nút là chuyển đúng lần dự kiến đang xem thành buổi thật, luồng cần giữ liên kết với lịch định kỳ. Khi đó, kiểm thử lại cả trường hợp giữ nguyên giờ và đổi giờ cho lần đó.

[Biểu mẫu mobile](../../lib/features/teacher/presentation/schedule/teacher_schedule_editor.dart) · [Cách mobile dựng lịch](../../lib/features/teacher/data/teacher_core.dart) · [Dịch vụ lịch backend](../../../backend/internal/service/schedule_service.go) · [Truy vấn kiểm tra trùng giờ](../../../backend/internal/repository/schedule_repository.go)

### SCH-07 · Xem lại buổi đã hủy

Mobile gọi `DELETE /classes/:classId/sessions/:id`. Backend giữ bản ghi trong cơ sở dữ liệu và cập nhật trạng thái `cancelled`, thời điểm hủy và lý do nếu có. Tab **Lịch** loại buổi đã hủy khỏi danh sách. API danh sách buổi của lớp vẫn đọc các bản ghi đã hủy với quyền phù hợp. Có thể mở **Lớp → chọn lớp → Buổi học → Buổi cụ thể** để tìm lại theo ngày và mở chi tiết để kiểm tra lý do hủy. Đường xem lại này cần được xác nhận trên thiết bị với buổi vừa hủy.

[Chi tiết buổi trên mobile](../../lib/features/teacher/presentation/schedule/teacher_session_screen.dart) · [Dịch vụ hủy buổi](../../../backend/internal/service/schedule_service.go) · [Truy vấn danh sách buổi](../../../backend/internal/repository/schedule_repository.go)

### SCH-08 · Dữ liệu cần để kiểm tra vai trò

- **Trợ giảng.** Nếu môi trường đã chạy seed Teacher UI Demo, đăng nhập bằng `teacher2@demo.com`, chọn phạm vi **Cá nhân** rồi tìm lớp **QA-TCH1 Cá nhân** và buổi **QA-TCH1 Điểm danh đang dạy** theo ngày được seed. Tài khoản này được phân công trợ giảng ở lớp đó. Dùng cùng buổi để đối chiếu khả năng vào **Lớp và học viên**, **Phiên trực tuyến của lớp** và giới hạn hoàn tất.
- **Dạy thay.** Chưa xác định được buổi dạy thay trong dữ liệu demo. Cần một buổi có phân công dạy thay mà API trả `teacher_role = substitute` cho tài khoản kiểm thử. Sau đó đối chiếu các lối vào trên chi tiết buổi theo SCH-08.

[Kế hoạch dữ liệu Demo 1](TEACHER_DEMO_1_DATA_PLAN.md) · [Seed Teacher UI Demo](../../../backend/scripts/seed_teacher_ui_demo.sql)

## Điểm danh và hoàn tất buổi dạy

| Mã ca | Kết quả, câu hỏi hoặc thay đổi mong muốn |
| --- | --- |
| ATT-01 | **Lỗi.** Có thể điểm danh trước giờ bắt đầu. Chỉ cho phép điểm danh từ giờ bắt đầu, bao gồm cả các buổi đã hoàn thành nhưng còn thiếu điểm danh theo DONE-02. |
| ATT-04 | Ghi chú ban đầu ở ATT-03 đề cập thao tác thuộc ATT-04 trong hướng dẫn. Hiện bấm **Bỏ thay đổi** sẽ quay về **Chi tiết buổi học**. Mong muốn bỏ bản nháp, khôi phục dữ liệu trước khi sửa và giữ người dùng ở màn **Điểm danh**. Các bước còn lại của ATT-04 chưa kiểm tra được trên dev. |
| ATT-05 | **Yêu cầu quyền xem.** Chỉ giáo viên chính, trợ giảng và người quản trị có quyền với lớp được xem điểm danh. |
| DONE-01 | Hành động vuốt thẻ khó nhận ra, đặc biệt với người dùng mới. Cần dấu hiệu trực quan để biết thẻ có thao tác vuốt. |
| DONE-02, DONE-03 | **Thay đổi nghiệp vụ.** Xác định trạng thái buổi theo thời gian và tự hoàn tất khi tới giờ kết thúc. Bỏ yêu cầu giáo viên xác nhận hoàn tất thủ công. Xem quy tắc hiển thị bên dưới. |
| DONE-04 | Chưa biết cách kiểm thử. Nếu có buổi **Cần bổ sung**, mở **Chi tiết buổi dạy → Xem yêu cầu bổ sung** để kiểm tra luồng thật. Trên dev có thể thử riêng từ **Lịch → ⋮ → Thử gửi bổ sung giờ dạy**. |

### Quy tắc hiển thị thẻ buổi theo DONE-02 và DONE-03

| Trạng thái mong muốn | Hiển thị |
| --- | --- |
| Chưa diễn ra, còn hơn 24 giờ | Viền xám. |
| Sắp diễn ra, còn dưới 24 giờ và chưa tới giờ bắt đầu | Viền xanh theo màu hệ thống và thẻ lớn hơn. |
| Đang diễn ra | Viền xanh dương hệ thống, nhãn nhỏ **Đang diễn ra** màu xanh lá và nút **Điểm danh ngay**. |
| Đã hoàn thành, chưa điểm danh hoặc còn thiếu | Viền cam, nhãn **Đã hoàn thành** màu xanh lá, nhãn **Chưa điểm danh** màu cam và nút **Điểm danh ngay**. |
| Đã hoàn thành và đã điểm danh đủ | Viền xanh lá, nhãn **Đã hoàn thành** màu xanh lá, ẩn nút **Điểm danh ngay**. |

Cần chốt cách xếp trạng thái tại đúng mốc 24 giờ. Tự hoàn tất theo thời gian cũng thay đổi điều kiện đưa buổi vào nhóm **Cần xử lý** và cách tính **Báo cáo**. Khi kiểm thử lại, dùng cùng một buổi để đối chiếu thẻ Lịch, điểm danh và thời điểm buổi xuất hiện trong báo cáo tháng.

## Đơn xin nghỉ, nhắc lịch và thông báo

| Mã ca | Kết quả hoặc thay đổi mong muốn |
| --- | --- |
| LEAVE-01 | Ghi nhận lỗi giao diện ở màn **Đơn xin nghỉ**. Chưa có mô tả chi tiết để tái hiện lỗi. |
| LEAVE-02 | Thiết kế lại bộ chọn ngày bắt đầu và ngày kết thúc để gọn, dễ thao tác. Kiểm tra và sửa giao diện **Chờ duyệt**. |
| LEAVE-03 | Ghi nhận lỗi giao diện **Chờ duyệt** khi kiểm tra đơn xin nghỉ. Cùng khu vực hiển thị được báo ở LEAVE-02. |
| REM-01 | Ghi chú gốc dùng mã **REM**. Hiện bật được các sự kiện nhắc lịch, nhưng thao tác tắt chưa thực hiện được. Kiểm tra lại trạng thái sau khi tắt và mở lại màn. |
| NOTI | Ghi nhận lỗi giao diện ở màn **Thông báo**. Chưa có chi tiết để xác định lỗi thuộc NOTI-01, NOTI-02 hay NOTI-03. |

## Báo cáo

| Mã ca | Kết quả, câu hỏi hoặc thay đổi mong muốn |
| --- | --- |
| REP-01 | Thêm vuốt ngang để chuyển tháng trước hoặc tháng sau. Dùng bộ chọn năm cuộn dọc cho trường **Năm**. |
| REP-02 | Đề xuất bổ sung số giờ dạy dự kiến trong tháng. Cần xác định loại buổi được tính và hiển thị chỉ số này riêng với số giờ đã hoàn tất. |
| REP-03 | Màn báo cáo nhiều chữ và khó đọc. Tóm tắt các số liệu chính, tạo phân cấp giữa tổng quan và thống kê, rồi dùng **Xem chi tiết** để mở màn riêng. Bổ sung bộ lọc theo trạng thái ở phần chi tiết. Trong lượt test chưa thấy **Cần bổ sung** hiển thị, cần kiểm tra với dữ liệu có đúng trạng thái này. |
| REP-04 | Chưa thấy nút **Xóa bộ lọc**. Cần có thao tác đặt lại bộ lọc trên màn Báo cáo. |

## Lớp, bài tập và bảng điểm

| Mã ca | Kết quả hoặc thay đổi mong muốn |
| --- | --- |
| CLS-03 | Hiển thị sức chứa tối đa và trạng thái hoạt động trên tab **Tổng quan**. Cho phép chỉnh sửa ngay tại đây, hiện nút **Lưu thay đổi** khi vào chế độ sửa và bỏ màn **Chỉnh sửa lớp** riêng. |
| CLS-04 | Sau khi lưu trữ lớp, các buổi chưa diễn ra đã được hủy như mong đợi. Một số buổi quá khứ vẫn hiển thị **Đang diễn ra** hoặc **Quá giờ chưa bắt đầu**. Ví dụ ghi nhận là buổi ngày **29/11** của lớp **QA-TCH1 Cá nhân**. Đối chiếu cùng quy tắc trạng thái của DONE-02. |
| CLS-06 | Bổ sung bộ lọc theo trạng thái trong danh sách **Buổi cụ thể**. |
| CLS-07 | Lịch định kỳ đã xóa vẫn hiển thị. Khi kiểm tra lại, đối chiếu mục lịch định kỳ, các lần dự kiến và các buổi thật đã sinh. |
| CLS-09 | Bố trí lại **Bảng điểm lớp** để dễ đọc số liệu và dễ thêm, sửa điểm. Cùng phạm vi giao diện với GRD-01. |
| CLS-10 | Thiết kế lại trạng thái danh sách trống ở tab **Học viên** để bố cục cân bằng và dễ nhận diện. |
| CLS-11 | Mỗi lớp có đúng một giáo viên chính. Các giáo viên còn lại là trợ giảng. Ở phạm vi **Cá nhân**, chủ lớp mặc định là giáo viên chính và giáo viên thêm vào chỉ có thể là trợ giảng. Ở phạm vi **Tổ chức**, thêm trợ giảng, chuyển từ giáo viên chính sang trợ giảng hoặc đổi giáo viên chính phải qua đơn có lý do và thông tin người dạy thay nếu có. |
| ASM-01 | Thiết kế lại danh sách và chi tiết bài tập để dễ đọc, phân cấp rõ thông tin. Trong biểu mẫu tạo bài tập, thay dấu **×** ở hai ô thời gian nộp bằng biểu tượng lịch. |
| GRD-01 | Cân nhắc dùng bảng cho tab **Bảng điểm**, ghim tên học viên bên trái và cho cuộn ngang các cột điểm khi cần. Thiết kế lại **Quản lý cột điểm** để dễ xem và quản lý cấu hình, có thể dùng bố cục dạng bảng. |
| GRD-03 | Khi sửa điểm đã lưu, kết quả chưa hiển thị như mong đợi. Chưa rõ thao tác lưu thất bại hay dữ liệu cập nhật chậm. Khi kiểm tra lại, đối chiếu phản hồi lưu và giá trị sau khi tải lại đúng học viên, đúng cột. |

## Phòng học trực tuyến

| Mã ca | Kết quả hoặc thay đổi mong muốn |
| --- | --- |
| LIVE-01 | Thiết kế lại màn **Phòng học trực tuyến** với danh sách dễ quét và phân cấp rõ thông tin phòng. Ghi chú hiện tại phản ánh giao diện danh sách. Các bước tạo phòng, tải lại và mở phòng mới chưa có kết luận. |
