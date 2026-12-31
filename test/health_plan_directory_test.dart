import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/services/health_plan_directory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves a professional and health plan even when clinic address is empty', () async {
    final directory = HealthPlanDirectory();
    await directory.saveEntry(
      name: 'Cardiologista',
      professional: 'Dr Carlos',
      location: '',
      acceptedHealthPlans: ['Unimed', 'Unimed'],
      specialty: 'Cardiologia',
    );

    final entries = await directory.loadEntries();
    expect(entries, hasLength(1));
    expect(entries.single['professional'], 'Dr Carlos');
    expect(entries.single['location'], '');
    expect(entries.single['acceptedHealthPlans'], ['Unimed']);
  });

  test('updates an existing professional entry instead of duplicating it', () async {
    final directory = HealthPlanDirectory();
    await directory.saveEntry(
      name: 'Cardiologista',
      professional: 'Dr Carlos',
      location: '',
      acceptedHealthPlans: ['Unimed'],
    );
    await directory.saveEntry(
      name: 'Cardiologista',
      professional: 'Dr Carlos',
      location: '',
      acceptedHealthPlans: ['Amil'],
    );

    final entries = await directory.loadEntries();
    expect(entries, hasLength(1));
    expect(entries.single['acceptedHealthPlans'], ['Amil']);
  });
}
