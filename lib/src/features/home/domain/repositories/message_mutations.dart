import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

enum MessageMutation { delete, star, pin, react }

abstract interface class StableMessageRepository {
  Future<Either<Failure, void>> mutateMessage(
    String chatId, String messageId, MessageMutation mutation, {String? reaction});
}
