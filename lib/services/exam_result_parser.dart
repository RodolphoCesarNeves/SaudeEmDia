import '../domain/exam_result_record.dart';

class ExamResultParser {
  static const Map<String, List<String>> aliases = {
    'Hemoglobina glicada': ['hemoglobina glicada', 'hba1c', 'a1c'],
    'Hemoglobina': ['hemoglobina', 'hemoglobina total', 'hb'],
    'VCM': ['volume corpuscular medio', 'vcm', 'mcv'],
    'HCM': ['hemoglobina corpuscular media', 'hcm', 'mch'],
    'CHCM': ['concentracao de hemoglobina corpuscular media', 'chcm', 'mchc'],
    'RDW': ['rdw', 'indice de anisocitose'],
    'VPM': ['volume plaquetario medio', 'vpm', 'mpv'],
    'Neutrófilos segmentados': ['neutrofilos segmentados', 'segmentados'],
    'Bastonetes': ['bastonetes'],
    'Eosinófilos': ['eosinofilos'],
    'Basófilos': ['basofilos'],
    'Linfócitos': ['linfocitos'],
    'Monócitos': ['monocitos'],
    'Mielócitos': ['mielocitos'],
    'Metamielócitos': ['metamielocitos'],
    'Promielócitos': ['promielocitos'],
    'Mieloblastos': ['mieloblastos'],
    'Eritrócitos': ['eritrocitos'],

    'Hematócrito': ['hematocrito', 'ht'],
    'Leucócitos': ['leucocitos', 'globulos brancos', 'white blood cells', 'wbc'],
    'Hemácias': ['hemacias', 'eritrocitos'],
    'Plaquetas': ['contagem de plaquetas', 'plaquetas', 'platelets'],
    'Glicemia': ['glicemia', 'glicose', 'glucose'],

    'Colesterol total': ['colesterol total', 'col total', 'total cholesterol'],
    'Colesterol LDL': ['colesterol ldl', 'ldl-c', 'ldl'],
    'Colesterol HDL': ['colesterol hdl', 'hdl-c', 'hdl'],
    'Colesterol VLDL': ['colesterol vldl', 'vldl'],
    'Triglicerídeos': ['triglicerideos', 'triglicerides', 'triglycerides'],
    'Ferritina': ['ferritina', 'ferritin'],
    'Ferro sérico': ['ferro serico', 'ferro', 'iron'],
    'Vitamina B12': ['vitamina b12', 'vit b12', 'cobalamina'],
    'Vitamina D (25-OH)': ['vitamina d - 25 hidroxi', '25-hidroxivitamina d', '25-oh vitamina d', '25 hidroxi vitamina d', 'vitamina d'],
    'Ácido fólico': ['acido folico', 'folato'],
    'Apolipoproteína B': ['apolipoproteina b', 'apob'],
    'Lipoproteína (a)': ['lipoproteina a', 'lp a'],
    'HOMA-IR': ['homa ir', 'homa-ir'],
    'Relação albumina/creatinina': ['microalbuminuria relacao albumina creatinina', 'relacao albumina creatinina', 'acr'],
    'Cor da urina': ['cor da urina', 'cor'],
    'Aspecto urinário': ['aspecto urinario', 'aspecto'],
    'Proteína urinária': ['proteinas urinarias', 'proteinas', 'proteinuria'],
    'Glicose urinária': ['glicose urinaria', 'glicosuria'],
    'Corpos cetônicos': ['corpos cetonicos', 'cetonas urinarias'],
    'Hemoglobina urinária': ['hemoglobina urinaria'],
    'Bilirrubina urinária': ['bilirrubina urinaria'],
    'Urobilinogênio': ['urobilinogenio'],
    'Hemácias urinárias': ['hemacias urinarias'],
    'Bactérias urinárias': ['bacterias urinarias', 'bacterias'],
    'Células epiteliais': ['celulas epiteliais'],
    'Leveduras urinárias': ['leveduras urinarias', 'leveduras'],
    'Cilindros urinários': ['cilindros urinarios'],
    'Cristais urinários': ['cristais urinarios'],
    'Filamentos de muco': ['filamentos de muco'],
    'Creatinina': ['creatinina', 'creatinine'],
    'Cistatina C': ['cistatina c', 'cystatin c'],
    'Fósforo': ['fosforo', 'fosfato'],
    'Reserva alcalina / bicarbonato': ['reserva alcalina', 'bicarbonato', 'co2 total'],
    'Índice de saturação da transferrina': ['indice de saturacao da transferrina', 'saturacao da transferrina', 'sat transferrina'],
    'Capacidade total de ligação do ferro': ['capacidade total de ligacao do ferro', 'ctlf', 'tibc'],
    'Capacidade latente de ligação do ferro': ['capacidade latente de ligacao do ferro', 'cllf'],

    'Ureia': ['ureia', 'urea'],
    'TFG estimada': ['estimativa do ritmo de filtracao glomerular', 'taxa de filtracao glomerular', 'tfg', 'egfr'],
    'Ácido úrico': ['acido urico', 'uric acid'],
    'Sódio': ['sodio', 'sodium'],
    'Potássio': ['potassio', 'potassium'],
    'Cálcio': ['calcio', 'calcium'],
    'Magnésio': ['magnesio', 'magnesium'],
    'TGO (AST)': ['aspartato amino transferase', 'aspartato aminotransferase', 'ast tgo', 'tgo ast', 'tgo', 'ast'],

    'TGP (ALT)': ['alanina amino transferase', 'alanina aminotransferase', 'alt tgp', 'tgp alt', 'tgp', 'alt'],

    'Gama-GT': ['gama glutamil transferase', 'gama gt', 'ggt', 'gama glutamil'],
    'Fosfatase alcalina': ['fosfatase alcalina', 'alkaline phosphatase'],
    'Bilirrubina total': ['bilirrubina total', 'bilirrubinas totais'],
    'Bilirrubina direta': ['bilirrubina direta'],
    'Bilirrubina indireta': ['bilirrubina indireta'],
    'Albumina': ['albumina', 'albumin', 'albumina dosagem'],
    'Glicemia média estimada': ['glicemia media estimada', 'gme', 'estimated average glucose'],
    'Eletroforese - Alfa 1': ['alfa 1'],
    'Eletroforese - Alfa 2': ['alfa 2'],
    'Eletroforese - Beta 1': ['beta 1'],
    'Eletroforese - Beta 2': ['beta 2'],
    'Eletroforese - Gama': ['gama'],

    'Proteínas totais': ['proteinas totais', 'proteina total', 'total protein'],
    'Globulina': ['globulina', 'globulin'],
    'Proteína C reativa': ['proteina c reativa', 'pcr', 'crp'],
    'VHS': ['vhs', 'velocidade de hemossedimentacao'],
    'TSH': ['tsh ultra sensivel', 'tsh'],
    'T4 livre': ['t4 livre', 'ft4'],
    'T3 livre': ['t3 livre', 'ft3'],
    'Testosterona total': ['testosterona total'],
    'Testosterona livre': ['testosterona livre'],
    'PSA total': ['psa total'],
    'PSA livre': ['psa livre'],
    'Cortisol': ['cortisol'],
    'Prolactina': ['prolactina'],
    'Estradiol': ['estradiol'],
    'FSH': ['fsh'],
    'LH': ['lh'],
    'Insulina': ['insulina basal', 'insulina'],
    'Dímero-D': ['dimero d', 'd-dimero'],
    'Fibrinogênio': ['fibrinogenio'],
    'TP / TAP': ['tempo de protrombina', 'tap', 'tp'],
    'TTPA': ['ttpa', 'tempo de tromboplastina parcial'],
    'Troponina': ['troponina'],
    'BNP / NT-proBNP': ['nt-probnp', 'probnp', 'bnp'],
    'Amilase': ['amilase'],
    'Lipase': ['lipase'],
    'CPK': ['creatinoquinase', 'cpk', 'ck total'],
    'LDH': ['ldh', 'lactato desidrogenase'],
    'Microalbuminúria': ['microalbuminuria', 'albumina urinaria'],
    'Proteinúria': ['proteinuria'],
    'pH urinário': ['ph urinario', 'ph'],
    'Densidade urinária': ['densidade urinaria', 'densidade'],
    'Leucócitos urinários': ['leucocitos urinarios'],
    'Nitrito urinário': ['nitrito urinario', 'nitrito'],
    'CA-125': ['ca-125', 'ca 125'],
    'CA 19-9': ['ca 19-9', 'ca19-9'],
    'CA 15-3': ['ca 15-3', 'ca15-3'],
    'CEA': ['cea', 'antigeno carcinoembrionario'],
    'Alfafetoproteína': ['alfafetoproteina', 'alfa-fetoproteina', 'afp'],
    'PTH': ['paratormonio', 'pth'],
    'IGF-1': ['igf-1', 'igf1'],
    'Beta-HCG': ['beta-hcg', 'bhcg', 'hcg quantitativo'],
    'Fator reumatoide': ['fator reumatoide'],
    'IgA': ['imunoglobulina a', 'iga'],
    'IgE': ['imunoglobulina e', 'ige'],
    'IgG': ['imunoglobulina g', 'igg'],
    'IgM': ['imunoglobulina m', 'igm'],
  };

