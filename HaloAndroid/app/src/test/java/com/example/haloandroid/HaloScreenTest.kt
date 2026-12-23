package com.example.haloandroid

import org.junit.Assert.assertEquals
import org.junit.Test

class HaloScreenTest {

    @Test
    fun hitunganText_memuatAngka() {
        assertEquals("Tombol ditekan 0 kali", hitunganText(0))
        assertEquals("Tombol ditekan 7 kali", hitunganText(7))
    }
}
