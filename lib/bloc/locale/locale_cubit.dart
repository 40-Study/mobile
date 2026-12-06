import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/data/locale_storage.dart';

/// Ngôn ngữ app chọn trong Cài đặt.
const kSelectableLanguageCodes = ['vi', 'en'];

/// State null = theo ngôn ngữ máy (MaterialApp tự resolve).
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._storage) : super(_read(_storage));

  final LocaleStorage _storage;

  // Đọc sync khi khởi tạo để frame đầu đã đúng ngôn ngữ
  static Locale? _read(LocaleStorage storage) {
    final code = storage.getLanguageCode();
    if (kSelectableLanguageCodes.contains(code)) return Locale(code!);
    // Stale code (de/pt/uk của template cũ đã bỏ): xoá để về theo máy
    if (code != null) {
      unawaited(
        storage.saveLanguageCode(null).catchError((Object e) {
          AppLogger.w('Clear stale app locale failed', e);
        }),
      );
    }
    return null;
  }

  Future<void> setLanguageCode(String? code) async {
    final next = kSelectableLanguageCodes.contains(code) ? code : null;
    if (next == state?.languageCode) return;
    await _storage.saveLanguageCode(next);
    if (isClosed) return;
    emit(next == null ? null : Locale(next));
  }
}
