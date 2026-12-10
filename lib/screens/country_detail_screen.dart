import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';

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
          _InfoRow(label: 'Idiomas', value: country.languages.join(', ')),
          _InfoRow(label: 'Monedas', value: country.currencies.join(', ')),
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

  String _formatPopulation(int population) {
    final digits = population.toString();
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

/// Fila informativa del detalle (etiqueta + valor).
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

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
            child: Text(value.isEmpty ? 'Sin información' : value),
          ),
        ],
      ),
    );
  }
}
