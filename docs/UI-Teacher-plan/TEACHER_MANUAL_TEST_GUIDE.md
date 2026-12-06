# Hướng dẫn kiểm thử thủ công phân hệ Teacher trên mobile

Phạm vi theo mã nguồn nhánh `Tung/UI_Teacher` tại commit `a19c8d1`. Luồng đăng nhập vai trò Teacher mở bốn tab **Lịch**, **Lớp**, **Báo cáo**, **Hồ sơ**. Các bảng dưới đây ghi đường vào, thao tác và kết quả cần đối chiếu cho từng ca.

## 1. Chuẩn bị

| Mã | Dữ liệu hoặc môi trường cần có |
| --- | --- |
| ENV-1 | API dev và tài khoản Teacher. Dùng tài khoản seed theo [hướng dẫn chạy Teacher](TEACHER_UI_PREVIEW.md) nếu đang dùng PostgreSQL dev cục bộ. Từ thư mục `mobile` chạy `flutter run --flavor dev --dart-define-from-file=.env.dev --dart-define=ENV=dev --dart-define=TEACHER_UI_PREVIEW=false`. |
| ENV-2 | Để kiểm tra giao diện có dữ liệu mẫu, khởi động lại với `TEACHER_UI_PREVIEW=true`. Tab nghiệp vụ có nhãn **Dữ liệu mẫu · Chỉ xem giao diện**. Đăng nhập và Hồ sơ vẫn dùng tài khoản thật. |
| ACC-1 | Giáo viên chính có quyền quản lý một lớp cá nhân và một lớp tổ chức đang hoạt động. Có thêm tài khoản hoặc phân công trợ giảng, người dạy thay, tài khoản chỉ xem và người có quyền phân công giáo viên. |
| ACC-2 | Tài khoản nhiều vai trò, cùng các hồ sơ TeacherApplicant ở trạng thái chờ duyệt, từ chối và đã duyệt. |
| DATA-1 | Hai lớp có tên khác nhau, một lớp lưu trữ, một lớp trống, học viên đã vào lớp và học viên có thể thêm. Chuẩn bị lớp riêng để thử gỡ thành viên, hủy buổi và lưu trữ. |
| DATA-2 | Lịch định kỳ có lần xuất hiện chưa tạo buổi thật. Có buổi tương lai, đang trong giờ, quá giờ chưa hoàn tất, đã hủy và đã hoàn tất. Chuẩn bị các trạng thái xác nhận **Chờ xác nhận**, **Đã xác nhận**, **Cần bổ sung** và buổi thiếu thông tin xác nhận. |
| DATA-3 | Học viên có bài nộp lập trình, có cột điểm và có cả điểm 0 lẫn ô chưa chấm. Có đơn xin nghỉ theo trạng thái và thông báo buổi học, phản hồi, xin nghỉ ở hai nơi làm việc nếu backend tạo được. |
| DATA-4 | Hai thiết bị với tài khoản Teacher và học viên cho các ca LiveKit. Chuẩn bị phòng đang hoạt động, một phòng chưa bắt đầu và một buổi có liên kết phòng ngoài nếu có. |
| DATA-5 | Khi mở màn riêng theo mục 9, chuẩn bị khóa học nháp, chờ duyệt, từ chối, đã xuất bản và lưu trữ. Có video nhỏ, tệp gốc cho ca tiếp tục tải, quiz của giáo viên và ví sandbox có số dư. |

Chạy lần đầu theo thứ tự **đăng nhập → Lịch → điểm danh → hoàn tất → Báo cáo**. Sau đó chạy các ca quản lý lớp, xin nghỉ, thông báo và phòng trực tuyến. Lưu trữ lớp ở cuối để còn dữ liệu cho các ca chỉnh sửa. Dùng tiền và tài khoản ngân hàng thử nghiệm cho phần ví.

Ghi mỗi ca theo mẫu `Mã ca | build + thiết bị | chế độ API/mẫu | vai trò + nơi làm việc | dữ liệu | kết quả thực tế | đạt/lỗi/bị chặn | ảnh hoặc video`. Ghi giờ thiết bị khi test mốc trước, trong hoặc sau buổi dạy. Với ca ghi dữ liệu, tải lại hoặc mở lại màn và đối chiếu đúng bản ghi sau khi lưu.

## 2. Đăng nhập, điều hướng và nơi làm việc

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| AUTH-01 | **Đăng nhập** → nhập thông tin tài khoản → chọn **Giáo viên** nếu hiện bộ chọn vai trò. Đóng và mở lại app khi phiên còn hiệu lực. | Mở tab **Lịch** của Teacher. Phiên được khôi phục theo tài khoản và vai trò hiện hành. |
| AUTH-02 | **Teacher** → lần lượt chạm bốn tab, sau đó vuốt ngang giữa các tab. Chạm avatar ở đầu màn. | Nội dung, tiêu đề và mục đang chọn đồng bộ. Avatar mở **Hồ sơ**. Kiểm tra thanh dưới trên điện thoại và thanh bên ở chiều rộng từ 840 điểm logic. |
| AUTH-03 | **Lịch** → chạm tên nơi làm việc → chọn tổ chức rồi quay về **Cá nhân**. Với tài khoản có trên 5 tổ chức, tìm tên tổ chức, xóa từ khóa và chọn mục. | Danh sách tổ chức phản ánh quyền truy cập đang hoạt động. **Lịch**, **Lớp**, **Báo cáo** tải theo phạm vi đã chọn. Lớp và lịch cá nhân, tổ chức khớp bộ dữ liệu chuẩn bị. |
| AUTH-04 | Đổi nơi làm việc khi gặp lỗi API. Thử lại sau khi có mạng. Kiểm tra lần khởi tạo khi tải nơi làm việc lỗi. | Lỗi chuyển giữ phạm vi trước đó. Các tab nghiệp vụ có trạng thái tải/lỗi và cách thử lại. **Hồ sơ**, đổi vai trò và đăng xuất vẫn truy cập được. |
| AUTH-05 | Chuẩn bị buổi cần xử lý trong tháng hiện tại ở tổ chức, mở Lịch tại tổ chức để tải dữ liệu rồi chuyển sang nơi khác. Mở lại bộ chọn nơi làm việc. | Dấu nhắc ở bộ chọn và số buổi ở mục tổ chức phản ánh số đã tải. Chọn đúng tổ chức mở lịch của tổ chức đó. |

