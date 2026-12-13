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
    whatsapp: '${json['whatsapp'] ?? ''}',
    phone: '${json['phone'] ?? ''}',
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
      // Remove registros duplicados de backups antigos usando a identidade médico + especialidade.
      final unique = <String, DoctorSpecialtyFavorite>{};
      for (final item in decoded.whereType<Map>()) {
        final favorite = DoctorSpecialtyFavorite.fromJson(Map<String, dynamic>.from(item));
        if (favorite.doctor.trim().isEmpty || favorite.specialty.trim().isEmpty) continue;
        unique[idFor(favorite)] = favorite;
      }
      return unique.values.toList();
    } catch (_) { return []; }
  }

  Future<bool> contains(DoctorSpecialtyFavorite favorite) async {
    final id = idFor(favorite);
    return (await load()).any((item) => idFor(item) == id);
  }

  /// Adiciona o favorito de forma idempotente: repetir a ação nunca cria cópias.
  /// Se já existir, preserva o registro e atualiza somente a clínica quando informada.
  Future<bool> addIfAbsent(DoctorSpecialtyFavorite favorite) async {
    final favorites = await load();
    final id = idFor(favorite);
    final index = favorites.indexWhere((item) => idFor(item) == id);
    final added = index < 0;
    if (added) {
      favorites.add(favorite);
    } else if (favorite.clinic.trim().isNotEmpty) {
      favorites[index] = DoctorSpecialtyFavorite(doctor: favorite.doctor, specialty: favorite.specialty, clinic: favorite.clinic.isNotEmpty ? favorite.clinic : favorites[index].clinic, whatsapp: favorite.whatsapp.isNotEmpty ? favorite.whatsapp : favorites[index].whatsapp, phone: favorite.phone.isNotEmpty ? favorite.phone : favorites[index].phone);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(favorites.map((item) => item.toJson()).toList()));
    return added;
  }

  Future<void> remove(DoctorSpecialtyFavorite favorite) async {
    final favorites = await load();
    final id = idFor(favorite);
    favorites.removeWhere((item) => idFor(item) == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(favorites.map((item) => item.toJson()).toList()));
  }
}
