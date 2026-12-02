import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/di/di_container.dart';
import 'package:study/l10n/app_localizations.dart';

/// Trạng thái 👁 dùng chung: Tài khoản, Thu nhập, Lịch sử, Chi tiết.
/// Mặc định ẩn (GV hay chiếu màn hình); lưu lựa chọn trên máy.
class TeacherMoneyVisibility {
  TeacherMoneyVisibility._();
  static const _prefKey = 'teacher_money_hidden';
  static final hidden = ValueNotifier<bool>(_read());

  // SharedPreferences chưa sẵn (test/preview) → fallback ẩn
  static SharedPreferences? _prefs() {
    try {
      return diContainer.isRegistered<SharedPreferences>()
          ? diContainer<SharedPreferences>()
          : null;
    } catch (_) {
      return null;
    }
  }

  static bool _read() => _prefs()?.getBool(_prefKey) ?? true;

  static void toggle() {
    hidden.value = !hidden.value;
    _prefs()?.setBool(_prefKey, hidden.value);
  }

  @visibleForTesting
  static void reset() => hidden.value = true;
}

/// Nút 👁 trên AppBar; vùng chạm IconButton 48px.
class TeacherMoneyEyeButton extends StatelessWidget {
  const TeacherMoneyEyeButton({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<bool>(
      valueListenable: TeacherMoneyVisibility.hidden,
      builder: (context, hidden, _) => IconButton(
        key: const Key('teacher_money_eye'),
        tooltip: hidden ? l10n.teacherMoneyShow : l10n.teacherMoneyHide,
        isSelected: !hidden,
        onPressed: TeacherMoneyVisibility.toggle,
        icon: Icon(
          hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
      ),
    );
  }
}
