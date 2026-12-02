import 'package:flutter/widgets.dart';

/// Hành động chung của `StudentShell` cho header các tab (mở menu ☰,
/// mở Thông báo kèm refresh badge). Tab không cần nhận callback qua
/// constructor: `StudentTabHeader` tự tìm scope này.
class StudentShellScope extends InheritedWidget {
  const StudentShellScope({
    super.key,
    required this.openDrawer,
    required this.openNotifications,
    required super.child,
  });

  final VoidCallback openDrawer;
  final VoidCallback openNotifications;

  /// Chỉ đọc lúc bấm nút nên không đăng ký phụ thuộc rebuild.
  static StudentShellScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StudentShellScope>();

  @override
  bool updateShouldNotify(StudentShellScope oldWidget) => false;
}
