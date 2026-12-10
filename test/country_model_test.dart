import 'package:flutter_test/flutter_test.dart';

import 'package:geo_explore/models/country.dart';

void main() {
  group('Country.fromJson', () {
    test('parsea un JSON completo del esquema v2 (Ecuador)', () {
      final json = <String, dynamic>{
        'name': 'Ecuador',
        'nativeName': 'Ecuador',
        'alpha3Code': 'ECU',
        'flags': {
          'png': 'https://flagcdn.com/w320/ec.png',
          'svg': 'https://flagcdn.com/ec.svg',
        },
        'capital': 'Quito',
        'region': 'Americas',
        'subregion': 'South America',
        'population': 17643060,
        'languages': [
          {'name': 'Spanish', 'iso639_1': 'es'},
        ],
        'currencies': [
          {'code': 'USD', 'name': 'United States dollar', 'symbol': r'$'},
        ],
      };

      final country = Country.fromJson(json);

      expect(country.code, 'ECU');
      expect(country.name, 'Ecuador');
      expect(country.officialName, 'Ecuador');
      expect(country.flagUrl, 'https://flagcdn.com/w320/ec.png');
      expect(country.capital, 'Quito');
      expect(country.region, 'Americas');
      expect(country.subregion, 'South America');
      expect(country.population, 17643060);
      expect(country.languages, ['Spanish']);
      expect(country.currencies, [r'United States dollar ($)']);
    });

    test('maneja campos nulos o faltantes sin lanzar excepciones', () {
      final json = <String, dynamic>{
        'name': null,
        'alpha3Code': null,
        'cioc': null,
        'capital': null,
        'region': null,
        'subregion': null,
        'population': null,
      };

      final country = Country.fromJson(json);

      expect(country.code, '');
      expect(country.name, 'Sin nombre');
      expect(country.capital, 'Sin capital');
      expect(country.region, 'Sin región');
      expect(country.subregion, 'Sin subregión');
      expect(country.population, 0);
      expect(country.languages, isEmpty);
      expect(country.currencies, isEmpty);
      expect(country.flagUrl, '');
    });

    test('usa cioc como fallback cuando falta alpha3Code', () {
      final country = Country.fromJson(<String, dynamic>{
        'name': 'Afghanistan',
        'cioc': 'AFG',
      });

      expect(country.code, 'AFG');
    });

    test('acepta capital como lista (esquema v3.1 anterior)', () {
      final country = Country.fromJson(<String, dynamic>{
        'name': 'Ecuador',
        'alpha3Code': 'ECU',
        'capital': ['Quito'],
      });

      expect(country.capital, 'Quito');
    });

    test('acepta name como objeto (esquema v3.1 anterior)', () {
      final country = Country.fromJson(<String, dynamic>{
        'name': {'common': 'Ecuador', 'official': 'Republic of Ecuador'},
      });

      expect(country.name, 'Ecuador');
      expect(country.officialName, 'Republic of Ecuador');
    });
  });

  group('Country.toJson', () {
    test('serializa correctamente', () {
      const country = Country(
        code: 'ECU',
        name: 'Ecuador',
        officialName: 'Ecuador',
        flagUrl: 'https://flagcdn.com/w320/ec.png',
        capital: 'Quito',
        region: 'Americas',
        subregion: 'South America',
        population: 17643060,
        languages: ['Spanish'],
        currencies: ['United States dollar (\$)'],
      );

      final json = country.toJson();

      expect(json['alpha3Code'], 'ECU');
      expect(json['name'], 'Ecuador');
      expect(json['capital'], 'Quito');
      expect(json['population'], 17643060);
      expect((json['languages'] as List).first, {'name': 'Spanish'});
    });
  });

  group('Country equality', () {
    test('dos países con el mismo code son iguales', () {
      final a = Country.fromJson(<String, dynamic>{
        'alpha3Code': 'ECU',
        'name': 'Ecuador',
      });
      final b = Country.fromJson(<String, dynamic>{
        'alpha3Code': 'ECU',
        'name': 'Otro nombre',
      });

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
