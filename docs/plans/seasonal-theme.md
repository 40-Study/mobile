# Seasonal theme (giao diện theo mùa) — plan

Ngày: 2026-12-16 · Trạng thái: đã triển khai (cập nhật 2026-12-23)

## 1. Mục tiêu và phạm vi

User tự chọn một giao diện theo mùa trong Cài đặt. Áp dụng cho cả 3 vai trò (học sinh, phụ huynh, giáo viên).
Chưa chọn thì giữ nguyên giao diện hiện tại (`classic`).

**Trong phạm vi**
- Variant: `classic` (mặc định, giữ nguyên 100% màu hiện tại), `winter`, `spring`, `summer`, `autumn`.
- Mỗi variant có palette light và dark. Variant kết hợp độc lập với mode sáng/tối/hệ thống đã có.
- Decor nhẹ: nền tab dùng chung (gradient/tint theo mùa). Hiệu ứng động (tuyết, lá rơi) là tùy chọn ở phase 3.
- Lưu lựa chọn trên máy (`SharedPreferences`), giống theme mode.

**Ngoài phạm vi**
- Đổi logo, cả trong app lẫn launcher icon (đã hoãn).
- Tự bật theo ngày, hoặc do backend/remote config bật.
- Đồng bộ lựa chọn theme qua tài khoản (server).

## 2. Hiện trạng (đã kiểm tra code)

- `lib/bloc/theme/app_theme.dart`: `AppThemeSettings { mode, highContrast }`. `ThemeCubit` + `ThemeRepository` + `SharedPreferencesThemeStorage` lưu `mode` bằng index.
- `lib/theme/style.dart`: `MaterialTheme(textTheme)` có `lightScheme()`/`darkScheme()` là `static const`.
  - `parentScheme()`/`parentTheme()` override primary sang teal cho vùng phụ huynh (`parent_theme.dart` có cache theo `base`).
- `lib/app/app.dart`: `BlocSelector<ThemeCubit, AppThemeSettings, ThemeMode>` dựng `theme.light()`/`theme.dark()`.
- Picker theme mode chỉ có trong `features/student/presentation/settings/settings_screen.dart`.
  - Màn này được mở từ student shell, parent profile/drawer, và `account/shared_account_content.dart` (teacher).
  - Kết quả: một picker là phủ đủ 3 vai trò.
- `ThemeExtension` đã có: `AppTokens`, `LearningPalette` (màu ngữ nghĩa success/danger/warning...). Giữ nguyên qua mọi variant.
- Màu hardcode ngoài `lib/theme`: 109 chỗ `Color(0x...)` trong 32 file và 167 chỗ `Colors.*`. Một phần là màu ngữ nghĩa hoặc trắng/đen hợp lệ, phần còn lại sẽ không đổi theo theme.

## 3. Thiết kế

### 3.1 Model và lưu trữ
- Thêm `enum AppThemeVariant { classic, winter, spring, summer, autumn }` vào `app_theme.dart`. Tên tạm, chốt khi có design.
- `AppThemeSettings` thêm field `variant` (mặc định `classic`), cập nhật `copyWith` và `props`.
- `ThemeStorage`: thêm `saveVariant`/`getVariant` với key mới `app_theme_variant`.
  - Lưu bằng **`name` (String)**, không dùng index, để thêm hoặc đổi thứ tự enum không làm hỏng giá trị đã lưu.
  - Giá trị không tồn tại hoặc không đọc được thì trả về `classic`.
- `ThemeRepository.getTheme()` đọc thêm variant. `ThemeCubit.setVariant(variant)`.
- Không cần migration: user cũ không có key nên mặc định là `classic`, đúng giao diện hiện tại.

### 3.2 Palette
- Tách palette ra `lib/theme/seasonal/`, mỗi variant một file, ví dụ `winter_palette.dart`.
- Mỗi file định nghĩa `ColorScheme light`, `ColorScheme dark` và màu nhấn vùng phụ huynh (xem 3.3).
- `classic` trỏ thẳng vào `lightScheme()`/`darkScheme()` hiện tại. Không đổi giá trị nào.
- `MaterialTheme` nhận thêm `variant`: `MaterialTheme(textTheme, variant: ...)`. `light()`/`dark()` chọn scheme theo variant.
  - Giữ nguyên chữ ký `static lightScheme()`/`darkScheme()` cho các test và chỗ gọi hiện có.
- Mỗi variant chỉ đổi brand: `primary*`, `secondary*`, `tertiary*`, tint nhẹ cho `surface*`.
  - **Không đổi** `error*`, `AppTokens`, `LearningPalette`: đúng/sai, streak, huy chương phải giống nhau ở mọi theme.
- Chưa có design nên sẽ dựng palette nháp từ seed bằng `ColorScheme.fromSeed`, rồi chỉnh tay. Seed đề xuất:
  - `winter`: xanh băng/indigo (~`#3B6FB6`), surface ánh lạnh.
  - `spring`: hồng đào/hoa mai (~`#C2457A`). Không dùng đỏ làm primary để tránh nhầm với `error`.
  - `summer`: teal biển (~`#00897B`) + vàng nắng ở tertiary.
  - `autumn`: cam đất/nâu đỏ (~`#B5542B`).
