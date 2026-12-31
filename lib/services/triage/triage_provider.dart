import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:http/http.dart' as http;

import 'triage_models.dart';

class TriageRequest {
  final String symptoms;
  final String examType;
  final String examText;
  final String? imagePath;
  final String? medicationQuestion;
  final int evolutionHours;
  final int painScore;
  final bool fever;
  const TriageRequest({
    required this.symptoms,
    this.examType = '',
    this.examText = '',
    this.imagePath,
    this.medicationQuestion,
    this.evolutionHours = 0,
    this.painScore = 0,
    this.fever = false,
  });
}

class TriageProviderResponse {
  final Map<String,dynamic> json;
  final String provider;
  final Duration latency;
  const TriageProviderResponse(this.json,this.provider,this.latency);
}

abstract interface class TriageProvider {
  String get name;
  Future<TriageProviderResponse> analyze(TriageRequest request);
}

class GeminiTriageProvider implements TriageProvider {
  final String apiKey;
  final http.Client client;
  final Duration timeout;
  GeminiTriageProvider({required this.apiKey,http.Client? client,this.timeout=const Duration(seconds:15)})
      : client=client??http.Client();
  @override String get name=>'Gemini API';

  @override
  Future<TriageProviderResponse> analyze(TriageRequest request) async {
    if(apiKey.trim().isEmpty) throw const TriageProviderException('Gemini API key ausente.');
    final stopwatch=Stopwatch()..start();
    const schema={
      'type':'OBJECT',
      'properties':{
        'resumo_simples':{'type':'STRING'},
        'exames_analise':{'type':'OBJECT','properties':{
          'tipo_exame':{'type':'STRING'},
          'achados_alterados':{'type':'ARRAY','items':{'type':'STRING'}},
          'observacoes':{'type':'STRING'}
        },'required':['tipo_exame','achados_alterados','observacoes']},
        'imagem_analise':{'type':'OBJECT','properties':{
          'caracteristicas_visuais':{'type':'ARRAY','items':{'type':'STRING'}},
          'qualidade_foto_suficiente':{'type':'BOOLEAN'}
        },'required':['caracteristicas_visuais','qualidade_foto_suficiente']},
        'hipoteses_diferenciais':{'type':'ARRAY','items':{'type':'OBJECT','properties':{
          'condicao':{'type':'STRING'},
          'compatibilidade':{'type':'STRING','enum':['baixa','moderada','alta']},
          'justificativa':{'type':'STRING'}
        },'required':['condicao','compatibilidade','justificativa']}},
        'sinais_de_alerta_urgencia':{'type':'ARRAY','items':{'type':'STRING'}},
        'especialidade_recomendada':{'type':'STRING'},
        'aviso_legal':{'type':'STRING'}
      },
      'required':['resumo_simples','exames_analise','imagem_analise','hipoteses_diferenciais','sinais_de_alerta_urgencia','especialidade_recomendada','aviso_legal']
    };
    final prompt='''
Você é um assistente educativo de triagem, não um médico. Nunca dê diagnóstico definitivo,
nunca prescreva nem indique dose, quantidade, intervalo ou duração de medicamento.
Não classifique hipótese como certeza. Não extrapole achados que não estejam no texto.
Identifique sinais de urgência com prudência, oriente procura de serviço presencial em caso
de sinal de alerta e explique limitações. A saída deve ser somente JSON conforme schema.
Não inclua nomes, documentos ou dados identificadores. Se informação não foi fornecida,
use string/lista vazia. Sempre inclua aviso para validação por profissional de saúde.

Sintomas: ${request.symptoms}
Tipo de exame: ${request.examType}
Texto extraído do laudo (já anonimizado pelo app): ${request.examText}
Evolução em horas: ${request.evolutionHours}
Dor/coceira (0-10): ${request.painScore}
Febre informada: ${request.fever}
Pergunta informativa sobre medicamento: ${request.medicationQuestion ?? ''}
''';
    final parts=<Map<String,dynamic>>[{'text':prompt}];
    if(request.imagePath!=null) {
      final bytes=await File(request.imagePath!).readAsBytes();
      parts.add({'inline_data':{'mime_type':'image/jpeg','data':base64Encode(bytes)}});
    }
    final response=await client.post(
      Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey'),
      headers:{'content-type':'application/json'},
      body:jsonEncode({
        'contents':[{'parts':parts}],
        'generationConfig':{'responseMimeType':'application/json','responseSchema':schema,'temperature':0.1},
      }),
    ).timeout(timeout);
    stopwatch.stop();
    if(response.statusCode==429) throw const TriageProviderException('RESOURCE_EXHAUSTED');
    if(response.statusCode>=500) throw TriageProviderException('HTTP ${response.statusCode}');
    if(response.statusCode!=200) throw TriageProviderException('HTTP ${response.statusCode}');
    final decoded = jsonDecode(response.body);
    final candidates = decoded is Map ? decoded['candidates'] : null;
    final candidate = candidates is List && candidates.isNotEmpty ? candidates.first : null;
    final content = candidate is Map ? candidate['content'] : null;
    final contentParts = content is Map ? content['parts'] : null;
    final firstPart = contentParts is List && contentParts.isNotEmpty ? contentParts.first : null;
    final text = firstPart is Map ? firstPart['text'] : null;
    if(text is! String) throw const TriageProviderException('Resposta Gemini sem conteúdo JSON.');
    final parsed=jsonDecode(text);
    if(parsed is! Map<String,dynamic>) throw const TriageProviderException('JSON inválido retornado pelo Gemini.');
    return TriageProviderResponse(parsed,name,stopwatch.elapsed);
  }
}

