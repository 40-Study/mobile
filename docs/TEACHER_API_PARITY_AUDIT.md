# Đối chiếu API luồng giáo viên (P2-5) – kiểm tra tĩnh

Phạm vi: mọi lời gọi `TeacherApi` trong `lib/features/teacher/**` khi `TEACHER_UI_PREVIEW=false`, so với `backend/internal/router/**` + DTO/handler. `TeacherApi._path` tự thêm tiền tố `/api` (`teacher_api.dart:9`); Fiber không bật strict routing nên dấu `/` cuối path không ảnh hưởng.

**Chưa chạy với backend thật.** Mục 5 là checklist QA thủ công, đến giờ chưa có ai chạy. Theo plan, mục P2-5 vẫn để `[ ]`.

Ký hiệu: ✅ khớp · ⚠️ lệch (xem mục 2) · 🔧 đã sửa.

## 1. Bảng endpoint

Đường dẫn file mobile tính từ `lib/features/teacher/`, file backend tính từ `backend/internal/router/`. `$c` = classId.

### Nơi làm việc, hồ sơ, nhắc lịch

| Method + path | Body/query chính | Mobile | Backend | KQ |
|---|---|---|---|---|
| GET `/me/organizations` | `page`, `pageSize` | data/teacher_workplace_controller.dart:35 | profile_router.go:15 (handler đọc `pageSize`) | ✅ |
| POST `/auth/select-org` | `organization_id` | data/teacher_workplace_controller.dart:86 | auth_router.go:94, `SelectOrgRequestDto` | ✅ |
| GET `/auth/me` | – | classes/tools/teacher_class_tools_screen.dart:267 | auth_router.go:102 | ✅ |
| GET `/teacher-profiles/me` | – | profile/teacher_professional_screen.dart:8 | approval_router.go:49 | ✅ |
| POST `/teacher-profiles` | specialization, education, experience_years, department, certificate_info | profile/teacher_professional_screen.dart:76 | teacher_profile_router.go:26 (user_id lấy từ JWT) | ✅ |
| PUT `/teacher-profiles/:id` | như trên | profile/teacher_professional_screen.dart:78 | teacher_profile_router.go:29 | ✅ |
| POST `/teacher-profiles/me/resubmit` | – | profile/teacher_applicant_screen.dart:30 | approval_router.go:50 | ✅ |
| GET/PUT `/reminders/settings` | event_type, remind_before_minutes, channels, is_enabled | profile/teacher_reminders_screen.dart:22,45 | schedule_router.go:70-71 | ✅ |

### Lớp, thành viên, lịch, điểm danh

| Method + path | Body/query chính | Mobile | Backend | KQ |
|---|---|---|---|---|
| GET `/classes/me` | – | data/teacher_core.dart:30 | class_router.go:28 | ✅ |
| GET `/classes` | page, page_size=100 (handler giới hạn 100) | classes/teacher_classes_screen.dart:47 | class_router.go:27 | ✅ |
| POST `/classes` | name, description, max_students | classes/teacher_class_editor.dart:55 | class_router.go:26, `CreateClassDTO` | ✅ |
| GET/PUT `/classes/:id` | + status | classes/teacher_class_editor.dart:59,65 | class_router.go:29-30, `UpdateClassDTO` | ✅ |
| GET `/classes/$c/{teachers,students}` | page, page_size | classes/teacher_class_screen.dart:118,193 | class_router.go:36,42 | ✅ |
| GET `/classes/$c/{assignable-teachers,enrollable-students}` | `keyword` | classes/tools/teacher_class_tools_screen.dart:136 | class_router.go:37,43 | ✅ |
| POST `/classes/$c/teachers` | teacher_id, role | classes/tools/teacher_class_tools_screen.dart:165 | class_router.go:34, `AssignTeacherDTO` | ✅ |
| POST `/classes/$c/students` | student_id | như trên | class_router.go:40, `EnrollStudentDTO` | ✅ |
| DELETE `/classes/$c/{teachers,students}/:uid` | – | classes/tools/teacher_class_tools_screen.dart:228 | class_router.go:35,41 | ✅ |
| GET `/me/timetable` | sessions_from, sessions_to | data/teacher_core.dart:147 | schedule_router.go:64 | ✅ |
| GET/POST/PUT/DELETE `/classes/$c/schedules[/:id]` | day_of_week, start_time, end_time, room, effective_from/until | classes/teacher_class_screen.dart:122,244; schedule/teacher_schedule_editor.dart:175,180 | schedule_router.go:22-28 | ✅ |
| GET/POST `/classes/$c/sessions` | date, start_time, end_time, topic, notes | classes/teacher_class_screen.dart:153; schedule/teacher_schedule_editor.dart:175 | schedule_router.go:39-40 (backend giới hạn page_size ≤50, về 20; mobile vẫn đi hết các trang theo `total`) | ✅ |
| GET/PUT `/classes/$c/sessions/:id` | status=cancelled, cancel_reason | schedule/teacher_session_screen.dart:49,90 | schedule_router.go:41-42 (PUT huỷ buổi theo cùng luật với DELETE) | ✅ |
| POST `/classes/$c/sessions/generate` | start_date, end_date | schedule/teacher_schedule_editor.dart:148 | schedule_router.go:44 | ✅ |
| GET `/sessions/:id/attendances` | – | schedule/teacher_attendance_screen.dart:59,103 | schedule_router.go:52 | ✅ |
| POST `/sessions/:id/attendances/bulk` | attendances[{student_id,status,note}] | schedule/teacher_attendance_screen.dart:95 | schedule_router.go:54 | ✅ |

