# Plan: Livestream đầy đủ, Tin nhắn, Bạn bè, Nhóm, AI chat — role Học sinh (mobile)

> Ngày lập: 01/12/2026 · Mobile `fix/security-hardening` @ `5b757ff` · Backend `main` @ `46641e2` (chỉ đọc)
> Đây là các mục Phase D của `docs/STUDENT_WEB_PARITY_PLAN.md` (trước đó để lại trên web) và phần livestream mới làm bản "xem/nghe".

## 1. Hiện trạng

| Tính năng | Mobile học sinh | Backend | Web |
|---|---|---|---|
| Livestream | Vào phòng, xem/nghe, xem chia sẻ màn hình | LiveKit + REST chat/whiteboard/participants | Tab Video · Chat · Bảng trắng (Excalidraw) · Sandbox · Bài tập trong buổi |
| Chat trong live | Chưa có | `POST /chat/send`, `GET /chat/:sessionId/messages`, ghim/bỏ ghim; đẩy realtime qua LiveKit data topic `lk-chat-message` | Có |
| Bảng trắng trong live | Chưa có | `GET/POST /whiteboard/:sessionId/snapshot`, `POST /whiteboard/:sessionId/event`; realtime topic `whiteboard` | Có (Excalidraw) |
| Người tham gia | Chưa có | `GET /livestream/:id/participants` + danh sách participant LiveKit | Có |
| Giơ tay phát biểu | Chưa có | **Không có API** | — |
| Xoay ngang | App khoá dọc (`lib/app_runner.dart:13`), chỉ video bài học có toàn màn hình (chewie) | — | — |
| Tin nhắn | Chưa có | `/conversations/*` (DIRECT + GROUP): danh sách, tạo chat 1-1, tin nhắn, sửa, xoá, ghim, reaction, đọc, tắt thông báo, ghim hội thoại; `/messages/search`, `/messages/unread` | Có |
| Realtime tin nhắn | Chưa có | WebSocket `GET /api/ws` (auth: cookie hoặc `Authorization: Bearer`). Kênh `user:<id>` tự đăng ký, `conversation:<id>` subscribe; sự kiện `conversation_message`, `message_edited`, `message_deleted`, `message_reaction`, `conversation_typing`, `conversation_blocked_changed` | Có |
| Bạn bè | Chưa có | `/friends/*`: danh sách, tóm tắt, lời mời (gửi/nhận/chấp nhận/từ chối/huỷ), tìm kiếm, quan hệ, chặn/bỏ chặn, huỷ kết bạn | Có |
| Nhóm | Chưa có | `/groups/*`: khám phá, chi tiết, nhóm đã tham gia/sở hữu, tạo/sửa/xoá, tham gia/rời, thành viên, mời, phân quyền, ban, duyệt yêu cầu. Mỗi nhóm có hội thoại GROUP | Có |
| AI chat | Chưa có | `POST /ai/chat`, `POST /ai/chat/stream` (SSE `text/event-stream`), `POST /ai/code-hint`; giới hạn 20 lần/phút (hint 10) | Có |

Role Giáo viên trên mobile đã có chat (REST, chưa realtime) và bảng trắng (chỉ nét vẽ tự do) trong `teacher_live_tools.dart`, nên tách phần dùng chung được.

## 2. Mục tiêu và ngoài phạm vi

**Mục tiêu:** học sinh làm được trên mobile những việc giao tiếp chính đang làm trên web, có realtime, đúng quyền riêng tư.

**Ngoài phạm vi:**
- Sandbox code và bài tập code trong buổi live (cần trình soạn code, giữ trên web).
- Giơ tay phát biểu (backend chưa có API, ghi vào log bug backend dạng đề xuất).
- Học sinh bật camera/mic phát lên phòng (giữ chế độ xem/nghe, trừ khi giáo viên cấp quyền qua LiveKit; xem câu hỏi mở).
- Gửi file/ảnh trong tin nhắn nếu backend không có API upload cho tin nhắn (cần xác minh, xem mục 9).
- Không sửa backend.

