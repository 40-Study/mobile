#!/usr/bin/env bash
# Seed dữ liệu cho docs/QA_MANUAL_UI_SCRIPT.md (mục 0.3) trên backend LOCAL.
# Gọi API thật (không sửa code backend); chỉ user "chưa có vai trò" và thông báo
# mẫu được ghi thẳng vào Postgres local vì không có API tương ứng.
#
# Yêu cầu: backend chạy ở $API, đã `go run ./cmd/seed`; docker container
# study_postgres; jq, curl.
# Chạy lại được nhiều lần: bản ghi [QA] đã có thì bỏ qua.
set -euo pipefail

API="${API:-http://localhost:5001/api}"
PG_CONTAINER="${PG_CONTAINER:-study_postgres}"
PASSWORD="${QA_PASSWORD:-Demo@123}"
DEVICE='{"device_id":"6f0e3c8a-1b2d-4e5f-9a7b-0c1d2e3f4a5b","device_name":"qa-seed","os":"macos"}'

FREE_TITLE='[QA] Khoá miễn phí'
ARCH_TITLE='[QA] Khoá đã ngừng bán'
NO_DUE_TITLE='[QA] Bài tập không có hạn nộp'
URGENT_TITLE='[QA] Bài tập sắp hết hạn'
SESSION_TOPIC='[QA] Buổi học đang diễn ra'
NEW_EMAIL='qa.norole@demo.com'
CLASS_NAME='Lớp Flutter Mobile K5 - Sáng thứ 7'

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

sql() {
  docker exec -i "$PG_CONTAINER" sh -c \
    'psql -X -q -t -A -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
}

# call METHOD PATH TOKEN [JSON] → in body; dừng nếu HTTP >= 400
call() {
  local method=$1 path=$2 token=$3 body=${4:-}
  local out status
  out=$(mktemp)
  status=$(curl -sS -o "$out" -w '%{http_code}' -X "$method" "$API$path" \
    -H "Authorization: Bearer $token" -H 'Content-Type: application/json' \
    ${body:+-d "$body"})
  if [[ $status -ge 400 ]]; then
    die "$method $path → $status: $(jq -c '{code,message,error}' "$out" 2>/dev/null || cat "$out")"
  fi
  cat "$out"; rm -f "$out"
}

