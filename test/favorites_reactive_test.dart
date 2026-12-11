import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:geo_explore/models/country.dart';
import 'package:geo_explore/providers/favorites_provider.dart';
import 'package:geo_explore/screens/country_detail_screen.dart';
import 'package:geo_explore/widgets/country_card.dart';

/// País de prueba con bandera vacía para evitar peticiones de red en tests.
const _ecuador = Country(
  code: 'ECU',
  name: 'Ecuador',
  officialName: 'República del Ecuador',
  flagUrl: '',
  capital: 'Quito',
  region: 'Americas',
  subregion: 'South America',
  population: 17715000,
  languages: ['Spanish'],
  currencies: [r'United States dollar ($)'],
);

void _noop() {}

/// Contador observable que demuestra que `Provider` notifica a todos los
/// consumidores sin necesidad de `setState` en cascada.
class _Counter extends StatelessWidget {
  const _Counter();

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FavoritesProvider>().count;
    return Text('count=$count');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'toggle en CountryCard actualiza el estado compartido y el contador',
      (tester) async {
    final provider = FavoritesProvider();
    await provider.loadFavorites();

    await tester.pumpWidget(
      ChangeNotifierProvider<FavoritesProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: const [
                CountryCard(country: _ecuador, onTap: _noop),
                _Counter(),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text('count=0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('count=1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pump();

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text('count=0'), findsOneWidget);
  });

  testWidgets(
      'favorito marcado en el detalle se refleja en la lista sin setState',
      (tester) async {
    final provider = FavoritesProvider();
    await provider.loadFavorites();

    await tester.pumpWidget(
      ChangeNotifierProvider<FavoritesProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => CountryCard(
                country: _ecuador,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const CountryDetailScreen(country: _ecuador),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // La tarjeta de la lista comienza sin favorito.
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    // Navegar al detalle tocando la tarjeta.
    await tester.tap(find.text('Ecuador'));
    await tester.pumpAndSettle();
    expect(find.byType(CountryDetailScreen), findsOneWidget);

    // Marcar el favorito desde el detalle.
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(provider.isFavorite('ECU'), isTrue);

    // Volver a la lista: la tarjeta refleja el cambio al instante.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CountryDetailScreen), findsNothing);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
  });
}
