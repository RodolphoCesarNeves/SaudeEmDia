import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/appointment_notification_service.dart';
import '../../services/doctor_specialty_favorites_store.dart';
import '../../services/places_suggestion_service.dart';
import '../../services/health_plan_directory.dart';

enum AppointmentState { planned, completed, missed }

const medicalSpecialties = <String>['Acupuntura','Alergia e Imunologia','Anestesiologia','Angiologia','Cancerologia','Cardiologia','Cirurgia Cardiovascular','Cirurgia da Mão','Cirurgia do Aparelho Digestivo','Cirurgia Geral','Cirurgia Pediátrica','Cirurgia Plástica','Cirurgia Torácica','Cirurgia Vascular','Clínica Médica','Coloproctologia','Dermatologia','Endocrinologia e Metabologia','Endoscopia','Gastroenterologia','Genética Médica','Geriatria','Ginecologia e Obstetrícia','Hematologia e Hemoterapia','Homeopatia','Infectologia','Mastologia','Medicina de Emergência','Medicina de Família e Comunidade','Medicina Física e Reabilitação','Medicina Intensiva','Medicina Legal e Perícia Médica','Medicina Nuclear','Medicina do Trabalho','Medicina do Tráfego','Medicina Esportiva','Medicina Preventiva e Social','Nefrologia','Neurocirurgia','Neurologia','Nutrologia','Oftalmologia','Oncologia Clínica','Ortopedia e Traumatologia','Otorrinolaringologia','Patologia','Patologia Clínica / Medicina Laboratorial','Pediatria','Pneumologia','Psiquiatria','Radiologia e Diagnóstico por Imagem','Radioterapia','Reumatologia','Urologia'];


/// Mantém compatibilidade com backups antigos que armazenavam somente a data.
DateTime parseAppointmentDate(String value) {
  final parsed = DateTime.parse(value);
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return DateTime(parsed.year, parsed.month, parsed.day, 9);
  }
  return parsed;
}

class _Entry {
  final String id;
  String name, type, place, doctor, specialty, whatsapp, phone;
  List<String> acceptedHealthPlans;
  DateTime date;
  AppointmentState state;
  int repeatInterval;
  String repeatUnit;
  String seriesId;

