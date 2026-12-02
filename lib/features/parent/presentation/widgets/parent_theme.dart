import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Theme teal cho cả vùng phụ huynh ([MaterialTheme.parentTheme]).
///
/// Đã bọc sẵn ở `ParentShell` và `parentScopedRoute`; màn phụ huynh push
/// bằng route khác thì bọc `ParentTheme(child: ...)`.
class ParentTheme extends StatelessWidget {
  const ParentTheme({super.key, required this.child});

  final Widget child;

  // Cache theo ThemeData gốc, tránh dựng lại mỗi build
  static final _cache = Expando<ThemeData>();

  static ThemeData of(ThemeData base) =>
      _cache[base] ??= MaterialTheme.parentTheme(base);

  @override
  Widget build(BuildContext context) =>
      Theme(data: of(Theme.of(context)), child: child);
}
