import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_lock_controller.dart';
import '../../app/providers.dart';
import 'lock_screen.dart';

/// Wraps the whole navigator so the lock screen covers every route.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(appLockControllerProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      lock.onBackground();
    } else if (state == AppLifecycleState.resumed) {
      unawaited(lock.refreshBiometricAvailability());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppLockState>(appLockControllerProvider, (previous, next) {
      if (previous?.locked == next.locked) return;
      final connection = ref.read(connectionControllerProvider.notifier);
      if (next.locked) {
        connection.pause();
      } else {
        connection.resume();
      }
    });

    final lock = ref.watch(appLockControllerProvider);
    if (!lock.initialized) {
      return const _AppLockSplash();
    }
    if (lock.locked) {
      return const LockScreen();
    }
    return widget.child;
  }
}

class _AppLockSplash extends StatelessWidget {
  const _AppLockSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