## 3. Lịch, buổi dạy và điểm danh

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| SCH-01 | **Lịch** → bấm mũi tên tuần trước/sau → chọn từng ngày → mở lịch tháng bằng điều khiển mở rộng → đổi tháng, chọn ngày → **Hôm nay**. Kiểm tra cả tuần trống. | Ngày, tháng, dấu có lịch và danh sách buổi khớp nhau. Vẫn điều hướng được ở tuần trống. **Hôm nay** quay về ngày hiện tại. |
| SCH-02 | **Lịch** → lọc theo lớp → chọn lớp A, lớp B rồi **Tất cả lớp**. Chọn ngày có và không có buổi, kéo tải lại hoặc chọn **⋮ → Tải lại**. | Danh sách đúng ngày và lớp. Trạng thái trống có thể phân biệt với lỗi. Tải lại cập nhật dữ liệu hiện hành. |
| SCH-03 | **Lịch** → mở **Cần xử lý** → mở một buổi quá giờ và một buổi có **Cần bổ sung**. Quay về và chọn **Xem lịch**. | Nhóm chứa các buổi cần xử lý của tháng hiện tại theo phạm vi đang xem. Mở được đúng buổi và quay lại được lịch thường. |
| SCH-04 | **Lịch** → nhấn giữ thẻ buổi, xem thông tin nhanh rồi bấm **Xem chi tiết**. Thử chạm thẻ hoặc nút **Chi tiết**. | Xem nhanh và màn chi tiết cùng trỏ đến đúng lớp, ngày, khung giờ, chủ đề và trạng thái. |
| SCH-05 | **Chi tiết buổi dạy** → mở lần xuất hiện từ lịch định kỳ chưa có buổi thật → **Tạo buổi học** → kiểm tra ngày/giờ điền sẵn → lưu → trở về Lịch và mở lại. | Ban đầu có nhãn lịch dự kiến. Sau khi tạo, mở được buổi thật tương ứng. Tải lại để kiểm tra ngày và khung giờ chỉ xuất hiện đúng theo dữ liệu đã lưu. |
| SCH-06 | **Chi tiết buổi dạy → Quản lý buổi học → Chỉnh sửa buổi học**. Đổi chủ đề, phòng, giờ hoặc ghi chú. Thử giờ kết thúc sớm hơn giờ bắt đầu, thoát khi chưa lưu, sau đó nhập hợp lệ và lưu. | Dữ liệu sai bị chặn. Thoát khi đã chỉnh có lựa chọn tiếp tục hoặc bỏ. Thông tin đã lưu hiện đúng ở chi tiết và danh sách. |
| SCH-07 | **Chi tiết buổi dạy → Quản lý buổi học → Hủy buổi học** → nhập lý do, thử **Quay lại** rồi mở lại và xác nhận hủy. | Quay lại giữ trạng thái cũ. Sau khi xác nhận, buổi có trạng thái đã hủy và hiển thị lý do đã nhập. Các thao tác chỉnh sửa, điểm danh và hoàn tất bị chặn theo trạng thái. |
| SCH-08 | **Chi tiết buổi dạy** → mở **Lớp và học viên** và **Phiên trực tuyến của lớp**. Kiểm tra cùng buổi ở tài khoản giáo viên chính, trợ giảng và người dạy thay. | Đích đến đúng lớp. Trợ giảng thấy giới hạn hoàn tất. Người dạy thay chỉ xem buổi được giao và thiếu lối **Lớp và học viên** trên chi tiết. |
| SCH-09 | **Lịch/Chi tiết buổi dạy** → chọn **Vào phòng** hoặc **Vào phòng học** ở buổi có phòng trực tuyến. Thử một buổi có LiveKit và một buổi chỉ có liên kết ngoài. | LiveKit mở **Buổi học trực tuyến** tương ứng. Liên kết ngoài mở đúng đích. Buổi hủy không có lối vào phòng ở chi tiết. |
| ATT-01 | Trong thời gian buổi đủ điều kiện, bấm **Điểm danh ngay** từ thẻ Lịch hoặc **Điểm danh** từ chi tiết. Tìm học viên, chọn lần lượt **Có mặt**, **Muộn**, **Vắng**, **Có phép**. Chừa một học viên chưa chọn. | Tên và tiến độ điểm danh đúng lớp. Học viên bỏ trống vẫn là chưa điểm danh. Tìm bằng từ khóa sai có trạng thái riêng. |
| ATT-02 | **Điểm danh** → mở ghi chú trước khi chọn trạng thái. Chọn trạng thái rồi mở lại, nhập ghi chú, thử **Hủy** và **Áp dụng**. | Màn yêu cầu chọn trạng thái trước khi thêm ghi chú. **Hủy** giữ nội dung cũ. **Áp dụng** cập nhật bản nháp cho đúng học viên. |
| ATT-03 | **Điểm danh** → đặt một học viên thành **Vắng** → bấm đánh dấu tất cả có mặt. Thử hủy xác nhận rồi thực hiện lại và đồng ý. | Hủy giữ trạng thái đã chọn. Xác nhận đổi cả danh sách học viên sang **Có mặt**. Kiểm tra cả học viên ngoài kết quả tìm kiếm đang hiện. |
| ATT-04 | Có bản nháp → bấm quay lại → thử **Tiếp tục chỉnh**, **Bỏ thay đổi**, **Lưu và quay lại** ở ba lượt. Thử lưu khi mất mạng rồi mở lại sau khi kết nối. | Tiếp tục giữ nháp. Bỏ thay đổi phục hồi dữ liệu đã lưu. Lưu và quay lại cập nhật tiến độ. Khi lưu lỗi có phản hồi và còn dữ liệu để xử lý hoặc đối chiếu. Mở lại thấy điểm danh và ghi chú đã ghi thành công. |
| ATT-05 | Mở điểm danh ở lớp trống hoặc ở buổi chưa có bản ghi điểm danh. Thử vào bằng tài khoản thiếu quyền và buổi đã hủy. | Lớp trống hiển thị đúng trạng thái. Lớp có học viên chưa đánh dấu không bị tính là vắng. Lối vào và ghi dữ liệu tuân theo quyền và trạng thái. |
| DONE-01 | **Lịch → Cần xử lý** → vuốt thẻ buổi quá giờ đủ điều kiện đến hành động **Hoàn tất**, hoặc mở **Chi tiết buổi dạy → Hoàn tất buổi dạy**. | Hai lối đưa đến cùng nghiệp vụ cho đúng buổi. Buổi chưa tới giờ kết thúc hoặc đang **Cần bổ sung** không mở được thao tác hoàn tất qua chi tiết. |
| DONE-02 | **Hoàn tất buổi dạy** → đối chiếu thống kê điểm danh, mở **Điểm danh** khi còn học viên chưa đánh dấu, quay lại và nhập ghi chú. Thử thoát khi chưa lưu. | Số **Có mặt/Muộn/Vắng/Có phép/Chưa** phản ánh dữ liệu đã lưu. Số liệu cập nhật khi điểm danh thành công. Thoát sau khi sửa ghi chú có xác nhận bỏ nội dung. |
| DONE-03 | Bấm **Xác nhận hoàn tất** khi còn học viên chưa điểm danh. Chọn **Quay lại**, sau đó xác nhận trên một buổi thử nghiệm. Kiểm tra lại Lịch và Báo cáo. | Hộp thoại nêu số học viên còn thiếu. Sau xác nhận thành công, buổi chuyển hoàn tất, rời nhóm quá giờ cần hoàn tất, xuất hiện trong báo cáo tháng của buổi. Đối chiếu ghi chú và trạng thái xác nhận máy chủ trả về. |
| DONE-04 | **Chi tiết buổi dạy → Xem yêu cầu bổ sung** → xem lý do, ngày trả và thời lượng. Thử bằng trợ giảng. Trên dev mở riêng **Lịch → ⋮ → Thử gửi bổ sung giờ dạy**, thử gửi trống và nhập nội dung rồi **Gửi thử**. | Luồng thật hiển thị phản hồi và thông báo chưa thể gửi bổ sung từ app với giáo viên chính, hoặc hướng dẫn liên hệ trung tâm với trợ giảng. Luồng mẫu chỉ cho gửi khi có chữ, chuyển **Đã gửi thử** và không cập nhật giờ dạy thật. |

