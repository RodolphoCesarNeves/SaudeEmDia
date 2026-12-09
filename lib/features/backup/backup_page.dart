import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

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

  Future<void> _export() async {
    setState(() => _working = true);
    try {
      final json = await _service.createBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(json));
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Salvar backup do Saúde em Dia',
        fileName: 'saude_em_dia_backup_$stamp.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );
      if (path != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup JSON exportado com sucesso. Guarde o arquivo fora do celular.')),
        );
      }
    } catch (error) {
      _message('Não foi possível exportar o backup: $error', error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _import({required bool merge}) async {
    final selected = await FilePicker.platform.pickFiles(
      dialogTitle: 'Selecionar backup do Saúde em Dia',
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
      allowMultiple: false,
    );
    if (selected == null || selected.files.isEmpty) return;
    final bytes = selected.files.single.bytes;
    if (bytes == null) {
      _message('Não foi possível ler o arquivo selecionado.', error: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(merge ? 'Sincronizar dados?' : 'Restaurar backup?'),
        content: Text(merge
          ? 'Os registros de consultas, exames, medicamentos, prevenção e favoritos serão mesclados pelo identificador. Para o perfil preventivo e de suplementação, prevalecerão os dados do arquivo.'
          : 'A restauração substituirá os dados atualmente salvos neste aplicativo pelos dados do arquivo selecionado. Exporte o estado atual antes de continuar, se quiser mantê-lo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(merge ? 'Sincronizar' : 'Restaurar')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    try {
      final count = await _service.restoreBackupJson(utf8.decode(bytes), merge: merge);
      if (!mounted) return;
      widget.onRestored();
      _message(merge ? 'Sincronização concluída. $count conjuntos de dados foram atualizados.' : 'Backup restaurado. $count conjuntos de dados foram recuperados.');
    } catch (error) {
      _message('Restauração cancelada: $error', error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _message(String value, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), backgroundColor: error ? Colors.red.shade700 : null),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Backup e restauração')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.cloud_done_outlined, size: 32),
            SizedBox(height: 10),
            Text('Proteja seus dados de saúde', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('Crie um arquivo JSON com seus cadastros para restaurá-los após trocar ou reinstalar o celular.'),
          ]),
        ),
        const SizedBox(height: 18),
        Card(child: ListTile(
          leading: const Icon(Icons.file_download_outlined, size: 30),
          title: const Text('Exportar backup JSON'),
          subtitle: const Text('Salva uma cópia completa dos dados deste aparelho em um arquivo .json.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _working ? null : _export,
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.restore_page_outlined, size: 30),
          title: const Text('Importar e restaurar backup'),
          subtitle: const Text('Substitui os dados locais pelo conteúdo do arquivo JSON.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _working ? null : () => _import(merge: false),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.sync_rounded, size: 30),
          title: const Text('Sincronizar com outro backup'),
          subtitle: const Text('Mescla registros por identificador, sem apagar os registros locais diferentes.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _working ? null : () => _import(merge: true),
        )),
        if (_working) const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 12),
        const _BackupNotice(),
      ],
    ),
  );
}

class _BackupNotice extends StatelessWidget {
  const _BackupNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Importante', style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(height: 6),
      Text('• Exporte o backup regularmente e guarde-o no Google Drive, computador ou outro local seguro.'),
      Text('• Restaurar substitui os dados locais. Sincronizar mescla registros; dados de perfil são atualizados pelo arquivo importado.'),
      Text('• Laudos PDF disponíveis no aparelho são incluídos no JSON.'),
      Text('• O arquivo contém informações pessoais e de saúde. Mantenha-o protegido e não o compartilhe publicamente.'),
      Text('• A sincronização é manual por arquivo JSON; não existe sincronização automática em nuvem.'),
    ]),
  );
}
