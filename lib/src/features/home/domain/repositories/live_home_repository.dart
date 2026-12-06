import '../entities/entities.dart';

abstract interface class LiveHomeRepository {
  Stream<List<ChatSummaryEntity>> watchChats();
  Stream<List<Map<String, dynamic>>> watchMessages(String chatId);
}