class HuggingFaceTriageProvider implements TriageProvider {
  final String token;
  final String model;
  final http.Client client;
  final Duration timeout;
  HuggingFaceTriageProvider({required this.token,this.model='google/medgemma-4b-it',http.Client? client,this.timeout=const Duration(seconds:15)})
      :client=client??http.Client();
  @override String get name=>'Hugging Face / MedGemma';

  @override
  Future<TriageProviderResponse> analyze(TriageRequest request) async {
    if(token.trim().isEmpty) throw const TriageProviderException('Hugging Face token ausente.');
    final stopwatch=Stopwatch()..start();
    final response=await client.post(
      Uri.parse('https://router.huggingface.co/v1/chat/completions'),
      headers:{'Authorization':'Bearer $token','Content-Type':'application/json'},
      body:jsonEncode({
        'model':model,
        'messages':[{'role':'user','content':'Faça somente triagem educativa, sem diagnóstico e sem posologia. Sintomas: ${request.symptoms}. Tipo do exame: ${request.examType}. Texto do laudo: ${request.examText}. Alertas: liste sinais que exigem atendimento.'}],
        'temperature':0.1,
      }),
    ).timeout(timeout);
    stopwatch.stop();
    if(response.statusCode==429) throw const TriageProviderException('HTTP 429 quota');
    if(response.statusCode>=500) throw TriageProviderException('HTTP ${response.statusCode}');
    if(response.statusCode!=200) throw TriageProviderException('HTTP ${response.statusCode}');
    final body = jsonDecode(response.body);
    final choices = body is Map ? body['choices'] : null;
    final choice = choices is List && choices.isNotEmpty ? choices.first : null;
    final message = choice is Map ? choice['message'] : null;
    final content = message is Map ? message['content'] : null;
    if(content is! String) throw const TriageProviderException('Resposta Hugging Face inválida.');
    final start=content.indexOf('{'),end=content.lastIndexOf('}');
    if(start<0||end<=start) throw const TriageProviderException('Resposta não contém JSON.');
    final parsed=jsonDecode(content.substring(start,end+1));
    if(parsed is! Map<String,dynamic>) throw const TriageProviderException('JSON HF inválido.');
    return TriageProviderResponse(parsed,name,stopwatch.elapsed);
  }
}

class TriageProviderException implements Exception {
  final String message;
  const TriageProviderException(this.message);
  @override String toString()=>message;
}

class BackendTriageProvider implements TriageProvider {
  static const endpoint = 'https://saude-em-dia-ai-api.meujardim-ai.workers.dev';
  final http.Client client;
  final Duration timeout;

  BackendTriageProvider({http.Client? client, this.timeout = const Duration(seconds: 55)})
      : client = client ?? http.Client();

  @override
  String get name => 'SaúdeEmDia API (Gemini / Hugging Face)';

