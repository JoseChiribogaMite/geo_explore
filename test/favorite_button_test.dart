import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:geo_explore/providers/favorites_provider.dart';
import 'package:geo_explore/widgets/favorite_button.dart';

Future<FavoritesProvider> _pump(WidgetTester tester) async {
  final provider = FavoritesProvider();
  await tester.pumpWidget(
    ChangeNotifierProvider<FavoritesProvider>.value(
      value: provider,
      child: const MaterialApp(
        home: Scaffold(body: FavoriteButton(code: 'ECU')),
      ),
    ),
  );
  return provider;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('al tocarlo agrega el país y cambia el ícono', (tester) async {
    final provider = await _pump(tester);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(provider.isFavorite('ECU'), isTrue);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
  });

  testWidgets('al tocarlo de nuevo quita el país', (tester) async {
    final provider = await _pump(tester);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(provider.isFavorite('ECU'), isFalse);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('si falla el guardado muestra el aviso y no marca el país', (
    tester,
  ) async {
    SharedPreferencesStorePlatform.instance = _ThrowingPreferencesStore();
    final provider = await _pump(tester);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo guardar el favorito. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(provider.isFavorite('ECU'), isFalse);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}

/// Store que falla en toda escritura, para simular un error de persistencia.
class _ThrowingPreferencesStore extends InMemorySharedPreferencesStore {
  _ThrowingPreferencesStore() : super.empty();

  @override
  Future<bool> setValue(String valueType, String key, Object value) {
    throw Exception('Fallo simulado al escribir en disco');
  }
}
