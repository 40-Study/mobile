#!/usr/bin/env bash
# UI guard cho lib/features/student: chặn thêm mới LinearGradient,
# Icons.auto_awesome và màu hardcode Color(0x...).
# So với baseline per-file (scripts/student_ui_baseline.txt): file vượt
# baseline hoặc file mới dùng pattern -> fail. Gỡ bớt thì luôn pass.
#
#   scripts/check_student_ui.sh            # kiểm tra (CI)
#   scripts/check_student_ui.sh --update   # ghi lại baseline sau khi gỡ bớt
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT=lib/features/student
BASELINE=scripts/student_ui_baseline.txt
PATTERNS=('LinearGradient' 'auto_awesome' 'Color(0x')

current() {
  for p in "${PATTERNS[@]}"; do
    # -F: so khớp chuỗi thường; bỏ file sinh code
    grep -rcF --include='*.dart' --exclude='*.g.dart' --exclude='*.freezed.dart' \
      "$p" "$ROOT" | awk -F: -v p="$p" '$2 > 0 { print p "\t" $1 "\t" $2 }'
  done | LC_ALL=C sort
}

if [[ "${1:-}" == "--update" ]]; then
  current > "$BASELINE"
  echo "Baseline updated: $(wc -l < "$BASELINE" | tr -d ' ') entries"
  exit 0
fi

[[ -f "$BASELINE" ]] || { echo "Missing $BASELINE"; exit 1; }

fail=0
while IFS=$'\t' read -r pattern file count; do
  allowed=$(awk -F'\t' -v p="$pattern" -v f="$file" \
    '$1 == p && $2 == f { print $3 }' "$BASELINE")
  allowed=${allowed:-0}
  if (( count > allowed )); then
    echo "::error file=$file::'$pattern' $count > baseline $allowed." \
      "Dùng ColorScheme/token của theme thay vì gradient, sparkle hay màu hardcode."
    fail=1
  fi
done < <(current)

if (( fail )); then
  echo "Student UI guard failed. Chỉ chạy --update khi đã GỠ BỚT, không phải để cho phép thêm mới."
  exit 1
fi
echo "Student UI guard OK"
