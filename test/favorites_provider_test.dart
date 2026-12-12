import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:geo_explore/providers/favorites_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggleFavorite agrega y persiste un código', () async {
    final provider = FavoritesProvider();
    await provider.loadFavorites();

    await provider.toggleFavorite('ECU');

    expect(provider.isFavorite('ECU'), isTrue);
    expect(provider.count, 1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favorite_country_codes'), ['ECU']);
  });

  test('toggleFavorite quita un favorito existente', () async {
    SharedPreferences.setMockInitialValues({
      'favorite_country_codes': ['ECU', 'PER'],
    });
    final provider = FavoritesProvider();
    await provider.loadFavorites();
    expect(provider.count, 2);

    await provider.toggleFavorite('ECU');

    expect(provider.isFavorite('ECU'), isFalse);
    expect(provider.isFavorite('PER'), isTrue);
    expect(provider.count, 1);
  });

  test('loadFavorites carga los códigos persistidos', () async {
    SharedPreferences.setMockInitialValues({
      'favorite_country_codes': ['ECU', 'BRA'],
    });
    final provider = FavoritesProvider();
    expect(provider.isLoaded, isFalse);

    await provider.loadFavorites();

    expect(provider.isLoaded, isTrue);
    expect(provider.count, 2);
    expect(provider.isFavorite('ECU'), isTrue);
    expect(provider.isFavorite('BRA'), isTrue);
  });

  test('toggleFavorite ignora códigos vacíos', () async {
    final provider = FavoritesProvider();
    await provider.loadFavorites();

    await provider.toggleFavorite('   ');

    expect(provider.count, 0);
  });

  test('toggleFavorite revierte y notifica si falla la persistencia', () async {
    // Restablece la caché de SharedPreferences y luego inyecta un store
    // que lanza una excepción en cada escritura (simula un disco lleno).
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesStorePlatform.instance = _ThrowingPreferencesStore();

    final provider = FavoritesProvider();
    await provider.loadFavorites();

    var notifications = 0;
    provider.addListener(() => notifications++);

    await expectLater(
      provider.toggleFavorite('ECU'),
      throwsA(isA<Exception>()),
    );

    // El cambio en memoria se revirtió y se notificó (agregar + revertir),
    // de modo que la UI no queda desincronizada del disco.
    expect(provider.isFavorite('ECU'), isFalse);
    expect(provider.count, 0);
    expect(notifications, 2);
  });
}

/// Store de prueba que falla en toda escritura, para verificar el
/// mecanismo de revert de [FavoritesProvider] ante errores de persistencia.
class _ThrowingPreferencesStore extends InMemorySharedPreferencesStore {
  _ThrowingPreferencesStore() : super.empty();

  @override
  Future<bool> setValue(String valueType, String key, Object value) {
    throw Exception('Fallo simulado al escribir en disco');
  }
}
