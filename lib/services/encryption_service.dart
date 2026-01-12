import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  final _storage = const FlutterSecureStorage();
  encrypt.Encrypter? _encrypter;
  encrypt.IV? _iv;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    String? keyString = await _storage.read(key: 'aes_key');
    String? ivString = await _storage.read(key: 'aes_iv');

    if (keyString == null || ivString == null) {
      final key = encrypt.Key.fromSecureRandom(32);
      final iv = encrypt.IV.fromSecureRandom(16);
      
      keyString = base64Encode(key.bytes);
      ivString = base64Encode(iv.bytes);

      await _storage.write(key: 'aes_key', value: keyString);
      await _storage.write(key: 'aes_iv', value: ivString);
    }

    final key = encrypt.Key(base64Decode(keyString));
    _iv = encrypt.IV(base64Decode(ivString));
    _encrypter = encrypt.Encrypter(encrypt.AES(key));
    _isInitialized = true;
  }

  String encryptData(String plainText) {
    if (!_isInitialized) throw Exception('EncryptionService not initialized');
    return _encrypter!.encrypt(plainText, iv: _iv).base64;
  }

  String decryptData(String encryptedBase64) {
    if (!_isInitialized) throw Exception('EncryptionService not initialized');
    try {
      return _encrypter!.decrypt64(encryptedBase64, iv: _iv);
    } catch (e) {
      // Return empty or original if decryption fails (handling migration or tampering)
      return '';
    }
  }
}
