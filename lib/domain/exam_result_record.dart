class ExamAnalyteResult {
  final String id;
  final String name;
  final String value;
  final String unit;
  final String referenceRange;
  const ExamAnalyteResult({required this.id,required this.name,required this.value,required this.unit,required this.referenceRange});
  double? get numericValue {
    final normalized=value.trim().replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(normalized.replaceAll(RegExp(r'[^0-9.+-]'), ''));
  }
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'value':value,'unit':unit,'referenceRange':referenceRange};
  factory ExamAnalyteResult.fromJson(Map<String,dynamic> j)=>ExamAnalyteResult(
    id:j['id'] as String? ?? '',name:j['name'] as String? ?? '',
    value:j['value'] as String? ?? '',unit:j['unit'] as String? ?? '',
    referenceRange:j['referenceRange'] as String? ?? '');
}

class ExamResultRecord {
  final String id;
  final String examType;
  final DateTime performedAt;
  final String specialty;
  final String complaint;
  final String pdfPath;
  final String pdfFileName;
  final String extractedText;
  final List<ExamAnalyteResult> results;
  const ExamResultRecord({required this.id,required this.examType,required this.performedAt,
    required this.specialty,required this.complaint,required this.pdfPath,
    required this.pdfFileName,required this.extractedText,required this.results});
  Map<String,dynamic> toJson()=>{'id':id,'examType':examType,'performedAt':performedAt.toIso8601String(),
    'specialty':specialty,'complaint':complaint,'pdfPath':pdfPath,'pdfFileName':pdfFileName,
    'extractedText':extractedText,'results':results.map((e)=>e.toJson()).toList()};
  factory ExamResultRecord.fromJson(Map<String,dynamic> j)=>ExamResultRecord(
    id:j['id'] as String? ?? '',examType:j['examType'] as String? ?? '',
    performedAt:DateTime.tryParse(j['performedAt'] as String? ?? '') ?? DateTime.now(),
    specialty:j['specialty'] as String? ?? '',complaint:j['complaint'] as String? ?? '',
    pdfPath:j['pdfPath'] as String? ?? '',pdfFileName:j['pdfFileName'] as String? ?? '',
    extractedText:j['extractedText'] as String? ?? '',
    results:(j['results'] as List<dynamic>? ?? const []).map((e)=>ExamAnalyteResult.fromJson(Map<String,dynamic>.from(e))).toList());
}
