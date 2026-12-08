import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/domain/health_provider.dart';
import 'package:saude_em_dia/services/provider_favorites_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const provider = HealthProvider(
    cnes: '1234567',
    name: 'Unidade de Saúde Central',
    address: 'Rua Principal, 100',
    city: 'Sumé',
    uf: 'PB',
    phone: '8333333333',
  );

  test('favorita um estabelecimento e recupera os dados salvos', () async {
    final store = ProviderFavoritesStore();

    expect(await store.toggle(provider), isTrue);
    final saved = await store.load();

    expect(saved, hasLength(1));
    expect(saved.single.name, provider.name);
    expect(saved.single.cnes, provider.cnes);
    expect(await store.contains(provider), isTrue);
  });

  test('segundo clique na estrela remove o favorito', () async {
    final store = ProviderFavoritesStore();

    await store.toggle(provider);
    expect(await store.toggle(provider), isFalse);
    expect(await store.load(), isEmpty);
  });

  test('favoritar novamente não cria registros duplicados', () async {
    final store = ProviderFavoritesStore();

    await store.toggle(provider);
    await store.toggle(provider);
    await store.toggle(provider);

    expect(await store.load(), hasLength(1));
  });

  test('serialização preserva dados do estabelecimento', () {
    final restored = HealthProvider.fromJson(provider.toJson());

    expect(restored.name, provider.name);
    expect(restored.address, provider.address);
    expect(restored.city, provider.city);
    expect(restored.uf, provider.uf);
  });
}
