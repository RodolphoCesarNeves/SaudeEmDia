import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/backup_service.dart';

class BackupPage extends StatefulWidget {
  final VoidCallback onRestored;
  const BackupPage({super.key, required this.onRestored});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _service = BackupService();
  bool _working = false;
  static const _syncPathKey = 'backup_sync_file_path';

  Future<File?> _savedSyncFile() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_syncPathKey);
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    return await file.exists() ? file : null;
  }

  Future<void> _rememberSyncFile(Uint8List bytes, String name) async {
    final directory = await getApplicationDocumentsDirectory();
    final safeName = name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final file = File('${directory.path}/sync_backup_$safeName');
    await file.writeAsBytes(bytes, flush: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_syncPathKey, file.path);
  }

  Future<void> _chooseSyncFile() async {
    final selected = await FilePicker.pickFile(
      dialogTitle: 'Selecionar arquivo para sincronização',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (selected == null || !mounted) return;
    try {
      final bytes = await selected.readAsBytes();
      await _rememberSyncFile(bytes, selected.name);
      if (mounted) _message('Arquivo de sincronização atualizado: ${selected.name}');
    } catch (error) {
      if (mounted) _message('Não foi possível guardar o arquivo: $error', error: true);
    }
  }

  Future<void> _export() async {
    setState(() => _working = true);
    try {
      final json = await _service.createBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(json));
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Salvar backup do Saúde em Dia',
        fileName: 'saude_em_dia_backup_$stamp.json',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (!mounted) return;
      if (saved != null) {
        _message(
          'Backup JSON exportado com sucesso. Guarde o arquivo fora do celular.',
          color: const Color(0xFF18794E),
        );
      }
    } catch (error) {
      if (!mounted) return;
      _message('Não foi possível exportar o backup: $error', error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _import({required bool merge}) async {
    PlatformFile? selected;
    File? savedFile;
    if (merge) savedFile = await _savedSyncFile();
    if (savedFile == null) {
      selected = await FilePicker.pickFile(
        dialogTitle: 'Selecionar backup do Saúde em Dia',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (!mounted || selected == null) return;
    }

    Uint8List bytes;
    try {
      bytes = savedFile != null ? await savedFile.readAsBytes() : await selected!.readAsBytes();
    } catch (error) {
      if (!mounted) return;
      _message('Não foi possível ler o arquivo selecionado: $error', error: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(merge ? 'Sincronizar dados?' : 'Restaurar backup?'),
        content: Text(merge
          ? 'Os registros de consultas, exames, medicamentos, prevenção e favoritos serão mesclados pelo identificador. Os perfis preventivo e de suplementação já existentes neste aparelho serão preservados; os dados do arquivo serão usados somente se o perfil local ainda não existir.'
          : 'A restauração substituirá os dados atualmente salvos neste aplicativo pelos dados do arquivo selecionado. Exporte o estado atual antes de continuar, se quiser mantê-lo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: Icon(merge ? Icons.sync_rounded : Icons.restore_rounded),
            label: Text(merge ? 'Sincronizar' : 'Restaurar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    try {
      final count = await _service.restoreBackupJson(utf8.decode(bytes), merge: merge);
      if (savedFile == null && selected != null) {
        await _rememberSyncFile(bytes, selected.name);
      }
      if (!mounted) return;
      widget.onRestored();
      _message(
        merge
          ? 'Sincronização concluída. $count conjuntos de dados foram atualizados.'
          : 'Backup restaurado. $count conjuntos de dados foram recuperados.',
        color: const Color(0xFF18794E),
      );
    } catch (error) {
      if (!mounted) return;
      _message('Operação cancelada: $error', error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _message(String value, {bool error = false, Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(value)),
          ],
        ),
        backgroundColor: color ?? (error ? const Color(0xFFB42318) : const Color(0xFF18794E)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Backup e restauração')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF075B68), Color(0xFF0B9A9A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 34),
                    SizedBox(height: 12),
                    Text(
                      'Seus dados de saúde protegidos.',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Faça cópias regulares para recuperar seu histórico mesmo depois de trocar ou reinstalar o aplicativo.',
                      style: TextStyle(color: Colors.white, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _BackupActionCard(
                icon: Icons.file_download_rounded,
                title: 'Exportar backup JSON',
                description: 'Criar um arquivo com os dados e laudos disponíveis neste aparelho.',
                buttonLabel: 'EXPORTAR AGORA',
                color: const Color(0xFF1769AA),
                onPressed: _working ? null : _export,
              ),
              const SizedBox(height: 12),
              _BackupActionCard(
                icon: Icons.settings_backup_restore_rounded,
                title: 'Restaurar backup',
                description: 'Recuperar os dados de um arquivo JSON. Os dados atuais serão substituídos.',
                buttonLabel: 'ESCOLHER ARQUIVO',
                color: const Color(0xFF6B4EB3),
                onPressed: _working ? null : () => _import(merge: false),
                outlined: true,
              ),
              const SizedBox(height: 12),
              _BackupActionCard(
                icon: Icons.sync_rounded,
                title: 'Sincronizar backup',
                description: 'Mesclar registros de outro aparelho sem apagar registros locais diferentes.',
                buttonLabel: 'SINCRONIZAR AGORA',
                color: const Color(0xFF18794E),
                onPressed: _working ? null : () => _import(merge: true),
                outlined: true,
              ),
              TextButton.icon(
                onPressed: _working ? null : _chooseSyncFile,
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Escolher outro arquivo de sincronização'),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.tertiary.withValues(alpha: 0.25)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.shield_outlined),
                      SizedBox(width: 8),
                      Text('O que fica protegido', style: TextStyle(fontWeight: FontWeight.w800)),
                    ]),
                    SizedBox(height: 9),
                    Text('• Perfil pessoal e preventivo, consultas e agenda.'),
                    Text('• Resultados de exames, gráficos e laudos PDF existentes.'),
                    Text('• Medicamentos, favoritos e suplementação.'),
                    Text('• Preferências e configurações locais do aplicativo.'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _BackupNotice(),
            ],
          ),
          if (_working)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.18),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 14),
                          Text('Processando backup...', style: Theme.of(context).textTheme.titleSmall),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BackupActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final Color color;
  final VoidCallback? onPressed;
  final bool outlined;

  const _BackupActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.color,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 27),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 9),
          Text(description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: outlined
              ? OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: Icon(icon),
                  label: Text(buttonLabel),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color, width: 1.5),
                  ),
                )
              : FilledButton.icon(
                  onPressed: onPressed,
                  icon: Icon(icon),
                  label: Text(buttonLabel),
                  style: FilledButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
                ),
          ),
        ],
      ),
    ),
  );
}

class _BackupNotice extends StatelessWidget {
  const _BackupNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cuidados importantes', style: TextStyle(fontWeight: FontWeight.w800)),
        SizedBox(height: 7),
        Text('• Exporte o backup regularmente e guarde uma cópia no Google Drive, computador ou outro local seguro.'),
        Text('• Restaurar substitui os dados locais; sincronizar mescla registros.'),
        Text('• O arquivo contém informações pessoais e de saúde. Proteja-o e não o compartilhe publicamente.'),
        Text('• A sincronização é manual por arquivo JSON; não é automática em nuvem.'),
      ],
    ),
  );
}
