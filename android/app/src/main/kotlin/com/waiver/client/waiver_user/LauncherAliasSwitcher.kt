package com.waiver.client

/**
 * Reads and changes which launcher activity-alias is enabled.
 *
 * Kept free of Android types so the switching rules are unit-tested on the JVM
 * (LauncherAliasSwitcherTest). [ComponentStates] is the only door to PackageManager.
 */
class LauncherAliasSwitcher(
    private val states: ComponentStates,
    /** Logical icon id -> alias class name. Must contain [DEFAULT_ID]. */
    private val aliases: Map<String, String>,
) {
    /** Access to component enabled state. Implemented over PackageManager in the app. */
    interface ComponentStates {
        /** Whether [className] is enabled now, honouring the manifest default. */
        fun isEnabled(className: String): Boolean

        /** Enables or disables [className] without killing the app. */
        fun setEnabled(className: String, enabled: Boolean)
    }

    /** Thrown for an id this build doesn't bundle. */
    class UnknownIconException(id: String) : IllegalArgumentException("unknown icon: $id")

    init {
        require(aliases.containsKey(DEFAULT_ID)) { "aliases must contain '$DEFAULT_ID'" }
    }

    /** Logical ids bundled in this build. */
    fun supportedIcons(): List<String> = aliases.keys.toList()

    /**
     * Logical id of the single enabled alias. Returns [STATE_MIXED] if zero or several
     * are enabled, so the Dart side sees a mismatch and calls [switchTo], which repairs it.
     */
    fun currentIcon(): String {
        val enabled = aliases.filterValues { states.isEnabled(it) }.keys
        return enabled.singleOrNull() ?: STATE_MIXED
    }

    /**
     * Makes [id] the only enabled alias.
     *
     * The target is enabled first and the others disabled after, so the app always
     * has at least one launcher entry, even if a later call fails. Idempotent.
     */
    fun switchTo(id: String) {
        val target = aliases[id] ?: throw UnknownIconException(id)
        if (!states.isEnabled(target)) states.setEnabled(target, true)
        var firstError: RuntimeException? = null
        for ((_, cls) in aliases) {
            if (cls == target || !states.isEnabled(cls)) continue
            try {
                states.setEnabled(cls, false)
            } catch (e: RuntimeException) {
                // Keep going: disabling the rest still helps. Reported after the loop.
                if (firstError == null) firstError = e
            }
        }
        firstError?.let { throw it }
    }

    companion object {
        /** Logical id of the primary icon. */
        const val DEFAULT_ID = "default"

        /** Returned by [currentIcon] when the alias state is not exactly one enabled. */
        const val STATE_MIXED = "mixed"
    }
}