## 3. Nền tảng dùng chung (làm trước)

### F1. Realtime client (`lib/core/realtime/`)
- Dùng `dart:io` `WebSocket.connect` với header `Authorization: Bearer` (**không thêm package**).
- URL từ base API: `https→wss`, `http→ws`, đường dẫn `/api/ws`.
- Tự kết nối lại có backoff (1s → 30s), ping/pong, đăng ký lại kênh sau khi nối lại.
- `subscribe(channel)` / `unsubscribe(channel)`, stream sự kiện theo `type`.
- Ngắt khi app vào nền lâu, nối lại khi mở lại; ngắt và xoá khi đăng xuất hoặc đổi tài khoản.
- Token hết hạn: refresh qua cơ chế auth hiện có rồi nối lại; không log token.
- Đăng ký DI singleton theo phiên đăng nhập.

### F2. Xoay màn hình theo màn
- Giữ khoá dọc toàn app; cho phép ngang **chỉ** ở phòng live và chế độ toàn màn hình video, trả lại dọc khi rời màn.
- Helper `OrientationScope` (bật/tắt trong `initState`/`dispose`).

### F3. Component chat dùng chung (`lib/widgets/chat/`)
- Bong bóng tin nhắn, nhóm theo ngày, ô nhập (giữ nháp), trạng thái gửi/lỗi/gửi lại, tin ghim, reaction, "đang nhập…".
- Dùng cho chat live, tin nhắn 1-1 và chat nhóm.

### F4. Bảng trắng dùng chung (`lib/widgets/whiteboard/`)
- Tách `_WhiteboardPainter` của giáo viên thành painter dùng chung, bổ sung các loại phần tử Excalidraw web hay dùng: `freedraw`, `line`, `arrow`, `rectangle`, `ellipse`, `diamond`, `text` (phần tử lạ: bỏ qua, không crash).
- Học sinh: chế độ chỉ xem, phóng to/kéo (`InteractiveViewer`).
- Giáo viên dùng lại painter mới, giao diện teacher không đổi.

## 4. Giai đoạn L — Livestream đầy đủ (ưu tiên 1)

Màn `StudentLiveRoomScreen` chia vùng:
- **Dọc:** video trên (16:9) → thanh tab **Chat · Bảng trắng · Người tham gia** bên dưới.
- **Ngang:** video toàn màn; nút mở chat dạng panel bên phải; ẩn điều khiển sau 3 giây.

| Mã | Việc | API | Ghi chú |
|---|---|---|---|
| L1 | Chat trong live | Lịch sử: `GET /chat/:sessionId/messages`; gửi: `POST /chat/send`; nhận realtime: LiveKit `DataReceived` topic `lk-chat-message` | Chống trùng tin (id), tin ghim hiển thị trên cùng, giới hạn độ dài, chặn gửi lặp |
| L2 | Bảng trắng (chỉ xem) | `GET /whiteboard/:sessionId/snapshot` khi vào; cập nhật qua topic `whiteboard`; mất đồng bộ (version nhảy) thì tải lại snapshot | Theo trạng thái khoá bảng của giáo viên nếu có |
| L3 | Người tham gia | `GET /livestream/:id/participants` + sự kiện join/leave của LiveKit | Ẩn thông tin theo quyền riêng tư; đếm số người |
| L4 | Xoay ngang + toàn màn hình | F2 | Giữ kết nối khi xoay, không dựng lại phòng |
| L5 | Trạng thái phòng | Sự kiện LiveKit | Mất mạng → "Đang kết nối lại"; giáo viên kết thúc → màn "Buổi học đã kết thúc"; bị kick → thông báo + thoát; tắt tiếng/bật tiếng loa |
| L6 | Giáo viên dùng lại F3/F4 | — | Chat giáo viên chuyển sang realtime topic như học sinh (sửa nhẹ, không đổi giao diện) |

## 5. Giai đoạn M — Tin nhắn

