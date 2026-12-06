import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:dartz/dartz.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<ChatSummaryEntity>>> getChats();
  Future<Either<Failure, List<ChatSummaryEntity>>> searchChats(String query);
  Future<Either<Failure, void>> pinChat(String chatId);
  Future<Either<Failure, void>> muteChat(String chatId);
  Future<Either<Failure, void>> archiveChat(String chatId);
  Future<Either<Failure, void>> toggleUnreadChat(String chatId);
  Future<Either<Failure, void>> deleteChat(String chatId);
  Future<Either<Failure, void>> markAsRead(String chatId);
  Future<Either<Failure, void>> updateLastMessage(
      String chatId, String message, String time);
  Future<Either<Failure, ChatSummaryEntity>> addChat(ChatSummaryEntity chat);
  Future<Either<Failure, List<Map<String, dynamic>>>> getMessages(
      String chatId);
  Future<Either<Failure, void>> addMessage(
      String chatId, Map<String, dynamic> message);
  Future<Either<Failure, void>> deleteMessage(String chatId, int index);
  Future<Either<Failure, void>> clearMessages(String chatId);
  Future<Either<Failure, void>> toggleStarMessage(String chatId, int index);
  Future<Either<Failure, void>> togglePinMessage(String chatId, int index);
  Future<Either<Failure, void>> reactToMessage(
      String chatId, int index, String? reaction);
  Future<Either<Failure, List<Map<String, dynamic>>>> getStarredMessages();
}
