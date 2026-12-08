import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/medication_record.dart';

class MedicationRepository {
  static const storageKey='medication_history_v1';
  Future<List<MedicationRecord>> load() async {
    final prefs=await SharedPreferences.getInstance();
    final raw=prefs.getString(storageKey);
    if(raw==null)return [];
    try{return (jsonDecode(raw) as List)
      .map((e)=>MedicationRecord.fromJson(Map<String,dynamic>.from(e))).toList()
      ..sort((a,b)=>b.prescribedAt.compareTo(a.prescribedAt));}catch(_){return [];}
  }
  Future<void> save(List<MedicationRecord> records) async {
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString(storageKey,jsonEncode(records.map((e)=>e.toJson()).toList()));
  }
}
