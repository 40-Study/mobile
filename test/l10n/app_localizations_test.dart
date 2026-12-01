import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final vi = lookupAppLocalizations(const Locale('vi'));

    test('studentQuizQuestionCount should use singular for 1 on en', () {
      expect(en.studentQuizQuestionCount(1), '1 question');
      expect(en.studentQuizQuestionCount(2), '2 questions');
      expect(vi.studentQuizQuestionCount(1), '1 câu');
    });

    test('authRoleAdded should put role into the sentence', () {
      expect(en.authRoleAdded('Parent'), 'Added role Parent');
      expect(vi.authRoleAdded('Phụ huynh'), 'Đã thêm vai trò Phụ huynh');
    });
  });
}
