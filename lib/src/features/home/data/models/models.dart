import 'package:clone_whatsapp_round34/src/features/home/domain/entities/entities.dart';

class ChatSummaryModel extends ChatSummaryEntity {
  const ChatSummaryModel({
    required super.id,
    required super.name,
    required super.avatar,
    required super.lastMessage,
    required super.time,
    super.unreadCount = 0,
    super.isOnline = false,
    super.isPinned = false,
    super.isMuted = false,
    super.isArchived = false,
    super.isGroup = false,
    super.memberPhones = const [],
  });

  @override
  ChatSummaryModel copyWith({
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
    return ChatSummaryModel(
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

  factory ChatSummaryModel.fromJson(Map<String, dynamic> json) {
    return ChatSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      time: json['time'] as String? ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      isMuted: json['isMuted'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      isGroup: json['isGroup'] as bool? ?? false,
      memberPhones: List<String>.from(json['memberPhones'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'lastMessage': lastMessage,
      'time': time,
      'unreadCount': unreadCount,
      'isOnline': isOnline,
      'isPinned': isPinned,
      'isMuted': isMuted,
      'isArchived': isArchived,
      'isGroup': isGroup,
      'memberPhones': memberPhones,
    };
  }
}