| Mã | Việc | API / sự kiện |
|---|---|---|
| M1 | Danh sách hội thoại (1-1 + nhóm): tin cuối, số chưa đọc, ghim, tắt thông báo; tìm kiếm | `GET /conversations`, `/messages/search`, `/messages/unread`; realtime `conversation_message` trên kênh `user:` |
| M2 | Màn chat: tải trang tin nhắn cũ, gửi, sửa, xoá, ghim, reaction, đã đọc, "đang nhập" | `/conversations/:id/messages*`, `/read`; subscribe `conversation:<id>` |
| M3 | Bắt đầu chat 1-1 từ hồ sơ công khai / bạn bè | `POST /conversations/direct` |
| M4 | Badge tin chưa đọc trên header; mở từ thông báo đẩy | `/messages/unread` + realtime |
| M5 | Bị chặn / chặn người khác | `conversation_blocked_changed`; khoá ô nhập |

## 6. Giai đoạn B — Bạn bè

| Mã | Việc | API |
|---|---|---|
| B1 | Danh sách bạn bè + tóm tắt | `GET /friends`, `/friends/summary` |
| B2 | Lời mời nhận/gửi: chấp nhận, từ chối, huỷ | `/friends/requests*` |
| B3 | Tìm và gửi lời mời | `GET /friends/search`, `POST /friends/requests` |
| B4 | Nút quan hệ trên hồ sơ công khai: Kết bạn / Đã gửi / Bạn bè / Nhắn tin / Chặn | `GET /friends/relationship/:userId` |
| B5 | Huỷ kết bạn, chặn/bỏ chặn, danh sách đã chặn | `DELETE /friends/:userId`, `/friends/blocks*` |

## 7. Giai đoạn G — Nhóm

| Mã | Việc | API |
|---|---|---|
| G1 | Khám phá nhóm + nhóm của tôi | `GET /groups`, `/groups/me/joined`, `/groups/me/owned` |
| G2 | Chi tiết nhóm, tham gia/rời, gửi yêu cầu (nhóm duyệt) | `/groups/:slug`, `/:id/join`, `/:id/leave` |
| G3 | Thành viên, chat nhóm (dùng M2) | `/:id/members`, hội thoại GROUP |
| G4 | Quản lý cho chủ/quản trị nhóm: tạo, sửa, xoá, mời, phân quyền, ban, duyệt yêu cầu | các route quản trị nhóm — **làm sau cùng**, có thể để web nếu cần rút gọn |

## 8. Giai đoạn A — AI chat

| Mã | Việc | API |
|---|---|---|
| A1 | Màn trợ lý AI: hội thoại, câu trả lời chạy dần | `POST /ai/chat/stream` (SSE, đọc bằng `dio` `ResponseType.stream`); lỗi stream → fallback `POST /ai/chat` |
| A2 | Mở từ bài học kèm ngữ cảnh bài (tiêu đề, nội dung) | — |
| A3 | Giới hạn: báo khi bị 429 (20 lần/phút), nút dừng câu trả lời | — |
| A4 | Hiển thị định dạng cơ bản (đoạn, list, code block) không thêm package | — |

## 9. Cần xác minh trước khi làm (đọc backend/web, không chặn giai đoạn L)
1. Tin nhắn có hỗ trợ đính kèm ảnh/file không (API upload riêng cho tin nhắn)?
2. Payload chính xác của LiveKit topic `lk-chat-message` và `whiteboard` (đọc `chat_service.go:110`, `whiteboard_service.go:150` và `RoomClient.tsx`).
3. Học sinh có được giáo viên cấp quyền phát mic/camera không (web có không)?
4. Bạn bè/tin nhắn có giới hạn theo vai trò không (web có `layout.friends-guard`), học sinh dưới tuổi có hạn chế gì?
5. Có thông báo đẩy khi có tin nhắn mới không (để mở đúng hội thoại).

