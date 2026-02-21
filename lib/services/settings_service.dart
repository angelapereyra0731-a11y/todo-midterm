import 'package:hive_flutter/hive_flutter.dart';

class SettingsService {
  static const String _boxName = 'settings';
  static const String _biometricKey = 'biometric_enabled';

  static Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  static Box getBox() => Hive.box(_boxName);

  static bool isBiometricEnabled() {
    return getBox().get(_biometricKey, defaultValue: true) as bool;
  }

  static Future<void> setBiometricEnabled(bool value) async {
    await getBox().put(_biometricKey, value);
  }
}