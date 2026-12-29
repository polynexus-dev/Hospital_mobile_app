import 'dart:async';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:health192_patient/core/constants/app_constants.dart';

class AppLockService with WidgetsBindingObserver {
  static final AppLockService _instance = AppLockService._internal();
  factory AppLockService() => _instance;
  AppLockService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  Timer? _idleTimer;
  Timer? _logoutTimer;

  bool _isLocked = false;
  DateTime? _pausedTime;
  VoidCallback? onLockTriggered;
  VoidCallback? onLogoutTriggered;

  bool get isLocked => _isLocked;

  void initialize({
    VoidCallback? onLock,
    VoidCallback? onLogout,
  }) {
    onLockTriggered = onLock;
    onLogoutTriggered = onLogout;
    WidgetsBinding.instance.addObserver(this);
    resetTimer();
  }

  void resetTimer() {
    if (_isLocked) return;
    _idleTimer?.cancel();
    _logoutTimer?.cancel();

    _idleTimer = Timer(const Duration(minutes: AppConstants.idleLockTimeoutMinutes), () {
      _lockApp();
    });

    _logoutTimer = Timer(const Duration(minutes: AppConstants.idleLogoutTimeoutMinutes), () {
      _logout();
    });
  }

  void userActivityDetected() {
    resetTimer();
  }

  void _lockApp() {
    _isLocked = true;
    onLockTriggered?.call();
  }

  void _logout() {
    _isLocked = false;
    onLogoutTriggered?.call();
  }

  Future<bool> unlockWithBiometrics() async {
    try {
      final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) {
        _isLocked = false;
        resetTimer();
        return true;
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access your health records',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (didAuthenticate) {
        _isLocked = false;
        resetTimer();
        return true;
      }
    } catch (_) {}
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final diff = DateTime.now().difference(_pausedTime!);
        if (diff.inMinutes >= AppConstants.idleLogoutTimeoutMinutes) {
          _logout();
        } else if (diff.inMinutes >= AppConstants.idleLockTimeoutMinutes) {
          _lockApp();
        }
        _pausedTime = null;
      }
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    _logoutTimer?.cancel();
  }
}
