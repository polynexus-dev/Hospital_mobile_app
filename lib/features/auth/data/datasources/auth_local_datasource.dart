import 'package:shared_preferences/shared_preferences.dart';
import 'package:health192_patient/core/constants/storage_keys.dart';

abstract class AuthLocalDataSource {
  Future<bool> isConsentAccepted();
  Future<void> acceptConsent();
  Future<bool> isOnboardingCompleted();
  Future<void> setOnboardingCompleted();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<bool> isConsentAccepted() async {
    return sharedPreferences.getBool(StorageKeys.consentAccepted) ?? false;
  }

  @override
  Future<void> acceptConsent() async {
    await sharedPreferences.setBool(StorageKeys.consentAccepted, true);
    await sharedPreferences.setString(
      StorageKeys.consentTimestamp,
      DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<bool> isOnboardingCompleted() async {
    return sharedPreferences.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted() async {
    await sharedPreferences.setBool(StorageKeys.onboardingCompleted, true);
  }
}
