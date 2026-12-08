class PreventiveProfile {
  final DateTime birthDate;
  final String sex;
  final bool hasCervix;
  final bool hasProstate;
  final bool firstDegreeColorectalHistory;
  final bool firstDegreeProstateHistory;
  final bool firstDegreeBreastOvarianHistory;
  final bool highRiskSkin;
  const PreventiveProfile({
    required this.birthDate, required this.sex, required this.hasCervix,
    required this.hasProstate, required this.firstDegreeColorectalHistory,
    required this.firstDegreeProstateHistory, required this.firstDegreeBreastOvarianHistory,
    required this.highRiskSkin,
  });
  int get age {
    final now = DateTime.now();
    var value = now.year - birthDate.year;
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) value--;
    return value;
  }
  Map<String,dynamic> toJson() => {
    'birthDate': birthDate.toIso8601String(), 'sex': sex, 'hasCervix': hasCervix,
    'hasProstate': hasProstate, 'firstDegreeColorectalHistory': firstDegreeColorectalHistory,
    'firstDegreeProstateHistory': firstDegreeProstateHistory,
    'firstDegreeBreastOvarianHistory': firstDegreeBreastOvarianHistory, 'highRiskSkin': highRiskSkin,
  };
  factory PreventiveProfile.fromJson(Map<String,dynamic> json) => PreventiveProfile(
    birthDate: DateTime.parse(json['birthDate'] as String), sex: json['sex'] as String? ?? 'Não informado',
    hasCervix: json['hasCervix'] as bool? ?? false, hasProstate: json['hasProstate'] as bool? ?? false,
    firstDegreeColorectalHistory: json['firstDegreeColorectalHistory'] as bool? ?? false,
    firstDegreeProstateHistory: json['firstDegreeProstateHistory'] as bool? ?? false,
    firstDegreeBreastOvarianHistory: json['firstDegreeBreastOvarianHistory'] as bool? ?? false,
    highRiskSkin: json['highRiskSkin'] as bool? ?? false,
  );
}
