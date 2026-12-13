import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/health_provider.dart';
import '../../services/provider_favorites_store.dart';
import '../../services/doctor_specialty_favorites_store.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final store = ProviderFavoritesStore();
  final doctorStore = DoctorSpecialtyFavoritesStore();
  List<DoctorSpecialtyFavorite> doctorFavorites = [];
  List<HealthProvider> favorites = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final saved = await store.load();
    final savedDoctors = await doctorStore.load();
    if (!mounted) return;
    setState(() {
      favorites = saved;
      doctorFavorites = savedDoctors;
      loading = false;
    });
  }

  Future<void> _removeDoctor(DoctorSpecialtyFavorite favorite) async {
    await doctorStore.remove(favorite);
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Médico removido dos favoritos.')));
  }

  Future<void> _remove(HealthProvider provider) async {
    await store.remove(provider);
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Removido dos favoritos.')),
    );
  }

  Future<void> _schedule(HealthProvider provider) async {
    final now = DateTime.now();
    var selectedDate = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    var selectedTime = const TimeOfDay(hour: 9, minute: 0);
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
      helpText: 'Escolha a data do agendamento',
      confirmText: 'Continuar',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      helpText: 'Escolha o horário da consulta',
    );
    if (time == null || !mounted) return;
    selectedTime = time;
    selectedDate = DateTime(date.year, date.month, date.day, selectedTime.hour, selectedTime.minute);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('appointments_v1');
    final appointments = <Map<String, dynamic>>[];
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          appointments.addAll(
            decoded.whereType<Map>().map(
                  (item) => Map<String, dynamic>.from(item),
                ),
          );
        }
      } catch (_) {
        // Um backup de agenda inválido não deve impedir um novo agendamento.
      }
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final address = [
      provider.name,
      provider.address,
      '${provider.city} - ${provider.uf}',
    ].where((part) => part.trim().isNotEmpty).join(', ');
    appointments.add({
      'id': id,
      'name': 'Agendamento: ${provider.name}',
      'type': 'Consulta',
      'place': address,
      'doctor': '',
      'date': selectedDate.toIso8601String(),
      'state': 'planned',
    });
    await prefs.setString('appointments_v1', jsonEncode(appointments));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Agendamento adicionado à Agenda. O favorito foi mantido sem alterações.'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text(
                'Meus favoritos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Guarde médicos e estabelecimentos para encontrar novamente. '
                'Agendar não altera o registro salvo aqui.',
                style: TextStyle(color: Colors.blueGrey),
              ),
              const SizedBox(height: 16),
              if (loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (favorites.isEmpty && doctorFavorites.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.star_border, size: 42, color: Colors.blueGrey),
                      SizedBox(height: 8),
                      Text(
                        'Você ainda não tem favoritos.',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Na tela Encontrar, toque na estrela de um resultado para salvá-lo aqui.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ),
              if (doctorFavorites.isNotEmpty) ...[
                Text('Médicos e especialidades', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...doctorFavorites.map(_doctorFavoriteCard),
              ],
              if (favorites.isNotEmpty) ...[
                Text('Estabelecimentos favoritos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...favorites.map(_favoriteCard),
              ],
            ],
          ),
        ),
      );


  Widget _doctorFavoriteCard(DoctorSpecialtyFavorite favorite) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.star, color: Colors.amber, size: 25),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(favorite.doctor, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 3),
            Text(favorite.specialty, style: const TextStyle(color: Color(0xFF087F8C), fontWeight: FontWeight.w600)),
            if (favorite.clinic.isNotEmpty) Text('Clínica: ${favorite.clinic}', style: const TextStyle(color: Colors.blueGrey)),
            if (favorite.whatsapp.isNotEmpty) Text('WhatsApp: ${favorite.whatsapp}', style: const TextStyle(color: Colors.blueGrey)),
            if (favorite.phone.isNotEmpty) Text('Telefone: ${favorite.phone}', style: const TextStyle(color: Colors.blueGrey)),
          ])),
          IconButton(tooltip: 'Desfavoritar médico', onPressed: () => _removeDoctor(favorite), icon: const Icon(Icons.star, color: Colors.amber)),
        ]),
      );

  Widget _favoriteCard(HealthProvider provider) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 25),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Desfavoritar',
                  onPressed: () => _remove(provider),
                  icon: const Icon(Icons.star, color: Colors.amber),
                ),
              ],
            ),
            if (provider.address.isNotEmpty) Text(provider.address),
            Text(
              '${provider.city} - ${provider.uf}',
              style: const TextStyle(color: Colors.blueGrey),
            ),
            if (provider.phone.isNotEmpty)
              Text(
                'Telefone: ${provider.phone}',
                style: const TextStyle(color: Colors.blueGrey),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _schedule(provider),
                icon: const Icon(Icons.calendar_month),
                label: const Text('Agendar / reagendar'),
              ),
            ),
          ],
        ),
      );
}
