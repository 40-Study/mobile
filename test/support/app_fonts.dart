import 'package:flutter/services.dart';

/// Nạp font thật của app để đo layout sát máy thật (tránh font test mặc định).
Future<void> loadAppFonts() async {
  final families = <String, List<String>>{
    'Roboto': ['google_fonts/Roboto-Medium.ttf'],
    'Nunito': [
      'google_fonts/Nunito-ExtraBold.ttf',
      'google_fonts/Nunito-Black.ttf',
    ],
    'BeVietnamPro': [
      'google_fonts/BeVietnamPro-Regular.ttf',
      'google_fonts/BeVietnamPro-SemiBold.ttf',
      'google_fonts/BeVietnamPro-Bold.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}
