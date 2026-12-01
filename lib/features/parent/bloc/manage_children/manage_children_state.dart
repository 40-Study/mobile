import 'package:study/features/auth/data/models/models.dart';

sealed class ManageChildrenState {
  const ManageChildrenState();
}

class ManageChildrenInitial extends ManageChildrenState {
  const ManageChildrenInitial();
}

class ManageChildrenLoading extends ManageChildrenState {
  const ManageChildrenLoading();
}

class ManageChildrenSuccess extends ManageChildrenState {
  const ManageChildrenSuccess(this.children, {this.childrenChanged = false});
  final List<UserModel> children;

  // True khi tập con khác lần load đầu (unlink / con mới accept)
  final bool childrenChanged;
}

class ManageChildrenFailure extends ManageChildrenState {
  const ManageChildrenFailure(this.message, {this.isUnexpected = false});
  final String message;
  // Lỗi ngoài DioException: UI bọc thêm tiền tố "Lỗi: " qua l10n
  final bool isUnexpected;
}
