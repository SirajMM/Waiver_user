package com.waiver.client

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * MethodChannel `com.waiver.client/dynamic_icon`: switches the launcher icon by
 * enabling one activity-alias (see AndroidManifest.xml).
 *
 * PackageManager calls are binder IPC, so they run on a background thread and the
 * result is posted back on the main thread.
 */
class DynamicIconHandler(context: Context) : MethodChannel.MethodCallHandler {
    private val appContext = context.applicationContext
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val switcher = LauncherAliasSwitcher(PackageManagerStates(appContext), ALIASES)

    /** Registers this handler on [messenger]. */
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    /** Stops the worker thread. Call when the engine is detached. */
    fun dispose() = executor.shutdown()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getSupportedIcons" -> run(result) { switcher.supportedIcons() }
            "getCurrentAppIcon" -> run(result) { switcher.currentIcon() }
            "restoreDefaultIcon" -> run(result) { switcher.switchTo(LauncherAliasSwitcher.DEFAULT_ID); null }
            "changeAppIcon" -> {
                val id = call.argument<String>("iconId")
                if (id.isNullOrBlank() || id.length > 64) {
                    result.error("INVALID_ARGUMENT", "iconId missing or too long", null)
                    return
                }
                run(result) { switcher.switchTo(id); null }
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, block: () -> Any?) {
        try {
            executor.execute {
                try {
                    val value = block()
                    main.post { result.success(value) }
                } catch (e: LauncherAliasSwitcher.UnknownIconException) {
                    main.post { result.error("UNSUPPORTED_ICON", e.message, null) }
                } catch (e: Exception) {
                    Log.w(TAG, "icon operation failed", e)
                    main.post { result.error("NATIVE_FAILURE", e.javaClass.simpleName, null) }
                }
            }
        } catch (e: Exception) {
            // Executor already shut down (engine detached).
            result.error("NATIVE_FAILURE", "handler disposed", null)
        }
    }

    private class PackageManagerStates(private val context: Context) : LauncherAliasSwitcher.ComponentStates {
        private val pm = context.packageManager

        override fun isEnabled(className: String): Boolean {
            val component = ComponentName(context, className)
            return when (pm.getComponentEnabledSetting(component)) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
                PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> manifestEnabled(component)
                else -> false
            }
        }

        override fun setEnabled(className: String, enabled: Boolean) {
            val state = if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            pm.setComponentEnabledSetting(ComponentName(context, className), state, PackageManager.DONT_KILL_APP)
        }

        @Suppress("DEPRECATION")
        private fun manifestEnabled(component: ComponentName): Boolean =
            pm.getActivityInfo(component, PackageManager.MATCH_DISABLED_COMPONENTS).enabled
    }

    companion object {
        private const val TAG = "AppIcon"
        const val CHANNEL = "com.waiver.client/dynamic_icon"

        // Manifest ".Launcher…" names resolve against the namespace (MainActivity's
        // package), not the applicationId, so derive from the class, not packageName.
        private val NS = MainActivity::class.java.name.substringBeforeLast('.')

        /** Logical id -> alias. Keep in sync with AndroidManifest.xml and app_icon_registry.dart. */
        val ALIASES: Map<String, String> = linkedMapOf(
            LauncherAliasSwitcher.DEFAULT_ID to "$NS.LauncherDefault",
            "christmas" to "$NS.LauncherChristmas",
            "new_year_eve" to "$NS.LauncherNewYearEve",
            "new_year" to "$NS.LauncherNewYear",
        )
    }
}
