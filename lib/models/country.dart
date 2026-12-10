/// Modelo de datos de un país para GeoExplore.
///
/// Consume el esquema v2 de APICountries (https://www.apicountries.com),
/// donde `name` y `capital` son `String`, `languages`/`currencies` son
/// listas de objetos y `alpha3Code` es el identificador único (R3).
class Country {
  /// Código ISO de tres letras (ej. `ECU`), usado como ID para favoritos.
  final String code;

  /// Nombre común del país (ej. `Ecuador`).
  final String name;

  /// Nombre oficial o nativo (ej. `Ecuador`).
  final String officialName;

  /// URL de la bandera en formato PNG (compatible con `Image.network`).
  final String flagUrl;

  /// Capital del país (ej. `Quito`).
  final String capital;

  /// Región (ej. `Americas`).
  final String region;

  /// Subregión (ej. `South America`).
  final String subregion;

  /// Población total.
  final int population;

  /// Nombres de idiomas hablados (ej. `Spanish`).
  final List<String> languages;

  /// Monedas formateadas (ej. `United States dollar ($)`).
  final List<String> currencies;

  const Country({
    required this.code,
    required this.name,
    required this.officialName,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.languages,
    required this.currencies,
  });

  /// Construye un [Country] de forma resiliente ante campos ausentes o nulos.
  ///
  /// Soporta tanto el esquema v2 de APICountries (`name`/`capital` como
  /// `String`) como variaciones anteriores (`name` como objeto,
  /// `capital` como lista) para no lanzar excepciones en tiempo de ejecución.
  factory Country.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'];
    final String parsedName;
    final String parsedOfficialName;
    if (rawName is Map<String, dynamic>) {
      parsedName = rawName['common']?.toString() ?? 'Sin nombre';
      parsedOfficialName = rawName['official']?.toString() ?? parsedName;
    } else {
      parsedName = rawName?.toString() ?? 'Sin nombre';
      parsedOfficialName = json['nativeName']?.toString() ?? parsedName;
    }

    final flagsMap = json['flags'] as Map<String, dynamic>? ?? const <String, dynamic>{};

    final rawCapital = json['capital'];
    var parsedCapital = 'Sin capital';
    if (rawCapital is List && rawCapital.isNotEmpty) {
      parsedCapital = rawCapital.first.toString();
    } else if (rawCapital is String && rawCapital.trim().isNotEmpty) {
      parsedCapital = rawCapital.trim();
    }

    final rawLanguages = json['languages'];
    final parsedLanguages = <String>[];
    if (rawLanguages is List) {
      for (final item in rawLanguages) {
        if (item is Map<String, dynamic> && item['name'] != null) {
          parsedLanguages.add(item['name'].toString());
        } else if (item != null) {
          parsedLanguages.add(item.toString());
        }
      }
    } else if (rawLanguages is Map<String, dynamic>) {
      parsedLanguages.addAll(rawLanguages.values.map((e) => e.toString()));
    }

    final rawCurrencies = json['currencies'];
    final parsedCurrencies = <String>[];
    final Iterable<dynamic> currencyItems = rawCurrencies is List
        ? rawCurrencies
        : (rawCurrencies is Map<String, dynamic>
            ? rawCurrencies.values
            : const []);
    for (final currency in currencyItems.whereType<Map<String, dynamic>>()) {
      final currencyName = currency['name']?.toString() ?? '';
      final symbol = currency['symbol']?.toString() ?? '';
      final formatted = symbol.isNotEmpty ? '$currencyName ($symbol)' : currencyName;
      if (formatted.isNotEmpty) {
        parsedCurrencies.add(formatted);
      }
    }

    return Country(
      code: (json['alpha3Code'] ?? json['cioc'] ?? '').toString(),
      name: parsedName,
      officialName: parsedOfficialName,
      flagUrl: flagsMap['png']?.toString() ?? '',
      capital: parsedCapital,
      region: json['region']?.toString() ?? 'Sin región',
      subregion: json['subregion']?.toString() ?? 'Sin subregión',
      population: (json['population'] as num?)?.toInt() ?? 0,
      languages: parsedLanguages,
      currencies: parsedCurrencies,
    );
  }

  Map<String, dynamic> toJson() => {
        'alpha3Code': code,
        'name': name,
        'nativeName': officialName,
        'flags': {'png': flagUrl},
        'capital': capital,
        'region': region,
        'subregion': subregion,
        'population': population,
        'languages': languages.map((l) => {'name': l}).toList(),
        'currencies': currencies.map((c) => {'name': c}).toList(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Country(code: $code, name: $name)';
}
