// lib/services/encryption_service.dart

import 'package:encrypt/encrypt.dart' as encrypt;
import 'dart:convert';

class EncryptionService {
  // Generate a key for encryption
  static String generateKey() {
    final key = encrypt.Key.fromSecureRandom(32);
    return key.base64;
  }

  // Generate an IV
  static String generateIV() {
    final iv = encrypt.IV.fromSecureRandom(16);
    return iv.base64;
  }

  // Encrypt a message
  static String encryptMessage({
    required String plaintext,
    required String keyBase64,
    required String ivBase64,
  }) {
    try {
      final key = encrypt.Key.fromBase64(keyBase64);
      final iv = encrypt.IV.fromBase64(ivBase64);
      final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));

      final encrypted = encrypter.encrypt(plaintext, iv: iv);
      return encrypted.base64;
    } catch (e) {
      throw Exception('Encryption failed: $e');
    }
  }

  // Decrypt a message
  static String decryptMessage({
    required String ciphertext,
    required String keyBase64,
    required String ivBase64,
  }) {
    try {
      final key = encrypt.Key.fromBase64(keyBase64);
      final iv = encrypt.IV.fromBase64(ivBase64);
      final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));

      final decrypted = encrypter.decrypt64(ciphertext, iv: iv);
      return decrypted;
    } catch (e) {
      throw Exception('Decryption failed: $e');
    }
  }

  // Encrypt with JSON serialization
  static Map<String, String> encryptWithKeys({
    required String plaintext,
  }) {
    final keyBase64 = generateKey();
    final ivBase64 = generateIV();
    final ciphertext = encryptMessage(
      plaintext: plaintext,
      keyBase64: keyBase64,
      ivBase64: ivBase64,
    );

    return {
      'ciphertext': ciphertext,
      'key': keyBase64,
      'iv': ivBase64,
    };
  }

  // Hash function for passwords (alternative to Firebase buckets)
  static String hashData(String data) {
    return base64.encode(utf8.encode(data));
  }

  // Generate a shared secret from two seeds (for pair encryption)
  static String generateSharedSecret(String userId1, String userId2) {
    String combined = userId1 + userId2;
    // Sort to ensure same result regardless of order
    List<String> parts = [userId1, userId2];
    parts.sort();
    combined = parts.join();
    
    // Hash the combined string
    return hashData(combined);
  }
}

// Message encryption wrapper for use in chat
class MessageEncryption {
  final String encryptedContent;
  final String encryptionKey;
  final String encryptionIV;

  MessageEncryption({
    required this.encryptedContent,
    required this.encryptionKey,
    required this.encryptionIV,
  });

  // Create from plaintext
  factory MessageEncryption.fromPlaintext(String plaintext) {
    final encrypted = EncryptionService.encryptWithKeys(plaintext: plaintext);
    return MessageEncryption(
      encryptedContent: encrypted['ciphertext']!,
      encryptionKey: encrypted['key']!,
      encryptionIV: encrypted['iv']!,
    );
  }

  // Decrypt to plaintext
  String toPlaintext() {
    return EncryptionService.decryptMessage(
      ciphertext: encryptedContent,
      keyBase64: encryptionKey,
      ivBase64: encryptionIV,
    );
  }

  // Serialize for storage
  Map<String, String> toJson() {
    return {
      'encrypted': encryptedContent,
      'key': encryptionKey,
      'iv': encryptionIV,
    };
  }

  // Deserialize from storage
  factory MessageEncryption.fromJson(Map<String, dynamic> json) {
    return MessageEncryption(
      encryptedContent: json['encrypted'] ?? '',
      encryptionKey: json['key'] ?? '',
      encryptionIV: json['iv'] ?? '',
    );
  }
}
