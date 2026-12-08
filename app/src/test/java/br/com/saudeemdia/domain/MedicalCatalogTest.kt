package br.com.saudeemdia.domain

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MedicalCatalogTest {
    @Test fun specialtiesAreAlphabeticalAndUnique() {
        assertEquals(MedicalCatalog.specialties.distinct().sorted(), MedicalCatalog.specialties)
    }
    @Test fun catalogContainsCoreSpecialties() {
        assertTrue(MedicalCatalog.specialties.contains("Cardiologia"))
        assertTrue(MedicalCatalog.specialties.contains("Urologia"))
        assertTrue(MedicalCatalog.specialties.contains("Ginecologia e Obstetrícia"))
    }
}
