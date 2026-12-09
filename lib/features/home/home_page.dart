import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});
  @override State<HomePage> createState() => HomePageState();
}
class HomePageState extends State<HomePage> {
  bool loading = true;
  List<_Upcoming> upcoming = [];
  int consultations = 0, exams = 0, vaccines = 0;
  @override void initState() { super.initState(); refresh(); }

  Future<void> refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final summary = buildUpcomingSummary(
      appointmentsJson: prefs.getString('appointments_v1'),
      preventiveJson: prefs.getString('preventive_records_v1'),
      now: DateTime.now(),
    );
    if (!mounted) return;
    setState(() {
      upcoming = summary.items;
      consultations = summary.consultations;
      exams = summary.exams;
      vaccines = summary.vaccines;
      loading = false;
    });
  }

  @override Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: refresh,
    child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 28), children: [
      Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFF087F8C), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 29)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SAÚDE EM DIA', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 1.4, fontWeight: FontWeight.w800)),
          Text('Cuidado que acompanha você', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.blueGrey)),
        ]),
        const Spacer(), IconButton(onPressed: refresh, icon: const Icon(Icons.refresh_rounded), tooltip: 'Atualizar resumo'),
      ]),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF075B68), Color(0xFF0B9A9A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.favorite_rounded, color: Colors.white70, size: 25), const SizedBox(height: 12),
          Text('Sua saúde merece\natenção todos os dias.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1.15)),
          const SizedBox(height: 8), const Text('Consultas, exames e vacinas organizados em um só lugar.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: () => widget.onNavigate(2), child: const Text('Ver minha jornada')),
        ])),
      const SizedBox(height: 22),
      Text('Visão geral', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Stat(icon: Icons.event_available_rounded, label: 'Consultas', value: '$consultations', color: const Color(0xFF247A9B))),
        const SizedBox(width: 10), Expanded(child: _Stat(icon: Icons.biotech_rounded, label: 'Exames', value: '$exams', color: const Color(0xFF7E63B5))),
        const SizedBox(width: 10), Expanded(child: _Stat(icon: Icons.vaccines_rounded, label: 'Vacinas', value: '$vaccines', color: const Color(0xFF318A68))),
      ]),
      const SizedBox(height: 22),
      Text('Próximos compromissos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (loading) const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()))
      else if (upcoming.isEmpty) const _InfoCard(icon: Icons.calendar_today_rounded, title: 'Sua agenda está tranquila', detail: 'Não há compromissos futuros pendentes cadastrados.')
      else ...upcoming.take(5).map((item) => _UpcomingCard(item: item)),
      const SizedBox(height: 18),
      Text('Cuidado preventivo', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      InkWell(onTap: () => widget.onNavigate(3), borderRadius: BorderRadius.circular(18),
        child: const _InfoCard(icon: Icons.shield_moon_rounded, title: 'Prevenção personalizada', detail: 'Acesse seu calendário preventivo, histórico e recomendações baseadas no perfil.')),
    ]),
  );
}

/// Consolida agenda e prevenção. Um registro preventivo já agendado na Agenda
/// aparece uma única vez, usando os dados e o horário do compromisso.
UpcomingSummary buildUpcomingSummary({
  required String? appointmentsJson,
  required String? preventiveJson,
  required DateTime now,
}) {
  final items = <_Upcoming>[];
  final scheduledPreventiveIds = <String>{};
  var consultations = 0, exams = 0, vaccines = 0;
  final today = DateTime(now.year, now.month, now.day);

  List<Map<String, dynamic>> decode(String? raw) {
    if (raw == null) return const [];
    try {
      final value = jsonDecode(raw);
      if (value is! List) return const [];
      return value.whereType<Map>().map((entry) =>
          Map<String, dynamic>.from(entry)).toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  void add(Map<String, dynamic> map, {required bool appointment}) {
    final dateValue = appointment ? map['date'] : map['dueDate'];
    final date = dateValue is String ? DateTime.tryParse(dateValue) : null;
    if (date == null || date.isBefore(today)) return;
    final status = '${map[appointment ? 'state' : 'status'] ??
        (appointment ? 'planned' : 'pending')}';
    if (status != (appointment ? 'planned' : 'pending')) return;
    final title = '${(appointment ? map['name'] : map['title']) ?? 'Compromisso'}';
    final category = '${(appointment ? map['type'] : map['category']) ?? 'Prevenção'}';
    if (category.toLowerCase().contains('consulta')) {
      consultations++;
    } else if (category.toLowerCase().contains('vacina')) {
      vaccines++;
    } else if (category.toLowerCase().contains('exame')) {
      exams++;
    }
    final detail = appointment
        ? [map['doctor'], map['place']]
        : [map['professional'], map['location']];
    items.add(_Upcoming(
      title: title,
      category: category,
      date: date,
      detail: detail.where((x) => x != null && '$x'.trim().isNotEmpty).join(' • '),
    ));
  }

  final appointments = decode(appointmentsJson);
  for (final appointment in appointments) {
    final linkedId = appointment['preventiveRecordId'];
    final appointmentDate = appointment['date'] is String
        ? DateTime.tryParse(appointment['date'] as String)
        : null;
    final isPlanned = appointment['state'] == null ||
        appointment['state'] == 'planned';
    if (isPlanned &&
        appointmentDate != null &&
        !appointmentDate.isBefore(today) &&
        linkedId is String &&
        linkedId.isNotEmpty) {
      scheduledPreventiveIds.add(linkedId);
    }
    add(appointment, appointment: true);
  }
  for (final record in decode(preventiveJson)) {
    final id = record['id'];
    if (id is String && scheduledPreventiveIds.contains(id)) continue;
    add(record, appointment: false);
  }
  items.sort((a, b) => a.date.compareTo(b.date));
  return UpcomingSummary(
    items: items,
    consultations: consultations,
    exams: exams,
    vaccines: vaccines,
  );
}

class UpcomingSummary {
  final List<_Upcoming> items;
  final int consultations, exams, vaccines;
  const UpcomingSummary({
    required this.items,
    required this.consultations,
    required this.exams,
    required this.vaccines,
  });
}

class _Upcoming {
  final String title, category, detail; final DateTime date;
  const _Upcoming({required this.title, required this.category, required this.date, required this.detail});
}
class _UpcomingCard extends StatelessWidget {
  final _Upcoming item;
  const _UpcomingCard({required this.item});
  @override Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [const Icon(Icons.event_note_rounded, color: Color(0xFF087F8C)), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)), Text(item.category, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
        if (item.detail.isNotEmpty) Text(item.detail, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
      ])),
      Text('${item.date.day.toString().padLeft(2,'0')}/${item.date.month.toString().padLeft(2,'0')}/${item.date.year}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
    ]));
}
class _Stat extends StatelessWidget {
  final IconData icon; final String label, value; final Color color;
  const _Stat({required this.icon, required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Column(children: [Icon(icon, color: color), const SizedBox(height: 9), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey))]));
}
class _InfoCard extends StatelessWidget {
  final IconData icon; final String title, detail;
  const _InfoCard({required this.icon, required this.title, required this.detail});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [Icon(icon, color: const Color(0xFF087F8C), size: 27), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(detail, style: const TextStyle(color: Colors.blueGrey))]))]));
}
