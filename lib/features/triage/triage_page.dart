import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/triage/triage_provider.dart';

class TriagePage extends StatefulWidget {
  const TriagePage({super.key});
  @override
  State<TriagePage> createState() => _TriagePageState();
}

class _TriagePageState extends State<TriagePage> {
  final symptoms = TextEditingController();
  final medication = TextEditingController();
  final evolution = TextEditingController();
  final pain = TextEditingController(text: '0');
  final examText = TextEditingController();
  final geminiKeyController = TextEditingController();
  final huggingFaceTokenController = TextEditingController();
  final imagePicker = ImagePicker();
  String examType = 'Outro';
  String? pdfPath;
  String? photoPath;
  String? pdfName;
  bool fever = false;
  bool anonymize = true;
  bool allowExternal = false;
  bool loading = false;
  TriageServiceResult? result;
  String? error;

  static const _urgentSymptoms = [
    'dor no peito',
    'falta de ar intensa',
    'dificuldade para respirar',
    'desmaio',
    'confusão mental',
    'fraqueza de um lado do corpo',
    'sangramento intenso',
    'convulsão',
    'lábios roxos',
  ];

  @override
  void initState() {
    super.initState();
    _loadProviderCredentials();
  }

  Future<void> _loadProviderCredentials() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    geminiKeyController.text = preferences.getString('triage_gemini_api_key') ?? '';
    huggingFaceTokenController.text = preferences.getString('triage_huggingface_token') ?? '';
    setState(() {});
  }

  Future<void> _saveProviderCredentials() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('triage_gemini_api_key', geminiKeyController.text.trim());
    await preferences.setString('triage_huggingface_token', huggingFaceTokenController.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuração dos provedores salva neste aparelho.')),
    );
  }

  @override
  void dispose() {
    symptoms.dispose();
    medication.dispose();
    evolution.dispose();
    pain.dispose();
    examText.dispose();
    geminiKeyController.dispose();
    huggingFaceTokenController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    final selected = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (selected.isEmpty) return;
    setState(() {
      pdfPath = selected.first.path;
      pdfName = selected.first.name;
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final image = await imagePicker.pickImage(
      source: source,
      imageQuality: 78,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image == null) return;
    final directory = await getTemporaryDirectory();
    final destination = File('${directory.path}/triage_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await destination.writeAsBytes(await image.readAsBytes(), flush: true);
    if (!mounted) return;
    setState(() => photoPath = destination.path);
  }

  String _anonymizeText(String value) {
    var result = value;
    result = result.replaceAll(
      RegExp(r'(nome|paciente|titular)\s*[:\-]?\s*[^\r\n]+', caseSensitive: false, multiLine: true),
      r'$1: [REMOVIDO]',
    );
    result = result.replaceAll(
      RegExp(r'(cpf|rg)\s*[:\-]?\s*[0-9.\-/]{5,}', caseSensitive: false),
      r'$1: [REMOVIDO]',
    );
    result = result.replaceAll(
      RegExp(r'\b\d{3}\.\d{3}\.\d{3}-\d{2}\b'),
      '[DOCUMENTO REMOVIDO]',
    );
    result = result.replaceAll(
      RegExp(r'\b\d{2}/\d{2}/\d{4}\b'),
      '[DATA REMOVIDA]',
    );
    result = result.replaceAll(
      RegExp(r'(endereço|endereco|rua|avenida|av\.)\s*[:\-]?\s*[^\r\n]+', caseSensitive: false, multiLine: true),
      '[ENDEREÇO REMOVIDO]',
    );
    return result;
  }

  Future<void> _clearAll() async {
    symptoms.clear();
    medication.clear();
    evolution.clear();
    pain.text = '0';
    examText.clear();
    if (photoPath != null) {
      try { await File(photoPath!).delete(); } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      examType = 'Outro';
      pdfPath = null;
      pdfName = null;
      photoPath = null;
      fever = false;
      anonymize = true;
      allowExternal = false;
      result = null;
      error = null;
      loading = false;
    });
  }

  Future<void> _analyze() async {
    final hasText = symptoms.text.trim().isNotEmpty || examText.text.trim().isNotEmpty || photoPath != null;
    final canUsePhoto = photoPath != null && allowExternal && !anonymize;
    if (!hasText && !canUsePhoto) {
      setState(() => error =
          'Informe sintomas ou texto revisado do laudo. A foto só pode ser enviada após consentimento e desativação da anonimização automática.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
      result = null;
    });

    final preferences = await SharedPreferences.getInstance();
    final geminiKey = allowExternal ? geminiKeyController.text.trim() : '';
    final hfToken = allowExternal ? huggingFaceTokenController.text.trim() : '';

    final report = anonymize ? _anonymizeText(examText.text) : examText.text;
    final safeMedicationQuestion =
        anonymize ? _anonymizeText(medication.text) : medication.text;

    // PDF permanece no aparelho; só o texto que o usuário revisou pode sair.
    final request = TriageRequest(
      symptoms: anonymize ? _anonymizeText(symptoms.text) : symptoms.text,
      examType: examType,
      examText: report,
      imagePath: canUsePhoto ? photoPath : null,
      medicationQuestion: safeMedicationQuestion.trim(),
      evolutionHours: int.tryParse(evolution.text) ?? 0,
      painScore: int.tryParse(pain.text) ?? 0,
      fever: fever,
    );

    final providers = <TriageProvider>[];
    if (allowExternal && geminiKey.isNotEmpty) {
      providers.add(GeminiTriageProvider(apiKey: geminiKey));
    }
    if (allowExternal && hfToken.isNotEmpty) {
      providers.add(HuggingFaceTriageProvider(token: hfToken));
    }

    if (allowExternal && providers.isEmpty) {
      if (mounted) setState(() {
        error = 'Envio externo autorizado, mas nenhum provedor está configurado. Informe uma chave Gemini ou token Hugging Face abaixo e salve a configuração.';
      });
      if (mounted) setState(() => loading = false);
      return;
    }

    final service = TriageService(
      providers: providers,
      logEvent: (event) {
        // Log técnico somente com provedor, motivo e instante; sem sintomas/PII.
        debugPrint('triage_event: $event');
      },
    );

    try {
      final completed = await service.analyze(request);
      if (mounted) setState(() => result = completed);
    } catch (_) {
      if (mounted) setState(() => error = 'Não foi possível concluir a triagem.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _section(String title, IconData icon, List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final redFlag = _urgentSymptoms.any((term) => symptoms.text.toLowerCase().contains(term));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Text('Assistente de triagem', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text(
          'Apoio educativo para organizar sintomas, laudos e dúvidas. Não realiza diagnóstico nem substitui avaliação médica.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Aviso permanente: conteúdo informativo e de apoio à decisão. Valide qualquer interpretação com profissional de saúde. Não use esta ferramenta para decidir ou alterar tratamentos.',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        _section('1. Exames e laudos', Icons.picture_as_pdf_outlined, [
          DropdownButtonFormField<String>(
            value: examType,
            decoration: const InputDecoration(labelText: 'Tipo de exame'),
            items: const ['Hemograma', 'Ultrassom Abdominal Total', 'Bioquímica', 'Outro']
                .map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
            onChanged: (value) => setState(() => examType = value ?? examType),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: _pickPdf, icon: const Icon(Icons.attach_file), label: const Text('Selecionar PDF')),
          if (pdfName != null) ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(pdfName!, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(pdfPath == null ? '' : '${(File(pdfPath!).lengthSync() / 1024).toStringAsFixed(0)} KB • arquivo mantido localmente'),
            trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() { pdfPath = null; pdfName = null; })),
          ),
          const Text(
            'O PDF selecionado ainda não é enviado nem interpretado nesta versão. Para análise, cole apenas o trecho do laudo após revisar e remover manualmente os dados identificadores.',
            style: TextStyle(fontSize: 11, color: Colors.blueGrey),
          ),
          TextField(
            controller: examText,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Texto do laudo (opcional)', hintText: 'Cole aqui o texto relevante do laudo, sem dados pessoais.'),
          ),
        ]),
        _section('2. Foto e contexto', Icons.photo_camera_outlined, [
          Wrap(spacing: 8, children: [
            OutlinedButton.icon(onPressed: () => _pickPhoto(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Câmera')),
            OutlinedButton.icon(onPressed: () => _pickPhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library), label: const Text('Galeria')),
          ]),
          if (photoPath != null) ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.image_outlined),
            title: const Text('Foto selecionada'),
            trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => photoPath = null)),
          ),
          Row(children: [
            Expanded(child: TextField(controller: evolution, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Evolução (horas)'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: pain, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Dor/coceira (0–10)'))),
          ]),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Febre'), value: fever, onChanged: (value) => setState(() => fever = value)),
        ]),
        _section('3. Sintomas e orientação', Icons.notes_outlined, [
          TextField(
            controller: symptoms,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Descreva sintomas', hintText: 'Quando começou? O que mudou? Há outros sintomas?'),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['Febre', 'Tosse', 'Dor abdominal', 'Náusea', 'Falta de ar'].map((value) => ActionChip(
            label: Text(value),
            onPressed: () {
              final current = symptoms.text.trim();
              symptoms.text = current.isEmpty ? value : '$current, $value';
              symptoms.selection = TextSelection.collapsed(offset: symptoms.text.length);
              setState(() {});
            },
          )).toList()),
          if (redFlag) Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
            child: const Text('Possível sinal de alerta mencionado. Se houver dor no peito, falta de ar importante, desmaio, confusão, convulsão ou sangramento intenso, procure atendimento de urgência. No Brasil, SAMU 192.'),
          ),
        ]),
        _section('4. Dúvida sobre medicamento', Icons.medication_outlined, [
          TextField(
            controller: medication,
            decoration: const InputDecoration(labelText: 'Medicamento ou dúvida geral (opcional)', hintText: 'Ex.: para que serve determinado medicamento?'),
          ),
          const SizedBox(height: 8),
          const Text('O assistente não fornece dose, quantidade, horário ou duração de tratamento. Consulte a bula e o profissional que acompanha o caso, especialmente em crianças, gestantes, idosos, alergias e alterações renais/hepáticas.'),
        ]),
        _section('5. Privacidade e envio', Icons.privacy_tip_outlined, [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: loading ? null : _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Limpar todos os dados'),
            ),
          ),
          TextField(
            controller: geminiKeyController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Chave da API Gemini (opcional)',
              helperText: 'Necessária para usar a análise externa Gemini.',
            ),
          ),
          TextField(
            controller: huggingFaceTokenController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Token Hugging Face (opcional)',
              helperText: 'Alternativa ao Gemini; requer acesso ao modelo configurado.',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _saveProviderCredentials,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Salvar configuração dos provedores'),
            ),
          ),
          const Text(
            'As credenciais são guardadas localmente nas preferências do aplicativo. Não compartilhe o aparelho desbloqueado.',
            style: TextStyle(fontSize: 11, color: Colors.blueGrey),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: anonymize,
            onChanged: (value) => setState(() => anonymize = value),
            title: const Text('Anonimização automática'),
            subtitle: const Text('Mascarar nome, CPF, RG, datas de nascimento e endereço identificáveis no texto antes do envio.'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: allowExternal,
            onChanged: (value) => setState(() => allowExternal = value),
            title: const Text('Autorizo envio do conteúdo para provedores externos'),
            subtitle: const Text('Sem autorização, os dados permanecem no aparelho e somente a triagem local básica é executada. A anonimização é independente do consentimento e não substitui revisão manual.'),
          ),
        ]),
        if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        FilledButton.icon(
          onPressed: loading ? null : _analyze,
          icon: loading ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)) : const Icon(Icons.health_and_safety_outlined),
          label: Text(loading ? 'Analisando...' : 'Analisar informações'),
        ),
        const SizedBox(height: 12),
        if (result != null) _resultCard(result!),
        const SizedBox(height: 12),
        const Center(child: Text('SaúdeEmDia • Triagem informativa — não é diagnóstico.', style: TextStyle(fontSize: 11, color: Colors.blueGrey))),
      ],
    );
  }

  Widget _resultCard(TriageServiceResult response) {
    final value = response.result;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resultado da triagem', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text('Motor: ${response.provider} • ${response.latency.inMilliseconds} ms'),
            if (response.fallbackReason != null) Text('Fallback automático: ${response.fallbackReason}', style: const TextStyle(color: Colors.orange)),
            const Divider(),
            Text(value.summary),
            if (value.urgentWarningSigns.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Sinais de alerta', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              ...value.urgentWarningSigns.map((item) => Text('• $item')),
            ],
            if (value.alteredFindings.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Achados informados no exame', style: TextStyle(fontWeight: FontWeight.bold)),
              ...value.alteredFindings.map((item) => Text('• $item')),
            ],
            if (value.hypotheses.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Possibilidades para discussão médica', style: TextStyle(fontWeight: FontWeight.bold)),
              ...value.hypotheses.map((item) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.condition),
                subtitle: Text(item.justification),
                trailing: Text(item.compatibility.name),
              )),
            ],
            if (value.recommendedSpecialty.isNotEmpty) Text('Especialidade sugerida para discutir: ${value.recommendedSpecialty}'),
            const SizedBox(height: 8),
            Text(value.legalNotice, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
          ],
        ),
      ),
    );
  }
}
