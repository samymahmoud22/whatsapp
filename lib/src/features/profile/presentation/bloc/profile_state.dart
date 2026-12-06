import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';
import 'package:equatable/equatable.dart';

class ProfileState extends Equatable {
  final bool isLoading;
  final UserEntity user;
  final String? errorMessage;

  const ProfileState({
    this.isLoading = false,
    this.user = const UserEntity(
      phone: '+20 100 000 0000',
      name: 'WhatsApp User',
    ),
    this.errorMessage,
  });

  ProfileState copyWith({
    bool? isLoading,
    UserEntity? user,
    String? errorMessage,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, user, errorMessage];
}

