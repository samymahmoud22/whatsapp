import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/models/models.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, void>> sendOtp(String phoneNumber) async {
    try {
      await remoteDataSource.sendOtp(phoneNumber);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp(
      String phoneNumber, String otp) async {
    try {
      final user = await remoteDataSource.verifyOtp(phoneNumber, otp);
      await localDataSource.saveUser(user);
      return Right(user);
    } catch (e) {
      return Left(VerificationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? avatar,
    String? bio,
  }) async {
    try {
      final current = localDataSource.getCurrentUser();
      final updated = UserModel(
        phone: current?.phone ?? '',
        name: name,
        avatar: avatar ?? current?.avatar ?? '',
        bio: bio ?? current?.bio ?? 'Hey there! I am using WhatsApp.',
      );
      await localDataSource.saveUser(updated);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.clearUser();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = localDataSource.getCurrentUser();
      return Right(user);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