- Tất cả cặp `on*`/nền phải đạt WCAG AA (4.5:1 cho chữ thường) ở cả light và dark. Kiểm tra bằng test tự động (mục 5).

### 3.3 Vùng phụ huynh và vai trò
- Hiện tại `parentScheme()` ép primary sang teal. Nếu giữ nguyên, theme mùa gần như không thấy ở vùng phụ huynh.
- **Đề xuất:** mỗi variant khai báo một `parentAccent` (light/dark) hợp mùa. `parentScheme(base, variant)` dùng accent đó.
  - Với `classic`, `parentAccent` là teal hiện tại, nên giao diện phụ huynh không đổi.
- Cache trong `parent_theme.dart` đang key theo `base` (ThemeData). Base mới khi đổi variant nên cache vẫn đúng. Cần kiểm tra lại không bị giữ theme cũ.

### 3.4 Nối vào app
- `app.dart`: đổi selector sang record `(ThemeMode, AppThemeVariant)`, rồi tạo `MaterialTheme(textTheme, variant: v)`.
- Đổi theme thì cả `MaterialApp` rebuild với theme mới. Đây là hành vi chuẩn, `AnimatedTheme` có sẵn trong `MaterialApp` sẽ lerp màu.
  - `AppTokens.lerp`/`LearningPalette.lerp` đã có.

### 3.5 Decor (phase 3, tùy chọn)
- `SeasonDecor extends ThemeExtension<SeasonDecor>`: gradient nền tab dùng chung, illustration nhỏ trên header (SVG/WebP, mỗi file nên < 30 KB).
- Hiệu ứng động (tuyết, lá): `CustomPainter` nhẹ, có toggle riêng. Tắt khi `MediaQuery.disableAnimations` bật, và không chạy ở màn làm bài/quiz.

### 3.5b Thiết kế decor đã duyệt (2026-12-16)
- Mockup: https://claude.ai/artifact/VJx7XZURvVaSdjQgGn1BoS (palette nháp, đủ light/dark cho cả 5 chủ đề).
- Header cao 256px. Cảnh nhiều lớp:
  - Trời gradient + quầng sáng.
  - Lớp xa và lớp giữa trôi parallax nhẹ, lớp xa có sương mỏng.
  - Mặt đất có bóng đổ dưới Owly.
  - Hạt rơi 3 lớp: xa (nhỏ, mờ, chậm), giữa (sau Owly), gần (to, nhòe, bay trước Owly).
- Owly xuất hiện ở 4 chủ đề mùa với phụ kiện riêng (nhún, chớp mắt, vẫy cánh). Cổ điển không có Owly và không có cảnh.
  - Đông: mũ len, khăn. Xuân: hoa đào, lì xì. Hè: mũ cói. Thu: khăn, sách, lá.
- Khi làm trong app:
  - Thêm layer phụ kiện và input `season` vào `assets/rive/owly.riv`, giữ credit CC BY của charmotion.
  - Cảnh vẽ bằng `CustomPainter`, mỗi lớp nằm trong một `RepaintBoundary`.
  - Tắt animation khi `MediaQuery.disableAnimations` bật.
- Ước tính phase 3 tăng lên khoảng 3–4 ngày (cảnh + chỉnh Rive).

### 3.6 UI chọn theme
- Trong `SettingsScreen`, thêm tile "Chủ đề theo mùa" ngay dưới tile Giao diện.
  - Bottom sheet dạng lưới thẻ preview: 3 chấm màu + tên. Thẻ đang chọn có dấu check.
- Key cho test: `settings_theme_variant`, `settings_theme_variant_<name>`.
- String mới qua l10n (`lib/l10n/*.arb`, vi + en), sau đó chạy `make genAll`.

## 4. Thứ tự làm và file ảnh hưởng

| Phase | Việc | File | Ước tính |
|---|---|---|---|
| 0 | Dọn màu hardcode **mang ý nghĩa brand** sang `colorScheme`/token (bỏ qua trắng/đen và màu ngữ nghĩa đúng chỗ). Làm PR riêng, giao diện classic phải không đổi. | ~32 file trong `lib/features/**` | 2–3 ngày |
| 1 | Model + storage + cubit + `MaterialTheme(variant)` + `app.dart` + `parentScheme(variant)`; chỉ `classic` + 1 variant nháp | `app_theme.dart`, `theme_cubit.dart`, `theme_storage.dart`, `theme_repository.dart`, `style.dart`, `app.dart`, `parent_theme.dart`, `lib/theme/seasonal/*` | 1.5 ngày |
| 2 | Picker trong Settings + l10n + đủ 4 palette nháp (light/dark) + test | `settings_screen.dart`, `lib/l10n/*.arb`, `lib/theme/seasonal/*`, `test/**` | 2 ngày |
| 3 | Decor (nền tab, illustration, hiệu ứng tùy chọn) | file nền tab dùng chung, `lib/theme/seasonal/*`, `assets/` | 1–3 ngày |
| — | Thay palette nháp bằng design chính thức khi có | `lib/theme/seasonal/*` | ~0.5 ngày/theme |

