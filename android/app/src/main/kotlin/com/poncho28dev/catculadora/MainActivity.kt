package com.poncho28dev.catculadora

import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SCREEN_AWAKE_CHANNEL = "com.poncho28dev.catculadora/screen_awake"
        private const val EXTERNAL_LINK_CHANNEL = "com.poncho28dev.catculadora/external_link"
        private const val SYSTEM_PALETTE_CHANNEL = "com.poncho28dev.catculadora/system_palette"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Habilita Edge-to-Edge desde el arranque nativo en Android.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isNavigationBarContrastEnforced = false
            window.isStatusBarContrastEnforced = false
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SCREEN_AWAKE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method == "setKeepScreenOn") {
                val enabled = call.argument<Boolean>("enabled") ?: false
                runOnUiThread {
                    if (enabled) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EXTERNAL_LINK_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method == "openExternalUrl") {
                val rawUrl = call.argument<String>("url")?.trim()
                val uri = rawUrl?.let { Uri.parse(it) }
                if (uri == null || uri.scheme?.lowercase() != "https") {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                        addCategory(Intent.CATEGORY_BROWSABLE)
                    }
                    startActivity(intent)
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                } catch (_: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SYSTEM_PALETTE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method == "getSystemPalette") {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    try {
                        val palette = mapOf(
                            "accent1" to ContextCompat.getColor(
                                this,
                                android.R.color.system_accent1_500,
                            ),
                            "accent2" to ContextCompat.getColor(
                                this,
                                android.R.color.system_accent2_500,
                            ),
                            "accent3" to ContextCompat.getColor(
                                this,
                                android.R.color.system_accent3_500,
                            ),
                        )
                        result.success(palette)
                    } catch (_: Exception) {
                        result.success(null)
                    }
                } else {
                    result.success(null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
