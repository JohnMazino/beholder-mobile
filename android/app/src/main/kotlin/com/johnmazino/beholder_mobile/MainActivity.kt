package com.johnmazino.beholder_mobile

import android.content.Context
import android.hardware.biometrics.BiometricPrompt
import android.hardware.fingerprint.FingerprintManager
import android.net.wifi.WifiManager
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var multicastLock: WifiManager.MulticastLock? = null
    private var biometricCancel: CancellationSignal? = null
    private var pendingBiometricResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "beholder/multicast",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "acquire" -> {
                    try {
                        val wifi = applicationContext
                            .getSystemService(Context.WIFI_SERVICE) as WifiManager
                        if (multicastLock == null) {
                            multicastLock = wifi
                                .createMulticastLock("beholder-mdns")
                                .apply {
                                    setReferenceCounted(false)
                                    acquire()
                                }
                        }
                        result.success(true)
                    } catch (error: Exception) {
                        result.error("multicast", error.message, null)
                    }
                }
                "release" -> {
                    try {
                        multicastLock?.let {
                            if (it.isHeld) it.release()
                        }
                        multicastLock = null
                        result.success(true)
                    } catch (error: Exception) {
                        result.error("multicast", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "beholder/security",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "canAuthenticate" -> result.success(canAuthenticateFingerprint())
                "authenticate" -> {
                    val reason = call.argument<String>("reason")
                        ?: "Разблокируйте Beholder"
                    authenticateFingerprint(reason, result)
                }
                "setSecureScreen" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    setSecureScreen(enabled)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun fingerprintManager(): FingerprintManager? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        return getSystemService(Context.FINGERPRINT_SERVICE) as? FingerprintManager
    }

    private fun canAuthenticateFingerprint(): Boolean {
        return try {
            val manager = fingerprintManager() ?: return false
            manager.isHardwareDetected && manager.hasEnrolledFingerprints()
        } catch (error: Exception) {
            false
        }
    }

    private fun authenticateFingerprint(
        reason: String,
        result: MethodChannel.Result,
    ) {
        if (pendingBiometricResult != null) {
            result.error("busy", "Biometric prompt is already active", null)
            return
        }
        if (!canAuthenticateFingerprint()) {
            result.success(false)
            return
        }

        pendingBiometricResult = result
        val cancel = CancellationSignal()
        biometricCancel = cancel

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val prompt = BiometricPrompt.Builder(this)
                    .setTitle("Beholder")
                    .setSubtitle(reason)
                    .setNegativeButton("Отмена", mainExecutor) { _, _ ->
                        finishBiometric(false)
                    }
                    .build()
                prompt.authenticate(
                    cancel,
                    mainExecutor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(
                            result: BiometricPrompt.AuthenticationResult,
                        ) {
                            finishBiometric(true)
                        }

                        override fun onAuthenticationError(
                            errorCode: Int,
                            errString: CharSequence,
                        ) {
                            finishBiometric(false)
                        }

                        override fun onAuthenticationFailed() {
                            // The system keeps the prompt open and shows feedback.
                        }
                    },
                )
            } else {
                @Suppress("DEPRECATION")
                val manager = fingerprintManager()
                if (manager == null) {
                    finishBiometric(false)
                    return
                }
                @Suppress("DEPRECATION")
                manager.authenticate(
                    null,
                    cancel,
                    0,
                    object : FingerprintManager.AuthenticationCallback() {
                        @Suppress("DEPRECATION")
                        override fun onAuthenticationSucceeded(
                            result: FingerprintManager.AuthenticationResult?,
                        ) {
                            finishBiometric(true)
                        }

                        @Suppress("DEPRECATION")
                        override fun onAuthenticationError(
                            errorCode: Int,
                            errString: CharSequence?,
                        ) {
                            finishBiometric(false)
                        }

                        @Suppress("DEPRECATION")
                        override fun onAuthenticationFailed() {
                            // Keep listening for another attempt.
                        }
                    },
                    Handler(Looper.getMainLooper()),
                )
            }
        } catch (error: Exception) {
            finishBiometric(false)
        }
    }

    private fun finishBiometric(success: Boolean) {
        val result = pendingBiometricResult ?: return
        pendingBiometricResult = null
        biometricCancel = null
        result.success(success)
    }

    private fun setSecureScreen(enabled: Boolean) {
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun onDestroy() {
        biometricCancel?.cancel()
        biometricCancel = null
        pendingBiometricResult = null
        super.onDestroy()
    }
}
