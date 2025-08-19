import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Simple E2EE helper based on X25519 + HKDF + ChaCha20-Poly1305.
class CryptoService {
  final X25519 _x25519 = X25519();
  final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256());
  final Cipher _aead = Chacha20.poly1305Aead();

  Future<KeyPair> generateKeyPair() => _x25519.newKeyPair();

  /// Derive a symmetric key via X25519 + HKDF.
  Future<SecretKey> deriveSharedKey({
    required SimpleKeyPair myKeyPair,
    required SimplePublicKey peerPublicKey,
    List<int> salt = const [],
    List<int> info = const [69, 50, 50, 69], // "E2E"
  }) async {
    final shared = await _x25519.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: peerPublicKey,
    );
    final derived = await _hkdf.deriveKey(
      secretKey: shared,
      outputLength: 32,
      nonce: salt,
      info: info,
    );
    return derived;
  }

  /// Encrypts plaintext with associated data.
  Future<Uint8List> encrypt({
    required SecretKey key,
    required List<int> nonce, // 12-bytes recommended
    required List<int> plaintext,
    List<int> aad = const [],
  }) async {
    final res = await _aead.encrypt(plaintext, secretKey: key, nonce: nonce, aad: aad);
    return Uint8List.fromList(res.concatenation());
  }

  Future<Uint8List> decrypt({
    required SecretKey key,
    required List<int> nonce,
    required List<int> ciphertext,
    List<int> aad = const [],
  }) async {
    final secretBox = SecretBox.fromConcatenation(ciphertext, nonceLength: 12, macLength: 16);
    final res = await _aead.decrypt(secretBox, secretKey: key, aad: aad);
    return Uint8List.fromList(res);
  }
}