## 4. Đơn xin nghỉ, Nhắc lịch và Thông báo

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| LEAVE-01 | **Lịch → ⋮ → Xin nghỉ** → lần lượt mở **Tất cả**, **Chờ duyệt**, **Đã duyệt**, **Từ chối**. Kéo tải lại, mở từng đơn và đối chiếu theo nơi làm việc đang chọn. | Danh sách và bộ lọc khớp trạng thái. Đơn đã rút xem ở **Tất cả**. Chi tiết hiện khoảng ngày, lý do, buổi ảnh hưởng và phản hồi nếu có. |
| LEAVE-02 | **Đơn xin nghỉ → Tạo đơn** → chọn một ngày rồi khoảng nhiều ngày khác → xem danh sách buổi ảnh hưởng → nhập lý do dưới 10 ký tự rồi nhập lý do hợp lệ → **Gửi đơn**. Thử một khoảng không có lịch và lỗi tải lịch. | Danh sách buổi cập nhật theo ngày và nơi làm việc. Tải lịch lỗi có **Thử lại** và chặn gửi trong lúc chưa kiểm tra được. Lý do ngắn bị báo lỗi. Gửi thành công tạo một đơn **Chờ duyệt**. |
| LEAVE-03 | Mở đơn đang chờ → **Rút đơn** → thử hủy xác nhận rồi xác nhận thật. Lặp trên đơn khác với thao tác vuốt tại danh sách. Mở đơn đã duyệt hoặc từ chối để so sánh. | Đơn chỉ đổi sang **Đã rút** sau xác nhận thành công. Danh sách và chi tiết khớp nhau. Đơn đã xử lý không hiện hành động rút. |
| LEAVE-04 | Trên dev, chạy với API thiếu route xin nghỉ và kiểm tra lại ca tạo/rút đơn khi có nhãn **Dữ liệu xin nghỉ mẫu**. Khởi động lại app. | API dev trả 404, 405 hoặc 501 ở lần đọc danh sách có thể kích hoạt dữ liệu mẫu trong phiên. Thao tác mẫu không đổi lịch thật và đơn mẫu không được lưu qua phiên. Môi trường thật thiếu API ghi **Bị chặn** cho ca lưu thật. |
| REM-01 | **Lịch → ⋮ → Nhắc lịch** → xem các loại sự kiện, thời điểm và kênh hiển thị → bật/tắt một mục → mở lại. Thử lỗi khi cập nhật và bấm **Thử lại** tại mục lỗi. | Loại và kênh đúng cấu hình backend. Tùy chọn đã lưu hiển thị lại sau khi mở màn. Lỗi có phản hồi riêng theo mục. Preview hiển thị cấu hình mẫu, công tắc chỉ xem. |
| NOTI-01 | Từ header Teacher bấm chuông **Thông báo** → xem nhóm theo ngày → kéo tải lại, bấm **Xem thêm thông báo** nếu có. Vuốt thông báo chưa đọc để đánh dấu. | Danh sách phân nhóm theo ngày, không lặp bản ghi khi tải thêm. Nhãn **Đã đọc** và số chưa đọc trên chuông cập nhật theo dữ liệu, kiểm tra lại sau khi đóng màn. |
| NOTI-02 | Chạm thông báo nhắc buổi, cần hoàn tất, lịch thay đổi, phản hồi xác nhận và kết quả xin nghỉ. Thử thông báo ở cùng nơi làm việc và một nơi khác. | Bốn loại về buổi mở đúng **Chi tiết buổi dạy**. Kết quả xin nghỉ mở đúng **Chi tiết đơn xin nghỉ**. Khi khác phạm vi, **Ở lại** dừng mở đích, **Chuyển và mở** chuyển đúng nơi rồi mở bản ghi. |
| NOTI-03 | Mở thông báo có đối tượng đã bị xóa, không còn quyền truy cập, hoặc loại không có đích điều hướng. Thử ở preview. | Có nội dung thông báo hoặc phản hồi lỗi với lựa chọn **Đóng** thay vì rơi vào màn sai. Preview cho xem thông báo mẫu và khóa thao tác vuốt đánh dấu đã đọc. |

## 5. Báo cáo giờ dạy

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| REP-01 | **Báo cáo** → dùng nút tháng trước/sau → chạm nhãn tháng → chọn **Năm**, **Tháng** → **Xem báo cáo** → **Về tháng hiện tại**. Từ Lịch, chọn ngày tháng khác rồi chạm dòng tổng buổi đã hoàn tất. | Báo cáo đang xem đúng tháng/năm. Lối từ Lịch mở Báo cáo cho tháng đã chọn. |
| REP-02 | **Báo cáo** → lọc lớp → đối chiếu tổng số buổi, thời lượng và nhóm xác nhận bằng dữ liệu chuẩn bị. Bỏ lọc rồi chuyển nơi làm việc qua tab Lịch và quay lại. | Tổng hợp lấy buổi đã hoàn tất theo tháng, lớp và nơi làm việc. Buổi dự kiến, đang diễn ra hoặc đã hủy không được cộng. Thời lượng đối chiếu theo giờ bắt đầu/kết thúc của các buổi có dữ liệu. |
| REP-03 | Bấm **Xem danh sách** toàn bộ → mở một buổi → quay lại. Lần lượt mở các nhóm có dữ liệu trong **Chi tiết theo trạng thái**, gồm cả nhóm thiếu thông tin xác nhận. | Danh sách khớp bộ lọc và nhóm đã chọn. Mỗi hàng mở đúng buổi. Buổi **Cần bổ sung** dẫn đến ca DONE-04. |
| REP-04 | Xem tháng/lớp trống → xóa bộ lọc. Thử tải trong lúc mất mạng. Hoàn tất một buổi từ tab Lịch hoặc Lớp rồi quay về Báo cáo. | Có thông báo trống hoặc lỗi phù hợp và đường thử lại. Báo cáo phản ánh buổi vừa hoàn tất tại đúng tháng. |

