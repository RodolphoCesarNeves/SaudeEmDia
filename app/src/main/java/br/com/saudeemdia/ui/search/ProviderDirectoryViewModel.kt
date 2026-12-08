package br.com.saudeemdia.ui.search

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import br.com.saudeemdia.data.local.HealthDao
import br.com.saudeemdia.data.local.ProviderEntity
import dagger.hilt.android.lifecycle.HiltViewModel
import java.text.Normalizer
import java.util.UUID
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

@HiltViewModel
class ProviderDirectoryViewModel @Inject constructor(private val dao: HealthDao) : ViewModel() {
    private val query = MutableStateFlow("")
    val providers: StateFlow<List<ProviderEntity>> = query.debounce(250)
        .combine(dao.search(null, null, null, null, null, 500, 0)) { term, rows ->
            val normalized = normalize(term)
            if (normalized.isBlank()) rows else rows.filter { normalize(it.name).contains(normalized) }
        }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    fun updateQuery(value: String) { query.value = value }

    fun register(name: String, kind: String, specialty: String, address: String, phone: String, operatorNames: String) {
        val cleanName = name.trim()
        if (cleanName.isEmpty()) return
        viewModelScope.launch {
            dao.saveProviders(listOf(ProviderEntity(
                id = "MANUAL:" + UUID.randomUUID().toString(),
                cnes = null, cnpj = null, name = cleanName, normalizedName = normalize(cleanName),
                kind = kind, uf = "PB", municipalityCode = "2516300", address = address.trim(),
                phone = phone.trim().ifBlank { null }, specialties = specialty.trim(),
                operatorCodes = operatorNames.split(",").map(String::trim).filter(String::isNotBlank).joinToString("|"),
                source = "CADASTRO_MANUAL", updatedAt = System.currentTimeMillis()
            )))
        }
    }

    private fun normalize(value: String): String = Normalizer.normalize(value, Normalizer.Form.NFD)
        .replace("\\p{Mn}+".toRegex(), "").lowercase().trim()
}
