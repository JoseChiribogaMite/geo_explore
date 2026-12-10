import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
