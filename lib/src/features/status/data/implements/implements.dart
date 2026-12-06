import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/status/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';

class StatusRepositoryImpl implements StatusRepository {
  final StatusRemoteDataSource remoteDataSource;

  StatusRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<UserStatusEntity>>> getStatuses() async {
    try {
      final statuses = await remoteDataSource.getStatuses();
      return Right(statuses);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addTextStatus(
      String text, int colorValue) async {
    try {
      await remoteDataSource.addTextStatus(text, colorValue);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMediaStatus(
      String mediaPath, String caption) async {
    try {
      await remoteDataSource.addMediaStatus(mediaPath, caption);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMyStory(String storyId) async {
    try {
      await remoteDataSource.deleteMyStory(storyId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsViewed(String statusId) async {
    try {
      await remoteDataSource.markAsViewed(statusId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
