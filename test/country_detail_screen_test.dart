
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:geo_explore/models/country.dart';
import 'package:geo_explore/providers/favorites_provider.dart';
import 'package:geo_explore/screens/country_detail_screen.dart';

/// Ecuador: usa USD y tiene fronteras (COL, PER).
const _ecuador = Country(
  code: 'ECU',
  name: 'Ecuador',
  officialName: 'República del Ecuador',
  flagUrl: '',
  capital: 'Quito',
  region: 'Americas',
  subregion: 'South America',
  population: 17643060,
  area: 276841,
  languages: ['Spanish'],
  currencies: [r'United States dollar ($)'],
  currencyCodes: ['USD'],
  borders: ['COL', 'PER'],
);

/// Suiza: sin USD y sin fronteras informadas (caso límite de UI).
const _suiza = Country(
  code: 'CHE',
  name: 'Suiza',
  officialName: 'Confederación Suiza',
  flagUrl: '',
  capital: 'Berna',
  region: 'Europe',
  subregion: 'Western Europe',
  population: 8654622,
  area: 41284,
  languages: ['German', 'French', 'Italian'],
  currencies: [r'Swiss franc (Fr.)'],
  currencyCodes: ['CHF'],
);

Widget _wrap(Country country) {
  return ChangeNotifierProvider<FavoritesProvider>(
    create: (_) => FavoritesProvider(),
    child: MaterialApp(home: CountryDetailScreen(country: country)),
  );
}

/// Monta la pantalla en una superficie alta para que el `ListView`
/// construya todas las filas (evita el lazy build fuera del viewport).
Future<void> _pumpTall(WidgetTester tester, Country country) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(country));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('muestra capital, población y superficie formateadas',
      (tester) async {
    await _pumpTall(tester, _ecuador);

    expect(find.text('Quito'), findsOneWidget);
    expect(find.text('17.643.060'), findsOneWidget);
    expect(find.text('276.841 km²'), findsOneWidget);
  });

  testWidgets('muestra las monedas con su código ISO', (tester) async {
    await _pumpTall(tester, _ecuador);

    expect(find.text(r'United States dollar ($) · USD'), findsOneWidget);
  });

  testWidgets('muestra el distintivo USD solo si el país usa esa moneda',
      (tester) async {
    await _pumpTall(tester, _ecuador);
    expect(
      find.textContaining('dólar estadounidense (USD)'),
      findsOneWidget,
    );

    await _pumpTall(tester, _suiza);
    expect(find.textContaining('dólar estadounidense (USD)'), findsNothing);
  });

  testWidgets('muestra las fronteras como chips y el aviso cuando no las hay',
      (tester) async {
    await _pumpTall(tester, _ecuador);
    expect(find.widgetWithText(ActionChip, 'COL'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'PER'), findsOneWidget);

    await _pumpTall(tester, _suiza);
    expect(find.text('Sin fronteras terrestres'), findsOneWidget);
  });
}
