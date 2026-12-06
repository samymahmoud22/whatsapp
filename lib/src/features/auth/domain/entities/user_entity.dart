import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String phone;
  final String name;
  final String avatar;
  final String bio;
  final bool isOnline;

  const UserEntity({
    required this.phone,
    required this.name,
    this.avatar = '',
    this.bio = 'Hey there! I am using WhatsApp.',
    this.isOnline = true,
  });

  @override
  List<Object?> get props => [phone, name, avatar, bio, isOnline];
}
