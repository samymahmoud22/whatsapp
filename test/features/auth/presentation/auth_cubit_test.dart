import 'package:clone_whatsapp_round34/src/core/enums/app_enums.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthCubit authCubit;
  late AuthRepositoryImpl authRepository;
  late SessionManager sessionManager;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sessionManager = SessionManager(prefs);

    authRepository = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSourceImpl(),
      localDataSource: AuthLocalDataSourceImpl(sessionManager),
    );

    authCubit = AuthCubit(authRepository: authRepository);
  });

  tearDown(() {
    authCubit.close();
  });

  group('AuthCubit Tests', () {
    test('initial state is AuthStatus.initial', () {
      expect(authCubit.state.status, equals(AuthStatus.initial));
      expect(authCubit.state.user, isNull);
    });

    test('sendOtp emits loading then codeSent on valid phone', () async {
      await authCubit.sendOtp('+201001234567');

      expect(authCubit.state.status, equals(AuthStatus.codeSent));
      expect(authCubit.state.phoneNumber, equals('+201001234567'));
    });

    test('verifyOtp emits authenticated on valid 6-digit code', () async {
      await authCubit.sendOtp('+201001234567');
      await authCubit.verifyOtp('123456');

      expect(authCubit.state.status, equals(AuthStatus.authenticated));
      expect(authCubit.state.user, isNotNull);
      expect(sessionManager.isLoggedIn, isTrue);
    });

    test('verifyOtp emits failure on invalid length code', () async {
      await authCubit.sendOtp('+201001234567');
      await authCubit.verifyOtp('123');

      expect(authCubit.state.status, equals(AuthStatus.failure));
      expect(authCubit.state.errorMessage, isNotNull);
    });

    test('logout clears user state and session', () async {
      await authCubit.sendOtp('+201001234567');
      await authCubit.verifyOtp('123456');
      expect(sessionManager.isLoggedIn, isTrue);

      await authCubit.logout();
      expect(authCubit.state.status, equals(AuthStatus.unauthenticated));
      expect(sessionManager.isLoggedIn, isFalse);
    });

    test('demo rejects an arbitrary six-digit code', () async {
      await authCubit.sendOtp('+201001234567');
      await authCubit.verifyOtp('654321');
      expect(authCubit.state.status, AuthStatus.failure);
      expect(sessionManager.isLoggedIn, isFalse);
    });

    test('demo cannot verify a code before requesting it', () async {
      await authCubit.verifyOtp('123456');
      expect(authCubit.state.status, AuthStatus.failure);
      expect(sessionManager.isLoggedIn, isFalse);
    });
  });
}

