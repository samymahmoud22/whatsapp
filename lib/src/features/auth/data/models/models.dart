import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.phone,
    required super.name,
    super.avatar = '',
    super.bio = 'Hey there! I am using WhatsApp.',
    super.isOnline = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      phone: json['phone'] as String? ?? '',
      name: json['name'] as String? ?? 'User',
      avatar: json['avatar'] as String? ?? '',
      bio: json['bio'] as String? ?? 'Hey there! I am using WhatsApp.',
      isOnline: json['isOnline'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'name': name,
      'avatar': avatar,
      'bio': bio,
      'isOnline': isOnline,
    };
  }
}
