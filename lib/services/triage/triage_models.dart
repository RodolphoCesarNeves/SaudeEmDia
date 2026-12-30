enum TriageCompatibility { low, moderate, high }

class TriageHypothesis {
  final String condition;
  final TriageCompatibility compatibility;
  final String justification;
  const TriageHypothesis({
    required this.condition,
    required this.compatibility,
    required this.justification,
  });
  factory TriageHypothesis.fromJson(Map<String,dynamic> json) => TriageHypothesis(
    condition: json['condicao']?.toString() ?? '',
    compatibility: TriageCompatibility.values.firstWhere(
      (value)=>value.name==_compatibility(json['compatibilidade']),
      orElse:()=>TriageCompatibility.low,
    ),
    justification: json['justificativa']?.toString() ?? '',
  );
  static String _compatibility(Object? value) {
    switch(value?.toString().toLowerCase()) {
      case 'alta': return 'high';
      case 'moderada': return 'moderate';
      default: return 'low';
    }
  }
}

class TriageResult {
  final String summary;
  final String examType;
  final List<String> alteredFindings;
  final String examObservations;
  final List<String> imageCharacteristics;
  final bool photoQualitySufficient;
  final List<TriageHypothesis> hypotheses;
  final List<String> urgentWarningSigns;
  final String recommendedSpecialty;
  final String legalNotice;
  const TriageResult({
    required this.summary,
    required this.examType,
    required this.alteredFindings,
    required this.examObservations,
    required this.imageCharacteristics,
    required this.photoQualitySufficient,
    required this.hypotheses,
    required this.urgentWarningSigns,
    required this.recommendedSpecialty,
    required this.legalNotice,
  });

  factory TriageResult.fromJson(Map<String,dynamic> json) {
    final exam=json['exames_analise'] is Map ? Map<String,dynamic>.from(json['exames_analise']) : <String,dynamic>{};
    final image=json['imagem_analise'] is Map ? Map<String,dynamic>.from(json['imagem_analise']) : <String,dynamic>{};
    final hypotheses=json['hipoteses_diferenciais'];
    return TriageResult(
      summary: json['resumo_simples']?.toString() ?? '',
      examType: exam['tipo_exame']?.toString() ?? '',
      alteredFindings: (exam['achados_alterados'] as List? ?? const []).whereType<String>().toList(),
      examObservations: exam['observacoes']?.toString() ?? '',
      imageCharacteristics: (image['caracteristicas_visuais'] as List? ?? const []).whereType<String>().toList(),
      photoQualitySufficient: image['qualidade_foto_suficiente'] == true,
      hypotheses: (hypotheses is List ? hypotheses : const [])
          .whereType<Map>()
          .map((item)=>TriageHypothesis.fromJson(Map<String,dynamic>.from(item)))
          .toList(),
      urgentWarningSigns: (json['sinais_de_alerta_urgencia'] as List? ?? const []).whereType<String>().toList(),
      recommendedSpecialty: json['especialidade_recomendada']?.toString() ?? '',
      legalNotice: json['aviso_legal']?.toString() ?? '',
    );
  }
}
