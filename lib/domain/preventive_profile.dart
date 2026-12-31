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
  final bool hasKeratoconus;
  final bool keratoconusProgression;
  final bool ocularAllergy;
  final bool eyeRubbing;
  final String keratoconusEye;
  final DateTime? keratoconusLastReview;
  final String personalCancerSite;
  final String personalCancerStage;
  final int? personalCancerDiagnosisYear;
  final DateTime? personalCancerLastFollowup;
  final int? personalCancerFollowupMonths;
  final bool undergoingCancerTreatment;
  final String personalCancerStatus;
  final bool immunosuppressed;
  final DateTime? lastCovidVaccine;
  final DateTime? lastInfluenzaVaccine;
  final List<String> mentalHealthConditions;
  final DateTime? mentalHealthLastReview;
  final int? mentalHealthFollowupMonths;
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
    this.hasKeratoconus = false,
    this.keratoconusProgression = false,
    this.ocularAllergy = false,
    this.eyeRubbing = false,
    this.keratoconusEye = 'Não informado',
    this.keratoconusLastReview,
    this.personalCancerSite = '',
    this.personalCancerStage = '',
    this.personalCancerDiagnosisYear,
    this.personalCancerLastFollowup,
    this.personalCancerFollowupMonths,
    this.undergoingCancerTreatment = false,
    this.personalCancerStatus = 'Já tratado / em acompanhamento',
    this.immunosuppressed = false,
    this.lastCovidVaccine,
    this.lastInfluenzaVaccine,
    this.mentalHealthConditions = const [],
    this.mentalHealthLastReview,
    this.mentalHealthFollowupMonths,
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
    'hasKeratoconus': hasKeratoconus, 'keratoconusProgression': keratoconusProgression,
    'ocularAllergy': ocularAllergy, 'eyeRubbing': eyeRubbing, 'keratoconusEye': keratoconusEye,
    'keratoconusLastReview': keratoconusLastReview?.toIso8601String(),
    'personalCancerSite': personalCancerSite, 'personalCancerStage': personalCancerStage,
    'personalCancerDiagnosisYear': personalCancerDiagnosisYear,
    'personalCancerLastFollowup': personalCancerLastFollowup?.toIso8601String(),
    'personalCancerFollowupMonths': personalCancerFollowupMonths,
    'undergoingCancerTreatment': undergoingCancerTreatment, 'personalCancerStatus': personalCancerStatus, 'immunosuppressed': immunosuppressed,
    'lastCovidVaccine': lastCovidVaccine?.toIso8601String(),
    'lastInfluenzaVaccine': lastInfluenzaVaccine?.toIso8601String(),
    'mentalHealthConditions': mentalHealthConditions,
    'mentalHealthLastReview': mentalHealthLastReview?.toIso8601String(),
    'mentalHealthFollowupMonths': mentalHealthFollowupMonths,
  };
  factory PreventiveProfile.fromJson(Map<String,dynamic> json) => PreventiveProfile(
    birthDate: DateTime.parse(json['birthDate'] as String), sex: json['sex'] as String? ?? 'Não informado',
    hasCervix: json['hasCervix'] as bool? ?? false, hasProstate: json['hasProstate'] as bool? ?? (json['sex'] == 'Masculino'),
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
    hasKeratoconus: json['hasKeratoconus'] as bool? ?? false,
    keratoconusProgression: json['keratoconusProgression'] as bool? ?? false,
    ocularAllergy: json['ocularAllergy'] as bool? ?? false,
    eyeRubbing: json['eyeRubbing'] as bool? ?? false,
    keratoconusEye: json['keratoconusEye'] as String? ?? 'Não informado',
    keratoconusLastReview: json['keratoconusLastReview'] == null ? null : DateTime.parse(json['keratoconusLastReview'] as String),
    personalCancerSite: json['personalCancerSite'] as String? ?? '',
    personalCancerStage: json['personalCancerStage'] as String? ?? '',
    personalCancerDiagnosisYear: json['personalCancerDiagnosisYear'] as int?,
    personalCancerLastFollowup: json['personalCancerLastFollowup'] == null ? null : DateTime.parse(json['personalCancerLastFollowup'] as String),
    personalCancerFollowupMonths: json['personalCancerFollowupMonths'] as int?,
    undergoingCancerTreatment: json['undergoingCancerTreatment'] as bool? ?? false,
    personalCancerStatus: json['personalCancerStatus'] as String? ?? ((json['undergoingCancerTreatment'] as bool? ?? false) ? 'Em tratamento' : 'Já tratado / em acompanhamento'),
    immunosuppressed: json['immunosuppressed'] as bool? ?? false,
    lastCovidVaccine: json['lastCovidVaccine'] == null ? null : DateTime.parse(json['lastCovidVaccine'] as String),
    lastInfluenzaVaccine: json['lastInfluenzaVaccine'] == null ? null : DateTime.parse(json['lastInfluenzaVaccine'] as String),
    mentalHealthConditions: (json['mentalHealthConditions'] as List<dynamic>?)?.whereType<String>().toList() ?? const [],
    mentalHealthLastReview: json['mentalHealthLastReview'] == null ? null : DateTime.parse(json['mentalHealthLastReview'] as String),
    mentalHealthFollowupMonths: json['mentalHealthFollowupMonths'] as int?,
  );
}
