import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/features/profile/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProfileCubit profileCubit;
  late SessionManager sessionManager;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Test User',
      'user_bio': 'Testing profile',
      'user_phone': '+201000000000',
    });
    final prefs = await SharedPreferences.getInstance();
    sessionManager = SessionManager(prefs);

    final repo = ProfileRepositoryImpl(sessionManager: sessionManager);
    profileCubit = ProfileCubit(profileRepository: repo);
  });

  tearDown(() {
    profileCubit.close();
  });

  group('ProfileCubit Tests', () {
    test('loadProfile loads profile from session manager', () async {
      await profileCubit.loadProfile();

      expect(profileCubit.state.user.name, equals('Test User'));
      expect(profileCubit.state.user.bio, equals('Testing profile'));
      expect(profileCubit.state.user.phone, equals('+201000000000'));
    });

    test('updateName updates name in state and session', () async {
      await profileCubit.updateName('New Name');

      expect(profileCubit.state.user.name, equals('New Name'));
      expect(sessionManager.userName, equals('New Name'));
    });

    test('updateBio updates bio in state and session', () async {
      await profileCubit.updateBio('Busy working');

      expect(profileCubit.state.user.bio, equals('Busy working'));
      expect(sessionManager.userBio, equals('Busy working'));
    });
  });
}

