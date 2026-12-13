import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DoctorSpecialtyFavorite {
  final String doctor;
  final String specialty;
  final String clinic;
  const DoctorSpecialtyFavorite({required this.doctor, required this.specialty, this.clinic = ''});

  Map<String, dynamic> toJson() => {'doctor': doctor, 'specialty': specialty, 'clinic': clinic};
  factory DoctorSpecialtyFavorite.fromJson(Map<String, dynamic> json) => DoctorSpecialtyFavorite(
    doctor: '${json['doctor'] ?? ''}',
    specialty: '${json['specialty'] ?? ''}',
    clinic: '${json['clinic'] ?? ''}',
  );
}

class DoctorSpecialtyFavoritesStore {
  static const storageKey = 'doctor_specialty_favorites_v1';

  String idFor(DoctorSpecialtyFavorite favorite) =>
    'DOCTOR:${favorite.doctor.trim().toLowerCase()}|${favorite.specialty.trim().toLowerCase()}';

  Future<List<DoctorSpecialtyFavorite>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((item) =>
        DoctorSpecialtyFavorite.fromJson(Map<String, dynamic>.from(item))).toList();
    } catch (_) { return []; }
  }

  Future<bool> contains(DoctorSpecialtyFavorite favorite) async {
    final id = idFor(favorite);
    return (await load()).any((item) => idFor(item) == id);
  }

  Future<bool> toggle(DoctorSpecialtyFavorite favorite) async {
    final favorites = await load();
    final id = idFor(favorite);
    final exists = favorites.any((item) => idFor(item) == id);
    if (exists) { favorites.removeWhere((item) => idFor(item) == id); }
    else { favorites.add(favorite); }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(favorites.map((item) => item.toJson()).toList()));
    return !exists;
  }

  Future<void> remove(DoctorSpecialtyFavorite favorite) async {
    final favorites = await load();
    final id = idFor(favorite);
    favorites.removeWhere((item) => idFor(item) == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(favorites.map((item) => item.toJson()).toList()));
  }
}
