import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../providers/providers_page.dart';
import '../agenda/agenda_page.dart';
import '../preventive/preventive_page.dart';
import '../favorites/favorites_page.dart';
import '../medications/medication_history_page.dart';
import '../exams/exam_results_page.dart';
import '../supplements/supplements_page.dart';
import '../backup/backup_page.dart';
import '../triage/triage_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int selected = 0;
  final homePageKey = GlobalKey<HomePageState>();

  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = _buildPages();
  }

  List<Widget> _buildPages() => <Widget>[
    HomePage(key: homePageKey, onNavigate: _navigate),
    const ProvidersPage(),
    const AgendaPage(),
    const PreventivePage(),
    const FavoritesPage(),
    const MedicationHistoryPage(),
    const ExamResultsPage(),
    const SupplementsPage(),
    const TriagePage(),
    BackupPage(onRestored: _onBackupRestored),
  ];

  static const destinations = <(IconData, String)>[
    (Icons.grid_view_rounded, 'Resumo'),
    (Icons.medical_services_rounded, 'Encontrar'),
    (Icons.calendar_month_rounded, 'Agenda'),
    (Icons.health_and_safety_rounded, 'Prevenção'),
    (Icons.star_rounded, 'Favoritos'),
    (Icons.medication_outlined, 'Medicamentos'),
    (Icons.biotech_outlined, 'Exames'),
    (Icons.vaccines_outlined, 'Vitaminas'),
    (Icons.health_and_safety_outlined, 'Triagem'),
    (Icons.backup_outlined, 'Backup'),
  ];

  void _onBackupRestored() {
    setState(() {
      pages = _buildPages();
      selected = 0;
    });
  }

  void _navigate(int index) {
    if (index < 0 || index >= pages.length) return;
    setState(() => selected = index);
    if (index == 0) homePageKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: selected, children: pages)),
    bottomNavigationBar: SafeArea(
      top: false,
      child: SizedBox(
        height: 70,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: List.generate(destinations.length, (index) {
              final item = destinations[index];
              final active = selected == index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: active ? Theme.of(context).colorScheme.secondaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _navigate(index),
                    child: SizedBox(
                      height: 54,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(item.$1, size: 21, color: active ? Theme.of(context).colorScheme.onSecondaryContainer : Theme.of(context).colorScheme.onSurfaceVariant),
                          const SizedBox(width: 7),
                          Text(item.$2, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? Theme.of(context).colorScheme.onSecondaryContainer : Theme.of(context).colorScheme.onSurfaceVariant)),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    ),
  );
}
