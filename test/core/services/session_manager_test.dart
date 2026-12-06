import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late SessionManager sessionManager;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    sessionManager = SessionManager(prefs);
  });

  group('SessionManager Tests', () {
    test('initial state is logged out with defaults', () {
      expect(sessionManager.isLoggedIn, isFalse);
      expect(sessionManager.userPhone, isEmpty);
      expect(sessionManager.userName, equals('User'));
      expect(sessionManager.isFingerprintEnabled, isFalse);
    });

    test('saveSession updates state and persists in prefs', () async {
      await sessionManager.saveSession(
        phone: '+201001234567',
        name: 'Ahmed',
        bio: 'Busy coding Flutter',
      );

      expect(sessionManager.isLoggedIn, isTrue);
      expect(sessionManager.userPhone, equals('+201001234567'));
      expect(sessionManager.userName, equals('Ahmed'));
      expect(sessionManager.userBio, equals('Busy coding Flutter'));
    });

    test('updateProfile updates user information', () async {
      await sessionManager.saveSession(phone: '+201001234567');
      await sessionManager.updateProfile(name: 'Sarah', bio: 'At work');

      expect(sessionManager.userName, equals('Sarah'));
      expect(sessionManager.userBio, equals('At work'));
    });

    test('clearSession removes all session data', () async {
      await sessionManager.saveSession(phone: '+201001234567', name: 'Ahmed');
      expect(sessionManager.isLoggedIn, isTrue);

      await sessionManager.clearSession();
      expect(sessionManager.isLoggedIn, isFalse);
      expect(sessionManager.userPhone, isEmpty);
      expect(sessionManager.userName, equals('User'));
    });
  });
}

