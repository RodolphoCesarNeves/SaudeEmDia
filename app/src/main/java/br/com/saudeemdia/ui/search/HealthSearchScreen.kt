package br.com.saudeemdia.ui.search

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HealthSearchScreen() {
    var term by remember { mutableStateOf("") }
    var uf by remember { mutableStateOf("PB") }
    var city by remember { mutableStateOf("Sumé") }
    var kind by remember { mutableStateOf("Todos") }

    Scaffold(topBar = { TopAppBar(title = { Text("Encontrar atendimento") }) }) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            OutlinedTextField(
                value = term,
                onValueChange = { term = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("Nome do médico ou estabelecimento") },
                singleLine = true
            )
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                AssistChip(onClick = { uf = "PB" }, label = { Text("UF: $uf") })
                AssistChip(onClick = { city = "Sumé" }, label = { Text("Cidade: $city") })
            }
            Text("Especialidade médica")
            Text("Operadora / plano de saúde")
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("Estabelecimentos", "Profissionais", "Todos").forEach {
                    FilterChip(selected = kind == it, onClick = { kind = it }, label = { Text(it) })
                }
            }
            Text("A base CNES identifica cadastros; não confirma aceitação de convênio ou disponibilidade de agenda.")
            Text("A integração de resultados e filtros dinâmicos está em implantação.")
        }
    }
}