### Bài tập lập trình, điểm

| Method + path | Body/query chính | Mobile | Backend | KQ |
|---|---|---|---|---|
| GET `/classes/$c/assignments` | page, page_size | classes/tools/teacher_assignment_screen.dart:162 | livestream_router.go:74 | ✅ |
| POST `/assignments` | class_id, type(homework/project), title, description, difficulty, language[], start/end_time, các trường nộp muộn | classes/tools/teacher_assignment_screen.dart:91 | livestream_router.go:62, `CreateAssignmentDTO` | ✅ |
| GET/PUT `/assignments/:id` | title, description, starter_code | classes/tools/teacher_assignment_detail.dart:57,104 | livestream_router.go:64,66 | ✅ |
| POST `/assignments/:id/{publish,unpublish}` | – | classes/tools/teacher_assignment_detail.dart:38 | livestream_router.go:68-69 | ✅ |
| GET/POST `/assignments/:id/testcases` | input, expected_output, is_hidden | classes/tools/teacher_assignment_records.dart:52,73 | livestream_router.go:70-71 | ✅ |
| DELETE `/assignments/:id/testcases/:tcId` | – | classes/tools/teacher_assignment_records.dart:134 | livestream_router.go:78 | ✅ |
| GET `/submissions/assignment/:id` | page, page_size | classes/tools/teacher_assignment_records.dart:74 | livestream_router.go:89 | ✅ |
| GET/POST/PUT/DELETE `/classes/$c/grade-columns[/:id]` | name, grade_type, max_score, weight | classes/tools/teacher_grade_columns_screen.dart:64,66,122 | grade_router.go:24-31 | ✅ |
| PUT `/classes/$c/grade-columns/reorder` | column_ids[] | classes/tools/teacher_grade_columns_screen.dart:129 | grade_router.go:29 | ✅ |
| GET `/classes/$c/grades` | – | classes/tools/teacher_gradebook_screen.dart:42 | grade_router.go:40 | ✅ |
| POST `/classes/$c/grades/bulk` | grades[{student_id,title,grade_type,score,max_score,weight}] | classes/tools/teacher_gradebook_screen.dart:95 (`data/grade_rules.dart:26`) | grade_router.go:42, `BulkCreateGradesDTO` | ✅ |
| PUT `/grades/:id` | score, feedback | classes/tools/teacher_gradebook_screen.dart:129 | grade_router.go:47 | ✅ |
| GET `/classes/$c/final-grades` | – | classes/tools/widgets/final_grades.dart:53 | grade_router.go:57 | ✅ |
| POST `/classes/$c/final-grades/{calculate,finalize}` | – | classes/tools/widgets/final_grades.dart:34 | grade_router.go:56,59 | ✅ |
| PUT `/classes/$c/final-grades/:id` | notes | classes/tools/widgets/final_grades.dart:101 | grade_router.go:58 | ✅ |

