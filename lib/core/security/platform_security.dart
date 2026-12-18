import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// Native biometric prompt and screen-protection bridge.
///
/// On desktop platforms the methods are no-ops or report unavailable.
class PlatformSecurity {
  const PlatformSecurity();

  static const _channel = MethodChannel('beholder/security');

  Future<bool> canAuthenticate() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('canAuthenticate') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({String reason = 'Разблокируйте Beholder'}) async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('authenticate', {
            'reason': reason,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setSecureScreen(bool enabled) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>('setSecureScreen', {
        'enabled': enabled,
      });
    } catch (_) {
      // Screen protection is best-effort.
    }
  }
}