Tổng: MVP (phase 1–2) khoảng 3.5 ngày. Bản đầy đủ (0–3) khoảng 1.5–2 tuần.

## 5. Test

- Unit: `ThemeCubit.setVariant` emit và lưu đúng. Storage đọc giá trị lạ thì trả `classic`. Không có key thì trả `classic`.
  - Mở rộng `test/bloc/theme/theme_cubit_cases_test.dart`.
- Theme: với mọi variant × light/dark, kiểm tra contrast `primary/onPrimary`, `surface/onSurface`, `primaryContainer/onPrimaryContainer` ≥ 4.5:1.
  - Kiểm tra `classic` trả về đúng `lightScheme()`/`darkScheme()` hiện tại (regression).
- Widget: chọn variant trong Settings thì `Theme.of(context).colorScheme.primary` đổi. Chạy cho cả 3 entry point (student, parent, teacher).
- Giữ xanh các test sẵn có: `large_text_layout_test`, `learning_palette_test`, `settings_screen_cases_test`, `teacher_settings_test`.
- Chạy: `dart format lib test`, `make check`, `make test`.

## 6. Rủi ro

- Màu hardcode còn sót khiến một số màn "lệch mùa". Giảm bằng phase 0 và rà thủ công từng tab ở mỗi variant.
- Palette nháp chưa qua designer, có thể phải đổi màu sau. Giảm bằng cách gom hết vào `lib/theme/seasonal/` để đổi một chỗ.
- Primary của vùng phụ huynh đổi theo mùa có thể làm mất nhận diện vai trò. Cần product duyệt mục 3.3.
- Dung lượng app tăng nếu có illustration. Dùng SVG/WebP và đặt giới hạn kích thước.
- Không có rủi ro bảo mật: chỉ lưu tùy chọn giao diện cục bộ, không có dữ liệu cá nhân.

## 6b. Trạng thái triển khai (nhánh `feat/seasonal-theme`, 2026-12-16)

Đã chốt:
- Vùng phụ huynh đổi màu nhấn theo chủ đề đã chọn (phương án A).
- Vùng giáo viên làm tương tự.
- Cổ điển giữ teal/amber như cũ.

Đã làm:
- `AppThemeVariant` lưu ở key `app_theme_variant` (theo `name`).
- `ThemeCubit.setVariant`.
- `MaterialTheme(textTheme, variant:)`.
- `SeasonalPalettes`: scheme + token vai trò.
- `SeasonDecor` (ThemeExtension).
- `parentScheme(variant:)`.
- `SeasonScene` (CustomPainter) trong `StudentTabHeader(showSeasonScene: true)` ở tab Trang chủ.
- Picker trong Cài đặt, l10n vi/en.

Owly:
- Đang là `CustomPainter` vẽ tay theo mockup, bản tạm.
- Bản chính nên thêm phụ kiện vào `owly.riv`.

Test đã thêm:
- `test/theme/seasonal_palette_test.dart`: classic không đổi; WCAG AA cho brand, vai trò, chữ trên nền trời, vùng phụ huynh.
- `test/theme/season_scene_test.dart`: cảnh hiện theo chủ đề; tắt chuyển động khi giảm chuyển động.
- Test cubit và test picker trong Cài đặt.

Đã làm thêm (2026-12-23):
- Phase 0: màu hardcode mang ý nghĩa brand đã chuyển sang token.
  - Còn lại 3 chỗ `Color(0x…)` trong `lib/widgets/whiteboard/`: đó là màu bút mặc định của bảng trắng, cố ý giữ nguyên.
- Cảnh theo mùa ở header tab Trang chủ của phụ huynh (`ParentTabScaffold(showSeasonScene:)`, `ParentSeasonScope`).
- Cảnh theo mùa ở tab Hôm nay của giáo viên (`TeacherTopBar(showSeasonScene:)`).
  - Thanh này cố định, không cuộn, nên cao khoảng 206px trong suốt thời gian ở tab Hôm nay.
- Tab bị ẩn được bọc `TickerMode(enabled: false)` trong `student_shell.dart` và `teacher_shell.dart`, nên animation cảnh dừng lại.
  - Shell phụ huynh không giữ tab sống, nên không cần.

Chưa làm (cần người/công cụ ngoài code):
- Phụ kiện Owly trong Rive (`owly.riv`): cần Rive editor.
- Palette chính thức: cần designer. Hiện vẫn là palette nháp.

## 7. Cần chốt trước khi code

1. Danh sách variant và tên hiển thị: 4 mùa như trên, hay thêm Tết/Noel?
2. Vùng phụ huynh có đổi primary theo mùa không (mục 3.3)?
3. Có làm phase 0 (dọn hardcode) trước không, hay làm MVP trước rồi dọn sau?
4. Có làm decor/hiệu ứng động (phase 3) trong đợt này không?
