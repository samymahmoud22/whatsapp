import 'package:equatable/equatable.dart';

class ChatSummaryEntity extends Equatable {
  final String id;
  final String name;
  final String avatar;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final bool isPinned;
  final bool isMuted;
  final bool isArchived;
  final bool isGroup;
  final List<String> memberPhones;

  const ChatSummaryEntity({
    required this.id,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isPinned = false,
    this.isMuted = false,
    this.isArchived = false,
    this.isGroup = false,
    this.memberPhones = const [],
  });

  ChatSummaryEntity copyWith({
    String? id,
    String? name,
    String? avatar,
    String? lastMessage,
    String? time,
    int? unreadCount,
    bool? isOnline,
    bool? isPinned,
    bool? isMuted,
    bool? isArchived,
    bool? isGroup,
    List<String>? memberPhones,
  }) {
    return ChatSummaryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      lastMessage: lastMessage ?? this.lastMessage,
      time: time ?? this.time,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      isArchived: isArchived ?? this.isArchived,
      isGroup: isGroup ?? this.isGroup,
      memberPhones: memberPhones ?? this.memberPhones,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        avatar,
        lastMessage,
        time,
        unreadCount,
        isOnline,
        isPinned,
        isMuted,
        isArchived,
        isGroup,
        memberPhones,
      ];
}