# login EMAIL ROLE_NAME → access token (chọn system role nếu backend hỏi)
login() {
  local email=$1 role=$2 res token session role_id
  local try
  # /auth/login giới hạn ~5 lần/phút/IP → chờ rồi thử lại khi bị 429
  for try in 1 2 3 4 5; do
    res=$(curl -sS -w '\n%{http_code}' -X POST "$API/auth/login" -H 'Content-Type: application/json' \
      -d "{\"email\":\"$email\",\"password\":\"$PASSWORD\",\"device_info\":$DEVICE}")
    [[ ${res##*$'\n'} == 429 ]] || break
    log "Bị rate limit khi đăng nhập $email, chờ 20s (lần $try)" >&2
    sleep 20
  done
  res=${res%$'\n'*}
  token=$(jq -r '.data.access_token // empty' <<<"$res")
  if [[ -z $token ]]; then
    session=$(jq -r '.data.session_token // empty' <<<"$res")
    [[ -n $session ]] || die "login $email: $(jq -c '.message' <<<"$res")"
    role_id=$(jq -r --arg r "$role" \
      '.data.roles[] | select(.type=="system" and .role_name==$r) | .id' <<<"$res" | head -1)
    [[ -n $role_id ]] || die "login $email: không có role $role"
    res=$(curl -sS -X POST "$API/auth/select-role" -H 'Content-Type: application/json' \
      -d "{\"session_token\":\"$session\",\"role_id\":\"$role_id\",\"role_type\":\"system\"}")
    token=$(jq -r '.data.access_token // empty' <<<"$res")
    [[ -n $token ]] || die "select-role $email: $(jq -c '.message' <<<"$res")"
  fi
  printf '%s' "$token"
}

user_id() { echo "select id from users where email='$1' and deleted_at is null;" | sql; }
course_id_by_title() {
  echo "select id from courses where title='$1' and deleted_at is null limit 1;" | sql
}

# Khoá [QA] tạo dở (chưa published/archived) → xoá để tạo lại sạch
drop_unfinished() {
  local id
  id=$(echo "select id from courses where title='$1' and deleted_at is null and status not in ('published','archived') limit 1;" | sql)
  if [[ -n $id ]]; then
    log "Xoá bản tạo dở của $1"
    call DELETE "/courses/$id" "$TEACHER" >/dev/null
  fi
}

curl -fsS "$API/health" >/dev/null || die "Backend không chạy ở $API"
command -v jq >/dev/null || die "Cần jq"

log "Đăng nhập teacher1 / admin / student1"
TEACHER=$(login teacher1@demo.com TEACHER)
ADMIN=$(login admin@demo.com SYSTEM_ADMIN)
STUDENT1=$(login student1@demo.com STUDENT)
TEACHER_ID=$(user_id teacher1@demo.com)
# Mượn ảnh bìa của khoá seed (submit-review bắt buộc có ảnh bìa)
THUMB=$(echo "select thumbnail_url from courses where thumbnail_url is not null and deleted_at is null limit 1;" | sql)

# create_course TITLE PRICE IS_FREE → course id (đã duyệt, published)
create_course() {
  local title=$1 price=$2 free=$3 id
  id=$(call POST /courses "$TEACHER" "$(jq -nc \
    --arg i "$TEACHER_ID" --arg t "$title" --argjson p "$price" --argjson f "$free" --arg th "$THUMB" \
    '{instructor_id:$i,title:$t,level:"beginner",language:"vi",price:$p,is_free:$f,thumbnail_url:$th,
      short_description:"Khoá dùng cho kịch bản QA mobile",
      description:"Dữ liệu kiểm thử, tạo bởi scripts/qa/seed_qa_data.sh"}')" | jq -r '.data.id')
  [[ $id != null ]] || die "Không tạo được khoá $title"
  printf '%s' "$id"
}

# add_lesson COURSE_ID SECTION_ID TITLE ORDER → lesson id (có nội dung article)
add_lesson() {
  local sid=$2 title=$3 order=$4 lid
  lid=$(call POST "/sections/$sid/lessons" "$TEACHER" "$(jq -nc --arg t "$title" --argjson o "$order" \
    '{title:$t,display_order:$o,duration_minutes:10,is_mandatory:true}')" | jq -r '.data.id')
  call POST "/lessons/$lid/contents" "$TEACHER" "$(jq -nc --arg t "$title" \
    '{type:"article",title:$t,article_body:"Nội dung bài học dùng để kiểm thử.",display_order:1}')" >/dev/null
  printf '%s' "$lid"
}

publish_course() {
  call POST "/courses/$1/submit-review" "$TEACHER" '{}' >/dev/null
  call POST "/admin/courses/$1/approve" "$ADMIN" '{}' >/dev/null
}

# 1. K-FREE: 2 bài, bài 1 có tài liệu, bài 2 có quiz
drop_unfinished "$FREE_TITLE"
FREE_ID=$(course_id_by_title "$FREE_TITLE")
if [[ -z $FREE_ID ]]; then
  log "Tạo $FREE_TITLE"
  FREE_ID=$(create_course "$FREE_TITLE" 0 true)
  SID=$(call POST "/courses/$FREE_ID/sections" "$TEACHER" \
    '{"title":"Chương 1","display_order":1}' | jq -r '.data.id')
  L1=$(add_lesson "$FREE_ID" "$SID" 'Bài 1: Có tài liệu đính kèm' 1)
  L2=$(add_lesson "$FREE_ID" "$SID" 'Bài 2: Có bài kiểm tra' 2)

  pdf=$(mktemp -t qa-doc).pdf
  printf '%%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%%%EOF\n' >"$pdf"
  curl -fsS -X POST "$API/lessons/$L1/attachments" -H "Authorization: Bearer $TEACHER" \
    -F "file=@$pdf;filename=tai-lieu-qa.pdf;type=application/pdf" >/dev/null \
    || die "Upload tài liệu thất bại (MinIO đang chạy?)"
  rm -f "$pdf"

  QID=$(call POST /quizzes "$TEACHER" "$(jq -nc --arg l "$L2" --arg c "$FREE_ID" \
    '{lesson_id:$l,course_id:$c,title:"[QA] Quiz bài 2",pass_percentage:50,max_attempts:10,
      trigger_type:"manual",show_correct_answers:true}')" | jq -r '.data.id')
  for n in 1 2; do
    call POST "/quizzes/$QID/questions" "$TEACHER" "$(jq -nc --argjson n "$n" \
      '{question_text:("Câu \($n): 1 + \($n) bằng mấy?"),question_type:"single_choice",display_order:$n,
        answers:[{answer_text:("\(1+$n)"),is_correct:true,display_order:1},
                 {answer_text:"0",is_correct:false,display_order:2}]}')" >/dev/null
  done
  publish_course "$FREE_ID"
else
  log "Bỏ qua $FREE_TITLE (đã có)"
fi

# 2. K-ARCH: HS1 lưu trước khi ngừng bán để mở lại từ Đã lưu
drop_unfinished "$ARCH_TITLE"
ARCH_ID=$(course_id_by_title "$ARCH_TITLE")
if [[ -z $ARCH_ID ]]; then
  log "Tạo $ARCH_TITLE"
  ARCH_ID=$(create_course "$ARCH_TITLE" 199000 false)
  SID=$(call POST "/courses/$ARCH_ID/sections" "$TEACHER" \
    '{"title":"Chương 1","display_order":1}' | jq -r '.data.id')
  add_lesson "$ARCH_ID" "$SID" 'Bài 1' 1 >/dev/null
  publish_course "$ARCH_ID"
  call POST /wishlist "$STUDENT1" "{\"course_id\":\"$ARCH_ID\"}" >/dev/null
  call PUT "/courses/$ARCH_ID" "$TEACHER" '{"status":"archived"}' >/dev/null
else
  log "Bỏ qua $ARCH_TITLE (đã có)"
fi

# 3. Bài tập cho HS1 (lớp Flutter của teacher1): 1 không hạn, 1 còn ~5h30
CLASS_ID=$(echo "select id from classes where name='$CLASS_NAME' and deleted_at is null;" | sql)
[[ -n $CLASS_ID ]] || die "Không thấy lớp $CLASS_NAME (chưa seed?)"
add_homework() {
  local title=$1 due=$2 exists aid
  exists=$(echo "select 1 from assignments where title='$title' and deleted_at is null;" | sql)
  if [[ -n $exists ]]; then log "Bỏ qua $title (đã có)"; return; fi
  log "Tạo $title"
  aid=$(call POST /assignments "$TEACHER" "$(jq -nc --arg c "$CLASS_ID" --arg t "$title" --arg d "$due" \
    '{class_id:$c,type:"homework",title:$t,description:"Bài tập dùng cho kịch bản QA.",
      difficulty:"easy",language:["dart"],time_limit:2,memory_limit:256,
      allow_late_submission:true} + (if $d == "" then {} else {end_time:$d} end)')" | jq -r '.data.id')
  call POST "/assignments/$aid/publish" "$TEACHER" '{}' >/dev/null
}
add_homework "$NO_DUE_TITLE" ''
add_homework "$URGENT_TITLE" "$(date -u -v+5H -v+30M '+%Y-%m-%dT%H:%M:%SZ')"

# 4. Buổi học đang diễn ra hôm nay (giờ VN)
EXISTS=$(echo "select 1 from class_sessions where topic='$SESSION_TOPIC' and date=(now() at time zone 'Asia/Ho_Chi_Minh')::date and deleted_at is null;" | sql)
if [[ -z $EXISTS ]]; then
  log "Tạo $SESSION_TOPIC"
  TODAY=$(TZ=Asia/Ho_Chi_Minh date '+%Y-%m-%d')
  START=$(TZ=Asia/Ho_Chi_Minh date -v-30M '+%H:%M')
  END=$(TZ=Asia/Ho_Chi_Minh date -v+90M '+%H:%M')
  # Không cho buổi học vắt qua nửa đêm
  [[ $(TZ=Asia/Ho_Chi_Minh date -v-30M '+%Y-%m-%d') == "$TODAY" ]] || START='00:00'
  [[ $(TZ=Asia/Ho_Chi_Minh date -v+90M '+%Y-%m-%d') == "$TODAY" ]] || END='23:59'
  SES=$(call POST "/classes/$CLASS_ID/sessions" "$TEACHER" "$(jq -nc \
    --arg d "$TODAY" --arg s "$START" --arg e "$END" --arg t "$SESSION_TOPIC" \
    '{date:$d,start_time:$s,end_time:$e,topic:$t,notes:"QA"}')" | jq -r '.data.id')
  call PUT "/classes/$CLASS_ID/sessions/$SES" "$TEACHER" '{"status":"in_progress"}' >/dev/null
else
  log "Bỏ qua $SESSION_TOPIC (đã có hôm nay)"
fi

# 5. Tài khoản chưa có vai trò (không có API tạo user bỏ qua OTP) — cùng mật khẩu demo
log "Tạo/kiểm tra $NEW_EMAIL"
sql <<SQL >/dev/null
insert into users (id, created_at, updated_at, email, password_hash, user_name, full_name, is_verified, is_active)
select gen_random_uuid(), now(), now(), '$NEW_EMAIL', password_hash, 'qa_norole', 'QA Chưa Có Vai Trò', true, true
from users where email = 'student1@demo.com'
on conflict do nothing;
SQL

# 6. Thông báo cho HS1: đủ > 20 để test phân trang + 2 loại có đích
log "Tạo thông báo [QA] cho student1"
S1_ID=$(user_id student1@demo.com)
sql <<SQL >/dev/null
delete from notifications where user_id = '$S1_ID' and title like '[QA]%';
insert into notifications (id, created_at, user_id, title, content, notification_type, reference_type, reference_id, is_read)
select gen_random_uuid(), now() - (g || ' minutes')::interval, '$S1_ID',
       '[QA] Thông báo hệ thống #' || g, 'Thông báo dùng để kiểm tra phân trang.', 'system', null, null, false
from generate_series(1, 15) g;
insert into notifications (id, created_at, user_id, title, content, notification_type, reference_type, reference_id, is_read) values
 (gen_random_uuid(), now(), '$S1_ID', '[QA] Bài học mới trong khoá miễn phí', 'Khoá [QA] Khoá miễn phí có bài mới.', 'new_lesson', 'course', '$FREE_ID', false),
 (gen_random_uuid(), now() - interval '1 minute', '$S1_ID', '[QA] Sắp đến giờ học', 'Buổi học của bạn sắp bắt đầu.', 'lesson_reminder', 'student_schedule', null, false);
SQL

cat <<EOF

✔ Xong. Dữ liệu QA:
  K-FREE  : $FREE_TITLE ($FREE_ID) — HS1 chưa ghi danh
  K-PAID  : Docker & Kubernetes thực chiến (seed sẵn, HS1 chưa ghi danh)
  K-ARCH  : $ARCH_TITLE ($ARCH_ID) — đã nằm trong Đã lưu của HS1
  Bài tập : "$NO_DUE_TITLE", "$URGENT_TITLE" ($CLASS_NAME)
  Buổi học: "$SESSION_TOPIC" — đang diễn ra
  NEW     : $NEW_EMAIL / $PASSWORD (chưa có vai trò)
  Vai trò tổ chức: teacher1@demo.com (ORG_TEACHER, ORG_OWNER)
  Thông báo: 17 thông báo [QA] cho student1 (tổng > 20)
EOF