  _Entry({
    required this.id,
    required this.name,
    required this.type,
    required this.place,
    required this.doctor,
    required this.specialty,
    this.whatsapp = '',
    this.phone = '',
    this.acceptedHealthPlans = const [],
    required this.date,
    required this.state,
    this.repeatInterval = 0,
    this.repeatUnit = 'meses',
    String? seriesId,
  }) : seriesId = seriesId ?? id;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'place': place,
    'doctor': doctor,
    'specialty': specialty,
    'whatsapp': whatsapp,
    'phone': phone,
    'acceptedHealthPlans': acceptedHealthPlans,
    'date': date.toIso8601String(),
    'state': state.name,
    'repeatInterval': repeatInterval,
    'repeatUnit': repeatUnit,
    'seriesId': seriesId,
  };

  factory _Entry.fromJson(Map<String, dynamic> json) => _Entry(
    id: json['id'],
    name: json['name'],
    type: json['type'],
    place: json['place'] ?? '',
    doctor: json['doctor'] ?? '',
    specialty: json['specialty'] ?? '',
    whatsapp: json['whatsapp'] ?? '',
    phone: json['phone'] ?? '',
    acceptedHealthPlans: (json['acceptedHealthPlans'] as List?)
        ?.whereType<String>().toList() ?? const [],
    date: parseAppointmentDate(json['date']),
    repeatInterval: (json['repeatInterval'] as num?)?.toInt() ?? 0,
    repeatUnit: json['repeatUnit'] as String? ?? 'meses',
    seriesId: json['seriesId'] as String?,
    state: AppointmentState.values.firstWhere(
      (value) => value.name == json['state'],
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
  final favoriteStore = DoctorSpecialtyFavoritesStore();
  final favoriteIds = <String>{};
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
    final favorites = await favoriteStore.load();
    favoriteIds.addAll(favorites.map(favoriteStore.idFor));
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
    if (notificationsEnabled) await _syncNotifications();
    if (mounted) setState(() {});
  }

  Future<void> _edit({_Entry? entry}) async {
    final name = TextEditingController(text: entry?.name ?? '');
    final place = TextEditingController(text: entry?.place ?? '');
    final doctor = TextEditingController(text: entry?.doctor ?? '');
    final whatsapp = TextEditingController(text: entry?.whatsapp ?? '');
    final phone = TextEditingController(text: entry?.phone ?? '');
    var specialty = entry?.specialty ?? '';
    final acceptedPlans = (entry?.acceptedHealthPlans ?? const <String>[]).toSet();
    var type = entry?.type ?? 'Consulta';
    final initial = entry?.date ?? DateTime.now().add(const Duration(days: 1));
    var date = DateTime(initial.year, initial.month, initial.day);
    var time = TimeOfDay.fromDateTime(initial);
    var repeatInterval = entry?.repeatInterval ?? 0;
    var repeatUnit = entry?.repeatUnit ?? 'meses';
    final repeatController = TextEditingController(text: repeatInterval > 0 ? '$repeatInterval' : '1');
    var placeSuggestions=<PlaceSuggestion>[];
    var placeSearchGeneration=0;
    Future<void> searchPlaces(String value, void Function(void Function()) setD) async { final generation=++placeSearchGeneration; if(value.trim().length<3){setD(()=>placeSuggestions=[]);return;} try {final found=await PlacesSuggestionService().suggest(value);if(generation==placeSearchGeneration)setD(()=>placeSuggestions=found);} catch (_) {if(generation==placeSearchGeneration)setD(()=>placeSuggestions=[]);} }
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
                DropdownButtonFormField<String>(
                  initialValue: medicalSpecialties.contains(specialty) ? specialty : null,
                  decoration: const InputDecoration(labelText: 'Especialidade médica'),
                  isExpanded: true,
                  items: medicalSpecialties.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setD(() => specialty = v ?? ''),
                ),
                TextField(
                  controller: place,
                  decoration: const InputDecoration(labelText: 'Local / laboratório',prefixIcon:Icon(Icons.place_outlined)),
                  onChanged: (value) => searchPlaces(value,setD),
                ),
                if(placeSuggestions.isNotEmpty) Container(
                  constraints:const BoxConstraints(maxHeight:170),
                  child:ListView.builder(shrinkWrap:true,itemCount:placeSuggestions.length,itemBuilder:(context,index){
                    final item=placeSuggestions[index];
                    return ListTile(dense:true,leading:const Icon(Icons.location_on_outlined),
                      title:Text(item.name.isEmpty?item.displayName.split(',').first:item.name,maxLines:1,overflow:TextOverflow.ellipsis),
                      subtitle:Text(item.displayName,maxLines:2,overflow:TextOverflow.ellipsis),
                      onTap:(){place.text=item.displayName;setD(()=>placeSuggestions=[]);});
                  }),
                ),
                const Align(alignment:Alignment.centerLeft,child:Text('Planos de saúde aceitos (opcional)',style:TextStyle(fontWeight:FontWeight.w600))),
                ...['Unimed','Bradesco Saúde','SulAmérica','Amil','Hapvida','NotreDame Intermédica','CASSI','GEAP','Particular / sem convênio'].map((plan)=>CheckboxListTile(
                  contentPadding:EdgeInsets.zero,dense:true,title:Text(plan),
                  value:acceptedPlans.contains(plan),
                  onChanged:(value)=>setD(()=>value==true?acceptedPlans.add(plan):acceptedPlans.remove(plan)),
                )),
                const Text('Confirme a cobertura com o consultório e a operadora.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
                TextField(
                  controller: whatsapp,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'WhatsApp (opcional)'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Telefone (opcional)'),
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
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Repetir compromisso'),
                  subtitle: const Text('Criar o próximo compromisso quando este for marcado como realizado.'),
                  value: repeatInterval > 0,
                  onChanged: (enabled) => setD(() => repeatInterval = enabled ? (int.tryParse(repeatController.text) ?? 1).clamp(1, 999).toInt() : 0),
                ),
                if (repeatInterval > 0)
                  Row(children: [
                    SizedBox(width: 90, child: TextField(
                      controller: repeatController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'A cada'),
                      onChanged: (v) => setD(() => repeatInterval = (int.tryParse(v) ?? 1).clamp(1, 999).toInt()),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: DropdownButtonFormField<String>(
                      initialValue: repeatUnit,
                      decoration: const InputDecoration(labelText: 'Intervalo'),
                      items: const [
                        DropdownMenuItem(value: 'dias', child: Text('Dias')),
                        DropdownMenuItem(value: 'meses', child: Text('Meses')),
                        DropdownMenuItem(value: 'anos', child: Text('Anos')),
                      ],
                      onChanged: (v) => setD(() => repeatUnit = v ?? repeatUnit),
                    )),
                  ]),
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
          specialty: specialty.trim(),
          whatsapp: whatsapp.text.trim(),
          phone: phone.text.trim(),
          acceptedHealthPlans: acceptedPlans.toList(),
          date: DateTime(date.year, date.month, date.day, time.hour, time.minute),
          state: AppointmentState.planned,
          repeatInterval: repeatInterval,
          repeatUnit: repeatUnit,
        ));
      } else {
        entry
          ..name = name.text.trim()
          ..type = type
          ..place = place.text.trim()
          ..doctor = doctor.text.trim()
          ..specialty = specialty.trim()
          ..whatsapp = whatsapp.text.trim()
          ..phone = phone.text.trim()
          ..acceptedHealthPlans = acceptedPlans.toList()
          ..date = DateTime(date.year, date.month, date.day, time.hour, time.minute)
          ..repeatInterval = repeatInterval
          ..repeatUnit = repeatUnit;
      }
      await HealthPlanDirectory().saveEntry(name:name.text,location:place.text,acceptedHealthPlans:acceptedPlans.toList(),professional:doctor.text,specialty:specialty);
      await _save();
    }
  }

  Future<void> _complete(_Entry entry) async {
    setState(() => entry.state = AppointmentState.completed);
    if (entry.repeatInterval > 0) {
      final alreadyCreated = entries.any((item) =>
          item.seriesId == entry.seriesId &&
          item.id != entry.id &&
          item.date.isAfter(entry.date) &&
          item.state == AppointmentState.planned);
      if (!alreadyCreated) {
        final nextDate = entry.repeatUnit == 'dias'
            ? entry.date.add(Duration(days: entry.repeatInterval))
            : entry.repeatUnit == 'anos'
                ? DateTime(entry.date.year + entry.repeatInterval, entry.date.month, entry.date.day, entry.date.hour, entry.date.minute)
                : DateTime(entry.date.year, entry.date.month + entry.repeatInterval, entry.date.day, entry.date.hour, entry.date.minute);
        entries.add(_Entry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          seriesId: entry.seriesId,
          name: entry.name,
          type: entry.type,
          place: entry.place,
          doctor: entry.doctor,
          specialty: entry.specialty,
          whatsapp: entry.whatsapp,
          phone: entry.phone,
          acceptedHealthPlans: entry.acceptedHealthPlans,
          date: nextDate,
          state: AppointmentState.planned,
          repeatInterval: entry.repeatInterval,
          repeatUnit: entry.repeatUnit,
        ));
      }
    }
    await _save();
  }

  Future<void> _toggleFavorite(_Entry e) async {
    if (e.doctor.trim().isEmpty || e.specialty.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o médico e a especialidade para adicionar aos favoritos.')));
      return;
    }
    final favorite = DoctorSpecialtyFavorite(doctor: e.doctor.trim(), specialty: e.specialty.trim(), clinic: e.place.trim(), whatsapp: e.whatsapp.trim(), phone: e.phone.trim());
    final id = favoriteStore.idFor(favorite);
    // A estrela exibida é a fonte da intenção do toque. Se a remoção foi
    // feita na outra tela, o estado visual pode estar desatualizado; remover
    // novamente é seguro/idempotente e não volta a favoritar por engano.
    final isFavorite = favoriteIds.contains(id);
    if (isFavorite) {
      await favoriteStore.remove(favorite);
    } else {
      await favoriteStore.addIfAbsent(favorite);
    }
    if (!mounted) return;
    setState(() {
      if (isFavorite) {
        favoriteIds.remove(id);
      } else {
        favoriteIds.add(id);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isFavorite
          ? 'Médico e especialidade removidos dos favoritos.'
          : 'Médico e especialidade adicionados aos favoritos.'),
    ));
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
              IconButton(
                tooltip: favoriteIds.contains('DOCTOR:${e.doctor.trim().toLowerCase()}|${e.specialty.trim().toLowerCase()}') ? 'Remover dos favoritos' : 'Favoritar médico e especialidade',
                onPressed: () => _toggleFavorite(e),
                icon: Icon(Icons.star, color: favoriteIds.contains('DOCTOR:${e.doctor.trim().toLowerCase()}|${e.specialty.trim().toLowerCase()}') ? Colors.amber : Colors.blueGrey),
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
          if (e.specialty.isNotEmpty) Text('Especialidade: ${e.specialty}', style: const TextStyle(color: Colors.blueGrey)),
          if (e.whatsapp.isNotEmpty) Text('WhatsApp: ${e.whatsapp}', style: const TextStyle(color: Colors.blueGrey)),
          if (e.phone.isNotEmpty) Text('Telefone: ${e.phone}', style: const TextStyle(color: Colors.blueGrey)),
          if(e.acceptedHealthPlans.isNotEmpty) Text('Planos informados: ${e.acceptedHealthPlans.join(', ')}',style:const TextStyle(color:Colors.teal,fontSize:12)),
          if (e.acceptedHealthPlans.isNotEmpty) Text('Planos informados: ${e.acceptedHealthPlans.join(', ')}',style:const TextStyle(color:Colors.teal,fontSize:12)),
          if (e.acceptedHealthPlans.isNotEmpty) Text('Planos informados: ${e.acceptedHealthPlans.join(', ')}',style:const TextStyle(color:Colors.teal,fontSize:12)),
          Text(e.place, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.event, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year} • ${e.date.hour.toString().padLeft(2, '0')}:${e.date.minute.toString().padLeft(2, '0')}',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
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
                  onPressed: () => _complete(e),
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
