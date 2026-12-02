// Gộp mọi flow test vào 1 lần build:
// flutter test integration_test/flow_safety_net_test.dart --flavor dev \
//   --dart-define=PREVIEW_DATA=false --dart-define=ENV=qa -d <id>
import 'flows/auth_flow_test.dart' as auth;
import 'flows/parent_flow_test.dart' as parent;
import 'flows/student_flow_test.dart' as student;
import 'flows/teacher_flow_test.dart' as teacher;

void main() {
  auth.main();
  student.main();
  parent.main();
  teacher.main();
}
