import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
    children: [
      Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFF087F8C), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 29)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SAÚDE EM DIA', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 1.4, fontWeight: FontWeight.w800)),
          Text('Cuidado que acompanha você', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.blueGrey)),
        ]),
        const Spacer(), IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
      ]),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF075B68), Color(0xFF0B9A9A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.favorite_rounded, color: Colors.white70, size: 25),
          const SizedBox(height: 12),
          Text('Sua saúde merece\natenção todos os dias.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1.15)),
          const SizedBox(height: 8),
          const Text('Consultas, exames e vacinas organizados em um só lugar.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: () {}, child: const Text('Ver minha jornada')),
        ]),
      ),
      const SizedBox(height: 22),
      Text('Visão geral', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Row(children: [
        Expanded(child: _Stat(icon: Icons.event_available_rounded, label: 'Consultas', value: '0', color: Color(0xFF247A9B))),
        SizedBox(width: 10), Expanded(child: _Stat(icon: Icons.biotech_rounded, label: 'Exames', value: '0', color: Color(0xFF7E63B5))),
        SizedBox(width: 10), Expanded(child: _Stat(icon: Icons.vaccines_rounded, label: 'Vacinas', value: '0', color: Color(0xFF318A68))),
      ]),
      const SizedBox(height: 22),
      Text('Próximos compromissos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const _EmptyCard(icon: Icons.calendar_today_rounded, title: 'Sua agenda está tranquila', detail: 'Os próximos compromissos cadastrados aparecerão aqui.'),
      const SizedBox(height: 18),
      Text('Cuidado preventivo', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const _EmptyCard(icon: Icons.shield_moon_rounded, title: 'Prevenção personalizada', detail: 'Configure o perfil para acompanhar recomendações adequadas à idade e ao histórico.'),
    ],
  );
}
class _Stat extends StatelessWidget {
  final IconData icon; final String label, value; final Color color;
  const _Stat({required this.icon, required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Column(children: [Icon(icon, color: color), const SizedBox(height: 9), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey))]));
}
class _EmptyCard extends StatelessWidget {
  final IconData icon; final String title, detail;
  const _EmptyCard({required this.icon, required this.title, required this.detail});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [Icon(icon, color: const Color(0xFF087F8C), size: 27), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(detail, style: const TextStyle(color: Colors.blueGrey))]))]));
}