## 6. Lớp, thành viên và lịch lớp

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| CLS-01 | **Lớp** → tìm theo tên, xóa từ khóa → **Lọc** theo **Được phân công**, **Lớp có quyền xem** và trạng thái → áp dụng. Kéo tải lại, mở một lớp từ mỗi nhóm. | Danh sách khớp điều kiện và nơi làm việc. Khi không có kết quả, xóa bộ lọc để lấy lại danh sách. Trạng thái và quyền thao tác trong chi tiết khớp từng lớp. |
| CLS-02 | **Lớp → Tạo lớp** → thử bỏ trống tên và nhập sức chứa sai → nhập tên riêng cho ca test, mô tả, sức chứa hợp lệ → lưu. Lặp theo quyền ở nơi làm việc còn lại. | Form báo lỗi dữ liệu sai. Lớp mới xuất hiện trong đúng phạm vi khi quyền và API cho phép. Đổi phạm vi để kiểm tra lớp vừa tạo. |
| CLS-03 | **Chi tiết lớp → Tổng quan** → xem mô tả, số liệu và giáo viên được phân công → **Chỉnh sửa lớp**. Sửa tên/mô tả/sức chứa, thử thoát giữa chừng rồi lưu một lượt. | Thông tin đúng lớp. Lựa chọn bỏ thay đổi bảo toàn dữ liệu đã lưu. Lưu thành công cập nhật chi tiết và danh sách. |
| CLS-04 | Sau khi chạy xong các ca ghi, vào **Chỉnh sửa lớp** → chọn trạng thái lưu trữ → thử hủy xác nhận rồi xác nhận. Tìm lại lớp qua bộ lọc. | Hủy giữ trạng thái lớp. Lưu trữ thành công đưa lớp về chế độ chỉ xem. Đối chiếu các nút quản lý bài tập, điểm, thành viên và lịch. |
| CLS-05 | **Chi tiết lớp → Tổng quan → Mở lịch định kỳ** hoặc **Buổi học → Lịch định kỳ** → **Thêm lịch định kỳ**. Chọn thứ, ngày hiệu lực, giờ bắt đầu/kết thúc, phòng. Thử thời gian sai rồi lưu hợp lệ. | Lối từ Tổng quan mở đúng phần lịch định kỳ. Form chặn thời gian sai. Hàng lịch mới và các lần dự kiến trong Lịch khớp quy tắc vừa thêm. |
| CLS-06 | **Lịch định kỳ** → menu một hàng → **Chỉnh sửa** rồi lưu → **Tạo các buổi từ lịch định kỳ** → chọn khoảng ngày → xác nhận. Kiểm tra ở **Buổi cụ thể** và tab **Lịch**, sau đó thử lại cùng khoảng. | Thay đổi lịch được phản ánh sau tải lại. Buổi sinh ra khớp khoảng ngày, ngày trong tuần và khung giờ. Đối chiếu kết quả khi sinh lại để phát hiện dữ liệu trùng. |
| CLS-07 | **Lịch định kỳ** → menu một hàng → **Xóa lịch định kỳ** → thử **Quay lại** rồi xác nhận xóa. Mở lại lịch và danh sách buổi cụ thể. | Chỉ xóa sau xác nhận. Lịch định kỳ đã xóa biến mất. Đối chiếu riêng các buổi thật đã sinh và các lần dự kiến thuộc lịch vừa xóa. |
| CLS-08 | **Buổi học → Buổi cụ thể → Tạo buổi lẻ** → chọn ngày, giờ, phòng, chủ đề, ghi chú → lưu → chạm hàng vừa tạo. | Buổi thật hiện đúng ngày trong lớp và tab Lịch. Chi tiết mở đúng buổi. Dùng SCH-06 và SCH-07 để test sửa, hủy. |
| CLS-09 | **Chi tiết lớp → Học viên** → tìm tên → xóa tìm kiếm → mở học viên → **Xem bảng điểm của lớp**. Thử lớp trống. | Tìm kiếm đúng học viên, chi tiết thuộc đúng lớp và lối bảng điểm mở đúng lớp. Lớp trống có thông báo phù hợp. |
| CLS-10 | **Học viên → Quản lý học viên → Thêm học viên** → tìm, xóa từ khóa, chọn một người → xác nhận thêm. Quay lại, mở tùy chọn người đó → **Gỡ khỏi lớp**, thử hủy và xác nhận. | Nút thêm yêu cầu chọn người. Sau khi thêm/gỡ thành công, danh sách và số học viên cập nhật. Hủy gỡ giữ thành viên. |
| CLS-11 | **Tổng quan → Giáo viên được phân công** → mở quản lý → **Thêm giáo viên** → tìm và chọn người. Thử thêm **Trợ giảng** và **Giáo viên chính** ở lớp phù hợp, sau đó thử gỡ một phân công thử nghiệm. | Danh sách hiện đúng vai trò đã lưu. Hộp xác nhận nêu đúng người khi gỡ. Backend có thể từ chối gỡ giáo viên bắt buộc của lớp, khi đó danh sách giữ phân công. |
| CLS-12 | Mở lại lớp bằng giáo viên chính, trợ giảng, tài khoản chỉ xem và tài khoản có quyền phân công. So sánh thao tác sửa lớp, thêm/gỡ học viên, thêm/gỡ giáo viên và các thao tác ghi trong lớp lưu trữ. | Quyền quản lý lớp và quyền phân công giáo viên được kiểm tra riêng. Tài khoản chỉ xem vẫn đọc được dữ liệu trong phạm vi quyền. Lớp lưu trữ chỉ xem. |

