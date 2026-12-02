package com.mishkat_almasabih.app

import android.content.Intent
import android.os.Bundle
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference

// AudioServiceActivity shares its engine with the service that plays the
// Quran recitation, so Dart keeps running it with the activity gone.
class MainActivity : AudioServiceActivity() {
    companion object {
        // That engine outlives the activity while a recitation plays, and
        // its Dart asks for the tap that launched the app only once: an
        // activity started on it again sends a tap straight away.
        private var engineThatTookLaunch: WeakReference<FlutterEngine>? = null

        /** What the screen a widget tap opens needs, such as the ayah. */
        const val EXTRA_WIDGET_PAYLOAD = "widget_payload"
    }

    private val CHANNEL = "com.mishkat_almasabih.app/widget"
    private val PRAYER_CHANNEL = "com.mishkat_almasabih.app/prayer_notifications"
    private var methodChannel: MethodChannel? = null

    // A widget tap that started the app comes before Dart runs, when a
    // message sent to it would be dropped, so it waits here for Dart to
    // collect it: the screen to open (see WidgetScreens) and its payload.
    private var launchWidgetTap: Map<String, String?>? = null

    // Recreated by the system rather than started; set before the engine is
    // configured, which happens within onCreate.
    private var restored = false

    override fun onCreate(savedInstanceState: Bundle?) {
        restored = savedInstanceState != null
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Create the prayer notification channel as early as possible so it
        // exists before any alarm fires, even on a fresh install or after a reboot.
        PrayerNotificationScheduler.ensureNotificationChannel(applicationContext)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeLaunchWidgetTap" -> {
                        engineThatTookLaunch = WeakReference(flutterEngine)
                        result.success(launchWidgetTap)
                        launchWidgetTap = null
                    }

                    else -> result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PRAYER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedulePrayerNotifications" -> {
                        val payload = call.arguments as? String
                        if (payload.isNullOrBlank()) {
                            result.error(
                                "invalid_arguments",
                                "Missing prayer schedule payload",
                                null,
                            )
                            return@setMethodCallHandler
                        }

                        val scheduledCount = PrayerNotificationScheduler.schedulePrayerNotifications(
                            applicationContext,
                            payload,
                        )
                        if (scheduledCount > 0) {
                            result.success(scheduledCount)
                        } else {
                            result.error(
                                "schedule_failed",
                                "No future prayer notification could be scheduled",
                                null,
                            )
                        }
                    }

                    "cancelPrayerNotifications" -> {
                        PrayerNotificationScheduler.cancelPrayerNotifications(applicationContext)
                        result.success(true)
                    }

                    "hasExactAlarmPermission" -> {
                        result.success(
                            PrayerNotificationScheduler.hasExactAlarmPermission(applicationContext),
                        )
                    }

                    "arePrayerNotificationsEnabled" -> {
                        result.success(
                            PrayerNotificationScheduler.arePrayerNotificationsEnabled(
                                applicationContext,
                            ),
                        )
                    }

                    "openPrayerNotificationSettings" -> {
                        try {
                            PrayerNotificationScheduler.openPrayerNotificationSettings(
                                applicationContext,
                            )
                            result.success(true)
                        } catch (exception: Exception) {
                            result.error(
                                "settings_unavailable",
                                "Unable to open prayer notification settings",
                                exception.message,
                            )
                        }
                    }

                    "requestExactAlarmPermission" -> {
                        if (PrayerNotificationScheduler.hasExactAlarmPermission(applicationContext)) {
                            result.success(true)
                        } else {
                            startActivity(
                                PrayerNotificationScheduler.buildExactAlarmPermissionIntent(
                                    applicationContext,
                                ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) },
                            )
                            result.success(false)
                        }
                    }

                    "hasIgnoreBatteryOptimizations" -> {
                        result.success(
                            PrayerNotificationScheduler.isIgnoringBatteryOptimizations(applicationContext),
                        )
                    }

                    "openBatteryOptimizationSettings" -> {
                        if (PrayerNotificationScheduler.isIgnoringBatteryOptimizations(applicationContext)) {
                            result.success(true)
                        } else {
                            result.success(
                                PrayerNotificationScheduler.openBatteryOptimizationSettings(applicationContext),
                            )
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        // Handle the initial intent when app is launched from widget. An
        // activity the system recreated over an engine that kept running
        // carries the intent that engine already handled: not handled again.
        val dartRunning = engineThatTookLaunch?.get() === flutterEngine
        if (!(restored && dartRunning)) handleIntent(intent, isLaunch = !dartRunning)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent, isLaunch = false)
    }

    /**
     * Passes a home screen widget's tap on to Dart, which opens its screen.
     * Link intents (mishkat:// and https) are delivered by the app_links
     * plugin; forwarding them here too would open them twice.
     */
    private fun handleIntent(intent: Intent?, isLaunch: Boolean) {
        if (intent == null || !intent.getBooleanExtra("from_widget", false)) return
        val screen = intent.getStringExtra("open_screen") ?: return

        // Reopened from Recents, Android replays the intent the task was
        // started with; that is not a new tap.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return

        val tap = mapOf(
            "screen" to screen,
            // The "آية اليوم" widget passes its ayah under an extra of its own.
            "payload" to (
                intent.getStringExtra(EXTRA_WIDGET_PAYLOAD)
                    ?: intent.getStringExtra(DailyAyahWidgetProvider.EXTRA_PAYLOAD)
                ),
        )
        if (isLaunch) {
            launchWidgetTap = tap
        } else {
            methodChannel?.invokeMethod("openWidgetScreen", tap)
        }
    }
}