### Khóa học, giáo trình, quiz, bài lập trình

| Method + path | Body/query chính | Mobile | Backend | KQ |
|---|---|---|---|---|
| GET `/courses/mine` | status, keyword, page, page_size | courses/teacher_courses_screen.dart:207 | course_router.go:40 | ✅ |
| GET `/courses/:id` | – | courses/course_detail_screen.dart:156 | course_router.go:41 | ✅ |
| POST `/courses/` / PUT `/courses/:id` | title, …, tag_ids, level, price, discount_*, category_id; PUT thêm sequential, min_video_pct | courses/course_metadata_editor.dart:115,117 | course_router.go:44-45 (instructor_id lấy từ JWT) | ✅ |
| POST `/courses/:id/{submit,withdraw}-review` | – | courses/course_detail_screen.dart:122 | approval_router.go:34,37 | ✅ |
| GET `/courses/:id/enrollments` | page, page_size | courses/widgets/course_enrollments.dart:24 | enrollment_router.go:30 | ✅ |
| GET `/categories`, GET `/tags/` | page, page_size, keyword | courses/course_metadata_editor.dart:24; courses/course_tag_picker.dart:58 | category_router.go:30,43 | ✅ |
| GET/POST/PUT/DELETE `/courses/:id/sections/[:sid]` | title, description, display_order | courses/course_outline_screen.dart:34,85,98; courses/editors/outline_item_editor.dart:89 | course_router.go:86-91 | ✅ |
| PUT `…/sections/reorder`, `/sections/:sid/lessons/reorder`, `/lessons/:id/contents/reorder` | items[{id,display_order}] | courses/course_outline_screen.dart:98; courses/lesson_contents_screen.dart:80 | course_router.go:89,100,115 (web cũng gửi display_order từ 0) | ✅ |
| POST `/sections/:sid/lessons/`, PUT/DELETE `/lessons/:id` | + duration_minutes, is_preview, is_mandatory | courses/editors/outline_item_editor.dart:89-90 | course_router.go:98,107-108 | ✅ |
| GET/POST/PUT/DELETE `/lessons/:id/contents/[:cid]` | type, title, is_mandatory, article_body / video_url,duration,subtitle_url / quiz_id / exercise_id | courses/content/lesson_content_editor.dart:256-257; courses/lesson_contents_screen.dart:92,181 | course_router.go:113-117, `CreateLessonContentDTO` | ✅ |
| GET `/lessons/:id/quizzes`, GET `/exercises/` | page, page_size | courses/content/content_resource_picker.dart:31 | quiz_router.go:70; exercise_router.go:28 | ✅ |
| POST `/quizzes/` / PUT `/quizzes/:id` / GET `/quizzes/:id` | title, description, pass_percentage, max_attempts, time_limit_minutes, shuffle_*, show_correct_answers, course_id, lesson_id | courses/editors/quiz_settings.dart:119-120; courses/quiz_editor_screen.dart:111 | quiz_router.go:25-28 | ✅ |
| POST/PUT/DELETE `/quizzes/:id/questions/[:qid]` | question_text, question_type, points, explanation, answers[] | courses/editors/question_editor.dart:190-191; courses/quiz_editor_screen.dart:189 | quiz_router.go:38,43-44 | ✅ |
| PUT `/quizzes/:id/questions/reorder` | question_ids[] | courses/quiz_editor_screen.dart:203 | quiz_router.go:42 | ✅ |
| POST `/exercises/` / PUT/GET `/exercises/:id` | title, description, language[], starter_code, difficulty, time/memory_limit, pass_percentage | courses/editors/exercise_settings.dart:124-125; courses/exercise_editor_screen.dart:115 | exercise_router.go:27,29-30 | ✅ |
| GET/POST `/exercises/:id/testcases`, POST `…/import`, DELETE `…/:tcId` | input, expected_output, is_hidden, display_order / test_cases[] | courses/editors/testcase_editor.dart:91,95; courses/exercise_editor_screen.dart:73,116 | exercise_router.go:37-39,41 | ✅ |
| `/videos/upload/{init,presigned-urls,chunk-complete,complete}` (POST), `/:id/{resume,status}` (GET), `/incomplete` (GET), `/:id` (DELETE), `/:id/reprocess` (POST) | resource_id, resource_type=course, original_file_name, content_type, file_size / upload_id, chunk_numbers / chunk_number, etag, size | data/video_upload_controller.dart:59-167; advanced/teacher_video_upload_screen.dart:123,159,226 | video_upload_router.go:33-57 | ✅ |