### Bài tập lập trình và bài nộp

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| ASM-01 | **Chi tiết lớp → Bài tập → Tạo bài tập** → nhập tiêu đề, đề, mã khởi đầu, loại, ngôn ngữ, độ khó, mốc mở/hạn nộp. Bật **Cho nộp muộn** để hiện các trường phụ. Thử tiêu đề ngắn, mốc sai, phần trăm trừ trên 100 rồi sửa và lưu. | Trường nộp muộn hiện theo lựa chọn. Form nêu lỗi trước khi lưu dữ liệu sai. Bài mới xuất hiện dưới dạng bản nháp và có đúng thông tin. |
| ASM-02 | **Chi tiết bài tập → Sửa** → đổi đề, mã khởi đầu, mốc thời gian → lưu → **Công bố** → tải lại → **Thu hồi** trên bài thử nghiệm. | Nội dung sửa giữ sau khi mở lại. Trạng thái và nút hành động chuyển qua **Đã công bố** rồi về nháp. Quyền xem bài và thao tác ghi tuân theo phân công. |
| ASM-03 | **Chi tiết bài tập → Bộ kiểm thử** → thêm ca thường và ca ẩn, nhập đầu vào/kết quả mong đợi → mở chi tiết → xóa một ca thử nghiệm. Mở lại bằng tài khoản xem hạn chế. | Ca lưu đúng nội dung và nhãn hiển thị. Ca thử nghiệm xóa biến mất. Dữ liệu ca ẩn tuân theo quyền xem. |
| ASM-04 | **Chi tiết bài tập → Các lần nộp** → tìm học viên hoặc mục phù hợp → mở **Chi tiết bài nộp**. Thử danh sách trống và từ khóa không khớp. | Đúng lần nộp, học viên, thời gian, kết quả và mã nguồn khi API trả về. Trạng thái chưa có bài nộp và không tìm thấy được hiển thị phù hợp. |

### Bảng điểm và tổng kết

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| GRD-01 | **Chi tiết lớp → Bảng điểm → Quản lý cột điểm** → thêm cột, loại điểm, thang 10, trọng số 0,5. Thử tên trống, thang 0 và trọng số ngoài khoảng hợp lệ trước khi lưu. | Dữ liệu sai bị chặn. Cột mới hiện trong danh sách chọn. Dùng dấu thập phân theo định dạng form chấp nhận, ví dụ `0.5`. |
| GRD-02 | **Cột điểm** → menu cột → **Sửa cột**, **Di chuyển lên/xuống**, **Xóa cấu hình cột**. Thử hủy rồi xóa cột thử nghiệm đã có điểm. | Tên, cấu hình và thứ tự đổi đúng. Xóa bỏ cấu hình, điểm đã lưu vẫn được giữ theo thông báo xác nhận. |
| GRD-03 | **Bảng điểm lớp** → chọn một cột → nhập 0 cho học viên A, bỏ trống B, nhập điểm và nhận xét cho C. Thử điểm âm hoặc vượt thang → sửa hợp lệ và lưu. Mở lại rồi sửa điểm đã lưu bằng nút sửa nếu có. | Điểm 0 được lưu như điểm thật. B vẫn chưa chấm. Điểm sai bị báo. Điểm và nhận xét đã lưu khớp đúng học viên và cột. |
| GRD-04 | Tạo điểm nháp → đổi tab trong lớp rồi quay lại → thử mở **Tổng kết**, **Quản lý cột điểm**, quay lại màn trước hoặc bỏ nháp ở hàng. Thử lưu lúc kết nối gián đoạn, dùng **Kiểm tra điểm đã lưu** nếu hiện. | Bản nháp còn khi đổi tab. Các hành động xung đột bị chặn trong lúc còn nháp. Khi rời màn lớp có xác nhận bỏ nháp. Đối chiếu các điểm đã ghi và các hàng còn cần xử lý trước khi thử lưu lại. |
| GRD-05 | **Bảng điểm → Tổng kết** → **Tính tổng kết** → xác nhận, kiểm tra điểm trung bình, xếp loại, hạng và trạng thái → **Sửa nhận xét tổng kết**. | Kết quả tính từ điểm đã lưu. Nhận xét hiện lại sau khi tải. Lớp chưa tính hoặc không có kết quả có trạng thái phù hợp. |
| GRD-06 | **Tổng kết lớp** → thử **Chốt kết quả** trên lớp thử có đủ điều kiện. Thử riêng lớp có kết quả chưa chốt khác **Đạt**. Mở lại bằng tài khoản chỉ xem. | Lớp đủ điều kiện ghi trạng thái và thời điểm chốt. App chặn chốt hàng loạt khi có kết quả chưa chốt khác **Đạt** theo giới hạn ở bản này. Quyền chỉ xem không có thao tác ghi. |

## 7. Phòng học trực tuyến

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| LIVE-01 | **Lịch → Chi tiết buổi dạy → Phiên trực tuyến của lớp** → xem danh sách → **Tạo phòng** → điền tên và kiểm tra lớp → xác nhận. Tải lại và mở phòng mới. | Danh sách theo lớp khi vào từ buổi dạy. Phòng mới ở trạng thái chưa bắt đầu. Khi tên hoặc lớp thiếu ở biểu mẫu mở độc lập, kiểm tra phản hồi bắt buộc. |
| LIVE-02 | **Buổi học trực tuyến** → với phòng thử chưa bắt đầu, thử **Xóa phòng chưa bắt đầu** rồi hủy xác nhận. Thực hiện xóa trên phòng thử riêng. Với phòng khác, bấm **Bắt đầu buổi học** rồi **Vào phòng học**. | Phòng xóa thành công biến mất. Phòng bắt đầu chuyển **Đang diễn ra** và mở được **Phòng học** khi phiên có quyền. |
| LIVE-03 | **Phòng học** → giám sát trạng thái kết nối, bật/tắt camera và micro, thử từ chối quyền hệ điều hành rồi cấp lại. Cho học viên tham gia trên thiết bị thứ hai. | Camera/micro chỉ được bật khi người dùng thao tác và có quyền. Sau khi được cấp quyền, thiết bị kia nhận đúng luồng. Từ chối quyền hoặc kết nối lỗi có phản hồi và còn đường quay lại. |
| LIVE-04 | **Phòng học → Thành viên** → tải lại, mở menu của học viên → thử **Tắt micro**, **Mời rời phòng** và hủy xác nhận. So sánh khi vào bằng phiên có quyền host và phiên thiếu quyền. | Danh sách đúng người tham gia. Sau xác nhận thành công, thiết bị học viên phản ánh tác vụ tương ứng. Menu quản lý tuân theo vai trò phòng do backend trả về. |
| LIVE-05 | Trong phòng, mở tab tin nhắn → gửi nội dung thử, xem trên thiết bị thứ hai và thử xem tin cũ. Mở **Bảng trắng** → vẽ → **Lưu bảng** → **Tải lại**, kiểm tra thiết bị còn lại. | Tin nhắn gửi một lần và hiển thị cho đúng phòng. Bảng đã lưu tải lại được. So sánh trạng thái dữ liệu giữa hai thiết bị sau khi tải lại. |
| LIVE-06 | Khi đang trong phòng, ngắt mạng rồi bật lại. Thử **Rời phòng**, vào lại, sau đó từ chi tiết chọn **Kết thúc buổi học** và xác nhận. | Giao diện phản ánh mất kết nối/kết nối lại; khi thất bại có phản hồi hoặc cách kết nối lại. Rời phòng kết thúc media của thiết bị. Sau khi kết thúc buổi, chi tiết hiện **Đã kết thúc**. |

