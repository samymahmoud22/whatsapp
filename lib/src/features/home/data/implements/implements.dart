import '../../domain/repositories/message_mutations.dart';
import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/models/models.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:dartz/dartz.dart';
import '../../domain/repositories/live_home_repository.dart';
import '../sources/firebase_home_source.dart';

class HomeRepositoryImpl
    implements HomeRepository, LiveHomeRepository, StableMessageRepository {
  @override
  Stream<List<ChatSummaryEntity>> watchChats() {
    final source = remoteDataSource;
    return source is LiveHomeDataSource
        ? (source as LiveHomeDataSource).watchChats()
        : Stream.fromFuture(source.getChats());
  }

  @override
  Stream<List<Map<String, dynamic>>> watchMessages(String chatId) {
    final source = remoteDataSource;
    return source is LiveHomeDataSource
        ? (source as LiveHomeDataSource).watchMessages(chatId)
        : Stream.fromFuture(source.getMessages(chatId));
  }

  @override
  Future<Either<Failure, void>> mutateMessage(
      String chatId, String messageId, MessageMutation mutation,
      {String? reaction}) async {
    try {
      final source = remoteDataSource;
      if (source is FirebaseHomeDataSource) {
        await source.mutateMessage(chatId, messageId, mutation,
            reaction: reaction);
      } else {
        final messages = await source.getMessages(chatId);
        final index =
            messages.indexWhere((message) => message['id'] == messageId);
        if (index < 0) throw StateError('Message no longer exists.');
        switch (mutation) {
          case MessageMutation.delete:
            await source.deleteMessage(chatId, index);
          case MessageMutation.star:
            await source.toggleStarMessage(chatId, index);
          case MessageMutation.pin:
            await source.togglePinMessage(chatId, index);
          case MessageMutation.react:
            await source.reactToMessage(chatId, index, reaction);
        }
      }
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ChatSummaryEntity>>> getChats() async {
    try {
      final chats = await remoteDataSource.getChats();
      return Right(chats);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatSummaryEntity>>> searchChats(
      String query) async {
    try {
      final chats = await remoteDataSource.searchChats(query);
      return Right(chats);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> pinChat(String chatId) async {
    try {
      await remoteDataSource.pinChat(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> muteChat(String chatId) async {
    try {
      await remoteDataSource.muteChat(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> archiveChat(String chatId) async {
    try {
      await remoteDataSource.archiveChat(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleUnreadChat(String chatId) async {
    try {
      await remoteDataSource.toggleUnreadChat(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteChat(String chatId) async {
    try {
      await remoteDataSource.deleteChat(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String chatId) async {
    try {
      await remoteDataSource.markAsRead(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLastMessage(
      String chatId, String message, String time) async {
    try {
      await remoteDataSource.updateLastMessage(chatId, message, time);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatSummaryEntity>> addChat(
      ChatSummaryEntity chat) async {
    try {
      final model = ChatSummaryModel(
        id: chat.id,
        name: chat.name,
        avatar: chat.avatar,
        lastMessage: chat.lastMessage,
        time: chat.time,
        unreadCount: chat.unreadCount,
        isOnline: chat.isOnline,
        isPinned: chat.isPinned,
        isMuted: chat.isMuted,
        isArchived: chat.isArchived,
        isGroup: chat.isGroup,
        memberPhones: chat.memberPhones,
      );
      final created = await remoteDataSource.addChat(model);
      return Right(created);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getMessages(
      String chatId) async {
    try {
      final list = await remoteDataSource.getMessages(chatId);
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMessage(
      String chatId, Map<String, dynamic> message) async {
    try {
      await remoteDataSource.addMessage(chatId, message);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(String chatId, int index) async {
    try {
      await remoteDataSource.deleteMessage(chatId, index);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleStarMessage(
      String chatId, int index) async {
    try {
      await remoteDataSource.toggleStarMessage(chatId, index);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> togglePinMessage(
      String chatId, int index) async {
    try {
      await remoteDataSource.togglePinMessage(chatId, index);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearMessages(String chatId) async {
    try {
      await remoteDataSource.clearMessages(chatId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> reactToMessage(
      String chatId, int index, String? reaction) async {
    try {
      await remoteDataSource.reactToMessage(chatId, index, reaction);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>>
      getStarredMessages() async {
    try {
      final list = await remoteDataSource.getStarredMessages();
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
