import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/health_provider.dart';
import '../../services/cnes_service.dart';
import '../../services/provider_favorites_store.dart';
import '../../services/health_plan_directory.dart';

class ProvidersPage extends StatefulWidget {
  const ProvidersPage({super.key});
  @override
  State<ProvidersPage> createState() => _ProvidersPageState();
}

class _ProvidersPageState extends State<ProvidersPage> {
  final city = TextEditingController(text: 'Sumé');
  final uf = TextEditingController(text: 'PB');
  final term = TextEditingController();
  final providerFilter = TextEditingController();
  final planFilter = TextEditingController();
  final favoritesStore = ProviderFavoritesStore();
  final planDirectory = HealthPlanDirectory();
  bool loading = false;
  String? error;
  List<HealthProvider> results = [];
  Set<String> favoriteIds = {};
  String selectedPlan = 'Todos os planos';

  Future<void> search() async {
    setState(() { loading = true; error = null; });
    try {
      final found = await CnesService().search(
        city: city.text.trim(),
        uf: uf.text.trim(),
        term: term.text.trim(),
      );
      final saved = await favoritesStore.load();
      if (!mounted) return;
      setState(() {
        results = found;
        favoriteIds = saved.map(favoritesStore.idFor).toSet();
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Não foi possível consultar o CNES. Tente novamente mais tarde.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _toggleFavorite(HealthProvider provider) async {
    final added = await favoritesStore.toggle(provider);
    if (!mounted) return;
    setState(() {
      final id = favoritesStore.idFor(provider);
      if (added) {
        favoriteIds.add(id);
      } else {
        favoriteIds.remove(id);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(added ? 'Adicionado aos favoritos.' : 'Removido dos favoritos.')),
    );
  }

  Future<void> _openDirectory(String address) async {
    final opened = await launchUrl(Uri.parse(address), mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível abrir o diretório.')));
    }
  }

  Future<void> call(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isNotEmpty) await launchUrl(Uri.parse('tel:$digits'));
  }

  @override
  void dispose() {
    city.dispose();
    uf.dispose();
    term.dispose();
    providerFilter.dispose();
    planFilter.dispose();
    super.dispose();
  }

  Widget _localPlanDirectory() => FutureBuilder<List<Map<String, dynamic>>>(
    future: planDirectory.loadEntries(),
    builder: (context, snapshot) {
      final entries = snapshot.data ?? const <Map<String, dynamic>>[];
      final providerQuery = providerFilter.text.trim().toLowerCase();
      final planQuery = selectedPlan == 'Todos os planos' ? '' : selectedPlan.toLowerCase();
      final filtered = entries.where((entry) {
        final name = (entry['name'] ?? '').toString().toLowerCase();
        final professional = (entry['professional'] ?? '').toString().toLowerCase();
        final location = (entry['location'] ?? '').toString().toLowerCase();
        final plans = (entry['acceptedHealthPlans'] as List? ?? const []).join(' ').toLowerCase();
        final matchesProvider = providerQuery.isEmpty ||
            name.contains(providerQuery) ||
            professional.contains(providerQuery) ||
            location.contains(providerQuery);
        final matchesPlan = planQuery.isEmpty || plans.contains(planQuery);
        return matchesProvider && matchesPlan;
      }).toList();

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cadastros alimentados pela Agenda e Prevenção',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const Text(
                'Dados informados pelo usuário. A aceitação precisa ser confirmada com a operadora e o estabelecimento.',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: providerFilter,
                decoration: const InputDecoration(
                  labelText: 'Profissional, clínica ou local',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedPlan,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Plano de saúde aceito',
                  prefixIcon: Icon(Icons.health_and_safety_outlined),
                ),
                items: const [
                  'Todos os planos', 'Unimed', 'Bradesco Saúde', 'SulAmérica',
                  'Amil', 'Hapvida', 'NotreDame Intermédica', 'CASSI',
                  'GEAP', 'Particular / sem convênio',
                ].map((plan) => DropdownMenuItem(value: plan, child: Text(plan))).toList(),
                onChanged: (value) => setState(() => selectedPlan = value ?? 'Todos os planos'),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.manage_search),
                  label: const Text('Buscar nos meus cadastros locais'),
                ),
              ),
              const SizedBox(height: 8),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator(),
              if (filtered.isEmpty && snapshot.connectionState != ConnectionState.waiting)
                const Text('Nenhum cadastro local corresponde aos filtros.'),
              ...filtered.map((entry) {
                final name = (entry['name'] ?? '').toString();
                final professional = (entry['professional'] ?? '').toString();
                final location = (entry['location'] ?? '').toString();
                final plans = (entry['acceptedHealthPlans'] as List? ?? const [])
                    .whereType<String>().join(', ');
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: Text(professional.isEmpty ? name : professional),
                  subtitle: Text('$name • $location\nPlanos informados: $plans'),
                  isThreeLine: true,
                );
              }),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
    children: [
      Text(
        'Encontrar atendimento',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      const Text(
        'Busque nos cadastros locais salvos na Agenda e na Prevenção ou consulte o cadastro externo do CFM. '
        'Toque na estrela para guardar um estabelecimento nos favoritos.',
        style: TextStyle(color: Colors.blueGrey),
      ),
      const SizedBox(height: 18),
      _localPlanDirectory(),
      const SizedBox(height: 12),
      TextField(
        controller: term,
        decoration: const InputDecoration(
          labelText: 'Nome do estabelecimento',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextField(controller: city, decoration: const InputDecoration(labelText: 'Cidade'))),
        const SizedBox(width: 10),
        SizedBox(
          width: 82,
          child: TextField(
            controller: uf,
            maxLength: 2,
            decoration: const InputDecoration(labelText: 'UF', counterText: ''),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 50,
        child: FilledButton.icon(
          onPressed: loading ? null : search,
          icon: const Icon(Icons.travel_explore_rounded),
          label: const Text('Pesquisar estabelecimentos'),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 50,
        child: OutlinedButton.icon(
          onPressed: () => _openDirectory('https://crmvirtual.cfm.org.br/BR/servico/pesquisa-por-medicos'),
          icon: const Icon(Icons.medical_information_outlined),
          label: const Text('Consultar profissionais no site do CFM'),
        ),
      ),
      const SizedBox(height: 12),
      const _Notice(),
      if (loading) const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      if (error != null) Padding(
        padding: const EdgeInsets.all(12),
        child: Text(error!, style: const TextStyle(color: Colors.red)),
      ),
      if (!loading && error == null && results.isEmpty)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Informe cidade/UF e, se desejar, parte do nome da unidade. Nenhum resultado exibido ainda.'),
        ),
      ...results.map(_providerCard),
    ],
  );

  Widget _providerCard(HealthProvider provider) {
    final isFavorite = favoriteIds.contains(favoritesStore.idFor(provider));
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(provider.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              IconButton(
                tooltip: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                onPressed: () => _toggleFavorite(provider),
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? Colors.amber.shade700 : Colors.blueGrey,
                  size: 29,
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Text('${provider.address}\n${provider.city} - ${provider.uf}',
                style: const TextStyle(color: Colors.blueGrey)),
            const SizedBox(height: 8),
            Text('Convênio: não confirmado',
                style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w600)),
            if (provider.phone.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => call(provider.phone),
                  icon: const Icon(Icons.phone),
                  label: Text(provider.phone),
                ),
              ),
            const Text('Fonte: CNES / Ministério da Saúde',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFFE8F3F3), borderRadius: BorderRadius.circular(14)),
    child: const Text(
      'Os registros locais são alimentados pela Agenda e pela Prevenção. A pesquisa de estabelecimentos consulta o CNES; a pesquisa de profissionais abre o serviço público do CFM. Confirme diretamente com o consultório a disponibilidade e a cobertura do plano.',
      style: TextStyle(fontSize: 12),
    ),
  );
}
