package com.tarkianlabs.divi_launcher

import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Drawable
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {

    private val CHANNEL = "launcher/channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->

                val pm = packageManager

                when (call.method) {

                    "getApps" -> {

                        val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)

                        val list = apps
                            .filter { pm.getLaunchIntentForPackage(it.packageName) != null }
                            .map {

                                val label = pm.getApplicationLabel(it).toString()
                                val pkg = it.packageName

                                mapOf(
                                    "name" to label,
                                    "package" to pkg,
                                    "firstLetter" to label.first().uppercaseChar().toString(),

                                    // 🔥 Intelligence layer hooks
                                    "usage" to 0,
                                    "lastUsed" to 0
                                )
                            }

                        result.success(list)
                    }

                    "launchApp" -> {
                        val pkg = call.argument<String>("package")

                        val intent: Intent? = pm.getLaunchIntentForPackage(pkg!!)
                        if (intent != null) {
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.error("NOT_FOUND", "App not found", null)
                        }
                    }

                    "getIcon" -> {

                        val packageName =
                            call.argument<String>("package")

                        try {

                            val icon =
                                pm.getApplicationIcon(packageName!!)

                            result.success(
                                drawableToByteArray(icon)
                            )

                        } catch (e: Exception) {

                            result.error(
                                "ICON_ERROR",
                                e.message,
                                null
                            )
                        }
                    }                    

                    else -> result.notImplemented()
                }
            }
    }

    private fun drawableToByteArray(drawable: android.graphics.drawable.Drawable): ByteArray {

        val bitmap = if (drawable is BitmapDrawable) {
            drawable.bitmap
        } else {

            val bitmap = Bitmap.createBitmap(
                drawable.intrinsicWidth.coerceAtLeast(1),
                drawable.intrinsicHeight.coerceAtLeast(1),
                Bitmap.Config.ARGB_8888
            )

            val canvas = Canvas(bitmap)

            drawable.setBounds(
                0,
                0,
                canvas.width,
                canvas.height
            )

            drawable.draw(canvas)

            bitmap
        }

        val stream = ByteArrayOutputStream()

        bitmap.compress(
            Bitmap.CompressFormat.PNG,
            100,
            stream
        )

        return stream.toByteArray()
    }    
}