  static const Map<String, List<String>> _urineAliases = {
    'Cor da urina': ['cor'],
    'Aspecto urinário': ['aspecto'],
    'Proteína urinária': ['proteinas', 'proteina', 'proteinas urinarias'],
    'Glicose urinária': ['glicose', 'glicose urinaria'],
    'Corpos cetônicos': ['corpos cetonicos'],
    'Hemoglobina urinária': ['hemoglobina'],
    'Bilirrubina urinária': ['bilirrubina'],
    'Urobilinogênio': ['urobilinogenio'],
    'Nitrito urinário': ['nitrito'],
    'Bactérias urinárias': ['bacterias'],
    'Leucócitos urinários': ['leucocitos'],
    'Hemácias urinárias': ['hemacias'],
    'Células epiteliais': ['celulas epiteliais'],
    'Leveduras urinárias': ['leveduras'],
    'Cilindros urinários': ['cilindros'],
    'Cristais urinários': ['cristais'],
    'Filamentos de muco': ['filamentos de muco'],
    'pH urinário': ['ph'],
    'Densidade urinária': ['densidade'],
  };

  static final List<_Alias> _sortedAliases = () {
    final entries = <_Alias>[];
    for (final entry in aliases.entries) {
      for (final alias in entry.value) {
        entries.add(_Alias(entry.key, _normalize(alias)));
      }
    }
    entries.sort((a, b) => b.text.length.compareTo(a.text.length));
    return entries;
  }();

