import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStore {
  Future<void> save(String serverId, String token);

  Future<String?> read(String serverId);

  Future<void> delete(String serverId);
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  String _key(String serverId) => 'beholder.token.$serverId';

  @override
  Future<void> save(String serverId, String token) {
    return _storage.write(key: _key(serverId), value: token);
  }

  @override
  Future<String?> read(String serverId) {
    return _storage.read(key: _key(serverId));
  }

  @override
  Future<void> delete(String serverId) {
    return _storage.delete(key: _key(serverId));
  }
}
