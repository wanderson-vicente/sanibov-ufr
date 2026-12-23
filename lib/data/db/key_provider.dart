import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants.dart';

class SecureKeyStorageException implements Exception {
  const SecureKeyStorageException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class KeyProvider {
  Future<String> getOrCreateDatabaseKey();
}

/// Uses Android Keystore / iOS Keychain via `flutter_secure_storage`.
/// Never hardcodes encryption keys and never silently resets/overwrites keys
/// if a storage error occurs.
class SecureStorageKeyProvider implements KeyProvider {
  SecureStorageKeyProvider({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: false),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String> getOrCreateDatabaseKey() async {
    String? existing;
    try {
      existing = await _storage.read(key: AppConstants.dbKeyStorageKey);
    } on PlatformException {
      throw const SecureKeyStorageException(
        'Não foi possível acessar o cofre seguro do aparelho para abrir o '
        'banco de dados criptografado. Nenhum dado foi apagado. Reinicie o '
        'aparelho ou verifique o bloqueio de tela e tente novamente.',
      );
    } catch (_) {
      throw const SecureKeyStorageException(
        'Falha ao ler a chave de criptografia local. Nenhum dado foi apagado.',
      );
    }

    if (existing != null && existing.length >= 64) {
      return existing;
    }

    if (existing != null && existing.isNotEmpty) {
      throw const SecureKeyStorageException(
        'A chave de criptografia armazenada parece corrompida. Nenhum dado '
        'foi apagado para evitar perda permanente.',
      );
    }

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final key =
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    try {
      await _storage.write(key: AppConstants.dbKeyStorageKey, value: key);
    } catch (_) {
      throw const SecureKeyStorageException(
        'Não foi possível salvar a chave segura no aparelho. Verifique o '
        'armazenamento e tente novamente.',
      );
    }
    return key;
  }
}
