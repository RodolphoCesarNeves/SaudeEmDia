import '../domain/exam_result_record.dart';

class ExamResultParser {
  static const Map<String, List<String>> _aliases = {
    'Hemoglobina glicada': ['hemoglobina glicada', 'hba1c', 'a1c'],
    'Hemoglobina': ['hemoglobina', 'hb'],
    'Hematócrito': ['hematocrito', 'ht'],
    'Leucócitos': ['leucocitos', 'globulos brancos', 'white blood cells', 'wbc'],
    'Hemácias': ['hemacias', 'eritrocitos'],
    'Plaquetas': ['plaquetas', 'platelets'],
    'Glicemia': ['glicemia', 'glicose', 'glucose'],
    'Colesterol total': ['colesterol total', 'col total', 'total cholesterol'],
    'Colesterol LDL': ['colesterol ldl', 'ldl-c', 'ldl'],
    'Colesterol HDL': ['colesterol hdl', 'hdl-c', 'hdl'],
    'Colesterol VLDL': ['colesterol vldl', 'vldl'],
    'Triglicerídeos': ['triglicerideos', 'triglycerides'],
    'Ferritina': ['ferritina', 'ferritin'],
    'Ferro sérico': ['ferro serico', 'iron'],
    'Vitamina B12': ['vitamina b12', 'vit b12', 'cobalamina'],
    'Vitamina D (25-OH)': ['vitamina d', '25-oh vitamina d', '25-hidroxivitamina d'],
    'Ácido fólico': ['acido folico', 'folato'],
    'Creatinina': ['creatinina', 'creatinine'],
    'Ureia': ['ureia', 'urea'],
    'TFG estimada': ['taxa de filtracao glomerular', 'tfg', 'egfr'],
    'Ácido úrico': ['acido urico', 'uric acid'],
    'Sódio': ['sodio', 'sodium'],
    'Potássio': ['potassio', 'potassium'],
    'Cálcio': ['calcio', 'calcium'],
    'Magnésio': ['magnesio', 'magnesium'],
    'TGO (AST)': ['tgo', 'ast', 'aspartato aminotransferase'],
    'TGP (ALT)': ['tgp', 'alt', 'alanina aminotransferase'],
    'Gama-GT': ['gama gt', 'ggt', 'gama glutamil'],
    'Fosfatase alcalina': ['fosfatase alcalina', 'alkaline phosphatase'],
    'Bilirrubina total': ['bilirrubina total', 'bilirrubinas totais'],
    'Albumina': ['albumina', 'albumin'],
    'Proteína C reativa': ['proteina c reativa', 'pcr', 'crp'],
    'VHS': ['vhs', 'velocidade de hemossedimentacao'],
    'TSH': ['tsh'],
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
    'Relação albumina/creatinina': ['relacao albumina creatinina', 'acr'],
    'Proteinúria': ['proteinuria'],
    'pH urinário': ['ph urinario'],
    'Densidade urinária': ['densidade urinaria'],
    'Leucócitos urinários': ['leucocitos urinarios'],
    'Nitrito urinário': ['nitrito'],
    'CA-125': ['ca-125', 'ca 125'],
    'CA 19-9': ['ca 19-9', 'ca19-9'],
    'CA 15-3': ['ca 15-3', 'ca15-3'],
    'CEA': ['cea', 'antigeno carcinoembrionario'],
    'Alfafetoproteína': ['alfafetoproteina', 'afp'],
    'PTH': ['paratormonio', 'pth'],
    'IGF-1': ['igf-1', 'igf1'],
    'Beta-HCG': ['beta-hcg', 'bhcg', 'hcg quantitativo'],
    'Fator reumatoide': ['fator reumatoide'],
    'IgA': ['imunoglobulina a', 'iga'],
    'IgE': ['imunoglobulina e', 'ige'],
    'IgG': ['imunoglobulina g', 'igg'],
    'IgM': ['imunoglobulina m', 'igm'],
  };

  static String _normalize(String value) => value.toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll('ç', 'c');

  static List<ExamAnalyteResult> parse(String text) {
    final found = <String, ExamAnalyteResult>{};
    final lines = text.split(RegExp(r'[\r\n]+'));
    for (var i = 0; i < lines.length; i++) {
      final normalized = _normalize(lines[i]);
      for (final entry in _aliases.entries) {
        if (found.containsKey(entry.key)) continue;
        if (entry.key == 'Hemoglobina' && normalized.contains('hemoglobina glicada')) continue;
        RegExpMatch? aliasMatch;
        for (final candidate in entry.value.map(_normalize)) {
          final pattern = RegExp(r'(^|[^a-z0-9])(' + RegExp.escape(candidate) + r')(?=$|[^a-z0-9])');
          aliasMatch = pattern.firstMatch(normalized);
          if (aliasMatch != null) break;
        }
        if (aliasMatch == null) continue;
        final position = aliasMatch.start + aliasMatch.group(1)!.length + aliasMatch.group(2)!.length;
        var tail = lines[i].substring(position);
        if (tail.contains(':')) tail = tail.substring(tail.indexOf(':') + 1);
        if (tail.trim().isEmpty && i + 1 < lines.length) tail = lines[i + 1];
        final match = RegExp(r'[-+]?\d+(?:[.,]\d+)?').firstMatch(tail);
        if (match == null) continue;
        final unitMatch = RegExp(r'^\s*([%a-zA-Zµμ/]+)').firstMatch(tail.substring(match.end));
        var resultValue = match.group(0)!.replaceAll(',', '.');
        if (['Leucócitos', 'Hemácias', 'Plaquetas'].contains(entry.key) &&
            RegExp(r'^\d{1,3}(?:\.\d{3})+$').hasMatch(resultValue)) {
          resultValue = resultValue.replaceAll('.', '');
        }
        found[entry.key] = ExamAnalyteResult(
          id: 'analyte_${entry.key.hashCode}_$i',
          name: entry.key,
          value: resultValue,
          unit: unitMatch?.group(1) ?? '',
          referenceRange: '',
        );
      }
    }
    return found.values.toList();
  }
}
