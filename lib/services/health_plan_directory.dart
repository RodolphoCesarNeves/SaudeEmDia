import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Directory local de planos informados pelo usuário. Não representa uma base
/// oficial de cobertura ou confirmação de credenciamento.
class HealthPlanDirectory {
  static const _key = 'health_plan_directory_v1';

  Future<List<Map<String, dynamic>>> loadEntries() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEntry({
    required String name,
    required String location,
    required List<String> acceptedHealthPlans,
    String professional = '',
    String specialty = '',
  }) async {
    final normalizedName = name.trim();
    final normalizedLocation = location.trim();
    final normalizedProfessional = professional.trim();
    if (normalizedName.isEmpty && normalizedProfessional.isEmpty) return;

    final entries = await loadEntries();
    final identity = normalizedProfessional.isNotEmpty
        ? normalizedProfessional.toLowerCase()
        : normalizedName.toLowerCase();
    final key = '$identity|${normalizedLocation.toLowerCase()}';
    entries.removeWhere((entry) {
      final existingProfessional = (entry['professional'] ?? '').toString().trim().toLowerCase();
      final existingName = (entry['name'] ?? '').toString().trim().toLowerCase();
      final existingIdentity = existingProfessional.isNotEmpty ? existingProfessional : existingName;
      final existingLocation = (entry['location'] ?? '').toString().trim().toLowerCase();
      return '$existingIdentity|$existingLocation' == key;
    });

    entries.add({
      'id': key,
      'name': normalizedName,
      'location': normalizedLocation,
      'professional': normalizedProfessional,
      'specialty': specialty.trim(),
      'acceptedHealthPlans': acceptedHealthPlans.map((plan) => plan.trim())
          .where((plan) => plan.isNotEmpty).toSet().toList(),
      'updatedAt': DateTime.now().toIso8601String(),
      'source': 'Informado pelo usuário',
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(entries));
  }
}
