import 'dart:io';

import 'package:flutter/services.dart';

/// Acquires Android's Wi-Fi multicast lock, which is required to receive
/// mDNS responses on many devices.
///
/// The lock is reference-counted so concurrent discoveries do not release it
/// while another one is still running. On non-Android platforms it is a no-op.
class MulticastLock {
  MulticastLock._();

  static const _channel = MethodChannel('beholder/multicast');
  static int _references = 0;

  static Future<void> acquire() async {
    if (!Platform.isAndroid) return;
    _references++;
    if (_references > 1) return;
    try {
      await _channel.invokeMethod<bool>('acquire');
    } catch (_) {
      // Best-effort: falling back to plain DNS still works for IP hosts.
    }
  }

  static Future<void> release() async {
    if (!Platform.isAndroid) return;
    if (_references == 0) return;
    _references--;
    if (_references > 0) return;
    try {
      await _channel.invokeMethod<bool>('release');
    } catch (_) {
      // Ignore: the OS releases the lock when the process exits.
    }
  }
}
