import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/country.dart';

/// Servicio REST para consultar la API de países APICountries.
///
/// Consume los endpoints gratuitos y sin API key de
/// https://www.apicountries.com (redirige a countries.dev). Cumple R2:
/// peticiones asíncronas con `async`/`await` y `Future`, decodificación
/// UTF-8 y manejo de errores de red y HTTP.
class CountryService {
  static const String _baseUrl = 'https://www.apicountries.com';

  /// Cliente HTTP inyectable para facilitar pruebas unitarias (`MockClient`).
  final http.Client _client;

  CountryService({http.Client? client}) : _client = client ?? http.Client();

  /// Obtiene todos los países ordenados alfabéticamente por nombre.
  Future<List<Country>> fetchAllCountries() async {
    final countries = await _fetchCountries('$_baseUrl/countries');
    _sortByName(countries);
    return countries;
  }

  /// Busca países por nombre. Devuelve una lista vacía si no hay coincidencias.
  Future<List<Country>> searchCountries(String query) async {
    final encoded = Uri.encodeComponent(query.trim());
    final countries =
        await _fetchCountries('$_baseUrl/name/$encoded', isSearch: true);
    _sortByName(countries);
    return countries;
  }

  /// Obtiene un país por su código alpha3 (ej. `COL`).
  ///
  /// Lanza una excepción si el código no existe o si falla la petición.
  Future<Country> fetchByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    final encoded = Uri.encodeComponent(normalized);
    // Con isSearch, un 404 llega como lista vacía y se informa abajo.
    final countries =
        await _fetchCountries('$_baseUrl/alpha/$encoded', isSearch: true);
    if (countries.isEmpty) {
      throw Exception('No se encontró el país con código $normalized.');
    }
    return countries.first;
  }

  Future<List<Country>> _fetchCountries(String url,
      {bool isSearch = false}) async {
    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map((item) => Country.fromJson(item))
              .toList();
        }
        // /alpha devuelve un solo objeto en lugar de una lista.
        if (decoded is Map<String, dynamic>) {
          return [Country.fromJson(decoded)];
        }
        return const [];
      }

      // 404 en búsqueda significa "sin coincidencias", no un error de red.
      if (response.statusCode == 404 && isSearch) {
        return const [];
      }

      throw Exception(
        'Error de servidor (HTTP ${response.statusCode}). Inténtalo de nuevo.',
      );
    } on TimeoutException {
      throw Exception(
        'Tiempo de espera agotado. Verifica tu conexión e inténtalo de nuevo.',
      );
    } on SocketException {
      throw Exception(
        'Sin conexión a internet. Revisa tu red e inténtalo de nuevo.',
      );
    } on http.ClientException {
      throw Exception(
        'No se pudo conectar con el servidor. Inténtalo de nuevo.',
      );
    }
  }

  void _sortByName(List<Country> countries) {
    if (countries.length < 2) return;
    countries.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }
}
