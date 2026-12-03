import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';

void main() {
  group('ParentTeacherContactsResult', () {
    test(
      'should merge same teacher across children and skip missing instructor',
      () {
        final result = ParentTeacherContactsResult.fromChildren([
          (
            childId: 'c1',
            childName: 'An',
            courses: [
              ParentChildCourseRef.fromJson(const {
                'course_name': 'Toán 6',
                'instructor_id': 't1',
                'instructor_name': 'Cô Hà',
              }),
              ParentChildCourseRef.fromJson(const {
                'course_name': 'Văn 6',
                'instructor_id': '',
                'instructor_name': 'Ai đó',
              }),
            ],
          ),
          (
            childId: 'c2',
            childName: 'Bình',
            courses: [
              ParentChildCourseRef.fromJson(const {
                'course_name': 'Toán 6',
                'instructor_id': 't1',
                'instructor_name': 'Cô Hà',
              }),
            ],
          ),
        ]);

        expect(result.totalCourses, 3);
        expect(result.contacts, hasLength(1));
        expect(result.contacts.single.id, 't1');
        expect(result.contacts.single.contexts.map((c) => c.childName), [
          'An',
          'Bình',
        ]);
        expect(result.missingInstructor, isFalse);
        // Lọc theo con: chỉ còn khoá của Bình
        final forBinh = result.contacts.single.forChild('c2')!;
        expect(forBinh.contexts.map((c) => c.childName), ['Bình']);
        expect(result.contacts.single.forChild('c3'), isNull);
      },
    );

    test(
      'should flag missing instructor when courses exist but none has teacher',
      () {
        final result = ParentTeacherContactsResult.fromChildren([
          (
            childId: 'c1',
            childName: 'An',
            courses: [
              ParentChildCourseRef.fromJson(const {'course_name': 'X'}),
            ],
          ),
        ]);
        expect(result.contacts, isEmpty);
        expect(result.missingInstructor, isTrue);
      },
    );

    test('should not flag missing instructor when no courses', () {
      final result = ParentTeacherContactsResult.fromChildren(const []);
      expect(result.missingInstructor, isFalse);
      expect(result.totalCourses, 0);
    });
  });
}
