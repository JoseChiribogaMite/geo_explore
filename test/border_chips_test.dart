import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:geo_explore/providers/favorites_provider.dart';
import 'package:geo_explore/services/country_service.dart';
import 'package:geo_explore/widgets/border_chips.dart';

/// Monta los chips dentro de una app con el provider de favoritos, que
/// necesita el detalle que se abre al tocar un chip. La superficie alta
/// permite que el detalle construya todas sus filas.
Future<void> _pump(
  WidgetTester tester,
  List<String> borders,
  CountryService service,
) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ChangeNotifierProvider<FavoritesProvider>(
      create: (_) => FavoritesProvider(),
      child: MaterialApp(
        home: Scaffold(
          body: BorderChips(borders: borders, service: service),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('al tocar un chip abre el detalle del país vecino', (
    tester,
  ) async {
    final requested = <String>[];
    final service = CountryService(
      client: MockClient((request) async {
        requested.add(request.url.path);
        final body = jsonEncode({
          'name': 'Colombia',
          'alpha3Code': 'COL',
          'capital': 'Bogotá',
          'borders': ['ECU', 'PER'],
        });
        return http.Response.bytes(utf8.encode(body), 200);
      }),
    );

    await _pump(tester, ['COL', 'PER'], service);
    await tester.tap(find.widgetWithText(ActionChip, 'COL'));
    await tester.pumpAndSettle();

    expect(requested, ['/alpha/COL']);
    expect(find.text('Bogotá'), findsOneWidget);
    // Las fronteras del país abierto también son navegables.
    expect(find.widgetWithText(ActionChip, 'ECU'), findsOneWidget);
  });

  testWidgets('si la consulta falla muestra el aviso con Reintentar', (
    tester,
  ) async {
    var calls = 0;
    final service = CountryService(
      client: MockClient((request) async {
        calls++;
        return http.Response('Server error', 500);
      }),
    );

    await _pump(tester, ['COL'], service);
    await tester.tap(find.widgetWithText(ActionChip, 'COL'));
    await tester.pumpAndSettle();

    expect(find.textContaining('HTTP 500'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    // Sigue en la misma pantalla: no se abrió ningún detalle.
    expect(find.byType(BorderChips), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(calls, 2);
  });

  testWidgets('muestra "Sin fronteras terrestres" si no hay fronteras', (
    tester,
  ) async {
    final service = CountryService(
      client: MockClient((request) async => http.Response('[]', 200)),
    );

    await _pump(tester, const [], service);

    expect(find.text('Sin fronteras terrestres'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
  });
}
