import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_state.dart';
import 'dart:async';
import '../../domain/repositories/live_home_repository.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository homeRepository;
  StreamSubscription<List<ChatSummaryEntity>>? _chatsSubscription;
  int _generation = 0;
  @override
  Future<void> close() async {
    await _chatsSubscription?.cancel();
    return super.close();
  }

  void _watchChats() {
    if (homeRepository is! LiveHomeRepository) return;
    _chatsSubscription =
        (homeRepository as LiveHomeRepository).watchChats().listen((chats) {
      if (!isClosed) {
        emit(state.copyWith(chats: chats, status: HomeStatus.loaded));
      }
    }, onError: (Object error) {
      if (!isClosed) {
        emit(state.copyWith(
            status: HomeStatus.failure, errorMessage: error.toString()));
      }
    });
  }

  HomeCubit({required this.homeRepository}) : super(const HomeState());

  Future<void> fetchChats() async {
    final generation = ++_generation;
    await _chatsSubscription?.cancel();
    _chatsSubscription = null;
    emit(state.copyWith(status: HomeStatus.loading));
    final result = await homeRepository.getChats();
    if (isClosed || generation != _generation) return;
    _watchChats();
    result.fold(
      (failure) => emit(state.copyWith(
        status: HomeStatus.failure,
        errorMessage: failure.message ?? 'Failed to load chats',
      )),
      (chats) => emit(state.copyWith(
        status: HomeStatus.loaded,
        chats: chats,
      )),
    );
  }

  Future<void> search(String query) async {
    emit(state.copyWith(searchQuery: query));
  }

  Future<bool> _accept(Future<Either<Failure, void>> operation) async {
    final result = await operation;
    if (isClosed) return false;
    return result.fold((failure) {
      emit(state.copyWith(
          status: HomeStatus.failure, errorMessage: failure.message));
      return false;
    }, (_) => true);
  }

  Future<void> markAsRead(String chatId) async {
    if (!await _accept(homeRepository.markAsRead(chatId))) return;
    final updatedChats = state.chats.map((c) {
      if (c.id == chatId) {
        return c.copyWith(unreadCount: 0);
      }
      return c;
    }).toList();
    emit(state.copyWith(chats: updatedChats));
  }

  Future<void> updateLastMessage(
      String chatId, String message, String time) async {
    if (!await _accept(homeRepository.updateLastMessage(chatId, message, time))) {
      return;
    }
    final index = state.chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      final updated = List<ChatSummaryEntity>.from(state.chats);
      final item = updated.removeAt(index).copyWith(
            lastMessage: message,
            time: time,
            unreadCount: 0,
          );
      updated.insert(0, item);
      emit(state.copyWith(chats: updated));
    } else {
      await fetchChats();
    }
  }

  void setFilter(ChatFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  Future<void> togglePinChat(String chatId) async {
    if (!await _accept(homeRepository.pinChat(chatId))) return;
    await fetchChats();
  }

  Future<void> toggleMuteChat(String chatId) async {
    if (!await _accept(homeRepository.muteChat(chatId))) return;
    await fetchChats();
  }

  Future<void> toggleArchiveChat(String chatId) async {
    if (!await _accept(homeRepository.archiveChat(chatId))) return;
    await fetchChats();
  }

  Future<void> toggleUnreadChat(String chatId) async {
    if (!await _accept(homeRepository.toggleUnreadChat(chatId))) return;
    await fetchChats();
  }

  Future<void> deleteChat(String chatId) async {
    if (!await _accept(homeRepository.deleteChat(chatId))) return;
    await fetchChats();
  }

  Future<ChatSummaryEntity?> openOrCreateDirectChat({
    required String name,
    String? phone,
    String avatar = 'assets/images/circle.png',
  }) async {
    final existing = state.chats.where(
      (c) =>
          !c.isGroup &&
          (phone != null
              ? c.memberPhones.contains(phone)
              : c.name.toLowerCase() == name.toLowerCase()),
    );
    if (existing.isNotEmpty) {
      return existing.first;
    }
    final newChat = ChatSummaryEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      avatar: avatar,
      lastMessage: '',
      memberPhones: phone == null ? const [] : [phone],
      time: 'Now',
      unreadCount: 0,
      isOnline: false,
      isPinned: false,
    );
    final result = await homeRepository.addChat(newChat);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return null;
      },
      (created) {
        final updated = [
          created,
          ...state.chats.where((c) => c.id != created.id)
        ];
        emit(state.copyWith(chats: updated));
        return created;
      },
    );
  }

  Future<ChatSummaryEntity?> createGroup({
    required String groupName,
    required List<String> memberNames,
    bool isBroadcast = false,
  }) async {
    final newChat = ChatSummaryEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: groupName,
      avatar: 'assets/images/circle.png',
      lastMessage: isBroadcast
          ? 'Broadcast list with ${memberNames.length} recipients'
          : 'You created group "$groupName"',
      time: 'Just now',
      unreadCount: 0,
      isOnline: false,
      isPinned: false,
      isGroup: !isBroadcast,
      memberPhones: memberNames,
    );
    final result = await homeRepository.addChat(newChat);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return null;
      },
      (created) {
        final updated = [
          created,
          ...state.chats.where((c) => c.id != created.id)
        ];
        emit(state.copyWith(chats: updated));
        return created;
      },
    );
  }
}
