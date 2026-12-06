import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';
import 'package:dartz/dartz.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> getProfile();
  Future<Either<Failure, UserEntity>> updateName(String name);
  Future<Either<Failure, UserEntity>> updateBio(String bio);
  Future<Either<Failure, UserEntity>> updateAvatar(String avatarPath);
}