### Livestream, chat, bảng trắng, tin nhắn, thảo luận, cuộc thi, ví

| Method + path | Body/query chính | Mobile | Backend | KQ |
|---|---|---|---|---|
| GET/POST `/livestream` | page, page_size / title, class_id, max_viewers, is_recorded | advanced/teacher_live_sessions_screen.dart:98,150 | livestream_router.go:14-15 | ✅ |
| GET/DELETE `/livestream/:id`; POST `…/{start,end,join,leave}` | join: name | advanced/teacher_live_sessions_screen.dart:281-326; advanced/teacher_live_room_screen.dart:53 | livestream_router.go:16-22 | ✅ |
| GET `…/participants`; POST `…/{mute,kick}` | user_id, action | advanced/teacher_live_room_screen.dart:355,388 | livestream_router.go:23-25 | ✅ |
| POST `…/{lock,unlock}-whiteboard` | – | advanced/teacher_live_tools.dart:267 | livestream_router.go:26-27 | ✅ |
| POST `/chat/send`, GET `/chat/:sid/messages`, DELETE `/chat/:id`, POST `/chat/:id/{pin,unpin}` | session_id, message | advanced/teacher_live_tools.dart:38-62,148 | livestream_router.go:35-39 | ✅ |
| GET/POST `/whiteboard/:sid/snapshot`, POST `…/event` | session_id, elements, app_state, version / type, action, payload | advanced/teacher_live_tools.dart:206-248 | livestream_router.go:45-47 | ✅ |
| GET `/conversations`, GET `/:id`, GET/POST `/:id/messages`, POST `/:id/read`, POST `/direct` | page, limit / type=TEXT, content / user_id | advanced/teacher_messages_screen.dart:55; advanced/teacher_conversation_screen.dart:55-74; advanced/teacher_contact_picker_screen.dart:110 | message_routes.go:18-31 | ✅ |
| GET `/teachers/me/students` | page, page_size | advanced/teacher_contact_picker_screen.dart:79 | teacher_router.go:21 | ✅ |
| GET/POST `/discussions`, GET `/:slug`, POST `/:slug/comments` | page, page_size / title, content, category=qna, lesson_id | advanced/teacher_discussions_screen.dart:71,124,243,272 | discussion_router.go:15-31 | ✅ |
| GET `/lessons/:id/discussions` | page, **limit** | advanced/teacher_discussions_screen.dart:124 | discussion_router.go:29 (handler đọc `limit`) | 🔧 |
| GET `/contests/manage`, `/manage/quiz-options`, `/manage/:id`, `/manage/:id/participants` | page, limit | advanced/teacher_contests_screen.dart:47; advanced/teacher_contest_editor.dart:158; advanced/teacher_contest_detail_screen.dart:77,126 | contest_routes.go:47-50 | ✅ |
| POST `/contests`, PUT/DELETE `/contests/:id`, POST `/:id/submit-review` | title, description, quiz_id, start/end_time, duration_minutes, max_participants, is_public, prizes | advanced/teacher_contest_editor.dart:122,124; advanced/teacher_contest_detail_screen.dart:46,49 | contest_routes.go:56-59 | 🔧 (CODING: chuyển sang web) |
| GET `/wallet/teacher/me`, PUT `/wallet/teacher/bank-info` | bank_name, bank_account_number, bank_account_name | earnings/teacher_earnings_screen.dart:103,133 | wallet_router.go:27,29 | ✅ |
| GET `/wallet/teacher/transactions` | page, limit, **type=income/refund** | earnings/teacher_wallet_history.dart:58 | wallet_router.go:28; `repository/wallet_repository.go:169` | 🔧 |
| GET/POST `/wallet/teacher/withdrawals`, POST `/:id/cancel` | amount | earnings/teacher_earnings_screen.dart:62; earnings/teacher_wallet_history.dart:58,136 | withdrawal_router.go:31-34 | ✅ |

