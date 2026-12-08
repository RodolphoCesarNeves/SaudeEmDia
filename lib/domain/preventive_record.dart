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
  final bool generated;
  final PreventiveStatus status;
  const PreventiveRecord({
    required this.id, required this.title, required this.category, required this.guidance,
    required this.source, required this.year, required this.dueDate, this.location,
    this.professional, this.specialty = '', this.generated = true, this.status = PreventiveStatus.pending,
  });
  PreventiveRecord copyWith({String? title, String? category, String? guidance, DateTime? dueDate,
    String? location, String? professional, String? specialty, PreventiveStatus? status}) => PreventiveRecord(
      id:id,title:title??this.title,category:category??this.category,guidance:guidance??this.guidance,
      source:source,year:(dueDate??this.dueDate).year,dueDate:dueDate??this.dueDate,
      location:location??this.location,professional:professional??this.professional,
      specialty:specialty??this.specialty,generated:generated,status:status??this.status);
  Map<String,dynamic> toJson()=>{'id':id,'title':title,'category':category,'guidance':guidance,'source':source,
    'year':year,'dueDate':dueDate.toIso8601String(),'location':location,'professional':professional,
    'specialty':specialty,'generated':generated,'status':status.name};
  factory PreventiveRecord.fromJson(Map<String,dynamic> j)=>PreventiveRecord(
    id:j['id'],title:j['title'],category:j['category'],guidance:j['guidance'],source:j['source'],
    year:j['year'],dueDate:DateTime.parse(j['dueDate']),location:j['location'],professional:j['professional'],
    specialty:j['specialty']??'',generated:j['generated']??true,status:PreventiveStatus.values.firstWhere((s)=>s.name==j['status'],orElse:()=>PreventiveStatus.pending));
}
