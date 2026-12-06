import 'package:study/features/teacher/bloc/common/teacher_paged_cubit.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

export '../common/teacher_paged_cubit.dart';

typedef TeacherMessagesState = TeacherPagedState<TeacherMessagingPage>;

/// Danh sách hội thoại, phân trang phía BE
/// ([TeacherMessagingRepository.conversationPageSize]/trang).
class TeacherMessagesCubit extends TeacherPagedCubit<TeacherMessagingPage> {
  TeacherMessagesCubit({required TeacherMessagingRepository messaging})
    : super((page) => messaging.conversations(page: page));
}
