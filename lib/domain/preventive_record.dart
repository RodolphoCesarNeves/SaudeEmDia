enum PreventiveStatus { pending, completed, notDone }

class PreventiveRecord {
  final String id;
  final String title;
  final String category;
  final String guidance;
  final String source;
  final int year;
  final DateTime dueDate;
  final String? location;
  final String? professional;
  final String specialty;
  final List<String> acceptedHealthPlans;
  final bool generated;
  final int repeatInterval;
  final String repeatUnit;
  final PreventiveStatus status;

  const PreventiveRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.guidance,
    required this.source,
    required this.year,
    required this.dueDate,
    this.location,
    this.professional,
    this.specialty = '',
    this.acceptedHealthPlans = const [],
    this.generated = true,
    this.repeatInterval = 0,
    this.repeatUnit = 'meses',
    this.status = PreventiveStatus.pending,
  });

  PreventiveRecord copyWith({
    String? title,
    String? category,
    String? guidance,
    DateTime? dueDate,
    String? location,
    String? professional,
    String? specialty,
    List<String>? acceptedHealthPlans,
    PreventiveStatus? status,
    int? repeatInterval,
    String? repeatUnit,
  }) => PreventiveRecord(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    guidance: guidance ?? this.guidance,
    source: source,
    year: (dueDate ?? this.dueDate).year,
    dueDate: dueDate ?? this.dueDate,
    location: location ?? this.location,
    professional: professional ?? this.professional,
    specialty: specialty ?? this.specialty,
    acceptedHealthPlans: acceptedHealthPlans ?? this.acceptedHealthPlans,
    generated: generated,
    repeatInterval: repeatInterval ?? this.repeatInterval,
    repeatUnit: repeatUnit ?? this.repeatUnit,
    status: status ?? this.status,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'guidance': guidance,
    'source': source,
    'year': year,
    'dueDate': dueDate.toIso8601String(),
    'location': location,
    'professional': professional,
    'specialty': specialty,
    'acceptedHealthPlans': acceptedHealthPlans,
    'generated': generated,
    'repeatInterval': repeatInterval,
    'repeatUnit': repeatUnit,
    'status': status.name,
  };

  factory PreventiveRecord.fromJson(Map<String, dynamic> json) =>
      PreventiveRecord(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        guidance: json['guidance'] as String? ?? '',
        source: json['source'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ??
            DateTime.tryParse(json['dueDate']?.toString() ?? '')?.year ??
            DateTime.now().year,
        dueDate: DateTime.parse(json['dueDate'] as String),
        location: json['location'] as String?,
        professional: json['professional'] as String?,
        specialty: json['specialty'] as String? ?? '',
        acceptedHealthPlans: (json['acceptedHealthPlans'] as List?)
                ?.whereType<String>()
                .toList() ??
            const [],
        generated: json['generated'] as bool? ?? true,
        repeatInterval: (json['repeatInterval'] as num?)?.toInt() ?? 0,
        repeatUnit: json['repeatUnit'] as String? ?? 'meses',
        status: PreventiveStatus.values.firstWhere(
          (status) => status.name == json['status'],
          orElse: () => PreventiveStatus.pending,
        ),
      );
}