**Tổng (gộp theo nhóm dòng ở trên):** khoảng 115 cặp method+path riêng biệt. **112 khớp**, **2 lệch query đã sửa**, **1 lệch hành vi đã xử lý bằng UX** (cuộc thi CODING chuyển sang sửa trên web). Không có endpoint nào sai method, và không endpoint nào thiếu route ở backend.

## 2. Danh sách lệch

1. 🔧 **Lọc "Hoàn tiền" trong lịch sử giao dịch** (`earnings/teacher_wallet_history.dart:45`): mobile gửi `type=expense`, còn backend chỉ nhận `income`/`refund` (`wallet_repository.go:169-174`, web gửi `refund` ở `web/src/app/(teacher)/teacher/wallet/page.tsx:54`). Giá trị lạ rơi vào nhánh mặc định "không lọc", nên tab "Hoàn tiền" hiện **mọi** giao dịch, kể cả thu nhập.
2. 🔧 **Phân trang thảo luận theo bài học** (`advanced/teacher_discussions_screen.dart:124`): mobile gửi `page_size=20` nhưng `ListByLesson` chỉ đọc `limit` (mặc định 10, `handler/discussion_handler.go:111`). Nút "Tiếp" lại tính theo 20 bài một trang, nên phần cuối danh sách không bao giờ hiện ra. Nhánh này hiện chưa được gọi (`TeacherDiscussionsScreen` chỉ được mở không kèm `lessonId`), nên đây là lỗi tiềm ẩn.
3. 🔧 **Sửa cuộc thi loại CODING** (`advanced/teacher_contest_editor.dart`): form chỉ hỗ trợ QUIZ và không gửi `type`/`problems`. Với cuộc thi CODING, backend tự đặt `type=CODING` và chạy `validateCodeProblems([])` (`service/contest_lifecycle_service.go:98`, `service/contest_validation.go:150`), nên request bị trả 400.
   - **Đã xử lý** theo quyết định UX: ở `advanced/teacher_contest_detail_screen.dart`, khi `type == 'CODING'` thì không mở form sửa. Nút đổi thành "Sửa trên web", bấm vào chỉ hiện dialog giải thích, không gọi API. Cuộc thi QUIZ vẫn mở form như cũ.
   - Không mở bằng url_launcher, vì app chưa có cấu hình base URL web. Trang sửa trên web là `/teacher/contests/[id]`.
   - Form **tạo** mới không có lựa chọn loại và không gửi `type`, nên backend luôn tạo QUIZ (`contest_lifecycle_service.go:66`). Form này không bị lỗi 400, nên giữ nguyên.
   - Test: `test/features/teacher/contest_coding_test.dart`.

Không phải lệch, nhưng cần biết:
- Bulk grade (`grade_rules.dart:26`) gắn điểm với cột theo `title`/`grade_type`, vì `CreateGradeDTO` không có `column_id`. Đây là thiết kế phía backend.
- Sửa quiz không bỏ được giới hạn thời gian: khi để trống, mobile gửi `time_limit_minutes: null`, mà `UpdateQuizDTO` dùng pointer nên `null` nghĩa là "không đổi".

## 3. Thao tác thiếu trên mobile, hoặc dữ liệu giả khi tắt preview

Khi preview tắt, không tìm thấy dữ liệu cứng hay thông báo thành công giả nào. Thông báo "Đã lưu điểm danh" (`schedule/teacher_attendance_screen.dart:127`) chỉ hiện sau khi ghi thành công **và** đọc lại từ server.

Backend có route nhưng mobile chưa có UI (so với web cần QA xác nhận thêm):
- Xoá khóa học (`DELETE /courses/:id`), xoá lớp (`DELETE /classes/:id`), xoá bài tập (`DELETE /assignments/:id`), xoá/nhân bản quiz, xoá bài lập trình.
- Sửa testcase bài lập trình (`PUT /exercises/:id/testcases/:tcId`) và import testcase cho assignment (`POST /assignments/:id/testcases/import`).
- Sửa phòng livestream, đặt `scheduled_at`/`location` (`PUT /livestream/:id`), chia sẻ màn hình (`/screenshare/*`).
- Xoá điểm (`DELETE /grades/:id`), sửa từng bản ghi điểm danh (`PUT /sessions/:id/attendances/:id`, mobile dùng bulk).
- Gán nội dung bài học cho lớp (`/lesson-contents/:id/classes*`).
- Tạo/sửa cuộc thi CODING: mobile chưa có UI, phải làm trên web. Nút sửa trên mobile đã báo "Sửa trên web" (xem lệch 3).
- Câu tự luận trong quiz: UI đã ghi rõ là backend chưa chấm tay (`courses/editors/question_editor.dart:116`).

