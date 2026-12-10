import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestiona el estado de los países favoritos (investigación: Provider).
///
/// Combina dos técnicas complementarias:
/// - `ChangeNotifier` + `Provider`: comparte el estado de favoritos en
///   memoria entre pantallas sin `setState` en cascada.
/// - `shared_preferences`: persiste la lista de códigos (`alpha3Code`) en
///   disco para que sobreviva al cierre total de la app (R6).
class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'favorite_country_codes';

  final Set<String> _favoriteCodes = <String>{};
  bool _isLoaded = false;

  /// Códigos favoritos (copia no modificable).
  Set<String> get favoriteCodes => Set.unmodifiable(_favoriteCodes);

  /// Indica si ya se cargó el estado desde `shared_preferences`.
  bool get isLoaded => _isLoaded;

  /// Cantidad de países favoritos.
  int get count => _favoriteCodes.length;

  bool isFavorite(String code) => _favoriteCodes.contains(code);

  /// Carga los favoritos persistidos. Usa `addAll` (no `clear`) para no
  /// pisar cambios hechos por el usuario mientras la lectura está en curso.
  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_storageKey) ?? const <String>[];
      _favoriteCodes.addAll(stored);
    } catch (_) {
      // Si falla la lectura, se mantiene la lista vacía en memoria.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Agrega o quita un país de favoritos y persiste el cambio.
  ///
  /// Si la persistencia falla, revierte el cambio en memoria y notifica
  /// para evitar inconsistencias entre la UI y el disco.
  Future<void> toggleFavorite(String code) async {
    if (code.trim().isEmpty) return;

    final wasFavorite = _favoriteCodes.contains(code);
    if (wasFavorite) {
      _favoriteCodes.remove(code);
    } else {
      _favoriteCodes.add(code);
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, _favoriteCodes.toList());
    } catch (_) {
      // Revertir para mantener consistencia entre memoria y disco.
      if (wasFavorite) {
        _favoriteCodes.add(code);
      } else {
        _favoriteCodes.remove(code);
      }
      notifyListeners();
      rethrow;
    }
  }
}
