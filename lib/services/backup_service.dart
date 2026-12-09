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
            record['pdfPath'] = '';
            continue;
          }
          final file = File(path);
          if (await file.exists()) {
            attachments[id] = {
              'fileName': (record['pdfFileName'] ?? 'laudo.pdf').toString(),
              'contentBase64': base64Encode(await file.readAsBytes()),
            };
          } else {
            record['pdfPath'] = '';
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

  Future<int> restoreBackupJson(String source) async {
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
    final values = <String, dynamic>{};
    for (final entry in rawPreferences.entries) {
      final value = entry.value;
      if (value == null || value is String || value is bool || value is int ||
          value is double || (value is List && value.every((v) => v is String))) {
        values[entry.key.toString()] = value;
      } else {
        throw FormatException('Valor inválido no campo ${entry.key}.');
      }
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

    final documents = await getApplicationDocumentsDirectory();
    final pdfDirectory = Directory('${documents.path}/saude_em_dia/laudos');
    final restoredPaths = <String, String>{};
    if (exams is List && attachments.isNotEmpty) {
      await pdfDirectory.create(recursive: true);
      for (final item in exams) {
        if (item is! Map) continue;
        final record = Map<String, dynamic>.from(item);
        final id = (record['id'] ?? '').toString();
        final attachment = attachments[id];
        if (attachment is! Map) {
          record['pdfPath'] = '';
          continue;
        }
        final data = Map<String, dynamic>.from(attachment);
        final encoded = data['contentBase64'];
        if (encoded is! String) throw FormatException('Laudo inválido para o exame $id.');
        final bytes = base64Decode(encoded);
        final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final file = File('${pdfDirectory.path}/$safeId.pdf');
        await file.writeAsBytes(bytes, flush: true);
        record['pdfPath'] = file.path;
        restoredPaths[id] = file.path;
      }
      values[_examResultsKey] = jsonEncode(exams);
    }

    final prefs = await SharedPreferences.getInstance();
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