## 8. Hồ sơ và đăng ký giảng dạy

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| PROF-01 | **Hồ sơ → Sửa hồ sơ** → sửa họ tên, điện thoại và ngày sinh. Chạm ảnh đại diện → thử **Chụp ảnh** và **Chọn từ thư viện**, gồm cả lượt hủy chọn. Lưu dữ liệu hợp lệ rồi mở lại. | Thông tin và avatar đúng tài khoản. Lượt hủy giữ ảnh cũ. Dữ liệu hợp lệ đã lưu phản ánh ở Hồ sơ và header. Form nêu lỗi với dữ liệu không hợp lệ. |
| PROF-02 | **Hồ sơ → Mật khẩu và bảo mật → Đổi mật khẩu** → thử mật khẩu hiện tại sai, xác nhận không khớp và đổi hợp lệ bằng tài khoản thử. | Dữ liệu sai có phản hồi. Sau khi đổi thành công, đăng nhập được bằng mật khẩu mới. |
| PROF-03 | **Mật khẩu và bảo mật** → xem tài khoản liên kết và danh sách phiên. Trên tài khoản thử, mở xác nhận ngắt liên kết, hủy rồi thực hiện với tài khoản có phương thức đăng nhập khác. Thử **Đăng xuất tất cả** trên hai thiết bị. | Hủy xác nhận giữ trạng thái. Kết quả ngắt liên kết và phiên phản ánh API khi thao tác thành công. Luồng liên kết có thể yêu cầu production. Mục email bảo mật và lịch sử hoạt động hiện chưa có hành động. |
| PROF-04 | **Hồ sơ → Đổi vai trò** → chọn vai trò khác và quay về Teacher. Thử tải lại danh sách vai trò nếu lỗi. **Đăng xuất** → hủy xác nhận rồi xác nhận. | Chuyển vai trò mở shell tương ứng, quay Teacher mở đúng tài khoản. Hủy giữ phiên. Xác nhận đăng xuất đưa về luồng đăng nhập. |
| PROF-05 | **Hồ sơ → Cài đặt** → bật/tắt giao diện tối và quay lại Teacher. Thử công tắc thông báo, tự phát video và tải qua Wi-Fi, rồi chạm **Xóa bộ nhớ đệm**. | Giao diện Teacher phản ánh chế độ sáng/tối. Các công tắc cục bộ đổi ngay trong màn. Xóa bộ nhớ đệm hiện phản hồi giao diện. Mục ngôn ngữ, tốc độ phát và phiên bản hiện chưa có hành động. |
| PROF-06 | **Hồ sơ → Trung tâm trợ giúp** → mở/đóng từng câu hỏi thường gặp → chạm email và hotline, quay về app mà không gửi email hoặc gọi. Chạm chat hỗ trợ. | Câu trả lời mở/đóng. Email và hotline mở ứng dụng hệ thống khi thiết bị hỗ trợ. Chat hỗ trợ hiện chưa có màn đích. |
| APP-01 | **Đăng nhập** với vai trò TeacherApplicant → **Đăng ký giảng dạy** → **Kiểm tra cập nhật** → xem nhóm **Hồ sơ đã gửi** với trạng thái chờ duyệt. | Hiển thị trạng thái đang xét duyệt và đúng thông tin đã gửi. Không hiện nút sửa lúc chờ duyệt. |
| APP-02 | Với hồ sơ bị từ chối còn lượt nộp, xem phản hồi → **Sửa hồ sơ** → sửa chuyên môn, trình độ, kinh nghiệm, bộ môn hoặc chứng chỉ. Thử số năm sai, thử bỏ bản nháp rồi lưu hợp lệ → **Nộp lại hồ sơ** → xác nhận. | Lý do từ chối hiển thị nếu có. Form chặn giá trị sai. Sau khi nộp lại thành công, trạng thái chuyển chờ duyệt khi tải lại. |
| APP-03 | Với hồ sơ đã duyệt, bấm **Bắt đầu giảng dạy** → kiểm tra tab Lịch. Thử đổi vai trò từ **Vai trò khác** trên một tài khoản Applicant có nhiều vai trò. | Kích hoạt thành công mở Teacher. Chọn vai trò khác mở đúng phân hệ tương ứng. |
| APP-04 | Với tài khoản Applicant chưa có hồ sơ, bấm **Hoàn thiện hồ sơ** → nhập dữ liệu hợp lệ và lưu. Với hồ sơ từ chối đã hết lượt, mở trang và xem phản hồi. | Hồ sơ mới được ghi theo API và trang tải lại dữ liệu. Khi hết lượt, thông tin đã gửi vẫn hiển thị, các nút sửa và nộp lại bị ẩn. |

## 9. Các màn Teacher cần mở riêng

Luồng đăng nhập Teacher ở commit này chưa có lối vào **Hôm nay**, **Khóa học cá nhân**, **Công cụ giảng dạy** và **Công cụ lớp học**. Các màn bên dưới có thể kiểm tra khi build test mở trực tiếp widget tương ứng. Nếu chỉ có APK qua luồng đăng nhập, ghi **Bị chặn — thiếu lối điều hướng** cho các ca này. Phòng học trực tuyến và các tab thành viên, bài tập, bảng điểm đã có lối vào qua mục 6–7.

| Màn gốc mở riêng | Widget | Màn đi tiếp |
| --- | --- | --- |
| Hôm nay | `TeacherHomeScreen` | Buổi kế tiếp, lịch hôm nay, lối nhanh Lớp và Soạn khóa học qua callback của widget, Hộp thư, Hồ sơ giảng dạy, Công cụ giảng dạy |
| Khóa học cá nhân | `TeacherCoursesScreen` | Quản lý khóa, giáo trình, Thu nhập cá nhân, Hồ sơ giảng dạy, Phiên tải video, Cuộc thi của tôi |
| Công cụ giảng dạy | `TeacherAdvancedScreen` | Phòng học trực tuyến, Tin nhắn, Thảo luận & hỏi đáp, Video bài giảng, Cuộc thi của tôi |
| Công cụ lớp học | `TeacherClassToolsScreen` | Giáo viên, Học viên, Bài tập lập trình, Bảng điểm và tổng kết |

