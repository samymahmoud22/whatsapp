import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/entities/user_entity.dart';
import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final String? phoneNumber;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.phoneNumber,
    this.errorMessage,
  });

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isCodeSent => status == AuthStatus.codeSent;
  bool get hasError => status == AuthStatus.failure;

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? phoneNumber,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, phoneNumber, errorMessage];
}
