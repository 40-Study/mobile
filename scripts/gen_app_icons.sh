#!/usr/bin/env bash
# Sinh icon app từ assets/app_icon/icon*.png.
# - Android: flutter_launcher_icons (adaptive icon + monochrome).
# - iOS: resize icon.png vào đúng tên file của 3 bộ icon theo flavor
#   (AppIconRelease/Dev/Qa). Tool không ghi đúng bộ có sẵn nên làm tay.
set -euo pipefail
cd "$(dirname "$0")/.."

dart run flutter_launcher_icons -f flutter_launcher_icons.yaml
# Tool tạo colors.xml trùng tên màu với values/ic_launcher_background.xml
rm -f android/app/src/main/res/values/colors.xml

python3 - <<'PY'
import json, subprocess
A = 'ios/Runner/Assets.xcassets'
for s in ['AppIconRelease', 'AppIconDev', 'AppIconQa']:
    d = f'{A}/{s}.appiconset'
    for im in json.load(open(f'{d}/Contents.json'))['images']:
        f = im.get('filename')
        if not f:
            continue
        px = round(float(im['size'].split('x')[0]) * int(im['scale'].rstrip('x')))
        subprocess.run(['sips', '-s', 'format', 'png', '-z', str(px), str(px),
                        'assets/app_icon/icon.png', '--out', f'{d}/{f}'],
                       check=True, capture_output=True)
    print(f'{s}: ok')
PY
