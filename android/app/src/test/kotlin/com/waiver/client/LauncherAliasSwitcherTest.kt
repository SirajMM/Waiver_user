package com.waiver.client

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test

class LauncherAliasSwitcherTest {
    private val aliases = linkedMapOf(
        "default" to "A.Default",
        "christmas" to "A.Christmas",
        "new_year" to "A.NewYear",
    )

    /** In-memory component states; records every write and can fail on demand. */
    private class FakeStates(initial: Map<String, Boolean>) : LauncherAliasSwitcher.ComponentStates {
        val enabled = initial.toMutableMap()
        val writes = mutableListOf<Pair<String, Boolean>>()
        var failOn: String? = null

        override fun isEnabled(className: String) = enabled[className] ?: false

        override fun setEnabled(className: String, enabled: Boolean) {
            if (className == failOn) throw RuntimeException("boom")
            writes += className to enabled
            this.enabled[className] = enabled
            // Invariant from the CR: never zero launcher entries.
            assertTrue("no launcher alias enabled", this.enabled.values.any { it })
        }
    }

    private lateinit var states: FakeStates
    private lateinit var switcher: LauncherAliasSwitcher

    @Before
    fun setUp() {
        states = FakeStates(mapOf("A.Default" to true, "A.Christmas" to false, "A.NewYear" to false))
        switcher = LauncherAliasSwitcher(states, aliases)
    }

    @Test
    fun `APPICON-K01 current icon is the single enabled alias`() {
        assertEquals("default", switcher.currentIcon())
    }

    @Test
    fun `APPICON-K02 switch enables target before disabling others`() {
        switcher.switchTo("christmas")
        assertEquals(listOf("A.Christmas" to true, "A.Default" to false), states.writes)
        assertEquals("christmas", switcher.currentIcon())
    }

    @Test
    fun `APPICON-K03 switching to the current icon writes nothing`() {
        switcher.switchTo("default")
        assertTrue(states.writes.isEmpty())
    }

    @Test
    fun `APPICON-K04 unknown id throws and changes nothing`() {
        try {
            switcher.switchTo("easter")
            fail("expected UnknownIconException")
        } catch (e: LauncherAliasSwitcher.UnknownIconException) {
            assertTrue(states.writes.isEmpty())
        }
    }

    @Test
    fun `APPICON-K05 several enabled reports mixed and switch repairs it`() {
        states.enabled["A.NewYear"] = true
        assertEquals(LauncherAliasSwitcher.STATE_MIXED, switcher.currentIcon())
        switcher.switchTo("new_year")
        assertEquals("new_year", switcher.currentIcon())
    }

    @Test
    fun `APPICON-K06 failure to enable target leaves old icon in place`() {
        states.failOn = "A.Christmas"
        try {
            switcher.switchTo("christmas")
            fail("expected exception")
        } catch (e: RuntimeException) {
            assertEquals("default", switcher.currentIcon())
        }
    }

    @Test
    fun `APPICON-K07 failure to disable one alias still disables the rest`() {
        states.enabled["A.NewYear"] = true
        states.failOn = "A.Default"
        try {
            switcher.switchTo("christmas")
            fail("expected exception")
        } catch (e: RuntimeException) {
            assertEquals(false, states.enabled["A.NewYear"])
            assertEquals(true, states.enabled["A.Christmas"])
        }
    }

    @Test
    fun `APPICON-K08 supported icons lists every alias id`() {
        assertEquals(listOf("default", "christmas", "new_year"), switcher.supportedIcons())
    }

    @Test(expected = IllegalArgumentException::class)
    fun `APPICON-K09 aliases without default are rejected`() {
        LauncherAliasSwitcher(states, mapOf("christmas" to "A.Christmas"))
    }
}
