import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PinService {
  static final PinService _instance = PinService._internal();
  factory PinService() => _instance;
  PinService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // In-memory tracking for rate limiting
  int _failedAttempts = 0;
  DateTime? _lockoutEndTime;
  
  bool get isLockedOut {
    if (_lockoutEndTime != null) {
      if (DateTime.now().isAfter(_lockoutEndTime!)) {
        _failedAttempts = 0;
        _lockoutEndTime = null;
        return false;
      }
      return true;
    }
    return false;
  }
  
  Duration get lockoutRemaining => _lockoutEndTime?.difference(DateTime.now()) ?? Duration.zero;

  String _pinKey(String uid) {
    return 'user_pin_$uid';
  }

  Future<bool> isPinSet(String uid) async {
    final pin = await _storage.read(key: _pinKey(uid));
    return pin != null;
  }

  Future<void> setPin(String uid, String pin) async {
    await _storage.write(key: _pinKey(uid), value: pin);
  }

  Future<bool> verifyPin(String uid, String inputPin) async {
    if (isLockedOut) return false;

    final storedPin = await _storage.read(key: _pinKey(uid));
    if (storedPin == inputPin) {
      _failedAttempts = 0;
      return true;
    } else {
      _failedAttempts++;
      if (_failedAttempts >= 5) {
        _lockoutEndTime = DateTime.now().add(const Duration(seconds: 30));
      }
      return false;
    }
  }

  Future<void> removePin(String uid) async {
    await _storage.delete(key: _pinKey(uid));
  }
  
  void resetLockout() {
      _failedAttempts = 0;
      _lockoutEndTime = null;
  }
}