  @override
  Future<TriageProviderResponse> analyze(TriageRequest request) async {
    final stopwatch = Stopwatch()..start();
    final response = await client
        .post(
          Uri.parse('$endpoint/v1/triage'),
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({
            'symptoms': request.symptoms,
            'examType': request.examType,
            'examText': request.examText,
            'medicationQuestion': request.medicationQuestion ?? '',
            'evolutionHours': request.evolutionHours,
            'painScore': request.painScore,
            'fever': request.fever,
          }),
        )
        .timeout(timeout);
    stopwatch.stop();

    if (response.statusCode != 200) {
      throw TriageProviderException('Backend indisponível (HTTP ${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const TriageProviderException('Resposta inválida do backend.');
    }
    final provider = decoded['provider']?.toString() ?? 'Provedor externo';
    final result = decoded['result'];
    if (result is! Map<String, dynamic>) {
      throw const TriageProviderException('Resposta de triagem ausente no backend.');
    }
    return TriageProviderResponse(result, provider, stopwatch.elapsed);
  }
}

class LocalTriageFallback {
  TriageResult analyze(TriageRequest request) {
    final normalized=request.symptoms.toLowerCase();
    final redFlags=<String>[];
    const urgentPatterns=[
      'falta de ar intensa','dificuldade para respirar','dor no peito','desmaio',
      'confusão mental','fraqueza de um lado','sangramento intenso','convulsão',
      'lábios roxos','reação alérgica grave','perda de consciência',
    ];
    for(final term in urgentPatterns) {
      if(normalized.contains(term)) redFlags.add('Relato contém referência a: $term.');
    }
    return TriageResult(
      summary:redFlags.isEmpty
          ? 'Não foi possível consultar os provedores de IA. O conteúdo informado ficou disponível apenas para uma triagem local básica; não é possível avaliar ou descartar condições.'
          : 'Foram identificados termos associados a possíveis sinais de alerta. Procure avaliação presencial urgente.',
      examType:request.examType,
      alteredFindings:const [],
      examObservations:'Análise automática indisponível. Consulte o laudo original com um profissional.',
      imageCharacteristics:const [],
      photoQualitySufficient:false,
      hypotheses:const [],
      urgentWarningSigns:redFlags,
      recommendedSpecialty:'',
      legalNotice:'Modo local de contingência: não é diagnóstico, não interpreta imagens/laudos e não orienta medicamentos. Em sintomas graves ou piora rápida, procure pronto atendimento ou SAMU 192.',
    );
  }
}

class TriageService {
  final List<TriageProvider> providers;
  final LocalTriageFallback fallback;
  final void Function(Map<String,dynamic> event)? logEvent;
  TriageService({required this.providers,LocalTriageFallback? fallback,this.logEvent})
      :fallback=fallback??LocalTriageFallback();

  Future<TriageServiceResult> analyze(TriageRequest request) async {
    Object? lastError;
    for (final provider in providers) {
      try {
        final response = await _withRetry(() => provider.analyze(request));
        final result = TriageResult.fromJson(response.json);
        logEvent?.call({
          'providerUsed': response.provider,
          'fallbackReason': null,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        });
        return TriageServiceResult(
          result: result,
          provider: response.provider,
          latency: response.latency,
        );
      } catch (error) {
        lastError = error;
        logEvent?.call({
          'providerUsed': provider.name,
          'fallbackReason': _safeReason(error),
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        });
      }
    }
    final result = fallback.analyze(request);
    return TriageServiceResult(
      result: result,
      provider: 'Fallback Local',
      latency: Duration.zero,
      fallbackReason: _safeReason(lastError ?? 'Nenhum provedor externo autorizado/configurado.'),
    );
  }

  Future<TriageProviderResponse> _withRetry(
    Future<TriageProviderResponse> Function() operation,
  ) async {
    // No máximo duas tentativas por provedor para evitar espera excessiva na tela.
    const retryable = 1;
    for (var attempt = 0; ; attempt++) {
      try {
        return await operation();
      } catch (error) {
        final reason = error.toString().toLowerCase();
        final shouldRetry = reason.contains('429') ||
            reason.contains('quota') ||
            reason.contains('resource_exhausted') ||
            reason.contains('http 500') ||
            reason.contains('http 502') ||
            reason.contains('http 503') ||
            reason.contains('http 504') ||
            error is TimeoutException;
        if (!shouldRetry || attempt >= retryable) rethrow;
        final delaySeconds = 1 << attempt;
        await Future<void>.delayed(Duration(seconds: delaySeconds));
      }
    }
  }

  String _safeReason(Object error) {
    final value=error.toString().toLowerCase();
    if(value.contains('429')||value.contains('quota')||value.contains('resource_exhausted')||value.contains('rate')) return 'limite ou cota do provedor';
    if(value.contains('timeout')) return 'tempo limite excedido';
    if(value.contains('socket')||value.contains('network')||value.contains('connection')) return 'falha de rede';
    return 'provedor indisponível ou resposta inválida';
  }
}

class TriageServiceResult {
  final TriageResult result;
  final String provider;
  final Duration latency;
  final String? fallbackReason;
  const TriageServiceResult({required this.result,required this.provider,required this.latency,this.fallbackReason});
}
