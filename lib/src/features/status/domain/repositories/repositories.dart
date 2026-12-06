import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';
import 'package:dartz/dartz.dart';

abstract class StatusRepository {
  Future<Either<Failure, List<UserStatusEntity>>> getStatuses();
  Future<Either<Failure, void>> addTextStatus(String text, int colorValue);
  Future<Either<Failure, void>> addMediaStatus(String mediaPath, String caption);
  Future<Either<Failure, void>> deleteMyStory(String storyId);
  Future<Either<Failure, void>> markAsViewed(String statusId);
}
