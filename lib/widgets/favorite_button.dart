import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';

/// Botón para agregar o quitar un país de favoritos, usado en la tarjeta y
/// en el detalle.
///
/// Usa [Selector] para reconstruirse solo cuando cambia el estado de ese
/// país. Si no se puede guardar el cambio, muestra un aviso.
class FavoriteButton extends StatelessWidget {
  final String code;

  const FavoriteButton({super.key, required this.code});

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
          onPressed: () => _toggle(context),
        );
      },
    );
  }

  Future<void> _toggle(BuildContext context) async {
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
  }
}