### Hôm nay và công cụ

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| EXTRA-01 | **Hôm nay** → tải lại, mở **Xem buổi học**, mở hàng **Lịch hôm nay** và thử ngày trống. Chạm **Lớp của tôi**, **Soạn khóa học**, **Hộp thư**, **Hồ sơ giảng dạy** và **Công cụ giảng dạy** khi build test đã nối callback. | Đúng dữ liệu ngày hiện tại và buổi kế tiếp. Các lối mở đúng màn theo callback hoặc điều hướng đã gắn. Ngày trống có lối **Xem lịch dạy**. |
| EXTRA-02 | **Công cụ lớp học** → lần lượt mở bốn nhóm. Lặp với lớp lưu trữ. | Tất cả đích giữ đúng ID lớp. Lớp lưu trữ hiện **Chỉ xem** và các màn con áp dụng quyền tương ứng ở mục 6. |
| EXTRA-03 | **Công cụ giảng dạy** → mở từng mục. Từ **Hôm nay** hoặc menu **Quản lý giảng dạy** ở **Khóa học cá nhân**, mở **Hồ sơ giảng dạy** → kiểm tra form chuyên môn, lỗi và lưu nếu có quyền. | Đúng các màn con. Hồ sơ nghề nghiệp hiển thị đúng quyền và dữ liệu đã lưu. Với phòng trực tuyến, chạy lại LIVE-01 đến LIVE-06. |

### Khóa học và giáo trình

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| CRS-01 | **Khóa học cá nhân** → nhập từ khóa, chạy tìm kiếm → chọn/bỏ lọc trạng thái → đổi trang và tải lại. Mở các khóa nháp, từ chối, chờ duyệt, xuất bản và lưu trữ. | Danh sách chỉ gồm khóa của giáo viên, đúng trạng thái và từ khóa. Đổi tiêu chí trở về trang đầu. Chuyển nơi làm việc qua luồng chính khi build test hỗ trợ và đối chiếu phạm vi cá nhân. |
| CRS-02 | **Tạo khóa học** hoặc **Quản lý khóa cá nhân → thông tin khóa** → nhập tên/mô tả, mục tiêu, yêu cầu, đối tượng, cấp độ, ngôn ngữ, danh mục, tag, URL ảnh/video. Trong bộ chọn tag thử tìm và phân trang. | Giá trị và tag đã chọn giữ đúng sau lưu. Tên hoặc URL sai có phản hồi. Bỏ form chưa lưu có cảnh báo theo form. |
| CRS-03 | Trong form khóa, thử **Khóa miễn phí**, khóa có giá, giá giảm và hạn giảm. Khi sửa khóa, thử **Học theo thứ tự** và tỷ lệ xem video tối thiểu. Xóa giá giảm rồi lưu lại. | Trường giá hiện theo lựa chọn. Giá giảm sai hoặc tỷ lệ ngoài 1–100 bị chặn. Lưu/bỏ giá giảm và hạn cập nhật đúng, thông tin lưu vẫn ở trạng thái hiện hành của khóa. |
| CRS-04 | **Quản lý khóa cá nhân → Học viên đã đăng ký khóa** → xem tiến độ, mở trang trước/sau và thử khóa chưa có học viên. | Danh sách thuộc đúng khóa, số liệu và trang khớp API. |
| CRS-05 | **Mở giáo trình** → **Thêm chương** → thêm bài vào chương → dùng menu chỉnh sửa, di chuyển lên/xuống, xóa chương hoặc bài thử nghiệm theo xác nhận. | Thứ tự và nội dung sau tải lại đúng với thay đổi. Kiểm tra vị trí đầu/cuối và chương/bài trống. Khóa chỉ đọc không hiện thao tác sửa. |
| CRS-06 | **Giáo trình → chọn bài** → thêm từng loại nội dung đang hiện. Với bài đọc, nhập văn bản/HTML → **Xem trước bài đọc** → đóng xem trước → lưu. Mở lại, chỉnh sửa, đổi thứ tự và xóa nội dung thử. | Nội dung xem trước khớp bản nhập. Sau lưu, đúng tên, loại, nội dung và thứ tự ở màn bài. Xóa chỉ tác động mục đã chọn. |
| CRS-07 | Trong nội dung video, thử **Tải video từ thiết bị** và **Chọn từ thư viện**. Với quiz và bài lập trình, thử chọn tài nguyên có sẵn và mở trình soạn tài nguyên mới. | Bộ chọn hiển thị tài nguyên đúng loại và phân trang nếu có. Tài nguyên được chọn gắn vào đúng bài sau lưu. Video đang xử lý chưa dùng được như video đã sẵn sàng. |
| CRS-08 | **Soạn quiz → Cấu hình quiz** → nhập tên, tỷ lệ đạt, số lượt, giới hạn phút, trộn câu hỏi/đáp án và quyền xem đáp án sau nộp. Thử số lượt bằng 0 và tỷ lệ vượt 100, rồi lưu hợp lệ. | Giá trị sai bị chặn. Cấu hình lưu và hiển thị đúng sau khi mở lại. |
| CRS-09 | **Soạn quiz → Thêm câu hỏi** → thử một đáp án, nhiều đáp án, đúng/sai, điền trống, tự luận. Nhập điểm và giải thích. Thử thiếu đáp án đúng, sửa, di chuyển và xóa câu thử nghiệm. | Kiểm tra quy tắc đáp án theo loại câu hỏi và thứ tự lưu. Câu tự luận có thông báo giới hạn chấm thủ công ở bản này. |
| CRS-10 | **Bài lập trình → Đề bài lập trình** → điền đề, độ khó, ngôn ngữ, mã khởi đầu, giới hạn thời gian/bộ nhớ và tỷ lệ đạt → lưu. Thử trường giới hạn bằng 0 hoặc mã ngôn ngữ có mục rỗng. | Form chặn giá trị không hợp lệ. Nội dung và cấu hình đã lưu mở lại đúng. |
| CRS-11 | **Bài lập trình → Thêm testcase** → nhập đầu vào/kết quả, thử ca ẩn → **Nhập nhiều testcase** với JSON sai và JSON theo mẫu form. Kiểm tra danh sách và xóa ca thử nghiệm. | Ca hợp lệ được lưu; JSON lỗi có phản hồi. Nội dung đầu vào/kết quả, trạng thái ẩn và số lượng khớp dữ liệu đã lưu. |
| CRS-12 | **Quản lý khóa cá nhân → Kiểm tra và gửi duyệt** với giáo trình thiếu. Hoàn thiện và gửi lần nữa, mở khóa chờ duyệt, thử các lối chỉnh sửa và bấm **Rút yêu cầu duyệt**. Với khóa từ chối, xem lý do và thử lại sau khi sửa. | Khóa thiếu điều kiện hiển thị lỗi sẵn sàng. Gửi thành công chuyển chờ duyệt và khóa thao tác sửa. Rút thành công cho phép chỉnh sửa khi trạng thái cho phép. |

