package br.com.saudeemdia.ui.search

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import br.com.saudeemdia.data.local.ProviderEntity
import br.com.saudeemdia.domain.MedicalCatalog

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HealthSearchScreen(viewModel: ProviderDirectoryViewModel = hiltViewModel()) {
    val providers by viewModel.providers.collectAsState()
    var term by remember { mutableStateOf("") }
    var showRegistration by remember { mutableStateOf(false) }

    Scaffold(topBar = { TopAppBar(title = { Text("Rede de atendimento") }) }) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            OutlinedTextField(
                value = term,
                onValueChange = { term = it; viewModel.updateQuery(it) },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("Buscar profissional ou estabelecimento") },
                singleLine = true
            )
            AssistChip(onClick = {}, label = { Text("Sumé • PB") })
            Button(onClick = { showRegistration = true }, modifier = Modifier.fillMaxWidth()) {
                Text("Cadastrar profissional ou estabelecimento")
            }
            Text("Cadastros: " + providers.size, style = MaterialTheme.typography.titleSmall)
            if (providers.isEmpty()) {
                Text("Nenhum cadastro encontrado. Você pode adicionar profissionais e clínicas manualmente.")
            } else {
                LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(providers, key = { it.id }) { provider -> ProviderCard(provider) }
                }
            }
            Text(
                "Os dados cadastrados manualmente são locais e não representam validação do CNES nem confirmação de credenciamento.",
                style = MaterialTheme.typography.bodySmall
            )
        }
    }
    if (showRegistration) {
        ProviderRegistrationDialog(
            onDismiss = { showRegistration = false },
            onSave = { name, kind, specialty, address, phone, operators ->
                viewModel.register(name, kind, specialty, address, phone, operators)
                showRegistration = false
            }
        )
    }
}

@Composable
private fun ProviderCard(provider: ProviderEntity) {
    ElevatedCard(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(provider.name, style = MaterialTheme.typography.titleMedium)
            Text(if (provider.kind == "PROFISSIONAL") "Profissional de saúde" else "Estabelecimento")
            if (provider.specialties.isNotBlank()) Text("Especialidade: " + provider.specialties)
            if (provider.address.isNotBlank()) Text(provider.address)
            if (!provider.phone.isNullOrBlank()) Text("Telefone: " + provider.phone)
            if (provider.operatorCodes.isNotBlank()) {
                Text("Convênios informados: " + provider.operatorCodes.replace("|", ", "))
            }
            Text("Origem: " + if (provider.source == "CNES") "CNES" else "Cadastro manual",
                style = MaterialTheme.typography.labelSmall)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ProviderRegistrationDialog(
    onDismiss: () -> Unit,
    onSave: (String, String, String, String, String, String) -> Unit
) {
    var name by remember { mutableStateOf("") }
    var kind by remember { mutableStateOf("PROFISSIONAL") }
    var specialty by remember { mutableStateOf(MedicalCatalog.specialties.first()) }
    var address by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var operators by remember { mutableStateOf("") }
    var specialtyExpanded by remember { mutableStateOf(false) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Novo cadastro") },
        text = {
            Column(
                Modifier.heightIn(max = 520.dp).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(name, { name = it }, label = { Text("Nome *") }, singleLine = true)
                Text("Tipo")
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    FilterChip(selected = kind == "PROFISSIONAL", onClick = { kind = "PROFISSIONAL" }, label = { Text("Profissional") })
                    FilterChip(selected = kind == "ESTABELECIMENTO", onClick = { kind = "ESTABELECIMENTO" }, label = { Text("Clínica / unidade") })
                }
                ExposedDropdownMenuBox(expanded = specialtyExpanded, onExpandedChange = { specialtyExpanded = it }) {
                    OutlinedTextField(
                        value = specialty,
                        onValueChange = {},
                        readOnly = true,
                        label = { Text("Especialidade") },
                        trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = specialtyExpanded) },
                        modifier = Modifier.menuAnchor().fillMaxWidth()
                    )
                    ExposedDropdownMenu(expanded = specialtyExpanded, onDismissRequest = { specialtyExpanded = false }) {
                        MedicalCatalog.specialties.forEach { item ->
                            DropdownMenuItem(text = { Text(item) }, onClick = { specialty = item; specialtyExpanded = false })
                        }
                    }
                }
                OutlinedTextField(address, { address = it }, label = { Text("Endereço em Sumé (PB)") })
                OutlinedTextField(phone, { phone = it }, label = { Text("Telefone") }, singleLine = true)
                OutlinedTextField(
                    operators, { operators = it },
                    label = { Text("Convênios informados (separados por vírgula)") },
                    supportingText = { Text("Informe apenas os convênios que o estabelecimento declarou aceitar.") }
                )
            }
        },
        confirmButton = {
            TextButton(onClick = { onSave(name, kind, specialty, address, phone, operators) }, enabled = name.isNotBlank()) {
                Text("Salvar")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancelar") } }
    )
}
