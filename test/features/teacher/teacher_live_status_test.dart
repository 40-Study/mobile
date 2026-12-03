import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('teacherLiveStatus', () {
    test('should label cancelled sessions instead of updating', () {
      final l10n = lookupAppLocalizations(const Locale('vi'));
      final (label, tone) = teacherLiveStatus(l10n, {'status': 'cancelled'});
      expect(label, l10n.teacherStatusCancelled);
      expect(tone, TeacherTone.danger);
    });
  });

  group('teacherSortLiveSessions', () {
    test('should order live, then upcoming asc, then past desc', () {
      final sorted = teacherSortLiveSessions([
        {'id': 'old', 'status': 'ended', 'started_at': '2026-11-25T10:00:00Z'},
        {
          'id': 'later',
          'status': 'scheduled',
          'scheduled_at': '2026-12-12T10:00:00Z',
        },
        {'id': 'onair', 'status': 'live', 'started_at': '2026-12-01T00:15:00Z'},
        {
          'id': 'recent',
          'status': 'ended',
          'started_at': '2026-12-02T10:00:00Z',
        },
        {
          'id': 'soon',
          'status': 'scheduled',
          'scheduled_at': '2026-12-06T10:00:00Z',
        },
        {
          'id': 'off',
          'status': 'cancelled',
          'scheduled_at': '2026-12-08T10:00:00Z',
        },
      ]);
      expect(sorted.map((e) => e['id']), [
        'onair',
        'soon',
        'later',
        'off',
        'recent',
        'old',
      ]);
    });
  });
}
