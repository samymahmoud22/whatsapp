import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/session_manager.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/repositories/repositories.dart';
import '../../domain/repositories/repositories.dart';

class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository(this.auth, this.session);
  final AuthRepository auth;
  final SessionManager session;
  @override
  Future<Either<Failure, UserEntity>> getProfile() async =>
      (await auth.getCurrentUser()).fold(
        (failure) => Left(failure),
        (user) => user == null
            ? Left(VerificationFailure('Sign in first.'))
            : Right(user),
      );
  @override
  Future<Either<Failure, UserEntity>> updateName(String name) =>
      auth.updateProfile(name: name);
  @override
  Future<Either<Failure, UserEntity>> updateBio(String bio) =>
      auth.updateProfile(name: session.userName, bio: bio);
  @override
  Future<Either<Failure, UserEntity>> updateAvatar(String avatarPath) async =>
      Left(ServerFailure('Profile photo upload is not connected yet.'));
}
