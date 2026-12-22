import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/style.dart';

/// Widget thay cho phần UI bị lỗi khi build ở bản QA/release
/// (gán vào [ErrorWidget.builder]). Không hiện stack trace.
///
/// Có thể được dựng ở bất cứ đâu trong cây, kể cả trước khi có
/// MaterialApp/Theme/Localizations, nên chỉ dùng fallback an toàn:
/// màu hằng số, [DefaultTextStyle] riêng, l10n lấy theo locale máy khi chưa
/// có [AppLocalizations] trong cây.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key});

  // Không phụ thuộc Theme (có thể chưa có khi lỗi xảy ra): lấy thẳng bảng
  // màu sáng gốc của app thay vì hằng số rời.
  static final _scheme = MaterialTheme.lightScheme();
  static final _background = _scheme.surface;
  static final _titleColor = _scheme.onSurface;
  static final _bodyColor = _scheme.onSurfaceVariant;

  /// Chọn chuỗi theo locale; locale không hỗ trợ thì dùng tiếng Anh.
  static AppLocalizations fallbackLocalizations(Locale locale) {
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
    return lookupAppLocalizations(supported ? locale : const Locale('en'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        fallbackLocalizations(PlatformDispatcher.instance.locale);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: _background,
        child: ClipRect(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: _bodyColor,
                      fontSize: 14,
                      height: 1.4,
                      decoration: TextDecoration.none,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 40,
                          color: _scheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.appErrorTitle,
                          style: TextStyle(
                            color: _titleColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.appErrorMessage),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
