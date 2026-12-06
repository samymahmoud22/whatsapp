import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/session_manager.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/repositories/automatic_phone_auth.dart';

class FirebaseAuthRepository implements AuthRepository, AutomaticPhoneAuth {
  FirebaseAuthRepository(this.auth, this.db, this.session);
  final FirebaseAuth auth;
  final FirebaseFirestore db;
  final SessionManager session;
  final _automaticSignIns = StreamController<UserEntity>.broadcast();
  String? _verificationId;
  String? _pendingPhone;
  ConfirmationResult? _webConfirmation;
  int _request = 0;

  @override
  Stream<UserEntity> get automaticSignIns => _automaticSignIns.stream;

  Future<UserEntity> _saveUser(User user) async {
    final ref = db.collection('profiles').doc(user.uid);
    final existing = (await ref.get()).data();
    final name = existing?['name'] as String? ?? user.displayName ?? 'User';
    final bio = existing?['bio'] as String? ?? '';
    final avatar = existing?['avatar'] as String? ?? '';
    final phone = user.phoneNumber!;
    final batch = db.batch();
    batch
        .set(ref, {'name': name, 'bio': bio, 'avatar': avatar, 'phone': phone});
    batch.set(
        db.collection('directory').doc(phone), {'uid': user.uid, 'name': name});
    await batch.commit();
    await session.saveSession(
        phone: phone, name: name, bio: bio, avatar: avatar);
    return UserEntity(phone: phone, name: name, bio: bio, avatar: avatar);
  }

  @override
  Future<Either<Failure, void>> sendOtp(String phoneNumber) async {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phoneNumber)) {
      return Left(
          VerificationFailure('Enter a valid international phone number.'));
    }
    final request = ++_request;
    _pendingPhone = phoneNumber;
    _verificationId = null;
    _webConfirmation = null;
    try {
      if (kIsWeb) {
        final confirmation = await auth.signInWithPhoneNumber(phoneNumber);
        if (request == _request) _webConfirmation = confirmation;
      } else {
        final sent = Completer<void>();
        await auth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          verificationCompleted: (credential) async {
            if (request != _request) return;
            try {
              final result = await auth.signInWithCredential(credential);
              final user = await _saveUser(result.user!);
              if (request == _request) _automaticSignIns.add(user);
              if (!sent.isCompleted) sent.complete();
            } catch (error, stack) {
              if (!sent.isCompleted) sent.completeError(error, stack);
            }
          },
          verificationFailed: (error) {
            if (!sent.isCompleted) sent.completeError(error);
          },
          codeSent: (id, _) {
            if (request == _request) _verificationId = id;
            if (!sent.isCompleted) sent.complete();
          },
          codeAutoRetrievalTimeout: (id) {
            if (request == _request) _verificationId = id;
            if (!sent.isCompleted) sent.complete();
          },
        );
        await sent.future.timeout(const Duration(seconds: 90));
      }
      return const Right(null);
    } catch (e) {
      return Left(VerificationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp(
      String phoneNumber, String otp) async {
    if (phoneNumber != _pendingPhone || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      return Left(
          VerificationFailure('Invalid verification code or phone number.'));
    }
    try {
      final UserCredential result;
      if (kIsWeb && _webConfirmation != null) {
        result = await _webConfirmation!.confirm(otp);
      } else if (_verificationId != null) {
        result = await auth.signInWithCredential(PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: otp,
        ));
      } else {
        return Left(VerificationFailure('Request a new verification code.'));
      }
      final user = await _saveUser(result.user!);
      _verificationId = null;
      _webConfirmation = null;
      return Right(user);
    } catch (e) {
      return Left(VerificationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? avatar,
    String? bio,
  }) async {
    try {
      final user = auth.currentUser;
      if (user == null || name.trim().isEmpty || name.length > 80) {
        return Left(VerificationFailure('Sign in and enter a valid name.'));
      }
      final batch = db.batch();
      batch.set(
          db.collection('profiles').doc(user.uid),
          {
            'name': name.trim(),
            if (bio != null) 'bio': bio,
            if (avatar != null) 'avatar': avatar,
          },
          SetOptions(merge: true));
      batch.set(db.collection('directory').doc(user.phoneNumber!),
          {'uid': user.uid, 'name': name.trim()});
      await batch.commit();
      await user.updateDisplayName(name.trim());
      await session.updateProfile(name: name.trim(), avatar: avatar, bio: bio);
      return Right(UserEntity(
          phone: user.phoneNumber!,
          name: name.trim(),
          avatar: session.userAvatar,
          bio: session.userBio));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    final user = auth.currentUser;
    if (user == null) return const Right(null);
    try {
      return Right(await _saveUser(user));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      ++_request;
      _verificationId = null;
      _webConfirmation = null;
      _pendingPhone = null;
      await auth.signOut();
      await session.clearSession();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
