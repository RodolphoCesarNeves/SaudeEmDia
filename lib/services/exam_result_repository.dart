import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/exam_result_record.dart';

class ExamResultRepository {
  static const storageKey='exam_results_history_v1';
  Future<List<ExamResultRecord>> load() async {
    final prefs=await SharedPreferences.getInstance();
    final raw=prefs.getString(storageKey);
    if(raw==null)return [];
    try{return (jsonDecode(raw) as List)
      .map((e)=>ExamResultRecord.fromJson(Map<String,dynamic>.from(e))).toList()
      ..sort((a,b)=>b.performedAt.compareTo(a.performedAt));}catch(_){return [];}
  }
  Future<void> upsert(ExamResultRecord record) async {
    final records = await load();
    final index = records.indexWhere((item) => item.id == record.id);
    if (index < 0) {
      records.add(record);
    } else {
      records[index] = record;
    }
    await save(records);
  }

  Future<void> delete(String id) async {
    final records = await load();
    records.removeWhere((item) => item.id == id);
    await save(records);
  }

  Future<void> save(List<ExamResultRecord> records) async {
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString(storageKey,jsonEncode(records.map((e)=>e.toJson()).toList()));
  }
}
