import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

Map<String, Object?> _json({String? role, String status = 'pending'}) => {
  'id': 'r1',
  'student_id': 'c1',
  'session_id': 's1',
  'status': status,
  'reason': 'Ốm',
  'parent_name': role == 'STUDENT' ? '' : 'Mẹ Minh',
  if (role == 'PARENT') 'parent_id': 'p1',
  'requester_id': role == 'STUDENT' ? 'c1' : 'p1',
  'requester_role': ?role,
  'requester_name': role == 'STUDENT' ? 'Minh' : 'Mẹ Minh',
};

void main() {
  group('AbsenceRequest requester', () {
    test('should parse student-filed request and block parent cancel', () {
      final r = AbsenceRequest.tryParse(_json(role: 'STUDENT'))!;
      expect(r.requesterRole, AbsenceRequesterRole.student);
      expect(r.requesterId, 'c1');
      expect(r.requesterName, 'Minh');
      expect(r.isFiledByStudent, isTrue);
      expect(r.isPending, isTrue);
      expect(r.canParentCancel, isFalse);
    });

    test('should let parent cancel own pending request only', () {
      final own = AbsenceRequest.tryParse(_json(role: 'PARENT'))!;
      expect(own.requesterRole, AbsenceRequesterRole.parent);
      expect(own.isFiledByStudent, isFalse);
      expect(own.canParentCancel, isTrue);
      final done = AbsenceRequest.tryParse(
        _json(role: 'PARENT', status: 'approved'),
      )!;
      expect(done.canParentCancel, isFalse);
    });

    test('should keep old payload without requester fields cancellable', () {
      final r = AbsenceRequest.tryParse(_json())!;
      expect(r.requesterRole, AbsenceRequesterRole.unknown);
      expect(r.canParentCancel, isTrue);
    });
  });
}
