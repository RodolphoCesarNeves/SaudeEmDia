class PreventiveProfile {
  final DateTime birthDate;
  final String sex;
  final bool hasCervix;
  final bool hasProstate;
  final bool firstDegreeColorectalHistory;
  final bool firstDegreeProstateHistory;
  final bool firstDegreeBreastOvarianHistory;
  final bool highRiskSkin;
  final bool hasRenalEctasia;
  final bool personalCancerHistory;
  final bool firstDegreeCancerHistory;
  final bool firstDegreeKidneyDiseaseHistory;
  final String personalCancerType;
  final String familyCancerType;
  const PreventiveProfile({
    required this.birthDate, required this.sex, required this.hasCervix,
    required this.hasProstate, required this.firstDegreeColorectalHistory,
    required this.firstDegreeProstateHistory, required this.firstDegreeBreastOvarianHistory,
    required this.highRiskSkin,
    this.hasRenalEctasia = false,
    this.personalCancerHistory = false,
    this.firstDegreeCancerHistory = false,
    this.firstDegreeKidneyDiseaseHistory = false,
    this.personalCancerType = '',
    this.familyCancerType = '',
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
    'hasRenalEctasia': hasRenalEctasia, 'personalCancerHistory': personalCancerHistory,
    'firstDegreeCancerHistory': firstDegreeCancerHistory, 'firstDegreeKidneyDiseaseHistory': firstDegreeKidneyDiseaseHistory,
    'personalCancerType': personalCancerType, 'familyCancerType': familyCancerType,
  };
  factory PreventiveProfile.fromJson(Map<String,dynamic> json) => PreventiveProfile(
    birthDate: DateTime.parse(json['birthDate'] as String), sex: json['sex'] as String? ?? 'Não informado',
    hasCervix: json['hasCervix'] as bool? ?? false, hasProstate: json['hasProstate'] as bool? ?? false,
    firstDegreeColorectalHistory: json['firstDegreeColorectalHistory'] as bool? ?? false,
    firstDegreeProstateHistory: json['firstDegreeProstateHistory'] as bool? ?? false,
    firstDegreeBreastOvarianHistory: json['firstDegreeBreastOvarianHistory'] as bool? ?? false,
    highRiskSkin: json['highRiskSkin'] as bool? ?? false,
    hasRenalEctasia: json['hasRenalEctasia'] as bool? ?? false,
    personalCancerHistory: json['personalCancerHistory'] as bool? ?? false,
    firstDegreeCancerHistory: json['firstDegreeCancerHistory'] as bool? ?? false,
    firstDegreeKidneyDiseaseHistory: json['firstDegreeKidneyDiseaseHistory'] as bool? ?? false,
    personalCancerType: json['personalCancerType'] as String? ?? '',
    familyCancerType: json['familyCancerType'] as String? ?? '',
  );
}