## 4. Kiểm tra preview

- **Cờ** `TeacherPreviewApi.enabled = !kReleaseMode && TEACHER_UI_PREVIEW` (`data/teacher_preview_api.dart:11`). Giá trị mặc định lấy từ `kPreviewDataEnabled` (`lib/config/preview_flags.dart`), chỉ là `true` khi `ENV=dev` và không phải bản product.
  - Bản release luôn tắt preview.
  - Bản `ENV=qa`/`prod` mặc định cũng tắt.
  - Preview chỉ bật nếu ai đó cố ý truyền `--dart-define=PREVIEW_DATA=true` hoặc `TEACHER_UI_PREVIEW=true` ở bản không phải release.
- **Chặn ghi**: `post/put/patch/delete` đều ném `FormatException('Dữ liệu mẫu chỉ dùng để xem giao diện…')` (`data/teacher_preview_api.dart:447-454`). GET tới path không có trong mẫu cũng ném lỗi (`:441`), không rơi về API thật.
- **Không rò sang API thật**: mọi màn con được truyền `api` từ `TeacherShell`. `TeacherApi()` mặc định chỉ dùng khi caller không truyền gì, ví dụ `TeacherApplicantScreen` ở `main_screen.dart:40`, màn này không thuộc preview. Realtime/WebSocket trong preview trỏ vào `preview.invalid`, nên không kết nối được.
- **Banner demo** (🔧 đã sửa): widget chung `presentation/widgets/teacher_preview_banner.dart`.
  - `TeacherShell` bọc `TeacherPreviewScope(enabled: _api is TeacherPreviewApi)` và hiện `TeacherPreviewBanner` ở header cho tab 0–3. Tab 4 không cần banner.
  - Mọi màn push sâu đều đi qua `teacherRoute` (`teacherPush` cũng dùng nó). Mọi `MaterialPageRoute` trong `lib/features/teacher/**` đã được thay bằng `teacherRoute`.
  - `teacherRoute` đọc scope từ context lúc push. Nếu preview bật, nó gắn banner phía trên page và truyền scope tiếp xuống, nên màn lồng nhiều cấp vẫn có banner. Preview tắt thì không có banner.
  - Dialog (`DialogRoute`, `showDialog`, bottom sheet) không gắn banner.
  - Test: `test/features/teacher/preview_banner_test.dart`, gồm shell + chi tiết khóa ở chế độ preview và API thật, và push lồng 2 cấp khi bật/tắt.

## 5. Đã sửa

