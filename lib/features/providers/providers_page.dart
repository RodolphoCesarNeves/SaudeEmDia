import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/health_provider.dart';
import '../../services/cnes_service.dart';

class ProvidersPage extends StatefulWidget {
  const ProvidersPage({super.key});
  @override State<ProvidersPage> createState() => _ProvidersPageState();
}
class _ProvidersPageState extends State<ProvidersPage> {
  final city = TextEditingController(text: 'Sumé');
  final uf = TextEditingController(text: 'PB');
  final term = TextEditingController();
  String plan = 'Todos';
  bool loading = false;
  String? error;
  List<HealthProvider> results = [];
  Future<void> search() async {
    setState(() { loading = true; error = null; });
    try { results = await CnesService().search(city: city.text.trim(), uf: uf.text.trim(), term: term.text.trim()); }
    catch (_) { error = 'Não foi possível consultar o CNES. Tente novamente mais tarde.'; }
    if (mounted) setState(() => loading = false);
  }
  Future<void> call(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isNotEmpty) await launchUrl(Uri.parse('tel:$digits'));
  }
  @override void dispose() { city.dispose(); uf.dispose(); term.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(20,20,20,24), children: [
    Text('Encontrar atendimento', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 6), const Text('Pesquise estabelecimentos cadastrados na base pública de saúde.', style: TextStyle(color: Colors.blueGrey)),
    const SizedBox(height: 18),
    TextField(controller: term, decoration: const InputDecoration(labelText: 'Nome do local ou especialidade', prefixIcon: Icon(Icons.search_rounded))),
    const SizedBox(height: 10),
    Row(children: [Expanded(child: TextField(controller: city, decoration: const InputDecoration(labelText: 'Cidade'))), const SizedBox(width: 10), SizedBox(width: 82, child: TextField(controller: uf, maxLength: 2, decoration: const InputDecoration(labelText: 'UF', counterText: '')))]),
    const SizedBox(height: 10),
    DropdownButtonFormField<String>(value: plan, decoration: const InputDecoration(labelText: 'Plano de saúde'), items: ['Todos','Bradesco Saúde','Unimed','Amil','SulAmérica','Hapvida','Particular'].map((p)=>DropdownMenuItem(value:p,child:Text(p))).toList(), onChanged:(v)=>setState(()=>plan=v ?? 'Todos')),
    const SizedBox(height: 12), SizedBox(height: 50, child: FilledButton.icon(onPressed: loading ? null : search, icon: const Icon(Icons.travel_explore_rounded), label: const Text('Pesquisar estabelecimentos'))),
    const SizedBox(height: 12),
    const _Notice(),
    if (loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
    if (error != null) Padding(padding: const EdgeInsets.all(12), child: Text(error!, style: const TextStyle(color: Colors.red))),
    ...results.map((p) => Padding(padding: const EdgeInsets.only(top: 10), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 6), Text('${p.address}\n${p.city} - ${p.uf}', style: const TextStyle(color: Colors.blueGrey)),
      const SizedBox(height: 8), Text('Convênio: não confirmado', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w600)),
      if (p.phone.isNotEmpty) Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed:()=>call(p.phone), icon: const Icon(Icons.phone), label: Text(p.phone))),
      const Text('Fonte: CNES / Ministério da Saúde', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
    ])))),
  ]);
}
class _Notice extends StatelessWidget {
  const _Notice();
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFFE8F3F3), borderRadius: BorderRadius.circular(14)), child: const Text('Atenção: o CNES informa estabelecimentos e dados cadastrais; não confirma aceitação de convênios nem disponibilidade. Essa confirmação será integrada separadamente.', style: TextStyle(fontSize: 12)));
}
