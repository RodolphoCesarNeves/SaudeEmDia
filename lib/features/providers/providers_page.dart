import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/health_provider.dart';
import '../../services/cnes_service.dart';
import '../../services/provider_favorites_store.dart';\nimport '../../services/health_plan_directory.dart';

class ProvidersPage extends StatefulWidget {
  const ProvidersPage({super.key});
  @override
  State<ProvidersPage> createState() => _ProvidersPageState();
}

class _ProvidersPageState extends State<ProvidersPage> {
  final city = TextEditingController(text: 'Sumé');
  final uf = TextEditingController(text: 'PB');
  final term = TextEditingController();\n  final planFilter = TextEditingController();\n  final providerFilter = TextEditingController();\n  final planDirectory = HealthPlanDirectory();\n  final planFilter = TextEditingController();\n  final professionalSearch = TextEditingController();\n  final planDirectory = HealthPlanDirectory();\n  List<Map<String,dynamic>> planEntries=[];\n  bool showProfessionalSearch=false;
  final favoritesStore = ProviderFavoritesStore();
  bool loading = false;
  String? error;
  List<HealthProvider> results = [];
  Set<String> favoriteIds = {};

  Future<void> _loadPlanEntries() async { final loaded=await planDirectory.loadEntries(); if(mounted)setState(()=>planEntries=loaded); }\n\n  Future<void> search() async {
    setState(() {
      loading = true;
      error = null;
    });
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
      if (mounted) {
        setState(() {
          error = 'Não foi possível consultar o CNES. Tente novamente mais tarde.';
        });
      }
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
      SnackBar(
        content: Text(added
            ? 'Adicionado aos favoritos.'
            : 'Removido dos favoritos.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openDirectory(String address) async {
    final uri = Uri.parse(address);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o diretório.')),
      );
    }
  }

  Future<void> call(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isNotEmpty) {
      await launchUrl(Uri.parse('tel:$digits'));
    }
  }

  @override
  void dispose() {
    city.dispose();
    uf.dispose();
    term.dispose();\n    planFilter.dispose();\n    providerFilter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            'Encontrar atendimento',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pesquise unidades cadastradas no CNES por nome, cidade e estado. '
            'Toque na estrela para guardar um estabelecimento nos favoritos.',
            style: TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 18),\n          FutureBuilder<List<Map<String,dynamic>>>(future:planDirectory.loadEntries(),builder:(context,snapshot){final entries=snapshot.data??const <Map<String,dynamic>>[];final query=planFilter.text.trim().toLowerCase();final termQuery=professionalSearch.text.trim().toLowerCase();final filtered=entries.where((entry){final name='\u0024{entry['name']??''}'.toLowerCase();final professional='\u0024{entry['professional']??''}'.toLowerCase();final location='\u0024{entry['location']??''}'.toLowerCase();final plans=(entry['acceptedHealthPlans'] as List? ?? const []).join(' ').toLowerCase();return (query.isEmpty||plans.contains(query))&&(termQuery.isEmpty||name.contains(termQuery)||professional.contains(termQuery)||location.contains(termQuery));}).toList();return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Diretório de planos informados',style:TextStyle(fontWeight:FontWeight.bold)),const Text('Dados cadastrados a partir de informações fornecidas pelo usuário; confirme a cobertura com a operadora e o estabelecimento.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),const SizedBox(height:8),TextField(controller:professionalSearch,decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Profissional, clínica ou local'),onChanged:(_)=>setState((){})),const SizedBox(height:8),TextField(controller:planFilter,decoration:const InputDecoration(prefixIcon:Icon(Icons.health_and_safety_outlined),labelText:'Filtrar por plano aceito'),onChanged:(_)=>setState((){})),const SizedBox(height:8),if(filtered.isEmpty)const Text('Nenhum cadastro local corresponde aos filtros.'),...filtered.map((entry)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.local_hospital_outlined),title:Text('\u0024{entry['professional']?.toString().isNotEmpty==true?entry['professional']:entry['name']}'),subtitle:Text('\u0024{entry['location']}\\nPlanos informados: \u0024{(entry['acceptedHealthPlans'] as List? ?? const []).join(', ')}\\nOrigem: \u0024{entry['source']??'Cadastro local'}'),isThreeLine:true))])));}),
          TextField(
            controller: term,
            decoration: const InputDecoration(
              labelText: 'Nome do estabelecimento',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: city,
                  decoration: const InputDecoration(labelText: 'Cidade'),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 82,
                child: TextField(
                  controller: uf,
                  maxLength: 2,
                  decoration: const InputDecoration(
                    labelText: 'UF',
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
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
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.medical_information_outlined),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pesquisar médicos e profissionais',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Além das unidades do CNES, consulte bases que permitem localizar profissionais pelo nome, município ou especialidade.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openDirectory(
                        'https://degerts.unasus.gov.br/cadastro-nacional-de-especialistas',
                      ),
                      icon: const Icon(Icons.verified_outlined),
                      label: const Text('Cadastro Nacional de Especialistas (MS)'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openDirectory(
                        'https://crmvirtual.cfm.org.br/BR/servico/pesquisa-por-medicos',
                      ),
                      icon: const Icon(Icons.badge_outlined),
                      label: const Text('Validar médico no CFM'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openDirectory('https://td.med.br/'),
                      icon: const Icon(Icons.search),
                      label: const Text('Diretório de profissionais TD.med'),
                    ),
                  ),
                  const Text(
                    'O CFM confirma registro e situação profissional. O CNE reúne dados de especialidades e atuação. O TD.med é um diretório independente baseado em fontes públicas; confirme os dados nas fontes oficiais.',
                    style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),
          ),
          const _Notice(),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            ),
          if (!loading && error == null && results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Informe cidade/UF e, se desejar, parte do nome da unidade. '
                'Nenhum resultado exibido ainda.',
              ),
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    provider.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: isFavorite
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                  onPressed: () => _toggleFavorite(provider),
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_border,
                    color: isFavorite ? Colors.amber.shade700 : Colors.blueGrey,
                    size: 29,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${provider.address}\n${provider.city} - ${provider.uf}',
              style: const TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Text(
              'Convênio: não confirmado',
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (provider.phone.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => call(provider.phone),
                  icon: const Icon(Icons.phone),
                  label: Text(provider.phone),
                ),
              ),
            const Text(
              'Fonte: CNES / Ministério da Saúde',
              style: TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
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
        decoration: BoxDecoration(
          color: const Color(0xFFE8F3F3),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'A pesquisa acima lista estabelecimentos do CNES. Para localizar médicos, '
          'use os diretórios externos desta tela. A presença de um profissional '
          'não confirma agenda, convênio aceito ou disponibilidade; confirme '
          'diretamente com o consultório e a operadora.',
          style: TextStyle(fontSize: 12),
        ),
      );
}
