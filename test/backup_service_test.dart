import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/services/backup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('exporta e restaura todas as preferências locais em JSON', () async {
    SharedPreferences.setMockInitialValues({
      'appointments_v1': jsonEncode([
        {'id': 'a1', 'name': 'Consulta', 'date': '2026-12-10T09:00:00.000'}
      ]),
      'preventive_profile_v1': jsonEncode({'sex': 'Feminino', 'hasCervix': true}),
      'provider_favorites_v1': jsonEncode([
        {'cnes': '123', 'name': 'Unidade de Saúde'}
      ]),
      'appointment_notifications_enabled': true,
      'preventive_deleted_ids_v1': <String>['old-1'],
      'supplement_profile_v1': jsonEncode({'activity': 'Ativo'}),
    });

    final service = BackupService();
    final backup = await service.createBackupJson();
    final decoded = jsonDecode(backup) as Map<String, dynamic>;

    expect(decoded['format'], BackupService.format);
    expect(decoded['version'], BackupService.version);
    expect(decoded['preferences'], isA<Map>());

    SharedPreferences.setMockInitialValues({
      'appointments_v1': 'dados novos que serão substituídos',
      'temporary_key': 'remover',
    });

    final restoredCount = await service.restoreBackupJson(backup);
    final prefs = await SharedPreferences.getInstance();

    expect(restoredCount, 6);
    expect(prefs.getString('appointments_v1'), contains('Consulta'));
    expect(prefs.getString('preventive_profile_v1'), contains('Feminino'));
    expect(prefs.getString('provider_favorites_v1'), contains('Unidade de Saúde'));
    expect(prefs.getBool('appointment_notifications_enabled'), isTrue);
    expect(prefs.getStringList('preventive_deleted_ids_v1'), ['old-1']);
    expect(prefs.getString('supplement_profile_v1'), contains('Ativo'));
    expect(prefs.containsKey('temporary_key'), isFalse);
  });

  test('rejeita arquivo de outro formato sem apagar dados existentes', () async {
    SharedPreferences.setMockInitialValues({'keep': 'preservar'});
    final service = BackupService();

    await expectLater(
      service.restoreBackupJson(jsonEncode({
        'format': 'outro_app',
        'version': 1,
        'preferences': <String, dynamic>{},
      })),
      throwsFormatException,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('keep'), 'preservar');
  });

  test('rejeita versão desconhecida sem alterar preferências', () async {
    SharedPreferences.setMockInitialValues({'keep': 'preservar'});
    final service = BackupService();

    await expectLater(
      service.restoreBackupJson(jsonEncode({
        'format': BackupService.format,
        'version': 999,
        'preferences': <String, dynamic>{},
      })),
      throwsFormatException,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('keep'), 'preservar');
  });

  test('sincroniza listas mesclando registros sem duplicar identificadores', () async {
    SharedPreferences.setMockInitialValues({
      'appointments_v1': jsonEncode([
        {'id': 'local-1', 'name': 'Consulta local'},
        {'id': 'shared-1', 'name': 'Versão local'},
      ]),
      'provider_favorites_v1': jsonEncode([
        {'cnes': '111', 'name': 'Unidade local', 'city': 'Cidade', 'uf': 'PB'},
      ]),
      'preventive_profile_v1': jsonEncode({'sex': 'Masculino'}),
    });

    final backup = jsonEncode({
      'format': BackupService.format,
      'version': BackupService.version,
      'preferences': {
        'appointments_v1': jsonEncode([
          {'id': 'shared-1', 'name': 'Versão do backup'},
          {'id': 'remote-1', 'name': 'Consulta remota'},
        ]),
        'provider_favorites_v1': jsonEncode([
          {'cnes': '222', 'name': 'Unidade remota', 'city': 'Outra', 'uf': 'PB'},
        ]),
        'preventive_profile_v1': jsonEncode({'sex': 'Feminino'}),
      },
      'examPdfAttachments': <String, dynamic>{},
    });

    await BackupService().restoreBackupJson(backup, merge: true);
    final prefs = await SharedPreferences.getInstance();
    final appointments = jsonDecode(prefs.getString('appointments_v1')!) as List;
    final favorites = jsonDecode(prefs.getString('provider_favorites_v1')!) as List;

    expect(appointments, hasLength(3));
    expect(appointments.firstWhere((e) => e['id'] == 'shared-1')['name'], 'Versão local');
    expect(favorites, hasLength(2));
    expect(prefs.getString('preventive_profile_v1'), contains('Masculino'));
  });
  test('importa perfil preventivo do backup quando ainda não existe localmente', () async {
    SharedPreferences.setMockInitialValues({
      'appointments_v1': jsonEncode([
        {'id': 'local-1', 'name': 'Consulta local'},
      ]),
    });
    final backup = jsonEncode({
      'format': BackupService.format,
      'version': BackupService.version,
      'preferences': {
        'preventive_profile_v1': jsonEncode({'sex': 'Feminino'}),
      },
      'examPdfAttachments': <String, dynamic>{},
    });

    await BackupService().restoreBackupJson(backup, merge: true);
    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getString('preventive_profile_v1'), contains('Feminino'));
    expect(prefs.getString('appointments_v1'), contains('local-1'));
  });

  test('exporta e sincroniza perfil do usuário, agenda e favoritos de médicos', () async {
    SharedPreferences.setMockInitialValues({
      'user_profile_v1': jsonEncode({'name': 'Ana', 'phone': '11999990000'}),
      'appointments_v1': jsonEncode([
        {'id': 'appt-local', 'name': 'Consulta local'},
      ]),
      'doctor_specialty_favorites_v1': jsonEncode([
        {'doctor': 'Dr. Local', 'specialty': 'Cardiologia', 'clinic': 'Clínica A', 'whatsapp': '111', 'phone': '222'},
      ]),
    });
    final backup = await BackupService().createBackupJson();
    final exported = jsonDecode(backup) as Map<String, dynamic>;
    final exportedPrefs = exported['preferences'] as Map<String, dynamic>;
    expect(exportedPrefs.containsKey('user_profile_v1'), isTrue);
    expect(exportedPrefs.containsKey('appointments_v1'), isTrue);
    expect(exportedPrefs.containsKey('doctor_specialty_favorites_v1'), isTrue);

    SharedPreferences.setMockInitialValues({
      'appointments_v1': jsonEncode([
        {'id': 'appt-device', 'name': 'Consulta do aparelho'},
      ]),
      'doctor_specialty_favorites_v1': jsonEncode([
        {'doctor': 'Dr. Outro', 'specialty': 'Pediatria', 'clinic': 'Clínica B'},
      ]),
    });
    await BackupService().restoreBackupJson(backup, merge: true);
    final prefs = await SharedPreferences.getInstance();
    final profile = jsonDecode(prefs.getString('user_profile_v1')!) as Map;
    final appointments = jsonDecode(prefs.getString('appointments_v1')!) as List;
    final favorites = jsonDecode(prefs.getString('doctor_specialty_favorites_v1')!) as List;
    expect(profile['name'], 'Ana');
    expect(appointments.map((e) => e['id']), containsAll(['appt-local', 'appt-device']));
    expect(favorites.map((e) => e['doctor']), containsAll(['Dr. Local', 'Dr. Outro']));
  });

  test('mesclagem preserva o PDF local quando o exame já existe', () async {
    final temp = await Directory.systemTemp.createTemp('saude-em-dia-test-');
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
      await temp.delete(recursive: true);
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => temp.path,
    );

    final localPdf = File('${temp.path}/laudo-local.pdf');
    await localPdf.writeAsString('PDF LOCAL');
    SharedPreferences.setMockInitialValues({
      'exam_results_history_v1': jsonEncode([
        {'id': 'exam-1', 'name': 'Hemograma', 'pdfPath': localPdf.path},
      ]),
    });

    final backup = jsonEncode({
      'format': BackupService.format,
      'version': BackupService.version,
      'preferences': {
        'exam_results_history_v1': jsonEncode([
          {'id': 'exam-1', 'name': 'Hemograma do backup', 'pdfPath': ''},
        ]),
      },
      'examPdfAttachments': {
        'exam-1': {
          'fileName': 'laudo-remoto.pdf',
          'contentBase64': base64Encode(utf8.encode('PDF DO BACKUP')),
        },
      },
    });

    await BackupService().restoreBackupJson(backup, merge: true);

    expect(await localPdf.readAsString(), 'PDF LOCAL');
    final prefs = await SharedPreferences.getInstance();
    final exams = jsonDecode(prefs.getString('exam_results_history_v1')!) as List;
    expect(exams.single['pdfPath'], localPdf.path);
  });

  test('sincroniza exames do backup mesmo quando o PDF não está anexado', () async {
    final temp = await Directory.systemTemp.createTemp('saude-em-dia-no-pdf-');
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
      await temp.delete(recursive: true);
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => temp.path,
    );

    SharedPreferences.setMockInitialValues({
      'exam_results_history_v1': jsonEncode([
        {'id': 'exam-local', 'examType': 'Hemograma', 'performedAt': '2026-01-01T08:00:00.000', 'results': []},
      ]),
    });
    final backup = jsonEncode({
      'format': BackupService.format,
      'version': BackupService.version,
      'preferences': {
        'exam_results_history_v1': jsonEncode([
          {'id': 'exam-remoto', 'examType': 'Glicemia', 'performedAt': '2026-02-01T08:00:00.000', 'pdfPath': '/outro-celular/laudo.pdf', 'results': [
            {'id': 'glicose', 'name': 'Glicose', 'value': '95', 'unit': 'mg/dL', 'referenceRange': ''}
          ]},
        ]),
      },
      'examPdfAttachments': <String, dynamic>{},
    });

    await BackupService().restoreBackupJson(backup, merge: true);
    final prefs = await SharedPreferences.getInstance();
    final exams = jsonDecode(prefs.getString('exam_results_history_v1')!) as List;
    expect(exams.map((e) => e['id']), containsAll(['exam-local', 'exam-remoto']));
    final restored = exams.singleWhere((e) => e['id'] == 'exam-remoto');
    expect(restored['pdfPath'], '');
    expect(restored['results'].single['value'], '95');
  });
}
