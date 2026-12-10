import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../services/country_service.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/search_form.dart';
import 'country_detail_screen.dart';
import 'favorites_screen.dart';

/// Pantalla principal: lista dinámica de países con búsqueda y estados
/// de carga, error y vacío (R1, R4, R5).
class ExplorerScreen extends StatefulWidget {
  const ExplorerScreen({super.key});

  @override
  State<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends State<ExplorerScreen> {
  final CountryService _service = CountryService();

  List<Country> _countries = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries({String? query}) async {
    final normalized = query?.trim() ?? '';
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _activeQuery = normalized;
    });

    try {
      final result = normalized.isEmpty
          ? await _service.fetchAllCountries()
          : await _service.searchCountries(normalized);
      if (!mounted) return;
      setState(() {
        _countries = result;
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

  void _retry() {
    _loadCountries(query: _activeQuery.isEmpty ? null : _activeQuery);
  }

  Future<void> _refresh() {
    return _loadCountries(query: _activeQuery.isEmpty ? null : _activeQuery);
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _retry);
    }
    if (_countries.isEmpty) {
      return _buildEmptyView();
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        itemCount: _countries.length,
        itemBuilder: (context, index) {
          final country = _countries[index];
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
      ),
    );
  }

  Widget _buildEmptyView() {
    final message = _activeQuery.isEmpty
        ? 'No hay países disponibles.'
        : 'No se encontraron países para "$_activeQuery".';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _loadCountries(),
              icon: const Icon(Icons.list),
              label: const Text('Ver todos'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoExplore'),
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, provider, child) {
              return IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ),
                tooltip: 'Favoritos',
                icon: Badge(
                  label: Text('${provider.count}'),
                  isLabelVisible: provider.count > 0,
                  child: const Icon(Icons.favorite),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SearchForm(
            onSearch: (query) => _loadCountries(query: query),
            onClear: () => _loadCountries(),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
