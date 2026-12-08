import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../providers/providers_page.dart';
import '../agenda/agenda_page.dart';
import '../preventive/preventive_page.dart';
import '../favorites/favorites_page.dart';
import '../medications/medication_history_page.dart';
import '../exams/exam_results_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int selected = 0;

  late final pages = <Widget>[
    HomePage(onNavigate: _navigate),
    const ProvidersPage(),
    const AgendaPage(),
    const PreventivePage(),
    const FavoritesPage(),
    const MedicationHistoryPage(),
    const ExamResultsPage(),
  ];

  void _navigate(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: pages[selected]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: _navigate,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Resumo',
            ),
            NavigationDestination(
              icon: Icon(Icons.medical_services_rounded),
              label: 'Encontrar',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_rounded),
              label: 'Agenda',
            ),
            NavigationDestination(
              icon: Icon(Icons.health_and_safety_rounded),
              label: 'Prevenção',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_rounded),
              label: 'Favoritos',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              label: 'Medicamentos',
            ),
            NavigationDestination(
              icon: Icon(Icons.biotech_outlined),
              label: 'Exames',
            ),
          ],
        ),
      );
}
