class MedicationRecord {
  final String id, complaint, medicationName, presentation, concentration, productType;
  final String physician, specialty, doseAmount, doseUnit, quantity, quantityUnit, instructions;
  final DateTime prescribedAt;
  final int timesPerDay, durationDays;
  const MedicationRecord({required this.id,required this.complaint,required this.medicationName,
    required this.presentation,required this.concentration,required this.productType,
    required this.physician,required this.specialty,required this.prescribedAt,
    required this.doseAmount,required this.doseUnit,required this.timesPerDay,
    required this.durationDays,required this.quantity,required this.quantityUnit,required this.instructions});
  DateTime? get expectedEndDate => durationDays>0 ? prescribedAt.add(Duration(days:durationDays-1)) : null;
  Map<String,dynamic> toJson()=>{'id':id,'complaint':complaint,'medicationName':medicationName,
    'presentation':presentation,'concentration':concentration,'productType':productType,
    'physician':physician,'specialty':specialty,'prescribedAt':prescribedAt.toIso8601String(),
    'doseAmount':doseAmount,'doseUnit':doseUnit,'timesPerDay':timesPerDay,'durationDays':durationDays,
    'quantity':quantity,'quantityUnit':quantityUnit,'instructions':instructions};
  factory MedicationRecord.fromJson(Map<String,dynamic> j)=>MedicationRecord(
    id:j['id'] as String? ?? '',complaint:j['complaint'] as String? ?? '',
    medicationName:j['medicationName'] as String? ?? '',presentation:j['presentation'] as String? ?? 'Não informado',
    concentration:j['concentration'] as String? ?? '',productType:j['productType'] as String? ?? 'Não informado',
    physician:j['physician'] as String? ?? '',specialty:j['specialty'] as String? ?? '',
    prescribedAt:DateTime.tryParse(j['prescribedAt'] as String? ?? '') ?? DateTime.now(),
    doseAmount:j['doseAmount'] as String? ?? '',doseUnit:j['doseUnit'] as String? ?? '',
    timesPerDay:j['timesPerDay'] as int? ?? 1,durationDays:j['durationDays'] as int? ?? 0,
    quantity:j['quantity'] as String? ?? '',quantityUnit:j['quantityUnit'] as String? ?? '',
    instructions:j['instructions'] as String? ?? '');
}
