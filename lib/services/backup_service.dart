import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exporta todos os dados locais do app em um JSON versionado.
/// Laudos PDF existentes são incorporados em Base64 para sobreviverem
/// à desinstalação do aplicativo.
class BackupService {
  static const format = 'saude_em_dia_backup';
  static const version = 1;
  static const _examResultsKey = 'exam_results_history_v1';

  Future<String> createBackupJson() async {
    final prefs = await SharedPreferences.getInstance();
    final values = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      final value = prefs.get(key);
      if (value is String || value is bool || value is int || value is double) {
        values[key] = value;
      } else if (value is List<String>) {
        values[key] = value;
      } else if (value != null) {
        throw FormatException('Tipo de dado não suportado no backup: $key');
      }
    }

    final attachments = <String, dynamic>{};
    final examRaw = values[_examResultsKey];
    if (examRaw is String && examRaw.isNotEmpty) {
      final exams = jsonDecode(examRaw);
      if (exams is List) {
        for (final item in exams) {
          if (item is! Map) continue;
          final record = Map<String, dynamic>.from(item);
          final id = (record['id'] ?? '').toString();
          final path = (record['pdfPath'] ?? '').toString();
          if (id.isEmpty || path.isEmpty) {
            item['pdfPath'] = '';
            continue;
          }
          final file = File(path);
          if (await file.exists()) {
            attachments[id] = {
              'fileName': (record['pdfFileName'] ?? 'laudo.pdf').toString(),
              'contentBase64': base64Encode(await file.readAsBytes()),
            };
          } else {
            item['pdfPath'] = '';
          }
        }
        values[_examResultsKey] = jsonEncode(exams);
      }
    }

    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': values,
      'examPdfAttachments': attachments,
    });
  }

  DateTime? _updatedAt(Map<String, dynamic> record) {
    for (final key in ['updatedAt', 'updated_at', 'modifiedAt', 'modified_at']) {
      final value = record[key];
      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed.toUtc();
      }
    }
    return null;
  }

  bool _incomingIsNewer(
    Map<String, dynamic> local,
    Map<String, dynamic> incoming,
  ) {
    final localDate = _updatedAt(local);
    final incomingDate = _updatedAt(incoming);
    // Sem timestamps confiáveis, preservar o registro que já estava no aparelho.
    return localDate != null &&
        incomingDate != null &&
        incomingDate.isAfter(localDate);
  }

  Future<int> restoreBackupJson(String source, {bool merge = false}) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map) throw const FormatException('Arquivo JSON inválido.');
    final backup = Map<String, dynamic>.from(decoded);
    if (backup['format'] != format) {
      throw const FormatException('Este arquivo não é um backup do Saúde em Dia.');
    }
    if (backup['version'] != version) {
      throw FormatException('Versão de backup não suportada: ${backup['version']}.');
    }
    final rawPreferences = backup['preferences'];
    if (rawPreferences is! Map) {
      throw const FormatException('O backup não contém os dados do aplicativo.');
    }

    // Valida todos os tipos antes de apagar ou substituir qualquer dado.
    final importedValues = <String, dynamic>{};
    for (final entry in rawPreferences.entries) {
      final value = entry.value;
      if (value == null || value is String || value is bool || value is int ||
          value is double || (value is List && value.every((v) => v is String))) {
        importedValues[entry.key.toString()] = value;
      } else {
        throw FormatException('Valor inválido no campo ${entry.key}.');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final currentExamIds = <String>{};
    final values = <String, dynamic>{};
    if (merge) {
      for (final key in prefs.getKeys()) {
        values[key] = prefs.get(key);
      }
      final currentExams = values[_examResultsKey];
      if (currentExams is String && currentExams.isNotEmpty) {
        final list = jsonDecode(currentExams);
        if (list is List) {
          for (final item in list) {
            if (item is Map && item['id'] != null) currentExamIds.add(item['id'].toString());
          }
        }
      }
      values.addAll(importedValues);
      // Perfis representam a configuração ativa deste aparelho. Durante
      // sincronização, não substituir silenciosamente o perfil local por
      // um snapshot de outro dispositivo; importar apenas se ainda não existir.
      for (final key in ['preventive_profile_v1', 'supplement_profile_v1']) {
        final localValue = prefs.get(key);
        if (localValue != null) values[key] = localValue;
      }
      for (final key in [
        'appointments_v1',
        _examResultsKey,
        'medication_history_v1',
        'preventive_records_v1',
        'provider_favorites_v1',
        'doctor_specialty_favorites_v1',
      ]) {
        final localRaw = prefs.getString(key);
        final importedRaw = importedValues[key];
        if (importedRaw is! String || importedRaw.isEmpty) continue;
        final incoming = jsonDecode(importedRaw);
        if (incoming is! List) throw FormatException('Lista inválida no campo $key.');
        final local = localRaw == null || localRaw.isEmpty ? <dynamic>[] : jsonDecode(localRaw);
        if (local is! List) throw FormatException('Dados locais inválidos no campo $key.');
        final merged = <String, Map<String, dynamic>>{};
        for (final item in [...local, ...incoming]) {
          if (item is! Map) continue;
          final record = Map<String, dynamic>.from(item);
          final id = key == 'provider_favorites_v1'
              ? ((record['cnes'] ?? '').toString().isNotEmpty
                  ? 'CNES:${record['cnes']}'
                  : 'MANUAL:${record['name']}|${record['city']}|${record['uf']}')
              : key == 'doctor_specialty_favorites_v1'
                  ? 'DOCTOR:${(record['doctor'] ?? '').toString().trim().toLowerCase()}|${(record['specialty'] ?? '').toString().trim().toLowerCase()}'
                  : (record['id'] ?? '').toString();
          if (id.isEmpty || (key == 'doctor_specialty_favorites_v1' && id == 'DOCTOR:|')) continue;
          final existing = merged[id];
          if (existing == null || _incomingIsNewer(existing, record)) {
            merged[id] = record;
          }
        }
        values[key] = jsonEncode(merged.values.toList());
      }
      final deleted = <String>{
        ...(prefs.getStringList('preventive_deleted_ids_v1') ?? const <String>[]),
        ...((importedValues['preventive_deleted_ids_v1'] as List?)?.whereType<String>() ?? const <String>[]),
      };
      if (deleted.isNotEmpty) values['preventive_deleted_ids_v1'] = deleted.toList();
    } else {
      values.addAll(importedValues);
    }

    final attachmentMap = backup['examPdfAttachments'];
    final attachments = attachmentMap is Map
        ? Map<String, dynamic>.from(attachmentMap)
        : <String, dynamic>{};
    final examsRaw = values[_examResultsKey];
    final exams = examsRaw is String && examsRaw.isNotEmpty
        ? jsonDecode(examsRaw)
        : null;
    if (exams != null && exams is! List) {
      throw const FormatException('Histórico de exames inválido no backup.');
    }

    if (exams is List) {
      final documents = await getApplicationDocumentsDirectory();
      final pdfDirectory = Directory('${documents.path}/saude_em_dia/laudos');
      await pdfDirectory.create(recursive: true);
      for (final item in exams) {
        if (item is! Map) continue;
        final record = Map<String, dynamic>.from(item);
        final id = (record['id'] ?? '').toString();
        if (id.isEmpty) {
          item['pdfPath'] = '';
          continue;
        }
        // Na mesclagem, exames locais mantêm seu arquivo físico e caminho.
        if (merge && currentExamIds.contains(id)) continue;
        final attachment = attachments[id];
        if (attachment is! Map) {
          // O caminho do celular que exportou não existe no aparelho atual.
          // Preservamos o resultado e removemos somente a referência ao PDF.
          item['pdfPath'] = '';
          continue;
        }
        final data = Map<String, dynamic>.from(attachment);
        final encoded = data['contentBase64'];
        if (encoded is! String || encoded.isEmpty) {
          item['pdfPath'] = '';
          continue;
        }
        try {
          final bytes = base64Decode(encoded);
          final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
          final file = File('${pdfDirectory.path}/$safeId.pdf');
          await file.writeAsBytes(bytes, flush: true);
          item['pdfPath'] = file.path;
        } on FormatException {
          item['pdfPath'] = '';
        }
      }
      values[_examResultsKey] = jsonEncode(exams);
    }

    // O backup representa o estado completo deste aplicativo.
    for (final key in prefs.getKeys()) {
      await prefs.remove(key);
    }
    for (final entry in values.entries) {
      final value = entry.value;
      if (value is String) {
        await prefs.setString(entry.key, value);
      } else if (value is bool) {
        await prefs.setBool(entry.key, value);
      } else if (value is int) {
        await prefs.setInt(entry.key, value);
      } else if (value is double) {
        await prefs.setDouble(entry.key, value);
      } else if (value is List) {
        await prefs.setStringList(entry.key, value.cast<String>());
      }
    }
    return values.length;
  }
}
