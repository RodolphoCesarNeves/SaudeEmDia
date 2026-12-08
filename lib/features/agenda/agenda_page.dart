import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/appointment_notification_service.dart';

enum AppointmentState { planned, completed, missed }

/// Mantém compatibilidade com backups antigos que armazenavam somente a data.
DateTime parseAppointmentDate(String value) {
  final parsed = DateTime.parse(value);
  if (RegExp(r'^\\d{4}-\\d{2}-\\d{2}
class _Entry {
  final String id;
  String name, type, place, doctor;
  DateTime date;
  AppointmentState state;

  _Entry({
    required this.id,
    required this.name,
    required this.type,
    required this.place,
    required this.doctor,
    required this.date,
    required this.state,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'place': place,
        'doctor': doctor,
        'date': date.toIso8601String(),
        'state': state.name,
      };

  factory _Entry.fromJson(Map<String, dynamic> j) => _Entry(
        id: j['id'],
        name: j['name'],
        type: j['type'],
        place: j['place'] ?? '',
        doctor: j['doctor'] ?? '',
        date: parseAppointmentDate(j['date']),
        state: AppointmentState.values.firstWhere(
          (s) => s.name == j['state'],
          orElse: () => AppointmentState.planned,
        ),
      );
}

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});
  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  static const _key = 'appointments_v1';
  static const _notificationsKey = 'appointment_notifications_enabled';
  final entries = <_Entry>[];
  bool loading = true;
  bool notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    notificationsEnabled = prefs.getBool(_notificationsKey) ?? false;
    if (raw != null) {
      try {
        entries.addAll((jsonDecode(raw) as List)
            .map((e) => _Entry.fromJson(Map<String, dynamic>.from(e))));
      } catch (_) {}
    }
    if (notificationsEnabled) await _syncNotifications();
    if (mounted) setState(() => loading = false);
  }

  Future<void> _syncNotifications() async {
    final service = AppointmentNotificationService.instance;
    for (final entry in entries) {
      if (notificationsEnabled && entry.state == AppointmentState.planned) {
        await service.schedule(
          id: entry.id,
          title: entry.name,
          type: entry.type,
          date: entry.date,
          doctor: entry.doctor,
          place: entry.place,
        );
      } else {
        await service.cancel(entry.id);
      }
    }
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    if (enabled) {
      final granted =
          await AppointmentNotificationService.instance.requestPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permita notificações nas configurações do celular para ativar os lembretes.'),
            ),
          );
        }
        return;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
    if (!mounted) return;
    setState(() => notificationsEnabled = enabled);
    await _syncNotifications();
    if (mounted && enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lembretes ativados: um dia antes e no dia do compromisso.'),
        ),
      );
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
    await _syncNotifications();
    if (mounted) setState(() {});
  }

  Future<void> _edit({_Entry? entry}) async {
    final name = TextEditingController(text: entry?.name ?? '');
    final place = TextEditingController(text: entry?.place ?? '');
    final doctor = TextEditingController(text: entry?.doctor ?? '');
    var type = entry?.type ?? 'Consulta';
    final initial = entry?.date ?? DateTime.now().add(const Duration(days: 1));
    var date = DateTime(initial.year, initial.month, initial.day);
    var time = TimeOfDay.fromDateTime(initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(entry == null ? 'Novo compromisso' : 'Editar compromisso'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Consulta, exame ou vacina'),
                ),
                TextField(
                  controller: doctor,
                  decoration: const InputDecoration(labelText: 'Médico / profissional'),
                ),
                TextField(
                  controller: place,
                  decoration: const InputDecoration(labelText: 'Local / laboratório'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  items: ['Consulta', 'Exame', 'Vacina']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setD(() => type = v ?? type),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) {
                      setD(() => date = DateTime(d.year, d.month, d.day));
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final selected = await showTimePicker(
                      context: ctx,
                      initialTime: time,
                      helpText: 'Escolha o horário do compromisso',
                    );
                    if (selected != null) setD(() => time = selected);
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text('Horário: ${time.format(ctx)}'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      if (entry == null) {
        entries.add(_Entry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name.text.trim(),
          type: type,
          place: place.text.trim(),
          doctor: doctor.text.trim(),
          date: DateTime(date.year, date.month, date.day, time.hour, time.minute),
          state: AppointmentState.planned,
        ));
      } else {
        entry
          ..name = name.text.trim()
          ..type = type
          ..place = place.text.trim()
          ..doctor = doctor.text.trim()
          ..date = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      }
      await _save();
    }
  }

  Future<void> _delete(_Entry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir compromisso?'),
        content: Text('Deseja excluir "${e.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (yes == true) {
      entries.removeWhere((x) => x.id == e.id);
      await AppointmentNotificationService.instance.cancel(e.id);
      await _save();
    }
  }

  Widget _entryCard(_Entry e) {
    final color = e.state == AppointmentState.completed
        ? Colors.green
        : e.state == AppointmentState.missed
            ? Colors.red
            : Colors.orange;
    final label = e.state == AppointmentState.completed
        ? 'Realizada'
        : e.state == AppointmentState.missed
            ? 'Não realizada'
            : 'Agendada';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') _edit(entry: e);
                  if (v == 'delete') _delete(e);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Excluir')),
                ],
              ),
            ],
          ),
          Text('${e.type} • ${e.doctor}', style: const TextStyle(color: Colors.blueGrey)),
          Text(e.place, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.event, color: color, size: 18),
              const SizedBox(width: 6),
              Text('${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year} • ${e.date.hour.toString().padLeft(2, '0')}:${e.date.minute.toString().padLeft(2, '0')}'),
              const Spacer(),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.planned);
                    _save();
                  },
                  child: const Text('Pendente'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.completed);
                    _save();
                  },
                  child: const Text('Realizada'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.missed);
                    _save();
                  },
                  child: const Text('Não realizada'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: SwitchListTile(
                      value: notificationsEnabled,
                      onChanged: _setNotificationsEnabled,
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Lembretes de compromissos'),
                      subtitle: const Text('Receber alerta um dia antes e no dia da consulta, exame ou vacina.'),
                    ),
                  ),
                  Expanded(
                    child: entries.isEmpty
                        ? const Center(child: Text('Nenhum compromisso cadastrado.'))
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: entries.map(_entryCard).toList(),
                          ),
                  ),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _edit,
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
      );
}
).hasMatch(value)) {
    return DateTime(parsed.year, parsed.month, parsed.day, 9);
  }
  return parsed;
}

