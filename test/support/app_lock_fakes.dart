import 'package:beholder_mobile/core/security/app_lock_store.dart';
import 'package:beholder_mobile/core/security/pin_hasher.dart';
import 'package:beholder_mobile/core/security/platform_security.dart';

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class FakePlatformSecurity extends PlatformSecurity {
  FakePlatformSecurity({this.available = false});

  bool available;
  bool authenticateResult = true;
  int authenticateCalls = 0;
  bool? secureScreen;

  @override
  Future<bool> canAuthenticate() async => available;

  @override
  Future<bool> authenticate({String reason = 'Разблокируйте Beholder'}) async {
    authenticateCalls++;
    return authenticateResult;
  }

  @override
  Future<void> setSecureScreen(bool enabled) async {
    secureScreen = enabled;
  }
}

AppLockStore testAppLockStore({int iterations = 1000}) {
  return AppLockStore(
    InMemoryKeyValueStore(),
    hasher: PinHasher(iterations: iterations),
  );
}
