import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/favorites_provider.dart';
import 'screens/explorer_screen.dart';

void main() {
  runApp(const GeoExploreApp());
}

/// Aplicación raíz de GeoExplore.
class GeoExploreApp extends StatelessWidget {
  const GeoExploreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..loadFavorites(),
        ),
      ],
      child: MaterialApp(
        title: 'GeoExplore',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
        ),
        home: const ExplorerScreen(),
      ),
    );
  }
}
