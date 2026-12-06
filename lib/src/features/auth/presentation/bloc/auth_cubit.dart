import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
import 'dart:async';
import '../../domain/repositories/automatic_phone_auth.dart';
import '../../domain/entities/user_entity.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  StreamSubscription<UserEntity>? _automaticSubscription;
  AuthCubit({required this.authRepository}) : super(const AuthState()) {
    if (authRepository is AutomaticPhoneAuth) {
      _automaticSubscription = (authRepository as AutomaticPhoneAuth)
          .automaticSignIns
          .listen((user) {
        if (!isClosed) {
          emit(state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              phoneNumber: user.phone));
        }
      });
    }
  }
  @override
  Future<void> close() async {
    await _automaticSubscription?.cancel();
    return super.close();
  }

  Future<void> sendOtp(String phoneNumber) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    final result = await authRepository.sendOtp(phoneNumber);
    if (isClosed || state.isAuthenticated) return;
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: failure.message ?? 'Failed to send verification code',
      )),
      (_) => emit(state.copyWith(
        status: AuthStatus.codeSent,
        phoneNumber: phoneNumber,
      )),
    );
  }

  Future<void> verifyOtp(String otp) async {
    if (state.isLoading || state.isAuthenticated) return;
    final phone = state.phoneNumber ?? '';
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    final result = await authRepository.verifyOtp(phone, otp);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: failure.message ?? 'Verification failed',
      )),
      (user) => emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      )),
    );
  }

  Future<void> updateProfile({
    required String name,
    String? avatar,
    String? bio,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    final result = await authRepository.updateProfile(
      name: name,
      avatar: avatar,
      bio: bio,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: failure.message ?? 'Failed to update profile',
      )),
      (user) => emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      )),
    );
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await authRepository.logout();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
          status: AuthStatus.failure, errorMessage: failure.message)),
      (_) => emit(const AuthState(status: AuthStatus.unauthenticated)),
    );
  }

  void checkAuthStatus() async {
    final result = await authRepository.getCurrentUser();
    if (isClosed) return;
    result.fold(
      (_) => emit(const AuthState(status: AuthStatus.unauthenticated)),
      (user) {
        if (user != null) {
          emit(state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            phoneNumber: user.phone,
          ));
        } else {
          emit(const AuthState(status: AuthStatus.unauthenticated));
        }
      },
    );
  }
}
