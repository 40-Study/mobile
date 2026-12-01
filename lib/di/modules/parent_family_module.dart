import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/data/parent_invitation_api_client.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

/// Phụ huynh: lời mời từ con (B7) + danh bạ giáo viên của con (B6).
@module
abstract class ParentFamilyModule {
  @factoryMethod
  ParentInvitationApiClient provideParentInvitationApiClient(Dio dio) =>
      ParentInvitationApiClient(dio);

  @lazySingleton
  ParentInvitationRepository provideParentInvitationRepository(
    ParentInvitationApiClient api,
  ) => ParentInvitationRepositoryImpl(api);

  @lazySingleton
  ParentTeacherContactsRepository provideParentTeacherContactsRepository(
    AuthRepository auth,
    ParentHomeApiClient api,
  ) => ParentTeacherContactsRepositoryImpl(auth, api);
}
