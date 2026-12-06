import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

enum HomeStatus { initial, loading, loaded, failure }

enum ChatFilter { all, unread, groups, archived }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<ChatSummaryEntity> chats;
  final String searchQuery;
  final ChatFilter filter;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.chats = const [],
    this.searchQuery = '',
    this.filter = ChatFilter.all,
    this.errorMessage,
  });

  bool get isLoading => status == HomeStatus.loading;
  bool get isLoaded => status == HomeStatus.loaded;
  bool get isEmpty => isLoaded && filteredChats.isEmpty;

  int get archivedCount => chats.where((c) => c.isArchived).length;
  int get totalUnreadChatsCount =>
      chats.where((c) => !c.isArchived && c.unreadCount > 0).length;

  List<ChatSummaryEntity> get filteredChats {
    final query = searchQuery.trim().toLowerCase();
    final matching = chats.where((c) =>
        query.isEmpty ||
        c.name.toLowerCase().contains(query) ||
        c.lastMessage.toLowerCase().contains(query));
    switch (filter) {
      case ChatFilter.unread:
        return matching
            .where((c) => !c.isArchived && c.unreadCount > 0)
            .toList();
      case ChatFilter.groups:
        return matching.where((c) => !c.isArchived && c.isGroup).toList();
      case ChatFilter.archived:
        return matching.where((c) => c.isArchived).toList();
      case ChatFilter.all:
        return matching.where((c) => !c.isArchived).toList();
    }
  }

  HomeState copyWith({
    HomeStatus? status,
    List<ChatSummaryEntity>? chats,
    String? searchQuery,
    ChatFilter? filter,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      chats: chats ?? this.chats,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, chats, searchQuery, filter, errorMessage];
}
