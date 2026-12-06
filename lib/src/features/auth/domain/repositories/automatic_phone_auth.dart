import '../entities/user_entity.dart';

abstract interface class AutomaticPhoneAuth {
  Stream<UserEntity> get automaticSignIns;
}
