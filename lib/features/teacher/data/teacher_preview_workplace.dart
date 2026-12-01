import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/data/teacher_workplace_controller.dart';

/// Preview switches sample workspaces in memory.
class TeacherPreviewWorkplace extends TeacherWorkplaceController {
  TeacherPreviewWorkplace(TeacherApi api) : super(api: api);

  @override
  Future<void> initialize() async {
    activeOrg = null;
    organizations = [
      OrganizationModel(
        id: TeacherPreviewApi.organizationId,
        name: TeacherPreviewApi.organizationName,
      ),
      for (final name in ['Bắc', 'Nam', 'Đông', 'Tây', 'Trung'])
        OrganizationModel(
          id: 'teacher-preview-org-$name',
          name: 'Trung tâm $name · Mẫu',
        ),
    ];
    error = null;
    initialized = true;
    notifyListeners();
  }

  @override
  Future<void> select(OrganizationModel? org) async {
    if (org?.id == activeOrg?.id) return;
    if (org != null && !organizations.any((item) => item.id == org.id)) {
      throw const FormatException('Nơi làm việc này chưa có dữ liệu mẫu.');
    }
    activeOrg = org;
    revision++;
    notifyListeners();
  }
}