class _Entry {
  final String id;
  String name, type, place, doctor;
  DateTime date;
  AppointmentState state;

  _Entry({
    required this.id,
    required this.name,
    required this.type,
    required this.place,
    required this.doctor,
    required this.date,
    required this.state,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'place': place,
        'doctor': doctor,
        'date': date.toIso8601String(),
        'state': state.name,
      };

  factory _Entry.fromJson(Map<String, dynamic> j) => _Entry(
        id: j['id'],
        name: j['name'],
        type: j['type'],
        place: j['place'] ?? '',
        doctor: j['doctor'] ?? '',
        date: DateTime.parse(j['date']),
        state: AppointmentState.values.firstWhere(
          (s) => s.name == j['state'],
          orElse: () => AppointmentState.planned,
        ),
      );
}

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});
  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  static const _key = 'appointments_v1';
  static const _notificationsKey = 'appointment_notifications_enabled';
  final entries = <_Entry>[];
  bool loading = true;
  bool notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    notificationsEnabled = prefs.getBool(_notificationsKey) ?? false;
    if (raw != null) {
      try {
        entries.addAll((jsonDecode(raw) as List)
            .map((e) => _Entry.fromJson(Map<String, dynamic>.from(e))));
      } catch (_) {}
    }
    if (notificationsEnabled) await _syncNotifications();
    if (mounted) setState(() => loading = false);
  }

  Future<void> _syncNotifications() async {
    final service = AppointmentNotificationService.instance;
    for (final entry in entries) {
      if (notificationsEnabled && entry.state == AppointmentState.planned) {
        await service.schedule(
          id: entry.id,
          title: entry.name,
          type: entry.type,
          date: entry.date,
          doctor: entry.doctor,
          place: entry.place,
        );
      } else {
        await service.cancel(entry.id);
      }
    }
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    if (enabled) {
      final granted =
          await AppointmentNotificationService.instance.requestPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permita notificações nas configurações do celular para ativar os lembretes.'),
            ),
          );
        }
        return;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
    if (!mounted) return;
    setState(() => notificationsEnabled = enabled);
    await _syncNotifications();
    if (mounted && enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lembretes ativados: um dia antes e no dia do compromisso.'),
        ),
      );
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
    await _syncNotifications();
    if (mounted) setState(() {});
  }

  Future<void> _edit({_Entry? entry}) async {
    final name = TextEditingController(text: entry?.name ?? '');
    final place = TextEditingController(text: entry?.place ?? '');
    final doctor = TextEditingController(text: entry?.doctor ?? '');
    var type = entry?.type ?? 'Consulta';
    final initial = entry?.date ?? DateTime.now().add(const Duration(days: 1));
    var date = DateTime(initial.year, initial.month, initial.day);
    var time = TimeOfDay.fromDateTime(initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(entry == null ? 'Novo compromisso' : 'Editar compromisso'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Consulta, exame ou vacina'),
                ),
                TextField(
                  controller: doctor,
                  decoration: const InputDecoration(labelText: 'Médico / profissional'),
                ),
                TextField(
                  controller: place,
                  decoration: const InputDecoration(labelText: 'Local / laboratório'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  items: ['Consulta', 'Exame', 'Vacina']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setD(() => type = v ?? type),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) {
                      setD(() => date = DateTime(d.year, d.month, d.day));
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final selected = await showTimePicker(
                      context: ctx,
                      initialTime: time,
                      helpText: 'Escolha o horário do compromisso',
                    );
                    if (selected != null) setD(() => time = selected);
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text('Horário: ${time.format(ctx)}'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      if (entry == null) {
        entries.add(_Entry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name.text.trim(),
          type: type,
          place: place.text.trim(),
          doctor: doctor.text.trim(),
          date: DateTime(date.year, date.month, date.day, time.hour, time.minute),
          state: AppointmentState.planned,
        ));
      } else {
        entry
          ..name = name.text.trim()
          ..type = type
          ..place = place.text.trim()
          ..doctor = doctor.text.trim()
          ..date = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      }
      await _save();
    }
  }

  Future<void> _delete(_Entry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir compromisso?'),
        content: Text('Deseja excluir "${e.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (yes == true) {
      entries.removeWhere((x) => x.id == e.id);
      await AppointmentNotificationService.instance.cancel(e.id);
      await _save();
    }
  }

  Widget _entryCard(_Entry e) {
    final color = e.state == AppointmentState.completed
        ? Colors.green
        : e.state == AppointmentState.missed
            ? Colors.red
            : Colors.orange;
    final label = e.state == AppointmentState.completed
        ? 'Realizada'
        : e.state == AppointmentState.missed
            ? 'Não realizada'
            : 'Agendada';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') _edit(entry: e);
                  if (v == 'delete') _delete(e);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Excluir')),
                ],
              ),
            ],
          ),
          Text('${e.type} • ${e.doctor}', style: const TextStyle(color: Colors.blueGrey)),
          Text(e.place, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.event, color: color, size: 18),
              const SizedBox(width: 6),
              Text('${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year} • ${e.date.hour.toString().padLeft(2, '0')}:${e.date.minute.toString().padLeft(2, '0')}'),
              const Spacer(),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.planned);
                    _save();
                  },
                  child: const Text('Pendente'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.completed);
                    _save();
                  },
                  child: const Text('Realizada'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => e.state = AppointmentState.missed);
                    _save();
                  },
                  child: const Text('Não realizada'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: SwitchListTile(
                      value: notificationsEnabled,
                      onChanged: _setNotificationsEnabled,
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Lembretes de compromissos'),
                      subtitle: const Text('Receber alerta um dia antes e no dia da consulta, exame ou vacina.'),
                    ),
                  ),
                  Expanded(
                    child: entries.isEmpty
                        ? const Center(child: Text('Nenhum compromisso cadastrado.'))
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: entries.map(_entryCard).toList(),
                          ),
                  ),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _edit,
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
      );
}