| File | Thay đổi | Test |
|---|---|---|
| `lib/features/teacher/presentation/earnings/teacher_wallet_history.dart` | Đổi giá trị segment "Hoàn tiền" từ `expense` sang `refund` | `test/features/teacher/api_parity_test.dart` → `TeacherWalletHistory` |
| `lib/features/teacher/presentation/advanced/teacher_discussions_screen.dart` | Route theo bài học gửi `limit`, route chung giữ `page_size` | `api_parity_test.dart` → `TeacherDiscussionsScreen` (2 case) |
| `lib/features/teacher/presentation/advanced/teacher_contest_detail_screen.dart` | Cuộc thi CODING: nút "Sửa trên web" kèm dialog, không mở form, không gọi API | `contest_coding_test.dart` (CODING / QUIZ) |
| `lib/features/teacher/presentation/widgets/teacher_preview_banner.dart` (mới), `widgets/teacher_widgets.dart`, `teacher_shell.dart` và các màn trước đây dùng `MaterialPageRoute` (courses/*, earnings/teacher_earnings_screen.dart, classes/tools/teacher_assignment_screen.dart) | Banner demo dùng chung cho mọi màn teacher qua `teacherRoute` | `preview_banner_test.dart` (4 case) |

- Đã kiểm tra test fail với code cũ: `Expected 'refund', Actual 'expense'` và `limit: Expected 20, Actual null`.
- Đã giả lập code cũ (scope tắt, `teacherPush` dùng `MaterialPageRoute` thô; detail screen bản HEAD): test banner fail, `Found 0 widgets with text "Dữ liệu mẫu · Chỉ xem giao diện"`, và test CODING fail.
- `flutter test test/features/teacher`: 85/85 pass. Thêm `test/screens/all_screens_test.dart` thì tổng cộng 299 pass.
- `dart analyze` trên các file đã sửa: không có error/warning, chỉ còn info độ dài dòng có từ trước.

## 6. Checklist QA thủ công (tài khoản `teacher1@demo.com`)

Chuẩn bị: build `--flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa --dart-define=TEACHER_UI_PREVIEW=false`, sau đó xác nhận **không** có dòng "Dữ liệu mẫu · Chỉ xem giao diện". Ghi lại phiên bản mobile/web/backend. Bắt request bằng proxy hoặc log đã ẩn token. Với mỗi bước, mở cùng đối tượng trên web để so, rồi tải lại app.

- [ ] Chọn nơi làm việc (cá nhân ↔ tổ chức): danh sách lớp/lịch đổi đúng phạm vi; không còn là thành viên thì có báo lỗi.
- [ ] Lịch dạy: tuần có lịch lặp, buổi phát sinh, buổi đã huỷ; không trùng, không hiện buổi đã huỷ.
- [ ] Lớp: tạo, sửa (tên, sĩ số, trạng thái); lớp archived chỉ được đọc; tài khoản không có quyền nhận 403 kèm thông báo.
- [ ] Thành viên: tìm theo từ khoá, thêm/xoá học viên, thêm trợ giảng (primary/assistant).
- [ ] Lịch lớp: thêm/sửa/xoá lịch lặp; sinh buổi theo khoảng ngày; tạo buổi lẻ; huỷ buổi chưa diễn ra (buổi đã bắt đầu thì bị chặn).
- [ ] Điểm danh: lớp có >20 học viên; lưu hàng loạt; đọc lại khớp với web.
- [ ] Bài tập: tạo homework, công bố/thu hồi, thêm/xoá testcase, xem bài nộp.
- [ ] Bảng điểm: tạo/sửa/sắp xếp/xoá cột; nhập điểm hàng loạt (vượt thang điểm thì bị chặn); sửa một điểm; tính và chốt tổng kết; sửa nhận xét.
- [ ] Khóa học: tạo, sửa metadata/giá/tag; thêm/sắp xếp/xoá chương, bài, nội dung (bài viết, video, quiz, bài lập trình); gửi duyệt và rút duyệt; khóa đang chờ duyệt thì không sửa được.
- [ ] Quiz/bài lập trình: tạo, sửa, thêm/sắp xếp câu hỏi; thêm/import testcase.
- [ ] Video: tải lên, tạm dừng rồi tiếp tục, xem trạng thái xử lý, reprocess.
- [ ] Livestream: tạo phòng, bắt đầu, vào phòng, chat (ghim/xoá), bảng trắng, khoá bảng, mute/kick, kết thúc.
- [ ] Tin nhắn: mở hội thoại từ danh bạ lớp và từ `/teachers/me/students`; gửi tin; đánh dấu đã đọc.
- [ ] Cuộc thi: tạo QUIZ, sửa, gửi duyệt, xoá bản nháp; mở một cuộc thi CODING tạo từ web, xác nhận nút hiện "Sửa trên web" và dialog hiện lên, không có request PUT.
- [ ] Ví: xem số dư; tab "Thu nhập" và "Hoàn tiền" khớp với web (sau bản sửa); cập nhật ngân hàng; tạo và huỷ yêu cầu rút.
- [ ] Hồ sơ chuyên môn và nhắc lịch: lưu xong tải lại vẫn còn.
- [ ] Build preview (`TEACHER_UI_PREVIEW=true`): vào chi tiết lớp/khóa, editor, ví, livestream, cuộc thi đều thấy banner "Dữ liệu mẫu". Build thật thì không thấy banner.
- [ ] Hết phiên (xoá token hoặc chờ hết hạn): thông báo đăng nhập lại; không hiện trạng thái thành công.
