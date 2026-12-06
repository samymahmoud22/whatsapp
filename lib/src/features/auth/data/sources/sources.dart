import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/models/models.dart';

abstract class AuthRemoteDataSource {
  Future<void> sendOtp(String phoneNumber);
  Future<UserModel> verifyOtp(String phoneNumber, String otp);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  String? _pendingPhone;
  @override
  Future<void> sendOtp(String phoneNumber) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phoneNumber)) {
      throw Exception('Invalid international phone number');
    }
    _pendingPhone = phoneNumber;
  }

  @override
  Future<UserModel> verifyOtp(String phoneNumber, String otp) async {
    await Future.delayed(const Duration(milliseconds: 600));
    // This source is registered only in explicit demo mode.
    if (phoneNumber != _pendingPhone || otp != '123456') {
      throw Exception('Invalid verification code');
    }
    _pendingPhone = null;
    return UserModel(
      phone: phoneNumber,
      name: 'WhatsApp User',
      avatar: 'assets/images/circle.png',
      bio: 'Hey there! I am using WhatsApp.',
    );
  }
}

abstract class AuthLocalDataSource {
  UserModel? getCurrentUser();
  Future<void> saveUser(UserModel user);
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SessionManager sessionManager;

  AuthLocalDataSourceImpl(this.sessionManager);

  @override
  UserModel? getCurrentUser() {
    if (!sessionManager.isLoggedIn) return null;
    return UserModel(
      phone: sessionManager.userPhone,
      name: sessionManager.userName,
      avatar: sessionManager.userAvatar,
      bio: sessionManager.userBio,
    );
  }

  @override
  Future<void> saveUser(UserModel user) async {
    await sessionManager.saveSession(
      phone: user.phone,
      name: user.name,
      avatar: user.avatar,
      bio: user.bio,
    );
  }

  @override
  Future<void> clearUser() async {
    await sessionManager.clearSession();
  }
}
