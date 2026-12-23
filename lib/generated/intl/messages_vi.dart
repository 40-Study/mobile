// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a vi locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'vi';

  static String m0(absences, sessions, percent) =>
      "Lớp này: vắng ${absences}/${sessions} buổi (${percent}%)";

  static String m1(count) => "Lớp này: ${count} buổi vắng liên tiếp";

  static String m2(month, count) =>
      "Tháng ${month}: đây sẽ là buổi vắng thứ ${count}";

  static String m3(name) => "${name} vắng khá nhiều";

  static String m4(minutes) => "Đã gửi mã tới email, hiệu lực ${minutes} phút.";

  static String m5(id) => "ID tài khoản: ${id}";

  static String m6(role) => "Đã thêm vai trò ${role}";

  static String m7(count) => "${count} ngày trước";

  static String m8(count) => "${count} giờ trước";

  static String m9(count) => "${count} phút trước";

  static String m10(provider) => "Không thể đăng nhập bằng ${provider}";

  static String m11(provider) =>
      "Đăng nhập bằng ${provider} chỉ khả dụng trên môi trường production";

  static String m12(time) => "Hết hạn sau ${time}";

  static String m13(role) => "Đã thêm vai trò ${role}";

  static String m14(field) => "Vui lòng nhập ${field}";

  static String m15(earned, total) =>
      "${earned} / ${total} huy hiệu đã đạt được";

  static String m16(provider) => "Không thể liên kết với ${provider}";

  static String m17(provider) => "Không thể đăng nhập bằng ${provider}";

  static String m18(error) => "Lỗi cấp chứng chỉ: ${error}";

  static String m19(count) => "${count} chứng chỉ đã đạt được";

  static String m20(role) => "Tiếp tục với ${role}";

  static String m21(courses, students) =>
      "${courses} khóa học • ${students} học viên";

  static String m22(count) => "${count} ngày học";

  static String m23(message) => "Lỗi: ${message}";

  static String m24(rate) => "${rate}% hoàn thành";

  static String m25(duration) => "${duration} phút";

  static String m26(points) => "${points} điểm";

  static String m27(name, time) => "${name} ĐANG HỌC · đến ${time}";

  static String m28(task, child) => "${task} của ${child}";

  static String m29(count, items) => "Còn ${count} việc: ${items}";

  static String m30(time) => "ĐANG DIỄN RA · đến ${time}";

  static String m31(date) => "Tham gia từ ${date}";

  static String m32(percent) => "đạt khi đúng từ ${percent}% test";

  static String m33(verdict, passed, total, percent) =>
      "${verdict} · ${passed}/${total} test (${percent}%)";

  static String m34(count) => "${count} bài học";

  static String m35(time) => "Xem tiếp từ ${time}";

  static String m36(percent) => "Đã xem ${percent}%";

  static String m37(completed, total) =>
      "Bạn đã hoàn thành ${completed} / ${total} bài học";

  static String m38(provider) =>
      "Liên kết ${provider} chỉ khả dụng trên môi trường production";

  static String m39(provider) => "Liên kết với ${provider}";

  static String m40(name) =>
      "${name} không có chữ đọc được. Dùng PDF có chữ, DOCX hoặc dán nội dung.";

  static String m41(count, time) =>
      "Bám sát ${count} đoạn lời giảng (đến ${time})";

  static String m42(count) => "Đã đưa cho AI · ${count} ký tự";

  static String m43(name, count) => "${name} · ${count} ký tự";

  static String m44(count) => "${count} / 12.000 ký tự";

  static String m45(count, time) => "${count} đoạn (đến ${time})";

  static String m46(count) => "${count} phút";

  static String m47(email) => "Nhập mã OTP đã gửi đến ${email}";

  static String m48(count) =>
      "${Intl.plural(count, zero: 'Chưa liên kết con', other: '${count} con đã liên kết')}";

  static String m49(max) => "Tối đa ${max} ký tự";

  static String m50(name) => "Đang hỏi về ${name}";

  static String m51(name) => "Hỏi về việc học của ${name}";

  static String m52(name) => "Hỏi trợ lý về ${name}";

  static String m53(name) => "Đang xem điểm và bài tập của ${name}…";

  static String m54(scope) =>
      "Chỉ kiểm tra được ${scope} bài tập, có thể còn bài quá hạn chưa hiển thị";

  static String m55(count) => "${count} bài đầu tiên";

  static String m56(status, date) => "${status}, ${date}";

  static String m57(count) => "Đơn đã gửi (${count})";

  static String m58(attended, total) => "${attended}/${total} buổi có mặt";

  static String m59(orderNumber) =>
      "Đơn ${orderNumber} sẽ bị huỷ. Bạn có thể mua lại sau.";

  static String m60(date) => "từ ${date}";

  static String m61(count) => "Còn ${count} chỗ";

  static String m62(code) => "Mã ${code}";

  static String m63(name) => "Mua cho ${name}";

  static String m64(count) => "Chọn lớp cho ${count} khoá";

  static String m65(date) => "Phụ huynh đặt · ${date}";

  static String m66(count, max) => "Khoá đã chọn (${count}/${max})";

  static String m67(count) => "Tổng ${count} khoá";

  static String m68(count) => "Cả ${count} con";

  static String m69(name) => "${name} chưa tham gia lớp học nào.";

  static String m70(score) => "Điểm quiz: ${score}";

  static String m71(name, percent) => "${name} đang học · ${percent}%";

  static String m72(name) => "${name} đã tạo đơn, chờ thanh toán.";

  static String m73(late, early) => "${late} / ${early} phút";

  static String m74(time) => "Đã lưu ${time}";

  static String m75(max) => "Lời nhắn tối đa ${max} ký tự.";

  static String m76(count) => "${count} buổi đã đánh giá";

  static String m77(className) => "Vắng ${className}";

  static String m78(count) => "Hôm nay các con học ${count} buổi";

  static String m79(greeting) => "${greeting}, Gia đình!";

  static String m80(greeting, name) => "${greeting}, ${name}!";

  static String m81(count) => "Cần xử lý (${count})";

  static String m82(amount) => "Học phí ${amount}";

  static String m83(count) => "Xem tất cả (${count})";

  static String m84(done, total) => "${done}/${total} buổi";

  static String m85(name) =>
      "${name} đang hoàn thành bài tập đúng hạn. Rất tuyệt vời!";

  static String m86(count) => "Còn ${count} ngày";

  static String m87(date) => "Hạn ${date}";

  static String m88(name) =>
      "${name} hiện chưa có bài tập về nhà nào cần hoàn thành.";

  static String m89(date) => "Hết hạn ${date}";

  static String m90(count) => "Còn ${count} giờ";

  static String m91(date) => "Nộp lần cuối ${date}";

  static String m92(count) => "Quá hạn ${count} ngày";

  static String m93(scope) =>
      "${scope} Danh sách chưa tải đủ, số liệu bộ lọc chỉ tính trên bài đã tải.";

  static String m94(count) => "Đang hiển thị ${count} bài tập đầu tiên.";

  static String m95(loaded, total) =>
      "Đang hiển thị ${loaded}/${total} bài tập.";

  static String m96(count) => "Số lần nộp: ${count}";

  static String m97(date) => "HẠN ${date}";

  static String m98(passed, total) => "${passed}/${total} test case đạt";

  static String m99(value) => "Kỳ trước: ${value}";

  static String m100(days) => "Chuỗi ${days} ngày";

  static String m101(count) => "${count} bài nộp";

  static String m102(label) => "${label} (Chưa khả dụng)";

  static String m103(count) => "${count} chờ chấm";

  static String m104(count) => "${count} chưa nộp";

  static String m105(count) => "${count} quá hạn";

  static String m106(count) => "${count} cần nộp";

  static String m107(count) => "${count} lớp";

  static String m108(count) => "${count} nhận xét mới tuần này";

  static String m109(count) => "${count} bài sắp quá hạn";

  static String m110(email) => "Yêu cầu gửi tới ${email} sẽ bị huỷ.";

  static String m111(date) => "Đã huỷ ${date}";

  static String m112(time) =>
      "Con đã từ chối hoặc huỷ liên kết gần đây. Bạn có thể gửi lại yêu cầu sau ${time}.";

  static String m113(max) => "Lời nhắn tối đa ${max} ký tự.";

  static String m114(date) => "Gửi ${date} · chờ con xác nhận";

  static String m115(date) => "Bị từ chối ${date}";

  static String m116(count) => "${count} buổi gần đây";

  static String m117(error) => "Lỗi: ${error}";

  static String m118(name) =>
      "Tài liệu ${name} chưa có link tải (Chưa khả dụng).";

  static String m119(room) => "Phòng học ${room}";

  static String m120(date) => "Từ ${date}";

  static String m121(room) => "Phòng ${room}";

  static String m122(date) => "Đến ${date}";

  static String m123(reason) => "Lý do: ${reason}";

  static String m124(note) => "Giáo viên ghi chú: ${note}";

  static String m125(time) => "Gửi lúc ${time}";

  static String m126(time) => "Vào lúc ${time}";

  static String m127(minutes) => "Trễ ${minutes} phút";

  static String m128(max) => "Lý do tối đa ${max} ký tự.";

  static String m129(number) => "Buổi ${number}";

  static String m130(source) => "Nguồn: ${source}";

  static String m131(time) => "Cập nhật ${time}";

  static String m132(value) => "${value}/100";

  static String m133(hours, minutes) => "${hours} giờ ${minutes} phút";

  static String m134(minutes) => "${minutes} phút";

  static String m135(number) => "Đơn ${number}";

  static String m136(count) => "Còn ${count} ngày";

  static String m137(count) => "Còn ${count} giờ";

  static String m138(relationship) => "mời bạn làm ${relationship}";

  static String m139(name) =>
      "Từ chối lời mời của ${name}? Con có thể mời lại sau.";

  static String m140(course, child) => "${course} (con: ${child})";

  static String m141(value) => "${value} tỷ";

  static String m142(amount) => "Thanh toán hộ ${amount}";

  static String m143(value) => "${value}tr";

  static String m144(value) => "${value}k";

  static String m145(name, date) => "${name} tạo · ${date}";

  static String m146(name) => "${name} chưa bật quyền Học phí.";

  static String m147(time) => "Giữ chỗ đến ${time}";

  static String m148(month) => "Tháng ${month}";

  static String m149(month) => "Th${month}";

  static String m150(date) => "Con đặt · ${date}";

  static String m151(label) => "Đã sao chép ${label}";

  static String m152(label) => "Sao chép ${label}";

  static String m153(time) => "Hết hạn sau ${time}";

  static String m154(seconds) =>
      "Chưa thấy giao dịch. App sẽ kiểm tra lại sau ${seconds} giây.";

  static String m155(date) => "liên kết từ ${date}";

  static String m156(items) => "xem ${items}";

  static String m157(loaded, total) => "Trong ${loaded}/${total} khóa đã tải: ";

  static String m158(name) =>
      "${name} hiện chưa đăng ký theo dõi khóa học nào.";

  static String m159(loaded, total) =>
      "Đang hiển thị ${loaded}/${total} khóa học.";

  static String m160(studying, completed) =>
      "${studying} đang học · ${completed} hoàn thành";

  static String m161(name) => "Chưa có gợi ý khóa học cho ${name}";

  static String m162(count) => "${count} bài học";

  static String m163(hours, minutes) => "${hours} giờ ${minutes} phút";

  static String m164(minutes) => "${minutes} phút";

  static String m165(name) =>
      "${name} không còn trong buổi học này nên bản ghi không mở được.";

  static String m166(part) => "Phần ${part}";

  static String m167(name, homework) =>
      "${name} ơi, con nhớ hoàn thành ${homework} nhé!";

  static String m168(weekday, date) => "${weekday} ${date}";

  static String m169(rate) => "Chuyên cần ${rate}%";

  static String m170(subject) => "Chuyên đề: ${subject}";

  static String m171(name) => "Nhắn ${name}";

  static String m172(name, subject, time, date, room, teacher) =>
      "Lịch học của ${name}:\n• Môn: ${subject}\n• Giờ: ${time} ngày ${date}\n• Phòng: ${room}\n• Giáo viên: ${teacher}";

  static String m173(name) =>
      "Bạn sẽ không còn theo dõi lịch học, tiến độ và học phí của ${name}. Muốn liên kết lại cần gửi yêu cầu mới và con xác nhận.";

  static String m174(title) => "Xoá \"${title}\"?";

  static String m175(value) => "nhắc trước ${value}";

  static String m176(count) => "${count} ngày";

  static String m177(count) => "${count} giờ";

  static String m178(count) => "${count} phút";

  static String m179(seconds) => "Gửi lại sau ${seconds}";

  static String m180(title) => "Mở: ${title}";

  static String m181(start, end) => "${start} – ${end}";

  static String m182(time) => "Đã check-in ${time}";

  static String m183(reason) => "Không tải được cài đặt thông báo. ${reason}";

  static String m184(session) =>
      "${session}. Giảng viên sẽ không thấy đơn này nữa.";

  static String m185(max) => "Lý do tối đa ${max} ký tự";

  static String m186(name) => "Phụ huynh (${name})";

  static String m187(count) => "${count} huy hiệu";

  static String m188(count) => "${count} huy hiệu đã mở khóa";

  static String m189(number) => "Bài ${number}";

  static String m190(level) => "Cấp ${level}";

  static String m191(level) => "Cấp độ ${level}";

  static String m192(percent, level) =>
      "Đã hoàn thành ${percent}% cấp ${level}";

  static String m193(level) => "Tiến độ lên cấp ${level}";

  static String m194(hours) => "${hours} giờ";

  static String m195(count) => "${count} bài";

  static String m196(count) => "${count} ngày";

  static String m197(count) => "Chuỗi học ${count} ngày";

  static String m198(minutes) => "Tổng thời gian học: ${minutes} phút";

  static String m199(xp) => "${xp} XP tích lũy";

  static String m200(xp) => "${xp} XP";

  static String m201(name) => "Đã nhắn ${name}";

  static String m202(title) => "Đang hỏi về: ${title}";

  static String m203(seconds) =>
      "Bạn gửi quá nhanh. Thử lại sau ${seconds} giây.";

  static String m204(count) => "${count} khóa học";

  static String m205(count) => "Tất cả (${count})";

  static String m206(count) => "Đã hoàn thành (${count})";

  static String m207(count) => "Đang học (${count})";

  static String m208(count) => "Còn ${count} ngày";

  static String m209(date) => "Hạn nộp: ${date}";

  static String m210(score, max) => "Điểm ${score}/${max}";

  static String m211(time) => "Đã nộp trên web lúc ${time}";

  static String m212(label, count) => "${label} (${count})";

  static String m213(count) => "${count} buổi";

  static String m214(count) => "Muộn ${count} phút";

  static String m215(count) => "${count} khoá sẽ bị bỏ khỏi giỏ.";

  static String m216(count) => "Chọn lớp cho ${count} khoá";

  static String m217(count) => "Giỏ hàng (${count})";

  static String m218(count) => "Giỏ hàng, ${count} khoá";

  static String m219(count) => "Tổng ${count} khoá";

  static String m220(date) => "Ngày cấp: ${date}";

  static String m221(name) => "Giảng viên: ${name}";

  static String m222(count) => "${count} chứng chỉ đã cấp";

  static String m223(name) => "Lớp ${name}";

  static String m224(amount) => "Đã áp dụng: giảm ${amount}";

  static String m225(amount) => "Đơn tối thiểu ${amount}";

  static String m226(date) => "từ ${date}";

  static String m227(count) => "Còn ${count} chỗ";

  static String m228(course, count) => "${course} · ${count} lớp đang mở";

  static String m229(time) => "Đã nộp lúc ${time}";

  static String m230(time) => "Tự lưu ${time}";

  static String m231(time) => "Hạn ${time}";

  static String m232(seconds) =>
      "Chạm giới hạn chạy, thử lại sau ${seconds} giây.";

  static String m233(time) => "Lần nộp ${time}";

  static String m234(percent) => "trễ −${percent}%";

  static String m235(passed, total) => "${passed}/${total} test";

  static String m236(key) => "Chèn ${key}";

  static String m237(language) => "Bài này không còn cho ngôn ngữ ${language}.";

  static String m238(percent) => "Nộp trễ −${percent}%";

  static String m239(time, memory) => "Giới hạn ${time} giây · ${memory} MB";

  static String m240(ms) => "${ms} ms";

  static String m241(score) => "${score} điểm";

  static String m242(language, time) => "${language} · nộp lúc ${time}";

  static String m243(time, count) =>
      "Còn ${time} và ${count} đề chưa nộp. Sau khi kết thúc không nộp thêm được.";

  static String m244(time) =>
      "Còn ${time}. Sau khi kết thúc không nộp thêm được.";

  static String m245(difficulty, points, time, memory) =>
      "${difficulty} · ${points} điểm · ${time} s · ${memory} MB";

  static String m246(n) => "Mẫu ${n}";

  static String m247(passed, total) => "Chạy thử · ${passed}/${total} mẫu đúng";

  static String m248(n) => "Test ${n}";

  static String m249(amount) => "+${amount} xu thưởng";

  static String m250(percent) => "−${percent}%";

  static String m251(amount, name) => "Tặng ${amount} xu cho ${name}?";

  static String m252(name) => "${name} đã nhận được xu.";

  static String m253(amount) => "Đã tặng ${amount} xu";

  static String m254(balance) => "Không đủ xu, số dư ${balance} xu";

  static String m255(balance, left) =>
      "Số dư ${balance} xu · còn lại sau khi tặng ${left} xu";

  static String m256(amount) => "Tặng ${amount} xu";

  static String m257(coins, bonus) => "${coins} + ${bonus} xu";

  static String m258(amount) => "Số dư: ${amount} xu";

  static String m259(title, amount) => "Đổi ${title} với ${amount} xu?";

  static String m260(amount) => "${amount} xu";

  static String m261(date) => "Hôm nay · ${date}";

  static String m262(answered, total) => "Đã trả lời ${answered}/${total} câu";

  static String m263(time) => "Đáp án công bố lúc ${time}.";

  static String m264(number) => "Chứng nhận số ${number}";

  static String m265(code) => "Mã: ${code}";

  static String m266(date) => "Ngày cấp: ${date}";

  static String m267(percent) => "Chứng nhận cho bài đạt từ ${percent}";

  static String m268(number) => "Số chứng nhận: ${number}";

  static String m269(rank) => "Đạt hạng ${rank}";

  static String m270(title) => "Khoá học: ${title}";

  static String m271(minutes) => "${minutes} phút";

  static String m272(time) => "Kết thúc: ${time}";

  static String m273(reason) => "Không đăng ký được: ${reason}";

  static String m274(name) => "Xem hồ sơ của ${name}";

  static String m275(count) => "${count} người tham gia";

  static String m276(count, max) => "${count}/${max} người tham gia";

  static String m277(points) => "${points} điểm";

  static String m278(rank) => "Hạng ${rank}";

  static String m279(from, to) => "Hạng ${from}–${to}";

  static String m280(name) => "Phiếu giảm giá: ${name}";

  static String m281(count) => "${count} câu hỏi";

  static String m282(index) => "Câu ${index}";

  static String m283(time) => "Bạn đã đăng ký. Cuộc thi bắt đầu lúc ${time}.";

  static String m284(answers) => "Đáp án chấp nhận: ${answers}";

  static String m285(text) => "Giải thích: ${text}";

  static String m286(answer) => "Bạn trả lời: ${answer}";

  static String m287(score, total) => "Điểm máy chủ chấm: ${score}/${total}";

  static String m288(time) => "Bắt đầu: ${time}";

  static String m289(answered, total) =>
      "Bạn đã trả lời ${answered}/${total} câu. Sau khi nộp không thể sửa.";

  static String m290(reason) =>
      "Nộp bài chưa thành công, đáp án vẫn được giữ. ${reason}";

  static String m291(time) => "Nộp lúc ${time}";

  static String m292(date) => "đến ${date}";

  static String m293(category, instructor) => "${category} • ${instructor}";

  static String m294(lessons, sections) =>
      "${sections} buổi • ${lessons} bài học";

  static String m295(count, label) =>
      "${Intl.plural(count, other: '${label} học viên')}";

  static String m296(count) => "Bình luận (${count})";

  static String m297(count) => "${count} bình luận";

  static String m298(max) => "Tiêu đề tối đa ${max} ký tự";

  static String m299(min) => "Tiêu đề cần ít nhất ${min} ký tự";

  static String m300(late, early) => "${late} phút / ${early} phút";

  static String m301(count) => "${count} phút";

  static String m302(active, total) => "${active}/${total} phút";

  static String m303(index) => "BÀI ${index}";

  static String m304(count) => "Danh sách bài tập (${count})";

  static String m305(completed, total) => "${completed}/${total} bài đã đạt";

  static String m306(points) => "${points}đ";

  static String m307(minutes) => "${minutes}p";

  static String m308(date) => "Được duyệt đến ${date}";

  static String m309(date) => "Hạn hiện tại: ${date}";

  static String m310(until, sent) => "Xin đến ${until} · gửi lúc ${sent}";

  static String m311(note) => "\"${note}\" · Bạn có thể gửi lại.";

  static String m312(date) =>
      "Ngày sinh phụ huynh khai cho bạn: ${date}. Khi xác nhận, ngày này thay ngày sinh trong hồ sơ của bạn; nếu sai, hãy từ chối.";

  static String m313(name) =>
      "Bạn có chắc muốn hủy liên kết với ${name}? Phụ huynh sẽ không thể theo dõi tiến độ học tập của bạn nữa.";

  static String m314(name) =>
      "${name} sẽ bị xoá khỏi danh sách bạn bè, không thể gửi lời mời cho bạn và không xuất hiện khi bạn tìm kiếm.";

  static String m315(count) => "${count} ngày";

  static String m316(count) => "${count} giờ";

  static String m317(count) => "${count} phút";

  static String m318(count) => "${count} giây";

  static String m319(time) =>
      "Chưa thể gửi lời mời cho người này lúc này, vui lòng thử lại sau ${time}";

  static String m320(count) => "${count} lời mời kết bạn";

  static String m321(count) => "Nhập ít nhất ${count} ký tự để tìm học viên";

  static String m322(name) => "Bạn và ${name} sẽ không còn là bạn bè.";

  static String m323(count) => "Bạn bè (${count})";

  static String m324(count) => "Lời mời (${count})";

  static String m325(done, total) => "Hoàn thành ${done}/${total}";

  static String m326(day, month) => "Mục tiêu ngày ${day}/${month}";

  static String m327(done, total) => "Đã xong ${done}/${total}";

  static String m328(name) => "Chấm bởi ${name}";

  static String m329(score, maxScore) => "${score}/${maxScore}";

  static String m330(name) => "${name} sẽ trở thành thành viên của nhóm.";

  static String m331(name) =>
      "${name} sẽ bị xoá khỏi nhóm và không thể tham gia lại.";

  static String m332(name) =>
      "Yêu cầu tham gia nhóm \"${name}\" sẽ được rút lại. Bạn có thể gửi lại sau.";

  static String m333(name) => "Nhập \"${name}\" để xoá";

  static String m334(max) => "Tối đa ${max} người mỗi lần";

  static String m335(name, reason) => "${name}: ${reason}";

  static String m336(count) => "Mời (${count})";

  static String m337(count) => "Đã thêm ${count} người vào nhóm";

  static String m338(name) =>
      "Bạn sẽ không còn thấy tin nhắn và hoạt động của nhóm \"${name}\".";

  static String m339(count) =>
      "Nhóm đang có ${count} thành viên, không được nhỏ hơn";

  static String m340(min, max) => "Sĩ số cần từ ${min} đến ${max}";

  static String m341(count) => "${count} thành viên";

  static String m342(count, max) => "${count}/${max} thành viên";

  static String m343(min, max) => "Tên nhóm cần từ ${min} đến ${max} ký tự";

  static String m344(privacy) => "Quyền riêng tư: ${privacy}";

  static String m345(name) => "Yêu cầu của ${name} sẽ bị từ chối.";

  static String m346(name) => "${name} sẽ bị xoá khỏi nhóm và hội thoại nhóm.";

  static String m347(name) => "${name} sẽ có thể tham gia lại nhóm.";

  static String m348(role) => "Vai trò của bạn: ${role}";

  static String m349(count) => "Thông báo, ${count} chưa đọc";

  static String m350(email) =>
      "Không mở được ứng dụng email. Vui lòng gửi thư tới ${email}.";

  static String m351(count) => "Còn ${count} mục tiêu hôm nay";

  static String m352(name) => "${name} ơi, học tiếp nhé!";

  static String m353(lesson) =>
      "Tiếp tục bài ${lesson} trong khóa học đang theo dõi.";

  static String m354(time) => "Buổi học kế tiếp · ${time}";

  static String m355(count) => "Hôm nay học ${count} buổi";

  static String m356(count) => "${count} bài cần làm";

  static String m357(count) => "${count} ca học hôm nay";

  static String m358(count) => "${count} khoá học";

  static String m359(name) => "Khoá học của ${name}";

  static String m360(hours, minutes) => "${hours} giờ ${minutes} phút";

  static String m361(minutes) => "${minutes} phút";

  static String m362(count) => "${count} năm kinh nghiệm";

  static String m363(date) => "Tham gia từ ${date}";

  static String m364(count) => "${count} bài";

  static String m365(amount) => "${amount} ₫";

  static String m366(count) => "(${count} đánh giá)";

  static String m367(course) => "Khoá học: ${course}";

  static String m368(count) => "${count} học viên";

  static String m369(points) => "${points} điểm";

  static String m370(points) => "${points} điểm";

  static String m371(rank) => "Hạng ${rank}";

  static String m372(count) =>
      "Học một việc bất kỳ trước 24:00 để giữ chuỗi ${count} ngày.";

  static String m373(day) => "${day}: đã học";

  static String m374(day) => "${day}: chưa học";

  static String m375(count) =>
      "Bảo vệ chuỗi áp dụng cho chuỗi thưởng xu (hiện ${count} ngày), không áp dụng cho chuỗi ngày học ở trên.";

  static String m376(count) =>
      "Bạn nghỉ ${count} ngày rồi. Học một bài ngắn hôm nay để bắt đầu chuỗi mới nhé.";

  static String m377(count) => "Chuỗi ${count} ngày sắp đứt";

  static String m378(count) => "Dài nhất ${count}";

  static String m379(current, longest) =>
      "${current} ngày học liên tiếp, dài nhất ${longest}";

  static String m380(count) =>
      "Đã ${count} ngày bạn chưa học. Mở lại bài đang dở, chỉ cần 10 phút.";

  static String m381(activities) =>
      "Một trong các việc: ${activities}. Chỉ cần một việc trong ngày.";

  static String m382(count) => "${count} phần học";

  static String m383(percent) => "Tiến độ bài học: ${percent}%";

  static String m384(section, lesson) => "Buổi ${section} • Bài ${lesson}";

  static String m385(duration) => "Tổng thời lượng: ${duration}";

  static String m386(count) => "${count} bài học";

  static String m387(count) => "${count} bài";

  static String m388(index, title) => "Bài ${index}. ${title}";

  static String m389(count) =>
      "Bạn còn ${count} bài tập chưa hoàn thành.\n\nBạn có chắc chắn muốn chuyển sang bài tiếp theo?";

  static String m390(count) => "${count} bài học nhỏ";

  static String m391(done, total) => "${done}/${total} bài";

  static String m392(level, name) => "Cấp ${level} · ${name}";

  static String m393(max) => "Tin nhắn tối đa ${max} ký tự.";

  static String m394(count) => "${count} người khác trong phòng";

  static String m395(name) => "${name} (Bạn)";

  static String m396(count) => "${count} người trong phòng";

  static String m397(time) => "Bản ghi ${time}";

  static String m398(name) => "${name} · Màn hình";

  static String m399(count) => "${count} phút";

  static String m400(name) => "Bỏ tệp ${name}";

  static String m401(count) => "${count} thành viên";

  static String m402(name) => "${name} đang nhập…";

  static String m403(count) => "Tin nhắn, ${count} chưa đọc";

  static String m404(text) => "Bạn: ${text}";

  static String m405(time) => "Tại ${time}";

  static String m406(count, max) => "${count}/${max}";

  static String m407(count) => "${count} ngày trước";

  static String m408(count) => "Ghi chú của bạn (${count})";

  static String m409(count) => "${count} giờ trước";

  static String m410(count) => "${count} phút trước";

  static String m411(max) => "Ghi chú tối đa ${max} ký tự.";

  static String m412(count) => "${count} ngày";

  static String m413(count) => "${count} giờ";

  static String m414(count) => "${count} phút";

  static String m415(first, count) => "${first} + ${count} khoá";

  static String m416(code) => "Huỷ đơn ${code}?";

  static String m417(coins) => "Mua ${coins} xu";

  static String m418(count) => "${count} khoá";

  static String m419(code) => "Đơn ${code}";

  static String m420(time) => "Kiểm tra lại sau ${time}";

  static String m421(coins) => "Đã cộng ${coins} xu vào ví.";

  static String m422(time) => "Dùng tiếp lúc ${time}";

  static String m423(remaining, limit) => "Còn ${remaining}/${limit} lượt";

  static String m424(time) => "Làm mới lúc ${time}";

  static String m425(max) => "Tối đa ${max} ký tự";

  static String m426(section) => "Ẩn mục ${section}";

  static String m427(max) => "Đã đủ ${max} mục";

  static String m428(name) => "Xoá ${name}";

  static String m429(section) => "Hiện mục ${section}";

  static String m430(date) => "Cập nhật ${date}";

  static String m431(count) => "${count} hoạt động";

  static String m432(date) => "Ngày tham gia: ${date}";

  static String m433(progress, next) => "${progress}% tới cấp ${next}";

  static String m434(level, progress) => "${level} (${progress}%)";

  static String m435(count) => "${count} khoá học";

  static String m436(level) => "Cấp ${level}";

  static String m437(points) => "${points} điểm";

  static String m438(days) => "${days} ngày liên tiếp";

  static String m439(day, minutes) => "${day}: ${minutes} phút";

  static String m440(minutes) => "Tổng ${minutes} phút";

  static String m441(count) =>
      "${Intl.plural(count, other: 'Còn ${count} lượt')}";

  static String m442(percent) => "+${percent}% vượt chuẩn";

  static String m443(percent) => "${percent}% còn thiếu";

  static String m444(percent) => "Đạt yêu cầu (≥${percent}%)";

  static String m445(flagged) =>
      "Bạn đang có ${flagged} câu đánh dấu xem lại.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?";

  static String m446(count) =>
      "Bạn còn ${count} câu chưa trả lời.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?";

  static String m447(count, flagged) =>
      "Bạn còn ${count} câu chưa trả lời và ${flagged} câu đang đánh dấu xem lại.\n\nBạn có chắc chắn muốn nộp bài thi ngay bây giờ?";

  static String m448(current, total, answered) =>
      "Câu ${current}/${total} • Đã làm ${answered}/${total}";

  static String m449(minutes) => "${minutes} phút";

  static String m450(seconds) => "${seconds} giây";

  static String m451(time) => "hôm nay ${time}";

  static String m452(count) => "Đã ghim (${count})";

  static String m453(percent) => "Đúng ${percent}%";

  static String m454(days) => "Chuỗi ${days} ngày";

  static String m455(minutes) => "${minutes}p tối đa";

  static String m456(count) =>
      "Bạn còn ${count} lượt làm lại • Ôn lại bài giảng và thử lại để mở khóa";

  static String m457(seconds) => "${seconds}s/câu";

  static String m458(answered, total) =>
      "Danh sách câu hỏi (${answered}/${total})";

  static String m459(percent) => "Tỉ lệ đạt: ${percent}%";

  static String m460(answered, total) => "Tiến độ: ${answered}/${total} câu";

  static String m461(count) => "${count} câu";

  static String m462(index) => "Câu ${index}";

  static String m463(current, total) => "Câu ${current} / ${total}";

  static String m464(percent) => "Điểm: ${percent}%";

  static String m465(percent) => "Điểm: ${percent}% • chưa đồng bộ";

  static String m466(count) => "Nộp bài (Còn ${count} câu chưa làm)";

  static String m467(date) => "Xử lý ngày ${date}";

  static String m468(type, date) => "${type} · gửi ${date}";

  static String m469(count) => "${count} đánh giá";

  static String m470(count) => "Hữu ích (${count})";

  static String m471(count) => "${count} sao";

  static String m472(count) => "${count} hoạt động";

  static String m473(count) => "${count} ngày có lịch học";

  static String m474(month, year) => "Tháng ${month}/${year}";

  static String m475(name) => "GV: ${name}";

  static String m476(query) =>
      "Không có kết quả cho \"${query}\". Thử từ khóa khác.";

  static String m477(course) => "Thuộc ${course}";

  static String m478(count) => "${count} bài";

  static String m479(course) => "Mở bài học chứa quiz · ${course}";

  static String m480(rating) => "Học viên đánh giá: ${rating}";

  static String m481(count) => "${count} kết quả";

  static String m482(count) => "Xem tất cả ${count} bài học";

  static String m483(count) => "Xem tất cả ${count} bài trắc nghiệm";

  static String m484(lessons, minutes) => "${lessons} bài • ${minutes} phút";

  static String m485(index, title) => "Buổi ${index}: ${title}";

  static String m486(number) => "Buổi ${number}";

  static String m487(price) => "Mua 1 lượt · ${price}";

  static String m488(days) => "Chuỗi hiện tại · dài nhất ${days} ngày";

  static String m489(amount) => "Giảm ${amount}";

  static String m490(date) => "Hạn dùng: ${date}";

  static String m491(date) => "Hết hạn ${date}";

  static String m492(count) => "Còn ${count} lượt";

  static String m493(amount) => "tối đa ${amount}";

  static String m494(amount) => "Đơn từ ${amount}";

  static String m495(count) => "Đã lưu (${count})";

  static String m496(amount) => "${amount} điểm";

  static String m497(alt) => "[Hình ảnh: ${alt}]";

  static String m498(lesson, minutes) => "Bài ${lesson} · ${minutes} phút";

  static String m499(index, title) => "Bài ${index}. ${title}";

  static String m500(version, build) => "${version} (${build})";

  static String m501(earned, total) => "Đã mở khóa ${earned}/${total} huy hiệu";

  static String m502(percent) => "${percent}% hoàn thành";

  static String m503(name, date) =>
      "${name} được tính vắng có phép buổi ${date}.";

  static String m504(info) => "Chứng chỉ: ${info}";

  static String m505(reason) => "Lý do: ${reason}";

  static String m506(count, max) => "Đã nộp lại ${count}/${max} lần";

  static String m507(n) => "${n} năm";

  static String m508(date) => "Hạn nộp ${date}";

  static String m509(languages) => "Ngôn ngữ: ${languages}";

  static String m510(percent, days) =>
      "Trừ ${percent}%/ngày · tối đa ${days} ngày";

  static String m511(percent) => "Cho phép · trừ ${percent}%/ngày";

  static String m512(count) => "Xem bài nộp (${count})";

  static String m513(date) => "hạn ${date}";

  static String m514(count) => "Tất cả ${count}";

  static String m515(count) => "Đã đặt ${count} học sinh: Có mặt";

  static String m516(count) => "${count} vắng";

  static String m517(count) => "${count} phép";

  static String m518(count) => "${count} muộn";

  static String m519(count) => "${count} có mặt";

  static String m520(count) => "Ngoại lệ ${count}";

  static String m521(time) => "Chưa đến giờ điểm danh · buổi bắt đầu ${time}";

  static String m522(count) => "Còn ${count} học sinh chưa điểm";

  static String m523(name, status) => "${name}: ${status}. Chạm để đổi";

  static String m524(count) =>
      "Áp dụng cho cả ${count} học sinh. Chỉ ghi khi bạn bấm Lưu.";

  static String m525(name) => "\"${name}\" sẽ bị gỡ khỏi bài học.";

  static String m526(count) => "Tài liệu (${count})";

  static String m527(name) => "Ghi chú · ${name}";

  static String m528(error) =>
      "Chưa xác nhận lưu được. Bản sửa vẫn được giữ.\n${error}";

  static String m529(students, marked) =>
      "${students} học viên · ${marked} đã có trạng thái";

  static String m530(count) => "${count} chờ duyệt";

  static String m531(date) => "Hạn ${date}";

  static String m532(count) => "Vắng ${count}";

  static String m533(count) => "${count} vắng";

  static String m534(count) => "Cần chú ý ${count}";

  static String m535(count) => "Có phép ${count}";

  static String m536(count) => "${count} phép";

  static String m537(count) => "Muộn ${count}";

  static String m538(count) => "${count} muộn";

  static String m539(count) => "Thiếu ${count}";

  static String m540(present, total) => "${present}/${total} có mặt";

  static String m541(absent, total) => "vắng ${absent}/${total} buổi";

  static String m542(name) => "Chuyên cần · ${name}";

  static String m543(count) => "${count} học viên";

  static String m544(date) => "Ngày ghi danh: ${date}";

  static String m545(status) => "Trạng thái ghi danh: ${status}";

  static String m546(count) => "${count} cột";

  static String m547(date) => "vào lớp ${date}";

  static String m548(month) => "Th${month}";

  static String m549(time) => "Mở lúc ${time}";

  static String m550(count) => "${count} đơn";

  static String m551(name) => "Xoá ${name} khỏi lớp?";

  static String m552(className, number) => "${className} · Buổi ${number}";

  static String m553(number) => "Buổi ${number}";

  static String m554(date) => "Tham gia ${date}";

  static String m555(count) => "${count} học sinh";

  static String m556(role) => "${role} · bạn";

  static String m557(workplace) =>
      "Bạn chưa có lớp có quyền truy cập tại ${workplace}.";

  static String m558(workplace) =>
      "Bạn chưa có lớp được phân công tại ${workplace}.";

  static String m559(name) => "Phụ huynh · ${name}";

  static String m560(type) => "Thêm ${type}";

  static String m561(type) => "Sửa ${type}";

  static String m562(time) => "Kết thúc: ${time}";

  static String m563(questions, minutes) =>
      "${questions} câu · ${minutes} phút";

  static String m564(title, count) => "${title} (${count} câu)";

  static String m565(reason) => "Lý do cần sửa: ${reason}";

  static String m566(score) => "${score} điểm";

  static String m567(time) => "Bắt đầu: ${time}";

  static String m568(status, count) => "${status} · ${count} thí sinh";

  static String m569(lessons) => "Các bài chưa có nội dung:\n${lessons}";

  static String m570(count) => "${count} bài học";

  static String m571(count) => "${count} học viên";

  static String m572(page, total) => "Trang ${page} · ${total} khóa";

  static String m573(count) => "${count} khóa học · Cá nhân";

  static String m574(error) => "Không xóa được: ${error}";

  static String m575(author, count) => "${author} · ${count} trả lời";

  static String m576(place) => "Giáo viên · ${place}";

  static String m577(amount) => "Tối thiểu rút ${amount}";

  static String m578(amount) => "Mức rút tối thiểu: ${amount}";

  static String m579(date) => "Gửi ${date}";

  static String m580(amount) => "Rút ${amount}";

  static String m581(page, total) => "Trang ${page} · ${total} học viên";

  static String m582(progress, date) =>
      "Tiến độ ${progress}%\nĐăng ký: ${date}";

  static String m583(field) =>
      "Trường \"${field}\" chưa hợp lệ. Vui lòng kiểm tra rồi thử lại.";

  static String m584(count) => "Đã báo ${count} phụ huynh";

  static String m585(score) => "${score} điểm";

  static String m586(count) => "Xem tất cả ${count}";

  static String m587(index) => "Xóa testcase ${index}";

  static String m588(languages, seconds, memory) =>
      "${languages} · ${seconds} giây/testcase · ${memory} MB";

  static String m589(title) => "Xoá \"${title}\"?";

  static String m590(number) => "Sửa test ${number}";

  static String m591(count) => "${count} lượt nộp · mới nhất trước";

  static String m592(name) => "Lượt nộp · ${name}";

  static String m593(passed, total) => "${passed}/${total} test";

  static String m594(min, max) => "Nhập số nguyên từ ${min} đến ${max} MB";

  static String m595(index, visibility) => "Testcase ${index} · ${visibility}";

  static String m596(min, max) => "Nhập số nguyên từ ${min} đến ${max} giây";

  static String m597(field) => "${field} không hợp lệ.";

  static String m598(date) => "Đã chốt: ${date}";

  static String m599(value) =>
      "Điểm trung bình có trọng số: ${value} (tự tính, không sửa được)";

  static String m600(value) => "TB ${value}";

  static String m601(value) => "GPA ${value}";

  static String m602(value) => "Đã sửa tay · tự tính là ${value}";

  static String m603(rank) => "Hạng ${rank}";

  static String m604(field) => "Vui lòng nhập ${field}";

  static String m605(created, skipped) =>
      "Đã tạo ${created} buổi; bỏ qua ${skipped} buổi";

  static String m606(name) => "Thao tác cột ${name}";

  static String m607(name) =>
      "Xóa cấu hình cột “${name}”? Điểm đã lưu của học viên vẫn được giữ. Thao tác này không xóa các điểm hoặc tính lại tổng kết.";

  static String m608(name, max, weight) =>
      "${name} · /${max} · trọng số ${weight}";

  static String m609(type, weight) => "${type} · hệ số ${weight}";

  static String m610(max, weight) => "Thang điểm ${max} · Trọng số ${weight}";

  static String m611(count) => "${count} cột chưa nhập đủ điểm.";

  static String m612(name, max) => "${name} · tối đa ${max}";

  static String m613(feedback, weight, gradedBy, gradedAt) =>
      "${feedback}\nTrọng số ${weight} · ${gradedBy} · ${gradedAt}";

  static String m614(time) => "${time} · không sửa được";

  static String m615(max) => "Tối đa ${max}";

  static String m616(count) => "Lưu điểm (${count} lỗi)";

  static String m617(count) => "Lưu ${count} điểm mới";

  static String m618(count) => "${count} điểm đã lưu";

  static String m619(id, error) => "Học viên ${id}: ${error}";

  static String m620(types) => "Loại hợp lệ: ${types}";

  static String m621(weight) => "hệ số ${weight}";

  static String m622(count) => "${count} đơn xin vắng";

  static String m623(name) => "Điểm danh ${name}";

  static String m624(count) => "${count} đã hoàn thành";

  static String m625(name) => "Chào ${name}";

  static String m626(count) => "${count} buổi dạy";

  static String m627(time) => "Buổi ${time} đã xong";

  static String m628(count) => "Hôm nay dạy ${count} buổi";

  static String m629(date) => "Hạn ${date}";

  static String m630(value) => "TB có trọng số ${value}";

  static String m631(date) => "vào lớp ${date}";

  static String m632(date) => "lần học cuối ${date}";

  static String m633(attendance, submission, score) =>
      "chuyên cần ${attendance} · nộp bài ${submission} · TB ${score}";

  static String m634(number) => "Buổi ${number}";

  static String m635(count) => "Cần chú ý (${count})";

  static String m636(month) => "Th${month}";

  static String m637(name) => "Người dạy thay: ${name}";

  static String m638(note) => "Phản hồi: ${note}";

  static String m639(name) => "dạy thay: ${name}";

  static String m640(time) => "Duyệt lúc ${time}";

  static String m641(reason, name) => "${reason} · dạy thay: ${name}";

  static String m642(count) => "Cần duyệt (${count})";

  static String m643(minutes) => "${minutes} phút";

  static String m644(error) =>
      "Không bật được thiết bị. Kiểm tra quyền camera/micro. ${error}";

  static String m645(name) => "Buổi live · ${name}";

  static String m646(time) => "Đang ghi hình · ${time}";

  static String m647(name) => "\"${name}\" sẽ bị gỡ khỏi buổi học.";

  static String m648(n) => "Phần ${n}";

  static String m649(time) => "Lịch hẹn: ${time}";

  static String m650(count) => "${count} lần nộp";

  static String m651(count) => "Đã tạo bản nháp, sao chép ${count} test case";

  static String m652(count) => "Chờ duyệt (${count})";

  static String m653(name, date) => "${name} · đến ${date}";

  static String m654(date) => "gửi ${date}";

  static String m655(name) => "${name} xin gia hạn";

  static String m656(date) => "Đã gia hạn đến ${date}";

  static String m657(date) => "Được gia hạn đến ${date}";

  static String m658(date) => "Xin gia hạn đến ${date} · chờ duyệt";

  static String m659(count) => "Chốt ${count} bài";

  static String m660(count) => "Chốt điểm ${count} bài";

  static String m661(count) => "Đã chốt ${count} bài";

  static String m662(count) => "Chưa nộp (${count})";

  static String m663(value) => "Nhiều lỗi biên dịch (${value}%).";

  static String m664(number, value) =>
      "Test ${number} trượt ở ${value}% lần chạy.";

  static String m665(value) => "Tỉ lệ đạt hết test thấp (${value}%).";

  static String m666(count) =>
      "${count} điểm đã chốt không tự cập nhật, hãy xem lại.";

  static String m667(count) => "Đã xếp ${count} bài để chấm lại";

  static String m668(time) => "Nhắc lại được sau ${time}";

  static String m669(count) => "Nhắc ${count} HS";

  static String m670(count, time) =>
      "${count} học viên vừa được nhắc, nhắc lại được sau ${time}";

  static String m671(date) => "đã nhắc ${date}";

  static String m672(count) => "Đã nhắc ${count} học viên";

  static String m673(date) => "nộp ${date}";

  static String m674(failed, run) => "Sai ở ${failed}/${run} lần chạy";

  static String m675(number) => "Test ${number}";

  static String m676(passed, total) => "${passed}/${total} test";

  static String m677(count) => "Cho 0 điểm ${count} học viên?";

  static String m678(count) => "Đã cho 0 điểm ${count} học viên";

  static String m679(name) =>
      "Xóa “${name}” cùng toàn bộ nội dung bên trong. Thao tác không thể hoàn tác.";

  static String m680(name) =>
      "Xóa “${name}” cùng toàn bộ bài học và nội dung bên trong. Thao tác không thể hoàn tác.";

  static String m681(sections, lessons) =>
      "${sections} chương · ${lessons} bài học";

  static String m682(page) => "Trang ${page}";

  static String m683(page) => "Trang ${page}";

  static String m684(page, total) => "Trang ${page} / ${total}";

  static String m685(rating, count) => "${rating} ★ · ${count} học viên";

  static String m686(n) => "${n} năm kinh nghiệm";

  static String m687(index) => "Đáp án ${index}";

  static String m688(index) => "Xóa đáp án ${index}";

  static String m689(text) => "Giải thích: ${text}";

  static String m690(count) =>
      "Quiz sẽ bị gỡ khỏi các bài học đang dùng và ${count} lượt làm của học viên không xem lại được nữa.";

  static String m691(title) => "Xoá \"${title}\"?";

  static String m692(points, type) => "${points} điểm · ${type}";

  static String m693(pass, attempts) =>
      "Đạt: ${pass}% · Tối đa ${attempts} lượt";

  static String m694(offsets) => "Trước ${offsets}";

  static String m695(count) => "${count} ngày";

  static String m696(count) => "${count} giờ";

  static String m697(count) => "${count} phút";

  static String m698(count) => "${count} câu hỏi";

  static String m699(reason) => "Lý do từ chối: ${reason}";

  static String m700(name, className) =>
      "${name} sẽ chuyển thành trợ giảng của lớp ${className}.";

  static String m701(className) =>
      "Giáo viên này sẽ thành giáo viên chính của lớp ${className}.";

  static String m702(name) => "Đặt ${name} làm giáo viên chính?";

  static String m703(name) => "${name} sẽ thành trợ giảng";

  static String m704(message) => "${message} · Thử lại";

  static String m705(error) => "Chưa lưu được. ${error}";

  static String m706(room) => "Phòng ${room}";

  static String m707(n) => "Buổi ${n}";

  static String m708(count, date) => "${count} buổi dạy · ${date}";

  static String m709(error) => "Chưa lưu được. ${error}";

  static String m710(count) => "${count} buổi";

  static String m711(max) => "Điểm phải từ 0 đến ${max}.";

  static String m712(reason) => "Lý do hủy: ${reason}";

  static String m713(room) => "Phòng: ${room}";

  static String m714(error) => "Chưa cập nhật được: ${error}";

  static String m715(count) => "${count} giờ";

  static String m716(count) => "${count} phút";

  static String m717(start, end) =>
      "Từ ${start} đến ${end} hôm nay. Học viên nhận thông báo phòng đã mở.";

  static String m718(pct) => "${pct}% đúng lần đầu";

  static String m719(n) => "${n} lượt trả lời";

  static String m720(n) => "Câu ${n}";

  static String m721(pct) => "${pct}% sai";

  static String m722(count) => "lần ${count}";

  static String m723(count) => "${count} lần nộp";

  static String m724(score) => "cao nhất ${score}";

  static String m725(verdict, score, time, memory) =>
      "Kết quả: ${verdict}\nĐiểm: ${score}\nThời gian: ${time} · Bộ nhớ: ${memory}";

  static String m726(count, date, language) =>
      "Lần ${count} · ${date} · ${language}";

  static String m727(count) =>
      "Mỗi dòng là một học sinh, hiện lần nộp mới nhất. ${count} học sinh đã nộp.";

  static String m728(submitted, total) =>
      "Mỗi dòng là một học sinh, hiện lần nộp mới nhất. ${submitted}/${total} học sinh đã nộp.";

  static String m729(language, passed, total, createdAt) =>
      "${language} · ${passed}/${total} testcase\n${createdAt}";

  static String m730(count) => "Đã chọn ${count} tag";

  static String m731(input, output) => "Input: ${input}\nOutput: ${output}";

  static String m732(number) => "Testcase ${number}";

  static String m733(count) => "Từ ${count} buổi";

  static String m734(days) => "${days} ngày";

  static String m735(min, max) => "Giá trị phải trong khoảng ${min}–${max}.";

  static String m736(count) => "Từ ${count} bài";

  static String m737(min, max) => "Từ ${min} đến ${max}";

  static String m738(percent, window) =>
      "${percent}% trong ${window} bài gần nhất";

  static String m739(count) => "${count} bài chờ chốt";

  static String m740(date) => "hạn ${date}";

  static String m741(reason) => "Lý do: ${reason}";

  static String m742(name, assignment, date) =>
      "${name} xin gia hạn bài ${assignment} tới ${date}.";

  static String m743(name, date) => "${name} xin tới ${date}";

  static String m744(count) => "Đã chốt điểm ${count} học viên";

  static String m745(count) => "${count} giữ điểm đã nhập tay";

  static String m746(count) => "Sẽ chốt điểm ${count} học viên";

  static String m747(count) =>
      "${count} bỏ qua (cần chấm tay, chưa chấm xong, chưa đạt hoặc đã chốt)";

  static String m748(count) => "${count} lỗi chấm";

  static String m749(count) => "${count} cần chấm tay";

  static String m750(count) => "${count} chưa nộp";

  static String m751(count) => "Còn ${count} mục khác";

  static String m752(count) => "Đã đưa ${count} bài vào chấm lại.";

  static String m753(count) =>
      "${count} điểm đã chốt không tự đổi, hãy xem lại.";

  static String m754(count) => "Đã nhắc ${count} học viên";

  static String m755(count) => "${count} bỏ qua vì vừa được nhắc";

  static String m756(date) => "hẹn giao ${date}";

  static String m757(count) => "${count} bài chờ chấm quá lâu";

  static String m758(submitted, total) => "${submitted}/${total} đã nộp";

  static String m759(count) => "${count} chờ chốt điểm";

  static String m760(count) => "${count} gia hạn chờ duyệt";

  static String m761(count) => "${count} bài quá hạn";

  static String m762(count) => "${count} bài treo chấm";

  static String m763(percent) => "${percent}% đã tải";

  static String m764(percent) => "Tải dở ${percent}%";

  static String m765(amount) => "Huỷ yêu cầu rút ${amount}?";

  static String m766(error) => "Không huỷ được: ${error}";

  static String m767(digits) => "Số tài khoản: ••••${digits}";

  static String m768(value) => "Số tiền: ${value}";

  static String m769(value) => "Ngân hàng: ${value}";

  static String m770(value) => "Người mua: ${value}";

  static String m771(value) => "Khóa học: ${value}";

  static String m772(value) => "Chủ tài khoản: ${value}";

  static String m773(value) => "Đơn hàng: ${value}";

  static String m774(value) => "Lý do từ chối: ${value}";

  static String m775(value) => "Trạng thái: ${value}";

  static String m776(value) => "Thời gian: ${value}";

  static String m777(value) => "Mã chuyển khoản: ${value}";

  static String m778(amount) => "trả phí ${amount}";

  static String m779(amount) => "phí ${amount}";

  static String m780(order, date) => "Đơn ${order} · ${date}";

  static String m781(count) => "Đơn chờ (${count})";

  static String m782(bank) => "Rút về ${bank}";

  static String m783(number) => "Thứ ${number}";

  static String m784(amount, bank, account, holder) =>
      "Rút ${amount} về ${bank} · ${account}\nChủ tài khoản: ${holder}?";

  static String m785(error) => "Chưa chuyển được nơi làm việc. ${error}";

  static String m786(label) => "Nơi làm việc · ${label}";

  static String m787(provider) => "Hủy liên kết ${provider}";

  static String m788(provider) =>
      "Bạn sẽ không thể đăng nhập bằng ${provider} sau khi hủy liên kết. Bạn có chắc chắn?";

  static String m789(provider) => "Đã hủy liên kết ${provider}";

  static String m790(version) => "Phiên bản ${version}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutMascotCredit": MessageLookupByLibrary.simpleMessage(
      "Linh vật cú Owly do charmotion thiết kế (rive.app), dùng theo giấy phép CC BY 4.0.",
    ),
    "aboutSettingsItem": MessageLookupByLibrary.simpleMessage("Thông tin"),
    "aboutYourself": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu bản thân",
    ),
    "aboutYourselfHint": MessageLookupByLibrary.simpleMessage(
      "Viết vài dòng về bạn...",
    ),
    "absenceWarningClassRate": m0,
    "absenceWarningConsecutive": m1,
    "absenceWarningFooter": MessageLookupByLibrary.simpleMessage(
      "Đơn vẫn gửi được, giảng viên sẽ thấy các số này.",
    ),
    "absenceWarningMonthly": m2,
    "absenceWarningTitleChild": m3,
    "absenceWarningTitleChildGeneric": MessageLookupByLibrary.simpleMessage(
      "Con vắng khá nhiều",
    ),
    "absenceWarningTitleSelf": MessageLookupByLibrary.simpleMessage(
      "Bạn vắng khá nhiều",
    ),
    "accountCommunityCertHint": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra mã chứng chỉ",
    ),
    "accountCommunityForumHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi đáp, thảo luận",
    ),
    "accountCommunityFriendsHint": MessageLookupByLibrary.simpleMessage(
      "Bạn bè và lời mời kết bạn",
    ),
    "accountCommunityGroupsHint": MessageLookupByLibrary.simpleMessage(
      "Nhóm học cùng bạn bè",
    ),
    "accountDeleteConfirmAction": MessageLookupByLibrary.simpleMessage("Xoá"),
    "accountDeleteConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Bạn không tự khôi phục được tài khoản này.",
    ),
    "accountDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá tài khoản ngay?",
    ),
    "accountDeleteEffectContent": MessageLookupByLibrary.simpleMessage(
      "Khoá học đã mua, xu và chứng chỉ không còn truy cập được.",
    ),
    "accountDeleteEffectDisabled": MessageLookupByLibrary.simpleMessage(
      "Tài khoản bị vô hiệu hoá, không đăng nhập lại được.",
    ),
    "accountDeleteEffectSignedOut": MessageLookupByLibrary.simpleMessage(
      "Bạn bị đăng xuất khỏi mọi thiết bị.",
    ),
    "accountDeleteEffectTeacherBalance": MessageLookupByLibrary.simpleMessage(
      "Giảng viên cần rút hết số dư ví và chờ yêu cầu rút hoàn tất trước khi xoá.",
    ),
    "accountDeleteEffectsTitle": MessageLookupByLibrary.simpleMessage(
      "Điều sẽ xảy ra",
    ),
    "accountDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa xoá được tài khoản. Vui lòng thử lại.",
    ),
    "accountDeleteHasBalance": MessageLookupByLibrary.simpleMessage(
      "Ví còn số dư hoặc yêu cầu rút tiền đang xử lý. Rút hết trước khi xoá.",
    ),
    "accountDeleteHeading": MessageLookupByLibrary.simpleMessage(
      "Xoá tài khoản vĩnh viễn",
    ),
    "accountDeleteKeep": MessageLookupByLibrary.simpleMessage("Giữ tài khoản"),
    "accountDeleteOtpExpired": MessageLookupByLibrary.simpleMessage(
      "Mã đã hết hạn hoặc chưa được gửi. Hãy lấy mã mới.",
    ),
    "accountDeleteOtpHint": MessageLookupByLibrary.simpleMessage(
      "Tài khoản đăng nhập bằng Google/Facebook chưa có mật khẩu. Gửi mã xác nhận tới email rồi nhập mã 6 số.",
    ),
    "accountDeleteOtpInvalid": MessageLookupByLibrary.simpleMessage(
      "Mã xác nhận không đúng",
    ),
    "accountDeleteOtpLabel": MessageLookupByLibrary.simpleMessage(
      "Mã xác nhận 6 số",
    ),
    "accountDeleteOtpRateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn đã xin mã quá nhiều lần. Thử lại sau ít phút.",
    ),
    "accountDeleteOtpResend": MessageLookupByLibrary.simpleMessage(
      "Gửi lại mã",
    ),
    "accountDeleteOtpSend": MessageLookupByLibrary.simpleMessage("Gửi mã"),
    "accountDeleteOtpSent": m4,
    "accountDeleteOtpTooManyAttempts": MessageLookupByLibrary.simpleMessage(
      "Nhập sai quá nhiều lần. Hãy lấy mã mới.",
    ),
    "accountDeleteOtpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi được mã xác nhận, vui lòng thử lại sau.",
    ),
    "accountDeletePasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Nhập mật khẩu để xác nhận",
    ),
    "accountDeleteRowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Vô hiệu hoá vĩnh viễn tài khoản",
    ),
    "accountDeleteSubmit": MessageLookupByLibrary.simpleMessage(
      "Xoá vĩnh viễn",
    ),
    "accountDeleteUseOtp": MessageLookupByLibrary.simpleMessage(
      "Tài khoản chưa có mật khẩu: hãy xác nhận bằng mã gửi qua email.",
    ),
    "accountDeleteUsePassword": MessageLookupByLibrary.simpleMessage(
      "Tài khoản có mật khẩu: hãy xác nhận xoá bằng mật khẩu.",
    ),
    "accountDeleteWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu không đúng",
    ),
    "accountId": m5,
    "accountInfo": MessageLookupByLibrary.simpleMessage("Thông tin tài khoản"),
    "accountLabel": MessageLookupByLibrary.simpleMessage("Tài khoản"),
    "accountPasswordHide": MessageLookupByLibrary.simpleMessage("Ẩn mật khẩu"),
    "accountPasswordShow": MessageLookupByLibrary.simpleMessage(
      "Hiện mật khẩu",
    ),
    "accountRetryRoles": MessageLookupByLibrary.simpleMessage(
      "Thử lại vai trò",
    ),
    "achievement": MessageLookupByLibrary.simpleMessage("Thành tích"),
    "achievementTitle": MessageLookupByLibrary.simpleMessage("Thành tích"),
    "achievements": MessageLookupByLibrary.simpleMessage("Thành tựu nổi bật"),
    "activityHistory": MessageLookupByLibrary.simpleMessage(
      "Lịch sử hoạt động",
    ),
    "activityHistoryHint": MessageLookupByLibrary.simpleMessage(
      "Xem tất cả các hành động liên quan đến tài khoản",
    ),
    "add": MessageLookupByLibrary.simpleMessage("Thêm"),
    "addButton": MessageLookupByLibrary.simpleMessage("Thêm"),
    "addEducation": MessageLookupByLibrary.simpleMessage("Thêm học vấn"),
    "addExperience": MessageLookupByLibrary.simpleMessage("Thêm kinh nghiệm"),
    "addItem": MessageLookupByLibrary.simpleMessage("Thêm mục"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Thêm hồ sơ"),
    "addProject": MessageLookupByLibrary.simpleMessage("Thêm dự án"),
    "addRoleError": MessageLookupByLibrary.simpleMessage(
      "Lỗi: Không thể thêm vai trò",
    ),
    "addRoleSuccess": m6,
    "addSkill": MessageLookupByLibrary.simpleMessage("Thêm kỹ năng"),
    "addToLinkedIn": MessageLookupByLibrary.simpleMessage("Thêm vào\nLinkedIn"),
    "advanced": MessageLookupByLibrary.simpleMessage("Nâng cao"),
    "agreeToTerms": MessageLookupByLibrary.simpleMessage("Tôi đồng ý với"),
    "all": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "allBadges": MessageLookupByLibrary.simpleMessage("Tất cả huy hiệu"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Đã có tài khoản?",
    ),
    "and": MessageLookupByLibrary.simpleMessage("và"),
    "appErrorMessage": MessageLookupByLibrary.simpleMessage(
      "Không hiển thị được phần này. Vui lòng quay lại và thử lại.",
    ),
    "appErrorTitle": MessageLookupByLibrary.simpleMessage("Đã có lỗi xảy ra"),
    "appTitle": MessageLookupByLibrary.simpleMessage("ForteX"),
    "appearanceTitle": MessageLookupByLibrary.simpleMessage("Giao diện"),
    "apply": MessageLookupByLibrary.simpleMessage("Áp dụng"),
    "authAddProfileAllRolesMessage": MessageLookupByLibrary.simpleMessage(
      "Không có vai trò nào khác để thêm vào tài khoản của bạn",
    ),
    "authAddProfileAllRolesTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn đã có tất cả vai trò",
    ),
    "authAddProfileAvailableSection": MessageLookupByLibrary.simpleMessage(
      "CÁC VAI TRÒ CÓ SẴN",
    ),
    "authAddProfileExistingSection": MessageLookupByLibrary.simpleMessage(
      "VAI TRÒ ĐÃ CÓ",
    ),
    "authAddProfileHeaderSubtitle": MessageLookupByLibrary.simpleMessage(
      "Vai trò mới sẽ được thêm vào tài khoản của bạn",
    ),
    "authAddProfileHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Chọn vai trò muốn thêm",
    ),
    "authAddProfileLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải dữ liệu. Vui lòng thử lại.",
    ),
    "authCapDefaultAccess": MessageLookupByLibrary.simpleMessage(
      "Quyền truy cập phù hợp",
    ),
    "authCapDefaultWorkspace": MessageLookupByLibrary.simpleMessage(
      "Không gian làm việc riêng",
    ),
    "authCapOrgClasses": MessageLookupByLibrary.simpleMessage(
      "Quản lý khoá học, lớp và lịch",
    ),
    "authCapOrgContracts": MessageLookupByLibrary.simpleMessage(
      "Hợp đồng và bảng công",
    ),
    "authCapOrgFinance": MessageLookupByLibrary.simpleMessage(
      "Theo dõi tài chính, phí sàn",
    ),
    "authCapOrgManage": MessageLookupByLibrary.simpleMessage("Quản lý tổ chức"),
    "authCapOrgReports": MessageLookupByLibrary.simpleMessage(
      "Báo cáo và thống kê",
    ),
    "authCapOrgStaff": MessageLookupByLibrary.simpleMessage("Quản lý nhân sự"),
    "authCapOrgStudents": MessageLookupByLibrary.simpleMessage(
      "Quản lý học viên, duyệt nghỉ",
    ),
    "authCapParentProgress": MessageLookupByLibrary.simpleMessage(
      "Theo dõi tiến độ học tập",
    ),
    "authCapParentReports": MessageLookupByLibrary.simpleMessage(
      "Nhận thông báo, báo cáo",
    ),
    "authCapParentTeachers": MessageLookupByLibrary.simpleMessage(
      "Kết nối với giáo viên",
    ),
    "authCapStudentAnywhere": MessageLookupByLibrary.simpleMessage(
      "Học tập mọi lúc mọi nơi",
    ),
    "authCapStudentProgress": MessageLookupByLibrary.simpleMessage(
      "Theo dõi tiến độ cá nhân",
    ),
    "authCapStudentTests": MessageLookupByLibrary.simpleMessage(
      "Làm bài và kiểm tra",
    ),
    "authCapTeacherClasses": MessageLookupByLibrary.simpleMessage(
      "Quản lý lớp học dễ dàng",
    ),
    "authCapTeacherLessons": MessageLookupByLibrary.simpleMessage(
      "Tạo và giao bài giảng",
    ),
    "authCapTeacherResults": MessageLookupByLibrary.simpleMessage(
      "Theo dõi kết quả học sinh",
    ),
    "authChangePasswordRevokeOthers": MessageLookupByLibrary.simpleMessage(
      "Đăng xuất khỏi các thiết bị khác",
    ),
    "authChangePasswordRevokeOthersHint": MessageLookupByLibrary.simpleMessage(
      "Tất cả các phiên đăng nhập khác sẽ bị đăng xuất",
    ),
    "authContinue": MessageLookupByLibrary.simpleMessage("Tiếp tục"),
    "authDeviceDaysAgo": m7,
    "authDeviceHoursAgo": m8,
    "authDeviceJustNow": MessageLookupByLibrary.simpleMessage("Vừa xong"),
    "authDeviceMinutesAgo": m9,
    "authDeviceNoInfo": MessageLookupByLibrary.simpleMessage(
      "Không có thông tin",
    ),
    "authDeviceYesterday": MessageLookupByLibrary.simpleMessage("Hôm qua"),
    "authEditProfileEmailVerified": MessageLookupByLibrary.simpleMessage(
      "Đã xác thực",
    ),
    "authErrorTryAgain": MessageLookupByLibrary.simpleMessage(
      "Đã xảy ra lỗi. Vui lòng thử lại.",
    ),
    "authFullNameRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập họ tên",
    ),
    "authFullNameTooShort": MessageLookupByLibrary.simpleMessage(
      "Họ tên ít nhất 2 ký tự",
    ),
    "authInvalidSessionRole": MessageLookupByLibrary.simpleMessage(
      "Không xác định được vai trò của tài khoản.",
    ),
    "authLinkedAccountLink": MessageLookupByLibrary.simpleMessage("Liên kết"),
    "authLinkedAccountLinked": MessageLookupByLibrary.simpleMessage(
      "Đã liên kết",
    ),
    "authLinkedAccountNotLinked": MessageLookupByLibrary.simpleMessage(
      "Chưa liên kết",
    ),
    "authLinkedAccountUnlink": MessageLookupByLibrary.simpleMessage("Hủy"),
    "authLoginFailedGeneric": MessageLookupByLibrary.simpleMessage(
      "Có lỗi xảy ra khi đăng nhập",
    ),
    "authLoginIncomplete": MessageLookupByLibrary.simpleMessage(
      "Không hoàn tất được đăng nhập, vui lòng thử lại",
    ),
    "authOAuthErrorAccessDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn đã huỷ đăng nhập.",
    ),
    "authOAuthErrorAccountDisabled": MessageLookupByLibrary.simpleMessage(
      "Tài khoản đã bị vô hiệu hoá. Vui lòng liên hệ hỗ trợ.",
    ),
    "authOAuthErrorAccountLocked": MessageLookupByLibrary.simpleMessage(
      "Tài khoản đã bị khoá.",
    ),
    "authOAuthErrorAccountNotVerified": MessageLookupByLibrary.simpleMessage(
      "Email này đã có tài khoản chưa xác thực. Hãy đăng nhập bằng mật khẩu trước.",
    ),
    "authOAuthErrorBrowserUnavailable": MessageLookupByLibrary.simpleMessage(
      "Không mở được trình duyệt để đăng nhập.",
    ),
    "authOAuthErrorEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Tài khoản mạng xã hội của bạn không có email. Hãy dùng cách đăng nhập khác.",
    ),
    "authOAuthErrorEmailUnverified": MessageLookupByLibrary.simpleMessage(
      "Email của tài khoản mạng xã hội chưa được xác thực.",
    ),
    "authOAuthErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Không thể đăng nhập bằng tài khoản mạng xã hội. Vui lòng thử lại.",
    ),
    "authOAuthErrorInvalidGrant": MessageLookupByLibrary.simpleMessage(
      "Lượt đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
    ),
    "authOAuthErrorInvalidRequest": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu đăng nhập không hợp lệ. Vui lòng thử lại.",
    ),
    "authOAuthErrorInvalidState": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập đã hết hạn. Vui lòng thử lại.",
    ),
    "authOAuthErrorLinkUnsupported": MessageLookupByLibrary.simpleMessage(
      "Chưa hỗ trợ liên kết tài khoản theo cách này.",
    ),
    "authOAuthErrorProvider": MessageLookupByLibrary.simpleMessage(
      "Không kết nối được với dịch vụ đăng nhập. Vui lòng thử lại sau.",
    ),
    "authOAuthErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn thử quá nhiều lần. Vui lòng đợi một lát rồi thử lại.",
    ),
    "authOAuthErrorServer": MessageLookupByLibrary.simpleMessage(
      "Hệ thống đang gặp sự cố. Vui lòng thử lại sau.",
    ),
    "authOAuthErrorUnsupportedProvider": MessageLookupByLibrary.simpleMessage(
      "Phương thức đăng nhập này chưa được hỗ trợ.",
    ),
    "authOAuthFailed": m10,
    "authOAuthProductionOnly": m11,
    "authOrgRoleUnsupported": MessageLookupByLibrary.simpleMessage(
      "Vai trò tổ chức chưa được hỗ trợ trên ứng dụng di động. Vui lòng dùng phiên bản web hoặc đăng nhập lại để chọn vai trò khác.",
    ),
    "authOtpExpiresIn": m12,
    "authPhoneInvalidLength": MessageLookupByLibrary.simpleMessage(
      "Số điện thoại 10-11 số",
    ),
    "authRoleAdded": m13,
    "authRoleAdmin": MessageLookupByLibrary.simpleMessage("Quản trị viên"),
    "authRoleAdminDescription": MessageLookupByLibrary.simpleMessage(
      "Quản trị hệ thống",
    ),
    "authRoleLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách vai trò",
    ),
    "authRoleOrgAcademic": MessageLookupByLibrary.simpleMessage("Giáo vụ"),
    "authRoleOrgAcademicDescription": MessageLookupByLibrary.simpleMessage(
      "Khoá học, lớp, lịch và học viên của tổ chức",
    ),
    "authRoleOrgAccountant": MessageLookupByLibrary.simpleMessage("Kế toán"),
    "authRoleOrgAccountantDescription": MessageLookupByLibrary.simpleMessage(
      "Tài chính, phí sàn và báo cáo của tổ chức",
    ),
    "authRoleOrgAdmin": MessageLookupByLibrary.simpleMessage(
      "Quản trị tổ chức",
    ),
    "authRoleOrgAdminDescription": MessageLookupByLibrary.simpleMessage(
      "Quản trị tổ chức cùng chủ tổ chức",
    ),
    "authRoleOrgOwner": MessageLookupByLibrary.simpleMessage("Chủ tổ chức"),
    "authRoleOrgOwnerDescription": MessageLookupByLibrary.simpleMessage(
      "Quản lý tổ chức giáo dục của bạn",
    ),
    "authRoleParentDescription": MessageLookupByLibrary.simpleMessage(
      "Theo dõi kết quả học tập của con em",
    ),
    "authRoleRegistrationEmpty": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy vai trò nào có thể đăng ký.",
    ),
    "authRoleRegistrationSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tài khoản chưa có vai trò. Chọn vai trò để bắt đầu.",
    ),
    "authRoleRegistrationTitle": MessageLookupByLibrary.simpleMessage(
      "Chọn vai trò của bạn",
    ),
    "authRoleSelectFailed": MessageLookupByLibrary.simpleMessage(
      "Chọn vai trò thất bại, vui lòng thử lại",
    ),
    "authRoleSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để chọn vai trò.",
    ),
    "authRoleStudentDescription": MessageLookupByLibrary.simpleMessage(
      "Học tập, luyện đề và theo dõi tiến độ",
    ),
    "authRoleTeacherDescription": MessageLookupByLibrary.simpleMessage(
      "Tạo khóa học, quản lý học sinh",
    ),
    "authSelectRoleListSubtitle": MessageLookupByLibrary.simpleMessage(
      "Bạn sẽ dùng ForteX với vai trò nào?",
    ),
    "authSelectRoleProfileMismatch": MessageLookupByLibrary.simpleMessage(
      "Không xác định được hồ sơ cho vai trò đã chọn, vui lòng đăng nhập lại",
    ),
    "authSignInWithAnotherAccount": MessageLookupByLibrary.simpleMessage(
      "Đăng nhập tài khoản khác",
    ),
    "authSwitchRoleMissingInfo": MessageLookupByLibrary.simpleMessage(
      "Không thể chuyển vai trò: thiếu thông tin role",
    ),
    "authTeacherApplicantDescription": MessageLookupByLibrary.simpleMessage(
      "Gửi hồ sơ giáo viên, chờ quản trị viên duyệt",
    ),
    "authTeacherApplicantLabel": MessageLookupByLibrary.simpleMessage(
      "Đăng ký làm giáo viên",
    ),
    "authValidatorDefaultField": MessageLookupByLibrary.simpleMessage(
      "thông tin",
    ),
    "authValidatorEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập email",
    ),
    "authValidatorFieldRequired": m14,
    "authValidatorOtpLength": MessageLookupByLibrary.simpleMessage(
      "Mã OTP phải có 6 chữ số",
    ),
    "authValidatorOtpRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập mã OTP",
    ),
    "authValidatorPasswordMinLength": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu tối thiểu 8 ký tự",
    ),
    "authValidatorPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập mật khẩu",
    ),
    "authValidatorUsernameMinLength": MessageLookupByLibrary.simpleMessage(
      "Tên đăng nhập tối thiểu 3 ký tự",
    ),
    "authValidatorUsernameRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập tên đăng nhập",
    ),
    "authWrongOldPassword": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu cũ không đúng",
    ),
    "badges": MessageLookupByLibrary.simpleMessage("Huy hiệu"),
    "badgesEarned": m15,
    "basic": MessageLookupByLibrary.simpleMessage("Cơ bản"),
    "bioHint": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu về bản thân...",
    ),
    "bioLabel": MessageLookupByLibrary.simpleMessage("Giới thiệu"),
    "business": MessageLookupByLibrary.simpleMessage("Kinh doanh"),
    "cancel": MessageLookupByLibrary.simpleMessage("Hủy"),
    "cannotLink": m16,
    "cannotLoginWith": m17,
    "cannotOpenBrowser": MessageLookupByLibrary.simpleMessage(
      "Không thể mở trình duyệt",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Danh mục"),
    "categoryLabel": MessageLookupByLibrary.simpleMessage("Danh mục"),
    "certificate": MessageLookupByLibrary.simpleMessage("Chứng chỉ"),
    "certificateConfirm": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ xác nhận bạn đã hoàn thành khóa học và nắm vững các kiến thức nền tảng.",
    ),
    "certificateDetail": MessageLookupByLibrary.simpleMessage(
      "Chi tiết chứng chỉ",
    ),
    "certificateIssueError": m18,
    "certificatePdfLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không lấy được file chứng chỉ, vui lòng thử lại",
    ),
    "certificatePdfPreparing": MessageLookupByLibrary.simpleMessage(
      "File PDF chứng chỉ đang được chuẩn bị, vui lòng thử lại sau ít phút",
    ),
    "certificatesEarned": m19,
    "changePassword": MessageLookupByLibrary.simpleMessage("Đổi mật khẩu"),
    "changePasswordButton": MessageLookupByLibrary.simpleMessage(
      "Đổi mật khẩu",
    ),
    "changePasswordHint": MessageLookupByLibrary.simpleMessage(
      "Nên sử dụng mật khẩu mạnh mà bạn không dùng ở nơi khác",
    ),
    "changePasswordTitle": MessageLookupByLibrary.simpleMessage("Đổi mật khẩu"),
    "changePhoto": MessageLookupByLibrary.simpleMessage("Đổi ảnh"),
    "children": MessageLookupByLibrary.simpleMessage("Con em"),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "Chọn từ thư viện",
    ),
    "chooseProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "Bạn có nhiều hồ sơ. Chọn một để tiếp tục.",
    ),
    "chooseProfileTitle": MessageLookupByLibrary.simpleMessage("Chọn hồ sơ"),
    "classes": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "close": MessageLookupByLibrary.simpleMessage("Đóng"),
    "codeWebRecommendation": MessageLookupByLibrary.simpleMessage(
      "Để làm việc với bài code thuận tiện hơn trên màn hình lớn, bạn nên dùng bản web.",
    ),
    "commonDefaultUserName": MessageLookupByLibrary.simpleMessage("Bạn"),
    "commonNoData": MessageLookupByLibrary.simpleMessage("Không có dữ liệu"),
    "company": MessageLookupByLibrary.simpleMessage("Công ty"),
    "companyHint": MessageLookupByLibrary.simpleMessage(
      "VD: Google, Vela Studio...",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("Đã hoàn thành"),
    "completedLessons": MessageLookupByLibrary.simpleMessage(
      "Bài học hoàn thành",
    ),
    "completionDate": MessageLookupByLibrary.simpleMessage("Ngày hoàn thành"),
    "confirm": MessageLookupByLibrary.simpleMessage("Xác nhận"),
    "confirmPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Nhập lại mật khẩu",
    ),
    "confirmPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Xác nhận mật khẩu",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Liên hệ"),
    "contactSupport": MessageLookupByLibrary.simpleMessage("Liên hệ hỗ trợ"),
    "continueLearning": MessageLookupByLibrary.simpleMessage("Tiếp tục học"),
    "continueWithRole": m20,
    "copyLink": MessageLookupByLibrary.simpleMessage("Sao chép liên kết"),
    "copyPortfolioLink": MessageLookupByLibrary.simpleMessage(
      "Sao chép liên kết portfolio",
    ),
    "course": MessageLookupByLibrary.simpleMessage("Khóa học"),
    "courseDeliveryCohort": MessageLookupByLibrary.simpleMessage(
      "Học theo lớp",
    ),
    "courseDeliverySelfPaced": MessageLookupByLibrary.simpleMessage("Tự học"),
    "courseEnrollNoOpenClass": MessageLookupByLibrary.simpleMessage(
      "Khoá học chưa mở lớp. Hãy bật \"Nhận thông báo khai giảng\" để được báo khi có lớp.",
    ),
    "courseInfo": MessageLookupByLibrary.simpleMessage("Thông tin khóa học"),
    "courseIntakeAlreadyEnrolled": MessageLookupByLibrary.simpleMessage(
      "Bạn đã ghi danh khoá học này",
    ),
    "courseIntakeCourseUnavailable": MessageLookupByLibrary.simpleMessage(
      "Khoá học không còn khả dụng",
    ),
    "courseIntakeHasOpenClass": MessageLookupByLibrary.simpleMessage(
      "Khoá học đã mở lớp, bạn có thể đăng ký ngay",
    ),
    "courseIntakeLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được trạng thái thông báo khai giảng",
    ),
    "courseIntakeNotCohort": MessageLookupByLibrary.simpleMessage(
      "Khoá học này không học theo lớp",
    ),
    "courseIntakeNotifyTitle": MessageLookupByLibrary.simpleMessage(
      "Nhận thông báo khai giảng",
    ),
    "courseIntakeSubscribed": MessageLookupByLibrary.simpleMessage(
      "Bạn sẽ được thông báo khi khoá học mở lớp",
    ),
    "courseIntakeUnsubscribed": MessageLookupByLibrary.simpleMessage(
      "Đã tắt thông báo khai giảng",
    ),
    "courseIntakeUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Không cập nhật được thông báo khai giảng, vui lòng thử lại",
    ),
    "courseLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải khóa học",
    ),
    "courseNoOpenClassHeadline": MessageLookupByLibrary.simpleMessage(
      "Chưa mở lớp",
    ),
    "courseNoOpenClassSubtitle": MessageLookupByLibrary.simpleMessage(
      "Khoá học theo lớp hiện chưa có lớp còn chỗ.",
    ),
    "courseSaved": MessageLookupByLibrary.simpleMessage("Đã lưu khóa học"),
    "courseUnsaved": MessageLookupByLibrary.simpleMessage("Đã bỏ lưu khóa học"),
    "courses": MessageLookupByLibrary.simpleMessage("Khóa học"),
    "coursesAndStudents": m21,
    "creatingPdf": MessageLookupByLibrary.simpleMessage("Đang tạo PDF..."),
    "currentPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu hiện tại",
    ),
    "customizeNotifications": MessageLookupByLibrary.simpleMessage(
      "Tùy chỉnh thông báo",
    ),
    "customizePortfolio": MessageLookupByLibrary.simpleMessage(
      "Tùy chỉnh portfolio",
    ),
    "darkThemeFollowSystemSettingsItemTitle":
        MessageLookupByLibrary.simpleMessage("Theo hệ thống"),
    "darkThemeOffSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Sáng",
    ),
    "darkThemeOnSettingsItemTitle": MessageLookupByLibrary.simpleMessage("Tối"),
    "darkThemeSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Chế độ tối",
    ),
    "dateOfBirthLabel": MessageLookupByLibrary.simpleMessage("Ngày sinh"),
    "daysLearned": m22,
    "deleteAccount": MessageLookupByLibrary.simpleMessage("Xóa tài khoản"),
    "design": MessageLookupByLibrary.simpleMessage("Thiết kế"),
    "details": MessageLookupByLibrary.simpleMessage("Chi tiết"),
    "deviceIntegrityWarningAcknowledge": MessageLookupByLibrary.simpleMessage(
      "Tôi đã hiểu",
    ),
    "deviceIntegrityWarningMessage": MessageLookupByLibrary.simpleMessage(
      "Thiết bị này có dấu hiệu đã root/jailbreak hoặc đang chạy công cụ can thiệp ứng dụng. Ứng dụng khác có thể đọc dữ liệu tài khoản, dữ liệu học tập của bạn hoặc sửa đổi ForteX. Bạn vẫn có thể tiếp tục sử dụng, nhưng nên dùng thiết bị chạy phần mềm gốc của nhà sản xuất.",
    ),
    "deviceIntegrityWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Cảnh báo bảo mật thiết bị",
    ),
    "devices": MessageLookupByLibrary.simpleMessage("Thiết bị đăng nhập"),
    "done": MessageLookupByLibrary.simpleMessage("Xong"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Chưa có tài khoản?",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Tải xuống"),
    "downloadCourseMaterial": MessageLookupByLibrary.simpleMessage(
      "Tải tài liệu khóa học",
    ),
    "downloadPdf": MessageLookupByLibrary.simpleMessage("Tải xuống PDF"),
    "downloadPortfolioPdf": MessageLookupByLibrary.simpleMessage(
      "Tải portfolio dạng PDF",
    ),
    "dragToReorder": MessageLookupByLibrary.simpleMessage(
      "Kéo để sắp xếp thứ tự hiển thị",
    ),
    "drawerBookmarks": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "drawerCloseMenu": MessageLookupByLibrary.simpleMessage("Đóng menu"),
    "drawerGroupCommunity": MessageLookupByLibrary.simpleMessage("Cộng đồng"),
    "drawerGroupCompete": MessageLookupByLibrary.simpleMessage("Thi đua"),
    "drawerGroupOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "drawerGroupStudy": MessageLookupByLibrary.simpleMessage("Học tập"),
    "drawerGroupWallet": MessageLookupByLibrary.simpleMessage("Ví"),
    "drawerHelp": MessageLookupByLibrary.simpleMessage("Trợ giúp"),
    "drawerLogout": MessageLookupByLibrary.simpleMessage("Đăng xuất"),
    "drawerNotifications": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "drawerSearch": MessageLookupByLibrary.simpleMessage("Tìm kiếm"),
    "drawerSettings": MessageLookupByLibrary.simpleMessage("Cài đặt"),
    "duration": MessageLookupByLibrary.simpleMessage("Thời lượng"),
    "earned": MessageLookupByLibrary.simpleMessage("Đã đạt được"),
    "editCover": MessageLookupByLibrary.simpleMessage("Sửa ảnh bìa"),
    "editIntroduction": MessageLookupByLibrary.simpleMessage(
      "Chỉnh sửa giới thiệu",
    ),
    "editPortfolio": MessageLookupByLibrary.simpleMessage("Chỉnh sửa"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Chỉnh sửa hồ sơ"),
    "education": MessageLookupByLibrary.simpleMessage("Học vấn"),
    "emailHint": MessageLookupByLibrary.simpleMessage("Nhập email của bạn"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email"),
    "emptyList": MessageLookupByLibrary.simpleMessage("Danh sách trống"),
    "enrollNow": MessageLookupByLibrary.simpleMessage("Đăng ký ngay"),
    "enrollmentDeveloping": MessageLookupByLibrary.simpleMessage(
      "Chức năng đăng ký đang phát triển",
    ),
    "error": MessageLookupByLibrary.simpleMessage("Lỗi"),
    "errorGeneric": m23,
    "errorInvalidEmail": MessageLookupByLibrary.simpleMessage(
      "Email không hợp lệ",
    ),
    "errorInvalidOtp": MessageLookupByLibrary.simpleMessage(
      "Mã OTP không hợp lệ",
    ),
    "errorNetworkBadCertificate": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ kết nối không hợp lệ",
    ),
    "errorNetworkError": MessageLookupByLibrary.simpleMessage(
      "Lỗi kết nối mạng",
    ),
    "errorNetworkTimeout": MessageLookupByLibrary.simpleMessage(
      "Kết nối quá chậm, vui lòng thử lại",
    ),
    "errorPasswordMismatch": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu không khớp",
    ),
    "errorPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu phải có ít nhất 8 ký tự",
    ),
    "errorRequired": MessageLookupByLibrary.simpleMessage(
      "Trường này là bắt buộc",
    ),
    "errorUnknown": MessageLookupByLibrary.simpleMessage("Đã có lỗi xảy ra"),
    "everyoneCanView": MessageLookupByLibrary.simpleMessage(
      "Mọi người có thể xem",
    ),
    "exerciseCompletion": m24,
    "exerciseDoExercise": MessageLookupByLibrary.simpleMessage("Làm bài"),
    "exerciseDoOnWeb": MessageLookupByLibrary.simpleMessage("Làm bài trên web"),
    "exerciseMinutes": m25,
    "exercisePoints": m26,
    "exerciseSubmit": MessageLookupByLibrary.simpleMessage("Nộp bài"),
    "exerciseUnlimited": MessageLookupByLibrary.simpleMessage("Không giới hạn"),
    "exerciseViewScore": MessageLookupByLibrary.simpleMessage("Xem điểm"),
    "experience": MessageLookupByLibrary.simpleMessage("Kinh nghiệm"),
    "faqAndSupport": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi thường gặp và hỗ trợ",
    ),
    "featureDeveloping": MessageLookupByLibrary.simpleMessage(
      "Tính năng đang phát triển",
    ),
    "featuredCourses": MessageLookupByLibrary.simpleMessage("Khóa học nổi bật"),
    "featuredProjects": MessageLookupByLibrary.simpleMessage("Dự án nổi bật"),
    "filter": MessageLookupByLibrary.simpleMessage("Bộ lọc"),
    "followers": MessageLookupByLibrary.simpleMessage("Người theo dõi"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Quên mật khẩu?"),
    "forgotPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Nhập email để nhận mã khôi phục",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Quên mật khẩu",
    ),
    "freeCourse": MessageLookupByLibrary.simpleMessage("Miễn phí"),
    "fullName": MessageLookupByLibrary.simpleMessage("Họ tên"),
    "fullNameHint": MessageLookupByLibrary.simpleMessage("Nhập họ và tên"),
    "fullNameLabel": MessageLookupByLibrary.simpleMessage("Họ và tên"),
    "general": MessageLookupByLibrary.simpleMessage("Chung"),
    "goBack": MessageLookupByLibrary.simpleMessage("Quay lại"),
    "goodAfternoon": MessageLookupByLibrary.simpleMessage("Chào buổi chiều"),
    "goodEvening": MessageLookupByLibrary.simpleMessage("Chào buổi tối"),
    "goodMorning": MessageLookupByLibrary.simpleMessage("Chào buổi sáng"),
    "habit": MessageLookupByLibrary.simpleMessage("Thói quen"),
    "helpCenter": MessageLookupByLibrary.simpleMessage("Trung tâm hỗ trợ"),
    "helpCenterQuestion": MessageLookupByLibrary.simpleMessage(
      "Chúng tôi có thể giúp gì cho bạn?",
    ),
    "helpCenterTitle": MessageLookupByLibrary.simpleMessage("Trung tâm hỗ trợ"),
    "helpContactSupport": MessageLookupByLibrary.simpleMessage(
      "Liên hệ hỗ trợ",
    ),
    "helpEmail": MessageLookupByLibrary.simpleMessage("Email"),
    "helpFaq": MessageLookupByLibrary.simpleMessage("Câu hỏi thường gặp"),
    "helpFaqForgotPassword": MessageLookupByLibrary.simpleMessage(
      "Tôi quên mật khẩu, phải làm sao?",
    ),
    "helpFaqForgotPasswordAnswer": MessageLookupByLibrary.simpleMessage(
      "Tại màn hình đăng nhập, nhấn \"Quên mật khẩu\" và làm theo hướng dẫn để đặt lại mật khẩu qua email.",
    ),
    "helpFaqPasswordChange": MessageLookupByLibrary.simpleMessage(
      "Làm sao để đổi mật khẩu?",
    ),
    "helpFaqPasswordChangeAnswer": MessageLookupByLibrary.simpleMessage(
      "Vào Tài khoản > Mật khẩu & Bảo mật > Đổi mật khẩu để thay đổi mật khẩu của bạn.",
    ),
    "helpFaqRefund": MessageLookupByLibrary.simpleMessage(
      "Tôi muốn hoàn tiền khóa học?",
    ),
    "helpFaqRefundAnswer": MessageLookupByLibrary.simpleMessage(
      "Liên hệ với chúng tôi qua email hoặc hotline trong vòng 7 ngày kể từ ngày mua để được hỗ trợ hoàn tiền.",
    ),
    "helpFaqViewCertificate": MessageLookupByLibrary.simpleMessage(
      "Làm sao để xem chứng chỉ đã nhận?",
    ),
    "helpFaqViewCertificateAnswer": MessageLookupByLibrary.simpleMessage(
      "Vào tab Thành tích để xem tất cả chứng chỉ bạn đã đạt được.",
    ),
    "helpHotline": MessageLookupByLibrary.simpleMessage("Hotline"),
    "helpLiveChat": MessageLookupByLibrary.simpleMessage("Chat trực tuyến"),
    "helpLiveChatResponse": MessageLookupByLibrary.simpleMessage(
      "Phản hồi trong vài phút",
    ),
    "homeActionDoNow": MessageLookupByLibrary.simpleMessage("Làm bài"),
    "homeActionJoin": MessageLookupByLibrary.simpleMessage("Vào lớp"),
    "homeActionView": MessageLookupByLibrary.simpleMessage("Xem"),
    "homeAllClear": MessageLookupByLibrary.simpleMessage(
      "Không còn việc cần xử lý",
    ),
    "homeChildLiveUntil": m27,
    "homeDoFirst": MessageLookupByLibrary.simpleMessage("LÀM TRƯỚC"),
    "homeDoFirstDueToday": MessageLookupByLibrary.simpleMessage(
      "LÀM TRƯỚC · HẠN HÔM NAY",
    ),
    "homeDoFirstOverdue": MessageLookupByLibrary.simpleMessage(
      "LÀM TRƯỚC · QUÁ HẠN",
    ),
    "homeRestTaskOfChild": m28,
    "homeRestTasks": m29,
    "homeTimelineLiveUntil": m30,
    "inProgress": MessageLookupByLibrary.simpleMessage("Đang tiến hành"),
    "instructor": MessageLookupByLibrary.simpleMessage("Giảng viên"),
    "interests": MessageLookupByLibrary.simpleMessage("Đang quan tâm"),
    "introduction": MessageLookupByLibrary.simpleMessage("Giới thiệu"),
    "jobDescription": MessageLookupByLibrary.simpleMessage("Mô tả công việc"),
    "jobTitle": MessageLookupByLibrary.simpleMessage("Chức danh"),
    "jobTitleHint": MessageLookupByLibrary.simpleMessage("VD: UI/UX Designer"),
    "joinedDate": MessageLookupByLibrary.simpleMessage("Ngày tham gia"),
    "joinedOn": m31,
    "language": MessageLookupByLibrary.simpleMessage("Ngôn ngữ"),
    "languageTitle": MessageLookupByLibrary.simpleMessage("Ngôn ngữ"),
    "last7Days": MessageLookupByLibrary.simpleMessage("7 ngày qua"),
    "learning": MessageLookupByLibrary.simpleMessage("Học tập"),
    "learningActivity": MessageLookupByLibrary.simpleMessage(
      "Hoạt động học tập",
    ),
    "learningTrend": MessageLookupByLibrary.simpleMessage("Xu hướng học tập"),
    "less": MessageLookupByLibrary.simpleMessage("Ít"),
    "lessonCodeHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "Các lần nộp bài này sẽ hiện ở đây.",
    ),
    "lessonCodeHistoryError": MessageLookupByLibrary.simpleMessage("Lỗi"),
    "lessonCodeHistoryPassRule": m32,
    "lessonCodeHistoryReopen": MessageLookupByLibrary.simpleMessage(
      "Mở lại code này trong editor",
    ),
    "lessonCodeHistoryResult": MessageLookupByLibrary.simpleMessage("Kết quả"),
    "lessonCodeHistoryResultValue": m33,
    "lessonCodeHistoryRunTime": MessageLookupByLibrary.simpleMessage(
      "Thời gian chạy",
    ),
    "lessonCodeHistorySubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Nộp lúc",
    ),
    "lessonCompleted": MessageLookupByLibrary.simpleMessage("Hoàn thành"),
    "lessonCount": m34,
    "lessonInProgress": MessageLookupByLibrary.simpleMessage("Đang học"),
    "lessonLocked": MessageLookupByLibrary.simpleMessage("Chưa mở khóa"),
    "lessonNotStarted": MessageLookupByLibrary.simpleMessage("Chưa học"),
    "lessonProgress": MessageLookupByLibrary.simpleMessage("Tiến độ bài học"),
    "lessonResumeFrom": m35,
    "lessonUnlockError": MessageLookupByLibrary.simpleMessage(
      "Bạn cần hoàn thành bài học trước để mở khoá bài này",
    ),
    "lessonWatched": MessageLookupByLibrary.simpleMessage("Đã xem"),
    "lessonWatchedPercent": m36,
    "lessons": MessageLookupByLibrary.simpleMessage("bài học"),
    "lessonsCompleted": m37,
    "level": MessageLookupByLibrary.simpleMessage("Trình độ"),
    "linkCopied": MessageLookupByLibrary.simpleMessage("Đã sao chép liên kết"),
    "linkCopiedToShare": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép liên kết để chia sẻ",
    ),
    "linkOnlyPortfolio": MessageLookupByLibrary.simpleMessage(
      "Người có liên kết",
    ),
    "linkOnlyProduction": m38,
    "linkWith": m39,
    "linkedAccounts": MessageLookupByLibrary.simpleMessage(
      "Tài khoản liên kết",
    ),
    "liveAiBusy": MessageLookupByLibrary.simpleMessage(
      "AI đang bận với buổi này. Thử lại sau ít phút.",
    ),
    "liveAiCancel": MessageLookupByLibrary.simpleMessage("Huỷ"),
    "liveAiContextTitle": MessageLookupByLibrary.simpleMessage(
      "Nội dung AI đang dùng",
    ),
    "liveAiEmptyHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi về đoạn thầy/cô vừa giảng. AI bám sát lời giảng và học liệu của buổi này.",
    ),
    "liveAiFileEmpty": MessageLookupByLibrary.simpleMessage(
      "Tệp không có nội dung chữ.",
    ),
    "liveAiFileHint": MessageLookupByLibrary.simpleMessage(
      "PDF có chữ, DOCX, PPTX, TXT, MD · tối đa 3 MB",
    ),
    "liveAiFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "Tệp vượt quá 3 MB.",
    ),
    "liveAiFileType": MessageLookupByLibrary.simpleMessage(
      "Chỉ nhận PDF, DOCX, PPTX, TXT hoặc MD.",
    ),
    "liveAiFileUnreadable": m40,
    "liveAiFileUnreadableTitle": MessageLookupByLibrary.simpleMessage(
      "Không đọc được chữ trong tệp",
    ),
    "liveAiFollowing": m41,
    "liveAiHostOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ giáo viên chủ phòng được cập nhật nội dung cho AI.",
    ),
    "liveAiHostTab": MessageLookupByLibrary.simpleMessage("AI"),
    "liveAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi về bài giảng…",
    ),
    "liveAiLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tải được trạng thái AI.",
    ),
    "liveAiMaterialsEarlier": MessageLookupByLibrary.simpleMessage(
      "Học liệu đã đưa trước đó",
    ),
    "liveAiMaterialsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học liệu. Thêm dàn ý hoặc tài liệu để AI trả lời học viên sát bài hơn.",
    ),
    "liveAiMaterialsGiven": m42,
    "liveAiMaterialsLabel": MessageLookupByLibrary.simpleMessage("Học liệu"),
    "liveAiMaterialsNone": MessageLookupByLibrary.simpleMessage("Chưa có"),
    "liveAiMaterialsOnly": MessageLookupByLibrary.simpleMessage(
      "Đã có học liệu của giáo viên",
    ),
    "liveAiMaterialsReplaceHint": MessageLookupByLibrary.simpleMessage(
      "Học liệu mới sẽ thay học liệu cũ.",
    ),
    "liveAiMaterialsSet": MessageLookupByLibrary.simpleMessage("Đã có"),
    "liveAiMaterialsValue": m43,
    "liveAiPaste": MessageLookupByLibrary.simpleMessage("Dán nội dung"),
    "liveAiPasteCounter": m44,
    "liveAiPasteLabel": MessageLookupByLibrary.simpleMessage("Nội dung"),
    "liveAiPasteSubmit": MessageLookupByLibrary.simpleMessage("Đưa cho AI"),
    "liveAiPasteSubtitle": MessageLookupByLibrary.simpleMessage(
      "Dàn ý, ghi chú bài giảng, đề bài…",
    ),
    "liveAiPasteTitle": MessageLookupByLibrary.simpleMessage(
      "Dán nội dung cho AI",
    ),
    "liveAiPasteTooLong": MessageLookupByLibrary.simpleMessage(
      "Tối đa 12.000 ký tự.",
    ),
    "liveAiPastedName": MessageLookupByLibrary.simpleMessage("Nội dung đã dán"),
    "liveAiQuestionInvalid": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi phải từ 1 đến 2000 ký tự.",
    ),
    "liveAiReading": MessageLookupByLibrary.simpleMessage(
      "Đang đọc nội dung bài giảng live…",
    ),
    "liveAiRefresh": MessageLookupByLibrary.simpleMessage(
      "Cập nhật nội dung bài giảng",
    ),
    "liveAiRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "liveAiSaved": MessageLookupByLibrary.simpleMessage(
      "Đã đưa học liệu cho AI",
    ),
    "liveAiSaving": MessageLookupByLibrary.simpleMessage("Đang đưa cho AI…"),
    "liveAiSuggestion1": MessageLookupByLibrary.simpleMessage(
      "Tóm tắt nhanh phần thầy/cô vừa giảng",
    ),
    "liveAiSuggestion2": MessageLookupByLibrary.simpleMessage(
      "Giải thích lại ý chính vừa rồi kèm ví dụ",
    ),
    "liveAiSuggestion3": MessageLookupByLibrary.simpleMessage(
      "Có lỗi nào dễ gặp trong đoạn vừa giảng không?",
    ),
    "liveAiSuggestionsTitle": MessageLookupByLibrary.simpleMessage(
      "Gợi ý câu hỏi",
    ),
    "liveAiSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi này đang nói về",
    ),
    "liveAiTab": MessageLookupByLibrary.simpleMessage("Hỏi AI"),
    "liveAiTranscriptLabel": MessageLookupByLibrary.simpleMessage("Lời giảng"),
    "liveAiTranscriptNone": MessageLookupByLibrary.simpleMessage(
      "Chưa có (chép lời bằng mic chỉ có trên web)",
    ),
    "liveAiTranscriptValue": m45,
    "liveAiTruncated": MessageLookupByLibrary.simpleMessage(
      "Tài liệu dài, AI chỉ dùng 12.000 ký tự đầu.",
    ),
    "liveAiUpload": MessageLookupByLibrary.simpleMessage("Tải tệp lên"),
    "liveAiWaiting": MessageLookupByLibrary.simpleMessage(
      "Chờ giáo viên bật chép lời…",
    ),
    "liveAiWebOnlyBody": MessageLookupByLibrary.simpleMessage(
      "Chép lời bằng mic, chuẩn bị câu hỏi ôn tập và xem kết quả quiz.",
    ),
    "liveAiWebOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "Chỉ có trên web",
    ),
    "liveAiWithMaterials": MessageLookupByLibrary.simpleMessage("có học liệu"),
    "locationHint": MessageLookupByLibrary.simpleMessage(
      "VD: Hà Nội, Việt Nam",
    ),
    "locationLabel": MessageLookupByLibrary.simpleMessage("Vị trí"),
    "loggedOutAllDevices": MessageLookupByLibrary.simpleMessage(
      "Đã đăng xuất tất cả thiết bị",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Đăng nhập"),
    "loginButton": MessageLookupByLibrary.simpleMessage("Đăng nhập"),
    "loginSection": MessageLookupByLibrary.simpleMessage("Đăng nhập"),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chào mừng bạn quay lại",
    ),
    "loginTitle": MessageLookupByLibrary.simpleMessage("Đăng nhập"),
    "loginWithThisProfile": MessageLookupByLibrary.simpleMessage(
      "Đăng nhập với hồ sơ này",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Đăng xuất"),
    "logoutAll": MessageLookupByLibrary.simpleMessage("Đăng xuất tất cả"),
    "logoutAllDevices": MessageLookupByLibrary.simpleMessage(
      "Đăng xuất tất cả thiết bị",
    ),
    "logoutAllDevicesContent": MessageLookupByLibrary.simpleMessage(
      "Bạn sẽ bị đăng xuất khỏi tất cả thiết bị, bao gồm cả thiết bị hiện tại. Bạn sẽ cần đăng nhập lại.",
    ),
    "logoutAllDevicesTitle": MessageLookupByLibrary.simpleMessage(
      "Đăng xuất tất cả thiết bị",
    ),
    "logoutConfirm": MessageLookupByLibrary.simpleMessage(
      "Bạn có chắc muốn đăng xuất?",
    ),
    "manageLayout": MessageLookupByLibrary.simpleMessage("Quản lý bố cục"),
    "managePlanBilling": MessageLookupByLibrary.simpleMessage(
      "Quản lý gói và thanh toán",
    ),
    "managePrivacySettings": MessageLookupByLibrary.simpleMessage(
      "Quản lý cài đặt quyền riêng tư",
    ),
    "messageInstructor": MessageLookupByLibrary.simpleMessage(
      "Nhắn tin cho cô",
    ),
    "minuteCount": m46,
    "minutes": MessageLookupByLibrary.simpleMessage("phút"),
    "more": MessageLookupByLibrary.simpleMessage("Nhiều"),
    "myPortfolio": MessageLookupByLibrary.simpleMessage("Portfolio của tôi"),
    "newBadge": MessageLookupByLibrary.simpleMessage("MỚI"),
    "newPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Nhập mật khẩu mới",
    ),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage("Mật khẩu mới"),
    "noDevices": MessageLookupByLibrary.simpleMessage("Không có thiết bị nào"),
    "noRoleError": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa có vai trò, vui lòng đăng ký",
    ),
    "notEarned": MessageLookupByLibrary.simpleMessage("Chưa đạt"),
    "notUpdated": MessageLookupByLibrary.simpleMessage("Chưa cập nhật"),
    "notificationDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể xóa thông báo",
    ),
    "notificationLabel": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "notificationMarkAllReadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể đánh dấu tất cả đã đọc",
    ),
    "notificationMarkReadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể đánh dấu đã đọc",
    ),
    "notificationNotFound": MessageLookupByLibrary.simpleMessage(
      "Thông báo không còn tồn tại",
    ),
    "notificationSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập hết hạn",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "onboardingAiEngine": MessageLookupByLibrary.simpleMessage("AI Engine"),
    "onboardingAiEngineActive": MessageLookupByLibrary.simpleMessage(
      "Đang chạy",
    ),
    "onboardingLearnersLabel": MessageLookupByLibrary.simpleMessage(
      "Người học tích cực",
    ),
    "onboardingMentorsLabel": MessageLookupByLibrary.simpleMessage(
      "Giảng viên tận tâm",
    ),
    "onboardingPage1Highlight": MessageLookupByLibrary.simpleMessage(
      "mọi kỹ năng",
    ),
    "onboardingPage1Subtitle": MessageLookupByLibrary.simpleMessage(
      "Học đúng lộ trình, tiến bộ theo nhịp độ của riêng bạn.",
    ),
    "onboardingPage1Title": MessageLookupByLibrary.simpleMessage(
      "Làm chủ mọi kỹ năng",
    ),
    "onboardingPage2Highlight": MessageLookupByLibrary.simpleMessage(
      "thực hành",
    ),
    "onboardingPage2Subtitle": MessageLookupByLibrary.simpleMessage(
      "Biến kiến thức thành năng lực qua bài tập và dự án thực tế.",
    ),
    "onboardingPage2Title": MessageLookupByLibrary.simpleMessage(
      "Học qua thực hành",
    ),
    "onboardingPage3Highlight": MessageLookupByLibrary.simpleMessage("tiến bộ"),
    "onboardingPage3Subtitle": MessageLookupByLibrary.simpleMessage(
      "Kết nối với cộng đồng người học và đội ngũ giảng viên.",
    ),
    "onboardingPage3Title": MessageLookupByLibrary.simpleMessage(
      "Cùng nhau tiến bộ",
    ),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("Bỏ qua"),
    "onboardingStartLearning": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu học",
    ),
    "onlyWithLink": MessageLookupByLibrary.simpleMessage(
      "Chỉ người có liên kết mới xem được",
    ),
    "onlyYouCanView": MessageLookupByLibrary.simpleMessage(
      "Chỉ mình bạn xem được",
    ),
    "openAll": MessageLookupByLibrary.simpleMessage("Mở tất cả"),
    "openMenu": MessageLookupByLibrary.simpleMessage("Mở menu"),
    "options": MessageLookupByLibrary.simpleMessage("Tùy chọn"),
    "orContinueWith": MessageLookupByLibrary.simpleMessage("Hoặc tiếp tục với"),
    "organizationProfile": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ tổ chức",
    ),
    "otpSubtitle": m47,
    "otpTitle": MessageLookupByLibrary.simpleMessage("Xác thực OTP"),
    "overallProgress": MessageLookupByLibrary.simpleMessage("Tiến độ chung"),
    "overview": MessageLookupByLibrary.simpleMessage("Tổng quan"),
    "parentAbsenceFiledByChild": MessageLookupByLibrary.simpleMessage(
      "Con tự gửi",
    ),
    "parentAbsenceFormNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Ghi chú",
    ),
    "parentAbsenceFormSessionLabel": MessageLookupByLibrary.simpleMessage(
      "Buổi nghỉ",
    ),
    "parentAbsenceListTitle": MessageLookupByLibrary.simpleMessage(
      "Đơn xin phép",
    ),
    "parentAbsenceReasonExam": MessageLookupByLibrary.simpleMessage("Thi cử"),
    "parentAbsenceReasonFamily": MessageLookupByLibrary.simpleMessage(
      "Việc gia đình",
    ),
    "parentAbsenceReasonOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "parentAbsenceReasonSick": MessageLookupByLibrary.simpleMessage("Ốm"),
    "parentAccountChildrenTitle": MessageLookupByLibrary.simpleMessage(
      "Con của bạn",
    ),
    "parentAccountLinkedChildren": m48,
    "parentAccountManage": MessageLookupByLibrary.simpleMessage("Quản lý"),
    "parentAiActionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "parentAiActionDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn không còn quyền với nội dung này",
    ),
    "parentAiActionEventAdd": MessageLookupByLibrary.simpleMessage("Thêm"),
    "parentAiActionEventDate": MessageLookupByLibrary.simpleMessage("Ngày"),
    "parentAiActionEventFrom": MessageLookupByLibrary.simpleMessage("Từ"),
    "parentAiActionEventInvalidTime": MessageLookupByLibrary.simpleMessage(
      "Giờ kết thúc phải sau giờ bắt đầu",
    ),
    "parentAiActionEventName": MessageLookupByLibrary.simpleMessage("Tiêu đề"),
    "parentAiActionEventNote": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "parentAiActionEventSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chỉ bạn thấy sự kiện này.",
    ),
    "parentAiActionEventTitle": MessageLookupByLibrary.simpleMessage(
      "Thêm vào lịch cá nhân",
    ),
    "parentAiActionEventTo": MessageLookupByLibrary.simpleMessage("Đến"),
    "parentAiActionEventToast": MessageLookupByLibrary.simpleMessage(
      "Đã thêm vào lịch cá nhân",
    ),
    "parentAiActionNoteMax": m49,
    "parentAiActionNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Lời nhắn cho giảng viên",
    ),
    "parentAiActionNoteToast": MessageLookupByLibrary.simpleMessage(
      "Đã gửi lời nhắn cho giảng viên",
    ),
    "parentAiActionProgressRevoked": MessageLookupByLibrary.simpleMessage(
      "Con đã tắt quyền xem tiến độ",
    ),
    "parentAiActionSendToChild": MessageLookupByLibrary.simpleMessage(
      "Gửi qua tin nhắn với con",
    ),
    "parentAiActionSendToTeacher": MessageLookupByLibrary.simpleMessage(
      "Gửi qua tin nhắn với giảng viên",
    ),
    "parentAiActionSentEvent": MessageLookupByLibrary.simpleMessage(
      "Đã thêm vào lịch",
    ),
    "parentAiActionSentNote": MessageLookupByLibrary.simpleMessage(
      "Đã gửi lời nhắn",
    ),
    "parentAiAskingAbout": m50,
    "parentAiChangeChild": MessageLookupByLibrary.simpleMessage("Đổi con"),
    "parentAiEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Trợ lý chỉ xem phần bạn được con cho phép: lịch, điểm, chuyên cần, bài tập, học phí.",
    ),
    "parentAiEmptyTitle": m51,
    "parentAiEntrySubtitle": MessageLookupByLibrary.simpleMessage(
      "Tóm tắt tuần, bài chưa nộp, nhận xét, học phí",
    ),
    "parentAiEntryTitle": m52,
    "parentAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi về việc học của con…",
    ),
    "parentAiOpen": MessageLookupByLibrary.simpleMessage("Hỏi trợ lý"),
    "parentAiPickChildConfirm": MessageLookupByLibrary.simpleMessage("Chọn"),
    "parentAiPickChildSubtitle": MessageLookupByLibrary.simpleMessage(
      "Đổi con sẽ bắt đầu cuộc trò chuyện mới.",
    ),
    "parentAiPickChildTitle": MessageLookupByLibrary.simpleMessage(
      "Hỏi về con nào?",
    ),
    "parentAiSuggestFeedback": MessageLookupByLibrary.simpleMessage(
      "Giảng viên nhận xét gì về buổi gần nhất?",
    ),
    "parentAiSuggestHomework": MessageLookupByLibrary.simpleMessage(
      "Con còn bài nào chưa nộp?",
    ),
    "parentAiSuggestTuition": MessageLookupByLibrary.simpleMessage(
      "Tháng này còn học phí nào cần đóng?",
    ),
    "parentAiSuggestWeek": MessageLookupByLibrary.simpleMessage(
      "Tuần này con học thế nào?",
    ),
    "parentAiThinking": m53,
    "parentAiTitle": MessageLookupByLibrary.simpleMessage("Trợ lý"),
    "parentAlertHomework": MessageLookupByLibrary.simpleMessage("Bài tập"),
    "parentAlertPartialDetail": m54,
    "parentAlertPartialFirst": m55,
    "parentAlertPartialTag": MessageLookupByLibrary.simpleMessage(
      "Chưa đủ dữ liệu",
    ),
    "parentAnalyticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải phân tích học tập",
    ),
    "parentApiForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem thông tin này của con.",
    ),
    "parentApiLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được dữ liệu. Vui lòng thử lại.",
    ),
    "parentApiNotLinked": MessageLookupByLibrary.simpleMessage(
      "Tài khoản chưa liên kết (hoặc liên kết chưa kích hoạt) với con này.",
    ),
    "parentAttendanceCellLabel": m56,
    "parentAttendanceNotExcused": MessageLookupByLibrary.simpleMessage(
      "Chưa xin phép",
    ),
    "parentAttendanceRateUnit": MessageLookupByLibrary.simpleMessage(
      "chuyên cần",
    ),
    "parentAttendanceRequestLate": MessageLookupByLibrary.simpleMessage(
      "Xin phép bổ sung",
    ),
    "parentAttendanceSentRequests": m57,
    "parentAttendanceSentRequestsPlain": MessageLookupByLibrary.simpleMessage(
      "Đơn đã gửi",
    ),
    "parentAttendanceSessionsUnit": MessageLookupByLibrary.simpleMessage(
      "buổi",
    ),
    "parentAttendanceStatSessions": MessageLookupByLibrary.simpleMessage(
      "Số buổi",
    ),
    "parentAttendanceSummarySub": m58,
    "parentBuyAddCourse": MessageLookupByLibrary.simpleMessage("Thêm khoá"),
    "parentBuyAlreadyAdded": MessageLookupByLibrary.simpleMessage("Đã thêm"),
    "parentBuyCancelOrder": MessageLookupByLibrary.simpleMessage("Huỷ đơn"),
    "parentBuyCancelOrderContent": m59,
    "parentBuyCancelOrderTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ đơn này?",
    ),
    "parentBuyChange": MessageLookupByLibrary.simpleMessage("Đổi"),
    "parentBuyChangeClass": MessageLookupByLibrary.simpleMessage("Đổi lớp"),
    "parentBuyClassFrom": m60,
    "parentBuyClassFull": MessageLookupByLibrary.simpleMessage("Hết chỗ"),
    "parentBuyClassMissing": MessageLookupByLibrary.simpleMessage(
      "Chưa chọn lớp",
    ),
    "parentBuyClassSeats": m61,
    "parentBuyClose": MessageLookupByLibrary.simpleMessage("Đóng"),
    "parentBuyCouponApplied": m62,
    "parentBuyCouponApply": MessageLookupByLibrary.simpleMessage("Áp dụng"),
    "parentBuyCouponHint": MessageLookupByLibrary.simpleMessage(
      "Xét theo tài khoản của con khi tạo đơn",
    ),
    "parentBuyCouponLabel": MessageLookupByLibrary.simpleMessage("Mã giảm giá"),
    "parentBuyCouponPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Nhập mã",
    ),
    "parentBuyCouponRemove": MessageLookupByLibrary.simpleMessage("Bỏ"),
    "parentBuyCreateOrder": MessageLookupByLibrary.simpleMessage("Tạo đơn"),
    "parentBuyDiscountAtCheckout": MessageLookupByLibrary.simpleMessage(
      "Tính khi tạo đơn",
    ),
    "parentBuyEnrolledFree": MessageLookupByLibrary.simpleMessage(
      "Đã đăng ký khoá cho con.",
    ),
    "parentBuyErrorClassFull": MessageLookupByLibrary.simpleMessage(
      "Lớp đã chọn vừa hết chỗ. Hãy chọn lớp khác.",
    ),
    "parentBuyErrorClassNotOpen": MessageLookupByLibrary.simpleMessage(
      "Lớp đã chọn không còn mở đăng ký. Hãy chọn lớp khác.",
    ),
    "parentBuyErrorClassRequired": MessageLookupByLibrary.simpleMessage(
      "Khoá này học theo lớp. Hãy chọn lớp cho con.",
    ),
    "parentBuyErrorCoupon": MessageLookupByLibrary.simpleMessage(
      "Mã giảm giá không hợp lệ hoặc con không dùng được mã này.",
    ),
    "parentBuyErrorCouponFirstOrder": MessageLookupByLibrary.simpleMessage(
      "Mã này chỉ áp dụng cho đơn đầu tiên của con.",
    ),
    "parentBuyErrorCouponUsed": MessageLookupByLibrary.simpleMessage(
      "Mã giảm giá đã hết lượt dùng của con.",
    ),
    "parentBuyErrorEnrolled": MessageLookupByLibrary.simpleMessage(
      "Con đã học khoá này rồi.",
    ),
    "parentBuyErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Chưa xử lý được đơn, vui lòng thử lại.",
    ),
    "parentBuyErrorIdempotencyMismatch": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu trùng với lần gửi trước nhưng khác nội dung. Hãy tải lại rồi đặt đơn lần nữa.",
    ),
    "parentBuyErrorInProgress": MessageLookupByLibrary.simpleMessage(
      "Đơn trước vẫn đang được tạo. Vui lòng chờ giây lát.",
    ),
    "parentBuyErrorNoPermission": MessageLookupByLibrary.simpleMessage(
      "Con chưa cho phép bạn thanh toán hộ. Nhờ con bật quyền \"Thanh toán\" cho phụ huynh.",
    ),
    "parentBuyErrorNotCancellable": MessageLookupByLibrary.simpleMessage(
      "Đơn này không còn huỷ được.",
    ),
    "parentBuyErrorNotForSale": MessageLookupByLibrary.simpleMessage(
      "Có khoá trong đơn đã ngừng bán.",
    ),
    "parentBuyErrorNotPurchaser": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ huỷ được đơn do chính bạn mua cho con.",
    ),
    "parentBuyErrorOrderOpen": MessageLookupByLibrary.simpleMessage(
      "Con đang có đơn chưa thanh toán cho khoá này. Thanh toán đơn đó ở tab Học phí.",
    ),
    "parentBuyErrorScheduleConflict": MessageLookupByLibrary.simpleMessage(
      "Lớp này trùng giờ với lịch học của con. Hãy chọn lớp khác.",
    ),
    "parentBuyErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Hãy chọn từ 1 đến 10 khoá hợp lệ.",
    ),
    "parentBuyErrorVerifying": MessageLookupByLibrary.simpleMessage(
      "Đơn đang được đối chiếu với ngân hàng. Vui lòng kiểm tra lại sau ít phút.",
    ),
    "parentBuyFor": m63,
    "parentBuyForChildCta": MessageLookupByLibrary.simpleMessage("Mua cho con"),
    "parentBuyMissingClass": m64,
    "parentBuyNoCourse": MessageLookupByLibrary.simpleMessage(
      "Chưa chọn khoá nào.",
    ),
    "parentBuyNoOpenClass": MessageLookupByLibrary.simpleMessage(
      "Chưa có lớp đang mở",
    ),
    "parentBuyNoOpenClassHint": MessageLookupByLibrary.simpleMessage(
      "Khoá này hiện không nhận đăng ký.",
    ),
    "parentBuyNoteHint": MessageLookupByLibrary.simpleMessage("Không bắt buộc"),
    "parentBuyNoteLabel": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "parentBuyOrderCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ đơn.",
    ),
    "parentBuyOrderedByParent": m65,
    "parentBuyPickChild": MessageLookupByLibrary.simpleMessage(
      "Mua cho con nào?",
    ),
    "parentBuyPickClass": MessageLookupByLibrary.simpleMessage("Chọn lớp"),
    "parentBuyPickClassConfirm": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp",
    ),
    "parentBuyPickClassTitle": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp học",
    ),
    "parentBuyRemoveCourse": MessageLookupByLibrary.simpleMessage("Bỏ khoá"),
    "parentBuySearchEmpty": MessageLookupByLibrary.simpleMessage(
      "Không có khoá phù hợp",
    ),
    "parentBuySearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm tên khoá học",
    ),
    "parentBuySearchIdle": MessageLookupByLibrary.simpleMessage(
      "Nhập tên khoá để tìm",
    ),
    "parentBuySelectedCourses": m66,
    "parentBuySelfPaced": MessageLookupByLibrary.simpleMessage("Tự học"),
    "parentBuyTitle": MessageLookupByLibrary.simpleMessage("Mua khoá cho con"),
    "parentBuyTotalCourses": m67,
    "parentChildAll": m68,
    "parentChildAllHomeOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ ở Trang chủ",
    ),
    "parentChildBarHint": MessageLookupByLibrary.simpleMessage(
      "Đổi con đang xem",
    ),
    "parentChildDefaultName": MessageLookupByLibrary.simpleMessage("Con"),
    "parentChildLinkMore": MessageLookupByLibrary.simpleMessage(
      "Liên kết thêm hồ sơ con",
    ),
    "parentChildNoName": MessageLookupByLibrary.simpleMessage("Chưa có tên"),
    "parentChildPickerTitle": MessageLookupByLibrary.simpleMessage("Đang xem"),
    "parentChildrenEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Liên kết hồ sơ con để theo dõi tiến độ học tập",
    ),
    "parentChildrenEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có hồ sơ con nào",
    ),
    "parentChildrenLinkedTitle": MessageLookupByLibrary.simpleMessage(
      "Đã liên kết",
    ),
    "parentChildrenPendingTitle": MessageLookupByLibrary.simpleMessage(
      "Đang chờ",
    ),
    "parentChildrenRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu",
    ),
    "parentClassAttendanceAbsent": MessageLookupByLibrary.simpleMessage("Vắng"),
    "parentClassAttendanceExcused": MessageLookupByLibrary.simpleMessage(
      "Vắng có phép",
    ),
    "parentClassAttendanceLate": MessageLookupByLibrary.simpleMessage(
      "Đi muộn",
    ),
    "parentClassAttendancePresent": MessageLookupByLibrary.simpleMessage(
      "Có mặt",
    ),
    "parentClassDefaultName": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "parentClassHasRecording": MessageLookupByLibrary.simpleMessage(
      "Có video xem lại",
    ),
    "parentClassMetricAttendance": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "parentClassNoClassesMessage": m69,
    "parentClassNoSessions": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có buổi học nào.",
    ),
    "parentClassNoTeacher": MessageLookupByLibrary.simpleMessage(
      "Chưa có giáo viên phụ trách",
    ),
    "parentClassNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy lớp học",
    ),
    "parentClassNotFoundMessage": MessageLookupByLibrary.simpleMessage(
      "Lớp này không thuộc về con hoặc không còn khả dụng.",
    ),
    "parentClassQuizScore": m70,
    "parentClassSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã hủy",
    ),
    "parentClassSessionCompleted": MessageLookupByLibrary.simpleMessage(
      "Đã học",
    ),
    "parentClassSessionInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "parentClassSessionToday": MessageLookupByLibrary.simpleMessage(
      "Vừa hoàn thành",
    ),
    "parentClassSessionUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp diễn ra",
    ),
    "parentCopySummary": MessageLookupByLibrary.simpleMessage(
      "Sao chép tóm tắt",
    ),
    "parentCourseChildLearning": m71,
    "parentCourseDefaultName": MessageLookupByLibrary.simpleMessage("Khóa học"),
    "parentCourseLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải thông tin khóa học. Vui lòng thử lại.",
    ),
    "parentCoursePendingOrder": m72,
    "parentCourseProgressLabel": MessageLookupByLibrary.simpleMessage(
      "Tiến độ khóa học",
    ),
    "parentCourseStudying": MessageLookupByLibrary.simpleMessage("Đang học"),
    "parentCourseTrialLesson": MessageLookupByLibrary.simpleMessage("Học thử"),
    "parentDemoDataBadge": MessageLookupByLibrary.simpleMessage("Dữ liệu demo"),
    "parentDrawerAbsence": MessageLookupByLibrary.simpleMessage(
      "Xin phép nghỉ",
    ),
    "parentDrawerAttendance": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "parentDrawerGroupContact": MessageLookupByLibrary.simpleMessage(
      "Liên lạc",
    ),
    "parentDrawerGroupTrack": MessageLookupByLibrary.simpleMessage(
      "Theo dõi con",
    ),
    "parentDrawerGroupTuition": MessageLookupByLibrary.simpleMessage("Học phí"),
    "parentDrawerInsights": MessageLookupByLibrary.simpleMessage(
      "Phân tích & nhận xét",
    ),
    "parentDrawerOrders": MessageLookupByLibrary.simpleMessage("Đơn & học phí"),
    "parentDrawerPaymentHistory": MessageLookupByLibrary.simpleMessage(
      "Lịch sử giao dịch",
    ),
    "parentDrawerTeachers": MessageLookupByLibrary.simpleMessage(
      "Giáo viên của con",
    ),
    "parentEvalAverage": MessageLookupByLibrary.simpleMessage("Điểm TB"),
    "parentEvalChatMessages": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn chat",
    ),
    "parentEvalComment": MessageLookupByLibrary.simpleMessage("Nhận xét"),
    "parentEvalComponents": MessageLookupByLibrary.simpleMessage("Thành phần"),
    "parentEvalComprehension": MessageLookupByLibrary.simpleMessage("Hiểu bài"),
    "parentEvalDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá buổi",
    ),
    "parentEvalDiscipline": MessageLookupByLibrary.simpleMessage("Kỷ luật"),
    "parentEvalEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có đánh giá. Đánh giá có sau khi con học xong một buổi video hoặc livestream.",
    ),
    "parentEvalEngagement": MessageLookupByLibrary.simpleMessage("Tương tác"),
    "parentEvalFocus": MessageLookupByLibrary.simpleMessage("Tập trung"),
    "parentEvalHidden": MessageLookupByLibrary.simpleMessage("Ẩn"),
    "parentEvalLateEarly": MessageLookupByLibrary.simpleMessage(
      "Vào trễ / ra sớm",
    ),
    "parentEvalLateEarlyValue": m73,
    "parentEvalListTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá buổi học",
    ),
    "parentEvalLoadMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "parentEvalMetrics": MessageLookupByLibrary.simpleMessage("Chỉ số"),
    "parentEvalMinutes": MessageLookupByLibrary.simpleMessage("Phút học"),
    "parentEvalNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Rủi ro cao",
    ),
    "parentEvalNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đánh giá này.",
    ),
    "parentEvalNoteHint": MessageLookupByLibrary.simpleMessage(
      "Con nhận được thông báo khi bạn lưu",
    ),
    "parentEvalNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Lời nhắn cho con",
    ),
    "parentEvalNotePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Động viên hoặc nhắc con",
    ),
    "parentEvalNoteSavedAt": m74,
    "parentEvalNoteSaving": MessageLookupByLibrary.simpleMessage("Đang lưu…"),
    "parentEvalNoteTooLong": m75,
    "parentEvalOverall": MessageLookupByLibrary.simpleMessage("Điểm tổng"),
    "parentEvalParentActions": MessageLookupByLibrary.simpleMessage(
      "Gợi ý cho phụ huynh",
    ),
    "parentEvalPauses": MessageLookupByLibrary.simpleMessage("Số lần tạm dừng"),
    "parentEvalRecent": MessageLookupByLibrary.simpleMessage("Gần đây"),
    "parentEvalRegenerate": MessageLookupByLibrary.simpleMessage(
      "Tạo lại đánh giá",
    ),
    "parentEvalRegenerateLimited": MessageLookupByLibrary.simpleMessage(
      "Đánh giá vừa được tạo lại. Vui lòng đợi ít phút.",
    ),
    "parentEvalRegenerateLimitedButton": MessageLookupByLibrary.simpleMessage(
      "Thử lại sau ít phút",
    ),
    "parentEvalRegenerated": MessageLookupByLibrary.simpleMessage(
      "Đã tạo lại đánh giá.",
    ),
    "parentEvalRewinds": MessageLookupByLibrary.simpleMessage("Số lần tua lại"),
    "parentEvalRisk": MessageLookupByLibrary.simpleMessage("Rủi ro"),
    "parentEvalRiskHigh": MessageLookupByLibrary.simpleMessage("Rủi ro cao"),
    "parentEvalRiskLow": MessageLookupByLibrary.simpleMessage("Thấp"),
    "parentEvalRiskMedium": MessageLookupByLibrary.simpleMessage("Trung bình"),
    "parentEvalRiskShortHigh": MessageLookupByLibrary.simpleMessage("Cao"),
    "parentEvalRiskShortMedium": MessageLookupByLibrary.simpleMessage("TB"),
    "parentEvalSourceLive": MessageLookupByLibrary.simpleMessage("Livestream"),
    "parentEvalSourceVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "parentEvalTabSwitches": MessageLookupByLibrary.simpleMessage(
      "Số lần rời tab",
    ),
    "parentEvalTotal": m76,
    "parentEvalUnread": MessageLookupByLibrary.simpleMessage("Chưa xem"),
    "parentEvalUntitled": MessageLookupByLibrary.simpleMessage("Buổi học"),
    "parentHome": MessageLookupByLibrary.simpleMessage("Trang chủ"),
    "parentHomeAbsentClass": m77,
    "parentHomeActionLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải danh sách cần xử lý",
    ),
    "parentHomeAllClear": MessageLookupByLibrary.simpleMessage(
      "Mọi thứ ổn, không có việc cần làm",
    ),
    "parentHomeAnalyticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải phân tích học tập",
    ),
    "parentHomeAvgScoreLabel": MessageLookupByLibrary.simpleMessage("điểm TB"),
    "parentHomeChildrenStudyToday": m78,
    "parentHomeChildrenSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Danh sách con có thể chưa được cập nhật.",
    ),
    "parentHomeGradedClassesLabel": MessageLookupByLibrary.simpleMessage(
      "lớp có điểm",
    ),
    "parentHomeGreetingFamily": m79,
    "parentHomeGreetingName": m80,
    "parentHomeLatestComment": MessageLookupByLibrary.simpleMessage(
      "Nhận xét mới",
    ),
    "parentHomeLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Không tải được",
    ),
    "parentHomeNextSession": MessageLookupByLibrary.simpleMessage(
      "Buổi tiếp theo",
    ),
    "parentHomeNoChildAction": MessageLookupByLibrary.simpleMessage(
      "Liên kết con",
    ),
    "parentHomeNoChildBody": MessageLookupByLibrary.simpleMessage(
      "Liên kết để theo dõi việc học của con.",
    ),
    "parentHomeNoChildTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa liên kết con",
    ),
    "parentHomeShortcutAbsence": MessageLookupByLibrary.simpleMessage(
      "Xin phép",
    ),
    "parentHomeShortcutHomework": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "parentHomeShortcutMessage": MessageLookupByLibrary.simpleMessage(
      "Nhắn GV",
    ),
    "parentHomeThisWeek": MessageLookupByLibrary.simpleMessage("Tuần này"),
    "parentHomeTodayEmpty": MessageLookupByLibrary.simpleMessage(
      "Hôm nay không có buổi học",
    ),
    "parentHomeTodayTitle": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "parentHomeTodoAllTitle": m81,
    "parentHomeTodoTitle": MessageLookupByLibrary.simpleMessage("Cần xử lý"),
    "parentHomeTuitionAmount": m82,
    "parentHomeViewAllCount": m83,
    "parentHomeViewInsights": MessageLookupByLibrary.simpleMessage("Phân tích"),
    "parentHomeViewSchedule": MessageLookupByLibrary.simpleMessage("Xem lịch"),
    "parentHomeWeekNoSession": MessageLookupByLibrary.simpleMessage(
      "Không có buổi",
    ),
    "parentHomeWeekSessions": m84,
    "parentHomeWeekTitle": MessageLookupByLibrary.simpleMessage("Tuần này"),
    "parentHomeWeekUpcoming": MessageLookupByLibrary.simpleMessage("Sắp học"),
    "parentHomeworkAllClearBody": m85,
    "parentHomeworkDaysLeft": m86,
    "parentHomeworkDetailLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được thông tin bài tập",
    ),
    "parentHomeworkDetailNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy thông tin bài tập",
    ),
    "parentHomeworkDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết bài tập",
    ),
    "parentHomeworkDueAt": m87,
    "parentHomeworkEmptyAllMessage": m88,
    "parentHomeworkEmptyAllTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài tập nào",
    ),
    "parentHomeworkEmptyFilterMessage": MessageLookupByLibrary.simpleMessage(
      "Hiện không có bài tập nào phù hợp với bộ lọc đã chọn.",
    ),
    "parentHomeworkEmptyFilterTitle": MessageLookupByLibrary.simpleMessage(
      "Không có bài tập trong mục này",
    ),
    "parentHomeworkEmptyOverdueMessage": MessageLookupByLibrary.simpleMessage(
      "Danh sách chưa tải đủ nên có thể vẫn còn bài quá hạn chưa hiển thị.",
    ),
    "parentHomeworkEmptyOverdueTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa thấy bài quá hạn trong phần đã tải",
    ),
    "parentHomeworkExpiredAt": m89,
    "parentHomeworkFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "parentHomeworkFilterOverdue": MessageLookupByLibrary.simpleMessage(
      "Quá hạn",
    ),
    "parentHomeworkFilterSubmitted": MessageLookupByLibrary.simpleMessage(
      "Đã nộp",
    ),
    "parentHomeworkGradedResult": MessageLookupByLibrary.simpleMessage(
      "KẾT QUẢ ĐÃ CHẤM",
    ),
    "parentHomeworkHoursLeft": m90,
    "parentHomeworkLastSubmitted": m91,
    "parentHomeworkListLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách bài tập",
    ),
    "parentHomeworkListLoadFailedMessage": MessageLookupByLibrary.simpleMessage(
      "Vui lòng kiểm tra kết nối hoặc quyền xem của phụ huynh rồi thử lại.",
    ),
    "parentHomeworkNoDueDate": MessageLookupByLibrary.simpleMessage(
      "Chưa có hạn nộp",
    ),
    "parentHomeworkNoOverdue": MessageLookupByLibrary.simpleMessage(
      "Không có bài tập nào quá hạn",
    ),
    "parentHomeworkNoRequirements": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu đề bài cho phụ huynh.",
    ),
    "parentHomeworkNoSubmission": MessageLookupByLibrary.simpleMessage(
      "Con chưa nộp bài",
    ),
    "parentHomeworkOverdueDays": m92,
    "parentHomeworkOverdueUnderOneDay": MessageLookupByLibrary.simpleMessage(
      "Quá hạn dưới 1 ngày",
    ),
    "parentHomeworkPartialNotice": m93,
    "parentHomeworkShowingFirst": m94,
    "parentHomeworkShowingOf": m95,
    "parentHomeworkStatusAwaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Đã nộp, chờ chấm",
    ),
    "parentHomeworkStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành",
    ),
    "parentHomeworkStatusGradingError": MessageLookupByLibrary.simpleMessage(
      "Lỗi chấm, đang xử lý lại",
    ),
    "parentHomeworkStatusNotPassed": MessageLookupByLibrary.simpleMessage(
      "Đã nộp, chưa đạt",
    ),
    "parentHomeworkStatusNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Chưa nộp",
    ),
    "parentHomeworkStatusOverdueNotSubmitted":
        MessageLookupByLibrary.simpleMessage("Quá hạn, chưa nộp"),
    "parentHomeworkSubmissionCount": m96,
    "parentHomeworkTagCompleted": MessageLookupByLibrary.simpleMessage(
      "HOÀN THÀNH",
    ),
    "parentHomeworkTagDueOn": m97,
    "parentHomeworkTagExpired": MessageLookupByLibrary.simpleMessage(
      "ĐÃ HẾT HẠN",
    ),
    "parentHomeworkTagNoDue": MessageLookupByLibrary.simpleMessage(
      "KHÔNG CÓ HẠN",
    ),
    "parentHomeworkTagOverdue": MessageLookupByLibrary.simpleMessage("QUÁ HẠN"),
    "parentHomeworkTagUrgent": MessageLookupByLibrary.simpleMessage(
      "CẦN NỘP GẤP",
    ),
    "parentHomeworkTestCasesPassed": m98,
    "parentHomeworkTitle": MessageLookupByLibrary.simpleMessage(
      "Bài tập về nhà",
    ),
    "parentHomeworkUnderOneHourLeft": MessageLookupByLibrary.simpleMessage(
      "Còn dưới 1 giờ",
    ),
    "parentHomeworkUntitled": MessageLookupByLibrary.simpleMessage(
      "Bài tập chưa có tiêu đề",
    ),
    "parentInboxEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Hệ thống chưa cung cấp nhận xét và báo cáo tuần theo từng con.",
    ),
    "parentInboxEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu phân tích cho con",
    ),
    "parentInboxRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể làm mới hộp thư. Vui lòng thử lại.",
    ),
    "parentInsightAttention": MessageLookupByLibrary.simpleMessage("Cần chú ý"),
    "parentInsightBreakthrough": MessageLookupByLibrary.simpleMessage(
      "Tiến bộ vượt bậc",
    ),
    "parentInsightReward": MessageLookupByLibrary.simpleMessage("Khen thưởng"),
    "parentInsightsAttendanceRate": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "parentInsightsAverageScore": MessageLookupByLibrary.simpleMessage(
      "Điểm TB",
    ),
    "parentInsightsByBucket": MessageLookupByLibrary.simpleMessage(
      "Chi tiết theo mốc",
    ),
    "parentInsightsCriteria": MessageLookupByLibrary.simpleMessage("Tiêu chí"),
    "parentInsightsNoDataMessage": MessageLookupByLibrary.simpleMessage(
      "Hệ thống chưa cung cấp báo cáo tuần, xu hướng và nhận xét chuyên sâu cho phụ huynh. Xem điểm và tiến độ khóa học ở các mục khác.",
    ),
    "parentInsightsNoNotes": MessageLookupByLibrary.simpleMessage(
      "Không có cảnh báo nào trong kỳ này.",
    ),
    "parentInsightsNotes": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "parentInsightsOverdue": MessageLookupByLibrary.simpleMessage(
      "Bài quá hạn",
    ),
    "parentInsightsPeriodMonth": MessageLookupByLibrary.simpleMessage(
      "4 tuần gần nhất",
    ),
    "parentInsightsPeriodWeek": MessageLookupByLibrary.simpleMessage(
      "7 ngày gần nhất",
    ),
    "parentInsightsPrevious": m99,
    "parentInsightsRuleBased": MessageLookupByLibrary.simpleMessage(
      "Số liệu tính theo luật từ điểm, bài nộp và điểm danh (không dùng AI).",
    ),
    "parentInsightsSeries": MessageLookupByLibrary.simpleMessage(
      "Diễn biến trong kỳ",
    ),
    "parentInsightsStreakDays": m100,
    "parentInsightsSubmitted": MessageLookupByLibrary.simpleMessage(
      "Bài đã nộp",
    ),
    "parentInsightsSubmittedCount": m101,
    "parentInsightsSummary": MessageLookupByLibrary.simpleMessage(
      "Nhận xét chung",
    ),
    "parentInsightsTabReport": MessageLookupByLibrary.simpleMessage("Nhận xét"),
    "parentInsightsTabScores": MessageLookupByLibrary.simpleMessage("Điểm số"),
    "parentInsightsTabTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "parentInsightsTabWeekly": MessageLookupByLibrary.simpleMessage(
      "Theo tuần",
    ),
    "parentLabelUnavailable": m102,
    "parentLearnDueLabel": MessageLookupByLibrary.simpleMessage("Hạn nộp"),
    "parentLearnFilterToSubmit": MessageLookupByLibrary.simpleMessage(
      "Cần nộp",
    ),
    "parentLearnHeroNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Bài chưa nộp",
    ),
    "parentLearnHomeroomNote": MessageLookupByLibrary.simpleMessage(
      "Chủ nhiệm nhận xét",
    ),
    "parentLearnHomeworkAwaitingReview": m103,
    "parentLearnHomeworkAwaitingReviewHint":
        MessageLookupByLibrary.simpleMessage("Đã nộp, chờ chấm hoặc chưa đạt"),
    "parentLearnHomeworkNotSubmitted": m104,
    "parentLearnHomeworkOverdue": m105,
    "parentLearnHomeworkToSubmit": m106,
    "parentLearnLiveHint": MessageLookupByLibrary.simpleMessage(
      "Đang phát, sắp tới, đã học",
    ),
    "parentLearnRecommendedTitle": MessageLookupByLibrary.simpleMessage(
      "Khoá học gợi ý",
    ),
    "parentLearnRemindChild": MessageLookupByLibrary.simpleMessage("Nhắc con"),
    "parentLearnSectionChildWork": MessageLookupByLibrary.simpleMessage(
      "Bài nộp của con",
    ),
    "parentLearnSectionClasses": MessageLookupByLibrary.simpleMessage(
      "Lớp đang học",
    ),
    "parentLearnSectionCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá trực tuyến",
    ),
    "parentLearnSectionHomework": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "parentLearnSectionInsights": MessageLookupByLibrary.simpleMessage(
      "Phân tích",
    ),
    "parentLearnSectionRequirements": MessageLookupByLibrary.simpleMessage(
      "Đề bài",
    ),
    "parentLearnSectionSessions": MessageLookupByLibrary.simpleMessage(
      "Buổi học",
    ),
    "parentLearnSectionSuggestions": MessageLookupByLibrary.simpleMessage(
      "Gợi ý",
    ),
    "parentLearnSeeMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "parentLearnSessionEvalsHint": MessageLookupByLibrary.simpleMessage(
      "Nhận xét AI sau mỗi buổi",
    ),
    "parentLearnStatAverage": MessageLookupByLibrary.simpleMessage(
      "tiến độ TB",
    ),
    "parentLearnStatEnrolled": MessageLookupByLibrary.simpleMessage(
      "khoá đã ghi danh",
    ),
    "parentLearnStatSessions": MessageLookupByLibrary.simpleMessage("buổi"),
    "parentLearnSubmissionLabel": MessageLookupByLibrary.simpleMessage(
      "Nộp bài",
    ),
    "parentLearnTabReport": MessageLookupByLibrary.simpleMessage("Nhận xét"),
    "parentLearnTabScores": MessageLookupByLibrary.simpleMessage("Điểm số"),
    "parentLearnTabTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "parentLearnTabWeekly": MessageLookupByLibrary.simpleMessage("Theo tuần"),
    "parentLearnViewSuggested": MessageLookupByLibrary.simpleMessage(
      "Xem khoá gợi ý",
    ),
    "parentLearning": MessageLookupByLibrary.simpleMessage("Học tập"),
    "parentLearningClassCount": m107,
    "parentLearningLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải dữ liệu học tập. Vui lòng thử lại.",
    ),
    "parentLearningNewInsights": m108,
    "parentLearningNoClasses": MessageLookupByLibrary.simpleMessage(
      "Chưa có lớp học nào",
    ),
    "parentLearningNoCourseProgress": MessageLookupByLibrary.simpleMessage(
      "Chưa có tiến độ khóa học",
    ),
    "parentLearningNoPendingHomework": MessageLookupByLibrary.simpleMessage(
      "Không có bài tập nào cần nộp",
    ),
    "parentLearningNoSuggestedTopic": MessageLookupByLibrary.simpleMessage(
      "Chưa có chuyên đề đề xuất mới",
    ),
    "parentLearningOverdueSoon": m109,
    "parentLearningTitle": MessageLookupByLibrary.simpleMessage(
      "Học tập của con",
    ),
    "parentLinkCancelFailed": MessageLookupByLibrary.simpleMessage(
      "Không huỷ được yêu cầu, vui lòng thử lại.",
    ),
    "parentLinkCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Huỷ yêu cầu",
    ),
    "parentLinkCancelRequestContent": m110,
    "parentLinkCancelRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ yêu cầu liên kết?",
    ),
    "parentLinkCancelledOn": m111,
    "parentLinkChild": MessageLookupByLibrary.simpleMessage(
      "Liên kết hồ sơ con",
    ),
    "parentLinkChildUnlinked": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ liên kết với con.",
    ),
    "parentLinkCooldownUntil": m112,
    "parentLinkDobHelper": MessageLookupByLibrary.simpleMessage(
      "Thay ngày sinh trong hồ sơ của con khi con xác nhận. Con dưới 18 tuổi không tự tắt quyền xem hay tự huỷ liên kết được.",
    ),
    "parentLinkDobHint": MessageLookupByLibrary.simpleMessage(
      "Chạm để chọn ngày",
    ),
    "parentLinkDobLabel": MessageLookupByLibrary.simpleMessage(
      "Ngày sinh của con",
    ),
    "parentLinkDobRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn ngày sinh của con.",
    ),
    "parentLinkEmailHelper": MessageLookupByLibrary.simpleMessage(
      "Con cần xác nhận trong app.",
    ),
    "parentLinkEmailHint": MessageLookupByLibrary.simpleMessage(
      "vd: con@example.com",
    ),
    "parentLinkEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập đúng email tài khoản học sinh của con.",
    ),
    "parentLinkEmailLabel": MessageLookupByLibrary.simpleMessage(
      "Email của con",
    ),
    "parentLinkEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập email tài khoản học sinh của con.",
    ),
    "parentLinkLoadSentFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được yêu cầu đã gửi.",
    ),
    "parentLinkMessageLabel": MessageLookupByLibrary.simpleMessage(
      "Lời nhắn cho con (không bắt buộc)",
    ),
    "parentLinkMessageTooLong": m113,
    "parentLinkPendingSentOn": m114,
    "parentLinkRejectedOn": m115,
    "parentLinkRelationshipLabel": MessageLookupByLibrary.simpleMessage(
      "Bạn là",
    ),
    "parentLinkRelationshipRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn mối quan hệ với con.",
    ),
    "parentLinkRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ yêu cầu liên kết.",
    ),
    "parentLinkRequestSent": MessageLookupByLibrary.simpleMessage(
      "Đã gửi yêu cầu liên kết. Con cần đăng nhập và xác nhận.",
    ),
    "parentLinkResend": MessageLookupByLibrary.simpleMessage("Gửi lại"),
    "parentLinkResendNeedsDob": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu cũ chưa có ngày sinh của con. Hãy gửi yêu cầu mới và nhập ngày sinh.",
    ),
    "parentLinkSendFailed": MessageLookupByLibrary.simpleMessage(
      "Không gửi được yêu cầu, vui lòng thử lại.",
    ),
    "parentLinkSendRateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi quá nhiều yêu cầu liên kết. Vui lòng thử lại sau.",
    ),
    "parentLinkSendTitle": MessageLookupByLibrary.simpleMessage(
      "Gửi yêu cầu liên kết",
    ),
    "parentLinkStatusCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "parentLinkStatusPending": MessageLookupByLibrary.simpleMessage(
      "Đang chờ con xác nhận",
    ),
    "parentLinkStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Bị từ chối",
    ),
    "parentLinkUnlinkFailed": MessageLookupByLibrary.simpleMessage(
      "Không huỷ được liên kết, vui lòng thử lại.",
    ),
    "parentLiveEmpty": MessageLookupByLibrary.simpleMessage(
      "Con chưa có buổi live nào.",
    ),
    "parentLiveHasEvaluation": MessageLookupByLibrary.simpleMessage(
      "Có đánh giá",
    ),
    "parentLiveHasRecording": MessageLookupByLibrary.simpleMessage(
      "Có bản ghi",
    ),
    "parentLiveSectionEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "parentLiveSectionNow": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "parentLiveSectionUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp tới",
    ),
    "parentLiveStatusCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "parentLiveStatusDone": MessageLookupByLibrary.simpleMessage("Đã học"),
    "parentLiveStatusEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "parentLiveStatusLive": MessageLookupByLibrary.simpleMessage("Đang phát"),
    "parentLiveStatusUpcoming": MessageLookupByLibrary.simpleMessage("Sắp tới"),
    "parentLiveSummarySubtitle": m116,
    "parentLiveTitle": MessageLookupByLibrary.simpleMessage("Buổi live"),
    "parentLiveUntitled": MessageLookupByLibrary.simpleMessage("Buổi live"),
    "parentLiveViewEval": MessageLookupByLibrary.simpleMessage("Xem"),
    "parentLoadErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Đã có lỗi xảy ra. Vui lòng thử lại.",
    ),
    "parentLoadErrorHomeUnknown": MessageLookupByLibrary.simpleMessage(
      "Không thể tải dữ liệu lúc này.",
    ),
    "parentLoadErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.",
    ),
    "parentLoadErrorScheduleUnknown": MessageLookupByLibrary.simpleMessage(
      "Không thể tải lịch học. Vui lòng bấm \"Thử lại\".",
    ),
    "parentLoadErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Kết nối quá thời gian. Vui lòng kiểm tra lại mạng và thử lại.",
    ),
    "parentLoadErrorUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
    ),
    "parentManageChildren": MessageLookupByLibrary.simpleMessage("Quản lý con"),
    "parentManageChildrenError": m117,
    "parentMaterialNoLink": m118,
    "parentMessageTeacher": MessageLookupByLibrary.simpleMessage("Nhắn tin"),
    "parentNavAccount": MessageLookupByLibrary.simpleMessage("Tài khoản"),
    "parentNavSchedule": MessageLookupByLibrary.simpleMessage("Lịch"),
    "parentNetworkErrorRetry": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra kết nối mạng rồi thử lại.",
    ),
    "parentNo": MessageLookupByLibrary.simpleMessage("Không"),
    "parentOnline": MessageLookupByLibrary.simpleMessage("Trực tuyến"),
    "parentP1InsightAttendanceDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem điểm danh",
    ),
    "parentP1InsightGradesDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem điểm",
    ),
    "parentP1ScheduleAtCampus": MessageLookupByLibrary.simpleMessage(
      "Tại cơ sở",
    ),
    "parentP1ScheduleOngoing": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "parentP1ScheduleOnline": MessageLookupByLibrary.simpleMessage(
      "Trực tuyến",
    ),
    "parentP1ScheduleRoom": m119,
    "parentP1TimetableDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem lịch học của con",
    ),
    "parentP1TimetableEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu thời khoá biểu",
    ),
    "parentP1TimetableFrom": m120,
    "parentP1TimetableLiveTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi trực tuyến sắp tới",
    ),
    "parentP1TimetableLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được thời khoá biểu",
    ),
    "parentP1TimetableNotLinked": MessageLookupByLibrary.simpleMessage(
      "Con chưa được liên kết hoặc liên kết chưa kích hoạt",
    ),
    "parentP1TimetableRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "parentP1TimetableRoom": m121,
    "parentP1TimetableTitle": MessageLookupByLibrary.simpleMessage(
      "Thời khoá biểu hằng tuần",
    ),
    "parentP1TimetableUntil": m122,
    "parentP1UpcomingLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải lịch học lúc này",
    ),
    "parentP2AbsenceApproved": MessageLookupByLibrary.simpleMessage(
      "Đã cho phép",
    ),
    "parentP2AbsenceCancelAction": MessageLookupByLibrary.simpleMessage(
      "Huỷ đơn",
    ),
    "parentP2AbsenceCancelConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Giáo viên sẽ không duyệt đơn này nữa. Bạn có thể gửi đơn mới sau.",
    ),
    "parentP2AbsenceCancelConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ đơn xin phép?",
    ),
    "parentP2AbsenceCancelledNotice": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ đơn xin phép.",
    ),
    "parentP2AbsenceCancelledStatus": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ",
    ),
    "parentP2AbsenceCreatedNotice": MessageLookupByLibrary.simpleMessage(
      "Đã gửi đơn xin phép.",
    ),
    "parentP2AbsenceEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có đơn xin phép nào.",
    ),
    "parentP2AbsenceEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không có đơn nào ở trạng thái này.",
    ),
    "parentP2AbsenceFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "parentP2AbsenceKeep": MessageLookupByLibrary.simpleMessage("Giữ lại"),
    "parentP2AbsencePending": MessageLookupByLibrary.simpleMessage("Chờ duyệt"),
    "parentP2AbsenceReason": m123,
    "parentP2AbsenceRejected": MessageLookupByLibrary.simpleMessage(
      "Bị từ chối",
    ),
    "parentP2AbsenceReviewNote": m124,
    "parentP2AbsenceSentAt": m125,
    "parentP2AbsenceUnknownStatus": MessageLookupByLibrary.simpleMessage(
      "Không rõ",
    ),
    "parentP2AttendanceAbsent": MessageLookupByLibrary.simpleMessage("Vắng"),
    "parentP2AttendanceCheckIn": m126,
    "parentP2AttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu điểm danh.",
    ),
    "parentP2AttendanceExcused": MessageLookupByLibrary.simpleMessage(
      "Có phép",
    ),
    "parentP2AttendanceLate": MessageLookupByLibrary.simpleMessage("Trễ"),
    "parentP2AttendanceLateMinutes": m127,
    "parentP2AttendancePresent": MessageLookupByLibrary.simpleMessage("Có mặt"),
    "parentP2AttendanceUnknown": MessageLookupByLibrary.simpleMessage(
      "Chưa rõ",
    ),
    "parentP2ErrorAlreadyApproved": MessageLookupByLibrary.simpleMessage(
      "Buổi này đã được giáo viên cho phép vắng.",
    ),
    "parentP2ErrorCancel": MessageLookupByLibrary.simpleMessage(
      "Chưa huỷ được đơn, vui lòng thử lại.",
    ),
    "parentP2ErrorClassArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, không thể xin phép vắng.",
    ),
    "parentP2ErrorConfirmRequired": MessageLookupByLibrary.simpleMessage(
      "Con đã vắng nhiều buổi, cần xác nhận trước khi gửi đơn. Vui lòng thử lại.",
    ),
    "parentP2ErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "Đã có đơn đang chờ duyệt cho buổi này.",
    ),
    "parentP2ErrorLoad": MessageLookupByLibrary.simpleMessage(
      "Không tải được dữ liệu. Vui lòng thử lại.",
    ),
    "parentP2ErrorNoPermission": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem mục này của con.",
    ),
    "parentP2ErrorNotLinked": MessageLookupByLibrary.simpleMessage(
      "Liên kết với con chưa được kích hoạt hoặc đã bị huỷ.",
    ),
    "parentP2ErrorNotPending": MessageLookupByLibrary.simpleMessage(
      "Đơn này đã được xử lý, không thể huỷ.",
    ),
    "parentP2ErrorNotRequester": MessageLookupByLibrary.simpleMessage(
      "Đơn này do con tự gửi nên chỉ con huỷ được, giảng viên lớp sẽ duyệt.",
    ),
    "parentP2ErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đơn xin phép.",
    ),
    "parentP2ErrorSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã bị huỷ, không cần xin phép.",
    ),
    "parentP2ErrorSessionNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy buổi học này của con.",
    ),
    "parentP2ErrorSessionStarted": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã bắt đầu, chỉ xin phép được trước giờ học.",
    ),
    "parentP2ErrorSubmit": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi được đơn, vui lòng thử lại.",
    ),
    "parentP2ErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Thông tin chưa hợp lệ, vui lòng kiểm tra lại.",
    ),
    "parentP2FormHelper": MessageLookupByLibrary.simpleMessage(
      "Buổi đã huỷ hoặc đã có đơn thì không chọn được. Giáo viên của lớp sẽ duyệt đơn.",
    ),
    "parentP2FormNoSessions": MessageLookupByLibrary.simpleMessage(
      "Con chưa có buổi học nào sắp tới để xin phép.",
    ),
    "parentP2FormReasonHint": MessageLookupByLibrary.simpleMessage(
      "Ví dụ: Con bị sốt, xin nghỉ buổi này.",
    ),
    "parentP2FormReasonLabel": MessageLookupByLibrary.simpleMessage("Lý do"),
    "parentP2FormReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập lý do.",
    ),
    "parentP2FormReasonTooLong": m128,
    "parentP2FormSessionLabel": MessageLookupByLibrary.simpleMessage(
      "Chọn buổi học",
    ),
    "parentP2FormSessionRequested": MessageLookupByLibrary.simpleMessage(
      "Đã có đơn cho buổi này",
    ),
    "parentP2FormSessionRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn buổi học.",
    ),
    "parentP2FormSubmit": MessageLookupByLibrary.simpleMessage("Gửi đơn"),
    "parentP2LoadMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "parentP2NoData": MessageLookupByLibrary.simpleMessage("Chưa có dữ liệu"),
    "parentP2SessionNumber": m129,
    "parentP2SessionPast": MessageLookupByLibrary.simpleMessage("Đã diễn ra"),
    "parentP2StaleData": MessageLookupByLibrary.simpleMessage(
      "Chưa làm mới được, dữ liệu có thể đã cũ.",
    ),
    "parentP2UnknownClass": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "parentP3AiReportGenerating": MessageLookupByLibrary.simpleMessage(
      "Đang tổng hợp báo cáo…",
    ),
    "parentP3AiReportRefresh": MessageLookupByLibrary.simpleMessage("Làm mới"),
    "parentP3AiReportSourceOther": m130,
    "parentP3AiReportSourceRule": MessageLookupByLibrary.simpleMessage(
      "Tổng hợp tự động theo quy tắc cố định từ điểm số, điểm danh và thời gian học của con. Giảng viên không viết tay báo cáo này.",
    ),
    "parentP3AiReportUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chưa có báo cáo nhận xét cho kỳ này. Báo cáo được tạo khi con có đủ dữ liệu học tập.",
    ),
    "parentP3AiReportUpdatedAt": m131,
    "parentP3AverageFocus": MessageLookupByLibrary.simpleMessage(
      "TB điểm tập trung",
    ),
    "parentP3FocusNote": MessageLookupByLibrary.simpleMessage(
      "Điểm 0–100 tính tự động theo quy tắc từ hành vi khi xem bài video (thời gian xem, chuyển tab, ngừng thao tác).",
    ),
    "parentP3FocusOutOf100": m132,
    "parentP3FocusScoreTitle": MessageLookupByLibrary.simpleMessage(
      "Điểm tập trung (0–100)",
    ),
    "parentP3HoursMinutesValue": m133,
    "parentP3MetricAttendance": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "parentP3MetricAttitude": MessageLookupByLibrary.simpleMessage(
      "Thái độ học",
    ),
    "parentP3MetricFocus": MessageLookupByLibrary.simpleMessage(
      "Mức tập trung",
    ),
    "parentP3MetricProgress": MessageLookupByLibrary.simpleMessage(
      "Tiến độ so với mục tiêu",
    ),
    "parentP3MinutesValue": m134,
    "parentP3NoData": MessageLookupByLibrary.simpleMessage("Chưa có dữ liệu"),
    "parentP3NoFocusDataHint": MessageLookupByLibrary.simpleMessage(
      "Số liệu sẽ hiện khi con học bài video trên hệ thống.",
    ),
    "parentP3NoFocusScore": MessageLookupByLibrary.simpleMessage(
      "Chưa có phiên học đủ dài trong kỳ này để tính mức tập trung.",
    ),
    "parentP3NoScore": MessageLookupByLibrary.simpleMessage("Không có điểm"),
    "parentP3PeriodLabel": MessageLookupByLibrary.simpleMessage("Kỳ thống kê"),
    "parentP3RateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn thao tác quá nhanh, vui lòng thử lại sau ít giây.",
    ),
    "parentP3RiskHigh": MessageLookupByLibrary.simpleMessage(
      "Nguy cơ bỏ dở: cao",
    ),
    "parentP3RiskLow": MessageLookupByLibrary.simpleMessage(
      "Nguy cơ bỏ dở: thấp",
    ),
    "parentP3RiskMedium": MessageLookupByLibrary.simpleMessage(
      "Nguy cơ bỏ dở: trung bình",
    ),
    "parentP3StaleData": MessageLookupByLibrary.simpleMessage(
      "Không cập nhật được số liệu mới, đang hiển thị dữ liệu trước đó.",
    ),
    "parentP3StudyMinutesTitle": MessageLookupByLibrary.simpleMessage(
      "Thời gian học (phút)",
    ),
    "parentP3TotalMinutes": MessageLookupByLibrary.simpleMessage(
      "Tổng thời gian học",
    ),
    "parentP3Unavailable": MessageLookupByLibrary.simpleMessage(
      "Tính năng này tạm thời chưa khả dụng. Vui lòng thử lại sau.",
    ),
    "parentP4BankUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chưa tra được ngân hàng, vui lòng kiểm tra lại sau.",
    ),
    "parentP4Class": MessageLookupByLibrary.simpleMessage("Lớp"),
    "parentP4Discount": MessageLookupByLibrary.simpleMessage("Giảm giá"),
    "parentP4EmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không có đơn nào ở trạng thái này.",
    ),
    "parentP4FilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "parentP4HeaderTitle": MessageLookupByLibrary.simpleMessage("Học phí"),
    "parentP4LoadMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "parentP4NoData": MessageLookupByLibrary.simpleMessage("Chưa có dữ liệu"),
    "parentP4OrderDetail": MessageLookupByLibrary.simpleMessage("Chi tiết đơn"),
    "parentP4OrderNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đơn hàng này của con.",
    ),
    "parentP4OrderNumber": m135,
    "parentP4PaidAt": MessageLookupByLibrary.simpleMessage("Thanh toán lúc"),
    "parentP4StaleDetail": MessageLookupByLibrary.simpleMessage(
      "Chưa cập nhật được chi tiết đơn, đang hiển thị dữ liệu đã tải.",
    ),
    "parentP4StateFailed": MessageLookupByLibrary.simpleMessage(
      "Không thành công",
    ),
    "parentP4StatePending": MessageLookupByLibrary.simpleMessage(
      "Chưa thanh toán",
    ),
    "parentP4StateSuccess": MessageLookupByLibrary.simpleMessage(
      "Đã thanh toán",
    ),
    "parentP4StateUnknown": MessageLookupByLibrary.simpleMessage(
      "Đang đối soát",
    ),
    "parentP4StatusCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "parentP4StatusCompleted": MessageLookupByLibrary.simpleMessage("Hoàn tất"),
    "parentP4StatusExpired": MessageLookupByLibrary.simpleMessage("Hết hạn"),
    "parentP4StatusPending": MessageLookupByLibrary.simpleMessage(
      "Chờ thanh toán",
    ),
    "parentP4StatusProcessing": MessageLookupByLibrary.simpleMessage(
      "Đang chờ chuyển khoản",
    ),
    "parentP4StatusRefunded": MessageLookupByLibrary.simpleMessage(
      "Đã hoàn tiền",
    ),
    "parentP4StatusUnknown": MessageLookupByLibrary.simpleMessage("Không rõ"),
    "parentP4Subtotal": MessageLookupByLibrary.simpleMessage("Tạm tính"),
    "parentP4Tax": MessageLookupByLibrary.simpleMessage("Thuế"),
    "parentP4Total": MessageLookupByLibrary.simpleMessage("Tổng cộng"),
    "parentP5InvitationAccept": MessageLookupByLibrary.simpleMessage(
      "Chấp nhận",
    ),
    "parentP5InvitationAccepted": MessageLookupByLibrary.simpleMessage(
      "Đã chấp nhận lời mời. Con đã được liên kết.",
    ),
    "parentP5InvitationExpired": MessageLookupByLibrary.simpleMessage(
      "Đã hết hạn",
    ),
    "parentP5InvitationExpiresInDays": m136,
    "parentP5InvitationExpiresInHours": m137,
    "parentP5InvitationInvitesYou": m138,
    "parentP5InvitationReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "parentP5InvitationRejectContent": m139,
    "parentP5InvitationRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Từ chối lời mời?",
    ),
    "parentP5InvitationRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối lời mời.",
    ),
    "parentP5InvitationRespondFailed": MessageLookupByLibrary.simpleMessage(
      "Không phản hồi được lời mời. Vui lòng thử lại.",
    ),
    "parentP5InvitationUnknownChild": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "parentP5InvitationsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được lời mời từ con.",
    ),
    "parentP5InvitationsTitle": MessageLookupByLibrary.simpleMessage(
      "Lời mời từ con",
    ),
    "parentP5MessageTeacher": MessageLookupByLibrary.simpleMessage(
      "Nhắn giáo viên",
    ),
    "parentP5MsgNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa nhắn được giáo viên này. Kiểm tra con còn liên kết và liên kết cho phép liên hệ giáo viên.",
    ),
    "parentP5Retry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "parentP5TeacherContactsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách giáo viên.",
    ),
    "parentP5TeacherContactsMissingInstructor":
        MessageLookupByLibrary.simpleMessage(
          "Các khoá học của con chưa có thông tin giáo viên.",
        ),
    "parentP5TeacherContactsNoCourses": MessageLookupByLibrary.simpleMessage(
      "Con chưa tham gia khoá học nào nên chưa có giáo viên để nhắn.",
    ),
    "parentP5TeacherContactsTitle": MessageLookupByLibrary.simpleMessage(
      "Giáo viên của con",
    ),
    "parentP5TeacherContext": m140,
    "parentP5TeacherFallbackName": MessageLookupByLibrary.simpleMessage(
      "Giáo viên",
    ),
    "parentPayAmountBillions": m141,
    "parentPayAmountButton": m142,
    "parentPayAmountMillions": m143,
    "parentPayAmountThousands": m144,
    "parentPayBackToTuition": MessageLookupByLibrary.simpleMessage(
      "Về Học phí",
    ),
    "parentPayCourses": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "parentPayCreatedBy": m145,
    "parentPayDemoLabel": MessageLookupByLibrary.simpleMessage("Dữ liệu mẫu"),
    "parentPayDeniedChild": m146,
    "parentPayDeniedText": MessageLookupByLibrary.simpleMessage(
      "Nhờ con bật quyền Học phí.",
    ),
    "parentPayDeniedTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có quyền xem",
    ),
    "parentPayDownloadReceipt": MessageLookupByLibrary.simpleMessage(
      "Tải biên lai",
    ),
    "parentPayEmptyText": MessageLookupByLibrary.simpleMessage(
      "Đơn con tạo sẽ hiện ở đây.",
    ),
    "parentPayEmptyTitle": MessageLookupByLibrary.simpleMessage("Chưa có đơn"),
    "parentPayFilterPending": MessageLookupByLibrary.simpleMessage("Chờ"),
    "parentPayHeroPaidYear": MessageLookupByLibrary.simpleMessage(
      "Đã trả năm nay",
    ),
    "parentPayHeroPendingCount": MessageLookupByLibrary.simpleMessage(
      "Đơn chờ",
    ),
    "parentPayHistory": MessageLookupByLibrary.simpleMessage("Lịch sử"),
    "parentPayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có giao dịch",
    ),
    "parentPayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch sử giao dịch",
    ),
    "parentPayHoldToday": MessageLookupByLibrary.simpleMessage(
      "Giữ chỗ hôm nay",
    ),
    "parentPayHoldUntil": m147,
    "parentPayLateNote": MessageLookupByLibrary.simpleMessage(
      "Đã nhận tiền sau hạn, sẽ hoàn lại.",
    ),
    "parentPayMonth": m148,
    "parentPayMonthShort": m149,
    "parentPayOnBehalf": MessageLookupByLibrary.simpleMessage("Thanh toán hộ"),
    "parentPayOrderedByChild": m150,
    "parentPayQrAccount": MessageLookupByLibrary.simpleMessage("Số TK"),
    "parentPayQrAmount": MessageLookupByLibrary.simpleMessage("Số tiền"),
    "parentPayQrChecking": MessageLookupByLibrary.simpleMessage(
      "Đang kiểm tra…",
    ),
    "parentPayQrConfirm": MessageLookupByLibrary.simpleMessage(
      "Tôi đã chuyển khoản",
    ),
    "parentPayQrContent": MessageLookupByLibrary.simpleMessage("Nội dung"),
    "parentPayQrCopied": m151,
    "parentPayQrCopy": m152,
    "parentPayQrCreateFailed": MessageLookupByLibrary.simpleMessage(
      "Không tạo được mã thanh toán",
    ),
    "parentPayQrExhausted": MessageLookupByLibrary.simpleMessage(
      "Chưa thấy giao dịch. Hệ thống vẫn tiếp tục đối soát.",
    ),
    "parentPayQrExpiresIn": m153,
    "parentPayQrNoQr": MessageLookupByLibrary.simpleMessage(
      "Chuyển khoản theo thông tin bên dưới.",
    ),
    "parentPayQrNotFound": m154,
    "parentPayQrNotPayable": MessageLookupByLibrary.simpleMessage(
      "Đơn không còn thanh toán được.",
    ),
    "parentPayQrRecheck": MessageLookupByLibrary.simpleMessage("Kiểm tra lại"),
    "parentPayQrScanHint": MessageLookupByLibrary.simpleMessage(
      "Quét bằng app ngân hàng",
    ),
    "parentPayQrSemantics": MessageLookupByLibrary.simpleMessage("Mã VietQR"),
    "parentPayQrTitle": MessageLookupByLibrary.simpleMessage("Thanh toán"),
    "parentPayQrWaiting": MessageLookupByLibrary.simpleMessage(
      "Chuyển xong thì bấm nút bên dưới.",
    ),
    "parentPayReceiptFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được biên lai.",
    ),
    "parentPayReceiptNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Đơn chưa thanh toán xong nên chưa có biên lai.",
    ),
    "parentPayReconciling": MessageLookupByLibrary.simpleMessage(
      "Đang đối soát",
    ),
    "parentPayRefundedSuffix": MessageLookupByLibrary.simpleMessage(
      "đã hoàn tiền",
    ),
    "parentPayReopenQr": MessageLookupByLibrary.simpleMessage("Mở lại mã QR"),
    "parentPayResultErrorText": MessageLookupByLibrary.simpleMessage(
      "Tiền đã chuyển không mất. Thử lại sau ít phút.",
    ),
    "parentPayResultErrorTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa kiểm tra được",
    ),
    "parentPayResultExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Mã QR đã hết hạn",
    ),
    "parentPayResultOrderCode": MessageLookupByLibrary.simpleMessage("Mã đơn"),
    "parentPayResultSuccessText": MessageLookupByLibrary.simpleMessage(
      "Khoá học đã vào tài khoản của con.",
    ),
    "parentPaySectionPending": MessageLookupByLibrary.simpleMessage(
      "Chờ thanh toán",
    ),
    "parentPaySectionRecent": MessageLookupByLibrary.simpleMessage(
      "Đơn gần đây",
    ),
    "parentPaySegmentDone": MessageLookupByLibrary.simpleMessage("Đã xong"),
    "parentPaySegmentPending": MessageLookupByLibrary.simpleMessage("Chờ trả"),
    "parentPayTransferNote": MessageLookupByLibrary.simpleMessage(
      "Đã chuyển thì đừng chuyển lại.",
    ),
    "parentPayViewOrder": MessageLookupByLibrary.simpleMessage("Xem đơn"),
    "parentPaymentLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được dữ liệu học phí.",
    ),
    "parentPermAttendanceSub": MessageLookupByLibrary.simpleMessage(
      "Có mặt, vắng, đi muộn ở các buổi học",
    ),
    "parentPermAttendanceTitle": MessageLookupByLibrary.simpleMessage(
      "Xem điểm danh",
    ),
    "parentPermGradesSub": MessageLookupByLibrary.simpleMessage(
      "Điểm bài tập, quiz, điểm tổng kết",
    ),
    "parentPermGradesTitle": MessageLookupByLibrary.simpleMessage("Xem điểm"),
    "parentPermItemAttendance": MessageLookupByLibrary.simpleMessage(
      "điểm danh",
    ),
    "parentPermItemGrades": MessageLookupByLibrary.simpleMessage("điểm"),
    "parentPermItemProgress": MessageLookupByLibrary.simpleMessage("tiến độ"),
    "parentPermLinkedSince": m155,
    "parentPermMinorText": MessageLookupByLibrary.simpleMessage(
      "Bạn dưới 18 tuổi nên chỉ bật thêm được quyền, không tắt được.",
    ),
    "parentPermMinorTitle": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh đang quản lý tài khoản",
    ),
    "parentPermProgressSub": MessageLookupByLibrary.simpleMessage(
      "Bài đã học, chuỗi ngày học, thời gian học",
    ),
    "parentPermProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Xem tiến độ học",
    ),
    "parentPermSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Không lưu được quyền xem. Thử lại sau.",
    ),
    "parentPermSaved": MessageLookupByLibrary.simpleMessage(
      "Đã lưu quyền xem của phụ huynh.",
    ),
    "parentPermSummary": m156,
    "parentPermSummaryNone": MessageLookupByLibrary.simpleMessage(
      "không xem được gì",
    ),
    "parentPleaseTryAgain": MessageLookupByLibrary.simpleMessage(
      "Vui lòng thử lại.",
    ),
    "parentPreviewDataDefault": MessageLookupByLibrary.simpleMessage(
      "DỮ LIỆU DEMO — số liệu chỉ để xem thử, không phải kết quả học tập thật.",
    ),
    "parentProgressChildNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy thông tin của con.",
    ),
    "parentProgressForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được cấp quyền xem tiến độ học tập của con.",
    ),
    "parentProgressLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải tiến độ học tập. Vui lòng thử lại.",
    ),
    "parentProgressLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Không tải được tiến độ",
    ),
    "parentProgressLoadedScope": m157,
    "parentProgressNoChildMessage": MessageLookupByLibrary.simpleMessage(
      "Liên kết tài khoản của con để theo dõi tiến độ học tập.",
    ),
    "parentProgressNoChildTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có con được liên kết",
    ),
    "parentProgressNoCourses": MessageLookupByLibrary.simpleMessage(
      "Chưa có khóa học nào",
    ),
    "parentProgressNoCoursesBody": m158,
    "parentProgressNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu tiến độ",
    ),
    "parentProgressNoDataMessage": MessageLookupByLibrary.simpleMessage(
      "Hệ thống chưa có dữ liệu tiến độ cho con.",
    ),
    "parentProgressShowingCourses": m159,
    "parentProgressStudyingCompleted": m160,
    "parentProgressTimeout": MessageLookupByLibrary.simpleMessage(
      "Kết nối quá thời gian. Vui lòng thử lại.",
    ),
    "parentProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Tiến độ học tập",
    ),
    "parentRecommendedEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Hệ thống chưa có dữ liệu gợi ý khóa học theo từng con.",
    ),
    "parentRecommendedEmptyTitle": m161,
    "parentRecommendedFree": MessageLookupByLibrary.simpleMessage("Miễn phí"),
    "parentRecommendedLessons": m162,
    "parentRecommendedRuleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Dựa trên các khóa con đang học",
    ),
    "parentRecommendedSkillSubtitle": MessageLookupByLibrary.simpleMessage(
      "Dựa trên phân tích năng lực học tập",
    ),
    "parentRecordingChip": MessageLookupByLibrary.simpleMessage("Bản ghi"),
    "parentRecordingDurationHm": m163,
    "parentRecordingDurationM": m164,
    "parentRecordingEmpty": MessageLookupByLibrary.simpleMessage(
      "Buổi này không có bản ghi.",
    ),
    "parentRecordingEvalRow": MessageLookupByLibrary.simpleMessage(
      "Phiếu đánh giá buổi",
    ),
    "parentRecordingEvalSection": MessageLookupByLibrary.simpleMessage(
      "Đánh giá",
    ),
    "parentRecordingEvalSub": MessageLookupByLibrary.simpleMessage(
      "Nhận xét và điểm tập trung",
    ),
    "parentRecordingFailed": MessageLookupByLibrary.simpleMessage(
      "Bản ghi bị lỗi, không phát được",
    ),
    "parentRecordingForbiddenText": MessageLookupByLibrary.simpleMessage(
      "Con không còn trong buổi học này nên bản ghi không mở được.",
    ),
    "parentRecordingForbiddenTextNamed": m165,
    "parentRecordingForbiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Không xem được bản ghi",
    ),
    "parentRecordingInfoClass": MessageLookupByLibrary.simpleMessage("Lớp"),
    "parentRecordingInfoTime": MessageLookupByLibrary.simpleMessage(
      "Thời gian",
    ),
    "parentRecordingItem": MessageLookupByLibrary.simpleMessage(
      "Bản ghi buổi học",
    ),
    "parentRecordingLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tải được bản ghi.",
    ),
    "parentRecordingPart": m166,
    "parentRecordingProcessing": MessageLookupByLibrary.simpleMessage(
      "Đang xử lý, quay lại sau ít phút",
    ),
    "parentRecordingSection": MessageLookupByLibrary.simpleMessage(
      "Bản ghi buổi học",
    ),
    "parentRecordingUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chưa phát được bản ghi này",
    ),
    "parentReminderCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép lời nhắn! Phụ huynh có thể dán vào Zalo/SMS để gửi cho con.",
    ),
    "parentReminderCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Không sao chép được lời nhắn, vui lòng thử lại.",
    ),
    "parentReminderMessage": m167,
    "parentScheduleDayHeader": m168,
    "parentScheduleDayToday": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "parentScheduleEmptyWeekBody": MessageLookupByLibrary.simpleMessage(
      "Tuần này không còn lịch.",
    ),
    "parentScheduleEmptyWeekTitle": MessageLookupByLibrary.simpleMessage(
      "Không có buổi học",
    ),
    "parentScheduleNextWeek": MessageLookupByLibrary.simpleMessage("Tuần sau"),
    "parentSchedulePrevWeek": MessageLookupByLibrary.simpleMessage(
      "Tuần trước",
    ),
    "parentScheduleQuickAttendance": m169,
    "parentScheduleStatUnexcused": MessageLookupByLibrary.simpleMessage(
      "Vắng chưa phép",
    ),
    "parentScheduleStatWeekSessions": MessageLookupByLibrary.simpleMessage(
      "Buổi còn lại tuần này",
    ),
    "parentScheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch học của con",
    ),
    "parentScheduleTopicFallback": m170,
    "parentSearchClearQuery": MessageLookupByLibrary.simpleMessage(
      "Xoá nội dung tìm",
    ),
    "parentSearchClearRecent": MessageLookupByLibrary.simpleMessage("Xoá"),
    "parentSearchFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "parentSearchFilterClasses": MessageLookupByLibrary.simpleMessage("Lớp"),
    "parentSearchFilterCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "parentSearchFilterHomework": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "parentSearchFilterOrders": MessageLookupByLibrary.simpleMessage("Đơn"),
    "parentSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm lớp, bài tập, khoá học, đơn",
    ),
    "parentSearchLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được dữ liệu của con",
    ),
    "parentSearchNoResults": MessageLookupByLibrary.simpleMessage(
      "Không có kết quả",
    ),
    "parentSearchPartialFailed": MessageLookupByLibrary.simpleMessage(
      "Một phần dữ liệu chưa tải được",
    ),
    "parentSearchRecent": MessageLookupByLibrary.simpleMessage("Gần đây"),
    "parentSearchRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "parentSessionCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Nhận xét",
    ),
    "parentSessionContentTitle": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "parentSessionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi học",
    ),
    "parentSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập hết hạn.",
    ),
    "parentSessionKvChild": MessageLookupByLibrary.simpleMessage("Con"),
    "parentSessionKvClass": MessageLookupByLibrary.simpleMessage("Lớp"),
    "parentSessionKvNote": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "parentSessionKvQuiz": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra nhanh",
    ),
    "parentSessionKvRoom": MessageLookupByLibrary.simpleMessage("Phòng"),
    "parentSessionKvTeacher": MessageLookupByLibrary.simpleMessage("Giáo viên"),
    "parentSessionKvTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "parentSessionLeaveApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt nghỉ",
    ),
    "parentSessionLeavePending": MessageLookupByLibrary.simpleMessage(
      "Chờ duyệt nghỉ",
    ),
    "parentSessionMessageNamed": m171,
    "parentSessionMessageTeacher": MessageLookupByLibrary.simpleMessage(
      "Nhắn tin giáo viên",
    ),
    "parentSessionRequestLeave": MessageLookupByLibrary.simpleMessage(
      "Xin nghỉ buổi này",
    ),
    "parentSessionShareMenu": MessageLookupByLibrary.simpleMessage(
      "Chia sẻ buổi học",
    ),
    "parentSessionShareSummary": m172,
    "parentSessionStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ",
    ),
    "parentSessionStatusEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "parentSessionStatusLive": MessageLookupByLibrary.simpleMessage("Đang học"),
    "parentSessionStatusRescheduled": MessageLookupByLibrary.simpleMessage(
      "Đã đổi lịch",
    ),
    "parentSessionStatusUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp học",
    ),
    "parentSessionViewRequest": MessageLookupByLibrary.simpleMessage("Xem đơn"),
    "parentShareSessionTitle": MessageLookupByLibrary.simpleMessage(
      "CHIA SẺ THÔNG TIN CA HỌC",
    ),
    "parentSummaryCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép tóm tắt vào bộ nhớ tạm.",
    ),
    "parentSummaryCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Không sao chép được tóm tắt, vui lòng thử lại.",
    ),
    "parentTeacherMessageShort": MessageLookupByLibrary.simpleMessage("Nhắn"),
    "parentUnlinkChild": MessageLookupByLibrary.simpleMessage("Huỷ liên kết"),
    "parentUnlinkChildContent": m173,
    "parentUnlinkChildTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ liên kết với con?",
    ),
    "passwordAndSecurity": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu & Bảo mật",
    ),
    "passwordChangedSuccess": MessageLookupByLibrary.simpleMessage(
      "Đổi mật khẩu thành công",
    ),
    "passwordHint": MessageLookupByLibrary.simpleMessage("Nhập mật khẩu"),
    "passwordLabel": MessageLookupByLibrary.simpleMessage("Mật khẩu"),
    "passwordSecurityHint": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu, 2FA, thiết bị đăng nhập",
    ),
    "personalEventAddTitle": MessageLookupByLibrary.simpleMessage(
      "Thêm lịch riêng",
    ),
    "personalEventAllDay": MessageLookupByLibrary.simpleMessage("Cả ngày"),
    "personalEventCancel": MessageLookupByLibrary.simpleMessage("Huỷ"),
    "personalEventDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "personalEventDeleteError": MessageLookupByLibrary.simpleMessage(
      "Không xoá được lịch riêng. Vui lòng thử lại.",
    ),
    "personalEventDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Lịch riêng này sẽ bị xoá khỏi lịch của bạn.",
    ),
    "personalEventDeleteTitle": m174,
    "personalEventDeletedMessage": MessageLookupByLibrary.simpleMessage(
      "Đã xoá lịch riêng",
    ),
    "personalEventEditAction": MessageLookupByLibrary.simpleMessage("Sửa"),
    "personalEventEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa lịch riêng",
    ),
    "personalEventEndBeforeStart": MessageLookupByLibrary.simpleMessage(
      "Phải sau giờ bắt đầu",
    ),
    "personalEventFieldDate": MessageLookupByLibrary.simpleMessage("Ngày"),
    "personalEventFieldEnd": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "personalEventFieldLocation": MessageLookupByLibrary.simpleMessage(
      "Địa điểm",
    ),
    "personalEventFieldNote": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "personalEventFieldReminder": MessageLookupByLibrary.simpleMessage(
      "Nhắc trước",
    ),
    "personalEventFieldStart": MessageLookupByLibrary.simpleMessage("Bắt đầu"),
    "personalEventFieldTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "personalEventFieldTitle": MessageLookupByLibrary.simpleMessage("Tên"),
    "personalEventGone": MessageLookupByLibrary.simpleMessage(
      "Lịch riêng này không còn nữa.",
    ),
    "personalEventLabel": MessageLookupByLibrary.simpleMessage("Lịch riêng"),
    "personalEventOnlyYou": MessageLookupByLibrary.simpleMessage(
      "Lịch riêng · chỉ bạn thấy",
    ),
    "personalEventRemindBefore": m175,
    "personalEventReminderDays": m176,
    "personalEventReminderHours": m177,
    "personalEventReminderMinutes": m178,
    "personalEventReminderNone": MessageLookupByLibrary.simpleMessage(
      "Không nhắc",
    ),
    "personalEventSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "personalEventSaveError": MessageLookupByLibrary.simpleMessage(
      "Không lưu được lịch riêng. Vui lòng thử lại.",
    ),
    "personalEventSavedMessage": MessageLookupByLibrary.simpleMessage(
      "Đã lưu lịch riêng",
    ),
    "personalEventTitleRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập tên lịch",
    ),
    "phoneLabel": MessageLookupByLibrary.simpleMessage("Số điện thoại"),
    "pleaseSelectRole": MessageLookupByLibrary.simpleMessage(
      "Vui lòng quay lại chọn vai trò",
    ),
    "portfolio": MessageLookupByLibrary.simpleMessage("Portfolio"),
    "position": MessageLookupByLibrary.simpleMessage("Vị trí"),
    "positionHint": MessageLookupByLibrary.simpleMessage("VD: UI/UX Designer"),
    "premium": MessageLookupByLibrary.simpleMessage("Cao cấp"),
    "present": MessageLookupByLibrary.simpleMessage("Hiện tại"),
    "previewPortfolio": MessageLookupByLibrary.simpleMessage("Xem trước"),
    "printCertificate": MessageLookupByLibrary.simpleMessage("In chứng chỉ"),
    "privacy": MessageLookupByLibrary.simpleMessage("Quyền riêng tư"),
    "privacyActivityEveryone": MessageLookupByLibrary.simpleMessage(
      "Mọi người",
    ),
    "privacyActivityFriends": MessageLookupByLibrary.simpleMessage(
      "Chỉ bạn bè",
    ),
    "privacyActivityNone": MessageLookupByLibrary.simpleMessage("Không ai"),
    "privacyActivitySection": MessageLookupByLibrary.simpleMessage(
      "Trạng thái hoạt động",
    ),
    "privacyLeaderboardAnonymous": MessageLookupByLibrary.simpleMessage(
      "Ẩn danh",
    ),
    "privacyLeaderboardAnonymousHint": MessageLookupByLibrary.simpleMessage(
      "Hiện là “Học viên ẩn danh”",
    ),
    "privacyLeaderboardName": MessageLookupByLibrary.simpleMessage("Họ tên"),
    "privacyLeaderboardSection": MessageLookupByLibrary.simpleMessage(
      "Tên trên bảng xếp hạng",
    ),
    "privacyLeaderboardUsername": MessageLookupByLibrary.simpleMessage(
      "Tên đăng nhập",
    ),
    "privacyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được cài đặt riêng tư",
    ),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("Chính sách bảo mật"),
    "privacyProfileFriends": MessageLookupByLibrary.simpleMessage("Bạn bè"),
    "privacyProfileFriendsHint": MessageLookupByLibrary.simpleMessage(
      "Chỉ bạn bè xem đầy đủ, người khác thấy tên và ảnh",
    ),
    "privacyProfileHidden": MessageLookupByLibrary.simpleMessage(
      "Ẩn hoàn toàn",
    ),
    "privacyProfileHiddenHint": MessageLookupByLibrary.simpleMessage(
      "Người khác không mở được hồ sơ",
    ),
    "privacyProfilePrivate": MessageLookupByLibrary.simpleMessage("Riêng tư"),
    "privacyProfilePrivateHint": MessageLookupByLibrary.simpleMessage(
      "Người khác chỉ thấy tên và ảnh",
    ),
    "privacyProfilePublic": MessageLookupByLibrary.simpleMessage("Công khai"),
    "privacyProfilePublicHint": MessageLookupByLibrary.simpleMessage(
      "Mọi người xem đầy đủ",
    ),
    "privacyProfileSection": MessageLookupByLibrary.simpleMessage(
      "Ai xem được hồ sơ",
    ),
    "privacyRowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Ai xem hồ sơ, tên trên bảng xếp hạng",
    ),
    "privacySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa lưu được, đã trả lại lựa chọn cũ",
    ),
    "privacySaved": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "privacySettings": MessageLookupByLibrary.simpleMessage("Quyền riêng tư"),
    "privatePortfolio": MessageLookupByLibrary.simpleMessage("Chỉ mình tôi"),
    "proficiencyLevel": MessageLookupByLibrary.simpleMessage(
      "Mức độ thành thạo",
    ),
    "profileDobLockedHelper": MessageLookupByLibrary.simpleMessage(
      "Bạn đang liên kết với phụ huynh nên không thể tự sửa ngày sinh. Nếu sai, hãy nhờ phụ huynh hoặc quản trị viên hỗ trợ.",
    ),
    "profileTitle": MessageLookupByLibrary.simpleMessage("Hồ sơ"),
    "programming": MessageLookupByLibrary.simpleMessage("Lập trình"),
    "progress": MessageLookupByLibrary.simpleMessage("Tiến độ"),
    "projectName": MessageLookupByLibrary.simpleMessage("Tên dự án"),
    "projectNameHint": MessageLookupByLibrary.simpleMessage("VD: EduFlow"),
    "projectsCompleted": MessageLookupByLibrary.simpleMessage(
      "Dự án hoàn thành",
    ),
    "publicPortfolio": MessageLookupByLibrary.simpleMessage("Công khai"),
    "pushForegroundFallbackTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn có thông báo mới",
    ),
    "pushForegroundView": MessageLookupByLibrary.simpleMessage("Xem"),
    "quizAnswersHiddenBody": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ xem được điểm của lần làm này.",
    ),
    "quizAnswersHiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã ẩn đáp án",
    ),
    "quizBackToLesson": MessageLookupByLibrary.simpleMessage(
      "Quay lại bài học",
    ),
    "quizContinue": MessageLookupByLibrary.simpleMessage("Tiếp tục làm"),
    "quizExit": MessageLookupByLibrary.simpleMessage("Thoát"),
    "quizExitContent": MessageLookupByLibrary.simpleMessage(
      "Tiến độ làm bài của bạn sẽ không được lưu.",
    ),
    "quizExitTitle": MessageLookupByLibrary.simpleMessage(
      "Thoát bài kiểm tra?",
    ),
    "quizNext": MessageLookupByLibrary.simpleMessage("Tiếp"),
    "quizNoTimeLimit": MessageLookupByLibrary.simpleMessage("Không giới hạn"),
    "quizPrevious": MessageLookupByLibrary.simpleMessage("Trước"),
    "quizRetry": MessageLookupByLibrary.simpleMessage("Làm lại"),
    "quizReviewAnswered": MessageLookupByLibrary.simpleMessage("Đã trả lời"),
    "quizReviewSkipped": MessageLookupByLibrary.simpleMessage("Bỏ qua"),
    "quizSubmit": MessageLookupByLibrary.simpleMessage("Nộp bài"),
    "rating": MessageLookupByLibrary.simpleMessage("Đánh giá"),
    "recentBadges": MessageLookupByLibrary.simpleMessage("Huy hiệu gần đây"),
    "register": MessageLookupByLibrary.simpleMessage("Đăng ký"),
    "registerButton": MessageLookupByLibrary.simpleMessage("Đăng ký"),
    "registerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu hành trình học tập",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage("Tạo tài khoản"),
    "reload": MessageLookupByLibrary.simpleMessage("Tải lại"),
    "removeFromSaved": MessageLookupByLibrary.simpleMessage(
      "Đã xóa khỏi danh sách lưu",
    ),
    "reportIssue": MessageLookupByLibrary.simpleMessage("Báo cáo vấn đề"),
    "resendOtp": MessageLookupByLibrary.simpleMessage("Gửi lại mã"),
    "resendOtpIn": m179,
    "resetPasswordButton": MessageLookupByLibrary.simpleMessage(
      "Đặt lại mật khẩu",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Đặt lại mật khẩu",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "roleOrganization": MessageLookupByLibrary.simpleMessage("Tổ chức"),
    "roleParent": MessageLookupByLibrary.simpleMessage("Phụ huynh"),
    "roleStudent": MessageLookupByLibrary.simpleMessage("Học sinh"),
    "roleTeacher": MessageLookupByLibrary.simpleMessage("Giáo viên"),
    "save": MessageLookupByLibrary.simpleMessage("Lưu"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Lưu thay đổi"),
    "saved": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "saving": MessageLookupByLibrary.simpleMessage("Đang lưu..."),
    "scheduleCourseNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy khóa học",
    ),
    "scheduleErrorLoadData": MessageLookupByLibrary.simpleMessage(
      "Không thể tải dữ liệu",
    ),
    "scheduleNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đăng ký khóa học này",
    ),
    "scheduleOpenItem": m180,
    "scheduleSessionCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "scheduleSessionExtra": MessageLookupByLibrary.simpleMessage("Đột xuất"),
    "securityEmails": MessageLookupByLibrary.simpleMessage(
      "Email thông báo bảo mật",
    ),
    "securityEmailsHint": MessageLookupByLibrary.simpleMessage(
      "Xem danh sách các email chính thức từ chúng tôi",
    ),
    "securityTitle": MessageLookupByLibrary.simpleMessage("Bảo mật"),
    "selectRoleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Vuốt để khám phá",
    ),
    "selectRoleTitle": MessageLookupByLibrary.simpleMessage("Chọn vai trò"),
    "sendResetCode": MessageLookupByLibrary.simpleMessage("Gửi mã khôi phục"),
    "serverNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Server chưa được cấu hình",
    ),
    "sessionDetailAttendance": MessageLookupByLibrary.simpleMessage(
      "Điểm danh",
    ),
    "sessionDetailAttendedRange": m181,
    "sessionDetailCheckClosed": MessageLookupByLibrary.simpleMessage(
      "Buổi này đã đóng điểm danh",
    ),
    "sessionDetailCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa điểm danh được. Vui lòng thử lại.",
    ),
    "sessionDetailCheckIn": MessageLookupByLibrary.simpleMessage("Check-in"),
    "sessionDetailCheckOtherDay": MessageLookupByLibrary.simpleMessage(
      "Chỉ điểm danh được trong ngày học",
    ),
    "sessionDetailCheckOut": MessageLookupByLibrary.simpleMessage("Check-out"),
    "sessionDetailCheckedInAt": m182,
    "sessionDetailClass": MessageLookupByLibrary.simpleMessage("Lớp"),
    "sessionDetailNotCheckedIn": MessageLookupByLibrary.simpleMessage(
      "Chưa điểm danh",
    ),
    "sessionDetailNotes": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "sessionDetailOpenCourse": MessageLookupByLibrary.simpleMessage(
      "Mở khoá học",
    ),
    "sessionDetailRoom": MessageLookupByLibrary.simpleMessage("Phòng"),
    "sessionDetailTeacher": MessageLookupByLibrary.simpleMessage("Giáo viên"),
    "sessionDetailTitle": MessageLookupByLibrary.simpleMessage("Buổi học"),
    "sessionDetailTopic": MessageLookupByLibrary.simpleMessage("Nội dung"),
    "settingsAppearance": MessageLookupByLibrary.simpleMessage("Giao diện"),
    "settingsAutoplayVideo": MessageLookupByLibrary.simpleMessage(
      "Tự động phát video",
    ),
    "settingsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Đã xóa bộ nhớ đệm",
    ),
    "settingsClearCache": MessageLookupByLibrary.simpleMessage(
      "Xóa bộ nhớ đệm",
    ),
    "settingsDarkTheme": MessageLookupByLibrary.simpleMessage("Giao diện tối"),
    "settingsEmailNotifications": MessageLookupByLibrary.simpleMessage(
      "Thông báo email",
    ),
    "settingsFamily": MessageLookupByLibrary.simpleMessage("Gia đình"),
    "settingsFamilyLink": MessageLookupByLibrary.simpleMessage(
      "Liên kết phụ huynh",
    ),
    "settingsLanguage": MessageLookupByLibrary.simpleMessage("Ngôn ngữ"),
    "settingsLanguageEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "settingsLanguageSystem": MessageLookupByLibrary.simpleMessage(
      "Theo ngôn ngữ máy",
    ),
    "settingsLanguageVietnamese": MessageLookupByLibrary.simpleMessage(
      "Tiếng Việt",
    ),
    "settingsLearning": MessageLookupByLibrary.simpleMessage("Học tập"),
    "settingsLinkChildren": MessageLookupByLibrary.simpleMessage(
      "Liên kết con",
    ),
    "settingsNotifAchievements": MessageLookupByLibrary.simpleMessage(
      "Thành tích, chứng chỉ và điểm",
    ),
    "settingsNotifChildFocusAlerts": MessageLookupByLibrary.simpleMessage(
      "Cảnh báo con mất tập trung",
    ),
    "settingsNotifChildFocusAlertsHint": MessageLookupByLibrary.simpleMessage(
      "Khi con chuyển ứng dụng, rời màn hình nhiều lúc học video",
    ),
    "settingsNotifCourseUpdates": MessageLookupByLibrary.simpleMessage(
      "Cập nhật khoá học và bài mới",
    ),
    "settingsNotifLoadFailed": m183,
    "settingsNotifNote": MessageLookupByLibrary.simpleMessage(
      "Tắt một mục thì app không báo ngay khi có thông báo loại đó, nhưng thông báo vẫn có trong danh sách thông báo. Thông báo về tài khoản, giao dịch, bảo mật và nhắc lịch luôn được gửi.",
    ),
    "settingsNotifPromotions": MessageLookupByLibrary.simpleMessage(
      "Khuyến mãi",
    ),
    "settingsNotifQuizReminders": MessageLookupByLibrary.simpleMessage(
      "Nhắc làm bài kiểm tra",
    ),
    "settingsNotifSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Không lưu được cài đặt thông báo, đã khôi phục giá trị cũ.",
    ),
    "settingsNotifStreakReminders": MessageLookupByLibrary.simpleMessage(
      "Nhắc giữ chuỗi ngày học",
    ),
    "settingsNotifications": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "settingsOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "settingsPlaybackSpeed": MessageLookupByLibrary.simpleMessage(
      "Tốc độ phát mặc định",
    ),
    "settingsPushNotifications": MessageLookupByLibrary.simpleMessage(
      "Thông báo đẩy",
    ),
    "settingsScheduleReminders": MessageLookupByLibrary.simpleMessage(
      "Nhắc lịch học",
    ),
    "settingsTheme": MessageLookupByLibrary.simpleMessage("Chế độ màu"),
    "settingsThemeDark": MessageLookupByLibrary.simpleMessage("Tối"),
    "settingsThemeLight": MessageLookupByLibrary.simpleMessage("Sáng"),
    "settingsThemeSystem": MessageLookupByLibrary.simpleMessage(
      "Theo hệ thống",
    ),
    "settingsThemeVariant": MessageLookupByLibrary.simpleMessage(
      "Chủ đề theo mùa",
    ),
    "settingsThemeVariantHint": MessageLookupByLibrary.simpleMessage(
      "Đổi màu và trang trí của ứng dụng. Áp dụng ngay, dùng được với cả chế độ sáng và tối.",
    ),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Cài đặt"),
    "settingsVersion": MessageLookupByLibrary.simpleMessage("Phiên bản"),
    "settingsWifiDownload": MessageLookupByLibrary.simpleMessage(
      "Tải xuống qua Wi-Fi",
    ),
    "share": MessageLookupByLibrary.simpleMessage("Chia sẻ"),
    "shareOnSocial": MessageLookupByLibrary.simpleMessage(
      "Chia sẻ portfolio qua mạng xã hội",
    ),
    "shortDescription": MessageLookupByLibrary.simpleMessage("Mô tả ngắn"),
    "shortDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "VD: Hệ thống quản lý học tập",
    ),
    "showQrCode": MessageLookupByLibrary.simpleMessage("Hiển thị mã QR"),
    "signOutHint": MessageLookupByLibrary.simpleMessage(
      "Đăng xuất khỏi tài khoản hiện tại",
    ),
    "skillName": MessageLookupByLibrary.simpleMessage("Tên kỹ năng"),
    "skillNameHint": MessageLookupByLibrary.simpleMessage(
      "VD: UI Design, Figma, React...",
    ),
    "skills": MessageLookupByLibrary.simpleMessage("Kỹ năng"),
    "skillsEarned": MessageLookupByLibrary.simpleMessage("Kỹ năng đạt được"),
    "splashTagline": MessageLookupByLibrary.simpleMessage("Nâng tầm giáo dục"),
    "status": MessageLookupByLibrary.simpleMessage("Trạng thái"),
    "streak": MessageLookupByLibrary.simpleMessage("Streak"),
    "student": MessageLookupByLibrary.simpleMessage("Học sinh"),
    "studentAbsenceAccountHint": MessageLookupByLibrary.simpleMessage(
      "Đơn bạn và phụ huynh đã gửi",
    ),
    "studentAbsenceCancelConfirmBody": m184,
    "studentAbsenceCreatedNotice": MessageLookupByLibrary.simpleMessage(
      "Đã gửi đơn, chờ giảng viên duyệt",
    ),
    "studentAbsenceDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết đơn",
    ),
    "studentAbsenceEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Muốn nghỉ một buổi, mở buổi đó trong Lịch học rồi chọn \"Xin phép vắng\".",
    ),
    "studentAbsenceEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có đơn nào",
    ),
    "studentAbsenceErrorConfirmRequired": MessageLookupByLibrary.simpleMessage(
      "Số buổi vắng vừa thay đổi. Xem lại cảnh báo rồi bấm \"Vẫn gửi đơn\".",
    ),
    "studentAbsenceErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "Bạn đã có đơn đang chờ duyệt cho buổi này.",
    ),
    "studentAbsenceErrorNotRequester": MessageLookupByLibrary.simpleMessage(
      "Đơn này do phụ huynh gửi, chỉ phụ huynh huỷ được.",
    ),
    "studentAbsenceErrorNotStudent": MessageLookupByLibrary.simpleMessage(
      "Chức năng này chỉ dành cho học viên.",
    ),
    "studentAbsenceErrorSessionNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy buổi học này trong lớp của bạn.",
    ),
    "studentAbsenceFiledByParent": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh gửi",
    ),
    "studentAbsenceParentNotified": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh đã liên kết sẽ nhận thông báo về đơn này.",
    ),
    "studentAbsenceParentOnlyCancel": MessageLookupByLibrary.simpleMessage(
      "Đơn do phụ huynh gửi. Chỉ phụ huynh mới huỷ được.",
    ),
    "studentAbsenceReasonHint": MessageLookupByLibrary.simpleMessage(
      "Ví dụ: Em bị sốt, xin phép nghỉ buổi này",
    ),
    "studentAbsenceReasonLabel": MessageLookupByLibrary.simpleMessage("Lý do"),
    "studentAbsenceReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập lý do",
    ),
    "studentAbsenceReasonTooLong": m185,
    "studentAbsenceRequestAction": MessageLookupByLibrary.simpleMessage(
      "Xin phép vắng",
    ),
    "studentAbsenceRequesterLabel": MessageLookupByLibrary.simpleMessage(
      "Người gửi",
    ),
    "studentAbsenceRequesterParent": m186,
    "studentAbsenceRequesterSelf": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentAbsenceReviewNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Ghi chú của giảng viên",
    ),
    "studentAbsenceRowTitle": MessageLookupByLibrary.simpleMessage(
      "Đơn xin phép",
    ),
    "studentAbsenceSection": MessageLookupByLibrary.simpleMessage(
      "Xin phép vắng",
    ),
    "studentAbsenceSessionLabel": MessageLookupByLibrary.simpleMessage("Buổi"),
    "studentAbsenceStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Trạng thái",
    ),
    "studentAbsenceSubmit": MessageLookupByLibrary.simpleMessage("Gửi đơn"),
    "studentAbsenceSubmitAnyway": MessageLookupByLibrary.simpleMessage(
      "Vẫn gửi đơn",
    ),
    "studentAbsenceTimeLabel": MessageLookupByLibrary.simpleMessage(
      "Thời gian",
    ),
    "studentAbsenceTitle": MessageLookupByLibrary.simpleMessage(
      "Đơn xin phép vắng",
    ),
    "studentAchievementBadgeCount": m187,
    "studentAchievementBadgesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được huy hiệu. Vui lòng thử lại.",
    ),
    "studentAchievementBadgesUnlocked": m188,
    "studentAchievementCompeteWalletTitle":
        MessageLookupByLibrary.simpleMessage("Thi đua & Ví"),
    "studentAchievementContinueCourseFallback":
        MessageLookupByLibrary.simpleMessage("Khóa học của bạn"),
    "studentAchievementContinueLesson": m189,
    "studentAchievementContinueTag": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục học",
    ),
    "studentAchievementFilterLabel": MessageLookupByLibrary.simpleMessage(
      "Bộ lọc",
    ),
    "studentAchievementHeroCoursesLabel": MessageLookupByLibrary.simpleMessage(
      "khóa hoàn tất",
    ),
    "studentAchievementHeroStreakLabel": MessageLookupByLibrary.simpleMessage(
      "ngày liên tục",
    ),
    "studentAchievementHeroStudiedLabel": MessageLookupByLibrary.simpleMessage(
      "đã học",
    ),
    "studentAchievementLevelBadge": m190,
    "studentAchievementLevelLabel": m191,
    "studentAchievementLevelProgress": MessageLookupByLibrary.simpleMessage(
      "Tiến trình thăng cấp",
    ),
    "studentAchievementLevelProgressComplete":
        MessageLookupByLibrary.simpleMessage(
          "Đã hoàn thành mốc mục tiêu của cấp độ hiện tại!",
        ),
    "studentAchievementLevelProgressHint": m192,
    "studentAchievementLevelProgressTo": m193,
    "studentAchievementPodHoursLabel": MessageLookupByLibrary.simpleMessage(
      "Đã học",
    ),
    "studentAchievementPodHoursValue": m194,
    "studentAchievementPodLessonsLabel": MessageLookupByLibrary.simpleMessage(
      "Đã hoàn thành",
    ),
    "studentAchievementPodLessonsValue": m195,
    "studentAchievementPodStreakLabel": MessageLookupByLibrary.simpleMessage(
      "Chuỗi ngày học",
    ),
    "studentAchievementPodStreakValue": m196,
    "studentAchievementShortcutCoins": MessageLookupByLibrary.simpleMessage(
      "Xu",
    ),
    "studentAchievementShortcutVouchers": MessageLookupByLibrary.simpleMessage(
      "Voucher",
    ),
    "studentAchievementStreakTitle": m197,
    "studentAchievementTotalStudyMinutes": m198,
    "studentAchievementTrendNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu học theo tuần",
    ),
    "studentAchievementWeekdayFri": MessageLookupByLibrary.simpleMessage("T6"),
    "studentAchievementWeekdayMon": MessageLookupByLibrary.simpleMessage("T2"),
    "studentAchievementWeekdaySat": MessageLookupByLibrary.simpleMessage("T7"),
    "studentAchievementWeekdaySun": MessageLookupByLibrary.simpleMessage("CN"),
    "studentAchievementWeekdayThu": MessageLookupByLibrary.simpleMessage("T5"),
    "studentAchievementWeekdayTue": MessageLookupByLibrary.simpleMessage("T3"),
    "studentAchievementWeekdayWed": MessageLookupByLibrary.simpleMessage("T4"),
    "studentAchievementXpEarned": m199,
    "studentAchievementXpValue": m200,
    "studentAiActionDraftHint": MessageLookupByLibrary.simpleMessage(
      "Trợ lý soạn sẵn, bạn sửa được trước khi gửi.",
    ),
    "studentAiActionMessageLabel": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn",
    ),
    "studentAiActionOpenDenied": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa có quyền xem nội dung này",
    ),
    "studentAiActionOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa mở được. Thử lại nhé.",
    ),
    "studentAiActionOpenNotFound": MessageLookupByLibrary.simpleMessage(
      "Nội dung này không còn nữa",
    ),
    "studentAiActionSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "studentAiActionSendFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi được. Thử lại nhé.",
    ),
    "studentAiActionSendVia": MessageLookupByLibrary.simpleMessage(
      "Gửi qua tin nhắn với giáo viên",
    ),
    "studentAiActionSending": MessageLookupByLibrary.simpleMessage("Đang gửi"),
    "studentAiActionSent": MessageLookupByLibrary.simpleMessage("Đã nhắn"),
    "studentAiActionSentTo": m201,
    "studentAiActionSentToast": MessageLookupByLibrary.simpleMessage(
      "Đã gửi tin nhắn",
    ),
    "studentAiAskingAbout": m202,
    "studentAiCode": MessageLookupByLibrary.simpleMessage("Mã nguồn"),
    "studentAiCopied": MessageLookupByLibrary.simpleMessage("Đã sao chép"),
    "studentAiCopyCode": MessageLookupByLibrary.simpleMessage("Sao chép mã"),
    "studentAiDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Câu trả lời do AI tạo, có thể chưa chính xác. Hãy kiểm tra lại thông tin quan trọng.",
    ),
    "studentAiEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Hỏi trợ lý AI về bài học của bạn",
    ),
    "studentAiInputHint": MessageLookupByLibrary.simpleMessage("Nhập câu hỏi…"),
    "studentAiInterrupted": MessageLookupByLibrary.simpleMessage(
      "Câu trả lời bị gián đoạn.",
    ),
    "studentAiInvalidMessage": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi phải từ 1 đến 4000 ký tự.",
    ),
    "studentAiNewChat": MessageLookupByLibrary.simpleMessage(
      "Cuộc trò chuyện mới",
    ),
    "studentAiOpenLinkFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được liên kết",
    ),
    "studentAiRateLimited": m203,
    "studentAiRateLimitedNoTime": MessageLookupByLibrary.simpleMessage(
      "Bạn gửi quá nhanh. Vui lòng thử lại sau ít phút.",
    ),
    "studentAiRemoveContext": MessageLookupByLibrary.simpleMessage(
      "Bỏ ngữ cảnh bài học",
    ),
    "studentAiRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "studentAiSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "studentAiStop": MessageLookupByLibrary.simpleMessage("Dừng trả lời"),
    "studentAiStopped": MessageLookupByLibrary.simpleMessage("Đã dừng"),
    "studentAiThinking": MessageLookupByLibrary.simpleMessage("Đang trả lời…"),
    "studentAiTitle": MessageLookupByLibrary.simpleMessage("Trợ lý AI"),
    "studentAiUnavailable": MessageLookupByLibrary.simpleMessage(
      "Trợ lý AI tạm không khả dụng. Vui lòng thử lại sau.",
    ),
    "studentAiYou": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentAllCoursesCount": m204,
    "studentAllCoursesEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đăng ký khóa học nào. Hãy khám phá thư viện khóa học để bắt đầu hành trình học tập!",
    ),
    "studentAllCoursesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có khóa học nào",
    ),
    "studentAllCoursesFilterAll": m205,
    "studentAllCoursesFilterCompleted": m206,
    "studentAllCoursesFilterInProgress": m207,
    "studentAllCoursesNoMatchSubtitle": MessageLookupByLibrary.simpleMessage(
      "Hãy thử thay đổi từ khóa hoặc bộ lọc trạng thái.",
    ),
    "studentAllCoursesOverviewLabel": MessageLookupByLibrary.simpleMessage(
      "Tiến trình học tập tổng quan",
    ),
    "studentAllCoursesSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm kiếm theo tên khóa học hoặc giảng viên...",
    ),
    "studentAllCoursesSortProgress": MessageLookupByLibrary.simpleMessage(
      "Tiến độ cao nhất",
    ),
    "studentAllCoursesSortRecent": MessageLookupByLibrary.simpleMessage(
      "Mới học gần đây",
    ),
    "studentAllCoursesSortTitle": MessageLookupByLibrary.simpleMessage(
      "Tên A - Z",
    ),
    "studentAllCoursesStatAvgProgress": MessageLookupByLibrary.simpleMessage(
      "Tiến độ TB",
    ),
    "studentAllCoursesStatTotal": MessageLookupByLibrary.simpleMessage(
      "Tổng số",
    ),
    "studentAssignmentAwaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Chờ chấm",
    ),
    "studentAssignmentCourseFallback": MessageLookupByLibrary.simpleMessage(
      "Bài tập lớp",
    ),
    "studentAssignmentDaysLeft": m208,
    "studentAssignmentDescription": MessageLookupByLibrary.simpleMessage(
      "Đề bài",
    ),
    "studentAssignmentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết bài tập",
    ),
    "studentAssignmentDueAt": m209,
    "studentAssignmentDueToday": MessageLookupByLibrary.simpleMessage(
      "Hạn hôm nay",
    ),
    "studentAssignmentGradedMessage": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã chấm bài này.",
    ),
    "studentAssignmentLateAllowed": MessageLookupByLibrary.simpleMessage(
      "Đã quá hạn nhưng vẫn được nộp muộn.",
    ),
    "studentAssignmentLateClosed": MessageLookupByLibrary.simpleMessage(
      "Đã quá hạn nộp.",
    ),
    "studentAssignmentNoDescription": MessageLookupByLibrary.simpleMessage(
      "Chưa có đề bài.",
    ),
    "studentAssignmentNoDue": MessageLookupByLibrary.simpleMessage(
      "Chưa có hạn nộp",
    ),
    "studentAssignmentOpenCourse": MessageLookupByLibrary.simpleMessage(
      "Mở khoá học",
    ),
    "studentAssignmentScore": m210,
    "studentAssignmentStatusGraded": MessageLookupByLibrary.simpleMessage(
      "Đã chấm",
    ),
    "studentAssignmentStatusOverdue": MessageLookupByLibrary.simpleMessage(
      "Quá hạn",
    ),
    "studentAssignmentStatusSubmitted": MessageLookupByLibrary.simpleMessage(
      "Đã nộp",
    ),
    "studentAssignmentStatusTodo": MessageLookupByLibrary.simpleMessage(
      "Cần làm",
    ),
    "studentAssignmentSubmitOnWeb": MessageLookupByLibrary.simpleMessage(
      "Bài tập này nộp trên web ForteX. Ứng dụng chưa hỗ trợ nộp bài.",
    ),
    "studentAssignmentSubmittedAt": m211,
    "studentAssignmentSubmittedOnWeb": MessageLookupByLibrary.simpleMessage(
      "Đã nộp trên web",
    ),
    "studentAssignmentTypeHomework": MessageLookupByLibrary.simpleMessage(
      "Bài tập về nhà",
    ),
    "studentAssignmentTypeLiveCoding": MessageLookupByLibrary.simpleMessage(
      "Lập trình trực tiếp",
    ),
    "studentAssignmentTypeProject": MessageLookupByLibrary.simpleMessage(
      "Dự án",
    ),
    "studentAssignmentWaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Giáo viên chưa chấm bài này.",
    ),
    "studentAssignmentsEmptyHomeMessage": MessageLookupByLibrary.simpleMessage(
      "Tuyệt vời! Bạn đã hoàn thành tất cả nhiệm vụ được giao.",
    ),
    "studentAssignmentsEmptyHomeTitle": MessageLookupByLibrary.simpleMessage(
      "Không còn bài tập tồn đọng",
    ),
    "studentAssignmentsEmptyTab": MessageLookupByLibrary.simpleMessage(
      "Không có bài tập nào",
    ),
    "studentAssignmentsHomeTitle": MessageLookupByLibrary.simpleMessage(
      "Bài tập cần hoàn thành",
    ),
    "studentAssignmentsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được bài tập",
    ),
    "studentAssignmentsSeeAll": MessageLookupByLibrary.simpleMessage(
      "Xem tất cả",
    ),
    "studentAssignmentsTabLabel": m212,
    "studentAssignmentsTitle": MessageLookupByLibrary.simpleMessage("Bài tập"),
    "studentAttachmentsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có tài liệu",
    ),
    "studentAttachmentsForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền xem tài liệu này.",
    ),
    "studentAttachmentsLocked": MessageLookupByLibrary.simpleMessage(
      "Hãy hoàn thành bài học bắt buộc hoặc ghi danh để xem tài liệu.",
    ),
    "studentAttachmentsOpen": MessageLookupByLibrary.simpleMessage(
      "Mở tài liệu",
    ),
    "studentAttachmentsOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được tệp. Hãy tải lại danh sách và thử lại.",
    ),
    "studentAttachmentsRefresh": MessageLookupByLibrary.simpleMessage(
      "Tải lại tài liệu",
    ),
    "studentAttachmentsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Tài liệu chưa khả dụng. Vui lòng thử lại sau.",
    ),
    "studentAttendanceAbsent": MessageLookupByLibrary.simpleMessage("Vắng"),
    "studentAttendanceByClass": MessageLookupByLibrary.simpleMessage(
      "Theo lớp",
    ),
    "studentAttendanceClassCount": m213,
    "studentAttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi học nào được điểm danh.",
    ),
    "studentAttendanceExcused": MessageLookupByLibrary.simpleMessage("Có phép"),
    "studentAttendanceLate": MessageLookupByLibrary.simpleMessage("Muộn"),
    "studentAttendanceLateMinutes": m214,
    "studentAttendanceLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm",
    ),
    "studentAttendancePresent": MessageLookupByLibrary.simpleMessage("Có mặt"),
    "studentAttendanceRecent": MessageLookupByLibrary.simpleMessage(
      "Các buổi gần đây",
    ),
    "studentAttendanceTitle": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "studentAttendanceUnknown": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu",
    ),
    "studentBookmarkEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Lưu khóa học để xem lại sau",
    ),
    "studentBookmarkEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có khóa học đã lưu",
    ),
    "studentBookmarkRemoveTooltip": MessageLookupByLibrary.simpleMessage(
      "Bỏ lưu",
    ),
    "studentBookmarkSwipeHint": MessageLookupByLibrary.simpleMessage(
      "Vuốt sang trái để bỏ lưu",
    ),
    "studentBookmarkTitle": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "studentBookmarkUntitledCourse": MessageLookupByLibrary.simpleMessage(
      "Khóa học",
    ),
    "studentCalendarNextMonth": MessageLookupByLibrary.simpleMessage(
      "Tháng sau",
    ),
    "studentCalendarPrevMonth": MessageLookupByLibrary.simpleMessage(
      "Tháng trước",
    ),
    "studentCartActionFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa cập nhật được giỏ hàng. Thử lại nhé.",
    ),
    "studentCartAdded": MessageLookupByLibrary.simpleMessage("Đã thêm vào giỏ"),
    "studentCartAlreadyEnrolled": MessageLookupByLibrary.simpleMessage(
      "Bạn đã ghi danh khoá này",
    ),
    "studentCartChangeClass": MessageLookupByLibrary.simpleMessage("Đổi lớp"),
    "studentCartCheckout": MessageLookupByLibrary.simpleMessage("Thanh toán"),
    "studentCartClearBody": m215,
    "studentCartClearConfirm": MessageLookupByLibrary.simpleMessage("Xoá hết"),
    "studentCartClearTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá hết giỏ hàng?",
    ),
    "studentCartClearTooltip": MessageLookupByLibrary.simpleMessage("Xoá hết"),
    "studentCartEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Thêm khoá học để thanh toán một lần.",
    ),
    "studentCartEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Giỏ hàng trống",
    ),
    "studentCartLoadError": MessageLookupByLibrary.simpleMessage(
      "Không tải được giỏ hàng",
    ),
    "studentCartNeedClass": m216,
    "studentCartNoClass": MessageLookupByLibrary.simpleMessage("Chưa chọn lớp"),
    "studentCartParentBlocked": MessageLookupByLibrary.simpleMessage(
      "Tài khoản phụ huynh không mua được ở đây",
    ),
    "studentCartPickClass": MessageLookupByLibrary.simpleMessage("Chọn lớp"),
    "studentCartRemoveTooltip": MessageLookupByLibrary.simpleMessage(
      "Xoá khỏi giỏ",
    ),
    "studentCartRemoved": MessageLookupByLibrary.simpleMessage(
      "Đã xoá khỏi giỏ",
    ),
    "studentCartSelfPaced": MessageLookupByLibrary.simpleMessage("Tự học"),
    "studentCartTitle": MessageLookupByLibrary.simpleMessage("Giỏ hàng"),
    "studentCartTitleCount": m217,
    "studentCartTooltip": MessageLookupByLibrary.simpleMessage("Giỏ hàng"),
    "studentCartTooltipCount": m218,
    "studentCartTotalCount": m219,
    "studentCartView": MessageLookupByLibrary.simpleMessage("Xem giỏ"),
    "studentCertVerifyCourse": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "studentCertVerifyInvalid": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ không hợp lệ hoặc không tìm thấy.",
    ),
    "studentCertVerifyIssued": m220,
    "studentCertVerifyName": MessageLookupByLibrary.simpleMessage("Người học"),
    "studentCertVerifyNumber": MessageLookupByLibrary.simpleMessage(
      "Số chứng chỉ",
    ),
    "studentCertVerifyRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập số chứng chỉ.",
    ),
    "studentCertVerifyRevoked": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ này đã bị thu hồi.",
    ),
    "studentCertVerifySubmit": MessageLookupByLibrary.simpleMessage("Xác thực"),
    "studentCertVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "Xác thực chứng chỉ",
    ),
    "studentCertVerifyValid": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ hợp lệ",
    ),
    "studentCertificateCardTag": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ hoàn thành",
    ),
    "studentCertificateCourseFallback": MessageLookupByLibrary.simpleMessage(
      "Khóa học",
    ),
    "studentCertificateCourseUnknown": MessageLookupByLibrary.simpleMessage(
      "Không xác định được khóa học. Hãy mở chứng chỉ từ trang khóa học.",
    ),
    "studentCertificateEmptyCategory": MessageLookupByLibrary.simpleMessage(
      "Chưa có chứng chỉ nào trong danh mục này",
    ),
    "studentCertificateEnrollmentMissing": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy ghi danh hợp lệ để cấp chứng chỉ.",
    ),
    "studentCertificateHeroOverline": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ năng lực học thuật",
    ),
    "studentCertificateHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ & Văn bằng",
    ),
    "studentCertificateHeroVerifyNote": MessageLookupByLibrary.simpleMessage(
      "Mỗi chứng chỉ có mã số để tra cứu xác thực",
    ),
    "studentCertificateInstructor": m221,
    "studentCertificateInvalidBadge": MessageLookupByLibrary.simpleMessage(
      "Hết hiệu lực",
    ),
    "studentCertificateIssuedCount": m222,
    "studentCertificateNotEligible": MessageLookupByLibrary.simpleMessage(
      "Hãy hoàn thành khóa học trước khi nhận chứng chỉ.",
    ),
    "studentCertificateSectionIssued": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ đã cấp",
    ),
    "studentCertificateValidBadge": MessageLookupByLibrary.simpleMessage(
      "Còn hiệu lực",
    ),
    "studentCheckoutBank": MessageLookupByLibrary.simpleMessage(
      "Chuyển khoản thủ công",
    ),
    "studentCheckoutBankSub": MessageLookupByLibrary.simpleMessage(
      "Nhập số tài khoản và nội dung",
    ),
    "studentCheckoutClass": m223,
    "studentCheckoutCourses": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "studentCheckoutDiscount": MessageLookupByLibrary.simpleMessage("Giảm giá"),
    "studentCheckoutEdit": MessageLookupByLibrary.simpleMessage("Sửa"),
    "studentCheckoutFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tạo được đơn. Thử lại nhé.",
    ),
    "studentCheckoutInProgress": MessageLookupByLibrary.simpleMessage(
      "Bạn đang có đơn chờ thanh toán cho khoá này. Mở trong Đơn hàng của tôi.",
    ),
    "studentCheckoutNotForSale": MessageLookupByLibrary.simpleMessage(
      "Có khoá trong đơn đã ngừng bán",
    ),
    "studentCheckoutNote": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "studentCheckoutNoteHint": MessageLookupByLibrary.simpleMessage(
      "Không bắt buộc",
    ),
    "studentCheckoutPayWith": MessageLookupByLibrary.simpleMessage(
      "Thanh toán bằng",
    ),
    "studentCheckoutPlace": MessageLookupByLibrary.simpleMessage("Đặt hàng"),
    "studentCheckoutPlacing": MessageLookupByLibrary.simpleMessage(
      "Đang tạo đơn",
    ),
    "studentCheckoutQr": MessageLookupByLibrary.simpleMessage("Quét mã VietQR"),
    "studentCheckoutQrSub": MessageLookupByLibrary.simpleMessage(
      "Mở app ngân hàng và quét",
    ),
    "studentCheckoutSubtotal": MessageLookupByLibrary.simpleMessage("Tạm tính"),
    "studentCheckoutTitle": MessageLookupByLibrary.simpleMessage(
      "Xác nhận đơn",
    ),
    "studentCheckoutTotal": MessageLookupByLibrary.simpleMessage(
      "Tổng thanh toán",
    ),
    "studentCheckoutTotalShort": MessageLookupByLibrary.simpleMessage("Tổng"),
    "studentCheckoutVerifying": MessageLookupByLibrary.simpleMessage(
      "Đơn trước đang được đối soát. Thử lại sau nhé.",
    ),
    "studentCheckoutVoucherApplied": m224,
    "studentCheckoutVoucherApply": MessageLookupByLibrary.simpleMessage(
      "Áp dụng",
    ),
    "studentCheckoutVoucherExpired": MessageLookupByLibrary.simpleMessage(
      "Mã đã hết hạn",
    ),
    "studentCheckoutVoucherFirstOrder": MessageLookupByLibrary.simpleMessage(
      "Mã chỉ dùng cho đơn đầu tiên",
    ),
    "studentCheckoutVoucherHint": MessageLookupByLibrary.simpleMessage(
      "Nhập mã",
    ),
    "studentCheckoutVoucherInactive": MessageLookupByLibrary.simpleMessage(
      "Mã đang tạm tắt",
    ),
    "studentCheckoutVoucherInvalid": MessageLookupByLibrary.simpleMessage(
      "Mã giảm giá không hợp lệ",
    ),
    "studentCheckoutVoucherLabel": MessageLookupByLibrary.simpleMessage(
      "Mã giảm giá",
    ),
    "studentCheckoutVoucherMin": m225,
    "studentCheckoutVoucherMinNotMet": MessageLookupByLibrary.simpleMessage(
      "Đơn chưa đạt giá trị tối thiểu của mã",
    ),
    "studentCheckoutVoucherNotApplicable": MessageLookupByLibrary.simpleMessage(
      "Mã không áp dụng cho đơn này",
    ),
    "studentCheckoutVoucherNotFound": MessageLookupByLibrary.simpleMessage(
      "Mã không tồn tại",
    ),
    "studentCheckoutVoucherNotStarted": MessageLookupByLibrary.simpleMessage(
      "Mã chưa đến ngày dùng",
    ),
    "studentCheckoutVoucherPaymentMethod": MessageLookupByLibrary.simpleMessage(
      "Mã không dùng được với cách thanh toán này",
    ),
    "studentCheckoutVoucherPick": MessageLookupByLibrary.simpleMessage(
      "Chọn từ kho voucher",
    ),
    "studentCheckoutVoucherPoints": MessageLookupByLibrary.simpleMessage(
      "Mã đổi điểm không dùng khi mua khoá",
    ),
    "studentCheckoutVoucherRemove": MessageLookupByLibrary.simpleMessage("Bỏ"),
    "studentCheckoutVoucherUsedUp": MessageLookupByLibrary.simpleMessage(
      "Mã đã hết lượt",
    ),
    "studentCheckoutVoucherUserLimit": MessageLookupByLibrary.simpleMessage(
      "Bạn đã dùng hết lượt của mã này",
    ),
    "studentClassFull": MessageLookupByLibrary.simpleMessage(
      "Lớp đã hết chỗ. Hãy chọn lớp khác.",
    ),
    "studentClassNotOpen": MessageLookupByLibrary.simpleMessage(
      "Lớp không còn mở. Hãy chọn lớp khác.",
    ),
    "studentClassPickerContinue": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục",
    ),
    "studentClassPickerEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Khoá này hiện không nhận đăng ký.",
    ),
    "studentClassPickerEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có lớp đang mở",
    ),
    "studentClassPickerFrom": m226,
    "studentClassPickerFull": MessageLookupByLibrary.simpleMessage("Hết chỗ"),
    "studentClassPickerJoined": MessageLookupByLibrary.simpleMessage(
      "Đã vào lớp",
    ),
    "studentClassPickerLoadError": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách lớp",
    ),
    "studentClassPickerOpen": MessageLookupByLibrary.simpleMessage("Còn chỗ"),
    "studentClassPickerSeats": m227,
    "studentClassPickerSubtitle": m228,
    "studentClassPickerTitle": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp học",
    ),
    "studentCodeActual": MessageLookupByLibrary.simpleMessage("Thực tế"),
    "studentCodeAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Chưa nộp bài",
    ),
    "studentCodeAssignmentSubmittedAt": m229,
    "studentCodeAutoSaved": m230,
    "studentCodeCompileError": MessageLookupByLibrary.simpleMessage(
      "Lỗi biên dịch",
    ),
    "studentCodeCompileNote": MessageLookupByLibrary.simpleMessage(
      "Không chấm được, sửa lỗi rồi nộp lại.",
    ),
    "studentCodeCompileOutput": MessageLookupByLibrary.simpleMessage(
      "Compile output",
    ),
    "studentCodeCopied": MessageLookupByLibrary.simpleMessage("Đã sao chép"),
    "studentCodeCopy": MessageLookupByLibrary.simpleMessage("Sao chép code"),
    "studentCodeCustomInput": MessageLookupByLibrary.simpleMessage(
      "Chạy với input riêng",
    ),
    "studentCodeCustomInputHint": MessageLookupByLibrary.simpleMessage(
      "Nhập input…",
    ),
    "studentCodeDifficultyEasy": MessageLookupByLibrary.simpleMessage("Dễ"),
    "studentCodeDifficultyHard": MessageLookupByLibrary.simpleMessage("Khó"),
    "studentCodeDifficultyMedium": MessageLookupByLibrary.simpleMessage(
      "Trung bình",
    ),
    "studentCodeDueAt": m231,
    "studentCodeEditCode": MessageLookupByLibrary.simpleMessage("Sửa code"),
    "studentCodeErrArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, không nộp thêm được.",
    ),
    "studentCodeErrContestEnded": MessageLookupByLibrary.simpleMessage(
      "Đã hết thời gian làm bài.",
    ),
    "studentCodeErrContestNotActive": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi không trong thời gian làm bài.",
    ),
    "studentCodeErrContestNotJoined": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đăng ký cuộc thi.",
    ),
    "studentCodeErrDeadline": MessageLookupByLibrary.simpleMessage(
      "Bài tập đã quá hạn nộp.",
    ),
    "studentCodeErrInvalidCode": MessageLookupByLibrary.simpleMessage(
      "Code trống hoặc quá dài.",
    ),
    "studentCodeErrJudgeBusy": MessageLookupByLibrary.simpleMessage(
      "Bài trước đang được chấm, chờ chút rồi gửi lại.",
    ),
    "studentCodeErrJudgeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chấm đang bận, bài chưa được tính. Thử lại sau.",
    ),
    "studentCodeErrLanguage": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ này không được phép cho bài này.",
    ),
    "studentCodeErrLateClosed": MessageLookupByLibrary.simpleMessage(
      "Đã hết thời gian nộp muộn.",
    ),
    "studentCodeErrLessonLocked": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa được làm bài này.",
    ),
    "studentCodeErrNetwork": MessageLookupByLibrary.simpleMessage(
      "Mất kết nối, kiểm tra mạng rồi thử lại.",
    ),
    "studentCodeErrNoTests": MessageLookupByLibrary.simpleMessage(
      "Bài chưa có test để chấm, hãy báo giáo viên.",
    ),
    "studentCodeErrNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy bài.",
    ),
    "studentCodeErrPartnerLocked": MessageLookupByLibrary.simpleMessage(
      "Nội dung đang tạm khoá.",
    ),
    "studentCodeErrRateLimited": MessageLookupByLibrary.simpleMessage(
      "Thao tác quá nhanh, chờ một lát.",
    ),
    "studentCodeErrRateLimitedWait": m232,
    "studentCodeErrSession": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập hết hạn.",
    ),
    "studentCodeErrUnknown": MessageLookupByLibrary.simpleMessage(
      "Có lỗi xảy ra, thử lại sau.",
    ),
    "studentCodeExamples": MessageLookupByLibrary.simpleMessage("Ví dụ"),
    "studentCodeExpected": MessageLookupByLibrary.simpleMessage("Mong đợi"),
    "studentCodeFontSize": MessageLookupByLibrary.simpleMessage("Cỡ chữ"),
    "studentCodeHintBusyMessage": MessageLookupByLibrary.simpleMessage(
      "Thử lại sau nhé.",
    ),
    "studentCodeHintBusyTitle": MessageLookupByLibrary.simpleMessage(
      "Trợ lý đang bận",
    ),
    "studentCodeHintButton": MessageLookupByLibrary.simpleMessage("Gợi ý"),
    "studentCodeHintCategoryMemoryLimit": MessageLookupByLibrary.simpleMessage(
      "Quá bộ nhớ",
    ),
    "studentCodeHintCategoryRuntime": MessageLookupByLibrary.simpleMessage(
      "Lỗi chạy",
    ),
    "studentCodeHintCategorySyntax": MessageLookupByLibrary.simpleMessage(
      "Lỗi cú pháp",
    ),
    "studentCodeHintCategoryTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Quá thời gian",
    ),
    "studentCodeHintCategoryWrongAnswer": MessageLookupByLibrary.simpleMessage(
      "Sai kết quả",
    ),
    "studentCodeHintClose": MessageLookupByLibrary.simpleMessage("Đóng"),
    "studentCodeHintEmptyCode": MessageLookupByLibrary.simpleMessage(
      "Viết vài dòng code rồi hỏi gợi ý nhé.",
    ),
    "studentCodeHintFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa lấy được gợi ý",
    ),
    "studentCodeHintLastSubmission": MessageLookupByLibrary.simpleMessage(
      "Lần nộp gần nhất: ",
    ),
    "studentCodeHintLevelClose": MessageLookupByLibrary.simpleMessage(
      "Gần đáp án",
    ),
    "studentCodeHintLevelLight": MessageLookupByLibrary.simpleMessage(
      "Gợi ý nhẹ",
    ),
    "studentCodeHintLevelSpecific": MessageLookupByLibrary.simpleMessage(
      "Cụ thể hơn",
    ),
    "studentCodeHintMore": MessageLookupByLibrary.simpleMessage("Gợi ý kỹ hơn"),
    "studentCodeHintRateLimitedMessage": MessageLookupByLibrary.simpleMessage(
      "Chờ khoảng một phút rồi hỏi tiếp nhé.",
    ),
    "studentCodeHintRateLimitedTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn hỏi hơi nhanh",
    ),
    "studentCodeHintThinking": MessageLookupByLibrary.simpleMessage(
      "Đang xem code của bạn…",
    ),
    "studentCodeHintTitle": MessageLookupByLibrary.simpleMessage("Gợi ý"),
    "studentCodeHintTooLong": MessageLookupByLibrary.simpleMessage(
      "Code dài quá 20.000 ký tự, rút gọn rồi hỏi lại nhé.",
    ),
    "studentCodeHistoryBest": MessageLookupByLibrary.simpleMessage(
      "Điểm cao nhất",
    ),
    "studentCodeHistoryCount": MessageLookupByLibrary.simpleMessage("Lần nộp"),
    "studentCodeHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa nộp lần nào",
    ),
    "studentCodeHistoryItemTitle": m233,
    "studentCodeHistoryLate": m234,
    "studentCodeHistoryTests": m235,
    "studentCodeHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch sử nộp",
    ),
    "studentCodeInput": MessageLookupByLibrary.simpleMessage("Input"),
    "studentCodeInsertKey": m236,
    "studentCodeJudgeUnavailableNote": MessageLookupByLibrary.simpleMessage(
      "Máy chấm lỗi, bài chưa được tính. Nộp lại sau.",
    ),
    "studentCodeJudging": MessageLookupByLibrary.simpleMessage("Đang chấm…"),
    "studentCodeJudgingHint": MessageLookupByLibrary.simpleMessage(
      "Thường xong dưới 10 giây.",
    ),
    "studentCodeJudgingSlow": MessageLookupByLibrary.simpleMessage(
      "Chưa có kết quả. Xem lại trong lịch sử nộp sau ít phút.",
    ),
    "studentCodeLanguage": MessageLookupByLibrary.simpleMessage("Ngôn ngữ"),
    "studentCodeLanguageUnavailable": m237,
    "studentCodeLastResult": MessageLookupByLibrary.simpleMessage(
      "Xem lần nộp gần nhất",
    ),
    "studentCodeLatePenalty": m238,
    "studentCodeLeaveExit": MessageLookupByLibrary.simpleMessage("Thoát"),
    "studentCodeLeaveMessage": MessageLookupByLibrary.simpleMessage(
      "Code được lưu trên máy này, chưa được chấm.",
    ),
    "studentCodeLeaveStay": MessageLookupByLibrary.simpleMessage("Ở lại"),
    "studentCodeLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Thoát khi chưa nộp?",
    ),
    "studentCodeLessonNotPassed": MessageLookupByLibrary.simpleMessage(
      "Chưa đạt yêu cầu",
    ),
    "studentCodeLessonPassed": MessageLookupByLibrary.simpleMessage(
      "Đạt yêu cầu",
    ),
    "studentCodeLimits": m239,
    "studentCodeLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được đề bài",
    ),
    "studentCodeMemory": MessageLookupByLibrary.simpleMessage("Bộ nhớ"),
    "studentCodeMs": m240,
    "studentCodeNoLanguage": MessageLookupByLibrary.simpleMessage(
      "Bài này không có ngôn ngữ chấm tự động.",
    ),
    "studentCodeOpenInEditor": MessageLookupByLibrary.simpleMessage(
      "Mở trong editor",
    ),
    "studentCodeOutput": MessageLookupByLibrary.simpleMessage("Output"),
    "studentCodeOutputClose": MessageLookupByLibrary.simpleMessage(
      "Đóng kết quả",
    ),
    "studentCodeOutputCollapse": MessageLookupByLibrary.simpleMessage(
      "Thu gọn",
    ),
    "studentCodeOutputEmpty": MessageLookupByLibrary.simpleMessage(
      "(không có output)",
    ),
    "studentCodeOutputExpand": MessageLookupByLibrary.simpleMessage("Mở rộng"),
    "studentCodePoints": m241,
    "studentCodeQuickKeys": MessageLookupByLibrary.simpleMessage("Ký tự nhanh"),
    "studentCodeReplaceConfirm": MessageLookupByLibrary.simpleMessage("Thay"),
    "studentCodeReplaceMessage": MessageLookupByLibrary.simpleMessage(
      "Code trong editor sẽ được thay bằng code của lần nộp này.",
    ),
    "studentCodeReplaceTitle": MessageLookupByLibrary.simpleMessage(
      "Thay code đang làm?",
    ),
    "studentCodeResultSubtitle": m242,
    "studentCodeResultTitle": MessageLookupByLibrary.simpleMessage(
      "Kết quả nộp",
    ),
    "studentCodeRoomContinue": MessageLookupByLibrary.simpleMessage("Làm tiếp"),
    "studentCodeRoomDuration": MessageLookupByLibrary.simpleMessage(
      "Thời gian làm",
    ),
    "studentCodeRoomEnter": MessageLookupByLibrary.simpleMessage(
      "Vào phòng thi",
    ),
    "studentCodeRoomFinish": MessageLookupByLibrary.simpleMessage(
      "Kết thúc bài thi",
    ),
    "studentCodeRoomFinishConfirm": MessageLookupByLibrary.simpleMessage(
      "Kết thúc",
    ),
    "studentCodeRoomFinishMessage": m243,
    "studentCodeRoomFinishMessageAll": m244,
    "studentCodeRoomFinishTitle": MessageLookupByLibrary.simpleMessage(
      "Kết thúc bài thi?",
    ),
    "studentCodeRoomFinished": MessageLookupByLibrary.simpleMessage(
      "Bạn đã kết thúc bài thi",
    ),
    "studentCodeRoomMaxScore": MessageLookupByLibrary.simpleMessage(
      "Điểm tối đa",
    ),
    "studentCodeRoomMinutes": MessageLookupByLibrary.simpleMessage("phút"),
    "studentCodeRoomNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Chưa nộp",
    ),
    "studentCodeRoomProblemList": MessageLookupByLibrary.simpleMessage(
      "Đề thi",
    ),
    "studentCodeRoomProblemMeta": m245,
    "studentCodeRoomProblems": MessageLookupByLibrary.simpleMessage("Đề"),
    "studentCodeRoomRule1": MessageLookupByLibrary.simpleMessage(
      "Đồng hồ chạy từ lúc bấm Bắt đầu, không tạm dừng.",
    ),
    "studentCodeRoomRule2": MessageLookupByLibrary.simpleMessage(
      "Nộp nhiều lần, lấy lần điểm cao nhất mỗi đề.",
    ),
    "studentCodeRoomRule3": MessageLookupByLibrary.simpleMessage(
      "Hết giờ thì bài tự kết thúc.",
    ),
    "studentCodeRoomRules": MessageLookupByLibrary.simpleMessage("Luật thi"),
    "studentCodeRoomScore": MessageLookupByLibrary.simpleMessage(
      "Điểm hiện tại",
    ),
    "studentCodeRoomSolved": MessageLookupByLibrary.simpleMessage("Đã đạt"),
    "studentCodeRoomStart": MessageLookupByLibrary.simpleMessage("Bắt đầu"),
    "studentCodeRoomTimeLeft": MessageLookupByLibrary.simpleMessage(
      "Thời gian còn lại",
    ),
    "studentCodeRoomTimeUp": MessageLookupByLibrary.simpleMessage(
      "Hết giờ làm bài",
    ),
    "studentCodeRunCustom": MessageLookupByLibrary.simpleMessage("Chạy"),
    "studentCodeRunSamples": MessageLookupByLibrary.simpleMessage("Chạy thử"),
    "studentCodeRunning": MessageLookupByLibrary.simpleMessage("Đang chạy"),
    "studentCodeSampleLabel": m246,
    "studentCodeSampleSummary": m247,
    "studentCodeStartWork": MessageLookupByLibrary.simpleMessage("Làm bài"),
    "studentCodeStatPassed": MessageLookupByLibrary.simpleMessage("Test đạt"),
    "studentCodeStatScore": MessageLookupByLibrary.simpleMessage("Điểm"),
    "studentCodeStatSlowest": MessageLookupByLibrary.simpleMessage("Lâu nhất"),
    "studentCodeSubmit": MessageLookupByLibrary.simpleMessage("Nộp bài"),
    "studentCodeTabCode": MessageLookupByLibrary.simpleMessage("Code"),
    "studentCodeTabProblem": MessageLookupByLibrary.simpleMessage("Đề bài"),
    "studentCodeTestCompile": MessageLookupByLibrary.simpleMessage(
      "Lỗi biên dịch",
    ),
    "studentCodeTestFailed": MessageLookupByLibrary.simpleMessage("Sai"),
    "studentCodeTestHidden": MessageLookupByLibrary.simpleMessage("Test ẩn"),
    "studentCodeTestMemory": MessageLookupByLibrary.simpleMessage("Quá bộ nhớ"),
    "studentCodeTestNotRun": MessageLookupByLibrary.simpleMessage("Chưa chạy"),
    "studentCodeTestPassed": MessageLookupByLibrary.simpleMessage("Đạt"),
    "studentCodeTestRuntime": MessageLookupByLibrary.simpleMessage("Lỗi chạy"),
    "studentCodeTestTimeout": MessageLookupByLibrary.simpleMessage("Quá giờ"),
    "studentCodeTestTitle": m248,
    "studentCodeTestcases": MessageLookupByLibrary.simpleMessage("Testcase"),
    "studentCodeTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "studentCodeVerdictAccepted": MessageLookupByLibrary.simpleMessage(
      "Accepted",
    ),
    "studentCodeVerdictCompilationError": MessageLookupByLibrary.simpleMessage(
      "Compilation Error",
    ),
    "studentCodeVerdictJudgeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chấm lỗi",
    ),
    "studentCodeVerdictMemoryLimit": MessageLookupByLibrary.simpleMessage(
      "Memory Limit Exceeded",
    ),
    "studentCodeVerdictNoTests": MessageLookupByLibrary.simpleMessage(
      "Chưa có test",
    ),
    "studentCodeVerdictPending": MessageLookupByLibrary.simpleMessage(
      "Đang chấm",
    ),
    "studentCodeVerdictRuntimeError": MessageLookupByLibrary.simpleMessage(
      "Runtime Error",
    ),
    "studentCodeVerdictTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Time Limit Exceeded",
    ),
    "studentCodeVerdictUnknown": MessageLookupByLibrary.simpleMessage(
      "Không rõ",
    ),
    "studentCodeVerdictWrongAnswer": MessageLookupByLibrary.simpleMessage(
      "Wrong Answer",
    ),
    "studentCodeViewResult": MessageLookupByLibrary.simpleMessage(
      "Xem kết quả",
    ),
    "studentCoinBalanceLabel": MessageLookupByLibrary.simpleMessage(
      "Số dư hiện tại",
    ),
    "studentCoinBonus": m249,
    "studentCoinBuyHistory": MessageLookupByLibrary.simpleMessage(
      "Lịch sử mua xu",
    ),
    "studentCoinBuyTitle": MessageLookupByLibrary.simpleMessage("Mua xu"),
    "studentCoinDiscount": m250,
    "studentCoinFeatured": MessageLookupByLibrary.simpleMessage("Phổ biến"),
    "studentCoinGiftAmount": MessageLookupByLibrary.simpleMessage("Số xu"),
    "studentCoinGiftChange": MessageLookupByLibrary.simpleMessage("Đổi"),
    "studentCoinGiftConfirm": MessageLookupByLibrary.simpleMessage("Tặng"),
    "studentCoinGiftConfirmText": MessageLookupByLibrary.simpleMessage(
      "Không hoàn lại được sau khi tặng.",
    ),
    "studentCoinGiftConfirmTitle": m251,
    "studentCoinGiftDoneText": m252,
    "studentCoinGiftDoneTitle": m253,
    "studentCoinGiftFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tặng được xu",
    ),
    "studentCoinGiftFriend": MessageLookupByLibrary.simpleMessage("bạn bè"),
    "studentCoinGiftFriendsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bạn bè để tặng",
    ),
    "studentCoinGiftFriendsFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách bạn bè",
    ),
    "studentCoinGiftInsufficient": m254,
    "studentCoinGiftInvalidAmount": MessageLookupByLibrary.simpleMessage(
      "Số xu tặng phải lớn hơn 0",
    ),
    "studentCoinGiftMessage": MessageLookupByLibrary.simpleMessage("Lời nhắn"),
    "studentCoinGiftNewBalance": MessageLookupByLibrary.simpleMessage(
      "Số dư mới",
    ),
    "studentCoinGiftNotEnough": MessageLookupByLibrary.simpleMessage(
      "Không đủ xu để tặng",
    ),
    "studentCoinGiftPick": MessageLookupByLibrary.simpleMessage(
      "Chọn người nhận",
    ),
    "studentCoinGiftReceiver": MessageLookupByLibrary.simpleMessage(
      "Người nhận",
    ),
    "studentCoinGiftReceiverNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy người nhận hoặc tài khoản đã bị khoá",
    ),
    "studentCoinGiftRemaining": m255,
    "studentCoinGiftSelf": MessageLookupByLibrary.simpleMessage(
      "Không thể tự tặng xu cho chính mình",
    ),
    "studentCoinGiftSubmit": m256,
    "studentCoinGiftTitle": MessageLookupByLibrary.simpleMessage("Tặng xu"),
    "studentCoinGiftUncertain": MessageLookupByLibrary.simpleMessage(
      "Không chắc đã tặng, kiểm tra số dư trước khi gửi lại.",
    ),
    "studentCoinHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa mua xu lần nào",
    ),
    "studentCoinHistoryFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được lịch sử mua xu",
    ),
    "studentCoinHistoryTotal": m257,
    "studentCoinPackagesEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có gói xu",
    ),
    "studentCoinPackagesFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được gói xu",
    ),
    "studentCoinPay": MessageLookupByLibrary.simpleMessage("Thanh toán"),
    "studentCoinPickPackage": MessageLookupByLibrary.simpleMessage("Chọn gói"),
    "studentCoinPurchaseFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tạo được lượt mua xu",
    ),
    "studentCoinStatusCredited": MessageLookupByLibrary.simpleMessage(
      "Đã cộng",
    ),
    "studentCoinsBalance": m258,
    "studentCoinsCancel": MessageLookupByLibrary.simpleMessage("Huỷ"),
    "studentCoinsConfirm": m259,
    "studentCoinsCost": m260,
    "studentCoinsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có giao dịch",
    ),
    "studentCoinsHistory": MessageLookupByLibrary.simpleMessage(
      "Lịch sử giao dịch",
    ),
    "studentCoinsInsufficient": MessageLookupByLibrary.simpleMessage(
      "Không đủ xu",
    ),
    "studentCoinsMore": MessageLookupByLibrary.simpleMessage("Tải thêm"),
    "studentCoinsOutOfStock": MessageLookupByLibrary.simpleMessage("Hết quà"),
    "studentCoinsOwned": MessageLookupByLibrary.simpleMessage(
      "Bạn đã có voucher này",
    ),
    "studentCoinsPending": MessageLookupByLibrary.simpleMessage(
      "Lần đổi quà trước đang xử lý. Hãy thử lại sau ít phút.",
    ),
    "studentCoinsRedeem": MessageLookupByLibrary.simpleMessage("Đổi quà"),
    "studentCoinsRewards": MessageLookupByLibrary.simpleMessage("Quà đổi xu"),
    "studentCoinsRewardsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có quà đổi xu",
    ),
    "studentCoinsSuccess": MessageLookupByLibrary.simpleMessage(
      "Đã đổi quà. Xem trong Voucher của tôi.",
    ),
    "studentCoinsTitle": MessageLookupByLibrary.simpleMessage("Xu của tôi"),
    "studentCoinsTransaction": MessageLookupByLibrary.simpleMessage(
      "Giao dịch xu",
    ),
    "studentCoinsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Quà hiện chưa đổi được",
    ),
    "studentContestAgendaToday": m261,
    "studentContestAlreadySubmittedBody": MessageLookupByLibrary.simpleMessage(
      "Mỗi thí sinh chỉ nộp một lần.",
    ),
    "studentContestAnswerPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Nhập câu trả lời…",
    ),
    "studentContestAnswered": m262,
    "studentContestAnswersAt": m263,
    "studentContestAnswersPending": MessageLookupByLibrary.simpleMessage(
      "Đáp án công bố sau khi cuộc thi kết thúc.",
    ),
    "studentContestAutoSubmittedTitle": MessageLookupByLibrary.simpleMessage(
      "Hết giờ, hệ thống đã tự nộp bài",
    ),
    "studentContestAwardCertificate": m264,
    "studentContestAwardPending": MessageLookupByLibrary.simpleMessage(
      "Hạng và giải thưởng có sau khi chốt kết quả.",
    ),
    "studentContestAwardTitle": MessageLookupByLibrary.simpleMessage(
      "Giải thưởng của bạn",
    ),
    "studentContestAwardVoucherCode": m265,
    "studentContestBackToContest": MessageLookupByLibrary.simpleMessage(
      "Về trang cuộc thi",
    ),
    "studentContestBlockClosed": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi đã đóng đăng ký.",
    ),
    "studentContestBlockCourse": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi chỉ dành cho học viên của khoá học liên kết.",
    ),
    "studentContestBlockFull": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi đã đủ số người tham gia.",
    ),
    "studentContestBlockLogin": MessageLookupByLibrary.simpleMessage(
      "Đăng nhập để tham gia cuộc thi.",
    ),
    "studentContestBlockOwner": MessageLookupByLibrary.simpleMessage(
      "Bạn là người tạo cuộc thi này nên không thể tham gia.",
    ),
    "studentContestBlockRole": MessageLookupByLibrary.simpleMessage(
      "Chỉ học viên được tham gia cuộc thi.",
    ),
    "studentContestBlockUnknown": MessageLookupByLibrary.simpleMessage(
      "Hiện chưa thể tham gia cuộc thi này.",
    ),
    "studentContestCertificateAwarded": MessageLookupByLibrary.simpleMessage(
      "được trao chứng nhận tại cuộc thi",
    ),
    "studentContestCertificateIssued": m266,
    "studentContestCertificateLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được chứng nhận",
    ),
    "studentContestCertificateMin": m267,
    "studentContestCertificateNone": MessageLookupByLibrary.simpleMessage(
      "Bạn không có chứng nhận cho cuộc thi này.",
    ),
    "studentContestCertificateNumber": m268,
    "studentContestCertificateRank": m269,
    "studentContestCertificateTitle": MessageLookupByLibrary.simpleMessage(
      "Chứng nhận cuộc thi",
    ),
    "studentContestCodingOnWeb": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi lập trình làm trên web ForteX.",
    ),
    "studentContestContinue": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục làm bài",
    ),
    "studentContestCourse": m270,
    "studentContestDescription": MessageLookupByLibrary.simpleMessage("Mô tả"),
    "studentContestDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi",
    ),
    "studentContestDuration": m271,
    "studentContestEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có cuộc thi nào",
    ),
    "studentContestEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không có cuộc thi nào ở mục này",
    ),
    "studentContestEmptyMine": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đăng ký cuộc thi nào",
    ),
    "studentContestEndsAt": m272,
    "studentContestEnter": MessageLookupByLibrary.simpleMessage("Vào thi"),
    "studentContestErrorAlreadySubmitted": MessageLookupByLibrary.simpleMessage(
      "Bạn đã nộp bài.",
    ),
    "studentContestErrorDeadline": MessageLookupByLibrary.simpleMessage(
      "Đã hết thời gian làm bài.",
    ),
    "studentContestErrorNotActive": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi không trong thời gian làm bài.",
    ),
    "studentContestErrorNotJoined": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đăng ký cuộc thi này.",
    ),
    "studentContestErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Thao tác quá nhanh, vui lòng đợi một lát.",
    ),
    "studentContestExpiredInfo": MessageLookupByLibrary.simpleMessage(
      "Bạn đã hết giờ, bài không được tính.",
    ),
    "studentContestExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Đã hết giờ làm bài",
    ),
    "studentContestHintFill": MessageLookupByLibrary.simpleMessage(
      "Điền câu trả lời",
    ),
    "studentContestHintMultiple": MessageLookupByLibrary.simpleMessage(
      "Chọn tất cả đáp án đúng",
    ),
    "studentContestHintSingle": MessageLookupByLibrary.simpleMessage(
      "Chọn một đáp án",
    ),
    "studentContestHintTrueFalse": MessageLookupByLibrary.simpleMessage(
      "Đúng hay sai",
    ),
    "studentContestHintUnsupported": MessageLookupByLibrary.simpleMessage(
      "Loại câu hỏi này chưa hỗ trợ trên app, sẽ để trống.",
    ),
    "studentContestJoin": MessageLookupByLibrary.simpleMessage(
      "Đăng ký tham gia",
    ),
    "studentContestJoinFailed": m273,
    "studentContestKeepWorking": MessageLookupByLibrary.simpleMessage(
      "Làm tiếp",
    ),
    "studentContestLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có thí sinh nào được xếp hạng",
    ),
    "studentContestLeaderboardFinal": MessageLookupByLibrary.simpleMessage(
      "Xếp hạng chính thức",
    ),
    "studentContestLeaderboardHidden": MessageLookupByLibrary.simpleMessage(
      "Bảng xếp hạng hiển thị sau khi cuộc thi kết thúc.",
    ),
    "studentContestLeaderboardLive": MessageLookupByLibrary.simpleMessage(
      "Xếp hạng tạm thời, chưa chốt",
    ),
    "studentContestLeaderboardLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được bảng xếp hạng",
    ),
    "studentContestLeaderboardOpenProfile": m274,
    "studentContestLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Bảng xếp hạng",
    ),
    "studentContestLeave": MessageLookupByLibrary.simpleMessage("Rời đi"),
    "studentContestLeaveBody": MessageLookupByLibrary.simpleMessage(
      "Đồng hồ vẫn chạy ở máy chủ. Bạn có thể quay lại khi còn giờ.",
    ),
    "studentContestLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Rời màn làm bài?",
    ),
    "studentContestLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được cuộc thi",
    ),
    "studentContestLoadMore": MessageLookupByLibrary.simpleMessage("Tải thêm"),
    "studentContestNoAwardFinalized": MessageLookupByLibrary.simpleMessage(
      "Kết quả đã chốt. Lần này bạn chưa đạt giải.",
    ),
    "studentContestNoQuestions": MessageLookupByLibrary.simpleMessage(
      "Đề thi chưa có câu hỏi.",
    ),
    "studentContestNoResult": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa nộp bài cuộc thi này.",
    ),
    "studentContestNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy cuộc thi.",
    ),
    "studentContestNowMarker": MessageLookupByLibrary.simpleMessage("Bây giờ"),
    "studentContestParticipants": m275,
    "studentContestParticipantsMax": m276,
    "studentContestPhaseActive": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "studentContestPhaseEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "studentContestPhaseFinalized": MessageLookupByLibrary.simpleMessage(
      "Đã có kết quả",
    ),
    "studentContestPhaseOther": MessageLookupByLibrary.simpleMessage(
      "Không khả dụng",
    ),
    "studentContestPhaseUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp diễn ra",
    ),
    "studentContestPoints": m277,
    "studentContestPreparing": MessageLookupByLibrary.simpleMessage(
      "Đang chuẩn bị đề thi…",
    ),
    "studentContestPrizeCertificate": MessageLookupByLibrary.simpleMessage(
      "Chứng nhận",
    ),
    "studentContestPrizeRank": m278,
    "studentContestPrizeRankRange": m279,
    "studentContestPrizeVoucher": m280,
    "studentContestPrizes": MessageLookupByLibrary.simpleMessage("Giải thưởng"),
    "studentContestQuestionCount": m281,
    "studentContestQuestionLabel": m282,
    "studentContestRankPending": MessageLookupByLibrary.simpleMessage(
      "Chưa chốt",
    ),
    "studentContestReadyBody": MessageLookupByLibrary.simpleMessage(
      "Đồng hồ chạy khi bạn bấm Bắt đầu và tính theo giờ máy chủ. Hết giờ bài tự nộp. Mỗi thí sinh chỉ nộp một lần.",
    ),
    "studentContestReadyTitle": MessageLookupByLibrary.simpleMessage(
      "Sẵn sàng làm bài?",
    ),
    "studentContestRegisteredMissed": MessageLookupByLibrary.simpleMessage(
      "Bạn đã đăng ký nhưng không làm bài trong thời gian thi.",
    ),
    "studentContestRegisteredUpcoming": m283,
    "studentContestResultLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được kết quả",
    ),
    "studentContestResultPercent": MessageLookupByLibrary.simpleMessage(
      "Tỉ lệ",
    ),
    "studentContestResultRank": MessageLookupByLibrary.simpleMessage("Hạng"),
    "studentContestResultScore": MessageLookupByLibrary.simpleMessage("Điểm"),
    "studentContestResultTime": MessageLookupByLibrary.simpleMessage(
      "Thời gian",
    ),
    "studentContestResultTitle": MessageLookupByLibrary.simpleMessage(
      "Kết quả của bạn",
    ),
    "studentContestRetrySubmit": MessageLookupByLibrary.simpleMessage(
      "Nộp lại",
    ),
    "studentContestReviewAccepted": m284,
    "studentContestReviewCorrect": MessageLookupByLibrary.simpleMessage("Đúng"),
    "studentContestReviewCorrectOption": MessageLookupByLibrary.simpleMessage(
      "Đáp án đúng",
    ),
    "studentContestReviewExplanation": m285,
    "studentContestReviewNoAnswer": MessageLookupByLibrary.simpleMessage(
      "Không trả lời",
    ),
    "studentContestReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Đáp án và giải thích",
    ),
    "studentContestReviewWrong": MessageLookupByLibrary.simpleMessage("Sai"),
    "studentContestReviewYourAnswer": m286,
    "studentContestReviewYourOption": MessageLookupByLibrary.simpleMessage(
      "Bạn chọn",
    ),
    "studentContestSchedule": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "studentContestServerScore": m287,
    "studentContestStart": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu làm bài",
    ),
    "studentContestStartFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể bắt đầu làm bài",
    ),
    "studentContestStartsAt": m288,
    "studentContestSubmit": MessageLookupByLibrary.simpleMessage("Nộp bài"),
    "studentContestSubmitConfirmBody": m289,
    "studentContestSubmitConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Nộp bài thi?",
    ),
    "studentContestSubmitFailed": m290,
    "studentContestSubmittedAt": m291,
    "studentContestSubmittedTitle": MessageLookupByLibrary.simpleMessage(
      "Đã nộp bài",
    ),
    "studentContestSubmitting": MessageLookupByLibrary.simpleMessage(
      "Đang nộp…",
    ),
    "studentContestTabActive": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "studentContestTabAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "studentContestTabEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "studentContestTabFinalized": MessageLookupByLibrary.simpleMessage(
      "Đã có kết quả",
    ),
    "studentContestTabMine": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi của tôi",
    ),
    "studentContestTabUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp diễn ra",
    ),
    "studentContestTimeLeft": MessageLookupByLibrary.simpleMessage(
      "Thời gian còn lại",
    ),
    "studentContestTimeUp": MessageLookupByLibrary.simpleMessage(
      "Hết giờ. Đang tự nộp bài…",
    ),
    "studentContestTimeUpRetry": MessageLookupByLibrary.simpleMessage(
      "Hết giờ. Hãy nộp lại ngay trước khi hết thời gian ân hạn.",
    ),
    "studentContestTypeCoding": MessageLookupByLibrary.simpleMessage(
      "Lập trình",
    ),
    "studentContestTypeQuiz": MessageLookupByLibrary.simpleMessage(
      "Trắc nghiệm",
    ),
    "studentContestUntil": m292,
    "studentContestViewCertificate": MessageLookupByLibrary.simpleMessage(
      "Xem chứng nhận",
    ),
    "studentContestViewLeaderboard": MessageLookupByLibrary.simpleMessage(
      "Bảng xếp hạng",
    ),
    "studentContestViewResult": MessageLookupByLibrary.simpleMessage(
      "Xem kết quả",
    ),
    "studentContestYou": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentContestsTitle": MessageLookupByLibrary.simpleMessage("Cuộc thi"),
    "studentCourseAddToCart": MessageLookupByLibrary.simpleMessage(
      "Thêm vào giỏ",
    ),
    "studentCourseBuyNow": MessageLookupByLibrary.simpleMessage("Mua ngay"),
    "studentCourseBuyOnWeb": MessageLookupByLibrary.simpleMessage(
      "Mua trên web",
    ),
    "studentCourseCategoryInstructor": m293,
    "studentCourseCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Bạn đã hoàn thành trọn vẹn toàn bộ bài học và đủ điều kiện nhận chứng chỉ tốt nghiệp.",
    ),
    "studentCourseCertificateTitle": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ hoàn thành khóa học",
    ),
    "studentCourseCollapseAll": MessageLookupByLibrary.simpleMessage(
      "Thu gọn tất cả",
    ),
    "studentCourseCompletedBadge": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành xuất sắc",
    ),
    "studentCourseContentSummary": m294,
    "studentCourseContentTitle": MessageLookupByLibrary.simpleMessage(
      "Nội dung khóa học",
    ),
    "studentCourseDone": MessageLookupByLibrary.simpleMessage("Đã hoàn tất"),
    "studentCourseHeroCompleted": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành",
    ),
    "studentCourseHeroInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang học",
    ),
    "studentCourseHeroNotStarted": MessageLookupByLibrary.simpleMessage(
      "Chưa bắt đầu",
    ),
    "studentCourseHeroStudents": m295,
    "studentCourseIntroFallback": MessageLookupByLibrary.simpleMessage(
      "Khóa học giúp bạn nắm vững kiến thức và kỹ năng cần thiết.",
    ),
    "studentCourseIntroTitle": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu khóa học",
    ),
    "studentCourseMaterialsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Tài liệu khóa học chưa khả dụng",
    ),
    "studentCourseNotEligibleHeadline": MessageLookupByLibrary.simpleMessage(
      "Không thể đăng ký",
    ),
    "studentCourseNotEligibleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tài khoản hiện tại không được đăng ký khóa học.",
    ),
    "studentCourseNotForSaleHeadline": MessageLookupByLibrary.simpleMessage(
      "Khóa học đã ngừng bán",
    ),
    "studentCourseNotForSaleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Khóa học không nhận đăng ký mới.",
    ),
    "studentCourseObjectivesTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn sẽ học được",
    ),
    "studentCoursePaidSubtitle": MessageLookupByLibrary.simpleMessage(
      "Khóa trả phí: mua trên web, chưa hỗ trợ thanh toán trên app.",
    ),
    "studentCourseReport": MessageLookupByLibrary.simpleMessage("Báo cáo"),
    "studentCourseSaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Lưu khóa học",
    ),
    "studentCourseShareUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chia sẻ khóa học chưa khả dụng trên ứng dụng",
    ),
    "studentCourseStatCertificateYes": MessageLookupByLibrary.simpleMessage(
      "Có",
    ),
    "studentCourseStatLessons": MessageLookupByLibrary.simpleMessage("Bài học"),
    "studentCourseStatLevel": MessageLookupByLibrary.simpleMessage("Cấp độ"),
    "studentCourseTabContent": MessageLookupByLibrary.simpleMessage(
      "Nội dung khóa học",
    ),
    "studentCourseUnavailableHeadline": MessageLookupByLibrary.simpleMessage(
      "Khóa học không khả dụng",
    ),
    "studentCourseUnavailableSubtitle": MessageLookupByLibrary.simpleMessage(
      "Khóa học không tồn tại hoặc chưa được xuất bản.",
    ),
    "studentCourseUnsaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Bỏ lưu khóa học",
    ),
    "studentCoursesNoMatchTitle": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy khóa học phù hợp",
    ),
    "studentDefaultUserName": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentDiscussionActionFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa cập nhật được. Vui lòng thử lại.",
    ),
    "studentDiscussionAskQuestion": MessageLookupByLibrary.simpleMessage(
      "Đặt câu hỏi",
    ),
    "studentDiscussionAuthorUnknown": MessageLookupByLibrary.simpleMessage(
      "Người dùng",
    ),
    "studentDiscussionCategoryAll": MessageLookupByLibrary.simpleMessage(
      "Tất cả",
    ),
    "studentDiscussionCategoryDesign": MessageLookupByLibrary.simpleMessage(
      "Thiết kế",
    ),
    "studentDiscussionCategoryGeneral": MessageLookupByLibrary.simpleMessage(
      "Chung",
    ),
    "studentDiscussionCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "Chủ đề",
    ),
    "studentDiscussionCategoryLearningTips":
        MessageLookupByLibrary.simpleMessage("Mẹo học"),
    "studentDiscussionCategoryProgramming":
        MessageLookupByLibrary.simpleMessage("Lập trình"),
    "studentDiscussionCategoryProject": MessageLookupByLibrary.simpleMessage(
      "Dự án",
    ),
    "studentDiscussionCategoryQna": MessageLookupByLibrary.simpleMessage(
      "Hỏi đáp",
    ),
    "studentDiscussionCommentFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi được bình luận. Vui lòng thử lại.",
    ),
    "studentDiscussionCommentHint": MessageLookupByLibrary.simpleMessage(
      "Viết bình luận...",
    ),
    "studentDiscussionCommentSend": MessageLookupByLibrary.simpleMessage(
      "Gửi bình luận",
    ),
    "studentDiscussionCommentsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bình luận nào.",
    ),
    "studentDiscussionCommentsTitle": m296,
    "studentDiscussionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "studentDiscussionContentRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập nội dung",
    ),
    "studentDiscussionDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "studentDiscussionDeleteCommentMessage":
        MessageLookupByLibrary.simpleMessage("Không thể hoàn tác."),
    "studentDiscussionDeleteCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá bình luận này?",
    ),
    "studentDiscussionDeletePostMessage": MessageLookupByLibrary.simpleMessage(
      "Bài viết và các bình luận sẽ bị xoá. Không thể hoàn tác.",
    ),
    "studentDiscussionDeletePostTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá bài viết này?",
    ),
    "studentDiscussionDeleted": MessageLookupByLibrary.simpleMessage("Đã xoá"),
    "studentDiscussionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Thảo luận",
    ),
    "studentDiscussionForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền thực hiện thao tác này.",
    ),
    "studentDiscussionForumEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài viết nào.",
    ),
    "studentDiscussionForumTitle": MessageLookupByLibrary.simpleMessage(
      "Diễn đàn thảo luận",
    ),
    "studentDiscussionLessonEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có câu hỏi nào cho bài này. Hãy đặt câu hỏi đầu tiên!",
    ),
    "studentDiscussionLessonNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy bài học.",
    ),
    "studentDiscussionLessonTab": MessageLookupByLibrary.simpleMessage(
      "Hỏi đáp",
    ),
    "studentDiscussionLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm",
    ),
    "studentDiscussionLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải thêm được.",
    ),
    "studentDiscussionNewPost": MessageLookupByLibrary.simpleMessage(
      "Tạo bài viết",
    ),
    "studentDiscussionNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Bạn cần đăng ký khoá học để xem và đặt câu hỏi.",
    ),
    "studentDiscussionNotFound": MessageLookupByLibrary.simpleMessage(
      "Bài viết không tồn tại hoặc đã bị gỡ.",
    ),
    "studentDiscussionOpenDetail": MessageLookupByLibrary.simpleMessage(
      "Xem thảo luận",
    ),
    "studentDiscussionPosted": MessageLookupByLibrary.simpleMessage("Đã đăng"),
    "studentDiscussionRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Không làm mới được, đang hiển thị dữ liệu cũ.",
    ),
    "studentDiscussionRemoveUpvote": MessageLookupByLibrary.simpleMessage(
      "Bỏ đánh dấu hữu ích",
    ),
    "studentDiscussionReplyCount": m297,
    "studentDiscussionSubmit": MessageLookupByLibrary.simpleMessage("Đăng"),
    "studentDiscussionSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa đăng được. Vui lòng thử lại.",
    ),
    "studentDiscussionTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề",
    ),
    "studentDiscussionTitleTooLong": m298,
    "studentDiscussionTitleTooShort": m299,
    "studentDiscussionUpvote": MessageLookupByLibrary.simpleMessage(
      "Đánh dấu hữu ích",
    ),
    "studentDiscussionYouDownvoted": MessageLookupByLibrary.simpleMessage(
      "Bạn đã đánh dấu không hữu ích",
    ),
    "studentDiscussionYouUpvoted": MessageLookupByLibrary.simpleMessage(
      "Bạn đã đánh dấu hữu ích",
    ),
    "studentEvalActiveTime": MessageLookupByLibrary.simpleMessage(
      "Thời gian hoạt động",
    ),
    "studentEvalAvgScore": MessageLookupByLibrary.simpleMessage("Điểm TB"),
    "studentEvalBandAverage": MessageLookupByLibrary.simpleMessage("Khá"),
    "studentEvalBandExcellent": MessageLookupByLibrary.simpleMessage(
      "Xuất sắc",
    ),
    "studentEvalBandGood": MessageLookupByLibrary.simpleMessage("Tốt"),
    "studentEvalBandNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Cần cố gắng",
    ),
    "studentEvalChatMessages": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn chat",
    ),
    "studentEvalComponents": MessageLookupByLibrary.simpleMessage("Thành phần"),
    "studentEvalComprehension": MessageLookupByLibrary.simpleMessage(
      "Hiểu bài",
    ),
    "studentEvalCount": MessageLookupByLibrary.simpleMessage(
      "Buổi đã đánh giá",
    ),
    "studentEvalDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá buổi",
    ),
    "studentEvalDiscipline": MessageLookupByLibrary.simpleMessage("Kỷ luật"),
    "studentEvalEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Đánh giá xuất hiện sau khi bạn học xong một buổi video hoặc livestream.",
    ),
    "studentEvalEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có đánh giá",
    ),
    "studentEvalEngagement": MessageLookupByLibrary.simpleMessage("Tương tác"),
    "studentEvalEntryHint": MessageLookupByLibrary.simpleMessage(
      "Nhận xét AI sau mỗi buổi học",
    ),
    "studentEvalFeedback": MessageLookupByLibrary.simpleMessage("Nhận xét"),
    "studentEvalFocus": MessageLookupByLibrary.simpleMessage("Tập trung"),
    "studentEvalLateEarly": MessageLookupByLibrary.simpleMessage(
      "Vào trễ / ra sớm",
    ),
    "studentEvalLateEarlyValue": m300,
    "studentEvalMetrics": MessageLookupByLibrary.simpleMessage("Chỉ số"),
    "studentEvalMinutes": m301,
    "studentEvalMinutesOf": m302,
    "studentEvalNoScore": MessageLookupByLibrary.simpleMessage("Chưa có"),
    "studentEvalNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đánh giá",
    ),
    "studentEvalOverall": MessageLookupByLibrary.simpleMessage("Điểm tổng"),
    "studentEvalRewinds": MessageLookupByLibrary.simpleMessage("Số lần tua"),
    "studentEvalSourceLive": MessageLookupByLibrary.simpleMessage("Livestream"),
    "studentEvalSourceVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "studentEvalTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá buổi học",
    ),
    "studentExerciseAllDone": MessageLookupByLibrary.simpleMessage(
      "Xuất sắc! Đã hoàn thành",
    ),
    "studentExerciseEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Bài học này hiện chưa có bài tập hoặc câu hỏi trắc nghiệm",
    ),
    "studentExerciseEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài tập",
    ),
    "studentExerciseIndexLabel": m303,
    "studentExerciseListTitle": m304,
    "studentExerciseLoadFailedSubtitle": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra kết nối rồi mở lại bài học",
    ),
    "studentExerciseLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Không tải được bài tập",
    ),
    "studentExerciseNoRequired": MessageLookupByLibrary.simpleMessage(
      "Bài học này không có bài tập bắt buộc",
    ),
    "studentExercisePassHint": MessageLookupByLibrary.simpleMessage(
      "Tối thiểu 70% để đạt",
    ),
    "studentExercisePassedCount": m305,
    "studentExercisePointsShort": m306,
    "studentExerciseProgress": MessageLookupByLibrary.simpleMessage(
      "Tiến độ làm bài tập",
    ),
    "studentExerciseTimeLimitShort": m307,
    "studentExploreFeaturedBadge": MessageLookupByLibrary.simpleMessage(
      "Khóa học nổi bật",
    ),
    "studentExploreLevelAll": MessageLookupByLibrary.simpleMessage(
      "Mọi trình độ",
    ),
    "studentExploreLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải danh sách khóa học",
    ),
    "studentExploreNoMatchSubtitle": MessageLookupByLibrary.simpleMessage(
      "Thử tìm với từ khóa khác hoặc xóa bớt các bộ lọc hiện tại.",
    ),
    "studentExploreNoRating": MessageLookupByLibrary.simpleMessage(
      "Chưa có đánh giá",
    ),
    "studentExplorePriceFree": MessageLookupByLibrary.simpleMessage("Miễn phí"),
    "studentExplorePricePaid": MessageLookupByLibrary.simpleMessage("Có phí"),
    "studentExploreResetFilters": MessageLookupByLibrary.simpleMessage(
      "Đặt lại bộ lọc",
    ),
    "studentExploreSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm khóa học, giảng viên, kỹ năng...",
    ),
    "studentExploreSortNewest": MessageLookupByLibrary.simpleMessage(
      "Mới nhất",
    ),
    "studentExploreSortPopular": MessageLookupByLibrary.simpleMessage(
      "Phổ biến nhất",
    ),
    "studentExploreSortPriceHigh": MessageLookupByLibrary.simpleMessage(
      "Giá: Cao đến Thấp",
    ),
    "studentExploreSortPriceLow": MessageLookupByLibrary.simpleMessage(
      "Giá: Thấp đến Cao",
    ),
    "studentExploreSortRating": MessageLookupByLibrary.simpleMessage(
      "Đánh giá cao",
    ),
    "studentExtensionApprovedDetail": m308,
    "studentExtensionApprovedTitle": MessageLookupByLibrary.simpleMessage(
      "Đã được gia hạn",
    ),
    "studentExtensionCurrentDue": m309,
    "studentExtensionErrorArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, không gửi được yêu cầu",
    ),
    "studentExtensionErrorExists": MessageLookupByLibrary.simpleMessage(
      "Bạn đã có một yêu cầu đang chờ duyệt cho bài này",
    ),
    "studentExtensionErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "Chỉ học viên đang học lớp mới xin gia hạn được",
    ),
    "studentExtensionErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Không gửi được yêu cầu. Thử lại sau.",
    ),
    "studentExtensionErrorNoDeadline": MessageLookupByLibrary.simpleMessage(
      "Bài tập không có hạn nộp nên không cần gia hạn",
    ),
    "studentExtensionErrorTooLong": MessageLookupByLibrary.simpleMessage(
      "Chỉ được gia hạn tối đa 30 ngày sau hạn hiện tại",
    ),
    "studentExtensionErrorUntil": MessageLookupByLibrary.simpleMessage(
      "Hạn mới phải sau hạn hiện tại và ở tương lai",
    ),
    "studentExtensionExtendedChip": MessageLookupByLibrary.simpleMessage(
      "Đã gia hạn",
    ),
    "studentExtensionPendingDetail": m310,
    "studentExtensionPendingTitle": MessageLookupByLibrary.simpleMessage(
      "Đang chờ duyệt gia hạn",
    ),
    "studentExtensionReasonLabel": MessageLookupByLibrary.simpleMessage(
      "Lý do",
    ),
    "studentExtensionReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập lý do xin gia hạn",
    ),
    "studentExtensionRejectedNoNote": MessageLookupByLibrary.simpleMessage(
      "Giáo viên không ghi chú. Bạn có thể gửi lại.",
    ),
    "studentExtensionRejectedNote": m311,
    "studentExtensionRejectedTitle": MessageLookupByLibrary.simpleMessage(
      "Không được gia hạn",
    ),
    "studentExtensionRequestButton": MessageLookupByLibrary.simpleMessage(
      "Xin gia hạn",
    ),
    "studentExtensionReviewNote": MessageLookupByLibrary.simpleMessage(
      "Giáo viên sẽ duyệt trong mục việc cần làm. Bạn được báo khi có kết quả.",
    ),
    "studentExtensionSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "studentExtensionSent": MessageLookupByLibrary.simpleMessage(
      "Đã gửi yêu cầu gia hạn",
    ),
    "studentExtensionSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Xin gia hạn",
    ),
    "studentExtensionUntilHint": MessageLookupByLibrary.simpleMessage(
      "Tối đa 30 ngày sau hạn hiện tại",
    ),
    "studentExtensionUntilLabel": MessageLookupByLibrary.simpleMessage(
      "Gia hạn đến",
    ),
    "studentFamilyAccepted": MessageLookupByLibrary.simpleMessage(
      "Đã xác nhận liên kết với phụ huynh.",
    ),
    "studentFamilyEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh có thể gửi yêu cầu liên kết từ ứng dụng của họ để theo dõi tiến độ học tập của bạn.",
    ),
    "studentFamilyEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có liên kết",
    ),
    "studentFamilyErrorAlreadyActive": MessageLookupByLibrary.simpleMessage(
      "Bạn đã liên kết với học sinh này.",
    ),
    "studentFamilyErrorCircular": MessageLookupByLibrary.simpleMessage(
      "Tài khoản này đang là phụ huynh của bạn, không thể liên kết ngược lại.",
    ),
    "studentFamilyErrorCooldown": MessageLookupByLibrary.simpleMessage(
      "Con đã từ chối hoặc huỷ liên kết gần đây. Vui lòng thử lại sau.",
    ),
    "studentFamilyErrorDailyLimit": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi tối đa số yêu cầu liên kết trong 24 giờ. Vui lòng thử lại sau.",
    ),
    "studentFamilyErrorInvalidStudentDob": MessageLookupByLibrary.simpleMessage(
      "Ngày sinh của con không hợp lệ: con phải từ 3 đến 30 tuổi.",
    ),
    "studentFamilyErrorLinkNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy liên kết đang hoạt động.",
    ),
    "studentFamilyErrorLinkSelf": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể gửi yêu cầu liên kết cho chính mình.",
    ),
    "studentFamilyErrorMinorCannotUnlink": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa đủ 18 tuổi nên không thể tự huỷ liên kết. Hãy trao đổi với phụ huynh để phụ huynh huỷ.",
    ),
    "studentFamilyErrorMinorPermissionsLocked":
        MessageLookupByLibrary.simpleMessage(
          "Bạn chưa đủ 18 tuổi nên không thể tắt quyền xem của phụ huynh.",
        ),
    "studentFamilyErrorParentRoleRequired":
        MessageLookupByLibrary.simpleMessage(
          "Chỉ tài khoản phụ huynh mới gửi được yêu cầu liên kết.",
        ),
    "studentFamilyErrorParentRoleRevoked": MessageLookupByLibrary.simpleMessage(
      "Tài khoản gửi yêu cầu không còn là tài khoản phụ huynh, không thể xác nhận.",
    ),
    "studentFamilyErrorPendingExists": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi yêu cầu tới email này, vui lòng chờ con xác nhận.",
    ),
    "studentFamilyErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy yêu cầu liên kết.",
    ),
    "studentFamilyErrorRequestNotPending": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu này đã được xử lý trước đó.",
    ),
    "studentFamilyErrorStudentNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy tài khoản học sinh với email này. Hãy kiểm tra lại email hoặc nhờ con đăng ký trước.",
    ),
    "studentFamilyErrorValidationFailed": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập email học sinh hợp lệ và chọn mối quan hệ.",
    ),
    "studentFamilyForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền thực hiện thao tác này.",
    ),
    "studentFamilyLinkedParentsTitle": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh đã liên kết",
    ),
    "studentFamilyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải dữ liệu liên kết gia đình.",
    ),
    "studentFamilyManagedByParent": MessageLookupByLibrary.simpleMessage(
      "Bạn dưới 18 tuổi nên chỉ phụ huynh huỷ được liên kết.",
    ),
    "studentFamilyNoLinkedParents": MessageLookupByLibrary.simpleMessage(
      "Chưa có phụ huynh nào liên kết với bạn.",
    ),
    "studentFamilyParentsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách phụ huynh.",
    ),
    "studentFamilyRateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút.",
    ),
    "studentFamilyRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối yêu cầu liên kết.",
    ),
    "studentFamilyRelationshipGrandparent":
        MessageLookupByLibrary.simpleMessage("Ông/Bà"),
    "studentFamilyRelationshipGuardian": MessageLookupByLibrary.simpleMessage(
      "Người giám hộ",
    ),
    "studentFamilyRelationshipOther": MessageLookupByLibrary.simpleMessage(
      "Người thân",
    ),
    "studentFamilyRelationshipParent": MessageLookupByLibrary.simpleMessage(
      "Bố/Mẹ",
    ),
    "studentFamilyRequestDob": m312,
    "studentFamilyRequestsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được yêu cầu liên kết.",
    ),
    "studentFamilyRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu liên kết",
    ),
    "studentFamilyRespondFailed": MessageLookupByLibrary.simpleMessage(
      "Không xử lý được yêu cầu, vui lòng thử lại.",
    ),
    "studentFamilySessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập hết hạn, vui lòng đăng nhập lại.",
    ),
    "studentFamilyTitle": MessageLookupByLibrary.simpleMessage(
      "Liên kết gia đình",
    ),
    "studentFamilyUnlinkConfirmMessage": m313,
    "studentFamilyUnlinkConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Hủy liên kết?",
    ),
    "studentFamilyUnlinkFailed": MessageLookupByLibrary.simpleMessage(
      "Không huỷ được liên kết, vui lòng thử lại.",
    ),
    "studentFamilyUnlinkTooltip": MessageLookupByLibrary.simpleMessage(
      "Hủy liên kết",
    ),
    "studentFamilyUnlinked": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ liên kết với phụ huynh.",
    ),
    "studentFriendAccept": MessageLookupByLibrary.simpleMessage("Chấp nhận"),
    "studentFriendAdd": MessageLookupByLibrary.simpleMessage("Kết bạn"),
    "studentFriendBlock": MessageLookupByLibrary.simpleMessage("Chặn"),
    "studentFriendBlockMessage": m314,
    "studentFriendBlockTitle": MessageLookupByLibrary.simpleMessage(
      "Chặn người dùng này?",
    ),
    "studentFriendBlockedEmpty": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa chặn ai",
    ),
    "studentFriendCancel": MessageLookupByLibrary.simpleMessage("Huỷ lời mời"),
    "studentFriendCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Đã gửi · Huỷ",
    ),
    "studentFriendDecline": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "studentFriendDurationDays": m315,
    "studentFriendDurationHours": m316,
    "studentFriendDurationMinutes": m317,
    "studentFriendDurationSeconds": m318,
    "studentFriendEmpty": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa có bạn bè nào. Hãy tìm và kết bạn với các bạn học.",
    ),
    "studentFriendEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không có bạn nào khớp với từ khoá",
    ),
    "studentFriendErrorAlreadyFriends": MessageLookupByLibrary.simpleMessage(
      "Hai bạn đã là bạn bè",
    ),
    "studentFriendErrorCooldown": MessageLookupByLibrary.simpleMessage(
      "Chưa thể gửi lời mời cho người này lúc này, vui lòng thử lại sau",
    ),
    "studentFriendErrorCooldownAfter": m319,
    "studentFriendErrorDailyLimit": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi quá nhiều lời mời trong 24 giờ qua",
    ),
    "studentFriendErrorLimit": MessageLookupByLibrary.simpleMessage(
      "Một trong hai bạn đã đạt số lượng bạn bè tối đa",
    ),
    "studentFriendErrorNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể gửi lời mời kết bạn cho người này",
    ),
    "studentFriendErrorNotFriends": MessageLookupByLibrary.simpleMessage(
      "Hai bạn chưa là bạn bè",
    ),
    "studentFriendErrorPendingLimit": MessageLookupByLibrary.simpleMessage(
      "Bạn đang có quá nhiều lời mời chờ phản hồi",
    ),
    "studentFriendErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Bạn thao tác quá nhanh. Vui lòng đợi khoảng một phút rồi thử lại.",
    ),
    "studentFriendErrorRequestExists": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi lời mời cho người này, đang chờ phản hồi",
    ),
    "studentFriendErrorRequestGone": MessageLookupByLibrary.simpleMessage(
      "Lời mời này không còn chờ phản hồi",
    ),
    "studentFriendErrorRole": MessageLookupByLibrary.simpleMessage(
      "Tính năng bạn bè chỉ dành cho học viên",
    ),
    "studentFriendErrorSelf": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể tự kết bạn với chính mình",
    ),
    "studentFriendErrorUserNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy người dùng",
    ),
    "studentFriendFilterHint": MessageLookupByLibrary.simpleMessage(
      "Tìm trong danh sách bạn",
    ),
    "studentFriendFindPeople": MessageLookupByLibrary.simpleMessage("Tìm bạn"),
    "studentFriendFriends": MessageLookupByLibrary.simpleMessage("Bạn bè"),
    "studentFriendLoadMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "studentFriendLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải thêm được.",
    ),
    "studentFriendMessage": MessageLookupByLibrary.simpleMessage("Nhắn tin"),
    "studentFriendMoreActions": MessageLookupByLibrary.simpleMessage(
      "Tuỳ chọn khác",
    ),
    "studentFriendRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Không làm mới được.",
    ),
    "studentFriendRequestsBadge": m320,
    "studentFriendRequestsIncoming": MessageLookupByLibrary.simpleMessage(
      "Đã nhận",
    ),
    "studentFriendRequestsIncomingEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có lời mời kết bạn nào",
    ),
    "studentFriendRequestsOutgoing": MessageLookupByLibrary.simpleMessage(
      "Đã gửi",
    ),
    "studentFriendRequestsOutgoingEmpty": MessageLookupByLibrary.simpleMessage(
      "Không có lời mời nào đang chờ phản hồi",
    ),
    "studentFriendRetryStatus": MessageLookupByLibrary.simpleMessage(
      "Tải lại trạng thái kết bạn",
    ),
    "studentFriendSearchEmpty": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy học viên phù hợp",
    ),
    "studentFriendSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm theo tên học viên",
    ),
    "studentFriendSearchMinChars": m321,
    "studentFriendThisPerson": MessageLookupByLibrary.simpleMessage(
      "người này",
    ),
    "studentFriendUnblock": MessageLookupByLibrary.simpleMessage("Bỏ chặn"),
    "studentFriendUnfriend": MessageLookupByLibrary.simpleMessage(
      "Huỷ kết bạn",
    ),
    "studentFriendUnfriendMessage": m322,
    "studentFriendUnfriendTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ kết bạn?",
    ),
    "studentFriendsTabBlocked": MessageLookupByLibrary.simpleMessage("Đã chặn"),
    "studentFriendsTabFriends": MessageLookupByLibrary.simpleMessage("Bạn bè"),
    "studentFriendsTabFriendsCount": m323,
    "studentFriendsTabRequests": MessageLookupByLibrary.simpleMessage(
      "Lời mời",
    ),
    "studentFriendsTabRequestsCount": m324,
    "studentFriendsTabSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm người",
    ),
    "studentFriendsTitle": MessageLookupByLibrary.simpleMessage("Bạn bè"),
    "studentGoalCategoryCourse": MessageLookupByLibrary.simpleMessage(
      "Khóa học",
    ),
    "studentGoalCategoryExercise": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "studentGoalCategoryOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "studentGoalCategoryReview": MessageLookupByLibrary.simpleMessage("Ôn tập"),
    "studentGoalCategoryStudy": MessageLookupByLibrary.simpleMessage("Học tập"),
    "studentGoalDelete": MessageLookupByLibrary.simpleMessage("Xóa mục tiêu"),
    "studentGoalStatusDone": MessageLookupByLibrary.simpleMessage(
      "Đã hoàn thành",
    ),
    "studentGoalStatusInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang thực hiện",
    ),
    "studentGoalsAddButton": MessageLookupByLibrary.simpleMessage(
      "Thêm mục tiêu",
    ),
    "studentGoalsAddFirst": MessageLookupByLibrary.simpleMessage(
      "Thêm mục tiêu đầu tiên",
    ),
    "studentGoalsAddForToday": MessageLookupByLibrary.simpleMessage(
      "Thêm mục tiêu mới cho hôm nay",
    ),
    "studentGoalsAddHint": MessageLookupByLibrary.simpleMessage(
      "Thêm mục tiêu mới...",
    ),
    "studentGoalsCategoryPrompt": MessageLookupByLibrary.simpleMessage(
      "Phân loại:",
    ),
    "studentGoalsCompletedCount": m325,
    "studentGoalsCustomCategoryHint": MessageLookupByLibrary.simpleMessage(
      "Nhập tên phân loại riêng (VD: Đọc sách, Dự án...)",
    ),
    "studentGoalsDayTitle": m326,
    "studentGoalsDoneBadge": m327,
    "studentGoalsEmptyDaySubtitle": MessageLookupByLibrary.simpleMessage(
      "Đặt mục tiêu giúp bạn tập trung và học tập hiệu quả hơn!",
    ),
    "studentGoalsEmptyDayTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có mục tiêu cho ngày này",
    ),
    "studentGoalsEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Thêm mục tiêu để bắt đầu ngày mới!",
    ),
    "studentGoalsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có mục tiêu nào",
    ),
    "studentGoalsNewHint": MessageLookupByLibrary.simpleMessage(
      "Nhập mục tiêu học tập mới...",
    ),
    "studentGoalsQuoteAllDone": MessageLookupByLibrary.simpleMessage(
      "Bạn đã hoàn thành 100% mục tiêu hôm nay.",
    ),
    "studentGoalsQuoteEmpty": MessageLookupByLibrary.simpleMessage(
      "Đặt mục tiêu học rõ ràng cho hôm nay.",
    ),
    "studentGoalsQuoteHalf": MessageLookupByLibrary.simpleMessage(
      "Cố gắng lên, chỉ còn một chút nữa để hoàn thành ngày!",
    ),
    "studentGoalsQuoteNone": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu ngày học bằng mục tiêu đầu tiên.",
    ),
    "studentGoalsQuoteStarted": MessageLookupByLibrary.simpleMessage(
      "Khởi đầu tốt. Giữ nhịp học nhé.",
    ),
    "studentGoalsSuggestLesson": MessageLookupByLibrary.simpleMessage(
      "Học 1 bài mới",
    ),
    "studentGoalsSuggestQuiz": MessageLookupByLibrary.simpleMessage(
      "Làm trắc nghiệm",
    ),
    "studentGoalsSuggestReview": MessageLookupByLibrary.simpleMessage(
      "⏱ Ôn bài 30 phút",
    ),
    "studentGoalsSuggestionPrompt": MessageLookupByLibrary.simpleMessage(
      "Gợi ý:",
    ),
    "studentGoalsTodayTitle": MessageLookupByLibrary.simpleMessage(
      "Mục tiêu hôm nay",
    ),
    "studentGoalsZeroBadge": MessageLookupByLibrary.simpleMessage("0 mục tiêu"),
    "studentGradesEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có điểm. Điểm sẽ hiện sau khi giảng viên chấm bài.",
    ),
    "studentGradesGradedBy": m328,
    "studentGradesLatest": MessageLookupByLibrary.simpleMessage("Mới nhất"),
    "studentGradesNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu",
    ),
    "studentGradesScore": m329,
    "studentGradesTitle": MessageLookupByLibrary.simpleMessage("Điểm của tôi"),
    "studentGradesViewClass": MessageLookupByLibrary.simpleMessage("Xem lớp"),
    "studentGroupAbout": MessageLookupByLibrary.simpleMessage("Giới thiệu"),
    "studentGroupAdminMenu": MessageLookupByLibrary.simpleMessage(
      "Quản lý nhóm",
    ),
    "studentGroupAnonymousMember": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "studentGroupApprove": MessageLookupByLibrary.simpleMessage("Duyệt"),
    "studentGroupApproveMessage": m330,
    "studentGroupApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Duyệt yêu cầu?",
    ),
    "studentGroupApprovedToast": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt yêu cầu",
    ),
    "studentGroupBan": MessageLookupByLibrary.simpleMessage("Cấm khỏi nhóm"),
    "studentGroupBanMessage": m331,
    "studentGroupBanTitle": MessageLookupByLibrary.simpleMessage(
      "Cấm thành viên?",
    ),
    "studentGroupBanned": MessageLookupByLibrary.simpleMessage(
      "Thành viên bị cấm",
    ),
    "studentGroupBannedEmpty": MessageLookupByLibrary.simpleMessage(
      "Không có ai bị cấm",
    ),
    "studentGroupBannedToast": MessageLookupByLibrary.simpleMessage(
      "Đã cấm thành viên",
    ),
    "studentGroupCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Huỷ yêu cầu",
    ),
    "studentGroupCancelRequestMessage": m332,
    "studentGroupCancelRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ yêu cầu tham gia?",
    ),
    "studentGroupChangeRole": MessageLookupByLibrary.simpleMessage("Đổi vai"),
    "studentGroupChangeRoleTitle": MessageLookupByLibrary.simpleMessage(
      "Chọn vai",
    ),
    "studentGroupChat": MessageLookupByLibrary.simpleMessage("Chat nhóm"),
    "studentGroupCreate": MessageLookupByLibrary.simpleMessage("Tạo nhóm"),
    "studentGroupCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Tạo nhóm mới",
    ),
    "studentGroupCreatedToast": MessageLookupByLibrary.simpleMessage(
      "Đã tạo nhóm",
    ),
    "studentGroupDelete": MessageLookupByLibrary.simpleMessage("Xoá nhóm"),
    "studentGroupDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Xác nhận xoá nhóm",
    ),
    "studentGroupDeleteContinue": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục",
    ),
    "studentGroupDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Toàn bộ thành viên và cuộc trò chuyện của nhóm sẽ bị xoá vĩnh viễn. Thao tác này không hoàn tác được.",
    ),
    "studentGroupDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá nhóm?",
    ),
    "studentGroupDeleteTypeName": m333,
    "studentGroupDeletedToast": MessageLookupByLibrary.simpleMessage(
      "Đã xoá nhóm",
    ),
    "studentGroupEdit": MessageLookupByLibrary.simpleMessage(
      "Sửa thông tin nhóm",
    ),
    "studentGroupEditTitle": MessageLookupByLibrary.simpleMessage("Sửa nhóm"),
    "studentGroupEmptyDiscover": MessageLookupByLibrary.simpleMessage(
      "Chưa có nhóm nào",
    ),
    "studentGroupEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy nhóm phù hợp",
    ),
    "studentGroupEmptyJoined": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa tham gia nhóm nào",
    ),
    "studentGroupEmptyOwned": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa tạo nhóm nào",
    ),
    "studentGroupErrorAlreadyMember": MessageLookupByLibrary.simpleMessage(
      "Bạn đã là thành viên của nhóm này.",
    ),
    "studentGroupErrorBanned": MessageLookupByLibrary.simpleMessage(
      "Bạn đã bị cấm khỏi nhóm này.",
    ),
    "studentGroupErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền thực hiện thao tác này.",
    ),
    "studentGroupErrorFull": MessageLookupByLibrary.simpleMessage(
      "Nhóm đã đủ thành viên.",
    ),
    "studentGroupErrorInviteNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ mời được người có quan hệ hợp lệ (bạn bè, học viên - giảng viên, phụ huynh - con).",
    ),
    "studentGroupErrorMemberGone": MessageLookupByLibrary.simpleMessage(
      "Người này không còn trong nhóm.",
    ),
    "studentGroupErrorMemberNotBanned": MessageLookupByLibrary.simpleMessage(
      "Người này hiện không bị cấm.",
    ),
    "studentGroupErrorNotMember": MessageLookupByLibrary.simpleMessage(
      "Bạn không còn là thành viên của nhóm.",
    ),
    "studentGroupErrorOwnerLeave": MessageLookupByLibrary.simpleMessage(
      "Trưởng nhóm không thể rời nhóm.",
    ),
    "studentGroupErrorOwnerTarget": MessageLookupByLibrary.simpleMessage(
      "Không thể thao tác với trưởng nhóm.",
    ),
    "studentGroupErrorRequestExists": MessageLookupByLibrary.simpleMessage(
      "Bạn đã gửi yêu cầu tham gia nhóm này, đang chờ duyệt.",
    ),
    "studentGroupErrorRequestGone": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu này đã được xử lý.",
    ),
    "studentGroupErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu tham gia không còn tồn tại.",
    ),
    "studentGroupErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Thông tin chưa hợp lệ, vui lòng kiểm tra lại.",
    ),
    "studentGroupFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Mô tả",
    ),
    "studentGroupFieldMaxMembers": MessageLookupByLibrary.simpleMessage(
      "Sĩ số tối đa",
    ),
    "studentGroupFieldName": MessageLookupByLibrary.simpleMessage("Tên nhóm"),
    "studentGroupFieldPrivacy": MessageLookupByLibrary.simpleMessage(
      "Quyền riêng tư",
    ),
    "studentGroupFieldType": MessageLookupByLibrary.simpleMessage("Loại nhóm"),
    "studentGroupFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "studentGroupFindGroups": MessageLookupByLibrary.simpleMessage(
      "Khám phá nhóm",
    ),
    "studentGroupFullNote": MessageLookupByLibrary.simpleMessage(
      "Nhóm đã đủ thành viên",
    ),
    "studentGroupInvite": MessageLookupByLibrary.simpleMessage("Mời bạn bè"),
    "studentGroupInviteDone": MessageLookupByLibrary.simpleMessage("Xong"),
    "studentGroupInviteEmpty": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa có bạn bè để mời",
    ),
    "studentGroupInviteEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy bạn phù hợp",
    ),
    "studentGroupInviteLimit": m334,
    "studentGroupInviteRejectedLine": m335,
    "studentGroupInviteResultTitle": MessageLookupByLibrary.simpleMessage(
      "Kết quả mời",
    ),
    "studentGroupInviteSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm trong danh sách bạn bè",
    ),
    "studentGroupInviteSend": m336,
    "studentGroupInvitedCount": m337,
    "studentGroupJoin": MessageLookupByLibrary.simpleMessage("Tham gia"),
    "studentGroupJoinedToast": MessageLookupByLibrary.simpleMessage(
      "Đã tham gia nhóm",
    ),
    "studentGroupLeave": MessageLookupByLibrary.simpleMessage("Rời nhóm"),
    "studentGroupLeaveMessage": m338,
    "studentGroupLeaveTitle": MessageLookupByLibrary.simpleMessage("Rời nhóm?"),
    "studentGroupLeftToast": MessageLookupByLibrary.simpleMessage(
      "Đã rời nhóm",
    ),
    "studentGroupLoadMore": MessageLookupByLibrary.simpleMessage("Xem thêm"),
    "studentGroupLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải thêm được.",
    ),
    "studentGroupMaxMembersBelowCount": m339,
    "studentGroupMaxMembersError": m340,
    "studentGroupMemberActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác thành viên",
    ),
    "studentGroupMemberCount": m341,
    "studentGroupMemberCountMax": m342,
    "studentGroupMembers": MessageLookupByLibrary.simpleMessage("Thành viên"),
    "studentGroupMembersEmpty": MessageLookupByLibrary.simpleMessage(
      "Nhóm chưa có thành viên",
    ),
    "studentGroupMembersHidden": MessageLookupByLibrary.simpleMessage(
      "Chỉ thành viên mới xem được danh sách thành viên của nhóm riêng tư.",
    ),
    "studentGroupMineJoined": MessageLookupByLibrary.simpleMessage(
      "Đã tham gia",
    ),
    "studentGroupMineOwned": MessageLookupByLibrary.simpleMessage("Tôi tạo"),
    "studentGroupNameError": m343,
    "studentGroupNoDescription": MessageLookupByLibrary.simpleMessage(
      "Nhóm chưa có mô tả.",
    ),
    "studentGroupNotFound": MessageLookupByLibrary.simpleMessage(
      "Nhóm không tồn tại hoặc bạn không có quyền xem.",
    ),
    "studentGroupOwnerNote": MessageLookupByLibrary.simpleMessage(
      "Bạn là trưởng nhóm. Trưởng nhóm không thể rời nhóm.",
    ),
    "studentGroupPrivacyLabel": m344,
    "studentGroupPrivacyPrivate": MessageLookupByLibrary.simpleMessage(
      "Riêng tư",
    ),
    "studentGroupPrivacyPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Cần được duyệt để tham gia",
    ),
    "studentGroupPrivacyPublic": MessageLookupByLibrary.simpleMessage(
      "Công khai",
    ),
    "studentGroupPrivacyPublicHint": MessageLookupByLibrary.simpleMessage(
      "Ai cũng có thể tham gia",
    ),
    "studentGroupPrivacySecret": MessageLookupByLibrary.simpleMessage("Bí mật"),
    "studentGroupPrivacySecretHint": MessageLookupByLibrary.simpleMessage(
      "Chỉ người được mời mới thấy nhóm",
    ),
    "studentGroupRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Không làm mới được.",
    ),
    "studentGroupReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "studentGroupRejectAlreadyMember": MessageLookupByLibrary.simpleMessage(
      "đã ở trong nhóm",
    ),
    "studentGroupRejectBanned": MessageLookupByLibrary.simpleMessage(
      "đang bị cấm khỏi nhóm",
    ),
    "studentGroupRejectFull": MessageLookupByLibrary.simpleMessage(
      "nhóm đã đủ thành viên",
    ),
    "studentGroupRejectMessage": m345,
    "studentGroupRejectNotAllowed": MessageLookupByLibrary.simpleMessage(
      "chưa có quan hệ hợp lệ để mời",
    ),
    "studentGroupRejectReasonHint": MessageLookupByLibrary.simpleMessage(
      "Lý do (không bắt buộc)",
    ),
    "studentGroupRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Từ chối yêu cầu?",
    ),
    "studentGroupRejectUnknown": MessageLookupByLibrary.simpleMessage(
      "không mời được",
    ),
    "studentGroupRejectedToast": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối yêu cầu",
    ),
    "studentGroupRemove": MessageLookupByLibrary.simpleMessage(
      "Mời ra khỏi nhóm",
    ),
    "studentGroupRemoveMessage": m346,
    "studentGroupRemoveTitle": MessageLookupByLibrary.simpleMessage(
      "Mời thành viên ra khỏi nhóm?",
    ),
    "studentGroupRemovedToast": MessageLookupByLibrary.simpleMessage(
      "Đã mời thành viên ra khỏi nhóm",
    ),
    "studentGroupRequestCancelledToast": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ yêu cầu tham gia",
    ),
    "studentGroupRequestJoin": MessageLookupByLibrary.simpleMessage(
      "Xin tham gia",
    ),
    "studentGroupRequestMessageHint": MessageLookupByLibrary.simpleMessage(
      "Lời nhắn cho quản trị nhóm (không bắt buộc)",
    ),
    "studentGroupRequestSend": MessageLookupByLibrary.simpleMessage(
      "Gửi yêu cầu",
    ),
    "studentGroupRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Xin tham gia nhóm",
    ),
    "studentGroupRequested": MessageLookupByLibrary.simpleMessage(
      "Đã gửi yêu cầu, đang chờ duyệt",
    ),
    "studentGroupRequestedToast": MessageLookupByLibrary.simpleMessage(
      "Đã gửi yêu cầu tham gia",
    ),
    "studentGroupRequests": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu tham gia",
    ),
    "studentGroupRequestsEmpty": MessageLookupByLibrary.simpleMessage(
      "Không có yêu cầu nào đang chờ",
    ),
    "studentGroupRoleAdmin": MessageLookupByLibrary.simpleMessage("Quản trị"),
    "studentGroupRoleChangedToast": MessageLookupByLibrary.simpleMessage(
      "Đã đổi vai",
    ),
    "studentGroupRoleLabel": MessageLookupByLibrary.simpleMessage("Vai trò"),
    "studentGroupRoleMember": MessageLookupByLibrary.simpleMessage(
      "Thành viên",
    ),
    "studentGroupRoleModerator": MessageLookupByLibrary.simpleMessage(
      "Điều hành",
    ),
    "studentGroupRoleOwner": MessageLookupByLibrary.simpleMessage(
      "Trưởng nhóm",
    ),
    "studentGroupSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "studentGroupSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm nhóm theo tên hoặc mô tả",
    ),
    "studentGroupTabDiscover": MessageLookupByLibrary.simpleMessage("Khám phá"),
    "studentGroupTabMine": MessageLookupByLibrary.simpleMessage("Nhóm của tôi"),
    "studentGroupTypeClass": MessageLookupByLibrary.simpleMessage(
      "Nhóm lớp học",
    ),
    "studentGroupTypeCourse": MessageLookupByLibrary.simpleMessage(
      "Nhóm khoá học",
    ),
    "studentGroupTypeCustom": MessageLookupByLibrary.simpleMessage(
      "Nhóm tuỳ chọn",
    ),
    "studentGroupTypeStudy": MessageLookupByLibrary.simpleMessage(
      "Nhóm học tập",
    ),
    "studentGroupUnban": MessageLookupByLibrary.simpleMessage("Bỏ cấm"),
    "studentGroupUnbanMessage": m347,
    "studentGroupUnbanTitle": MessageLookupByLibrary.simpleMessage(
      "Bỏ cấm thành viên?",
    ),
    "studentGroupUnbannedToast": MessageLookupByLibrary.simpleMessage(
      "Đã bỏ cấm",
    ),
    "studentGroupUpdatedToast": MessageLookupByLibrary.simpleMessage(
      "Đã lưu thay đổi",
    ),
    "studentGroupViewMembers": MessageLookupByLibrary.simpleMessage(
      "Xem thành viên",
    ),
    "studentGroupYourRole": m348,
    "studentGroupsTitle": MessageLookupByLibrary.simpleMessage("Nhóm học tập"),
    "studentHeaderNotificationsUnread": m349,
    "studentHelpEmailAddress": MessageLookupByLibrary.simpleMessage(
      "support@fortex.edu.vn",
    ),
    "studentHelpEmailOpenFailed": m350,
    "studentHelpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Trò chuyện trực tiếp (Chưa khả dụng)",
    ),
    "studentHelpUnavailableDescription": MessageLookupByLibrary.simpleMessage(
      "Tính năng này chưa khả dụng",
    ),
    "studentHomeAchievementPlaceholderSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "Xem huy hiệu và điểm thưởng của bạn",
        ),
    "studentHomeAchievementPlaceholderTitle":
        MessageLookupByLibrary.simpleMessage("Bảng vàng thành tích"),
    "studentHomeDueSoonTitle": MessageLookupByLibrary.simpleMessage(
      "Sắp đến hạn",
    ),
    "studentHomeExploreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Khám phá khóa học & bài giảng dành cho bạn",
    ),
    "studentHomeExploreTitle": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu học ngay!",
    ),
    "studentHomeGoalsAllDone": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành tất cả mục tiêu!",
    ),
    "studentHomeGoalsDoneFallback": MessageLookupByLibrary.simpleMessage(
      "Tuyệt vời! Bạn đã hoàn thành.",
    ),
    "studentHomeGoalsRemaining": m351,
    "studentHomeGoalsSetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Đặt 1–2 mục tiêu học cho hôm nay",
    ),
    "studentHomeGoalsSetTitle": MessageLookupByLibrary.simpleMessage(
      "Đặt mục tiêu hôm nay",
    ),
    "studentHomeGreetingFallbackName": MessageLookupByLibrary.simpleMessage(
      "bạn",
    ),
    "studentHomeGreetingTitle": m352,
    "studentHomeNextLessonGoalDesc": m353,
    "studentHomeNextLessonGoalTitle": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành bài học tiếp theo",
    ),
    "studentHomeNextSessionEyebrow": m354,
    "studentHomeNoSessionSubtitle": MessageLookupByLibrary.simpleMessage(
      "Bạn có thể tự ôn tập hoặc nghỉ ngơi để nạp năng lượng!",
    ),
    "studentHomeNoSessionTitle": MessageLookupByLibrary.simpleMessage(
      "Hôm nay không có ca học",
    ),
    "studentHomeQuoteTitle": MessageLookupByLibrary.simpleMessage(
      "Quote hôm nay",
    ),
    "studentHomeScheduleTodayTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch học hôm nay",
    ),
    "studentHomeSessionDetails": MessageLookupByLibrary.simpleMessage(
      "Xem chi tiết",
    ),
    "studentHomeStudyToday": m355,
    "studentHomeTodayAssignments": m356,
    "studentHomeTodaySessions": m357,
    "studentHomeWeeklyAchievementsTitle": MessageLookupByLibrary.simpleMessage(
      "Thành tựu tuần này",
    ),
    "studentInstructorAbout": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu",
    ),
    "studentInstructorCourseCount": m358,
    "studentInstructorCoursesOf": m359,
    "studentInstructorCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Khoá học của giảng viên",
    ),
    "studentInstructorDepartment": MessageLookupByLibrary.simpleMessage(
      "Đơn vị",
    ),
    "studentInstructorDurationHoursMinutes": m360,
    "studentInstructorDurationMinutes": m361,
    "studentInstructorEducation": MessageLookupByLibrary.simpleMessage(
      "Học vấn",
    ),
    "studentInstructorExperience": MessageLookupByLibrary.simpleMessage(
      "Kinh nghiệm",
    ),
    "studentInstructorExperienceYears": m362,
    "studentInstructorFallbackName": MessageLookupByLibrary.simpleMessage(
      "Giảng viên",
    ),
    "studentInstructorFree": MessageLookupByLibrary.simpleMessage("Miễn phí"),
    "studentInstructorJoinedSince": m363,
    "studentInstructorLessons": m364,
    "studentInstructorLevelAdvanced": MessageLookupByLibrary.simpleMessage(
      "Nâng cao",
    ),
    "studentInstructorLevelBeginner": MessageLookupByLibrary.simpleMessage(
      "Cơ bản",
    ),
    "studentInstructorLevelIntermediate": MessageLookupByLibrary.simpleMessage(
      "Trung cấp",
    ),
    "studentInstructorLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được hồ sơ giảng viên",
    ),
    "studentInstructorNoCourses": MessageLookupByLibrary.simpleMessage(
      "Giảng viên này chưa có khoá học nào được xuất bản.",
    ),
    "studentInstructorNoRating": MessageLookupByLibrary.simpleMessage(
      "Chưa có",
    ),
    "studentInstructorNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy giảng viên này.",
    ),
    "studentInstructorPrice": m365,
    "studentInstructorProfileHidden": MessageLookupByLibrary.simpleMessage(
      "Giảng viên đã ẩn thông tin cá nhân. Bạn vẫn có thể xem các khoá học của họ.",
    ),
    "studentInstructorProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ giảng viên",
    ),
    "studentInstructorReviewCount": m366,
    "studentInstructorReviewCourse": m367,
    "studentInstructorReviewsEmpty": MessageLookupByLibrary.simpleMessage(
      "Giảng viên chưa có đánh giá nào.",
    ),
    "studentInstructorReviewsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được đánh giá.",
    ),
    "studentInstructorReviewsLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm đánh giá",
    ),
    "studentInstructorReviewsNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu. Đánh giá được hiển thị trong trang của từng khoá học.",
    ),
    "studentInstructorReviewsTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá từ học viên",
    ),
    "studentInstructorSeeAll": MessageLookupByLibrary.simpleMessage(
      "Xem tất cả",
    ),
    "studentInstructorSpecialization": MessageLookupByLibrary.simpleMessage(
      "Chuyên môn",
    ),
    "studentInstructorStatCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "studentInstructorStatRating": MessageLookupByLibrary.simpleMessage(
      "Điểm TB",
    ),
    "studentInstructorStatReviews": MessageLookupByLibrary.simpleMessage(
      "Lượt đánh giá",
    ),
    "studentInstructorStatStudents": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "studentInstructorStudentCount": m368,
    "studentInstructorVerified": MessageLookupByLibrary.simpleMessage(
      "Đã xác minh",
    ),
    "studentInstructorViewPage": MessageLookupByLibrary.simpleMessage(
      "Xem trang giảng viên",
    ),
    "studentLeaderboardAllTime": MessageLookupByLibrary.simpleMessage(
      "Toàn thời gian",
    ),
    "studentLeaderboardAnonymous": MessageLookupByLibrary.simpleMessage(
      "Học viên ẩn danh",
    ),
    "studentLeaderboardClassUnranked": MessageLookupByLibrary.simpleMessage(
      "Chưa có thứ hạng của bạn trong 100 người đầu của lớp.",
    ),
    "studentLeaderboardClassesError": MessageLookupByLibrary.simpleMessage(
      "Không tải được danh sách lớp.",
    ),
    "studentLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học viên trên bảng xếp hạng.",
    ),
    "studentLeaderboardGlobal": MessageLookupByLibrary.simpleMessage(
      "Toàn hệ thống",
    ),
    "studentLeaderboardMonthly": MessageLookupByLibrary.simpleMessage("Tháng"),
    "studentLeaderboardMyRank": MessageLookupByLibrary.simpleMessage(
      "Hạng của tôi",
    ),
    "studentLeaderboardMyRankError": MessageLookupByLibrary.simpleMessage(
      "Không tải được hạng của bạn.",
    ),
    "studentLeaderboardPoints": m369,
    "studentLeaderboardPointsCount": m370,
    "studentLeaderboardRank": m371,
    "studentLeaderboardRankShort": MessageLookupByLibrary.simpleMessage("Hạng"),
    "studentLeaderboardScope": MessageLookupByLibrary.simpleMessage("Phạm vi"),
    "studentLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Bảng xếp hạng",
    ),
    "studentLeaderboardTopLimit": MessageLookupByLibrary.simpleMessage(
      "Hiển thị tối đa 100 học viên.",
    ),
    "studentLeaderboardUnavailable": MessageLookupByLibrary.simpleMessage(
      "Bảng xếp hạng không còn khả dụng hoặc bạn không có quyền xem.",
    ),
    "studentLeaderboardUnranked": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu thứ hạng trong kỳ này.",
    ),
    "studentLeaderboardWeekly": MessageLookupByLibrary.simpleMessage("Tuần"),
    "studentLearningCategory": MessageLookupByLibrary.simpleMessage(
      "Học phần & khóa học",
    ),
    "studentLearningEmptyAll": MessageLookupByLibrary.simpleMessage(
      "Không có khóa học nào.",
    ),
    "studentLearningEmptyCompleted": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa hoàn thành khóa học nào.",
    ),
    "studentLearningEmptyInProgress": MessageLookupByLibrary.simpleMessage(
      "Không có khóa học nào đang học.",
    ),
    "studentLearningEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Khám phá các khóa học phù hợp với bạn.",
    ),
    "studentLearningEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa tham gia khóa học nào",
    ),
    "studentLearningEmptyUpcoming": MessageLookupByLibrary.simpleMessage(
      "Không có khóa học nào sắp tới.",
    ),
    "studentLearningExploreCourses": MessageLookupByLibrary.simpleMessage(
      "Khám phá khóa học",
    ),
    "studentLearningLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải nội dung học tập",
    ),
    "studentLearningMyCourses": MessageLookupByLibrary.simpleMessage(
      "Khóa học của tôi",
    ),
    "studentLearningRecent": MessageLookupByLibrary.simpleMessage("Gần đây"),
    "studentLearningRecommended": MessageLookupByLibrary.simpleMessage(
      "Gợi ý cho bạn",
    ),
    "studentLearningRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể làm mới. Đang hiển thị dữ liệu đã tải trước đó.",
    ),
    "studentLearningShortcutExplore": MessageLookupByLibrary.simpleMessage(
      "Khám phá",
    ),
    "studentLearningShortcutSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm khoá học",
    ),
    "studentLearningStatCompleted": MessageLookupByLibrary.simpleMessage(
      "hoàn thành",
    ),
    "studentLearningStatInProgress": MessageLookupByLibrary.simpleMessage(
      "đang học",
    ),
    "studentLearningStatLessonsDone": MessageLookupByLibrary.simpleMessage(
      "bài đã học",
    ),
    "studentLearningStreakActivityAttendance":
        MessageLookupByLibrary.simpleMessage("có mặt ở buổi học của lớp"),
    "studentLearningStreakActivityLesson": MessageLookupByLibrary.simpleMessage(
      "học bài hoặc xem video bài giảng",
    ),
    "studentLearningStreakActivityLive": MessageLookupByLibrary.simpleMessage(
      "vào buổi học trực tuyến",
    ),
    "studentLearningStreakActivitySession":
        MessageLookupByLibrary.simpleMessage("mở trình học bài"),
    "studentLearningStreakActivitySubmission":
        MessageLookupByLibrary.simpleMessage("nộp bài tập"),
    "studentLearningStreakAtRiskBody": m372,
    "studentLearningStreakAtRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Hôm nay bạn chưa học",
    ),
    "studentLearningStreakDayActive": m373,
    "studentLearningStreakDayInactive": m374,
    "studentLearningStreakDaysInRow": MessageLookupByLibrary.simpleMessage(
      "ngày liên tiếp",
    ),
    "studentLearningStreakFreezeScope": m375,
    "studentLearningStreakGentle": m376,
    "studentLearningStreakHomeAtRiskSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "Học một bài trước 24:00 để giữ chuỗi",
        ),
    "studentLearningStreakHomeAtRiskTitle": m377,
    "studentLearningStreakLongest": m378,
    "studentLearningStreakSemantics": m379,
    "studentLearningStreakStrongBody": m380,
    "studentLearningStreakStrongTitle": MessageLookupByLibrary.simpleMessage(
      "Lâu rồi chưa gặp bạn",
    ),
    "studentLearningStreakStudyNow": MessageLookupByLibrary.simpleMessage(
      "Học ngay",
    ),
    "studentLearningStreakToday": MessageLookupByLibrary.simpleMessage("Nay"),
    "studentLearningStreakWeekdayPattern": MessageLookupByLibrary.simpleMessage(
      "EEEEE",
    ),
    "studentLearningStreakWhatCounts": MessageLookupByLibrary.simpleMessage(
      "Thế nào là một ngày học?",
    ),
    "studentLearningStreakWhatCountsBody": m381,
    "studentLearningTitle": MessageLookupByLibrary.simpleMessage(
      "Học tập của tôi",
    ),
    "studentLessonCloseButton": MessageLookupByLibrary.simpleMessage("Đóng"),
    "studentLessonCongratsTitle": MessageLookupByLibrary.simpleMessage(
      "Chúc mừng!",
    ),
    "studentLessonContentDescriptionTitle":
        MessageLookupByLibrary.simpleMessage("Giới thiệu bài học"),
    "studentLessonContentEmpty": MessageLookupByLibrary.simpleMessage(
      "Bài học chưa có nội dung",
    ),
    "studentLessonContentOutlineTitle": MessageLookupByLibrary.simpleMessage(
      "Lộ trình chi tiết",
    ),
    "studentLessonContentPartCount": m382,
    "studentLessonContentProgressLabel": m383,
    "studentLessonContentSectionLessonBadge": m384,
    "studentLessonContentStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Đã hoàn thành",
    ),
    "studentLessonContentStatusInProgress":
        MessageLookupByLibrary.simpleMessage("Đang học"),
    "studentLessonContentTotalDuration": m385,
    "studentLessonContentTypeArticle": MessageLookupByLibrary.simpleMessage(
      "Bài viết",
    ),
    "studentLessonContentTypeExercise": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "studentLessonContentTypeLivestream": MessageLookupByLibrary.simpleMessage(
      "Trực tiếp",
    ),
    "studentLessonContentTypeOther": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "studentLessonContentTypeQuiz": MessageLookupByLibrary.simpleMessage(
      "Quiz",
    ),
    "studentLessonContentTypeVideo": MessageLookupByLibrary.simpleMessage(
      "Video",
    ),
    "studentLessonContentViewed": MessageLookupByLibrary.simpleMessage(
      "Đã xem",
    ),
    "studentLessonCount": m386,
    "studentLessonCountShort": m387,
    "studentLessonCounterLabel": MessageLookupByLibrary.simpleMessage(
      "Bài học",
    ),
    "studentLessonCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "Bạn đã hoàn thành khóa học!",
    ),
    "studentLessonCourseCompletedWithCertificate":
        MessageLookupByLibrary.simpleMessage(
          "Bạn đã hoàn thành khóa học!\n\nNhấn \"Xem chứng chỉ\" để nhận chứng chỉ từ hệ thống.",
        ),
    "studentLessonCourseStart": MessageLookupByLibrary.simpleMessage(
      "Đầu khóa",
    ),
    "studentLessonDoExercises": MessageLookupByLibrary.simpleMessage(
      "Làm bài tập",
    ),
    "studentLessonDocumentDownloadUnavailable":
        MessageLookupByLibrary.simpleMessage("Tải tài liệu chưa khả dụng"),
    "studentLessonDocumentsEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Tài liệu đính kèm bài học hiện chưa khả dụng trên ứng dụng.",
    ),
    "studentLessonDocumentsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có tài liệu cho bài học này",
    ),
    "studentLessonDocumentsPreviewBanner": MessageLookupByLibrary.simpleMessage(
      "Dữ liệu mẫu (demo) – không có tệp thật, chưa hỗ trợ tải.",
    ),
    "studentLessonFinish": MessageLookupByLibrary.simpleMessage("Hoàn thành"),
    "studentLessonIndexedTitle": m388,
    "studentLessonItemCurrent": MessageLookupByLibrary.simpleMessage(
      "Đang học",
    ),
    "studentLessonKeepWatching": MessageLookupByLibrary.simpleMessage(
      "Xem tiếp",
    ),
    "studentLessonLockNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Ghi danh để mở bài",
    ),
    "studentLessonLockPrevious": MessageLookupByLibrary.simpleMessage(
      "Học xong bài trước để mở",
    ),
    "studentLessonNextLesson": MessageLookupByLibrary.simpleMessage(
      "Bài tiếp theo",
    ),
    "studentLessonNotCompleted": MessageLookupByLibrary.simpleMessage(
      "Bài học chưa hoàn thành. Hãy xem đủ video và hoàn thành các bài kiểm tra theo yêu cầu của khóa học.",
    ),
    "studentLessonPreviewEmpty": MessageLookupByLibrary.simpleMessage(
      "Bài này chưa có nội dung xem thử.",
    ),
    "studentLessonPreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tải được nội dung xem thử.",
    ),
    "studentLessonPreviewNote": MessageLookupByLibrary.simpleMessage(
      "Đang xem thử, không lưu tiến độ.",
    ),
    "studentLessonPrevious": MessageLookupByLibrary.simpleMessage("Bài trước"),
    "studentLessonPreviousLesson": MessageLookupByLibrary.simpleMessage(
      "Bài học trước",
    ),
    "studentLessonQuizIncompleteMessage": m389,
    "studentLessonQuizIncompleteTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa hoàn thành bài tập",
    ),
    "studentLessonSkip": MessageLookupByLibrary.simpleMessage("Bỏ qua"),
    "studentLessonSubContents": m390,
    "studentLessonTabContent": MessageLookupByLibrary.simpleMessage("Nội dung"),
    "studentLessonTabDocuments": MessageLookupByLibrary.simpleMessage(
      "Tài liệu",
    ),
    "studentLessonTabExercises": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "studentLessonTabNotes": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "studentLessonTrial": MessageLookupByLibrary.simpleMessage("Học thử"),
    "studentLessonVideoUnwatchedMessage": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa xem hết video theo yêu cầu của khóa học.\n\nBạn có chắc chắn muốn chuyển sang bài tiếp theo?",
    ),
    "studentLessonVideoUnwatchedTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa xem hết video",
    ),
    "studentLessonsProgressShort": m391,
    "studentLevelTitle": m392,
    "studentLiveAssignmentsMore": MessageLookupByLibrary.simpleMessage(
      "Tải thêm",
    ),
    "studentLiveAudioActive": MessageLookupByLibrary.simpleMessage(
      "Đang phát âm thanh của giáo viên",
    ),
    "studentLiveBackButton": MessageLookupByLibrary.simpleMessage("Quay lại"),
    "studentLiveCameraTurnOff": MessageLookupByLibrary.simpleMessage(
      "Tắt camera",
    ),
    "studentLiveCameraTurnOn": MessageLookupByLibrary.simpleMessage(
      "Bật camera",
    ),
    "studentLiveChatEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có tin nhắn. Hãy chào cả lớp!",
    ),
    "studentLiveChatHint": MessageLookupByLibrary.simpleMessage(
      "Nhắn cho cả lớp…",
    ),
    "studentLiveChatLoadError": MessageLookupByLibrary.simpleMessage(
      "Không tải được trò chuyện.",
    ),
    "studentLiveChatLoadOlder": MessageLookupByLibrary.simpleMessage(
      "Xem tin cũ hơn",
    ),
    "studentLiveChatPinned": MessageLookupByLibrary.simpleMessage(
      "Tin đã ghim",
    ),
    "studentLiveChatRepeated": MessageLookupByLibrary.simpleMessage(
      "Bạn vừa gửi tin này rồi.",
    ),
    "studentLiveChatSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "studentLiveChatSending": MessageLookupByLibrary.simpleMessage("Đang gửi…"),
    "studentLiveChatTooLong": m393,
    "studentLiveChatUnknownSender": MessageLookupByLibrary.simpleMessage(
      "Thành viên lớp",
    ),
    "studentLiveChatYou": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentLiveCloseChat": MessageLookupByLibrary.simpleMessage(
      "Đóng trò chuyện",
    ),
    "studentLiveCloseWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Đóng bảng trắng",
    ),
    "studentLiveConnecting": MessageLookupByLibrary.simpleMessage(
      "Đang kết nối phòng học…",
    ),
    "studentLiveDisconnected": MessageLookupByLibrary.simpleMessage(
      "Bạn đã mất kết nối với phòng học.",
    ),
    "studentLiveEndedBody": MessageLookupByLibrary.simpleMessage(
      "Cảm ơn bạn đã tham gia. Giáo viên đã kết thúc buổi học.",
    ),
    "studentLiveEndedTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã kết thúc",
    ),
    "studentLiveErrorCancelled": MessageLookupByLibrary.simpleMessage(
      "Buổi học này đã bị huỷ.",
    ),
    "studentLiveErrorConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Không kết nối được phòng học. Kiểm tra mạng rồi thử lại.",
    ),
    "studentLiveErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "Bạn đã vào buổi học này trên thiết bị khác.",
    ),
    "studentLiveErrorEnded": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã kết thúc.",
    ),
    "studentLiveErrorFull": MessageLookupByLibrary.simpleMessage(
      "Phòng học đã đủ người. Vui lòng thử lại sau.",
    ),
    "studentLiveErrorKicked": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã mời bạn ra khỏi buổi học này.",
    ),
    "studentLiveErrorNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy buổi học.",
    ),
    "studentLiveErrorNotMember": MessageLookupByLibrary.simpleMessage(
      "Bạn không thuộc lớp của buổi học này.",
    ),
    "studentLiveErrorNotStarted": MessageLookupByLibrary.simpleMessage(
      "Buổi học chưa bắt đầu. Vui lòng quay lại khi giáo viên bắt đầu buổi học.",
    ),
    "studentLiveErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Dịch vụ học trực tuyến hiện chưa sẵn sàng. Vui lòng thử lại sau.",
    ),
    "studentLiveExitFullscreen": MessageLookupByLibrary.simpleMessage(
      "Thoát toàn màn hình",
    ),
    "studentLiveFullscreen": MessageLookupByLibrary.simpleMessage(
      "Toàn màn hình",
    ),
    "studentLiveJoinButton": MessageLookupByLibrary.simpleMessage(
      "Vào lớp trực tiếp",
    ),
    "studentLiveKickedConfirm": MessageLookupByLibrary.simpleMessage("Đã hiểu"),
    "studentLiveKickedTitle": MessageLookupByLibrary.simpleMessage(
      "Bạn đã rời buổi học",
    ),
    "studentLiveLeaveButton": MessageLookupByLibrary.simpleMessage("Rời lớp"),
    "studentLiveLoading": MessageLookupByLibrary.simpleMessage("Đang vào lớp…"),
    "studentLiveMicTurnOff": MessageLookupByLibrary.simpleMessage("Tắt mic"),
    "studentLiveMicTurnOn": MessageLookupByLibrary.simpleMessage("Bật mic"),
    "studentLiveNowTitle": MessageLookupByLibrary.simpleMessage("Đang diễn ra"),
    "studentLiveOpenChat": MessageLookupByLibrary.simpleMessage(
      "Mở trò chuyện",
    ),
    "studentLiveParticipantCount": m394,
    "studentLiveParticipantYou": m395,
    "studentLiveParticipantsRolesUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Không tải được vai trò, chỉ hiển thị tên.",
        ),
    "studentLiveParticipantsTitle": m396,
    "studentLivePublishFailed": MessageLookupByLibrary.simpleMessage(
      "Không bật được thiết bị. Vui lòng thử lại.",
    ),
    "studentLivePublishGranted": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã cho phép. Bạn có thể bật mic.",
    ),
    "studentLivePublishOsDenied": MessageLookupByLibrary.simpleMessage(
      "Ứng dụng chưa có quyền micro/camera. Hãy mở Cài đặt để cấp quyền.",
    ),
    "studentLivePublishRevoked": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã tắt quyền phát.",
    ),
    "studentLiveReconnectButton": MessageLookupByLibrary.simpleMessage(
      "Kết nối lại",
    ),
    "studentLiveReconnecting": MessageLookupByLibrary.simpleMessage(
      "Mất kết nối, đang kết nối lại…",
    ),
    "studentLiveRecordingFailed": MessageLookupByLibrary.simpleMessage(
      "Bản ghi bị lỗi",
    ),
    "studentLiveRecordingItem": m397,
    "studentLiveRecordingProcessing": MessageLookupByLibrary.simpleMessage(
      "Đang xử lý bản ghi",
    ),
    "studentLiveRecordingUnavailable": MessageLookupByLibrary.simpleMessage(
      "Bản ghi này hiện không phát được.",
    ),
    "studentLiveRecordingsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bản ghi",
    ),
    "studentLiveRecordingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được bản ghi.",
    ),
    "studentLiveRecordingsTitle": MessageLookupByLibrary.simpleMessage(
      "Xem lại buổi học",
    ),
    "studentLiveRoleAssistant": MessageLookupByLibrary.simpleMessage(
      "Trợ giảng",
    ),
    "studentLiveRoleTeacher": MessageLookupByLibrary.simpleMessage("Giáo viên"),
    "studentLiveRoomTitle": MessageLookupByLibrary.simpleMessage(
      "Lớp học trực tiếp",
    ),
    "studentLiveScreenShareLabel": m398,
    "studentLiveSelfPreview": MessageLookupByLibrary.simpleMessage("Bạn"),
    "studentLiveSessionsError": MessageLookupByLibrary.simpleMessage(
      "Không tải được buổi học trực tiếp.",
    ),
    "studentLiveSpeakerOff": MessageLookupByLibrary.simpleMessage("Tắt loa"),
    "studentLiveSpeakerOn": MessageLookupByLibrary.simpleMessage("Bật loa"),
    "studentLiveTabChat": MessageLookupByLibrary.simpleMessage("Trò chuyện"),
    "studentLiveTabParticipants": MessageLookupByLibrary.simpleMessage(
      "Người tham gia",
    ),
    "studentLiveTabWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Bảng trắng",
    ),
    "studentLiveUntitled": MessageLookupByLibrary.simpleMessage(
      "Buổi học trực tiếp",
    ),
    "studentLiveViewOnlyHint": MessageLookupByLibrary.simpleMessage(
      "Bạn đang xem và nghe. Micro và camera của bạn luôn tắt.",
    ),
    "studentLiveWaitingTeacher": MessageLookupByLibrary.simpleMessage(
      "Giáo viên chưa bật camera hoặc chia sẻ màn hình.",
    ),
    "studentLiveWhiteboardEmpty": MessageLookupByLibrary.simpleMessage(
      "Giáo viên chưa vẽ gì trên bảng.",
    ),
    "studentLiveWhiteboardError": MessageLookupByLibrary.simpleMessage(
      "Không tải được bảng trắng.",
    ),
    "studentLiveWhiteboardFit": MessageLookupByLibrary.simpleMessage(
      "Vừa khung bảng",
    ),
    "studentLiveWhiteboardFullscreen": MessageLookupByLibrary.simpleMessage(
      "Xem bảng trắng toàn màn hình",
    ),
    "studentLiveWhiteboardLocked": MessageLookupByLibrary.simpleMessage(
      "Giáo viên đã khoá bảng",
    ),
    "studentLiveWhiteboardViewOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ xem · Chụm hai ngón để phóng to",
    ),
    "studentMinutes": m399,
    "studentMonthApril": MessageLookupByLibrary.simpleMessage("Tháng Tư"),
    "studentMonthAugust": MessageLookupByLibrary.simpleMessage("Tháng Tám"),
    "studentMonthDecember": MessageLookupByLibrary.simpleMessage("Tháng 12"),
    "studentMonthFebruary": MessageLookupByLibrary.simpleMessage("Tháng Hai"),
    "studentMonthJanuary": MessageLookupByLibrary.simpleMessage("Tháng Một"),
    "studentMonthJuly": MessageLookupByLibrary.simpleMessage("Tháng Bảy"),
    "studentMonthJune": MessageLookupByLibrary.simpleMessage("Tháng Sáu"),
    "studentMonthMarch": MessageLookupByLibrary.simpleMessage("Tháng Ba"),
    "studentMonthMay": MessageLookupByLibrary.simpleMessage("Tháng Năm"),
    "studentMonthNovember": MessageLookupByLibrary.simpleMessage("Tháng 11"),
    "studentMonthOctober": MessageLookupByLibrary.simpleMessage("Tháng Mười"),
    "studentMonthSeptember": MessageLookupByLibrary.simpleMessage("Tháng Chín"),
    "studentMsgActionFailed": MessageLookupByLibrary.simpleMessage(
      "Không thực hiện được.",
    ),
    "studentMsgAttach": MessageLookupByLibrary.simpleMessage("Đính kèm"),
    "studentMsgAttachFile": MessageLookupByLibrary.simpleMessage("Tệp"),
    "studentMsgAttachGone": MessageLookupByLibrary.simpleMessage(
      "Tệp đính kèm không còn. Vui lòng chọn lại.",
    ),
    "studentMsgAttachImage": MessageLookupByLibrary.simpleMessage("Ảnh"),
    "studentMsgAttachOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được tệp. Vui lòng thử lại.",
    ),
    "studentMsgAttachRemove": m400,
    "studentMsgAttachTooLarge": MessageLookupByLibrary.simpleMessage(
      "Tệp vượt quá 4 MB.",
    ),
    "studentMsgAttachTooMany": MessageLookupByLibrary.simpleMessage(
      "Mỗi tin nhắn gửi tối đa 10 tệp.",
    ),
    "studentMsgAttachTypeNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Loại tệp không được hỗ trợ. Chỉ gửi được ảnh, PDF, Word, Excel, PowerPoint, ZIP hoặc TXT.",
    ),
    "studentMsgAttachUnavailable": MessageLookupByLibrary.simpleMessage(
      "Tạm thời chưa gửi được tệp đính kèm.",
    ),
    "studentMsgAttachUnreadable": MessageLookupByLibrary.simpleMessage(
      "Không đọc được tệp đã chọn.",
    ),
    "studentMsgAttachUploading": MessageLookupByLibrary.simpleMessage(
      "Đang tải lên…",
    ),
    "studentMsgAttachUsed": MessageLookupByLibrary.simpleMessage(
      "Tệp này đã được gửi. Vui lòng chọn lại.",
    ),
    "studentMsgAttachment": MessageLookupByLibrary.simpleMessage(
      "Đã gửi một tệp đính kèm",
    ),
    "studentMsgBlocked": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể gửi tin nhắn trong cuộc trò chuyện này.",
    ),
    "studentMsgCancelEdit": MessageLookupByLibrary.simpleMessage("Huỷ sửa"),
    "studentMsgComposerHint": MessageLookupByLibrary.simpleMessage(
      "Nhập tin nhắn…",
    ),
    "studentMsgCopied": MessageLookupByLibrary.simpleMessage("Đã sao chép"),
    "studentMsgCopy": MessageLookupByLibrary.simpleMessage("Sao chép"),
    "studentMsgDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "studentMsgDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn sẽ bị xoá với mọi người.",
    ),
    "studentMsgDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá tin nhắn?",
    ),
    "studentMsgDiscard": MessageLookupByLibrary.simpleMessage("Bỏ tin"),
    "studentMsgEdit": MessageLookupByLibrary.simpleMessage("Sửa"),
    "studentMsgEditTargetDeleted": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn bạn đang sửa đã bị xoá.",
    ),
    "studentMsgEdited": MessageLookupByLibrary.simpleMessage("đã sửa"),
    "studentMsgEditing": MessageLookupByLibrary.simpleMessage(
      "Đang sửa tin nhắn",
    ),
    "studentMsgEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có cuộc trò chuyện",
    ),
    "studentMsgGroup": MessageLookupByLibrary.simpleMessage("Nhóm"),
    "studentMsgMembers": m401,
    "studentMsgMore": MessageLookupByLibrary.simpleMessage("Tuỳ chọn khác"),
    "studentMsgMute": MessageLookupByLibrary.simpleMessage("Tắt thông báo"),
    "studentMsgMuted": MessageLookupByLibrary.simpleMessage("Đã tắt thông báo"),
    "studentMsgNoMatch": MessageLookupByLibrary.simpleMessage(
      "Không có cuộc trò chuyện phù hợp",
    ),
    "studentMsgNoMessagesYet": MessageLookupByLibrary.simpleMessage(
      "Chưa có tin nhắn",
    ),
    "studentMsgNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ có thể nhắn tin với giảng viên khoá đang học, phụ huynh đã liên kết, bạn bè hoặc quản trị viên.",
    ),
    "studentMsgNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy cuộc trò chuyện hoặc bạn không còn là thành viên.",
    ),
    "studentMsgOnline": MessageLookupByLibrary.simpleMessage("Đang hoạt động"),
    "studentMsgOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được cuộc trò chuyện.",
    ),
    "studentMsgPin": MessageLookupByLibrary.simpleMessage("Ghim"),
    "studentMsgPinned": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn đã ghim",
    ),
    "studentMsgPinnedConversation": MessageLookupByLibrary.simpleMessage(
      "Đã ghim",
    ),
    "studentMsgPreviewFallback": MessageLookupByLibrary.simpleMessage(
      "Mở để xem tin nhắn",
    ),
    "studentMsgPreviewFile": MessageLookupByLibrary.simpleMessage("[Tệp]"),
    "studentMsgPreviewImage": MessageLookupByLibrary.simpleMessage("[Ảnh]"),
    "studentMsgRetry": MessageLookupByLibrary.simpleMessage("Gửi lại"),
    "studentMsgSearchConversationsSection":
        MessageLookupByLibrary.simpleMessage("Cuộc trò chuyện"),
    "studentMsgSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm cuộc trò chuyện, tin nhắn",
    ),
    "studentMsgSearchMessagesSection": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn khớp",
    ),
    "studentMsgSearchNoResult": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy tin nhắn",
    ),
    "studentMsgSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "studentMsgSendFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi được. Chạm để gửi lại",
    ),
    "studentMsgSending": MessageLookupByLibrary.simpleMessage("Đang gửi…"),
    "studentMsgTitle": MessageLookupByLibrary.simpleMessage("Tin nhắn"),
    "studentMsgToday": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "studentMsgTooLong": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn quá dài",
    ),
    "studentMsgTypingMany": MessageLookupByLibrary.simpleMessage(
      "Nhiều người đang nhập…",
    ),
    "studentMsgTypingOne": m402,
    "studentMsgTypingSomeone": MessageLookupByLibrary.simpleMessage(
      "Có người đang nhập…",
    ),
    "studentMsgUnknownUser": MessageLookupByLibrary.simpleMessage("Người dùng"),
    "studentMsgUnmute": MessageLookupByLibrary.simpleMessage("Bật thông báo"),
    "studentMsgUnpin": MessageLookupByLibrary.simpleMessage("Bỏ ghim"),
    "studentMsgUnreadBadge": m403,
    "studentMsgYesterday": MessageLookupByLibrary.simpleMessage("Hôm qua"),
    "studentMsgYou": m404,
    "studentMyReportsEmpty": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa gửi báo cáo nào",
    ),
    "studentMyReportsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được báo cáo",
    ),
    "studentMyReportsTitle": MessageLookupByLibrary.simpleMessage(
      "Báo cáo của tôi",
    ),
    "studentNavAccount": MessageLookupByLibrary.simpleMessage("Tài khoản"),
    "studentNavAchievements": MessageLookupByLibrary.simpleMessage(
      "Thành tích",
    ),
    "studentNavHome": MessageLookupByLibrary.simpleMessage("Trang chủ"),
    "studentNavLearning": MessageLookupByLibrary.simpleMessage("Học tập"),
    "studentNavSchedule": MessageLookupByLibrary.simpleMessage("Lịch học"),
    "studentNotesAtTimestamp": m405,
    "studentNotesCharCount": m406,
    "studentNotesComposerHint": MessageLookupByLibrary.simpleMessage(
      "Ghi lại điều bạn vừa học...",
    ),
    "studentNotesCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép ghi chú vào bộ nhớ tạm",
    ),
    "studentNotesCopyTooltip": MessageLookupByLibrary.simpleMessage(
      "Sao chép ghi chú",
    ),
    "studentNotesCreated": MessageLookupByLibrary.simpleMessage(
      "Đã lưu ghi chú",
    ),
    "studentNotesDaysAgo": m407,
    "studentNotesDeleteButton": MessageLookupByLibrary.simpleMessage("Xoá"),
    "studentNotesDeleteConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "Ghi chú này sẽ bị xoá vĩnh viễn.",
    ),
    "studentNotesDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá ghi chú này?",
    ),
    "studentNotesDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Không xoá được ghi chú.",
    ),
    "studentNotesDeleteTooltip": MessageLookupByLibrary.simpleMessage(
      "Xoá ghi chú",
    ),
    "studentNotesDeleted": MessageLookupByLibrary.simpleMessage(
      "Đã xoá ghi chú",
    ),
    "studentNotesEditTooltip": MessageLookupByLibrary.simpleMessage(
      "Sửa ghi chú",
    ),
    "studentNotesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Hãy ghi chép để nhớ những gì bạn đã học!",
    ),
    "studentNotesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có ghi chú nào",
    ),
    "studentNotesForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn cần ghi danh khoá học để dùng ghi chú.",
    ),
    "studentNotesHeader": m408,
    "studentNotesHoursAgo": m409,
    "studentNotesJustNow": MessageLookupByLibrary.simpleMessage("Vừa xong"),
    "studentNotesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được ghi chú.",
    ),
    "studentNotesMinutesAgo": m410,
    "studentNotesSaveButton": MessageLookupByLibrary.simpleMessage(
      "Lưu ghi chú",
    ),
    "studentNotesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Không lưu được ghi chú. Nội dung bạn gõ vẫn được giữ lại.",
    ),
    "studentNotesSaving": MessageLookupByLibrary.simpleMessage("Đang lưu..."),
    "studentNotesSyncedBadge": MessageLookupByLibrary.simpleMessage(
      "Đồng bộ với web",
    ),
    "studentNotesTooLong": m411,
    "studentNotesUpdated": MessageLookupByLibrary.simpleMessage(
      "Đã cập nhật ghi chú",
    ),
    "studentNotesVideoDemoBadge": MessageLookupByLibrary.simpleMessage(
      "Video mẫu (demo)",
    ),
    "studentNotifDaysAgo": m412,
    "studentNotifEarlier": MessageLookupByLibrary.simpleMessage("Trước đó"),
    "studentNotifEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Bạn sẽ nhận được thông báo khi có cập nhật mới về khóa học, bài tập hoặc sự kiện.",
    ),
    "studentNotifEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Không có thông báo",
    ),
    "studentNotifHoursAgo": m413,
    "studentNotifLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải thông báo",
    ),
    "studentNotifMarkAllRead": MessageLookupByLibrary.simpleMessage(
      "Đọc tất cả",
    ),
    "studentNotifMinutesAgo": m414,
    "studentOrderCancelDone": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ đơn",
    ),
    "studentOrderCancelledEvent": MessageLookupByLibrary.simpleMessage(
      "Huỷ đơn",
    ),
    "studentOrderCodeLabel": MessageLookupByLibrary.simpleMessage("Mã đơn"),
    "studentOrderContinuePay": MessageLookupByLibrary.simpleMessage(
      "Thanh toán tiếp",
    ),
    "studentOrderCopyCode": MessageLookupByLibrary.simpleMessage(
      "Sao chép mã đơn",
    ),
    "studentOrderCourses": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "studentOrderCreated": MessageLookupByLibrary.simpleMessage("Tạo đơn"),
    "studentOrderDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết đơn",
    ),
    "studentOrderDiscount": MessageLookupByLibrary.simpleMessage("Giảm giá"),
    "studentOrderFee": MessageLookupByLibrary.simpleMessage("Phí"),
    "studentOrderMethod": MessageLookupByLibrary.simpleMessage("Phương thức"),
    "studentOrderMethodBank": MessageLookupByLibrary.simpleMessage(
      "Chuyển khoản",
    ),
    "studentOrderMethodQr": MessageLookupByLibrary.simpleMessage("VietQR"),
    "studentOrderNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đơn",
    ),
    "studentOrderPaid": MessageLookupByLibrary.simpleMessage("Đã nhận tiền"),
    "studentOrderParentNote": MessageLookupByLibrary.simpleMessage(
      "Đơn do phụ huynh tạo",
    ),
    "studentOrderPayBy": MessageLookupByLibrary.simpleMessage("Hạn thanh toán"),
    "studentOrderPayment": MessageLookupByLibrary.simpleMessage("Thanh toán"),
    "studentOrderRefundNeeded": MessageLookupByLibrary.simpleMessage(
      "Tiền về sau hạn, hỗ trợ sẽ hoàn lại cho bạn.",
    ),
    "studentOrderSelfStudy": MessageLookupByLibrary.simpleMessage("Tự học"),
    "studentOrderStatusExpired": MessageLookupByLibrary.simpleMessage(
      "Hết hạn",
    ),
    "studentOrderStatusFailed": MessageLookupByLibrary.simpleMessage(
      "Thất bại",
    ),
    "studentOrderSubtotal": MessageLookupByLibrary.simpleMessage("Tạm tính"),
    "studentOrderTimeline": MessageLookupByLibrary.simpleMessage(
      "Mốc thời gian",
    ),
    "studentOrdersAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "studentOrdersAwaiting": MessageLookupByLibrary.simpleMessage(
      "Chờ thanh toán",
    ),
    "studentOrdersCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "studentOrdersCompleted": MessageLookupByLibrary.simpleMessage("Hoàn tất"),
    "studentOrdersEmptyText": MessageLookupByLibrary.simpleMessage(
      "Đơn mua khoá sẽ hiện ở đây.",
    ),
    "studentOrdersEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có đơn hàng",
    ),
    "studentOrdersHint": MessageLookupByLibrary.simpleMessage(
      "Đơn mua khoá và trạng thái thanh toán",
    ),
    "studentOrdersItemsMore": m415,
    "studentOrdersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được đơn hàng",
    ),
    "studentOrdersRefunded": MessageLookupByLibrary.simpleMessage("Hoàn tiền"),
    "studentOrdersTitle": MessageLookupByLibrary.simpleMessage(
      "Đơn hàng của tôi",
    ),
    "studentPayAccountName": MessageLookupByLibrary.simpleMessage("Chủ TK"),
    "studentPayBank": MessageLookupByLibrary.simpleMessage("Ngân hàng"),
    "studentPayCancelOrder": MessageLookupByLibrary.simpleMessage("Huỷ đơn"),
    "studentPayCancelText": MessageLookupByLibrary.simpleMessage(
      "Đã chuyển tiền thì đừng huỷ, hãy bấm \"Tôi đã chuyển khoản\".",
    ),
    "studentPayCancelTitle": m416,
    "studentPayCoinLabel": m417,
    "studentPayKeepOrder": MessageLookupByLibrary.simpleMessage("Giữ đơn"),
    "studentPayManualNote": MessageLookupByLibrary.simpleMessage(
      "Ghi đúng nội dung để hệ thống tự đối soát.",
    ),
    "studentPayMore": MessageLookupByLibrary.simpleMessage("Tuỳ chọn khác"),
    "studentPayNotForSale": MessageLookupByLibrary.simpleMessage(
      "Khoá học đã ngừng bán.",
    ),
    "studentPayOrderCourses": m418,
    "studentPayOrderLabel": m419,
    "studentPayParentOrder": MessageLookupByLibrary.simpleMessage(
      "Đơn do phụ huynh tạo, phụ huynh mới huỷ được.",
    ),
    "studentPayRecheckIn": m420,
    "studentPayResultCancelledText": MessageLookupByLibrary.simpleMessage(
      "Bạn có thể đặt lại khoá học bất cứ lúc nào.",
    ),
    "studentPayResultCancelledTitle": MessageLookupByLibrary.simpleMessage(
      "Đơn đã huỷ",
    ),
    "studentPayResultCoinsText": m421,
    "studentPayResultExpiredText": MessageLookupByLibrary.simpleMessage(
      "Đã chuyển tiền thì đừng chuyển lại, hãy mở đơn để kiểm tra.",
    ),
    "studentPayResultFailedText": MessageLookupByLibrary.simpleMessage(
      "Đã chuyển tiền thì liên hệ hỗ trợ kèm mã đơn.",
    ),
    "studentPayResultFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Thanh toán chưa thành công",
    ),
    "studentPayResultHome": MessageLookupByLibrary.simpleMessage(
      "Về trang chủ",
    ),
    "studentPayResultLateText": MessageLookupByLibrary.simpleMessage(
      "Tiền về sau hạn. Bộ phận hỗ trợ sẽ hoàn lại cho bạn.",
    ),
    "studentPayResultNewCode": MessageLookupByLibrary.simpleMessage(
      "Tạo mã mới",
    ),
    "studentPayResultProcessingText": MessageLookupByLibrary.simpleMessage(
      "Thường mất vài phút. Bạn sẽ nhận thông báo khi xong.",
    ),
    "studentPayResultProcessingTitle": MessageLookupByLibrary.simpleMessage(
      "Đang xác nhận thanh toán",
    ),
    "studentPayResultStartLearning": MessageLookupByLibrary.simpleMessage(
      "Vào học",
    ),
    "studentPayResultSuccessTitle": MessageLookupByLibrary.simpleMessage(
      "Thanh toán thành công",
    ),
    "studentPayResultUnlocked": MessageLookupByLibrary.simpleMessage(
      "Đã mở khoá",
    ),
    "studentPayResultViewOrder": MessageLookupByLibrary.simpleMessage(
      "Xem đơn",
    ),
    "studentPaySaveQr": MessageLookupByLibrary.simpleMessage("Lưu mã QR"),
    "studentPaySaveQrFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa lưu được mã QR",
    ),
    "studentPayVerifying": MessageLookupByLibrary.simpleMessage(
      "Đơn đang được đối soát, thử lại sau.",
    ),
    "studentPayVoucherFirstOrder": MessageLookupByLibrary.simpleMessage(
      "Voucher chỉ dùng cho đơn đầu tiên.",
    ),
    "studentPortfolioAccountCategory": MessageLookupByLibrary.simpleMessage(
      "Tài khoản học viên",
    ),
    "studentPortfolioAdd": MessageLookupByLibrary.simpleMessage("Thêm"),
    "studentPortfolioAddExperience": MessageLookupByLibrary.simpleMessage(
      "Thêm kinh nghiệm",
    ),
    "studentPortfolioAddProject": MessageLookupByLibrary.simpleMessage(
      "Thêm dự án",
    ),
    "studentPortfolioAddSkill": MessageLookupByLibrary.simpleMessage(
      "Thêm kỹ năng",
    ),
    "studentPortfolioAssistantApply": MessageLookupByLibrary.simpleMessage(
      "Áp vào bản nháp",
    ),
    "studentPortfolioAssistantFailed": MessageLookupByLibrary.simpleMessage(
      "Không gửi được, thử lại",
    ),
    "studentPortfolioAssistantInputHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi trợ lý…",
    ),
    "studentPortfolioAssistantIntroText": MessageLookupByLibrary.simpleMessage(
      "Hỏi để được gợi ý giới thiệu, mô tả dự án, kỹ năng.",
    ),
    "studentPortfolioAssistantIntroTitle": MessageLookupByLibrary.simpleMessage(
      "Trợ lý viết portfolio",
    ),
    "studentPortfolioAssistantLimited": MessageLookupByLibrary.simpleMessage(
      "Hết lượt",
    ),
    "studentPortfolioAssistantLimitedUntil": m422,
    "studentPortfolioAssistantOpen": MessageLookupByLibrary.simpleMessage(
      "Trợ lý AI",
    ),
    "studentPortfolioAssistantPromptIntro":
        MessageLookupByLibrary.simpleMessage("Viết phần giới thiệu"),
    "studentPortfolioAssistantPromptProjects":
        MessageLookupByLibrary.simpleMessage("Mô tả dự án của mình"),
    "studentPortfolioAssistantPromptSkills":
        MessageLookupByLibrary.simpleMessage("Gợi ý kỹ năng"),
    "studentPortfolioAssistantQuota": m423,
    "studentPortfolioAssistantResetAt": m424,
    "studentPortfolioAssistantSend": MessageLookupByLibrary.simpleMessage(
      "Gửi",
    ),
    "studentPortfolioAssistantSuggestion": MessageLookupByLibrary.simpleMessage(
      "Gợi ý portfolio",
    ),
    "studentPortfolioAssistantTitle": MessageLookupByLibrary.simpleMessage(
      "Trợ lý portfolio",
    ),
    "studentPortfolioAssistantUnavailable":
        MessageLookupByLibrary.simpleMessage("Trợ lý AI tạm không khả dụng"),
    "studentPortfolioCreate": MessageLookupByLibrary.simpleMessage(
      "Tạo portfolio",
    ),
    "studentPortfolioDemo": MessageLookupByLibrary.simpleMessage(
      "DEMO — Dữ liệu portfolio mẫu",
    ),
    "studentPortfolioDiscard": MessageLookupByLibrary.simpleMessage("Bỏ"),
    "studentPortfolioDiscardMessage": MessageLookupByLibrary.simpleMessage(
      "Thay đổi chưa lưu sẽ mất.",
    ),
    "studentPortfolioDiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi?",
    ),
    "studentPortfolioEdit": MessageLookupByLibrary.simpleMessage(
      "Sửa portfolio",
    ),
    "studentPortfolioEditExperience": MessageLookupByLibrary.simpleMessage(
      "Sửa kinh nghiệm",
    ),
    "studentPortfolioEditProject": MessageLookupByLibrary.simpleMessage(
      "Sửa dự án",
    ),
    "studentPortfolioEmptyExperience": MessageLookupByLibrary.simpleMessage(
      "Chưa có kinh nghiệm",
    ),
    "studentPortfolioEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Tạo portfolio từ khoá học và bài tập bạn đã làm.",
    ),
    "studentPortfolioEmptyProjects": MessageLookupByLibrary.simpleMessage(
      "Chưa có dự án",
    ),
    "studentPortfolioEmptySkills": MessageLookupByLibrary.simpleMessage(
      "Chưa có kỹ năng",
    ),
    "studentPortfolioEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có portfolio",
    ),
    "studentPortfolioExperienceDetail": MessageLookupByLibrary.simpleMessage(
      "Mô tả",
    ),
    "studentPortfolioExperienceTitle": MessageLookupByLibrary.simpleMessage(
      "Tên hoạt động",
    ),
    "studentPortfolioFieldEmail": MessageLookupByLibrary.simpleMessage(
      "Email liên hệ",
    ),
    "studentPortfolioFieldFullName": MessageLookupByLibrary.simpleMessage(
      "Họ tên",
    ),
    "studentPortfolioFieldHeadline": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề",
    ),
    "studentPortfolioFieldLinks": MessageLookupByLibrary.simpleMessage(
      "Liên kết (mỗi dòng một link)",
    ),
    "studentPortfolioFieldRequired": MessageLookupByLibrary.simpleMessage(
      "Không được để trống",
    ),
    "studentPortfolioFieldSummary": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu",
    ),
    "studentPortfolioFieldTooLong": m425,
    "studentPortfolioFixErrors": MessageLookupByLibrary.simpleMessage(
      "Điền đủ tiêu đề, giới thiệu và họ tên",
    ),
    "studentPortfolioHideSection": m426,
    "studentPortfolioItemDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "studentPortfolioItemEdit": MessageLookupByLibrary.simpleMessage("Sửa"),
    "studentPortfolioKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Ở lại",
    ),
    "studentPortfolioLimitReached": m427,
    "studentPortfolioLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được portfolio",
    ),
    "studentPortfolioOptional": MessageLookupByLibrary.simpleMessage(
      "Không bắt buộc",
    ),
    "studentPortfolioProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Thông tin cá nhân",
    ),
    "studentPortfolioProjectHighlights": MessageLookupByLibrary.simpleMessage(
      "Điểm nổi bật (mỗi dòng một ý)",
    ),
    "studentPortfolioProjectRole": MessageLookupByLibrary.simpleMessage(
      "Vai trò",
    ),
    "studentPortfolioProjectTech": MessageLookupByLibrary.simpleMessage(
      "Công nghệ (cách nhau bằng dấu phẩy)",
    ),
    "studentPortfolioProjectTitle": MessageLookupByLibrary.simpleMessage(
      "Tên dự án",
    ),
    "studentPortfolioRemoveItem": m428,
    "studentPortfolioSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Không lưu được portfolio",
    ),
    "studentPortfolioSaved": MessageLookupByLibrary.simpleMessage(
      "Đã lưu portfolio",
    ),
    "studentPortfolioSectionCertificates": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ",
    ),
    "studentPortfolioSectionContact": MessageLookupByLibrary.simpleMessage(
      "Liên hệ",
    ),
    "studentPortfolioSectionCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "studentPortfolioSectionExperience": MessageLookupByLibrary.simpleMessage(
      "Kinh nghiệm",
    ),
    "studentPortfolioSectionProjects": MessageLookupByLibrary.simpleMessage(
      "Dự án",
    ),
    "studentPortfolioSectionSkills": MessageLookupByLibrary.simpleMessage(
      "Kỹ năng",
    ),
    "studentPortfolioSectionSummary": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu",
    ),
    "studentPortfolioShowSection": m429,
    "studentPortfolioSkillHint": MessageLookupByLibrary.simpleMessage(
      "Ví dụ: SQL",
    ),
    "studentPortfolioSkillsDefaultGroup": MessageLookupByLibrary.simpleMessage(
      "Kỹ năng",
    ),
    "studentPortfolioTabInfo": MessageLookupByLibrary.simpleMessage(
      "Thông tin",
    ),
    "studentPortfolioUnavailable": MessageLookupByLibrary.simpleMessage(
      "Portfolio chưa khả dụng",
    ),
    "studentPortfolioUpdatedAt": m430,
    "studentPublicProfileAchievements": MessageLookupByLibrary.simpleMessage(
      "Thành tích nổi bật",
    ),
    "studentPublicProfileActivity": MessageLookupByLibrary.simpleMessage(
      "Hoạt động học tập",
    ),
    "studentPublicProfileActivityCount": m431,
    "studentPublicProfileCourseCount": MessageLookupByLibrary.simpleMessage(
      "Số khoá hoàn thành",
    ),
    "studentPublicProfileCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá học đã hoàn thành",
    ),
    "studentPublicProfileDailyActivity": MessageLookupByLibrary.simpleMessage(
      "Hoạt động theo ngày",
    ),
    "studentPublicProfileEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu.",
    ),
    "studentPublicProfileJoined": m432,
    "studentPublicProfileLevel": MessageLookupByLibrary.simpleMessage("Cấp độ"),
    "studentPublicProfileLevelNext": m433,
    "studentPublicProfileLevelValue": m434,
    "studentPublicProfileNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy hồ sơ.",
    ),
    "studentPublicProfilePoints": MessageLookupByLibrary.simpleMessage("Điểm"),
    "studentPublicProfilePrivate": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ này ở chế độ riêng tư.",
    ),
    "studentPublicProfileStatCourses": m435,
    "studentPublicProfileStatLevel": m436,
    "studentPublicProfileStatPoints": m437,
    "studentPublicProfileStatStreak": m438,
    "studentPublicProfileStreak": MessageLookupByLibrary.simpleMessage(
      "Chuỗi ngày học",
    ),
    "studentPublicProfileTabAchievements": MessageLookupByLibrary.simpleMessage(
      "Thành tích",
    ),
    "studentPublicProfileTabActivity": MessageLookupByLibrary.simpleMessage(
      "Hoạt động",
    ),
    "studentPublicProfileTabCourses": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "studentPublicProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ công khai",
    ),
    "studentPublicProfileToday": MessageLookupByLibrary.simpleMessage(
      "Hôm nay",
    ),
    "studentPublicProfileWeeklyMinutes": MessageLookupByLibrary.simpleMessage(
      "Phút học 7 ngày",
    ),
    "studentPublicProfileWeeklyMinutesBar": m439,
    "studentPublicProfileWeeklyMinutesTotal": m440,
    "studentQuizAttemptLimitNote": MessageLookupByLibrary.simpleMessage(
      "Mỗi bài kiểm tra giới hạn 5 lượt",
    ),
    "studentQuizAttemptsLeft": m441,
    "studentQuizAttemptsUnlimited": MessageLookupByLibrary.simpleMessage(
      "Không giới hạn lượt",
    ),
    "studentQuizBenchmarkAbove": m442,
    "studentQuizBenchmarkBelow": m443,
    "studentQuizBenchmarkLabel": m444,
    "studentQuizCannotLoad": MessageLookupByLibrary.simpleMessage(
      "Không thể tải bài kiểm tra",
    ),
    "studentQuizConfirmFlagged": m445,
    "studentQuizConfirmSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Xác nhận nộp bài",
    ),
    "studentQuizConfirmUnanswered": m446,
    "studentQuizConfirmUnansweredFlagged": m447,
    "studentQuizContinue": MessageLookupByLibrary.simpleMessage("Tiếp tục"),
    "studentQuizDifficultyAdvanced": MessageLookupByLibrary.simpleMessage(
      "Nâng cao",
    ),
    "studentQuizDifficultyEasy": MessageLookupByLibrary.simpleMessage("Dễ"),
    "studentQuizDifficultyMedium": MessageLookupByLibrary.simpleMessage(
      "Trung bình",
    ),
    "studentQuizFeedbackAlmostDesc": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ còn thiếu một chút để đạt 70%. Hãy ôn lại câu sai và thử lại nhé.",
    ),
    "studentQuizFeedbackAlmostTitle": MessageLookupByLibrary.simpleMessage(
      "Cần cố gắng thêm một chút nữa!",
    ),
    "studentQuizFeedbackExcellentDesc": MessageLookupByLibrary.simpleMessage(
      "Bạn thể hiện tư duy học thuật vượt trội và sẵn sàng cho bài tiếp theo.",
    ),
    "studentQuizFeedbackExcellentTitle": MessageLookupByLibrary.simpleMessage(
      "Xuất sắc! Nắm rất vững kiến thức",
    ),
    "studentQuizFeedbackFailedDesc": MessageLookupByLibrary.simpleMessage(
      "Hãy dành ít phút xem lại bài giảng lý thuyết trước khi làm lại bài.",
    ),
    "studentQuizFeedbackFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa đạt yêu cầu học vụ",
    ),
    "studentQuizFeedbackPassedDesc": MessageLookupByLibrary.simpleMessage(
      "Nền tảng kiến thức bài học được hoàn thành đạt chuẩn học vụ.",
    ),
    "studentQuizFeedbackPassedTitle": MessageLookupByLibrary.simpleMessage(
      "Chúc mừng, bạn đã đạt!",
    ),
    "studentQuizFeedbackPerfectDesc": MessageLookupByLibrary.simpleMessage(
      "Bạn đã nắm trọn vẹn toàn bộ kiến thức chuyên sâu của học phần này.",
    ),
    "studentQuizFeedbackPerfectTitle": MessageLookupByLibrary.simpleMessage(
      "Tuyệt đối 100%! Năng lực hoàn hảo",
    ),
    "studentQuizFilterCorrect": MessageLookupByLibrary.simpleMessage(
      "Câu đúng",
    ),
    "studentQuizFilterTotal": MessageLookupByLibrary.simpleMessage("Tổng câu"),
    "studentQuizFilterWrong": MessageLookupByLibrary.simpleMessage("Câu sai"),
    "studentQuizFlagged": MessageLookupByLibrary.simpleMessage("Đã ghim"),
    "studentQuizForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa ghi danh hoặc bài kiểm tra đang bị khóa.",
    ),
    "studentQuizHeaderProgress": m448,
    "studentQuizHistoryAccountHint": MessageLookupByLibrary.simpleMessage(
      "Điểm và kết quả các lượt làm quiz",
    ),
    "studentQuizHistoryEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Quiz trong các bài học sẽ hiện ở đây sau khi bạn làm.",
    ),
    "studentQuizHistoryEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "Chưa có lượt nào khớp bộ lọc này.",
    ),
    "studentQuizHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa làm quiz nào",
    ),
    "studentQuizHistoryErrorBody": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra mạng rồi thử lại.",
    ),
    "studentQuizHistoryErrorTitle": MessageLookupByLibrary.simpleMessage(
      "Không tải được lịch sử",
    ),
    "studentQuizHistoryFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa đạt",
    ),
    "studentQuizHistoryFilterAll": MessageLookupByLibrary.simpleMessage(
      "Tất cả",
    ),
    "studentQuizHistoryFilterOfficial": MessageLookupByLibrary.simpleMessage(
      "Chính thức",
    ),
    "studentQuizHistoryFilterPractice": MessageLookupByLibrary.simpleMessage(
      "Luyện tập",
    ),
    "studentQuizHistoryInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang làm",
    ),
    "studentQuizHistoryLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm",
    ),
    "studentQuizHistoryLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải thêm được. Chạm để thử lại",
    ),
    "studentQuizHistoryMinutes": m449,
    "studentQuizHistoryPassed": MessageLookupByLibrary.simpleMessage("Đạt"),
    "studentQuizHistoryRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "studentQuizHistorySeconds": m450,
    "studentQuizHistoryStandalone": MessageLookupByLibrary.simpleMessage(
      "Quiz độc lập",
    ),
    "studentQuizHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch sử làm quiz",
    ),
    "studentQuizHistoryToday": m451,
    "studentQuizKeepWorking": MessageLookupByLibrary.simpleMessage("Làm tiếp"),
    "studentQuizLegendAnswered": MessageLookupByLibrary.simpleMessage("Đã làm"),
    "studentQuizLegendCurrent": MessageLookupByLibrary.simpleMessage(
      "Đang làm",
    ),
    "studentQuizLegendFlagged": m452,
    "studentQuizLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải bài kiểm tra. Vui lòng thử lại.",
    ),
    "studentQuizLockedByContest": MessageLookupByLibrary.simpleMessage(
      "Bài kiểm tra này đang được dùng cho một cuộc thi. Hãy làm bài trong mục Cuộc thi.",
    ),
    "studentQuizMarkReview": MessageLookupByLibrary.simpleMessage("Xem lại"),
    "studentQuizMaxAttempts": MessageLookupByLibrary.simpleMessage(
      "Bạn đã hết lượt làm bài kiểm tra này",
    ),
    "studentQuizMetricAccuracy": MessageLookupByLibrary.simpleMessage(
      "Độ chính xác",
    ),
    "studentQuizMetricCorrectPercent": m453,
    "studentQuizMetricReward": MessageLookupByLibrary.simpleMessage(
      "Phần thưởng",
    ),
    "studentQuizMetricSpeed": MessageLookupByLibrary.simpleMessage("Tốc độ"),
    "studentQuizMetricStreak": m454,
    "studentQuizMetricTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "studentQuizMetricTimeLimit": m455,
    "studentQuizModeContest": MessageLookupByLibrary.simpleMessage("Cuộc thi"),
    "studentQuizModeOfficial": MessageLookupByLibrary.simpleMessage(
      "Chính thức",
    ),
    "studentQuizModeOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "studentQuizModePractice": MessageLookupByLibrary.simpleMessage(
      "Luyện tập",
    ),
    "studentQuizMultiSelectBadge": MessageLookupByLibrary.simpleMessage(
      "Chọn nhiều đáp án",
    ),
    "studentQuizMultiSelectHint": MessageLookupByLibrary.simpleMessage(
      "Có thể chọn nhiều hơn một đáp án đúng",
    ),
    "studentQuizMultiSelectNote": MessageLookupByLibrary.simpleMessage(
      "• Câu hỏi chọn nhiều hơn một đáp án",
    ),
    "studentQuizMultiSelectTag": MessageLookupByLibrary.simpleMessage(
      "Chọn nhiều",
    ),
    "studentQuizNextLocked": MessageLookupByLibrary.simpleMessage(
      "Bài kế tiếp tạm khoá (cần đạt ≥ 70%)",
    ),
    "studentQuizNextLockedDesc": m456,
    "studentQuizNextUnlocked": MessageLookupByLibrary.simpleMessage(
      "Bài học kế tiếp đã được mở khóa",
    ),
    "studentQuizNextUnlockedDesc": MessageLookupByLibrary.simpleMessage(
      "Sẵn sàng tiến tới bài học tiếp theo trong lộ trình",
    ),
    "studentQuizNoQuestions": MessageLookupByLibrary.simpleMessage(
      "Không có câu hỏi",
    ),
    "studentQuizNotAttempted": MessageLookupByLibrary.simpleMessage("Chưa làm"),
    "studentQuizNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy bài kiểm tra.",
    ),
    "studentQuizOutOfAttempts": MessageLookupByLibrary.simpleMessage(
      "Đã hết lượt làm bài",
    ),
    "studentQuizPaceCareful": MessageLookupByLibrary.simpleMessage("Cẩn trọng"),
    "studentQuizPaceDefault": MessageLookupByLibrary.simpleMessage("~20s/câu"),
    "studentQuizPaceFast": MessageLookupByLibrary.simpleMessage("Tốc độ nhanh"),
    "studentQuizPaceOk": MessageLookupByLibrary.simpleMessage("Nhịp độ ổn"),
    "studentQuizPacePerQuestion": m457,
    "studentQuizPaceStandard": MessageLookupByLibrary.simpleMessage(
      "Nhịp độ chuẩn",
    ),
    "studentQuizPaletteButton": MessageLookupByLibrary.simpleMessage("Ma trận"),
    "studentQuizPaletteTitle": m458,
    "studentQuizPassRate": m459,
    "studentQuizProgressLabel": m460,
    "studentQuizQuestionCount": m461,
    "studentQuizQuestionIndex": m462,
    "studentQuizQuestionOf": m463,
    "studentQuizQuestionPalette": MessageLookupByLibrary.simpleMessage(
      "Ma trận câu hỏi",
    ),
    "studentQuizResultAnalysisLabel": MessageLookupByLibrary.simpleMessage(
      "Phân tích chi tiết bài làm",
    ),
    "studentQuizResultBackToLesson": MessageLookupByLibrary.simpleMessage(
      "Quay về bài học",
    ),
    "studentQuizResultEmptyAll": MessageLookupByLibrary.simpleMessage(
      "Không có câu hỏi nào trong danh sách",
    ),
    "studentQuizResultEmptyCorrect": MessageLookupByLibrary.simpleMessage(
      "Không có câu hỏi nào đúng",
    ),
    "studentQuizResultEmptyWrong": MessageLookupByLibrary.simpleMessage(
      "Bạn không làm sai câu nào.",
    ),
    "studentQuizResultRetake": MessageLookupByLibrary.simpleMessage(
      "Làm lại bài kiểm tra",
    ),
    "studentQuizResultReviewError": MessageLookupByLibrary.simpleMessage(
      "Đã có lỗi xảy ra khi tải bài làm",
    ),
    "studentQuizResultReviewLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải chi tiết bài làm",
    ),
    "studentQuizResultShareSnack": MessageLookupByLibrary.simpleMessage(
      "Đã tạo bản chụp bảng điểm học thuật để chia sẻ!",
    ),
    "studentQuizResultShareTooltip": MessageLookupByLibrary.simpleMessage(
      "Khoe thành tích",
    ),
    "studentQuizResultTitle": MessageLookupByLibrary.simpleMessage(
      "Kết quả bài kiểm tra",
    ),
    "studentQuizReviewCorrect": MessageLookupByLibrary.simpleMessage(
      "Chính xác",
    ),
    "studentQuizReviewCorrectAnswer": MessageLookupByLibrary.simpleMessage(
      "Đáp án đúng",
    ),
    "studentQuizReviewCorrectNotChosen": MessageLookupByLibrary.simpleMessage(
      "Đáp án đúng (Chưa chọn)",
    ),
    "studentQuizReviewExplanation": MessageLookupByLibrary.simpleMessage(
      "Giải thích kiến thức",
    ),
    "studentQuizReviewIncorrect": MessageLookupByLibrary.simpleMessage(
      "Chưa chính xác",
    ),
    "studentQuizReviewYouChose": MessageLookupByLibrary.simpleMessage(
      "(Bạn đã chọn)",
    ),
    "studentQuizReviewYouChoseCorrect": MessageLookupByLibrary.simpleMessage(
      "Bạn đã chọn đúng",
    ),
    "studentQuizScore": m464,
    "studentQuizScoreLabel": MessageLookupByLibrary.simpleMessage("Điểm số"),
    "studentQuizScoreUnsynced": m465,
    "studentQuizSkip": MessageLookupByLibrary.simpleMessage("Bỏ qua"),
    "studentQuizStampMastery": MessageLookupByLibrary.simpleMessage("Xuất sắc"),
    "studentQuizStampNeedsWork": MessageLookupByLibrary.simpleMessage(
      "Cần ôn thêm",
    ),
    "studentQuizStampPassed": MessageLookupByLibrary.simpleMessage(
      "Đạt yêu cầu",
    ),
    "studentQuizStatusFailed": MessageLookupByLibrary.simpleMessage("Chưa đạt"),
    "studentQuizStatusNotSynced": MessageLookupByLibrary.simpleMessage(
      "Chưa đồng bộ",
    ),
    "studentQuizStatusPassed": MessageLookupByLibrary.simpleMessage("Đạt"),
    "studentQuizStatusPractice": MessageLookupByLibrary.simpleMessage(
      "Luyện tập",
    ),
    "studentQuizSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể nộp bài. Vui lòng thử lại.",
    ),
    "studentQuizSubmitForbidden": MessageLookupByLibrary.simpleMessage(
      "Không thể nộp bài: bạn chưa ghi danh hoặc bài kiểm tra đã bị khóa.",
    ),
    "studentQuizSubmitNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy lượt làm bài để nộp. Vui lòng làm lại bài kiểm tra.",
    ),
    "studentQuizSubmitNow": MessageLookupByLibrary.simpleMessage(
      "Nộp bài ngay",
    ),
    "studentQuizSubmitQuizNow": MessageLookupByLibrary.simpleMessage(
      "Nộp bài kiểm tra ngay",
    ),
    "studentQuizSubmitWithUnanswered": m466,
    "studentQuizSyncWarning": MessageLookupByLibrary.simpleMessage(
      "Không tải được kết quả từ máy chủ. Điểm hiển thị (nếu có) là bản lưu trên máy, chưa được tính hoàn thành.",
    ),
    "studentReportAction": MessageLookupByLibrary.simpleMessage("Báo cáo"),
    "studentReportAdminReply": MessageLookupByLibrary.simpleMessage(
      "Phản hồi của quản trị",
    ),
    "studentReportDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Không bắt buộc",
    ),
    "studentReportDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Mô tả thêm",
    ),
    "studentReportDescriptionShort": MessageLookupByLibrary.simpleMessage(
      "Mô tả",
    ),
    "studentReportDetailTitle": MessageLookupByLibrary.simpleMessage("Báo cáo"),
    "studentReportDuplicate": MessageLookupByLibrary.simpleMessage(
      "Bạn đã báo cáo nội dung này. Xem tiến độ ở Cài đặt → Báo cáo của tôi.",
    ),
    "studentReportFailed": MessageLookupByLibrary.simpleMessage(
      "Không gửi được báo cáo",
    ),
    "studentReportHandledOn": m467,
    "studentReportReasonCopyright": MessageLookupByLibrary.simpleMessage(
      "Vi phạm bản quyền",
    ),
    "studentReportReasonHarassment": MessageLookupByLibrary.simpleMessage(
      "Quấy rối, xúc phạm",
    ),
    "studentReportReasonInappropriate": MessageLookupByLibrary.simpleMessage(
      "Nội dung không phù hợp",
    ),
    "studentReportReasonLabel": MessageLookupByLibrary.simpleMessage("Lý do"),
    "studentReportReasonOther": MessageLookupByLibrary.simpleMessage(
      "Lý do khác",
    ),
    "studentReportReasonSpam": MessageLookupByLibrary.simpleMessage(
      "Spam hoặc quảng cáo",
    ),
    "studentReportSent": MessageLookupByLibrary.simpleMessage("Đã gửi báo cáo"),
    "studentReportSentOn": m468,
    "studentReportStatusDismissed": MessageLookupByLibrary.simpleMessage(
      "Bỏ qua",
    ),
    "studentReportStatusPending": MessageLookupByLibrary.simpleMessage(
      "Chờ xem",
    ),
    "studentReportStatusResolved": MessageLookupByLibrary.simpleMessage(
      "Đã xử lý",
    ),
    "studentReportStatusReviewing": MessageLookupByLibrary.simpleMessage(
      "Đang xem",
    ),
    "studentReportStatusUnknown": MessageLookupByLibrary.simpleMessage(
      "Không rõ",
    ),
    "studentReportSubmit": MessageLookupByLibrary.simpleMessage("Gửi báo cáo"),
    "studentReportSubtitle": MessageLookupByLibrary.simpleMessage(
      "Quản trị viên sẽ xem xét, người bị báo cáo không biết bạn là ai.",
    ),
    "studentReportTitleCourse": MessageLookupByLibrary.simpleMessage(
      "Báo cáo khoá học",
    ),
    "studentReportTitleDiscussion": MessageLookupByLibrary.simpleMessage(
      "Báo cáo bài viết",
    ),
    "studentReportTitleReview": MessageLookupByLibrary.simpleMessage(
      "Báo cáo đánh giá",
    ),
    "studentReportTitleUser": MessageLookupByLibrary.simpleMessage(
      "Báo cáo người dùng",
    ),
    "studentReportTypeCourse": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "studentReportTypeDiscussion": MessageLookupByLibrary.simpleMessage(
      "Bài diễn đàn",
    ),
    "studentReportTypeReview": MessageLookupByLibrary.simpleMessage("Đánh giá"),
    "studentReportTypeUnknown": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "studentReportTypeUser": MessageLookupByLibrary.simpleMessage("Người dùng"),
    "studentReviewActionFailed": MessageLookupByLibrary.simpleMessage(
      "Không thực hiện được. Vui lòng thử lại.",
    ),
    "studentReviewAlreadyReviewed": MessageLookupByLibrary.simpleMessage(
      "Bạn đã đánh giá khoá học này rồi.",
    ),
    "studentReviewAnonymous": MessageLookupByLibrary.simpleMessage("Học viên"),
    "studentReviewCancel": MessageLookupByLibrary.simpleMessage("Huỷ"),
    "studentReviewCommentHint": MessageLookupByLibrary.simpleMessage(
      "Chia sẻ cảm nhận của bạn về khoá học (không bắt buộc)",
    ),
    "studentReviewCount": m469,
    "studentReviewCreated": MessageLookupByLibrary.simpleMessage(
      "Đã gửi đánh giá. Cảm ơn bạn!",
    ),
    "studentReviewDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "studentReviewDeleteConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "Đánh giá của bạn sẽ bị gỡ khỏi khoá học.",
    ),
    "studentReviewDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá đánh giá của bạn?",
    ),
    "studentReviewDeleted": MessageLookupByLibrary.simpleMessage(
      "Đã xoá đánh giá",
    ),
    "studentReviewEdit": MessageLookupByLibrary.simpleMessage("Sửa"),
    "studentReviewEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa đánh giá của bạn",
    ),
    "studentReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "Khoá học chưa có đánh giá nào.",
    ),
    "studentReviewEnrollToWrite": MessageLookupByLibrary.simpleMessage(
      "Ghi danh khoá học để viết đánh giá.",
    ),
    "studentReviewHelpful": m470,
    "studentReviewLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được đánh giá.",
    ),
    "studentReviewLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm đánh giá",
    ),
    "studentReviewNeedEnrollment": MessageLookupByLibrary.simpleMessage(
      "Bạn cần ghi danh khoá học này mới đánh giá được.",
    ),
    "studentReviewNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Chỉ học viên đã ghi danh (không phải giảng viên của khoá) mới đánh giá được.",
    ),
    "studentReviewNotFound": MessageLookupByLibrary.simpleMessage(
      "Đánh giá này không còn tồn tại.",
    ),
    "studentReviewOwnCourse": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể đánh giá khoá học của chính mình.",
    ),
    "studentReviewRatingRequired": MessageLookupByLibrary.simpleMessage(
      "Chọn số sao để gửi đánh giá.",
    ),
    "studentReviewStarLabel": m471,
    "studentReviewSubmit": MessageLookupByLibrary.simpleMessage("Gửi đánh giá"),
    "studentReviewUpdate": MessageLookupByLibrary.simpleMessage(
      "Cập nhật đánh giá",
    ),
    "studentReviewUpdated": MessageLookupByLibrary.simpleMessage(
      "Đã cập nhật đánh giá",
    ),
    "studentReviewWriteTitle": MessageLookupByLibrary.simpleMessage(
      "Viết đánh giá của bạn",
    ),
    "studentReviewYourReview": MessageLookupByLibrary.simpleMessage(
      "Đánh giá của bạn",
    ),
    "studentScheduleActivityCount": m472,
    "studentScheduleCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "Thời khóa biểu",
    ),
    "studentScheduleClassCourseNotEnrolled":
        MessageLookupByLibrary.simpleMessage(
          "Bạn chưa được ghi danh vào khóa học của lớp này",
        ),
    "studentScheduleClassCourseNotFound": MessageLookupByLibrary.simpleMessage(
      "Khóa học của lớp này hiện không còn khả dụng",
    ),
    "studentScheduleDayTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch trong ngày",
    ),
    "studentScheduleFreeDaySubtitle": MessageLookupByLibrary.simpleMessage(
      "Hôm nay bạn không có lịch học. Hãy tự ôn tập hoặc nghỉ ngơi nhé!",
    ),
    "studentScheduleFreeDayTitle": MessageLookupByLibrary.simpleMessage(
      "Không có ca học nào",
    ),
    "studentScheduleLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải lịch học",
    ),
    "studentScheduleMonthEventDays": m473,
    "studentScheduleMonthYear": m474,
    "studentScheduleSelfStudyOnline": MessageLookupByLibrary.simpleMessage(
      "Tự học trực tuyến",
    ),
    "studentScheduleStripDayActivities": MessageLookupByLibrary.simpleMessage(
      "hoạt động trong ngày",
    ),
    "studentScheduleStripEventDays": MessageLookupByLibrary.simpleMessage(
      "ngày có lịch học",
    ),
    "studentScheduleStripMonth": MessageLookupByLibrary.simpleMessage("Tháng"),
    "studentScheduleTeacherShort": m475,
    "studentScheduleTitle": MessageLookupByLibrary.simpleMessage("Lịch học"),
    "studentScheduleTodayBadge": MessageLookupByLibrary.simpleMessage(
      "Hôm nay",
    ),
    "studentScheduleTypeDeadline": MessageLookupByLibrary.simpleMessage(
      "Hạn nộp",
    ),
    "studentScheduleTypeLive": MessageLookupByLibrary.simpleMessage(
      "Trực tuyến",
    ),
    "studentScheduleTypeQuiz": MessageLookupByLibrary.simpleMessage("Kiểm tra"),
    "studentScheduleTypeVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "studentSearchAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "studentSearchClearAll": MessageLookupByLibrary.simpleMessage("Xóa tất cả"),
    "studentSearchCourse": MessageLookupByLibrary.simpleMessage("Khóa học"),
    "studentSearchDiscoverReason": MessageLookupByLibrary.simpleMessage(
      "Khám phá khóa học này",
    ),
    "studentSearchEmptyQuery": m476,
    "studentSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm kiếm khóa học, bài học...",
    ),
    "studentSearchHistoryReason": MessageLookupByLibrary.simpleMessage(
      "Liên quan đến tìm kiếm của bạn",
    ),
    "studentSearchInCourse": m477,
    "studentSearchKeywordInvalid": MessageLookupByLibrary.simpleMessage(
      "Từ khoá phải dài từ 1 đến 100 ký tự.",
    ),
    "studentSearchLearningReason": MessageLookupByLibrary.simpleMessage(
      "Liên quan đến khóa học đang học",
    ),
    "studentSearchLesson": MessageLookupByLibrary.simpleMessage("Bài học"),
    "studentSearchLessons": m478,
    "studentSearchLoadMore": MessageLookupByLibrary.simpleMessage(
      "Xem thêm kết quả",
    ),
    "studentSearchNoRecommendations": MessageLookupByLibrary.simpleMessage(
      "Chưa có gợi ý khóa học",
    ),
    "studentSearchNoResults": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy kết quả",
    ),
    "studentSearchPartialFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được một phần kết quả.",
    ),
    "studentSearchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Cá nhân hóa",
    ),
    "studentSearchQuiz": MessageLookupByLibrary.simpleMessage("Trắc nghiệm"),
    "studentSearchQuizInLesson": m479,
    "studentSearchRatingReason": m480,
    "studentSearchRecent": MessageLookupByLibrary.simpleMessage(
      "Tìm kiếm gần đây",
    ),
    "studentSearchRecommended": MessageLookupByLibrary.simpleMessage(
      "Gợi ý riêng cho bạn",
    ),
    "studentSearchResultCount": m481,
    "studentSearchSeeAllLessons": m482,
    "studentSearchSeeAllQuizzes": m483,
    "studentSearchTrendingTitle": MessageLookupByLibrary.simpleMessage(
      "Xu hướng tìm kiếm",
    ),
    "studentSectionSummary": m484,
    "studentSectionTitle": m485,
    "studentSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
    ),
    "studentSessionNumber": m486,
    "studentStreakBalance": MessageLookupByLibrary.simpleMessage("Số dư"),
    "studentStreakBought": MessageLookupByLibrary.simpleMessage(
      "Đã mua 1 lượt đóng băng",
    ),
    "studentStreakBuy": m487,
    "studentStreakDaysUnit": MessageLookupByLibrary.simpleMessage("ngày"),
    "studentStreakFreezeHint": MessageLookupByLibrary.simpleMessage(
      "Lượt đóng băng giữ chuỗi khi bạn nghỉ một ngày.",
    ),
    "studentStreakFreezes": MessageLookupByLibrary.simpleMessage(
      "Lượt đóng băng",
    ),
    "studentStreakLongest": m488,
    "studentStreakOpen": MessageLookupByLibrary.simpleMessage(
      "Mở chuỗi ngày học",
    ),
    "studentStreakPrice": MessageLookupByLibrary.simpleMessage("Giá 1 lượt"),
    "studentStreakPurchasePending": MessageLookupByLibrary.simpleMessage(
      "Lượt mua trước đang xử lý. Thử lại sau ít phút.",
    ),
    "studentStreakTitle": MessageLookupByLibrary.simpleMessage(
      "Chuỗi ngày học",
    ),
    "studentTopBarMenuTooltip": MessageLookupByLibrary.simpleMessage("Menu"),
    "studentViewPublicProfile": MessageLookupByLibrary.simpleMessage(
      "Xem hồ sơ công khai",
    ),
    "studentViewPublicProfileHint": MessageLookupByLibrary.simpleMessage(
      "Xem người khác thấy gì về bạn",
    ),
    "studentVoucherActive": MessageLookupByLibrary.simpleMessage(
      "Có thể sử dụng",
    ),
    "studentVoucherCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép mã",
    ),
    "studentVoucherCopy": MessageLookupByLibrary.simpleMessage("Sao chép mã"),
    "studentVoucherCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa sao chép được. Hãy chọn mã để sao chép thủ công.",
    ),
    "studentVoucherDiscount": m489,
    "studentVoucherEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có voucher",
    ),
    "studentVoucherExpired": MessageLookupByLibrary.simpleMessage("Hết hạn"),
    "studentVoucherExpiry": m490,
    "studentVoucherHubActionFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa cập nhật được voucher. Thử lại nhé.",
    ),
    "studentVoucherHubAnyOrder": MessageLookupByLibrary.simpleMessage(
      "Mọi đơn",
    ),
    "studentVoucherHubEnds": m491,
    "studentVoucherHubFirstOrder": MessageLookupByLibrary.simpleMessage(
      "Đơn đầu tiên",
    ),
    "studentVoucherHubLeft": m492,
    "studentVoucherHubLoadError": MessageLookupByLibrary.simpleMessage(
      "Không tải được voucher",
    ),
    "studentVoucherHubMax": m493,
    "studentVoucherHubMinOrder": m494,
    "studentVoucherHubNotRemovable": MessageLookupByLibrary.simpleMessage(
      "Voucher được cấp riêng cho bạn nên không bỏ lưu được.",
    ),
    "studentVoucherHubOff": MessageLookupByLibrary.simpleMessage("giảm"),
    "studentVoucherHubPointsUnit": MessageLookupByLibrary.simpleMessage("điểm"),
    "studentVoucherHubPublic": MessageLookupByLibrary.simpleMessage(
      "Công khai",
    ),
    "studentVoucherHubPublicEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có voucher công khai",
    ),
    "studentVoucherHubRemoved": MessageLookupByLibrary.simpleMessage(
      "Voucher không còn tồn tại",
    ),
    "studentVoucherHubSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "studentVoucherHubSaved": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "studentVoucherHubSavedChip": MessageLookupByLibrary.simpleMessage(
      "Đã lưu",
    ),
    "studentVoucherHubSavedCount": m495,
    "studentVoucherHubSavedDone": MessageLookupByLibrary.simpleMessage(
      "Đã lưu voucher",
    ),
    "studentVoucherHubSavedEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa lưu voucher nào",
    ),
    "studentVoucherHubSavedEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Lưu voucher ở tab Công khai để dùng khi mua.",
    ),
    "studentVoucherHubTitle": MessageLookupByLibrary.simpleMessage("Voucher"),
    "studentVoucherHubUnsaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Bỏ lưu",
    ),
    "studentVoucherHubUnsavedDone": MessageLookupByLibrary.simpleMessage(
      "Đã bỏ lưu voucher",
    ),
    "studentVoucherHubUse": MessageLookupByLibrary.simpleMessage("Dùng ngay"),
    "studentVoucherInactive": MessageLookupByLibrary.simpleMessage(
      "Không hoạt động",
    ),
    "studentVoucherNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa có thông tin giảm giá",
    ),
    "studentVoucherNoExpiry": MessageLookupByLibrary.simpleMessage(
      "Không có hạn dùng",
    ),
    "studentVoucherPoints": m496,
    "studentVoucherTitle": MessageLookupByLibrary.simpleMessage(
      "Voucher của tôi",
    ),
    "studentVoucherUnavailable": MessageLookupByLibrary.simpleMessage(
      "Hiện chưa dùng được",
    ),
    "studentVoucherUsageNote": MessageLookupByLibrary.simpleMessage(
      "Chưa có lịch sử sử dụng cá nhân. Máy chủ kiểm tra điều kiện sử dụng.",
    ),
    "studentVoucherWeb": MessageLookupByLibrary.simpleMessage(
      "Dùng khi mua khoá học trên web.",
    ),
    "studentW1ArticleImage": MessageLookupByLibrary.simpleMessage("[Hình ảnh]"),
    "studentW1ArticleImageAlt": m497,
    "studentW1ContinueCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "Đã hoàn thành khóa học",
    ),
    "studentW1ContinueLessonMeta": m498,
    "studentW1LessonBookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Lưu khóa học",
    ),
    "studentW1LessonHeaderTitle": m499,
    "studentW1LessonUnbookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Bỏ lưu khóa học",
    ),
    "studentW2AcademicJourneyLabel": MessageLookupByLibrary.simpleMessage(
      "Hành trình học thuật",
    ),
    "studentW2AcademicShort1": MessageLookupByLibrary.simpleMessage("Tân khoa"),
    "studentW2AcademicShort2": MessageLookupByLibrary.simpleMessage(
      "Tinh thông",
    ),
    "studentW2AcademicShort3": MessageLookupByLibrary.simpleMessage("Tiến bộ"),
    "studentW2AcademicShort4": MessageLookupByLibrary.simpleMessage(
      "Vững vàng",
    ),
    "studentW2AcademicShort5": MessageLookupByLibrary.simpleMessage("Tinh hoa"),
    "studentW2AcademicShort6": MessageLookupByLibrary.simpleMessage("Danh dự"),
    "studentW2AcademicShort7": MessageLookupByLibrary.simpleMessage("Uyên bác"),
    "studentW2AcademicShort8": MessageLookupByLibrary.simpleMessage("Học sĩ"),
    "studentW2AcademicTitle1": MessageLookupByLibrary.simpleMessage(
      "Tân khoa nhập môn",
    ),
    "studentW2AcademicTitle2": MessageLookupByLibrary.simpleMessage(
      "Tân khoa tinh thông",
    ),
    "studentW2AcademicTitle3": MessageLookupByLibrary.simpleMessage(
      "Học giả tiến bộ",
    ),
    "studentW2AcademicTitle4": MessageLookupByLibrary.simpleMessage(
      "Học giả vững vàng",
    ),
    "studentW2AcademicTitle5": MessageLookupByLibrary.simpleMessage(
      "Học giả tinh hoa",
    ),
    "studentW2AcademicTitle6": MessageLookupByLibrary.simpleMessage(
      "Học viện danh dự",
    ),
    "studentW2AcademicTitle7": MessageLookupByLibrary.simpleMessage(
      "Học sĩ uyên bác",
    ),
    "studentW2AcademicTitle8": MessageLookupByLibrary.simpleMessage(
      "Học sĩ tinh thông",
    ),
    "studentW2AcademicTitle9": MessageLookupByLibrary.simpleMessage(
      "Đại học sĩ ForteX",
    ),
    "studentW2AchievementHeaderLabel": MessageLookupByLibrary.simpleMessage(
      "Bảng vàng thành tích",
    ),
    "studentW2AchievementHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Thành tích & Điểm thưởng",
    ),
    "studentW2AchievementLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không thể tải thành tích",
    ),
    "studentW2AppVersion": m500,
    "studentW2BadgeCategoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có huy hiệu nào trong danh mục này",
    ),
    "studentW2BadgeEarned": MessageLookupByLibrary.simpleMessage("Đã đạt"),
    "studentW2BadgeLocked": MessageLookupByLibrary.simpleMessage(
      "Chưa mở khóa",
    ),
    "studentW2BadgeNoDescription": MessageLookupByLibrary.simpleMessage(
      "Chưa có mô tả",
    ),
    "studentW2BadgePillFeat": MessageLookupByLibrary.simpleMessage("Kỳ tích"),
    "studentW2BadgePillHabit": MessageLookupByLibrary.simpleMessage(
      "Thói quen",
    ),
    "studentW2BadgePillLearning": MessageLookupByLibrary.simpleMessage(
      "Học tập",
    ),
    "studentW2BadgesUnlocked": m501,
    "studentW2CertificateCodeCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép mã chứng chỉ",
    ),
    "studentW2CertificateLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Đã sao chép liên kết xác thực chứng chỉ",
    ),
    "studentW2CertificateOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được liên kết",
    ),
    "studentW2CopyCertificateCode": MessageLookupByLibrary.simpleMessage(
      "Sao chép mã chứng chỉ",
    ),
    "studentW2CopyFailed": MessageLookupByLibrary.simpleMessage(
      "Không sao chép được, vui lòng thử lại",
    ),
    "studentW2HallOfFameLabel": MessageLookupByLibrary.simpleMessage(
      "Phòng truyền thống",
    ),
    "studentW2HallOfFameTitle": MessageLookupByLibrary.simpleMessage(
      "Bảng vinh danh",
    ),
    "studentW2InProgress": MessageLookupByLibrary.simpleMessage("Đang diễn ra"),
    "studentW2LevelRoadmapTitle": MessageLookupByLibrary.simpleMessage(
      "Lộ trình cấp độ",
    ),
    "studentW2PercentComplete": m502,
    "studentW2RecentBadgesEmptyHint": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành bài học để rinh về huy hiệu đầu tiên!",
    ),
    "studentW2RecentBadgesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa mở khóa huy hiệu nào",
    ),
    "studentW2TierBronze": MessageLookupByLibrary.simpleMessage("Hạng đồng"),
    "studentW2TierGold": MessageLookupByLibrary.simpleMessage("Hạng vàng"),
    "studentW2TierPlatinum": MessageLookupByLibrary.simpleMessage(
      "Hạng bạch kim",
    ),
    "studentW2TierSilver": MessageLookupByLibrary.simpleMessage("Hạng bạc"),
    "studentWeekdayFriday": MessageLookupByLibrary.simpleMessage("Thứ Sáu"),
    "studentWeekdayMonday": MessageLookupByLibrary.simpleMessage("Thứ Hai"),
    "studentWeekdaySaturday": MessageLookupByLibrary.simpleMessage("Thứ Bảy"),
    "studentWeekdaySunday": MessageLookupByLibrary.simpleMessage("Chủ Nhật"),
    "studentWeekdayThursday": MessageLookupByLibrary.simpleMessage("Thứ Năm"),
    "studentWeekdayTuesday": MessageLookupByLibrary.simpleMessage("Thứ Ba"),
    "studentWeekdayWednesday": MessageLookupByLibrary.simpleMessage("Thứ Tư"),
    "studentWishlistCourseUnavailable": MessageLookupByLibrary.simpleMessage(
      "Khóa học không còn khả dụng để lưu.",
    ),
    "studentWishlistNetworkError": MessageLookupByLibrary.simpleMessage(
      "Không có kết nối mạng. Vui lòng thử lại.",
    ),
    "studentWishlistUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Không cập nhật được danh sách lưu. Vui lòng thử lại.",
    ),
    "students": MessageLookupByLibrary.simpleMessage("Học viên"),
    "studyHours": MessageLookupByLibrary.simpleMessage("Giờ học"),
    "studying": MessageLookupByLibrary.simpleMessage("Đang học"),
    "subscription": MessageLookupByLibrary.simpleMessage("Gói đăng ký"),
    "swipeToChangeProfile": MessageLookupByLibrary.simpleMessage(
      "Lướt để đổi hồ sơ",
    ),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Chuyển hồ sơ"),
    "switchRole": MessageLookupByLibrary.simpleMessage("Chuyển đổi vai trò"),
    "systemProfile": MessageLookupByLibrary.simpleMessage("Hồ sơ hệ thống"),
    "tabAchievements": MessageLookupByLibrary.simpleMessage("Thành tích"),
    "tabChildren": MessageLookupByLibrary.simpleMessage("Con em"),
    "tabNotifications": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "tabOverview": MessageLookupByLibrary.simpleMessage("Tổng quan"),
    "takePhoto": MessageLookupByLibrary.simpleMessage("Chụp ảnh"),
    "tapToSelect": MessageLookupByLibrary.simpleMessage("Nhấn để chọn"),
    "teacherAbsenceAllClasses": MessageLookupByLibrary.simpleMessage(
      "Tất cả lớp",
    ),
    "teacherAbsenceApprove": MessageLookupByLibrary.simpleMessage("Duyệt"),
    "teacherAbsenceApproveMessage": m503,
    "teacherAbsenceApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Duyệt đơn?",
    ),
    "teacherAbsenceApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt đơn",
    ),
    "teacherAbsenceEmptyDone": MessageLookupByLibrary.simpleMessage(
      "Chưa có đơn đã xử lý",
    ),
    "teacherAbsenceEmptyPending": MessageLookupByLibrary.simpleMessage(
      "Không có đơn chờ duyệt",
    ),
    "teacherAbsenceNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Ghi chú (tuỳ chọn)",
    ),
    "teacherAbsenceParent": MessageLookupByLibrary.simpleMessage("Phụ huynh"),
    "teacherAbsenceReason": MessageLookupByLibrary.simpleMessage("Lý do"),
    "teacherAbsenceReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherAbsenceRejectMessage": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh sẽ thấy lý do.",
    ),
    "teacherAbsenceRejectReason": MessageLookupByLibrary.simpleMessage(
      "Lý do từ chối",
    ),
    "teacherAbsenceRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Từ chối đơn?",
    ),
    "teacherAbsenceRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối đơn",
    ),
    "teacherAbsenceSentAt": MessageLookupByLibrary.simpleMessage("Gửi lúc"),
    "teacherAbsenceSession": MessageLookupByLibrary.simpleMessage("Buổi"),
    "teacherAbsenceTabDone": MessageLookupByLibrary.simpleMessage("Đã xử lý"),
    "teacherAbsenceTabPending": MessageLookupByLibrary.simpleMessage(
      "Chờ duyệt",
    ),
    "teacherAbsenceTitle": MessageLookupByLibrary.simpleMessage("Đơn xin vắng"),
    "teacherAbsenceYourNote": MessageLookupByLibrary.simpleMessage(
      "Ghi chú của bạn",
    ),
    "teacherAccountEarnings": MessageLookupByLibrary.simpleMessage("Thu nhập"),
    "teacherAccountProfessional": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ giảng dạy",
    ),
    "teacherAccountPublicProfile": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ công khai",
    ),
    "teacherAccountPublicProfileSub": MessageLookupByLibrary.simpleMessage(
      "Học sinh thấy gì",
    ),
    "teacherAccountTeaching": MessageLookupByLibrary.simpleMessage("Giảng dạy"),
    "teacherAdvancedContestsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tạo cuộc thi từ bộ câu hỏi và gửi duyệt",
    ),
    "teacherAdvancedContestsTitle": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi của tôi",
    ),
    "teacherAdvancedDiscussionsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi và trao đổi học tập",
    ),
    "teacherAdvancedDiscussionsTitle": MessageLookupByLibrary.simpleMessage(
      "Thảo luận & hỏi đáp",
    ),
    "teacherAdvancedIntro": MessageLookupByLibrary.simpleMessage(
      "Chọn công cụ cho buổi dạy và nội dung của bạn.",
    ),
    "teacherAdvancedIntroClass": MessageLookupByLibrary.simpleMessage(
      "Công cụ dành cho lớp đang xem.",
    ),
    "teacherAdvancedLiveSubtitle": MessageLookupByLibrary.simpleMessage(
      "Lịch phát trực tiếp và phòng học",
    ),
    "teacherAdvancedLiveTitle": MessageLookupByLibrary.simpleMessage(
      "Phòng học trực tuyến",
    ),
    "teacherAdvancedMaterialsSection": MessageLookupByLibrary.simpleMessage(
      "Học liệu cá nhân",
    ),
    "teacherAdvancedMessagesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Trao đổi với học viên",
    ),
    "teacherAdvancedMessagesTitle": MessageLookupByLibrary.simpleMessage(
      "Tin nhắn",
    ),
    "teacherAdvancedTeachingSection": MessageLookupByLibrary.simpleMessage(
      "Dạy học và trao đổi",
    ),
    "teacherAdvancedTitle": MessageLookupByLibrary.simpleMessage(
      "Công cụ giảng dạy",
    ),
    "teacherAdvancedVideoSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tải video và tiếp tục phiên dang dở",
    ),
    "teacherAdvancedVideoTitle": MessageLookupByLibrary.simpleMessage(
      "Video bài giảng",
    ),
    "teacherAiApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Duyệt đơn xin nghỉ",
    ),
    "teacherAiCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ buổi học?",
    ),
    "teacherAiCancelledToast": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ buổi học",
    ),
    "teacherAiEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Xem lớp, lịch dạy, bài tập, đơn nghỉ và gợi ý việc cần làm. Trợ lý chỉ đề xuất, bạn bấm xác nhận mới thực hiện.",
    ),
    "teacherAiEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Trợ lý giảng dạy",
    ),
    "teacherAiEntrySubtitle": MessageLookupByLibrary.simpleMessage(
      "Học viên cần chú ý, đơn nghỉ, bài chưa nộp",
    ),
    "teacherAiEntryTitle": MessageLookupByLibrary.simpleMessage(
      "Hỏi trợ lý về lớp này",
    ),
    "teacherAiExtendConfirm": MessageLookupByLibrary.simpleMessage("Dời hạn"),
    "teacherAiExtendNewDeadline": MessageLookupByLibrary.simpleMessage(
      "Hạn mới",
    ),
    "teacherAiExtendPast": MessageLookupByLibrary.simpleMessage(
      "Hạn mới phải ở tương lai",
    ),
    "teacherAiExtendTitle": MessageLookupByLibrary.simpleMessage(
      "Dời hạn nộp bài",
    ),
    "teacherAiExtendedToast": MessageLookupByLibrary.simpleMessage(
      "Đã dời hạn nộp bài",
    ),
    "teacherAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Hỏi về lớp, lịch dạy, bài tập…",
    ),
    "teacherAiOpen": MessageLookupByLibrary.simpleMessage("Hỏi trợ lý"),
    "teacherAiOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được nội dung này",
    ),
    "teacherAiRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Từ chối đơn xin nghỉ",
    ),
    "teacherAiRemoveClass": MessageLookupByLibrary.simpleMessage(
      "Bỏ lớp, hỏi chung",
    ),
    "teacherAiSendToParent": MessageLookupByLibrary.simpleMessage(
      "Gửi qua tin nhắn với phụ huynh",
    ),
    "teacherAiSendToStudent": MessageLookupByLibrary.simpleMessage(
      "Gửi qua tin nhắn với học viên",
    ),
    "teacherAiSentApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt đơn nghỉ",
    ),
    "teacherAiSentCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ buổi học",
    ),
    "teacherAiSentExtended": MessageLookupByLibrary.simpleMessage(
      "Đã dời hạn nộp",
    ),
    "teacherAiSentLeave": MessageLookupByLibrary.simpleMessage(
      "Đã gửi đơn xin nghỉ",
    ),
    "teacherAiSentRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối đơn nghỉ",
    ),
    "teacherAiSentRescheduled": MessageLookupByLibrary.simpleMessage(
      "Đã dời buổi học",
    ),
    "teacherAiSentSessionCreated": MessageLookupByLibrary.simpleMessage(
      "Đã tạo buổi học",
    ),
    "teacherAiSentStarted": MessageLookupByLibrary.simpleMessage(
      "Đã mở buổi Dạy ngay",
    ),
    "teacherAiSessionCreate": MessageLookupByLibrary.simpleMessage("Tạo buổi"),
    "teacherAiSessionCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Tạo buổi học",
    ),
    "teacherAiSessionCreatedToast": MessageLookupByLibrary.simpleMessage(
      "Đã tạo buổi học",
    ),
    "teacherAiSessionDate": MessageLookupByLibrary.simpleMessage("Ngày"),
    "teacherAiSessionFrom": MessageLookupByLibrary.simpleMessage("Từ"),
    "teacherAiSessionReschedule": MessageLookupByLibrary.simpleMessage(
      "Dời buổi",
    ),
    "teacherAiSessionRescheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Dời buổi học",
    ),
    "teacherAiSessionRescheduledToast": MessageLookupByLibrary.simpleMessage(
      "Đã dời buổi học",
    ),
    "teacherAiSessionTo": MessageLookupByLibrary.simpleMessage("Đến"),
    "teacherAiSessionTopic": MessageLookupByLibrary.simpleMessage("Chủ đề"),
    "teacherAiSuggestAbsences": MessageLookupByLibrary.simpleMessage(
      "Còn đơn xin nghỉ nào chờ duyệt?",
    ),
    "teacherAiSuggestDeadlines": MessageLookupByLibrary.simpleMessage(
      "Bài nào sắp hết hạn mà nhiều em chưa nộp?",
    ),
    "teacherAiSuggestStudents": MessageLookupByLibrary.simpleMessage(
      "Lớp nào có học viên đáng lo?",
    ),
    "teacherAiSuggestToday": MessageLookupByLibrary.simpleMessage(
      "Hôm nay tôi dạy những lớp nào?",
    ),
    "teacherAiThinking": MessageLookupByLibrary.simpleMessage(
      "Đang xem lớp và lịch dạy…",
    ),
    "teacherAiThisClass": MessageLookupByLibrary.simpleMessage("Lớp này"),
    "teacherAiTitle": MessageLookupByLibrary.simpleMessage("Trợ lý"),
    "teacherApplicantApprovedMessage": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ đã được duyệt. Cập nhật phiên đăng nhập để bắt đầu giảng dạy.",
    ),
    "teacherApplicantCertificate": m504,
    "teacherApplicantCertificateLabel": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ",
    ),
    "teacherApplicantCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra cập nhật",
    ),
    "teacherApplicantCompleteProfile": MessageLookupByLibrary.simpleMessage(
      "Hoàn thiện hồ sơ",
    ),
    "teacherApplicantCompleteTitle": MessageLookupByLibrary.simpleMessage(
      "Hoàn thiện hồ sơ giáo viên",
    ),
    "teacherApplicantDefaultMessage": MessageLookupByLibrary.simpleMessage(
      "Cung cấp chuyên môn, học vấn, kinh nghiệm và chứng chỉ để gửi xét duyệt.",
    ),
    "teacherApplicantEditProfile": MessageLookupByLibrary.simpleMessage(
      "Sửa hồ sơ",
    ),
    "teacherApplicantOtherRoles": MessageLookupByLibrary.simpleMessage(
      "Vai trò khác",
    ),
    "teacherApplicantPendingMessage": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ đang được xét duyệt. Bạn có thể xem thông tin đã gửi và kiểm tra cập nhật.",
    ),
    "teacherApplicantReasonTitle": MessageLookupByLibrary.simpleMessage(
      "Lý do",
    ),
    "teacherApplicantRejectedCanResubmit": MessageLookupByLibrary.simpleMessage(
      "Bổ sung thông tin theo phản hồi, lưu hồ sơ rồi nộp lại.",
    ),
    "teacherApplicantRejectedNoResubmit": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ đã hết lượt nộp lại. Bạn vẫn có thể xem thông tin và sử dụng vai trò khác.",
    ),
    "teacherApplicantRejectionReason": m505,
    "teacherApplicantResubmissionCount": m506,
    "teacherApplicantResubmit": MessageLookupByLibrary.simpleMessage(
      "Nộp lại hồ sơ",
    ),
    "teacherApplicantRoleNotReady": MessageLookupByLibrary.simpleMessage(
      "Quyền giáo viên chưa được cập nhật. Vui lòng thử lại hoặc đăng nhập lại.",
    ),
    "teacherApplicantSending": MessageLookupByLibrary.simpleMessage(
      "Đang gửi…",
    ),
    "teacherApplicantStartTeaching": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu giảng dạy",
    ),
    "teacherApplicantStatusNotSent": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi",
    ),
    "teacherApplicantTitle": MessageLookupByLibrary.simpleMessage(
      "Đăng ký giảng dạy",
    ),
    "teacherApplicantUpdating": MessageLookupByLibrary.simpleMessage(
      "Đang cập nhật…",
    ),
    "teacherApplicantYears": m507,
    "teacherArticleBold": MessageLookupByLibrary.simpleMessage("Đậm"),
    "teacherArticleBullets": MessageLookupByLibrary.simpleMessage("Danh sách"),
    "teacherArticleCode": MessageLookupByLibrary.simpleMessage("Khối code"),
    "teacherArticleCompose": MessageLookupByLibrary.simpleMessage("Soạn"),
    "teacherArticleEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có nội dung.",
    ),
    "teacherArticleHeading": MessageLookupByLibrary.simpleMessage("Tiêu đề"),
    "teacherArticleHelper": MessageLookupByLibrary.simpleMessage(
      "Chọn chữ rồi bấm nút định dạng",
    ),
    "teacherArticleImage": MessageLookupByLibrary.simpleMessage("Chèn ảnh"),
    "teacherArticleImageFailed": MessageLookupByLibrary.simpleMessage(
      "Không hiển thị được ảnh",
    ),
    "teacherArticleInsert": MessageLookupByLibrary.simpleMessage("Chèn"),
    "teacherArticleItalic": MessageLookupByLibrary.simpleMessage("Nghiêng"),
    "teacherArticleLink": MessageLookupByLibrary.simpleMessage("Chèn link"),
    "teacherArticleNumbers": MessageLookupByLibrary.simpleMessage(
      "Danh sách số",
    ),
    "teacherArticlePreview": MessageLookupByLibrary.simpleMessage("Xem trước"),
    "teacherArticlePreviewNote": MessageLookupByLibrary.simpleMessage(
      "Xem trước văn bản · định dạng HTML được giữ khi lưu",
    ),
    "teacherArticleUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập link http(s)",
    ),
    "teacherAssignmentAllow": MessageLookupByLibrary.simpleMessage("Cho phép"),
    "teacherAssignmentAllowLateInvalid": MessageLookupByLibrary.simpleMessage(
      "Cho nộp muộn nhận true hoặc false.",
    ),
    "teacherAssignmentAvgScore": MessageLookupByLibrary.simpleMessage(
      "điểm TB",
    ),
    "teacherAssignmentCreate": MessageLookupByLibrary.simpleMessage(
      "Tạo bài tập",
    ),
    "teacherAssignmentCreateInvalidTitle": MessageLookupByLibrary.simpleMessage(
      "Nhập tiêu đề ít nhất 3 ký tự và nội dung đề.",
    ),
    "teacherAssignmentDeadline": m508,
    "teacherAssignmentDeadlineAfterStart": MessageLookupByLibrary.simpleMessage(
      "Hạn nộp phải sau thời điểm bắt đầu.",
    ),
    "teacherAssignmentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết bài tập",
    ),
    "teacherAssignmentDisallow": MessageLookupByLibrary.simpleMessage(
      "Không cho phép",
    ),
    "teacherAssignmentDraft": MessageLookupByLibrary.simpleMessage("Bản nháp"),
    "teacherAssignmentEdit": MessageLookupByLibrary.simpleMessage("Sửa"),
    "teacherAssignmentEditInvalid": MessageLookupByLibrary.simpleMessage(
      "Điền đủ tiêu đề và nội dung.",
    ),
    "teacherAssignmentEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa nội dung bài tập",
    ),
    "teacherAssignmentEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài tập lập trình.",
    ),
    "teacherAssignmentFieldAllowLate": MessageLookupByLibrary.simpleMessage(
      "Cho nộp muộn",
    ),
    "teacherAssignmentFieldContent": MessageLookupByLibrary.simpleMessage(
      "Nội dung đề",
    ),
    "teacherAssignmentFieldDeadline": MessageLookupByLibrary.simpleMessage(
      "Hạn nộp",
    ),
    "teacherAssignmentFieldDifficulty": MessageLookupByLibrary.simpleMessage(
      "Độ khó",
    ),
    "teacherAssignmentFieldGracePeriod": MessageLookupByLibrary.simpleMessage(
      "Thời gian ân hạn (phút)",
    ),
    "teacherAssignmentFieldLanguages": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ (phân cách dấu phẩy)",
    ),
    "teacherAssignmentFieldLatePenalty": MessageLookupByLibrary.simpleMessage(
      "Trừ điểm muộn (%)",
    ),
    "teacherAssignmentFieldMaxLateDays": MessageLookupByLibrary.simpleMessage(
      "Số ngày nộp muộn tối đa",
    ),
    "teacherAssignmentFieldStart": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu",
    ),
    "teacherAssignmentFieldStarterCode": MessageLookupByLibrary.simpleMessage(
      "Code mẫu",
    ),
    "teacherAssignmentFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề",
    ),
    "teacherAssignmentFieldType": MessageLookupByLibrary.simpleMessage(
      "Loại bài tập",
    ),
    "teacherAssignmentInvalidDifficulty": MessageLookupByLibrary.simpleMessage(
      "Độ khó không hợp lệ.",
    ),
    "teacherAssignmentInvalidTimes": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn lại thời gian bắt đầu và hạn nộp.",
    ),
    "teacherAssignmentLanguage": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ",
    ),
    "teacherAssignmentLanguageRequired": MessageLookupByLibrary.simpleMessage(
      "Chọn ít nhất một ngôn ngữ.",
    ),
    "teacherAssignmentLanguages": m509,
    "teacherAssignmentLate": MessageLookupByLibrary.simpleMessage("Nộp muộn"),
    "teacherAssignmentLateSummary": m510,
    "teacherAssignmentLateValue": m511,
    "teacherAssignmentListTitle": MessageLookupByLibrary.simpleMessage(
      "Bài tập lập trình",
    ),
    "teacherAssignmentNewTitle": MessageLookupByLibrary.simpleMessage(
      "Bài tập lập trình mới",
    ),
    "teacherAssignmentNoDeadline": MessageLookupByLibrary.simpleMessage(
      "Chưa đặt hạn nộp",
    ),
    "teacherAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "chưa nộp",
    ),
    "teacherAssignmentNotSubmittedLabel": MessageLookupByLibrary.simpleMessage(
      "Chưa nộp",
    ),
    "teacherAssignmentPickDate": MessageLookupByLibrary.simpleMessage(
      "Chọn ngày",
    ),
    "teacherAssignmentPublish": MessageLookupByLibrary.simpleMessage("Công bố"),
    "teacherAssignmentPublishConfirm": MessageLookupByLibrary.simpleMessage(
      "Công bố bài tập cho học viên?",
    ),
    "teacherAssignmentPublished": MessageLookupByLibrary.simpleMessage(
      "Đã công bố",
    ),
    "teacherAssignmentPublishedToast": MessageLookupByLibrary.simpleMessage(
      "Đã công bố bài tập",
    ),
    "teacherAssignmentSaveDraft": MessageLookupByLibrary.simpleMessage(
      "Lưu nháp",
    ),
    "teacherAssignmentSaved": MessageLookupByLibrary.simpleMessage("Đã lưu"),
    "teacherAssignmentStartDate": MessageLookupByLibrary.simpleMessage(
      "Ngày bắt đầu",
    ),
    "teacherAssignmentStatement": MessageLookupByLibrary.simpleMessage(
      "Đề bài",
    ),
    "teacherAssignmentSubmissionList": MessageLookupByLibrary.simpleMessage(
      "Các lần nộp",
    ),
    "teacherAssignmentSubmissions": MessageLookupByLibrary.simpleMessage(
      "Bài nộp",
    ),
    "teacherAssignmentSubmissionsHint": MessageLookupByLibrary.simpleMessage(
      "Mỗi dòng là một lần nộp, không phải số học viên.",
    ),
    "teacherAssignmentSubmitted": MessageLookupByLibrary.simpleMessage(
      "đã nộp",
    ),
    "teacherAssignmentTestcases": MessageLookupByLibrary.simpleMessage(
      "Testcase",
    ),
    "teacherAssignmentTime": MessageLookupByLibrary.simpleMessage("Giờ"),
    "teacherAssignmentTypeHomework": MessageLookupByLibrary.simpleMessage(
      "Bài tập về nhà",
    ),
    "teacherAssignmentTypeProject": MessageLookupByLibrary.simpleMessage(
      "Dự án",
    ),
    "teacherAssignmentUnpublish": MessageLookupByLibrary.simpleMessage(
      "Thu hồi",
    ),
    "teacherAssignmentUnpublishAction": MessageLookupByLibrary.simpleMessage(
      "Thu hồi công bố",
    ),
    "teacherAssignmentUnpublishConfirm": MessageLookupByLibrary.simpleMessage(
      "Thu hồi công bố bài tập?",
    ),
    "teacherAssignmentUnpublishMessage": MessageLookupByLibrary.simpleMessage(
      "Học sinh sẽ không thấy bài này nữa. Bài đã nộp vẫn được giữ.",
    ),
    "teacherAssignmentViewSubmissions": m512,
    "teacherAssignmentsClosed": MessageLookupByLibrary.simpleMessage("Đã đóng"),
    "teacherAssignmentsDue": m513,
    "teacherAssignmentsOpen": MessageLookupByLibrary.simpleMessage("Đang mở"),
    "teacherAssignmentsPickClass": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp",
    ),
    "teacherAssignmentsTitle": MessageLookupByLibrary.simpleMessage("Bài tập"),
    "teacherAttAll": m514,
    "teacherAttAllPresent": MessageLookupByLibrary.simpleMessage(
      "Cả lớp có mặt",
    ),
    "teacherAttAllPresentDone": m515,
    "teacherAttAllPresentHint": MessageLookupByLibrary.simpleMessage(
      "Sau đó chạm học sinh vắng, muộn để đổi.",
    ),
    "teacherAttConflictLoad": MessageLookupByLibrary.simpleMessage(
      "Tải bản mới nhất",
    ),
    "teacherAttConflictMessage": MessageLookupByLibrary.simpleMessage(
      "Người khác vừa lưu buổi này. Tải bản mới nhất rồi sửa những em cần đổi.",
    ),
    "teacherAttConflictTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi đã được điểm danh",
    ),
    "teacherAttCountAbsent": m516,
    "teacherAttCountExcused": m517,
    "teacherAttCountLate": m518,
    "teacherAttCountPresent": m519,
    "teacherAttExceptions": m520,
    "teacherAttExcusedByRequest": MessageLookupByLibrary.simpleMessage(
      "Đơn xin vắng đã duyệt",
    ),
    "teacherAttFailedBanner": MessageLookupByLibrary.simpleMessage(
      "Gửi không được · dữ liệu vẫn giữ trên máy",
    ),
    "teacherAttLate": MessageLookupByLibrary.simpleMessage("Muộn"),
    "teacherAttLocalSaved": MessageLookupByLibrary.simpleMessage(
      "Đã lưu tạm trên máy",
    ),
    "teacherAttNoPermission": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ có quyền xem điểm danh của buổi này.",
    ),
    "teacherAttNoStudents": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có học sinh",
    ),
    "teacherAttNotStarted": m521,
    "teacherAttNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Ghi chú (tuỳ chọn)",
    ),
    "teacherAttOfflineBanner": MessageLookupByLibrary.simpleMessage(
      "Đang ngoại tuyến · vẫn chọn được, lưu trên máy",
    ),
    "teacherAttPendingBanner": MessageLookupByLibrary.simpleMessage(
      "Đã lưu tạm trên máy · tự gửi khi có mạng",
    ),
    "teacherAttPendingButton": MessageLookupByLibrary.simpleMessage("Chờ gửi…"),
    "teacherAttRemaining": m522,
    "teacherAttRetry": MessageLookupByLibrary.simpleMessage("Thử gửi lại"),
    "teacherAttRowHint": m523,
    "teacherAttSaveWhenOnline": MessageLookupByLibrary.simpleMessage(
      "Lưu khi có mạng",
    ),
    "teacherAttSearch": MessageLookupByLibrary.simpleMessage("Tìm học sinh"),
    "teacherAttSetAll": MessageLookupByLibrary.simpleMessage("Đặt cả lớp"),
    "teacherAttSetAllMessage": m524,
    "teacherAttStay": MessageLookupByLibrary.simpleMessage("Ở lại"),
    "teacherAttUnmarked": MessageLookupByLibrary.simpleMessage("Chưa điểm"),
    "teacherAttachActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác tài liệu",
    ),
    "teacherAttachDeleteBody": m525,
    "teacherAttachDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá tài liệu?",
    ),
    "teacherAttachDismiss": MessageLookupByLibrary.simpleMessage("Bỏ"),
    "teacherAttachEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có tài liệu.",
    ),
    "teacherAttachNotOwner": MessageLookupByLibrary.simpleMessage(
      "Chỉ chủ khoá học được sửa tài liệu",
    ),
    "teacherAttachOpen": MessageLookupByLibrary.simpleMessage("Mở"),
    "teacherAttachOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được tệp",
    ),
    "teacherAttachPickFailed": MessageLookupByLibrary.simpleMessage(
      "Không đọc được tệp",
    ),
    "teacherAttachSizeError": MessageLookupByLibrary.simpleMessage(
      "Tệp lớn hơn 4 MB",
    ),
    "teacherAttachTitle": MessageLookupByLibrary.simpleMessage("Tài liệu"),
    "teacherAttachTitleCount": m526,
    "teacherAttachTypeError": MessageLookupByLibrary.simpleMessage(
      "Chỉ nhận PDF, docx, xlsx, pptx, zip, txt, png, jpg",
    ),
    "teacherAttachUpload": MessageLookupByLibrary.simpleMessage(
      "Tải lên tài liệu",
    ),
    "teacherAttachUploading": MessageLookupByLibrary.simpleMessage(
      "Đang tải lên…",
    ),
    "teacherAttendanceAbsent": MessageLookupByLibrary.simpleMessage("Vắng"),
    "teacherAttendanceAddNote": MessageLookupByLibrary.simpleMessage(
      "Thêm ghi chú",
    ),
    "teacherAttendanceApply": MessageLookupByLibrary.simpleMessage("Áp dụng"),
    "teacherAttendanceExcused": MessageLookupByLibrary.simpleMessage("Có phép"),
    "teacherAttendanceLate": MessageLookupByLibrary.simpleMessage("Đi muộn"),
    "teacherAttendanceMarkAll": MessageLookupByLibrary.simpleMessage(
      "Đánh dấu tất cả",
    ),
    "teacherAttendanceMarkAllPresent": MessageLookupByLibrary.simpleMessage(
      "Đánh dấu tất cả có mặt",
    ),
    "teacherAttendanceNoStudents": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có học viên.",
    ),
    "teacherAttendanceNotMarked": MessageLookupByLibrary.simpleMessage(
      "Chưa điểm danh",
    ),
    "teacherAttendanceNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Ghi chú điểm danh",
    ),
    "teacherAttendanceNoteTitle": m527,
    "teacherAttendanceOverwriteMessage": MessageLookupByLibrary.simpleMessage(
      "Các trạng thái đã đánh dấu sẽ chuyển thành Có mặt. Thay đổi chỉ được ghi nhận khi bạn bấm Lưu.",
    ),
    "teacherAttendanceOverwriteTitle": MessageLookupByLibrary.simpleMessage(
      "Ghi đè điểm danh đã chọn?",
    ),
    "teacherAttendancePresent": MessageLookupByLibrary.simpleMessage("Có mặt"),
    "teacherAttendanceSave": MessageLookupByLibrary.simpleMessage(
      "Lưu điểm danh",
    ),
    "teacherAttendanceSaveAndBack": MessageLookupByLibrary.simpleMessage(
      "Lưu và quay lại",
    ),
    "teacherAttendanceSaveUncertain": m528,
    "teacherAttendanceSaved": MessageLookupByLibrary.simpleMessage(
      "Đã lưu điểm danh.",
    ),
    "teacherAttendanceSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm học viên",
    ),
    "teacherAttendanceSelectStatusFirst": MessageLookupByLibrary.simpleMessage(
      "Chọn trạng thái trước khi thêm ghi chú.",
    ),
    "teacherAttendanceSummary": m529,
    "teacherAttendanceUnsavedMessage": MessageLookupByLibrary.simpleMessage(
      "Lưu điểm danh trước khi rời buổi học?",
    ),
    "teacherAttendanceUnsavedSuffix": MessageLookupByLibrary.simpleMessage(
      " · Chưa lưu",
    ),
    "teacherAttendanceUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Điểm danh chưa lưu",
    ),
    "teacherBoardConflict": MessageLookupByLibrary.simpleMessage(
      "Bảng đã có thay đổi từ người khác. Tải lại trước khi vẽ tiếp.",
    ),
    "teacherBoardLock": MessageLookupByLibrary.simpleMessage(
      "Khóa học viên vẽ",
    ),
    "teacherBoardLocked": MessageLookupByLibrary.simpleMessage(
      "Đã khóa quyền vẽ của học viên.",
    ),
    "teacherBoardNote": MessageLookupByLibrary.simpleMessage(
      "Nét vẽ tay được hiển thị trong ứng dụng. Các loại nội dung khác được giữ khi lưu.",
    ),
    "teacherBoardSave": MessageLookupByLibrary.simpleMessage("Lưu bảng"),
    "teacherBoardUnlock": MessageLookupByLibrary.simpleMessage("Mở quyền vẽ"),
    "teacherBoardUnlocked": MessageLookupByLibrary.simpleMessage(
      "Đã mở quyền vẽ của học viên.",
    ),
    "teacherBoardUnsaved": MessageLookupByLibrary.simpleMessage(
      "Có nét vẽ chưa lưu.",
    ),
    "teacherCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "GIÁO VIÊN 40STUDY",
    ),
    "teacherClassAbsencePending": m530,
    "teacherClassAdd": MessageLookupByLibrary.simpleMessage("Thêm"),
    "teacherClassAddSchedule": MessageLookupByLibrary.simpleMessage(
      "Thêm lịch",
    ),
    "teacherClassAddSession": MessageLookupByLibrary.simpleMessage(
      "+ Buổi học",
    ),
    "teacherClassAddStudent": MessageLookupByLibrary.simpleMessage(
      "Thêm học sinh",
    ),
    "teacherClassAddTeacher": MessageLookupByLibrary.simpleMessage(
      "Thêm giáo viên",
    ),
    "teacherClassAdded": MessageLookupByLibrary.simpleMessage(
      "Đã thêm vào lớp",
    ),
    "teacherClassArchiveNote": MessageLookupByLibrary.simpleMessage(
      "Lưu trữ chuyển các nghiệp vụ lớp sang chỉ đọc.",
    ),
    "teacherClassArchivedNote": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ. Bạn có thể tra cứu thông tin, không thể thay đổi.",
    ),
    "teacherClassArchivedReadOnly": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, chỉ xem.",
    ),
    "teacherClassAssignedTeachers": MessageLookupByLibrary.simpleMessage(
      "Giáo viên được phân công",
    ),
    "teacherClassAssignmentDue": m531,
    "teacherClassAttAbsent": m532,
    "teacherClassAttAbsentLower": m533,
    "teacherClassAttAttention": MessageLookupByLibrary.simpleMessage(
      "học sinh cần chú ý",
    ),
    "teacherClassAttAttentionChip": m534,
    "teacherClassAttBySession": MessageLookupByLibrary.simpleMessage(
      "Theo buổi",
    ),
    "teacherClassAttByStudent": MessageLookupByLibrary.simpleMessage(
      "Theo học sinh",
    ),
    "teacherClassAttEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi nào đã học",
    ),
    "teacherClassAttExcused": m535,
    "teacherClassAttExcusedLower": m536,
    "teacherClassAttFull": MessageLookupByLibrary.simpleMessage("Đủ buổi"),
    "teacherClassAttLate": m537,
    "teacherClassAttLateLower": m538,
    "teacherClassAttMissing": m539,
    "teacherClassAttNoAttention": MessageLookupByLibrary.simpleMessage(
      "Mọi học sinh đều từ 90% trở lên",
    ),
    "teacherClassAttNoData": MessageLookupByLibrary.simpleMessage(
      "Chưa điểm danh",
    ),
    "teacherClassAttPresent": MessageLookupByLibrary.simpleMessage("có mặt"),
    "teacherClassAttSessionSummary": m540,
    "teacherClassAttSessions": MessageLookupByLibrary.simpleMessage("buổi"),
    "teacherClassAttStudentSummary": m541,
    "teacherClassAttTitle": m542,
    "teacherClassAttTitleShort": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "teacherClassAttendanceRow": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần cả kỳ",
    ),
    "teacherClassCardStudentCount": m543,
    "teacherClassCardView": MessageLookupByLibrary.simpleMessage("Xem lớp"),
    "teacherClassCreatePersonal": MessageLookupByLibrary.simpleMessage(
      "Tạo lớp cá nhân",
    ),
    "teacherClassCreateSession": MessageLookupByLibrary.simpleMessage(
      "Tạo buổi học",
    ),
    "teacherClassDateInvalid": MessageLookupByLibrary.simpleMessage(
      "Ngày kết thúc không được trước ngày bắt đầu.",
    ),
    "teacherClassDeleteRecurring": MessageLookupByLibrary.simpleMessage(
      "Xóa lịch lặp",
    ),
    "teacherClassDeleteSchedule": MessageLookupByLibrary.simpleMessage(
      "Xóa lịch",
    ),
    "teacherClassDeleteScheduleMessage": MessageLookupByLibrary.simpleMessage(
      "Các buổi đã tạo được quản lý riêng. Kiểm tra và huỷ từng buổi nếu cần.",
    ),
    "teacherClassDeleteScheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa lịch lặp?",
    ),
    "teacherClassDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết lớp",
    ),
    "teacherClassEditShort": MessageLookupByLibrary.simpleMessage("Sửa lớp"),
    "teacherClassEditTitle": MessageLookupByLibrary.simpleMessage(
      "Chỉnh sửa lớp",
    ),
    "teacherClassEditorDraftNote": MessageLookupByLibrary.simpleMessage(
      "Lớp mới là bản nháp. Sau khi tạo, phân công giáo viên để lớp xuất hiện trong lịch và danh sách được phân công.",
    ),
    "teacherClassEditorUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Thông tin lớp chưa lưu",
    ),
    "teacherClassEnd": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "teacherClassEnrolledDate": m544,
    "teacherClassEnrollmentStatus": m545,
    "teacherClassFallbackName": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "teacherClassFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Mô tả",
    ),
    "teacherClassFieldMaxStudents": MessageLookupByLibrary.simpleMessage(
      "Số học viên tối đa (tùy chọn)",
    ),
    "teacherClassFieldMaxStudentsInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập số nguyên dương.",
    ),
    "teacherClassFieldName": MessageLookupByLibrary.simpleMessage("Tên lớp"),
    "teacherClassFieldNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập ít nhất 2 ký tự.",
    ),
    "teacherClassFixedSchedule": MessageLookupByLibrary.simpleMessage(
      "Lịch cố định",
    ),
    "teacherClassGeneralInfo": MessageLookupByLibrary.simpleMessage(
      "Thông tin chung",
    ),
    "teacherClassGenerateSessions": MessageLookupByLibrary.simpleMessage(
      "Sinh buổi học từ lịch lặp",
    ),
    "teacherClassGradebookRow": MessageLookupByLibrary.simpleMessage("Sổ điểm"),
    "teacherClassGradebookSub": m546,
    "teacherClassJoinedOn": m547,
    "teacherClassManageStudents": MessageLookupByLibrary.simpleMessage(
      "Quản lý học viên",
    ),
    "teacherClassMonthShort": m548,
    "teacherClassMoreActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác khác",
    ),
    "teacherClassNew": MessageLookupByLibrary.simpleMessage("Mới"),
    "teacherClassNextSession": MessageLookupByLibrary.simpleMessage("Buổi tới"),
    "teacherClassNoEditPermission": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền sửa lớp này.",
    ),
    "teacherClassNoSchedules": MessageLookupByLibrary.simpleMessage(
      "Chưa có lịch dạy định kỳ.",
    ),
    "teacherClassNoSessions": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi học.",
    ),
    "teacherClassNoStudents": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có học viên.",
    ),
    "teacherClassNoTeachers": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa phân công giáo viên.",
    ),
    "teacherClassOpensAt": m549,
    "teacherClassPast": MessageLookupByLibrary.simpleMessage("Đã học"),
    "teacherClassPendingRequests": m550,
    "teacherClassReadOnly": MessageLookupByLibrary.simpleMessage("Chỉ xem"),
    "teacherClassRecurringSchedules": MessageLookupByLibrary.simpleMessage(
      "Lịch dạy định kỳ",
    ),
    "teacherClassRemoveMessage": MessageLookupByLibrary.simpleMessage(
      "Bạn có thể thêm lại sau.",
    ),
    "teacherClassRemoveTitle": m551,
    "teacherClassRemoved": MessageLookupByLibrary.simpleMessage(
      "Đã xoá khỏi lớp",
    ),
    "teacherClassSave": MessageLookupByLibrary.simpleMessage("Lưu lớp"),
    "teacherClassSaved": MessageLookupByLibrary.simpleMessage("Đã lưu lớp"),
    "teacherClassScheduleActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác lịch dạy",
    ),
    "teacherClassScheduleActive": MessageLookupByLibrary.simpleMessage(
      "Đang áp dụng",
    ),
    "teacherClassScheduleInactive": MessageLookupByLibrary.simpleMessage(
      "Ngừng áp dụng",
    ),
    "teacherClassSearchPeople": MessageLookupByLibrary.simpleMessage(
      "Tìm theo tên",
    ),
    "teacherClassSessionFallback": MessageLookupByLibrary.simpleMessage(
      "Buổi học",
    ),
    "teacherClassSessionLabel": m552,
    "teacherClassSessionTitle": m553,
    "teacherClassStart": MessageLookupByLibrary.simpleMessage("Bắt đầu"),
    "teacherClassStatAssignments": MessageLookupByLibrary.simpleMessage(
      "bài tập",
    ),
    "teacherClassStatStudents": MessageLookupByLibrary.simpleMessage(
      "học sinh",
    ),
    "teacherClassStatTaught": MessageLookupByLibrary.simpleMessage(
      "buổi đã dạy",
    ),
    "teacherClassStudentActive": MessageLookupByLibrary.simpleMessage(
      "Đang học",
    ),
    "teacherClassStudentJoined": m554,
    "teacherClassStudentsCount": m555,
    "teacherClassStudentsInClass": MessageLookupByLibrary.simpleMessage(
      "Học viên trong lớp",
    ),
    "teacherClassSubstitute": MessageLookupByLibrary.simpleMessage("Dạy thay"),
    "teacherClassSubstituteSection": MessageLookupByLibrary.simpleMessage(
      "Dạy thay",
    ),
    "teacherClassSummaryTeachers": MessageLookupByLibrary.simpleMessage(
      "Giáo viên",
    ),
    "teacherClassTabAssignments": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "teacherClassTabGradebook": MessageLookupByLibrary.simpleMessage(
      "Bảng điểm",
    ),
    "teacherClassTabSessions": MessageLookupByLibrary.simpleMessage("Buổi học"),
    "teacherClassTabSessionsShort": MessageLookupByLibrary.simpleMessage(
      "Buổi",
    ),
    "teacherClassTabStudents": MessageLookupByLibrary.simpleMessage("Học viên"),
    "teacherClassTabStudentsShort": MessageLookupByLibrary.simpleMessage(
      "Học sinh",
    ),
    "teacherClassTeachersInClass": MessageLookupByLibrary.simpleMessage(
      "Giáo viên trong lớp",
    ),
    "teacherClassTitle": MessageLookupByLibrary.simpleMessage("Lớp"),
    "teacherClassToday": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "teacherClassTodo": MessageLookupByLibrary.simpleMessage("Cần làm"),
    "teacherClassToolsArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ · Chỉ xem",
    ),
    "teacherClassToolsAssignmentsSubtitle":
        MessageLookupByLibrary.simpleMessage("Bài giao, testcase và bài nộp"),
    "teacherClassToolsGradebook": MessageLookupByLibrary.simpleMessage(
      "Bảng điểm và tổng kết",
    ),
    "teacherClassToolsPermissionNote": MessageLookupByLibrary.simpleMessage(
      "Quyền thao tác theo phân công của bạn.",
    ),
    "teacherClassToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Công cụ lớp học",
    ),
    "teacherClassTrack": MessageLookupByLibrary.simpleMessage("Theo dõi"),
    "teacherClassUpcoming": MessageLookupByLibrary.simpleMessage("Sắp tới"),
    "teacherClassViewGradebook": MessageLookupByLibrary.simpleMessage(
      "Xem bảng điểm của lớp",
    ),
    "teacherClassYou": m556,
    "teacherClassesAccessible": MessageLookupByLibrary.simpleMessage(
      "Có quyền truy cập",
    ),
    "teacherClassesAssigned": MessageLookupByLibrary.simpleMessage(
      "Được phân công",
    ),
    "teacherClassesClearFilters": MessageLookupByLibrary.simpleMessage(
      "Xóa bộ lọc",
    ),
    "teacherClassesEmptyAccessible": m557,
    "teacherClassesEmptyAssigned": m558,
    "teacherClassesEmptyAssignedTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa được phân công lớp",
    ),
    "teacherClassesEmptyNewText": MessageLookupByLibrary.simpleMessage(
      "Tạo lớp cá nhân để tự dạy, hoặc chờ nơi làm việc phân công.",
    ),
    "teacherClassesEmptyNewTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có lớp",
    ),
    "teacherClassesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Lớp học sẽ xuất hiện ở đây",
    ),
    "teacherClassesFilterActive": MessageLookupByLibrary.simpleMessage(
      "Đang dạy",
    ),
    "teacherClassesFilterArchived": MessageLookupByLibrary.simpleMessage(
      "Lưu trữ",
    ),
    "teacherClassesFilterDraft": MessageLookupByLibrary.simpleMessage("Nháp"),
    "teacherClassesNotFoundMessage": MessageLookupByLibrary.simpleMessage(
      "Thử từ khóa khác hoặc xóa bộ lọc để xem thêm lớp.",
    ),
    "teacherClassesNotFoundTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa tìm thấy lớp",
    ),
    "teacherClassesSearch": MessageLookupByLibrary.simpleMessage("Tìm lớp"),
    "teacherClassesTitle": MessageLookupByLibrary.simpleMessage(
      "Danh sách lớp",
    ),
    "teacherContactAllClasses": MessageLookupByLibrary.simpleMessage(
      "Tất cả lớp",
    ),
    "teacherContactBlocked": MessageLookupByLibrary.simpleMessage("Đã chặn"),
    "teacherContactByClass": MessageLookupByLibrary.simpleMessage("Theo lớp"),
    "teacherContactByCourse": MessageLookupByLibrary.simpleMessage(
      "Khóa học cá nhân",
    ),
    "teacherContactChooseClass": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp để tìm học viên.",
    ),
    "teacherContactClassLabel": MessageLookupByLibrary.simpleMessage(
      "Chọn lớp bạn đang dạy",
    ),
    "teacherContactEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học viên để liên hệ.",
    ),
    "teacherContactParentOf": m559,
    "teacherContactSearch": MessageLookupByLibrary.simpleMessage(
      "Tên học sinh, phụ huynh",
    ),
    "teacherContactTitle": MessageLookupByLibrary.simpleMessage(
      "Nhắn tin cho học viên",
    ),
    "teacherContentAddTitle": m560,
    "teacherContentArticle": MessageLookupByLibrary.simpleMessage("Bài viết"),
    "teacherContentArticleHelper": MessageLookupByLibrary.simpleMessage(
      "Hỗ trợ HTML; ví dụ <h2>Tiêu đề</h2><p>Nội dung</p>",
    ),
    "teacherContentArticleHint": MessageLookupByLibrary.simpleMessage(
      "Văn bản có ảnh, code",
    ),
    "teacherContentArticleMax": MessageLookupByLibrary.simpleMessage(
      "Tối đa 200.000 ký tự",
    ),
    "teacherContentArticleRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập nội dung bài đọc",
    ),
    "teacherContentAttachNote": MessageLookupByLibrary.simpleMessage(
      "Nội dung chỉ được gắn vào bài học khi bạn bấm Lưu.",
    ),
    "teacherContentAuthorNew": MessageLookupByLibrary.simpleMessage(
      "Soạn nội dung mới",
    ),
    "teacherContentClosePreview": MessageLookupByLibrary.simpleMessage(
      "Đóng xem trước",
    ),
    "teacherContentDurationError": MessageLookupByLibrary.simpleMessage(
      "Nhập số giây không âm",
    ),
    "teacherContentEditSelected": MessageLookupByLibrary.simpleMessage(
      "Chỉnh sửa nội dung đã chọn",
    ),
    "teacherContentEditTitle": m561,
    "teacherContentExercise": MessageLookupByLibrary.simpleMessage(
      "Bài lập trình",
    ),
    "teacherContentExerciseHint": MessageLookupByLibrary.simpleMessage(
      "Bài code hoặc tự luận",
    ),
    "teacherContentFieldArticle": MessageLookupByLibrary.simpleMessage(
      "Nội dung bài đọc (HTML)",
    ),
    "teacherContentFieldDuration": MessageLookupByLibrary.simpleMessage(
      "Thời lượng (giây)",
    ),
    "teacherContentFieldMandatory": MessageLookupByLibrary.simpleMessage(
      "Nội dung bắt buộc",
    ),
    "teacherContentFieldSubtitle": MessageLookupByLibrary.simpleMessage(
      "URL phụ đề VTT (tùy chọn)",
    ),
    "teacherContentFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề nội dung",
    ),
    "teacherContentFieldVideoUrl": MessageLookupByLibrary.simpleMessage(
      "URL video đã tải lên",
    ),
    "teacherContentLivestream": MessageLookupByLibrary.simpleMessage(
      "Livestream",
    ),
    "teacherContentLivestreamHint": MessageLookupByLibrary.simpleMessage(
      "Buổi học trực tiếp",
    ),
    "teacherContentLivestreamNote": MessageLookupByLibrary.simpleMessage(
      "Nội dung livestream được tạo trong giáo trình. Liên kết lớp và lịch dạy được quản lý trong mục lớp học; không tự tạo một buổi học khi lưu nội dung này.",
    ),
    "teacherContentPickLibrary": MessageLookupByLibrary.simpleMessage(
      "Chọn từ thư viện",
    ),
    "teacherContentPreviewArticle": MessageLookupByLibrary.simpleMessage(
      "Xem trước bài đọc",
    ),
    "teacherContentQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "teacherContentQuizHint": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi trắc nghiệm",
    ),
    "teacherContentResourceNone": MessageLookupByLibrary.simpleMessage(
      "Chưa chọn nội dung",
    ),
    "teacherContentResourceRequired": MessageLookupByLibrary.simpleMessage(
      "Chọn nội dung trước khi lưu",
    ),
    "teacherContentResourceSelected": MessageLookupByLibrary.simpleMessage(
      "Đã chọn nội dung liên kết",
    ),
    "teacherContentSubtitleHelper": MessageLookupByLibrary.simpleMessage(
      "Để trống để gỡ phụ đề",
    ),
    "teacherContentUploadVideo": MessageLookupByLibrary.simpleMessage(
      "Tải video từ thiết bị",
    ),
    "teacherContentVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherContentVideoHint": MessageLookupByLibrary.simpleMessage(
      "Tải video hoặc dán link",
    ),
    "teacherContentVideoUrlHelper": MessageLookupByLibrary.simpleMessage(
      "Dùng URL thuộc tài khoản của bạn. Máy chủ kiểm tra quyền sở hữu.",
    ),
    "teacherContestCapacityLabel": MessageLookupByLibrary.simpleMessage(
      "Số thí sinh tối đa (0: không giới hạn)",
    ),
    "teacherContestCapacityRange": MessageLookupByLibrary.simpleMessage(
      "Từ 0 đến 100.000",
    ),
    "teacherContestDeleteDraft": MessageLookupByLibrary.simpleMessage(
      "Xóa bản nháp",
    ),
    "teacherContestDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi này sẽ bị xóa.",
    ),
    "teacherContestDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa bản nháp?",
    ),
    "teacherContestDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Giới thiệu",
    ),
    "teacherContestDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết cuộc thi",
    ),
    "teacherContestDurationLabel": MessageLookupByLibrary.simpleMessage(
      "Thời lượng (phút)",
    ),
    "teacherContestDurationRange": MessageLookupByLibrary.simpleMessage(
      "Từ 1 đến 600 phút",
    ),
    "teacherContestEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa cuộc thi",
    ),
    "teacherContestEditorTimeInvalid": MessageLookupByLibrary.simpleMessage(
      "Chọn bộ câu hỏi và khung thời gian đủ cho thời lượng làm bài.",
    ),
    "teacherContestEnd": m562,
    "teacherContestNameLabel": MessageLookupByLibrary.simpleMessage(
      "Tên cuộc thi",
    ),
    "teacherContestNoParticipants": MessageLookupByLibrary.simpleMessage(
      "Chưa có thí sinh.",
    ),
    "teacherContestNoScore": MessageLookupByLibrary.simpleMessage(
      "Chưa có điểm",
    ),
    "teacherContestParticipants": MessageLookupByLibrary.simpleMessage(
      "Thí sinh",
    ),
    "teacherContestPhaseActive": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "teacherContestPhaseEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "teacherContestPhaseFinalized": MessageLookupByLibrary.simpleMessage(
      "Đã chốt",
    ),
    "teacherContestPhaseUpcoming": MessageLookupByLibrary.simpleMessage(
      "Sắp diễn ra",
    ),
    "teacherContestPublic": MessageLookupByLibrary.simpleMessage(
      "Hiển thị công khai",
    ),
    "teacherContestQuestionsDuration": m563,
    "teacherContestQuizLabel": MessageLookupByLibrary.simpleMessage(
      "Bộ câu hỏi của bạn",
    ),
    "teacherContestQuizOption": m564,
    "teacherContestRejectReason": m565,
    "teacherContestSaveDraft": MessageLookupByLibrary.simpleMessage(
      "Lưu bản nháp",
    ),
    "teacherContestScore": m566,
    "teacherContestStart": m567,
    "teacherContestStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã hủy",
    ),
    "teacherContestStatusDraft": MessageLookupByLibrary.simpleMessage(
      "Bản nháp",
    ),
    "teacherContestStatusPendingReview": MessageLookupByLibrary.simpleMessage(
      "Đang duyệt",
    ),
    "teacherContestStatusPublished": MessageLookupByLibrary.simpleMessage(
      "Đã công bố",
    ),
    "teacherContestStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Cần chỉnh sửa",
    ),
    "teacherContestSubmit": MessageLookupByLibrary.simpleMessage("Gửi duyệt"),
    "teacherContestSubmitMessage": MessageLookupByLibrary.simpleMessage(
      "Sau khi gửi, nội dung sẽ được khóa trong thời gian xét duyệt.",
    ),
    "teacherContestSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Gửi duyệt cuộc thi?",
    ),
    "teacherContestsCreate": MessageLookupByLibrary.simpleMessage(
      "Tạo cuộc thi",
    ),
    "teacherContestsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có cuộc thi. Tạo từ một bộ câu hỏi của bạn.",
    ),
    "teacherContestsSubtitle": m568,
    "teacherConversationAttachment": MessageLookupByLibrary.simpleMessage(
      "[Tệp đính kèm]",
    ),
    "teacherConversationBlocked": MessageLookupByLibrary.simpleMessage(
      "Hội thoại đang bị chặn. Không thể gửi tin nhắn.",
    ),
    "teacherConversationHint": MessageLookupByLibrary.simpleMessage(
      "Viết tin nhắn…",
    ),
    "teacherConversationNewer": MessageLookupByLibrary.simpleMessage("Mới hơn"),
    "teacherConversationOffline": MessageLookupByLibrary.simpleMessage(
      "Chưa kết nối trực tiếp. Bạn có thể tải lại tin nhắn.",
    ),
    "teacherConversationOlder": MessageLookupByLibrary.simpleMessage("Cũ hơn"),
    "teacherCourseAverage": MessageLookupByLibrary.simpleMessage("Điểm TB"),
    "teacherCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành",
    ),
    "teacherCourseContinueEditing": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục soạn",
    ),
    "teacherCourseCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Tạo khóa học cá nhân",
    ),
    "teacherCourseDeliveryModeHint": MessageLookupByLibrary.simpleMessage(
      "Chỉ khoá học theo lớp mới tạo được lớp. Khoá tự học: học sinh mua là học ngay.",
    ),
    "teacherCourseDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Quản lý khóa cá nhân",
    ),
    "teacherCourseDiscountEndHelper": MessageLookupByLibrary.simpleMessage(
      "Theo giờ thiết bị. Hạn được gỡ khi bỏ giá giảm.",
    ),
    "teacherCourseDiscountInvalid": MessageLookupByLibrary.simpleMessage(
      "Giá giảm phải lớn hơn 0 và nhỏ hơn giá gốc",
    ),
    "teacherCourseDiscountPriceHelper": MessageLookupByLibrary.simpleMessage(
      "Để trống để gỡ giá giảm hiện tại",
    ),
    "teacherCourseEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa thông tin khóa học",
    ),
    "teacherCourseEmptyLessons": m569,
    "teacherCourseEnrolledSubtitle": MessageLookupByLibrary.simpleMessage(
      "Theo dõi học viên và tiến độ học tập",
    ),
    "teacherCourseEnrolledTitle": MessageLookupByLibrary.simpleMessage(
      "Học viên đã đăng ký khóa",
    ),
    "teacherCourseExerciseStatement": MessageLookupByLibrary.simpleMessage(
      "Đề bài",
    ),
    "teacherCourseFieldAudience": MessageLookupByLibrary.simpleMessage(
      "Đối tượng",
    ),
    "teacherCourseFieldCategory": MessageLookupByLibrary.simpleMessage(
      "Danh mục (tùy chọn)",
    ),
    "teacherCourseFieldDeliveryMode": MessageLookupByLibrary.simpleMessage(
      "Hình thức học",
    ),
    "teacherCourseFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Mô tả đầy đủ",
    ),
    "teacherCourseFieldDiscountEnd": MessageLookupByLibrary.simpleMessage(
      "Hạn giảm giá (tùy chọn)",
    ),
    "teacherCourseFieldDiscountPrice": MessageLookupByLibrary.simpleMessage(
      "Giá giảm (tùy chọn)",
    ),
    "teacherCourseFieldFree": MessageLookupByLibrary.simpleMessage(
      "Khóa miễn phí",
    ),
    "teacherCourseFieldLanguage": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ",
    ),
    "teacherCourseFieldLevel": MessageLookupByLibrary.simpleMessage("Cấp độ"),
    "teacherCourseFieldMinVideo": MessageLookupByLibrary.simpleMessage(
      "Tỷ lệ xem video tối thiểu (%)",
    ),
    "teacherCourseFieldObjectives": MessageLookupByLibrary.simpleMessage(
      "Mục tiêu",
    ),
    "teacherCourseFieldPreviewVideo": MessageLookupByLibrary.simpleMessage(
      "URL video giới thiệu",
    ),
    "teacherCourseFieldPrice": MessageLookupByLibrary.simpleMessage(
      "Giá gốc (VND)",
    ),
    "teacherCourseFieldRequirements": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu",
    ),
    "teacherCourseFieldSequential": MessageLookupByLibrary.simpleMessage(
      "Học theo thứ tự",
    ),
    "teacherCourseFieldShortDescription": MessageLookupByLibrary.simpleMessage(
      "Mô tả ngắn",
    ),
    "teacherCourseFieldThumbnail": MessageLookupByLibrary.simpleMessage(
      "URL ảnh bìa",
    ),
    "teacherCourseFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Tên khóa học",
    ),
    "teacherCourseHighest": MessageLookupByLibrary.simpleMessage("Cao nhất"),
    "teacherCourseInfoAndPrice": MessageLookupByLibrary.simpleMessage(
      "Thông tin và giá",
    ),
    "teacherCourseInfoWritable": MessageLookupByLibrary.simpleMessage(
      "Tên khóa, mục tiêu, ảnh bìa và học phí",
    ),
    "teacherCourseLanguageLength": MessageLookupByLibrary.simpleMessage(
      "Mã ngôn ngữ từ 1 đến 10 ký tự",
    ),
    "teacherCourseLearning": MessageLookupByLibrary.simpleMessage("Đang học"),
    "teacherCourseLessonCount": m570,
    "teacherCourseLevelAdvanced": MessageLookupByLibrary.simpleMessage(
      "Nâng cao",
    ),
    "teacherCourseLevelAll": MessageLookupByLibrary.simpleMessage("Mọi cấp độ"),
    "teacherCourseLevelBeginner": MessageLookupByLibrary.simpleMessage(
      "Cơ bản",
    ),
    "teacherCourseLevelIntermediate": MessageLookupByLibrary.simpleMessage(
      "Trung cấp",
    ),
    "teacherCourseManage": MessageLookupByLibrary.simpleMessage(
      "Quản lý khóa học",
    ),
    "teacherCourseMembersSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm học viên",
    ),
    "teacherCourseMinVideoRange": MessageLookupByLibrary.simpleMessage(
      "Nhập số từ 1 đến 100",
    ),
    "teacherCourseNeedLesson": MessageLookupByLibrary.simpleMessage(
      "Thêm ít nhất một bài học trước khi gửi duyệt.",
    ),
    "teacherCourseOnePerLine": MessageLookupByLibrary.simpleMessage(
      "Mỗi mục trên một dòng",
    ),
    "teacherCourseOpenOutline": MessageLookupByLibrary.simpleMessage(
      "Mở giáo trình",
    ),
    "teacherCourseOutline": MessageLookupByLibrary.simpleMessage("Giáo trình"),
    "teacherCourseOutlineNotReady": MessageLookupByLibrary.simpleMessage(
      "Giáo trình chưa sẵn sàng",
    ),
    "teacherCourseOutlineReadOnly": MessageLookupByLibrary.simpleMessage(
      "Xem các chương, bài học và nội dung hiện có.",
    ),
    "teacherCourseOutlineWritable": MessageLookupByLibrary.simpleMessage(
      "Xây dựng từng chương, bài học và học liệu cho khóa của bạn.",
    ),
    "teacherCourseParticipants": MessageLookupByLibrary.simpleMessage(
      "Tham gia",
    ),
    "teacherCoursePickDateTime": MessageLookupByLibrary.simpleMessage(
      "Chọn ngày và giờ",
    ),
    "teacherCoursePriceInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập số tiền hợp lệ, không âm",
    ),
    "teacherCourseQuizAttempts": MessageLookupByLibrary.simpleMessage(
      "Số lần làm",
    ),
    "teacherCourseQuizPass": MessageLookupByLibrary.simpleMessage("Điểm đạt"),
    "teacherCourseQuizTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "teacherCourseRatingFilter": MessageLookupByLibrary.simpleMessage("Số sao"),
    "teacherCourseReadOnlyByStatus": MessageLookupByLibrary.simpleMessage(
      "Chỉ đọc theo trạng thái hiện tại của khóa",
    ),
    "teacherCourseResults": MessageLookupByLibrary.simpleMessage(
      "Kết quả & xếp hạng",
    ),
    "teacherCourseResultsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có ai nộp bài",
    ),
    "teacherCourseResultsHint": MessageLookupByLibrary.simpleMessage(
      "Xếp hạng cập nhật khi có bài nộp, kể cả lúc đang thi.",
    ),
    "teacherCourseReviewCount": MessageLookupByLibrary.simpleMessage(
      "đánh giá",
    ),
    "teacherCourseReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có đánh giá",
    ),
    "teacherCourseReviews": MessageLookupByLibrary.simpleMessage("Đánh giá"),
    "teacherCourseSaveNote": MessageLookupByLibrary.simpleMessage(
      "Lưu thông tin không gửi duyệt. Bạn có thể soạn giáo trình rồi gửi duyệt từ trang quản lý khóa.",
    ),
    "teacherCourseSectionContent": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "teacherCourseSectionLearning": MessageLookupByLibrary.simpleMessage(
      "Cách học",
    ),
    "teacherCourseSectionMedia": MessageLookupByLibrary.simpleMessage(
      "Hình ảnh và giới thiệu",
    ),
    "teacherCourseSectionPrice": MessageLookupByLibrary.simpleMessage("Giá"),
    "teacherCourseSequentialHint": MessageLookupByLibrary.simpleMessage(
      "Học viên hoàn thành bài trước khi mở bài tiếp theo.",
    ),
    "teacherCourseSettings": MessageLookupByLibrary.simpleMessage("Cài đặt"),
    "teacherCourseStatusArchived": MessageLookupByLibrary.simpleMessage(
      "Lưu trữ",
    ),
    "teacherCourseStatusDraft": MessageLookupByLibrary.simpleMessage("Nháp"),
    "teacherCourseStatusPendingReview": MessageLookupByLibrary.simpleMessage(
      "Chờ duyệt",
    ),
    "teacherCourseStatusPublished": MessageLookupByLibrary.simpleMessage(
      "Đã xuất bản",
    ),
    "teacherCourseStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Bị từ chối",
    ),
    "teacherCourseStudentCount": m571,
    "teacherCourseSubmitBody": MessageLookupByLibrary.simpleMessage(
      "Giáo trình đã có nội dung. Hệ thống sẽ kiểm tra lại trước khi tiếp nhận. Bạn không thể chỉnh sửa khi đang chờ duyệt.",
    ),
    "teacherCourseSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Gửi khóa học để duyệt?",
    ),
    "teacherCourseTagPick": MessageLookupByLibrary.simpleMessage(
      "Chọn tag khóa học",
    ),
    "teacherCourseTitleLength": MessageLookupByLibrary.simpleMessage(
      "Tên từ 2 đến 255 ký tự",
    ),
    "teacherCourseUnanswered": MessageLookupByLibrary.simpleMessage(
      "Chưa trả lời",
    ),
    "teacherCourseUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập URL http/https hợp lệ",
    ),
    "teacherCourseWithdrawBody": MessageLookupByLibrary.simpleMessage(
      "Khóa trở về nháp để bạn tiếp tục chỉnh sửa.",
    ),
    "teacherCourseWithdrawTitle": MessageLookupByLibrary.simpleMessage(
      "Rút yêu cầu duyệt?",
    ),
    "teacherCoursesClearFilters": MessageLookupByLibrary.simpleMessage(
      "Xóa bộ lọc",
    ),
    "teacherCoursesCreate": MessageLookupByLibrary.simpleMessage(
      "Tạo khóa học",
    ),
    "teacherCoursesCreateFirst": MessageLookupByLibrary.simpleMessage(
      "Tạo khóa đầu tiên",
    ),
    "teacherCoursesEarningsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Doanh thu khóa học và tài khoản nhận tiền",
    ),
    "teacherCoursesEarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Thu nhập cá nhân",
    ),
    "teacherCoursesEditOnWeb": MessageLookupByLibrary.simpleMessage(
      "Soạn và chỉnh sửa khóa học trên web.",
    ),
    "teacherCoursesEmptyFilteredMessage": MessageLookupByLibrary.simpleMessage(
      "Thử từ khóa khác hoặc bỏ bộ lọc để xem các khóa còn lại.",
    ),
    "teacherCoursesEmptyFilteredTitle": MessageLookupByLibrary.simpleMessage(
      "Không có khóa khớp bộ lọc",
    ),
    "teacherCoursesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu từ một chủ đề bạn muốn chia sẻ. Khóa học luôn thuộc tài khoản cá nhân, kể cả khi bạn làm việc tại tổ chức.",
    ),
    "teacherCoursesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Khóa học đầu tiên của bạn",
    ),
    "teacherCoursesManageMenu": MessageLookupByLibrary.simpleMessage(
      "Quản lý giảng dạy",
    ),
    "teacherCoursesMyContests": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi của tôi",
    ),
    "teacherCoursesPageSummary": m572,
    "teacherCoursesSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Tìm khóa học của tôi",
    ),
    "teacherCoursesTagline": MessageLookupByLibrary.simpleMessage(
      "Chia sẻ kiến thức, theo cách của bạn.",
    ),
    "teacherCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Khóa học cá nhân",
    ),
    "teacherCoursesTotalPersonal": m573,
    "teacherCoursesVideoUploads": MessageLookupByLibrary.simpleMessage(
      "Phiên tải video",
    ),
    "teacherCreateShort": MessageLookupByLibrary.simpleMessage("Tạo"),
    "teacherDelete": MessageLookupByLibrary.simpleMessage("Xóa"),
    "teacherDeleteFailed": m574,
    "teacherDifficultyEasy": MessageLookupByLibrary.simpleMessage("Dễ"),
    "teacherDifficultyHard": MessageLookupByLibrary.simpleMessage("Khó"),
    "teacherDifficultyMedium": MessageLookupByLibrary.simpleMessage(
      "Trung bình",
    ),
    "teacherDiscardChanges": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi",
    ),
    "teacherDiscardChangesPrompt": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi và quay lại?",
    ),
    "teacherDiscussionAsk": MessageLookupByLibrary.simpleMessage(
      "Đăng câu hỏi",
    ),
    "teacherDiscussionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Nội dung",
    ),
    "teacherDiscussionCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Tạo thảo luận",
    ),
    "teacherDiscussionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết thảo luận",
    ),
    "teacherDiscussionEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Đặt câu hỏi và chia sẻ cách học với cộng đồng.",
    ),
    "teacherDiscussionEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Cùng trao đổi bài học",
    ),
    "teacherDiscussionInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập tiêu đề ít nhất 3 ký tự và nội dung.",
    ),
    "teacherDiscussionPost": MessageLookupByLibrary.simpleMessage("Đăng"),
    "teacherDiscussionPosting": MessageLookupByLibrary.simpleMessage(
      "Đang đăng…",
    ),
    "teacherDiscussionReplies": m575,
    "teacherDiscussionRepliesSection": MessageLookupByLibrary.simpleMessage(
      "Trả lời",
    ),
    "teacherDiscussionReplyLabel": MessageLookupByLibrary.simpleMessage(
      "Viết trả lời",
    ),
    "teacherDiscussionSendReply": MessageLookupByLibrary.simpleMessage(
      "Gửi trả lời",
    ),
    "teacherDiscussionTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề",
    ),
    "teacherDrawerAbsence": MessageLookupByLibrary.simpleMessage(
      "Đơn xin vắng",
    ),
    "teacherDrawerAssignments": MessageLookupByLibrary.simpleMessage("Bài tập"),
    "teacherDrawerContests": MessageLookupByLibrary.simpleMessage("Cuộc thi"),
    "teacherDrawerLive": MessageLookupByLibrary.simpleMessage("Học trực tuyến"),
    "teacherDrawerManageStudents": MessageLookupByLibrary.simpleMessage(
      "Quản lý học viên",
    ),
    "teacherDrawerReports": MessageLookupByLibrary.simpleMessage("Báo cáo"),
    "teacherDrawerRole": m576,
    "teacherDrawerStats": MessageLookupByLibrary.simpleMessage("Thống kê"),
    "teacherDrawerStudents": MessageLookupByLibrary.simpleMessage("Học viên"),
    "teacherDrawerTeaching": MessageLookupByLibrary.simpleMessage("Giảng dạy"),
    "teacherEarningsAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "teacherEarningsHistory": MessageLookupByLibrary.simpleMessage(
      "Lịch sử giao dịch",
    ),
    "teacherEarningsHistorySubtitle": MessageLookupByLibrary.simpleMessage(
      "Theo dõi doanh thu và các khoản chi trả",
    ),
    "teacherEarningsIntro": MessageLookupByLibrary.simpleMessage(
      "Doanh thu khóa học của bạn, luôn thuộc tài khoản cá nhân.",
    ),
    "teacherEarningsMinShort": m577,
    "teacherEarningsMinWithdrawal": m578,
    "teacherEarningsOpenRequest": MessageLookupByLibrary.simpleMessage(
      "Có yêu cầu đang xử lý",
    ),
    "teacherEarningsOverview": MessageLookupByLibrary.simpleMessage(
      "Tổng quan thu nhập",
    ),
    "teacherEarningsPaidOut": MessageLookupByLibrary.simpleMessage(
      "đã chi trả",
    ),
    "teacherEarningsPayoutAccount": MessageLookupByLibrary.simpleMessage(
      "Tài khoản nhận tiền",
    ),
    "teacherEarningsRecent": MessageLookupByLibrary.simpleMessage(
      "Giao dịch gần đây",
    ),
    "teacherEarningsRefresh": MessageLookupByLibrary.simpleMessage(
      "Làm mới số dư",
    ),
    "teacherEarningsSending": MessageLookupByLibrary.simpleMessage("Đang gửi…"),
    "teacherEarningsSentOn": m579,
    "teacherEarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Thu nhập cá nhân",
    ),
    "teacherEarningsTotalIn": MessageLookupByLibrary.simpleMessage("tổng thu"),
    "teacherEarningsWithdraw": MessageLookupByLibrary.simpleMessage("Rút tiền"),
    "teacherEarningsWithdrawRow": m580,
    "teacherEarningsWithdrawSubtitle": MessageLookupByLibrary.simpleMessage(
      "Trạng thái và lịch sử yêu cầu",
    ),
    "teacherEdit": MessageLookupByLibrary.simpleMessage("Chỉnh sửa"),
    "teacherEditOnWeb": MessageLookupByLibrary.simpleMessage("Sửa trên web"),
    "teacherEditOnWebCodingContest": MessageLookupByLibrary.simpleMessage(
      "Cuộc thi lập trình cần sửa đề bài và testcase trên web ForteX (Giáo viên → Cuộc thi). Ứng dụng chỉ sửa được cuộc thi trắc nghiệm.",
    ),
    "teacherEnrollmentsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học viên đăng ký khóa này.",
    ),
    "teacherEnrollmentsPageSummary": m581,
    "teacherEnrollmentsSubtitle": m582,
    "teacherEnrollmentsTitle": MessageLookupByLibrary.simpleMessage(
      "Học viên khóa học",
    ),
    "teacherErrorChunkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Máy chủ lưu trữ chưa xác nhận phần video. Có thể tiếp tục phiên này.",
    ),
    "teacherErrorClassArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, chỉ được xem. Hãy mở lại lớp để thay đổi.",
    ),
    "teacherErrorConflict": MessageLookupByLibrary.simpleMessage(
      "Trạng thái đã thay đổi. Tải lại dữ liệu trước khi tiếp tục.",
    ),
    "teacherErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "Bạn không có quyền thực hiện thao tác này.",
    ),
    "teacherErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Chưa thực hiện được thao tác. Vui lòng thử lại.",
    ),
    "teacherErrorLiveRoomFailed": MessageLookupByLibrary.simpleMessage(
      "Không tạo được phòng live. Vui lòng thử lại.",
    ),
    "teacherErrorLiveStateConflict": MessageLookupByLibrary.simpleMessage(
      "Buổi live đã bắt đầu hoặc đã kết thúc. Tải lại để xem trạng thái mới.",
    ),
    "teacherErrorLiveUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chủ phòng live đang tạm thời không kết nối được. Vui lòng thử lại sau ít phút.",
    ),
    "teacherErrorNoNewSession": MessageLookupByLibrary.simpleMessage(
      "Chưa nhận được phiên đăng nhập mới. Vui lòng đăng nhập lại.",
    ),
    "teacherErrorNotFound": MessageLookupByLibrary.simpleMessage(
      "Nội dung không còn khả dụng hoặc bạn không có quyền xem.",
    ),
    "teacherErrorPlatformFeeExpired": MessageLookupByLibrary.simpleMessage(
      "Phí sàn đã hết hạn nên tài khoản tạm khoá. Vui lòng gia hạn phí sàn trên web để tiếp tục.",
    ),
    "teacherErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Thao tác quá nhanh, thử lại sau ít giây",
    ),
    "teacherErrorServerUnavailable": MessageLookupByLibrary.simpleMessage(
      "Chưa kết nối được máy chủ. Vui lòng thử lại.",
    ),
    "teacherErrorSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
    ),
    "teacherErrorStorageUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Địa chỉ lưu trữ không hợp lệ.",
    ),
    "teacherErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Kết nối quá thời gian. Kiểm tra dữ liệu đã lưu trước khi thử lại.",
    ),
    "teacherErrorUploadSessionInvalid": MessageLookupByLibrary.simpleMessage(
      "Phiên tải video không hợp lệ.",
    ),
    "teacherErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Thông tin chưa hợp lệ. Vui lòng kiểm tra rồi thử lại.",
    ),
    "teacherErrorValidationField": m583,
    "teacherErrorVideoMismatch": MessageLookupByLibrary.simpleMessage(
      "Cần chọn lại đúng video gốc (tên và dung lượng trùng khớp).",
    ),
    "teacherErrorWorkplaceInactiveMember": MessageLookupByLibrary.simpleMessage(
      "Bạn không còn là thành viên đang hoạt động của nơi làm việc đã chọn. Chọn lại nơi làm việc hoặc đăng nhập lại.",
    ),
    "teacherErrorWorkplaceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Nơi làm việc này không còn khả dụng.",
    ),
    "teacherEvalAvg": MessageLookupByLibrary.simpleMessage("điểm TB"),
    "teacherEvalHighRisk": MessageLookupByLibrary.simpleMessage("rủi ro cao"),
    "teacherEvalImprove": MessageLookupByLibrary.simpleMessage("Cần cải thiện"),
    "teacherEvalIntro": MessageLookupByLibrary.simpleMessage(
      "Chấm mức tập trung, tương tác của từng học viên và báo phụ huynh khi có rủi ro.",
    ),
    "teacherEvalNone": MessageLookupByLibrary.simpleMessage(
      "Không có học viên đủ thời gian để đánh giá.",
    ),
    "teacherEvalNotEnded": MessageLookupByLibrary.simpleMessage(
      "Buổi học chưa kết thúc",
    ),
    "teacherEvalNotified": MessageLookupByLibrary.simpleMessage("PH đã báo"),
    "teacherEvalParentsNotified": m584,
    "teacherEvalRiskHigh": MessageLookupByLibrary.simpleMessage("Rủi ro cao"),
    "teacherEvalRiskLow": MessageLookupByLibrary.simpleMessage("Thấp"),
    "teacherEvalRiskMedium": MessageLookupByLibrary.simpleMessage("Trung bình"),
    "teacherEvalRun": MessageLookupByLibrary.simpleMessage("Đánh giá buổi học"),
    "teacherEvalRunning": MessageLookupByLibrary.simpleMessage(
      "Đang đánh giá học viên…",
    ),
    "teacherEvalRunningHint": MessageLookupByLibrary.simpleMessage(
      "Có thể mất khoảng một phút.",
    ),
    "teacherEvalScore": m585,
    "teacherEvalSeeAll": m586,
    "teacherEvalStrengths": MessageLookupByLibrary.simpleMessage("Điểm mạnh"),
    "teacherEvalStudents": MessageLookupByLibrary.simpleMessage("Học viên"),
    "teacherEvalTitle": MessageLookupByLibrary.simpleMessage("Đánh giá AI"),
    "teacherExerciseCreate": MessageLookupByLibrary.simpleMessage(
      "Tạo bài lập trình",
    ),
    "teacherExerciseDeleteTestcaseBody": MessageLookupByLibrary.simpleMessage(
      "Testcase sẽ bị xóa vĩnh viễn.",
    ),
    "teacherExerciseDeleteTestcaseTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa testcase?",
    ),
    "teacherExerciseDeleteTestcaseTooltip": m587,
    "teacherExerciseEditSettings": MessageLookupByLibrary.simpleMessage(
      "Sửa đề và cấu hình",
    ),
    "teacherExerciseFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Mô tả đề",
    ),
    "teacherExerciseFieldDifficulty": MessageLookupByLibrary.simpleMessage(
      "Độ khó",
    ),
    "teacherExerciseFieldLanguages": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ lập trình",
    ),
    "teacherExerciseFieldMemory": MessageLookupByLibrary.simpleMessage(
      "Giới hạn bộ nhớ (MB)",
    ),
    "teacherExerciseFieldPass": MessageLookupByLibrary.simpleMessage(
      "Tỷ lệ testcase cần đạt (%)",
    ),
    "teacherExerciseFieldStarter": MessageLookupByLibrary.simpleMessage(
      "Mã khởi đầu",
    ),
    "teacherExerciseFieldTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Giới hạn thời gian / testcase (giây)",
    ),
    "teacherExerciseFieldTitle": MessageLookupByLibrary.simpleMessage("Tên đề"),
    "teacherExerciseIntro": MessageLookupByLibrary.simpleMessage(
      "Soạn đề, sau đó thêm testcase mẫu và testcase ẩn. Bài lập trình chỉ gắn vào bài học sau khi lưu nội dung ở màn trước.",
    ),
    "teacherExerciseLanguagesError": MessageLookupByLibrary.simpleMessage(
      "Nhập ít nhất một mã ngôn ngữ; không để trống giữa các dấu phẩy",
    ),
    "teacherExerciseLanguagesHelper": MessageLookupByLibrary.simpleMessage(
      "Mã ngôn ngữ phân cách bằng dấu phẩy: python, go, javascript",
    ),
    "teacherExerciseLimits": m588,
    "teacherExerciseManageDelete": MessageLookupByLibrary.simpleMessage(
      "Xoá bài code",
    ),
    "teacherExerciseManageDeleteBody": MessageLookupByLibrary.simpleMessage(
      "Học viên sẽ không mở được bài code này trong các bài học đang dùng. Các lượt nộp vẫn được giữ trên hệ thống.",
    ),
    "teacherExerciseManageDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Không xoá được bài code",
    ),
    "teacherExerciseManageDeleteHint": MessageLookupByLibrary.simpleMessage(
      "Học viên không mở được bài này nữa",
    ),
    "teacherExerciseManageDeleteTitle": m589,
    "teacherExerciseManageEditTest": m590,
    "teacherExerciseManageErrorOutput": MessageLookupByLibrary.simpleMessage(
      "Thông báo lỗi",
    ),
    "teacherExerciseManageLanguage": MessageLookupByLibrary.simpleMessage(
      "Ngôn ngữ",
    ),
    "teacherExerciseManageMore": MessageLookupByLibrary.simpleMessage(
      "Thao tác bài code",
    ),
    "teacherExerciseManageNoSubmissions": MessageLookupByLibrary.simpleMessage(
      "Chưa có học viên nào nộp bài này.",
    ),
    "teacherExerciseManageRegradeNote": MessageLookupByLibrary.simpleMessage(
      "Sửa test sẽ chấm lại các bài đã nộp.",
    ),
    "teacherExerciseManageResult": MessageLookupByLibrary.simpleMessage(
      "Kết quả",
    ),
    "teacherExerciseManageRun": MessageLookupByLibrary.simpleMessage("Chạy"),
    "teacherExerciseManageStudent": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "teacherExerciseManageSubmissionCount": m591,
    "teacherExerciseManageSubmissionTitle": m592,
    "teacherExerciseManageSubmissionsTab": MessageLookupByLibrary.simpleMessage(
      "Bài nộp",
    ),
    "teacherExerciseManageSubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Nộp lúc",
    ),
    "teacherExerciseManageTests": m593,
    "teacherExerciseManageVerdictAccepted":
        MessageLookupByLibrary.simpleMessage("Đúng"),
    "teacherExerciseManageVerdictCompile": MessageLookupByLibrary.simpleMessage(
      "Lỗi biên dịch",
    ),
    "teacherExerciseManageVerdictMemory": MessageLookupByLibrary.simpleMessage(
      "Quá bộ nhớ",
    ),
    "teacherExerciseManageVerdictOther": MessageLookupByLibrary.simpleMessage(
      "Chưa rõ",
    ),
    "teacherExerciseManageVerdictPending": MessageLookupByLibrary.simpleMessage(
      "Đang chấm",
    ),
    "teacherExerciseManageVerdictRuntime": MessageLookupByLibrary.simpleMessage(
      "Lỗi khi chạy",
    ),
    "teacherExerciseManageVerdictSystem": MessageLookupByLibrary.simpleMessage(
      "Lỗi hệ thống chấm",
    ),
    "teacherExerciseManageVerdictTime": MessageLookupByLibrary.simpleMessage(
      "Quá thời gian",
    ),
    "teacherExerciseManageVerdictWrong": MessageLookupByLibrary.simpleMessage(
      "Sai kết quả",
    ),
    "teacherExerciseMemoryLimitRange": m594,
    "teacherExerciseNoTestcases": MessageLookupByLibrary.simpleMessage(
      "Chưa có testcase; chưa thể chấm tự động bài lập trình.",
    ),
    "teacherExercisePick": MessageLookupByLibrary.simpleMessage("Chọn bài này"),
    "teacherExercisePositiveInt": MessageLookupByLibrary.simpleMessage(
      "Nhập số nguyên lớn hơn 0",
    ),
    "teacherExerciseSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Đề bài lập trình",
    ),
    "teacherExerciseTestcaseTitle": m595,
    "teacherExerciseTimeLimitRange": m596,
    "teacherFieldCertificateInfo": MessageLookupByLibrary.simpleMessage(
      "Thông tin chứng chỉ",
    ),
    "teacherFieldDepartment": MessageLookupByLibrary.simpleMessage("Bộ môn"),
    "teacherFieldDescription": MessageLookupByLibrary.simpleMessage("Mô tả"),
    "teacherFieldEducationLevel": MessageLookupByLibrary.simpleMessage(
      "Trình độ học vấn",
    ),
    "teacherFieldExperienceYears": MessageLookupByLibrary.simpleMessage(
      "Số năm kinh nghiệm",
    ),
    "teacherFieldInvalid": m597,
    "teacherFieldSpecialization": MessageLookupByLibrary.simpleMessage(
      "Chuyên môn",
    ),
    "teacherFieldTitle": MessageLookupByLibrary.simpleMessage("Tiêu đề"),
    "teacherFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "teacherFinalCalculate": MessageLookupByLibrary.simpleMessage(
      "Tính tổng kết",
    ),
    "teacherFinalEditNote": MessageLookupByLibrary.simpleMessage(
      "Sửa nhận xét tổng kết",
    ),
    "teacherFinalEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa tính tổng kết.",
    ),
    "teacherFinalExplain": MessageLookupByLibrary.simpleMessage(
      "Tính tổng kết: lấy trung bình có trọng số (thang 10) các điểm đã nhập của từng học sinh, rồi xếp hạng và xếp loại. Học sinh chưa có điểm nào chưa được tính. Chốt kết quả sẽ tính lại trước khi chốt.",
    ),
    "teacherFinalFinalize": MessageLookupByLibrary.simpleMessage(
      "Chốt kết quả",
    ),
    "teacherFinalFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Chốt kết quả tổng kết của cả lớp? Hãy xem lại từng học viên trước khi xác nhận.",
    ),
    "teacherFinalFinalizedAt": m598,
    "teacherFinalNeedColumns": MessageLookupByLibrary.simpleMessage(
      "Sổ điểm chưa có cột điểm nào. Hãy thêm cột và nhập điểm trước khi tính tổng kết.",
    ),
    "teacherFinalNotFinalized": MessageLookupByLibrary.simpleMessage(
      "Chưa chốt",
    ),
    "teacherFinalNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Nhận xét tổng kết",
    ),
    "teacherFinalOverrideAverage": m599,
    "teacherFinalOverrideAvgShort": m600,
    "teacherFinalOverrideGpa": MessageLookupByLibrary.simpleMessage("GPA"),
    "teacherFinalOverrideGpaInvalid": MessageLookupByLibrary.simpleMessage(
      "GPA phải từ 0 đến 4",
    ),
    "teacherFinalOverrideGpaRange": MessageLookupByLibrary.simpleMessage(
      "Từ 0 đến 4",
    ),
    "teacherFinalOverrideGpaShort": m601,
    "teacherFinalOverrideHintAuto": MessageLookupByLibrary.simpleMessage(
      "Theo điểm tự tính",
    ),
    "teacherFinalOverrideHintManual": m602,
    "teacherFinalOverrideInvalid": MessageLookupByLibrary.simpleMessage(
      "Điểm chữ phải có 1–5 ký tự và GPA phải từ 0 đến 4.",
    ),
    "teacherFinalOverrideLetter": MessageLookupByLibrary.simpleMessage(
      "Điểm chữ",
    ),
    "teacherFinalOverrideLocked": MessageLookupByLibrary.simpleMessage(
      "Điểm đã chốt, không sửa được nữa.",
    ),
    "teacherFinalOverrideManual": MessageLookupByLibrary.simpleMessage(
      "đã sửa tay",
    ),
    "teacherFinalOverrideNotes": MessageLookupByLibrary.simpleMessage(
      "Ghi chú",
    ),
    "teacherFinalOverrideReset": MessageLookupByLibrary.simpleMessage(
      "Dùng lại điểm tự tính",
    ),
    "teacherFinalRank": m603,
    "teacherFinalRecalculateConfirm": MessageLookupByLibrary.simpleMessage(
      "Tính lại điểm tổng kết từ các điểm đã lưu?",
    ),
    "teacherFinalTitle": MessageLookupByLibrary.simpleMessage("Tổng kết lớp"),
    "teacherFormDiscardBody": MessageLookupByLibrary.simpleMessage(
      "Các nội dung chưa lưu sẽ bị mất.",
    ),
    "teacherFormDiscardConfirm": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi",
    ),
    "teacherFormDiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi?",
    ),
    "teacherFormFieldRequired": m604,
    "teacherFormSaving": MessageLookupByLibrary.simpleMessage("Đang lưu…"),
    "teacherFormUnsaved": MessageLookupByLibrary.simpleMessage(
      "Có thay đổi chưa lưu",
    ),
    "teacherGenerateSkippedCancelled": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã hủy",
    ),
    "teacherGenerateSkippedDuplicate": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã tồn tại",
    ),
    "teacherGenerateSkippedOverlap": MessageLookupByLibrary.simpleMessage(
      "Trùng lịch học",
    ),
    "teacherGenerateSkippedRoomBusy": MessageLookupByLibrary.simpleMessage(
      "Phòng đã được đặt",
    ),
    "teacherGenerateSkippedUnknown": MessageLookupByLibrary.simpleMessage(
      "Không tạo được buổi học",
    ),
    "teacherGenerateSummary": m605,
    "teacherGotIt": MessageLookupByLibrary.simpleMessage("Đã hiểu"),
    "teacherGradeAddColumn": MessageLookupByLibrary.simpleMessage("Thêm cột"),
    "teacherGradeAvg": MessageLookupByLibrary.simpleMessage("TB"),
    "teacherGradeByColumn": MessageLookupByLibrary.simpleMessage("Theo cột"),
    "teacherGradeByStudent": MessageLookupByLibrary.simpleMessage(
      "Theo học sinh",
    ),
    "teacherGradeClassAvg": MessageLookupByLibrary.simpleMessage("TB lớp"),
    "teacherGradeColumnActions": m606,
    "teacherGradeColumnAdd": MessageLookupByLibrary.simpleMessage(
      "Thêm cột điểm",
    ),
    "teacherGradeColumnConfigEdit": MessageLookupByLibrary.simpleMessage(
      "Sửa cấu hình cột",
    ),
    "teacherGradeColumnDelete": MessageLookupByLibrary.simpleMessage(
      "Xóa cấu hình cột",
    ),
    "teacherGradeColumnDeleteConfirm": m607,
    "teacherGradeColumnEdit": MessageLookupByLibrary.simpleMessage("Sửa cột"),
    "teacherGradeColumnEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa cột điểm",
    ),
    "teacherGradeColumnForEntry": MessageLookupByLibrary.simpleMessage(
      "Cột điểm để nhập mới",
    ),
    "teacherGradeColumnMoveDown": MessageLookupByLibrary.simpleMessage(
      "Di chuyển xuống",
    ),
    "teacherGradeColumnMoveUp": MessageLookupByLibrary.simpleMessage(
      "Di chuyển lên",
    ),
    "teacherGradeColumnNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Tên cột phải có 1–100 ký tự.",
    ),
    "teacherGradeColumnOption": m608,
    "teacherGradeColumnSub": m609,
    "teacherGradeColumnSubtitle": m610,
    "teacherGradeColumnUpdated": MessageLookupByLibrary.simpleMessage(
      "Đã cập nhật cột điểm.",
    ),
    "teacherGradeColumnsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có cột điểm. Thêm cột để bắt đầu.",
    ),
    "teacherGradeColumnsIntro": MessageLookupByLibrary.simpleMessage(
      "Cấu hình tên, thang điểm và trọng số trước khi nhập. Đổi cấu hình không sửa các điểm đã lưu.",
    ),
    "teacherGradeColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "Cột điểm",
    ),
    "teacherGradeDiscardDrafts": MessageLookupByLibrary.simpleMessage(
      "Bỏ bản nháp điểm chưa lưu?",
    ),
    "teacherGradeEdit": MessageLookupByLibrary.simpleMessage("Sửa điểm"),
    "teacherGradeEntryEntered": MessageLookupByLibrary.simpleMessage("đã nhập"),
    "teacherGradeEntryHint": MessageLookupByLibrary.simpleMessage(
      "Ô trống là chưa nhập điểm. Điểm đã có được sửa riêng; tổng kết dùng trọng số của từng điểm đã lưu.",
    ),
    "teacherGradeEntryReadOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ xem",
    ),
    "teacherGradeEntryScale": MessageLookupByLibrary.simpleMessage("Thang"),
    "teacherGradeEntryWeight": MessageLookupByLibrary.simpleMessage("Hệ số"),
    "teacherGradeFieldColumnName": MessageLookupByLibrary.simpleMessage(
      "Tên cột",
    ),
    "teacherGradeFieldFeedback": MessageLookupByLibrary.simpleMessage(
      "Nhận xét",
    ),
    "teacherGradeFieldMaxScore": MessageLookupByLibrary.simpleMessage(
      "Thang điểm",
    ),
    "teacherGradeFieldScore": MessageLookupByLibrary.simpleMessage("Điểm"),
    "teacherGradeFieldType": MessageLookupByLibrary.simpleMessage("Loại điểm"),
    "teacherGradeFieldWeight": MessageLookupByLibrary.simpleMessage(
      "Trọng số (0–1)",
    ),
    "teacherGradeFinal": MessageLookupByLibrary.simpleMessage("Tổng kết"),
    "teacherGradeFinalRow": MessageLookupByLibrary.simpleMessage(
      "Điểm tổng kết",
    ),
    "teacherGradeFinalRowSub": MessageLookupByLibrary.simpleMessage(
      "Tự tính theo hệ số",
    ),
    "teacherGradeFinalizeAction": MessageLookupByLibrary.simpleMessage(
      "Tính và chốt tổng kết",
    ),
    "teacherGradeFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Tính và chốt",
    ),
    "teacherGradeFinalizeIncomplete": m611,
    "teacherGradeFinalizeMessage": MessageLookupByLibrary.simpleMessage(
      "Điểm tổng kết được tính lại từ điểm đã lưu. Sau khi chốt vẫn sửa hoặc tính lại được.",
    ),
    "teacherGradeFinalizeNeedColumns": MessageLookupByLibrary.simpleMessage(
      "Cần ít nhất một cột điểm",
    ),
    "teacherGradeFinalizeTitle": MessageLookupByLibrary.simpleMessage(
      "Tính và chốt tổng kết?",
    ),
    "teacherGradeFinalized": MessageLookupByLibrary.simpleMessage("Đã chốt"),
    "teacherGradeFinalizedDone": MessageLookupByLibrary.simpleMessage(
      "Đã chốt tổng kết",
    ),
    "teacherGradeGradedStudents": MessageLookupByLibrary.simpleMessage(
      "HS có điểm",
    ),
    "teacherGradeIncomplete": MessageLookupByLibrary.simpleMessage(
      "cột chưa nhập đủ",
    ),
    "teacherGradeInputHelper": MessageLookupByLibrary.simpleMessage(
      "Để trống nếu chưa chấm",
    ),
    "teacherGradeInputLabel": m612,
    "teacherGradeItemSubtitle": m613,
    "teacherGradeLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Điểm chưa lưu",
    ),
    "teacherGradeLeftClass": MessageLookupByLibrary.simpleMessage("Đã rời lớp"),
    "teacherGradeLockedAt": m614,
    "teacherGradeLockedError": MessageLookupByLibrary.simpleMessage(
      "Sổ điểm đã chốt, không sửa được",
    ),
    "teacherGradeLockedHint": MessageLookupByLibrary.simpleMessage(
      "Không sửa được điểm và cột.",
    ),
    "teacherGradeLockedTitle": MessageLookupByLibrary.simpleMessage(
      "Đã chốt điểm",
    ),
    "teacherGradeManageColumns": MessageLookupByLibrary.simpleMessage(
      "Quản lý cột điểm",
    ),
    "teacherGradeMax": m615,
    "teacherGradeMore": MessageLookupByLibrary.simpleMessage("Thêm"),
    "teacherGradeNoColumns": MessageLookupByLibrary.simpleMessage(
      "Chưa có cột điểm",
    ),
    "teacherGradeNotEntered": MessageLookupByLibrary.simpleMessage("Chưa nhập"),
    "teacherGradePartialSave": MessageLookupByLibrary.simpleMessage(
      "Đã lưu điểm mới nhưng một số điểm sửa chưa lưu được. Đã tải lại sổ điểm, bản nháp còn lại được giữ — hãy lưu lại.",
    ),
    "teacherGradeSave": MessageLookupByLibrary.simpleMessage("Lưu điểm"),
    "teacherGradeSaveErrors": m616,
    "teacherGradeSaveNew": m617,
    "teacherGradeSaved": MessageLookupByLibrary.simpleMessage("Đã lưu điểm"),
    "teacherGradeSavedCount": m618,
    "teacherGradeScaleInvalid": MessageLookupByLibrary.simpleMessage(
      "Thang điểm phải lớn hơn 0; trọng số trong (0, 1].",
    ),
    "teacherGradeStudentCol": MessageLookupByLibrary.simpleMessage("Học sinh"),
    "teacherGradeStudentError": m619,
    "teacherGradeSummary": MessageLookupByLibrary.simpleMessage("Tổng kết"),
    "teacherGradeTableHint": MessageLookupByLibrary.simpleMessage(
      "Chạm cột để nhập · \"–\" là chưa nhập",
    ),
    "teacherGradeTypeAssignment": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "teacherGradeTypeAttendance": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "teacherGradeTypeFinal": MessageLookupByLibrary.simpleMessage("Cuối kỳ"),
    "teacherGradeTypeInvalid": m620,
    "teacherGradeTypeMidterm": MessageLookupByLibrary.simpleMessage("Giữa kỳ"),
    "teacherGradeTypeOther": MessageLookupByLibrary.simpleMessage("Khác"),
    "teacherGradeTypeParticipation": MessageLookupByLibrary.simpleMessage(
      "Tham gia",
    ),
    "teacherGradeTypeProject": MessageLookupByLibrary.simpleMessage("Dự án"),
    "teacherGradeTypeQuiz": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra nhanh",
    ),
    "teacherGradeUncertainSave": MessageLookupByLibrary.simpleMessage(
      "Chưa xác định lô điểm đã lưu hay chưa. Bản nháp được giữ. Hãy quay lại kiểm tra bảng điểm trước khi nhập tiếp; không gửi lặp.",
    ),
    "teacherGradeWeightShort": m621,
    "teacherGradebookEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học viên trong bảng điểm.",
    ),
    "teacherGradebookShort": MessageLookupByLibrary.simpleMessage("Sổ điểm"),
    "teacherGradebookTitle": MessageLookupByLibrary.simpleMessage(
      "Bảng điểm lớp",
    ),
    "teacherHomeAbsenceCount": m622,
    "teacherHomeAttendanceFor": m623,
    "teacherHomeAuthorCourses": MessageLookupByLibrary.simpleMessage(
      "Soạn khóa học",
    ),
    "teacherHomeAuthorCoursesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Nội dung của bạn",
    ),
    "teacherHomeCompletedCount": m624,
    "teacherHomeDoneWord": MessageLookupByLibrary.simpleMessage("đã xong"),
    "teacherHomeEmptyAction": MessageLookupByLibrary.simpleMessage(
      "Xem lịch dạy",
    ),
    "teacherHomeEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Bạn có thể xem lịch sắp tới hoặc tiếp tục chuẩn bị học liệu.",
    ),
    "teacherHomeEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Hôm nay bạn không có buổi dạy.",
    ),
    "teacherHomeGreetingName": m625,
    "teacherHomeInbox": MessageLookupByLibrary.simpleMessage("Hộp thư"),
    "teacherHomeMyClasses": MessageLookupByLibrary.simpleMessage("Lớp của tôi"),
    "teacherHomeMyClassesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Học viên & bài tập",
    ),
    "teacherHomeNextSession": MessageLookupByLibrary.simpleMessage(
      "Buổi tiếp theo",
    ),
    "teacherHomeNoSessionToday": MessageLookupByLibrary.simpleMessage(
      "Hôm nay không có buổi nào.",
    ),
    "teacherHomeOverlap": MessageLookupByLibrary.simpleMessage("Trùng giờ"),
    "teacherHomeOverlapWarning": MessageLookupByLibrary.simpleMessage(
      "Có các buổi trùng giờ. Kiểm tra lịch trước khi bắt đầu.",
    ),
    "teacherHomeProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chuyên môn, kinh nghiệm và chứng chỉ",
    ),
    "teacherHomeProjectedSession": MessageLookupByLibrary.simpleMessage(
      "Dự kiến · chưa tạo buổi học",
    ),
    "teacherHomeSessionCount": m626,
    "teacherHomeSessionEnded": m627,
    "teacherHomeSessionsWord": MessageLookupByLibrary.simpleMessage("buổi"),
    "teacherHomeTakeAttendance": MessageLookupByLibrary.simpleMessage(
      "Điểm danh",
    ),
    "teacherHomeTeachingNow": MessageLookupByLibrary.simpleMessage("Đang dạy"),
    "teacherHomeTeachingToday": m628,
    "teacherHomeTeachingWork": MessageLookupByLibrary.simpleMessage(
      "Công việc giảng dạy",
    ),
    "teacherHomeTodaySchedule": MessageLookupByLibrary.simpleMessage(
      "Lịch hôm nay",
    ),
    "teacherHomeTodo": MessageLookupByLibrary.simpleMessage("Cần xử lý"),
    "teacherHomeToolsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Phòng học, trao đổi và học liệu",
    ),
    "teacherHomeToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Công cụ giảng dạy",
    ),
    "teacherHomeUnmarked": MessageLookupByLibrary.simpleMessage("Chưa điểm"),
    "teacherHomeViewSchedule": MessageLookupByLibrary.simpleMessage("Xem lịch"),
    "teacherHomeViewSession": MessageLookupByLibrary.simpleMessage(
      "Xem buổi học",
    ),
    "teacherInsightAlertClosed": MessageLookupByLibrary.simpleMessage(
      "Cảnh báo này đã đóng.",
    ),
    "teacherInsightAllClasses": MessageLookupByLibrary.simpleMessage(
      "Tất cả lớp",
    ),
    "teacherInsightAsgLate": MessageLookupByLibrary.simpleMessage("Nộp muộn"),
    "teacherInsightAsgMissed": MessageLookupByLibrary.simpleMessage("Thiếu"),
    "teacherInsightAsgNotRequired": MessageLookupByLibrary.simpleMessage(
      "Không bắt buộc",
    ),
    "teacherInsightAsgPending": MessageLookupByLibrary.simpleMessage(
      "Chưa tới hạn",
    ),
    "teacherInsightAsgSubmitted": MessageLookupByLibrary.simpleMessage(
      "Đã nộp",
    ),
    "teacherInsightAttendance": MessageLookupByLibrary.simpleMessage(
      "Chuyên cần",
    ),
    "teacherInsightAvgScore": MessageLookupByLibrary.simpleMessage("Điểm TB"),
    "teacherInsightBandAverage": MessageLookupByLibrary.simpleMessage(
      "Trung bình",
    ),
    "teacherInsightBandExcellent": MessageLookupByLibrary.simpleMessage(
      "Xuất sắc",
    ),
    "teacherInsightBandGood": MessageLookupByLibrary.simpleMessage("Tốt"),
    "teacherInsightBandNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Cần chú ý",
    ),
    "teacherInsightCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "teacherInsightDeadline": m629,
    "teacherInsightDismiss": MessageLookupByLibrary.simpleMessage("Bỏ qua"),
    "teacherInsightDismissed": MessageLookupByLibrary.simpleMessage(
      "Đã bỏ qua cảnh báo",
    ),
    "teacherInsightEmptyTab": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu",
    ),
    "teacherInsightFinalAverage": m630,
    "teacherInsightGroupHigh": MessageLookupByLibrary.simpleMessage("Mức cao"),
    "teacherInsightGroupMedium": MessageLookupByLibrary.simpleMessage(
      "Mức vừa",
    ),
    "teacherInsightHasParent": MessageLookupByLibrary.simpleMessage(
      "có phụ huynh liên kết",
    ),
    "teacherInsightJoined": m631,
    "teacherInsightLastActive": m632,
    "teacherInsightLevelHigh": MessageLookupByLibrary.simpleMessage("Cao"),
    "teacherInsightLevelMedium": MessageLookupByLibrary.simpleMessage("Vừa"),
    "teacherInsightLevelNone": MessageLookupByLibrary.simpleMessage("Ổn"),
    "teacherInsightMessageParent": MessageLookupByLibrary.simpleMessage(
      "Nhắn phụ huynh",
    ),
    "teacherInsightMessageStudent": MessageLookupByLibrary.simpleMessage(
      "Nhắn học viên",
    ),
    "teacherInsightNoAlerts": MessageLookupByLibrary.simpleMessage(
      "Không có học viên cần chú ý",
    ),
    "teacherInsightNoOpenAlerts": MessageLookupByLibrary.simpleMessage(
      "Không có cảnh báo đang mở",
    ),
    "teacherInsightNoParent": MessageLookupByLibrary.simpleMessage(
      "chưa liên kết phụ huynh",
    ),
    "teacherInsightNotRecorded": MessageLookupByLibrary.simpleMessage(
      "Chưa điểm danh",
    ),
    "teacherInsightPickParent": MessageLookupByLibrary.simpleMessage(
      "Chọn phụ huynh",
    ),
    "teacherInsightRowMetrics": m633,
    "teacherInsightSession": m634,
    "teacherInsightSignalAbsent": MessageLookupByLibrary.simpleMessage(
      "Vắng liên tục",
    ),
    "teacherInsightSignalAi": MessageLookupByLibrary.simpleMessage(
      "AI cần chú ý",
    ),
    "teacherInsightSignalInactive": MessageLookupByLibrary.simpleMessage(
      "Không học",
    ),
    "teacherInsightSignalMissed": MessageLookupByLibrary.simpleMessage(
      "Bỏ bài tập",
    ),
    "teacherInsightSignalNoParent": MessageLookupByLibrary.simpleMessage(
      "Chưa có phụ huynh",
    ),
    "teacherInsightSignalScoreDrop": MessageLookupByLibrary.simpleMessage(
      "Điểm giảm",
    ),
    "teacherInsightStreak": MessageLookupByLibrary.simpleMessage("Chuỗi ngày"),
    "teacherInsightSubmission": MessageLookupByLibrary.simpleMessage("Nộp bài"),
    "teacherInsightTabAi": MessageLookupByLibrary.simpleMessage("Đánh giá AI"),
    "teacherInsightTabAlerts": MessageLookupByLibrary.simpleMessage("Cảnh báo"),
    "teacherInsightTabAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "teacherInsightTabAssignments": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "teacherInsightTabAttendance": MessageLookupByLibrary.simpleMessage(
      "Điểm danh",
    ),
    "teacherInsightTabAttention": m635,
    "teacherInsightTabGrades": MessageLookupByLibrary.simpleMessage("Điểm"),
    "teacherKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục chỉnh",
    ),
    "teacherLeaveAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "teacherLeaveApproved": MessageLookupByLibrary.simpleMessage("Đã duyệt"),
    "teacherLeaveCancel": MessageLookupByLibrary.simpleMessage("Huỷ đơn"),
    "teacherLeaveCancelDone": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ đơn",
    ),
    "teacherLeaveCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ đơn xin nghỉ này?",
    ),
    "teacherLeaveCancelledStatus": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ",
    ),
    "teacherLeaveEmpty": MessageLookupByLibrary.simpleMessage("Chưa có đơn"),
    "teacherLeaveKeep": MessageLookupByLibrary.simpleMessage("Giữ đơn"),
    "teacherLeaveMonthShort": m636,
    "teacherLeaveNew": MessageLookupByLibrary.simpleMessage("Xin nghỉ"),
    "teacherLeaveNoSessions": MessageLookupByLibrary.simpleMessage(
      "Không có buổi sắp tới",
    ),
    "teacherLeaveNoSubstitute": MessageLookupByLibrary.simpleMessage(
      "Không có",
    ),
    "teacherLeavePending": MessageLookupByLibrary.simpleMessage("Chờ duyệt"),
    "teacherLeavePickSession": MessageLookupByLibrary.simpleMessage(
      "Chọn buổi",
    ),
    "teacherLeaveReason": MessageLookupByLibrary.simpleMessage("Lý do"),
    "teacherLeaveReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập lý do",
    ),
    "teacherLeaveRejected": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherLeaveReviewApprove": MessageLookupByLibrary.simpleMessage("Duyệt"),
    "teacherLeaveReviewApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Duyệt đơn xin nghỉ?",
    ),
    "teacherLeaveReviewApproveWith": m637,
    "teacherLeaveReviewApproveWithout": MessageLookupByLibrary.simpleMessage(
      "Không giao người dạy thay, buổi giữ các giảng viên còn lại của lớp.",
    ),
    "teacherLeaveReviewApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt đơn",
    ),
    "teacherLeaveReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "Không có đơn cần duyệt",
    ),
    "teacherLeaveReviewErrClassArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ nên không duyệt được. Bạn vẫn có thể từ chối đơn.",
    ),
    "teacherLeaveReviewErrForbidden": MessageLookupByLibrary.simpleMessage(
      "Chỉ chủ lớp, giảng viên chính hoặc quản trị tổ chức mới duyệt được đơn này.",
    ),
    "teacherLeaveReviewErrHasSubstitute": MessageLookupByLibrary.simpleMessage(
      "Buổi này đã có người khác dạy thay. Hãy đổi người dạy thay của buổi trước.",
    ),
    "teacherLeaveReviewErrInvalidSubstitute": MessageLookupByLibrary.simpleMessage(
      "Người dạy thay phải là giảng viên khác người xin nghỉ và thuộc tổ chức của lớp.",
    ),
    "teacherLeaveReviewErrNotFound": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy đơn xin nghỉ.",
    ),
    "teacherLeaveReviewErrNotPending": MessageLookupByLibrary.simpleMessage(
      "Đơn đã được xử lý hoặc đã rút. Tải lại để xem trạng thái mới.",
    ),
    "teacherLeaveReviewErrSessionCancelled":
        MessageLookupByLibrary.simpleMessage(
          "Buổi học đã bị huỷ nên không duyệt được. Hãy từ chối đơn này.",
        ),
    "teacherLeaveReviewErrSessionEnded": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã kết thúc nên không duyệt được. Hãy từ chối đơn này.",
    ),
    "teacherLeaveReviewErrSubstituteBusy": MessageLookupByLibrary.simpleMessage(
      "Người dạy thay đã có buổi dạy khác trùng giờ. Hãy chọn người khác.",
    ),
    "teacherLeaveReviewNoSubstitute": MessageLookupByLibrary.simpleMessage(
      "Không giao người dạy thay",
    ),
    "teacherLeaveReviewNote": m638,
    "teacherLeaveReviewNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Ghi chú (tuỳ chọn)",
    ),
    "teacherLeaveReviewNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Ghi chú của người duyệt",
    ),
    "teacherLeaveReviewProposed": MessageLookupByLibrary.simpleMessage(
      "Đề xuất dạy thay",
    ),
    "teacherLeaveReviewProposedSub": MessageLookupByLibrary.simpleMessage(
      "Đề xuất của người xin nghỉ",
    ),
    "teacherLeaveReviewReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherLeaveReviewRejectNote": MessageLookupByLibrary.simpleMessage(
      "Ghi chú",
    ),
    "teacherLeaveReviewRejectNoteRequired":
        MessageLookupByLibrary.simpleMessage("Nhập lý do từ chối"),
    "teacherLeaveReviewRejectSub": MessageLookupByLibrary.simpleMessage(
      "Giảng viên sẽ thấy ghi chú này",
    ),
    "teacherLeaveReviewRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Từ chối đơn",
    ),
    "teacherLeaveReviewRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối đơn",
    ),
    "teacherLeaveReviewSelf": MessageLookupByLibrary.simpleMessage(
      "Bạn không thể tự duyệt đơn xin nghỉ của chính mình.",
    ),
    "teacherLeaveReviewSentAt": MessageLookupByLibrary.simpleMessage("Gửi lúc"),
    "teacherLeaveReviewSubstituteShort": m639,
    "teacherLeaveReviewSubstituteTitle": MessageLookupByLibrary.simpleMessage(
      "Người dạy thay",
    ),
    "teacherLeaveReviewUnknownTeacher": MessageLookupByLibrary.simpleMessage(
      "Giảng viên",
    ),
    "teacherLeaveReviewYou": MessageLookupByLibrary.simpleMessage("Bạn"),
    "teacherLeaveReviewedAt": m640,
    "teacherLeaveSent": MessageLookupByLibrary.simpleMessage(
      "Đã gửi đơn xin nghỉ",
    ),
    "teacherLeaveSession": MessageLookupByLibrary.simpleMessage("Buổi"),
    "teacherLeaveSessionHint": MessageLookupByLibrary.simpleMessage(
      "Chỉ chọn được buổi sắp tới của bạn",
    ),
    "teacherLeaveSubmit": MessageLookupByLibrary.simpleMessage("Gửi đơn"),
    "teacherLeaveSubstitute": MessageLookupByLibrary.simpleMessage(
      "Người dạy thay (tuỳ chọn)",
    ),
    "teacherLeaveSubstituteSub": m641,
    "teacherLeaveTabMine": MessageLookupByLibrary.simpleMessage("Của tôi"),
    "teacherLeaveTabReview": m642,
    "teacherLeaveTitle": MessageLookupByLibrary.simpleMessage("Đơn xin nghỉ"),
    "teacherLessonAddContent": MessageLookupByLibrary.simpleMessage(
      "Thêm nội dung",
    ),
    "teacherLessonContentsActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác nội dung",
    ),
    "teacherLessonContentsDelete": MessageLookupByLibrary.simpleMessage(
      "Xóa nội dung",
    ),
    "teacherLessonContentsDeleteBody": MessageLookupByLibrary.simpleMessage(
      "Gỡ nội dung khỏi bài học. Quiz/bài lập trình liên kết vẫn được giữ lại.",
    ),
    "teacherLessonContentsDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa nội dung?",
    ),
    "teacherLessonContentsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có nội dung. Thêm bài đọc, video, quiz hoặc bài lập trình.",
    ),
    "teacherLessonContentsReadOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ đọc: trạng thái khóa không cho phép chỉnh sửa.",
    ),
    "teacherLessonFieldMandatory": MessageLookupByLibrary.simpleMessage(
      "Bài học bắt buộc",
    ),
    "teacherLessonFieldMinutes": MessageLookupByLibrary.simpleMessage(
      "Thời lượng (phút)",
    ),
    "teacherLessonFieldPreview": MessageLookupByLibrary.simpleMessage(
      "Cho phép xem trước",
    ),
    "teacherLessonMinutes": m643,
    "teacherLessonMinutesError": MessageLookupByLibrary.simpleMessage(
      "Nhập số phút không âm",
    ),
    "teacherLessonOpenContent": MessageLookupByLibrary.simpleMessage(
      "Mở nội dung bài học",
    ),
    "teacherLessonPreview": MessageLookupByLibrary.simpleMessage("Xem trước"),
    "teacherLiveCameraOff": MessageLookupByLibrary.simpleMessage("Tắt camera"),
    "teacherLiveCameraOffNote": MessageLookupByLibrary.simpleMessage(
      "Camera đang tắt",
    ),
    "teacherLiveCameraOn": MessageLookupByLibrary.simpleMessage("Bật camera"),
    "teacherLiveChatEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có tin nhắn trong buổi học.",
    ),
    "teacherLiveChatHint": MessageLookupByLibrary.simpleMessage(
      "Nhắn trong lớp…",
    ),
    "teacherLiveClassLabel": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "teacherLiveConnect": MessageLookupByLibrary.simpleMessage(
      "Kết nối phòng học",
    ),
    "teacherLiveConnecting": MessageLookupByLibrary.simpleMessage(
      "Đang kết nối…",
    ),
    "teacherLiveCreateInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập tên ít nhất 3 ký tự và chọn lớp học.",
    ),
    "teacherLiveCreateNote": MessageLookupByLibrary.simpleMessage(
      "Phòng được tạo ở trạng thái chờ. Chỉ bắt đầu khi bạn sẵn sàng.",
    ),
    "teacherLiveCreateRoom": MessageLookupByLibrary.simpleMessage("Tạo phòng"),
    "teacherLiveCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Tạo phòng học",
    ),
    "teacherLiveCreating": MessageLookupByLibrary.simpleMessage("Đang tạo…"),
    "teacherLiveDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Phòng học chưa bắt đầu sẽ bị xóa.",
    ),
    "teacherLiveDeleteMessage2": MessageLookupByLibrary.simpleMessage(
      "Xóa tin nhắn",
    ),
    "teacherLiveDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa phòng học?",
    ),
    "teacherLiveDeleteUnstarted": MessageLookupByLibrary.simpleMessage(
      "Xóa phòng chưa bắt đầu",
    ),
    "teacherLiveDeviceFailed": m644,
    "teacherLiveEditAction": MessageLookupByLibrary.simpleMessage("Sửa"),
    "teacherLiveEditDescription": MessageLookupByLibrary.simpleMessage("Mô tả"),
    "teacherLiveEditLockedNote": MessageLookupByLibrary.simpleMessage(
      "Buổi đã bắt đầu hoặc kết thúc: chỉ sửa được tên và mô tả",
    ),
    "teacherLiveEditSaved": MessageLookupByLibrary.simpleMessage(
      "Đã lưu thay đổi",
    ),
    "teacherLiveEditTextOnly": MessageLookupByLibrary.simpleMessage(
      "Sửa tên, mô tả",
    ),
    "teacherLiveEditTitle": MessageLookupByLibrary.simpleMessage(
      "Sửa buổi live",
    ),
    "teacherLiveEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Tạo phòng cho lớp của bạn hoặc xem các trang còn lại.",
    ),
    "teacherLiveEmptyShort": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi live",
    ),
    "teacherLiveEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi trực tuyến trong trang này",
    ),
    "teacherLiveEnd": MessageLookupByLibrary.simpleMessage("Kết thúc buổi học"),
    "teacherLiveEndMessage": MessageLookupByLibrary.simpleMessage(
      "Tất cả người tham gia sẽ rời phòng.",
    ),
    "teacherLiveEndShort": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "teacherLiveEndTitle": MessageLookupByLibrary.simpleMessage(
      "Kết thúc buổi học?",
    ),
    "teacherLiveEnded": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã kết thúc.",
    ),
    "teacherLiveInRoom": MessageLookupByLibrary.simpleMessage(
      "đang trong phòng",
    ),
    "teacherLiveJoin": MessageLookupByLibrary.simpleMessage("Vào phòng học"),
    "teacherLiveJoinMissing": MessageLookupByLibrary.simpleMessage(
      "Chưa nhận được thông tin phòng học.",
    ),
    "teacherLiveKick": MessageLookupByLibrary.simpleMessage("Mời rời phòng"),
    "teacherLiveKickConfirm": MessageLookupByLibrary.simpleMessage(
      "Mời người này rời phòng?",
    ),
    "teacherLiveLeave": MessageLookupByLibrary.simpleMessage("Rời phòng"),
    "teacherLiveListTitle": m645,
    "teacherLiveMediaOffNote": MessageLookupByLibrary.simpleMessage(
      "Camera và micro mặc định tắt. Bật sau khi vào phòng.",
    ),
    "teacherLiveMembers": MessageLookupByLibrary.simpleMessage("Thành viên"),
    "teacherLiveMicOff": MessageLookupByLibrary.simpleMessage("Tắt micro"),
    "teacherLiveMicOn": MessageLookupByLibrary.simpleMessage("Bật micro"),
    "teacherLiveMore": MessageLookupByLibrary.simpleMessage("Thao tác khác"),
    "teacherLiveMuteConfirm": MessageLookupByLibrary.simpleMessage(
      "Tắt micro người này?",
    ),
    "teacherLiveNoVideo": MessageLookupByLibrary.simpleMessage(
      "Chưa có hình ảnh. Bật camera để bắt đầu.",
    ),
    "teacherLiveOnAir": MessageLookupByLibrary.simpleMessage("Đang phát"),
    "teacherLiveParticipantsTitle": MessageLookupByLibrary.simpleMessage(
      "Người tham gia",
    ),
    "teacherLivePin": MessageLookupByLibrary.simpleMessage("Ghim"),
    "teacherLiveRecActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác bản ghi",
    ),
    "teacherLiveRecActive": m646,
    "teacherLiveRecActiveNoTime": MessageLookupByLibrary.simpleMessage(
      "Đang ghi hình",
    ),
    "teacherLiveRecAddAction": MessageLookupByLibrary.simpleMessage("Thêm"),
    "teacherLiveRecAddLink": MessageLookupByLibrary.simpleMessage(
      "Thêm link ngoài",
    ),
    "teacherLiveRecAddTitle": MessageLookupByLibrary.simpleMessage(
      "Thêm bản ghi ngoài",
    ),
    "teacherLiveRecAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "Buổi này đang được ghi hình.",
    ),
    "teacherLiveRecAuto": MessageLookupByLibrary.simpleMessage("Tự động"),
    "teacherLiveRecDate": MessageLookupByLibrary.simpleMessage("Ngày"),
    "teacherLiveRecDeleteBody": m647,
    "teacherLiveRecDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá bản ghi?",
    ),
    "teacherLiveRecDuration": MessageLookupByLibrary.simpleMessage(
      "Thời lượng",
    ),
    "teacherLiveRecExternal": MessageLookupByLibrary.simpleMessage(
      "Liên kết ngoài",
    ),
    "teacherLiveRecFailed": MessageLookupByLibrary.simpleMessage("Ghi lỗi"),
    "teacherLiveRecImport": MessageLookupByLibrary.simpleMessage("Nhập về kho"),
    "teacherLiveRecImportBusy": MessageLookupByLibrary.simpleMessage(
      "Đang nhập quá nhiều bản ghi, thử lại sau",
    ),
    "teacherLiveRecImportDone": MessageLookupByLibrary.simpleMessage(
      "Đã nhập kho",
    ),
    "teacherLiveRecImportFailed": MessageLookupByLibrary.simpleMessage(
      "Nhập lỗi",
    ),
    "teacherLiveRecImportPendingError": MessageLookupByLibrary.simpleMessage(
      "Không xoá được khi đang nhập",
    ),
    "teacherLiveRecImportStarted": MessageLookupByLibrary.simpleMessage(
      "Đang nhập về kho ở nền",
    ),
    "teacherLiveRecImported": MessageLookupByLibrary.simpleMessage(
      "Bản ghi đã có trong kho",
    ),
    "teacherLiveRecImporting": MessageLookupByLibrary.simpleMessage(
      "Đang nhập",
    ),
    "teacherLiveRecJoined": MessageLookupByLibrary.simpleMessage("Tham gia"),
    "teacherLiveRecLimit": MessageLookupByLibrary.simpleMessage(
      "Buổi này đã đủ số bản ghi",
    ),
    "teacherLiveRecNone": MessageLookupByLibrary.simpleMessage(
      "Buổi này chưa có bản ghi",
    ),
    "teacherLiveRecOn": MessageLookupByLibrary.simpleMessage("REC"),
    "teacherLiveRecOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được liên kết bản ghi.",
    ),
    "teacherLiveRecPart": m648,
    "teacherLiveRecPartError": MessageLookupByLibrary.simpleMessage(
      "Phần từ 1 đến 100",
    ),
    "teacherLiveRecPartField": MessageLookupByLibrary.simpleMessage(
      "Phần (không bắt buộc)",
    ),
    "teacherLiveRecProcessing": MessageLookupByLibrary.simpleMessage(
      "Đang xử lý",
    ),
    "teacherLiveRecSection": MessageLookupByLibrary.simpleMessage("Bản ghi"),
    "teacherLiveRecShort": MessageLookupByLibrary.simpleMessage("Ghi"),
    "teacherLiveRecStart": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu ghi hình",
    ),
    "teacherLiveRecStarted": MessageLookupByLibrary.simpleMessage(
      "Đã bắt đầu ghi hình",
    ),
    "teacherLiveRecStop": MessageLookupByLibrary.simpleMessage("Dừng ghi hình"),
    "teacherLiveRecStopped": MessageLookupByLibrary.simpleMessage(
      "Đã dừng ghi hình",
    ),
    "teacherLiveRecUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chủ chưa hỗ trợ ghi hình.",
    ),
    "teacherLiveRecUrl": MessageLookupByLibrary.simpleMessage("Link video"),
    "teacherLiveReconnecting": MessageLookupByLibrary.simpleMessage(
      "Đang kết nối lại…",
    ),
    "teacherLiveReconnectingKeepOpen": MessageLookupByLibrary.simpleMessage(
      "Đang kết nối lại. Vui lòng giữ màn hình mở.",
    ),
    "teacherLiveReconnectingShort": MessageLookupByLibrary.simpleMessage(
      "Đang kết nối lại",
    ),
    "teacherLiveRecordingLink": MessageLookupByLibrary.simpleMessage("Bản ghi"),
    "teacherLiveRoomCloseWarning": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã kết thúc nhưng một số người có thể vẫn còn kết nối.",
    ),
    "teacherLiveRoomTitle": MessageLookupByLibrary.simpleMessage("Phòng học"),
    "teacherLiveScheduledAt": m649,
    "teacherLiveSearchHint": MessageLookupByLibrary.simpleMessage("Tìm"),
    "teacherLiveSessionNameLabel": MessageLookupByLibrary.simpleMessage(
      "Tên buổi học",
    ),
    "teacherLiveSessionTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi học trực tuyến",
    ),
    "teacherLiveStart": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu buổi học",
    ),
    "teacherLiveStartMessage": MessageLookupByLibrary.simpleMessage(
      "Học sinh trong lớp có thể vào ngay.",
    ),
    "teacherLiveStartShort": MessageLookupByLibrary.simpleMessage("Bắt đầu"),
    "teacherLiveStartTitle": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu buổi live?",
    ),
    "teacherLiveStatsAvg": MessageLookupByLibrary.simpleMessage(
      "xem trung bình",
    ),
    "teacherLiveStatsMessages": MessageLookupByLibrary.simpleMessage(
      "tin nhắn",
    ),
    "teacherLiveStatsPeak": MessageLookupByLibrary.simpleMessage(
      "xem cùng lúc",
    ),
    "teacherLiveStatsTitle": MessageLookupByLibrary.simpleMessage(
      "Thống kê buổi này",
    ),
    "teacherLiveStatusEnded": MessageLookupByLibrary.simpleMessage(
      "Đã kết thúc",
    ),
    "teacherLiveStatusLive": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "teacherLiveStatusOverdue": MessageLookupByLibrary.simpleMessage(
      "Chưa bắt đầu · Đã quá giờ",
    ),
    "teacherLiveStatusScheduled": MessageLookupByLibrary.simpleMessage(
      "Chưa bắt đầu",
    ),
    "teacherLiveStatusUpdating": MessageLookupByLibrary.simpleMessage(
      "Đang cập nhật trạng thái",
    ),
    "teacherLiveTabChat": MessageLookupByLibrary.simpleMessage("Trò chuyện"),
    "teacherLiveTabVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherLiveTabWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Bảng trắng",
    ),
    "teacherLiveUnpin": MessageLookupByLibrary.simpleMessage("Bỏ ghim"),
    "teacherLiveWatching": MessageLookupByLibrary.simpleMessage("đang xem"),
    "teacherLiveYourCamera": MessageLookupByLibrary.simpleMessage(
      "Camera của bạn",
    ),
    "teacherLoadingContent": MessageLookupByLibrary.simpleMessage(
      "Đang tải nội dung",
    ),
    "teacherManageAcceptedRate": MessageLookupByLibrary.simpleMessage(
      "đạt hết test",
    ),
    "teacherManageAttempts": m650,
    "teacherManageAutoZero": MessageLookupByLibrary.simpleMessage(
      "0 điểm tự động",
    ),
    "teacherManageAwaiting": MessageLookupByLibrary.simpleMessage("chờ chốt"),
    "teacherManageClose": MessageLookupByLibrary.simpleMessage("Đóng nhận bài"),
    "teacherManageCloseConfirm": MessageLookupByLibrary.simpleMessage(
      "Đóng nhận bài?",
    ),
    "teacherManageCloseHint": MessageLookupByLibrary.simpleMessage(
      "Ngừng nhận bài ngay, bài đang chấm vẫn chấm tiếp",
    ),
    "teacherManageCloseMessage": MessageLookupByLibrary.simpleMessage(
      "Học viên không nộp thêm được, trừ người có gia hạn riêng còn hiệu lực.",
    ),
    "teacherManageClosedToast": MessageLookupByLibrary.simpleMessage(
      "Đã đóng nhận bài",
    ),
    "teacherManageCopyTitle": MessageLookupByLibrary.simpleMessage(
      "Tên bản sao",
    ),
    "teacherManageDuplicate": MessageLookupByLibrary.simpleMessage(
      "Nhân bản sang lớp khác",
    ),
    "teacherManageDuplicateHint": MessageLookupByLibrary.simpleMessage(
      "Sao chép đề và test case, không sao chép bài nộp",
    ),
    "teacherManageDuplicateTitle": MessageLookupByLibrary.simpleMessage(
      "Nhân bản bài tập",
    ),
    "teacherManageDuplicatedToast": m651,
    "teacherManageErrAlreadyClosed": MessageLookupByLibrary.simpleMessage(
      "Bài tập đã đóng nhận bài.",
    ),
    "teacherManageErrClosed": MessageLookupByLibrary.simpleMessage(
      "Bài tập đã đóng, không nhận bài nộp mới.",
    ),
    "teacherManageErrDeadlinePassed": MessageLookupByLibrary.simpleMessage(
      "Bài tập đã quá hạn nộp.",
    ),
    "teacherManageErrDueInPast": MessageLookupByLibrary.simpleMessage(
      "Hạn nộp phải ở tương lai.",
    ),
    "teacherManageErrExtendNotLater": MessageLookupByLibrary.simpleMessage(
      "Hạn mới phải sau hạn nộp hiện tại.",
    ),
    "teacherManageErrExtensionExists": MessageLookupByLibrary.simpleMessage(
      "Đã có một yêu cầu gia hạn đang chờ duyệt.",
    ),
    "teacherManageErrExtensionNotPending": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu gia hạn đã được xử lý.",
    ),
    "teacherManageErrExtensionTooLong": MessageLookupByLibrary.simpleMessage(
      "Chỉ gia hạn tối đa 30 ngày sau hạn nộp.",
    ),
    "teacherManageErrExtensionUntil": MessageLookupByLibrary.simpleMessage(
      "Hạn mới phải sau hạn nộp hiện tại và ở tương lai.",
    ),
    "teacherManageErrNoClass": MessageLookupByLibrary.simpleMessage(
      "Bài tập không gắn với lớp nào nên không có danh sách học viên.",
    ),
    "teacherManageErrNoDeadline": MessageLookupByLibrary.simpleMessage(
      "Bài tập không có hạn nộp nên không cần gia hạn.",
    ),
    "teacherManageErrNoTestCases": MessageLookupByLibrary.simpleMessage(
      "Bài lập trình cần ít nhất một test case.",
    ),
    "teacherManageErrNotAutoJudged": MessageLookupByLibrary.simpleMessage(
      "Chỉ bài lập trình chấm bằng test mới chấm lại được.",
    ),
    "teacherManageErrNotClosed": MessageLookupByLibrary.simpleMessage(
      "Bài tập đang mở nhận bài.",
    ),
    "teacherManageErrNotOverdue": MessageLookupByLibrary.simpleMessage(
      "Chỉ cho 0 điểm khi đã hết hạn nộp (kể cả ân hạn và thời gian nộp muộn) hoặc bài đã đóng.",
    ),
    "teacherManageErrNotPublished": MessageLookupByLibrary.simpleMessage(
      "Bài tập chưa công bố.",
    ),
    "teacherManageErrNothingToRemind": MessageLookupByLibrary.simpleMessage(
      "Không còn học viên nào chưa nộp để nhắc.",
    ),
    "teacherManageErrReminderCooldown": MessageLookupByLibrary.simpleMessage(
      "Học viên vừa được nhắc, chỉ nhắc lại được sau 24 giờ.",
    ),
    "teacherManageErrStudentNotInClass": MessageLookupByLibrary.simpleMessage(
      "Học viên không thuộc lớp của bài tập.",
    ),
    "teacherManageExtApprove": MessageLookupByLibrary.simpleMessage("Duyệt"),
    "teacherManageExtApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt",
    ),
    "teacherManageExtApprovedToast": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt gia hạn",
    ),
    "teacherManageExtDone": MessageLookupByLibrary.simpleMessage("Đã xử lý"),
    "teacherManageExtEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có yêu cầu gia hạn.",
    ),
    "teacherManageExtHandle": MessageLookupByLibrary.simpleMessage("Xử lý"),
    "teacherManageExtNote": MessageLookupByLibrary.simpleMessage(
      "Ghi chú (không bắt buộc)",
    ),
    "teacherManageExtPending": m652,
    "teacherManageExtReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherManageExtRejected": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherManageExtRejectedToast": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối gia hạn",
    ),
    "teacherManageExtRow": m653,
    "teacherManageExtSent": m654,
    "teacherManageExtSheetTitle": m655,
    "teacherManageExtUntil": MessageLookupByLibrary.simpleMessage("Cho đến"),
    "teacherManageExtUntilHint": MessageLookupByLibrary.simpleMessage(
      "Có thể đổi, tối đa 30 ngày sau hạn",
    ),
    "teacherManageExtendAll": MessageLookupByLibrary.simpleMessage(
      "Gia hạn chung",
    ),
    "teacherManageExtendAllHint": MessageLookupByLibrary.simpleMessage(
      "Dời hạn cho cả lớp",
    ),
    "teacherManageExtendTitle": MessageLookupByLibrary.simpleMessage(
      "Gia hạn chung",
    ),
    "teacherManageExtendedToast": m656,
    "teacherManageExtensionActive": m657,
    "teacherManageExtensionCount": MessageLookupByLibrary.simpleMessage(
      "xin gia hạn",
    ),
    "teacherManageExtensionPending": m658,
    "teacherManageFailedTests": MessageLookupByLibrary.simpleMessage(
      "Test sai nhiều nhất",
    ),
    "teacherManageFinalizeAcceptedOnly": MessageLookupByLibrary.simpleMessage(
      "Chỉ chốt bài đạt toàn bộ test",
    ),
    "teacherManageFinalizeCount": m659,
    "teacherManageFinalizeCreate": MessageLookupByLibrary.simpleMessage(
      "Sẽ chốt theo điểm máy chấm",
    ),
    "teacherManageFinalizeKeep": MessageLookupByLibrary.simpleMessage(
      "Giữ điểm đã chấm tay",
    ),
    "teacherManageFinalizeNote": MessageLookupByLibrary.simpleMessage(
      "Điểm đã chốt không bị chấm lại khi sửa test case.",
    ),
    "teacherManageFinalizeNothing": MessageLookupByLibrary.simpleMessage(
      "Không có bài nào để chốt.",
    ),
    "teacherManageFinalizePreview": MessageLookupByLibrary.simpleMessage(
      "Xem trước, chưa có gì thay đổi",
    ),
    "teacherManageFinalizeReplace": MessageLookupByLibrary.simpleMessage(
      "Thay điểm 0 tự động",
    ),
    "teacherManageFinalizeSkipped": MessageLookupByLibrary.simpleMessage(
      "Bỏ qua",
    ),
    "teacherManageFinalizeTitle": m660,
    "teacherManageFinalizedToast": m661,
    "teacherManageKindCode": MessageLookupByLibrary.simpleMessage("Bài code"),
    "teacherManageKindEssay": MessageLookupByLibrary.simpleMessage("Tự luận"),
    "teacherManageKindQuiz": MessageLookupByLibrary.simpleMessage(
      "Trắc nghiệm",
    ),
    "teacherManageLate": MessageLookupByLibrary.simpleMessage("muộn"),
    "teacherManageLateCount": MessageLookupByLibrary.simpleMessage("nộp muộn"),
    "teacherManageMenuTitle": MessageLookupByLibrary.simpleMessage("Bài tập"),
    "teacherManageNewDeadline": MessageLookupByLibrary.simpleMessage("Hạn mới"),
    "teacherManageNewDeadlineRequired": MessageLookupByLibrary.simpleMessage(
      "Chọn hạn mới.",
    ),
    "teacherManageNoGraded": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài nào được chấm.",
    ),
    "teacherManageNoTargetClass": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa quản lý lớp nào khác.",
    ),
    "teacherManageNotSubmittedSection": m662,
    "teacherManageQualityCompile": m663,
    "teacherManageQualityHotspot": m664,
    "teacherManageQualityLowAccepted": m665,
    "teacherManageQualityTitle": MessageLookupByLibrary.simpleMessage(
      "Cần xem lại đề",
    ),
    "teacherManageReadOnly": MessageLookupByLibrary.simpleMessage(
      "Bạn chỉ có quyền xem bài này.",
    ),
    "teacherManageRegrade": MessageLookupByLibrary.simpleMessage("Chấm lại"),
    "teacherManageRegradeConfirm": MessageLookupByLibrary.simpleMessage(
      "Chấm lại bài nộp?",
    ),
    "teacherManageRegradeFinalized": m666,
    "teacherManageRegradeHint": MessageLookupByLibrary.simpleMessage(
      "Chấm lại bài chưa chốt theo test case hiện tại",
    ),
    "teacherManageRegradeToast": m667,
    "teacherManageRegrading": MessageLookupByLibrary.simpleMessage(
      "Đang chấm lại sau khi sửa test case",
    ),
    "teacherManageRemind": MessageLookupByLibrary.simpleMessage("Nhắc"),
    "teacherManageRemindAgainAt": m668,
    "teacherManageRemindAll": m669,
    "teacherManageRemindSkipped": m670,
    "teacherManageRemindedOn": m671,
    "teacherManageRemindedToast": m672,
    "teacherManageReopen": MessageLookupByLibrary.simpleMessage(
      "Mở lại nhận bài",
    ),
    "teacherManageReopenHint": MessageLookupByLibrary.simpleMessage(
      "Học viên nộp lại được tới hạn nộp",
    ),
    "teacherManageReopenedToast": MessageLookupByLibrary.simpleMessage(
      "Đã mở lại nhận bài",
    ),
    "teacherManageRosterEmpty": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có học viên.",
    ),
    "teacherManageScoreDistribution": MessageLookupByLibrary.simpleMessage(
      "Phân bố điểm",
    ),
    "teacherManageStateFinalized": MessageLookupByLibrary.simpleMessage(
      "đã chốt",
    ),
    "teacherManageStateJudgeError": MessageLookupByLibrary.simpleMessage(
      "Lỗi chấm",
    ),
    "teacherManageStateJudging": MessageLookupByLibrary.simpleMessage(
      "Đang chấm",
    ),
    "teacherManageStateManual": MessageLookupByLibrary.simpleMessage(
      "Cần chấm tay",
    ),
    "teacherManageStateStuck": MessageLookupByLibrary.simpleMessage(
      "Kẹt khi chấm",
    ),
    "teacherManageStatusPastDue": MessageLookupByLibrary.simpleMessage(
      "Quá hạn",
    ),
    "teacherManageStatusScheduled": MessageLookupByLibrary.simpleMessage(
      "Chưa mở",
    ),
    "teacherManageSubmittedOn": m673,
    "teacherManageTabExtensions": MessageLookupByLibrary.simpleMessage(
      "Gia hạn",
    ),
    "teacherManageTabStats": MessageLookupByLibrary.simpleMessage("Thống kê"),
    "teacherManageTabStudents": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "teacherManageTargetClass": MessageLookupByLibrary.simpleMessage(
      "Lớp đích",
    ),
    "teacherManageTestFailed": m674,
    "teacherManageTestHidden": MessageLookupByLibrary.simpleMessage("ẩn"),
    "teacherManageTestNumber": m675,
    "teacherManageTests": m676,
    "teacherManageUndoZero": MessageLookupByLibrary.simpleMessage("Hoàn tác"),
    "teacherManageUndoZeroToast": MessageLookupByLibrary.simpleMessage(
      "Đã gỡ điểm 0",
    ),
    "teacherManageView": MessageLookupByLibrary.simpleMessage("Xem"),
    "teacherManageZero": MessageLookupByLibrary.simpleMessage(
      "Cho 0 điểm học viên chưa nộp",
    ),
    "teacherManageZeroAction": MessageLookupByLibrary.simpleMessage(
      "Cho 0 điểm",
    ),
    "teacherManageZeroConfirm": m677,
    "teacherManageZeroHint": MessageLookupByLibrary.simpleMessage(
      "Chỉ khi đã quá hạn",
    ),
    "teacherManageZeroMessage": MessageLookupByLibrary.simpleMessage(
      "Học viên chưa nộp sau hạn nhận 0 điểm. Hoàn tác được từng người trong danh sách.",
    ),
    "teacherManageZeroToast": m678,
    "teacherMessagesChooseStudent": MessageLookupByLibrary.simpleMessage(
      "Chọn học viên",
    ),
    "teacherMessagesConversation": MessageLookupByLibrary.simpleMessage(
      "Hội thoại",
    ),
    "teacherMessagesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Chọn học viên trong lớp hoặc khóa học để trao đổi bài học.",
    ),
    "teacherMessagesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu một cuộc trò chuyện",
    ),
    "teacherMessagesNew": MessageLookupByLibrary.simpleMessage("Tin nhắn mới"),
    "teacherMessagesNoMessages": MessageLookupByLibrary.simpleMessage(
      "Chưa có tin nhắn",
    ),
    "teacherMessagesSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm cuộc trò chuyện",
    ),
    "teacherMinTwoChars": MessageLookupByLibrary.simpleMessage(
      "Nhập ít nhất 2 ký tự",
    ),
    "teacherMoneyHide": MessageLookupByLibrary.simpleMessage("Ẩn số tiền"),
    "teacherMoneyShow": MessageLookupByLibrary.simpleMessage("Hiện số tiền"),
    "teacherMoveDown": MessageLookupByLibrary.simpleMessage("Di chuyển xuống"),
    "teacherMoveUp": MessageLookupByLibrary.simpleMessage("Di chuyển lên"),
    "teacherNameLength3": MessageLookupByLibrary.simpleMessage(
      "Tên từ 3 đến 255 ký tự",
    ),
    "teacherNavAccount": MessageLookupByLibrary.simpleMessage("Tài khoản"),
    "teacherNavClasses": MessageLookupByLibrary.simpleMessage("Lớp"),
    "teacherNavCourses": MessageLookupByLibrary.simpleMessage("Khoá học"),
    "teacherNavSchedule": MessageLookupByLibrary.simpleMessage("Lịch"),
    "teacherNavToday": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "teacherNext": MessageLookupByLibrary.simpleMessage("Tiếp"),
    "teacherNextPage": MessageLookupByLibrary.simpleMessage("Trang sau"),
    "teacherOutlineActions": MessageLookupByLibrary.simpleMessage("Thao tác"),
    "teacherOutlineAddLesson": MessageLookupByLibrary.simpleMessage(
      "Thêm bài học",
    ),
    "teacherOutlineAddLessonToSection": MessageLookupByLibrary.simpleMessage(
      "Thêm bài vào chương",
    ),
    "teacherOutlineAddSection": MessageLookupByLibrary.simpleMessage(
      "Thêm chương",
    ),
    "teacherOutlineDeleteLessonBody": m679,
    "teacherOutlineDeleteLessonTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa bài học?",
    ),
    "teacherOutlineDeleteSectionBody": m680,
    "teacherOutlineDeleteSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa chương?",
    ),
    "teacherOutlineEditInfo": MessageLookupByLibrary.simpleMessage(
      "Sửa thông tin",
    ),
    "teacherOutlineEditLesson": MessageLookupByLibrary.simpleMessage(
      "Sửa bài học",
    ),
    "teacherOutlineEditSection": MessageLookupByLibrary.simpleMessage(
      "Sửa chương",
    ),
    "teacherOutlineEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có chương. Thêm chương đầu tiên để bắt đầu soạn giáo trình.",
    ),
    "teacherOutlineHintReadOnly": MessageLookupByLibrary.simpleMessage(
      "Mở từng chương để xem các bài học và học liệu.",
    ),
    "teacherOutlineHintWritable": MessageLookupByLibrary.simpleMessage(
      "Sắp xếp kiến thức theo từng chương. Mở bài học để soạn nội dung.",
    ),
    "teacherOutlineReadOnlyBody": MessageLookupByLibrary.simpleMessage(
      "Giáo trình chỉ đọc theo trạng thái hiện tại của khóa.",
    ),
    "teacherOutlineReadOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "Chỉ xem giáo trình",
    ),
    "teacherOutlineSummary": m681,
    "teacherPage": m682,
    "teacherPageNumber": m683,
    "teacherPageOf": m684,
    "teacherPeopleAddMember": MessageLookupByLibrary.simpleMessage(
      "Thêm thành viên",
    ),
    "teacherPeopleChoose": MessageLookupByLibrary.simpleMessage(
      "Chọn người phù hợp",
    ),
    "teacherPeopleEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có thành viên.",
    ),
    "teacherPeopleFieldKeyword": MessageLookupByLibrary.simpleMessage(
      "Từ khóa",
    ),
    "teacherPeopleFieldRole": MessageLookupByLibrary.simpleMessage("Vai trò"),
    "teacherPeopleFindStudent": MessageLookupByLibrary.simpleMessage(
      "Tìm học viên theo tên",
    ),
    "teacherPeopleFindTeacher": MessageLookupByLibrary.simpleMessage(
      "Tìm giáo viên theo tên",
    ),
    "teacherPeopleKeywordRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập tên cần tìm.",
    ),
    "teacherPeopleMemberFallback": MessageLookupByLibrary.simpleMessage(
      "Thành viên",
    ),
    "teacherPeopleNoMatch": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy người có thể thêm.",
    ),
    "teacherPeopleNotChosen": MessageLookupByLibrary.simpleMessage(
      "Chưa chọn người.",
    ),
    "teacherPeopleRemove": MessageLookupByLibrary.simpleMessage("Xóa khỏi lớp"),
    "teacherPeopleRemoveConfirm": MessageLookupByLibrary.simpleMessage(
      "Xóa người này khỏi lớp?",
    ),
    "teacherPeopleRoleInvalid": MessageLookupByLibrary.simpleMessage(
      "Vai trò phải là primary hoặc assistant.",
    ),
    "teacherPreviewBanner": MessageLookupByLibrary.simpleMessage(
      "Dữ liệu mẫu · Chỉ xem giao diện",
    ),
    "teacherPrevious": MessageLookupByLibrary.simpleMessage("Trước"),
    "teacherPreviousPage": MessageLookupByLibrary.simpleMessage("Trang trước"),
    "teacherProcessing": MessageLookupByLibrary.simpleMessage("Đang xử lý…"),
    "teacherProfessionalExperienceInvalid":
        MessageLookupByLibrary.simpleMessage("Nhập số nguyên từ 0."),
    "teacherProfessionalFieldRequired": MessageLookupByLibrary.simpleMessage(
      "Vui lòng bổ sung thông tin này.",
    ),
    "teacherProfessionalIntro": MessageLookupByLibrary.simpleMessage(
      "Hoàn thiện thông tin chuyên môn để gửi hồ sơ xét duyệt giáo viên.",
    ),
    "teacherProfessionalNeedsInfo": MessageLookupByLibrary.simpleMessage(
      "Cần bổ sung",
    ),
    "teacherProfessionalRejectedNote": MessageLookupByLibrary.simpleMessage(
      "Lưu thay đổi chưa nộp lại hồ sơ. Quay lại trang trạng thái để gửi xét duyệt.",
    ),
    "teacherProfessionalSave": MessageLookupByLibrary.simpleMessage(
      "Lưu hồ sơ",
    ),
    "teacherProfessionalSubmit": MessageLookupByLibrary.simpleMessage(
      "Gửi hồ sơ",
    ),
    "teacherProfessionalTitle": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ nghề nghiệp",
    ),
    "teacherProfessionalUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ chưa lưu",
    ),
    "teacherPublicAbout": MessageLookupByLibrary.simpleMessage("Giới thiệu"),
    "teacherPublicCourseSub": m685,
    "teacherPublicCourses": MessageLookupByLibrary.simpleMessage("khoá"),
    "teacherPublicCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "teacherPublicEdit": MessageLookupByLibrary.simpleMessage(
      "Sửa hồ sơ giảng dạy",
    ),
    "teacherPublicFree": MessageLookupByLibrary.simpleMessage("Miễn phí"),
    "teacherPublicHidden": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ đang ẩn: học viên chỉ thấy tên và khoá đã xuất bản.",
    ),
    "teacherPublicNoCourses": MessageLookupByLibrary.simpleMessage(
      "Chưa có khoá đã xuất bản",
    ),
    "teacherPublicNoReviews": MessageLookupByLibrary.simpleMessage(
      "Chưa có đánh giá",
    ),
    "teacherPublicReviews": MessageLookupByLibrary.simpleMessage("đánh giá"),
    "teacherPublicReviewsTitle": MessageLookupByLibrary.simpleMessage(
      "Đánh giá",
    ),
    "teacherPublicStudents": MessageLookupByLibrary.simpleMessage("học viên"),
    "teacherPublicYears": m686,
    "teacherQuestionAcceptedAnswers": MessageLookupByLibrary.simpleMessage(
      "Các đáp án được chấp nhận",
    ),
    "teacherQuestionAddAnswer": MessageLookupByLibrary.simpleMessage(
      "Thêm đáp án",
    ),
    "teacherQuestionAnswer": m687,
    "teacherQuestionAnswersRequired": MessageLookupByLibrary.simpleMessage(
      "Nhập nội dung tất cả đáp án",
    ),
    "teacherQuestionAtLeastOneCorrect": MessageLookupByLibrary.simpleMessage(
      "Chọn ít nhất một đáp án đúng",
    ),
    "teacherQuestionDeleteAnswer": m688,
    "teacherQuestionEssayNote": MessageLookupByLibrary.simpleMessage(
      "Backend chưa hỗ trợ chấm thủ công câu tự luận trong quiz. Không dùng câu này để hứa hẹn luồng chấm tay.",
    ),
    "teacherQuestionExactlyOneCorrect": MessageLookupByLibrary.simpleMessage(
      "Chọn đúng một đáp án đúng",
    ),
    "teacherQuestionExplanation": MessageLookupByLibrary.simpleMessage(
      "Giải thích đáp án",
    ),
    "teacherQuestionField": MessageLookupByLibrary.simpleMessage("Câu hỏi"),
    "teacherQuestionMarkCorrect": MessageLookupByLibrary.simpleMessage(
      "Đánh dấu đáp án đúng",
    ),
    "teacherQuestionPoints": MessageLookupByLibrary.simpleMessage("Điểm"),
    "teacherQuestionPointsPositive": MessageLookupByLibrary.simpleMessage(
      "Điểm phải lớn hơn 0",
    ),
    "teacherQuestionTrueFalseTwo": MessageLookupByLibrary.simpleMessage(
      "Câu đúng/sai cần hai đáp án",
    ),
    "teacherQuestionTypeEssay": MessageLookupByLibrary.simpleMessage("Tự luận"),
    "teacherQuestionTypeField": MessageLookupByLibrary.simpleMessage(
      "Loại câu hỏi",
    ),
    "teacherQuestionTypeFillBlank": MessageLookupByLibrary.simpleMessage(
      "Điền chỗ trống",
    ),
    "teacherQuestionTypeMultiple": MessageLookupByLibrary.simpleMessage(
      "Nhiều đáp án",
    ),
    "teacherQuestionTypeSingle": MessageLookupByLibrary.simpleMessage(
      "Một đáp án",
    ),
    "teacherQuestionTypeTrueFalse": MessageLookupByLibrary.simpleMessage(
      "Đúng / Sai",
    ),
    "teacherQuizAddQuestion": MessageLookupByLibrary.simpleMessage(
      "Thêm câu hỏi",
    ),
    "teacherQuizCreate": MessageLookupByLibrary.simpleMessage("Tạo quiz"),
    "teacherQuizDeleteQuestion": MessageLookupByLibrary.simpleMessage(
      "Xóa câu hỏi",
    ),
    "teacherQuizDeleteQuestionBody": MessageLookupByLibrary.simpleMessage(
      "Câu hỏi và đáp án sẽ bị xóa khỏi quiz.",
    ),
    "teacherQuizDeleteQuestionTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa câu hỏi?",
    ),
    "teacherQuizEditQuestion": MessageLookupByLibrary.simpleMessage(
      "Sửa câu hỏi",
    ),
    "teacherQuizEditSettings": MessageLookupByLibrary.simpleMessage(
      "Sửa cấu hình quiz",
    ),
    "teacherQuizEditorTitle": MessageLookupByLibrary.simpleMessage("Soạn quiz"),
    "teacherQuizExplanation": m689,
    "teacherQuizFieldAttempts": MessageLookupByLibrary.simpleMessage(
      "Số lượt làm tối đa",
    ),
    "teacherQuizFieldPass": MessageLookupByLibrary.simpleMessage(
      "Điểm đạt (%)",
    ),
    "teacherQuizFieldTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Giới hạn thời gian (phút, tùy chọn)",
    ),
    "teacherQuizFieldTitle": MessageLookupByLibrary.simpleMessage("Tên quiz"),
    "teacherQuizIntro": MessageLookupByLibrary.simpleMessage(
      "Tạo cấu hình trước, sau đó thêm câu hỏi. Quiz chỉ gắn vào nội dung bài học sau khi bạn lưu tại màn trước.",
    ),
    "teacherQuizManageDelete": MessageLookupByLibrary.simpleMessage("Xoá quiz"),
    "teacherQuizManageDeleteBody": MessageLookupByLibrary.simpleMessage(
      "Quiz sẽ bị gỡ khỏi các bài học đang dùng. Thao tác này không hoàn tác được.",
    ),
    "teacherQuizManageDeleteBodyAttempts": m690,
    "teacherQuizManageDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Không xoá được",
    ),
    "teacherQuizManageDeleteHint": MessageLookupByLibrary.simpleMessage(
      "Gỡ khỏi bài học, mất các lượt làm",
    ),
    "teacherQuizManageDeleteTitle": m691,
    "teacherQuizManageDuplicate": MessageLookupByLibrary.simpleMessage(
      "Nhân bản",
    ),
    "teacherQuizManageDuplicateFailed": MessageLookupByLibrary.simpleMessage(
      "Không nhân bản được",
    ),
    "teacherQuizManageDuplicateHint": MessageLookupByLibrary.simpleMessage(
      "Tạo bản sao để sửa riêng",
    ),
    "teacherQuizManageDuplicated": MessageLookupByLibrary.simpleMessage(
      "Đã tạo bản sao. Bạn đang sửa bản sao.",
    ),
    "teacherQuizManageErrContest": MessageLookupByLibrary.simpleMessage(
      "Quiz đang được dùng cho một cuộc thi đang chờ duyệt, đã công bố hoặc đã huỷ.",
    ),
    "teacherQuizManageErrForbidden": MessageLookupByLibrary.simpleMessage(
      "Chỉ người tạo quiz, giảng viên của khoá học hoặc admin được thao tác.",
    ),
    "teacherQuizManageErrLessonLocked": MessageLookupByLibrary.simpleMessage(
      "Bài học đang bị khoá nên chưa thay đổi được quiz.",
    ),
    "teacherQuizManageErrPendingReview": MessageLookupByLibrary.simpleMessage(
      "Khoá học đang chờ duyệt. Rút yêu cầu duyệt trên web rồi thử lại.",
    ),
    "teacherQuizManageMore": MessageLookupByLibrary.simpleMessage(
      "Thao tác quiz",
    ),
    "teacherQuizMinutesError": MessageLookupByLibrary.simpleMessage(
      "Nhập số phút lớn hơn 0",
    ),
    "teacherQuizNoQuestions": MessageLookupByLibrary.simpleMessage(
      "Chưa có câu hỏi. Học viên chưa thể làm quiz này.",
    ),
    "teacherQuizPick": MessageLookupByLibrary.simpleMessage("Chọn quiz này"),
    "teacherQuizQuestionActions": MessageLookupByLibrary.simpleMessage(
      "Thao tác câu hỏi",
    ),
    "teacherQuizQuestionMeta": m692,
    "teacherQuizSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Cấu hình quiz",
    ),
    "teacherQuizShowCorrect": MessageLookupByLibrary.simpleMessage(
      "Cho xem đáp án sau khi nộp",
    ),
    "teacherQuizShuffleAnswers": MessageLookupByLibrary.simpleMessage(
      "Trộn đáp án",
    ),
    "teacherQuizShuffleQuestions": MessageLookupByLibrary.simpleMessage(
      "Trộn câu hỏi",
    ),
    "teacherQuizSummary": m693,
    "teacherQuizUnlimited": MessageLookupByLibrary.simpleMessage(
      "không giới hạn",
    ),
    "teacherRange0To100": MessageLookupByLibrary.simpleMessage(
      "Nhập từ 0 đến 100",
    ),
    "teacherRange1To100": MessageLookupByLibrary.simpleMessage(
      "Nhập từ 1 đến 100",
    ),
    "teacherReminderBeforeList": m694,
    "teacherReminderEventAssignment": MessageLookupByLibrary.simpleMessage(
      "Bài tập",
    ),
    "teacherReminderEventClass": MessageLookupByLibrary.simpleMessage(
      "Buổi học",
    ),
    "teacherReminderEventLivestream": MessageLookupByLibrary.simpleMessage(
      "Livestream",
    ),
    "teacherReminderEventQuiz": MessageLookupByLibrary.simpleMessage(
      "Bài kiểm tra",
    ),
    "teacherReminderFooter": MessageLookupByLibrary.simpleMessage(
      "Nhắc hiện trong hộp thông báo của app. Đổi mốc có hiệu lực sau khoảng 1 phút.",
    ),
    "teacherReminderGroupBeforeStart": MessageLookupByLibrary.simpleMessage(
      "Nhắc trước giờ bắt đầu",
    ),
    "teacherReminderGroupNotSent": MessageLookupByLibrary.simpleMessage(
      "Chưa gửi nhắc",
    ),
    "teacherReminderNotSentHint": MessageLookupByLibrary.simpleMessage(
      "Lưu cài đặt, hệ thống chưa gửi nhắc loại này",
    ),
    "teacherReminderOff": MessageLookupByLibrary.simpleMessage("Đang tắt"),
    "teacherReminderOffsetDays": m695,
    "teacherReminderOffsetHours": m696,
    "teacherReminderOffsetMinutes": m697,
    "teacherReminderPickBefore": MessageLookupByLibrary.simpleMessage(
      "Nhắc trước",
    ),
    "teacherReminderSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "teacherReminderSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Không lưu được, đã trả về cài đặt cũ",
    ),
    "teacherReminderSheetClass": MessageLookupByLibrary.simpleMessage(
      "Nhắc buổi học",
    ),
    "teacherReminderSheetHint": MessageLookupByLibrary.simpleMessage(
      "Chọn một hoặc nhiều mốc",
    ),
    "teacherReminderSheetLivestream": MessageLookupByLibrary.simpleMessage(
      "Nhắc livestream",
    ),
    "teacherRemindersEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có cấu hình nhắc lịch từ máy chủ.",
    ),
    "teacherRemindersTitle": MessageLookupByLibrary.simpleMessage("Nhắc lịch"),
    "teacherRequestApproved": MessageLookupByLibrary.simpleMessage("Đã duyệt"),
    "teacherRequestCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "teacherRequestPending": MessageLookupByLibrary.simpleMessage("Chờ duyệt"),
    "teacherRequestRejected": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherResourceEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có nội dung phù hợp. Quay lại để soạn nội dung mới.",
    ),
    "teacherResourceExerciseTitle": MessageLookupByLibrary.simpleMessage(
      "Thư viện bài lập trình",
    ),
    "teacherResourceQuestionCount": m698,
    "teacherResourceQuizTitle": MessageLookupByLibrary.simpleMessage(
      "Quiz trong bài học",
    ),
    "teacherReviewArchivedHint": MessageLookupByLibrary.simpleMessage(
      "Khóa đã lưu trữ; nội dung chỉ đọc.",
    ),
    "teacherReviewDraftHint": MessageLookupByLibrary.simpleMessage(
      "Hoàn thiện thông tin và giáo trình trước khi gửi duyệt. Khóa chỉ được xuất bản sau khi được duyệt.",
    ),
    "teacherReviewPendingHint": MessageLookupByLibrary.simpleMessage(
      "Khóa đang chờ duyệt. Rút yêu cầu nếu bạn cần chỉnh sửa.",
    ),
    "teacherReviewRejectionReason": m699,
    "teacherReviewSubmit": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra và gửi duyệt",
    ),
    "teacherReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Trạng thái xét duyệt",
    ),
    "teacherReviewWithdraw": MessageLookupByLibrary.simpleMessage(
      "Rút yêu cầu duyệt",
    ),
    "teacherRoleAssistant": MessageLookupByLibrary.simpleMessage("Trợ giảng"),
    "teacherRoleConfirm": MessageLookupByLibrary.simpleMessage("Đồng ý"),
    "teacherRoleConfirmMessage": m700,
    "teacherRoleConfirmNoPrimary": m701,
    "teacherRoleConfirmTitle": m702,
    "teacherRoleForbidden": MessageLookupByLibrary.simpleMessage(
      "Chỉ quản trị tổ chức mới đổi được giáo viên chính.",
    ),
    "teacherRoleMakePrimary": MessageLookupByLibrary.simpleMessage(
      "Đặt làm giáo viên chính",
    ),
    "teacherRoleMakePrimaryHint": m703,
    "teacherRolePersonalOnly": MessageLookupByLibrary.simpleMessage(
      "Lớp cá nhân không đổi được giáo viên chính.",
    ),
    "teacherRolePrimary": MessageLookupByLibrary.simpleMessage(
      "Giáo viên chính",
    ),
    "teacherRolePromoted": MessageLookupByLibrary.simpleMessage(
      "Đã đổi giáo viên chính",
    ),
    "teacherRoleRemove": MessageLookupByLibrary.simpleMessage("Gỡ khỏi lớp"),
    "teacherRoleSwitcherRetry": m704,
    "teacherRoomChoose": MessageLookupByLibrary.simpleMessage("Chọn phòng"),
    "teacherRoomInherited": MessageLookupByLibrary.simpleMessage(
      "Dùng phòng của lớp",
    ),
    "teacherRoomLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Không tải được phòng",
    ),
    "teacherRoomNone": MessageLookupByLibrary.simpleMessage("Không có phòng"),
    "teacherRoomUnavailable": MessageLookupByLibrary.simpleMessage(
      "Phòng hiện tại không khả dụng",
    ),
    "teacherSaveFailed": m705,
    "teacherSaving": MessageLookupByLibrary.simpleMessage("Đang lưu…"),
    "teacherSchedAbsence": MessageLookupByLibrary.simpleMessage("Xin vắng"),
    "teacherSchedAttendance": MessageLookupByLibrary.simpleMessage("Điểm danh"),
    "teacherSchedCancelMessage": MessageLookupByLibrary.simpleMessage(
      "Học sinh và phụ huynh sẽ thấy buổi đã huỷ.",
    ),
    "teacherSchedCancelSession": MessageLookupByLibrary.simpleMessage(
      "Huỷ buổi",
    ),
    "teacherSchedCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Huỷ buổi học này?",
    ),
    "teacherSchedCancelled": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "teacherSchedClass": MessageLookupByLibrary.simpleMessage("Lớp"),
    "teacherSchedClassLives": MessageLookupByLibrary.simpleMessage(
      "Các buổi live của lớp",
    ),
    "teacherSchedConflict": MessageLookupByLibrary.simpleMessage("Trùng giờ"),
    "teacherSchedContent": MessageLookupByLibrary.simpleMessage("Nội dung"),
    "teacherSchedCreateLive": MessageLookupByLibrary.simpleMessage(
      "Lên lịch buổi live",
    ),
    "teacherSchedDate": MessageLookupByLibrary.simpleMessage("Ngày"),
    "teacherSchedDelete": MessageLookupByLibrary.simpleMessage("Xoá"),
    "teacherSchedDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Các buổi mới sẽ không còn được tạo từ lịch này.",
    ),
    "teacherSchedDeleteRecurring": MessageLookupByLibrary.simpleMessage(
      "Xoá lịch cố định",
    ),
    "teacherSchedDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xoá lịch cố định này?",
    ),
    "teacherSchedDone": MessageLookupByLibrary.simpleMessage("Đã xong"),
    "teacherSchedEditAttendance": MessageLookupByLibrary.simpleMessage(
      "Sửa điểm danh",
    ),
    "teacherSchedEditSession": MessageLookupByLibrary.simpleMessage("Sửa buổi"),
    "teacherSchedEmpty": MessageLookupByLibrary.simpleMessage("Không có buổi"),
    "teacherSchedEndAfterStart": MessageLookupByLibrary.simpleMessage(
      "Giờ kết thúc phải sau giờ bắt đầu.",
    ),
    "teacherSchedEndTime": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "teacherSchedFutureOnly": MessageLookupByLibrary.simpleMessage(
      "Chọn thời điểm trong tương lai.",
    ),
    "teacherSchedHeadcount": MessageLookupByLibrary.simpleMessage("Sĩ số"),
    "teacherSchedInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "teacherSchedKeepSession": MessageLookupByLibrary.simpleMessage("Giữ buổi"),
    "teacherSchedLiveBtn": MessageLookupByLibrary.simpleMessage("Live"),
    "teacherSchedLiveNewTitle": MessageLookupByLibrary.simpleMessage(
      "Buổi live mới",
    ),
    "teacherSchedLiveNotStarted": MessageLookupByLibrary.simpleMessage(
      "Chưa bắt đầu",
    ),
    "teacherSchedLiveOfClass": MessageLookupByLibrary.simpleMessage(
      "Buổi live của lớp",
    ),
    "teacherSchedLiveScheduled": MessageLookupByLibrary.simpleMessage(
      "Đã lên lịch buổi live",
    ),
    "teacherSchedLiveTitleField": MessageLookupByLibrary.simpleMessage(
      "Tiêu đề",
    ),
    "teacherSchedLocation": MessageLookupByLibrary.simpleMessage(
      "Địa điểm (tuỳ chọn)",
    ),
    "teacherSchedMore": MessageLookupByLibrary.simpleMessage("Thêm"),
    "teacherSchedNewLive": MessageLookupByLibrary.simpleMessage("Buổi live"),
    "teacherSchedOnline": MessageLookupByLibrary.simpleMessage("Trực tuyến"),
    "teacherSchedOpenLive": MessageLookupByLibrary.simpleMessage(
      "Mở buổi live",
    ),
    "teacherSchedPickClass": MessageLookupByLibrary.simpleMessage("Chọn lớp"),
    "teacherSchedProjected": MessageLookupByLibrary.simpleMessage("Dự kiến"),
    "teacherSchedReason": MessageLookupByLibrary.simpleMessage("Lý do"),
    "teacherSchedRepeatWeekly": MessageLookupByLibrary.simpleMessage(
      "Lặp hằng tuần",
    ),
    "teacherSchedRequestLeave": MessageLookupByLibrary.simpleMessage(
      "Xin nghỉ buổi này",
    ),
    "teacherSchedRoom": MessageLookupByLibrary.simpleMessage("Phòng"),
    "teacherSchedRoomValue": m706,
    "teacherSchedSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "teacherSchedSaved": MessageLookupByLibrary.simpleMessage("Đã lưu lịch"),
    "teacherSchedSchedule": MessageLookupByLibrary.simpleMessage("Lên lịch"),
    "teacherSchedSessionNo": m707,
    "teacherSchedStartNow": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu ngay",
    ),
    "teacherSchedStartTime": MessageLookupByLibrary.simpleMessage("Giờ"),
    "teacherSchedTime": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "teacherSchedTitle": MessageLookupByLibrary.simpleMessage("Buổi học"),
    "teacherSchedTitleInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập ít nhất 3 ký tự",
    ),
    "teacherSchedUpcoming": MessageLookupByLibrary.simpleMessage("Sắp diễn ra"),
    "teacherScheduleAllClasses": MessageLookupByLibrary.simpleMessage(
      "Tất cả lớp",
    ),
    "teacherScheduleCheckRange": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra giờ kết thúc và khoảng ngày.",
    ),
    "teacherScheduleDaySummary": m708,
    "teacherScheduleDiscard": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi",
    ),
    "teacherScheduleEmptyDay": MessageLookupByLibrary.simpleMessage(
      "Không có buổi dạy phù hợp trong ngày này.",
    ),
    "teacherScheduleEnd": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "teacherScheduleFilterTitle": MessageLookupByLibrary.simpleMessage(
      "Lọc theo lớp",
    ),
    "teacherScheduleFriday": MessageLookupByLibrary.simpleMessage("Thứ 6"),
    "teacherScheduleFromDate": MessageLookupByLibrary.simpleMessage("Từ ngày"),
    "teacherScheduleGenerate": MessageLookupByLibrary.simpleMessage(
      "Sinh buổi học",
    ),
    "teacherScheduleGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Sinh buổi từ lịch lặp",
    ),
    "teacherScheduleKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Tiếp tục chỉnh",
    ),
    "teacherScheduleMonday": MessageLookupByLibrary.simpleMessage("Thứ 2"),
    "teacherScheduleMonth": MessageLookupByLibrary.simpleMessage("Tháng"),
    "teacherScheduleNext": MessageLookupByLibrary.simpleMessage("Kỳ sau"),
    "teacherScheduleNoLimit": MessageLookupByLibrary.simpleMessage(
      "Không giới hạn",
    ),
    "teacherScheduleNotes": MessageLookupByLibrary.simpleMessage("Ghi chú"),
    "teacherScheduleOptions": MessageLookupByLibrary.simpleMessage(
      "Tùy chọn lịch dạy",
    ),
    "teacherSchedulePrevious": MessageLookupByLibrary.simpleMessage("Kỳ trước"),
    "teacherScheduleReadOnly": MessageLookupByLibrary.simpleMessage(
      "Lớp chỉ đọc hoặc bạn không có quyền sửa lịch.",
    ),
    "teacherScheduleRecurringTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch dạy định kỳ",
    ),
    "teacherScheduleReload": MessageLookupByLibrary.simpleMessage("Tải lại"),
    "teacherScheduleReminders": MessageLookupByLibrary.simpleMessage(
      "Nhắc lịch",
    ),
    "teacherScheduleRequired": MessageLookupByLibrary.simpleMessage(
      "Bắt buộc chọn",
    ),
    "teacherScheduleRoom": MessageLookupByLibrary.simpleMessage("Phòng học"),
    "teacherScheduleSaturday": MessageLookupByLibrary.simpleMessage("Thứ 7"),
    "teacherScheduleSave": MessageLookupByLibrary.simpleMessage("Lưu lịch"),
    "teacherScheduleSaveFailed": m709,
    "teacherScheduleSelectedClass": MessageLookupByLibrary.simpleMessage(
      "Lớp đã chọn",
    ),
    "teacherScheduleSessionCount": m710,
    "teacherScheduleSessionDate": MessageLookupByLibrary.simpleMessage(
      "Ngày học",
    ),
    "teacherScheduleSessionInfoTitle": MessageLookupByLibrary.simpleMessage(
      "Thông tin buổi học",
    ),
    "teacherScheduleStart": MessageLookupByLibrary.simpleMessage("Bắt đầu"),
    "teacherScheduleSunday": MessageLookupByLibrary.simpleMessage("Chủ nhật"),
    "teacherScheduleThursday": MessageLookupByLibrary.simpleMessage("Thứ 5"),
    "teacherScheduleToDate": MessageLookupByLibrary.simpleMessage("Đến ngày"),
    "teacherScheduleToday": MessageLookupByLibrary.simpleMessage("Hôm nay"),
    "teacherScheduleTopic": MessageLookupByLibrary.simpleMessage("Chủ đề"),
    "teacherScheduleTuesday": MessageLookupByLibrary.simpleMessage("Thứ 3"),
    "teacherScheduleUnsavedMessage": MessageLookupByLibrary.simpleMessage(
      "Bỏ thay đổi và quay lại?",
    ),
    "teacherScheduleUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch chưa lưu",
    ),
    "teacherScheduleWednesday": MessageLookupByLibrary.simpleMessage("Thứ 4"),
    "teacherScheduleWeek": MessageLookupByLibrary.simpleMessage("Tuần"),
    "teacherScheduleWeekdayFri": MessageLookupByLibrary.simpleMessage("T6"),
    "teacherScheduleWeekdayLabel": MessageLookupByLibrary.simpleMessage(
      "Ngày trong tuần",
    ),
    "teacherScheduleWeekdayMon": MessageLookupByLibrary.simpleMessage("T2"),
    "teacherScheduleWeekdaySat": MessageLookupByLibrary.simpleMessage("T7"),
    "teacherScheduleWeekdaySun": MessageLookupByLibrary.simpleMessage("CN"),
    "teacherScheduleWeekdayThu": MessageLookupByLibrary.simpleMessage("T5"),
    "teacherScheduleWeekdayTue": MessageLookupByLibrary.simpleMessage("T3"),
    "teacherScheduleWeekdayWed": MessageLookupByLibrary.simpleMessage("T4"),
    "teacherScoreRange": m711,
    "teacherSend": MessageLookupByLibrary.simpleMessage("Gửi"),
    "teacherSessionArchived": MessageLookupByLibrary.simpleMessage(
      "Lớp đã lưu trữ, hiện chỉ được xem.",
    ),
    "teacherSessionAttendance": MessageLookupByLibrary.simpleMessage(
      "Điểm danh",
    ),
    "teacherSessionCancel": MessageLookupByLibrary.simpleMessage(
      "Hủy buổi học",
    ),
    "teacherSessionCancelReason": MessageLookupByLibrary.simpleMessage(
      "Lý do huỷ",
    ),
    "teacherSessionCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Hủy buổi học?",
    ),
    "teacherSessionCancelledReason": m712,
    "teacherSessionClassLiveSessions": MessageLookupByLibrary.simpleMessage(
      "Các phiên trực tuyến của lớp",
    ),
    "teacherSessionContent": MessageLookupByLibrary.simpleMessage(
      "Nội dung buổi học",
    ),
    "teacherSessionCreateForAttendance": MessageLookupByLibrary.simpleMessage(
      "Tạo buổi học để điểm danh",
    ),
    "teacherSessionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết buổi dạy",
    ),
    "teacherSessionEdit": MessageLookupByLibrary.simpleMessage(
      "Chỉnh sửa buổi học",
    ),
    "teacherSessionManage": MessageLookupByLibrary.simpleMessage(
      "Quản lý buổi học",
    ),
    "teacherSessionNoReason": MessageLookupByLibrary.simpleMessage("Không có"),
    "teacherSessionOverdue": MessageLookupByLibrary.simpleMessage(
      "Quá giờ · Chưa bắt đầu",
    ),
    "teacherSessionProjected": MessageLookupByLibrary.simpleMessage(
      "Dự kiến · chưa tạo buổi",
    ),
    "teacherSessionProjectedSchedule": MessageLookupByLibrary.simpleMessage(
      "Lịch dự kiến · chưa tạo buổi",
    ),
    "teacherSessionRoom": m713,
    "teacherSessionUpdateFailed": m714,
    "teacherSessionUpdating": MessageLookupByLibrary.simpleMessage(
      "Đang cập nhật…",
    ),
    "teacherSessionViewClass": MessageLookupByLibrary.simpleMessage(
      "Xem lớp và học viên",
    ),
    "teacherSessionViewLiveRoom": MessageLookupByLibrary.simpleMessage(
      "Xem phòng dạy trực tuyến",
    ),
    "teacherSettingsCourseReview": MessageLookupByLibrary.simpleMessage(
      "Kết quả duyệt khoá học",
    ),
    "teacherStartNowAction": MessageLookupByLibrary.simpleMessage("Dạy ngay"),
    "teacherStartNowClassNotActive": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa hoạt động nên chưa mở phòng được.",
    ),
    "teacherStartNowDuration": MessageLookupByLibrary.simpleMessage(
      "Thời lượng",
    ),
    "teacherStartNowHours": m715,
    "teacherStartNowMinutes": m716,
    "teacherStartNowNoTeacher": MessageLookupByLibrary.simpleMessage(
      "Lớp chưa có giảng viên dạy nên chưa mở phòng được. Hãy phân công giảng viên cho lớp.",
    ),
    "teacherStartNowOpenRoom": MessageLookupByLibrary.simpleMessage(
      "Vào phòng đang mở",
    ),
    "teacherStartNowOverlapTitle": MessageLookupByLibrary.simpleMessage(
      "Trùng lịch",
    ),
    "teacherStartNowRetry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "teacherStartNowRoomNotOpen": MessageLookupByLibrary.simpleMessage(
      "Buổi học đã tạo. Thử lại sau vài giây.",
    ),
    "teacherStartNowRoomNotOpenTitle": MessageLookupByLibrary.simpleMessage(
      "Chưa mở được phòng",
    ),
    "teacherStartNowSessionGone": MessageLookupByLibrary.simpleMessage(
      "Buổi học này không còn diễn ra. Đóng bảng này rồi bắt đầu buổi mới.",
    ),
    "teacherStartNowSubmit": MessageLookupByLibrary.simpleMessage(
      "Bắt đầu và vào phòng",
    ),
    "teacherStartNowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tạo buổi học bắt đầu từ bây giờ và mở phòng live cho lớp.",
    ),
    "teacherStartNowTooLate": MessageLookupByLibrary.simpleMessage(
      "Sát nửa đêm nên không mở được buổi học ngay. Hãy xếp lịch cho ngày mai.",
    ),
    "teacherStartNowTopic": MessageLookupByLibrary.simpleMessage(
      "Chủ đề (không bắt buộc)",
    ),
    "teacherStartNowWindow": m717,
    "teacherStatsAllQuestions": MessageLookupByLibrary.simpleMessage(
      "Tất cả câu",
    ),
    "teacherStatsAttempts": MessageLookupByLibrary.simpleMessage("lượt làm"),
    "teacherStatsAvgMinutes": MessageLookupByLibrary.simpleMessage("phút TB"),
    "teacherStatsAvgScore": MessageLookupByLibrary.simpleMessage("điểm TB"),
    "teacherStatsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có dữ liệu thống kê",
    ),
    "teacherStatsFirstTry": m718,
    "teacherStatsJoined": MessageLookupByLibrary.simpleMessage("đã vào"),
    "teacherStatsMessages": MessageLookupByLibrary.simpleMessage("tin nhắn"),
    "teacherStatsMostWrong": MessageLookupByLibrary.simpleMessage(
      "Câu sai nhiều",
    ),
    "teacherStatsNoCourse": MessageLookupByLibrary.simpleMessage(
      "Chưa có khoá học",
    ),
    "teacherStatsNoLesson": MessageLookupByLibrary.simpleMessage(
      "Khoá chưa có bài học",
    ),
    "teacherStatsNoLive": MessageLookupByLibrary.simpleMessage(
      "Chưa có buổi live",
    ),
    "teacherStatsNoMistakes": MessageLookupByLibrary.simpleMessage(
      "Chưa có câu sai nhiều",
    ),
    "teacherStatsNoQuiz": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài kiểm tra",
    ),
    "teacherStatsPassed": MessageLookupByLibrary.simpleMessage("đạt"),
    "teacherStatsPeak": MessageLookupByLibrary.simpleMessage("cao nhất"),
    "teacherStatsPick": MessageLookupByLibrary.simpleMessage("Chọn"),
    "teacherStatsPickCourse": MessageLookupByLibrary.simpleMessage(
      "Chọn khoá học",
    ),
    "teacherStatsPickLesson": MessageLookupByLibrary.simpleMessage(
      "Chọn bài học",
    ),
    "teacherStatsQuestionAttempts": m719,
    "teacherStatsQuestionN": m720,
    "teacherStatsQuizTitle": MessageLookupByLibrary.simpleMessage(
      "Thống kê câu hỏi",
    ),
    "teacherStatsRewindHint": MessageLookupByLibrary.simpleMessage(
      "Nên giải thích thêm",
    ),
    "teacherStatsRewindTitle": MessageLookupByLibrary.simpleMessage(
      "Đoạn hay tua lại",
    ),
    "teacherStatsRewindTop": MessageLookupByLibrary.simpleMessage(
      "Tua lại nhiều nhất",
    ),
    "teacherStatsRewinds": MessageLookupByLibrary.simpleMessage("lượt tua lại"),
    "teacherStatsTabLive": MessageLookupByLibrary.simpleMessage("Buổi live"),
    "teacherStatsTabQuiz": MessageLookupByLibrary.simpleMessage("Bài kiểm tra"),
    "teacherStatsTabVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherStatsTitle": MessageLookupByLibrary.simpleMessage("Thống kê"),
    "teacherStatsWrongPct": m721,
    "teacherStatusActive": MessageLookupByLibrary.simpleMessage(
      "Đang hoạt động",
    ),
    "teacherStatusApproved": MessageLookupByLibrary.simpleMessage("Đã duyệt"),
    "teacherStatusArchived": MessageLookupByLibrary.simpleMessage("Đã lưu trữ"),
    "teacherStatusCancelled": MessageLookupByLibrary.simpleMessage("Đã hủy"),
    "teacherStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành",
    ),
    "teacherStatusDraft": MessageLookupByLibrary.simpleMessage("Nháp"),
    "teacherStatusInProgress": MessageLookupByLibrary.simpleMessage(
      "Đang diễn ra",
    ),
    "teacherStatusPending": MessageLookupByLibrary.simpleMessage("Chờ duyệt"),
    "teacherStatusRejected": MessageLookupByLibrary.simpleMessage("Bị từ chối"),
    "teacherStatusScheduled": MessageLookupByLibrary.simpleMessage(
      "Đã lên lịch",
    ),
    "teacherStudentActive": MessageLookupByLibrary.simpleMessage("Đang học"),
    "teacherStudentClasses": MessageLookupByLibrary.simpleMessage("Lớp học"),
    "teacherStudentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Học sinh",
    ),
    "teacherStudentFallback": MessageLookupByLibrary.simpleMessage("Học sinh"),
    "teacherStudentFallbackName": MessageLookupByLibrary.simpleMessage(
      "Học sinh",
    ),
    "teacherStudentGradeAverage": MessageLookupByLibrary.simpleMessage(
      "Điểm TB trong sổ điểm",
    ),
    "teacherStudentGraduated": MessageLookupByLibrary.simpleMessage(
      "Hoàn thành",
    ),
    "teacherStudentJoinedClass": MessageLookupByLibrary.simpleMessage(
      "Vào lớp",
    ),
    "teacherStudentMessage": MessageLookupByLibrary.simpleMessage(
      "Nhắn học sinh",
    ),
    "teacherStudentParent": MessageLookupByLibrary.simpleMessage(
      "Phụ huynh liên hệ",
    ),
    "teacherStudentsEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có học sinh",
    ),
    "teacherStudentsNoMatch": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy học sinh",
    ),
    "teacherStudentsSearch": MessageLookupByLibrary.simpleMessage(
      "Tìm học sinh",
    ),
    "teacherStudentsTitle": MessageLookupByLibrary.simpleMessage("Học sinh"),
    "teacherSubmissionAttempt": m722,
    "teacherSubmissionAttemptCount": m723,
    "teacherSubmissionBestScore": m724,
    "teacherSubmissionCode": MessageLookupByLibrary.simpleMessage("Code"),
    "teacherSubmissionCompile": MessageLookupByLibrary.simpleMessage(
      "Lỗi biên dịch",
    ),
    "teacherSubmissionDetail": m725,
    "teacherSubmissionEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có bài nộp.",
    ),
    "teacherSubmissionGraded": MessageLookupByLibrary.simpleMessage("Đã chấm"),
    "teacherSubmissionGrading": MessageLookupByLibrary.simpleMessage(
      "Đang chấm",
    ),
    "teacherSubmissionHeader": m726,
    "teacherSubmissionHiddenTest": MessageLookupByLibrary.simpleMessage("(ẩn)"),
    "teacherSubmissionLate": MessageLookupByLibrary.simpleMessage("Muộn"),
    "teacherSubmissionLateBy": MessageLookupByLibrary.simpleMessage("muộn"),
    "teacherSubmissionNoTests": MessageLookupByLibrary.simpleMessage(
      "Chưa có kết quả testcase.",
    ),
    "teacherSubmissionPerAttempt": MessageLookupByLibrary.simpleMessage(
      "Mỗi dòng là một lần nộp.",
    ),
    "teacherSubmissionPerStudent": m727,
    "teacherSubmissionPerStudentOf": m728,
    "teacherSubmissionReadOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "Bài nộp · Chỉ đọc",
    ),
    "teacherSubmissionRunning": MessageLookupByLibrary.simpleMessage(
      "Đang chạy testcase",
    ),
    "teacherSubmissionScoreUnit": MessageLookupByLibrary.simpleMessage(
      "/100 điểm",
    ),
    "teacherSubmissionSummary": m729,
    "teacherSubmissionTestError": MessageLookupByLibrary.simpleMessage(
      "Lỗi chạy",
    ),
    "teacherSubmissionTestFailed": MessageLookupByLibrary.simpleMessage("Sai"),
    "teacherSubmissionTestPassed": MessageLookupByLibrary.simpleMessage("Đúng"),
    "teacherSubmissionTestRunning": MessageLookupByLibrary.simpleMessage(
      "Đang chạy",
    ),
    "teacherSubmissionTestSkipped": MessageLookupByLibrary.simpleMessage(
      "Chưa chạy",
    ),
    "teacherSubmissionTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Quá thời gian",
    ),
    "teacherSubmissionUngraded": MessageLookupByLibrary.simpleMessage(
      "Chưa chấm",
    ),
    "teacherSubstituteBusy": MessageLookupByLibrary.simpleMessage(
      "Bận giờ này",
    ),
    "teacherSubstituteNoResults": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy giáo viên phù hợp",
    ),
    "teacherSubstituteSearchHint": MessageLookupByLibrary.simpleMessage(
      "Tìm giáo viên",
    ),
    "teacherTagEmpty": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy tag phù hợp.",
    ),
    "teacherTagSearch": MessageLookupByLibrary.simpleMessage("Tìm tag"),
    "teacherTagSelectedCount": m730,
    "teacherTeacherFallbackName": MessageLookupByLibrary.simpleMessage(
      "Giáo viên",
    ),
    "teacherTeachingProfile": MessageLookupByLibrary.simpleMessage(
      "Hồ sơ giảng dạy",
    ),
    "teacherTestcase": MessageLookupByLibrary.simpleMessage("Testcase"),
    "teacherTestcaseAdd": MessageLookupByLibrary.simpleMessage("Thêm testcase"),
    "teacherTestcaseDelete": MessageLookupByLibrary.simpleMessage(
      "Xóa testcase",
    ),
    "teacherTestcaseDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Xóa testcase này?",
    ),
    "teacherTestcaseEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có testcase.",
    ),
    "teacherTestcaseExpected": MessageLookupByLibrary.simpleMessage(
      "Kết quả mong đợi",
    ),
    "teacherTestcaseFieldExpectedOutput": MessageLookupByLibrary.simpleMessage(
      "Output mong đợi",
    ),
    "teacherTestcaseFieldHidden": MessageLookupByLibrary.simpleMessage(
      "Ẩn với học viên",
    ),
    "teacherTestcaseFieldInput": MessageLookupByLibrary.simpleMessage("Input"),
    "teacherTestcaseHidden": MessageLookupByLibrary.simpleMessage("Ẩn"),
    "teacherTestcaseHiddenFromStudents": MessageLookupByLibrary.simpleMessage(
      "Ẩn với học viên",
    ),
    "teacherTestcaseHideField": MessageLookupByLibrary.simpleMessage(
      "Ẩn testcase với học viên",
    ),
    "teacherTestcaseHideHint": MessageLookupByLibrary.simpleMessage(
      "Testcase ẩn vẫn được dùng để chấm bài.",
    ),
    "teacherTestcaseImportMany": MessageLookupByLibrary.simpleMessage(
      "Nhập nhiều testcase",
    ),
    "teacherTestcaseImportTitle": MessageLookupByLibrary.simpleMessage(
      "Nhập testcase JSON",
    ),
    "teacherTestcaseInput": MessageLookupByLibrary.simpleMessage("Đầu vào"),
    "teacherTestcaseInputOutput": m731,
    "teacherTestcaseInvalid": MessageLookupByLibrary.simpleMessage(
      "Điền đủ Input/Output, chọn true hoặc false cho testcase ẩn.",
    ),
    "teacherTestcaseJsonField": MessageLookupByLibrary.simpleMessage(
      "Mảng testcase JSON",
    ),
    "teacherTestcaseJsonInvalid": MessageLookupByLibrary.simpleMessage(
      "JSON không hợp lệ; kiểm tra input, expected_output, is_hidden và display_order",
    ),
    "teacherTestcaseNew": MessageLookupByLibrary.simpleMessage("Testcase mới"),
    "teacherTestcaseOutputNotProvided": MessageLookupByLibrary.simpleMessage(
      "Không được cung cấp",
    ),
    "teacherTestcasePublic": MessageLookupByLibrary.simpleMessage("Công khai"),
    "teacherTestcasePublicSample": MessageLookupByLibrary.simpleMessage(
      "Mẫu công khai",
    ),
    "teacherTestcaseTitle": m732,
    "teacherThresholdAbsent": MessageLookupByLibrary.simpleMessage(
      "Vắng liên tiếp",
    ),
    "teacherThresholdAbsentValue": m733,
    "teacherThresholdAi": MessageLookupByLibrary.simpleMessage(
      "AI đánh giá cần chú ý",
    ),
    "teacherThresholdAiHint": MessageLookupByLibrary.simpleMessage(
      "Theo đánh giá buổi học",
    ),
    "teacherThresholdFieldAbsent": MessageLookupByLibrary.simpleMessage(
      "Số buổi vắng liên tiếp",
    ),
    "teacherThresholdFieldDays": MessageLookupByLibrary.simpleMessage(
      "Số ngày không học",
    ),
    "teacherThresholdFieldMissed": MessageLookupByLibrary.simpleMessage(
      "Số bài bỏ liên tiếp",
    ),
    "teacherThresholdFieldPercent": MessageLookupByLibrary.simpleMessage(
      "Mức giảm (%)",
    ),
    "teacherThresholdFieldWindow": MessageLookupByLibrary.simpleMessage(
      "Số bài gần nhất",
    ),
    "teacherThresholdHintClass": MessageLookupByLibrary.simpleMessage(
      "Mục không đặt riêng sẽ theo mặc định của bạn. \"Về mặc định\" xoá cài đặt riêng của lớp.",
    ),
    "teacherThresholdHintStudent": MessageLookupByLibrary.simpleMessage(
      "Mục không đặt riêng sẽ theo cài đặt của lớp. \"Về mặc định\" xoá cài đặt riêng của học viên.",
    ),
    "teacherThresholdHintTeacher": MessageLookupByLibrary.simpleMessage(
      "Áp dụng cho mọi lớp bạn dạy, trừ lớp có cài đặt riêng.",
    ),
    "teacherThresholdInactive": MessageLookupByLibrary.simpleMessage(
      "Không học",
    ),
    "teacherThresholdInactiveValue": m734,
    "teacherThresholdInherited": MessageLookupByLibrary.simpleMessage(
      "kế thừa",
    ),
    "teacherThresholdInvalid": m735,
    "teacherThresholdMissed": MessageLookupByLibrary.simpleMessage(
      "Bỏ bài tập liên tiếp",
    ),
    "teacherThresholdMissedValue": m736,
    "teacherThresholdNoClasses": MessageLookupByLibrary.simpleMessage(
      "Bạn chưa quản lý lớp nào",
    ),
    "teacherThresholdNoParent": MessageLookupByLibrary.simpleMessage(
      "Chưa có phụ huynh",
    ),
    "teacherThresholdNoParentHint": MessageLookupByLibrary.simpleMessage(
      "Nhắc liên kết phụ huynh",
    ),
    "teacherThresholdOwnClass": MessageLookupByLibrary.simpleMessage(
      "riêng lớp này",
    ),
    "teacherThresholdOwnStudent": MessageLookupByLibrary.simpleMessage(
      "riêng học viên này",
    ),
    "teacherThresholdPickStudent": MessageLookupByLibrary.simpleMessage(
      "Chọn học viên",
    ),
    "teacherThresholdRange": m737,
    "teacherThresholdReset": MessageLookupByLibrary.simpleMessage(
      "Về mặc định",
    ),
    "teacherThresholdSave": MessageLookupByLibrary.simpleMessage("Lưu"),
    "teacherThresholdScoreDrop": MessageLookupByLibrary.simpleMessage(
      "Điểm giảm",
    ),
    "teacherThresholdScoreDropValue": m738,
    "teacherThresholdsClass": MessageLookupByLibrary.simpleMessage("Theo lớp"),
    "teacherThresholdsMine": MessageLookupByLibrary.simpleMessage("Của tôi"),
    "teacherThresholdsStudent": MessageLookupByLibrary.simpleMessage(
      "Học viên",
    ),
    "teacherThresholdsTitle": MessageLookupByLibrary.simpleMessage(
      "Ngưỡng cảnh báo",
    ),
    "teacherTitleLength2": MessageLookupByLibrary.simpleMessage(
      "Nhập từ 2 đến 255 ký tự",
    ),
    "teacherTodoActionFinalize": MessageLookupByLibrary.simpleMessage("Chốt"),
    "teacherTodoActionHandle": MessageLookupByLibrary.simpleMessage("Xử lý"),
    "teacherTodoActionRegrade": MessageLookupByLibrary.simpleMessage(
      "Chấm lại",
    ),
    "teacherTodoActionRemind": MessageLookupByLibrary.simpleMessage("Nhắc nộp"),
    "teacherTodoActionView": MessageLookupByLibrary.simpleMessage("Xem"),
    "teacherTodoAwaiting": MessageLookupByLibrary.simpleMessage(
      "Chờ chốt điểm",
    ),
    "teacherTodoAwaitingSub": m739,
    "teacherTodoDraft": MessageLookupByLibrary.simpleMessage(
      "nháp, chưa công bố",
    ),
    "teacherTodoDue": m740,
    "teacherTodoDueSoon": MessageLookupByLibrary.simpleMessage(
      "Sắp hết hạn (48 giờ)",
    ),
    "teacherTodoEmptyText": MessageLookupByLibrary.simpleMessage(
      "Bài tập của các lớp đều đã chấm, chốt và đúng hạn.",
    ),
    "teacherTodoEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Không còn việc nào",
    ),
    "teacherTodoExtApprove": MessageLookupByLibrary.simpleMessage("Duyệt"),
    "teacherTodoExtApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt gia hạn",
    ),
    "teacherTodoExtNote": MessageLookupByLibrary.simpleMessage(
      "Ghi chú cho học viên (không bắt buộc)",
    ),
    "teacherTodoExtReason": m741,
    "teacherTodoExtReject": MessageLookupByLibrary.simpleMessage("Từ chối"),
    "teacherTodoExtRejected": MessageLookupByLibrary.simpleMessage(
      "Đã từ chối gia hạn",
    ),
    "teacherTodoExtSheetMessage": m742,
    "teacherTodoExtSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu gia hạn",
    ),
    "teacherTodoExtensionHint": MessageLookupByLibrary.simpleMessage(
      "Học sinh xin thêm thời gian nộp",
    ),
    "teacherTodoExtensionTitle": m743,
    "teacherTodoExtensions": MessageLookupByLibrary.simpleMessage(
      "Gia hạn chờ duyệt",
    ),
    "teacherTodoFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Chốt điểm",
    ),
    "teacherTodoFinalizeDone": m744,
    "teacherTodoFinalizeHint": MessageLookupByLibrary.simpleMessage(
      "Chấm xong, chờ bạn chốt",
    ),
    "teacherTodoFinalizeKept": m745,
    "teacherTodoFinalizeModeAccepted": MessageLookupByLibrary.simpleMessage(
      "Bài đạt hết test",
    ),
    "teacherTodoFinalizeModeAuto": MessageLookupByLibrary.simpleMessage(
      "Mọi bài đã chấm",
    ),
    "teacherTodoFinalizeNone": MessageLookupByLibrary.simpleMessage(
      "Không có bài nào chốt được ở chế độ này.",
    ),
    "teacherTodoFinalizePreview": m746,
    "teacherTodoFinalizeSkipped": m747,
    "teacherTodoFinalizeTitle": MessageLookupByLibrary.simpleMessage(
      "Chốt điểm",
    ),
    "teacherTodoJudgeErrorSub": m748,
    "teacherTodoManualSub": m749,
    "teacherTodoMissingSub": m750,
    "teacherTodoMore": m751,
    "teacherTodoOverdue": MessageLookupByLibrary.simpleMessage(
      "Quá hạn, còn học viên chưa nộp",
    ),
    "teacherTodoOverdueHint": MessageLookupByLibrary.simpleMessage(
      "Học sinh chưa nộp, đã qua hạn",
    ),
    "teacherTodoRegradeDone": m752,
    "teacherTodoRegradeFinalized": m753,
    "teacherTodoRegradeQueued": MessageLookupByLibrary.simpleMessage(
      "Hệ thống sẽ chấm trong ít phút.",
    ),
    "teacherTodoRemindDone": m754,
    "teacherTodoRemindSkipped": m755,
    "teacherTodoScheduled": m756,
    "teacherTodoScopeMe": MessageLookupByLibrary.simpleMessage("Của tôi"),
    "teacherTodoScopeOrg": MessageLookupByLibrary.simpleMessage("Cả tổ chức"),
    "teacherTodoStuck": MessageLookupByLibrary.simpleMessage(
      "Bài nộp treo hoặc lỗi chấm",
    ),
    "teacherTodoStuckSub": m757,
    "teacherTodoSubmittedSub": m758,
    "teacherTodoSumAwaiting": m759,
    "teacherTodoSumExtensions": m760,
    "teacherTodoSumOverdue": m761,
    "teacherTodoSumStuck": m762,
    "teacherTodoTitle": MessageLookupByLibrary.simpleMessage("Việc bài tập"),
    "teacherTodoUngradedHint": MessageLookupByLibrary.simpleMessage(
      "Đã nộp, chưa chấm",
    ),
    "teacherTodoUnpublished": MessageLookupByLibrary.simpleMessage(
      "Nháp và hẹn giờ giao",
    ),
    "teacherToolClearTime": MessageLookupByLibrary.simpleMessage(
      "Xóa thời điểm",
    ),
    "teacherVideoCancelSession": MessageLookupByLibrary.simpleMessage(
      "Hủy phiên tải",
    ),
    "teacherVideoCheckStatus": MessageLookupByLibrary.simpleMessage(
      "Kiểm tra xử lý",
    ),
    "teacherVideoCourseLabel": MessageLookupByLibrary.simpleMessage("Khóa học"),
    "teacherVideoFailed": MessageLookupByLibrary.simpleMessage(
      "Xử lý video thất bại. Có thể yêu cầu xử lý lại.",
    ),
    "teacherVideoIncomplete": MessageLookupByLibrary.simpleMessage(
      "Phiên tải chưa hoàn tất",
    ),
    "teacherVideoIntro": MessageLookupByLibrary.simpleMessage(
      "Video thuộc khóa học cá nhân. Có thể tiếp tục phiên bị gián đoạn bằng đúng tệp gốc.",
    ),
    "teacherVideoNoIncomplete": MessageLookupByLibrary.simpleMessage(
      "Không có phiên tải dang dở.",
    ),
    "teacherVideoPause": MessageLookupByLibrary.simpleMessage("Tạm dừng"),
    "teacherVideoPick": MessageLookupByLibrary.simpleMessage("Chọn video"),
    "teacherVideoProcessing": MessageLookupByLibrary.simpleMessage(
      "Video đã tải xong, máy chủ đang xử lý. Chỉ phát được khi xử lý hoàn tất.",
    ),
    "teacherVideoProgress": m763,
    "teacherVideoReady": MessageLookupByLibrary.simpleMessage(
      "Video đã sẵn sàng.",
    ),
    "teacherVideoReprocess": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu xử lý lại",
    ),
    "teacherVideoResume": MessageLookupByLibrary.simpleMessage("Tiếp tục tải"),
    "teacherVideoStart": MessageLookupByLibrary.simpleMessage("Bắt đầu tải"),
    "teacherVideoStatusAborted": MessageLookupByLibrary.simpleMessage("Đã huỷ"),
    "teacherVideoStatusInitialized": MessageLookupByLibrary.simpleMessage(
      "Chưa tải",
    ),
    "teacherVideoStatusUploading": m764,
    "teacherVideoTitle": MessageLookupByLibrary.simpleMessage(
      "Tải video bài giảng",
    ),
    "teacherVideoUseThis": MessageLookupByLibrary.simpleMessage(
      "Dùng video này",
    ),
    "teacherWalletAccountHolder": MessageLookupByLibrary.simpleMessage(
      "Tên chủ tài khoản",
    ),
    "teacherWalletAccountNumber": MessageLookupByLibrary.simpleMessage(
      "Số tài khoản",
    ),
    "teacherWalletAvailableBalance": MessageLookupByLibrary.simpleMessage(
      "Số dư khả dụng",
    ),
    "teacherWalletBankChangeNote": MessageLookupByLibrary.simpleMessage(
      "Đổi ngân hàng không thay đổi thông tin nhận tiền của yêu cầu đã gửi.",
    ),
    "teacherWalletBankFillAll": MessageLookupByLibrary.simpleMessage(
      "Điền đầy đủ thông tin ngân hàng.",
    ),
    "teacherWalletBankName": MessageLookupByLibrary.simpleMessage("Ngân hàng"),
    "teacherWalletBankTitle": MessageLookupByLibrary.simpleMessage(
      "Tài khoản ngân hàng",
    ),
    "teacherWalletBuyerLabel": MessageLookupByLibrary.simpleMessage(
      "Người mua",
    ),
    "teacherWalletCancelConfirm": m765,
    "teacherWalletCancelFailed": m766,
    "teacherWalletCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Huỷ yêu cầu",
    ),
    "teacherWalletCancelShort": MessageLookupByLibrary.simpleMessage("Huỷ"),
    "teacherWalletCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ yêu cầu",
    ),
    "teacherWalletCourseLabel": MessageLookupByLibrary.simpleMessage(
      "Khoá học",
    ),
    "teacherWalletDetailAccount": m767,
    "teacherWalletDetailAmount": m768,
    "teacherWalletDetailBank": m769,
    "teacherWalletDetailBuyer": m770,
    "teacherWalletDetailCourse": m771,
    "teacherWalletDetailHolder": m772,
    "teacherWalletDetailOrder": m773,
    "teacherWalletDetailReason": m774,
    "teacherWalletDetailStatus": m775,
    "teacherWalletDetailTime": m776,
    "teacherWalletDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Chi tiết",
    ),
    "teacherWalletDetailTransferId": m777,
    "teacherWalletDirIn": MessageLookupByLibrary.simpleMessage("Tiền vào"),
    "teacherWalletFeeBackLine": m778,
    "teacherWalletFeeLine": m779,
    "teacherWalletFilterAll": MessageLookupByLibrary.simpleMessage("Tất cả"),
    "teacherWalletFilterIncome": MessageLookupByLibrary.simpleMessage(
      "Thu nhập",
    ),
    "teacherWalletGrossNote": MessageLookupByLibrary.simpleMessage(
      "Số tiền là giá bán, chưa trừ phí sàn; số dư đã trừ phí.",
    ),
    "teacherWalletGrossPrice": MessageLookupByLibrary.simpleMessage(
      "Giá bán (chưa trừ phí sàn)",
    ),
    "teacherWalletHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Lịch sử",
    ),
    "teacherWalletIncomeKind": MessageLookupByLibrary.simpleMessage(
      "Thu nhập khoá học",
    ),
    "teacherWalletKeep": MessageLookupByLibrary.simpleMessage("Giữ lại"),
    "teacherWalletNoAccountNumber": MessageLookupByLibrary.simpleMessage(
      "Chưa có số tài khoản",
    ),
    "teacherWalletNoBank": MessageLookupByLibrary.simpleMessage(
      "Chưa có ngân hàng",
    ),
    "teacherWalletNoPending": MessageLookupByLibrary.simpleMessage(
      "Không có đơn chờ",
    ),
    "teacherWalletNoPendingMessage": MessageLookupByLibrary.simpleMessage(
      "Đơn đã đặt nhưng chưa thanh toán xong sẽ hiện ở đây.",
    ),
    "teacherWalletNoTransactions": MessageLookupByLibrary.simpleMessage(
      "Chưa có giao dịch",
    ),
    "teacherWalletNoTransactionsMessage": MessageLookupByLibrary.simpleMessage(
      "Giao dịch khóa học sẽ được cập nhật khi phát sinh.",
    ),
    "teacherWalletNoWithdrawals": MessageLookupByLibrary.simpleMessage(
      "Chưa có yêu cầu rút tiền",
    ),
    "teacherWalletNoWithdrawalsMessage": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu rút và tiến độ xử lý sẽ xuất hiện tại đây.",
    ),
    "teacherWalletOrderLabel": MessageLookupByLibrary.simpleMessage("Đơn hàng"),
    "teacherWalletOrderNotCompleted": MessageLookupByLibrary.simpleMessage(
      "Chưa hoàn tất",
    ),
    "teacherWalletOrderOn": m780,
    "teacherWalletPendingNote": MessageLookupByLibrary.simpleMessage(
      "Chưa cộng vào số dư.",
    ),
    "teacherWalletPendingWithdrawal": MessageLookupByLibrary.simpleMessage(
      "Đang xử lý",
    ),
    "teacherWalletProcessedAt": MessageLookupByLibrary.simpleMessage(
      "Xử lý lúc",
    ),
    "teacherWalletReasonLabel": MessageLookupByLibrary.simpleMessage(
      "Lý do từ chối",
    ),
    "teacherWalletRefund": MessageLookupByLibrary.simpleMessage("Hoàn tiền"),
    "teacherWalletSentAt": MessageLookupByLibrary.simpleMessage("Gửi lúc"),
    "teacherWalletStatusApproved": MessageLookupByLibrary.simpleMessage(
      "Đã duyệt",
    ),
    "teacherWalletStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Đã huỷ",
    ),
    "teacherWalletStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Đã chuyển",
    ),
    "teacherWalletStatusPending": MessageLookupByLibrary.simpleMessage(
      "Chờ xử lý",
    ),
    "teacherWalletStatusProcessing": MessageLookupByLibrary.simpleMessage(
      "Đối soát",
    ),
    "teacherWalletStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Bị từ chối",
    ),
    "teacherWalletTabPending": MessageLookupByLibrary.simpleMessage("Đơn chờ"),
    "teacherWalletTabPendingCount": m781,
    "teacherWalletTabTransactions": MessageLookupByLibrary.simpleMessage(
      "Giao dịch",
    ),
    "teacherWalletTabWithdrawals": MessageLookupByLibrary.simpleMessage(
      "Rút tiền",
    ),
    "teacherWalletTimeLabel": MessageLookupByLibrary.simpleMessage("Thời gian"),
    "teacherWalletTotalEarnings": MessageLookupByLibrary.simpleMessage(
      "Tổng thu nhập",
    ),
    "teacherWalletTotalPaidOut": MessageLookupByLibrary.simpleMessage(
      "Đã chi trả",
    ),
    "teacherWalletTransactionsTitle": MessageLookupByLibrary.simpleMessage(
      "Giao dịch cá nhân",
    ),
    "teacherWalletTransferIdLabel": MessageLookupByLibrary.simpleMessage(
      "Mã chuyển khoản",
    ),
    "teacherWalletUpdateBank": MessageLookupByLibrary.simpleMessage(
      "Cập nhật ngân hàng",
    ),
    "teacherWalletWithdrawTo": m782,
    "teacherWalletWithdrawalKind": MessageLookupByLibrary.simpleMessage(
      "Rút tiền",
    ),
    "teacherWeekdayNumber": m783,
    "teacherWeekdaySunday": MessageLookupByLibrary.simpleMessage("Chủ nhật"),
    "teacherWithdrawAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "Nhập số tiền nguyên lớn hơn 0.",
    ),
    "teacherWithdrawAmountLabel": MessageLookupByLibrary.simpleMessage(
      "Số tiền (VND)",
    ),
    "teacherWithdrawBankIncomplete": MessageLookupByLibrary.simpleMessage(
      "Cần cập nhật đầy đủ tài khoản ngân hàng.",
    ),
    "teacherWithdrawBelowMinimum": MessageLookupByLibrary.simpleMessage(
      "Số tiền thấp hơn mức rút tối thiểu.",
    ),
    "teacherWithdrawConfirm": m784,
    "teacherWithdrawInsufficient": MessageLookupByLibrary.simpleMessage(
      "Số dư khả dụng không đủ.",
    ),
    "teacherWithdrawNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "Chưa xác nhận gửi.",
    ),
    "teacherWithdrawOpenRequest": MessageLookupByLibrary.simpleMessage(
      "Có yêu cầu đang xử lý. Hãy kiểm tra lịch sử.",
    ),
    "teacherWithdrawReviewSend": MessageLookupByLibrary.simpleMessage(
      "Xem lại và gửi",
    ),
    "teacherWithdrawTitle": MessageLookupByLibrary.simpleMessage(
      "Yêu cầu rút tiền",
    ),
    "teacherWithdrawUncertain": MessageLookupByLibrary.simpleMessage(
      "Chưa xác định yêu cầu đã được ghi nhận hay chưa. Kiểm tra lịch sử và số dư; không gửi lại yêu cầu trong phiên này.",
    ),
    "teacherWithdrawUncertainResend": MessageLookupByLibrary.simpleMessage(
      "Kết quả gửi trước chưa rõ. Hãy đóng biểu mẫu và kiểm tra lịch sử; không gửi lại.",
    ),
    "teacherWorkplaceErrorHint": MessageLookupByLibrary.simpleMessage(
      "Bạn vẫn có thể quản lý thông tin cá nhân, đổi vai trò hoặc đăng xuất trong Tài khoản.",
    ),
    "teacherWorkplaceLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Chưa tải được nơi làm việc.",
    ),
    "teacherWorkplacePersonal": MessageLookupByLibrary.simpleMessage("Cá nhân"),
    "teacherWorkplaceReselect": MessageLookupByLibrary.simpleMessage(
      "Chọn lại nơi làm việc",
    ),
    "teacherWorkplaceScopeHint": MessageLookupByLibrary.simpleMessage(
      "Lớp và lịch dạy theo nơi làm việc. Khóa học và thu nhập luôn thuộc cá nhân.",
    ),
    "teacherWorkplaceSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Tìm tổ chức",
    ),
    "teacherWorkplaceSwitchFailed": m785,
    "teacherWorkplaceTitle": MessageLookupByLibrary.simpleMessage(
      "Nơi làm việc",
    ),
    "teacherWorkplaceWithLabel": m786,
    "termsOfService": MessageLookupByLibrary.simpleMessage(
      "Điều khoản dịch vụ",
    ),
    "themeVariantAutumn": MessageLookupByLibrary.simpleMessage("Mùa thu"),
    "themeVariantAutumnHint": MessageLookupByLibrary.simpleMessage(
      "Lá vàng, cam đất",
    ),
    "themeVariantClassic": MessageLookupByLibrary.simpleMessage("Cổ điển"),
    "themeVariantClassicHint": MessageLookupByLibrary.simpleMessage("Mặc định"),
    "themeVariantSpring": MessageLookupByLibrary.simpleMessage("Mùa xuân"),
    "themeVariantSpringHint": MessageLookupByLibrary.simpleMessage(
      "Hoa đào, hoa mai",
    ),
    "themeVariantSummer": MessageLookupByLibrary.simpleMessage("Mùa hè"),
    "themeVariantSummerHint": MessageLookupByLibrary.simpleMessage(
      "Nắng, sóng biển",
    ),
    "themeVariantWinter": MessageLookupByLibrary.simpleMessage("Mùa đông"),
    "themeVariantWinterHint": MessageLookupByLibrary.simpleMessage(
      "Tuyết, xanh băng",
    ),
    "thisDevice": MessageLookupByLibrary.simpleMessage("Thiết bị này"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("tháng này"),
    "toggleVisibility": MessageLookupByLibrary.simpleMessage(
      "Bật/tắt hiển thị",
    ),
    "totalEarnings": MessageLookupByLibrary.simpleMessage("Tổng thu nhập"),
    "tryAgainButton": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "unknownDevice": MessageLookupByLibrary.simpleMessage(
      "Thiết bị không xác định",
    ),
    "unlink": MessageLookupByLibrary.simpleMessage("Hủy liên kết"),
    "unlinkAccount": m787,
    "unlinkAccountContent": m788,
    "unlinkedAccount": m789,
    "updatePersonalDetails": MessageLookupByLibrary.simpleMessage(
      "Cập nhật thông tin cá nhân",
    ),
    "updateSuccess": MessageLookupByLibrary.simpleMessage(
      "Cập nhật thành công",
    ),
    "usernameHint": MessageLookupByLibrary.simpleMessage("Nhập tên đăng nhập"),
    "usernameLabel": MessageLookupByLibrary.simpleMessage("Tên đăng nhập"),
    "verified": MessageLookupByLibrary.simpleMessage("Đã xác minh"),
    "verifyButton": MessageLookupByLibrary.simpleMessage("Xác nhận"),
    "version": m790,
    "videoLoadError": MessageLookupByLibrary.simpleMessage(
      "Không thể tải video",
    ),
    "viewAll": MessageLookupByLibrary.simpleMessage("Xem tất cả"),
    "viewAsOthers": MessageLookupByLibrary.simpleMessage(
      "Xem portfolio như người khác nhìn thấy",
    ),
    "viewCertificate": MessageLookupByLibrary.simpleMessage("Xem chứng chỉ"),
    "viewCertificateButton": MessageLookupByLibrary.simpleMessage(
      "Xem chứng chỉ",
    ),
    "viewInstructorPage": MessageLookupByLibrary.simpleMessage(
      "Xem trang giảng viên",
    ),
    "viewPortfolio": MessageLookupByLibrary.simpleMessage("Xem Portfolio"),
    "websiteHint": MessageLookupByLibrary.simpleMessage("VD: yourname.design"),
    "websiteLabel": MessageLookupByLibrary.simpleMessage("Website"),
    "whereYouLoggedIn": MessageLookupByLibrary.simpleMessage(
      "Nơi bạn đã đăng nhập",
    ),
    "xpPoints": MessageLookupByLibrary.simpleMessage("Điểm XP"),
    "yearsExperience": MessageLookupByLibrary.simpleMessage("Năm kinh nghiệm"),
    "yourAccount": MessageLookupByLibrary.simpleMessage("Tài khoản của bạn"),
    "yourCertificates": MessageLookupByLibrary.simpleMessage(
      "Chứng chỉ của bạn",
    ),
  };
}
