import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../widgets/border_chips.dart';

/// Pantalla de detalle de un país (R1). Recibe el [Country] por constructor.
class CountryDetailScreen extends StatelessWidget {
  final Country country;

  const CountryDetailScreen({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          Selector<FavoritesProvider, bool>(
            selector: (context, provider) => provider.isFavorite(country.code),
            builder: (context, isFavorite, child) {
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : null,
                ),
                tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
                onPressed: () async {
                  try {
                    await context
                        .read<FavoritesProvider>()
                        .toggleFavorite(country.code);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No se pudo guardar el favorito.'),
                        ),
                      );
                    }
                  }
                },
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFlag(),
          const SizedBox(height: 16),
          Text(
            country.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            country.officialName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _InfoRow(label: 'Código', value: country.code),
          _InfoRow(label: 'Capital', value: country.capital),
          _InfoRow(
            label: 'Región',
            value: '${country.region} · ${country.subregion}',
          ),
          _InfoRow(
            label: 'Población',
            value: _formatPopulation(country.population),
          ),
          _InfoRow(label: 'Superficie', value: _formatArea(country.area)),
          _InfoRow(
            label: 'Idiomas oficiales',
            value: country.languages.join(', '),
          ),
          _InfoRow(label: 'Monedas', value: _formatCurrencies()),
          if (country.usesUsd) _buildUsdBadge(),
          _InfoRow(
            label: 'Fronteras',
            child: BorderChips(borders: country.borders),
          ),
        ],
      ),
    );
  }

  Widget _buildFlag() {
    final fallback = Container(
      height: 180,
      color: Colors.grey.shade300,
      child: const Icon(Icons.flag, size: 64, color: Colors.grey),
    );
    if (country.flagUrl.isEmpty) {
      return fallback;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        country.flagUrl,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }

  /// Aviso visual cuando el país utiliza el dólar estadounidense (USD).
  Widget _buildUsdBadge() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.attach_money, size: 20, color: Colors.green.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Este país utiliza el dólar estadounidense (USD) entre sus monedas.',
              style: TextStyle(color: Colors.green.shade800),
            ),
          ),
        ],
      ),
    );
  }

  /// Formatea las monedas añadiendo su código ISO (ej. `USD`).
  String _formatCurrencies() {
    final parts = <String>[];
    for (var i = 0; i < country.currencies.length; i++) {
      final code =
          i < country.currencyCodes.length ? country.currencyCodes[i] : '';
      parts.add(
        code.isEmpty ? country.currencies[i] : '${country.currencies[i]} · $code',
      );
    }
    return parts.join(', ');
  }

  String _formatPopulation(int population) => _formatThousands(population);

  String _formatArea(double area) {
    if (area <= 0) return '';
    return '${_formatThousands(area.round())} km²';
  }

  String _formatThousands(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// Fila informativa del detalle (etiqueta + valor, o un widget en [child]).
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? child;

  const _InfoRow({required this.label, this.value = '', this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: child ?? Text(value.isEmpty ? 'Sin información' : value),
          ),
        ],
      ),
    );
  }
}
