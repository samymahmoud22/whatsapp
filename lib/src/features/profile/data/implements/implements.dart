import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';
import 'package:clone_whatsapp_round34/src/features/profile/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SessionManager sessionManager;

  ProfileRepositoryImpl({required this.sessionManager});

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    return Right(UserEntity(
      phone: sessionManager.userPhone,
      name: sessionManager.userName,
      avatar: sessionManager.userAvatar,
      bio: sessionManager.userBio,
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> updateName(String name) async {
    await sessionManager.updateProfile(name: name);
    return getProfile();
  }

  @override
  Future<Either<Failure, UserEntity>> updateBio(String bio) async {
    await sessionManager.updateProfile(bio: bio);
    return getProfile();
  }

  @override
  Future<Either<Failure, UserEntity>> updateAvatar(String avatarPath) async {
    await sessionManager.updateProfile(avatar: avatarPath);
    return getProfile();
  }
}
