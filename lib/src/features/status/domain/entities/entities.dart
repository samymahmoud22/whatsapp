import 'package:equatable/equatable.dart';

class StatusStoryItemEntity extends Equatable {
  final String id;
  final String text;
  final String mediaUrl;
  final String timestamp;
  final int colorValue;
  final List<String> viewedBy;

  const StatusStoryItemEntity({
    required this.id,
    this.text = '',
    this.mediaUrl = '',
    required this.timestamp,
    this.colorValue = 0xFF008069,
    this.viewedBy = const [],
  });

  @override
  List<Object?> get props =>
      [id, text, mediaUrl, timestamp, colorValue, viewedBy];
}

class UserStatusEntity extends Equatable {
  final String id;
  final String userName;
  final String userAvatar;
  final bool isMyStatus;
  final List<StatusStoryItemEntity> stories;
  final String lastUpdated;
  final bool isViewed;

  const UserStatusEntity({
    required this.id,
    required this.userName,
    required this.userAvatar,
    this.isMyStatus = false,
    required this.stories,
    required this.lastUpdated,
    this.isViewed = false,
  });

  @override
  List<Object?> get props => [
        id,
        userName,
        userAvatar,
        isMyStatus,
        stories,
        lastUpdated,
        isViewed,
      ];
}
