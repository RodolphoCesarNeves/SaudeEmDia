import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/preventive_profile.dart';
import '../domain/preventive_record.dart';

class PreventiveRepository {
  static const _profileKey='preventive_profile_v1';
  static const _recordsKey='preventive_records_v1';
  Future<PreventiveProfile?> loadProfile() async {
    final p=await SharedPreferences.getInstance(); final raw=p.getString(_profileKey);
    if(raw==null)return null;
    try{return PreventiveProfile.fromJson(jsonDecode(raw));}catch(_){return null;}
  }
  Future<void> saveProfile(PreventiveProfile profile) async {
    final p=await SharedPreferences.getInstance(); await p.setString(_profileKey,jsonEncode(profile.toJson()));
  }
  Future<List<PreventiveRecord>> loadRecords() async {
    final p=await SharedPreferences.getInstance(); final raw=p.getString(_recordsKey);
    if(raw==null)return [];
    try{return (jsonDecode(raw) as List).map((e)=>PreventiveRecord.fromJson(Map<String,dynamic>.from(e))).toList();}
    catch(_){return [];}
  }
  Future<void> saveRecords(List<PreventiveRecord> records) async {
    final p=await SharedPreferences.getInstance(); await p.setString(_recordsKey,jsonEncode(records.map((e)=>e.toJson()).toList()));
  }
  Future<Set<String>> loadDeletedIds() async {
    final p=await SharedPreferences.getInstance(); return (p.getStringList('preventive_deleted_ids_v1') ?? <String>[]).toSet();
  }
  Future<void> saveDeletedIds(Set<String> ids) async {
    final p=await SharedPreferences.getInstance(); await p.setStringList('preventive_deleted_ids_v1',ids.toList());
  }
}