## 10. Điều hướng (khớp plan UI/UX mới)
- **Header:** thêm icon **Tin nhắn** có badge, cạnh Thông báo.
- **Cộng đồng:** Diễn đàn · **Nhóm** · **Bạn bè** · Bảng xếp hạng · Cuộc thi.
- **AI:** nút "Hỏi AI" trong bài học + lối tắt ở Trang chủ.
- **Live:** vẫn vào từ Trang chủ và Lịch.

## 11. Thứ tự và chia việc

| Đợt | Gói | Nội dung | Phụ thuộc |
|---|---|---|---|
| 1 | S1 | F2 + F4 + L2 + L3 + L4 + L5 | — |
| 1 | S2 | F3 + L1 + L6 | — |
| 2 | S3 | F1 (realtime client) | — |
| 3 | S4 | M1–M5 | F1, F3; nên sau gói U0 (shell mới) của plan UI/UX |
| 3 | S5 | B1–B5 | U0 |
| 4 | S6 | G1–G3 (G4 sau) | S4 |
| 4 | S7 | A1–A4 | U0 |

Mỗi gói: Claude agent làm → Codex review chéo (chỉ đọc) → sửa → chạy test vùng mình bằng `ftest.sh`; cuối đợt chạy toàn bộ test + analyze. Gói sở hữu file riêng; ARB qua `l10n_add.py`; DI module riêng (`lib/di/modules/<feature>_module.dart`), codegen qua `codegen.py`.

Ước lượng: đợt 1 ~1 ngày; đợt 2 ~0,5 ngày; đợt 3 ~1,5 ngày; đợt 4 ~1,5 ngày.

## 12. Kiểm thử
- UT: realtime client (nối lại, đăng ký lại kênh, xử lý token hết hạn), parser sự kiện, painter bảng trắng với phần tử lạ, chống trùng tin, SSE parser.
- IT: dùng `FakeBackend` cho REST; fake WebSocket server cục bộ (`HttpServer` + `WebSocketTransformer`) cho realtime; fake connector LiveKit có sẵn.
- Layout: 6 viewport × text scale × sáng/tối; phòng live ở cả dọc và ngang.
- E2E tay: 2 máy (giáo viên web + học sinh mobile) cho chat/bảng trắng live; 2 tài khoản học sinh cho tin nhắn/bạn bè/nhóm. Bổ sung ca vào `docs/testing/student-role/`.

## 13. Rủi ro

| Rủi ro | Giảm thiểu |
|---|---|
| WebSocket rớt trên mạng di động, pin | Backoff, ngắt khi vào nền, đồng bộ lại bằng REST khi nối lại |
| Excalidraw có nhiều loại phần tử | Hỗ trợ loại phổ biến, bỏ qua loại lạ; tải lại snapshot khi lệch version |
| Quyền riêng tư (học sinh nhỏ tuổi nhắn tin người lạ) | Tôn trọng chặn/quan hệ từ backend; làm theo câu hỏi 9.4 |
| Xoay màn hình làm dựng lại phòng LiveKit | Giữ connector ở cubit trên cây widget, chỉ đổi layout |
| Trùng file với plan UI/UX | Đợt 3–4 làm sau gói U0; đợt 1–2 chỉ đụng thư mục live/realtime |

## 14. Tiêu chí hoàn thành
- [ ] Trong phòng live: xem chat realtime và gửi được, xem bảng trắng cập nhật theo giáo viên, xem người tham gia, xoay ngang không mất kết nối; xử lý mất mạng/kết thúc/bị kick.
- [ ] Tin nhắn 1-1 và nhóm realtime: gửi, sửa, xoá, reaction, ghim, đã đọc, badge chưa đọc.
- [ ] Bạn bè: tìm, mời, chấp nhận/từ chối/huỷ, huỷ kết bạn, chặn; nút quan hệ trên hồ sơ công khai.
- [ ] Nhóm: khám phá, tham gia/rời, thành viên, chat nhóm.
- [ ] AI chat stream, có dừng và báo giới hạn.
- [ ] `flutter analyze` 0 error/warning; toàn bộ test pass; Codex review không còn blocker/major; chuỗi qua l10n vi+en.
