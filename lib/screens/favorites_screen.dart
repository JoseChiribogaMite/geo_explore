import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../services/country_service.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'country_detail_screen.dart';

/// Pantalla de favoritos (R1, R6). Muestra los países guardados y se
/// actualiza al instante al quitar un favorito (gracias a `Provider`).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final CountryService _service = CountryService();

  List<Country> _allCountries = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final countries = await _service.fetchAllCountries();
      if (!mounted) return;
      setState(() {
        _allCountries = countries;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _readableError(e);
        _isLoading = false;
      });
    }
  }

  String _readableError(Object e) {
    const prefix = 'Exception: ';
    final message = e.toString();
    return message.startsWith(prefix) ? message.substring(prefix.length) : message;
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCodes = context.watch<FavoritesProvider>().favoriteCodes;
    final favorites =
        _allCountries.where((c) => favoriteCodes.contains(c.code)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: _buildBody(favorites),
    );
  }

  Widget _buildBody(List<Country> favorites) {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadCountries);
    }
    if (favorites.isEmpty) {
      return _buildEmptyView();
    }
    return ListView.builder(
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final country = favorites[index];
        return CountryCard(
          country: country,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CountryDetailScreen(country: country),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Aún no tienes países favoritos.\n'
              'Marca el corazón en cualquier país para guardarlo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
