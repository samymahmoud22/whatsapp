import 'package:clone_whatsapp_round34/src/features/status/domain/entities/entities.dart';

abstract class StatusRemoteDataSource {
  Future<List<UserStatusEntity>> getStatuses();
  Future<void> addTextStatus(String text, int colorValue);
  Future<void> addMediaStatus(String mediaPath, String caption);
  Future<void> deleteMyStory(String storyId);
  Future<void> markAsViewed(String statusId);
}

class StatusRemoteDataSourceImpl implements StatusRemoteDataSource {
  final List<UserStatusEntity> _statuses = [
    UserStatusEntity(
      id: 'my_status',
      userName: 'My Status',
      userAvatar: 'assets/images/circle.png',
      isMyStatus: true,
      lastUpdated: 'Tap to add status update',
      stories: [
        StatusStoryItemEntity(
          id: 's_my_1',
          text: 'Building WhatsApp Clone with Clean Architecture! 🚀',
          timestamp: 'Just now',
          colorValue: 0xFF00A884,
          viewedBy: ['Ahmed Ali • 2m ago', 'Sarah Connor • 5m ago', 'Omar Tarek • 12m ago'],
        ),
      ],
    ),
    const UserStatusEntity(
      id: 'user_1',
      userName: 'Sarah Connor',
      userAvatar: 'assets/images/circle.png',
      lastUpdated: '15 minutes ago',
      isViewed: false,
      stories: [
        StatusStoryItemEntity(
          id: 's_1_1',
          text: 'Coffee time ☕ enjoying the lovely weather!',
          timestamp: '15 minutes ago',
          colorValue: 0xFF673AB7,
        ),
        StatusStoryItemEntity(
          id: 's_1_2',
          text: 'New project launch tomorrow! Stay tuned 🎉',
          timestamp: '10 minutes ago',
          colorValue: 0xFFE91E63,
        ),
      ],
    ),
    const UserStatusEntity(
      id: 'user_2',
      userName: 'Mohamed Abouzaid',
      userAvatar: 'assets/images/circle.png',
      lastUpdated: 'Today, 9:20 AM',
      isViewed: false,
      stories: [
        StatusStoryItemEntity(
          id: 's_2_1',
          text: 'Code quality and testing standards matter in Flutter! 💯',
          timestamp: 'Today, 9:20 AM',
          colorValue: 0xFF008069,
        ),
      ],
    ),
    const UserStatusEntity(
      id: 'user_3',
      userName: 'Khaled Hassan',
      userAvatar: 'assets/images/circle.png',
      lastUpdated: 'Yesterday, 8:45 PM',
      isViewed: true,
      stories: [
        StatusStoryItemEntity(
          id: 's_3_1',
          text: 'Weekend vibes 🌴🌊',
          timestamp: 'Yesterday, 8:45 PM',
          colorValue: 0xFF2196F3,
        ),
      ],
    ),
  ];

  @override
  Future<List<UserStatusEntity>> getStatuses() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.from(_statuses);
  }

  @override
  Future<void> addTextStatus(String text, int colorValue) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final myIdx = _statuses.indexWhere((s) => s.isMyStatus);
    final newStory = StatusStoryItemEntity(
      id: 's_my_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      timestamp: 'Just now',
      colorValue: colorValue,
    );
    if (myIdx >= 0) {
      final my = _statuses[myIdx];
      _statuses[myIdx] = UserStatusEntity(
        id: my.id,
        userName: my.userName,
        userAvatar: my.userAvatar,
        isMyStatus: true,
        lastUpdated: 'Just now',
        stories: [...my.stories, newStory],
      );
    }
  }

  @override
  Future<void> addMediaStatus(String mediaPath, String caption) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final myIdx = _statuses.indexWhere((s) => s.isMyStatus);
    final newStory = StatusStoryItemEntity(
      id: 's_my_${DateTime.now().millisecondsSinceEpoch}',
      text: caption,
      mediaUrl: mediaPath,
      timestamp: 'Just now',
      colorValue: 0xFF101D24,
    );
    if (myIdx >= 0) {
      final my = _statuses[myIdx];
      _statuses[myIdx] = UserStatusEntity(
        id: my.id,
        userName: my.userName,
        userAvatar: my.userAvatar,
        isMyStatus: true,
        lastUpdated: 'Just now',
        stories: [...my.stories, newStory],
      );
    }
  }

  @override
  Future<void> deleteMyStory(String storyId) async {
    final myIdx = _statuses.indexWhere((s) => s.isMyStatus);
    if (myIdx >= 0) {
      final my = _statuses[myIdx];
      final remaining = my.stories.where((st) => st.id != storyId).toList();
      _statuses[myIdx] = UserStatusEntity(
        id: my.id,
        userName: my.userName,
        userAvatar: my.userAvatar,
        isMyStatus: true,
        lastUpdated: remaining.isEmpty ? 'Tap to add status update' : remaining.last.timestamp,
        stories: remaining,
      );
    }
  }

  @override
  Future<void> markAsViewed(String statusId) async {
    final idx = _statuses.indexWhere((s) => s.id == statusId);
    if (idx >= 0) {
      final s = _statuses[idx];
      _statuses[idx] = UserStatusEntity(
        id: s.id,
        userName: s.userName,
        userAvatar: s.userAvatar,
        isMyStatus: s.isMyStatus,
        lastUpdated: s.lastUpdated,
        isViewed: true,
        stories: s.stories,
      );
    }
  }
}
