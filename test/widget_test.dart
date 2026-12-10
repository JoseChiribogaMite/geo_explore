import 'package:flutter_test/flutter_test.dart';

import 'package:geo_explore/main.dart';

void main() {
  testWidgets('GeoExplore arranca y muestra el título', (WidgetTester tester) async {
    await tester.pumpWidget(const GeoExploreApp());
    expect(find.text('GeoExplore'), findsOneWidget);
  });
}
