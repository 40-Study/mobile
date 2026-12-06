.PHONY: gen genAll rebuild check get localize runDev runQa runProd \
        apk debug_apk lines force_upgrade integration_test \
        test test_coverage performance_smoke performance_test performance_screens

# Clean project, install dependencies & generate sources
rebuild:
	flutter clean
	flutter pub get
	dart run build_runner build --delete-conflicting-outputs
	fluttergen -c pubspec.yaml

# Generate code with build_runner
gen:
	dart run build_runner build --delete-conflicting-outputs

# Generate code and localizations
genAll:
	dart run build_runner build --delete-conflicting-outputs
	flutter pub run intl_utils:generate
	fluttergen -c pubspec.yaml

# Generate localizations only
localize:
	flutter pub run intl_utils:generate

# Analyze the project
check:
	dart analyze . && flutter analyze
	# flutter pub run dart_code_metrics:metrics analyze lib

# Fast mobile unit and widget tests
test:
	flutter test

# Unit/widget tests with lcov output for local coverage inspection
test_coverage:
	flutter test --coverage

# Cấu hình môi trường biên dịch vào app qua --dart-define-from-file (file .env.*
# không đóng gói làm asset). --dart-define luôn thắng giá trị cùng khoá trong file,
# bất kể thứ tự tham số (flutter_tools nối define từ file trước, CLI sau).
DEFINES_DEV  = --dart-define-from-file=.env.dev --dart-define=ENV=dev
DEFINES_QA   = --dart-define-from-file=.env.qa --dart-define=ENV=qa
DEFINES_PROD = --dart-define-from-file=.env.prod --dart-define=ENV=prod
# Release: làm rối mã Dart, symbol để giải mã stack trace lưu ở build/symbols
RELEASE_FLAGS = --obfuscate --split-debug-info=build/symbols

# Run with flavors — all use single main.dart
runDev:
	flutter run --flavor dev $(DEFINES_DEV)

runQa:
	flutter run --flavor qa $(DEFINES_QA)

runProd:
	flutter run --flavor prod --release $(DEFINES_PROD)

# Build release APK (flavor prod, applicationId com.duong.fortystudy)
apk:
	flutter build apk --flavor prod --release $(DEFINES_PROD) $(RELEASE_FLAGS)

# Build debug APK
debug_apk:
	flutter build apk --flavor dev --debug $(DEFINES_DEV)

# Count lines of Dart code
lines:
	find . -name '*.dart' | xargs wc -l

# Force upgrade packages
force_upgrade:
	flutter update-packages --force-upgrade

# Run integration test
integration_test:
	flutter test integration_test --flavor qa --dart-define=ENV=qa --dart-define=PREVIEW_DATA=false

# Debug-only smoke run; validates that timing data is captured without hangs.
performance_smoke:
	flutter drive --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart --flavor dev $(DEFINES_DEV) $(if $(DEVICE),-d $(DEVICE),)

# Strict performance gate. Profile mode requires a physical iOS/Android device.
performance_test:
	@test -n "$(DEVICE)" || (echo "Usage: make performance_test DEVICE=<physical-device-id>" && exit 1)
	flutter drive --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart --profile --flavor dev $(DEFINES_DEV) -d $(DEVICE)

# Measure all screen fixtures; PROFILE=1 requires a physical mobile device.
performance_screens:
	@test -n "$(DEVICE)" || (echo "Usage: make performance_screens DEVICE=<id> [PROFILE=1]" && exit 1)
	flutter drive --no-pub --driver=test_driver/integration_test.dart --target=integration_test/all_screens_performance_test.dart $(if $(PROFILE),--profile,) --flavor dev $(DEFINES_DEV) --dart-define=PERFORMANCE_DEVICE=$(DEVICE) $(if $(SCREEN),--dart-define=PERFORMANCE_SCREEN=$(SCREEN),) -d $(DEVICE)

screenshot_test:
	flutter drive --driver=test_driver/integration_test.dart --target=screenshot_test/settings_screenshot_test.dart --flavor dev
