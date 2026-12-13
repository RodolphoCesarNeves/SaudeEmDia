import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/features/agenda/agenda_page.dart';
import 'package:saude_em_dia/features/favorites/favorites_page.dart';
import 'package:saude_em_dia/services/doctor_specialty_favorites_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('agenda saves doctor specialty and can favorite the pair', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AgendaPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'Consulta cardiológica');
    await tester.enterText(fields.at(1), 'Dra. Ana Souza');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cardiologia').last);
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), 'Clínica Central');
    await tester.enterText(fields.at(3), '11999990000');
    await tester.enterText(fields.at(4), '1133334444');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Especialidade: Cardiologia'), findsOneWidget);
    await tester.tap(find.byTooltip('Favoritar médico e especialidade'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final savedAppointments = jsonDecode(prefs.getString('appointments_v1')!) as List;
    expect(savedAppointments.single['specialty'], 'Cardiologia');

    final favorites = await DoctorSpecialtyFavoritesStore().load();
    expect(favorites, hasLength(1));
    expect(favorites.single.doctor, 'Dra. Ana Souza');
    expect(favorites.single.specialty, 'Cardiologia');
    expect(favorites.single.whatsapp, '11999990000');
    expect(favorites.single.phone, '1133334444');
    await tester.tap(find.text('Meus favoritos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    final editFields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medicina Interna').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Especialidade: Medicina Interna'), findsOneWidget);
    final savedAgain = jsonDecode(prefs.getString('appointments_v1')!) as List;
    expect(savedAgain.single['specialty'], 'Medicina Interna');

  });

  testWidgets('favorites screen lists doctor and specialty and can remove it', (tester) async {
    final store = DoctorSpecialtyFavoritesStore();
    await store.addIfAbsent(const DoctorSpecialtyFavorite(
      doctor: 'Dr. Paulo Lima',
      specialty: 'Dermatologia',
      clinic: 'Clínica Sul',
    ));

    await tester.pumpWidget(const MaterialApp(home: FavoritesPage()));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Paulo Lima'), findsOneWidget);
    expect(find.text('Dermatologia'), findsOneWidget);
    expect(find.text('Clínica: Clínica Sul'), findsOneWidget);
    expect(find.text('WhatsApp: 11988887777'), findsOneWidget);
    expect(find.text('Telefone: 1132221111'), findsOneWidget);
    await tester.tap(find.byTooltip('Desfavoritar médico'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Paulo Lima'), findsNothing);
  });

  test('repeating the same doctor and specialty never creates duplicates', () async {
    final store = DoctorSpecialtyFavoritesStore();
    const cardio = DoctorSpecialtyFavorite(doctor: 'Dra. Ana', specialty: 'Cardiologia', clinic: 'Clínica A');
    const samePairDifferentCase = DoctorSpecialtyFavorite(doctor: ' dra. ana ', specialty: 'CARDIOLOGIA', clinic: 'Clínica B');
    const dermato = DoctorSpecialtyFavorite(doctor: 'Dra. Ana', specialty: 'Dermatologia');

    expect(await store.addIfAbsent(cardio), isTrue);
    expect(await store.addIfAbsent(samePairDifferentCase), isFalse);
    expect(await store.addIfAbsent(dermato), isTrue);
    final saved = await store.load();
    expect(saved, hasLength(2));
    expect(saved.where((item) => store.idFor(item) == store.idFor(cardio)), hasLength(1));
  });

  test('load normalizes duplicate legacy favorite records', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(DoctorSpecialtyFavoritesStore.storageKey, jsonEncode([
      {'doctor': 'Dr. João', 'specialty': 'Ortopedia', 'clinic': 'Clínica 1'},
      {'doctor': ' dr. joão ', 'specialty': 'ORTOPEDIA', 'clinic': 'Clínica 2'},
    ]));
    final saved = await DoctorSpecialtyFavoritesStore().load();
    expect(saved, hasLength(1));
  });

  testWidgets('agenda star toggles favorite off and on', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AgendaPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Consulta dermatológica');
    await tester.enterText(fields.at(1), 'Dr. Paulo Lima');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dermatologia').last);
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), 'Clínica Sul');
    await tester.enterText(fields.at(3), '11988887777');
    await tester.enterText(fields.at(4), '1132221111');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Favoritar médico e especialidade'));
    await tester.pumpAndSettle();
    expect(await DoctorSpecialtyFavoritesStore().load(), hasLength(1));

    await tester.tap(find.byTooltip('Remover dos favoritos'));
    await tester.pumpAndSettle();
    expect(await DoctorSpecialtyFavoritesStore().load(), isEmpty);
    expect(find.byTooltip('Favoritar médico e especialidade'), findsOneWidget);

    await tester.tap(find.byTooltip('Favoritar médico e especialidade'));
    await tester.pumpAndSettle();
    expect(await DoctorSpecialtyFavoritesStore().load(), hasLength(1));
  });


}
