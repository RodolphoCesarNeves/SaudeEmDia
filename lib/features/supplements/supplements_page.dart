import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Educational supplement guide. It never prescribes a product or dose.
class SupplementsPage extends StatefulWidget {
  const SupplementsPage({super.key});
  @override
  State<SupplementsPage> createState() => _SupplementsPageState();
}

class _SupplementsPageState extends State<SupplementsPage> {
  static const _key = 'supplement_profile_v1';
  String activity = 'Sedentário';
  String frequency = 'Não pratico';
  String goal = 'Saúde geral e disposição';
  String diet = 'Variada';
  bool pregnancy = false;
  bool chronicCondition = false;
  bool usesMedication = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final data = Map<String, dynamic>.from(jsonDecode(raw));
        activity = data['activity'] as String? ?? activity;
        frequency = data['frequency'] as String? ?? frequency;
        goal = data['goal'] as String? ?? goal;
        diet = data['diet'] as String? ?? diet;
        pregnancy = data['pregnancy'] as bool? ?? false;
        chronicCondition = data['chronicCondition'] as bool? ?? false;
        usesMedication = data['usesMedication'] as bool? ?? false;
      } catch (_) {}
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({
      'activity': activity, 'frequency': frequency, 'goal': goal, 'diet': diet,
      'pregnancy': pregnancy, 'chronicCondition': chronicCondition,
      'usesMedication': usesMedication,
    }));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil de suplementação salvo neste aparelho.')),
      );
      setState(() {});
    }
  }

  List<String> get topics {
    final values = <String>[
      'Vitamina D e cálcio: avaliar ingestão, exposição solar, saúde óssea e fatores de risco.',
      'Vitamina B12: considerar avaliação especialmente em dietas veganas/vegetarianas restritas, idosos ou situações de má absorção.',
      'Ferro e ferritina: avaliar apenas quando houver indicação clínica ou risco de deficiência.',
      'Magnésio: revisar alimentação e possíveis fatores clínicos; suplementação não é necessária para todas as pessoas.',
      'Ômega 3: priorizar fontes alimentares; discutir suplementação quando consumo de peixe é baixo ou houver indicação.',
    ];
    if (activity != 'Sedentário') {
      values.add('Proteína: conferir primeiro a ingestão diária na alimentação e a adequação ao treino com nutricionista.');
      values.add('Creatina: pode ser discutida para alguns adultos que treinam força, após avaliação de contraindicações e função renal.');
    }
    if (goal == 'Saúde mental, foco e memória') {
      values.add('B12, folato, ferro e vitamina D: investigar deficiência quando sintomas ou fatores de risco justificarem; não são estimulantes cognitivos.');
    }
    if (goal == 'Saúde óssea e articulações') {
      values.add('Cálcio e vitamina D: avaliar dieta, exames e risco ósseo antes de suplementar.');
    }
    if (diet != 'Variada') {
      values.add('Revisar possíveis lacunas nutricionais associadas ao padrão alimentar com nutricionista.');
    }
    return values;
  }

  Widget _choice(String label, String value, List<String> options, ValueChanged<String> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: options.map((v) => DropdownMenuItem(value: v, child: Text(v, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (v) { if (v != null) setState(() => onChanged(v)); },
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Vitaminas e suplementação')),
    body: loading
      ? const Center(child: CircularProgressIndicator())
      : ListView(padding: const EdgeInsets.all(16), children: [
        Text('Perfil e objetivos', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        const Text('Responda sobre sua rotina para organizar assuntos que podem ser discutidos com médico ou nutricionista. O guia não indica que você precise tomar suplementos.', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 16),
        _choice('Nível de atividade física', activity, ['Sedentário','Ativo','Atleta'], (v) => activity = v),
        _choice('Frequência de exercícios', frequency, ['Não pratico','1–2 vezes por semana','3–4 vezes por semana','5 ou mais vezes por semana'], (v) => frequency = v),
        _choice('Principal objetivo', goal, ['Saúde geral e disposição','Ganho de massa muscular','Desempenho e recuperação','Saúde mental, foco e memória','Imunidade','Saúde óssea e articulações','Controle metabólico'], (v) => goal = v),
        _choice('Padrão alimentar', diet, ['Variada','Vegetariana','Vegana','Pouco consumo de peixe','Restritiva ou com baixa variedade'], (v) => diet = v),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Gestação ou amamentação'), value: pregnancy, onChanged: (v) => setState(() => pregnancy = v)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Tenho doença crônica ou alteração renal/hepática'), value: chronicCondition, onChanged: (v) => setState(() => chronicCondition = v)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Uso medicamentos continuamente'), value: usesMedication, onChanged: (v) => setState(() => usesMedication = v)),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('Salvar perfil'))),
        const SizedBox(height: 20),
        Text('Pontos para avaliar conforme seu perfil', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...topics.map((item) => Card(child: ListTile(leading: const Icon(Icons.info_outline, color: Colors.teal), title: Text(item)))),
        const SizedBox(height: 12),
        Card(color: Theme.of(context).colorScheme.errorContainer, child: const Padding(
          padding: EdgeInsets.all(14),
          child: Text('Segurança: não comece, suspenda ou combine suplementos por conta própria. Doses elevadas podem causar toxicidade e interações. Gestantes, pessoas com doenças crônicas, alterações renais/hepáticas ou que usam medicamentos devem receber orientação individual. Exames e alimentação devem orientar a decisão.'),
        )),
        const SizedBox(height: 8),
        const Text('O quadro de referência enviado é uma referência educativa, não uma prescrição. As necessidades variam com idade, alimentação, exames, doenças, medicamentos e orientação profissional.', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
      ]),
  );
}