### Thu nhập và rút tiền

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| WAL-01 | **Khóa học cá nhân → Thu nhập cá nhân** → làm mới số dư → xem tổng quan → **Cập nhật ngân hàng**. Thử thiếu trường, rồi lưu bộ thông tin sandbox hợp lệ. | Số dư và tổng quan đúng ví cá nhân. Thông tin ngân hàng hợp lệ phản ánh sau tải lại. Form chặn dữ liệu thiếu. |
| WAL-02 | **Thu nhập cá nhân → Lịch sử giao dịch** → lọc **Tất cả**, **Thu nhập**, **Hoàn tiền** → đổi trang → mở một giao dịch. | Loại, số tiền, thời gian và chi tiết khớp bộ lọc. Dùng được điều hướng trang khi có nhiều giao dịch. |
| WAL-03 | **Rút tiền** → thử thiếu ngân hàng, có yêu cầu đang mở, số tiền dưới mức tối thiểu, vượt số dư hoặc số lẻ. Nhập số hợp lệ → **Xem lại và gửi** → hủy xác nhận, sau đó làm lại và xác nhận một lần. | Dữ liệu không hợp lệ báo đúng điều kiện. Xác nhận hiển thị số tiền và ngân hàng với số tài khoản được che. Thành công tạo đúng một yêu cầu. |
| WAL-04 | **Yêu cầu rút tiền** → mở một yêu cầu có thể hủy rồi thử hủy với dữ liệu sandbox. Tạo một lượt bị timeout có kiểm soát và mở lại lịch sử/số dư. | Trạng thái lịch sử và số dư cập nhật theo phản hồi máy chủ. Nếu kết quả gửi chưa rõ, app chặn gửi lặp trong phiên và yêu cầu đối chiếu lịch sử. |

### Tin nhắn, thảo luận, video và cuộc thi

| Mã | Màn hình và thao tác | Kết quả mong đợi |
| --- | --- | --- |
| MSG-01 | **Tin nhắn** → xem cuộc trò chuyện và số chưa đọc, đổi trang → **Tin nhắn mới** → thử **Theo lớp** và **Khóa học cá nhân** → chọn lớp/khóa và học viên. | Danh bạ chỉ hiện người thuộc lựa chọn và phạm vi được cấp quyền. Chọn người mở đúng hội thoại. |
| MSG-02 | **Hội thoại** → gửi tin → xác nhận bằng thiết bị người nhận, tải lại, xem **Mới hơn/Cũ hơn**. Gõ nháp khi có tin mới hoặc trong lúc mất mạng. Mở hội thoại đã bị chặn. | Tin gửi/nhận đúng hội thoại, bản nháp giữ khi tải dữ liệu mới. Mất WebSocket có thông báo và có thể tải lại. Hội thoại bị chặn khóa gửi. |
| DISC-01 | **Thảo luận & hỏi đáp** → tải lại, đổi trang → **Đăng câu hỏi** → thử bỏ trống tiêu đề/nội dung rồi nhập hợp lệ. Mở thảo luận vừa đăng. | Dữ liệu sai bị báo. Câu hỏi hợp lệ xuất hiện và mở đúng chi tiết. |
| DISC-02 | **Chi tiết thảo luận** → đọc nội dung, trả lời và tải lại. Với thảo luận có phản hồi lồng nhau, kiểm tra cách hiển thị. | Trả lời hợp lệ xuất hiện đúng chủ đề. Nội dung và tác giả khớp dữ liệu. |
| VID-01 | **Tải video bài giảng** → chọn khóa học và tệp video → bắt đầu tải. Theo dõi tiến độ → **Kiểm tra xử lý** đến khi sẵn sàng → **Dùng video này** nếu vào từ trình soạn bài. | Tiến độ và trạng thái nhất quán. Video sẵn sàng có thể chọn để gắn bài; xử lý lỗi có **Yêu cầu xử lý lại**. |
| VID-02 | Tạm dừng khi đang tải → chọn phiên trong **Phiên tải chưa hoàn tất** → thử chọn tệp sai rồi chọn lại tệp gốc có cùng tên và dung lượng → tiếp tục. Thử **Hủy phiên tải** ở phiên khác và mở lại. | App kiểm tra tệp trước khi tiếp tục. Phiên tiếp tục dùng các phần đã tải. Phiên hủy cập nhật trong danh sách. Khi rời màn, có thể quay lại để chọn phiên còn dang dở. |
| CNT-01 | **Cuộc thi của tôi** → tải lại/đổi trang → **Tạo cuộc thi** → nhập tên, giới thiệu, bộ câu hỏi của giáo viên, bắt đầu/kết thúc, thời lượng, số lượng thí sinh và công khai. Thử giờ kết thúc sai rồi **Lưu bản nháp** hợp lệ. | Form báo trường sai. Bản nháp hiện đúng thông tin và trạng thái. |
| CNT-02 | **Chi tiết cuộc thi** → **Chỉnh sửa** bản nháp, kiểm tra lưu → **Gửi duyệt** rồi xác nhận. Dùng bản nháp khác để thử **Xóa bản nháp**. Với cuộc thi có dữ liệu, xem và đổi trang danh sách **Thí sinh**. | Bản nháp cập nhật đúng. Gửi duyệt đổi trạng thái theo máy chủ. Xóa chỉ tác động cuộc thi đã xác nhận. Danh sách thí sinh và trạng thái lượt làm khớp cuộc thi. |

## 10. Kiểm tra chung trước khi kết thúc

- Mở các màn chính với dữ liệu rỗng, API chậm và mất mạng. Thử kéo tải lại hoặc **Thử lại** ở nơi có hỗ trợ, rồi kiểm tra màn hồi phục đúng danh sách.
- Trên Android/iOS nếu có, dùng nút quay lại và cử chỉ hệ thống. Thử chữ lớn, sáng/tối, màn hẹp và bàn phím bật ở các form dài. Kiểm tra đọc được nhãn, nút lưu và lỗi.
- Với thao tác có xác nhận, chạy cả nhánh hủy và xác nhận. Trong lúc chờ API, chạm nhanh nút ghi thêm lần nữa và đối chiếu số bản ghi sau khi tải lại.
- Ghi rõ ca **Bị chặn** khi thiếu quyền, thiếu dữ liệu trạng thái, backend chưa có API tương ứng hoặc build chưa có lối vào. Khi có nhãn mẫu, ghi kết quả ở chế độ mẫu.

Mã nguồn đối chiếu gồm [định tuyến theo vai trò](../../lib/features/main_screen.dart), [Teacher shell](../../lib/features/teacher/presentation/teacher_shell.dart), [màn hình Teacher](../../lib/features/teacher/presentation/) và [tầng dữ liệu Teacher](../../lib/features/teacher/data/). Repo có sẵn [integration test điều hướng lịch](../../integration_test/teacher_schedule_navigation_test.dart) và [integration test review UI](../../integration_test/teacher_ui_review_test.dart). Checklist này được lập từ mã nguồn. Kết quả chạy trên thiết bị và API cần được ghi khi thực hiện từng ca.
