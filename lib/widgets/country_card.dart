import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';

/// Tarjeta de país reutilizable (R4).
class CountryCard extends StatelessWidget {
  final Country country;
  final VoidCallback onTap;

  const CountryCard({super.key, required this.country, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              _buildFlag(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      country.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${country.capital} · ${country.region}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              _FavoriteButton(code: country.code),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlag() {
    final fallback = Container(
      width: 64,
      height: 44,
      color: Colors.grey.shade300,
      child: const Icon(Icons.flag, color: Colors.grey),
    );
    if (country.flagUrl.isEmpty) {
      return fallback;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.network(
        country.flagUrl,
        width: 64,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}

/// Botón de favorito que se reconstruye solo cuando cambia su estado,
/// gracias a [Selector] (no reconstruye toda la tarjeta).
class _FavoriteButton extends StatelessWidget {
  final String code;

  const _FavoriteButton({required this.code});

  @override
  Widget build(BuildContext context) {
    return Selector<FavoritesProvider, bool>(
      selector: (context, provider) => provider.isFavorite(code),
      builder: (context, isFavorite, child) {
        return IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.redAccent : null,
          ),
          tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
          onPressed: () async {
            try {
              await context.read<FavoritesProvider>().toggleFavorite(code);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No se pudo guardar el favorito. Inténtalo de nuevo.',
                    ),
                  ),
                );
              }
            }
          },
        );
      },
    );
  }
}