  static String _normalize(String value) => value.toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static List<ExamAnalyteResult> parse(String text) {
    if (text.trim().isEmpty) return const [];
    final lines = text.split(RegExp(r'[\r\n]+'));
    final found = <String, ExamAnalyteResult>{};
    var urinalysis = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final normalized = _normalize(line);
      if (normalized.contains('sumario de urina') || normalized.contains('sedimentoscopia')) {
        urinalysis = true;
      }
      final alias = _findAlias(normalized, urinalysis: urinalysis);
      if (alias == null) continue;
      final afterAlias = _tailAfterAlias(line, alias.text);
      final candidates = <String>[afterAlias];
      if (_extractCandidate(afterAlias) == null) {
        // Laboratory PDFs frequently place the marker, the word RESULTADO,
        // and the numeric value on separate OCR lines. Look ahead a few lines,
        // but stop before another analyte or reference/history section.
        final lastLookAhead = (i + 4 < lines.length) ? i + 4 : lines.length;
        for (var look = i + 1; look < lastLookAhead; look++) {
          final nextLine = lines[look].trim();
          if (nextLine.isEmpty) continue;
          final nextNormalized = _normalize(nextLine);
          if (RegExp(r'\\b(valor de referencia|valores de referencia|resultados anteriores|resultado anterior)\\b').hasMatch(nextNormalized)) break;
          if (_findAlias(nextNormalized, urinalysis: urinalysis) != null) break;
          candidates.add(nextLine);
          if (_extractCandidate(nextLine) != null) break;
        }
      }
      _ParsedValue? candidate;
      for (final tail in candidates) {
        candidate = _extractCandidate(tail);
        if (candidate != null) break;
      }
      if (candidate == null || found.containsKey(alias.name)) continue;
      found[alias.name] = ExamAnalyteResult(
        id: 'analyte_${alias.name.hashCode}_$i',
        name: alias.name,
        value: candidate.value,
        unit: candidate.unit,
        referenceRange: '',
      );
    }
    return found.values.toList(growable: false);
  }

  static _Alias? _findAlias(String normalized, {bool urinalysis = false}) {
    if (urinalysis) {
      for (final entry in _urineAliases.entries) {
        for (final candidate in entry.value) {
          if (_aliasPattern(_normalize(candidate)).hasMatch(normalized)) {
            return _Alias(entry.key, _normalize(candidate));
          }
        }
      }
    }
    for (final alias in _sortedAliases) {
      if (!_aliasPattern(alias.text).hasMatch(normalized)) continue;
      if (alias.name == 'Hemoglobina' &&
          (normalized.contains('hemoglobina glicada') ||
              normalized.contains('hemoglobina glicosilada'))) continue;
      if (alias.name == 'Albumina' &&
          (normalized.contains('microalbuminuria') ||
              normalized.contains('relacao albumina creatinina'))) continue;
      return alias;
    }
    return null;
  }

  static RegExp _aliasPattern(String alias) =>
      RegExp(r'(^|[^a-z0-9])' + RegExp.escape(alias) + r'(?=$|[^a-z0-9])');

  static String _tailAfterAlias(String original, String normalizedAlias) {
    // Keep original token positions while ignoring punctuation-only separators
    // (e.g. "COLESTEROL - LDL" and "VITAMINA D - 25 HIDROXI").
    final rawTokens = original.split(RegExp(r'\s+'));
    final words = <String>[];
    final originalIndexes = <int>[];
    for (var i = 0; i < rawTokens.length; i++) {
      final normalized = _normalize(rawTokens[i]);
      if (normalized.isEmpty) continue;
      for (final word in normalized.split(' ')) {
        if (word.isEmpty) continue;
        words.add(word);
        originalIndexes.add(i);
      }
    }
    final aliasWords = normalizedAlias.split(' ');
    for (var start = 0; start <= words.length - aliasWords.length; start++) {
      var matches = true;
      for (var j = 0; j < aliasWords.length; j++) {
        if (words[start + j] != aliasWords[j]) {
          matches = false;
          break;
        }
      }
      if (!matches) continue;
      final lastOriginalIndex = originalIndexes[start + aliasWords.length - 1];
      return rawTokens.skip(lastOriginalIndex + 1).join(' ')
          .replaceFirst(RegExp(r'^[\s:;=\-–—.]+'), '');
    }
    return '';
  }

  static _ParsedValue? _extractCandidate(String tail) {
    if (tail.trim().isEmpty) return null;
    // Remove OCR repetitions of marker abbreviations such as (A1C), then
    // stop before reference intervals, historical results and method notes.
    var candidateText = tail.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    final stop = RegExp(
      r'\b(valor de referencia|valores de referencia|referencia|resultados anteriores|resultado anterior|metodo|material)\b',
      caseSensitive: false,
    ).firstMatch(candidateText);
    if (stop != null) candidateText = candidateText.substring(0, stop.start);
    if (candidateText.trim().isEmpty) return null;

    final match = RegExp(
      r'(?<![a-zA-Z])([<>]?\s*[-+]?\d{1,3}(?:\.\d{3})*(?:[.,]\d+)?|[<>]?\s*[-+]?\d+(?:[.,]\d+)?)',
    ).firstMatch(candidateText);
    if (match == null) {
      final qualitative = RegExp(
        r'\b(ausentes|presentes|ausente|presente|negativo|negativa|positivo|positiva|normal|alterado|alterada|raro|raros|escasso|escassos|abundante|amarelo citrino|amarelo|ambar|limpido|turvo)\b',
        caseSensitive: false,
      ).firstMatch(candidateText.trim());
      if (qualitative == null) return null;
      return _ParsedValue(value: qualitative.group(0)!.toLowerCase(), unit: '');
    }
    var token = match.group(1)!.replaceAll(RegExp(r'\s+'), '');
    token = token.replaceFirst(RegExp(r'^[<>]'), '');
    if (token.isEmpty || RegExp(r'^\d{1,2}[/.]\d{1,2}[/.]\d{2,4}$').hasMatch(token)) return null;
    final value = _toCanonicalNumber(token);
    if (double.tryParse(value) == null) return null;
    final remainder = candidateText.substring(match.end);
    final unitMatch = RegExp(r'^\s*([%a-zA-Zµμ]+(?:\s*/\s*[a-zA-Zµμ0-9]+)?)').firstMatch(remainder);
    final unit = unitMatch?.group(1)?.replaceAll(' ', '') ?? '';
    return _ParsedValue(value: value, unit: unit);
  }

  static String _toCanonicalNumber(String token) {
    final compact = token.replaceAll(' ', '');
    if (compact.contains(',') && compact.contains('.')) {
      final decimal = compact.lastIndexOf(',') > compact.lastIndexOf('.') ? ',' : '.';
      final thousands = decimal == ',' ? '.' : ',';
      return compact.replaceAll(thousands, '').replaceAll(decimal, '.');
    }
    if (compact.contains(',')) return compact.replaceAll('.', '').replaceAll(',', '.');
    if (RegExp(r'^1\.\d{3}$').hasMatch(compact)) return compact;
    if (RegExp(r'^\d{1,3}(?:\.\d{3})+$').hasMatch(compact)) {
      return compact.replaceAll('.', '');
    }
    return compact;
  }
}

class _Alias {
  final String name;
  final String text;
  const _Alias(this.name, this.text);
}

class _ParsedValue {
  final String value;
  final String unit;
  const _ParsedValue({required this.value, required this.unit});
}
